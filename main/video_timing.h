#pragma once

#include <cstdint>

// Timing of the picture: PAL without colour, 625 lines in two interlaced fields, 50 fields/s.
//
// 312 lines per field without interlace would be simpler, but the Analog mode of esp32-cam-fpv shows the mean of an even
// and an odd field, and without odd fields it shows everything that stands still at half its brightness.
// No dependency on ESP-IDF: tests/simulate.cpp compiles this on the PC.
namespace vtx
{

// A line of 64 us is a whole number of cycles at 240 MHz, so the rate has no rounding error.
constexpr int kCyclesPerUs = 240;
constexpr int kLineCycles = 64 * kCyclesPerUs;
constexpr int kHalfLineCycles = kLineCycles / 2;
constexpr int kLinesPerFrame = 625;
constexpr int kHalfLinesPerField = kLinesPerFrame;

constexpr int kSyncCycles = 1128;           // 4.7 us
constexpr int kShortPulseCycles = 564;      // 2.35 us
constexpr int kBroadPulseCycles = 6552;     // 27.3 us
constexpr int kPictureStartCycles = 2520;   // 10.5 us

// The processor sends one brightness value per store to the radio, in groups of 8 words loaded at once.
constexpr int kStoreCycles = 16;
constexpr int kPixelsPerGroup = 32;
constexpr int kGroupsPerLine = 23;
constexpr int kPixelsPerLine = kGroupsPerLine * kPixelsPerGroup;

// The picture of the second field starts 313 lines after that of the first, half a row lower on the screen.
constexpr int kPictureRows = 286;
constexpr int kFirstPictureLine[2] = {23, 336};

// Brightness 0..255 becomes 0..31 steps of the frequency, one step is about 156 kHz.
constexpr int kBrightnessShift = 3;

enum class Pulse : uint8_t
{
    None,   // second half of a normal line
    Line,   // sync pulse of a normal line
    Short,  // equalizing pulse
    Broad   // vertical sync
};

//===================================================================================
//===================================================================================
// Tells which pulse a half line of the frame starts with. Each field has 5 broad pulses, 5 short ones, its lines and
// 5 short ones. The second field starts in the middle of line 312.
constexpr Pulse pulseOfHalfLine(int half_line)
{
    const int in_field = half_line % kHalfLinesPerField;
    if (in_field < 5)
    {
        return Pulse::Broad;
    }
    if (in_field < 10 || in_field >= kHalfLinesPerField - 5)
    {
        return Pulse::Short;
    }
    return half_line % 2 == 0 ? Pulse::Line : Pulse::None;
}

//===================================================================================
//===================================================================================
// Returns the row of the picture that a line of the frame shows, or -1.
constexpr int pictureRowOfLine(int line)
{
    for (const int first : kFirstPictureLine)
    {
        if (line >= first && line < first + kPictureRows)
        {
            return line - first;
        }
    }
    return -1;
}

//===================================================================================
//===================================================================================
// Frequencies as steps from the carrier. White is black + 31, sync should be black - 13 (43 : 100). The defaults put the whole signal evenly
// around the carrier: sync -3.5 MHz, black -1.6 MHz, white +3.3 MHz.
struct Levels
{
    int sync = -23;
    int black = -10;
};

} // namespace vtx
