#pragma once

#include <cmath>
#include <cstddef>
#include <cstdint>

#include "video_timing.h"

// The colour part of the PAL signal, and what fm_play_color.S needs to calculate it.
// No dependency on ESP-IDF: tests/simulate.cpp compiles this on the PC.
//
// Pixels are YUYV, as the camera makes them. The processor calculates
//   brightness + U sin(wt) +- V cos(wt)
// for every pixel while it sends the one before. All pixels are equally far apart in time. Then the values of the carrier
// make a clean wave: the unwanted part starts at 7 MHz. Within half a group the
// wave follows from its first two values: x[n + 1] = K x[n] - x[n - 1], with K = 2 cos(angle between two pixels). Only
// those two need U, V and the phase, and the factors for them come from a table.
namespace vtx
{

// The colour carrier of PAL: 283.75 periods per line and one more per frame. The one more matters: what is left of the
// carrier in the brightness is a pattern of dots, and it puts the dots of the two fields against each other. Without it
// the pattern was 1.7 times as strong in a simulation with the decoder of the ground station.
constexpr double kColorPeriodsPerLine = 283.75 + 1.0 / kLinesPerFrame;
constexpr double kColorPeriodsPerCycle = kColorPeriodsPerLine / kLineCycles;
// There are tables for 32 phases of the carrier at the start of a line, for both signs of V. The burst comes from the
// same tables as the picture, so a decoder sees no error in the phase from the rounding.
constexpr int kColorPhases = 32;
constexpr int kColorTables = 2 * kColorPhases;
constexpr int kColorFramesPerRound = 4;    // then everything repeats
constexpr int kColorLinesPerRound = kColorFramesPerRound * kLinesPerFrame;

//===================================================================================
//===================================================================================
// Which table a line needs. The line counts over kColorFramesPerRound frames.
constexpr int colorTableOfLine(uint32_t line)
{
    // 0.75 of a turn per line and one turn per frame. The turn is 32 phases.
    const uint32_t phase = (line * 24 + (line * kColorPhases + kLinesPerFrame / 2) / kLinesPerFrame) % kColorPhases;
    return static_cast<int>(2 * phase + line % 2);
}

constexpr int kColorPixelsPerHalf = 6;
constexpr int kColorPixelsPerGroup = 2 * kColorPixelsPerHalf;
constexpr int kColorGroupsPerLine = 49;
constexpr int kColorPixelsPerLine = kColorGroupsPerLine * kColorPixelsPerGroup;
constexpr int kColorBytesPerGroup = 2 * kColorPixelsPerGroup;

// Time from pixel to pixel, and of a whole group.
// tools/make_play_color.py has the same numbers.
constexpr double kColorPixelCycles = 21;
constexpr double kColorGroupCycles = kColorPixelsPerGroup * kColorPixelCycles;

constexpr int kColorBurstStartCycles = 1344;    // 5.6 us
constexpr int kColorBurstGroups = 3;

constexpr int kColorFractionBits = 12;
constexpr int kColorWaveBits = 10;

// The four factors of half a group: first value = U f[0] + V f[1], second value = U f[2] + V f[3].
struct ColorHalf
{
    int16_t factor[4];
};

struct ColorGroup
{
    ColorHalf half[2];
};

//===================================================================================
//===================================================================================
// The factors for the picture and the burst, for all kinds of lines.
struct ColorTables
{
    // Two more groups than there are: the loop loads ahead.
    ColorGroup picture[kColorTables][kColorGroupsPerLine + 2];
    ColorGroup burst[kColorTables][kColorBurstGroups + 2];
    int32_t wave = 0;   // K
    // Pixels that make the burst.
    alignas(4) uint8_t burst_pixels[(kColorBurstGroups + 3) * kColorBytesPerGroup];

    // strength is that of the colour and of the burst, 1 = as the standard says. Receivers go by the burst.
    void build(double pixel_cycles, double group_cycles, double strength)
    {
        constexpr double kTurn = 2 * 3.14159265358979323846;
        const double pixel_angle = kTurn * kColorPeriodsPerCycle * pixel_cycles;
        wave = static_cast<int32_t>(std::lround(2 * std::cos(pixel_angle) * (1 << kColorWaveBits)));
        for (int table = 0; table < kColorTables; table++)
        {
            for (int n = 0; n < kColorGroupsPerLine + 2; n++)
            {
                fill(picture[table][n], table, kPictureStartCycles + n * group_cycles, pixel_cycles, strength);
            }
            for (int n = 0; n < kColorBurstGroups + 2; n++)
            {
                fill(burst[table][n], table, kColorBurstStartCycles + n * group_cycles, pixel_cycles, strength);
            }
        }
        // The burst is 0.15 of 0.7 V high, against the U axis and turned by 45 degrees to either side.
        const double burst_steps = 0.15 / 0.7 * kWhiteSteps * std::sqrt(0.5);
        const uint8_t u = static_cast<uint8_t>(std::lround(128 - burst_steps / kStepsPerU));
        const uint8_t v = static_cast<uint8_t>(std::lround(128 + burst_steps / kStepsPerV));
        for (size_t n = 0; n < sizeof(burst_pixels); n += 4)
        {
            burst_pixels[n] = 0;
            burst_pixels[n + 1] = u;
            burst_pixels[n + 2] = 0;
            burst_pixels[n + 3] = v;
        }
    }

private:
    static constexpr double kWhiteSteps = 32;
    // PAL: U = 0.492 (B - Y), V = 0.877 (R - Y). The camera: Cb = 0.564 (B - Y), Cr = 0.713 (R - Y), white = 255.
    static constexpr double kStepsPerU = 0.492 / 0.564 * kWhiteSteps / 256;
    static constexpr double kStepsPerV = 0.877 / 0.713 * kWhiteSteps / 256;

    static void fill(ColorGroup& group, int table, double at, double pixel_cycles, double strength)
    {
        constexpr double kTurn = 2 * 3.14159265358979323846;
        // A pixel holds its value for 0.39 of a period, which makes the wave weaker.
        const double half_angle = kTurn / 2 * kColorPeriodsPerCycle * pixel_cycles;
        const double scale = strength * half_angle / std::sin(half_angle) * (1 << kColorFractionBits);
        const double v_sign = table % 2 == 0 ? 1 : -1;
        const double line_turns = static_cast<double>(table / 2) / kColorPhases;
        for (int half = 0; half < 2; half++)
        {
            for (int n = 0; n < 2; n++)
            {
                const double cycles = at + (half * kColorPixelsPerHalf + n) * pixel_cycles;
                const double angle = kTurn * std::fmod(kColorPeriodsPerCycle * cycles + line_turns, 1.0);
                group.half[half].factor[2 * n] = static_cast<int16_t>(std::lround(std::sin(angle) * kStepsPerU * scale));
                group.half[half].factor[2 * n + 1] = static_cast<int16_t>(std::lround(v_sign * std::cos(angle) * kStepsPerV * scale));
            }
        }
    }
};

//===================================================================================
//===================================================================================
// Calculates the steps of one group exactly as fm_play_color.S does. Used by the simulation.
inline void colorGroupSteps(const uint8_t* pixels, const ColorGroup& factors, int32_t wave, int black, int* steps)
{
    for (int half = 0; half < 2; half++)
    {
        const uint8_t* bytes = pixels + half * kColorPixelsPerHalf * 2;
        // The colour of the middle pair of pixels is used for all three.
        const int32_t u = bytes[5] - 128;
        const int32_t v = bytes[7] - 128;
        const int16_t* f = factors.half[half].factor;
        int32_t x[kColorPixelsPerHalf] = {u * f[0] + v * f[1], u * f[2] + v * f[3]};
        for (int n = 2; n < kColorPixelsPerHalf; n++)
        {
            x[n] = ((x[n - 1] * wave) >> kColorWaveBits) - x[n - 2];
        }
        for (int n = 0; n < kColorPixelsPerHalf; n++)
        {
            const int32_t sum = (bytes[2 * n] << (kColorFractionBits - kBrightnessShift)) + x[n] + (1 << (kColorFractionBits - 1));
            *steps++ = black + (sum >> kColorFractionBits);
        }
    }
}

} // namespace vtx
