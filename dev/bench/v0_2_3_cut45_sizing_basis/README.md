# Cut 45: the optional sizing basis, evidence record

Role: evidence for Cut 45 (macro WS10, U2: the optional sizing basis for
selective adjustment). The cut, its decisions and its tickets are in
[tickets.yml](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml);
this folder holds the tools and the records they produced. Nothing here is
a speed claim.

## State

Cut 45 was accepted on 2026-12-19 at 8d95b2f1. LDG-3354 is recorded below.

## Tools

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
