# WS99 grid and sweep evidence

Windows x64, R 4.6.1, DuckDB 2.0.1. Disposable byte-compiled installation
over c5914141. [LDG-3398](../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml)
owns admission, both seed rules, the complete mapping and saved view.
The [storage exercise](storage.md) qualifies the underlying owners.

## Product checks

- Replayed [grid.R](../spikes/native_layout/grid.R) with the installed
  package and test data helper. Omitted the obsolete grid_json update.
  Full and reversed reopened as rows 1, 2, 3 with FAILED, INCOMPLETE,
  DONE. Saving 3, 2 reopened as 2, 3 with INCOMPLETE, DONE. The original
  fail, stop, plain mapping stayed complete. SMA 1, 2, 3 opened in both
  orders and as the subset, all DONE. The same six results opened from a
  verified copy after disconnect. Neither mode nor the failed label
  appeared in candidate_features_json. That residual record holds
  declaration metadata, alias evidence and resolution diagnostics.
- Fault in a fresh process only. For the SMA subset 3, 2 replace
  `ledgr_sweep_storage_candidate_feature_rows` with a lookup by view
  position using testthat mocked bindings. Normal publication succeeded.
  Faulted publication raised `ledgr_sweep_storage_identity_mismatch`.
  Only the good sweep was listed.
- [Native controls](../../tests/testthat/test-native-sweep-inputs.R) use
  base serialization and independent envelope construction for candidate
  and walk-forward seeds, executed orders and equity for economic checks,
  and separate modified copies for membership damage. The Cut 54 focused
  decision requires distinct definitions sharing an ID to refuse within
  one projection. The first implementation incorrectly admitted them.
  Restored the existing refusal and tested the same concrete ID with
  different parameters under separate sweep owners in one copied file.
- Independent installed worker comparison with `grid_book()` prices,
  `withr::with_seed(ctx$pulse_seed, sample.int(4L, 1L)) + params$n` as
  target, seed 7. Compared n = 1:2 by frame on one worker with a relabelled
  reversed named grid on two workers using precompute. Seeds 690277256
  and 2044098649, final equities 1,021 and 1,033, two and three closed
  trades. Entire retained curves and closed-trade rows agreed after
  aligning candidates. Promoted fills agreed field for field excluding
  run and event IDs. Quantities were (5, 3, 1, 1) and (5, 1, 2, 2, 3, 1, 1, 1).
- `tools/debug-comparison.R` matched 57 outputs over 12 workloads with
  debug off and on.
- Identity and declaration work is per heterogeneous record at preparation
  or publication. Read owners in groups. No SQL or identity construction
  per pulse. The saved view uses original candidate numbers and validates
  its own order before sorting. The public table gains no grid column.

## Exploratory cost

One instrument at 10 through 18, opening 1,000, zero cost, flat targets,
seed 12, strategy k = 1:3 crossed with mapped SMA 1:3. Debug off, one
warmup and three elapsed observations in seconds under load on the
corrected installation. Precompute 0.19, 0.20, 0.21. Sweep reusing
precompute 0.33, 0.36, 0.39. Save 0.16, 0.18, 0.16. Open 0.12, 0.18,
0.17. No performance inference or gate.

## Installed test results

Set `LEDGR_INTERNAL_DEBUG=1` before loading the disposable installation
and run `testthat::test_dir("tests/testthat", load_package = "installed",
package = "ledgr")`. The [82 topic totals](sweep_tests.csv) come from
one complete run on the corrected installation. All 13,911 checks passed
with no warnings, failures, errors or skips. Earlier batches had 13,904
passes before the seven additional checks in the F1 correction.

An earlier batch surfaced an obsolete assumption in the [state isolation
test](../../tests/testthat/test-context-planes-and-strategy-state.R).
Two empty records under different names now refuse as duplicate inputs.
Retained that pair for refusal on one and two workers. Added an unread
replica field to the second record for the original economic check.
Both start from defaults, buy two at 11, sell at 13 and earn four.
The state topic passed all 70 checks separately and in the full run.

## F1 verification

Removed the fingerprint projection substitution and the per-candidate
projection slice. On the corrected installation the native sweep and
strategy feature map topics passed 253 and 40 checks respectively.
The [engine census](../feature_parity/census.R) passed again after
refreshing source locations. 340 reachable helpers, 174 engine bindings,
166 excluded and no unreachable bindings. Repeated the worker comparison,
fault injection, copied views, debug comparison and remaining controls.
All 155 R files in the installation source matched the working tree byte
for byte.

## Remaining controls

- LDG-3399. [Previous selection](../spikes/parameter_identity/probe_previous.R)
  still gives the same session ID with SMA (3, 2) and (2, 3). The wrong
  fallback ends at 1,002.25 versus 1,001.25. Carry both fingerprints.
- LDG-3400. [Seeded promotion](../spikes/native_layout/baseline.R), lines
  36-51, still produces two `ledgr_promotion_context_write_failed` warnings,
  missing contexts and two `ledgr_selection_conflict` refusals. Selected
  and executed seeds agree at 778526531 and 626765703.
- LDG-3401 owns the final release-blocker replay and consolidated checks.
