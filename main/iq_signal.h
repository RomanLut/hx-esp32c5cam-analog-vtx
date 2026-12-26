#pragma once

#include <cmath>
#include <cstddef>
#include <cstdint>

#include "video_timing.h"

#ifdef _MSC_VER
#define VTX_ALWAYS_INLINE inline
#else
#define VTX_ALWAYS_INLINE __attribute__((always_inline)) inline
#endif

// The video signal as I/Q samples for the player of the radio, 40 million per second.
// No dependency on ESP-IDF: tests/simulate.cpp compiles this on the PC.
//
// FM turns the phase of the carrier by an angle that follows from the picture: brightness and colour of a pixel make a
// frequency, and the frequency times 75 ns is the turn from one pixel to the next. Three samples per pixel lie on the
// straight line between two such phases. They come from a table, by the phase before and the phase after the pixel, 64
// steps each. The sum of the turns itself is exact, so the rounding does not add up.
//
// The pixel rate, 40 / 3 MHz, is almost three times the colour carrier. So the carrier has just three values within a
// group of six pixels, and the third is minus the sum of the others. Over the group the error is below one degree.
//
// The radio is tuned to the frequency of black. Then black is always the same sample, and the pauses cost little time.
// Tuned 13.3 MHz lower, one whole turn per pixel, which the table would hide, green came out pale and noisy: the
// transmitter does not send all frequencies alike so far from its middle.
namespace vtx
{

constexpr double kSampleRate = 40e6;
constexpr int kLineSamples = 2560;
constexpr int kCyclesPerSample = 6;
static_assert(kLineSamples * kCyclesPerSample == kLineCycles);

constexpr int kSamplesPerPixel = 3;
constexpr int kPixelsPerUnit = 6;
constexpr int kSamplesPerUnit = kPixelsPerUnit * kSamplesPerPixel;
constexpr int kWordsPerUnit = kPixelsPerUnit / 2;    // YUYV

// Parts of a line in samples.
constexpr int kSyncSamples = 189;           // 4.7 us
constexpr int kBurstStartSample = 224;      // 5.6 us
constexpr int kBurstUnits = 6;              // 2.25 us, and a black one: the loop takes two at a time
constexpr int kPictureStartSample = 420;    // 10.5 us
constexpr int kPictureUnits = 114;
constexpr int kPictureWidth = kPictureUnits * kPixelsPerUnit;
constexpr int kPictureEndSample = kPictureStartSample + kPictureUnits * kSamplesPerUnit;
constexpr int kShortPulseSamples = 93;      // 2.33 us
constexpr int kBroadPulseSamples = 1092;    // 27.3 us
static_assert(kPictureEndSample < kLineSamples - 60);
static_assert(kPictureUnits % 2 == 0 && kBurstUnits % 2 == 0);

// A phase has 16 bits per turn. A frequency is given as the turn within a pixel: 203 Hz per step.
constexpr double kPhasePerTurn = 65536;
constexpr double kStepsPerHz = kPhasePerTurn * kSamplesPerPixel / kSampleRate;
// Brightness 255 is 4.77 MHz above black. That is what 31 steps of the tone generator are on the freq-player branch.
constexpr int kBrightnessFactor = 92;
// Sync is 2.08 MHz below black, 43.7 : 100. That is a whole number of the 64 steps of the phase per pixel, so the sync
// pulses, which the receivers measure, have no error from the rounding. The signal repeats after 32 pixels.
constexpr int kSyncStepsPerPixel = 10;
constexpr double kSyncHz = -kSampleRate / kSamplesPerPixel * kSyncStepsPerPixel / 64;
constexpr int kSyncPeriod = 32 * kSamplesPerPixel;
// The middle of the signal, between sync and white, above black.
constexpr double kMiddleHz = (kSyncHz + 255 * kBrightnessFactor / kStepsPerHz) / 2;

// The colour carrier of PAL: 283.75 periods per line and one more per frame.
constexpr double kCarrierTurnsPerLine = 283.75 + 1.0 / kLinesPerFrame;
constexpr double kCarrierTurnsPerSample = kCarrierTurnsPerLine / kLineSamples;

//===================================================================================
//===================================================================================
// Turns as a fraction of 32 bits, without the whole ones.
inline uint32_t turnsTo32(double turns)
{
    return static_cast<uint32_t>(static_cast<uint64_t>(std::llround((turns - std::floor(turns)) * 4294967296.0)));
}

//===================================================================================
//===================================================================================
// The turns that U and V make in the first two pixels of a group, packed: the first in the low half. The calculation
// is done for both at once; a borrow from the low half changes the high one by one step, which does not matter.
struct CarrierFactors
{
    int32_t u;
    int32_t v;
};

constexpr int kCarrierPhases = 256;
constexpr int kBlockPhases = 64;

// Three samples and one word that is not used.
struct Block
{
    uint32_t sample[4];
};

//===================================================================================
//===================================================================================
// The samples of a pixel by the phase after it (upper index) and before it.
struct BlockTable
{
    Block block[kBlockPhases][kBlockPhases];
};

//===================================================================================
//===================================================================================
// The factors of the colour by the phase of the carrier.
struct CarrierTable
{
    CarrierFactors factors[2][kCarrierPhases];    // for lines with + V and with - V
};

//===================================================================================
//===================================================================================
// The tone of sync. It goes through the 64 phases in steps of ten, so it repeats after 32 pixels, and there are only two
// different ones: with even and with odd phases. Copying them takes a third of the time of the BlockTable.
struct SyncTable
{
    static constexpr int kPixels = kSyncPeriod / kSamplesPerPixel;
    // The longest piece is a sync pulse of a line; longer pulses repeat what they have. It may begin at any pixel.
    static constexpr int kSamples = kSyncPeriod - kSamplesPerPixel + kSyncSamples;

    uint32_t samples[2][kSamples];

    void build(const BlockTable& blocks)
    {
        for (int odd = 0; odd < 2; odd++)
        {
            for (int n = 0; n < kSamples; n++)
            {
                const uint32_t last = static_cast<uint32_t>(odd - n / kSamplesPerPixel * kSyncStepsPerPixel) % kBlockPhases;
                samples[odd][n] = blocks.block[(last - kSyncStepsPerPixel) % kBlockPhases][last].sample[n % kSamplesPerPixel];
            }
        }
    }

    // The tone after a phase, 0..63.
    const uint32_t* after(uint32_t last) const
    {
        // Solves odd - 10 * pixel = last modulo 64: 13 * 5 is 1 modulo 32.
        static_assert(kBlockPhases == 64 && kSyncStepsPerPixel == 10 && kPixels == 32);
        const uint32_t odd = last & 1;
        const uint32_t pixel = ((odd - last) >> 1) * 13 % kPixels;
        return samples[odd] + pixel * kSamplesPerPixel;
    }
};

//===================================================================================
//===================================================================================
// What goes on from one part of the signal to the next. makeUnits() writes the first two.
struct SignalState
{
    uint32_t phase = 0;       // bits 15:0, the others are not defined
    uint32_t last = 0;        // bits 15:10 of the phase after the last pixel, all others 0
    uint32_t carrier = 0;     // phase of the colour carrier at the start of the line, 32 bits per turn
    uint32_t odd_line = 0;    // sign of V
    uint32_t random = 0;
};

//===================================================================================
//===================================================================================
// Phase of the colour carrier in the first pixel of a group that begins at a sample of the line. A pixel stands for
// its middle. The carrier turns by a little less than a third from pixel to pixel, so this is exact in the middle of the group.
inline uint32_t carrierOffset(int sample)
{
    constexpr double kTurnsPerPixel = kCarrierTurnsPerSample * kSamplesPerPixel;
    return turnsTo32((sample + 0.5 * kSamplesPerPixel) * kCarrierTurnsPerSample + 2.5 * (kTurnsPerPixel - 1.0 / 3));
}

//===================================================================================
//===================================================================================
// A sample as the player takes it: I in bits 9:0, Q in bits 19:10, both signed.
inline uint32_t sampleWord(double turns, double amplitude)
{
    constexpr double kTurn = 2 * 3.14159265358979323846;
    const int i = static_cast<int>(std::lround(std::cos(kTurn * turns) * amplitude));
    const int q = static_cast<int>(std::lround(std::sin(kTurn * turns) * amplitude));
    return (static_cast<uint32_t>(i) & 0x3ff) | (static_cast<uint32_t>(q) & 0x3ff) << 10;
}

//===================================================================================
//===================================================================================
// Fills the table of the pixels. A phase index stands for the middle of its range.
inline void buildBlockTable(BlockTable& blocks, double amplitude)
{
    // A turn in steps of a third of an index, so that sine and cosine are calculated only once.
    constexpr int kFine = 3 * kBlockPhases;
    uint32_t turn[kFine];
    for (int n = 0; n < kFine; n++)
    {
        turn[n] = sampleWord((n + 1.5) / kFine, amplitude);
    }
    for (int after = 0; after < kBlockPhases; after++)
    {
        for (int before = 0; before < kBlockPhases; before++)
        {
            // The table cannot know how far a pixel has turned, only where it ends. White and strong colours turn by more
            // than a half forwards, sync and colours by no more than a third backwards, so the ways are -20 to 43.
            constexpr int kMostBack = 20;
            const int way = (after - before + kMostBack + kBlockPhases) % kBlockPhases - kMostBack;
            Block& block = blocks.block[after][before];
            for (int k = 0; k < kSamplesPerPixel; k++)
            {
                block.sample[k] = turn[(3 * before + way * (k + 1) + kFine) % kFine];
            }
            block.sample[3] = 0;
        }
    }
}

//===================================================================================
//===================================================================================
// Fills the factors of the colour. strength is that of the colour and the burst, 1 = as the standard says.
inline void buildCarrierTable(CarrierTable& table, double strength)
{
    constexpr double kTurn = 2 * 3.14159265358979323846;
    // The mean of the carrier over a pixel is weaker than the carrier.
    const double half_angle = kTurn / 2 * kCarrierTurnsPerSample * kSamplesPerPixel;
    const double scale = strength * kBrightnessFactor * half_angle / std::sin(half_angle);
    // PAL: U = 0.492 (B - Y), V = 0.877 (R - Y). The camera: Cb = 0.564 (B - Y), Cr = 0.713 (R - Y).
    const double u_scale = 0.492 / 0.564 * scale;
    const double v_scale = 0.877 / 0.713 * scale;
    for (int odd = 0; odd < 2; odd++)
    {
        for (int n = 0; n < kCarrierPhases; n++)
        {
            int32_t u[2];
            int32_t v[2];
            for (int pixel = 0; pixel < 2; pixel++)
            {
                const double angle = kTurn * ((n + 0.5) / kCarrierPhases + pixel / 3.0);
                u[pixel] = static_cast<int32_t>(std::lround(std::sin(angle) * u_scale));
                v[pixel] = static_cast<int32_t>(std::lround(std::cos(angle) * v_scale * (odd ? -1 : 1)));
            }
            table.factors[odd][n] = {u[0] + u[1] * 65536, v[0] + v[1] * 65536};
        }
    }
}

//===================================================================================
//===================================================================================
// The smaller tables, and what has to be calculated only once.
struct SignalTables
{
    CarrierTable carrier;
    SyncTable sync;
    uint32_t burst_pixels[kBurstUnits * kWordsPerUnit];
    uint32_t carrier_per_unit;
    uint32_t carrier_per_line;
    uint32_t carrier_to_burst;
    uint32_t carrier_to_picture;

    // strength 0 makes a picture without colour.
    void build(double strength, const BlockTable& blocks)
    {
        sync.build(blocks);
        buildCarrierTable(carrier, strength);
        // The burst is 0.15 of 0.7 V high, against the U axis and turned by 45 degrees to either side.
        const double part = 0.15 / 0.7 * 255 * std::sqrt(0.5);
        const uint32_t u = static_cast<uint32_t>(std::lround(128 - part / (0.492 / 0.564)));
        const uint32_t v = static_cast<uint32_t>(std::lround(128 + part / (0.877 / 0.713)));
        for (int n = 0; n < kBurstUnits * kWordsPerUnit; n++)
        {
            burst_pixels[n] = n < (kBurstUnits - 1) * kWordsPerUnit ? u << 8 | v << 24 : 0x80008000;
        }
        carrier_per_unit = turnsTo32(kCarrierTurnsPerSample * kSamplesPerUnit);
        carrier_per_line = turnsTo32(kCarrierTurnsPerLine);
        carrier_to_burst = carrierOffset(kBurstStartSample);
        carrier_to_picture = carrierOffset(kPictureStartSample);
    }
};

//===================================================================================
//===================================================================================
// Makes the samples of groups of six pixels. iq_units.S does exactly the same; this one is for the PC and for the test
// of the other. Returns the end of the samples.
inline uint32_t* makeUnits(const uint32_t* pixels, uint32_t* out, const uint32_t* pixels_end, const CarrierFactors* factors,
                           uint32_t carrier, uint32_t carrier_step, const BlockTable* blocks, SignalState* state)
{
    uint32_t phase = state->phase;
    uint32_t last = state->last;
    while (pixels != pixels_end)
    {
        const CarrierFactors& f = factors[carrier >> 24];
        carrier += carrier_step;
        // The colour of the middle pair of pixels is used for all three.
        const uint32_t u = ((pixels[1] >> 8) & 0xff) - 128;
        const uint32_t v = (pixels[1] >> 24) - 128;
        const uint32_t x01 = u * static_cast<uint32_t>(f.u) + v * static_cast<uint32_t>(f.v);
        const uint32_t x0 = x01 << 16;
        const uint32_t x2 = 0u - (x0 + x01);
        const uint32_t color[3] = {x01, x0 + (x2 >> 16), (x2 & 0xffff0000) + (x01 >> 16)};
        for (int pair = 0; pair < kWordsPerUnit; pair++)
        {
            const uint32_t turns = (pixels[pair] & 0x00ff00ff) * kBrightnessFactor + color[pair];
            for (int n = 0; n < 2; n++)
            {
                phase += n == 0 ? turns : turns >> 16;
                const uint32_t now = phase & 0xfc00;
                const Block& block = blocks->block[now >> 10][last >> 10];
                for (int k = 0; k < kSamplesPerPixel; k++)
                {
                    *out++ = block.sample[k];
                }
                last = now;
            }
        }
        pixels += kWordsPerUnit;
    }
    state->phase = phase;
    state->last = last;
    return out;
}

//===================================================================================
//===================================================================================
// Appends samples at the frequency of sync. Their number is that of whole pixels.
VTX_ALWAYS_INLINE uint32_t* makeSync(uint32_t* out, int samples, const SyncTable& sync, SignalState& state)
{
    uint32_t* const end = out + samples;
    uint32_t* const first_end = samples < kSyncSamples ? end : out + kSyncSamples;
    const uint32_t* from = sync.after(state.last >> 10);
    const auto copy = [&out, &from](const uint32_t* copy_end)
    {
        while (copy_end - out >= 6)
        {
            const uint32_t s0 = from[0];
            const uint32_t s1 = from[1];
            const uint32_t s2 = from[2];
            const uint32_t s3 = from[3];
            const uint32_t s4 = from[4];
            const uint32_t s5 = from[5];
            from += 6;
            out[0] = s0;
            out[1] = s1;
            out[2] = s2;
            out[3] = s3;
            out[4] = s4;
            out[5] = s5;
            out += 6;
        }
        while (out < copy_end)
        {
            *out++ = *from++;
        }
    };
    copy(first_end);
    if (out != end)
    {
        // The rest repeats that.
        from = out - kSyncPeriod;
        copy(end);
    }
    state.phase -= static_cast<uint32_t>(samples / kSamplesPerPixel * kSyncStepsPerPixel) << 10;
    state.last = state.phase & 0xfc00;
    return out;
}

//===================================================================================
//===================================================================================
// Appends black, which is one and the same sample.
VTX_ALWAYS_INLINE uint32_t* makeBlack(uint32_t* out, uint32_t* end, const BlockTable& blocks, const SignalState& state)
{
    const uint32_t phase = state.last >> 10;
    const uint32_t sample = blocks.block[phase][phase].sample[0];
    while (end - out >= 8)
    {
        out[0] = sample;
        out[1] = sample;
        out[2] = sample;
        out[3] = sample;
        out[4] = sample;
        out[5] = sample;
        out[6] = sample;
        out[7] = sample;
        out += 8;
    }
    while (out < end)
    {
        *out++ = sample;
    }
    return out;
}

//===================================================================================
//===================================================================================
// Makes a line of the frame. row is a row of the picture or null. units is makeUnits() or the same in assembler.
template <typename Units>
VTX_ALWAYS_INLINE void makeLine(uint32_t* line_samples, int line, const uint32_t* row, const SignalTables& tables,
                                                    const BlockTable& blocks, SignalState& state, Units&& units)
{
    const auto pulseSamples = [](Pulse pulse)
    {
        return pulse == Pulse::Line ? kSyncSamples : pulse == Pulse::Broad ? kBroadPulseSamples : kShortPulseSamples;
    };
    const Pulse first = pulseOfHalfLine(2 * line);
    const Pulse second = pulseOfHalfLine(2 * line + 1);
    uint32_t* out = makeSync(line_samples, pulseSamples(first), tables.sync, state);
    if (first == Pulse::Line)
    {
        const CarrierFactors* const factors = tables.carrier.factors[state.odd_line];
        out = makeBlack(out, line_samples + kBurstStartSample, blocks, state);
        out = units(tables.burst_pixels, out, tables.burst_pixels + kBurstUnits * kWordsPerUnit, factors,
                    state.carrier + tables.carrier_to_burst, tables.carrier_per_unit, &blocks, &state);
        if (row != nullptr)
        {
            out = makeBlack(out, line_samples + kPictureStartSample, blocks, state);
            // The phase goes through the table in 64 steps. Where the brightness is even, the steps come at regular
            // intervals, and at the same places in lines next to each other. So every line starts at a random place
            // between two steps, which made the error 0.36 instead of 0.44 % of white in a simulation.
            state.random = state.random * 1664525 + 1013904223;
            state.phase = state.last | state.random >> 22;
            out = units(row, out, row + kPictureUnits * kWordsPerUnit, factors, state.carrier + tables.carrier_to_picture,
                        tables.carrier_per_unit, &blocks, &state);
        }
    }
    if (second != Pulse::None)
    {
        out = makeBlack(out, line_samples + kLineSamples / 2, blocks, state);
        out = makeSync(out, pulseSamples(second), tables.sync, state);
    }
    makeBlack(out, line_samples + kLineSamples, blocks, state);
    state.carrier += tables.carrier_per_line;
    state.odd_line ^= 1;
}

} // namespace vtx
