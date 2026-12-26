#pragma once

#include <cstdint>
#include <cstring>

#include "video_timing.h"

namespace vtx
{

//===================================================================================
//===================================================================================
// A grey test picture made of a few rows that repeat, so that it needs no frame memory: bars, a ramp, a moving
// box and fine stripes. Its white frame shows whether the receiver cuts off an edge.
class TestPicture
{
public:
    TestPicture()
    {
        for (int x = 0; x < kPixelsPerLine; x++)
        {
            m_white[x] = 255;
            m_bars[x] = static_cast<uint8_t>(255 - (x * 8 / kPixelsPerLine) * 255 / 7);
            m_ramp[x] = static_cast<uint8_t>(x * 256 / kPixelsPerLine);
            m_grey[x] = 96;
            // Four zones with 16, 8, 6 and 4 pixels per period: about 0.9, 1.8, 2.4 and 3.6 MHz.
            static constexpr int kPeriods[4] = {16, 8, 6, 4};
            const int period = kPeriods[x * 4 / kPixelsPerLine];
            m_stripes[x] = (x % period) * 2 < period ? 224 : 32;
        }
        frame(m_bars);
        frame(m_ramp);
        frame(m_grey);
        frame(m_stripes);
        update(0);
    }

    // Moves the box. Must fit into one line without picture.
    void update(uint32_t field)
    {
        constexpr int kRange = kPixelsPerLine - kBoxWidth - 2 * kFrame;
        const int phase = static_cast<int>(field * 4 % (2 * kRange));
        const int x = kFrame + (phase < kRange ? phase : 2 * kRange - phase);
        std::memcpy(m_box, m_grey, kPixelsPerLine);
        std::memset(m_box + x, 255, kBoxWidth);
        // Up and down once per 256 fields.
        const int up = static_cast<int>(field & 255);
        m_box_top = kBoxZone + (up < 128 ? up : 255 - up) * (kStripesZone - kBoxZone - kBoxHeight) / 127;
    }

    const uint32_t* row(int y) const
    {
        const uint8_t* bytes = m_stripes;
        if (y < 3 || y >= kPictureRows - 3)
        {
            bytes = m_white;
        }
        else if (y < kRampZone)
        {
            bytes = m_bars;
        }
        else if (y < kBoxZone)
        {
            bytes = m_ramp;
        }
        else if (y < kStripesZone)
        {
            bytes = y >= m_box_top && y < m_box_top + kBoxHeight ? m_box : m_grey;
        }
        return reinterpret_cast<const uint32_t*>(bytes);
    }

private:
    static constexpr int kFrame = 6;
    static constexpr int kBoxWidth = 64;
    static constexpr int kBoxHeight = 26;
    static constexpr int kRampZone = 80;
    static constexpr int kBoxZone = 130;
    static constexpr int kStripesZone = 230;

    // Draws the left and the right side of the white frame.
    static void frame(uint8_t* row)
    {
        std::memset(row, 255, kFrame);
        std::memset(row + kPixelsPerLine - kFrame, 255, kFrame);
    }

    alignas(4) uint8_t m_white[kPixelsPerLine];
    alignas(4) uint8_t m_bars[kPixelsPerLine];
    alignas(4) uint8_t m_ramp[kPixelsPerLine];
    alignas(4) uint8_t m_grey[kPixelsPerLine];
    alignas(4) uint8_t m_box[kPixelsPerLine];
    alignas(4) uint8_t m_stripes[kPixelsPerLine];
    int m_box_top = kBoxZone;
};

} // namespace vtx
