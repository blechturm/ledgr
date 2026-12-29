# Parity against the pin outcomes: where every workload and every difference stands

Role: maintainer evidence table, preparation 13, 2026-12-29. Compared build: `40343f75` (`lib-40343f75`); pin outcomes: `7f65733f`. Earlier result files remain historical evidence. This revision replaces their bound classification and restart comparison; it makes no disposition. The joint Cut 64 comparison remains owed.

## 1. The 235 recorded workloads

| Workloads | State | Record |
| ---: | --- | --- |
| 5 | Crossover reruns on 40343f75: 480 shared-column comparisons equal. Ten raw table types per workload (50 table instances) omitted; 30 old-only and 30 current-only column instances stay outside equality. | [rerun](E:/ledgr-tmp/pin-port-all/prep13/crossover/pin_port_40343f75.csv) |
| 155 | Public ports compared. The original two difference-free workloads were refusal paths. The two restart successes now compare too; the 118-kind taxonomy below retains its original IDs rather than silently recounting a new taxonomy. | `pin_port_all_40343f75*.csv`; prep13 restart evidence |
| 63 | Engine-internal recipes remain unported. An exhaustive behavior-to-ported-witness mapping has not been completed in this run. The two additional public paths (completion recovery after a durable-completion fault; two-fold walk-forward selection) remain unported and uncompared. | `pin_port_classes.csv`, `pin_port_map.md`; independent check section 8 |
| 10 | Recorded mutable-environment strategies remain unported; admission refuses them. | `pin_port_all_adapters.R`; original port run records |
| 2 | Recorded control retired at the switch; no portable equivalent established. | `pin_port_map.md` |

Both restart recipes now use the helper-workloads.R caller-scoped `withRestarts()` / `findRestart()` marker. Each retains one strategy, empty params, run ID and seed 21 across attempts: first FAILED, second DONE. Completed shared equity (10 rows each), ledger (6 opening / 4 plain), diagnostics (45 each), fills (4 each), trades (1 each) and metrics (9 each) compare equal. First-attempt status and the injected condition compare; failed-attempt raw rows remain unread, not equal. The injection mechanism differs from the recorded option switch. Direct `getOption()` is refused by strategy reproducibility; moving that switch into params changes identity. The authorized marker replaces only the fault trigger.
Restart evidence: [statuses](E:/ledgr-tmp/pin-port-all/prep13/restart/restart_status.csv), [all table/column comparisons](E:/ledgr-tmp/pin-port-all/prep13/restart/restart_comparisons.csv), [shared runner rerun](E:/ledgr-tmp/pin-port-all/prep13/restart-full-port/pin_port_all_40343f75.csv). The common adapters now use this port, without editing recorded recipes or outcomes.
The refusal follows [strategy reproducibility](../../../../inst/design/contracts.md#contract-strategy-reproducibility); same-identity fresh replacement follows [telemetry and recovery](../../../../inst/design/contracts.md#contract-persistence-telemetry-and-recovery); a changed parameter conflicts under [native parameter identity](../../../../inst/design/contracts.md#contract-native-parameter-identity).

## 2. The 118 original kinds of difference

| Kinds | Class and standing | Evidence / limitation |
| ---: | --- | --- |
| 23 | Projection effects remain partly or wholly not compared | Explicit omitted-value counts below; neither a field owner nor a reader refusal establishes equality. |
| 4 | Restart differences closed on compared values: K59-K62 | Fills, trades, metrics and successful-attempt conditions now compare equal. Raw tables and equity P&L columns remain separate omissions. |
| 41 | Owned by a cut; not a blanket equality claim | Earlier named-field/value evidence remains. K78 and K116 are execution-reconciled. K93 now has all ten fingerprint-list replays joined. K54, K77 and K85 still lack the further execution checks named below. |
| 12 | Attributed with evidence | Earlier 10 plus preparation 11's K80/K81 complete structural reconciliation. |
| 36 | **Exact**, every inventoried row reproduced | 14,645 row comparisons from current-side inputs; no credited bound, zero not established within this group. |
| 2 | **Not established**: K79/K82 | Fifty identity occurrences remain withheld by the pin digest condition. |

The arithmetic replay receives only current-side tables, fixture bars and constructor inputs. Opening cash is read from the recipe constants, never either equity output. Input opens and marks are rounded to eight decimals for the pin rule; transformed booking prices round again after fees are calculated. Quantity feedback uses the reconstructed cash/holdings/marks and the authored cap and sizing rules. FIFO readers report gross realization, with fees separate; book realization subtracts fees. All sums and formulas use R arithmetic in their stated order. Equality is literal, including missing values and the full history-reason strings. The public metrics rule withholds annualized fields for an incomplete requested window; sweep metrics retain their native rule. No pin output supplies a replay input; pin keys serve only alignment and pin values serve only comparison.
Cash, position value and equity are independently reconstructed on both arms: the recorded equity and current equity each equal their reconstructed cash plus reconstructed position value on all 1,517 K17 rows. K16 checks 1,520 cash rows; K27 checks 920 position-value rows. The former 324 sizing checks are included in the broader replay. K53's 390 full reason strings are exact, including the 558 numeric history elements previously bounded. This does not claim comparison of omitted equity P&L columns.
Per kind/workload: [pin_exact_replay.csv](pin_exact_replay.csv) (458 groups across 63 affected numeric workloads, a different set from the 63 internal workloads). [Every row, endpoints, replays and result](E:/ledgr-tmp/pin-port-all/prep13/replay/exact_rows.csv); [cash-plus-position reconstructions](E:/ledgr-tmp/pin-port-all/prep13/replay/equity_reconstruction.csv). No fault-sensitive bound remains; its smallest rejected defect is inapplicable. Nonmatches are retained as not established by the script, never assigned a tolerance.

| Kind | Rows | Standing |
| --- | ---: | --- |
| K16 | 1520 | exact |
| K17 | 1517 | exact |
| K22 | 972 | exact |
| K24 | 487 | exact |
| K25 | 486 | exact |
| K27 | 920 | exact |
| K30 | 148 | exact |
| K31 | 148 | exact |
| K33 | 840 | exact |
| K35 | 840 | exact |
| K36 | 840 | exact |
| K37 | 840 | exact |
| K39 | 406 | exact |
| K41 | 406 | exact |
| K42 | 406 | exact |
| K43 | 406 | exact |
| K44 | 146 | exact |
| K45 | 91 | exact |
| K47 | 81 | exact |
| K48 | 405 | exact |
| K49 | 81 | exact |
| K50 | 81 | exact |
| K51 | 53 | exact |
| K52 | 53 | exact |
| K53 | 390 | exact |
| K84 | 39 | exact |
| K86 | 431 | exact |
| K87 | 36 | exact |
| K88 | 36 | exact |
| K89 | 28 | exact |
| K90 | 36 | exact |
| K91 | 36 | exact |
| K92 | 28 | exact |
| K94 | 704 | exact |
| K95 | 704 | exact |
| K114 | 4 | exact |

| Workload | Kinds moved from bound to exact | Rows |
| --- | ---: | ---: |
| dense_cost | 5 | 54 |
| dense_risk_features | 28 | 558 |
| failures | 6 | 84 |
| fe_bar_native | 10 | 772 |
| fe_declared | 8 | 384 |
| final_pulse_trades | 6 | 32 |
| s2_cost_chain | 5 | 1077 |
| s2_cost_spread | 5 | 1077 |
| s2_risk_chain | 18 | 677 |
| s2_risk_long_only | 6 | 76 |
| s2_sizing_adjust | 6 | 106 |
| s2_sizing_batch | 24 | 1767 |
| s2_sizing_combo | 24 | 1885 |
| s2_sizing_notice | 6 | 103 |
| s2_sizing_reasons | 6 | 105 |
| s2_sizing_rebalance | 6 | 133 |
| s2_sizing_risk | 18 | 1493 |
| s2_sizing_stale | 4 | 99 |
| s2_sizing_sweep | 10 | 154 |
| s3_closed_sessions | 4 | 51 |
| s3_exec_bar_missing | 4 | 69 |
| s3_freeze_exit | 4 | 69 |
| s3_freeze_held | 4 | 69 |
| s3_frozen_liquidate | 6 | 73 |
| s3_gap_held | 4 | 69 |
| s3_hist_bar_native | 7 | 198 |
| s3_hist_declared | 7 | 205 |
| s3_hist_offset_bar | 7 | 139 |
| s3_hist_offset_feature | 7 | 129 |
| s3_many_gaps | 4 | 93 |
| s3_missing_sweep | 9 | 94 |
| s3_mixed_transition | 4 | 93 |
| s3_multi_stop | 4 | 36 |
| s3_no_bar_session | 4 | 69 |
| s3_offset_first_stale | 4 | 72 |
| s3_offset_full | 4 | 72 |
| s3_prescoring_gap | 4 | 72 |
| s3_risk_mark_expired | 4 | 39 |
| s3_risk_mark_never | 2 | 6 |
| s3_sched_full | 4 | 69 |
| s3_sched_query | 6 | 78 |
| s3_sched_stale | 4 | 69 |
| s3_sessions_full | 6 | 73 |
| s3_sizing_liquidate_frozen | 4 | 69 |
| s3_sizing_liquidate_stale | 4 | 69 |
| s3_sizing_unpriced | 6 | 114 |
| s3_skip_stop | 4 | 36 |
| s3_skip_stop_first | 4 | 30 |
| s3_stale_reduction | 15 | 662 |
| s3_stop_refuse | 4 | 48 |
| s5_workers_missing | 9 | 94 |
| s5_workers_sizing | 10 | 155 |
| sell_buy_same_pulse | 6 | 40 |
| tight_cash | 6 | 46 |
| witness_backstop | 6 | 65 |
| witness_backstop_kind | 6 | 65 |
| witness_backstop_sweep | 10 | 78 |
| witness_caught_backstop | 6 | 66 |
| witness_caught_backstop_sweep | 10 | 80 |
| witness_caught_rethrow | 6 | 69 |
| witness_caught_rethrow_sweep | 10 | 79 |
| witness_outer_handler | 6 | 70 |
| witness_sweep_workers | 8 | 68 |

Discrete evidence is reused within its compared scope: 46,458 / 2,362 / 9,058 keyed comparisons with 15 / 0 / 0 differences, and 47 candidate table orders. The 15 are the already evidenced dense-risk seed branches; no ranking, selection or promotion was authored by those sweeps. Current priority traces are serial or committed candidate witnesses gated by retained equity and close P&L/time. **Full current two-worker traces have not been compared.** Neither the exact replay nor the old discrete counts closes that gap.

| Former reading-only kind | Standing now |
| --- | --- |
| K78 risk_chain_hash | Reconciled by execution: all 87 candidate columns match each arm's saved dual-rule replay (174 checks), freshly joined. [checks](E:/ledgr-tmp/pin-port-all/prep13/inventory-complete/risk_hash_checks.csv) |
| K116 feature_params | Reconciled: all 87 pairs preserve typed member bytes after root-key ordering; 16 records change root order. [checks](E:/ledgr-tmp/pin-port-all/prep13/inventory-complete/feature_params_checks.csv) |
| K93 feature_fingerprints | Reconciled by execution: all ten lists under both rules, including both dense-risk pin lists. Preparation 11's executed, digest-gated replays were joined back to the actual lists here. [checks](E:/ledgr-tmp/pin-port-all/prep13/inventory-complete/fingerprint_checks.csv) |
| K54 source_fact_id | Not established by complete execution: every old/new ID still needs regeneration and an economic-fact join, across the 23 differing paths. |
| K77 execution_seed | Not established by complete execution: both seed formulas still need evaluation on every effective candidate record in all 44 differing paths, including port captures. The 15 branch witnesses cover only their stated subset. |
| K85 params | Input change identified, equivalence not established: the six added capture records still need comparison against the original closure captures. Root ordering and the earlier 47 pin / 41 current original-grid matches do not supply that check. |

### Recorded values omitted by projections

| Kind | Recorded values now compared or not compared |
| --- | --- |
| K1 | 4,997 realized-P&L values in the original group: **recorded by the pin, not compared**. The two newly readable restart successes add 20 more omitted values of this class. |
| K2 | 4,997 unrealized-P&L values in the original group: **recorded by the pin, not compared**. The restart successes add 20 more. |
| K13 | Original 30 equity rows: 20 restart-success rows compare on shared columns; remaining 10 rows **recorded by the pin, not compared**. Old-only P&L columns remain omitted separately. |
| K14 | Original 28 ledger rows: 10 restart-success rows compare; remaining 18 rows **recorded by the pin, not compared**. |
| K15 | Original 159 diagnostic rows: 90 restart-success rows compare on shared fields; remaining 69 rows **recorded by the pin, not compared**. |
| K59 | All eight recorded restart-success fill rows now compared and equal. |
| K60 | Both recorded restart-success trade rows now compared and equal. |
| K61 | All 18 recorded restart-success metric rows now compared and equal. |
| K96 | failures/run: the same one failed strategy row is **recorded by the pin, not compared** (row-presence/count assertion). |
| K97 | failures/run: the same one failed strategy row is **recorded by the pin, not compared** in `run_id`. |
| K98 | failures/run: the same one failed strategy row is **recorded by the pin, not compared** in `diagnostic_seq`. |
| K99 | failures/run: the same one failed strategy row is **recorded by the pin, not compared** in `ts_utc`. |
| K100 | failures/run: the same one failed strategy row is **recorded by the pin, not compared** in `instrument_id`. |
| K101 | failures/run: the same one failed strategy row is **recorded by the pin, not compared** in `stage`. |
| K102 | failures/run: the same one failed strategy row is **recorded by the pin, not compared** in `outcome`. |
| K103 | failures/run: the same one failed strategy row is **recorded by the pin, not compared** in `reason_code`. |
| K104 | failures/run: the same one failed strategy row is **recorded by the pin, not compared** in `mark_source`. |
| K105 | failures/run: the same one failed strategy row is **recorded by the pin, not compared** in `mark_age`. |
| K106 | failures/run: the same one failed strategy row is **recorded by the pin, not compared** in `decision_ts_utc`. |
| K107 | failures/run: the same one failed strategy row is **recorded by the pin, not compared** in `execution_ts_utc`. |
| K108 | failures/run: the same one failed strategy row is **recorded by the pin, not compared** in `event_seq`. |

These thirteen failure kinds overlap the same omitted row `a0-failures-bad/diagnostic_seq=1`; the 14 healthy keyed rows are compared, and the failed row is not. [Original omissions by path/field](E:/ledgr-tmp/pin-port-all/prep13/inventory-complete/omissions.csv). K3/K4/K29 are current-only surfaces, K109 has no decision rows on either side, and K110 is a tag lookup on an unregistered run; none verifies an omitted pin value.
The 1,239 not-compared table/path entries are 1,065 durable run metadata/completion/diagnostic-pair/coverage/summary/provenance/telemetry/promotion entries and 174 memory-state/event/diagnostic/completion/equity/fill probe entries; these counts overlap neither a claim of compared stored values nor one of equality.

## 3. Changed identity values

Preparation 11 supersedes the older claim that 490 occurrences lack original inputs: 600/650 pin occurrences are credited and 603 current occurrences match their own rule; 47 current occurrences are documented port effects, not original-input rule matches. K80/K81 are attributed with complete structure evidence; K79/K82 retain their withheld leaves.
The 50 withheld occurrences belong to `ovf_delta_then_lot`, `ovf_hold_1.9`, `ovf_lot_then_delta`, `ovf_sell_1.9` and `ovf_sell_10` (ten each). Their 85/90 table digests match. The five differing tables are `run/runs`, solely `runs.config_json` fields `db_path` and `data.snapshot_db_path`; **every other table and field is equal** in the saved locator diagnosis. No strategy, parameter, snapshot-fact or policy input is missing. A literal match would require recreating the original absolute database locations, their nested config locator values and resulting canonical config bytes, while preserving all other inputs. That location is not recreated under the required scratch root. None of these 50 occurrences is credited. Removing the locators diagnoses the difference only.
Evidence: [pin_identity_replay.md](pin_identity_replay.md), `prep11-result/identity_checks.csv`, `prep11-final/old/table_digests.csv` and `prep11-locators-final/old/digest_differences.csv` under the shared scratch root.

## 4. How the pin was used

The earlier ten pin reruns reproduce all 118 recorded outcome tables by the unchanged digest condition (56 + 62); this run reuses that evidence and does not rerun or modify the pin. “Without any change to the pin” refers to the **on-disk installed library**. The historical recipes temporarily rebind `ledgr_snapshot_from_df` in memory to supply a fixed snapshot ID, and `ledgr_sweep_eval_candidate_tasks_parallel` to count and delegate worker dispatch. Their fold/memory observers also wrap internal observation seats. These are historical recipe bindings, not an unchanged in-memory namespace. No later product source is loaded into the pin.
The earlier size/mtime before/after inventories support unchanged on-disk files during those runs; they do not prove historical byte identity. Pin source, library and recorded outcomes were read-only throughout this task. Current execution uses the installed library through exports; standalone audit arithmetic loads no product namespace.

## 5. What is still owed

This run prioritised points 1 and 2 as the brief directs. Still owed: K54 complete fact-ID/economic-fact joins; K77 both formulas over all effective candidate records; K85 the six closure-capture equivalence checks; the reviewed 63-row internal behavior/ported-name/uncovered-assertion mapping; the public completion-recovery and two-fold walk-forward ports and comparisons; and the joint Cut 64 comparison. Full current two-worker trace comparison is not done. Omitted stored values remain unverified where explicitly counted above. The 50 overflow identity occurrences remain withheld, not an input-recovery failure.

Reproduce one R parent at a time; each output directory must be fresh. Scripts contain their usage lines. Arithmetic replay reuses the saved current captures; restart and crossover commands execute 40343f75 anew. Earlier development attempts under prep13 are superseded by `replay`, `restart`, `restart-full-port`, `crossover` and `inventory-complete`.
```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla dev/audit/ws3_ws9/parity/pin_exact_replay.R . E:/ledgr-tmp/pin-port-all/attention6-final-2/capture E:/ledgr-tmp/pin-port-all/prep8-complete E:/ledgr-tmp/pin-port-all/prep13-rerun/replay
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla dev/audit/ws3_ws9/parity/pin_check_restart.R ../ws3-ws9-env/lib-40343f75 . ../pin-outcomes-7f65733f E:/ledgr-tmp/pin-port-all/prep13-rerun/restart
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla dev/audit/ws3_ws9/parity/pin_port_all.R ../ws3-ws9-env/lib-40343f75 . ../pin-outcomes-7f65733f E:/ledgr-tmp/pin-port-all/prep13-rerun/restart-full-port s5_restart_opening,s5_restart_plain
New-Item -ItemType Directory E:/ledgr-tmp/pin-port-all/prep13-rerun/crossover
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' --vanilla dev/audit/ws3_ws9/parity/pin_port.R ../ws3-ws9-env/lib-40343f75 . ../pin-outcomes-7f65733f E:/ledgr-tmp/pin-port-all/prep13-rerun/crossover
python -B dev/audit/ws3_ws9/parity/pin_check_inventory.py . E:/ledgr-tmp/pin-port-all/attention6-final-2/capture E:/ledgr-tmp/pin-port-all/prep7-final E:/ledgr-tmp/pin-port-all/prep13-rerun/inventory-complete E:/ledgr-tmp/pin-port-all/prep11-result
python -B dev/audit/ws3_ws9/parity/pin_check_report.py . E:/ledgr-tmp/pin-port-all/prep13-rerun
```
The audit arithmetic uses row loops to expose the operation order; it is not shipped ingest/fold/reader code or a second package execution entry point. Corrections before final classification: session-open lookup must use the same close-stamped session bar, fill P&L is gross rather than net of the separately reported fee, sizing missing fields remain missing, candidate caps use the current grid key, and incomplete public metric withholding differs from native sweep metrics. No correction widens a tolerance; no tolerance is used.

## 6. Questions for the maintainer

| Question | Options left by the evidence |
| --- | --- |
| Which uncovered internal assertions remain release obligations? | Require faithful witnesses for all; require the public economics plus named internal invariants; or explicitly disposition particular remaining assertions after the 63-row mapping. No whole-set disposition is established here. |
| How are omitted stored values to be verified? | Add another exported read route; authorize a separate read-only stored-table audit; or explicitly disposition named stored values. Current projection equality does not choose among them. |
| Are the two overflow locator fields excluded from canonical parity? | Preserve the literal digest condition and recreate original locations, or explicitly authorize a comparison excluding only those fields. This run keeps the literal condition and credits none of the 50 withheld occurrences. |
| How are actual current worker traces to be verified? | Compare full two-worker traces through an authorized observation route, or disposition this gap explicitly. The retained-value witness gates do not establish full-trace equality. |
