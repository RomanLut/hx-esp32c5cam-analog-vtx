#pragma once

#include <cstdint>

#include "color_signal.h"

namespace vtx
{

//===================================================================================
//===================================================================================
// A test picture in colour, YUYV: bars with 75 % of the colour, the same bars in reverse, and a grey ramp.
class ColorTestPicture
{
public:
    ColorTestPicture()
    {
        // White, yellow, cyan, green, magenta, red, blue, black.
        static constexpr uint8_t kBars[8][3] = {{1, 1, 1}, {1, 1, 0}, {0, 1, 1}, {0, 1, 0}, {1, 0, 1}, {1, 0, 0}, {0, 0, 1}, {0, 0, 0}};
        for (int x = 0; x < kColorPixelsPerLine; x++)
        {
            const int bar = x * 8 / kColorPixelsPerLine;
            set(m_bars, x, kBars[bar]);
            set(m_reverse, x, kBars[7 - bar]);
            m_ramp[2 * x] = static_cast<uint8_t>(x * 256 / kColorPixelsPerLine);
            m_ramp[2 * x + 1] = 128;
        }
    }

    const uint32_t* row(int y) const
    {
        const uint8_t* bytes = y < 150 ? m_bars : y < 220 ? m_reverse : m_ramp;
        return reinterpret_cast<const uint32_t*>(bytes);
    }

private:
    static void set(uint8_t* row, int x, const uint8_t* rgb)
    {
        const float r = 191.0f * rgb[0];
        const float g = 191.0f * rgb[1];
        const float b = 191.0f * rgb[2];
        const float y = 0.299f * r + 0.587f * g + 0.114f * b;
        row[2 * x] = static_cast<uint8_t>(y + 0.5f);
        row[2 * x + 1] = static_cast<uint8_t>(128.5f + (x % 2 == 0 ? 0.564f * (b - y) : 0.713f * (r - y)));
    }

    alignas(4) uint8_t m_bars[kColorPixelsPerLine * 2];
    alignas(4) uint8_t m_reverse[kColorPixelsPerLine * 2];
    alignas(4) uint8_t m_ramp[kColorPixelsPerLine * 2];
};

} // namespace vtx
