# What the parity answer left owed

Preparation 15, 2026-12-29. Compared installed build: `40343f75`; pin: `7f65733f`. No parity disposition is made. The unchanged digest condition applies.

| Item | Status | Result |
| --- | --- | --- |
| 1: recovery after durable completion | not done | The recorded fault replaces private `ledgr_run_finalize()`. No exported argument/callback injects a fault there. A caller-scoped strategy failure precedes completion and is not a cover. No private hook or stored-table mutation was used; the recorded attempts remain uncompared. |
| 1: two-fold walk-forward selection | constructor check done; port stopped | Both exported list makers execute, but neither can reproduce either recorded fold: each requires a 24-hour train/test gap while the makers produce one second. Single `ledgr_fold()` objects reproduce the timestamps; the explicit list constructor is unexported. Recorded test spans are three and five days. No substitute windows or selection results compared. |
| 2: K85 | done | Six original closures evaluated on the pin; all 60 outcome digests match before capture. All 64 captured entries compare against the six added records, repeated over effective candidates: 127/127 typed values identical, including names and NULLs. Added params and changed identities remain port effects. |
| 3: K77 | done | Both seed formulas evaluated on every effective record of all 44 differing paths: 81 records per arm, 324 formula evaluations, 162/162 own-rule seed matches. Current captures are included. |
| 4: K54 | not done across all 23 paths | All 54 current ledger references regenerate and join to economic facts. Four pin references in two wholly reproduced workloads regenerate; their economic-fact multisets compare equal. Fifty pin references across 21 workloads are withheld by the whole-outcome digest gate. |
| 5: internal workloads | done | All 63 reviewed: 0 covered, 17 partly covered, 46 uncovered. Each partial cover names the public behavior, ported workload, compared table/columns and evidence. Every row states what remains uncovered. No internal recipe is called ported. |
| 6: full actual two-worker traces | unavailable-reader statement done; traces not compared | For all five workloads, no exported reader returns the worker's full ledger/events, all fills/open FIFO lots, cash/position equity decomposition or all-pulse decision/risk/sizing/valuation diagnostics with marks/holdings. Sweep readers expose retained net equity/returns, closed trades and selected diagnostic rows. The pin's expanded traces are separate committed witnesses too. |

K54's 23 pin reruns compare 388 outcome tables: 367 digests match. The 21 differing tables are `run/runs`; only `config_json` differs, solely in `db_path` and `data.snapshot_db_path`. Every other table and field compares equal. No economic-fact input is missing. Original absolute locators and their config bytes would need recreation; they were not recreated outside the required scratch setup. No exclusion or fact capture from these 21 reruns is credited. These 50 fact references are distinct from the earlier 50 overflow identity occurrences.

Evidence is under `E:/ledgr-tmp/pin-port-all/prep15/`:

- `paths-final/fold_constructor_checks.csv`, `paths-final/fold_invariants.csv`, `paths-final/recovery_scope.csv`.
- `captures/table_digests.csv`, `captures/original_captures.csv`; `records/capture_checks.csv`, `records/seed_checks.csv`.
- `facts-old-diagnosis/table_digests.csv`, `facts-old-diagnosis/digest_differences.csv`; `facts-new/fixture_status.csv`; `fact-joins-final/fact_id_joins.csv`, `fact-joins-final/fact_path_checks.csv`.
- `surfaces/worker_trace_scope.csv`, `surfaces/reader_signatures.csv`, exported reader definitions and retention formals.
- `verification/evidence_summary.csv`: counts reconciled; serialized captures scanned for personal locators.
- Checkout mapping: [internal_workload_map.csv](internal_workload_map.csv). The table records the same totals and remaining obligations.

Scripts have usage lines; run one R parent at a time, in this order, with fresh output directories:

1. `pin_owed_paths.R`: installed current library, recorded outcomes, fresh `paths` output.
2. `pin_owed_captures.R`: pin library, recording recipes, outcomes, fresh `captures`, `feasibility`, the six workload names in the table's K85 row.
3. `pin_owed_records.R`: current library, checkout, preparation-6 capture directory, pin-captures directory, fresh `records` output.
4. `pin_owed_facts.R`: separate old/new sessions; library, checkout, recording recipes, outcomes, fresh output, `old`/`new`. The old mode performs the full digest gate and diagnosis before releasing any facts.
5. Reuse `pin_port_capture.R` with the 23 names in K54's original `which` field for fresh public current endpoints; reuse `pin_port_redact.R` on that new directory. `pin_owed_fact_joins.R` takes checkout, those endpoints, old/new facts and fresh join output.
6. `python -B pin_owed_map.py <checkout> <fresh-output.csv>` regenerates and validates the mapping against the unchanged saved column comparisons.
7. `pin_owed_surfaces.R`: current library and fresh `surfaces` output; inspects exported reader definitions without another candidate execution.
8. `pin_owed_verify.R`: checkout, preparation-15 output directory and fresh verification output; reconciles counts and scans RDS captures. `pin_owed_verify_paths.py <own-prep15-output>` scans the remaining text/binary outputs (132 files, no personal locators found).

Recording recipes reuse the preparation-11 extraction of recording commit `e3751521`; `pin_capture_priority_extract.py` can extract them to fresh scratch. Pin source/library/outcomes were read-only. Current package calls use exports; no strategy-admission workaround, product/test/design change, branch, git-configuration change, commit or push was made. Earlier result files except `maintainer_table.md` are untouched. The modified `night/codex_task_prep_9.md` seen during this run was not edited by this task.

Remaining work is exactly the two public paths, K54's 21 digest-blocked pin workloads, full actual worker traces, all named internal assertions left uncovered by the map, the previously counted omitted stored values, the earlier withheld overflow identities and the separate joint Cut 64 comparison. No unperformed comparison is called equal.
