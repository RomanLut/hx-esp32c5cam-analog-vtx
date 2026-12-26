/* Written by tools/make_play_color.py, do not edit.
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

fm_play_color:
    addi sp, sp, -64
    sw   gp, 0(sp)
    sw   s0, 4(sp)
    sw   s1, 8(sp)
    sw   s2, 12(sp)
    sw   s3, 16(sp)
    sw   s4, 20(sp)
    sw   s5, 24(sp)
    sw   s6, 28(sp)
    sw   s7, 32(sp)
    sw   s8, 36(sp)
    sw   s9, 40(sp)
    sw   s10, 44(sp)
    sw   s11, 48(sp)
    li   t1, 0xff0000
    lw   t2, 0(a0)
    lw   t3, 4(a0)
    lw   s1, 0(a1)
    lw   s3, 4(a1)
    srai s2, s1, 16
    slli s1, s1, 16
    srai s1, s1, 16
    srai s4, s3, 16
    slli s3, s3, 16
    srai s3, s3, 16
    slli s10, t3, 16
    srli s10, s10, 24
    addi s10, s10, -128
    mul  s1, s1, s10
    mul  s3, s3, s10
    srli s10, t3, 24
    addi s10, s10, -128
    mul  s2, s2, s10
    mul  s4, s4, s10
    add  s1, s1, s2
    add  s3, s3, s4
    andi s0, t2, 0xff
    slli s0, s0, 9
    add  s0, s0, s1
    add  s0, s0, a4
    srai s0, s0, 12
    andi s0, s0, 0x3ff
    or   s0, s0, a3

    /* Every group starts by the cycle counter: waits until less than 32 cycles are left, then jumps over the nops that
     * are too many. Without this the DMA of the camera delays some loads by a few cycles, the lines get different
     * lengths, and the colour carrier drifts away from its phase: one cycle is 7 degrees. */
    la   gp, 3f
1:
    csrr s11, cycle
    sub  s11, a7, s11
    addi s11, s11, -24
    bgez s11, 1b
    csrr s11, cycle
    /* In the loop there are two instructions here. */
    nop
    nop
    sub  s11, a7, s11
    srai s10, s11, 31
    not  s10, s10
    and  s11, s11, s10
    slli s11, s11, 2
    sub  s11, gp, s11
    jr   s11
    .balign 4
    .rept 32
    nop
    .endr
3:
    sw   s0, 0(a2)
    /* pixel 1 */
    mul  s2, s3, a5
    and  t0, t2, t1
    srli t0, t0, 7
    add  t0, t0, s3
    add  t0, t0, a4
    srai t0, t0, 12
    andi t0, t0, 0x3ff
    or   t0, t0, a3
    srai s2, s2, 10
    sub  s2, s2, s1
    lw   t6, 16(a0)
    lw   s5, 8(a1)
    lw   s7, 12(a1)
    sw   t0, 0(a2)
    /* pixel 2 */
    mul  s1, s2, a5
    andi t0, t3, 0xff
    slli t0, t0, 9
    add  t0, t0, s2
    add  t0, t0, a4
    srai t0, t0, 12
    andi t0, t0, 0x3ff
    or   t0, t0, a3
    srai s1, s1, 10
    sub  s1, s1, s3
    srai s6, s5, 16
    slli s5, s5, 16
    srai s5, s5, 16
    srai s8, s7, 16
    slli s7, s7, 16
    srai s7, s7, 16
    slli s10, t6, 16
    srli s10, s10, 24
    addi s10, s10, -128
    mul  s5, s5, s10
    sw   t0, 0(a2)
    /* pixel 3 */
    mul  s3, s1, a5
    and  t0, t3, t1
    srli t0, t0, 7
    add  t0, t0, s1
    add  t0, t0, a4
    srai t0, t0, 12
    andi t0, t0, 0x3ff
    or   t0, t0, a3
    srai s3, s3, 10
    sub  s3, s3, s2
    mul  s7, s7, s10
    srli s10, t6, 24
    addi s10, s10, -128
    mul  s6, s6, s10
    mul  s8, s8, s10
    add  s5, s5, s6
    lw   t4, 8(a0)
    lw   t5, 12(a0)
    lw   s9, 20(a0)
    sw   t0, 0(a2)
    /* pixel 4 */
    mul  s2, s3, a5
    andi t0, t4, 0xff
    slli t0, t0, 9
    add  t0, t0, s3
    add  t0, t0, a4
    srai t0, t0, 12
    andi t0, t0, 0x3ff
    or   t0, t0, a3
    srai s2, s2, 10
    sub  s2, s2, s1
    add  s7, s7, s8
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    sw   t0, 0(a2)
    /* pixel 5 */
    and  t0, t4, t1
    srli t0, t0, 7
    add  t0, t0, s2
    add  t0, t0, a4
    srai t0, t0, 12
    andi t0, t0, 0x3ff
    or   t0, t0, a3
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    sw   t0, 0(a2)
    /* pixel 6 */
    andi t0, t5, 0xff
    slli t0, t0, 9
    add  t0, t0, s5
    add  t0, t0, a4
    srai t0, t0, 12
    andi t0, t0, 0x3ff
    or   t0, t0, a3
    lw   t3, 28(a0)
    lw   s1, 16(a1)
    lw   s3, 20(a1)
    sw   t0, 0(a2)
    /* pixel 7 */
    mul  s6, s7, a5
    and  t0, t5, t1
    srli t0, t0, 7
    add  t0, t0, s7
    add  t0, t0, a4
    srai t0, t0, 12
    andi t0, t0, 0x3ff
    or   t0, t0, a3
    srai s6, s6, 10
    sub  s6, s6, s5
    srai s2, s1, 16
    slli s1, s1, 16
    srai s1, s1, 16
    srai s4, s3, 16
    slli s3, s3, 16
    srai s3, s3, 16
    slli s10, t3, 16
    srli s10, s10, 24
    addi s10, s10, -128
    mul  s1, s1, s10
    sw   t0, 0(a2)
    /* pixel 8 */
    mul  s5, s6, a5
    andi t0, t6, 0xff
    slli t0, t0, 9
    add  t0, t0, s6
    add  t0, t0, a4
    srai t0, t0, 12
    andi t0, t0, 0x3ff
    or   t0, t0, a3
    srai s5, s5, 10
    sub  s5, s5, s7
    mul  s3, s3, s10
    srli s10, t3, 24
    addi s10, s10, -128
    mul  s2, s2, s10
    mul  s4, s4, s10
    add  s1, s1, s2
    lw   t2, 24(a0)
    sw   t0, 0(a2)
    /* pixel 9 */
    mul  s7, s5, a5
    and  t0, t6, t1
    srli t0, t0, 7
    add  t0, t0, s5
    add  t0, t0, a4
    srai t0, t0, 12
    andi t0, t0, 0x3ff
    or   t0, t0, a3
    srai s7, s7, 10
    sub  s7, s7, s6
    add  s3, s3, s4
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    sw   t0, 0(a2)
    /* pixel 10 */
    mul  s6, s7, a5
    andi t0, s9, 0xff
    slli t0, t0, 9
    add  t0, t0, s7
    add  t0, t0, a4
    srai t0, t0, 12
    andi t0, t0, 0x3ff
    or   t0, t0, a3
    srai s6, s6, 10
    sub  s6, s6, s5
    addi a0, a0, 24
    addi a1, a1, 16
    addi a7, a7, 252
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    sw   t0, 0(a2)
    /* pixel 11 */
    and  t0, s9, t1
    srli t0, t0, 7
    add  t0, t0, s6
    add  t0, t0, a4
    srai t0, t0, 12
    andi t0, t0, 0x3ff
    or   t0, t0, a3
    andi s0, t2, 0xff
    slli s0, s0, 9
    add  s0, s0, s1
    add  s0, s0, a4
    srai s0, s0, 12
    andi s0, s0, 0x3ff
    or   s0, s0, a3
    csrr s11, cycle
    sw   t0, 0(a2)
    beq  a0, a6, 4f
    sub  s11, a7, s11
    srai s10, s11, 31
    not  s10, s10
    and  s11, s11, s10
    slli s11, s11, 2
    sub  s11, gp, s11
    jr   s11
4:
    lw   gp, 0(sp)
    lw   s0, 4(sp)
    lw   s1, 8(sp)
    lw   s2, 12(sp)
    lw   s3, 16(sp)
    lw   s4, 20(sp)
    lw   s5, 24(sp)
    lw   s6, 28(sp)
    lw   s7, 32(sp)
    lw   s8, 36(sp)
    lw   s9, 40(sp)
    lw   s10, 44(sp)
    lw   s11, 48(sp)
    addi sp, sp, 64
    ret
    .size fm_play_color, . - fm_play_color
