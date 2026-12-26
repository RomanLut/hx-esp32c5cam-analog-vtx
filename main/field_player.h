#pragma once

#include <cstdint>

#include "camera.h"
#include "color_test_picture.h"
#include "fm_radio.h"
#include "osd.h"
#include "test_picture.h"
#include "video_timing.h"

namespace vtx
{

struct PlayStats
{
    uint32_t fields = 0;
    uint32_t late_lines = 0;       // lines that started more than 1 us too late
    uint32_t max_late_cycles = 0;
    uint32_t camera_errors = 0;    // fields after which the camera was not where it should be
    uint32_t max_restart_cycles = 0;    // longest restart of the capture between two fields
    uint32_t move_errors = 0;           // moves of the cut-out that the sensor did not accept
};

// What to send: the camera, or else one of the test pictures. In colour with the tables for it; the camera has to be set
// to the same.
struct PictureSource
{
    TestPicture* test = nullptr;
    Camera* camera = nullptr;
    const ColorTestPicture* color_test = nullptr;
    const ColorTables* color = nullptr;
    // Both fields show different rows of the camera, 572 together, instead of the same 286.
    bool interlace = true;
    // Text over the picture of the camera, only in colour. Both or none.
    Osd* osd = nullptr;
    OsdDemo* osd_demo = nullptr;
};

// Sends the picture of the camera, or the test picture without one, until a byte arrives on the console. Interrupts are
// off all the time.
void playUntilInput(FmRadio& radio, PictureSource source, const Levels& levels, uint32_t& field, PlayStats& stats);

} // namespace vtx
