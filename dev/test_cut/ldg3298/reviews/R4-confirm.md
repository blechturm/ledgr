# R4 round-3 confirmation: bundle F3

Verdict: PASS

I read the round-3 diff `b4d4a680..063cc915` for every F3-touched path:
- `test-current-records.R`, `test-history-continuity.R`, `test-fold-context.R`, `test-fold-preparation.R` and the F3 section of `helper-shared-fixtures.R`;
- `tests/claims.yml` and `ledger/F3.csv`;
- `FIX_ROUND_3.md` and `round3-response.md`.

I re-ran `test-current-records.R` and `test-history-continuity.R` (debug off, `cut29-lib`): 4 blocks, 0 failures, errors or skips.

| Open finding (R4 re-review) | Status |
| --- | --- |
| F3-N1 duplicate helpers | Fixed. The four `strict_*` copies are gone from `helper-shared-fixtures.R`. All callers use `indicator_history_axis`, `indicator_history_substrate`, `indicator_feature_values` and `indicator_bars_feature_values`: `test-fold-context.R:1397-1405` and `test-fold-preparation.R:2739, 2962-2978, 3128-3201`. `ledgr_sweep_test_bars` is removed and its caller (`test-fold-context.R:1441`) uses `ledgr_test_sweep_bars`. The only input change is the substrate's snapshot-hash string, which is not compared. |
| F3-N2 LCL-0325 ledger cell | Fixed. Row 70 now describes the canonical status-count assertion. |
| F3-N3 naming and review markers | Fixed. `context_has_data_frame` (`test-fold-context.R:256`). LTB-0305 (`test-history-continuity.R`) and LTB-0288 (`test-fold-preparation.R:657`) are fast, with no false marker left. LCL-0299 and LCL-0286 promise fast; ledger rows 4 and 49 record it. |
| F3-N4 LTB-0531 anchor straddle | Fixed. The new fast LTB-2002 / LCL-2002 (`test-fold-context.R:1191`) declares `contract-execution-decision-and-fill-contexts` for the opening and cost refusals and the zero-cash admission. LTB-0531 keeps the disclosure, the schedule counters and the pre-attached refusal under `contract-availability-disclosure`. LCL-0521's scope lists exactly those clauses. No assertion is lost: every original line is in one of the two blocks. |
| F3-N5 `context_config` copied run glue | Fixed. `test-current-records.R:8-27` runs `ledgr_run(exp)` with `ledgr_run_config` mocked to capture the config and signal a non-error condition, and `ledgr_history_substrate_for_experiment` mocked to NULL. LTB-0287 and LTB-1106 therefore read the config the run path builds, and no run row is written. An error before the hand-off still propagates. |

**New defects.** None in F3's files.

**Note.** `helper-indicator-history.R` keeps the "ws43" snapshot-hash literal and a "Cut 22" comment. The integrator named this and left it, because the string is substrate input for other bundles' blocks. It is outside F3's scope.
