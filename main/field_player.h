#pragma once

#include <cstdint>

#include "camera.h"
#include "color_test_picture.h"
#include "iq_radio.h"
#include "osd.h"

namespace vtx
{

struct PlayStats
{
    uint32_t fields = 0;
    uint32_t late_banks = 0;        // the player changed to a bank too late, which breaks the signal
    uint32_t max_late_cycles = 0;
    uint32_t max_bank_cycles = 0;   // longest time for the three lines of a bank
    uint64_t busy_cycles = 0;
    uint32_t banks = 0;
    uint32_t camera_errors = 0;     // fields in which the camera was not where it should be
    uint32_t max_restart_cycles = 0;
    uint32_t move_errors = 0;       // moves of the cut-out the sensor has not accepted
};

struct PictureSource
{
    Camera* camera = nullptr;                   // or null
    const ColorTestPicture* test = nullptr;
    bool interlace = true;                      // moves the cut-out of the camera for the second field
    // Text over the picture of the camera. Both or none.
    Osd* osd = nullptr;
    OsdDemo* osd_demo = nullptr;
};

// Fills the tables in both banks. The player must not run.
void buildTables(double strength, int amplitude);

// Measures the cycles per pixel of iq_make_units() and compares its samples with those of makeUnits().
double measureUnits(const uint32_t* pixels, bool& equal);

// Sends the picture until the console has input. Interrupts are off meanwhile. Returns false at once if the camera does not
// deliver pictures.
bool playUntilInput(IqRadio& radio, PictureSource source, PlayStats& stats);

} // namespace vtx
