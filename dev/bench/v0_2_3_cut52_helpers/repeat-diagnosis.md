# WS90 audited DONE repeat diagnosis

**Keep the independent clock proof. Investigate the nested connection work first.**
On the reopened eight-row selection, 67 of 96 candidate samples in
`ledgr_bar_axis()` were in store-format checks. Of the other 29, 28
were in `dbGetQuery()`. The three nested checks are real queries. The
first audit and the runner's early DONE return leave no second prepared
axis to reuse.

## What ran

[repeat-diagnosis.R](repeat-diagnosis.R) used Windows R 4.6.1 and DuckDB
2.0.1. Run `Rscript --vanilla <absolute path to repeat-diagnosis.R> <new absolute scratch directory>`
in four fresh processes, in order 19c05266, 22613550, 19c05266, 22613550.
Set `LEDGR_INTERNAL_DEBUG=0`, `LC_ALL=English_United States.utf8` and
`R_LIBS` to the corresponding absolute installed library
(`.tmp/ws85r4/base-lib` or `.tmp/ws90/lib`) followed by the same R 4.6 user
library. Each directory gets a synthetic disposable store, 10 ms Rprof
stacks, exclusive sample counts and separately traced marker call paths.

Use the [original attribution](README.md#separate-costs-and-verification)
as recorded, including 508/542 samples and 0/107 in the axis. This
supplement uses the same book, plain strategy, seed 42, saved sweep and
reopened first selection as [audit-profile.R](audit-profile.R). Each
process made one fresh promotion and profiled 80 same-ID repeats. One
continuous profile per process, retaining only stacks containing
`ledgr_promote`, excludes economics reads, audit assertions and close.
Other investigations overlapped on the host. These samples localize work
only. Neither the totals nor differences between profiles establish a
slowdown, a speedup or the savings from a change. No calibrated cell,
formal retry, H1 measurement or disposition.

| Exclusive stack group | Base 1 | Candidate 1 | Base 2 | Candidate 2 |
| --- | ---: | ---: | ---: | ---: |
| Axis, inside store-format check | 0 | 30 | 0 | 37 |
| Axis, remaining work | 0 | 14 | 0 | 15 |
| Native sessions and calendar | 0 | 19 | 0 | 12 |
| Completion read | 0 | 10 | 0 | 10 |
| Completion validator outside read | 0 | 0 | 0 | 0 |
| Other store-format checks | 132 | 96 | 130 | 133 |
| Selected row and view JSON | 12 | 10 | 15 | 11 |
| Remaining prior audit check | 0 | 18 | 0 | 12 |
| Remaining audit write | 54 | 0 | 53 | 0 |
| Remaining run experiment | 90 | 96 | 93 | 91 |
| Other promotion work | 35 | 33 | 38 | 26 |
| **Total** | **323** | **326** | **329** | **347** |

The first matching group wins. A lazy completion read also has the
validator on its stack. Zero exclusive samples cannot establish zero
cost. Tracing a separate repeat showed one candidate completion read,
one validation, one strategy check and one registration. Neither arm
hydrated bars or folded. Both serialized nine summary records, with
12,984/20,056 bytes in the complete base/candidate views. The base wrote
one replacement v3 audit. The candidate wrote none and preserved every
v4 column including the original timestamp. All four processes returned
the same 252-row equity and nonempty fills projection, SHA-256
`da8767014f1fda15054bbcbfc51f437afe7e9953e1e918fd50412343e0d27646`.
In both candidate sessions, reversing the view and deleting completion
separately refused with `ledgr_selection_conflict`. Moving the intended
start by one second refused with `ledgr_run_terminal_evidence_invalid`.
All three left the original audit intact.

## Which work can change

- [Promotion commit](../../../inst/design/contracts.md#contract-promotion-commit)
  requires full selection agreement before mutation and a fresh admission
  and completion check on equal repeats. `R/promotion-context.R:55-115`
  checks prior evidence. `R/sweep.R:859-873` still calls `ledgr_run()`.
  Registration proves invocation, stored strategy and source, then skips
  preparation for DONE (`R/run-registration.R:62-138`,
  `R/backtest-runner.R:387-388`). Keep these boundaries, the first row,
  the no-backfill rule and all conflict and publication refusals. The
  config is decoded twice and identity compared twice, before and after
  admission. Those operations use different evidence.
- [Completion evidence](../../../inst/design/contracts.md#contract-persistence-completion-evidence)
  is checked against an independently derived clock. Keep the same universe,
  window, continuation, empty-range refusal and ordered distinct timestamps.
  Declared sessions use their own source. Neither stored completion bounds
  nor equity rows can substitute for the clock. Keep INCOMPLETE and
  FAILED/RUNNING recovery unchanged.
- The trace found 14/16 marker reads per base/candidate promotion. The
  candidate adds three under the axis and avoids the old audit writer's
  one. In a separate candidate trace, closing the returned handle before
  untracing added one through `ledgr_backtest_checkpoint_state()`, explaining
  the 17 in [counts-87.csv](counts-87.csv). The three axis reads are
  snapshot connection and registration inside `ledgr_snapshot_hold()`,
  then snapshot connection inside `get_connection()`
  (`R/history-prepare.R:25-39`, `R/snapshot.R:54-68,112-116,152-175`).
- **Smallest follow-up to evaluate.** Factor the existing source-qualified
  axis query into one internal operation shared by its current wrapper
  and the already checked connection in `ledgr_promotion_prior()`. Avoid
  reacquiring the handle inside that operation. Preserve the
  [store gates](../../../inst/design/contracts.md#contract-verification-store-and-codebase-gates)
  on every actual open, borrow, attachment and accepted connection.
  No global bypass, new cache or alternate SQL semantics. Recheck
  closed and held handles, stale markers, declared clocks, changed
  selections, malformed evidence, identical economics and unchanged first
  audit before judging any benefit. The older same-snapshot comparison
  also accounts for four marker reads on each arm. Its metadata path
  validates start and end dates, so substituting a cached hash alone
  would lose refusals. Leave it separate.

Only the warm embedded, bar-native DONE case was profiled. This diagnosis
does not extend to other clocks, scales or statuses.

## Maintainer decision

Keep the verification work in Cut 52. Repeating a completed promotion
must preserve the first audit, verify the selection and repeat admission.
Validate completion against an independently derived calendar. Keep all refusals.
The 67 of 96 samples concern the calendar query path alone. They do
not quantify the effect on a complete promotion. M1 remains unchanged.

[WS9a](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc)
will measure the repeated connection work alongside other metadata reads.
Consider reuse of the checked connection only for a material benefit
with the same integrity checks. No change to production code or additional
timing gate follows from this decision.
