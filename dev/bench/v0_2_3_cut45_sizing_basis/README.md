# Cut 45: the optional sizing basis, evidence record

Role: evidence for Cut 45 (macro WS10, U2: the optional sizing basis for
selective adjustment). The cut, its decisions and its tickets are in
[tickets.yml](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml);
this folder holds the tools and the records they produced. Nothing here is
a speed claim.

## State

Cut 45 was accepted on 2026-12-19 at 8d95b2f1. LDG-3354 to LDG-3358 are
complete and recorded below. Workstream 75's close review passed in round
2; the timing record was taken after it. The maintainer accepted the
contract bullet, workstream 75 and the close of Cut 45 on 2026-12-19.

## Tools

- `bare_verbs.R <library> <out rds>` and `bare_compare.R <a rds> <b rds>`:
  the two bare verbs on a fixed grid of hand-built contexts, recorded in
  full (target values, names, class, every attribute and the notes
  environment, or the condition's class vector and message), and a
  case-by-case `identical()` comparison of two builds (LDG-3355).
- `run_probes.R <library> <checkout root>`: runs the RFC's two probes,
  `dev/spikes/portfolio-sizing-basis/probe.R` and
  `response_review_probe.R`, unchanged, against an installed build. When
  NMOF is not installed, case 1's `NMOF::minvar` is replaced by the same
  long-only minimum-variance problem solved with quadprog, and the runner
  prints the substitution (decision (11)).

## LDG-3354: the RFC probes on the base build

The synthesis's figures were taken on the installed Cut 30 library, before
Cut 44 made prices exact and added quantity steps. Both probes ran again
on 2026-12-19 on an installed build of 8f6b2a4e (package files identical to
release/v0.2.3 on origin), R 4.6.1, Windows:

```
Rscript dev/bench/v0_2_3_cut45_sizing_basis/run_probes.R <base library> <checkout>
```

Both ended with their success markers, `WS10_EXERCISES_OK` and
`WS10_RESPONSE_PROBE_OK`; every `stopifnot()` in them held. NMOF is not
installed here, so case 1 ran with the quadprog substitution.

| Synthesis figure | On 8f6b2a4e |
| --- | --- |
| 1 Plain minimum variance: budget 90,000, about 450 shares each | 90,000; targets 450 and 449, filled (quadprog substitution; the probe's tolerance is one share) |
| 2 Turnover-aware, CORE kept: budget 72,000, admitted AAA, BBB | 72,000; AAA, BBB; targets 537, 182, CORE 200 |
| 2a DROP has history: budget 72,000, admitted AAA, BBB, DROP | 72,000; AAA, BBB, DROP; targets 494, 138, 200, 86 |
| 2b DROP fails history admission: budget 67,500, DROP's 50 shares kept | 67,500; AAA, BBB; targets 515, 159, 200, 50 |
| 3 Capped rotation, EEE exits: budget 7,020, DDD 20 shares | 7,020; targets 22, 23, 23, 20, 0, filled |
| 3 Exit set changed after the quote: DDD 17 shares, no error | 22, 20, 20, 17, 10 on the 7,020 quote |
| 3a EEE kept: budget 6,120 | 6,120; targets 22, 20, 20, 20, 10 |
| 3b EEE's next-open bar missing: exit fails `execution_bar_missing` | EEE `execution_bar_missing`; EEE stays 10 |
| 3c Uncapped DDD 23 shares fails `insufficient_cash` | DDD target 23, `insufficient_cash`; EEE `execution_bar_missing` |
| 4 Band on whole equity; renormalizing turns a BBB trim into an increase | targets 22, 27, 15, 0, 10; renormalized 22, 39, 21, 0, 10 |
| 5 Partial move, alpha 0, 0.5, 1 | 22, 30, 12, 0, 10; 23, 21, 12, 12, 5; 25, 12, 12, 25, 0 |
| Bare verb, zero remaining base with an addition: equity 10,000, preserved 4,400, addition 5,600, BBB 0, DDD 56 | equal; BBB sold 30, DDD bought 56 |
| Two inspection contexts at one timestamp have distinct lookup environments | equal |
| A relabeled history matrix keeps its class and is refused | class kept; `ledgr_invalid_history_result` |

Every figure the synthesis cites is reproduced; none needed attribution.
The probe's bound and read-only paths are prototypes (a trial target and a
value-equality check), not the production basis; they are the reference
behaviour, not evidence for the implementation.

### Inventory before product edits

`ledgr_target_size()` has two callers, `ledgr_target_rebalance()` and
`ledgr_target_adjust()` (R/strategy-helpers.R:351, :393); nothing else
calls it. Files the cut will touch, by owning ticket:

| File | Ticket |
| --- | --- |
| R/strategy-helpers.R (resolver and sizer split) | LDG-3355 |
| R/strategy-helpers.R (`ledgr_adjust_basis()`, print method), NAMESPACE, man/ledgr_adjust_basis.Rd, R/condition-reference.R and man/ledgr_condition_classes.Rd (the new class), _pkgdown.yml (the new topic) | LDG-3356 |
| R/strategy-helpers.R (`basis =`), man/ledgr_target_adjust.Rd, inst/design/contracts.md (contract-availability-targets) | LDG-3357 |
| tests/testthat/test-strategy-outputs.R, tests/testthat/test-execution-and-target-semantics.R and one function in an existing helper file | LDG-3356, LDG-3357 |
| NEWS.md, vignettes/strategy-authoring-tools.qmd, vignettes/minimum-variance.qmd, dev/bench/timing/protocols (a Cut 45 folder), inst/design/rfc/README.md, inst/design/decisions.md, inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md | LDG-3358 |

Tests that already exercise the two verbs and must pass unchanged through
the split: test-strategy-outputs.R (with the frozen
`fixtures/strategy-outputs/` records: boundary-cases.csv and refusals.csv
with classes and messages, the sizing run records and
fractional-sizing-cases.csv), test-execution-and-target-semantics.R,
test-compiled-accounting.R, test-strategy-decision-axis.R,
test-context-prepared-views.R, test-context-pulse-data.R,
test-strategy-reproducibility.R and the workloads in helper-workloads.R.
No frozen fixture value is to change in this cut (decision (10)). Taught
examples that call the verbs and stay as they are: causal-history.qmd,
execution-semantics.qmd, strategy-development.qmd, survivorship-bias.qmd,
and the existing examples of strategy-authoring-tools.qmd and
minimum-variance.qmd. No product file changed in LDG-3354.

## LDG-3355: one resolver and one sizer

`ledgr_target_size()` (R/strategy-helpers.R) now validates the bare entry
as before (context, equity, fraction, the weights and additions as named
amounts, the weight sum), calls the resolver, decides the capital base
from the actual weights exactly as before (the default, the rebalance
requirement, the origin metadata and the validity check), and hands the
resolution to the sizer. The code moved; no expression changed apart from
reading the moved values back out of the resolution.

- `ledgr_target_resolve(ctx, verb, universe, equity, weighted_ids,
  add_value, keep, index_leavers, exit)`: the book fields and their checks,
  the quantity-step digits, the matching gate, the eligibility and overlap
  refusals, the verb's classification (keeps, leavers, exits) with its
  liquidation targets and evidence, the preserved IDs with the
  preserved-mark refusal, and the reservation and additions with the
  finite-total refusal. It takes weighted IDs, never weight values; it
  sizes nothing and writes no note.
- `ledgr_target_base(res, capital_base)`: equity, or
  `max(0, equity - reserved - additions)` for remaining equity.
- `ledgr_target_size_apply(res, notes, verb, weights, invest_fraction,
  capital_base, base_origin, base, fast, id_match)`: the zero and positive
  weight masks from the actual weights, weighted sizing with the
  unavailable-price guard and the quantity-step branch, additions, the
  skip note and the target with its origin, sizing and sizing-evidence
  attributes, once.

The resolution's fields, all on the decision axis unless stated:
`universe`, `position`, `holding_value`, `close` (named numeric),
`step_digits` (integer, or NULL for whole units), `target` (the position
with the classification's liquidations applied), `sizing_used`,
`sizing_requested`, `sizing_pre_floor`, `sizing_price`, `sizing_reason`
(the evidence buffers with the liquidation rows filled), and the scalars
or ID vectors `equity`, `fast`, `id_match` (the matching function),
`weighted_ids`, `addition_ids`, `add_value`, `reserved`, `additions`.

Base against candidate, with `bare_verbs.R` on 75 cases (25 on each of a
5-ID axis, a 40-ID axis past the 32-ID fmatch gate, and a 5-ID axis whose
universe carries a names attribute, which takes the fallback matching):
39 returned targets and 36 refusals, `BARE_VERBS_IDENTICAL`. The grid
covers positive, mixed and all-zero weights, omitted and supplied capital
bases (including the rebalance refusal of an omitted base when bases
differ), character and logical keeps, sold, kept and undecided leavers,
exits, additions, the zero remaining base with an addition (M1), a zero
fraction, unavailable prices for weights and additions with the skip note,
missing marks for a skipped and a preserved holding, the listed eligibility, overlap, leaver-policy and capital-base refusals,
and whole-unit and fractional sizing with the out-of-range refusal. Origin
and sizing attributes, sizing evidence, notes and refusal class and
message are compared with `identical()`.

The seven shapes on the split code: no loop was added. The resolver and
sizer keep the existing whole-vector operations over the decision axis;
the only loop remains the quantity-step kernel's bounded search over the
failing fractional instruments of one call (Cut 44's stated exception), and
there is none over pulses, bars or events. The split adds one function
call and one list of the resolution per sizing call.

On the candidate: the whole suite 8,503 expectations, 0 failed, with
debug on and with debug off (the same count as on 8f6b2a4e; no test or
fixture changed); `tools/debug-comparison.R` identical (12 workloads, 57
outputs); advisory lint 230 files, 0 findings.

## LDG-3356: `ledgr_adjust_basis()`

Exported with a print method, its help page and a pkgdown entry (Strategy
Development, after `ledgr_target_adjust`). It checks the native context,
the equity, the required capital base and the fraction, reads the
instruments (character IDs, or an intact `ledgr_history_matrix` through
`ledgr_history_require_consistent()`), refuses IDs off the axis, calls
`ledgr_target_resolve()` with the IDs as the weighted IDs, no additions and
the exit mask (eligibility, overlap, exit classification, reservation and
the preserved-mark refusal happen there), refuses short-held and unmarked
held resizes, and returns the five readable elements with the resolution,
its base and budget and the context's `.pulse_lookup` in a private
attribute. The condition class of decision (9) for consumption arrives
with LDG-3357.

Witnesses, in tests/testthat/test-strategy-outputs.R, on the synthesis's
books (a new `basis_book()` in helper-data.R) and on hand arithmetic:

- the quote on the rotation book: 7,020 with EEE exiting (AAA's 2,200
  kept), 6,120 with EEE kept, 9,000 on total equity, current weights by ID
  and in the given order (BBB 3,000 and CCC 1,200 over the budget, unheld
  DDD 0); on the core and drop books from a native history matrix:
  admitted AAA and BBB, 72,000 and 67,500 (CORE kept; DROP excluded by the
  read and kept);
- budget 0 and NULL current weights on a zero fraction with held resize
  exposure and on a zero remaining base; a held resize valued by a
  permitted stale mark with no sizing close (1,110 and 110 / 1,110);
  preparation leaves the notes environment unchanged;
- a labelled boundary fixture (the context topic's hand-built pulse
  context; live books cannot hold a short): a kept short reserved by
  absolute value (880), a selected short refused, a preserved and a resized
  holding without a mark refused with their messages and instrument ID;
- each preparation refusal with its class and exact message: a plain
  context, a plain matrix, a history frame, a factor and a number, a
  relabeled history matrix that keeps its class, empty, NA, empty-string
  and duplicate IDs, an ID off the axis, resize and exit overlap, a missing,
  NULL and invalid capital base, a fraction above one, a malformed exit,
  and a held nonmember that is not buyable.

Source inspection of preparation and its hand-off: it reads the context's
class and its `.pulse_lookup` reference, the public fields `universe` and
`equity`, and, in the resolver, `buyable`, `member`, `position`,
`holding_value`, `close` and the private quantity digits, all lazy context
reads of decision-axis vectors already used by the bare verbs. A history
matrix is read through its `ledgr_history` attribute, dimensions and
dimnames only; its values are neither scanned, copied nor fetched again.
Book work is `match()` and vector arithmetic over the IDs and the decision
axis. There is no hash, no snapshot or store access, no new environment or
other identity witness (the existing per-pulse lookup is referenced), no
sizing call, no target and no note. A strategy that does not call it runs
exactly the code it ran before; the fold and the context builders are
untouched.

On the candidate: test-strategy-outputs.R 379 expectations, 0 failed, with
debug on; with debug off it and the export-shape, documentation-discovery
and event-staging files 620 expectations, 0 failed; advisory lint 0.

## LDG-3357: `ledgr_target_adjust(basis = )`

`basis = NULL` is the last argument of `ledgr_target_adjust()`. With a
basis, `ledgr_target_adjust_with_basis()` admits it (a basis object; no
competing argument, tested with `missing()`; the context's `.pulse_lookup`
`identical()` to the recorded one; the bare weight checks; exactly the
basis IDs; no positive weight on a zero budget), then calls
`ledgr_target_size_apply()` once on the stored resolution with the actual
weights, their zero and positive masks, origin `"supplied"` when a weight is
positive and `"not_required"` otherwise, the basis's capital base, fraction
and base, and the matching gate of the actual weight names. The gate is now
`ledgr_target_match_gate()`, called by the resolver as well;
`bare_verbs.R` stays identical to 8f6b2a4e on all 75 cases. The new class
`ledgr_invalid_adjust_basis` is in the condition reference; the argument's
help is on `ledgr_target_adjust`; the optional-basis bullet is installed
in contracts.md, contract-availability-targets.

Witnesses, on hand arithmetic and on the direct call as a second witness:

- test-strategy-outputs.R: the capped rotation sizes BBB 23, CCC 23, DDD 20
  (the 2,000 cap at 100), AAA kept at 22 and EEE exited, with its evidence,
  origin and base 7,800; it is `identical()` to the direct call with the
  same exits, base and fraction, and to the basis call with the weights
  reversed; the direct call with the exit set restated after the quote
  gives DDD 17; editing every readable element changes nothing. On a zero
  budget (zero fraction, EEE bound to exit) positive and mixed weights
  refuse before any note, and exact zeros close BBB and CCC and exit EEE,
  identical to the direct call, origin `"not_required"`.
- every admission refusal with class `ledgr_invalid_adjust_basis` and its
  exact message: three non-bases (a list, the unclassed basis, a string),
  a second inspection context at the same time, a missing, an extra, a
  substituted and a NULL weight set, each competing argument supplied as
  NULL, a default or an equal value, and two at once; negative and levered
  weights keep `ledgr_invalid_strategy_type`; a quantity-step overflow at
  consumption keeps `ledgr_quantity_step_out_of_range`; notes unchanged; a
  NULL basis is the direct call.
- the no-sizing-close guard: BBB valued at a stale 22 without a close
  inside a 1,110 total-equity basis, weights 0.95 and 0.05: AAA is scaled
  from 1,054.5 to 1,110 - 110 = 1,000 and floors to 76, BBB is kept at 5
  with `sizing_unavailable`, its weight not redistributed and nothing
  reserved twice; the skip note is written once, by consumption; identical
  to the direct call.
- test-execution-and-target-semantics.R: a scheduled `ledgr_run()` of the
  basis strategy and of a direct strategy that computes the same budget by
  hand give identical fills, equity and diagnostics on the rotation book,
  on the book whose EEE sale has no next-open bar (EEE
  `execution_bar_missing`, DDD still 20) and uncapped on that book (DDD's
  23 shares `insufficient_cash`); the matched `ledgr_sweep()` has the run's
  final equity and `ledgr_promote()` reproduces the run's fills, equity and
  diagnostics. No source hash is compared.
- a basis kept from the first live pulse of a run refuses on the next with
  `ledgr_invalid_adjust_basis`.

Walk-forward: training windows run through the sweep fold and test windows
through the run fold (R/walk-forward.R), the same fold and strategy
callback as above; a basis is prepared and consumed inside one callback on
one pulse context, so walk-forward needs and has no basis-specific code.

On the candidate: test-strategy-outputs.R,
test-execution-and-target-semantics.R and test-documentation-discovery.R
574 expectations, 0 failed, with debug on and with debug off; advisory lint
0.

## LDG-3358: text, teaching, timing and final verification

Installed with 475c376e: NEWS "Optional sizing basis"; in
strategy-authoring-tools.qmd three new patterns on a held book (a no-trade
band on total equity, a partial move whose speed comes from causal state,
and a capped rotation on a basis that keeps a core holding, sells a leaver
and caps an entrant at 1,000: DEMO_03 12 shares at 81.8); in
minimum-variance.qmd a turnover-aware variant that builds its basis from the
history matrix (1,903 shares traded against the plain strategy's 2,463, a
description of the variant, not of the penalty alone); the RFC pipeline
row, the decisions bridge and the macro plan's WS10 entry. Both articles
were rendered with `tools/render-vignettes-gfm.R`, executing every example;
the committed Markdown changes only where the sources do. The contract
bullet installed in LDG-3357 is true of the final build (the witnesses
above). The timing protocol `dev/bench/timing/protocols/cut45-sizing-basis-1`
is registered; its window waits for the maintainer's word that the machine
is free.

Final verification on 475c376e (installed from a clean checkout): whole
suite 8,661 expectations, 0 failed, with debug on and with debug off (158
more than on 8f6b2a4e, all in the new basis blocks; no existing
expectation changed); `tools/debug-comparison.R` identical (12 workloads,
57 outputs); advisory lint 230 files, 0 findings; `R CMD build` and
`R CMD check --no-manual --no-build-vignettes`: Status OK.

## Correction after the close review, round 1

The review (ws75_close_review.md, CHANGES_REQUIRED, no product defect)
found a required witness missing (F1): the production basis was consumed
only on the rotation book, and no successful quote kept an unmentioned held
nonmember. On the maintainer's direction of 2026-12-19 ("yes") the witnesses
were added, in the existing blocks and with no product change, with the
review's hand arithmetic:

- test-strategy-outputs.R, on the core and excluded-DROP books with weights
  AAA 0.75 and BBB 0.25 at closes of 100: remaining equity sizes AAA 540, BBB
  180, CORE 200 (core, budget 72,000) and AAA 506, BBB 168, CORE 200, DROP 50
  (drop, 67,500), with the sizing evidence (reasons, positions before,
  requested quantities), reversed weights and the direct call; total equity
  quotes 90,000 with current weights 60,000 and 12,000 over it and sizes AAA
  675 and BBB 225 with CORE and DROP kept, equal to the direct call. On the
  held-nonmember book a quote of AAA alone keeps OUT (2 at 5): budget 1,000
  on remaining and 1,010 on total equity, AAA's current weight 0, and
  consumption at 0.5 sizes AAA floor(500 / 13) = 38 with OUT kept at 2 and
  10 reserved, equal to the direct call.
- test-execution-and-target-semantics.R: scheduled runs on the core and
  drop books of a strategy that builds its basis from the history matrix
  and of a direct strategy: the basis run sells 60 AAA and buys 60 BBB
  (core) and sells 94 AAA and buys 48 BBB (drop), CORE and DROP do not
  trade; fills, equity and diagnostics are identical to the direct run; the
  matched sweep has the run's final equity and the promoted run reproduces
  its fills, equity and diagnostics.

F2: "every bare refusal" in the LDG-3355 record is replaced with the
review's text. On the final product library: the two topic files 565
expectations, 0 failed, with debug on and with debug off (40 more than at
round 1); advisory lint 0. R/ is unchanged, so the final verification and
the package check stand. The close review's round 2
(ws75_close_review_round2.md) passed.

## LDG-3358: the timing record (decision (12))

Run after the close review on the maintainer's word (2026-12-19, "you're
allowed to do the run after the review"), under the registered protocol
`dev/bench/timing/protocols/cut45-sizing-basis-1`: base `8f6b2a4e` against
candidate `f6a174fd` (product as at 475c376e), one window, eight
alternating fresh-process pairs per cell, 32 slots, attempt 1, all `ok`.
High performance plan and P-core affinity (65535) in every row; no R
process outside the runner's chain in any `raw.csv` row or `host.csv`
snapshot; the shared checker accepts the record. Balanced restored after.

| Cell | Median base (s) | Median candidate (s) | Ratio |
| --- | --- | --- | --- |
| `run_rebalance_bars` | 2.578894 | 2.555622 | 0.991 |
| `run_adjust_bars` | 2.683044 | 2.678845 | 0.998 |

Reported, not gated: both ratios are within one percent of 1, so this
record shows no slowdown of the bare verbs on these cells. No speed claim;
no basis cell was timed. Rows in
`timing/record.csv`; the raw record is outside the repository with the
cut's other records.

After the timing window, on the final tree (f6a174fd, the round 1 witnesses
included) against the final product library: whole suite 8,701
expectations, 0 failed, with debug on and with debug off.
