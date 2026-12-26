#pragma once

#include <cstdint>

#include "iq_signal.h"

namespace vtx
{

//===================================================================================
//===================================================================================
// A test picture in colour, YUYV: bars with 75 % of the colour, the same bars in reverse, and a grey ramp. It is drawn
// into memory that the caller has, one row for each of the three.
class ColorTestPicture
{
public:
    static constexpr int kRows = 3;
    static constexpr int kWordsPerRow = kPictureWidth / 2;

    void draw(uint32_t* memory)
    {
        // White, yellow, cyan, green, magenta, red, blue, black.
        static constexpr uint8_t kBars[8][3] = {{1, 1, 1}, {1, 1, 0}, {0, 1, 1}, {0, 1, 0}, {1, 0, 1}, {1, 0, 0}, {0, 0, 1}, {0, 0, 0}};
        m_memory = memory;
        uint8_t* const bars = reinterpret_cast<uint8_t*>(memory);
        uint8_t* const reverse = bars + 2 * kPictureWidth;
        uint8_t* const ramp = reverse + 2 * kPictureWidth;
        for (int x = 0; x < kPictureWidth; x++)
        {
            const int bar = x * 8 / kPictureWidth;
            set(bars, x, kBars[bar]);
            set(reverse, x, kBars[7 - bar]);
            ramp[2 * x] = static_cast<uint8_t>(x * 256 / kPictureWidth);
            ramp[2 * x + 1] = 128;
        }
    }

    VTX_ALWAYS_INLINE const uint32_t* row(int y) const
    {
        return m_memory + (y < 150 ? 0 : y < 220 ? 1 : 2) * kWordsPerRow;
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

    const uint32_t* m_memory = nullptr;
};

} // namespace vtx
