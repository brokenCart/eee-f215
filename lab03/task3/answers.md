# Lab 3, Task 3: answers

## (a)

States record the longest suffix of the input that is a prefix of 0110. Edges are labelled x / y.

```
S0 "":    0/0 -> S1    1/0 -> S0
S1 "0":   0/0 -> S1    1/0 -> S2
S2 "01":  0/0 -> S1    1/0 -> S3
S3 "011": 0/1 -> S1    1/0 -> S0
```

After a detection the final 0 can start a new marker, so S3 goes to S1. That is what makes overlap work.

| State | Q1 Q0 | next (x=0) | y (x=0) | next (x=1) | y (x=1) |
|---|---|---|---|---|---|
| S0 | 00 | 01 | 0 | 00 | 0 |
| S1 | 01 | 01 | 0 | 10 | 0 |
| S2 | 10 | 01 | 0 | 11 | 0 |
| S3 | 11 | 01 | 1 | 00 | 0 |

K-maps (rows Q1Q0 in Gray order, columns x = 0, 1):

| Q1Q0 | D1: 0 | D1: 1 | D0: 0 | D0: 1 | y: 0 | y: 1 |
|---|---|---|---|---|---|---|
| 00 | 0 | 0 | 1 | 0 | 0 | 0 |
| 01 | 0 | 1 | 1 | 0 | 0 | 0 |
| 11 | 0 | 0 | 1 | 0 | 1 | 0 |
| 10 | 0 | 1 | 1 | 1 | 0 | 0 |

- D1 = x·(Q1 ⊕ Q0)
- D0 = x' + Q1·Q0'
- y = x'·Q1·Q0

## (b)

`det_beh.v` has a state register with asynchronous reset, a `case` block for the next state, and output logic `y = (state == S3) & ~x`.

## (c)

`tb.v` sends 60 bits, starting with a marker immediately after reset, followed by overlapping markers and the near misses. The stream contains 6 × 0110 and 5 × 0101. All five detectors show 0 mismatches: `ALL_DET_TESTS_PASSED`.

The history register should start at **1111**. The detector starts in S0, with no partial marker. All ones matches that, because 1111 ends in no prefix of the marker, so a real 0 must arrive first. With 0000, the testbench would report a false 0110 after the first bits 1, 1, 0 (history 0110), while the detector correctly stays silent.

## (d)

0101 state table (S3 now means "010"):

| State | Q1 Q0 | next (x=0) | y (x=0) | next (x=1) | y (x=1) |
|---|---|---|---|---|---|
| S0 | 00 | 01 | 0 | 00 | 0 |
| S1 | 01 | 01 | 0 | 10 | 0 |
| S2 | 10 | 11 | 0 | 00 | 0 |
| S3 | 11 | 01 | 0 | 10 | 1 |

| Q1Q0 | D1: 0 | D1: 1 | D0: 0 | D0: 1 |
|---|---|---|---|---|
| 00 | 0 | 0 | 1 | 0 |
| 01 | 0 | 1 | 1 | 0 |
| 11 | 0 | 1 | 1 | 0 |
| 10 | 1 | 0 | 1 | 0 |

- D1 = x·Q0 + x'·Q1·Q0'
- D0 = x'
- y = x·Q1·Q0

Behavioural version: 3 lines of logic changed (the S2 and S3 next-state lines and the output line), plus the module name and one comment.

Dataflow version: the state table, all three K-maps and all three equations had to be redone. Only the two `dff` instances stayed.

## (e)

The Moore machine needs **5 states**: the Mealy four plus S4 ("0110", y = 1). S4 goes to S1 on 0 and to S2 on 1, which keeps overlap working.

From the waveform for the first marker (in this testbench x changes on falling edges):

| Time (ns) | Event |
|---|---|
| 60 | last bit (x = 0) appears; Mealy `det_beh` y rises at once |
| 65 | rising edge: Moore y rises, Mealy y falls (state leaves S3) |
| 70 | x changes; Moore y does not react |
| 75 | rising edge: Moore y falls |

So Moore's output rises 5 ns (half a period) after Mealy's here, because x changes mid-cycle. In clock terms it appears in the next state cycle: the Mealy output is high in the cycle of the last bit, the Moore output in the cycle after it, for one full period.

Within a clock cycle only the **Mealy** output can change when x changes. The Moore output depends only on the state, so it changes only at clock edges.
