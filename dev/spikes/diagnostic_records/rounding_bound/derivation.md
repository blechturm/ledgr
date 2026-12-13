# Rounding bound for the anchor consistency check

- Author: Claude, 2026-12-13, at the maintainer's request ("okay start with
  the rounding proof"). Spike result for the WS17 cut; it binds nothing until
  the cut adopts it.
- Answers the cut-entry obligation of the
  [diagnostic-records synthesis](../../../../inst/design/rfc/rfc_diagnostic_records_v0_2_3_synthesis.md),
  Section 2.3. Code citations resolve at `be4eef8c` (`R/` as built in
  `2fc398a0`).
- Evidence: [`evidence/cases.csv`](evidence/cases.csv) from [`run.R`](run.R),
  [`evidence/carried_run.csv`](evidence/carried_run.csv) from
  [`carried_run.R`](carried_run.R); both reproduced by [`check.R`](check.R).

## State: revision 2, reviewed twice

[Codex's review of revision 1](review_round1.md) returned **unsound as
written**. This revision answers it. [Codex's second review](review_round2.md)
returned **sound with corrections, no remaining numerical blocker**: one
wording correction, applied under "For the cut". The numerical bound is
ready for the WS17 cut to adopt. The witnesses on a stored run listed under
"For the cut" are still owed by the cut.

| Finding | State |
| --- | --- |
| 1. The candidate's failure is real. | Confirmed. |
| 2. Step 4 claimed the net moves by at most the quantity; a dust-sized lot is snapped whole. | Corrected in `263dbeb2`: step 4 carries the snap as an additive term and closes the induction with step 6. The bound is unchanged. |
| 3. The check's turnover sum can overflow where the kernel accepts (buy and sell `1e308` in one boundary). | Decided by the maintainer: the check refuses such a run. Step 8 states the limit; case `overflow`. |
| 4. A run opened with carried lots shows the position it was handed, not the book's net, until the instrument's first later event. | Decided by the maintainer: the opening anchor is compared with the stored configuration, and the chain starts from the lots. Step 0; cases `carried_imported`, `carried_dispose`, 749 random carried windows and one real run. |
| 5. The disposition refusal is reachable through `ledgr_run()`. | A product defect. The maintainer gave it its own fix ticket (macro plan, WS17, LDG-3339); not fixed here. |

The maintainer's decisions, 2026-12-13. Asked: "Do you agree with all three
recommendations: refuse the overflow case, check the opening position against
the configuration, and open a separate fix ticket for the delisting bug?"
Answer: "yes".

## Result

**The synthesis's candidate bound refuses valid runs.** Buy 1000, buy 0.1,
sell 1000, sell 0.1: the last anchor is 0, the previous anchor is
`0.10000000000002274`, the ledger's delta is `-0.1`. They differ by
`2.27e-14`; the candidate allows `8.9e-15`. The error was made two events
earlier, at scale 1000, and surfaces when the position goes flat at scale
0.1. A scale taken from the boundary itself cannot see it.

**This rule holds.** For one instrument:

1. *Opening.* Its opening anchor equals the opening position in the run's
   stored configuration, bit for bit. The opening anchor takes no part in
   rule 2.
2. *Chain.* The compared boundaries are its boundaries after the opening.
   The opening postings count with the first of them. With `A_0 = 0`, anchor
   `A_b`, the boundary's ledger deltas `delta_i`, `D_b = sum(delta_i)` and
   `T_b = sum(|delta_i|)`:

        |A_b - (A_{b-1} + D_b)| <= gamma(8 (h_b + 1)) * S_b
        gamma(k) = k eps / (1 - k eps),  eps = 2^-52
        h_b = the instrument's position-affecting ledger events through b
        S_b = max(1, max over b' <= b of |A_b'|, max over b' <= b of T_b')

3. *Guard.* If the computed difference or the computed bound is not finite,
   or `8 (h_b + 1) eps > 2^-9`, the run is refused.

Against the candidate, rule 2 changes the scale: `S_b` is the largest anchor
or boundary turnover so far, not the current boundary's. It is one more
window maximum and needs no lot replay. Rule 1 replaces the candidate's
comparison of the opening anchor with the opening postings. For a run
without carried lots the two say the same thing: its one opening posting per
instrument is the opening position itself.

No run the kernel accepts is refused by rules 1 and 2. Rule 3 refuses a
valid run only when one instrument's anchor or one boundary's turnover
exceeds `2^1022` (about `4.5e307` shares). Rule 2 and 3 are proved below.
Rule 1 rests on the stored configuration returning every double unchanged,
which is tested here, not proved.

## What ran

`run.R` plays each case through the product's lot kernel (debug on) for one
instrument and evaluates rule 2 and 3 in DuckDB over the ledger deltas and
the anchors. Each gutted column removes one part of the rule.

| Case | Why it is there | Rule | Gutted |
| --- | --- | --- | --- |
| `plain4` | error made at a large scale, shown at a small one | holds | boundary-only scale fails |
| `drift200` | 200 buys that each round up, then closes; reaches 6% of the bound | holds | boundary-only scale fails; so does dropping `h` |
| `deep1000` | one sell through 1,000 lots | holds | |
| `dust_snap` | the dust snap | holds | |
| `opposed_lots` | opening lots of both signs | holds | |
| `dispose_clean` | disposition after trades | holds | |
| `carried_imported` | lot 0.1, handed-over position `0.10000000000002274` | holds | chaining through the opening anchor fails twice |
| `carried_dispose` | disposed before its first trade; the quantity is the handed-over position, one ulp above the lot | holds | |
| `overflow` | buy and sell `1e308` in one boundary: the turnover sum is infinite | refused by the guard | without the guard a 0.125 change is admitted |
| random, 3,000 sequences | 153,368 events, 107,548 compared boundaries, 749 carried windows opening with an earlier sequence's lots and cached net | holds on all; largest ratio 0.040 | boundary-only scale fails 1,072; through the opening anchor fails 63 |

Adding 0.125 to any single compared anchor is refused on every one of the
108,768 compared boundaries.

`carried_run.R` runs the carried shape through `ledgr_run()`: lot 0.1,
handed-over position `0.10000000000002274`, two days held, then a trade to
0.3. The run completes. The stored configuration returns the handed-over
position bit for bit. The run shows that position until the trade and the
book's net `0.29999999999997728` after it. Chained through the opening
anchor the valid run is refused (`2.27e-14` against `3.55e-15`); under the
rule the error is 0. 99,959 doubles, random bit patterns and both zeros
included, pass through the configuration's JSON writer and reader unchanged.

Not run: a stored trace, the validation's SQL as the cut will write it, a
walk-forward run producing the carried opening itself (it is built by hand
here), a boundary that coalesces corporate-action changes, a continued
window's final fills, and recovery.

## Arithmetic the proof rests on

IEEE doubles, round to nearest. `u = 2^-53 = eps / 2`. For `+` and `-`,
`fl(a op b) = (a op b)(1 + t)` with `|t| <= u`. Exact: negation, `abs`,
`min`, `max`, a product with +1 or -1, `x - x`, `x + 0`. No overflow in the
kernel: it refuses a non-finite result (`R/lot-accounting.R:854-876,996-998`).

Position-affecting ledger events and their `position_delta`:

- opening, one per opening lot in lot order: the lot's signed quantity
  (`R/fold-event-buffer.R:88-143`, `R/accounting-replay.R:255-259`);
- fill: `side * qty` (`R/fold-carrier.R:364`);
- disposition: minus the position the run shows before it, `qty` its
  magnitude (`R/terminal-outcomes.R:151,170-197`).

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
  left and none is appended, `n <- 0` (`:827`). A disposition that leaves a
  lot or a remainder is refused (`:904,920`).

`Q` is whatever the caller passes. Nothing below assumes it equals the
book's net.

## Proof

Fix an instrument. Its events are `1..n` in ledger order; `N_i` is the cached
net after event `i`, `L_i` the exact sum of its live lots, `d_i = N_i - L_i`
the drift, `N_0 = L_0 = d_0 = 0`. Event `i` lies in boundary `b(i)` and
`S_i` means `S_b(i)`, which never decreases. `k_i` is the number of lots
event `i` consumes from, `a_i` is 1 if it appends a lot.

Standing assumption: `8 (h + 1) eps <= 2^-9` (rule 3 refuses otherwise).
`event_seq` is a 32-bit integer, so `h < 2^31` and the left side is below
`2^-18`. Under it every second-order term below is at most a factor `1 + z`,
`z = 2^-8`.

**0. The opening, and what an anchor is.** The run's book starts empty and
the opening lots are applied to it in posting order
(`R/lot-accounting.R:334-364`); the opening postings are those lots
(`R/fold-event-buffer.R:96-143`). So `N_0 = 0` before the first posting. The
position the run shows is separate from the book: it starts as the
configured opening position (`R/backtest-runner.R:533-538`) and is set to
the book's net by every fill (`R/fold-loop.R:664`) and disposition
(`R/terminal-outcomes.R:180`). The two can differ at the opening: the
configuration accepts lots that sum to the position within a tolerance
(`R/config-validate.R:228-242`), and a carried window is handed its
predecessor's drifted net.

Therefore the opening anchor is the configured position and is not a kernel
net, and every later anchor is the kernel's net after its boundary's last
event. Rule 1 checks the first against the stored configuration, which is
written from the same configuration object the run starts from
(`R/run-registration.R:9-11`) and returns its doubles unchanged
(`carried_run.csv`). Rule 2 never reads it. In steps 1 to 8 "boundary" means
a compared boundary, the first of which includes the opening postings; with
that reading `A_0 = N_0 = 0` and every `A_b` is a kernel net. An instrument
with an opening and no later event has no compared boundary.

The configured position still reaches the kernel in one way: a fill or a
disposition of an instrument that has not traded takes its quantity from
the shown position. The steps hold for any `Q`.

**1. Lots are no larger than the scale.** An appended lot is an opening's
`q` or a remainder; `fl(rem - take) <= rem` because rounding is monotone, so
the remainder is at most `Q`. A lot only shrinks (`fl(c - take) <= c`). So
every live lot is at most the largest `|delta|` so far, hence at most `S_i`.

**2. The lots follow the delta.** `l_i = L_i - L_{i-1} - delta_i`. An
opening has `l_i = 0`. In a consuming event, a step that takes a whole lot
changes the lots by exactly `take` and rounds `rem` by at most `u Q`. The
last step adds one of: a remainder snapped to 0 (at most `2u max(1, Q)`); a
partly taken lot rounded (at most `u c'`); a partly taken lot snapped (at
most `2u max(1, Q)`). So `|l_i| <= (k_i + 2) u S_i (1 + z)`.

**3. Drift is rounding of the net, or zero.** Each net update adds or
subtracts exactly the lot values written, so `d` changes only by the
rounding of those updates: at most `u (|x_j| + |n_j|)` per step, for the
intermediate `x_j = fl(n + s c)` and the result `n_j`, and `u |N_i|` for an
append. When the event leaves no lot, `N_i = L_i = 0` and `d_i = 0`.

**4. Sizes, jointly with step 6.** Assume step 6 for the events before `i`
and, within event `i`, this step for its earlier steps. A step changes the
net by the lot's change `c - c'` and two roundings. The lot's change is the
take, plus on the last step at most `2u S_i (1 + z)` (step 2). That term is
additive, not relative to `Q`: a lot below the dust tolerance is snapped
whole even when the quantity covers a fraction of it (buy `1e-16`, sell
`1e-300` moves the net by `1e-16`). The takes sum to at most `Q (1 + z)`.
Before the event the net is the last anchor plus the boundary's earlier
deltas, their lot errors and the drift's change. In units of
`u S_i (1 + z)` those additive errors are at most `3h` (lot errors), `14h`
(drift at both ends) and `5h` (this event's roundings so far): at most
`22 h u S_i (1 + z) < z S_i` under the standing assumption. So every
intermediate net is at most `|A_{b-1}| + T_b + z S_i <= 2 S_i (1 + z)`, and
with step 1 every `x_j` is at most `3 S_i (1 + z)`. A step therefore drifts
by at most `5 u S_i (1 + z)` and an append by `2 u S_i (1 + z)`.

**5. Counts.** Each event appends at most one lot. A consuming event that
appends took only whole lots, and one that does not append has at most one
partial step. Whole lots taken never exceed lots appended. So through event
`h` there are at most `h` steps and at most `h` appends.

**6. Drift bound.** By induction over events, jointly with step 4 and with
steps 3 and 5,
`|d_h| <= (5 h + 2 h) u S_h (1 + z) = 7 h u S_h (1 + z)`: either the event
left no lot and `d_h = 0`, or `d` grew by that event's rounding.

**7. One boundary.** Summing over the events of `b`,
`A_b - A_{b-1} - D_b = (d_end - d_start) + sum(l_i)`. If `b` contains an
event that leaves no lot, the drift after the last such event is bounded by
the later rounding alone; either way `|d_end - d_start| <= 7 h_b u S_b (1 + z)`.
By steps 2 and 5, `sum |l_i| <= 3 h_b u S_b (1 + z)`. So

    |A_b - A_{b-1} - D_b| <= 10 h_b u S_b (1 + z).

**8. The check's own arithmetic.** First where it is finite. Let every
anchor and every exact boundary turnover of the instrument be at most
`2^1022`. A partial sum of the deltas in any order is at most the same
partial sum of their magnitudes, at most `2^1022 (1 + z)`; the previous
anchor plus that, and the anchor minus the result, stay below `2^1024`; the
bound is at most `2^-9 S_b`. So every value the check computes is finite and
rule 3 does not fire. Above `2^1022` a sum may overflow where the kernel
accepts (`overflow`: the deltas sum to 0 and their magnitudes to infinity),
and the check refuses. Without rule 3 an infinite bound would admit any
anchor.

Inside that limit: a sum of `m` doubles in any order errs by at most
`(m - 1) u T_b (1 + z)`; adding the previous anchor and taking the
difference add at most `u S_b (1 + z)` and a factor `1 + u`. The computed
scale is at least `S_b (1 - z)`, because `T_b` is itself a rounded sum. With
`m <= h_b` the computed discrepancy is at most
`11 h_b u S_b (1 + z)(1 + u)`, and the computed bound is at least
`16 (h_b + 1) u S_b (1 - z)(1 - 4u)`. `11 (1 + z)(1 + u) < 16 (1 - z)(1 - 4u)`,
with a factor of about 1.4 to spare.

So no run the kernel accepts is refused by rules 1 and 2, for openings with
or without carried lots, fills through any number of lots, the dust snap,
cancellation and dispositions; and rule 3 refuses one only above `2^1022`.

## How sharp it is

`drift200` reaches `2.3e-8` against a bound of `3.8e-7` at a boundary whose
own quantities are below `1e-7`. An error of order `h u S` at a boundary of
arbitrarily small local scale is real, so neither the running scale nor the
event count can be dropped.

What the rule cannot see:

- Damage to a compared anchor smaller than the bound. At 10,000 events and a
  largest position of 1e6 shares that is about `2e-5` of a share. The
  synthesis accepts this (M3: anchors are trusted).
- The opening postings of an instrument that never has a later event. Its
  opening anchor is still held to the configuration exactly.
- A changed configuration. Rule 1 takes the stored configuration as given.

## For the cut

- The check: rule 1 as an exact comparison of each opening anchor with the
  stored configuration's opening position; rule 2 with one window maximum
  for `S_b` and the cumulative count `h_b`; rule 3.
- These differ from the text of synthesis Section 2.3 in three ways, which
  the cut records when it adopts them: the running scale in place of the
  boundary's (this derivation); the opening anchor compared with the
  configuration and the chain started at the lots (maintainer, 2026-12-13);
  the refusal of a difference or bound that is not finite (maintainer,
  2026-12-13). `2^1022` is not a ceiling the check enforces: up to it no
  such refusal can happen, and above it one may. Buy and sell `2^1022` in
  one boundary has a turnover of `2^1023` and passes (review round 2).
- Premises the cut must keep true and witness on a stored run: the opening
  anchor is the configured opening position; every later anchor is the
  kernel's cached net after its boundary's last event, on every path that
  writes one (corporate-action boundaries, a continued window's final fills,
  recovery); `h_b` counts exactly the lot rows (fills, dispositions,
  opening postings).
- A compiled kernel must stay bit-identical to this one, as the contract
  already requires, or the proof does not carry.
- Observed, not needed by the rule: the configuration's lots-against-position
  test is `all.equal` over all instruments together
  (`R/config-validate.R:232-236`), so its tolerance is relative to the whole
  book, not to each instrument. Only walk-forward builds carried openings
  (`R/walk-forward.R:1313,1337`).

## Found on the way: a disposition can refuse after rounding drift

Not part of the bound, and older than this workstream. After buy 1000, buy
0.1, sell 1000, the cached net is `0.10000000000002274` and the lot is `0.1`.
A disposition takes the shown position as its quantity
(`R/terminal-outcomes.R:151,170-174`), consumes the lot, is left with
`2.27e-14`, which is above the dust tolerance, and the kernel refuses:
`ledgr_lot_state_invariant`, "Disposition left live lots after reaching zero
position." (`R/lot-accounting.R:904,920`). Shown at the kernel with debug on and
off (`dispose_after_drift`). Codex's review reproduced it through
`ledgr_run()` with debug on and off: targets
`c(.1, 1000.1, .1, .3, 10.1, 1000.1, .3)` on ten daily sessions at a price
of 10, then a terminal fact on day 9. Without the terminal fact the run
completes.

The tolerance is `eps * max(1, quantity)`. In this revision's first run a
lot of 100.5 disposed at a shown position two ulps away was refused the same
way, and one ulp away was accepted (`carried_dispose`). So a carried
instrument disposed before its first trade is exposed too.

The maintainer gave the defect its own fix ticket on 2026-12-13 (macro plan,
WS17, reserved LDG-3339). Not fixed here.
