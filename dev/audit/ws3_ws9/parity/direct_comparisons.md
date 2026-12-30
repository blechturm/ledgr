# Direct comparisons, preparations 20 and 23

## 1. Previously unread stored values

Done. The pin side reads original [recorded tables](E:/ledgr-tmp/pin-port-all/prep20/review-1/stored/rerun/recorded_digests.csv) from `7f65733f`. [Current captures and stores](E:/ledgr-tmp/pin-port-all/prep20/review-1/stored/rerun/current_sources.csv) were read-only. Both restart stores matched saved equity.
The retained `failures` and `s2_cost_chain` stores lack commit IDs. All ledger columns and five equity columns match the `40343f75` captures. This binds values only. I found no preparation 6 log identifying the writer of these folders.
The failed condition class and message also matched. A second cost-chain store confirmed the entire equity table.
[Inventory](E:/ledgr-tmp/pin-port-all/prep20/review-1/stored/rerun/table_field_inventory.csv), [keyed endpoints and owners](E:/ledgr-tmp/pin-port-all/prep20/review-1/stored/rerun/keyed_values.csv) and [counts by kind and workload](E:/ledgr-tmp/pin-port-all/prep20/review-1/stored/state_counts.csv) retain types, missing sides and zeros. Agreements require two actual values.

| Kind | Value agreements | Both missing | Attributed differences | Unavailable | Untested |
| --- | ---: | ---: | ---: | ---: | ---: |
| K1 realized P&L | 43 | 0 | 281 | 4,693 | 0 |
| K2 unrealized P&L | 35 | 0 | 289 | 4,693 | 0 |
| K3 and K4 equity input, each | 454 | 0 | 1,338 | 3,225 | 0 |
| K13 | 140 | 0 | 0 | 70 | 0 |
| K14 | 120 | 190 | 0 | 558 | 0 |
| K15 | 1,452 | 348 | 0 | 1,878 | 0 |
| K59 | 88 | 0 | 0 | 0 | 0 |
| K60 | 22 | 0 | 0 | 0 | 0 |
| K61 | 54 | 18 | 0 | 0 | 0 |
| K96 failed diagnostic | 10 | 10 | 0 | 17 | 0 |
| K97-K104 and K106, each | 1 | 0 | 0 | 0 | 0 |
| K105, K107 and K108, each | 0 | 1 | 0 | 0 | 0 |
| [Union hashes](E:/ledgr-tmp/pin-port-all/prep20/review-1/unions/union_values.csv) | 0 | 0 | 2 | 45 | 0 |
| All occurrences | 2,881 | 569 | 3,248 | 18,404 | 0 |
| [Distinct cells](E:/ledgr-tmp/pin-port-all/prep20/review-1/stored/physical_values.csv) plus unions | 2,358 | 566 | 1,910 | 15,179 | 0 |

K3/K4, restart cells and diagnostics overlap. The two-reader comparison remains unrun. Each P&L field covers 300 cost-chain, four failure-fixture and 20 restart values. Current tables or keys are absent for 3,225 and projections omit the field for 1,468.
Both endpoints of 570 P&L differences match their [realized](E:/ledgr-tmp/pin-port-all/prep20/review-1/stored/rerun/s2_cost_chain_realized_pnl_rules.csv) or [unrealized](E:/ledgr-tmp/pin-port-all/prep20/review-1/stored/rerun/s2_cost_chain_unrealized_pnl_rules.csv) rules. These and 1,338 distinct [equity differences](E:/ledgr-tmp/pin-port-all/prep17/replay/exact_rows.csv) trace to Cut 44, LDG-3346/3347 (`tickets.yml:13041`).
K13/K14/K15 lack 10/18/69 current rows, including two failed restart ledger rows and two diagnostics. K15 also lacks 180 cells per side. K96-K108 share one failed row with two pin JSON and 15 current typed fields lacking counterparts.
Of 47 recorded unions in 45 workloads, the product supplied two current unions through public precompute. Both differ at member and hash level. The other 45 were empty on the pin. The current empty-set control differs under Cut 55, LDG-3404, but current emptiness is unobserved because those recipes did not run.
The pin rule reproduced all recorded hashes. Separate [pin precompute](E:/ledgr-tmp/pin-port-all/prep20/review-1/pin/pin_check.csv) reproduced the two non-empty member sets and hashes in `witness_prefix_reads_sweep` and `witness_sweep`. Pin members start 172240c4 and 68136c1c, current 22c6d365 and c67c5cfa.
Neither sweep ran. The harness substituted `hold` for the refused strategy on the original bars, SMA declarations and grid. Only candidate fingerprints enter the sorted union (`40343f75:R/sweep.R:399,425,2158-2164`). Both candidates have the full set.
LDG-3404 (`tickets.yml:27534-27536`) requires ?Change component producers with hash consumers, including prepared and composed strategies, captures, signal wrappers, alias mappings, indicator and precompute evidence, candidate and session keys,? with XDR v2 at line 27529. LDG-3397:27049-27055 covers indicator parameters. The separate producers are `40343f75:R/indicator.R:277-303` and `R/precompute-features.R:687-695`.
The [rerun](E:/ledgr-tmp/pin-port-all/prep20/review-1/stored/evidence_diff.csv) preserved all endpoints. Only missing-pair classification and counts changed. [Synthetic probes](E:/ledgr-tmp/pin-port-all/prep20/review-1/guards-verified/guard_observations.csv) in `current_value/` and `rule_value/` each stopped without attribution. `removed/` gave one unavailable key and `duplicate/` refused.
Comparison 1 found no unexplained change among the stored values it reached.

## 2. Recovery after durable completion

Done for `s5_recover_completion`. Pin `7f65733f` and current `40343f75` loaded serially in separate R sessions and libraries.
The pin session read the original [recorded tables](E:/ledgr-tmp/pin-port-all/prep20/2/pin/recorded_digests.csv) from `s5_recover_completion.rds`. No pin recipe was rerun.
The current adapter checked the fixture helpers against pin source. Its only private binding was the existing `ledgr_run_finalize` publication fault. All writes used a fresh scratch store.
Caller-scoped restarts replaced the strategy's option triggers. Both attempts used the same strategy, empty parameters, run ID `s5-recover` and seed 8. Strategy source and config hashes are outside the comparison.
[Keyed results](E:/ledgr-tmp/pin-port-all/prep20/review-1/recovery/keyed_values.csv) include paired absences separately. Empty tables earn no comparison credit.

| Attempt and table | Value agreements | Both missing | Attributed differences | Unavailable | Untested |
| --- | ---: | ---: | ---: | ---: | ---: |
| attempt1 ledger_events | 44 | 16 | 0 | 0 | 0 |
| attempt1 run_completion | 13 | 0 | 0 | 0 | 0 |
| attempt1 runs | 1 | 0 | 0 | 0 | 0 |
| run equity_curve | 35 | 0 | 0 | 0 | 0 |
| run fills | 33 | 0 | 0 | 0 | 0 |
| run ledger_events | 44 | 16 | 0 | 0 | 0 |
| run metrics | 22 | 14 | 0 | 0 | 0 |
| run run_completion | 13 | 0 | 0 | 0 | 0 |
| run runs | 1 | 0 | 0 | 0 | 0 |
| Total | 206 | 46 | 0 | 0 | 0 |

Both sides recorded FAILED then INCOMPLETE. Published equity grew from zero to five rows. [Pin](E:/ledgr-tmp/pin-port-all/prep20/2/pin/schema.csv) and [current](E:/ledgr-tmp/pin-port-all/prep20/2/current-verified/schema.csv) recorded zero closed trades. That earns no trade-cell credit.
The [pin fold count](E:/ledgr-tmp/pin-port-all/prep20/2/pin/recorded_fold_observation.csv) was one first and one total. The [current observation](E:/ledgr-tmp/pin-port-all/prep20/2/current-verified/no_refold.csv) counted five strategy calls first and zero on recovery with the replay trap active.
Ledger and completion rows stayed identical. No private fold observer ran. The current re-export reproduced the first export. [Comparison counts](E:/ledgr-tmp/pin-port-all/prep20/review-1/recovery/state_counts.csv) separate paired absences.
[Eight position deltas](E:/ledgr-tmp/pin-port-all/prep20/review-1/recovery/delta_coverage.csv), six ledger fill quantities, three fill-reader quantities and two opening quantities were previously unavailable. All are value agreements.
[Synthetic guards](E:/ledgr-tmp/pin-port-all/prep20/review-1/recovery-guards/guard_observations.csv) rejected a one-unit substitution and a duplicate key. A removed endpoint was unavailable.
The recovery comparison found no difference among the shared values. These preparation 20 counts exclude comparisons 3 and 4, run later in preparation 23.

## 3. Recorded two-fold selection

Done on installed 5bec69a3e for `s5_walk_forward_costs`. Applicability to the later release candidate remains to be assessed. A separate pin session read only the [original tables and digests](E:/ledgr-tmp/pin-port-all/prep23/3/pin-full/recorded_digests.csv). No new pin values were generated.
The [adapter](pin_direct_3_selection.R) ran the recorded recipe through walk-forward. Its only private call was the explicit fold-list constructor. The 24-hour boundaries and unequal three- and five-day test spans ran without refusal. Both fold sequences were present. Cut 68 checks the recorded prefix (LDG-3455, integrated tickets lines 30073-30082). Both arms used seed 3, 5,000 opening cash, the original cost chain and 0.4 maximum weight. Both selected `large` (qty 6) over `small` (qty 2) by training Sharpe ratio in each fold.
Of 54 metric values, six agree, 12 are missing on both sides and 36 differ without downstream replay. The score row below includes metadata and completion fields. [Scores](E:/ledgr-tmp/pin-port-all/prep23/3/integrated-full/scores.csv) join on fold, window, authored label for training and metric. Tests join by fold. Each winner maps through its own selected key. Generated IDs, timestamps of selection and provenance hashes are outside the economic comparison.
[Keyed values](E:/ledgr-tmp/pin-port-all/prep23/review-2/walk/keyed_values.csv) and [counts](E:/ledgr-tmp/pin-port-all/prep23/review-2/walk/state_counts.csv) retain all three endpoints. The 40343f75 session ran for attribution after differences appeared. The 233 differences have identical endpoints on both current builds. Their agreement leaves the pin differences open where the rule has not been verified.

| Kind | Agreements | Both missing | Provisional seeds | Prices reproduced | Downstream replayed | Downstream open | Unavailable | Untested |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Folds and session status | 21 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Score rows | 771 | 435 | 54 | 0 | 0 | 36 | 108 | 0 |
| Winners | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| Equity | 21 | 0 | 0 | 0 | 0 | 39 | 0 | 0 |
| Ledger | 32 | 76 | 0 | 4 | 0 | 4 | 0 | 0 |
| Completion, runs and telemetry | 27 | 11 | 0 | 0 | 0 | 0 | 0 | 0 |
| Logical diagnostics | 622 | 226 | 0 | 32 | 0 | 0 | 0 | 0 |
| Reconciliation | 10 | 0 | 0 | 0 | 0 | 60 | 0 | 0 |
| Coverage and summary | 22 | 14 | 0 | 0 | 0 | 0 | 2 | 0 |
| Implicit storage rows | 26 | 0 | 0 | 4 | 0 | 0 | 420 | 0 |
| Total | 1,554 | 762 | 54 | 40 | 0 | 139 | 530 | 0 |

Six train/test seeds repeat across 54 scores. Cut 54 (LDG-3398, checkout tickets lines 27133-27149 and 27180-27184) is provisional, assigned by field and ticket. The seed rule was not regenerated. This fixture holds and sets A and B from fixed quantities without random draws (`7f65733f:dev/lean_core/parity/loop_workloads_slice5.R:291-296`), so changed seeds cannot affect its economics. The [price check](pin_direct_3_prices.R) reproduced [40 of 40 prices on each side](E:/ledgr-tmp/pin-port-all/prep23/review-1/prices/prices.csv). Cut 44 LDG-3346/3347 changed import and booking (checkout tickets lines 22926-22936 and 23011-23022). Decisions use closes. The pin rounded opens before the spread and rounded again at booking. The integrated build kept both exact. Each second-fold opening used the sole carried lot's per-unit basis. Rounding just the integrated ledger price reproduced two of four pin prices.
Of 233 differences, 40 prices have a demonstrated owner. The [139 open fields](E:/ledgr-tmp/pin-port-all/prep23/review-2/walk/downstream.csv) carry no owner. Their state is "different from the pin, equal on both current builds, downstream of demonstrated price differences, not replayed". Exact replay remains unpriced because `pin_exact_replay.R:75-92` lacks the opening, cost chain and fold carry.
The pin lacks 108 completion flags and two reconciliation hashes. Integrated implicit storage lacks 28 of 30 original pairs. All 44 logical diagnostic rows were compared separately. Reconciliation joins pin detail to the public reader by fold and diagnostic sequence.
[Guards](E:/ledgr-tmp/pin-port-all/prep23/review-2/walk/guards.csv) flagged an equity substitution, one missing key and one duplicate. [Run times](E:/ledgr-tmp/pin-port-all/prep23/3/times.csv) include the initial export and the expanded export with score completion, reconciliation and implicit pairs.
The [ten largest open differences](comparison3_downstream_largest.csv) use absolute change divided by the absolute pin value. The largest is fold 1 training annualized return for `large`, up 4.89375873e-10, or 5.75666530e-8 relative to the pin.

| Table | Key | Field | Pin | Integrated | Absolute difference | Relative difference |
| --- | --- | --- | ---: | ---: | ---: | ---: |
| wf_scores | 1;train;large;annualized_return | metric_value | 0.0085010305107218187 | 0.0085010310000976919 | 4.89375873e-10 | 5.7566653e-08 |
| wf_scores | 1;train;large;total_return | metric_value | 0.00010078008079039691 | 0.00010078008656777548 | 5.77737858e-12 | 5.7326592e-08 |
| wf_scores | 1;train;large;sharpe_ratio | metric_value | 0.31893601562588225 | 0.31893603258083203 | 1.69549498e-08 | 5.31609757e-08 |
| wf_scores | 1;train;small;sharpe_ratio | metric_value | -2.5767085033437609 | -2.576708475386007 | 2.79577539e-08 | 1.08501811e-08 |
| wf_scores | 1;train;small;total_return | metric_value | -0.00023307330640331969 | -0.00023307330447730479 | 1.9260149e-12 | 8.2635585e-09 |
| wf_scores | 1;train;small;annualized_return | metric_value | -0.019389987925250707 | -0.019389987766565531 | 1.58685176e-10 | 8.18387184e-09 |
| equity_curve | 2;2021-01-15T00:00:00Z | unrealized_pnl | 4.5047064600000226 | 4.5047064239681731 | 3.60318495e-08 | 7.99871197e-09 |
| equity_curve | 2;2021-01-17T00:00:00Z | unrealized_pnl | -2.0541533699999945 | -2.0541533844871083 | 1.44871137e-08 | 7.05259595e-09 |
| equity_curve | 1;2021-01-11T00:00:00Z | unrealized_pnl | -5.9264726699999528 | -5.9264726897394553 | 1.97395025e-08 | 3.33073374e-09 |
| wf_scores | 2;test;test_run;max_drawdown | metric_value | -0.0018771880301803323 | -0.0018771880358471327 | 5.66680036e-12 | 3.01877077e-09 |

## 4. Full two-worker traces

Done on installed 5bec69a3e. Applicability to the later release candidate remains to be assessed. The comparison 4 differences also occurred on 40343f75.
A separate pin session read only the [original worker records and table digests](E:/ledgr-tmp/pin-port-all/prep23/4/pin/recorded_digests.csv). No committed candidate stands in for a worker.
The [adapter](pin_direct_4_workers.R) ran both implicit_w2 and reuse_w2 for each feature workload and the recorded two-worker sweep for each other workload. The sizing port carries the existing closure values in params.
The parent traced `mirai::mirai` at submission to attach the worker observers. The [observer](pin_direct_4_observer.R) instrumented three unexported ledgr functions with `trace()` on both workers of 5bec69a3e and, for attribution, 40343f75.
At `ledgr_sweep_run_candidate` exit it read the local summary and the event buffer through the output handler's environment. At `ledgr_fold_reconciliation_check` it used `sys.frames()` to read live FIFO arrays, balances, marks and targets. At `ledgr_memory_diagnostic_keep` it copied the diagnostic block before filtering.
The [export](pin_direct_4_export.R) checked two distinct worker processes per path and coverage of all 308 valued pulses. [Inventory](E:/ledgr-tmp/pin-port-all/prep23/4/integrated-trace/inventory.csv) includes 400 ledger events, 400 fill legs, 956 live lot observations, 924 instrument decisions and 1,276 explicit diagnostic rows.
[Keyed results](E:/ledgr-tmp/pin-port-all/prep23/4/comparison/keyed_values.csv) and [counts by workload, path and kind](E:/ledgr-tmp/pin-port-all/prep23/4/comparison/state_counts.csv) use candidate row, event and action, pulse and instrument, FIFO position or diagnostic sequence. The two tables partition the same results.

| Workload | Value agreements | Both missing | Attributed differences | Unavailable | Untested |
| --- | ---: | ---: | ---: | ---: | ---: |
| fe_bar_native | 292 | 20 | 118 | 23,178 | 0 |
| fe_declared | 504 | 84 | 52 | 11,164 | 0 |
| s5_workers_sizing | 126 | 30 | 21 | 7,634 | 0 |
| s5_workers_missing | 210 | 42 | 14 | 2,560 | 0 |
| witness_sweep_workers | 0 | 0 | 0 | 1,610 | 0 |
| Total | 1,132 | 176 | 205 | 46,146 | 0 |

| Kind | Integrated source | Value agreements | Both missing | Attributed differences | Unavailable | Untested |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| Ledger | Traced event buffer | 0 | 0 | 0 | 11,200 | 0 |
| Fills including retained closes | Traced summary fills and returned close results | 394 | 0 | 179 | 2,818 | 0 |
| FIFO lots | Traced live arrays | 0 | 0 | 0 | 1,912 | 0 |
| Cash and position value | Traced summary equity | 0 | 0 | 0 | 616 | 0 |
| Instrument balances | Traced lot book | 0 | 0 | 0 | 2,772 | 0 |
| All-pulse decisions | Traced pulse variables | 0 | 0 | 0 | 7,392 | 0 |
| Explicit diagnostics | Traced block and returned selected diagnostics | 738 | 176 | 26 | 19,436 | 0 |

Only 191 retained closes and 48 selected diagnostics supplied pin counterparts. The pin lacks the remaining worker fields. The all-pulse observations and the explicit block are separate records. Empty sparse slots in the latter earn no credit.
On 5bec69a3e I repeated the traced run and ran all five workloads once without tracing. All 21 original public extracts matched the new traced exports byte for byte.
Across 730 keys the [public comparison](E:/ledgr-tmp/pin-port-all/prep23/review-1/public/counts.csv) found 2,582 agreements, 102 paired absences and zero differences. It covers canonical sweep rows, attributes, returns and trades under the existing timing, random ID and payload-size exclusions. This establishes equality only for the retained public fields. Scheduling, evaluation order and transient private state were not checked.
The [public comparator](pin_direct_4_public.py) [flagged a changed equity value, a removed return row and a duplicate key](E:/ledgr-tmp/pin-port-all/prep23/review-1/public/guards/results.csv). [Review times](E:/ledgr-tmp/pin-port-all/prep23/review-1/times.csv) include the traced and plain runs.
The [comparator](pin_direct_4_compare.py) tied each close to its worker leg by sequence, time and realized P&L. Retained diagnostics matched the pre-filter block. No workers were rerun on 40343f75 for witness_sweep_workers. The four workloads with differences reproduced them there.
Cut 44 LDG-3346/3347 (checkout tickets line 13041) owns the 179 P&L differences. Both endpoints match [K86 replay](E:/ledgr-tmp/pin-port-all/prep22/replay/pin.csv) by candidate and trade.
[26 K83 prices](E:/ledgr-tmp/pin-port-all/prep23/4/comparison/price_sources.csv) trace to three input closes. The integrated worker used the exact close. The pin used the former import rule (`7f65733f:R/snapshot_adapters.R:126`, LDG-3346, checkout tickets lines 22926-22936).
[Guards](E:/ledgr-tmp/pin-port-all/prep23/4/comparison/guards.csv) flagged a changed close P&L, a removed key and a duplicate. [Run times](E:/ledgr-tmp/pin-port-all/prep23/4/times.csv) include a two-worker witness probe, both build runs and trace exports.
