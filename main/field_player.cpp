#include "field_player.h"

#include <algorithm>
#include <cstring>

#include "esp_attr.h"
#include "esp_cpu.h"
#include "freertos/FreeRTOS.h"

#include "console_input.h"

extern "C" uint32_t* iq_make_units(const uint32_t* pixels, uint32_t* out, const uint32_t* pixels_end, const vtx::CarrierFactors* factors,
                                   uint32_t carrier, uint32_t carrier_step, const vtx::BlockTable* blocks, vtx::SignalState* state);

namespace vtx
{
namespace
{

constexpr int kInputLine = 14;
// Here the camera is already sending the picture for this field, so a move of its cut-out counts for the next one.
constexpr int kMoveLine[2] = {16, 329};
static_assert(kMoveLine[1] < kFirstPictureLine[1]);
// The first lines after the picture. The camera rests between two pictures then, with the last row of the ring filled.
constexpr int kCameraCheckLine[2] = {309, 622};

// The contents of the OSD change after the picture of the second field.
constexpr int kOsdUpdateLine = 12;
// From here on the OSD is drawn. The camera is well into the picture for this field: its first row was complete 19 lines
// before the first line of the picture, and the samples of a line are made up to six lines before it is sent.
constexpr int kOsdLine[2] = {17, 330};
static_assert(kOsdLine[1] < kFirstPictureLine[1] && kOsdUpdateLine < kOsdLine[0]);
// The camera was up to 16 rows ahead, at the top of the picture. The place in the ring alone cannot tell a camera that is
// further ahead from one that is a few rows behind, for example because it has stopped.
constexpr int kMostRowsAhead = 18;
// The OSD stops so many cycles before the bank is due.
constexpr uint32_t kOsdMargin = 60;

constexpr uint32_t kBankCycles = kBankSamples * kCyclesPerSample;
// The player gets the next bank in the middle of what both have.
constexpr uint32_t kHandOffCycles = kOverlapSamples / 2 * kCyclesPerSample;

// The rows of the camera are 53 or 107 us apart, 66.7 us on average, the lines of the TV 64 us, so over the picture the
// camera falls behind by 0.76 ms. The processor needs a row up to 192 us before its line is sent, and the OSD the three
// rows of a bank at once, before the first of them. And the ring only holds 24 rows. That leaves 1.18 to 1.48 ms from the
// first row of the camera to its line.
constexpr uint32_t kCameraLeadCycles = 1300 * kCyclesPerUs;
constexpr uint32_t kFrameCycles = static_cast<uint32_t>(kLinesPerFrame * kLineCycles);
static_assert(kFrameCycles == 2 * Camera::kFrameCycles);

//===================================================================================
//===================================================================================
// Waits for a point in time and returns by how many cycles it was missed.
FORCE_INLINE_ATTR uint32_t waitUntil(uint32_t due)
{
    int32_t late;
    do
    {
        late = static_cast<int32_t>(esp_cpu_get_cycle_count() - due);
    } while (late < 0);
    return static_cast<uint32_t>(late);
}

FORCE_INLINE_ATTR const SignalTables& tablesOf(int bank)
{
    return *reinterpret_cast<const SignalTables*>(kBanks[bank].tables);
}

FORCE_INLINE_ATTR const BlockTable& blocksOf(int bank)
{
    return *reinterpret_cast<const BlockTable*>(kBanks[bank].blocks);
}

//===================================================================================
//===================================================================================
// Makes the samples, always the three lines of a bank at once, and does what the camera needs in the gap between two pictures.
class LineMaker
{
public:
    LineMaker(const PictureSource& source, PlayStats& stats) : m_source(source), m_stats(stats) {}

    // due: when the player gets this bank. Until then the samples have to be ready.
    IRAM_ATTR void fillBank(int bank, uint32_t due)
    {
        const SignalTables& tables = tablesOf(bank);
        const BlockTable& blocks = blocksOf(bank);
        uint32_t* const samples = reinterpret_cast<uint32_t*>(kBanks[bank].samples);
        for (int n = 0; n < kLinesPerBank; n++)
        {
            const int row_number = pictureRowOfLine(m_line);
            const uint32_t* row = nullptr;
            if (row_number >= 0)
            {
                row = m_source.camera != nullptr ? m_source.camera->row(row_number) : m_source.test->row(row_number);
            }
            else
            {
                runTask();
            }
            makeLine(samples + bank * kBankSamples + n * kLineSamples, m_line, row, tables, blocks, m_state, iq_make_units);
            m_line = m_line == kLinesPerFrame - 1 ? 0 : m_line + 1;
        }
        // Every line begins with a sync pulse, at least this long.
        SignalState state = m_state;
        makeSync(samples + (1 - bank) * kBankSamples, kOverlapSamples, tables.sync, state);
        // All that is left of the time, at once: every call costs some hundred cycles.
        drawOsd(due - kOsdMargin);
    }

    bool input() const { return m_input; }

private:
    // Draws the OSD into all rows that the camera has delivered and that are not sent yet, as far as the time goes.
    IRAM_ATTR void drawOsd(uint32_t deadline)
    {
        const int field = m_line < kFirstPictureLine[1] - kFirstPictureLine[0] ? 0 : 1;
        if (m_source.osd == nullptr || m_line < kOsdLine[field] || m_line >= kFirstPictureLine[field] + kPictureRows)
        {
            return;
        }
        const int first = std::max(m_line - kFirstPictureLine[field], 0);
        const int ahead = (m_source.camera->lastRingRow() - first % Camera::kRingRows + Camera::kRingRows) % Camera::kRingRows;
        if (ahead > kMostRowsAhead)
        {
            return;
        }
        m_source.osd->work(*m_source.camera, first, std::min(first + ahead, kPictureRows - 1), deadline);
    }

    // Lines without picture have the time for this.
    IRAM_ATTR void runTask()
    {
        Camera* const camera = m_source.camera;
        if (m_line == kInputLine)
        {
            m_input = consoleHasInput();
        }
        else if (m_line == kCameraCheckLine[0] || m_line == kCameraCheckLine[1])
        {
            m_stats.fields++;
            if (camera == nullptr)
            {
                return;
            }
            if (m_source.interlace && !camera->moveAccepted())
            {
                m_stats.move_errors++;
            }
            if (camera->lastRingRow() != Camera::kRingRows - 1)
            {
                m_stats.camera_errors++;
            }
            const uint32_t begin = esp_cpu_get_cycle_count();
            camera->restartCapture();
            const uint32_t cycles = esp_cpu_get_cycle_count() - begin;
            if (cycles > m_stats.max_restart_cycles)
            {
                m_stats.max_restart_cycles = cycles;
            }
        }
        // Not after the input: this bank is the last one then, and the next start needs the place for the first field.
        else if (camera != nullptr && m_source.interlace && !m_input && (m_line == kMoveLine[0] || m_line == kMoveLine[1]))
        {
            camera->moveForField(m_line == kMoveLine[0]);
        }
        else if (m_source.osd != nullptr && m_line == kOsdUpdateLine)
        {
            m_source.osd_demo->update(*m_source.osd, m_stats.fields / 2);
        }
        else if (m_source.osd != nullptr && (m_line == kOsdLine[0] || m_line == kOsdLine[1]))
        {
            m_source.osd->startField(m_line == kOsdLine[0] ? 0 : 1);
        }
    }

    const PictureSource& m_source;
    PlayStats& m_stats;
    SignalState m_state;
    int m_line = 0;
    bool m_input = false;
};

} // namespace

//===================================================================================
//===================================================================================
void buildTables(double strength, int amplitude)
{
    buildBlockTable(*reinterpret_cast<BlockTable*>(kBanks[0].blocks), amplitude);
    reinterpret_cast<SignalTables*>(kBanks[0].tables)->build(strength, blocksOf(0));
    memcpy(reinterpret_cast<void*>(kBanks[1].blocks), reinterpret_cast<const void*>(kBanks[0].blocks), sizeof(BlockTable));
    memcpy(reinterpret_cast<void*>(kBanks[1].tables), reinterpret_cast<const void*>(kBanks[0].tables), sizeof(SignalTables));
}

//===================================================================================
//===================================================================================
IRAM_ATTR double measureUnits(const uint32_t* pixels, bool& equal)
{
    const SignalTables& tables = tablesOf(0);
    uint32_t* const out = reinterpret_cast<uint32_t*>(kBanks[0].samples);
    uint32_t* const other = reinterpret_cast<uint32_t*>(kBanks[1].samples);
    const uint32_t* const end = pixels + kPictureUnits * kWordsPerUnit;
    constexpr uint32_t kCarrier = 0x12345678;
    SignalState state;
    SignalState other_state;
    portDISABLE_INTERRUPTS();
    makeUnits(pixels, other, end, tables.carrier.factors[1], kCarrier, tables.carrier_per_unit, &blocksOf(0), &other_state);
    uint32_t cycles = 0;
    constexpr int kRounds = 20;
    for (int n = 0; n < kRounds; n++)
    {
        state = SignalState{};
        const uint32_t begin = esp_cpu_get_cycle_count();
        iq_make_units(pixels, out, end, tables.carrier.factors[1], kCarrier, tables.carrier_per_unit, &blocksOf(0), &state);
        cycles += esp_cpu_get_cycle_count() - begin;
    }
    portENABLE_INTERRUPTS();
    equal = memcmp(out, other, kPictureUnits * kSamplesPerUnit * 4) == 0 && state.last == other_state.last
        && (state.phase & 0xffff) == (other_state.phase & 0xffff);
    return static_cast<double>(cycles) / kRounds / kPictureWidth;
}

//===================================================================================
//===================================================================================
// Sends frame after frame until the console has input.
//
// With the camera, the first field starts so that its picture follows that of the camera. Everything takes its time from
// the same crystal, and two pictures of the camera last exactly as long as a frame, so all stay in step from then on.
IRAM_ATTR bool playUntilInput(IqRadio& radio, PictureSource source, PlayStats& stats)
{
    uint32_t first_row_cycle = 0;
    if (source.camera != nullptr && !source.camera->align(first_row_cycle))
    {
        return false;
    }
    radio.prepare(kRingSamples);
    LineMaker maker(source, stats);
    portDISABLE_INTERRUPTS();
    // Enough for the first six lines, which have no picture.
    uint32_t start = esp_cpu_get_cycle_count() + 2 * kBankCycles;
    if (source.camera != nullptr)
    {
        uint32_t aligned = first_row_cycle + kCameraLeadCycles - static_cast<uint32_t>(kFirstPictureLine[0] * kLineCycles);
        while (static_cast<int32_t>(aligned - start) < 0)
        {
            aligned += Camera::kFrameCycles;
        }
        start = aligned;
    }
    maker.fillBank(0, start);
    maker.fillBank(1, start);
    IqRadio::giveBank(0);
    waitUntil(start);
    radio.run();
    start = esp_cpu_get_cycle_count();
    for (int bank = 1; !maker.input(); bank ^= 1)
    {
        start += kBankCycles;
        const uint32_t late = waitUntil(start + kHandOffCycles);
        IqRadio::giveBank(bank);
        const uint32_t begin = esp_cpu_get_cycle_count();
        if (late > kHandOffCycles / 2)
        {
            stats.late_banks++;
        }
        if (late > stats.max_late_cycles)
        {
            stats.max_late_cycles = late;
        }
        maker.fillBank(bank ^ 1, start + kBankCycles + kHandOffCycles);
        const uint32_t cycles = esp_cpu_get_cycle_count() - begin;
        stats.busy_cycles += cycles;
        stats.banks++;
        if (cycles > stats.max_bank_cycles)
        {
            stats.max_bank_cycles = cycles;
        }
    }
    radio.halt();
    portENABLE_INTERRUPTS();
    return true;
}

} // namespace vtx
