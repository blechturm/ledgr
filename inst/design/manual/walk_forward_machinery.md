# Walk-Forward Machinery


**Status:** Reviewable maintainer-manual article for v0.1.9.5 LDG-2638.

**Authority:** For v0.3.0 see the [walk-forward folds
contract](../contracts.md#contract-execution-walk-forward-folds). This
account of the first implementation predates the current fold and
persistence contracts. Follow the [native storage
rules](../contracts.md#contract-json-durable-bytes) for persisted
evidence.

This article explains the first walk-forward implementation: a wrapper
over the existing sweep and run surfaces. It is not a validation
toolkit, not a second engine, and not a production deployment system.

## Synthesis

Walk-forward evaluation has three jobs in the current implementation:

1.  define calendar-time train/test folds;
2.  run a sweep over each train window and select one candidate by
    scalar metric;
3.  run the selected candidate on the matching test window and persist
    compact inspection evidence.

The implementation deliberately reuses `ledgr_sweep()` and
`ledgr_run()`. There is no walk-forward fold core. The train window uses
the same sweep candidate identity machinery as ordinary sweeps. The test
window uses the same run execution semantics as ordinary backtests.

The walk-forward selector remains scalar-selection only. PBO/CSCV,
MinTRL, K-Ratio, DSR, and effective-trial clustering now exist as
separate selection-integrity evidence; they are not automatic
fold-selection or promotion policy. Purging/embargo, CPCV,
benchmark-relative diagnostics, all-candidate test retention, and
production promotion policy remain deferred.

Candidate extraction is now routed through `ledgr_candidate()`. Live and
reopened walk-forward result objects carry durable locator attributes:
`db_path`, `snapshot_id`, and `snapshot_hash`. Extraction resolves the
snapshot at call time and verifies identity before rebuilding a
promotion-ready candidate. It does not store live DBI handles on the
result object.

## Implementation Trace

| Concern | Code |
|----|----|
| Orchestrator | `R/walk-forward.R`: `ledgr_walk_forward()` and `ledgr_walk_forward_eval_fold()` |
| Fold definitions | `R/walk-forward-folds.R`: rolling, anchored, explicit fold helpers, validation, print surface, and fold-list hash |
| Selection rules | `R/walk-forward-selection.R`: selection constructor, metric validation, and scalar-selection fail-closed checks |
| Identity | `R/walk-forward-identity.R`: candidate key and session identity helpers |
| Persistence | `R/walk-forward.R`: session write helpers and compact table writes |
| Inspection | `R/walk-forward-inspection.R`: reopened results, scores, folds, degradation table, and `ledgr_candidate.ledgr_walk_forward_results()` |
| Sweep and run execution | `R/sweep.R` and `R/backtest.R` remain the execution surfaces used inside each fold |
| Availability carry state | `R/walk-forward.R:880` rebuilds the next opening from finalized equity plus ledger and lot evidence |

The orchestrator creates fold plans, executes a train sweep, records the
selected candidate, then executes the selected test run. It persists
enough metadata to inspect scores, selected candidates, test runs, and
degradation. It does not persist all candidate test runs.

Availability-aware folds use the sealed session calendar and the same
provider and shared fold as direct execution. An `INCOMPLETE` train
candidate is excluded from selection. An incomplete test fold marks the
session `PARTIAL` and stops a carry-state chain instead of inventing the
next opening. Completed carry-state folds derive cash from finalized
equity, positions from ledger replay, and cost basis from lot evidence.

Locator verification is part of the inspection contract. A reopened
object can extract a candidate only if the stored locator resolves to a
snapshot whose id and hash match the result evidence. A caller may
override the path, but the override must carry the same `snapshot_id`
and `snapshot_hash`; only `db_path` may differ.

## Maintainer Checklist

Before changing this area:

- keep train execution on `ledgr_sweep()` and test execution on
  `ledgr_run()`;
- keep fold definitions deterministic and hashable;
- keep scalar-selection failures classed and early;
- keep locator attributes as durable strings, never live handles;
- verify snapshot id and hash at candidate extraction time;
- keep selection-integrity diagnostics separate from automatic fold
  selection.

## Source Links

- `../rfc/rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md`
- `../rfc/rfc_sweep_artifact_persistence_v0_1_9_x_synthesis.md`
- `../ledgr_v0_1_9_4_spec_packet/v0_1_9_4_spec.md`
- `sweep.qmd`
- `identity_contract.qmd`
