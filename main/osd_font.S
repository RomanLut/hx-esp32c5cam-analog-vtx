/* Written by tools/make_osd_font.py from WS_BFx1_Blinder_24.png, do not edit. Characters of 10x28 pixels.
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
    li   a3, 0x80788078
    li   a4, 0x80eb8000
    li   a5, 0x800080eb
    li   s2, 0x80eb8078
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
    sw   s0, 16(a0)
    ret
    sw   a1, 16(a0)
    ret
    sw   a4, 16(a0)
    ret
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 12(a0)
    sw   a1, 16(a0)
    ret
    nop
    sw   s0, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 12(a0)
    sw   a3, 16(a0)
    ret
    nop
    sw   s0, 12(a0)
    sw   s2, 16(a0)
    ret
    sw   s0, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   s0, 12(a0)
    sw   s3, 16(a0)
    ret
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 12(a0)
    sw   a3, 16(a0)
    ret
    nop
    sw   a1, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a4, 12(a0)
    sw   a1, 16(a0)
    ret
    nop
    sw   a4, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   a4, 12(a0)
    sw   s3, 16(a0)
    ret
    sw   a4, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s0, 8(a0)
    ret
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
    sw   a1, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   s1, 16(a0)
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
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s3, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    ret
    nop
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   a1, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   a1, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   a4, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a4, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s0, 8(a0)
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
    sw   s2, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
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
    sw   a2, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   s3, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   s1, 12(a0)
    sw   s2, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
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
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   a5, 12(a0)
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
    ret
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    sw   a4, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   a3, 12(a0)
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
    sw   a2, 12(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   a3, 12(a0)
    sw   a3, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   a3, 12(a0)
    sw   s2, 16(a0)
    ret
    nop
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   a3, 12(a0)
    sw   s1, 16(a0)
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
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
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
    sw   s1, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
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
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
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
    sw   a5, 12(a0)
    ret
    sw   a1, 4(a0)
    sw   a2, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a1, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   a1, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a3, 8(a0)
    sw   s3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a5, 8(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a5, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a1, 4(a0)
    sw   a5, 8(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a5, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   a3, 12(a0)
    sw   a3, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   a3, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   a4, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   a4, 4(a0)
    sw   a1, 8(a0)
    sw   a3, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   a4, 4(a0)
    sw   a1, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   a4, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   a4, 4(a0)
    sw   a2, 8(a0)
    ret
    nop
    sw   a4, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a4, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a4, 4(a0)
    sw   a2, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   a4, 4(a0)
    sw   a2, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a4, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a4, 4(a0)
    sw   a3, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   a4, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a4, 4(a0)
    sw   s2, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   a4, 4(a0)
    sw   s2, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a4, 4(a0)
    sw   a5, 8(a0)
    ret
    nop
    sw   a4, 4(a0)
    sw   a5, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a4, 4(a0)
    sw   a5, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a4, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a4, 4(a0)
    sw   s3, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a4, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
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
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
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
    sw   a3, 12(a0)
    sw   s2, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   a5, 16(a0)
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
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   a3, 12(a0)
    sw   a3, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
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
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a2, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a5, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   a5, 8(a0)
    sw   a5, 12(a0)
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
    sw   a2, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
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
    ret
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
    sw   a5, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a1, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a2, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a2, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a2, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a3, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a3, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s2, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a5, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a5, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a5, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   a5, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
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
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   a1, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   a4, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   a2, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   a3, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   a3, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a2, 4(a0)
    sw   a5, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a1, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s2, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   a3, 12(a0)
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
    sw   a5, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a1, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a1, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a2, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a3, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a3, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a5, 8(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   a5, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s3, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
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
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a1, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a1, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a1, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a1, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a3, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   a5, 4(a0)
    sw   a3, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   a1, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   a1, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   a1, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   a1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   a4, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   a3, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s2, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s2, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s2, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s2, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s3, 4(a0)
    sw   s1, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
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
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a2, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a3, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a3, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s2, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s2, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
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
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s3, 8(a0)
    sw   a4, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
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
    sw   a5, 16(a0)
    ret
    sw   s0, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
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
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   a1, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   a3, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    ret
    sw   a1, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   a2, 12(a0)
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
    sw   a2, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   a5, 8(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   a5, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a1, 0(a0)
    sw   a4, 4(a0)
    sw   a3, 8(a0)
    sw   a5, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a4, 4(a0)
    sw   s3, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a2, 4(a0)
    sw   s3, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   a1, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   a2, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s2, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   s2, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   s2, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   s2, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   a5, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   s1, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   a4, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   a2, 8(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   a1, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   a4, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   a4, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   a4, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   a3, 8(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   a5, 4(a0)
    sw   s1, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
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
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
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
    sw   a4, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   a2, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   a5, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s3, 8(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s1, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   a4, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   a4, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s2, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   a5, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   a5, 8(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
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
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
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
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    ret
    nop
    sw   a1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   s0, 4(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a4, 0(a0)
    sw   s0, 4(a0)
    sw   a2, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a4, 0(a0)
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   a1, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a4, 0(a0)
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   s3, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a4, 4(a0)
    sw   a1, 8(a0)
    sw   a5, 12(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   a4, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   a4, 4(a0)
    sw   a4, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   a4, 4(a0)
    sw   a4, 8(a0)
    sw   a2, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a4, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a2, 4(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   a2, 4(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a4, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a2, 4(a0)
    sw   a2, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a2, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a4, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   a3, 4(a0)
    sw   s2, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   a3, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a4, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   s2, 4(a0)
    sw   a5, 8(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   s2, 4(a0)
    sw   a5, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a4, 0(a0)
    sw   s2, 4(a0)
    sw   a5, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   a4, 0(a0)
    sw   a5, 4(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   a5, 4(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   a5, 4(a0)
    sw   a4, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a4, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a5, 4(a0)
    sw   a2, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   a5, 4(a0)
    sw   a5, 8(a0)
    sw   s3, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   s3, 4(a0)
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   s3, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a4, 0(a0)
    sw   s3, 4(a0)
    sw   s2, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   s3, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   s3, 4(a0)
    sw   a5, 8(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   s3, 4(a0)
    sw   a5, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   a4, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a4, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   s1, 4(a0)
    sw   s2, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a4, 0(a0)
    sw   s1, 4(a0)
    sw   s2, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   s1, 4(a0)
    sw   a5, 8(a0)
    ret
    sw   a4, 0(a0)
    sw   s1, 4(a0)
    sw   a5, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   s1, 4(a0)
    sw   s3, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   a4, 0(a0)
    sw   s1, 4(a0)
    sw   s3, 8(a0)
    sw   a3, 12(a0)
    sw   a3, 16(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a4, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a4, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a2, 0(a0)
    ret
    sw   a2, 0(a0)
    sw   a1, 16(a0)
    ret
    nop
    sw   a2, 0(a0)
    sw   s0, 4(a0)
    ret
    nop
    sw   a2, 0(a0)
    sw   s0, 4(a0)
    sw   a4, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   a2, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a2, 0(a0)
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a2, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a2, 0(a0)
    sw   a1, 4(a0)
    sw   a4, 8(a0)
    sw   a2, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a2, 0(a0)
    sw   a1, 4(a0)
    sw   a2, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a2, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a2, 0(a0)
    sw   a2, 4(a0)
    sw   a5, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a2, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a2, 0(a0)
    sw   a3, 4(a0)
    sw   s2, 8(a0)
    sw   s3, 12(a0)
    sw   a5, 16(a0)
    ret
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
    sw   a1, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a1, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a3, 0(a0)
    sw   a1, 4(a0)
    sw   a5, 8(a0)
    ret
    sw   a3, 0(a0)
    sw   a2, 4(a0)
    sw   a4, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a2, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   a3, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   a4, 8(a0)
    sw   s3, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   a3, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   s2, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   a3, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   s2, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   s2, 4(a0)
    sw   s3, 8(a0)
    sw   a5, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   a5, 4(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s1, 4(a0)
    sw   s2, 8(a0)
    sw   s2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   a3, 16(a0)
    ret
    nop
    sw   a3, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   a3, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s2, 0(a0)
    sw   s0, 4(a0)
    ret
    sw   s2, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s2, 0(a0)
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   a4, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   s0, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   s2, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   a4, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   a4, 4(a0)
    sw   a1, 8(a0)
    sw   a5, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   a4, 4(a0)
    sw   a2, 8(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   a4, 4(a0)
    sw   a2, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s2, 0(a0)
    sw   a4, 4(a0)
    sw   s2, 8(a0)
    sw   a2, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   s2, 0(a0)
    sw   a4, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   a2, 4(a0)
    sw   a4, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   s2, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s2, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    sw   a5, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   s2, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   s2, 0(a0)
    sw   a5, 4(a0)
    ret
    sw   s2, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    ret
    sw   s2, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   s2, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s3, 12(a0)
    sw   a5, 16(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   s3, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s2, 0(a0)
    sw   s1, 4(a0)
    sw   a3, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    ret
    sw   s2, 0(a0)
    sw   s1, 4(a0)
    sw   a5, 8(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s2, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s2, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    ret
    sw   s2, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   a5, 0(a0)
    ret
    sw   a5, 0(a0)
    sw   s0, 4(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 12(a0)
    sw   a4, 16(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   a5, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   a5, 0(a0)
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   a5, 0(a0)
    sw   s0, 4(a0)
    sw   a5, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   a5, 0(a0)
    sw   a1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   a5, 0(a0)
    sw   a2, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s3, 0(a0)
    sw   s0, 4(a0)
    ret
    sw   s3, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s3, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 12(a0)
    sw   a1, 16(a0)
    ret
    sw   s3, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   s3, 0(a0)
    sw   s0, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s3, 0(a0)
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s3, 0(a0)
    sw   a1, 4(a0)
    sw   s3, 8(a0)
    sw   s3, 12(a0)
    sw   a2, 16(a0)
    ret
    nop
    sw   s3, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s3, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   a3, 16(a0)
    ret
    nop
    sw   s3, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s3, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s3, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   s3, 0(a0)
    sw   s2, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    ret
    nop
    sw   s3, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s0, 4(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s0, 4(a0)
    sw   a4, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   s1, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   a2, 12(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s2, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s0, 4(a0)
    sw   s0, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s0, 4(a0)
    sw   a4, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s0, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   a2, 4(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 12(a0)
    sw   a1, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 12(a0)
    sw   s2, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   a2, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   s1, 0(a0)
    sw   a2, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   a3, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   a3, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   a3, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   a3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s2, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s1, 0(a0)
    sw   a5, 4(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   s1, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   a5, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    sw   s2, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s3, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s3, 4(a0)
    sw   a1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s3, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s3, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   a3, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s3, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s3, 4(a0)
    sw   a3, 8(a0)
    sw   s2, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s3, 4(a0)
    sw   a3, 8(a0)
    sw   s2, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s3, 4(a0)
    sw   s2, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s3, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s3, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s0, 8(a0)
    sw   a4, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   a2, 8(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   a2, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   a2, 8(a0)
    sw   a1, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   a3, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   a3, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s2, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   a3, 8(a0)
    sw   a3, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   a3, 8(a0)
    sw   s2, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   a3, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s2, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   a5, 8(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   a5, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s3, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s3, 8(a0)
    sw   a3, 12(a0)
    sw   a3, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s3, 8(a0)
    sw   s2, 12(a0)
    sw   s1, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s0, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a2, 12(a0)
    sw   s2, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a3, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a3, 12(a0)
    sw   a3, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s2, 12(a0)
    sw   s1, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   a5, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   s0, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s3, 12(a0)
    sw   a3, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s0, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a2, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a3, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s2, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   a5, 16(a0)
    ret
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s3, 16(a0)
    ret
    nop
    sw   s1, 0(a0)
    sw   s1, 4(a0)
    sw   s1, 8(a0)
    sw   s1, 12(a0)
    sw   s1, 16(a0)
    ret
    .size osd_draw, . - osd_draw
    .if . - 9b != 10472
    .error "The assembler has made code of another length"
    .endif
    .option pop

    /* Where the code of a row begins. In the fast memory like the code, but not to be executed. */
    .section .dram1.osd_rows, "a", @progbits
    .balign 4
osd_rows:
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1980, 9212, 9740, 0
    .half 0, 0, 0, 484, 2924, 5448, 8144, 7804, 5828, 3332, 5432, 2740, 780, 1128, 780, 476
    .half 2068, 5732, 3572, 7252, 5612, 3696, 2068, 0, 0, 0, 0, 0, 0, 0, 16, 64
    .half 128, 204, 252, 316, 444, 400, 328, 264, 212, 128, 64, 16, 0, 0, 0, 0
    .half 0, 0, 0, 2008, 7236, 7724, 7756, 6648, 4956, 3104, 3104, 4956, 6648, 7756, 7460, 7236
    .half 2008, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2048, 8220
    .half 8332, 5656, 7480, 7460, 6380, 6380, 5908, 2008, 0, 0, 0, 0, 0, 0, 484, 1136
    .half 536, 1260, 2388, 3508, 2068, 780, 824, 780, 476, 2388, 3508, 2116, 3520, 6024, 2056, 0
    .half 0, 0, 0, 0, 0, 484, 1064, 1456, 3028, 4456, 4444, 5516, 5504, 5936, 2504, 2464
    .half 2464, 3780, 3620, 2068, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 164, 696, 2448, 9908, 9360, 9376, 8240, 2068, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 484, 824, 1252, 1252, 824, 484, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 484
    .half 824, 1252, 1252, 1128, 484, 0, 0, 0, 484, 1128, 1252, 1252, 824, 484, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 2068, 3756, 7172, 7172, 3756, 2068, 484, 824, 824, 824, 824, 824
    .half 824, 824, 824, 824, 824, 824, 2412, 9176, 9176, 2412, 824, 824, 824, 824, 824, 824
    .half 824, 824, 824, 824, 824, 484, 824, 824, 824, 824, 824, 824, 824, 824, 824, 824
    .half 824, 824, 484, 484, 824, 824, 824, 824, 824, 824, 824, 824, 824, 824, 824, 824
    .half 484, 824, 1128, 1580, 3332, 4064, 4940, 6860, 4308, 3920, 5096, 4636, 3448, 2024, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2048, 8048, 7576
    .half 5756, 5756, 5756, 5756, 2056, 0, 0, 0, 0, 0, 2008, 7244, 8824, 8796, 6320, 2984
    .half 1236, 1668, 1236, 1236, 476, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 2008, 4404, 6388, 6292, 8040, 5656, 5656, 5656, 5724, 5636, 2048, 0, 0, 0, 0
    .half 0, 2008, 7236, 8664, 8672, 5808, 3104, 1236, 1236, 1668, 1844, 476, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 2068, 9068, 9068, 2068, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 484, 884, 1128
    .half 1128, 1128, 1052, 1492, 1484, 476, 0, 0, 0, 492, 864, 1212, 1676, 2992, 4988, 4588
    .half 7052, 6096, 5700, 5780, 5864, 5676, 5676, 5768, 5840, 5552, 5552, 6120, 7172, 2068, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 2068, 5768, 6432, 7500, 7804, 2068, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 484, 856, 1612, 1580, 484, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 484, 824, 1128, 1128, 824, 484, 0, 0, 0, 0, 0, 484, 824, 1572, 1492, 1336
    .half 1336, 604, 156, 156, 228, 356, 604, 1336, 1392, 1492, 1572, 484, 0, 0, 0, 0
    .half 0, 0, 484, 824, 1128, 1128, 1128, 2532, 5448, 5448, 3812, 2532, 1128, 1128, 1128, 484
    .half 0, 0, 0, 0, 0, 0, 0, 0, 484, 1128, 1128, 1128, 780, 476, 0, 0
    .half 484, 1128, 1128, 1128, 824, 484, 0, 0, 0, 0, 0, 0, 0, 0, 484, 1128
    .half 1128, 1128, 1052, 484, 0, 0, 484, 1128, 1128, 1128, 1128, 1052, 1492, 1356, 476, 0
    .half 0, 0, 1980, 8168, 9232, 8340, 5816, 8348, 8984, 9552, 8320, 8208, 9264, 9252, 5896, 6800
    .half 4716, 3936, 8260, 9288, 8716, 2236, 236, 156, 0, 0, 0, 484, 884, 1128, 1128, 1128
    .half 1128, 1128, 1128, 1128, 1128, 1128, 1128, 1128, 884, 484, 824, 1128, 1128, 884, 484, 0
    .half 0, 0, 0, 0, 492, 1380, 1380, 1776, 3164, 5448, 5448, 3016, 1696, 3016, 4112, 5448
    .half 5244, 3040, 3952, 3632, 3608, 2056, 0, 0, 0, 0, 0, 484, 884, 1128, 3268, 4208
    .half 2436, 1128, 1128, 1128, 1128, 1128, 1128, 1128, 896, 3344, 4324, 3344, 492, 0, 0, 0
    .half 0, 0, 156, 716, 948, 1180, 1560, 1560, 1800, 3052, 3964, 4732, 4744, 5448, 5448, 5448
    .half 2252, 392, 300, 156, 0, 0, 0, 0, 0, 484, 3320, 4280, 4024, 3860, 3848, 3860
    .half 4236, 4292, 2836, 580, 328, 328, 2176, 4896, 5420, 3280, 484, 0, 0, 0, 0, 0
    .half 2068, 5448, 5448, 3768, 2160, 308, 392, 436, 708, 908, 1128, 1128, 1128, 1536, 1492, 1844
    .half 1740, 476, 0, 0, 0, 0, 0, 0, 0, 16, 180, 316, 724, 2556, 4156, 4964
    .half 4956, 4144, 2912, 960, 652, 244, 164, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 2068, 4308, 5448, 4308, 2068, 2068, 3756, 5448, 5448, 2068, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 156, 2104, 4620, 7172, 8144, 7184, 6280, 3824, 2544, 1064, 484, 0, 0
    .half 0, 0, 0, 0, 0, 0, 484, 1916, 1916, 1916, 3332, 8156, 7184, 6348, 3812, 2788
    .half 824, 484, 0, 0, 0, 0, 0, 0, 0, 0, 476, 3200, 5360, 7100, 4340, 3824
    .half 2948, 1968, 1968, 1408, 492, 0, 0, 0, 0, 0, 0, 0, 0, 0, 484, 1156
    .half 2580, 4356, 8144, 7184, 5448, 4264, 3684, 3424, 2016, 0, 0, 0, 0, 0, 0, 0
    .half 0, 156, 356, 2292, 6192, 8144, 8156, 8144, 8128, 8100, 2424, 2200, 156, 0, 0, 0
    .half 0, 0, 0, 0, 0, 492, 2800, 4340, 2948, 3372, 4340, 7184, 5384, 3756, 3732, 2752
    .half 476, 0, 0, 0, 0, 0, 0, 0, 0, 484, 876, 3320, 7128, 7172, 7184, 5396
    .half 5396, 4172, 3732, 3672, 2048, 0, 0, 0, 0, 0, 0, 0, 0, 484, 3292, 4340
    .half 5460, 5460, 7172, 6892, 5984, 2316, 408, 364, 156, 0, 0, 0, 0, 0, 0, 0
    .half 0, 2056, 3744, 7116, 7064, 7128, 7172, 6908, 6208, 5972, 2212, 236, 156, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 484, 2520, 4220, 8112, 7196, 7196, 5276, 2812, 1316, 516
    .half 468, 0, 0, 0, 0, 0, 0, 0, 0, 476, 772, 1484, 3200, 7196, 8156, 7196
    .half 6364, 3836, 2752, 788, 476, 0, 0, 0, 0, 0, 0, 0, 0, 0, 492, 2644
    .half 3976, 5472, 7196, 8144, 7156, 6176, 3720, 2400, 484, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 156, 2332, 5644, 7172, 7140, 7088, 7128, 6072, 7116, 7116, 2056, 0, 0, 0
    .half 0, 0, 0, 0, 0, 156, 684, 988, 2568, 6264, 7140, 5432, 4340, 3304, 1420, 1588
    .half 484, 0, 0, 0, 0, 0, 0, 0, 0, 0, 484, 1612, 3152, 4432, 5948, 5552
    .half 5564, 5552, 2068, 152, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 2024, 3404, 6420, 5024, 3904, 3332, 5384, 4940, 5080, 3124, 1580, 1128, 824, 484, 0, 0
    .half 0, 492, 812, 1040, 1512, 1768, 1800, 1724, 1688, 484, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 484, 824, 1128, 1052, 484
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 484, 1128, 1128, 824, 484, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 476, 780, 1128, 1128, 824, 484
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2008, 5496, 5496, 5540
    .half 6892, 7844, 7540, 7832, 6740, 6048, 2068, 0, 0, 0, 0, 0, 0, 0, 2008, 3416
    .half 4956, 4144, 3268, 960, 580, 580, 972, 1588, 3240, 5148, 3552, 2048, 0, 0, 0, 0
    .half 0, 0, 0, 476, 2376, 5348, 5348, 4220, 3372, 5460, 7172, 6332, 6084, 2776, 624, 156
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 156, 228, 228, 2056
    .half 8060, 7424, 5712, 5712, 5796, 5688, 2056, 0, 0, 0, 0, 0, 484, 1620, 3360, 4652
    .half 6408, 7324, 7436, 7412, 8392, 8404, 8608, 8568, 8836, 8684, 7488, 7064, 5372, 2056, 0, 0
    .half 0, 0, 0, 484, 1128, 1572, 1916, 1808, 1732, 3092, 3964, 5068, 5080, 5204, 5448, 7172
    .half 6456, 6472, 7764, 7468, 2024, 0, 0, 0, 0, 0, 2056, 4236, 5420, 5260, 5096, 5096
    .half 5096, 5192, 5420, 5448, 5096, 5040, 5040, 5024, 5448, 5420, 4236, 2056, 0, 0, 0, 0
    .half 0, 2056, 5348, 5420, 5260, 4700, 4652, 4604, 4604, 4604, 4604, 4604, 4604, 4652, 4700, 5448
    .half 5420, 5304, 2056, 0, 0, 0, 0, 0, 492, 3344, 4308, 4036, 3860, 3848, 3860, 4024
    .half 4280, 4280, 3860, 3848, 3848, 3872, 4308, 4308, 3344, 492, 0, 0, 0, 0, 0, 492
    .half 1944, 1944, 1884, 1748, 1740, 1740, 1756, 1944, 1944, 1788, 1748, 1740, 1740, 1740, 1740, 1668
    .half 476, 0, 0, 0, 0, 0, 2068, 4636, 4636, 4636, 4636, 4636, 4636, 5204, 5448, 5448
    .half 4636, 4636, 4636, 4636, 4636, 4636, 4444, 2024, 0, 0, 0, 0, 0, 484, 884, 884
    .half 884, 884, 884, 884, 884, 884, 884, 884, 884, 884, 884, 884, 884, 884, 484, 0
    .half 0, 0, 0, 0, 484, 884, 908, 908, 908, 908, 908, 908, 908, 908, 908, 908
    .half 908, 884, 1572, 1908, 1872, 484, 0, 0, 0, 0, 0, 2068, 4636, 4700, 4760, 4800
    .half 4776, 4848, 5348, 5348, 5348, 4928, 4864, 4788, 4800, 4700, 4700, 4636, 2068, 0, 0, 0
    .half 0, 0, 476, 1844, 1844, 1844, 1844, 1844, 1844, 1844, 1844, 1844, 1844, 1844, 1844, 1860
    .half 1944, 1956, 1632, 492, 0, 0, 0, 0, 0, 2024, 7776, 8996, 9012, 9032, 9032, 8944
    .half 8944, 8808, 8808, 8852, 8868, 8780, 8780, 8780, 8748, 7276, 2068, 0, 0, 0, 0, 0
    .half 2068, 6660, 6924, 6924, 7028, 7028, 7028, 6832, 6620, 6632, 6588, 6552, 6552, 6516, 6488, 6488
    .half 6456, 2068, 0, 0, 0, 0, 0, 2056, 5348, 5420, 5244, 4700, 4700, 4700, 4684, 5420
    .half 5408, 5304, 4576, 4564, 4564, 4564, 4564, 4564, 2048, 0, 0, 0, 0, 0, 2056, 4236
    .half 5420, 7904, 7820, 7528, 7512, 8700, 8700, 8700, 8700, 7512, 7528, 7820, 8024, 5448, 4340, 2144
    .half 188, 16, 0, 0, 0, 0, 16, 2080, 7872, 7656, 7364, 7376, 7400, 7388, 8012, 6604
    .half 2480, 1432, 1712, 3080, 3644, 4496, 6488, 5960, 2068, 0, 0, 0, 0, 0, 2056, 4248
    .half 5432, 5204, 5096, 5024, 5024, 5096, 5420, 5408, 5228, 5080, 5096, 5096, 5024, 5040, 3560, 2068
    .half 0, 0, 0, 0, 0, 2068, 5448, 5448, 3812, 2532, 1128, 1128, 1128, 1128, 1128, 1128
    .half 1128, 1128, 1128, 1128, 1128, 1052, 484, 0, 0, 0, 0, 0, 2024, 6420, 6472, 6472
    .half 6472, 6472, 6472, 6472, 6472, 6472, 6472, 6456, 6456, 6676, 5204, 5432, 3292, 484, 0, 0
    .half 0, 0, 0, 2024, 7732, 7764, 7788, 6456, 6708, 4700, 5080, 5068, 5056, 3964, 3180, 1808
    .half 1916, 1908, 1572, 1572, 484, 0, 0, 0, 0, 0, 2068, 7276, 7304, 7292, 7352, 7352
    .half 7352, 7616, 7588, 6304, 6948, 6964, 6936, 5136, 5120, 5080, 4668, 2056, 0, 0, 0, 0
    .half 0, 2068, 4636, 5024, 5096, 4008, 3252, 1924, 1580, 1580, 1580, 1924, 1832, 3064, 3920, 5096
    .half 4652, 4444, 2024, 0, 0, 0, 0, 0, 2068, 4604, 5024, 5096, 3904, 3136, 1896, 1924
    .half 1580, 1148, 1128, 1128, 1128, 1128, 1128, 1128, 1128, 484, 0, 0, 0, 0, 0, 2068
    .half 4324, 5448, 3768, 2160, 444, 716, 908, 1128, 1128, 1536, 1852, 3192, 3992, 5448, 5448, 4324
    .half 2068, 0, 0, 0, 0, 0, 484, 1128, 1572, 1580, 1820, 1800, 3052, 3888, 5096, 4700
    .half 4636, 2068, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 476, 780, 1128
    .half 1128, 484, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 484, 824, 1128, 1052, 484, 0, 0, 0, 0, 484
    .half 2872, 5372, 7064, 6540, 6528, 6576, 6848, 5316, 5292, 7016, 7640, 8764, 8764, 8896, 7948, 8156
    .half 5332, 2068, 0, 0, 0, 0, 0, 0, 0, 476, 780, 2912, 4292, 5448, 8156, 8144
    .half 6348, 3292, 1916, 1400, 1580, 484, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 2068, 4308, 5448, 2068, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 484, 1580
    .half 2668, 3584, 2788, 2424, 2068, 5768, 6096, 2068, 2620, 6236, 6000, 6252, 5852, 5852, 7996, 3436
    .half 2008, 0, 0, 0, 0, 484, 1052, 2884, 4052, 2912, 1580, 3320, 4052, 2492, 824, 484
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2008, 6380, 6380
    .half 6380, 5916, 6016, 7860, 8252, 8220, 2048, 0, 0, 0, 0, 0, 0, 484, 1704, 1896
    .half 1644, 1168, 932, 736, 736, 932, 1168, 1524, 1896, 1704, 484, 0, 0, 0, 0, 0
    .half 0, 0, 0, 476, 1236, 1364, 2860, 3532, 3488, 3476, 5664, 5732, 5732, 2632, 492, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2008, 9300, 9756, 9800, 10172, 10268
    .half 10348, 9160, 4372, 2972, 1000, 664, 220, 1992, 9220, 9764, 9084, 0, 156, 356, 356, 356
    .half 356, 156, 0, 0, 484, 1244, 484, 484, 484, 484, 484, 604, 484, 528, 484, 484
    .half 460, 0, 0, 0, 0, 0, 0, 484, 1372, 3180, 5216, 4916, 6816, 7700, 8048, 6816
    .half 5348, 4096, 3180, 1372, 484, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 1980, 9212, 9532, 9800, 10172, 10244, 10336, 9160
    .half 7208, 0, 156, 356, 356, 356, 356, 156, 0, 484, 824, 1612, 1924, 1748, 1748, 1872
    .half 1580, 948, 632, 560, 1328, 1916, 1572, 484, 0, 0, 0, 0, 0, 0, 484, 1128
    .half 1128, 484, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 1980, 9212, 8884, 10028, 9096, 4324, 2960, 664, 288, 0, 156
    .half 356, 356, 356, 356, 156, 0, 484, 824, 1924, 1924, 1748, 1740, 1748, 1916, 1748, 1740
    .half 1740, 1748, 1924, 1612, 484, 0, 0, 0, 0, 0, 16, 80, 48, 40, 48, 48
    .half 48, 48, 48, 48, 48, 48, 48, 48, 40, 48, 80, 16, 0, 0, 0, 0
    .half 0, 2068, 10460, 8432, 8432, 8432, 8432, 8432, 8432, 8432, 8432, 8432, 8432, 8432, 8432, 8432
    .half 8432, 10460, 2068, 0, 0, 0, 0, 0, 2068, 10460, 8432, 8380, 8360, 8360, 8360, 8360
    .half 8360, 8360, 8360, 8360, 8360, 8360, 8380, 8432, 10460, 2068, 0, 0, 0, 0, 0, 2068
    .half 10460, 8432, 2068, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2068, 8432, 10460
    .half 2068, 0, 0, 0, 0, 0, 2068, 10460, 8432, 2068, 1980, 1980, 1980, 1980, 1980, 1980
    .half 1980, 1980, 1980, 1980, 2068, 8432, 10460, 2068, 0, 0, 0, 0, 0, 1980, 9208, 9208
    .half 9208, 9208, 9208, 9208, 9208, 9208, 9208, 9208, 9208, 9208, 9208, 9208, 9208, 9208, 1980, 0
    .half 0, 0, 0, 0, 484, 484, 2776, 3424, 2016, 460, 460, 460, 460, 460, 460, 460
    .half 460, 460, 460, 460, 484, 1400, 484, 0, 0, 0, 0, 156, 604, 1612, 3332, 4080
    .half 5096, 5096, 5096, 4636, 4636, 4636, 5024, 5096, 5096, 5096, 4064, 3332, 1580, 484, 0, 0
    .half 0, 0, 0, 484, 2656, 3424, 2024, 2024, 2024, 1984, 2068, 2068, 2620, 2068, 2024, 2036
    .half 468, 484, 484, 484, 484, 484, 0, 0, 0, 0, 484, 824, 3320, 4292, 5244, 2264
    .half 408, 408, 444, 716, 908, 1128, 1536, 1852, 3112, 5432, 5448, 4308, 2068, 0, 0, 0
    .half 0, 0, 484, 1580, 2668, 3584, 2788, 2424, 2068, 5768, 6096, 2068, 5600, 8552, 8416, 8272
    .half 8284, 8228, 8960, 5588, 2048, 0, 0, 0, 0, 484, 824, 3320, 4292, 3656, 2264, 316
    .half 640, 1472, 1916, 1932, 652, 328, 328, 2176, 4896, 5420, 4236, 2056, 0, 0, 0, 0
    .half 0, 2048, 7964, 7688, 5808, 5808, 5808, 2368, 2056, 6060, 6060, 2056, 0, 0, 2048, 4564
    .half 4424, 2984, 3848, 3416, 2008, 0, 0, 0, 156, 228, 708, 884, 1128, 1128, 1128, 1128
    .half 780, 476, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 1980, 8168, 9212, 9512, 9512, 9740, 9756, 9800, 9988, 9988, 10020, 0, 156
    .half 356, 356, 356, 356, 156, 0, 476, 2388, 8732, 7304, 7340, 7352, 7352, 7672, 6304, 6964
    .half 6964, 5136, 5120, 4668, 2056, 0, 0, 0, 0, 0, 0, 0, 0, 4, 8, 32
    .half 56, 80, 220, 288, 348, 420, 420, 760, 1000, 1116, 1100, 1088, 1548, 1548, 1548, 1548
    .half 1548, 0, 156, 356, 356, 356, 356, 356, 356, 356, 356, 356, 356, 156, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 2008, 4404, 8976, 9620, 9620, 9512, 9300, 9212, 9652, 9988, 10028, 10244, 10336, 10392
    .half 8156, 4388, 9276, 9604, 9844, 10228, 10404, 10364, 10212, 10104, 10104, 9892, 9924, 9052, 8912, 8928
    .half 6160, 6148, 6148, 6132, 6148, 0, 156, 356, 356, 356, 356, 356, 356, 356, 356, 356
    .half 356, 356, 356, 356, 356, 356, 356, 356, 356, 356, 156, 0, 0, 0, 0, 0
    .half 0, 156, 612, 1188, 1632, 3212, 3860, 3848, 4964, 5228, 5448, 5204, 5096, 5024, 5024, 5096
    .half 4064, 3332, 1580, 484, 0, 0, 0, 0, 0, 484, 824, 1932, 3344, 3920, 5096, 5096
    .half 5080, 3332, 1580, 3332, 4080, 5096, 4700, 4700, 5204, 4308, 3332, 484, 0, 0, 0, 0
    .half 0, 484, 824, 1924, 3332, 5120, 5096, 5096, 5096, 5096, 5448, 4324, 2896, 580, 316, 2160
    .half 3796, 4236, 4208, 2056, 0, 0, 0, 0, 0, 484, 1916, 1924, 1344, 568, 316, 316
    .half 568, 960, 1148, 1128, 1052, 1052, 780, 484, 1052, 1128, 1052, 484, 0, 0, 0, 0
    .half 0, 156, 612, 1188, 1956, 3224, 4976, 4956, 4956, 4956, 4564, 4564, 4956, 4956, 4956, 4976
    .half 4188, 3360, 1632, 492, 0, 0, 0, 0, 0, 156, 612, 1644, 3372, 5160, 4976, 6648
    .half 6388, 6396, 6552, 6552, 6500, 6432, 6660, 5000, 5176, 3372, 1644, 492, 0, 0, 0, 0
    .half 0, 484, 832, 3344, 4324, 5108, 6660, 6444, 7744, 7744, 7744, 7744, 7744, 7744, 7764, 6692
    .half 5204, 5432, 3332, 484, 0, 0, 0, 0, 0, 484, 824, 1924, 3320, 5012, 4964, 4956
    .half 4964, 4156, 3280, 1620, 724, 316, 2160, 3460, 4880, 5408, 4208, 2056, 0, 0, 0, 0
    .half 0, 1984, 8172, 1984, 1984, 0, 0, 0, 0, 484, 824, 780, 476, 0, 0, 0
    .half 0, 1984, 1984, 8172, 1984, 0, 0, 0, 0, 484, 2924, 5448, 8144, 7804, 5828, 3332
    .half 5432, 2740, 780, 1128, 780, 476, 2068, 5744, 2764, 2716, 2728, 6036, 2068, 0, 0, 0
    .half 0, 484, 1580, 2412, 4308, 4832, 4940, 4524, 4444, 4524, 4816, 4816, 4524, 4524, 4444, 4940
    .half 4524, 4816, 4444, 5432, 2068, 0, 0, 0, 0, 484, 1580, 2412, 4308, 4832, 4444, 4412
    .half 4444, 4524, 4816, 4816, 4524, 4524, 4444, 4940, 4524, 4816, 4444, 5432, 2068, 0, 0, 0
    .half 0, 484, 1580, 2412, 4308, 4832, 4444, 4412, 4412, 4444, 4816, 4816, 4524, 4524, 4444, 4940
    .half 4524, 4816, 4444, 5432, 2068, 0, 0, 0, 0, 484, 1580, 2412, 4308, 4832, 4444, 4412
    .half 4412, 4412, 4412, 4444, 4524, 4524, 4444, 4940, 4524, 4816, 4444, 5432, 2068, 0, 0, 0
    .half 0, 484, 1580, 2412, 4308, 4832, 4444, 4412, 4412, 4412, 4412, 4412, 4412, 4412, 4444, 4940
    .half 4524, 4940, 4444, 5432, 2068, 0, 0, 0, 0, 484, 1580, 2412, 4308, 4832, 4444, 4412
    .half 4412, 4412, 4412, 4412, 4412, 4412, 4412, 4412, 4444, 4444, 4444, 5432, 2068, 0, 0, 0
    .half 0, 484, 1580, 2412, 4308, 4832, 5448, 4940, 4548, 4940, 4940, 5448, 4816, 4940, 4548, 5448
    .half 4816, 5448, 4444, 5432, 2068, 0, 0, 0, 0, 2024, 3448, 7888, 5676, 6432, 7628, 5884
    .half 3004, 1244, 1244, 604, 2704, 7448, 6564, 6432, 5676, 6432, 2024, 0, 0, 0, 0, 0
    .half 0, 1980, 8180, 9300, 9532, 9800, 10020, 10172, 10244, 9112, 8640, 9144, 2948, 2592, 2356, 9240
    .half 9564, 9828, 10040, 10280, 10460, 10460, 10460, 10460, 10460, 10460, 10460, 10444, 10404, 10308, 10212, 9876
    .half 9412, 9412, 9688, 9876, 10212, 10364, 10460, 7224, 3384, 1224, 548, 172, 16, 4, 0, 0
    .half 0, 156, 428, 676, 884, 1128, 1128, 1128, 1052, 1052, 1052, 1536, 1536, 1536, 1052, 1052
    .half 1128, 1128, 1128, 1128, 884, 708, 428, 156, 0, 0, 476, 772, 1492, 1052, 1128, 1128
    .half 1128, 884, 908, 908, 708, 428, 428, 428, 708, 908, 908, 884, 1128, 1128, 1128, 1020
    .half 1012, 476, 0, 0, 0, 164, 328, 316, 308, 392, 392, 436, 428, 708, 884, 1128
    .half 1128, 1128, 1536, 1492, 1484, 1844, 1740, 1740, 2984, 3848, 4956, 3416, 2008, 0, 16, 72
    .half 56, 120, 88, 112, 96, 40, 48, 32, 8, 16, 56, 72, 40, 64, 40, 24
    .half 12, 4, 0, 0, 0, 0, 0, 0, 0, 16, 56, 16, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 16, 48, 16, 0
    .half 0, 0, 2008, 9300, 2008, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 2008, 8300, 2008, 0, 0, 0, 2008, 5916, 5656, 7988, 7316
    .half 5656, 5656, 5876, 5656, 2048, 6016, 6016, 2048, 0, 0, 2008, 4404, 6388, 4564, 3552, 3416
    .half 2008, 0, 0, 0, 156, 228, 2104, 7976, 7712, 6224, 6224, 6224, 2376, 2056, 6072, 6072
    .half 2056, 3396, 3396, 3416, 4132, 3544, 3544, 3544, 3500, 2048, 0, 0, 0, 2008, 5496, 5540
    .half 6876, 7932, 7564, 6724, 6724, 2692, 2068, 6108, 6108, 2068, 1236, 1236, 1364, 1872, 1392, 1392
    .half 1392, 484, 0, 0, 0, 0, 484, 1148, 1580, 1572, 1492, 1484, 1484, 1484, 1484, 1484
    .half 1484, 1484, 1484, 1484, 1484, 1484, 1484, 1484, 1492, 1536, 1580, 1148, 484, 0, 0, 0
    .half 2048, 3848, 3848, 2984, 1740, 1844, 1844, 1492, 1536, 1052, 1128, 1128, 1128, 908, 708, 436
    .half 436, 392, 308, 316, 328, 252, 164, 0, 0, 0, 484, 1572, 1908, 1572, 884, 884
    .half 884, 884, 884, 884, 884, 884, 884, 884, 884, 884, 884, 884, 884, 884, 1572, 1572
    .half 484, 0, 0, 0, 484, 884, 884, 884, 884, 884, 884, 884, 884, 884, 884, 884
    .half 884, 884, 884, 884, 884, 884, 884, 884, 884, 884, 884, 604, 156, 0, 476, 780
    .half 1128, 1444, 1296, 1260, 1260, 1296, 1260, 1296, 1296, 1260, 1284, 1272, 2680, 4536, 4484, 4548
    .half 4508, 4484, 4472, 3596, 3280, 824, 484, 0, 0, 1980, 9212, 9300, 9756, 10028, 10184, 9496
    .half 9444, 9460, 9476, 9344, 9592, 9580, 9540, 9640, 9628, 9748, 8976, 8600, 6380, 2008, 2008, 1980
    .half 8168, 9208, 9208, 2056, 7264, 7552, 7604, 7920, 6976, 6976, 6756, 2056, 484, 884, 1128, 1148
    .half 1076, 1076, 1560, 1308, 484, 164, 372, 328, 328, 328, 328, 252, 380, 164, 0, 492
    .half 844, 800, 844, 2304, 3476, 5576, 5624, 5624, 6768, 3708, 2080, 2080, 3756, 6084, 5528, 5496
    .half 5924, 6676, 2344, 1028, 1028, 1500, 1028, 1028, 1200, 492, 0, 236, 204, 144, 144, 104
    .half 80, 80, 80, 80, 56, 56, 504, 920, 748, 452, 452, 420, 348, 336, 336, 276
    .half 212, 136, 144, 144, 104, 80, 80, 56, 56, 32, 12, 8, 8, 4, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 9300, 9300, 9512, 9512, 9620, 9756, 9800, 9800, 9988, 8048, 8088, 7076, 5448
    .half 4372, 3384, 1656, 1000, 664, 348, 196, 24, 4, 4, 0, 0, 0, 0, 0, 7040
    .half 4308, 2608, 1000, 664, 220, 80, 32, 4, 0, 0, 0, 0, 1980, 9232, 9860, 10460
    .half 10460, 10460, 10460, 10076, 8072, 2224, 492, 164, 4, 0, 0, 4388, 2972, 2280, 9240, 9540
    .half 9812, 10256, 10336, 9160, 7224, 4388, 2972, 1000, 592, 288, 2092, 10460, 10460, 10460, 10460, 8432
    .half 8432, 8432, 2068, 2068, 2056, 0, 0, 144, 56, 24, 4, 24, 56, 104, 2000, 8188
    .half 9520, 9788, 10008, 10320, 8584, 8536, 10460, 10460, 10460, 10460, 10460, 10460, 10460, 10460, 10460, 10460
    .half 10460, 10460, 10460, 10148, 10148, 10148, 10148, 10148, 9956, 9956, 9700, 9716, 10444, 10088, 8472, 9676
    .half 8308, 2056, 2048, 0, 0, 9996, 10184, 10336, 9144, 10432, 10460, 10460, 10460, 10460, 10460, 10460
    .half 10460, 10460, 10444, 10444, 10444, 10444, 10460, 10460, 10460, 10460, 10460, 10460, 9972, 9972, 9716, 9660
    .half 9564, 6784, 6784, 6988, 7004, 7224, 5484, 5484, 5484, 9192, 10460, 10460, 10460, 10460, 10460, 10460
    .half 10460, 10460, 10460, 10460, 10460, 10460, 10460, 8444, 8456, 8456, 8484, 8524, 9192, 10460, 10460, 10460
    .half 10444, 10416, 10296, 10064, 10052, 10196, 10268, 10380, 10392, 10444, 10460, 10460, 10460, 10460, 10460, 10460
    .half 10460, 10460, 10460, 10460, 10460, 10460, 10460, 10460, 10460, 9128, 2824, 2128, 492, 16, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2008, 9300, 9756
    .half 10028, 10268, 10460, 10460, 10148, 10148, 9956, 9700, 9428, 8524, 8524, 8584, 8584, 8584, 8584, 8652
    .half 8652, 9192, 9192, 10460, 10460, 10460, 10460, 10460, 10460, 10116, 8624, 2068, 2068, 484, 0, 9540
    .half 9320, 9308, 8180, 2008, 1980, 1980, 1980, 0, 0, 0, 0, 1980, 9212, 9512, 9756, 10020
    .half 10172, 10256, 10348, 10392, 10460, 10460, 10460, 10460, 10460, 10460, 10460, 10444, 10444, 10460, 10444, 10444
    .half 10460, 10460, 10460, 10460, 10460, 10460, 10460, 10460, 10404, 10392, 10132, 9940, 9396, 8368, 8200, 2048
    .half 2008, 1980, 0, 0, 0, 0, 10164, 10164, 10164, 10164, 9084, 2852, 780, 476, 152, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 4, 32, 196, 2188
    .half 10460, 10460, 8484, 8496, 8512, 2580, 2936, 5420, 7076, 10184, 10028, 9728, 9776, 9332, 8180, 2008
    .half 1980, 1980, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1600, 1224, 1224
    .half 1224, 1224, 1224, 1000, 1000, 760, 452, 452, 420, 348, 220, 144, 80, 56, 32, 4
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 9212, 1980, 1980, 1980, 1980, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0

    /* Where the rows of a character begin, in bytes. */
    .global osd_char_rows
    .balign 4
osd_char_rows:
    .half 0, 62, 110, 152, 240, 286, 194, 328, 458, 374, 408, 532, 668, 714, 792, 746
    .half 908, 286, 0, 3944, 956, 1068, 586, 824, 4246, 4386, 4508, 5244, 5346, 5482, 6650, 1246
    .half 0, 1296, 2300, 1342, 7270, 3332, 3862, 5162, 6492, 6544, 4034, 1112, 856, 990, 1022, 6596
    .half 4878, 1388, 4972, 5066, 1434, 1480, 5530, 1526, 5578, 5626, 1152, 1196, 1572, 1614, 2510, 5674
    .half 2638, 2684, 2730, 5722, 2776, 2822, 2868, 5770, 2914, 2960, 3006, 3052, 3098, 3144, 3190, 5818
    .half 3236, 3282, 3378, 5866, 3424, 3470, 3516, 3562, 3608, 3654, 3700, 6952, 7004, 7056, 3746, 476
    .half 1692, 2552, 1732, 1652, 1810, 1770, 1850, 1890, 3908, 1930, 1970, 2010, 2050, 2090, 2130, 2170
    .half 2210, 7326, 6700, 5914, 6750, 640, 2248, 4110, 4290, 0, 7162, 5962, 7108, 2464, 2592, 4150
    .half 2358, 2352, 4432, 2396, 3780, 2424, 2324, 3812, 2368, 3986, 4554, 4600, 4646, 4692, 4738, 4784
    .half 6010, 6058, 6106, 6154, 6202, 6250, 4830, 4924, 5018, 6800, 4064, 6298, 6346, 6850, 6900, 5112
    .half 0, 0, 0, 0, 0, 0, 7382, 7214, 4190, 4330, 0, 4452, 6, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 7438, 7494
    .half 7550, 7606, 5426, 7662, 7754, 6394, 5188, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 5290, 7810, 7866, 8030, 7920, 8140, 5372
    .half 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .half 0, 8250, 6440, 7974, 7698, 8084, 8194, 8306, 0, 0, 0, 0, 0, 0, 0, 0
