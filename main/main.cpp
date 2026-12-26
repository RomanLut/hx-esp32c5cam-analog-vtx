#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>

#include "esp_attr.h"
#include "esp_log.h"
#include "esp_system.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "nvs_flash.h"

#include "camera.h"
#include "console_input.h"
#include "field_player.h"
#include "fm_radio.h"
#include "test_picture.h"

namespace
{

// A group takes 31 pixels of 16 cycles and one of about 32.
constexpr uint32_t kExpectedLineCycles = vtx::kGroupsPerLine * 530;

vtx::FmRadio s_radio;
vtx::TestPicture s_picture;
vtx::ColorTestPicture s_color_picture;
vtx::ColorTables s_color_tables;
bool s_color = true;
// Strength of the colour carrier and its burst, % of the standard. At 100 % strong colours take the frequency so far off
// that the ground station showed about twice the pattern in them. A camera that was received the same way had even
// less than half of this.
int s_chroma = 50;
bool s_interlace = true;
double s_color_group_cycles = 0;
vtx::Camera s_camera;
bool s_camera_ready = false;
vtx::Levels s_levels;
vtx::PlayStats s_stats;
uint32_t s_field = 0;
uint32_t s_line_cycles = 0;
bool s_slow = false;    // the register writes take too long for a line
vtx::Osd s_osd;
vtx::OsdDemo s_osd_demo;
bool s_show_camera = true;
bool s_tx = false;      // off while starting, then app_main() turns it on
int s_mhz = 5825;       // A3
int s_backoff = 60;     // low power, a few mW at most

RTC_NOINIT_ATTR uint32_t s_restart_mark;

//===================================================================================
//===================================================================================
// Restarts if the register writes are slow. After some starts, power-on or not, they take about 12 % longer until the
// next one, which is too slow for a line. It is not known why; the author of c5-bench-vtx saw it too. The counter in RTC
// memory limits the restarts.
void checkSpeed()
{
    constexpr uint32_t kMark = 0x5eed1e00;
    constexpr uint32_t kMaxRestarts = 8;
    s_line_cycles = vtx::FmRadio::measureLineCycles();
    s_slow = s_line_cycles > kExpectedLineCycles * 106 / 100;
    const uint32_t restarts = (s_restart_mark & 0xffffff00) == kMark ? s_restart_mark & 0xff : 0;
    if (s_slow && restarts < kMaxRestarts)
    {
        printf("register writes are slow (%lu cycles a line), restart %lu\n", static_cast<unsigned long>(s_line_cycles),
               static_cast<unsigned long>(restarts + 1));
        vTaskDelay(pdMS_TO_TICKS(50));
        s_restart_mark = kMark + restarts + 1;
        esp_restart();
    }
    s_restart_mark = 0;
}

//===================================================================================
//===================================================================================
// All counters of the status start again.
void resetStats()
{
    s_stats = {};
    s_osd.resetMissedRows();
}

//===================================================================================
//===================================================================================
// The USB console drops its output while it believes that the host is gone, and it does so after some milliseconds with
// interrupts off. It notices the host again within two ticks.
void waitForUsbConsole()
{
    vTaskDelay(pdMS_TO_TICKS(30));
}

//===================================================================================
//===================================================================================
// Prints the state of the transmitter.
void printStatus()
{
    printf("picture: %s\n", s_show_camera && s_camera_ready ? "camera" : "test");
    printf("tx %s, %d MHz, backoff %d (%.2f dB below full power)\n", s_tx ? "on" : "off", s_mhz, s_backoff, s_backoff * 0.25);
    printf("levels: sync %d, black %d, white %d steps\n", s_levels.sync, s_levels.black, s_levels.black + 31);
    printf("%lu fields, %lu late lines, latest %lu cycles; picture line %lu of %d cycles\n",
           static_cast<unsigned long>(s_stats.fields), static_cast<unsigned long>(s_stats.late_lines),
           static_cast<unsigned long>(s_stats.max_late_cycles), static_cast<unsigned long>(s_line_cycles),
           vtx::kLineCycles - vtx::kPictureStartCycles);
    printf("colour %s, interlace %s\n", s_color ? "on" : "off", s_interlace ? "on" : "off");
    printf("OSD %s, %lu rows not finished in time\n",
           s_osd_demo.mode() == vtx::OsdDemo::Mode::Off ? "off" : s_osd_demo.mode() == vtx::OsdDemo::Mode::Full ? "full" : "flight",
           static_cast<unsigned long>(s_osd.missedRows()));
    printf("camera: %lu fields out of step, restart up to %lu cycles, %lu moves failed\n", static_cast<unsigned long>(s_stats.camera_errors),
           static_cast<unsigned long>(s_stats.max_restart_cycles), static_cast<unsigned long>(s_stats.move_errors));
}

//===================================================================================
//===================================================================================
// Prints how the rows of the camera arrive.
void printCameraTiming()
{
    uint32_t first_row_cycle;
    if (!s_camera_ready || !s_camera.align(first_row_cycle))
    {
        printf("camera: no picture\n");
        return;
    }
    const vtx::Camera::Timing timing = s_camera.measure();
    waitForUsbConsole();
    if (!timing.found)
    {
        printf("camera: no gap between the pictures\n");
        return;
    }
    printf("camera: %d rows a picture, ring at %d in the gap; picture %lu of %lu cycles, first to last row %lu, row %lu to %lu, first row %lu\n",
           timing.rows_before_gap, timing.ring_row_in_gap, static_cast<unsigned long>(timing.frame_cycles),
           static_cast<unsigned long>(vtx::Camera::kFrameCycles), static_cast<unsigned long>(timing.first_to_last_row),
           static_cast<unsigned long>(timing.shortest_row), static_cast<unsigned long>(timing.longest_row),
           static_cast<unsigned long>(s_camera.firstRowCycles()));
}

//===================================================================================
//===================================================================================
// Sends the brightness of one picture of the camera to the console, half as wide, as raw bytes after a line with its size.
void sendGrab()
{
    const size_t size = static_cast<size_t>(s_camera.width() / 2 * vtx::Camera::kHeight);
    uint8_t* const pixels = static_cast<uint8_t*>(malloc(size));
    if (pixels == nullptr || !s_camera_ready || !s_camera.grab(pixels))
    {
        printf("grab: no picture\n");
    }
    else
    {
        printf("GRAB %d %d\n", s_camera.width() / 2, vtx::Camera::kHeight);
        fflush(stdout);
        vTaskDelay(pdMS_TO_TICKS(50));
        // Past the console driver, which would change line ends.
        for (size_t n = 0; n < size; n++)
        {
            while (uart_ll_get_txfifo_len(&UART0) == 0)
            {
                vTaskDelay(1);
            }
            uart_ll_write_txfifo(&UART0, pixels + n, 1);
        }
        vTaskDelay(pdMS_TO_TICKS(50));
    }
    free(pixels);
}

//===================================================================================
//===================================================================================
// Runs one command line of the console.
void runCommand(char* line)
{
    char* save = nullptr;
    const char* command = strtok_r(line, " ", &save);
    const char* first = strtok_r(nullptr, " ", &save);
    const char* second = strtok_r(nullptr, " ", &save);
    if (command == nullptr)
    {
        return;
    }
    if (strcmp(command, "tx") == 0 && first != nullptr)
    {
        s_tx = strcmp(first, "on") == 0 && !s_slow;
        if (s_slow)
        {
            printf("the register writes are too slow, reset the board\n");
        }
        resetStats();
    }
    else if (strcmp(command, "freq") == 0 && first != nullptr)
    {
        const int mhz = atoi(first);
        if (mhz < vtx::FmRadio::kMinMhz || mhz > vtx::FmRadio::kMaxMhz)
        {
            printf("freq is %d to %d MHz\n", vtx::FmRadio::kMinMhz, vtx::FmRadio::kMaxMhz);
            return;
        }
        s_mhz = mhz;
    }
    else if (strcmp(command, "backoff") == 0 && first != nullptr)
    {
        const int backoff = atoi(first);
        // Above 80 the PHY library leaves its calibrated range and sends a strong signal instead of a weak one.
        if (backoff < 0 || backoff > vtx::FmRadio::kMaxBackoff)
        {
            printf("backoff is 0 (full power) to %d (weakest)\n", vtx::FmRadio::kMaxBackoff);
            return;
        }
        s_backoff = backoff;
    }
    else if (strcmp(command, "levels") == 0 && second != nullptr)
    {
        s_levels.sync = atoi(first);
        s_levels.black = atoi(second);
    }
    else if (strcmp(command, "source") == 0 && first != nullptr)
    {
        s_show_camera = strcmp(first, "cam") == 0;
        resetStats();
    }
    else if (strcmp(command, "color") == 0 && first != nullptr)
    {
        s_color = strcmp(first, "on") == 0;
        resetStats();
        if (s_camera_ready && s_camera.isColor() != s_color)
        {
            s_camera_ready = s_camera.setColor(s_color);
        }
    }
    else if (strcmp(command, "osd") == 0 && first != nullptr)
    {
        s_osd_demo.start(s_osd, strcmp(first, "flight") == 0 ? vtx::OsdDemo::Mode::Flight
                                : strcmp(first, "full") == 0 ? vtx::OsdDemo::Mode::Full : vtx::OsdDemo::Mode::Off);
        resetStats();
    }
    else if (strcmp(command, "chroma") == 0 && first != nullptr)
    {
        s_chroma = std::clamp(atoi(first), 10, 120);
        s_color_tables.build(vtx::kColorPixelCycles, vtx::kColorGroupCycles, s_chroma / 100.0);
        printf("chroma %d %%\n", s_chroma);
        resetStats();
    }
    else if (strcmp(command, "interlace") == 0 && first != nullptr)
    {
        s_interlace = strcmp(first, "on") == 0;
        resetStats();
        if (s_camera_ready && !s_interlace)
        {
            s_camera.resetMove();
        }
    }
    else if (strcmp(command, "cam") == 0)
    {
        printCameraTiming();
        return;
    }
    else if (strcmp(command, "reg") == 0 && first != nullptr && s_camera_ready)
    {
        const uint16_t address = static_cast<uint16_t>(strtoul(first, nullptr, 16));
        if (second != nullptr)
        {
            s_camera.writeRegister(address, static_cast<uint8_t>(strtoul(second, nullptr, 16)));
        }
        printf("reg %04x = %02x\n", address, s_camera.readRegister(address));
        return;
    }
    else if (strcmp(command, "grab") == 0)
    {
        sendGrab();
        return;
    }
    else if (strcmp(command, "status") != 0)
    {
        printf("source cam|test, color on|off, chroma <10..120>, interlace on|off, osd off|flight|full, cam, grab, reg <address> [<value>] (hex), tx on|off, freq <MHz>, backoff <0..80>, levels <sync> <black>, status\n");
        return;
    }
    printStatus();
}

//===================================================================================
//===================================================================================
// Collects the bytes of the console. Returns true when a line is complete.
bool readLine(char* line, size_t size, size_t& length)
{
    uint8_t byte;
    while (vtx::consoleRead(byte))
    {
        if (byte == '\r' || byte == '\n')
        {
            if (length > 0)
            {
                line[length] = 0;
                length = 0;
                return true;
            }
        }
        else if (length < size - 1)
        {
            line[length++] = static_cast<char>(byte);
        }
    }
    return false;
}

} // namespace

//===================================================================================
//===================================================================================
// Starts the radio and sends the picture right away. While 'tx off' holds, it waits for commands.
extern "C" void app_main()
{
    esp_err_t err = nvs_flash_init();
    if (err == ESP_ERR_NVS_NO_FREE_PAGES || err == ESP_ERR_NVS_NEW_VERSION_FOUND)
    {
        ESP_ERROR_CHECK(nvs_flash_erase());
        err = nvs_flash_init();
    }
    ESP_ERROR_CHECK(err);

    s_radio.init();
    checkSpeed();
    s_color_tables.build(vtx::kColorPixelCycles, vtx::kColorGroupCycles, s_chroma / 100.0);
    s_camera_ready = s_camera.init();
    s_osd_demo.start(s_osd, vtx::OsdDemo::Mode::Flight);
    esp_log_level_set("phy", ESP_LOG_WARN);
    printf("\nhx-esp32c5cam-analog-vtx: 'tx off' stops sending, 'help' lists the commands\n");
    printStatus();
    printCameraTiming();
    // With the DMA of the camera running, which delays the loads.
    s_color_group_cycles = vtx::FmRadio::measureColorGroupCycles(s_color_tables);
    printf("a group of colour pixels takes %.2f of %.0f cycles\n", s_color_group_cycles, vtx::kColorGroupCycles);

    if (s_camera_ready)
    {
        // The camera writes its rows there meanwhile, which slows the drawing as it does later. Nothing shows this picture.
        printf("a full row of the OSD takes up to %lu cycles\n", static_cast<unsigned long>(vtx::Osd::measureRow(s_camera.writableRow(0))));
    }

    // Only now: the measurements above need the interrupts and the radio for themselves. Slow register writes cannot make a
    // picture, see checkSpeed().
    s_tx = !s_slow;
    printf(s_tx ? "sending now\n" : "not sending, the register writes are slow\n");

    static char s_line[96];
    size_t length = 0;
    int tuned_mhz = 0;
    int tuned_backoff = 0;
    while (true)
    {
        if (readLine(s_line, sizeof(s_line), length))
        {
            waitForUsbConsole();
            runCommand(s_line);
            // The answer needs time to leave: later the interrupts are off.
            vTaskDelay(pdMS_TO_TICKS(50));
        }
        if (!s_tx)
        {
            s_radio.stop();
            vTaskDelay(pdMS_TO_TICKS(10));
            continue;
        }
        if (!s_radio.isOn() || tuned_mhz != s_mhz || tuned_backoff != s_backoff)
        {
            s_radio.start(s_mhz, s_backoff);
            tuned_mhz = s_mhz;
            tuned_backoff = s_backoff;
        }
        vtx::PictureSource source;
        source.test = &s_picture;
        source.color_test = &s_color_picture;
        source.color = s_color ? &s_color_tables : nullptr;
        source.interlace = s_interlace;
        if (s_show_camera && s_camera_ready)
        {
            source.camera = &s_camera;
            if (s_osd_demo.mode() != vtx::OsdDemo::Mode::Off)
            {
                source.osd = &s_osd;
                source.osd_demo = &s_osd_demo;
            }
        }
        vtx::playUntilInput(s_radio, source, s_levels, s_field, s_stats);
    }
}
