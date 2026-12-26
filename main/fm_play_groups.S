/* void fm_play_groups(const uint32_t* pixels, uint32_t groups, volatile uint32_t* reg, uint32_t high_bits, int32_t black)
 *
 * Sends 32 brightness bytes per group to the frequency field of the radio's tone generator.
 *
 * A store to this register takes 15 cycles and the next one waits for it, so 16 cycles per pixel leave time for the
 * five instructions that make the value. A load after a store waits too and costs about 6 cycles more, so 8 words are
 * loaded at once: the last pixel of a group lasts about twice as long as the others.
 */
    .option norvc
    .section .iram1.fm_play_groups, "ax", @progbits
    .balign 4
    .global fm_play_groups
    .type fm_play_groups, @function

    .macro PIXEL word, shift, nops
    srli a6, \word, \shift
    andi a6, a6, 0x1f
    add  a6, a6, a4
    andi a6, a6, 0x3ff
    or   a6, a6, a3
    .rept \nops
    nop
    .endr
    sw   a6, 0(a2)
    .endm

    .macro WORD word, first_nops
    PIXEL \word, 3, \first_nops
    PIXEL \word, 11, 10
    PIXEL \word, 19, 10
    PIXEL \word, 27, 10
    .endm

fm_play_groups:
1:
    lw   t0, 0(a0)
    lw   t1, 4(a0)
    lw   t2, 8(a0)
    lw   t3, 12(a0)
    lw   t4, 16(a0)
    lw   t5, 20(a0)
    lw   t6, 24(a0)
    lw   a5, 28(a0)
    addi a0, a0, 32
    addi a1, a1, -1
    WORD t0, 0
    WORD t1, 10
    WORD t2, 10
    WORD t3, 10
    WORD t4, 10
    WORD t5, 10
    WORD t6, 10
    WORD a5, 10
    bnez a1, 2f
    ret
2:
    j    1b
    .size fm_play_groups, . - fm_play_groups
