# N5 response, review round 1

- N5-1 — fixed: fast `LTB-0180` again declares `LCL-0180`; the durable arm uses its original `LTB-0406`/`LCL-0396` in review (`test-promotion-selection-status.R`; ledger rows selection-visibility:434 and history-policy-disclosure:3).
- N5-2 — stopped in part: both disclosure blocks and claims now use `contract-availability-disclosure`, listed in the header; `LTB-1852` has no truthful replacement anchor because contracts.md contains no temp-store path/cleanup rule. Its ledger row records that limit.
- N5-3 — fixed: `LTB-1876` queries raw session `meta_json`, fold rows and score windows before reopening; ledger orchestrator:507 names those actual assertions (`test-execution-walk-forward-folds.R`).
- N5-4 — fixed: ledger rows for LTB-1849/parity:249 explain the failed branch/candidate extension; roundtrip:214 explains restoring schema 2 to isolate missing-risk-column validation after the independent schema-1 refusal.
- N5-5 — stopped in part: the four orphan comments, dangling compiled-kernel comment, merge indentation and duplicate helper definitions are fixed; the remaining three `ws42_*` calls require renaming shared definitions in an unowned helper file (see below).
- N5-6 — fixed: all 51 review/heavy markers have individual, true reasons; all seven headers describe their actual oracle inventory and existing neighbours. Reasons remain on inherited markers as fix-brief decision 8 requires.
- N5-7 — stopped at the measured budget: the accepted one-pattern-plus-zero-counter sweep gate is applied, but final fast time is 7.55/7.52 s against 3 s. No rule or fast detector was dropped to meet the clock; the maintainer decides the overrun.
- N5-8 — fixed: `LTB-0025` declares original `LCL-0021` in its accepted review profile; `LTB-0180` declares original fast `LCL-0180`. Ledger ends are declared, not absorbed; redundant replacement claims are removed.

Binding decision 4 also exposed an unsampled fast-to-heavy merge: the original pure seed assertions now run fast as `LTB-1878`/`LCL-1878` in `test-promotion-candidate-evidence.R`; the two-sweep witness stays heavy. Its ledger row (`test-rng.R:1`) records the override without changing assertions.

All seven changed files pass installed-build checks with debug off/on: 80 passing blocks in each setting. The final candidate-file split was rechecked in both settings. Claims-index generation and `git diff --check` pass. The focused preview detects nine of ten selected conditions; the known local `reused_lookup` miss remains covered by unchanged N5 witnesses. Combined preview: 19 faults, 21/21 conditions. Details and final timings are in `reports/N5.md`; raw records and the verbatim-excerpt manifest are under `C:/Users/maxth/ledgr-wt/l98-out/N5`.

## For the integrator

- Supply/choose an operative rule for the accepted `ledgr_temp_store()` block, or obtain its disposition; N5 cannot invent a contracts.md guarantee. `LTB-1852`/`LCL-1852` retain the unresolved anchor pending that decision.
- Rename `ws42_history_fixture` and `ws42_dense_snapshot` in `tests/testthat/helper-history-fixtures.R:7,163` and coordinate their callers across bundles, including the three calls in N5's `LTB-0406`. Editing this shared helper is prohibited by the fix brief; adding duplicate fixtures or concealing its names would not resolve the shared ownership issue.
- Decide the 7.55/7.52 s fast budget exception. The earlier normalization-counter and generated-ID pin-refusal decisions remain documented in the report.
- Regenerate `tests/claims-index.md` after integration; the checked generated view was saved in scratch, leaving the shared checkout view unchanged. F4 findings are left to F4's owner. No commit was made.

## Narrowing table

| Claim | Clause lost | Proposed narrowing |
| --- | --- | --- |
| None | None | Fast plan/seed coverage is restored; the remaining absorption preserves its old scope and assertion. |
