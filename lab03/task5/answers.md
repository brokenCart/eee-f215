# Lab 3, Task 5: answers

## (a)

For a D flip-flop, D = next state.

| Q3 Q2 Q1 Q0 | D3 D2 D1 D0 | | Q3 Q2 Q1 Q0 | D3 D2 D1 D0 |
|---|---|---|---|---|
| 0000 | 0001 | | 1000 | 1001 |
| 0001 | 0010 | | 1001 | 1010 |
| 0010 | 0011 | | 1010 | 1011 |
| 0011 | 0100 | | 1011 | 1100 |
| 0100 | 0101 | | 1100 | 1101 |
| 0101 | 0110 | | 1101 | 1110 |
| 0110 | 0111 | | 1110 | 1111 |
| 0111 | 1000 | | 1111 | 0000 |

- D0 = Q0'
- D1 = Q1 ⊕ Q0
- D2 = Q2 ⊕ (Q1·Q0)
- D3 = Q3 ⊕ (Q2·Q1·Q0)

Circuit (two 7474, one 7408, one 7486):

```
Q0 ---+--------------------------- [XOR] -- D1   (with Q1)
      +-- [AND] and10 ------------ [XOR] -- D2   (with Q2)
Q1 -------^     |
                +-- [AND] and210 - [XOR] -- D3   (with Q3)
Q2 ------------------^

Q0_n pin ------------------------------- D0
clk -> all four CLK pins, clr_n -> all four CLR_n pins, all PRE_n = 1
```

## (b)

The testbench prints `ALL_TASK5_COUNTS_CORRECT`.

At 7 → 8 all four outputs change **together, 20 ns after the clock edge** (edge at 3120 ns, q = 1000 at 3140 ns). The count goes directly from 7 to 8 with no wrong values in between. The ripple counter in Task 4(c) needed 60 ns and passed through 6, 4 and 0.

## (c)

The slowest path is:

clock edge → Q0 or Q1 (20) → AND and10 (10) → AND and210 (10) → XOR D3 (10) = **50 ns**

The last D input settles 50 ns after the clock edge. The measured settle times confirm it:

| Edge from count | Last D change | Note |
|---|---|---|
| 6 → 7 (also 14 → 15) | D3 at 50 ns | real change |
| 3 → 4 (also 11 → 12) | D3 at 40 and 50 ns | glitch: Q2 rises before and10 falls, so and210 pulses |
| 7 → 8 (also 15 → 0) | D2, D3 at 40 ns | |
| 2 → 3 | D2 at 40 ns | |
