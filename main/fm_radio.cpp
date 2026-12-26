#include "fm_radio.h"

#include <cmath>
#include <cstdlib>

#include "esp_cpu.h"
#include "esp_phy_cert_test.h"
#include "freertos/FreeRTOS.h"

namespace vtx
{
namespace
{

// Registers of the tone generator, not in Espressif's manual. Their meaning was found by the author of
// https://github.com/zerowidth/c5-bench-vtx (NOTES.md there):
// bits 9:0 are the upper 10 of 12 bits of the frequency, signed, bits 17:10 the strength of the tone.
constexpr uint32_t kToneReg = 0x600a041c;
constexpr uint32_t kFrequencyMask = 0x3ff;
// Bits 1:0 are the lower two bits of the frequency.
constexpr uint32_t kToneLowReg = 0x600a0428;
constexpr float kKhzPerStep = 154.0f;

//===================================================================================
//===================================================================================
// Returns the 5 GHz Wi-Fi channel next to a frequency: the PHY only tunes to these.
int nearestChannel(int mhz)
{
    static constexpr int kChannels[] = {36, 40, 44, 48, 52, 56, 60, 64, 100, 104, 108, 112, 116, 120, 124, 128,
                                        132, 136, 140, 144, 149, 153, 157, 161, 165, 169, 173, 177};
    int best = kChannels[0];
    for (const int channel : kChannels)
    {
        if (std::abs(5000 + 5 * channel - mhz) < std::abs(5000 + 5 * best - mhz))
        {
            best = channel;
        }
    }
    return best;
}

} // namespace

//===================================================================================
//===================================================================================
// Returns the register that takes the frequency.
volatile uint32_t* FmRadio::reg()
{
    return reinterpret_cast<volatile uint32_t*>(kToneReg);
}

//===================================================================================
//===================================================================================
// Powers the radio up in the PHY library's test mode, without the Wi-Fi driver. Sends nothing yet.
void FmRadio::init()
{
    esp_wifi_power_domain_on();
    esp_phy_rftest_config(1);
    esp_phy_rftest_init();
}

//===================================================================================
//===================================================================================
// Tunes to the nearest Wi-Fi channel and starts the carrier there.
void FmRadio::start(int mhz, int backoff)
{
    stop();
    m_channel = nearestChannel(mhz);
    m_backoff = backoff;
    m_offset_steps = static_cast<int>(std::lround((mhz - (5000 + 5 * m_channel)) * 1000 / kKhzPerStep));
    esp_phy_wifi_tx_tone(1, m_channel, m_backoff);
}

//===================================================================================
//===================================================================================
// Stops the carrier.
void FmRadio::stop()
{
    if (m_channel != 0)
    {
        esp_phy_wifi_tx_tone(0, m_channel, m_backoff);
        m_channel = 0;
    }
}

//===================================================================================
//===================================================================================
// Remembers the registers as the PHY library left them.
void FmRadio::beginModulation()
{
    volatile uint32_t* low = reinterpret_cast<volatile uint32_t*>(kToneLowReg);
    m_saved_reg = *reg();
    m_saved_low = *low;
    m_high_bits = m_saved_reg & ~kFrequencyMask;
    *low = m_saved_low & ~3u;
}

//===================================================================================
//===================================================================================
// Gives the registers back, so that the PHY library can stop its tone.
void FmRadio::endModulation()
{
    *reg() = m_saved_reg;
    *reinterpret_cast<volatile uint32_t*>(kToneLowReg) = m_saved_low;
}

//===================================================================================
//===================================================================================
// Measures how long the pixels of one line take. Writes the register's own strength bits, so nothing is sent.
uint32_t FmRadio::measureLineCycles()
{
    alignas(4) static uint8_t s_pixels[kPixelsPerLine];
    const uint32_t saved = *reg();
    constexpr int kLines = 20;
    portDISABLE_INTERRUPTS();
    const uint32_t start = esp_cpu_get_cycle_count();
    for (int i = 0; i < kLines; i++)
    {
        fm_play_groups(reinterpret_cast<const uint32_t*>(s_pixels), kGroupsPerLine, reg(), saved & ~kFrequencyMask, 0);
    }
    const uint32_t end = esp_cpu_get_cycle_count();
    portENABLE_INTERRUPTS();
    *reg() = saved;
    return (end - start) / kLines;
}

//===================================================================================
//===================================================================================
// Measures the time of a group from two lengths, so that the start and the end of the function do not count.
double FmRadio::measureColorGroupCycles(const ColorTables& tables)
{
    // Black pixels for the longest line, and what the loop loads ahead.
    static uint32_t s_pixels[(kColorGroupsPerLine + 3) * kColorBytesPerGroup / 4];
    const uint32_t saved = *reg();
    constexpr int kShort = 5;
    const auto run = [&](int groups)
    {
        const uint32_t start = esp_cpu_get_cycle_count() + 500;
        fm_play_color(s_pixels, tables.picture[0], reg(), saved & ~kFrequencyMask, 0, tables.wave,
                      s_pixels + groups * kColorBytesPerGroup / 4, start);
        return esp_cpu_get_cycle_count() - start;
    };
    portDISABLE_INTERRUPTS();
    run(kShort);    // fills the cache for the code around the function
    uint32_t cycles = 0;
    constexpr int kRounds = 20;
    for (int n = 0; n < kRounds; n++)
    {
        const uint32_t few = run(kShort);
        cycles += run(kColorGroupsPerLine) - few;
    }
    portENABLE_INTERRUPTS();
    *reg() = saved;
    return static_cast<double>(cycles) / kRounds / (kColorGroupsPerLine - kShort);
}

} // namespace vtx
