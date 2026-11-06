# Lab 3, Task 6: answers

## (a)

JK excitation (Q → next): 0→0 J=0 K=X, 0→1 J=1 K=X, 1→0 J=X K=1, 1→1 J=X K=0.

| Q2 Q1 Q0 | Next | J2 K2 | J1 K1 | J0 K0 |
|---|---|---|---|---|
| 001 | 010 | 0 X | 1 X | X 1 |
| 010 | 101 | 1 X | X 1 | 1 X |
| 101 | 111 | X 0 | 1 X | X 0 |
| 111 | 001 | X 1 | X 1 | X 0 |
| 000, 011, 100, 110 | don't care | X X | X X | X X |

Simplified with the don't cares:

- J2 = K2 = Q1
- J1 = K1 = 1
- J0 = 1
- K0 = Q2'

No gate chips are needed: Q2' is the Q_n pin of the Q2 flip-flop. The design uses two 74112s, with the fourth flip-flop's inputs tied off.

## (b)

Printout from `tb.v`:

```
Starting state 000: 000 -> 011 -> 100 -> 111 -> 001 -> 010
Starting state 001: 001 -> 010 -> 101 -> 111 -> 001 -> 010
Starting state 010: 010 -> 101 -> 111 -> 001 -> 010 -> 101
Starting state 011: 011 -> 100 -> 111 -> 001 -> 010 -> 101
Starting state 100: 100 -> 111 -> 001 -> 010 -> 101 -> 111
Starting state 101: 101 -> 111 -> 001 -> 010 -> 101 -> 111
Starting state 110: 110 -> 001 -> 010 -> 101 -> 111 -> 001
Starting state 111: 111 -> 001 -> 010 -> 101 -> 111 -> 001
```

The sequence from 001 is correct.

## (c)

Complete state diagram:

```
main loop:  001 -> 010 -> 101 -> 111 -> (back to 001)

unused:     000 -> 011 -> 100 -> 111 (joins the loop)
            110 -> 001 (joins the loop)
```

The counter **is self-correcting**, so the don't-care choices did not need changing. Pulses to reach the main sequence:

| Unused state | Pulses |
|---|---|
| 000 | 3 (slowest) |
| 011 | 2 |
| 100 | 1 |
| 110 | 1 |
