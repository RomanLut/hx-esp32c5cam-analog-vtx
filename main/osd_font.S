/* Written by tools/make_osd_font.py from WS_BFx1_Blinder_24.png, do not edit. Characters of 12x28 pixels.
 *
 * void osd_draw(const vtx::OsdItem* items, const vtx::OsdItem* items_end, uint32_t* pixels, uint32_t row_offset)
 *
 * Draws one row of some characters into a row of the picture. Reads one item behind the last. row_offset is twice the row of the characters, 0..27.
 */
    .equ OSD_CHAR_ROWS, 28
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
    la   t4, 9f
    li   s0, 0x80008000
    li   s1, 0x80eb80eb
    li   a1, 0x80788000
    li   a2, 0x80008078
    li   a3, 0x80eb8000
    li   a4, 0x800080eb
    li   a5, 0x80eb8078
    li   s2, 0x80788078
    li   s3, 0x807880eb
    lhu  t5, 0(t0)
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
9:
    ret
    nop
    sw   a1, 20(a0)
    ret
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 16(a0)
    sw   a3, 20(a0)
    ret
    nop
    sw   s0, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 16(a0)
    sw   s2, 20(a0)
    ret
    sw   s0, 16(a0)
    sw   a5, 20(a0)
    ret
    nop
    sw   s0, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   s0, 16(a0)
    sw   s3, 20(a0)
    ret
    sw   s0, 16(a0)
    sw   s1, 20(a0)
    ret
    nop
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a1, 16(a0)
    sw   s3, 20(a0)
    ret
    sw   a3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 16(a0)
    sw   a3, 20(a0)
    ret
    nop
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 12(a0)
    sw   a3, 16(a0)
    sw   a1, 20(a0)
    ret
    sw   s0, 12(a0)
    sw   a3, 16(a0)
    sw   a4, 20(a0)
    ret
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 12(a0)
    sw   s2, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 12(a0)
    sw   a4, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   a1, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   a5, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   a3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   a3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   a3, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   a5, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   a1, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a1, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 8(a0)
    sw   a4, 12(a0)
    ret
    nop
    sw   a1, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   a5, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a3, 8(a0)
    sw   a4, 12(a0)
    ret
    nop
    sw   a3, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a3, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a3, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   a4, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s2, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   a4, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   a4, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   a4, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   s3, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    sw   s2, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    sw   a4, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   s0, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   s0, 12(a0)
    sw   a5, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   a1, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   a5, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   a4, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   s1, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   a1, 12(a0)
    sw   a3, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   a1, 12(a0)
    sw   a3, 16(a0)
    sw   a4, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   a1, 12(a0)
    sw   a5, 16(a0)
    sw   a4, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   a1, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   a5, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   a4, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a3, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   a2, 8(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a1, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a2, 8(a0)
    sw   a3, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a2, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   a5, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   a3, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a3, 4(a0)
    sw   a1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   s2, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   a3, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   a3, 4(a0)
    sw   a5, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a3, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   s1, 12(a0)
    sw   a3, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s2, 12(a0)
    sw   a5, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   s0, 0(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 12(a0)
    sw   a1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s3, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s3, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   a1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   a3, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   a1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   a4, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a5, 8(a0)
    sw   s1, 12(a0)
    sw   a5, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    sw   a5, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    sw   s1, 12(a0)
    sw   a3, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a1, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    sw   a5, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   a1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    sw   a1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   a1, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   a1, 8(a0)
    sw   s2, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   a1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   s2, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   a5, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   a4, 8(a0)
    sw   a2, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   a1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a1, 8(a0)
    sw   a1, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a2, 8(a0)
    sw   a2, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a2, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a5, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a5, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s3, 8(a0)
    sw   s2, 12(a0)
    sw   a1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   a3, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a1, 8(a0)
    sw   s0, 12(a0)
    sw   a1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    sw   a3, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    sw   a3, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s2, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s2, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a5, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a4, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a4, 8(a0)
    sw   a1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s3, 8(a0)
    sw   s2, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s3, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s3, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   a3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a1, 8(a0)
    sw   a4, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a2, 8(a0)
    sw   a5, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a4, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a4, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   a1, 8(a0)
    sw   s3, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   a3, 8(a0)
    sw   a4, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s2, 8(a0)
    sw   s3, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   a5, 8(a0)
    sw   a2, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   a4, 8(a0)
    sw   s2, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   a4, 8(a0)
    sw   s3, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   a4, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a3, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a2, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a2, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a2, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   s2, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a5, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a5, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a5, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a4, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   a5, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s2, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a5, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   s2, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   a4, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   a1, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   s2, 12(a0)
    sw   s2, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   a2, 8(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   a2, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    sw   a4, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   a1, 8(a0)
    sw   a3, 12(a0)
    sw   a3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 12(a0)
    sw   a1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 12(a0)
    sw   a3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   a1, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   s2, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   a5, 8(a0)
    sw   a4, 12(a0)
    sw   a1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   a5, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s2, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   a2, 8(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   a5, 8(a0)
    sw   s2, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   a5, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   a4, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   a5, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s2, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 12(a0)
    sw   a5, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a1, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a3, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   a4, 4(a0)
    sw   a4, 8(a0)
    sw   s3, 12(a0)
    sw   a5, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   a4, 4(a0)
    sw   a4, 8(a0)
    sw   s3, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   a4, 4(a0)
    sw   s3, 8(a0)
    sw   s3, 12(a0)
    sw   a5, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a5, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a5, 16(a0)
    sw   a4, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   a5, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   a5, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   a2, 8(a0)
    sw   a5, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   a4, 8(a0)
    sw   a1, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s0, 4(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   a1, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a1, 4(a0)
    sw   a2, 8(a0)
    ret
    sw   a3, 0(a0)
    sw   a1, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a1, 4(a0)
    sw   a2, 8(a0)
    sw   s3, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   s3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    ret
    sw   a3, 0(a0)
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    sw   a4, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   a4, 12(a0)
    sw   a4, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   s1, 12(a0)
    sw   a3, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a2, 4(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a2, 4(a0)
    sw   a1, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a2, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a2, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   a3, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a2, 4(a0)
    sw   a3, 8(a0)
    sw   a4, 12(a0)
    sw   a3, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a2, 4(a0)
    sw   a5, 8(a0)
    sw   a4, 12(a0)
    sw   a3, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s2, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   s2, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s2, 4(a0)
    sw   a4, 8(a0)
    sw   a4, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s2, 4(a0)
    sw   s3, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s2, 4(a0)
    sw   s3, 8(a0)
    sw   s2, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a3, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a3, 16(a0)
    sw   a4, 20(a0)
    ret
    sw   a3, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s3, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a3, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    ret
    sw   a3, 0(a0)
    sw   a5, 4(a0)
    sw   s2, 8(a0)
    sw   a3, 12(a0)
    sw   a3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 0(a0)
    sw   a5, 4(a0)
    sw   a5, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a5, 4(a0)
    sw   a5, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a5, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   s3, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a5, 4(a0)
    sw   a5, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a5, 4(a0)
    sw   a4, 8(a0)
    sw   a1, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   a1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a3, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   s2, 8(a0)
    sw   a3, 12(a0)
    sw   a3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   a5, 8(a0)
    sw   a3, 12(a0)
    sw   a3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   a5, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   a5, 8(a0)
    sw   a4, 12(a0)
    sw   a3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   a4, 8(a0)
    sw   a4, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   s3, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   s3, 8(a0)
    sw   s3, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    sw   a3, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    sw   a3, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    sw   a5, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a5, 16(a0)
    sw   a4, 20(a0)
    ret
    sw   a3, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a3, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   a4, 20(a0)
    ret
    sw   a3, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 0(a0)
    sw   s3, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a3, 0(a0)
    sw   s1, 4(a0)
    sw   s2, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s1, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 0(a0)
    sw   s1, 4(a0)
    sw   a4, 8(a0)
    ret
    sw   a3, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a3, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a3, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a2, 0(a0)
    sw   a1, 20(a0)
    ret
    nop
    sw   a2, 0(a0)
    sw   s0, 4(a0)
    ret
    nop
    sw   a2, 0(a0)
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    ret
    sw   a2, 0(a0)
    sw   a2, 4(a0)
    sw   s2, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a2, 0(a0)
    sw   a2, 4(a0)
    sw   a5, 8(a0)
    sw   a1, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   a1, 4(a0)
    sw   a2, 8(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    sw   s3, 12(a0)
    sw   s2, 16(a0)
    sw   a4, 20(a0)
    ret
    sw   s2, 0(a0)
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    sw   s3, 12(a0)
    sw   s3, 16(a0)
    sw   a4, 20(a0)
    ret
    sw   s2, 0(a0)
    sw   a3, 4(a0)
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   a5, 16(a0)
    sw   a4, 20(a0)
    ret
    sw   s2, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s2, 0(a0)
    sw   s2, 4(a0)
    sw   a2, 8(a0)
    ret
    sw   s2, 0(a0)
    sw   s2, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   s2, 16(a0)
    sw   s2, 20(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   s2, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s2, 12(a0)
    sw   s3, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    sw   s3, 12(a0)
    sw   a4, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   a4, 4(a0)
    ret
    sw   s2, 0(a0)
    sw   a4, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   s0, 4(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a5, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   a3, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   a4, 12(a0)
    sw   a3, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   a4, 12(a0)
    sw   a3, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   s1, 12(a0)
    sw   a3, 16(a0)
    sw   a4, 20(a0)
    ret
    sw   a5, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    sw   a3, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   a3, 16(a0)
    sw   a4, 20(a0)
    ret
    sw   a5, 0(a0)
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   a3, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   a3, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a5, 0(a0)
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    sw   s3, 12(a0)
    sw   a3, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a5, 0(a0)
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    sw   s1, 12(a0)
    sw   a3, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   a3, 4(a0)
    sw   s2, 8(a0)
    sw   s3, 12(a0)
    sw   a5, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   a5, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   a3, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   a5, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   s1, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    sw   a3, 12(a0)
    sw   a5, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    sw   a3, 12(a0)
    sw   s1, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a5, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a5, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   a4, 16(a0)
    sw   s0, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   a4, 4(a0)
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    sw   s0, 20(a0)
    ret
    sw   a5, 0(a0)
    sw   s3, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   a2, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   s1, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   s1, 16(a0)
    sw   s3, 20(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s3, 20(a0)
    ret
    sw   a4, 0(a0)
    ret
    sw   a4, 0(a0)
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   a2, 4(a0)
    sw   a1, 8(a0)
    sw   s2, 12(a0)
    sw   a1, 16(a0)
    sw   a2, 20(a0)
    ret
    sw   a4, 0(a0)
    sw   s3, 4(a0)
    sw   a5, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    sw   a4, 20(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   s3, 4(a0)
    sw   a5, 8(a0)
    sw   a5, 12(a0)
    sw   a2, 16(a0)
    sw   a4, 20(a0)
    ret
    sw   s3, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s3, 0(a0)
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s0, 4(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   a1, 8(a0)
    sw   s2, 12(a0)
    sw   s1, 16(a0)
    sw   a4, 20(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    sw   s1, 20(a0)
    ret
    nop
    .size osd_draw, . - osd_draw
    .if . - 9b != 11816
    .error "The assembler has made code of another length"
    .endif
    .option pop

    /* Where the code of a row begins. In the fast memory like the code, but not to be executed. */
    .section .dram1.osd_rows, "a", @progbits
    .balign 4
osd_rows:
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 252, 680, 680, 576
    .half 252, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 112
    .half 280, 944, 4216, 11784, 11700, 11720, 10900, 3696, 0, 0, 0, 0, 0, 0, 0, 8
    .half 80, 136, 180, 172, 352, 532, 456, 364, 172, 180, 136, 80, 8, 0, 0, 0
    .half 0, 0, 0, 0, 3620, 9980, 10332, 9276, 7108, 4716, 2692, 4448, 6240, 7108, 9092, 10332
    .half 9980, 3620, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3664
    .half 10948, 10960, 9860, 9860, 9860, 8604, 9000, 6648, 3620, 0, 0, 0, 0, 0, 0, 780
    .half 1668, 4184, 6796, 5920, 4048, 780, 568, 1008, 1440, 780, 2364, 1044, 3988, 8256, 8532, 3684
    .half 0, 0, 0, 0, 0, 0, 252, 1196, 2016, 2440, 4596, 6696, 8440, 8428, 6680, 6744
    .half 6728, 6728, 6976, 5500, 3684, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 252, 1008, 1392, 1392, 1508, 772, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 260, 1032, 1392, 1392, 1244, 252, 0
    .half 0, 0, 0, 780, 4096, 7808, 9592, 10640, 8560, 4504, 3556, 2456, 976, 680, 560, 252
    .half 3696, 8544, 5236, 10000, 5200, 5268, 3696, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 3672, 10740, 9936, 9868, 9868, 9868, 9732, 3672, 0, 0
    .half 0, 0, 0, 3620, 9988, 11184, 11100, 8416, 4408, 2400, 2400, 2400, 2400, 752, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3664, 5348, 6824, 6784, 10740, 6784
    .half 6776, 6784, 6812, 5304, 3672, 0, 0, 0, 0, 0, 3620, 9980, 11176, 11028, 8088, 4248
    .half 2956, 2948, 2408, 2060, 772, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 3696, 11632, 11632, 3696, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 252, 592, 680, 680, 680, 1188, 1548, 2060, 1360, 752
    .half 0, 0, 0, 252, 1244, 1392, 1392, 1008, 252, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 780
    .half 4340, 7824, 7824, 5588, 3696, 252, 576, 576, 576, 576, 576, 576, 576, 576, 576, 576
    .half 576, 3924, 11652, 11652, 3924, 576, 576, 576, 576, 576, 576, 576, 576, 576, 576, 576
    .half 252, 576, 576, 576, 576, 576, 576, 576, 576, 576, 576, 576, 576, 252, 252, 576
    .half 576, 576, 576, 576, 576, 576, 576, 576, 576, 576, 576, 252, 584, 1272, 2224, 2236
    .half 4892, 7480, 7496, 5800, 4800, 5984, 7132, 5376, 3696, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 252, 576, 680, 680, 576, 252
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3696, 8360, 10204, 10352, 10640
    .half 3696, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 780, 1520, 2224, 2224
    .half 780, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3628, 5152, 7132
    .half 7324, 4800, 4532, 7092, 7480, 4756, 3304, 2224, 1244, 576, 252, 0, 0, 0, 268, 1060
    .half 1764, 1788, 2600, 4704, 7276, 9220, 10152, 8040, 8072, 8100, 8024, 8024, 8056, 8100, 7900, 7900
    .half 10096, 9592, 3696, 0, 0, 0, 0, 0, 252, 1000, 2176, 1548, 1432, 1432, 880, 296
    .half 188, 296, 392, 880, 1432, 1496, 1548, 1636, 772, 0, 0, 0, 0, 0, 0, 252
    .half 576, 680, 680, 680, 3940, 6600, 6600, 4376, 1244, 680, 680, 680, 252, 0, 0, 0
    .half 0, 0, 0, 0, 0, 252, 680, 680, 680, 560, 252, 0, 0, 252, 680, 680
    .half 680, 576, 252, 0, 0, 0, 0, 0, 0, 0, 0, 252, 680, 680, 680, 672
    .half 252, 0, 0, 252, 680, 680, 680, 680, 1188, 1548, 1884, 772, 0, 0, 0, 3608
    .half 10884, 11736, 11300, 8592, 11140, 11552, 11772, 11220, 10932, 11672, 11748, 9708, 7240, 7016, 5316, 10916
    .half 11684, 11476, 3824, 304, 112, 0, 0, 0, 252, 592, 680, 680, 680, 680, 680, 680
    .half 680, 680, 680, 680, 680, 592, 252, 576, 680, 680, 592, 252, 0, 0, 0, 0
    .half 0, 780, 1908, 1944, 1944, 4460, 6616, 6600, 4432, 2632, 4420, 6380, 7780, 6364, 4656, 3028
    .half 3040, 2964, 780, 0, 0, 0, 0, 0, 3696, 9360, 10304, 9808, 9820, 9848, 9832, 10700
    .half 6924, 4080, 1984, 2656, 3252, 4680, 5888, 6856, 9024, 3640, 0, 0, 0, 0, 0, 260
    .half 1096, 1656, 2844, 3096, 2976, 1272, 696, 696, 696, 696, 696, 696, 1096, 2912, 3556, 2912
    .half 780, 0, 0, 0, 0, 0, 260, 532, 628, 1312, 1624, 2136, 1972, 2668, 3228, 4668
    .half 5904, 7824, 7824, 6600, 3824, 448, 312, 112, 0, 0, 0, 0, 0, 780, 3556, 3556
    .half 3348, 3124, 3108, 3124, 3520, 3556, 2556, 856, 224, 224, 856, 3076, 3532, 3520, 780, 0
    .half 0, 0, 0, 0, 792, 5084, 6600, 4360, 856, 344, 448, 512, 512, 620, 696, 1244
    .half 1636, 1592, 2060, 2060, 2692, 772, 0, 0, 0, 0, 0, 0, 0, 112, 144, 344
    .half 552, 1300, 4492, 6240, 5944, 4972, 1656, 1120, 468, 288, 112, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 780, 5056, 6572, 5056, 780, 780, 4324, 6572, 6572, 3684, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 112, 3728, 7308, 7808, 10828, 8956, 8840, 4392, 1736
    .half 1208, 260, 0, 0, 0, 0, 0, 0, 0, 0, 780, 2224, 2224, 2224, 4128, 10860
    .half 9608, 8872, 5676, 4308, 1508, 772, 0, 0, 0, 0, 0, 0, 0, 0, 772, 4476
    .half 6480, 7764, 6616, 5732, 4548, 2936, 2936, 2508, 792, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 260, 708, 1336, 4580, 10844, 9608, 7704, 6496, 6124, 4144, 780, 0, 0, 0
    .half 0, 0, 0, 0, 0, 252, 384, 3840, 8800, 10828, 10860, 10844, 10812, 10780, 7948, 3796
    .half 252, 0, 0, 0, 0, 0, 0, 0, 0, 792, 2508, 3596, 2580, 2936, 5100, 7764
    .half 6528, 5764, 4292, 1452, 772, 0, 0, 0, 0, 0, 0, 0, 0, 260, 1076, 4520
    .half 9544, 8924, 8940, 6528, 7684, 6408, 5536, 5520, 3672, 0, 0, 0, 0, 0, 0, 0
    .half 0, 3684, 5568, 9532, 9452, 9500, 9592, 9184, 5656, 5216, 3808, 296, 112, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 260, 3956, 6452, 10796, 9624, 7856, 4956, 2508, 1416, 816
    .half 792, 0, 0, 0, 0, 0, 0, 0, 0, 252, 968, 1548, 4476, 7856, 10860, 9624
    .half 8972, 5748, 4260, 1452, 772, 0, 0, 0, 0, 0, 0, 0, 0, 0, 760, 2308
    .half 4844, 6632, 7856, 10844, 9576, 8780, 4276, 1000, 252, 0, 0, 0, 0, 0, 0, 0
    .half 0, 112, 296, 3892, 7964, 9260, 9516, 9468, 9500, 6956, 7736, 7736, 3684, 0, 0, 0
    .half 0, 0, 0, 0, 0, 260, 500, 648, 3972, 8576, 7736, 7748, 5116, 2872, 2000, 2208
    .half 1368, 752, 0, 0, 0, 0, 0, 0, 0, 752, 2288, 3116, 3460, 2184, 1132, 364
    .half 364, 1144, 2196, 3480, 3264, 2956, 752, 0, 0, 0, 0, 0, 0, 0, 772, 4036
    .half 7656, 6464, 5000, 4564, 6616, 9560, 8856, 8716, 4064, 892, 260, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 780, 2224, 4876, 5360, 6712, 6664, 8452, 9676, 3696, 252, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3620, 7872, 9640, 9660, 10288, 10448
    .half 10432, 10432, 10228, 8400, 3696, 0, 0, 0, 0, 0, 780, 1724, 5084, 7340, 9008, 10544
    .half 10172, 9964, 11392, 11376, 11408, 11460, 11360, 11208, 10340, 9488, 6512, 3684, 0, 0, 0, 0
    .half 0, 772, 1644, 2196, 2196, 2048, 2680, 2680, 3228, 3176, 4644, 6328, 7808, 7824, 7180, 9136
    .half 10384, 8988, 3640, 0, 0, 0, 0, 0, 780, 3520, 3556, 3444, 3200, 3148, 3188, 3364
    .half 3568, 3580, 3164, 3136, 3136, 3136, 3580, 3568, 3520, 780, 0, 0, 0, 0, 0, 3684
    .half 7668, 7748, 7420, 7212, 7132, 7132, 7148, 7148, 7148, 7148, 7132, 7132, 7212, 7792, 7724, 6396
    .half 3672, 0, 0, 0, 0, 0, 780, 3556, 3556, 3348, 3124, 3108, 3124, 3332, 3544, 3544
    .half 3124, 3108, 3108, 3124, 3556, 3556, 2912, 780, 0, 0, 0, 0, 0, 780, 2912, 2912
    .half 2820, 2704, 2692, 2692, 2704, 2912, 2912, 2728, 2704, 2692, 2692, 2692, 2692, 2612, 752, 0
    .half 0, 0, 0, 0, 3696, 7132, 7132, 7132, 7132, 7132, 7132, 7400, 7824, 7824, 7132, 7132
    .half 7132, 7132, 7132, 7132, 7116, 3696, 0, 0, 0, 0, 0, 260, 608, 608, 608, 608
    .half 608, 608, 608, 608, 608, 608, 608, 608, 608, 608, 608, 600, 252, 0, 0, 0
    .half 0, 0, 260, 608, 608, 608, 608, 608, 608, 608, 608, 608, 608, 608, 608, 1096
    .half 2568, 3508, 2812, 772, 0, 0, 0, 0, 0, 3696, 5968, 6040, 6072, 6088, 6088, 6156
    .half 6204, 6440, 6452, 6216, 6172, 6100, 6112, 6024, 6056, 5856, 3696, 0, 0, 0, 0, 0
    .half 772, 2060, 2060, 2060, 2060, 2060, 2060, 2060, 2060, 2060, 2060, 2060, 2060, 2068, 2248, 2248
    .half 2248, 780, 0, 0, 0, 0, 0, 3696, 10656, 11616, 11616, 11492, 11524, 11508, 11428, 11444
    .half 11344, 11284, 11328, 11328, 11312, 11268, 11252, 9692, 3696, 0, 0, 0, 0, 0, 3696, 7292
    .half 7512, 7512, 7624, 7076, 7076, 7000, 6940, 6940, 6904, 6888, 6888, 6872, 6856, 6856, 6836, 3696
    .half 0, 0, 0, 0, 0, 3684, 6512, 6560, 6380, 6012, 6012, 6012, 6012, 6572, 6560, 6424
    .half 5956, 5936, 5936, 5936, 5936, 5836, 3664, 0, 0, 0, 0, 0, 780, 5016, 7736, 9376
    .half 10416, 10320, 10320, 11540, 11540, 11540, 11540, 10320, 10400, 10672, 9392, 7792, 5100, 832, 136, 24
    .half 8, 0, 0, 0, 260, 988, 1580, 2080, 1932, 2756, 2668, 2620, 780, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 252, 576
    .half 680, 672, 252, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 252, 576, 680, 672, 252, 0
    .half 0, 0, 0, 772, 4492, 7724, 7724, 9348, 9152, 7228, 7464, 6408, 7624, 9424, 10592, 11580
    .half 11580, 11564, 10716, 9624, 7640, 3696, 0, 0, 0, 0, 0, 780, 3532, 3568, 3392, 3164
    .half 3164, 3148, 3200, 3568, 3532, 3420, 3176, 3188, 3200, 3164, 3136, 3004, 792, 0, 0, 0
    .half 0, 0, 3696, 7824, 7824, 5696, 3940, 680, 680, 680, 680, 680, 680, 680, 680, 680
    .half 680, 680, 672, 252, 0, 0, 0, 0, 0, 3696, 7132, 7132, 7132, 7132, 7132, 7132
    .half 7132, 7132, 7132, 7132, 7132, 7132, 7180, 7588, 5068, 2888, 780, 0, 0, 0, 0, 0
    .half 3640, 10368, 10624, 9300, 7164, 7164, 7196, 6012, 6280, 4788, 3216, 3408, 2768, 2888, 2196, 2184
    .half 1636, 772, 0, 0, 0, 0, 0, 3696, 10028, 10044, 10060, 10476, 10476, 10560, 10576, 9072
    .half 9040, 7036, 7056, 7556, 7544, 7544, 7356, 6012, 3684, 0, 0, 0, 0, 0, 3696, 7292
    .half 7340, 4816, 3316, 2832, 2236, 2224, 1656, 2224, 2224, 2780, 3240, 4800, 6040, 7180, 7132, 3696
    .half 0, 0, 0, 0, 0, 3696, 7292, 7292, 4772, 3188, 2716, 2832, 2224, 2224, 1656, 1244
    .half 680, 680, 680, 680, 680, 680, 252, 0, 0, 0, 0, 0, 780, 3568, 3580, 2528
    .half 856, 532, 512, 620, 688, 1236, 2104, 2060, 2792, 3288, 3580, 3580, 3580, 792, 0, 0
    .half 0, 0, 0, 252, 1244, 1656, 2224, 2048, 2744, 2668, 3176, 4800, 6040, 5856, 3696, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 112, 144, 196, 3684, 10764
    .half 9948, 9768, 9768, 9784, 9720, 3684, 0, 0, 0, 0, 0, 0, 0, 252, 976, 2196
    .half 5040, 7808, 9608, 10844, 8908, 4504, 2224, 1956, 2196, 780, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 252, 560, 680, 680, 252, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 252, 560, 680, 680, 576, 252, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3620, 6656, 9092, 9860, 9860
    .half 9860, 10220, 10960, 10892, 3664, 0, 0, 0, 0, 0, 0, 0, 752, 1368, 2856, 5116
    .half 6632, 7840, 9240, 8892, 8500, 3872, 476, 416, 260, 0, 0, 0, 0, 0, 0, 0
    .half 0, 752, 1352, 1776, 1484, 2376, 4200, 5184, 5168, 5252, 8344, 8328, 4004, 1380, 752, 0
    .half 0, 0, 0, 0, 0, 0, 780, 1872, 2148, 1684, 1284, 636, 540, 520, 636, 1256
    .half 2092, 2136, 2644, 780, 0, 0, 0, 0, 0, 0, 0, 0, 780, 1920, 2768, 4908
    .half 7452, 7440, 10688, 10688, 9440, 6216, 4924, 2768, 1920, 780, 0, 0, 0, 0, 0, 0
    .half 0, 0, 252, 680, 680, 252, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 780, 1656, 4232, 5464, 5588, 3924, 8148, 8272
    .half 8288, 8164, 4156, 8820, 8516, 8380, 8004, 8116, 9408, 5360, 3664, 0, 0, 0, 0, 252
    .half 1196, 2388, 3364, 2844, 1656, 3556, 3064, 1196, 576, 252, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 8, 64, 56, 48, 56, 56, 56, 56, 56
    .half 56, 56, 56, 56, 56, 48, 56, 64, 8, 0, 0, 0, 0, 0, 3696, 11800
    .half 11072, 11072, 11072, 11072, 11072, 11072, 11072, 11072, 11072, 11072, 11072, 11072, 11072, 11072, 11800, 3696
    .half 0, 0, 0, 0, 0, 3696, 11800, 11072, 11052, 11040, 11040, 11040, 11040, 11040, 11040, 11040
    .half 11040, 11040, 11040, 11052, 11072, 11800, 3696, 0, 0, 0, 0, 0, 3696, 11800, 11072, 3696
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3696, 11072, 11800, 3696, 0, 0
    .half 0, 0, 0, 3696, 11800, 11072, 3696, 3608, 3608, 3608, 3608, 3608, 3608, 3608, 3608, 3608
    .half 3608, 3696, 11072, 11800, 3696, 0, 0, 0, 0, 0, 3608, 11668, 11668, 11668, 11668, 11668
    .half 11668, 11668, 11668, 11668, 11668, 11668, 11668, 11668, 11668, 11668, 11668, 3608, 0, 0, 0, 0
    .half 0, 252, 780, 2492, 780, 732, 732, 732, 732, 732, 732, 732, 732, 732, 732, 732
    .half 732, 780, 1520, 780, 0, 0, 0, 0, 252, 880, 2224, 2912, 3376, 4816, 5968, 5968
    .half 5968, 5968, 5968, 5968, 5968, 6264, 4800, 3364, 2900, 2224, 780, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 780, 5068, 6600, 3696, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 780, 1656, 4232, 5464, 5588, 3924, 8148, 8272, 8288, 8164, 7916, 11116, 11156
    .half 10992, 11012, 10972, 11596, 8484, 3672, 0, 0, 0, 0, 252, 1008, 2888, 3544, 3432, 920
    .half 468, 468, 532, 512, 620, 1244, 2104, 2060, 3276, 5068, 6600, 5068, 780, 0, 0, 0
    .half 0, 0, 780, 2428, 4172, 5140, 3628, 3628, 3628, 3696, 3752, 3752, 3696, 3652, 740, 804
    .half 780, 780, 780, 780, 780, 0, 0, 0, 0, 252, 1008, 2888, 3544, 3052, 920, 344
    .half 920, 1536, 2888, 2900, 932, 364, 240, 3780, 6188, 5028, 3520, 780, 0, 0, 0, 0
    .half 0, 3672, 10740, 10244, 9896, 9896, 9896, 8200, 3672, 8680, 8680, 3672, 0, 0, 752, 4624
    .half 5836, 4696, 2592, 2288, 752, 0, 0, 0, 112, 296, 488, 600, 680, 680, 680, 680
    .half 560, 252, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 260, 392, 1324, 2248, 2800, 3124, 3108, 3124, 4940, 6584, 6344, 6264, 4772, 3148, 3148
    .half 3376, 2900, 2224, 780, 0, 0, 0, 0, 0, 252, 1008, 2236, 3556, 3176, 3176, 3176
    .half 3176, 2900, 2224, 2236, 4892, 6040, 5968, 5968, 6344, 5068, 2888, 780, 0, 0, 0, 0
    .half 0, 252, 1008, 2224, 3544, 4832, 6024, 6040, 5968, 6292, 5084, 3580, 2160, 868, 224, 856
    .half 2544, 3532, 3508, 772, 0, 0, 0, 0, 0, 780, 2844, 3544, 3052, 856, 224, 224
    .half 344, 1120, 1700, 1244, 672, 672, 560, 252, 1188, 1636, 1592, 772, 0, 0, 0, 0
    .half 0, 260, 892, 1752, 2260, 3468, 4728, 6232, 6232, 7252, 7252, 7252, 7252, 6232, 6232, 4728
    .half 3492, 2276, 1752, 780, 0, 0, 0, 0, 0, 260, 904, 2260, 2936, 4860, 7260, 7108
    .half 7108, 9284, 9168, 9168, 9332, 7132, 7132, 7292, 6308, 4548, 2260, 792, 0, 0, 0, 0
    .half 0, 252, 1008, 2924, 5084, 7528, 7148, 9316, 9120, 10608, 10608, 10608, 10608, 9104, 9316, 9300
    .half 7608, 5068, 2900, 780, 0, 0, 0, 0, 0, 252, 1008, 2224, 3544, 4744, 6252, 6232
    .half 4716, 3480, 2888, 1712, 956, 344, 224, 3768, 6188, 6548, 4984, 780, 0, 0, 0, 0
    .half 0, 3612, 10876, 3612, 3612, 0, 0, 0, 0, 252, 576, 560, 252, 0, 0, 0
    .half 0, 3612, 3612, 10876, 3612, 0, 0, 0, 0, 780, 4096, 7808, 9592, 10640, 8560, 4504
    .half 3556, 2456, 976, 680, 560, 252, 3696, 8224, 8240, 8180, 8180, 8652, 3696, 0, 0, 0
    .half 0, 780, 1656, 1520, 5056, 6140, 5716, 5448, 5396, 5552, 5612, 5612, 5448, 5448, 5396, 5716
    .half 5448, 5612, 5844, 5056, 780, 0, 0, 0, 0, 780, 1656, 1520, 5056, 6140, 5396, 5396
    .half 5396, 5552, 5612, 5612, 5448, 5448, 5396, 5716, 5448, 5612, 5844, 5056, 780, 0, 0, 0
    .half 0, 780, 1656, 1520, 5056, 6140, 5396, 5396, 5396, 5396, 5612, 5612, 5448, 5448, 5396, 5716
    .half 5448, 5612, 5844, 5056, 780, 0, 0, 0, 0, 780, 1656, 1520, 5056, 6140, 5396, 5396
    .half 5396, 5396, 5396, 5396, 5448, 5448, 5396, 5716, 5448, 5612, 5844, 5056, 780, 0, 0, 0
    .half 0, 780, 1656, 1520, 5056, 6140, 5396, 5396, 5396, 5396, 5396, 5396, 5396, 5396, 5396, 5716
    .half 5448, 5716, 5844, 5056, 780, 0, 0, 0, 0, 780, 1656, 1520, 5056, 6140, 5396, 5396
    .half 5396, 5396, 5396, 5396, 5396, 5396, 5396, 5396, 5396, 5396, 5844, 5056, 780, 0, 0, 0
    .half 0, 780, 1656, 1520, 5056, 6140, 5820, 5784, 5612, 5820, 5716, 5820, 5612, 5784, 5612, 5820
    .half 5612, 5820, 5844, 5056, 780, 0, 0, 0, 0, 3628, 5152, 9316, 9752, 10076, 9920, 9200
    .half 4112, 1404, 1392, 4020, 5332, 10268, 9880, 8632, 9752, 7132, 3696, 0, 0, 0, 0, 0
    .half 0, 260, 512, 488, 600, 680, 680, 680, 1188, 1592, 1592, 1592, 1592, 1592, 1592, 1592
    .half 1236, 680, 680, 688, 608, 512, 488, 260, 0, 0, 252, 968, 1548, 1188, 680, 680
    .half 688, 608, 608, 608, 512, 512, 512, 512, 512, 608, 608, 600, 680, 680, 1236, 1548
    .half 1548, 772, 0, 0, 112, 144, 196, 224, 344, 448, 428, 512, 512, 512, 608, 688
    .half 680, 1236, 1592, 2060, 2060, 2060, 2692, 2692, 3116, 3108, 2996, 2288, 752, 0, 252, 376
    .half 376, 376, 376, 252, 0, 0, 780, 2416, 2296, 2320, 2296, 2296, 2296, 2344, 2320, 2332
    .half 2296, 2296, 780, 732, 0, 0, 0, 0, 0, 8, 64, 8, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 56, 8, 0
    .half 0, 0, 3620, 11764, 3620, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 3620, 11200, 3620, 0, 0, 0, 112, 188, 3740, 10752, 10256
    .half 9908, 9908, 9908, 8212, 3684, 8696, 8696, 3684, 2948, 2948, 2956, 3088, 2988, 2988, 2988, 2356
    .half 772, 0, 0, 0, 3620, 9640, 9648, 10188, 10516, 10492, 10120, 10120, 8316, 3696, 8756, 8736
    .half 3684, 2400, 2408, 2468, 2812, 2480, 2480, 2480, 772, 0, 0, 0, 0, 780, 1700, 1700
    .half 1656, 1556, 1548, 1548, 1548, 1548, 1548, 1548, 1548, 1548, 1548, 1548, 1548, 1548, 1548, 1548
    .half 1600, 1700, 1700, 780, 0, 0, 0, 752, 3108, 3108, 3116, 2692, 2060, 2060, 2060, 1592
    .half 1592, 1236, 688, 696, 608, 512, 512, 512, 448, 344, 224, 232, 212, 120, 0, 0
    .half 0, 772, 2176, 2176, 1636, 1088, 592, 592, 592, 592, 592, 592, 592, 592, 592, 592
    .half 592, 592, 592, 592, 1088, 2176, 2176, 772, 0, 0, 0, 252, 600, 608, 600, 592
    .half 592, 592, 592, 592, 592, 592, 592, 592, 592, 592, 592, 592, 592, 592, 592, 592
    .half 592, 592, 376, 252, 0, 252, 376, 376, 376, 376, 252, 0, 252, 1008, 1700, 2224
    .half 2704, 2692, 2112, 1656, 1108, 448, 844, 2456, 2888, 2184, 772, 0, 0, 0, 0, 0
    .half 3620, 5132, 9000, 8308, 10732, 10220, 8308, 9744, 9800, 7980, 3664, 8668, 8668, 3664, 0, 0
    .half 3664, 6824, 6656, 5836, 5836, 5348, 3664, 0, 0, 0, 252, 376, 376, 376, 376, 252
    .half 0, 260, 1032, 2236, 2224, 1896, 1884, 1896, 2224, 1896, 1884, 1884, 1896, 2236, 2224, 780
    .half 0, 0, 0, 0, 0, 252, 376, 376, 376, 376, 252, 0, 3672, 7916, 11236, 10060
    .half 10060, 10560, 10576, 9072, 9056, 7056, 7572, 7556, 7368, 6000, 3684, 0, 0, 0, 0, 0
    .half 252, 376, 376, 376, 376, 376, 376, 376, 376, 376, 376, 252, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 252, 376, 376, 376, 376
    .half 376, 376, 376, 376, 376, 376, 376, 376, 376, 376, 376, 376, 376, 376, 376, 252
    .half 0, 0, 0, 0, 0, 0, 252, 560, 1244, 2032, 1836, 1800, 1800, 1812, 1800, 1824
    .half 1836, 1800, 1824, 1848, 3016, 4612, 5484, 5284, 6760, 5500, 5412, 4632, 2224, 1008, 252, 0
    .half 0, 8, 24, 56, 104, 128, 164, 152, 128, 80, 32, 16, 4, 8, 40, 88
    .half 96, 72, 48, 32, 40, 24, 8, 0, 0, 0, 0, 0, 0, 3672, 10016, 10464
    .half 10532, 10504, 10136, 9936, 9936, 8136, 3672, 592, 688, 696, 1224, 1612, 2124, 1860, 1368, 792
    .half 436, 320, 240, 204, 240, 332, 404, 268, 0, 268, 1020, 1468, 1020, 3856, 5168, 8468
    .half 7932, 7988, 7380, 5428, 3696, 3712, 5632, 8736, 7888, 7880, 8616, 5872, 3908, 1172, 1568, 1568
    .half 1156, 660, 720, 268, 0

    /* Where the rows of a character begin, in bytes. */
    .global osd_char_rows
    .balign 4
osd_char_rows:
    .half 0, 414, 112, 154, 242, 288, 196, 66, 704, 330, 364, 778, 462, 508, 586, 540
    .half 1078, 288, 0, 4594, 960, 1126, 832, 618, 5946, 6408, 6514, 6568, 6622, 6676, 6786, 1304
    .half 0, 1354, 3138, 1400, 6842, 1446, 3262, 4874, 5788, 5840, 4182, 1170, 650, 994, 914, 5892
    .half 4552, 1492, 4684, 4778, 1538, 1584, 4922, 1630, 4970, 5018, 1210, 1254, 1676, 1718, 2276, 5066
    .half 2442, 2488, 2534, 5114, 2580, 2626, 2672, 5162, 2718, 2764, 2810, 2856, 2902, 2948, 2994, 5210
    .half 3040, 3086, 3308, 5258, 3354, 3400, 3446, 3492, 3538, 3584, 3630, 6198, 6250, 6302, 3676, 722
    .half 1796, 2318, 1836, 1756, 1914, 1874, 1954, 1994, 3756, 3914, 2034, 2074, 2114, 2154, 2194, 2234
    .half 2358, 6898, 5996, 5306, 6046, 886, 1026, 4000, 4044, 0, 6730, 5354, 6354, 2396, 3710, 3956
    .half 3196, 3190, 4088, 38, 3796, 3828, 3162, 3212, 10, 4134, 4228, 4274, 4320, 4366, 4412, 4458
    .half 5402, 5450, 5498, 5546, 5594, 5642, 4504, 4730, 4636, 6460, 3868, 5690, 5738, 6096, 6146, 4824
