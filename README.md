# hx-esp32c5cam-analog-vtx

**esp32c5 + ov5640 analog VTX**

Sends the picture of the OV5640 in colour as PAL, with a prototype of an OSD. Proof of concept project, no practical usage. Cheap FPV AIO camera can do the same. It will not be developed further.

https://github.com/user-attachments/assets/c27da1ff-d6dd-48c9-98da-57d1f20367a5

*Video: received analog video on Skyzone 03O FPV glasses*

Master branch uses the sample player of the radio: the processor calculates I/Q samples, and the radio plays them from memory by itself, 40 million per second. The `freq-player` branch writes every pixel to a frequency register instead; [the difference](#compared-with-the-freq-player-branch) is below.

## How it works

- **The player.** The radio's test hardware plays I/Q samples from two memory banks of 128 KB. While it has one bank, the processor has the other. A sample takes exactly 6 processor cycles, a line of 64 us 2560 samples.
- **The ring.** The samples of six lines go round, three in each bank. The bank changes hands every three lines, in the middle of 93 samples that both banks have. The processor may be about 1 us late or early for that. In the `freq-player` branch every pixel had to be right to the cycle.
- **From pixels to samples.** Video is FM: the brightness is the speed at which the phase turns. A pixel is three samples. A table has the three samples for each of 64 phases before and 64 after the pixel, so the loop only adds up the phase, looks up and copies. The table is 64 KB, once in each bank.
- **The loop.** `main/iq_units.S` takes 17.5 of the 18 cycles a pixel may take. `tools/make_iq_units.py` writes it, and `bench` compares its samples with those of the plain version in `main/iq_signal.h`.
- **The rest of a line** is made of few different samples. Black is one constant sample, because the radio is tuned to it. The tone of sync repeats after 96 samples and comes from a table.
- Together a line of the picture takes about 13,900 of 15,360 cycles. There is no Wi-Fi at the same time.

### Memory

The banks take 256 of the 384 KB, and everything else has to fit into the 128 KB in front of them (`main/iq_radio.h`, `main/iq_memory.ld`). That is why `sdkconfig.defaults` moves so much to the flash, and why the buffers of the radio test library lie in the gaps between the tables. About 4 KB remain.

### Compared with the freq-player branch

| | Master branch | `freq-player` |
| --- | --- | --- |
| Pixels per line, colour | 684 | 588 |
| Steps of brightness | 256. The phase adds up exactly, only the samples are rounded to 64 phases | 32 |
| What the processor has to hit | The change of the bank, to about 1 us | Every pixel, to the cycle |
| Free processor time during the picture | About 1400 cycles per line, in one piece per three lines | None between the pixels, 1500 cycles in two gaps |
| Moving pattern in coloured areas, received | 0.7 to 0.8 | 2.8 |
| Free fast memory | About 4 KB | Plenty |

The pattern is the mean change from frame to frame of a still camera picture, received the same way on the same day.

## OSD

A prototype of the text a flight controller shows: 53x20 characters, the grid of Walksnail goggles, with the characters of Betaflight. The contents are made up; nothing reads them from a flight controller yet.

- The text is drawn into the rows of the camera, after the camera has delivered them and before they are sent. There is no picture memory. A changed character shows in the next field.
- A character is 12 pixels wide and 28 rows high, 14 in each field. The 53 columns take 636 of the 684 pixels.
- It is drawn in the time that is left when the three lines of a bank are ready. A full row of 53 different characters takes 1000 to 1200 cycles. So that there is no time lost on looking at pixels, every row of a character is a little function that only writes. `tools/make_osd_font.py` makes them from a font of esp32-cam-fpv. They take 19 KB.
- The first 160 characters of the font are there. The others only make the logo of Betaflight, and there is no memory for them.
- What is not ready in time is left out. `status` counts such rows. There were none, not even with all 1060 characters.

To make the characters again: `python tools/make_osd_font.py <esp32-cam-fpv>/assets_gs/osd_fonts/WS_BFx1_Blinder_24.png 12`.

## Camera

![The ESP32-C5 camera board](doc/camera.jpg)

It is the same camera board that the [hx-esp32-cam-fpv](https://github.com/RomanLut/hx-esp32-cam-fpv) project uses as its [ESP32-C5 air unit](https://github.com/RomanLut/hx-esp32-cam-fpv/blob/master/doc/air_unit_esp32c5.md). The board is designed by **us3r-d0e5nt-3x1st** and maintained in the repository [esp32c5-airunit-nano](https://github.com/us3r-d0e5nt-3x1st/esp32c5-airunit-nano).

- The C5 makes the 24 MHz clock of the OV5640 from its crystal. The sensor is set to exactly 50 pictures/s, so a picture of the camera lasts exactly as long as a field. The two are lined up once and stay in step. The capture starts anew before every picture, so a lost edge of the pixel clock spoils one field only.
- The sensor delivers 684x288 pixels as YUYV, cut out from the middle of its 16:9 picture so that a 4:3 screen shows the right proportions. A quarter of the width of the view is lost.
- The parallel input and the DMA write the rows into a ring of 24 rows without the processor. VSYNC and HREF are not connected: the sensor stops its pixel clock between the rows and pictures, and the long pause marks the start of a picture.
- The transmitter sends each row about 0.5 to 1.3 ms after the camera has delivered it. No picture is stored.
- The two fields show different rows, 572 together, as with an analog camera. The sensor still sends only 288 rows per picture: before every second one it moves its cut-out down by almost half a line. The two positions are stored in the sensor as register groups, so one short I2C write per field changes between them, and the I2C hardware sends it without the processor.

## Colour

- PAL needs a colour carrier of 4.43 MHz on top of the brightness. The loop calculates it for six pixels at a time: the carrier turns by almost a third of a period per pixel, so the values of three pixels add up to nearly zero, and one multiplication per colour is enough. `main/iq_signal.h` explains it.
- The colour carrier needs the 25 Hz that PAL adds to 283.75 periods per line. Without them the dots of the two fields do not cancel. In a simulation this made the pattern in coloured areas 1.7 times as strong.
- The colour is sent at half the strength of the standard. Receivers go by the burst, so the colours stay the same, and strong colours show about half the pattern.

## Which hardware helps

| Hardware | Used | Why |
| --- | --- | --- |
| DMA and parallel input | Yes, for the camera | They fill the ring without the processor. |
| Sample player of the radio | Yes | It sends without the processor, at an exact rate. |
| DMA to the player's memory | No | Something still has to calculate 40 million samples per second, so there is nothing to copy. |
| Vector instructions | No | The processor of the ESP32-C5 has none. |
| BitScrambler | No | It connects to SPI, UART, I2S, AES, SHA, ADC and the parallel port, not to the radio, and it cannot multiply. |
| I2S | No | It ends at the pins, not at the radio. |

## Console

The transmitter turns on by itself after every start, so connect the antenna before the power. `tx off` stops it until the next start.

| Command | Meaning |
| --- | --- |
| `tx on`, `tx off` | Send the picture, or stop. |
| `source cam`, `source test` | Camera (default) or test picture. |
| `osd flight`, `osd full`, `osd off` | Text over the camera picture: what a flight controller might show (default), a completely full screen, or none. |
| `chroma <10..120>` | Strength of the colour carrier in % of the standard, 50 after a start. |
| `color on`, `color off` | Colour (default) or grey. |
| `interlace on`, `interlace off` | Both fields show different rows of the camera (default), or the same ones. |
| `freq 5658` | Frequency in MHz, 5180 to 5900. After a start it is 5825 (A3). |
| `amplitude 100` | Size of the samples, 1 to 500. It sets the [output power](#output-power). After a start it is 100, about 6 mW. |
| `status` | State and timing. |
| `cam` | Timing of the camera. Only with the transmitter off. |
| `bench` | Compares the fast sample loop with the plain one and measures both it and the player. Only with the transmitter off. |
| `reg 350b`, `reg 350b 10` | Reads or writes a register of the camera (hexadecimal). |

### Console of the freq-player branch

The same commands, except for `amplitude` and `bench`, which it does not have. `color off` also changes the pixels per line there, from 588 to 736. In addition:

| Command | Meaning |
| --- | --- |
| `backoff 60` | Output power: 0 (full power) to 80 (weakest), in steps of 0.25 dB. After a start it is 60, 15 dB below full power. That is a few mW at most, estimated and not measured. |
| `levels -23 -10` | Frequency of sync and black, in steps of about 154 kHz from the carrier. White is black + 31. These are the values after a start. |
| `grab` | Sends one picture of the camera to the console, brightness only, half as wide, as raw bytes after a line `GRAB 294 288`. Only with the transmitter off, and only over UART0, not over the USB port of the chip. |

The sections about output power and harmonics below are about the master branch.

## Output power

**The firmware is set to about 6 mW by default** (`amplitude 100`). `amplitude` changes it until the next start:

| Amplitude | Power on A3 (5825 MHz) |
| --- | --- |
| 100 (default) | about 6 mW |
| 200 | about 25 mW |
| 400 | about 70 mW |
| 500 (maximum) | about 100 mW |

The radio's test hardware sends the samples without the Wi-Fi driver, so the chip does not know the power in mW. It was measured by comparison with Wi-Fi, without a power meter:

- A test firmware sent Wi-Fi packets (6 Mbit/s) from the same board on channel 165, which is the frequency of A3. The Wi-Fi driver sets its power in dBm: 10 dBm (10 mW) and 18 dBm (63 mW), the most it allows on this channel.
- An RTL8822BU adapter recorded raw samples of the Wi-Fi packets and of the analog signal, with the same fixed gain and nothing moved. The power was calculated from the samples; for Wi-Fi only while a packet was on air.
- The received power changes by several dB within seconds. So both antennas and several recordings of 3 s were averaged, and Wi-Fi and analog took turns twice.
- 500 was compared with 400 only, not with Wi-Fi.

The values are right to about a factor of 2.

## Harmonics

Signals near the channel were measured with the same adapter, in pieces of 5 MHz, by switching the transmitter on and off. Relative to the strongest piece of the signal at 6 mW, and to the piece in the middle at 100 mW:

| Distance from A3 | 6 mW | 100 mW |
| --- | --- | --- |
| 10 MHz | -11 to -13 dB, the edge of the FM signal | -9 dB (only below A3 measured) |
| 20 MHz | below about -46 dB | -39 dB below A3, below about -43 dB above it |
| 30 to 80 MHz | below about -43 dB | below about -43 dB (only 40 MHz below A3 measured) |

"Below" means that nothing was clearly visible above the noise of the receiver.

**The harmonics themselves, at 11.65 GHz and 17.5 GHz, were not measured.** The adapter does not receive there; it takes a spectrum analyzer for at least 12 GHz. Every transmitter makes some, and they may grow with the power. An external amplifier would need a filter behind it.

## Is digital transmission possible?

In principle yes, because the sample player can send any waveform. It would not give a better picture than the Wi-Fi of the same chip. These are estimates, nothing was built.

HDZero shows how it can work: every block of 8x8 pixels is compressed on its own (DCT) to a fixed number of bits, and sent with OFDM and 16QAM, without error correction. A wrong bit spoils only one block. 960x720 at 60 fps takes about 80 Mbit/s and up to 27 MHz.

- **Processor.** At 640x480 and 25 fps the ESP32-C5 has about 31 cycles per pixel, for the compression, the modulation and 40 million samples per second. OFDM alone would take nearly all of them.
- **Receiver.** An RTL8812BU on USB 2 delivers 5 million samples per second without gaps. With the method of HDZero that is about 15 Mbit/s, or 640x480 at 25 fps. USB 3 lifts this limit, but not the one of the processor.

Wi-Fi does this better: the chips on both sides modulate and correct errors in hardware, and the camera compresses to JPEG by itself. This is what [hx-esp32-cam-fpv](https://github.com/RomanLut/hx-esp32-cam-fpv) does, with up to 1280x720 at 30 fps on the same board.

## Open

- The OSD needs a source, for example MSP DisplayPort over UART. Interrupts are off while the picture is sent, so the bytes would have to be collected by the UART's buffer or by DMA and be read once per field.

# References

hx-esp32-cam-fpv, digital video with the same camera board; its ground station has the Analog mode used for the tests: https://github.com/RomanLut/hx-esp32-cam-fpv

esp32c5-airunit-nano, the camera board: https://github.com/us3r-d0e5nt-3x1st/esp32c5-airunit-nano

ESPIQ, describes the I/Q sample player of the ESP32-C5: https://github.com/Andste82/espiq

zsdr, raw I/Q transmission with ESP32 chips: https://github.com/cyber-murmel/zsdr

c5-bench-vtx, analog video from an ESP32-C5 by writing the frequency register, as in the `freq-player` branch: https://github.com/zerowidth/c5-bench-vtx

The signal was received and measured with an RTL8812BU/RTL8822BU USB Wi-Fi adapter, used as a software defined radio. Related projects:

devourer, the userspace driver for the adapter, used by the receiver: https://github.com/OpenIPC/devourer

wifi-sdr, raw I/Q samples from the RTL8812BU: https://github.com/snokvist/wifi-sdr

fpvDROID, analog and HDZero FPV receiver for Android with the RTL8812BU: https://github.com/apoorv1in/fpvDROID; its documentation describes the signal of HDZero
