# Lab 3, Task 4: answers

## (a)

`counter16`: CKA_n = clk, CKB_n = QA, R01 = R02 = rst.

Periods: QA = 2T, QB = 4T, QC = 8T, QD = 16T. Each stage halves the frequency of the one before it, so apart from counting the circuit is a **frequency divider** (÷2, ÷4, ÷8, ÷16).

## (b)

`bcd_counter`: one 7493, with a 7408 giving is10 = QD·QB and a 7432 giving r = is10 + rst, and R01 = R02 = r. QD·QB is first 1 at count 10 (1010). The testbench prints `ALL_TASK4_COUNTS_CORRECT (T = 400 ns)`.

## (c)

Times are measured from the falling clock edge.

**`counter16`, 7 → 8:**

| Time (ns) | Event | Count |
|---|---|---|
| 15 | QA falls | 6 |
| 30 | QB falls | 4 |
| 45 | QC falls | 0 |
| 60 | QD rises | 8 |

**`bcd_counter`, 9 → 0:**

| Time (ns) | Event | Count |
|---|---|---|
| 15 | QA falls | 8 |
| 30 | QB rises | 10 |
| 40 | is10 rises (AND) | 10 |
| 50 | r rises (OR) | 10 |
| 70 | 7493 clears | 0 |
| 80, 90 | is10 falls, then r falls | 0 |

The value 10 is on the outputs for **40 ns** (30 to 70 ns).

**False 8s on `counter16`**, from the simulation of all 16 transitions:

| Transition | Values passed through | 8 appears | For |
|---|---|---|---|
| 9 → 10 | 9, 8, 10 | 15–30 ns | 15 ns |
| 11 → 12 | 11, 10, 8, 12 | 30–45 ns | 15 ns |
| 15 → 0 | 15, 14, 12, 8, 0 | 45–60 ns | 15 ns |

So the lamp's decoder would see a 15 ns false 8 in each of these three transitions. The real 8 arrives through 7 → 8.

## (d)

Smallest period from a 1 ns sweep (40–130 ns), run by overriding `T` from the command line, so `tb.v` still has T = 400:

| Counter | Smallest correct T | Wrong just below |
|---|---|---|
| `counter16` | **62 ns** | T = 61: 2 wrong counts |
| `bcd_counter` | **91 ns** | T = 90: 10 wrong counts |

**`counter16`:** the slowest transition (15 → 0, and 7 → 8) ripples through 4 stages: 4 × 15 = 60 ns. The testbench reads at T − 1, which must be after 60 ns. At exactly 60 ns (T = 61) the read happens in the same time step, just before the update, and sees the old value. So T − 1 > 60, which gives 62 in whole ns.

**`bcd_counter`:** it has two limits.

- It settles at 70 ns (30 ns to reach 10, 20 ns through two gates, 20 ns to clear). By the same read rule, this requires T ≥ 72.
- More importantly, r stays high until 90 ns (clear at 70, then 10 ns AND + 10 ns OR). A falling clock edge while r = 1 is ignored, so that count is lost. The next edge must come strictly after 90 ns, which gives T = 91. This is why T = 72–90 still gives wrong counts even though the outputs have settled.

The BCD counter needs a longer period because it counts up to 10 and must then pass through the gates and the clear in both directions. `counter16` has no feedback.
