# LDG-3298 round 3: response (integrator's correction round)

Applied on `l98-int` over `b4d4a680`, uncommitted. Product untouched (`R/cpp11.R` and
`src/cpp11.cpp` show only line endings). New IDs: LCL-2000 to 2003, LTB-2001 to 2003; restored:
LCL-0027 (LTB-0032) and LCL-0159 (LTB-0159).

## Items

### Maintainer decisions

- D1 fixed. LTB-0945 (`test-fold-pulse-seeds.R`) and LTB-0331
  (`test-verification-store-and-codebase-gates.R`) are fast; LCL-0945 and LCL-1600 promise fast;
  F1 and N3 ledger rows and reports updated.
- D2 fixed. LTB-1937 (`test-strategy-reproducibility.R`) is review with LCL-1937. LTB-1720
  (`test-context-strict-features.R`) is review and declares the new LCL-2000 (the TTR part: every
  catalogue row, TTR rows included, and the matched adapter's segment). LCL-1720 keeps the fast
  package-free detector LTB-1743; its scope now names the built-in rows and edited, copied and
  forged built-in claims. A scope split; nothing lost. N4 and N6 ledger rows updated.
- D3 no test change (routed to the product cleanup cut).

### Majors

- R1-N1 fixed. `test-fold-accounting.R` LTB-1078 is fast again with all its assertions (all five
  projected bar fields, the crossed-mapping and per-field corruption controls, the one-row batch
  equality). Same input and probe; the fold now runs once in memory through a one-candidate
  `ledgr_sweep()` (the run's fold core) instead of a durable `ledgr_run()`. The durable write of a
  costed fill stays with LTB-0572. Block time 0.91 s (was 1.33 s as a durable run). LCL-1078
  promises fast; F2 ledger, mapping `accounting.csv` row 21 and the F2 report updated.
- R2-N1 fixed. `test-fold-finalisation.R`: LTB-0158 (review, by maintainer decision) keeps the
  terminal-policy assertions only. Two fast blocks are split back out under their own restored
  claims: LTB-0032 / LCL-0027 (cash-policy presets, v001/v002 identities, short-value absence, each
  cash alternative moving the hash, plus the base block's partial, callback and tampered refusals
  that the merge had dropped) and LTB-0159 / LCL-0159 (the whole valuation-exhaustion part,
  unchanged). LCL-0158's scope returns to the terminal policy. F5 ledger rows 96, 97 and 104, N2
  row 48, `integrator.csv` LCL-0027, mapping `finalisation.csv` row 27 and the F5 report updated.
- R6 N1-N1 fixed. `test-snapshot-identity.R`: `rule4_test_snapshot()` builds a file-backed
  `tempfile()` store again (a `path` argument, defaulting as at the base), so LTB-0249's corpus is
  as before. LTB-1448 uses its own helper `identity_memory_snapshot()` (the same helper with
  `path = ":memory:"`). N1 ledger rows 50 and 157 note it.

### Minors

- R1-N2 fixed. The user-S3-method RNG witness is the fast block LTB-2001 / LCL-2001 in
  `test-fold-pulse-seeds.R`, on the fabricated review sweep, under every caller state (the
  helper's default states, as at the base). Removed from review LTB-0956; LCL-0956's scope drops
  the clause. F1 ledger row 90 and the LTB-0956 rows updated.
- R2-N2 fixed. `integrator.csv`: LCL-0043, 0051 `narrowed>LCL-0169`; LCL-0044 `narrowed>LCL-0278`;
  LCL-0058 `narrowed>LCL-0169;narrowed>LCL-0278`; each with the lost clause and "accepted by the
  maintainer, 2026-12-02". The post-DISPOSITION clauses are removed from LCL-0169's and
  LCL-0278's scopes.
- R2-N3 fixed. F5 ledger row 44: `test-persistence-current-format.R`, LTB-1531,
  `LCL-0531:narrowed>LCL-1531`, the literal binding as the assertion, the acceptance kept. F5
  report updated.
- R3-5 fixed. `test-context-indicator-computation.R` LTB-1710 asserts the recorded `get_missing`
  refusal (class and literal) with the registry isolated: the session's registry is saved,
  refilled by the package load hook's own `ledgr_indicator_register()` calls (the state the pin
  recorded in a fresh session), and restored with `withr::defer()`.
- R3-N1 fixed. N6 ledger row 64: `LCL-0521:kept` (LTB-0531 declares it), with the real
  assertions and LTB-1194/LCL-1183 only for the durable parity. Row 68: LTB-1190 / LCL-1172.
- R4 F3-N1 fixed. The four `strict_*` copies are gone from `helper-shared-fixtures.R`;
  `test-fold-context.R` and `test-fold-preparation.R` call `indicator_history_substrate()`,
  `indicator_feature_values()`, `indicator_bars_feature_values()` and `indicator_history_axis()`
  (19 calls). `ledgr_sweep_test_bars` is gone; its one caller uses `ledgr_test_sweep_bars()`.
  Input change: the substrate's snapshot-hash string is the helper's, not "strict".
- R4 F3-N2 fixed. F3 ledger row 70 describes the canonical-count assertion.
- R4 F3-N3 fixed. `context_context_has_data_frame` is `context_has_data_frame`. LTB-0305
  (`test-history-continuity.R`) and LTB-0288 (`test-fold-preparation.R`) are fast (both cheap, no
  run; their review reasons did not hold); LCL-0299 and LCL-0286 promise fast; F3 rows 4 and 49.
- R4 F3-N4 fixed. The construction refusals and the zero-cash admission are the new fast block
  LTB-2002 / LCL-2002 declaring `contract-execution-decision-and-fill-contexts` (the anchor that
  states them). LTB-0531 keeps disclosure, schedule queries and the pre-attached refusal under
  `contract-availability-disclosure`; LCL-0521's scope keeps those clauses. Same snapshot input
  in both (one more small snapshot build, about 0.3 s fast). F3 row 104.
- R4 F3-N5 fixed. `test-current-records.R` `context_config()` takes the config `ledgr_run()`
  builds, at its hand-off to `ledgr_run_config()` (mocked to capture it and stop), so no run row is
  written; the history substrate, which the config does not read, is not built. LTB-0287 0.80 s
  (was 0.63), LTB-1106 0.36 s (was 0.30). F3 rows 5 and 7.
- R5 F4-N1 fixed. The `exists()` check and the source-file grep are gone from LTB-0034; the four
  headline literals and the MODELED live and reopened checks stay. F4 row 97.
- R5 F4-N2 fixed. LTB-0499's IDs are `default-calendar`, `explicit-calendar`,
  `default-calendar-sweep` and `default-calendar-promotion`.
- R5 F4-N3 fixed. F4 rows 81, 84, 85, 91, 103 and 104 carry the acceptance note.
- R5 F4-N4 fixed. The option keys are `ledgr.witness.interrupt_at`, `.fail_at`,
  `.increase_nonmember_at` and `.exit_eee_from` in `helper-availability-frozen-witnesses.R`,
  `test-fold-availability.R` and `test-fold-carrier.R`. The frozen availability references still
  pass unchanged: the witness drops the captured strategy source and its hash before comparing,
  and every block of `test-fold-availability.R`, `test-fold-carrier.R` and
  `test-availability-validators.R` passes with debug off and on. Not renamed: the run ID
  `availability-v201-<scenario>` (the frozen fixture's) and a tempfile prefix in the same helper,
  and `dev/bench/v0_2_3_ws4a/cases.R`, which still sets the old keys to "" (now a no-op, since the
  defaults are ""; its recorded C15 source keeps the old text).
- R5 N5-N1 fixed. LTB-1807 and LTB-1808 (`test-execution-event-staging.R`) are fast (no workers,
  no store, under 0.1 s); LCL-1807 and LCL-1808 promise fast; N5 rows 9 and 10.
- R6 N1-N2 fixed. `availability_test_sessions`, `availability_test_bars`,
  `equity_corporate_action_rows`, `equity_corporate_action_bars` and the also-duplicated
  `availability_test_facts` are defined once, in a new section of `helper-shared-fixtures.R`
  ("Small session, bar and corporate-action inputs"), and removed from
  `test-snapshot-identity.R`, `test-snapshot-point-in-time-facts.R` and the third copies in
  `test-availability-facts.R`. The definitions are byte-identical to the removed ones.
- R6 N1-N3 fixed. N1 row 36: `LCL-0234:absorbed>LCL-0262` with the assertions, as
  `integrator.csv` records.
- R6 N1-N4 fixed. `test-snapshot-open-and-trust.R`: `restart_snapshot`, `restart-run-1`,
  `restart_snapshot_clean`.
- R6 N3-N1 fixed. `test-verification-release-gates.R`: the retry-budget, exhausted-budget and
  CRAN-environment checks are the fast block LTB-2003 / LCL-2003 (code as merged, no
  `R_COVR`, as at the base); LTB-0513 keeps only the child-trace isolation (review), and LCL-0504's
  scope returns to that clause. N3 rows 38 and 135 to 137.
- R6 N3-N2 fixed. N3 rows 111 and 114: `LCL-0134:kept`, `LCL-0474:kept`.
- R6 `integrator.csv` LCL-0547 fixed: `LCL-0547:absorbed>LCL-0252`, as N3's and N1's ledgers.

## Files changed

Tests (`tests/testthat/`): `helper-shared-fixtures.R`, `helper-availability-frozen-witnesses.R`,
`test-availability-facts.R`, `test-context-indicator-computation.R`,
`test-context-strict-features.R`, `test-current-records.R`, `test-execution-event-staging.R`,
`test-fold-accounting.R`, `test-fold-availability.R`, `test-fold-carrier.R`,
`test-fold-context.R`, `test-fold-corporate-actions.R`, `test-fold-finalisation.R`,
`test-fold-preparation.R`, `test-fold-pulse-seeds.R`, `test-history-continuity.R`,
`test-snapshot-identity.R`, `test-snapshot-open-and-trust.R`,
`test-snapshot-point-in-time-facts.R`, `test-strategy-reproducibility.R`,
`test-verification-release-gates.R`, `test-verification-store-and-codebase-gates.R`.

Claims: `tests/claims.yml`, `tests/claims-index.md` (regenerated).

Records: `dev/test_cut/ldg3298/ledger/` F1 to F5, N1 to N6 and `integrator.csv`; `reports/` F1,
F2, F5 and N3 (only the lines these items change); `dev/test_cut/ws52/mapping/accounting.csv` and
`finalisation.csv`; this file. Unchanged: the product, every fixture and oracle file, and
`tests/test-control-plane.R`.

## Claims

`tools/generate-claims-index.R` (run from outside the worktree) runs clean; `tests/claims-index.md`
regenerated. New under "# Round 3": LCL-2000, 2001, 2002, 2003, and the restored LCL-0027 and
LCL-0159 (fast, source `contracts.md#contract-config-policies`). Scopes edited: LCL-1720,
LCL-0158, LCL-0956, LCL-0169, LCL-0278, LCL-0521, LCL-0504 (each a split or the removal of an
integrator-added clause; every removed clause is declared by a new or restored claim, or is a
narrowing the maintainer accepted). Profiles: to fast LCL-0945, 1600, 1078, 0299, 0286, 1807, 1808;
to review LCL-1937.

## Tests

`testthat::test_file(..., package = "ledgr", load_package = "installed")` against `cut29-lib`,
from outside the worktree, one R process at a time, debug 0 then 1 (log:
`C:/Users/maxth/ledgr-wt/l98-out/round3/tests_a.log`).

| File | Blocks | Debug 0 | Debug 1 |
| --- | ---: | --- | --- |
| test-fold-pulse-seeds.R | 29 | pass, 87.4 s | pass, 90.7 s |
| test-verification-store-and-codebase-gates.R | 4 | pass, 5.1 s | pass, 5.1 s |
| test-context-strict-features.R | 14 | pass, 25.1 s | pass, 25.1 s |
| test-strategy-reproducibility.R | 8 | 1 failure (below), 2.9 s | 1 failure, 3.1 s |
| test-fold-accounting.R | 18 | pass, 10.9 s | pass, 10.8 s |
| test-snapshot-identity.R (LTB-0256 skipped) | 13 | pass, 57.8 s | pass, 58.2 s |
| test-snapshot-point-in-time-facts.R | 17 | pass, 39.3 s | pass, 39.4 s |
| test-availability-facts.R | 8 | pass, 2.8 s | pass, 2.8 s |
| test-snapshot-open-and-trust.R | 10 | pass, 10.6 s | pass, 10.7 s |
| test-context-indicator-computation.R | 16 | pass, 42.7 s | pass, 42.8 s |
| test-current-records.R | 3 | pass, 3.2 s | pass, 3.2 s |
| test-history-continuity.R | 1 | pass, 0.6 s | pass, 0.6 s |
| test-execution-event-staging.R | 8 | pass, 5.8 s | pass, 5.9 s |
| test-verification-release-gates.R | 8 | pass, 4.4 s | pass, 4.6 s |
| test-availability-validators.R | 3 | pass, 0.8 s | pass, 0.8 s |
| test-fold-corporate-actions.R | 29 | pass, 115.3 s | pass, 115.6 s |
| test-fold-carrier.R | 34 | pass, 68.3 s | pass, 64.4 s |
| test-fold-context.R | 37 | pass, 42.0 s | pass, 40.5 s |
| test-fold-availability.R | 42 | pass, 95.3 s | pass, 97.6 s |
| test-fold-finalisation.R | 40 | pass, 150.5 s | pass, 162.5 s |
| test-fold-preparation.R | 31 | pass, 122.6 s | pass, 119.4 s |

Whole-file times include review blocks and were taken on a shared host.

- Skipped: LTB-0256 in `test-snapshot-identity.R` ("serialized research objects start cold in a
  fresh worker"), whose child probe calls `pkgload::load_all`. The other 13 blocks ran one at a
  time through `test_file(desc = ...)`. `test-json-durable-bytes.R` was not changed and not run.
- The one failure is the known R3-7 case that D3 routes to the product cleanup cut. In a fresh
  process, "preflight certifies self-contained strategies ... loading nothing" in
  `test-strategy-reproducibility.R` fails because `ledgr_strategy_preflight()` loads the `tools`
  namespace on its first call. No test change; it failed the same way before this round.
- Fast blocks changed this round (debug 0): LTB-1078 0.91 s; LTB-0287 0.80 s and LTB-1106 0.36 s
  (were 0.63 s and 0.30 s). Added to fast by decision: LTB-0945 (about 2 s) and LTB-0331 (about
  1 s). Each under 0.2 s: LTB-0305, LTB-0288, LTB-1807, LTB-1808 and LTB-2003. Also added: LTB-2002
  (one small snapshot, about 0.3 s), LTB-2001, and LTB-0032 and LTB-0159 (split out of LTB-0158,
  which took 0.89 s in all before the split). Removed from fast: LTB-1937 and LTB-1720 (D2). The
  integrator re-times the suite.

## Fault preview

`dev/test_cut/fault_run.R` (`--lib=cut29-lib --commit=126e4196`) ran each fault at its registered
debug and bound. It used trimmed copies of the changed files, keeping every top-level helper and
only the changed blocks (`C:/Users/maxth/ledgr-wt/l98-out/round3/pv2` and `pv3`; outputs in
`preview/` and `preview3/`). Clean runs pass at debug 0 and 1 and at bound 8.

| Block | Faults run | Detected (by assertion or the registered signal) |
| --- | --- | --- |
| LTB-1078 | resolved_price_ignored, resolved_fees_ignored, cost_columns_short, batch_fault, drop_hold, fault_before_append, sizing_skip_recorded, targets_wrong_refusal | resolved_price_ignored and resolved_fees_ignored (its declared faults), cost_columns_short |
| LTB-0034, LTB-0499 | batch_fault, drop_hold, fault_before_append, sizing_skip_recorded, targets_wrong_refusal | all five, in each block |
| LTB-0074 (helper change) | batch_fault, context_lost_at_growth, drop_hold, fault_before_append, feat_value_perturbed, marks_from_close, reused_lookup, targets_wrong_refusal | all eight |
| LTB-0322 (helper change) | targets_wrong_refusal | yes |
| LTB-0956 | batch_fault, control_unrelated, cost_columns_short, fault_before_append, sizing_skip_recorded, targets_wrong_refusal | all six |
| LTB-0287, LTB-1106, LTB-0531, LTB-2002, LTB-1189, LTB-0276 | the faults in their ledger rows | none; their rows recorded no detection before this round either |
| LTB-0158, LTB-0032, LTB-0159, LTB-0249, LTB-1448, LTB-1710, LTB-0513, LTB-2003, LTB-2001 | clean only (no faults listed) | clean passes |

Losses (LTB-1078):
- It no longer detects batch_fault, drop_hold and fault_before_append, durable-path faults that
  its durable run used to reach.
- Under sizing_skip_recorded and targets_wrong_refusal it still fails, but with a probe error (the
  sweep records the failed candidate) rather than the registered signal.

None of these five is a declared fault of LTB-1078. All five are detected in the fast lane of the
same file by LTB-0572 (F2 preview), and also by LTB-0002, 0019, 0023, 0573, 0574 and others.

Not previewed:
- Profile-only changes: LTB-0945, 0331, 0305, 0288, 1807, 1808, 1720 and 1937.
- The option-key rename: identifiers only, and the frozen reference files pass whole.
- The run and snapshot ID renames in LTB-1400. LTB-0499's ID renames were previewed above.

## For the integrator

- A stray empty file `C:/Users/maxth/ledgr-wt/l98-out/review/LCL-0252` (16 bytes, a shell
  redirect of mine): delete it; it is outside the worktree.
- `block_owners.csv` has no rows for LTB-2001 (F1), LTB-2002 (F3) and LTB-2003 (N3).
- `helper-indicator-history.R` now holds the only copy of the history-substrate helpers, and it
  still carries history words: the snapshot hash "ws43" and a "Cut 22 decision 4" comment. I did
  not rename them, because the hash string is part of the substrate input of every block that
  uses it.
- For the fault-harness copies, `tests/test-control-plane.R` and `vignettes/` had to sit beside
  the trimmed test directory (copied into `l98-out/round3`), and LTB-0074 also needs
  `LEDGR_TEST_SOURCE_ROOT`.
