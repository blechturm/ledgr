# Cut 45: the optional sizing basis, evidence record

Role: evidence for Cut 45 (macro WS10, U2: the optional sizing basis for
selective adjustment). The cut, its decisions and its tickets are in
[tickets.yml](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml);
this folder holds the tools and the records they produced. Nothing here is
a speed claim.

## State

Cut 45 was accepted on 2026-12-19 at 8d95b2f1. LDG-3354 and LDG-3355 are
recorded below.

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
missing marks for a skipped and a preserved holding, every bare refusal,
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
