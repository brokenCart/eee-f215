# Lab 3, Task 2: answers

Cell counts and connections are from Yosys. Sketches are drawn as text, with gates and flip-flops only.

## (a)

| Module | Flip-flops | q2 driven by | q3 driven by |
|---|---|---|---|
| `sh_nb` (A) | 3 | FF with D = q1 | FF with D = q2 |
| `sh_b` (B) | 1 | wire from q1 | wire from q1 |
| `sh_b_rev` (C) | 3 | FF with D = q1 | FF with D = q2 |

```
A, C:  d --[D Q]-- q1 --[D Q]-- q2 --[D Q]-- q3      (all clocked by clk)

B:     d --[D Q]--+-- q1
                  +-- q2
                  +-- q3
```

This matches Task 1(b): A and C are shift registers, and B is one flip-flop with three names.

## (b)

`tmp_first`: 1 flip-flop (y), plus an AND and an OR. `t` is only a wire.

```
a,b --[AND]-- t --[OR]-- [D Q] -- y
                c --^
```

`tmp_last`: 2 flip-flops. `t` became the extra one.

```
a,b --[AND]-- [D Q] -- t --[OR]-- [D Q] -- y
                            c --^
```

**Rule:** a variable assigned with `=` in a clocked block becomes a flip-flop when its value is read before it is assigned in that block, because the read needs the value left over from the previous clock edge. If it is always assigned before it is read, it is just a name for combinational logic.

## (c)

| Module | `$dlatch`? | Holds its old value when |
|---|---|---|
| `comb_if` | yes | en = 0 |
| `comb_case` | yes | sel = 2'b11 (no branch assigns y) |
| `comb_case_default` | no (only a `$pmux`) | never: sel = 11 gives y = 0 |

```
comb_if:            d --[D  Q]-- q       en --> latch enable
comb_case:          a,b,c,sel --[MUX]-- [D  Q]-- y     (sel != 11) --> latch enable
comb_case_default:  a,b,c,0,sel --[MUX]-- y
```

## (d)

```
cnt_async:   q --[+1]-- [D  Q] -- q          ($add, $adff)
                         ARST = rst_n  (separate pin on the flip-flop)

cnt_sync:    q --[+1]-- [MUX]-- [D  Q] -- q  ($add, $mux, $dff)
                    0 ---^  ^-- select = rst_n
```

- In `cnt_async`, `rst_n` goes to the flip-flop's asynchronous reset pin, so it takes effect immediately, with no clock edge needed.
- In `cnt_sync`, `rst_n` is the select of a mux in front of D. The 0 is only loaded at the next rising clock edge.
- You can tell from the drawing: the async version's reset goes straight to a reset pin on the flip-flop (`$adff`), while the sync version's reset only reaches the D input (`$dff` has no reset pin).

## (e)

The given module fails: 3 wrong cycles (`pulse` is never 1). It synthesizes to **0 cells**, with `pulse` tied to constant 0.

`prev = btn` updates immediately, so the next line computes `btn & ~btn`, which is always 0. The tool saw that `pulse` is constant, removed its flip-flop, and then removed `prev` because nothing uses it any more.

The fix uses `<=` for both assignments, so `pulse` uses the `prev` from the previous edge. The testbench prints `EDGE_DETECT_PASSED`. Fixed circuit: 4 cells (2 `$dff`, 1 `$and`, 1 `$not`):

```
btn --+-----------[AND]-- [D Q] -- pulse
      |      +-[NOT]-^
      |      |
      +-[D Q]+ prev
```

## (f)

The given module has 11 cells, including a 2-bit `$dlatch` on `y`. No branch assigns `y` or `valid` when r = 0000, so both must hold their old value, which requires a latch. The latch on `y` is transparent except when r = 0000.

Yosys also infers a latch for `valid`. Its only assigned value is 1, so optimization reduces it to constant `valid = 1`, which is also wrong.

The fix adds a final `else begin y = 2'd0; valid = 1'b0; end`, so every path assigns both outputs. The testbench prints `PRIO_ENC_PASSED`, and synthesis gives 7 `$mux` cells with no `$dlatch`.
