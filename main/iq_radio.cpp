#include "iq_radio.h"

#include <cmath>
#include <cstdio>
#include <cstring>

#include "esp_attr.h"
#include "esp_cpu.h"
#include "esp_phy_cert_test.h"
#include "freertos/FreeRTOS.h"
#include "heap_memory_layout.h"

// The banks are not for the heap.
SOC_RESERVE_MEMORY_REGION(0x40820000, 0x40840000, player_bank1);
SOC_RESERVE_MEMORY_REGION(0x40840000, 0x4085f4f8, player_bank2);

extern "C"
{
extern uint8_t phy_param[];
void phy_stop_tx_tone(int);
extern uint8_t _vtx_library1_start[];
extern uint8_t _vtx_library1_end[];
extern uint8_t _vtx_library2_start[];
extern uint8_t _vtx_library2_end[];
extern uint8_t _vtx_library3_start[];
extern uint8_t _vtx_library3_end[];
}

namespace vtx
{
namespace
{

// Registers of the player, not in Espressif's manual. What they mean was found by the authors of ESPIQ and zsdr.
constexpr uint32_t kScaleReg = 0x600a0c04;      // bits 23:16 and 15:8, for I and Q
constexpr uint32_t kModeReg = 0x600a9008;       // bits 24:17, 3 = play
constexpr uint32_t kRunBit = 0x80000000;
constexpr uint32_t kLoopBit = 0x80000;
constexpr uint32_t kDoneBit = 0x40000;
constexpr uint32_t kHalfRateBit = 0x20000;      // 40 instead of 80 million samples per second
constexpr uint32_t kModemClockReg = 0x600a9c14;
constexpr uint32_t kMacClockBit = 1u << 9;

inline volatile uint32_t& reg(uint32_t address)
{
    return *reinterpret_cast<volatile uint32_t*>(address);
}

} // namespace

//===================================================================================
//===================================================================================
// Powers the radio up in the PHY library's test mode, without the Wi-Fi driver. Sends nothing yet.
void IqRadio::init()
{
    // The start code clears only the variables in the usual place.
    giveBank(-1);
    memset(_vtx_library1_start, 0, static_cast<size_t>(_vtx_library1_end - _vtx_library1_start));
    memset(_vtx_library2_start, 0, static_cast<size_t>(_vtx_library2_end - _vtx_library2_start));
    memset(_vtx_library3_start, 0, static_cast<size_t>(_vtx_library3_end - _vtx_library3_start));
    esp_wifi_power_domain_on();
    esp_phy_rftest_config(1);
    esp_phy_rftest_init();
    // With the clock of the Wi-Fi MAC running, single accesses of other DMA channels get lost, says ESPIQ.
    reg(kModemClockReg) = reg(kModemClockReg) & ~kMacClockBit;
}

//===================================================================================
//===================================================================================
// The library starts a tone, and stopping only the tone leaves the transmitter on, fed by the player.
void IqRadio::start(double mhz)
{
    stop();
    m_mhz = static_cast<int>(std::lround(mhz));
    // Offset of the frequency in kHz. The library adds it whenever it tunes.
    const int16_t offset = static_cast<int16_t>(std::lround((mhz - m_mhz) * 1000));
    memcpy(phy_param + 30, &offset, sizeof(offset));
    esp_phy_test_start_stop(3);
    esp_phy_tx_contin_en(true);
    // The last number is the backoff of the tone. It has no effect on the player.
    esp_phy_wifi_tx_tone(1, static_cast<uint32_t>(m_mhz), 60);
    phy_stop_tx_tone(1);
    m_saved_scale = reg(kScaleReg);
    m_saved_mode = reg(kModeReg);
}

//===================================================================================
//===================================================================================
void IqRadio::stop()
{
    if (m_mhz != 0)
    {
        halt();
        reg(kScaleReg) = m_saved_scale;
        reg(kModeReg) = m_saved_mode;
        esp_phy_wifi_tx_tone(0, static_cast<uint32_t>(m_mhz), 60);
        esp_phy_tx_contin_en(false);
        esp_phy_test_start_stop(0);
        m_mhz = 0;
    }
}

//===================================================================================
//===================================================================================
void IqRadio::prepare(uint32_t samples)
{
    constexpr uint32_t kScale = 15;
    reg(kScaleReg) = (reg(kScaleReg) & ~0x00ffff00u) | kScale << 16 | kScale << 8;
    reg(kModeReg) = (reg(kModeReg) & ~0x01fe0000u) | 3u << 17;
    reg(kPlayerReg) = 0;
    m_run = samples | kLoopBit | kHalfRateBit | kRunBit;
}

//===================================================================================
//===================================================================================
// Ends the playing. The processor gets both banks back.
IRAM_ATTR void IqRadio::halt()
{
    reg(kPlayerReg) = 0;
    giveBank(-1);
}

//===================================================================================
//===================================================================================
IRAM_ATTR uint32_t IqRadio::measurePlayer(uint32_t samples)
{
    prepare(samples);
    portDISABLE_INTERRUPTS();
    giveBank(0);
    const uint32_t begin = esp_cpu_get_cycle_count();
    reg(kPlayerReg) = m_run & ~kLoopBit;
    uint32_t cycles;
    bool done;
    do
    {
        done = (reg(kPlayerReg) & kDoneBit) != 0;
        cycles = esp_cpu_get_cycle_count() - begin;
    } while (!done && cycles < 1000000);
    halt();
    portENABLE_INTERRUPTS();
    return done ? cycles : 0;
}

} // namespace vtx
