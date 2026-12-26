#include "osd.h"

#include <algorithm>
#include <cstring>

#include "esp_attr.h"
#include "esp_cpu.h"
#include "freertos/FreeRTOS.h"

extern "C" void osd_draw(const vtx::OsdItem* items, const vtx::OsdItem* items_end, uint32_t* pixels, uint32_t row_offset);
extern "C" const uint16_t osd_char_rows[vtx::Osd::kCharacters];

namespace vtx
{
namespace
{

// Characters of Betaflight that are not letters.
constexpr uint8_t kRssi = 0x01;
constexpr uint8_t kVolt = 0x06;
constexpr uint8_t kMah = 0x07;
constexpr uint8_t kMetres = 0x0c;
constexpr uint8_t kHome = 0x11;
constexpr uint8_t kHorizonSide = 0x13;
constexpr uint8_t kNorth = 0x18;
constexpr uint8_t kSouth = 0x19;
constexpr uint8_t kEast = 0x1a;
constexpr uint8_t kWest = 0x1b;
constexpr uint8_t kLongTick = 0x1c;
constexpr uint8_t kShortTick = 0x1d;
constexpr uint8_t kSatellites = 0x1e;       // two characters
constexpr uint8_t kArrow = 0x60;            // 16 directions
constexpr uint8_t kSpeed = 0x70;
constexpr uint8_t kHorizonCentre = 0x72;    // three characters
constexpr uint8_t kLinkQuality = 0x7b;
constexpr uint8_t kAltitude = 0x7f;
constexpr uint8_t kHorizonBar = 0x80;       // nine heights within a character
constexpr int kHorizonHeights = 9;
constexpr uint8_t kBattery = 0x90;          // seven levels
constexpr uint8_t kAmpere = 0x9a;
constexpr uint8_t kOnTime = 0x9b;
constexpr uint8_t kFlyTime = 0x9c;
constexpr uint8_t kKmh = 0x9e;

constexpr int kHorizonCol = 22;
constexpr int kHorizonRow = 9;

//===================================================================================
//===================================================================================
// Writes a number right-aligned, with zeros or spaces in front. decimals puts a point in front of that many digits.
void putNumber(Osd& osd, int row, int col, int width, int value, int decimals = 0, char fill = ' ')
{
    bool first = true;
    for (int n = width - 1; n >= 0; n--)
    {
        if (decimals > 0 && n == width - 1 - decimals)
        {
            osd.put(row, col + n, '.');
            continue;
        }
        osd.put(row, col + n, first || value > 0 || (decimals > 0 && n >= width - 2 - decimals) ? static_cast<uint8_t>('0' + value % 10) : static_cast<uint8_t>(fill));
        first = false;
        value /= 10;
    }
}

//===================================================================================
//===================================================================================
// Writes minutes and seconds.
void putTime(Osd& osd, int row, int col, int seconds)
{
    putNumber(osd, row, col, 2, seconds / 60, 0, '0');
    osd.put(row, col + 2, ':');
    putNumber(osd, row, col + 3, 2, seconds % 60, 0, '0');
}

//===================================================================================
//===================================================================================
// A value that goes up and down between two limits.
int swing(uint32_t frame, int period, int low, int high)
{
    const int at = static_cast<int>(frame % static_cast<uint32_t>(period));
    const int half = period / 2;
    return low + (high - low) * (at < half ? at : period - at) / half;
}

} // namespace

//===================================================================================
//===================================================================================
void Osd::clear()
{
    memset(m_cells, 0, sizeof(m_cells));
}

//===================================================================================
//===================================================================================
void Osd::write(int row, int col, const char* text)
{
    for (; *text != 0 && col < kCols; text++, col++)
    {
        put(row, col, static_cast<uint8_t>(*text));
    }
}

//===================================================================================
//===================================================================================
IRAM_ATTR void Osd::startField(int field)
{
    m_field = field;
    m_row = 0;
    m_item = 0;
    m_list_row = -1;
}

//===================================================================================
//===================================================================================
// Collects the characters of a row of text that are not empty.
IRAM_ATTR void Osd::makeList(int row)
{
    OsdItem* item = m_items;
    uint32_t place = kLeft * 2;
    for (const uint8_t character : m_cells[row])
    {
        if (character != 0 && character != ' ' && character < kCharacters)
        {
            item->rows = osd_char_rows[character];
            item->place = static_cast<uint16_t>(place);
            item++;
        }
        place += kCharWidth * 2;
    }
    m_count = static_cast<int>(item - m_items);
    m_list_row = row;
}

//===================================================================================
//===================================================================================
IRAM_ATTR void Osd::work(Camera& camera, int first, int last, uint32_t deadline)
{
    if (m_row < first)
    {
        m_missed_rows += static_cast<uint32_t>(first - m_row);
        m_row = first;
        m_item = 0;
    }
    for (; m_row <= last; m_row++, m_item = 0)
    {
        const int in_text = m_row - kTop;
        if (in_text < 0 || in_text >= kRows * kCharRows)
        {
            continue;
        }
        const int text_row = in_text / kCharRows;
        if (text_row != m_list_row)
        {
            if (static_cast<int32_t>(deadline - esp_cpu_get_cycle_count()) < kListCycles)
            {
                return;
            }
            makeList(text_row);
        }
        if (m_count == 0)
        {
            continue;
        }
        const uint32_t char_row = static_cast<uint32_t>(2 * (in_text - text_row * kCharRows) + m_field);
        // Most characters take less than what is planned for them, so there may be time for some more.
        while (m_item < m_count)
        {
            const int32_t left = static_cast<int32_t>(deadline - esp_cpu_get_cycle_count()) - kStartCycles;
            if (left < kItemCycles)
            {
                return;
            }
            const int count = std::min<int>(m_count - m_item, left / kItemCycles);
            osd_draw(m_items + m_item, m_items + m_item + count, camera.writableRow(m_row), 2 * char_row);
            m_item += count;
        }
    }
}

//===================================================================================
//===================================================================================
uint32_t Osd::measureRow(uint32_t* pixels)
{
    OsdItem items[kCols + 1] = {};
    for (int n = 0; n < kCols; n++)
    {
        items[n].rows = osd_char_rows['0' + n % 32];
        items[n].place = static_cast<uint16_t>(n * kCharWidth * 2);
    }
    uint32_t most = 0;
    portDISABLE_INTERRUPTS();
    for (uint32_t row = 0; row < 2 * kCharRows; row++)
    {
        const uint32_t begin = esp_cpu_get_cycle_count();
        osd_draw(items, items + kCols, pixels, 2 * row);
        most = std::max<uint32_t>(most, esp_cpu_get_cycle_count() - begin);
    }
    portENABLE_INTERRUPTS();
    return most;
}

//===================================================================================
//===================================================================================
// Writes what stands still.
void OsdDemo::start(Osd& osd, Mode mode)
{
    m_mode = mode;
    osd.clear();
    osd.resetMissedRows();
    if (mode == Mode::Full)
    {
        for (int row = 0; row < Osd::kRows; row++)
        {
            for (int col = 0; col < Osd::kCols; col++)
            {
                osd.put(row, col, static_cast<uint8_t>('!' + (row * Osd::kCols + col) % 0x3a));
            }
        }
    }
    else if (mode == Mode::Flight)
    {
        osd.put(1, 2, kRssi);
        osd.put(2, 2, kLinkQuality);
        osd.write(2, 3, "9:");
        osd.put(1, 46, kSatellites);
        osd.put(1, 47, kSatellites + 1);
        osd.put(2, 45, kHome);
        osd.put(2, 50, kMetres);
        osd.put(9, 3, kSpeed);
        osd.put(9, 7, kKmh);
        osd.put(9, 45, kAltitude);
        osd.put(9, 50, kMetres);
        for (int row = kHorizonRow - 3; row <= kHorizonRow + 3; row++)
        {
            osd.put(row, kHorizonCol - 3, kHorizonSide);
            osd.put(row, kHorizonCol + kHorizonCols + 2, kHorizonSide);
        }
        osd.put(17, 7, kVolt);
        osd.put(18, 6, kAmpere);
        osd.put(18, 14, kMah);
        osd.write(18, 23, "HX-VTX");
        osd.put(17, 45, kOnTime);
        osd.put(18, 45, kFlyTime);
        std::fill(std::begin(m_horizon_rows), std::end(m_horizon_rows), kHorizonRow);
        update(osd, 0);
    }
}

//===================================================================================
//===================================================================================
void OsdDemo::update(Osd& osd, uint32_t frame)
{
    if (m_mode != Mode::Flight)
    {
        return;
    }
    const int seconds = static_cast<int>(frame / 25);
    putNumber(osd, 1, 3, 3, swing(frame, 1000, 60, 99));
    putNumber(osd, 2, 5, 3, swing(frame, 700, 70, 100));
    putNumber(osd, 1, 48, 2, 14);
    putNumber(osd, 2, 46, 4, swing(frame, 3000, 0, 1250));
    putNumber(osd, 9, 4, 3, swing(frame, 900, 0, 138));
    putNumber(osd, 9, 46, 4, swing(frame, 1500, 2, 320));
    const int decivolts = swing(frame, 15000, 168, 132);
    osd.put(17, 2, static_cast<uint8_t>(kBattery + (168 - decivolts) / 7));
    putNumber(osd, 17, 3, 4, decivolts, 1);
    putNumber(osd, 18, 2, 4, swing(frame, 500, 12, 486), 1);
    putNumber(osd, 18, 10, 4, seconds * 3 % 2200);
    putTime(osd, 17, 46, seconds + 95);
    putTime(osd, 18, 46, seconds);

    // The compass turns by a character in 22.5 degrees.
    static constexpr uint8_t kCompass[16] = {kNorth, kShortTick, kLongTick, kShortTick, kEast, kShortTick, kLongTick, kShortTick,
                                             kSouth, kShortTick, kLongTick, kShortTick, kWest, kShortTick, kLongTick, kShortTick};
    const uint32_t direction = frame / 20;
    for (uint32_t n = 0; n < 9; n++)
    {
        osd.put(1, kHorizonCol + static_cast<int>(n), kCompass[(direction + n) % 16]);
    }
    osd.put(3, 26, static_cast<uint8_t>(kArrow + direction % 16));

    // The horizon: a bar per column, nine heights in each character.
    const int roll = swing(frame, 400, -12, 12);
    const int pitch = swing(frame, 650, -14, 14);
    for (int n = 0; n < kHorizonCols; n++)
    {
        const int col = kHorizonCol + n;
        osd.put(m_horizon_rows[n], col, ' ');
        const int height = kHorizonRow * kHorizonHeights + kHorizonHeights / 2 + pitch + roll * (n - kHorizonCols / 2) / 2;
        m_horizon_rows[n] = height / kHorizonHeights;
        osd.put(m_horizon_rows[n], col, static_cast<uint8_t>(kHorizonBar + height % kHorizonHeights));
    }
    for (int n = 0; n < 3; n++)
    {
        osd.put(kHorizonRow, kHorizonCol + 3 + n, static_cast<uint8_t>(kHorizonCentre + n));
    }
    osd.write(15, 21, frame / 12 % 2 == 0 && decivolts < 140 ? "LOW BATTERY" : "           ");
}

} // namespace vtx
