# Rounding bound for the anchor consistency check

- Author: Claude, 2026-12-13, at the maintainer's request ("okay start with
  the rounding proof"). Spike result for the WS17 cut; it binds nothing until
  the cut adopts it.
- Answers the cut-entry obligation of the
  [diagnostic-records synthesis](../../../../inst/design/rfc/rfc_diagnostic_records_v0_2_3_synthesis.md),
  Section 2.3. Code citations resolve at `be4eef8c` (`R/` as built in
  `2fc398a0`).
- Evidence: [`evidence/cases.csv`](evidence/cases.csv), written by
  [`run.R`](run.R) and reproduced by [`check.R`](check.R).

## Result

**The synthesis's candidate bound refuses valid runs.** Buy 1000, buy 0.1,
sell 1000, sell 0.1: the last anchor is 0, the previous anchor is
`0.10000000000002274`, the ledger's delta is `-0.1`. They differ by
`2.27e-14`; the candidate allows `8.9e-15`. The error was made two events
earlier, at scale 1000, and surfaces when the position goes flat at scale
0.1. A scale taken from the boundary itself cannot see it.

**A bound with the same count and a running scale holds.** For one
instrument, boundary `b`, anchor `A_b` (`A_0 = 0`), the boundary's ledger
deltas `delta_i`, `D_b = sum(delta_i)` and `T_b = sum(|delta_i|)`:

    |A_b - (A_{b-1} + D_b)| <= gamma(8 (h_b + 1)) * S_b
    gamma(k) = k eps / (1 - k eps),  eps = 2^-52
    h_b = the instrument's position-affecting ledger events through b
    S_b = max(1, max over b' <= b of |A_b'|, max over b' <= b of T_b')

The only change from the candidate is `S_b`: the largest anchor or boundary
turnover the instrument has had so far, not the current boundary's. It is
one more window maximum over the anchors and needs no lot replay.

## What ran

`run.R` plays each case through the product's lot kernel (debug on) for one
instrument and evaluates the check in DuckDB, grouped by boundary.

| Case | Why it is there | Candidate | Running scale |
| --- | --- | --- | --- |
| `plain4`, `big4` | error made at a large scale, shown at a small one | fails | holds |
| `drift200` | 200 buys that each round up, then closes; reaches 6% of the bound | fails | holds; fails without `h` |
| `deep1000` | one sell through 1,000 lots | holds | holds |
| `dust_snap`, `flip` | the dust snap; through zero | holds | holds |
| `carried_lots` | four opening lots at one boundary | holds | holds |
| `opposed_lots` | opening lots of both signs | fails | holds |
| `dispose_clean` | disposition | holds | holds |
| `random3000` | 3,000 sequences, 151,484 events, 107,010 boundaries | fails on 1,108 | holds on all; largest ratio 0.042 |

Adding 0.125 to any single anchor is refused on every one of the 108,242
boundaries. Gutting the running scale (the candidate) or the event count
(`gamma(8)`) each admits a valid run's refusal, as the table shows.

Not run: an integrated ledgr run, a stored trace, the prototype's fractional
store, or the validation's SQL as the cut will write it.

## Arithmetic the proof rests on

IEEE doubles, round to nearest. `u = 2^-53 = eps / 2`. For `+` and `-`,
`fl(a op b) = (a op b)(1 + t)` with `|t| <= u`. Exact: negation, `abs`,
`min`, `max`, a product with +1 or -1, `x - x`, `x + 0`. No overflow: the
kernel refuses a non-finite result (`R/lot-accounting.R:854-876,996-998`).

Position-affecting ledger events and their `position_delta`:

- opening, one per opening lot in lot order: the lot's signed quantity
  (`R/fold-event-buffer.R:88-141`, `R/accounting-replay.R:255-259`);
- fill: `side * qty` (`R/fold-carrier.R:364`);
- disposition: minus the book's net before it, `qty` its magnitude
  (`R/terminal-outcomes.R:170-197`).

No other event changes a lot (`R/accounting-replay.R:494-495`). One kernel
applies all three (`R/lot-accounting.R:719-1010`); the simple path is the
same operations (`:616-622`). Per event on one instrument, with cached net
`n`, side `s`, quantity `Q`:

- opening: `n <- fl(n + q)`, and the lot `q` is appended (`:812-822`);
- consuming (fill, disposition): for each opposing head lot `-s c`:
  `take = min(c, rem)`; `c' = fl(c - take)`; `rem = fl(rem - take)`; `rem`
  and `c'` are set to 0 when at most `eps * max(1, Q, c')` (`:767-784`);
  `n <- fl(fl(n + s c) - s c')` (`:789`). A remainder `rem > 0` is appended
  as the lot `s rem` with `n <- fl(n + s rem)` (`:812-822`). If no lot is
  left and none is appended, `n <- 0` (`:827`).

## Proof

Fix an instrument. Its events are `1..n` in ledger order; `N_i` is the cached
net after event `i`, `L_i` the exact sum of its live lots, `d_i = N_i - L_i`
the drift, `N_0 = L_0 = d_0 = 0`. Event `i` lies in boundary `b(i)` and
`S_i` means `S_b(i)`, which never decreases. `k_i` is the number of lots
event `i` consumes from, `a_i` is 1 if it appends a lot.

Standing assumption: `8 (h + 1) eps <= 2^-9`. `event_seq` is a 32-bit
integer, so `h < 2^31` and the left side is below `2^-18`. Under it every
second-order term below is at most a factor `1 + x`, `x = 2^-8`.

**1. Lots are no larger than the scale.** An appended lot is an opening's
`q` or a remainder; `fl(rem - take) <= rem` because rounding is monotone, so
the remainder is at most `Q`. A lot only shrinks (`fl(c - take) <= c`). So
every live lot is at most the largest `|delta|` so far, hence at most `S_i`.

**2. The lots follow the delta.** `l_i = L_i - L_{i-1} - delta_i`. An
opening has `l_i = 0`. In a consuming event, a step that takes a whole lot
changes the lots by exactly `take` and rounds `rem` by at most `u Q`. The
last step adds one of: a remainder snapped to 0 (at most `2u max(1, Q)`); a
partly taken lot rounded (at most `u c'`); a partly taken lot snapped (at
most `2u max(1, Q)`). So `|l_i| <= (k_i + 2) u S_i (1 + x)`.

**3. Drift is rounding of the net, or zero.** Each net update adds or
subtracts exactly the lot values written, so `d` changes only by the
rounding of those updates: at most `u (|x_j| + |n_j|)` per step, for the
intermediate `x_j = fl(n + s c)` and the result `n_j`, and `u |N_i|` for an
append. When the event leaves no lot, `N_i = L_i = 0` and `d_i = 0`.

**4. Sizes.** Within an event the net moves by the takes, which sum to at
most `Q (1 + x)`, so up to that factor `|n_j| <= |N_{i-1}| + |delta_i|`, and with
step 1 `|x_j| <= |N_{i-1}| + |delta_i| + S_i`. Before event `i` the net is the last
anchor plus the boundary's earlier deltas, up to the errors bounded here, so
`|N_{i-1}| + |delta_i| <= (|A_{b-1}| + T_b)(1 + x) <= 2 S_i (1 + x)`. A step
therefore drifts by at most `5 u S_i (1 + x)` and an append by
`2 u S_i (1 + x)`.

**5. Counts.** Each event appends at most one lot. A consuming event that
appends took only whole lots, and one that does not append has at most one
partial step. Whole lots taken never exceed lots appended. So through event
`h` there are at most `h` steps and at most `h` appends.

**6. Drift bound.** By induction over events with steps 3 to 5,
`|d_h| <= (5 h + 2 h) u S_h (1 + x) = 7 h u S_h (1 + x)`: either the event
left no lot and `d_h = 0`, or `d` grew by that event's rounding.

**7. One boundary.** Summing over the events of `b`,
`A_b - A_{b-1} - D_b = (d_end - d_start) + sum(l_i)`. If `b` contains an
event that leaves no lot, the drift after the last such event is bounded by
the later rounding alone; either way `|d_end - d_start| <= 7 h_b u S_b (1 + x)`.
By steps 2 and 5, `sum |l_i| <= 3 h_b u S_b (1 + x)`. So

    |A_b - A_{b-1} - D_b| <= 10 h_b u S_b (1 + x).

**8. The check's own arithmetic.** A sum of `m` doubles in any order errs
by at most `(m - 1) u T_b (1 + x)`; adding the previous anchor and taking
the difference add at most `u S_b (1 + x)` and a factor `1 + u`. The
computed scale is at least `S_b (1 - x)`, because `T_b` is itself a rounded
sum. With `m <= h_b` the computed discrepancy is at most
`11 h_b u S_b (1 + x)(1 + u)`, and the computed bound is at least
`16 (h_b + 1) u S_b (1 - x)(1 - 4u)`. `11 (1 + x)(1 + u) < 16 (1 - x)(1 - 4u)`,
with a factor of about 1.4 to spare.

So no run the kernel accepts is refused by the check, for openings, fills
through any number of lots, the dust snap, cancellation, and dispositions.

## How sharp it is

`drift200` reaches `2.3e-8` against a bound of `3.8e-7` at a boundary whose
own quantities are below `1e-7`. An error of order `h u S` at a boundary of
arbitrarily small local scale is real, so neither the running scale nor the
event count can be dropped.

What the bound cannot see: damage to an anchor smaller than the bound.
At 10,000 events and a largest position of 1e6 shares that is about `2e-5`
of a share. The synthesis accepts this (M3: anchors are trusted).

## For the cut

- The check: one window maximum for `S_b`, the cumulative count `h_b`, the
  formula above, and a refusal when `8 (h_b + 1) eps > 2^-9`, when any input
  is not finite, or when the bound is not finite.
- Premises the cut must keep true and witness on a stored run: anchors are
  the kernel's cached net after the boundary's last event; the first
  previous anchor is 0; `h_b` counts exactly the lot rows (fills,
  dispositions, openings with a nonzero quantity).
- A compiled kernel must stay bit-identical to this one, as the contract
  already requires, or the proof does not carry.

## Found on the way: a disposition can refuse after rounding drift

Not part of the bound, and older than this workstream. After buy 1000, buy
0.1, sell 1000, the cached net is `0.10000000000002274` and the lot is `0.1`.
A disposition takes the cached net as its quantity
(`R/terminal-outcomes.R:170-174`), consumes the lot, is left with `2.27e-14`,
which is above the dust tolerance, and the kernel refuses:
`ledgr_lot_state_invariant`, "Disposition left live lots after reaching zero
position." (`R/lot-accounting.R:904`). Shown at the kernel with debug on and
off (`dispose_after_drift`); not run through `ledgr_run()`. It needs
fractional quantities of mixed size followed by a terminal disposition.
Reported to the maintainer; not fixed here.
