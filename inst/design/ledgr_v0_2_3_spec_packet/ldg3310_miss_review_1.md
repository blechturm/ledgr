PASS

Type 1, LDG-3310 campaign-miss review 1. Reviewed `be3c3397..125dd61e`
(HEAD `125dd61e18938ae6afe7425f087cb5354c74de83`), including all four merge
bundles. No actionable wrong answer found. The ten RETIRE verdicts below are
recommendations for the maintainer's disposition, not accepted retirements.

## Proposed retirements

The governing rule groups are `contracts.md#contract-execution-fold-core`,
`#contract-execution-event-staging`, `#contract-persistence-fold-evidence`,
`#contract-persistence-connections` and `#contract-availability-affordability`.
Each verdict follows the registered edit, its production consumers and its old
detector, rather than the campaign's missed classification alone.

| Fault | Verdict | Reason |
| --- | --- | --- |
| `capacity_late` | RETIRE | With valid plans, each pulse fills each distinct context ordinal at most once and that context is a subset of the run axis, so cumulative fills cannot exceed `max(1, pulses * instruments)`; the old detector first rewrote the private capacity to zero. |
| `commit_late` | RETIRE | Moving the private counter assignment past reconciliation and state application changes no consumer or returned value, and an error aborts before terminal publication with durable rollback and no successful memory result. |
| `lifetime_capture_population_dropped` | RETIRE | Without a corporate-action plan, fills plus terminal dispositions cannot exceed one economic row per instrument per pulse, while the stale fill boundary remains below later captured events, so the dropped bookkeeping has no value or refusal witness without lowering the private limit or inspecting capture state. |
| `store_append` | RETIRE | The inserted append writes only an unreachable, separate in-memory probe database, restores RNG state, and exposes neither its rows nor a persistent-store lock through a later API. |
| `store_bind` | RETIRE | The valid bind changes only the private in-memory probe and leaves its added connection/statement unclosed, without altering a returned result, persistent-store resource or refusal. |
| `store_query` | RETIRE | The successful query's return is discarded and its private in-memory database shares no experiment-file resource that a later public call can encounter. |
| `store_execute` | RETIRE | The successful insert affects only the added private in-memory connection, leaving original store ownership, rows, rollback and error propagation unchanged. |
| `expand_extra` | RETIRE | The added expansion returns local blocks and carry that are discarded, with no handler write or record mutation, leaving only extra work/allocation observable through forbidden probes or thresholds. |
| `expand_whole` | RETIRE | Expanding the remaining pulses together preserves their sequence offsets, position history, final carry and row order, and the subsequent fill, explicit and implicit writes still split at the publication bound. |
| `hold_in_loop` | RETIRE | The extra first-P5 expansion has no handler side effect and its return is discarded, so normal terminal publication produces the same rows and only a placement/call observer distinguishes it. |

The scratch-connection leaks are real cleanup defects in the planted code;
their retirement rationale is the brief's observability boundary. The archived
connection tests retained every `dbConnect()` result and counted/tested those
handles. That census is explicitly retired by the plain-suite synthesis,
Section 8 decision 2. The capacity, commitment and expansion detectors likewise
depended on private-limit rewrites or statement/range probes. None of these
recommendations relies on an obsolete source anchor.

## Sampled fault runs

Run on 2026-12-05, completed by 13:42:58 UTC, using Windows R 4.6.1,
`C:/Users/maxth/ledgr-wt/run2-lib`, this worktree's tests and registered
`sites.csv`, and `--commit=125dd61e`. Eight independent single-file jobs ran
concurrently, followed by eight matching clean jobs; no whole-suite run.
Every job finished with metadata status `ok`, exit code 0 and zero skips.
Every named detector below failed with `reached=TRUE`; all eight corresponding
clean files passed every block.

| Fault | Debug / bound | Test file (`tests/testthat/`) | Fault failing blocks / total | Named detector's symptom |
| --- | --- | --- | --- | --- |
| `early_wrap` | 0 / 65536 | `test-context-inspection.R` | 1 / 11 | Cleanup disclosure is `<none>` instead of `cleanup-complete`; parent/original error assertions remain intact. |
| `sizing_classed_column_taken` | 0 / 65536 | `test-strategy-outputs.R` | 3 / 24 | The subset-dispatch case accepts evidence instead of raising `ledgr_invalid_strategy_result`; its own reach marker fires. |
| `state_view_fast` | 1 / 65536 | `test-context-planes-and-strategy-state.R` | 1 / 12 | The returned state view loses its `list` class. |
| `zero_pulse_align` | 0 / 65536 | `test-fold-core.R` | 1 / 23 | The untouched B/A strategy-state vector is reordered to A/B. |
| `record_lost_at_growth` | 0 / 65536 | `test-valuation-and-terminal-outcomes.R` | 1 / 18 | The 70-row stale-mark workload reaches growth and fails in durable publication with a DuckDB transaction error. |
| `nonfill_position_history_ignored` | 0 / 1 | `test-persistence-fold-evidence.R` | 1 / 13 | Three post-acquisition decision quantities/before/after values remain 3 instead of 0. |
| `handler_state_via_init` | 0 / 65536 | `test-event-staging-and-parallel-sweeps.R` | 1 / 10 | The fourth incoming row no longer raises the entry-relative room refusal. |
| `risk_steps_reversed` | 0 / 65536 | `test-target-risk-transformation.R` | 2 / 8 | The new detector receives a mark refusal instead of independently calculated targets `c(0, 10)`. |

For `sizing_classed_column_taken`, the other failures are the existing atomic
malformed-evidence block and the new atomic-shape assertion; the latter has no
reach marker because the malformed short-circuit expression errors first.
Detection is independently established by the reached subset-dispatch block.
For `risk_steps_reversed`, the existing chain-order block also errors; the new
block turns that symptom into an explicit value assertion. These collateral
failures were not substituted for the intended detectors.

Scratch records and the small environment-setting wrapper are in
`C:/Users/maxth/AppData/Local/Temp/miss-rr1-e0c58c5cec004d049d9776ab50e1e8c3`.
Each `<fault>.csv` has `<fault>_meta.csv`; matching controls are
`clean_<fault>.csv` and `clean_<fault>_meta.csv`. The wrapper sets
`LEDGR_INTERNAL_DEBUG` before sourcing the unmodified `dev/test_cut/fault_run.R`,
and sets `NOT_CRAN=true`. Explicit process-local `GIT_DIR` and `GIT_WORK_TREE`
let the runner read the commit without modifying Git configuration. Reproduce
each table row with its debug, bound and filename:

```powershell
$scratch = 'C:/Users/maxth/AppData/Local/Temp/miss-rr1-e0c58c5cec004d049d9776ab50e1e8c3'
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla "$scratch/wrapper.R" --debug=<debug> --lib=C:/Users/maxth/ledgr-wt/run2-lib --repo=C:/Users/maxth/ledgr-wt/cut30-rv3303 --commit=125dd61e --tests=C:/Users/maxth/ledgr-wt/cut30-rv3303/tests/testthat --files="$scratch/<filename>.txt" --sites=C:/Users/maxth/ledgr-wt/cut30-rv3303/dev/test_cut/evidence/ldg3294/sites.csv --fault=<fault> --bound=<bound> --out="$scratch/<fault>.csv"
```

Use `--fault=clean` with the same debug/bound/file for the control. Startup
locale warnings occurred in both clean and fault processes; they did not
account for any reported detection. These runs make no timing claim.

## Checks

- Read all 17 added test blocks, the changed existing block and the 25-line
  `fold_input()` constructor against their registered edits and relevant
  contract groups. The tests compare actual producer/public outputs and
  refusals with literal arithmetic or frozen outcomes; they exercise the bug
  classes (shape validation, axis/attribute preservation, typed reset,
  cleanup timing, risk order, entitlement timing, terminal atomicity,
  transition order, position history, growth and bounded publication).
  Execution stays inside `test_that()`, the helper constructs inputs only,
  snapshots/results close on error, and the S3 method is removed on exit.
  No new source inspection, result-supplying mock, general observer,
  performance threshold or documentation text pin was introduced.
- Checked the frozen duplicate-axis refusal, empty-helper origin and sizing
  cases with their provenance. The classed sizing column uses actual user
  S3 dispatch, and the bounded corporate-action emitter test receives actual
  row blocks at the existing handler boundary.
- Compared M2's memory-sink test before/after: only handler construction and
  its explanatory comment change; inputs, fixtures and expectations are
  identical. Originally the first `state <- ...` placed an environment in
  the methods' own test frame, making the second call satisfy either faulty
  `get0('state', ..., inherits=FALSE)` predicate. `local()` gives both methods
  a separate frame with no such binding, preserving the intended opaque
  handler. The sampled init-method fault confirms the lost-refusal symptom;
  the append-method edit uses the same predicate on the other method.
- Read each proposed retirement's exact edits, production data flow and the
  archived detectors/run-2 failure records. `control_wrong_store_path` has
  the same independent-memory-database explanation as the store faults:
  its unused prepared statement, guarded-off bind and insert of 3 cannot
  corrupt or lock the experiment file, and the old credited failure came
  from the retired connection census. Its survival is plausible.
- Confirmed no product, registration or frozen-fixture changes in the
  reviewed range, and a clean worktree after execution. This review writes
  only this report outside the named temporary scratch directory.
