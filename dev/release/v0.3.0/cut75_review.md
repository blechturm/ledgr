# Cut 75 (lint cleanup): independent review

Role: record · 2027-01-01, 04:19
Subject: `ac9083936..839487d2f` (`e16e36adb` LDG-3475, `c5495908b` LDG-3476,
`839487d2f` the brace pair of the forty-ninth message). Reviewer: a fresh
Codex session (Astra, high) that did not write the change. Its report follows
unchanged. Merged into `integration/v0.3.0` at `ebc9cb24a`.

---

**PASS** — Cut 75, WS139, `ac9083936..839487d2f`. No blocking findings. The only durable identity movement is the authorized feature-engine version.

### Six checks

| Check | Result | Independent evidence |
|---|---|---|
| 1. Mechanical equivalence | PASS | All 85 commit/file comparisons passed. Identical normalized expression trees, comments and literals. Verified 185 layout fixes, 133 semicolons, 65 function bodies, 35 branch pairs and the separately authorized import-block removal. Read the entire `R/` diff. |
| 2. Semantics and readers | PASS | Compared 2,249 installed namespace functions. Of 171 engine-bound functions, only the authorized TTR helper changed. No additional reachable semantic change found. |
| 3. Tests | PASS | All 5,276 `expect_` calls across 42 distinct test files retain count and order per file. No changed economic assertion, fixture meaning or pinned identity. |
| 4. Installed identities | PASS | Independent UTF-8 runs on both specified builds, two snapshots, eight committed runs, three sweep candidates, promotion and three walk-forward folds. Compared all 46 tables per store, 74 fills, 186 equity rows and 74 ledger events. |
| 5. Cross-build behavior | PASS | Old prepared features refused with `ledgr_precomputed_engine_mismatch`. Old snapshots verified. Runs, saved sweep, promotion and walk-forward reopened unchanged, subject to the derived-key observation below. |
| 6. Scope | PASS | Exactly three commits, 74 distinct modified files, exclusively existing R source and test files. No additions, deletions, configuration changes or suppression comments. |

### Moved identities

| Identity | Before → after |
|---|---|
| `ledgr_feature_engine_version()` | `feeb7db59739d7d56ecc00c227252aa9e586b8f60747d170beae0a348b3bef00` → `26290fb945f8b745d297d6751c660a6fd8cd13d97c52c0020bbfeb406a3c23b2` |
| Prepared features, projection, saved sweep and candidate reproduction keys | Same engine-version movement propagated into each applicable field. |
| Local worker bootstrap | DESCRIPTION, `.rdb`, `.rdx` and DLL digests changed between installations. Each matched its own build across fresh loads. These are local build evidence. |

Replacing only `ledgr_feature_adapter_ttr_candidates` in the engine calculation reproduced both exact digests on both installations. Snapshot hashes with and without facts, strategy sources and identities, configuration hashes, run bindings, feature-set hashes, TTR and custom fingerprints, candidate keys, session IDs and financial outputs remained equal.

### Findings

- **Non-blocking — derived walk-forward key.** `R/walk-forward-inspection.R:337` supplies the current engine version when extracting a candidate from an old session. Its reproduction key therefore reports the new engine. The persisted session and selected candidate keys remain unchanged. An old saved sweep retains its original engine. Record this distinction in the qualification evidence. No product patch required.
- **Non-blocking — authors’ evidence coverage.** I verified all 504 CSV comparisons against their RDS values, with 503 equal and one moved. `identity.R` exercises the claimed projections, including plain, composed and signal strategies. It does not compare complete promotion records, reopened committed runs or derived walk-forward reproduction keys. My independent comparison covers those gaps.
- The model-formula callback at `test-strategy-reproducibility.R:918` before the second commit acquires different transient preparation source. I verified identical preflight and coefficients. This fixture neither persists nor hashes that source. No pinned expectation depends on it.

### Reader inventory

All 41 edited package functions reach local worker file hashing. Below, names omit the `ledgr_` prefix. Only the TTR helper reaches a durable reader of its own changed body.

- **Engine body reader** — `feature_adapter_ttr_candidates`.
- **Canonical deparse unchanged** — `civil_view`, `strategy_resolve`, `strategy_prepare_definition`.
- **Display only** — `print.ledgr_backtest`, `print.ledgr_run_completion`, `print.ledgr_promotion_context`, `print.ledgr_pulse_context`, `print.ledgr_extracted_strategy`.
- **Data and snapshot values** — `facts_sessions_qlcal`, `source_dictionary`, `check_families`, `stored_facts_check`, `native_empty`, `observation_partition`, `snapshot_from_df`.
- **Run and promotion values** — `parameter_restore`, `promotion_read_members`, `validate_test_selection`, `run_assumption_flags_many`, `run_fold_impl`, `run_metric_context_from_row`, `run_registration`, `run_schedule_read`.
- **Strategy readers inspect supplied definitions** — `strategy_compose`, `strategy_lookup`, `strategy_parse_definition`, `strategy_scope`, `strategy_verify_record`.
- **Sweep and selection values** — `sweep_filter_validate_sweep`, `read_sweep_inputs`, `sweep_reconstruct`, `sweep_returns_panel`, `sweep_returns_resolve`, `sweep_review_impl`, `check_review_selection`, `candidate_cost_identity`, `candidate_risk_identity`, `candidate_validate_seed_rule`, `walk_forward_grid_check`, `walk_forward_verify_header`.

### Notes

- Visibility, call frames, `sys.call()`, `match.call()`, `substitute()`, `missing()` and `on.exit()` retain their relevant semantics. Source locations move. No matched condition call, stored message or hashed source depends on those locations. Sampled refusal classes, messages and calls matched.
- All listed exclusions are justified. Snapshot creation and sealing, run creation, provenance creation, sweep creation, session creation, promotion and telemetry update timestamps are wall-clock metadata. Elapsed seconds measure execution time. Snapshot, configuration, source-database and installed-library paths are local locators. `runs.snapshot_locator` was NULL in both embedded stores. The ephemeral sweep ID depends on PID, counter and time.
- The independent comparison additionally found `ledgr_schema_metadata.updated_at_utc` and the walk-forward database locator differ as expected. All economic timestamps and deterministic IDs were retained.
- I did not run the whole suite, package checks, full lint recount, full debug comparison or concurrent workers. Those remain combined qualification gates under `contract-verification-release-gates`. The checkout was unchanged.
