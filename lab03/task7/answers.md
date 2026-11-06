# Lab 3, Task 7: answers

## (a)

Units 7493: CKA_n = clk, CKB_n = units QA, cleared by r_u = (QD·QB) + rst.

Tens 7493: CKB_n = tens QA, cleared by r_t = (QC·QB) + rst, with its QD unused.

The tens counter is clocked by **units QD**. QD is 1 for counts 8 and 9 and falls exactly once per 10 seconds, when the units clear from 10 to 0. QA, QB and QC all fall more often than that.

The testbench prints `ALL_TASK7_COUNTS_CORRECT`.

## (b)

59 → 00, with times from the falling clock edge:

| Time (ns) | Event | Display (tens, units) |
|---|---|---|
| 0 | clock falls | 5, 9 |
| 15 | units QA falls | 5, 8 |
| 30 | units QB rises | 5, 10 |
| 50 | r_u rises | 5, 10 |
| 70 | units clear, so units QD falls | 5, 0 |
| 85 | tens QA falls | 4, 0 |
| 100 | tens QB rises | 6, 0 |
| 120 | r_t rises | 6, 0 |
| 140 | tens clear | **0, 0** |

The display passes through 58, 5-10, 50, 40 and 60, and settles **140 ns** after the edge. r_u falls at 90 ns and r_t at 160 ns.

**Smallest period:** by the Task 4(d) rule, the read at T − 1 must come after 140 ns, so T = **142 ns**. A sweep confirmed it: T = 141 gives wrong counts and T = 142 gives `ALL_TASK7_COUNTS_CORRECT`. `T` was overridden from the command line, so `tb.v` still has T = 400.

Here r_t still being high at 160 ns does not add a limit. Unlike the BCD counter's r on its own clock, r_t only blocks tens clock edges, and the next one is 10 seconds away. r_u has already fallen at 90 ns, before the next clock edge.
