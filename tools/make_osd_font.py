"""Writes main/osd_font.S, the characters of the OSD as program code.

Usage: python tools/make_osd_font.py <font.png> <pixels per character> [preview.png]

The font is one of esp32-cam-fpv (assets_gs/osd_fonts). After the way over the air a character is only some 5 samples wide.
WS_BFx1_Blinder_24.png, with its tall letters, was the easiest to read then. Wider strokes made it worse. A font has 24x36
pixels per character, one below the other. The first 160 characters are taken; the others only make the logo of Betaflight, and memory is short. They become as
wide as asked and 28 rows high, 14 in each field.

Drawing one row of a character means writing some words of two pixels each, YUYV, and leaving the others alone. So each
different row of a character becomes a little function of nothing but store instructions, one per word. That is faster
than any loop that has to look at pixels.
"""
import pathlib
import sys
from collections import Counter

import numpy as np
from PIL import Image

CHARS, FONT_W, FONT_H, ROWS = 160, 24, 36, 28
TRANSPARENT, BLACK, GREY, WHITE = range(4)
LEVELS = {BLACK: 0, GREY: 120, WHITE: 235}
# The first seven, which the most words use, have short instructions. a0 is the address in the row of the picture.
REGISTERS = ['s0', 's1', 'a1', 'a2', 'a3', 'a4', 'a5', 's2', 's3']


def convert(path, width):
    """Returns the class of every pixel. Two pixels that share a word are both transparent or both not."""
    font = np.asarray(Image.open(path).convert('RGBA')).astype(float)[:CHARS * FONT_H] / 255
    font = font.reshape(CHARS, FONT_H, FONT_W, 4)
    alpha = font[..., 3]
    luma = font[..., :3] @ np.array([.299, .587, .114]) * alpha

    def shrink(images):
        return np.array([np.asarray(Image.fromarray((image * 255).astype('uint8')).resize((width, ROWS), Image.BOX)) for image in images]) / 255

    alpha, luma = shrink(alpha), shrink(luma)
    pixels = np.where(alpha < .45, TRANSPARENT, np.where(luma > .62, WHITE, np.where(luma > .3, GREY, BLACK)))
    # A black border around everything bright.
    bright = np.pad(pixels >= GREY, ((0, 0), (1, 1), (1, 1)))
    near = np.zeros(pixels.shape, bool)
    for dy in range(3):
        for dx in range(3):
            near |= bright[:, dy:dy + ROWS, dx:dx + width]
    pixels = np.where((pixels == TRANSPARENT) & near, BLACK, pixels)
    pairs = pixels.reshape(CHARS, ROWS, width // 2, 2)
    return np.where((pairs == TRANSPARENT) & (pairs != TRANSPARENT).any(-1, keepdims=True), BLACK, pairs)


def main():
    path, width = sys.argv[1], int(sys.argv[2])
    pairs = convert(path, width)
    if len(sys.argv) > 3:
        look = np.array([90, 0, 120, 235])[pairs].reshape(CHARS, ROWS, width).astype('uint8')
        sheet = np.concatenate([np.concatenate(list(look[n:n + 16]), 1) for n in range(0, CHARS, 16)], 0)
        Image.fromarray(sheet).resize((sheet.shape[1] * 3, sheet.shape[0] * 3), Image.NEAREST).save(sys.argv[3])

    glyphs = [[tuple(tuple(int(p) for p in pair) for pair in row) for row in glyph] for glyph in pairs]
    different = sorted({row for glyph in glyphs for row in glyph})
    use = Counter(pair for row in different for pair in row if pair[0] != TRANSPARENT)
    register = {pair: REGISTERS[n] for n, (pair, _) in enumerate(use.most_common())}

    # The rows of all characters in one list. A character often ends with the empty rows the next one begins with, so
    # each is put where it overlaps the list most.
    rows, start = [], {}
    left = list(range(CHARS))
    while left:
        best = (-1, 0)
        for n in left:
            for overlap in range(ROWS, -1, -1):
                if overlap <= len(rows) and rows[len(rows) - overlap:] == glyphs[n][:overlap]:
                    break
            if overlap > best[0]:
                best = (overlap, n)
        overlap, n = best
        start[n] = len(rows) - overlap
        rows += glyphs[n][overlap:]
        left.remove(n)

    out = [f'''/* Written by tools/make_osd_font.py from {pathlib.Path(path).name}, do not edit. Characters of {width}x{ROWS} pixels.
 *
 * void osd_draw(const vtx::OsdItem* items, const vtx::OsdItem* items_end, uint32_t* pixels, uint32_t row_offset)
 *
 * Draws one row of some characters into a row of the picture. Reads one item behind the last. row_offset is twice the row of the characters, 0..{ROWS - 1}.
 */
    .equ OSD_CHAR_ROWS, {ROWS}
    .section .iram1.osd_draw, "ax", @progbits
    /* Before the first alignment, or the linker takes its padding out again and moves everything behind it. */
    .option push
    .option norelax
    .balign 16
    /* No short instructions in the loop: with them it took 2 to 13 % longer, depending on its place in the memory. */
    .option norvc
    .global osd_draw
    .type osd_draw, @function
osd_draw:
    beq  a0, a1, 3f
    addi sp, sp, -32
    sw   ra, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    sw   s2, 12(sp)
    sw   s3, 16(sp)
    sw   s4, 20(sp)
    mv   t0, a0
    mv   t1, a1
    mv   t2, a2
    la   t3, osd_rows
    add  t3, t3, a3
    la   t4, 9f''']
    for pair, name in register.items():
        a, b = (LEVELS[p] for p in pair)
        out.append(f'    li   {name}, 0x{0x80008000 | b << 16 | a:08x}')
    out.append('''    lhu  t5, 0(t0)
    lhu  a0, 2(t0)
    add  t5, t5, t3
    lhu  t5, 0(t5)
    add  a0, a0, t2
    add  t5, t5, t4
    .balignl 16, 0x00000013   /* nop: without this the assembler fills with zeros here */
2:
    addi t0, t0, 4
    lhu  t6, 0(t0)          /* of the next character, also behind the last: where its rows begin in osd_rows */
    lhu  s4, 2(t0)          /* and its place in the row of the picture */
    jalr t5                 /* draws this one, at a0 */
    add  t6, t6, t3
    lhu  t5, 0(t6)
    add  a0, s4, t2
    add  t5, t5, t4
    bne  t0, t1, 2b
    lw   ra, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    lw   s2, 12(sp)
    lw   s3, 16(sp)
    lw   s4, 20(sp)
    addi sp, sp, 32
3:
    ret

    /* Short instructions here, or the rows would take twice the memory. Each begins at a whole word. */
    .option rvc
9:''')
    offset, code = 0, {}
    for row in different:
        code[row] = offset
        for n, pair in enumerate(row):
            if pair[0] != TRANSPARENT:
                name = register[pair]
                out.append(f'    sw   {name}, {4 * n}(a0)')
                offset += 2 if name in REGISTERS[:7] else 4
        out.append('    ret')
        offset += 2
        if offset % 4 != 0:
            out.append('    nop')
            offset += 2
    out += ['    .size osd_draw, . - osd_draw', f'    .if . - 9b != {offset}', '    .error "The assembler has made code of another length"', '    .endif', '    .option pop', '',
            '    /* Where the code of a row begins. In the fast memory like the code, but not to be executed. */',
            '    .section .dram1.osd_rows, "a", @progbits', '    .balign 4', 'osd_rows:']
    for n in range(0, len(rows), 16):
        out.append('    .half ' + ', '.join(str(code[row]) for row in rows[n:n + 16]))
    out += ['', '    /* Where the rows of a character begin, in bytes. */', '    .global osd_char_rows', '    .balign 4', 'osd_char_rows:']
    for n in range(0, CHARS, 16):
        out.append('    .half ' + ', '.join(str(2 * start[c]) for c in range(n, n + 16)))
    out.append('')
    (pathlib.Path(__file__).parent.parent / 'main' / 'osd_font.S').write_text('\n'.join(out), newline='')
    print(f'{len(different)} different rows, code {offset} bytes, tables {2 * len(rows) + 2 * CHARS} bytes, '
          f'{np.mean([sum(p[0] != TRANSPARENT for p in row) for row in rows if any(p[0] for p in row)]):.1f} words per row')


main()
