#include "field_player.h"

#include <algorithm>

#include "esp_attr.h"
#include "esp_cpu.h"
#include "freertos/FreeRTOS.h"

#include "console_input.h"

namespace vtx
{
namespace
{

// Lines without picture after the vertical sync: the processor has about 55 us of free time in each.
constexpr int kUpdateLine[2] = {12, 325};
constexpr int kInputLine = 14;
// Here the camera is already sending the picture for this field, so a move of its cut-out counts for the next one.
constexpr int kMoveLine[2] = {16, 329};
// In these two lines and the next ones the OSD collects its characters, half of them in each.
constexpr int kOsdLine[2] = {17, 330};
static_assert(kMoveLine[1] < kFirstPictureLine[1] && kOsdLine[1] + 1 < kFirstPictureLine[1] && kOsdLine[0] + 1 < kFirstPictureLine[0]);
// The first lines after the picture. The camera rests between two pictures then, with the last row of the ring filled.
constexpr int kCameraCheckLine[2] = {309, 622};

// The rows of the camera are 53 or 107 us apart, 66.7 us on average, the lines of the TV 64 us. So the picture has to
// start behind the camera by 0.8 ms or more, and by less than the ring holds, 2 ms.
constexpr uint32_t kCameraLeadCycles = 1000 * kCyclesPerUs;
// The OSD may draw into rows this far ahead of the one that is sent. At the end of the picture the camera is only 3.6 rows ahead.
constexpr int kOsdRowsAhead = 2;
// The OSD stops so many cycles before the next write to the radio.
constexpr uint32_t kOsdMargin = 40;
// And so many before the picture: fm_play_color() needs that to get ready. A late start would turn the colour.
constexpr uint32_t kOsdPictureMargin = 160;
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

//===================================================================================
//===================================================================================
// Sends one frame that starts at the given cycle. Returns true when the console has input.
//
// Every line waits for its own start, so the uneven speed of the register writes cannot add up over the lines.
IRAM_ATTR bool playFrame(const FmRadio& radio, const PictureSource& source, const Levels& levels, uint32_t start, uint32_t field, PlayStats& stats)
{
    volatile uint32_t* const reg = FmRadio::reg();
    const uint32_t high = radio.highBits();
    const int32_t black_steps = levels.black + radio.offsetSteps();
    const uint32_t sync = high | (static_cast<uint32_t>(levels.sync + radio.offsetSteps()) & 0x3ff);
    const uint32_t black = high | (static_cast<uint32_t>(black_steps) & 0x3ff);
    const int32_t color_black = (black_steps << kColorFractionBits) + (1 << (kColorFractionBits - 1));
    const ColorTables* const color = source.color;
    Camera* const camera = source.camera;
    Osd* const osd = color != nullptr && camera != nullptr ? source.osd : nullptr;
    const auto playColor = [&](const uint8_t* pixels, const ColorGroup* factors, int groups, uint32_t at)
    {
        fm_play_color(reinterpret_cast<const uint32_t*>(pixels), factors, reg, high, color_black, color->wave,
                      reinterpret_cast<const uint32_t*>(pixels + groups * kColorBytesPerGroup), at);
    };
    bool input = false;

    for (int line = 0; line < kLinesPerFrame; line++)
    {
        const uint32_t line_start = start + static_cast<uint32_t>(line * kLineCycles);
        const Pulse first = pulseOfHalfLine(2 * line);
        const Pulse second = pulseOfHalfLine(2 * line + 1);

        const uint32_t late = waitUntil(line_start);
        *reg = sync;
        if (late > static_cast<uint32_t>(kCyclesPerUs))
        {
            stats.late_lines++;
        }
        if (late > stats.max_late_cycles)
        {
            stats.max_late_cycles = late;
        }

        if (first == Pulse::Line)
        {
            const int row_number = pictureRowOfLine(line);
            const int last_osd_row = std::min(row_number + kOsdRowsAhead, kPictureRows - 1);
            if (osd != nullptr && row_number >= 0)
            {
                osd->work(*camera, row_number, last_osd_row, line_start + kSyncCycles - kOsdMargin);
            }
            waitUntil(line_start + kSyncCycles);
            *reg = black;
            const int phase = colorTableOfLine(field / 2 % kColorFramesPerRound * kLinesPerFrame + static_cast<uint32_t>(line));
            if (color != nullptr)
            {
                playColor(color->burst_pixels, color->burst[phase], kColorBurstGroups, line_start + kColorBurstStartCycles);
                *reg = black;
            }
            if (row_number >= 0 && color != nullptr)
            {
                if (osd != nullptr)
                {
                    osd->work(*camera, row_number, last_osd_row, line_start + kPictureStartCycles - kOsdPictureMargin);
                }
                const uint32_t* row = camera != nullptr ? camera->row(row_number) : source.color_test->row(row_number);
                playColor(reinterpret_cast<const uint8_t*>(row), color->picture[phase], kColorGroupsPerLine,
                          line_start + kPictureStartCycles);
                *reg = black;
                if (osd != nullptr)
                {
                    osd->work(*camera, row_number + 1, last_osd_row, line_start + kLineCycles - kOsdMargin);
                }
            }
            else if (row_number >= 0)
            {
                const uint32_t* row = camera != nullptr ? camera->row(row_number) : source.test->row(row_number);
                waitUntil(line_start + kPictureStartCycles);
                fm_play_groups(row, kGroupsPerLine, reg, high, black_steps);
                *reg = black;
            }
            else if (camera != nullptr && (line == kCameraCheckLine[0] || line == kCameraCheckLine[1]))
            {
                if (source.interlace && !camera->moveAccepted())
                {
                    stats.move_errors++;
                }
                if (camera->lastRingRow() != Camera::kRingRows - 1)
                {
                    stats.camera_errors++;
                }
                // Takes about 10 us, and the line has 55 left.
                const uint32_t begin = esp_cpu_get_cycle_count();
                camera->restartCapture();
                const uint32_t cycles = esp_cpu_get_cycle_count() - begin;
                if (cycles > stats.max_restart_cycles)
                {
                    stats.max_restart_cycles = cycles;
                }
            }
            else if (line == kUpdateLine[0])
            {
                if (camera == nullptr)
                {
                    source.test->update(field);
                }
                if (osd != nullptr)
                {
                    source.osd_demo->update(*osd, field / 2);
                }
            }
            else if (line == kUpdateLine[1])
            {
                if (camera == nullptr)
                {
                    source.test->update(field + 1);
                }
            }
            else if (osd != nullptr && (line == kOsdLine[0] || line == kOsdLine[1]))
            {
                osd->startField(line == kOsdLine[0] ? 0 : 1);
                osd->collect(0, Osd::kRows / 2);
            }
            else if (osd != nullptr && (line == kOsdLine[0] + 1 || line == kOsdLine[1] + 1))
            {
                osd->collect(Osd::kRows / 2, Osd::kRows);
            }
            else if (camera != nullptr && source.interlace && (line == kMoveLine[0] || line == kMoveLine[1]))
            {
                camera->moveForField(line == kMoveLine[0]);
            }
            else if (line == kInputLine)
            {
                input = consoleHasInput();
            }
        }
        else
        {
            waitUntil(line_start + (first == Pulse::Broad ? kBroadPulseCycles : kShortPulseCycles));
            *reg = black;
        }

        if (second == Pulse::None)
        {
            continue;
        }
        waitUntil(line_start + kHalfLineCycles);
        *reg = sync;
        waitUntil(line_start + kHalfLineCycles + (second == Pulse::Broad ? kBroadPulseCycles : kShortPulseCycles));
        *reg = black;
    }
    return input;
}

} // namespace

//===================================================================================
//===================================================================================
// Sends frame after frame until the console has input.
//
// With the camera, the first field starts so that its picture follows that of the camera. Both take their time from the
// same crystal, and two pictures of the camera last exactly as long as a frame, so they stay in step from then on.
IRAM_ATTR void playUntilInput(FmRadio& radio, PictureSource source, const Levels& levels, uint32_t& field, PlayStats& stats)
{
    uint32_t first_row_cycle = 0;
    if (source.camera != nullptr && !source.camera->align(first_row_cycle))
    {
        source.camera = nullptr;
        stats.camera_errors++;
    }
    radio.beginModulation();
    portDISABLE_INTERRUPTS();
    uint32_t start = esp_cpu_get_cycle_count() + 10 * kCyclesPerUs;
    if (source.camera != nullptr)
    {
        uint32_t aligned = first_row_cycle + kCameraLeadCycles - static_cast<uint32_t>(kFirstPictureLine[0] * kLineCycles);
        while (static_cast<int32_t>(aligned - start) < 0)
        {
            aligned += Camera::kFrameCycles;
        }
        start = aligned;
    }
    bool input = false;
    while (!input)
    {
        input = playFrame(radio, source, levels, start, field, stats);
        start += kFrameCycles;
        field += 2;
        stats.fields += 2;
    }
    portENABLE_INTERRUPTS();
    radio.endModulation();
}

} // namespace vtx
