#pragma once

#include <cstdint>

#include "color_signal.h"
#include "video_timing.h"

extern "C" void fm_play_groups(const uint32_t* pixels, uint32_t groups, volatile uint32_t* reg, uint32_t high_bits, int32_t black);
extern "C" void fm_play_color(const uint32_t* pixels, const vtx::ColorGroup* factors, volatile uint32_t* reg, uint32_t high_bits,
                              int32_t black, int32_t wave, const uint32_t* pixels_end, uint32_t start_cycle);

namespace vtx
{

//===================================================================================
//===================================================================================
// The radio as a frequency modulator: the PHY library's carrier test sends a tone, and its tone generator takes
// a new frequency with every write to one register. The generator keeps the phase by itself.
class FmRadio
{
public:
    static constexpr int kMinMhz = 5180;
    static constexpr int kMaxMhz = 5900;
    static constexpr int kMaxBackoff = 80;

    void init();
    // Starts the carrier. The backoff is in steps of 0.25 dB from full power.
    void start(int mhz, int backoff);
    void stop();
    bool isOn() const { return m_channel != 0; }

    // Between these two calls the frequency follows write() and play().
    void beginModulation();
    void endModulation();

    // Bits of the register above the frequency, which hold the strength of the tone.
    uint32_t highBits() const { return m_high_bits; }
    // Steps between the Wi-Fi channel the PHY is tuned to and the wanted frequency.
    int offsetSteps() const { return m_offset_steps; }
    static volatile uint32_t* reg();

    // Cycles of one picture line, measured with the carrier off.
    static uint32_t measureLineCycles();
    // Cycles of one group of colour pixels, measured with the carrier off.
    static double measureColorGroupCycles(const ColorTables& tables);

private:
    int m_channel = 0;
    int m_backoff = 0;
    int m_offset_steps = 0;
    uint32_t m_high_bits = 0;
    uint32_t m_saved_reg = 0;
    uint32_t m_saved_low = 0;
};

} // namespace vtx
