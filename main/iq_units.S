/* Written by tools/make_iq_units.py, do not edit.
 *
 * uint32_t* iq_make_units(const uint32_t* pixels, uint32_t* out, const uint32_t* pixels_end, const vtx::CarrierFactors* factors,
 *                         uint32_t carrier, uint32_t carrier_step, const vtx::BlockTable* blocks, vtx::SignalState* state)
 *
 * The same as vtx::makeUnits() in iq_signal.h, for an even number of groups. Uses gp and tp, so interrupts have to be off.
 */
    .option norvc
    .option norelax
    .section .iram1.iq_make_units, "ax", @progbits
    .balign 4
    .global iq_make_units
    .type iq_make_units, @function

iq_make_units:
    addi sp, sp, -64
    sw   s0, 0(sp)
    sw   s1, 4(sp)
    sw   s2, 8(sp)
    sw   s3, 12(sp)
    sw   s4, 16(sp)
    sw   s5, 20(sp)
    sw   s6, 24(sp)
    sw   s7, 28(sp)
    sw   s8, 32(sp)
    sw   s9, 36(sp)
    sw   s10, 40(sp)
    sw   s11, 44(sp)
    sw   ra, 48(sp)
    sw   gp, 52(sp)
    sw   tp, 56(sp)
    sw   a7, 60(sp)
    lw   s0, 0(a7)
    lw   s1, 4(a7)
    li   s2, 0xfc00
    li   s3, 0x00ff00ff
    li   s4, 0xffff0000
    li   s5, 92
1:
    srli t0, a4, 21
    andi t1, t0, 0x7f8
    add  t2, t1, a3
    add  a4, a4, a5
    lw   t3, 0(a0)
    lw   t4, 4(a0)
    lw   t5, 8(a0)
    lw   t6, 0(t2)
    lw   s6, 4(t2)
    srli s7, t4, 8
    andi s8, s7, 0xff
    addi s9, s8, -128
    srli s10, t4, 24
    addi s11, s10, -128
    mul  ra, s9, t6
    mul  gp, s11, s6
    and  tp, t3, s3
    add  a7, ra, gp
    slli t0, a7, 16
    add  t1, t0, a7
    neg  t2, t1
    srli s7, t2, 16
    add  s8, t0, s7
    and  s10, t2, s4
    srli s9, a7, 16
    add  t6, s10, s9
    mul  s11, tp, s5
    srli s6, s1, 6
    add  t3, s11, a7
    srli ra, t3, 16
    add  s0, s0, t3
    and  gp, s0, s2
    add  t1, s6, gp
    add  t0, t1, a6
    lw   s7, 0(t0)
    lw   t2, 4(t0)
    lw   s10, 8(t0)
    sw   s7, 0(a1)
    sw   t2, 4(a1)
    sw   s10, 8(a1)
    add  s0, s0, ra
    and  s9, s0, s2
    srli tp, gp, 6
    add  s11, tp, s9
    add  a7, s11, a6
    lw   t3, 0(a7)
    lw   s6, 4(a7)
    lw   t1, 8(a7)
    sw   t3, 12(a1)
    sw   s6, 16(a1)
    sw   t1, 20(a1)
    and  t0, t4, s3
    mul  s7, t0, s5
    srli t2, s9, 6
    add  s10, s7, s8
    srli ra, s10, 16
    add  s0, s0, s10
    and  gp, s0, s2
    add  tp, t2, gp
    add  s11, tp, a6
    lw   a7, 0(s11)
    lw   t3, 4(s11)
    lw   s6, 8(s11)
    sw   a7, 24(a1)
    sw   t3, 28(a1)
    sw   s6, 32(a1)
    add  s0, s0, ra
    and  t1, s0, s2
    srli t4, gp, 6
    add  t0, t4, t1
    add  s9, t0, a6
    lw   s7, 0(s9)
    lw   s8, 4(s9)
    lw   s10, 8(s9)
    sw   s7, 36(a1)
    sw   s8, 40(a1)
    sw   s10, 44(a1)
    and  t2, t5, s3
    mul  tp, t2, s5
    srli s11, t1, 6
    add  a7, tp, t6
    srli t3, a7, 16
    add  s0, s0, a7
    and  s6, s0, s2
    add  ra, s11, s6
    add  gp, ra, a6
    lw   t4, 0(gp)
    lw   t0, 4(gp)
    lw   s9, 8(gp)
    sw   t4, 48(a1)
    sw   t0, 52(a1)
    sw   s9, 56(a1)
    add  s0, s0, t3
    and  s7, s0, s2
    srli s8, s6, 6
    add  s10, s8, s7
    add  t5, s10, a6
    lw   t2, 0(t5)
    lw   t1, 4(t5)
    lw   tp, 8(t5)
    sw   t2, 60(a1)
    sw   t1, 64(a1)
    sw   tp, 68(a1)
    srli t6, a4, 21
    andi a7, t6, 0x7f8
    add  s11, a7, a3
    add  a4, a4, a5
    lw   ra, 12(a0)
    lw   gp, 16(a0)
    lw   t4, 20(a0)
    lw   t0, 0(s11)
    lw   s9, 4(s11)
    srli t3, gp, 8
    andi s6, t3, 0xff
    addi s8, s6, -128
    srli s10, gp, 24
    addi t5, s10, -128
    mul  t2, s8, t0
    mul  t1, t5, s9
    and  tp, ra, s3
    add  t6, t2, t1
    slli a7, t6, 16
    add  s11, a7, t6
    neg  t3, s11
    srli s6, t3, 16
    add  s10, a7, s6
    and  s8, t3, s4
    srli t0, t6, 16
    add  t5, s8, t0
    mul  s9, tp, s5
    srli ra, s7, 6
    add  t2, s9, t6
    srli t1, t2, 16
    add  s0, s0, t2
    and  s11, s0, s2
    add  a7, ra, s11
    add  s6, a7, a6
    lw   t3, 0(s6)
    lw   s8, 4(s6)
    lw   t0, 8(s6)
    sw   t3, 72(a1)
    sw   s8, 76(a1)
    sw   t0, 80(a1)
    add  s0, s0, t1
    and  tp, s0, s2
    srli s7, s11, 6
    add  s9, s7, tp
    add  t6, s9, a6
    lw   t2, 0(t6)
    lw   ra, 4(t6)
    lw   a7, 8(t6)
    sw   t2, 84(a1)
    sw   ra, 88(a1)
    sw   a7, 92(a1)
    and  s6, gp, s3
    mul  t3, s6, s5
    srli s8, tp, 6
    add  t0, t3, s10
    srli t1, t0, 16
    add  s0, s0, t0
    and  s11, s0, s2
    add  s7, s8, s11
    add  s9, s7, a6
    lw   t6, 0(s9)
    lw   t2, 4(s9)
    lw   ra, 8(s9)
    sw   t6, 96(a1)
    sw   t2, 100(a1)
    sw   ra, 104(a1)
    add  s0, s0, t1
    and  a7, s0, s2
    srli gp, s11, 6
    add  s6, gp, a7
    add  tp, s6, a6
    lw   t3, 0(tp)
    lw   s10, 4(tp)
    lw   t0, 8(tp)
    sw   t3, 108(a1)
    sw   s10, 112(a1)
    sw   t0, 116(a1)
    and  s8, t4, s3
    mul  s7, s8, s5
    srli s9, a7, 6
    add  t6, s7, t5
    srli t2, t6, 16
    add  s0, s0, t6
    and  ra, s0, s2
    add  t1, s9, ra
    add  s11, t1, a6
    lw   gp, 0(s11)
    lw   s6, 4(s11)
    lw   tp, 8(s11)
    sw   gp, 120(a1)
    sw   s6, 124(a1)
    sw   tp, 128(a1)
    add  s0, s0, t2
    and  s1, s0, s2
    srli t3, ra, 6
    add  s10, t3, s1
    add  t0, s10, a6
    lw   t4, 0(t0)
    lw   s8, 4(t0)
    lw   a7, 8(t0)
    sw   t4, 132(a1)
    sw   s8, 136(a1)
    sw   a7, 140(a1)
    addi a0, a0, 24
    addi a1, a1, 144
    bne  a0, a2, 1b
    lw   a7, 60(sp)
    sw   s0, 0(a7)
    sw   s1, 4(a7)
    lw   s0, 0(sp)
    lw   s1, 4(sp)
    lw   s2, 8(sp)
    lw   s3, 12(sp)
    lw   s4, 16(sp)
    lw   s5, 20(sp)
    lw   s6, 24(sp)
    lw   s7, 28(sp)
    lw   s8, 32(sp)
    lw   s9, 36(sp)
    lw   s10, 40(sp)
    lw   s11, 44(sp)
    lw   ra, 48(sp)
    lw   gp, 52(sp)
    lw   tp, 56(sp)
    addi sp, sp, 64
    mv   a0, a1
    ret
    .size iq_make_units, . - iq_make_units
