#include "camera.h"

#include <cstdio>

#include "driver/gpio.h"
#include "driver/i2c_master.h"
#include "driver/ledc.h"
#include "esp_log.h"
#include "esp_cpu.h"
#include "esp_private/periph_ctrl.h"
#include "esp_rom_gpio.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "hal/gpio_ll.h"
#include "hal/i2c_ll.h"
#include "hal/parlio_ll.h"
#include "soc/parlio_periph.h"

#include "ov5640_registers.h"

namespace vtx
{
namespace
{

// Pins of the ESP32-C5 air unit (components/air/main.h of esp32-cam-fpv). VSYNC and HREF are not connected.
constexpr gpio_num_t kXclkPin = GPIO_NUM_27;
constexpr gpio_num_t kSdaPin = GPIO_NUM_5;
constexpr gpio_num_t kSclPin = GPIO_NUM_4;
constexpr gpio_num_t kPclkPin = GPIO_NUM_1;
constexpr gpio_num_t kDataPins[8] = {GPIO_NUM_7, GPIO_NUM_9, GPIO_NUM_10, GPIO_NUM_8, GPIO_NUM_6, GPIO_NUM_0, GPIO_NUM_3, GPIO_NUM_2};

// 24 MHz x 33 / 10 = 79.2 MHz system clock. 2112 clocks per line and 750 lines make exactly 50 pictures per second.
// The oscillator of the PLL runs at 792 MHz, its limit is 800. With lines shorter than 2060 the colours of every
// second picture were wrong in esp32-cam-fpv.
//
// Reading every fourth pair of rows (0x3815 = 0x71) to halve the clock does not work: the sensor then delivers one row
// in two line times, 180 instead of 360, and some of them start late and lose pixels.
constexpr uint32_t kXclkHz = 24000000;
constexpr uint8_t kPllMultiplier = 33;
constexpr uint32_t kSysClockHz = kXclkHz / 10 * kPllMultiplier;
constexpr uint16_t kLineClocks = 2112;
constexpr uint16_t kFrameLines = 750;
static_assert(kSysClockHz == 50u * kLineClocks * kFrameLines);
// 19.8 MHz for brightness. For YUYV the divider 3 should give 26.4 MHz, but a row of 1224 bytes, 612 pixels, left in about 30 us,
// so the clock really is about 40 MHz. The rows come every 53 or 107 us.
constexpr uint8_t kGreyPclkDivider = 4;
constexpr uint8_t kColorPclkDivider = 3;

// Between two rows of a picture the pixel clock rests for less than this, between two pictures for longer.
constexpr uint32_t kGapCycles = 200 * kCyclesPerUs;

// Rows of the array the window starts at and ends with, and the border above and below that the scaler does not get.
//
// For the second field the border is one row wider, which moves the cut-out down by 0.4 lines of a field (0.46 measured;
// half a line would be ideal). The window ends four rows of the array, two after the binning, later, so the cut-out stays
// 720 rows high. Moving the start of the window as well does not work: whenever it changes between two pictures, the
// sensor moves the picture by one more row.
constexpr uint16_t kFirstArrayRow = 240;
constexpr uint16_t kLastArrayRow = 1711;
constexpr uint16_t kBorderRows = 8;
// Writing this plus the number of a group to 0x3212 takes over the registers of the group, all in the same picture
// (data sheet, 2.6).
constexpr uint16_t kGroupAccess = 0x3212;
constexpr uint8_t kGroupLaunch = 0xa0;

constexpr i2c_port_t kI2cPort = I2C_NUM_0;
constexpr uint16_t kSensorAddress = 0x3c;

i2c_master_dev_handle_t s_sensor = nullptr;

} // namespace

//===================================================================================
//===================================================================================
bool Camera::writeRegister(uint16_t address, uint8_t value)
{
    const uint8_t bytes[3] = {static_cast<uint8_t>(address >> 8), static_cast<uint8_t>(address), value};
    return i2c_master_transmit(s_sensor, bytes, sizeof(bytes), 100) == ESP_OK;
}

//===================================================================================
//===================================================================================
bool Camera::writeRegister16(uint16_t address, uint16_t value)
{
    return writeRegister(address, static_cast<uint8_t>(value >> 8)) && writeRegister(address + 1, static_cast<uint8_t>(value));
}

//===================================================================================
//===================================================================================
// Returns the value of a register of the sensor, or -1.
int Camera::readRegister(uint16_t address)
{
    const uint8_t bytes[2] = {static_cast<uint8_t>(address >> 8), static_cast<uint8_t>(address)};
    uint8_t value = 0;
    return i2c_master_transmit_receive(s_sensor, bytes, sizeof(bytes), &value, 1, 100) == ESP_OK ? value : -1;
}

//===================================================================================
//===================================================================================
// Starts the clock of the camera, finds the sensor, sets it up and prepares the capture.
bool Camera::init()
{
    // From the crystal: 48 MHz / 2 is exact. The automatic choice may take 80 MHz with a fraction, which jitters.
    ledc_timer_config_t timer = {};
    timer.speed_mode = LEDC_LOW_SPEED_MODE;
    timer.duty_resolution = LEDC_TIMER_1_BIT;
    timer.timer_num = LEDC_TIMER_0;
    timer.freq_hz = kXclkHz;
    timer.clk_cfg = LEDC_USE_XTAL_CLK;
    ledc_channel_config_t channel = {};
    channel.gpio_num = kXclkPin;
    channel.speed_mode = LEDC_LOW_SPEED_MODE;
    channel.channel = LEDC_CHANNEL_0;
    channel.timer_sel = LEDC_TIMER_0;
    channel.duty = 1;
    if (ledc_timer_config(&timer) != ESP_OK || ledc_channel_config(&channel) != ESP_OK)
    {
        printf("camera: no clock\n");
        return false;
    }

    i2c_master_bus_config_t bus_config = {};
    bus_config.i2c_port = kI2cPort;
    bus_config.sda_io_num = kSdaPin;
    bus_config.scl_io_num = kSclPin;
    bus_config.clk_source = I2C_CLK_SRC_DEFAULT;
    bus_config.glitch_ignore_cnt = 7;
    bus_config.flags.enable_internal_pullup = true;
    i2c_master_bus_handle_t bus = nullptr;
    i2c_device_config_t device = {};
    device.dev_addr_length = I2C_ADDR_BIT_LEN_7;
    device.device_address = kSensorAddress;
    device.scl_speed_hz = 100000;
    if (i2c_new_master_bus(&bus_config, &bus) != ESP_OK || i2c_master_bus_add_device(bus, &device, &s_sensor) != ESP_OK)
    {
        printf("camera: no I2C bus\n");
        return false;
    }
    // The sensor keeps its power when the processor starts again. If that happened within a transfer, it still waits for
    // the rest of it, and the first answer would be shifted by some bits (chip ID 0x1840). This ends the transfer.
    // It sets the pins up again and then warns about its own use of them.
    esp_log_level_set("i2c.common", ESP_LOG_ERROR);
    i2c_master_bus_reset(bus);
    vTaskDelay(pdMS_TO_TICKS(20));

    const int id = readRegister(0x300a) << 8 | readRegister(0x300b);
    if (id != 0x5640)
    {
        printf("camera: no OV5640, chip ID 0x%x\n", id);
        return false;
    }
    return initSensor() && initCapture() && setColor(true);
}

//===================================================================================
//===================================================================================
// Sets the sensor to 288 rows at 50 pictures per second, cut out for a 4:3 screen from the middle of its 16:9 picture.
// The registers and their order are those of the OV5640 driver of esp32-cam-fpv.
bool Camera::initSensor()
{
    bool ok = writeRegister(0x3008, 0x82);
    vTaskDelay(pdMS_TO_TICKS(100));
    for (const ov5640::Register& entry : ov5640::kDefaults)
    {
        if (entry.address == ov5640::kDelayMs)
        {
            vTaskDelay(pdMS_TO_TICKS(entry.value));
        }
        else
        {
            ok = ok && writeRegister(entry.address, static_cast<uint8_t>(entry.value));
        }
    }

    // Window: 2624x1472 of the array, every second pixel and row (binning), which makes 1312x736. The scaler gets the
    // middle of it, 952x720: our lines are 51.6 us long, and with 288 rows a 4:3 screen shows them 1.32 times as wide as high.
    constexpr uint16_t kCutWidth = 952;
    ok = ok && writeRegister16(0x3800, 0) && writeRegister16(0x3802, kFirstArrayRow)
        && writeRegister16(0x3804, 2623) && writeRegister16(0x3806, kLastArrayRow)
        && writeRegister16(0x3808, kGreyWidth) && writeRegister16(0x380a, kHeight)
        && writeRegister16(0x380c, kLineClocks) && writeRegister16(0x380e, kFrameLines)
        && writeRegister16(0x3810, (1312 - kCutWidth) / 2) && writeRegister16(0x3812, kBorderRows)
        && writeRegister(0x3820, 0x01) && writeRegister(0x3821, 0x07) && writeRegister(0x4514, 0xbb)
        && writeRegister(0x4520, 0x0b) && writeRegister(0x3814, 0x31) && writeRegister(0x3815, 0x31);

    // The multiplier comes before the smaller pre-divider, or the PLL runs far above its limit for a moment.
    ok = ok && writeRegister(0x3039, 0x00) && writeRegister(0x3034, 0x1a) && writeRegister(0x3035, 0x11)
        && writeRegister(0x3036, kPllMultiplier) && writeRegister(0x3037, 0x01) && writeRegister(0x3108, 0x26)
        && writeRegister(0x3824, kGreyPclkDivider) && writeRegister(0x460c, 0x22) && writeRegister(0x3103, 0x13);

    // Longest exposure and mains flicker, counted in lines. The flicker filter is off: a picture is too short for it.
    constexpr uint16_t kMaxExposure = kFrameLines - 4;
    constexpr uint16_t kLines50Hz = kSysClockHz / (kLineClocks * 100u);
    constexpr uint16_t kLines60Hz = kSysClockHz / (kLineClocks * 120u);
    ok = ok && writeRegister16(0x3a02, kMaxExposure) && writeRegister16(0x3a14, kMaxExposure)
        && writeRegister16(0x3a08, kLines50Hz) && writeRegister16(0x3a0a, kLines60Hz)
        && writeRegister(0x3a0d, kMaxExposure / kLines60Hz) && writeRegister(0x3a0e, kMaxExposure / kLines50Hz)
        && writeRegister(0x3a00, static_cast<uint8_t>(readRegister(0x3a00) & ~0x20));
    // Gain up to 32. With 64 the exposure control swung at 50 pictures per second in the dark in esp32-cam-fpv.
    ok = ok && writeRegister16(0x3a18, 0x200);
    // One group of registers for each field. The sensor keeps them, moveForField() only has to name one.
    for (uint8_t group = 0; group < 2; group++)
    {
        ok = ok && writeRegister(kGroupAccess, group) && writeRegister16(0x3806, kLastArrayRow + 4 * group)
            && writeRegister16(0x3812, kBorderRows + group) && writeRegister(kGroupAccess, 0x10 | group);
    }
    if (!ok)
    {
        printf("camera: the sensor does not answer\n");
    }
    vTaskDelay(pdMS_TO_TICKS(300));
    return ok;
}

//===================================================================================
//===================================================================================
// The driver of ESP-IDF needs interrupts, so this uses the registers of the bus. The driver has set its speed before, and
// keeps its interrupts disabled between its own transfers.
IRAM_ATTR void Camera::moveForField(bool second_field)
{
    i2c_dev_t* const bus = I2C_LL_GET_HW(kI2cPort);
    const uint8_t bytes[4] = {kSensorAddress << 1, kGroupAccess >> 8, kGroupAccess & 0xff,
                              static_cast<uint8_t>(kGroupLaunch | (second_field ? 1 : 0))};
    i2c_ll_hw_cmd_t start = {};
    start.op_code = I2C_LL_CMD_RESTART;
    i2c_ll_hw_cmd_t write = {};
    write.op_code = I2C_LL_CMD_WRITE;
    write.byte_num = sizeof(bytes);
    write.ack_en = 1;
    i2c_ll_hw_cmd_t stop = {};
    stop.op_code = I2C_LL_CMD_STOP;
    i2c_ll_txfifo_rst(bus);
    i2c_ll_clear_intr_mask(bus, I2C_LL_INTR_MASK);
    i2c_ll_write_txfifo(bus, bytes, sizeof(bytes));
    i2c_ll_master_write_cmd_reg(bus, start, 0);
    i2c_ll_master_write_cmd_reg(bus, write, 1);
    i2c_ll_master_write_cmd_reg(bus, stop, 2);
    i2c_ll_update(bus);
    i2c_ll_start_trans(bus);
}

//===================================================================================
//===================================================================================
IRAM_ATTR bool Camera::moveAccepted() const
{
    uint32_t events = 0;
    i2c_ll_get_intr_raw_mask(I2C_LL_GET_HW(kI2cPort), &events);
    return (events & I2C_LL_INTR_MST_COMPLETE) != 0 && (events & I2C_LL_INTR_NACK) == 0;
}

//===================================================================================
//===================================================================================
bool Camera::resetMove()
{
    return writeRegister(kGroupAccess, kGroupLaunch);
}

//===================================================================================
//===================================================================================
// Changes the format of the pixels, the width and the pixel clock. The next align() takes them over for the capture.
bool Camera::setColor(bool color)
{
    m_color = color;
    m_row_bytes = color ? 2 * kColorWidth : kGreyWidth;
    const bool ok = writeRegister(0x501f, 0x00) && writeRegister(0x4300, color ? 0x30 : 0x10)
        && writeRegister16(0x3808, static_cast<uint16_t>(width())) && writeRegister(0x3824, color ? kColorPclkDivider : kGreyPclkDivider);
    if (!ok)
    {
        printf("camera: the sensor does not answer\n");
    }
    vTaskDelay(pdMS_TO_TICKS(100));
    return ok;
}

//===================================================================================
//===================================================================================
// Makes the ring: every row has its descriptor.
IRAM_ATTR void Camera::fillDescriptors()
{
    for (int n = 0; n < kRingRows; n++)
    {
        dma_descriptor_align4_t& descriptor = m_descriptors[n];
        descriptor = {};
        descriptor.dw0.size = static_cast<uint32_t>(m_row_bytes);
        descriptor.dw0.owner = DMA_DESCRIPTOR_BUFFER_OWNER_DMA;
        descriptor.buffer = m_ring.data() + n * m_row_bytes;
        descriptor.next = &m_descriptors[(n + 1) % kRingRows];
    }
}

//===================================================================================
//===================================================================================
// Connects the pins to the parallel input and allocates the DMA channel.
//
// The driver of ESP-IDF is not used: it splits a ring as it likes and needs its interrupts, while here every row must
// have its own descriptor, so that the DMA tells which row it has completed.
bool Camera::initCapture()
{
    const auto& signals = parlio_periph_signals.groups[0].rx_units[0];
    for (int bit = 0; bit < 8; bit++)
    {
        gpio_reset_pin(kDataPins[bit]);
        gpio_set_direction(kDataPins[bit], GPIO_MODE_INPUT);
        gpio_set_pull_mode(kDataPins[bit], GPIO_FLOATING);
        esp_rom_gpio_connect_in_signal(kDataPins[bit], signals.data_sigs[bit], false);
    }
    gpio_reset_pin(kPclkPin);
    gpio_set_direction(kPclkPin, GPIO_MODE_INPUT);
    gpio_set_pull_mode(kPclkPin, GPIO_FLOATING);
    esp_rom_gpio_connect_in_signal(kPclkPin, signals.clk_in_sig, false);

    PERIPH_RCC_ATOMIC()
    {
        parlio_ll_enable_bus_clock(0, true);
        parlio_ll_reset_register(0);
    }

    gdma_channel_alloc_config_t channel_config = {};
    channel_config.direction = GDMA_CHANNEL_DIRECTION_RX;
    gdma_strategy_config_t strategy = {};
    gdma_transfer_config_t transfer = {};
    transfer.max_data_burst_size = 16;
    int group = 0;
    if (gdma_new_ahb_channel(&channel_config, &m_channel) != ESP_OK
        || gdma_connect(m_channel, GDMA_MAKE_TRIGGER(GDMA_TRIG_PERIPH_PARLIO, 0)) != ESP_OK
        || gdma_apply_strategy(m_channel, &strategy) != ESP_OK
        || gdma_config_transfer(m_channel, &transfer) != ESP_OK
        || gdma_get_group_channel_id(m_channel, &group, &m_channel_id) != ESP_OK)
    {
        printf("camera: no DMA channel\n");
        return false;
    }
    return true;
}

//===================================================================================
//===================================================================================
// Waits until the pixel clock has not moved for some time.
IRAM_ATTR bool Camera::waitForGap(uint32_t quiet_cycles, uint32_t timeout_cycles)
{
    const uint32_t begin = esp_cpu_get_cycle_count();
    uint32_t quiet_since = begin;
    int level = gpio_ll_get_level(&GPIO, kPclkPin);
    while (true)
    {
        const uint32_t now = esp_cpu_get_cycle_count();
        const int new_level = gpio_ll_get_level(&GPIO, kPclkPin);
        if (new_level != level)
        {
            level = new_level;
            quiet_since = now;
        }
        else if (now - quiet_since > quiet_cycles)
        {
            return true;
        }
        if (now - begin > timeout_cycles)
        {
            return false;
        }
    }
}

//===================================================================================
//===================================================================================
// Empties the input and starts it at the first descriptor. The pixel clock must rest meanwhile.
//
// Called in the gap before every picture. The start of a row and of a picture are not connected, so a single lost or
// extra edge of the pixel clock shifts all pixels after it. It happened once in 18000 fields while the camera was moved
// by hand, and the picture stayed wrong until the next start.
IRAM_ATTR void Camera::restartCapture()
{
    parl_io_dev_t* const dev = &PARL_IO;
    gdma_stop(m_channel);
    gdma_reset(m_channel);
    // Only after the reset. After a stop alone the DMA still finishes its row and writes that descriptor back, with the
    // old length if the format has just changed. Then one row of the ring was too short and all later ones were shifted.
    fillDescriptors();
    parlio_ll_rx_start(dev, false);
    parlio_ll_rx_start_soft_recv(dev, false);
    // The input counts the bytes of a row to end it. Neither the reset of its clock domain nor that of its FIFO clears
    // this counter, only that of the whole module. With a rest from a change of the format, the first row ended early and
    // all rows were shifted sideways for good, while the number of rows was still right.
    PERIPH_RCC_ATOMIC()
    {
        parlio_ll_reset_register(0);
    }

    // The registers only take effect with a running clock, so not with that of the camera.
    PERIPH_RCC_ATOMIC()
    {
        parlio_ll_rx_enable_clock(dev, false);
        parlio_ll_rx_set_clock_source(dev, PARLIO_CLK_SRC_XTAL);
        hal_utils_clk_div_t divider = {};
        divider.integer = 1;
        parlio_ll_rx_set_clock_div(dev, &divider);
        parlio_ll_rx_reset_clock(dev);
        parlio_ll_rx_enable_clock(dev, true);
    }
    parlio_ll_rx_reset_fifo(dev);
    parlio_ll_rx_set_bus_width(dev, 8);
    parlio_ll_rx_set_sample_clock_edge(dev, PARLIO_SAMPLE_EDGE_POS);
    parlio_ll_rx_set_bit_pack_order(dev, PARLIO_BIT_PACK_ORDER_LSB);
    parlio_ll_rx_set_soft_recv_mode(dev);
    // Every row ends a transfer, which makes the DMA note its descriptor.
    parlio_ll_rx_set_recv_bit_len(dev, static_cast<uint32_t>(m_row_bytes) * 8);
    parlio_ll_rx_set_eof_condition(dev, PARLIO_LL_RX_EOF_COND_RX_FULL);
    parlio_ll_rx_enable_timeout(dev, false);
    parlio_ll_rx_update_config(dev);

    PERIPH_RCC_ATOMIC()
    {
        parlio_ll_rx_enable_clock(dev, false);
        parlio_ll_rx_set_clock_source(dev, PARLIO_CLK_SRC_EXTERNAL);
        parlio_ll_rx_enable_clock(dev, true);
    }
    gdma_start(m_channel, reinterpret_cast<intptr_t>(m_descriptors.data()));
    parlio_ll_rx_start_soft_recv(dev, true);
    parlio_ll_rx_start(dev, true);
}

//===================================================================================
//===================================================================================
IRAM_ATTR bool Camera::align(uint32_t& first_row_cycle)
{
    portDISABLE_INTERRUPTS();
    // The DMA keeps the descriptor of the capture before until it has completed a row. If that is the first one, the
    // completion of the new first row could not be seen, so take the next picture. A camera that has stopped would look
    // like a gap that never ends, so there is a limit.
    const uint32_t align_begin = esp_cpu_get_cycle_count();
    bool ok;
    do
    {
        ok = waitForGap(kGapCycles, 3 * kFrameCycles) && esp_cpu_get_cycle_count() - align_begin < 6 * kFrameCycles;
        if (ok)
        {
            restartCapture();
        }
    } while (ok && lastRingRow() == 0);
    if (ok)
    {
        const int resting_level = gpio_ll_get_level(&GPIO, kPclkPin);
        uint32_t begin = esp_cpu_get_cycle_count();
        while (gpio_ll_get_level(&GPIO, kPclkPin) == resting_level && ok)
        {
            ok = esp_cpu_get_cycle_count() - begin < kFrameCycles;
        }
        begin = esp_cpu_get_cycle_count();
        while (lastRingRow() != 0 && ok)
        {
            ok = esp_cpu_get_cycle_count() - begin < kFrameCycles;
        }
        first_row_cycle = esp_cpu_get_cycle_count();
        m_first_row_cycles = first_row_cycle - begin;
    }
    portENABLE_INTERRUPTS();
    return ok;
}

//===================================================================================
//===================================================================================
IRAM_ATTR Camera::Timing Camera::measure()
{
    Timing timing;
    portDISABLE_INTERRUPTS();
    const uint32_t begin = esp_cpu_get_cycle_count();
    int last = lastRingRow();
    uint32_t last_cycle = begin;
    uint32_t first_row_cycle = 0;
    int gaps = 0;
    int rows = 0;
    timing.shortest_row = UINT32_MAX;
    while (esp_cpu_get_cycle_count() - begin < 4 * kFrameCycles)
    {
        const int now_row = lastRingRow();
        if (now_row == last)
        {
            continue;
        }
        const uint32_t now = esp_cpu_get_cycle_count();
        const uint32_t since = now - last_cycle;
        if (since > kGapCycles)
        {
            gaps++;
            if (gaps == 2)
            {
                timing.found = true;
                timing.frame_cycles = now - first_row_cycle;
                timing.rows_before_gap = rows;
                timing.ring_row_in_gap = last;
                timing.first_to_last_row = last_cycle - first_row_cycle;
                break;
            }
            first_row_cycle = now;
            rows = 0;
        }
        else if (gaps == 1)
        {
            timing.shortest_row = since < timing.shortest_row ? since : timing.shortest_row;
            timing.longest_row = since > timing.longest_row ? since : timing.longest_row;
        }
        rows++;
        last = now_row;
        last_cycle = now;
    }
    portENABLE_INTERRUPTS();
    return timing;
}

//===================================================================================
//===================================================================================
IRAM_ATTR bool Camera::grab(uint8_t* out)
{
    uint32_t first_row_cycle;
    if (!align(first_row_cycle))
    {
        return false;
    }
    portDISABLE_INTERRUPTS();
    bool ok = true;
    for (int y = 0; y < kHeight && ok; y++)
    {
        const uint32_t begin = esp_cpu_get_cycle_count();
        // Behind the DMA by one row or more. The copy is faster than the camera.
        while ((lastRingRow() - y % kRingRows + kRingRows) % kRingRows >= kRingRows / 2 && ok)
        {
            ok = esp_cpu_get_cycle_count() - begin < kFrameCycles;
        }
        const uint8_t* pixels = reinterpret_cast<const uint8_t*>(row(y));
        const int step = m_color ? 4 : 2;
        for (int x = 0; x < m_row_bytes; x += step)
        {
            *out++ = pixels[x];
        }
    }
    portENABLE_INTERRUPTS();
    return ok;
}

} // namespace vtx
