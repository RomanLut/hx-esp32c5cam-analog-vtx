"""Writes main/fm_play_color.S. Usage: python tools/make_play_color.py

Every pixel has to take the same number of cycles, with the work for later pixels in the gaps. That is easier to
get right in a script than by hand.

The register for the frequency is slow. Measured on the chip, cycles from one write to the next:
  k instructions, no load               1 + k, but at least 15
  up to 16 instructions, then 1..3 loads   21: the first load waits until the write is done
Reading the cycle counter waits in the same way. So a gap of 21 cycles has room for three loads, and all pixels can be
equally far apart. A longer gap for all the loads would be a hole in the colour carrier in every group, and a receiver
shows such holes as a moving pattern in areas of strong colour.
"""
import pathlib

PIXEL_CYCLES = 21               # kColorPixelCycles in color_signal.h
GROUP_CYCLES = 12 * PIXEL_CYCLES
LOAD_GAP_INSTRUCTIONS = 16      # as many fit before a load or before the cycle counter is read

# a0 pixels, a1 factors, a2 register, a3 strength bits, a4 black level, a5 K, a6 end of the pixels, a7 start cycle
T = 't0'                                # the value of the next pixel
MASK = 't1'
WORDS = ['t2', 't3', 't4', 't5', 't6', 's9']
FACTORS = [['s1', 's2', 's3', 's4'], ['s5', 's6', 's7', 's8']]     # for each half. Later the wave is in them
TEMP = 's10'
WAIT = 's11'
FIRST = 's0'                            # the value of the first pixel of the next group
SAVED = ['gp'] + [f's{n}' for n in range(12)]


def start_wave(half):
    """The first two values of the wave for half a group, left in factors 0 and 2. Two factors come with one load."""
    a, b, c, d = FACTORS[half]
    word = WORDS[3 * half + 1]
    code = [line for low, high in ((a, b), (c, d)) for line in (f'srai {high}, {low}, 16', f'slli {low}, {low}, 16', f'srai {low}, {low}, 16')]
    return code + [f'slli {TEMP}, {word}, 16', f'srli {TEMP}, {TEMP}, 24', f'addi {TEMP}, {TEMP}, -128',
                   f'mul  {a}, {a}, {TEMP}', f'mul  {c}, {c}, {TEMP}',
                   f'srli {TEMP}, {word}, 24', f'addi {TEMP}, {TEMP}, -128',
                   f'mul  {b}, {b}, {TEMP}', f'mul  {d}, {d}, {TEMP}',
                   f'add  {a}, {a}, {b}', f'add  {c}, {c}, {d}']


def wave(half, n):
    """The register with value n of the wave. The oldest of three makes room for the next."""
    a, b, c, _ = FACTORS[half]
    return (a, c, b)[n % 3]


def pixel(n, to=T):
    """The value of a pixel, from its byte and the wave. Also the next value of the wave, if this half needs one."""
    half, k = divmod(n, 6)
    word = WORDS[n // 2]
    x = wave(half, k)
    code = [f'andi {to}, {word}, 0xff', f'slli {to}, {to}, 9'] if n % 2 == 0 else [f'and  {to}, {word}, {MASK}', f'srli {to}, {to}, 7']
    code += [f'add  {to}, {to}, {x}', f'add  {to}, {to}, a4', f'srai {to}, {to}, 12', f'andi {to}, {to}, 0x3ff', f'or   {to}, {to}, a3']
    if 1 <= k <= 4:
        # The product comes first: its result is ready one cycle late.
        after = wave(half, k + 1)
        assert after == wave(half, k - 2 + 3)
        before = wave(half, k - 1)
        # x[k + 1] = K x[k] - x[k - 1], in the register of x[k - 2]
        code = [f'mul  {after}, {x}, a5'] + code + [f'srai {after}, {after}, 10', f'sub  {after}, {after}, {before}']
    return code


# Loads behind the instructions of a gap. a0 and a1 belong to the group that is being sent.
LOADS = {0: [f'lw   {WORDS[4]}, 16(a0)', f'lw   {FACTORS[1][0]}, 8(a1)', f'lw   {FACTORS[1][2]}, 12(a1)'],
         2: [f'lw   {WORDS[2]}, 8(a0)', f'lw   {WORDS[3]}, 12(a0)', f'lw   {WORDS[5]}, 20(a0)'],
         5: [f'lw   {WORDS[1]}, 28(a0)', f'lw   {FACTORS[0][0]}, 16(a1)', f'lw   {FACTORS[0][2]}, 20(a1)'],
         7: [f'lw   {WORDS[0]}, 24(a0)'],
         10: [f'csrr {WAIT}, cycle']}
# Gaps that calculate the start of the wave for the next half.
WAVE_GAPS = {1: 1, 2: 1, 3: 1, 4: 1, 6: 0, 7: 0, 8: 0, 9: 0}


def check_products(code):
    for line, following in zip(code, code[1:]):
        if line.startswith('mul'):
            result = line.split()[1].rstrip(',')
            assert result not in following.replace(',', ' ').split()[2:], (line, following)


def group():
    """Sends the pixels of a group. The value of the first one is ready in FIRST."""
    out = [f'    sw   {FIRST}, 0(a2)']
    work = {}
    for n in range(11):
        code = pixel(n + 1)
        loads = LOADS.get(n, [])
        room = LOAD_GAP_INSTRUCTIONS if loads else PIXEL_CYCLES - 1
        if n == 9:
            code += ['addi a0, a0, 24', 'addi a1, a1, 16', f'addi a7, a7, {GROUP_CYCLES}']
        if n == 10:
            code += pixel(0, FIRST)
        if n in WAVE_GAPS:
            half = WAVE_GAPS[n]
            queue = work.setdefault(half, start_wave(half))
            while queue and len(code) < room:
                code.append(queue.pop(0))
        assert len(code) <= room, (n, len(code))
        check_products(code)
        if not loads:
            code += ['nop'] * (room - len(code))
        out += [f'    /* pixel {n + 1} */'] + ['    ' + line for line in code + loads] + [f'    sw   {T}, 0(a2)']
    assert not any(work.values())
    return out


# Jumps into the row of nops before the loop so that the next write comes at the time in a7. WAIT is the time of the
# counter. If it is too late already, there is no nop: the jump must not go further, into the instructions behind them.
START_ON_TIME = [f'    sub  {WAIT}, a7, {WAIT}', f'    srai {TEMP}, {WAIT}, 31', f'    not  {TEMP}, {TEMP}', f'    and  {WAIT}, {WAIT}, {TEMP}',
                 f'    slli {WAIT}, {WAIT}, 2', f'    sub  {WAIT}, gp, {WAIT}', f'    jr   {WAIT}']

frame = (4 * len(SAVED) + 15) // 16 * 16
lines = ['''/* Written by tools/make_play_color.py, do not edit.
 *
 * void fm_play_color(const uint32_t* pixels, const vtx::ColorGroup* factors, volatile uint32_t* reg, uint32_t high_bits,
 *                    int32_t black, int32_t wave, const uint32_t* pixels_end, uint32_t start_cycle)
 *
 * Sends YUYV pixels to the frequency field of the radio's tone generator, from start_cycle on. color_signal.h explains
 * the calculation. black is the level in steps, << 12, plus a half. The loop loads up to 32 bytes behind pixels_end.
 */
    .option norvc
    .option norelax
    .section .iram1.fm_play_color, "ax", @progbits
    .balign 4
    .global fm_play_color
    .type fm_play_color, @function

fm_play_color:''', f'    addi sp, sp, -{frame}']
lines += [f'    sw   {r}, {4 * n}(sp)' for n, r in enumerate(SAVED)]
lines += [f'    li   {MASK}, 0xff0000', f'    lw   {WORDS[0]}, 0(a0)', f'    lw   {WORDS[1]}, 4(a0)']
lines += [f'    lw   {FACTORS[0][0]}, 0(a1)', f'    lw   {FACTORS[0][2]}, 4(a1)']
lines += ['    ' + line for line in start_wave(0) + pixel(0, FIRST)]
lines += [f'''
    /* Every group starts by the cycle counter: waits until less than 32 cycles are left, then jumps over the nops that
     * are too many. Without this the DMA of the camera delays some loads by a few cycles, the lines get different
     * lengths, and the colour carrier drifts away from its phase: one cycle is 7 degrees. */
    la   gp, 3f
1:
    csrr {WAIT}, cycle
    sub  {WAIT}, a7, {WAIT}
    addi {WAIT}, {WAIT}, -24
    bgez {WAIT}, 1b
    csrr {WAIT}, cycle
    /* In the loop there are two instructions here. */
    nop
    nop''']
lines += START_ON_TIME
lines += ['''    .balign 4
    .rept 32
    nop
    .endr
3:''']
lines += group()
# The counter was read before the last pixel, because reading it here would wait for that write.
lines += ['    beq  a0, a6, 4f'] + START_ON_TIME + ['4:']
lines += [f'    lw   {r}, {4 * n}(sp)' for n, r in enumerate(SAVED)]
lines += [f'    addi sp, sp, {frame}', '    ret', '    .size fm_play_color, . - fm_play_color', '']
path = pathlib.Path(__file__).parent.parent / 'main' / 'fm_play_color.S'
path.write_text('\n'.join(lines), newline='')
