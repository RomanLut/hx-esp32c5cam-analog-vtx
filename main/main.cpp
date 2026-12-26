#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>

#include "esp_attr.h"
#include "esp_heap_caps.h"
#include "esp_log.h"
#include "esp_system.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "nvs_flash.h"

#include "camera.h"
#include "color_test_picture.h"
#include "console_input.h"
#include "field_player.h"
#include "iq_radio.h"

namespace
{

vtx::IqRadio s_radio;
vtx::ColorTestPicture s_test_picture;
constexpr double kBankCycles = vtx::kBankSamples * vtx::kCyclesPerSample;
bool s_color = true;
// Strength of the colour carrier and its burst, % of the standard. At 100 % strong colours take the frequency so far off
// that the ground station showed about twice the pattern in them. A camera that was received the same way had even
// less than half of this.
int s_chroma = 50;
bool s_interlace = true;
vtx::Camera s_camera;
vtx::Osd s_osd;
vtx::OsdDemo s_osd_demo;
bool s_camera_ready = false;
vtx::PlayStats s_stats;
bool s_show_camera = true;
bool s_tx = false;      // off while starting, then app_main() turns it on
int s_mhz = 5825;       // A3
int s_amplitude = 100;  // of the samples, up to 511. It sets the power.

//===================================================================================
//===================================================================================
// Fills all tables. The player must not run.
void buildTables()
{
    vtx::buildTables(s_color ? s_chroma / 100.0 : 0, s_amplitude);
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
    printf("tx %s, %d MHz, amplitude %d of 511\n", s_tx ? "on" : "off", s_mhz, s_amplitude);
    printf("%lu fields; load %.1f %%, up to %.1f %%; %lu late banks, latest %lu cycles\n", static_cast<unsigned long>(s_stats.fields),
           s_stats.banks == 0 ? 0 : 100.0 * static_cast<double>(s_stats.busy_cycles) / s_stats.banks / kBankCycles,
           100.0 * s_stats.max_bank_cycles / kBankCycles, static_cast<unsigned long>(s_stats.late_banks),
           static_cast<unsigned long>(s_stats.max_late_cycles));
    printf("colour %s, %d %%, interlace %s\n", s_color ? "on" : "off", s_chroma, s_interlace ? "on" : "off");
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
// Measures the loop that makes the samples, and the player. Nothing may be sent meanwhile.
void printBenchmark()
{
    s_radio.stop();
    uint32_t* const pixels = s_camera.borrowRing();
    // Random pixels, for the comparison of the two versions of the loop.
    uint32_t random = 1;
    for (int n = 0; n < vtx::kPictureWidth / 2; n++)
    {
        random = random * 1664525 + 1013904223;
        pixels[n] = random;
    }
    bool equal = false;
    const double cycles = vtx::measureUnits(pixels, equal);
    const uint32_t few = s_radio.measurePlayer(1000);
    const uint32_t many = s_radio.measurePlayer(15000);
    waitForUsbConsole();
    printf("samples: %.2f of %d cycles per pixel, %s\n", cycles, vtx::kSamplesPerPixel * vtx::kCyclesPerSample,
           equal ? "correct" : "WRONG");
    printf("a full row of the OSD takes up to %lu cycles\n", static_cast<unsigned long>(vtx::Osd::measureRow(pixels)));
    printf("player: %lu cycles for 1000 samples, %lu for 15000\n", static_cast<unsigned long>(few), static_cast<unsigned long>(many));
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
        s_tx = strcmp(first, "on") == 0;
        resetStats();
    }
    else if (strcmp(command, "freq") == 0 && first != nullptr)
    {
        const int mhz = atoi(first);
        if (mhz < vtx::IqRadio::kMinMhz || mhz > vtx::IqRadio::kMaxMhz)
        {
            printf("freq is %d to %d MHz\n", vtx::IqRadio::kMinMhz, vtx::IqRadio::kMaxMhz);
            return;
        }
        s_mhz = mhz;
    }
    else if (strcmp(command, "amplitude") == 0 && first != nullptr)
    {
        s_amplitude = std::clamp(atoi(first), 1, vtx::IqRadio::kMaxAmplitude);
        resetStats();
        buildTables();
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
        buildTables();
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
        buildTables();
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
    else if (s_tx && (strcmp(command, "cam") == 0 || strcmp(command, "bench") == 0))
    {
        printf("%s works only with the transmitter off, send 'tx off' first\n", command);
        return;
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
    else if (strcmp(command, "bench") == 0)
    {
        printBenchmark();
        return;
    }
    else if (strcmp(command, "status") != 0)
    {
        printf("source cam|test, color on|off, chroma <10..120>, interlace on|off, osd off|flight|full, cam, bench, reg <address> [<value>] (hex), tx on|off, freq <MHz>, amplitude <1..500>, status\n");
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

    s_osd_demo.start(s_osd, vtx::OsdDemo::Mode::Flight);
    s_radio.init();
    // The library has cleared its buffers in the banks, now the rest of the banks is free.
    buildTables();
    s_camera_ready = s_camera.init();
    esp_log_level_set("phy", ESP_LOG_WARN);
    printf("\nhx-esp32c5cam-analog-vtx: 'tx off' stops sending, 'help' lists the commands\n");
    printCameraTiming();
    printBenchmark();
    printf("%u bytes of memory free, %u of them fast; %u of the stack never used\n", static_cast<unsigned>(esp_get_free_heap_size()),
           static_cast<unsigned>(heap_caps_get_free_size(MALLOC_CAP_DMA)), static_cast<unsigned>(uxTaskGetStackHighWaterMark(nullptr)));

    // Only now: the measurements above need the interrupts and the banks for themselves.
    s_tx = true;
    printStatus();
    // The status needs time to leave: later the interrupts are off.
    vTaskDelay(pdMS_TO_TICKS(50));

    static char s_line[96];
    size_t length = 0;
    int tuned_mhz = 0;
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
        if (!s_radio.isOn() || tuned_mhz != s_mhz)
        {
            // The radio is tuned to black.
            s_radio.start(s_mhz - vtx::kMiddleHz / 1e6);
            tuned_mhz = s_mhz;
        }
        vtx::PictureSource source;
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
        else
        {
            s_test_picture.draw(s_camera.borrowRing());
            source.test = &s_test_picture;
        }
        if (!vtx::playUntilInput(s_radio, source, s_stats))
        {
            waitForUsbConsole();
            printf("camera: no picture any more, sending the test picture\n");
            s_show_camera = false;
        }
    }
}
