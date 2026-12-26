"""Writes main/iq_units.S, the inner loop of the signal. Usage: python tools/make_iq_units.py

The player of the radio takes a sample every 6 cycles, 18 cycles for a pixel. The loop does the same as makeUnits() in
iq_signal.h, two groups of six pixels per round. The instructions are listed below in a readable order, without a thought
for the pipeline. The script then moves them so that none waits for the result of a multiplication or a load, and finds
the registers.
"""
import pathlib
import re

GROUPS = 2      # per round of the loop
BRIGHTNESS_FACTOR = 92
SLOW = {'mul': 2, 'lw': 2}      # cycles until the result can be used, all others 1

# These keep their register. The arguments are in a0..a7.
FIXED = {'pixels': 'a0', 'out': 'a1', 'end': 'a2', 'factors': 'a3', 'carrier': 'a4', 'step': 'a5', 'blocks': 'a6', 'state': 'a7',
         'phase': 's0', 'last': 's1', 'mask': 's2', 'lumas': 's3', 'high': 's4', 'k': 's5'}
FREE = ['t0', 't1', 't2', 't3', 't4', 't5', 't6', 's6', 's7', 's8', 's9', 's10', 's11', 'ra', 'gp', 'tp', 'a7']
SAVED = [f's{n}' for n in range(12)] + ['ra', 'gp', 'tp']

ops = []        # (operation, result or None, sources, text with {names})


def op(text):
    """Adds an instruction. Names in braces are values; the first one is the result, except in stores."""
    names = re.findall(r'\{(\w+)\}', text)
    name = text.split()[0]
    if name == 'sw':
        ops.append((name, None, names, text))
    else:
        ops.append((name, names[0], names[1:], text))


def group(g):
    """Six pixels. v() makes the names of this group's values unique."""
    v = lambda name: f'{name}_{g}'
    word = 12 * g
    out = 72 * g
    op(f'srli {{{v("i")}}}, {{carrier}}, 21')
    op(f'andi {{{v("i2")}}}, {{{v("i")}}}, 0x7f8')
    op(f'add  {{{v("i3")}}}, {{{v("i2")}}}, {{factors}}')
    op('add  {carrier}, {carrier}, {step}')
    for n in range(3):
        op(f'lw   {{{v(f"w{n}")}}}, {word + 4 * n}({{pixels}})')
    op(f'lw   {{{v("fu")}}}, 0({{{v("i3")}}})')
    op(f'lw   {{{v("fv")}}}, 4({{{v("i3")}}})')
    op(f'srli {{{v("u")}}}, {{{v("w1")}}}, 8')
    op(f'andi {{{v("u2")}}}, {{{v("u")}}}, 0xff')
    op(f'addi {{{v("u3")}}}, {{{v("u2")}}}, -128')
    op(f'srli {{{v("v")}}}, {{{v("w1")}}}, 24')
    op(f'addi {{{v("v2")}}}, {{{v("v")}}}, -128')
    op(f'mul  {{{v("pu")}}}, {{{v("u3")}}}, {{{v("fu")}}}')
    op(f'mul  {{{v("pv")}}}, {{{v("v2")}}}, {{{v("fv")}}}')
    op(f'add  {{{v("c0")}}}, {{{v("pu")}}}, {{{v("pv")}}}')
    op(f'slli {{{v("x0")}}}, {{{v("c0")}}}, 16')
    op(f'add  {{{v("s")}}}, {{{v("x0")}}}, {{{v("c0")}}}')
    op(f'neg  {{{v("x2")}}}, {{{v("s")}}}')
    op(f'srli {{{v("x2l")}}}, {{{v("x2")}}}, 16')
    op(f'add  {{{v("c1")}}}, {{{v("x0")}}}, {{{v("x2l")}}}')
    op(f'and  {{{v("x2h")}}}, {{{v("x2")}}}, {{high}}')
    op(f'srli {{{v("x1l")}}}, {{{v("c0")}}}, 16')
    op(f'add  {{{v("c2")}}}, {{{v("x2h")}}}, {{{v("x1l")}}}')
    for pair in range(3):
        p = lambda name: f'{name}{pair}_{g}'
        op(f'and  {{{p("y")}}}, {{{p("w")}}}, {{lumas}}')
        op(f'mul  {{{p("yk")}}}, {{{p("y")}}}, {{k}}')
        op(f'add  {{{p("t")}}}, {{{p("yk")}}}, {{{p("c")}}}')
        op(f'srli {{{p("th")}}}, {{{p("t")}}}, 16')
        for n in range(2):
            index = 6 * g + 2 * pair + n
            q = lambda name: f'{name}{index}'
            before = 'last' if index == 0 else f'now{index - 1}'
            now = 'last_new' if index == 6 * GROUPS - 1 else q('now')
            op(f'add  {{phase}}, {{phase}}, {{{p("t") if n == 0 else p("th")}}}')
            op(f'and  {{{now}}}, {{phase}}, {{mask}}')
            op(f'srli {{{q("b")}}}, {{{before}}}, 6')
            op(f'add  {{{q("a")}}}, {{{q("b")}}}, {{{now}}}')
            op(f'add  {{{q("at")}}}, {{{q("a")}}}, {{blocks}}')
            for k in range(3):
                op(f'lw   {{{q(f"d{k}_")}}}, {4 * k}({{{q("at")}}})')
            for k in range(3):
                op(f'sw   {{{q(f"d{k}_")}}}, {out + 24 * pair + 12 * n + 4 * k}({{out}})')


def schedule():
    """Takes, cycle by cycle, the first instruction of the list whose inputs are ready."""
    # The values that go round change in place, so everything that uses the old value has to come before the change.
    before = [set() for _ in ops]
    delay = {}
    writer, readers = {}, {}
    for n, (name, result, sources, _) in enumerate(ops):
        for s in sources:
            if s in writer:
                before[n].add(writer[s])
                delay[(writer[s], n)] = SLOW.get(ops[writer[s]][0], 1)
            readers.setdefault(s, []).append(n)
        if result is not None:
            if result in writer or result in FIXED:
                for r in readers.get(result, []):
                    if r != n:
                        before[n].add(r)
            writer[result] = n
            readers[result] = []
    done, order, cycle, waits = {}, [], 0, 0
    left = list(range(len(ops)))
    while left:
        for n in left:
            if n - left[0] > WINDOW:
                n = None
                break
            if all(b in done and done[b] + delay.get((b, n), 1) <= cycle for b in before[n]):
                break
        else:
            n = None
        if n is None:
            waits += 1
        else:
            done[n] = cycle
            order.append(n)
            left.remove(n)
        cycle += 1
    return order, waits


def registers(order):
    """Gives every value a register from its calculation to its last use."""
    last_use = {}
    for at, n in enumerate(order):
        for s in ops[n][2]:
            last_use[s] = at
    where = dict(FIXED)
    where['last_new'] = FIXED['last']
    free = list(FREE)
    lines, most = [], 0
    for at, n in enumerate(order):
        _, result, sources, text = ops[n]
        used = {s: where[s] for s in sources}
        # Without duplicates, but in a fixed order: that of a set changes from run to run, and the registers with it.
        for s in dict.fromkeys(sources):
            if s not in FIXED and s != 'last_new' and last_use[s] == at:
                free.append(where.pop(s))
        if result is not None and result not in where:
            if not free:
                return None, 99
            where[result] = free.pop(0)
        most = max(most, len(FREE) - len(free))
        names = dict(used)
        if result is not None:
            names[result] = where[result]
        lines.append('    ' + re.sub(r'\{(\w+)\}', lambda m: names[m.group(1)], text))
    return lines, most


for g in range(GROUPS):
    group(g)
best = None
for WINDOW in range(1, 60):
    order, waits = schedule()
    lines, most = registers(order)
    if lines is not None and (best is None or waits < best[1]):
        best = (lines, waits, most, WINDOW)
lines, waits, most, window = best
cycles = len(lines) + waits + 3
print(f'{len(lines)} instructions, {waits} waits, {most} registers, window {window}: {cycles / 6 / GROUPS:.2f} cycles per pixel')

frame = (4 * len(SAVED) + 4 + 15) // 16 * 16
out = ['''/* Written by tools/make_iq_units.py, do not edit.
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

iq_make_units:''', f'    addi sp, sp, -{frame}']
out += [f'    sw   {r}, {4 * n}(sp)' for n, r in enumerate(SAVED)] + [f'    sw   a7, {4 * len(SAVED)}(sp)']
out += [f'    lw   {FIXED["phase"]}, 0(a7)', f'    lw   {FIXED["last"]}, 4(a7)', f'    li   {FIXED["mask"]}, 0xfc00', f'    li   {FIXED["lumas"]}, 0x00ff00ff',
        f'    li   {FIXED["high"]}, 0xffff0000', f'    li   {FIXED["k"]}, {BRIGHTNESS_FACTOR}', '1:']
out += lines
out += [f'    addi a0, a0, {12 * GROUPS}', f'    addi a1, a1, {72 * GROUPS}', '    bne  a0, a2, 1b',
        f'    lw   a7, {4 * len(SAVED)}(sp)', f'    sw   {FIXED["phase"]}, 0(a7)', f'    sw   {FIXED["last"]}, 4(a7)']
out += [f'    lw   {r}, {4 * n}(sp)' for n, r in enumerate(SAVED)]
out += [f'    addi sp, sp, {frame}', '    mv   a0, a1', '    ret', '    .size iq_make_units, . - iq_make_units', '']
path = pathlib.Path(__file__).parent.parent / 'main' / 'iq_units.S'
path.write_text('\n'.join(out), newline='')
