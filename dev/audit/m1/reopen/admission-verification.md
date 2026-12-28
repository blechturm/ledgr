# Cut 61 · WS122 · Preserve a published study when test admission fails

Role: record
Status: draft
Authority: Verification evidence pending qualification and maintainer acceptance.

[LDG-3443](../../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml)
implements the [admission decision](../../../../inst/design/rfc/rfc_incomplete_reopen_v0_3_0_synthesis.md#admission)
at [fold restart](../../../../inst/design/contracts.md#contract-execution-walk-forward-folds)
and [session publication](../../../../inst/design/contracts.md#contract-persistence-run-lifecycle).
The grid error handler now surrounds only the existing window runner.
Lookup and terminal open failures unwind through the session's handle
owner before any session write.

## Installed checks · 2026-12-28

Windows 11 x64, R 4.6.1 UCRT, ledgr 0.3.0, DuckDB 2.0.1, schema 136.
Baseline e4bcaa6f matched registered 4d2089b1. Candidate 39d37e71.
Checked installed R closures against each source with [verify](../common.R)
and checked the installed walk-forward help on the candidate.

Use separate installations with the chosen library first in R_LIBS. From
39d37e71 run each command in a fresh process with LEDGR_INTERNAL_DEBUG=0.
The two probes use temporary stores, a single candidate, seed 8L and
three-day training and test windows.

```
Rscript --vanilla dev/audit/m1/reopen/retry.R --inject --require-admission
Rscript --vanilla dev/audit/m1/reopen/later.R --require-preservation
```

| Probe | Baseline | Candidate |
| --- | --- | --- |
| [Six bars per asset](retry.R) | Failed at the first alternate ID. DONE became FAILED and lost 9 of 9 test scores. 9.04 s | Passed all five cases. No execution or publication on refusal. 18.52 s |
| [Two declared folds](later.R) | Failed on second open. DONE became FAILED and lost 9 of 18 test scores. 9.87 s | Passed with all 18 test scores intact. 9.54 s |

Elapsed wall time includes process startup, setup, reads and assertions.
Other topic checks were active. The first baseline command stopped early.
These are verification times only.

Running retry.R with --inject alone on the baseline also showed total
test-score loss on the alternate PARTIAL snapshot, injected DONE open
failure and same-ID bar stop. The candidate kept the original
`ledgr_run_not_found` on both alternate IDs, the injected error on DONE
and `ledgr_run_terminal_evidence_invalid` on the same-ID bar stop.
That last refusal awaits WS123. Successful DONE reuse rescored the
original run. In both builds interruption and restart produced 36
scores and the final-append failure rolled back.

## Installed topic checks

Set LEDGR_INTERNAL_DEBUG=1 before loading ledgr. From the package root
use `testthat::test_file("tests/testthat/test-<topic>.R", stop_on_failure = TRUE)`
in a fresh process per topic with the candidate installed first.

- [walk-forward-fold-lifecycle](../../../../tests/testthat/test-walk-forward-fold-lifecycle.R)
  passed 538 checks. On the baseline, second-fold lookup and open
  faults each triggered publication on DONE and PARTIAL.
  The candidate preserved the exact condition, closed the first handle,
  kept the borrowed connection usable and never executed or published on
  refusal. Declared retries rescored with identical settings, selection,
  IDs, completion and scores. Only creation and selection times were
  excluded.
  Interrupted restart executed only the missing test. Fresh failure
  retained training evidence. Carry and scoring precedence passed.
- [persistence-current-format](../../../../tests/testthat/test-persistence-current-format.R)
  passed 496 checks including alternate-ID refusals on DONE and PARTIAL.
- [native-selection](../../../../tests/testthat/test-native-selection.R)
  passed 814 checks including append failures after reversing the grid.

All three topic runs finished without failures, warnings or skips.

Refusal and rollback comparisons retain timestamps. They cover the
[sorted rows](../../../../tests/testthat/helper-data.R) of the header,
grid, folds, evaluations, scores, walk_grid parameter owners and nodes,
runs and completion. Public reads independently checked the reopened
session and full grid. No key, hash, schema, calendar or economic rule
changed.

[Seven shapes](../../../../inst/design/manual/optimization_coding_style.qmd#the-seven-shapes-and-their-replacements)
review found no new production row frames, table scans,
scalar parsing or formatting, per-row JSON, repeated computation, pairwise
validation or environment buffer writes. One status lookup remains per
selected test. No new loop, source read or writer. Release qualification
and independent acceptance are separate.
