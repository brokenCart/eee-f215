# Lab 3, Task 8: answers

## (a)

T_min = t_pcq + 2 t_AND + t_XOR + t_su = 50 + 15 = **65 ns**, using the 50 ns path from Task 5(c).

f_max = 1 / 65 ns ≈ **15.4 MHz**.

## (b)

`tb.v` clears the counter and applies 20 edges for each T from 100 to 40 ns, checks the count before each next edge with `!==` (so `x` counts as wrong), and prints PASS or FAIL for each T. It prints:

```
RESULT: Tmin = 65 ns
```

## (c)

The measurement matches the prediction: T = 100–65 all PASS, and T = 64–40 all FAIL.

The first failure, at T = 64, prints one message:

```
64096 ns: tb.DUT.UFF1.ff2 SETUP violation: input changed 14 ns before the clock edge (tsu = 15 ns)
```

`UFF1.ff2` is the flip-flop for **q[3]**. Its D3 last changed 50 ns after the previous edge, leaving 64 − 50 = 14 ns, which is less than t_su = 15 ns. So q[3] becomes `x`.

This happens at edge 5, earlier than the first real change of D3 (the edge after 6 → 7). The cause is the **glitch** at the 3 → 4 edge: Q2 rises at 20 ns while and10 is still 1, so and210 pulses, and D3 goes high at 40 ns and back low at 50 ns. D3 has the same value before and after, but the input is not stable within the setup window, so the check still fails.

## (d)

| Design | 4-bit T_min | Slope | 16-bit estimate |
|---|---|---|---|
| Ripple | 62 ns measured (60 ns settle) | 15 ns per bit | 16 × 15 = 240 ns settle, so about 241 ns (242 with this testbench's read rule) |
| Synchronous, AND chain | 65 ns measured | 10 ns per bit | 20 + 14 × 10 + 10 + 15 = **185 ns** |

At 4 bits the ripple counter is actually slightly faster. Past that, the synchronous counter wins because its slope is smaller.

Both get slower with this design, but for different reasons:

- The **ripple** counter gets slower inherently: each new flip-flop is clocked by the previous one, so every bit adds 15 ns, and the count passes through wrong values while it settles.
- The **synchronous** counter gets slower only because of the serial AND chain. All flip-flops still switch together 20 ns after the edge. Replacing the chain with wider or parallel carry logic makes the growth much smaller, which is not possible for the ripple counter without making it no longer a ripple counter.
