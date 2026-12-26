#pragma once

#include <cstdint>

#include "iq_signal.h"

namespace vtx
{

// The two memory banks the player can read. While the player has a bank, the processor reads garbage from all of it. The
// player only reads the upper half of a bank, always at the same place in the one that is its own at the moment.
//
// Each bank holds the half of the samples that the processor writes while it has the bank, and copies of all tables it
// needs for that:
//   lower half: BlockTable
//   upper half: samples, then SignalTables or buffers of the test library, which iq_memory.ld puts there
//
// The end of bank 2 from 0x4085f4f8 on belongs to the ROM and must not be written.
struct Bank
{
    uintptr_t blocks;
    uintptr_t samples;
    uintptr_t tables;
    uint32_t owner;     // value of the owner register that gives the bank to the player
};

// iq_memory.ld has the addresses of the buffers of the library.
constexpr Bank kBanks[2] = {{0x40820000, 0x40830000, 0x4083d800, 0x10200}, {0x40840000, 0x40850000, 0x40854200, 0x10400}};

// The samples go round a ring of six lines, three in each bank.
constexpr int kLinesPerBank = 3;
constexpr int kBankSamples = kLinesPerBank * kLineSamples;
constexpr int kRingSamples = 2 * kBankSamples;
// Behind its own half each bank has the start of the other half once more. The player changes the bank while it plays that.
constexpr int kOverlapSamples = kShortPulseSamples;

static_assert(sizeof(BlockTable) == 0x10000);
static_assert(kBanks[0].samples + (kBankSamples + kOverlapSamples) * 4 <= 0x40837c00);
static_assert(kBanks[0].tables + sizeof(SignalTables) <= 0x40840000);
static_assert(kBanks[1].samples + kOverlapSamples * 4 <= 0x40850200);
static_assert(kBanks[1].tables + sizeof(SignalTables) <= 0x40855c00);
static_assert(kBanks[1].samples + kRingSamples * 4 <= 0x4085f4f8);

//===================================================================================
//===================================================================================
// The radio with its sample player: 40 million I/Q samples per second from memory, without the processor.
class IqRadio
{
public:
    static constexpr int kMinMhz = 5180;
    static constexpr int kMaxMhz = 5900;
    // Above about 150 of 511 the transmitter is not linear any more. FM has a constant amplitude, so that does little harm.
    static constexpr int kMaxAmplitude = 500;

    void init();
    // Tunes and powers the transmitter up. It sends no more than the rest of the carrier until the player runs.
    void start(double mhz);
    void stop();
    bool isOn() const { return m_mhz != 0; }

    // Gives a bank to the player: 0 or 1, or -1 for none.
    __attribute__((always_inline)) static void giveBank(int bank)
    {
        *reinterpret_cast<volatile uint32_t*>(0x60095004) = bank < 0 ? 0 : kBanks[bank].owner;
    }

    // Prepares the player, which then only needs run().
    void prepare(uint32_t samples);
    __attribute__((always_inline)) void run() const
    {
        *reinterpret_cast<volatile uint32_t*>(kPlayerReg) = m_run;
    }
    void halt();

    // Cycles from run() until the player has played a number of samples, or 0 if it does not finish.
    uint32_t measurePlayer(uint32_t samples);

private:
    static constexpr uint32_t kPlayerReg = 0x600a900c;

    int m_mhz = 0;
    uint32_t m_run = 0;
    uint32_t m_saved_scale = 0;
    uint32_t m_saved_mode = 0;
};

} // namespace vtx
