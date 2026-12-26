// Makes the radio signal of the firmware on the PC, as a receiver of the ground station's Analog mode samples it.
// The output is a recording for tests/analog_stream/decoder_bench of esp32-cam-fpv.
//
// Usage: simulate <output> [frames] [signal to noise ratio in dB] [strength of the colour in %]

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <memory>
#include <random>
#include <vector>

#include "../main/color_test_picture.h"
#include "../main/iq_signal.h"
#include "../main/video_timing.h"

namespace
{

constexpr double kPi = 3.14159265358979323846;
// The receiver takes 5 million samples per second, every eighth of ours.
constexpr int kSamplesPerOutput = 8;
constexpr double kAmplitude = 700;
constexpr double kPlayerAmplitude = 150;
// The second antenna samples 175 ns later.
constexpr int kAntennaSkew = 7;

//===================================================================================
//===================================================================================
// Signed value of 10 bits.
double part10(uint32_t bits)
{
    return static_cast<double>(static_cast<int32_t>(bits << 22) >> 22);
}

} // namespace

//===================================================================================
//===================================================================================
int main(int argc, char** argv)
{
    if (argc < 2)
    {
        printf("simulate <output> [frames] [signal to noise ratio in dB] [strength of the colour in %%]\n");
        return 2;
    }
    const int frames = argc > 2 ? std::max(atoi(argv[2]), 1) : 25;
    const double snr = argc > 3 ? atof(argv[3]) : 30;
    const double strength = (argc > 4 ? atof(argv[4]) : 50) / 100;

    auto blocks = std::make_unique<vtx::BlockTable>();
    auto tables = std::make_unique<vtx::SignalTables>();
    vtx::buildBlockTable(*blocks, kPlayerAmplitude);
    tables->build(strength, *blocks);
    std::vector<uint32_t> memory(vtx::ColorTestPicture::kRows * vtx::ColorTestPicture::kWordsPerRow);
    vtx::ColorTestPicture picture;
    picture.draw(memory.data());

    vtx::SignalState state;
    std::vector<uint32_t> signal(static_cast<size_t>(frames) * vtx::kLinesPerFrame * vtx::kLineSamples);
    uint32_t* out = signal.data();
    for (int n = 0; n < frames * vtx::kLinesPerFrame; n++)
    {
        const int line = n % vtx::kLinesPerFrame;
        const int row = vtx::pictureRowOfLine(line);
        vtx::makeLine(out, line, row >= 0 ? picture.row(row) : nullptr, *tables, *blocks, state, vtx::makeUnits);
        out += vtx::kLineSamples;
    }

    std::mt19937 random(1);
    std::normal_distribution<double> noise(0, kAmplitude * std::pow(10, -snr / 20) / std::sqrt(2));
    const auto part = [&](double value)
    {
        return static_cast<uint64_t>(std::clamp<long>(std::lround(value + noise(random)), -2048, 2047) & 0xfff);
    };
    std::vector<uint64_t> output(signal.size() / kSamplesPerOutput);
    for (size_t n = 0; n < output.size(); n++)
    {
        for (int antenna = 0; antenna < 2; antenna++)
        {
            const size_t at = n * kSamplesPerOutput + static_cast<size_t>(antenna * kAntennaSkew);
            const double i = part10(signal[at]) / kPlayerAmplitude * kAmplitude;
            const double q = part10(signal[at] >> 10) / kPlayerAmplitude * kAmplitude;
            // The firmware tunes the radio to black, the receiver to its middle.
            const double angle = -2 * kPi * std::fmod(static_cast<double>(at) * vtx::kMiddleHz / vtx::kSampleRate, 1.0);
            output[n] |= (part(i * std::cos(angle) - q * std::sin(angle)) | part(i * std::sin(angle) + q * std::cos(angle)) << 12) << (24 * antenna);
        }
    }
    std::ofstream(argv[1], std::ios::binary).write(reinterpret_cast<const char*>(output.data()), static_cast<std::streamsize>(output.size() * 8));
    printf("%zu samples, middle %.0f kHz above black\n", output.size(), vtx::kMiddleHz / 1000);
    return 0;
}
