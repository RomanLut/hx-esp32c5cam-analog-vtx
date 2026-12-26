# hx-esp32c5cam-analog-vtx

Test: an ESP32-C5 as an analog 5.8 GHz FPV video transmitter, with nothing but its own radio. The goal is to send the picture of the camera of an [hx-esp32-cam-fpv](https://github.com/RomanLut/hx-esp32-cam-fpv) air unit as normal analog video.

This is the older version, which writes every pixel to a frequency register of the radio. The `master` branch uses the radio's I/Q sample player, with more pixels per line and less of a moving pattern in coloured areas.

State: sends the picture of the OV5640 in colour as PAL, received over the air on 2026-12-26. There is a test picture too.

![Colour test picture on R1](tests/color_bars_on_air_r1.png)

Received with an RTL8822BU and the Analog decoder of esp32-cam-fpv, at 10 dB below full power: 49.95 fields/s, and none of 312,496 lines bad in two runs of 20 s with the camera. Now and then a run loses about 300 lines. In the one that was examined, the receiver had dropped 3 ms of samples; the transmitter had kept its time. The transmitter had no late line. Analog goggles show the picture in colour too.

> This transmits on 5.8 GHz. The default power is low (estimated at a few mW at most, not measured). Use it on a bench with an antenna connected, and follow the rules for this band where you are.

## Build and flash

In PowerShell:

```
pio run -t upload --upload-port COMx
```

- **ESP32-C5-DevKitC-1:** use the port of the USB-UART bridge. No button is needed. The console is there too, at 115200 baud.
- **Board with only the USB pins of the chip:** the air unit firmware uses these pins for UART, so there is no COM port. Hold **REC** (GPIO28) while connecting USB, flash, and reconnect without the button. This firmware keeps the USB port, so it can be flashed again without the button or unplugging, even while it sends. If the chip stays in the ROM loader after flashing, start the firmware with `python -m esptool --chip esp32c5 --port COMx --no-stub --before no-reset --after watchdog-reset chip-id`.

It replaces the air unit firmware. To go back, flash the [release firmware](https://romanlut.github.io/hx-esp32-cam-fpv/#firmware-by-board) again.

## Console

The transmitter turns on by itself after every start, so connect the antenna before the power. `tx off` stops it until the next start.

| Command | Meaning |
| --- | --- |
| `tx on`, `tx off` | Send the picture, or stop. |
| `source cam`, `source test` | Camera (default) or test picture. |
| `chroma <10..120>` | Strength of the colour carrier in % of the standard, 50 after a start. |
| `color on`, `color off` | Colour (default) with 588 pixels per line, or grey with 736. |
| `interlace on`, `interlace off` | Both fields show different rows of the camera (default), or the same ones. |
| `freq 5658` | Frequency in MHz, 5180 to 5900. After a start it is 5825 (A3). |
| `backoff 60` | 0 (full power) to 80 (weakest), in steps of 0.25 dB. |
| `levels -23 -10` | Frequency of sync and black, in steps of about 154 kHz from the carrier. White is black + 31. |
| `status` | State and timing. |
| `cam` | Timing of the camera. Only with the transmitter off. |
| `osd flight`, `osd full`, `osd off` | Text over the camera picture: what a flight controller might show (default), a completely full screen, or none. |
| `grab` | Sends one picture of the camera to the console, brightness only, half as wide, as raw bytes after a line `GRAB 294 288`. Only with the transmitter off, and only over UART0, not over the USB port of the chip. |
| `reg 350b`, `reg 350b 10` | Reads or writes a register of the camera (hexadecimal). |

## How it works

- The PHY library's carrier test sends a tone. Its tone generator takes a new frequency with every write to one register, which makes it an FM modulator. The author of [c5-bench-vtx](https://github.com/zerowidth/c5-bench-vtx) found this register and measured its timing.
- One write takes 15 of the 240 processor cycles in a microsecond. In grey the firmware sends 736 pixels per line, 16 cycles each, with interrupts off. This takes the whole processor: there is no Wi-Fi at the same time.
- A line of 64 us is exactly 15360 cycles. Every line waits for its own start, so timing errors do not add up.
- 5 bits of brightness become 32 frequency steps, so bytes of brightness can go to the radio directly.

## Files

| File | Purpose |
| --- | --- |
| `main/video_timing.h` | Lines, pulses and levels. |
| `main/color_signal.h` | The colour carrier and its tables. |
| `main/test_picture.h`, `main/color_test_picture.h` | The test pictures. |
| `main/camera.cpp` | Sets the OV5640 up and captures its rows. |
| `main/ov5640_registers.h` | Start values of the OV5640, from the esp32-camera driver (MIT license, OpenMV). |
| `main/field_player.cpp` | Sends the frames. |
| `main/fm_play_groups.S` | Sends the pixels of one line in grey. |
| `main/fm_play_color.S` | The same in colour. Written by `tools/make_play_color.py`. |
| `main/osd.cpp` | The text over the picture, and its contents for the test. |
| `main/osd_font.S` | The characters. Written by `tools/make_osd_font.py`. |
| `main/fm_radio.cpp` | Radio and its registers. |
| `main/main.cpp` | Start and console. |
| `tests/simulate.cpp` | Makes the same signal on the PC, for `decoder_bench` of esp32-cam-fpv. |

## Camera

- The C5 makes the 24 MHz clock of the OV5640 from its crystal. The sensor is set to exactly 50 pictures/s, so a picture of the camera lasts exactly as long as a field. The two are lined up once and stay in step. The capture starts anew before every picture, so a lost edge of the pixel clock spoils one field only.
- The sensor delivers 588x288 pixels as YUYV, or 736x288 brightness values in grey, cut out from the middle of its 16:9 picture so that a 4:3 screen shows the right proportions. A quarter of the width of the view is lost.
- The parallel input and the DMA write the rows into a ring of 32 rows without the processor. VSYNC and HREF are not connected: the sensor stops its pixel clock between the rows and pictures, and the long pause marks the start of a picture.
- The transmitter sends each row up to 1 ms after the camera has delivered it, and 0.2 ms at the bottom, because the rows of the camera come a little slower. No picture is stored.
- The two fields show different rows, 572 together, as with an analog camera. The sensor still sends only 288 rows per picture: before every second one it moves its cut-out down by almost half a line. The two positions are stored in the sensor as register groups, so one short I2C write per field changes between them, and the I2C hardware sends it without the processor.

## Colour

- PAL needs a colour carrier of 4.43 MHz on top of the brightness. The processor calculates it for every pixel, 21 cycles each, while it sends the one before. The wave comes from its two last values with one multiplication; `main/color_signal.h` explains it.
- `fm_play_color.S` is written by `tools/make_play_color.py`, because every pixel has to take the same time.
- One cycle too early or late turns the colour by 7 degrees. The DMA of the camera delays some loads by a few cycles, so every group of 12 pixels starts by the cycle counter.
- All pixels are exactly equally far apart. After a register write, a load has to wait about 18 cycles. A longer pause for the loads after every 12 pixels made a hole in the colour carrier, which showed as a moving pattern in areas of strong colour. Now up to three loads share the gap between two pixels. What remains of the pixel steps is at 7 MHz. That is above the picture, but the Analog mode of esp32-cam-fpv samples slowly and still sees some of it.
- The colour carrier needs the 25 Hz that PAL adds to 283.75 periods per line. Without them the dots of the two fields do not cancel. In a simulation this made the pattern in coloured areas 1.7 times as strong.
- The colour is sent at half the strength of the standard. Receivers go by the burst, so the colours stay the same, and strong colours show about half the pattern.

## OSD

A prototype of the text a flight controller shows: 53x20 characters, the grid of Walksnail goggles, with the characters of Betaflight. The contents are made up; nothing reads them from a flight controller yet.

- The text is drawn into the rows of the camera, after the camera has delivered them and before they are sent. There is no picture memory. A changed character shows in the next field.
- A character is 10 pixels wide and 28 rows high, 14 in each field. The 53 columns take 530 of the 588 pixels.
- There are about 1900 free cycles in each line, in three gaps: during the sync pulse, before the picture and after it. A full row of 53 different characters takes up to 1070. So that there is no time lost on looking at pixels, every row of a character is a little function that only writes. `tools/make_osd_font.py` makes them from a font of esp32-cam-fpv. They take 19 KB.
- Which characters are not empty is collected before the picture begins.
- Text is not drawn in grey, because the rows only hold brightness there.

Measured on 2026-12-26 with all 1060 characters: no late line, no unfinished row, and all 78,103 lines received well in 5 s. The font (Blinder) was the easiest to read of those tried after the way over the air. Small symbols are hard to read.

To make the characters again: `python tools/make_osd_font.py <esp32-cam-fpv>/assets_gs/osd_fonts/WS_BFx1_Blinder_24.png 10`.

## Which hardware helps

| Hardware | Used | Why |
| --- | --- | --- |
| DMA and parallel input | Yes, for the camera | They fill the ring without the processor. |
| DMA to the radio | No | ESP-IDF allows DMA for the memory from 0x40800000 to 0x40860000. The radio register is at 0x600a041c. |
| Vector instructions | No | The processor of the ESP32-C5 has none. The ESP32-S3 and ESP32-P4 have them. |
| BitScrambler | No | It connects to SPI, UART, I2S, AES, SHA, ADC and the parallel port, not to the radio, and it cannot multiply. |
| I2S | No | It ends at the pins, not at the radio. |

The radio can also play I/Q samples from two 64 KiB memory banks by itself. This project does not use that player. According to the [measurements of ESPIQ](https://github.com/Andste82/espiq/blob/HEAD/docs/HARDWARE-ACCESS-ESP32C5.md) it runs at 40 or 80 MS/s and goes on without a gap when the banks are swapped, so the processor would no longer have to hit exact cycles.

Something still has to calculate and write 40 million samples per second. The DMA bus, which the BitScrambler also needs, carries about 40 million words per second, so writing alone would fill it. The processor would have 6 cycles per sample. That may be enough for grey with a table, and is very tight for colour. It has not been tried here.

## Open

- Range, output power and picture quality in goggles. Many receivers expect the pre-emphasis of FM video, which raises high frequencies. It is not made here, so the picture may be softer and the colour weaker there.
- In one of several recordings the colours of the test picture were much too strong. The time between the two antennas of the receiver was different in it, so it is probably an effect of the receiver.
- Bright areas show rings, most likely because there are only 32 steps of brightness.
- Faint coloured streaks in plain areas. The cause is not known.
- One board showed strong vertical stripes and noise. Another board does not, with the same firmware.
