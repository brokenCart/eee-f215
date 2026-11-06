# Lab 3, Task 1: answers

## (a)

Prediction from the code:

| Edge | d | A: q1 q2 q3 | B: q1 q2 q3 | C: q1 q2 q3 |
|---|---|---|---|---|
| 1 | 1 | 1 x x | 1 1 1 | 1 x x |
| 2 | 0 | 0 1 x | 0 0 0 | 0 1 x |
| 3 | 1 | 1 0 1 | 1 1 1 | 1 0 1 |
| 4 | 1 | 1 1 0 | 1 1 1 | 1 1 0 |
| 5 | 0 | 0 1 1 | 0 0 0 | 0 1 1 |

The simulation matches this table on every edge, so no corrections were needed.

## (b)

A and C are 3-stage shift registers. B is not: after every edge q1 = q2 = q3 = d. In B, q1 updates immediately, q2 then reads the new q1, and q3 reads the new q2. The code describes **one** flip-flop (D = d) whose output drives all three names.

## (c)

Simulated q1 q2 q3 after edges 1–10:

| Version D | Output |
|---|---|
| Given order (q1, q2, q3), `=` | 1xx 000 100 111 011 000 100 000 000 000 |
| Reordered (q3, q2, q1), `=` | 111 011 111 111 000 000 111 011 000 000 |
| Given order, `<=` | 1xx 01x 101 110 011 001 100 010 001 000 |
| Reordered, `<=` | 1xx 01x 101 110 011 001 100 010 001 000 |

1. Yes, the output changed. Neither blocking version is a correct shift register, and within a single run the effective order even changes from edge to edge (edge 2 acts as if q1 ran first, edge 3 as if q1 ran last). Because the standard leaves the order open, code like version D is a race: its result depends on the simulator, not on the design, and another simulator or version may give something else.
2. With `<=` both orders give the same, correct shift-register output. All right-hand sides are sampled in the active region, before any non-blocking update happens, so every block reads the values from before the edge and the order no longer matters.
3. `shift_3blk.v` is unchanged: the variants were run on copies.

## (d)

| Edge | swap_nb a, b | swap_b a, b |
|---|---|---|
| 1 | 3, 12 | 3, 12 |
| 2 | 12, 3 | 12, 12 |
| 3 | 3, 12 | 12, 12 |
| 4 | 12, 3 | 12, 12 |

The prediction matches the simulation. In `swap_b`, `a = b` overwrites a at once, so `b = a` reads the new a (which is b) and assigns b to itself. The old value of a (3) is lost, and both registers stay at 12 forever.

## (e)

`shift4_nb` uses `<=` in stage order. `shift4_b` uses `=` from the last stage to the first, so each stage reads its neighbour before that neighbour is overwritten. Both print identical q[0..3] on all 10 edges.

`<=` is still the rule because it is correct regardless of statement order or how the code is split between blocks. The blocking version only works because of a carefully chosen order: one swapped line silently removes flip-flops (version B), it cannot do a swap without a temporary variable (`swap_b`), and split across blocks it becomes a race (version D). With `<=`, the code also reads directly as the hardware: all flip-flops sample at the edge, then update together.
