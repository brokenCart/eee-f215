# Lab 3, Task 9: answers

## (a)

`skew_shift.v`: one 7474 holds both flip-flops, and a `generate` loop builds N 7408 buffers (`c[0] = clk`, `c[i+1]` = buffered `c[i]`, FF2 clocked by `c[N]`).

## (b)

q1 always changes 20 ns after the edge at FF1 (t_pcq), and the edge reaches FF2 at 10·N ns.

| N | edge at FF2 (ns) | q1 changes at (ns) | violation? | q2 correct? |
|---|---|---|---|---|
| 0 | 0 | 20 | none (20 ns after edge) | yes |
| 1 | 10 | 20 | none (10 ns after edge, ≥ t_h = 5) | yes |
| 2 | 20 | 20 | HOLD (0 ns after edge) | no: `x` |
| 3 | 30 | 20 | SETUP (10 ns before edge, < t_su = 15) | no: `x` |
| 4 | 40 | 20 | none (20 ns before edge, ≥ t_su) | **no: wrong, silently** |

The simulation confirms the prediction. Notes on the run:

- N = 2 and N = 3 only go wrong on edges where q1 changes. On the others no message is printed and q2 is correct (edges 1, 3, 7, 9, 10, 12).
- For N = 2, q1 and the edge arrive at the same instant. This simulator reports it as a hold violation, but with the events processed in the other order it could be reported as a setup violation. Either way the result is `x`.

**The silent case is N = 4.** All timing checks pass, but FF2 captures the *new* q1, so the data races through and q2 equals what q1 is becoming: q2 follows d one edge too early, and the register behaves as one stage rather than two.

## (c)

The new q1 must not change until after FF2's hold window closes:

t_skew + t_h ≤ t_pcq, so t_skew ≤ t_pcq − t_h = 20 − 5 = **15 ns**

This gives N ≤ 1, matching the results. It also covers N = 4, which passes every printed check but still breaks this rule.

A slower clock would **not** fix N = 2. Both q1's change and the delayed edge are timed from the same clock edge, so T does not appear in the condition. Hold problems of this kind do not depend on frequency.

## (d)

With 4 buffers on FF1's clock, FF2 sees the edge at 0 and q1 changes at 40 + 20 = 60 ns, so the hold check passes easily and data shifts correctly at T = 400 (tested on a copy).

The cost moves to setup: q1 launched at 40 ns must reach FF2 before its next edge:

t_skew + t_pcq + t_su ≤ T, so T ≥ 40 + 20 + 15 = **75 ns**, compared with 35 ns with no skew.

I tested this on a copy: FF2's first setup violation appears at T = 74 (14 ns before the edge), as predicted.

FF1 also now samples d 40 ns late, which is a further constraint. In that copy d changes on the falling edge, so T/2 must be at least 40 + 5 ns. Output was fully correct only for T ≥ 90 among the periods tried (400, 200, 100, 90), and T = 80, 76 and 75 give FF1 setup violations.

Delaying the launching flip-flop trades a hold failure, which no clock speed can fix, for a lower maximum frequency, which a slower clock can.
