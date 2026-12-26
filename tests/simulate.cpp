// Makes the radio signal of the firmware on the PC, as a receiver of the ground station's Analog mode samples it.
// The output is a recording for tests/analog_stream/decoder_bench of esp32-cam-fpv.
//
// Usage: simulate <output> [frames] [signal to noise ratio in dB] [color or grey] [clock error in ppm] [antenna skew in ns]

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <memory>
#include <random>
#include <string>
#include <vector>

#include "../main/color_signal.h"
#include "../main/color_test_picture.h"
#include "../main/test_picture.h"
#include "../main/video_timing.h"

namespace
{

constexpr double kPi = 3.14159265358979323846;
constexpr double kKhzPerStep = 154.0;
constexpr double kSampleRate = 5e6;
// The last pixel of a group waits for the next eight words.
constexpr int kLastPixelCycles = 34;

//===================================================================================
//===================================================================================
// The phase of the FM signal over time, from the frequency steps the firmware writes.
class Signal
{
public:
    void write(double cycles, int step)
    {
        if (!m_times.empty())
        {
            m_phase += (cycles - m_times.back()) / (vtx::kCyclesPerUs * 1e6) * m_steps.back() * kKhzPerStep * 1e3;
        }
        m_times.push_back(cycles);
        m_steps.push_back(step);
        m_turns.push_back(m_phase);
    }

    // Phase in turns. The times must not go back by more than a little between calls.
    double turnsAt(double cycles, size_t& hint) const
    {
        while (hint > 0 && m_times[hint] > cycles)
        {
            hint--;
        }
        while (hint + 1 < m_times.size() && m_times[hint + 1] <= cycles)
        {
            hint++;
        }
        return m_turns[hint] + (cycles - m_times[hint]) / (vtx::kCyclesPerUs * 1e6) * m_steps[hint] * kKhzPerStep * 1e3;
    }

private:
    std::vector<double> m_times;
    std::vector<int> m_steps;
    std::vector<double> m_turns;
    double m_phase = 0;
};

//===================================================================================
//===================================================================================
// Writes groups of colour pixels as fm_play_color.S does.
void addColorGroups(Signal& signal, const uint8_t* pixels, const vtx::ColorGroup* factors, int groups, int32_t wave, int black, double at)
{
    for (int group = 0; group < groups; group++)
    {
        int steps[vtx::kColorPixelsPerGroup];
        vtx::colorGroupSteps(pixels + group * vtx::kColorBytesPerGroup, factors[group], wave, black, steps);
        for (int n = 0; n < vtx::kColorPixelsPerGroup; n++)
        {
            signal.write(at + group * vtx::kColorGroupCycles + n * vtx::kColorPixelCycles, steps[n]);
        }
    }
    signal.write(at + groups * vtx::kColorGroupCycles, black);
}

//===================================================================================
//===================================================================================
// Writes one frame in the same order as playFrame() in the firmware.
void addFrame(Signal& signal, vtx::TestPicture& picture, const vtx::Levels& levels, double start, uint32_t field,
              const vtx::ColorTables* color, const vtx::ColorTestPicture& color_picture)
{
    for (int line = 0; line < vtx::kLinesPerFrame; line++)
    {
        if (line == 12 || line == 325)
        {
            picture.update(field + (line == 325 ? 1 : 0));
        }
        const double at = start + static_cast<double>(line) * vtx::kLineCycles;
        const vtx::Pulse first = vtx::pulseOfHalfLine(2 * line);
        const vtx::Pulse second = vtx::pulseOfHalfLine(2 * line + 1);
        signal.write(at, levels.sync);
        if (first == vtx::Pulse::Line)
        {
            signal.write(at + vtx::kSyncCycles, levels.black);
            const int phase = vtx::colorTableOfLine(field / 2 % vtx::kColorFramesPerRound * vtx::kLinesPerFrame + static_cast<uint32_t>(line));
            if (color != nullptr)
            {
                addColorGroups(signal, color->burst_pixels, color->burst[phase], vtx::kColorBurstGroups, color->wave, levels.black,
                               at + vtx::kColorBurstStartCycles);
            }
            if (vtx::pictureRowOfLine(line) >= 0 && color != nullptr)
            {
                addColorGroups(signal, reinterpret_cast<const uint8_t*>(color_picture.row(vtx::pictureRowOfLine(line))), color->picture[phase],
                               vtx::kColorGroupsPerLine, color->wave, levels.black, at + vtx::kPictureStartCycles);
            }
            else if (vtx::pictureRowOfLine(line) >= 0)
            {
                const uint8_t* row = reinterpret_cast<const uint8_t*>(picture.row(vtx::pictureRowOfLine(line)));
                double t = at + vtx::kPictureStartCycles;
                for (int x = 0; x < vtx::kPixelsPerLine; x++)
                {
                    signal.write(t, levels.black + (row[x] >> vtx::kBrightnessShift));
                    t += x % vtx::kPixelsPerGroup == vtx::kPixelsPerGroup - 1 ? kLastPixelCycles : vtx::kStoreCycles;
                }
                signal.write(t, levels.black);
            }
        }
        else
        {
            signal.write(at + (first == vtx::Pulse::Broad ? vtx::kBroadPulseCycles : vtx::kShortPulseCycles), levels.black);
        }
        if (second == vtx::Pulse::None)
        {
            continue;
        }
        signal.write(at + vtx::kHalfLineCycles, levels.sync);
        signal.write(at + vtx::kHalfLineCycles + (second == vtx::Pulse::Broad ? vtx::kBroadPulseCycles : vtx::kShortPulseCycles), levels.black);
    }
}

} // namespace

//===================================================================================
//===================================================================================
int main(int argc, char** argv)
{
    if (argc < 2)
    {
        printf("simulate <output> [frames] [signal to noise ratio in dB] [color or grey] [clock error in ppm] [antenna skew in ns]\n");
        return 2;
    }
    const int frames = argc > 2 ? atoi(argv[2]) : 25;
    const double snr = argc > 3 ? atof(argv[3]) : 30;

    const double antenna_skew = (argc > 6 ? atof(argv[6]) : 175) * 1e-9;

    Signal signal;
    auto picture = std::make_unique<vtx::TestPicture>();
    auto color_picture = std::make_unique<vtx::ColorTestPicture>();
    auto color = std::make_unique<vtx::ColorTables>();
    color->build(vtx::kColorPixelCycles, vtx::kColorGroupCycles, 1);
    constexpr double kFrameCycles = static_cast<double>(vtx::kLinesPerFrame) * vtx::kLineCycles;
    for (int frame = 0; frame < frames; frame++)
    {
        addFrame(signal, *picture, vtx::Levels{}, frame * kFrameCycles, static_cast<uint32_t>(2 * frame),
                 argc > 4 && std::string(argv[4]) == "color" ? color.get() : nullptr, *color_picture);
    }

    constexpr double kAmplitude = 700;
    std::mt19937 random(1);
    std::normal_distribution<double> noise(0, kAmplitude * std::pow(10, -snr / 20) / std::sqrt(2));
    const auto part = [&](double value)
    {
        return static_cast<uint64_t>(std::clamp<long>(std::lround(value + noise(random)), -2048, 2047) & 0xfff);
    };
    const double cycles_per_second = vtx::kCyclesPerUs * 1e6 * (1 + (argc > 5 ? atof(argv[5]) : 0) * 1e-6);
    const size_t samples = static_cast<size_t>((frames * kFrameCycles / cycles_per_second - 1e-6) * kSampleRate);
    std::vector<uint64_t> out(samples);
    size_t hint[2] = {};
    for (size_t n = 0; n < samples; n++)
    {
        for (int antenna = 0; antenna < 2; antenna++)
        {
            const double seconds = static_cast<double>(n) / kSampleRate + antenna * antenna_skew;
            const double angle = 2 * kPi * signal.turnsAt(seconds * cycles_per_second, hint[antenna]);
            out[n] |= (part(kAmplitude * std::cos(angle)) | part(kAmplitude * std::sin(angle)) << 12) << (24 * antenna);
        }
    }
    std::ofstream(argv[1], std::ios::binary).write(reinterpret_cast<const char*>(out.data()), static_cast<std::streamsize>(out.size() * 8));
    printf("%zu samples, %.2f frames/s\n", samples, cycles_per_second / kFrameCycles);
    return 0;
}
