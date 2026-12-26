#pragma once

#include <array>
#include <cstdint>

#include "esp_private/gdma.h"
#include "hal/ahb_dma_ll.h"
#include "hal/dma_types.h"

#include "color_signal.h"
#include "video_timing.h"

namespace vtx
{

//===================================================================================
//===================================================================================
// The OV5640 on the pins of the ESP32-C5 air unit, as a source of rows: brightness, one byte per pixel, or YUYV.
//
// The clock of the camera comes from the crystal that also clocks the processor, and the sensor is set to exactly
// 50 pictures per second. So a picture of the camera lasts exactly as long as a field, and the gap between the
// pictures has to be found only once. In every gap the capture starts anew at the first row.
//
// The sensor stops its pixel clock between the rows and between the pictures, so the DMA writes nothing but
// pixels, one row per descriptor, round and round a ring of a few rows. The processor has no part in it.
class Camera
{
public:
    static constexpr int kGreyWidth = kPixelsPerLine;
    static constexpr int kColorWidth = kColorPixelsPerLine;
    static constexpr int kHeight = 288;
    // Has to divide the height: then a row of the picture has the same place in the ring in every picture.
    static constexpr int kRingRows = 32;
    static_assert(kHeight % kRingRows == 0);
    static constexpr uint32_t kFrameCycles = 20000 * kCyclesPerUs;

    struct Timing
    {
        bool found = false;
        int rows_before_gap = 0;    // rows between two long gaps
        int ring_row_in_gap = 0;    // kRingRows - 1 when the capture is aligned
        uint32_t frame_cycles = 0;
        uint32_t first_to_last_row = 0;
        uint32_t shortest_row = 0;
        uint32_t longest_row = 0;
    };

    bool init();

    // Changes between brightness and YUYV. The capture has to be aligned again afterwards.
    bool setColor(bool color);
    bool isColor() const { return m_color; }
    int width() const { return m_color ? kColorWidth : kGreyWidth; }

    // Starts the capture in the gap before a picture and returns the cycle at which its first row was complete.
    // Takes up to two pictures, with interrupts off.
    bool align(uint32_t& first_row_cycle);

    // From the first pixel clock to the end of the first row in the last align(): about 8700 cycles for brightness and
    // 7300 for YUYV. If it changes from start to start, the rows do not begin where they should.
    uint32_t firstRowCycles() const { return m_first_row_cycles; }

    // Moves the cut-out of the next picture for the first or the second field, whose lines lie between those of the first.
    // Only starts a write to the sensor, which takes 0.4 ms by itself. Works without interrupts.
    void moveForField(bool second_field);

    // Tells whether the sensor has accepted the last move.
    bool moveAccepted() const;

    // Back to the place for the first field. With interrupts on.
    bool resetMove();

    // Starts the capture anew for the next picture. Only in the gap between two pictures.
    void restartCapture();

    // Measures the pace of the rows of an aligned capture.
    Timing measure();

    // Copies the brightness of every second pixel of a picture.
    bool grab(uint8_t* out);

    // Place in the ring of the row the DMA has completed last.
    __attribute__((always_inline)) int lastRingRow()
    {
        const uint32_t address = ahb_dma_ll_rx_get_success_eof_desc_addr(&AHB_DMA, m_channel_id);
        return static_cast<int>((address - reinterpret_cast<uint32_t>(m_descriptors.data())) / sizeof(m_descriptors[0]));
    }

    __attribute__((always_inline)) const uint32_t* row(int row) const
    {
        return reinterpret_cast<const uint32_t*>(m_ring.data() + (row % kRingRows) * m_row_bytes);
    }

    // For drawing into a row that is complete and not sent yet.
    __attribute__((always_inline)) uint32_t* writableRow(int row)
    {
        return reinterpret_cast<uint32_t*>(m_ring.data() + (row % kRingRows) * m_row_bytes);
    }

    bool writeRegister(uint16_t address, uint8_t value);

    // Returns the value of a register of the sensor, or -1.
    int readRegister(uint16_t address);

private:
    bool initSensor();
    bool initCapture();
    void fillDescriptors();
    bool waitForGap(uint32_t quiet_cycles, uint32_t timeout_cycles);

    bool writeRegister16(uint16_t address, uint16_t value);

    // fm_play_color() loads up to 32 bytes behind a row.
    static constexpr int kMaxRowBytes = 2 * kColorWidth;
    static_assert(kMaxRowBytes >= kGreyWidth);
    alignas(4) std::array<uint8_t, kRingRows * kMaxRowBytes + 32> m_ring;
    alignas(4) std::array<dma_descriptor_align4_t, kRingRows> m_descriptors;
    gdma_channel_handle_t m_channel = nullptr;
    int m_channel_id = 0;
    int m_row_bytes = 0;
    uint32_t m_first_row_cycles = 0;
    bool m_color = false;
};

} // namespace vtx
