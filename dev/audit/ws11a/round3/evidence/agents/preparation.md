# Preparation-state probe for `ledgr_run_preparation()` (WS11a, Section 3.6)

Build: worktree `<repo>` at f7ec41ef, installed in
`<scratch>/lib` (ledgr 0.3.0, TTR 0.24.4, duckdb 2.0.1, R 4.6.1).
Nothing in the worktree was edited. Stores and outputs are under `<scratch>/prep/`.

## Answer

**Do run status and the stored config separate the three answers on every route? No.**
They fail on one route: **FAILED status, declared definitions, zero `run_features` rows.**
Three legitimate routes produce this state:

- the run never got to preparation;
- preparation ran in memory but the run failed before the attempt transaction;
- a retry under the same run id failed in preparation and cleared the earlier attempt's rows.

A FAILED run whose rows were deleted looks identical (observed on a damaged copy).
Following Section 3.6, FAILED + declared + zero rows has to be reported as **unavailable**.
Integrity refusal can be stated safely only for DONE and INCOMPLETE runs.
CREATED and RUNNING runs are separable by code order (see below).
No stored marker is needed unless the maintainer wants integrity refusal on FAILED runs.
That would be new storage and is the maintainer's decision.

## State matrix (observed)

Declared = `length(ledgr_run_info(s, id)$config$features$defs)`. Rows = `count(*)` from `run_features` (DBI, read-only copy).

| Run case | Status | Declared | Rows | Answer | Evidence used |
|---|---|---|---|---|---|
| a_done_nofeat | DONE | 0 | 0 | empty | status, config `features$enabled = FALSE` |
| d_failed_fold_nofeat (stop at pulse) | FAILED | 0 | 0 | empty | same |
| f3_failed_sched_nofeat | FAILED | 0 | 0 | empty | same |
| e_incomplete_nofeat | INCOMPLETE | 0 | 0 | empty | same |
| b_done_feat (sma_3 + custom) | DONE | 2 | 2 | rows | rows join defs by id |
| c_done_ttr (TTR SMA + BBands up) | DONE | 2 | 2 | rows | same |
| b2_done_sessions_feat (declared sessions) | DONE | 2 | 2 | rows | same |
| h_promoted_feat (sweep, candidate, promote) | DONE | 2 | 2 | rows | same |
| wf_..._fold_1 / fold_2 (walk-forward test runs) | DONE | 2 | 2 | rows | same |
| i_param_map (`ledgr_param("n")`, n=2) | DONE | 2 | 2 | rows | defs are concrete (`sma_2`), alias_map in config |
| i_promoted_param (feature grid, n=4) | DONE | 2 | 2 | rows | defs concrete (`sma_4`) |
| e_incomplete_feat (valuation stop) | INCOMPLETE | 1 | 1 | rows | same |
| d_failed_fold_feat (stop at pulse 8; retried, failed again) | FAILED | 2 | 2 | rows | rows exist |
| f4_failed_first_feat (stop at pulse 1) | FAILED | 2 | 2 | rows | rows exist |
| f1_failed_prep_ind (indicator `stop()`) | FAILED | 2 | 0 | **unavailable** | cannot tell apart from damage |
| f2_failed_sched_feat (schedule date out of range) | FAILED | 1 | 0 | **unavailable** | features computed, failed before the attempt transaction |
| j_retry_prep (attempt 1 had 1 row; retry failed in prep) | FAILED | 1 | 0 | **unavailable** | earlier rows legitimately cleared |
| g_crash_prep (`quit()` in indicator) | CREATED | 2 | 0 | unavailable | CREATED: rows not written yet |
| g_crash_fold (`quit()` in strategy, pulse 8) | RUNNING | 1 | 1 | rows (non-terminal) | RUNNING is written after the rows commit |
| *damaged copy:* b_done_feat rows deleted | DONE | 2 | 0 | integrity | `ledgr_run_info`/`ledgr_run_open` already abort `ledgr_invalid_run` |
| *damaged:* e_incomplete_feat rows deleted | INCOMPLETE | 1 | 0 | integrity | same refusal |
| *damaged:* ghost row on a_done_nofeat | DONE | 0 | 1 | integrity | same refusal |
| *damaged:* d_failed_fold_feat rows deleted | FAILED | 2 | 0 | **indistinguishable** from f1/f2/j | `ledgr_run_info` returns normally |

The schema admits run statuses `CREATED, RUNNING, DONE, INCOMPLETE, FAILED` (`R/db-schema-current.R:71-72`). All five were produced.
There is no preparation-related column on `runs` (its 27 columns were listed; none applies).

### Why each status behaves this way (code, `R/backtest-runner.R`)

- Registration inserts `CREATED` (`R/run-registration.R:169`).
- Features are computed at 534-546.
- Next come the schedule compile, strategy load, risk compile and corporate-action plan (569-628).
- Only then does `ledgr_run_restart_nonterminal` write the rows, in one transaction with the opening postings (632-641; `R/run-resume.R:47-56`).
- `record_run_status("RUNNING")` follows at 647.

So:

- **CREATED** means the rows were never committed.
  - Inferred: a hard crash between the commit and line 647 would leave CREATED *with* rows. That is a narrow window and was not reproduced. The reader should return rows if present.
- **RUNNING** means the rows were committed.
  - Inferred: a retry of a RUNNING orphan clears its rows in an `on.exit` (489-495) before the exit guard writes FAILED (290-316). A hard crash between those two steps would leave RUNNING with zero rows. Not reproduced. Treat RUNNING + declared + zero rows as unavailable, not integrity.
- **FAILED** is written by the exit guard or `abort_run` from any point after registration. So it says nothing about whether the rows were written.
  - A retry clears earlier rows on a pre-preparation refusal (observed, j_retry_prep).
- **DONE/INCOMPLETE** come only after the fold. Missing or extra rows are damage.
  - `ledgr_run_check_fields` (`R/run-record.R:101-122`) already refuses with class `ledgr_invalid_run`, message "Stored preparation fields disagree with the run definition.".

Other evidence checked and rejected as a discriminator:

- `run_telemetry.status` happened to be FAILED for the fold failures (d, f4) and NA for f1/f2/j.
  - But `abort_run` (`R/output-handler.R:534-537`) writes FAILED telemetry on the pre-preparation snapshot-coverage guard (`R/backtest-runner.R:414-422`). Inferred from code; no public route reached it.
  - It is also outside "status + config".
- `error_msg` is free text.
- `run_diagnostic_coverage` is written at registration too (`R/diagnostic-codec.R:8-13`).
- Ledger events exist only when there are opening positions.

## Column availability (feature-rich runs b_done_feat, c_done_ttr, b2_done_sessions_feat, i_param_map)

| Column | Where stored | Public today | Notes |
|---|---|---|---|
| feature_id | `run_features.feature_id`; config def `id` | `ledgr_run_info()$config$features$defs[[i]]$id` | concrete after `feature_params`; alias to id in `config$alias_map` |
| kind | `run_features.kind` only (`native` / `verified_adapter` / `custom`) | no | the config def has no `source` field |
| provider / implementation | kind; TTR def `params$ttr_fn` (`"SMA"`, `"BBands"`) | params via run_info | built-in identity only from id/params; custom fn body is not in the def (fingerprint only) |
| version evidence | TTR def `params$ttr_version` (`"0.24.4"`, at construction); `versions` run record (`dependency_versions$TTR`); `run_provenance.ledgr_version` | `ledgr_run_info()$dependency_versions` | **TTR version is recorded for every run, including no-feature runs** (see surprises). No per-run feature-engine version was found in the config |
| resolved parameters | def `params`, `params_hash`; config `feature_params` | run_info, `bt$config` | observed `list(n = 3L)`, `list(note = "user")`, TTR `args/input/output` |
| selected output | TTR def `params$output` (`"up"`, `"dn"`; NULL for vector) | run_info | none for built-in/custom |
| period / requires_bars | def `requires_bars` | run_info | |
| readiness / stable_after | def `stable_after` | run_info | |
| fingerprint | def `fingerprint`; set hash in `runs.feature_set_hash` | run_info | |
| history_class | `run_features.history_class` (all routes); def only under declared sessions | def only under sessions | **bar-native defs lack it**, so `run_features` is its only stored home there |
| required_fields | `run_features.required_fields` (ordered VARCHAR[]); def `required_fields` | def via run_info | cross-checked by `ledgr_run_check_fields` |
| input_carry | `run_features.input_carry`; def only under declared sessions | def only under sessions | e.g. BBands `excluded`, SMA `eligible` |
| tolerance, gap_contract | def only, declared sessions only | run_info | not in `run_features` |

**Custom claim vs attested.**

- For `kind = custom`, `history_class` and `required_fields` are user declarations on `ledgr_indicator()`.
  - Observed: hl_range_2 declared `bounded` and `high|low`; both were stored as given. Its `input_carry = eligible` came from defaults, not from a declaration.
  - Any provider-like `params` (`note = "user"`) are unverified claims.
- For `native` and `verified_adapter`, these values come from the package catalogue.
  - Registered TTR forms refuse contradicting `history_class`, `tolerance` or `input_carry` (`R/indicator-ttr.R:273-302`).
- Only `run_features.kind` records which case applies. The config does not.

## Copy test (no-TTR library, `prep/nottr.R`, output `prep/read_nottr.txt`)

Setup: `R_LIBS=R_LIBS_USER=<scratch>/lib-nottr`, on a `file.copy` of `probe.duckdb`.

- `find.package("TTR")` found nothing.
- Calls: `ledgr_snapshot_open(copy, sid, verify = TRUE)`, then `ledgr_run_info()`, `ledgr_run_open()`, `bt$config` and `ledgr_results(bt, "equity")`.
- All succeeded for c_done_ttr, b2_done_sessions_feat, b_done_feat and f1_failed_prep_ind (run_info only).
- `"TTR" %in% loadedNamespaces()` was FALSE and the md5 was unchanged.
- With the full library, `prep/read.R` also left TTR unloaded and both copies' md5 unchanged.

Reachable on the copy without TTR:

- Through the public API: definitions (id, params incl. `ttr_fn/output/ttr_version`, requires_bars, stable_after, required_fields, fingerprint; plus history_class/input_carry/tolerance under sessions), `dependency_versions`, status, feature_set_hash.
- Through direct DBI only: `kind`, and `history_class`/`input_carry` for bar-native runs, i.e. every `run_features` column except feature_id and required_fields, which the config duplicates. No public reader for `run_features` exists today. The table is read only by `ledgr_run_check_fields`.

## Public calls used

`ledgr_snapshot_from_df(db_path=, snapshot_id=, facts=, price_basis=)`, `ledgr_facts_sessions`, `ledgr_facts`,
`ledgr_indicator`, `ledgr_ind_sma`, `ledgr_ind_ttr`, `ledgr_feature_map`, `ledgr_param`, `ledgr_experiment`
(`features`, `schedule = ledgr_schedule_dates()`, `valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse")`),
`ledgr_run(run_id=, feature_params=)`, `ledgr_sweep`, `ledgr_strategy_grid`, `ledgr_grid_named`, `ledgr_candidate`,
`ledgr_promote`, `ledgr_folds_rolling`, `ledgr_walk_forward(..., ledgr_rule_argmax("annualized_return"))`,
`ledgr_snapshot_open(verify = TRUE)`, `ledgr_run_list`, `ledgr_run_info`, `ledgr_run_open`, `ledgr_results`.
Damage was applied only to a writable copy (`prep/damage.R`).

## Surprises and defects

1. **TTR version in provenance does not mean TTR was used.**
   - `ledgr_dependency_versions()` (`R/strategy-provenance.R:35-50`) calls `requireNamespace()` on every adapter backend at registration.
   - So every run records `TTR = "0.24.4"`; observed on a_done_nofeat.
   - Inferred: any run loads the TTR namespace when TTR is installed.
   - For use-specific version evidence, the reader should rely on `kind = verified_adapter` plus def `params$ttr_version`.
2. **Bar-native config defs carry no history_class, input_carry or kind.**
   - The planned "join from stored definition" cannot supply them there; `run_features` is the sole source.
   - Under declared sessions the def duplicates history_class/input_carry.
   - Inferred from `R/run-record.R:101-122`: nothing cross-checks those duplicates against `run_features`. `ledgr_run_check_fields` compares only the id set and required_fields.
3. **The integrity refusal already exists, with class `ledgr_invalid_run`.**
   - `ledgr_run_info()` and `ledgr_run_open()` run it for DONE/INCOMPLETE.
   - For FAILED runs `ledgr_run_info()` skips it and returns normally.
   - The new reader can reuse `ledgr_run_check_fields` for the terminal-integrity answer.
4. **f2 route.** A schedule date outside the session range passes `ledgr_experiment()`. It fails inside `ledgr_run()` *after* feature computation and leaves a FAILED row with no preparation rows.
   - By contrast, a schedule on a bar-native experiment is refused at construction (`ledgr_schedule_sessions_required`), with no run row.
   - Not a defect, but it is the clearest "prepared but not recorded" route.
5. A walk-forward with `ledgr_rule_argmax("total_return")` is refused because the metric is `cumulative`. This was expected; `annualized_return` was used instead.

## Scripts and outputs (all under `<scratch>/prep/`)

| File | Purpose |
|---|---|
| `make.R`, `make2.R`, `make3.R`, `make4.R` | build `probe.duckdb` (cases a-f, h, i, j); `make4_out.txt` |
| `crash.R <db> prep / fold` | hard `quit()` routes into `crash.duckdb` (CREATED, RUNNING) |
| `read.R <db> <snapshot ids>` | DBI read-only on copy A plus public API on copy B, md5 checks; `read_probe_final.txt`, `read_crash.txt` |
| `nottr.R <db>` | no-TTR copy test; `read_nottr.txt` |
| `damage.R <db>` | integrity witness on a writable copy; `read_damage.txt` |
