#pragma once

#include <cstdint>

#include "camera.h"

namespace vtx
{

// A character in the list for osd_draw().
struct OsdItem
{
    uint16_t rows;      // where its rows begin in the table, in bytes
    uint16_t place;     // in the row of the picture, in bytes
};

//===================================================================================
//===================================================================================
// Text over the picture of the camera, 53x20 characters as on Walksnail goggles, in their font for Betaflight.
//
// The characters are drawn into the rows of the camera, after the camera has delivered them and before they are sent. So
// there is no picture memory for the text, and a character that changes is right in the next field. The two fields show
// different rows of a character, 14 each.
//
// There is little time in each line, so the drawing can stop after any character and go on later, some rows ahead of the
// one that is sent. What is not ready in time is left out of that row.
class Osd
{
public:
    static constexpr int kCols = 53;
    static constexpr int kRows = 20;
    // The rest of the font is the logo of Betaflight. There is no memory for it, so it is not shown.
    static constexpr int kCharacters = 160;

    void clear();
    void put(int row, int col, uint8_t character) { m_cells[row][col] = character; }
    void write(int row, int col, const char* text);

    // Before the first row of a field.
    void startField(int field);


    // Draws until the deadline. first is the first row of the picture that is not sent yet, last the last one the camera
    // has delivered for certain.
    void work(Camera& camera, int first, int last, uint32_t deadline);

    // Rows with missing characters.
    uint32_t missedRows() const { return m_missed_rows; }
    void resetMissedRows() { m_missed_rows = 0; }

    // Cycles for a full row of characters, for kItemCycles.
    static uint32_t measureRow(uint32_t* pixels);

private:
    static constexpr int kCharWidth = 12;       // tools/make_osd_font.py has made them so wide
    static constexpr int kCharRows = 14;        // in a field
    static constexpr int kLeft = (Camera::kWidth - kCols * kCharWidth) / 4 * 2;
    static constexpr int kTop = (kPictureRows - kRows * kCharRows) / 2;
    static_assert(kLeft >= 0 && kTop >= 0);
    // A character takes 16 cycles and one for each of its words, 18 on average with a full screen.
    static constexpr int kItemCycles = 21;
    // Around it: from the look at the clock through all this and osd_draw() to the end, some 140 instructions with a
    // single character. The margin of the caller comes on top.
    static constexpr int kStartCycles = 100;
    // For the characters of a row of text that are not empty. 53 of them took 857 cycles.
    static constexpr int kListCycles = 950;

    void makeList(int row);

    uint8_t m_cells[kRows][kCols] = {};
    OsdItem m_items[kCols + 1] = {};    // osd_draw() reads one more
    int m_count = 0;
    int m_list_row = -1;
    int m_row = 0;      // of the picture, the next to draw
    int m_item = 0;
    int m_field = 0;
    uint32_t m_missed_rows = 0;
};

//===================================================================================
//===================================================================================
// Contents for the prototype: what a flight controller might show in a flight that repeats, or a full screen of characters.
class OsdDemo
{
public:
    enum class Mode
    {
        Off,
        Flight,
        Full
    };

    void start(Osd& osd, Mode mode);
    Mode mode() const { return m_mode; }
    // Changes what moves. Once per frame, takes some microseconds.
    void update(Osd& osd, uint32_t frame);

private:
    static constexpr int kHorizonCols = 9;

    Mode m_mode = Mode::Off;
    int m_horizon_rows[kHorizonCols] = {};
};

} // namespace vtx
