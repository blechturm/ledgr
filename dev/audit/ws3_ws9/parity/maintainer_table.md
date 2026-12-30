# Parity evidence in the maintainer's five classes

Role: preparations 20, 22 and 23, 2026-12-30. The original table below describes comparisons 1 and 2. See [the integrated results](#on-the-integrated-build-5bec69a3e) for the later counts. Preparations 17 to 19 retain their stated scope except for the explicit updates below. Pin `7f65733f`; compared installed build `40343f75`. No acceptability judgement. The [integrated comparison](integrated_comparison.md) is complete. Its changes are listed separately below.

Each original kind and workload has exactly one reporting home below. A home states the evidence available, not complete equality of that workload. Other sections may cite its witnesses or its outstanding fields; these are not additional classifications. The original 118-kind taxonomy is preserved. Earlier result files are historical and are superseded only to the extent explicitly stated here.

| Class | Kinds | Workloads |
| --- | ---: | ---: |
| 1. Independently compared economic events | 18 | 93 |
| 2. Arithmetic conditional on those events | 36 | 63 |
| 3. Identity reconciliation | 8 | 5 |
| 4. Structural differences | 27 | 0 |
| 5. Outstanding coverage | 29 | 74 |

Retained preparation 17 outputs live under `E:/ledgr-tmp/pin-port-all/prep17/`. Scripts contain usage lines; run one R parent at a time. Pin and current product sessions remain separate. The audit replay loads no ledgr namespace; its row loops expose the existing arithmetic order and add no execution engine. No product code, tests or design files changed.

Retained preparation 17 evidence directories are `direct/`, `replay/`, `injections/`, `identity-locations/`, `identity-joins/`, `fact-locations/` and `fact-joins/`; the `*-1`/`*-2` attempts are not the standing. Reruns need fresh output directories. `pin_exact_replay.R` takes checkout, preparation-6 captures, preparation-8 evidence and fresh output. `pin_port_attention.py --direct` takes checkout, those captures, prep7-final, prep8-complete/capture and fresh output. `pin_replay_injections.R` takes checkout, the same captures, prep8-complete and fresh output. `pin_port_inventory.R --quantities` takes read-only outcomes and a fresh CSV.

For locator gates, first run `pin_owed_facts.R --locations` with read-only outcomes and fresh probe output. Then use `pin_identity_replay.ps1` with the pin library/source/outcomes and installed lib-40343f75, `-RecordedLocations -PinOnly -Workloads` for the five overflow names, or `-RecordedLocations -FactsOnly -Workloads` for the K54 names; `-LocationBaseline` admits reruns only where the saved probe saw no existing store. Preserve original separator spelling. `pin_identity_replay_compare.py` takes the earlier old/new directories, prep11-original-final/new as new overlay and the new overflow old directory as old overlay. `pin_owed_fact_joins.R` takes the prep15/fact-endpoints, new gated pin facts and unchanged prep15/facts-new. Finally `pin_check_report.py` reads completed preparation-17 evidence. Every constructor, seal and whole-outcome digest gate is retained.

Preparation 18 outputs: `E:/ledgr-tmp/pin-port-all/prep18/`. Reproduce with the scripts' usage lines: inventory `--deltas`, attention `--direct` and `--delta-injections`, exact replay, identity comparison `--union-inputs`, surfaces `--unions`, identity comparison with `union_checks.csv`, then this report's `--repair` mode. `replay-complete/` is the final replay; earlier prep18 attempts are diagnostic only.

Original kinds keep one reporting home; mixed class 2 kinds cite their directly equal leaves in class 1. `row_homes.csv` assigns each of the 14,645 inventoried occurrences exactly one evidence class. No direct leaf is counted as conditional arithmetic. Preparation 18 ran no new pin or product workload. Prior whole-outcome digest gates remain unchanged.

Preparation 19 outputs: `E:/ledgr-tmp/pin-port-all/prep19/`. Preparation 18 is read-only. The keyed overlap lists and delta/quantity joins were regenerated from its evidence. Guard reruns and substitutions use fresh folders here. No historical product workload or K3/K4 reader comparison was run.

## 1. Independently compared economic events

Recorded and current quantities are compared with literal numeric equality, with unique event keys and explicit missing sides. [Every captured event/field](E:/ledgr-tmp/pin-port-all/prep18/direct/event_rows.csv); [per-path trace scope](E:/ledgr-tmp/pin-port-all/prep18/direct/event_scope.csv); [per-workload counts for all 235 workloads](pin_quantity_comparison.csv). All 87 saved-capture workloads, including all 63 arithmetic workloads, have row-level comparisons. For the other workloads, existing port records are credited only when the full quantity column and run/event/action keys compare literally equal with equal row counts; missing comparisons remain unavailable. [Every reused port-column witness and unavailable count](E:/ledgr-tmp/pin-port-all/prep17/quantity_port_rows.csv). This reuses comparisons rather than implying fresh execution.

For the 57 workloads whose replay consumes supplied fill quantities, all 1,859 ledger fill quantities and all 1,859 fill-reader quantities compare directly equal. Their captured event streams contain zero opening lots: zero is an observed count, not a missing value. The six feedback workloads contribute 113 differing ledger quantities and 113 differing fill-reader quantities; these remain differences, with their Cut 44 arithmetic attribution in class 2. Across all 87 captures, 3,899 quantity occurrences compare equal, 226 differ and 61 are unavailable on one side. Opening lot quantities, bases, sides, instruments, times and position deltas are included where present; unavailable worker/overflow read surfaces remain explicit in the row file.

The existing discrete comparator now includes fill quantity with instrument, side and time. The fresh direct-event mode uses the same captures and reports literal values, with no bound. The preparation 18 discrete rerun flags 128 of 46,458 checks; retained supplementary witnesses contain 2,362 and 9,058 checks with zero differences, and all 47 candidate table orders match. The 15 seed-branch differences belong to Cut 54 / LDG-3398. No authored ranking or promotion is inferred from candidate order.

K53 is homed in class 2 as a mixed kind: 286 nonempty recorded/current reason strings compare directly equal; 62 differing history strings are rebuilt from bars under each rule; 42 empty pairs are both missing. None of the 328 former copy checks is now credited merely for copying. [Fresh endpoints and reason standings](E:/ledgr-tmp/pin-port-all/prep18/replay-complete/exact_rows.csv).

Restart evidence remains: same strategy, empty params, run ID and seed 21 on both attempts, FAILED then DONE. The authorized caller-scoped withRestarts/findRestart marker replaces only the refused option trigger. Shared second-attempt equity 20, ledger 10, diagnostics 90, fills eight, trades two and metrics 18 compare equal. Preparation 20 additionally reads both final restart stores read-only: 20 realized and 20 unrealized P&L values compare equal. Failed-attempt raw rows remain unavailable. See `E:/ledgr-tmp/pin-port-all/prep13/restart/`, `restart-full-port/` and [direct comparison 1](direct_comparisons.md#1-previously-unread-stored-values); [strategy reproducibility](../../../../inst/design/contracts.md#contract-strategy-reproducibility), [recovery](../../../../inst/design/contracts.md#contract-persistence-telemetry-and-recovery).

| Quantity surface after comparison 2, all 235 workloads | Recorded/captured row occurrences | Compared | Equal | Different | Both missing | Not available on one side |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| ledger_fill_quantity | 199675 | 199280 | 199167 | 113 | 0 | 395 |
| fill_quantity | 199621 | 199277 | 199164 | 113 | 0 | 344 |
| opening_quantity | 146 | 85 | 85 | 0 | 0 | 61 |

The historical [quantity inventory](pin_quantity_comparison.csv) left 401 ledger fill, 347 fill-reader and 63 opening quantities unavailable. [Comparison 2](E:/ledgr-tmp/pin-port-all/prep20/review-1/recovery/keyed_values.csv) adds six, three and two agreements respectively for `s5_recover_completion`. Compared and equal counts rise by those amounts. No historical file changed.

These are separate surfaces, with repeated path/witness observations: ledger and reader rows must not be added as distinct economic fills. Genuine missing cells in the opening side field (27 captured pairs) are labelled both missing, not equal. Unavailable rows include recorded memory traces, unported recipes and refused public readers; their quantity counts do not close those gaps.

| Kind | Original table / field | Standing / owner |
| --- | --- | --- |
| K55 | `ledger_events.instrument_id` | Keyed economic permutation, Cut 57 / LDG-3426; earlier exact economic-key reconciliation |
| K56 | `ledger_events.affected_marked_exposure` | Keyed economic permutation, Cut 57 / LDG-3426; earlier exact economic-key reconciliation |
| K57 | `ledger_events.realized_model_pnl` | Keyed economic permutation, Cut 57 / LDG-3426; earlier exact economic-key reconciliation |
| K58 | `ledger_events.gross_cash_per_parent_unit` | Keyed economic permutation, Cut 57 / LDG-3426; earlier exact economic-key reconciliation |
| K59 | `fills.` | Comparison 1 confirms 88 shared final restart cells. No failed raw attempt credited. |
| K60 | `trades.` | Comparison 1 confirms 22 shared final restart cells. No failed raw attempt credited. |
| K61 | `metrics.` | Comparison 1 finds 54 value agreements and 18 paired absences on final restarts. No failed raw attempt credited. |
| K62 | `run_conditions.` | Restart shared successful-attempt values directly compared in prep13/restart; failed raw attempt remains outside this comparison |
| K96 | `run_diagnostics.` | The omitted failed-strategy key `a0-failures-bad/1` occurs once per side. Ten shared values agree and ten fields are missing on both sides. Two pin JSON and 15 current typed fields lack counterparts. |
| K97 | `run_diagnostics.run_id` | Literal agreement on the same K96 row. |
| K98 | `run_diagnostics.diagnostic_seq` | Literal agreement on the same K96 row. |
| K99 | `run_diagnostics.ts_utc` | Literal agreement on the same K96 row. |
| K100 | `run_diagnostics.instrument_id` | Literal agreement on the same K96 row. |
| K101 | `run_diagnostics.stage` | Literal agreement on the same K96 row. |
| K102 | `run_diagnostics.outcome` | Literal agreement on the same K96 row. |
| K103 | `run_diagnostics.reason_code` | Literal agreement on the same K96 row. |
| K104 | `run_diagnostics.mark_source` | Literal agreement on the same K96 row. |
| K106 | `run_diagnostics.decision_ts_utc` | Literal agreement on the same K96 row. |

| Workload (single reporting home) | Compared scope / limitation |
| --- | --- |
| `avail_acquisition` | Public port comparison; projections and unread values remain limited as recorded below |
| `avail_incomplete` | Public port comparison; projections and unread values remain limited as recorded below |
| `crossover_10x300` | 480 shared-column crossover comparisons across five workloads; raw tables omitted |
| `crossover_10x7200` | 480 shared-column crossover comparisons across five workloads; raw tables omitted |
| `crossover_20x23400` | 480 shared-column crossover comparisons across five workloads; raw tables omitted |
| `crossover_3x40` | 480 shared-column crossover comparisons across five workloads; raw tables omitted |
| `crossover_500x1260` | 480 shared-column crossover comparisons across five workloads; raw tables omitted |
| `dense_dividend_state` | Public port comparison; projections and unread values remain limited as recorded below |
| `fill_heavy_500x1260` | Public port comparison; projections and unread values remain limited as recorded below |
| `momentum_40x504` | Public port comparison; projections and unread values remain limited as recorded below |
| `prep_fixture` | Public port comparison; projections and unread values remain limited as recorded below |
| `reconciliation_stop` | Public port comparison; projections and unread values remain limited as recorded below |
| `s2_cost_fixed` | Public port comparison; projections and unread values remain limited as recorded below |
| `s2_cost_insufficient` | Public port comparison; projections and unread values remain limited as recorded below |
| `s2_cost_nonpositive_price` | Public port comparison; projections and unread values remain limited as recorded below |
| `s2_cost_notional` | Public port comparison; projections and unread values remain limited as recorded below |
| `s2_cost_sale_consumes` | Public port comparison; projections and unread values remain limited as recorded below |
| `s2_risk_bind` | Public port comparison; projections and unread values remain limited as recorded below |
| `s2_risk_equity_refusal` | Public port comparison; projections and unread values remain limited as recorded below |
| `s2_risk_nonbinding` | Public port comparison; projections and unread values remain limited as recorded below |
| `s2_risk_short_refusal` | Public port comparison; projections and unread values remain limited as recorded below |
| `s2_sizing_growth` | Public port comparison; projections and unread values remain limited as recorded below |
| `s2_sizing_malformed` | Public port comparison; projections and unread values remain limited as recorded below |
| `s2_sizing_malformed_target` | Public port comparison; projections and unread values remain limited as recorded below |
| `s3_frozen_increase` | Public port comparison; projections and unread values remain limited as recorded below |
| `s3_sched_none` | Public port comparison; projections and unread values remain limited as recorded below |
| `s3_sched_sweep` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_acq_fills` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_acq_held` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_acq_unheld` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_basis_known` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_blocked_group` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_blocked_scheduled` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_bound_dispose` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_capacity_after_fill_run` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_capacity_block` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_capacity_fill_run` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_cash_acquisition` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_cash_overflow` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_cash_quantity_refused` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_cash_refused` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_clock_missing` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_dividend` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_dividend_bought` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_dividend_late` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_dividend_mixed` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_dividend_next_open` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_dividend_sessions` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_dividend_skip` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_dividend_unheld` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_entitlement_missing` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_facts_sweep` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_frozen_lastmark` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_frozen_refuse` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_frozen_writeoff` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_halt` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_membership` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_moves_growth` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_no_members_held` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_nonmember_increase` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_opening` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_opening_sessions` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_p1_complete` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_p1_then_stop` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_quantity_refused` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_quantity_reported` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_reread_nonmember` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_restricted_target` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_restrictions` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_stale_facts` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_state_context` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_terminal` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_terminal_choices` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_terminal_no_mark` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_terminal_refuse` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_terminal_unlabeled` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_v201_default` | Public port comparison; projections and unread values remain limited as recorded below |
| `s4_v201_refuse` | Public port comparison; projections and unread values remain limited as recorded below |
| `s5_compiled_availability` | Public port comparison; projections and unread values remain limited as recorded below |
| `s5_compiled_durable` | Public port comparison; projections and unread values remain limited as recorded below |
| `s5_compiled_event_kinds` | Public port comparison; projections and unread values remain limited as recorded below |
| `s5_recover_completion` | [Comparison 2](direct_comparisons.md#2-recovery-after-durable-completion) gives 206 value agreements and 46 paired absences across both attempts. Current recovery makes zero strategy calls and preserves ledger and completion rows. |
| `s5_restart_opening` | Public port comparison; projections and unread values remain limited as recorded below |
| `s5_restart_plain` | Public port comparison; projections and unread values remain limited as recorded below |
| `s5_workers_backstop` | Public port comparison; projections and unread values remain limited as recorded below |
| `s5_workers_backstop_escape` | Public port comparison; projections and unread values remain limited as recorded below |
| `s5_workers_compiled_refused` | Public port comparison; projections and unread values remain limited as recorded below |
| `s5_workers_consecutive` | Public port comparison; projections and unread values remain limited as recorded below |
| `s5_workers_dividend` | Public port comparison; projections and unread values remain limited as recorded below |
| `s5_workers_facts` | Public port comparison; projections and unread values remain limited as recorded below |
| `s5_workers_failing` | Public port comparison; projections and unread values remain limited as recorded below |
| `witness_nonfinite` | Public port comparison; projections and unread values remain limited as recorded below |
| `witness_state_container` | Public port comparison; projections and unread values remain limited as recorded below |

Fresh direct-first evidence moves 3,602 numeric pairs and 24 supplemental price pairs here, plus the retained 286 directly equal nonempty reasons. All fresh endpoints were compared literally; both keyed lists and values match the reviewer's read-only lists (`reviewer_list_comparison.csv`). These occurrences span mixed kinds, whose inventory homes remain in class 2.

Ledger position_delta is now compared for every captured ledger event, not only openings: 1987 equal, 113 different and 37 unavailable in `direct/event_rows.csv` (kind=ledger delta). Both event-1 delta-only substitutions are flagged (`delta-injections/delta_injections.csv`). All 235 workloads are inventoried in `ledger_delta_workloads.csv`; `ledger_delta_records.csv` reuses literal full-column port witnesses with equal key columns and row counts, including all 313 s2_cost_spread deltas. Unavailable recorded events remain in class 5. Capture/witness occurrences and original recorded rows are separate scopes.

The 113 additional discrete differences are fill quantities in dense_risk_features (6), s2_risk_chain (2), s2_sizing_batch (30), s2_sizing_combo (37), s2_sizing_risk (37), s3_stale_reduction (1). The 15 seed-branch differences remain Cut 54 / LDG-3398. Cut 44 requires changed quantities to be traced through price, cash and sizing feedback ([tickets.yml:13041](../../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml#L13041)); the price owners are LDG-3346 and LDG-3347. These rows do not establish LDG-3353's separate lot re-sum effect.

Preparation 19 reports 199,089 deltas: 198,486 compared, 198,377 equal, 109 different and 603 unavailable. After [eight recovery agreements](E:/ledgr-tmp/pin-port-all/prep20/review-1/recovery/delta_coverage.csv), the same 199,089 deltas give 198,494 compared, 198,385 equal, 109 different and 595 unavailable. The [K31 join](E:/ledgr-tmp/pin-port-all/prep19/position_delta_K31_join.csv) links all 109 original differences to their exact conditional rows, plus four witness repeats. The [K30/K44 join](E:/ledgr-tmp/pin-port-all/prep19/fill_quantity_K30_K44_join.csv) links all 113 discrete quantity differences to both kinds: 226 join rows, 109 original events and four repeats per kind. Both recorded and current endpoints match at every join. The four repeats are events 6 and 8 for `dense_risk_features/tight` on `sweep_w1` and `sweep_w2`. They are two committed candidate witnesses, not actual worker traces. Each repeats the endpoints of the original committed run.

## 2. Arithmetic conditional on those events

**Exact, given the current build's event sequence; in 57 workloads also given its fill quantities, which are compared separately in [pin_quantity_comparison.csv](pin_quantity_comparison.csv).** This is conditional arithmetic evidence, not independent construction of the event sequence. The six feedback workloads retain the existing target/holding arithmetic. No replay input is taken from the pin economic output under comparison.

The 36-kind inventory has 14,645 rows: 9,696 conditional exact arithmetic rows here, 3,602 direct numeric pairs and 286 direct nonempty reason pairs in class 1, and 1,061 both-missing rows (1,019 numeric, 42 empty text). `row_homes.csv` puts those 1,061 rows in class 2. They earn no arithmetic credit. Zero not established within this inventory. The twelve supplementary kinds are outside that inventory and now outstanding in class 5; no old bound is credited. Fresh row standings and counts: `replay-complete/exact_rows.csv` and `replay-complete/pin_exact_replay.csv`.

These are occurrence counts with overlap. The price census repeats 134 inventory cells: 81 K49 and 53 K51. Inside the inventory, four diagnostics/projection pairs repeat 1,624 physical cells: 872 direct and 752 conditional. The pairs are K33/K39 (`quantity`), K35/K41 (`target_after_risk`), K36/K42 (`position_before`) and K37/K43 (`position_after`). Each pair has 406 repeated cells. [Price overlap keys](E:/ledgr-tmp/pin-port-all/prep19/price_inventory_overlap.csv) and [diagnostics/projection overlap keys](E:/ledgr-tmp/pin-port-all/prep19/diagnostic_projection_overlap.csv) include both endpoint values. Do not add these counts as distinct physical cells.

Every target is read from the tables on each invocation, then compared with the saved inventory before replay comparison. Any disagreement refuses as stale inventory. Missing or duplicate lookup keys and invalid indexed lookups refuse; a genuine missing cell remains distinguishable from a failed lookup. The baseline verifies all 14,645 saved targets.

Complete committed-event price scope: 2,733 pairs, of which 24 are directly equal (class 1) and 2,709 differ. Only the differing pairs carry conditional price arithmetic: 5,418 own-rule arm checks, zero differences from their targets (`replay-complete/complete_event_prices.csv`). This scoped witness does not establish every row of the supplementary kinds; those full-kind obligations stay in class 5. The previously passing risk event 4 and cost-chain event 7 prices remain covered on both arms.

| Additional arm difference | Owner and standing |
| --- | --- |
| Live lot quantities re-summed on current arm | Cut 44 / LDG-3353, [fill and lot validity](../../../../inst/design/contracts.md#contract-execution-fills-and-lots). Existing implementation retained; shared lot reduction is separate from price rounding. Forcing it on both arms changed zero inventoried comparisons in the independent check. The K31 and K30/K44 joins do not establish its separate effect. |
| Copied disposition price rounded on pin arm | Intended price owner Cut 44 / LDG-3346 and LDG-3347, but no independently supplied disposition price input established that copy transformation. No disposition exists in these inputs. The unused branch was removed; replay now refuses a disposition rather than crediting copied-price rounding. |

The capture-level injections mutate one arm at a time and rerun the corrected replay and direct-event comparator. [Preparation 19 injection locations, stale refusals and flag counts](E:/ledgr-tmp/pin-port-all/prep19/injections/injections.csv); [lookup refusals](E:/ledgr-tmp/pin-port-all/prep19/injections/lookup_injections.csv). Fee-free risk and the cost-chain with no eligible two-lot close are marked inapplicable. These are capture defects, not injected product-engine faults. The three formerly passing fields remain flagged after the direct-first change. The fresh substitution rerun flags all 44 applicable cases (four fee/lot cases inapplicable); all four lookup guards refuse. The preparation 18 delta-only cases remain separately flagged on both arms.

A quantity row must compare equal before substitution to earn a new direct flag. Six former direct flags are removed: fill `+1` on both arms of combo, risk and batch. Their replay flags catch all six. Preparation 19 supersedes the earlier direct-flag counts. The pin cost-chain fill case still needs its direct flag.

| Comparator | Cases caught |
| --- | ---: |
| Direct quantity | 2 |
| Inventory arithmetic replay | 39 |
| Complete-event price replay | 8 |
| Either replay comparator | 43 |
| Direct and inventory arithmetic replay | 1 |
| Direct and either replay comparator | 1 |
| Any comparator | 44 |

These are overlapping case counts, not counts of flagged cells. Only the required direct-credit correction changes: eight direct cases become two. All 44 applicable case outcomes, replay flags, price flags and lookup refusals are unchanged.

| Kind | Original table / field | Standing / owner |
| --- | --- | --- |
| K16 | `equity_curve.cash` | 1520 rows: 1368 conditional exact, 152 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K17 | `equity_curve.equity` | 1517 rows: 1338 conditional exact, 179 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K22 | `fills.realized_pnl` | 972 rows: 482 conditional exact, 490 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K24 | `trades.realized_pnl` | 487 rows: 482 conditional exact, 5 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K25 | `metrics.value` | 486 rows: 269 conditional exact, 153 direct numeric and 0 direct text in class 1, 64 both missing, 0 not established |
| K27 | `equity_curve.positions_value` | 920 rows: 739 conditional exact, 181 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K30 | `ledger_events.qty` | 148 rows: 109 conditional exact, 39 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K31 | `ledger_events.position_delta` | 148 rows: 109 conditional exact, 39 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K33 | `run_diagnostics.quantity` | 840 rows: 301 conditional exact, 373 direct numeric and 0 direct text in class 1, 166 both missing, 0 not established |
| K35 | `run_diagnostics.target_after_risk` | 840 rows: 310 conditional exact, 280 direct numeric and 0 direct text in class 1, 250 both missing, 0 not established |
| K36 | `run_diagnostics.position_before` | 840 rows: 343 conditional exact, 331 direct numeric and 0 direct text in class 1, 166 both missing, 0 not established |
| K37 | `run_diagnostics.position_after` | 840 rows: 300 conditional exact, 290 direct numeric and 0 direct text in class 1, 250 both missing, 0 not established |
| K39 | `run_diagnostics, instrument decisions by time and instrument.quantity` | 406 rows: 186 conditional exact, 220 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K41 | `run_diagnostics, instrument decisions by time and instrument.target_after_risk` | 406 rows: 194 conditional exact, 212 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K42 | `run_diagnostics, instrument decisions by time and instrument.position_before` | 406 rows: 186 conditional exact, 220 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K43 | `run_diagnostics, instrument decisions by time and instrument.position_after` | 406 rows: 186 conditional exact, 220 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K44 | `fills.qty` | 146 rows: 109 conditional exact, 37 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K45 | `trades.qty` | 91 rows: 73 conditional exact, 18 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K47 | `ledger_events.fee` | 81 rows: 81 conditional exact, 0 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K48 | `run_diagnostics.price` | 405 rows: 315 conditional exact, 9 direct numeric and 0 direct text in class 1, 81 both missing, 0 not established |
| K49 | `fills.price` | 81 rows: 81 conditional exact, 0 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K50 | `fills.fee` | 81 rows: 81 conditional exact, 0 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K51 | `trades.price` | 53 rows: 53 conditional exact, 0 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K52 | `trades.fee` | 53 rows: 53 conditional exact, 0 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K53 | `run_diagnostics.reasons` | 390 rows: 62 conditional exact, 0 direct numeric and 286 direct text in class 1, 42 both missing, 0 not established |
| K84 | `sweep.avg_trade` | 39 rows: 33 conditional exact, 0 direct numeric and 0 direct text in class 1, 6 both missing, 0 not established |
| K86 | `sweep_trades.realized_pnl` | 431 rows: 395 conditional exact, 36 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K87 | `sweep.final_equity` | 36 rows: 36 conditional exact, 0 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K88 | `sweep.total_return` | 36 rows: 36 conditional exact, 0 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K89 | `sweep.annualized_return` | 28 rows: 28 conditional exact, 0 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K90 | `sweep.volatility` | 36 rows: 36 conditional exact, 0 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K91 | `sweep.sharpe_ratio` | 36 rows: 36 conditional exact, 0 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K92 | `sweep.max_drawdown` | 28 rows: 26 conditional exact, 2 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K94 | `sweep_returns.equity` | 704 rows: 634 conditional exact, 70 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |
| K95 | `sweep_returns.period_return` | 704 rows: 622 conditional exact, 46 direct numeric and 0 direct text in class 1, 36 both missing, 0 not established |
| K114 | `sweep.max_frozen_equity_weight` | 4 rows: 4 conditional exact, 0 direct numeric and 0 direct text in class 1, 0 both missing, 0 not established |

| Workload (single reporting home) | Compared scope / limitation |
| --- | --- |
| `dense_cost` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `dense_risk_features` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `failures` | Conditional arithmetic rows. Comparison 1 adds four agreements per P&L field and the failed diagnostic in K96-K108. |
| `fe_bar_native` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `fe_declared` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `final_pulse_trades` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s2_cost_chain` | Conditional arithmetic rows. Comparison 1 reads 300 values per P&L field. The 281 realized and 289 unrealized differences match the Cut 44 rules on both sides. |
| `s2_cost_spread` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s2_risk_chain` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s2_risk_long_only` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s2_sizing_adjust` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s2_sizing_batch` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s2_sizing_combo` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s2_sizing_notice` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s2_sizing_reasons` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s2_sizing_rebalance` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s2_sizing_risk` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s2_sizing_stale` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s2_sizing_sweep` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_closed_sessions` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_exec_bar_missing` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_freeze_exit` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_freeze_held` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_frozen_liquidate` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_gap_held` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_hist_bar_native` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_hist_declared` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_hist_offset_bar` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_hist_offset_feature` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_many_gaps` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_missing_sweep` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_mixed_transition` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_multi_stop` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_no_bar_session` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_offset_first_stale` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_offset_full` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_prescoring_gap` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_risk_mark_expired` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_risk_mark_never` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_sched_full` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_sched_query` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_sched_stale` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_sessions_full` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_sizing_liquidate_frozen` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_sizing_liquidate_stale` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_sizing_unpriced` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_skip_stop` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_skip_stop_first` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_stale_reduction` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s3_stop_refuse` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s5_workers_missing` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `s5_workers_sizing` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `sell_buy_same_pulse` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `tight_cash` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `witness_backstop` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `witness_backstop_kind` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `witness_backstop_sweep` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `witness_caught_backstop` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `witness_caught_backstop_sweep` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `witness_caught_rethrow` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `witness_caught_rethrow_sweep` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `witness_outer_handler` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |
| `witness_sweep_workers` | Conditional arithmetic rows; direct event counts and all missing sides are in pin_quantity_comparison.csv |

## 3. Identity reconciliation

**650/650 pin occurrences now match their own rule; 603/650 current occurrences match their own rule and 47 are documented port effects. Zero inventoried identity occurrences remain withheld.** The 47 are six candidate_features, six strategy_preflight, nine execution_assumptions and 26 strategy_hash occurrences. Six added params leaves are separately recorded, not extra members of the 650. [Every identity occurrence](E:/ledgr-tmp/pin-port-all/prep18/identity-joins/identity_checks.csv); [port effects with changed inputs](E:/ledgr-tmp/pin-port-all/prep18/identity-joins/exceptions.csv).

The recorded database files were absent but their parent locations were accessible. Reruns at `<recorded location>` preserve the original mixed separator spelling in db_path and data.snapshot_db_path; dirname() had normalized that spelling in the first attempt. All five overflow workloads now reproduce 90/90 complete-table digests, including config_json with both locators unchanged. The unchanged whole-outcome digest condition releases their 50 identity occurrences (15 K79 and 35 K82 leaves). No locator exclusion or extra canonicalization was used. [Overflow digest gate](E:/ledgr-tmp/pin-port-all/prep17/identity-locations/old/table_digests.csv).

The 23 fact workloads reproduce 388/388 complete-table digests. All 54 pin and 54 current ledger fact references regenerate under their own fact-ID rules, join to economic assertions and compare equal as economic-fact multisets across all 23 paths. This releases the distinct 50 formerly withheld pin references. [Fact digest gate](E:/ledgr-tmp/pin-port-all/prep17/fact-locations/old/table_digests.csv); [all fact references](E:/ledgr-tmp/pin-port-all/prep17/fact-joins/fact_id_joins.csv); [path multisets](E:/ledgr-tmp/pin-port-all/prep17/fact-joins/fact_path_checks.csv).

K77, K78, K85, K93 and K116 retain their preparation-13/15 checks with the counts below. Field rules: Cut 54 / LDG-3398, [native parameter identity](../../../../inst/design/contracts.md#contract-native-parameter-identity); Cut 55 / LDG-3404, LDG-3409, [execution identity](../../../../inst/design/contracts.md#contract-execution-identity); Cut 57 / LDG-3426, [snapshot identity](../../../../inst/design/contracts.md#contract-snapshot-identity-and-verification); Cut 52 strategy admission and identity. Changed port strategies and captured params remain port effects, not original-input matches.

Pin source, installed library and recorded outcomes were read-only. Relative-path/size/mtime before/after inventories agree for both new pin supervisors. These inventories do not establish historical byte identity. The historical recipes temporarily rebind snapshot construction for fixed IDs, count/delegate worker dispatch and wrap fold/memory observation seats; "unchanged pin" means the on-disk library, not the in-memory namespace. No later product source is loaded into the pin. Location-probe diagnostics are redacted; no personal locator is written into the checkout.

| Kind | Original table / field | Standing / owner |
| --- | --- | --- |
| K54 | `ledger_events.source_fact_id` | 54 pin + 54 current fact references regenerated; all 23 economic-fact multisets equal |
| K77 | `sweep.execution_seed` | 81 effective candidates per arm; both seed formulas, 324 evaluations, 162 own-rule seed matches (prep15) |
| K78 | `sweep.risk_chain_hash` | 87 candidates per arm joined to executed hash replays, 174 matches (prep13) |
| K79 | `sweep.provenance` | All changed inventoried leaves regenerated or named port effects; previously withheld 15 leaves released |
| K82 | `sweep_attrs.value` | All changed inventoried leaves regenerated or named port effects; previously withheld 35 leaves released |
| K85 | `sweep.params` | Six capture repairs: 64 captured entries, 127 typed candidate-entry comparisons identical; changed parameter identity stays a port effect (prep15) |
| K93 | `sweep.feature_fingerprints` | All ten fingerprint lists checked under both rules (prep13) |
| K116 | `sweep.feature_params` | 87 typed parameter pairs preserve member bytes; 16 change root order (prep13) |

| Workload (single reporting home) | Compared scope / limitation |
| --- | --- |
| `ovf_delta_then_lot` | Literal-location pin rerun: all 18 tables reproduce; identity joins released |
| `ovf_hold_1.9` | Literal-location pin rerun: all 18 tables reproduce; identity joins released |
| `ovf_lot_then_delta` | Literal-location pin rerun: all 18 tables reproduce; identity joins released |
| `ovf_sell_1.9` | Literal-location pin rerun: all 18 tables reproduce; identity joins released |
| `ovf_sell_10` | Literal-location pin rerun: all 18 tables reproduce; identity joins released |

Six feature_union_hash occurrences formerly reused a port hash after checking its inputs. They now regenerate from the original-grid fingerprint union under the current record rule, with six literal matches (`unions/union_checks.csv`). The corrected identity comparison consumes those generated values and checks their preimages, retaining 650 pin matches and 603 current matches plus 47 port effects. K115/K117/K118 originally used grid-row alignment only. [Preparation 31](targeted_investigations.md) regenerates both sets of labels and joins retained rows by their settings.

All six of those unions are empty on both arms. The six matches show that each build hashes an empty union to its own recorded value. They show nothing about a non-empty union. Of the 47 feature_union_hash occurrences in the identity inventory, 37 are empty unions (these six among them) and ten are not: `fe_bar_native` (four), `fe_declared` (four) and `dense_risk_features` (two). Those ten were regenerated on each arm under its own rule and match their recorded and current values (`identity-joins/identity_checks.csv`: eight by the preparation 8 feature replay, two by the current sweep on the original strategy and grid). The independent check ran both builds' hash rules on the six empty unions only.

## 4. Structural differences

The structural fields retained here have named owners; ownership alone never establishes their economic values. The native diagnostic replacements belong to Cut 55 / LDG-3406 under [result read surfaces](../../../../inst/design/contracts.md#contract-result-read-surfaces). Completion_json becomes the typed completion fields of K64-K76 under Cut 55 / LDG-3408 and [completion evidence](../../../../inst/design/contracts.md#contract-persistence-completion-evidence).

| Structural surface | Changes | Owners |
| --- | --- | --- |
| All 47 attribute sets | +candidate_seed_contract, pulse_seed_contract, sweep_definitions; -seed_contract | Cut 54 / LDG-3398 |
| All 47 attribute sets | +strategy_identity, strategy_source | Cut 52 / LDG-3377; Cut 55 typed component identity |
| All 47 attribute sets | +strategy_record, reproducibility_level, cost_plan, risk_plan; -cost_plan_json, risk_plan_json | Cut 55 / LDG-3409, tickets.yml line 27780 |
| candidate_features, 14 to 17 columns | +definition_links, candidate_row, feature_params_hash, alias_identity_map; -alias_map_json | LDG-3398 definition links / typed parameter fingerprints; LDG-3395 candidate row; LDG-3409 native alias identity. Full named-field evidence in pin_port_attention_owners.csv, not inferred from version alone. |
| Provenance v2 to v5 | +strategy_identity, alias_map, alias_identity_map, candidate_seed_contract, pulse_seed_contract, params_hash, feature_params_hash, cost_plan, risk_plan; -alias_map_json, seed_contract, cost_plan_json, risk_plan_json | Cut 52 / LDG-3377; Cut 54 / LDG-3398; Cut 55 / LDG-3404 and LDG-3409. Changed identity leaves checked separately in class 3. |

[All 47 attribute shapes and owners](E:/ledgr-tmp/pin-port-all/prep18/identity-joins/attribute_shapes.csv); [named-field owners](pin_port_attention_owners.csv). See [native sweep inputs](../../../../inst/design/contracts.md#contract-native-sweep-inputs), [native parameter storage](../../../../inst/design/contracts.md#contract-native-parameter-storage) and [candidate evidence](../../../../inst/design/contracts.md#contract-promotion-candidate-evidence). The +9/-3 change is structural evidence, not a blanket content equality.

| Kind | Original table / field | Standing / owner |
| --- | --- | --- |
| K5 | `run_diagnostics.feature_identity_json` | Cut 55 / LDG-3406: encoded diagnostic fields replaced by native feature_identity/detail |
| K6 | `run_diagnostics.detail_json` | Cut 55 / LDG-3406: encoded diagnostic fields replaced by native feature_identity/detail |
| K7 | `run_diagnostics.feature_identity` | Cut 55 / LDG-3406: encoded diagnostic fields replaced by native feature_identity/detail |
| K8 | `run_diagnostics.detail` | Cut 55 / LDG-3406: encoded diagnostic fields replaced by native feature_identity/detail |
| K9 | `run_diagnostics, instrument decisions by time and instrument.feature_identity_json` | Cut 55 / LDG-3406: encoded diagnostic fields replaced by native feature_identity/detail |
| K10 | `run_diagnostics, instrument decisions by time and instrument.detail_json` | Cut 55 / LDG-3406: encoded diagnostic fields replaced by native feature_identity/detail |
| K11 | `run_diagnostics, instrument decisions by time and instrument.feature_identity` | Cut 55 / LDG-3406: encoded diagnostic fields replaced by native feature_identity/detail |
| K12 | `run_diagnostics, instrument decisions by time and instrument.detail` | Cut 55 / LDG-3406: encoded diagnostic fields replaced by native feature_identity/detail |
| K63 | `sweep.completion_json` | Cut 55 / LDG-3408: completion_json replaced by typed completion evidence fields |
| K64 | `sweep.completion_evidence_available` | Cut 55 / LDG-3408: completion_json replaced by typed completion evidence fields |
| K65 | `sweep.completion_status` | Cut 55 / LDG-3408: completion_json replaced by typed completion evidence fields |
| K66 | `sweep.requested_start_utc` | Cut 55 / LDG-3408: completion_json replaced by typed completion evidence fields |
| K67 | `sweep.requested_end_utc` | Cut 55 / LDG-3408: completion_json replaced by typed completion evidence fields |
| K68 | `sweep.achieved_start_utc` | Cut 55 / LDG-3408: completion_json replaced by typed completion evidence fields |
| K69 | `sweep.achieved_end_utc` | Cut 55 / LDG-3408: completion_json replaced by typed completion evidence fields |
| K70 | `sweep.last_fully_valued_ts_utc` | Cut 55 / LDG-3408: completion_json replaced by typed completion evidence fields |
| K71 | `sweep.last_executed_ts_utc` | Cut 55 / LDG-3408: completion_json replaced by typed completion evidence fields |
| K72 | `sweep.complete_performance` | Cut 55 / LDG-3408: completion_json replaced by typed completion evidence fields |
| K73 | `sweep.affected_exposure` | Cut 55 / LDG-3408: completion_json replaced by typed completion evidence fields |
| K74 | `sweep.affected_exposure_ts_utc` | Cut 55 / LDG-3408: completion_json replaced by typed completion evidence fields |
| K75 | `sweep.affected_exposure_basis` | Cut 55 / LDG-3408: completion_json replaced by typed completion evidence fields |
| K76 | `sweep.assumptions_available` | Cut 55 / LDG-3408: completion_json replaced by typed completion evidence fields |
| K80 | `sweep_attrs.` | Complete +9/-3 attribute-name comparison; field owners below |
| K81 | `sweep_attrs.attribute` | Complete +9/-3 attribute-name comparison; field owners below |
| K111 | `run_conditions.message` | Cut 57 / LDG-3423, commit e9b46a70: literal in existing finite guards changed, guard order unchanged; same class, changed message |
| K112 | `sweep.error_msg` | Cut 57 / LDG-3423, commit e9b46a70: literal in existing finite guards changed, guard order unchanged; same class, changed message |
| K113 | `condition.message` | Cut 57 / LDG-3423, commit e9b46a70: literal in existing finite guards changed, guard order unchanged; same class, changed message |

K3/K4 and the K83 numeric leaves were open in this historical inventory. Preparation 31 checks the reader rules and completes attribution of the 52 differing prices and four targets. Missing current outputs and whole diagnostic payloads remain separate gaps.

## 5. Outstanding coverage

K1/K2 each retain 4,693 unavailable current values out of 5,017. The port omitted 4,997, plus 20 final restart values. Comparison 1 reached 324 per field. K13/K14/K15 still lack 10/18/69 original rows on the current side. The one failed-strategy diagnostic is now keyed in class 1 alongside the earlier evidence for 14 healthy diagnostics. K29 is current-only; K109 has no decision rows on either side; K110 is a tag lookup on an unregistered run. None closes missing pin values. [Original field/path omissions](E:/ledgr-tmp/pin-port-all/prep13/inventory-complete/omissions.csv); [new keyed evidence and type inventory](direct_comparisons.md#1-previously-unread-stored-values).

The 1,239 excluded table/path entries are 1,065 durable metadata/completion/diagnostic-pair/coverage/summary/provenance/telemetry/promotion entries and 174 memory-state/event/diagnostic/completion/equity/fill probe entries. Counts are inventories, not implied comparisons. Five crossover reruns on 40343f75 compare 480 shared columns; 50 raw table instances and 30 old-only/30 current-only column instances stay outside equality. Failed/incomplete raw data remain outside public-reader coverage.

| Public path / remaining witness | Obstruction / exact remaining scope |
| --- | --- |
| Recovery after durable completion | Comparison 2 is complete using the authorized existing publication fault and recorded fixture. Both attempts together give 206 value agreements and 46 paired absences. Current recovery makes zero strategy calls; ledger and completion rows are unchanged. This workload now has its reporting home in class 1. |
| Two-fold walk-forward selection | [Comparison 3](direct_comparisons.md#3-recorded-two-fold-selection) used the authorized constructor on 5bec69a3e. Both recorded windows ran with the 86,400-second gap. Both winners were large. Preparation 31 reproduces the 139 downstream fields and all six execution seeds. The other three walk-forward workloads remain outside that comparison. |
| 63 engine-internal workloads | The [historical map](internal_workload_map.csv) has 0 covered, 17 partly covered and 46 uncovered. Recovery moved that to 1/17/45 on 40343f75. The integrated rerun retained recovery and comparison 3 adds the recorded selection assertion, giving 2/17/44. No additional assertion is credited to comparison 4. |
| Full actual two-worker traces | [Comparison 4](direct_comparisons.md#4-full-two-worker-traces) instrumented three private functions with `trace()` on both workers of 5bec69a3e and on 40343f75 for attribution. At `ledgr_sweep_run_candidate` exit it read summary fills and equity and the handler environment's event buffer. At `ledgr_fold_reconciliation_check` it read live lots, balances and decisions through `sys.frames()`. At `ledgr_memory_diagnostic_keep` it copied the unfiltered block. On 5bec69a3e the [public outputs with and without tracing](E:/ledgr-tmp/pin-port-all/prep23/review-1/public/counts.csv) gave 2,582 matching values, 102 paired absences and no differences. The parent traced `mirai::mirai` at submission. The control establishes only equality of retained public fields. Only 191 retained closes and 48 diagnostic rows have pin counterparts. The pin lacks the other worker fields. Committed candidates supply no worker evidence. |
| Other unported workloads | Ten mutable-environment strategies are refused by admission; two retired controls have no established portable equivalent. |
| Joint Cut 64 build | [Preparation 22](integrated_comparison.md) compared 5bec69a3e against the pin and 40343f75. Qualification remains separate. |

No identity or fact-reference occurrence remains withheld by the locator gate. Remaining unread stored values, unavailable actual worker traces, and unported recipes/internal assertions remain withheld as parity evidence. Constructor and reader limitations are witnessed under `E:/ledgr-tmp/pin-port-all/prep15/paths-final/` and `surfaces/`. Comparison 2 reused the authorized publication fault.

| Kind | Original table / field | Standing / owner |
| --- | --- | --- |
| K1 | `equity_curve.realized_pnl` | Of 5,017 values, 43 agree, 281 differ under Cut 44 (LDG-3346/3347, `tickets.yml:13041`) and 4,693 are unavailable. Current tables or keys are missing for 3,225 and the field is absent for 1,468. |
| K2 | `equity_curve.unrealized_pnl` | Of 5,017 values, 35 agree, 289 differ under Cut 44 (LDG-3346/3347, `tickets.yml:13041`) and 4,693 are unavailable. Current tables or keys are missing for 3,225 and the field is absent for 1,468. |
| K3 | `equity_curve.running_max` | Inherited LDG-302 reader projection. Comparison 1 covered inputs only. [Preparation 31](targeted_investigations.md#4-k3-and-k4-equity-readers) includes ten newly opened rows. All 5,027 projections agree on identical inputs. On own inputs 540 agree, 1,262 differ under Cut 44 and 3,225 lack current records. |
| K4 | `equity_curve.drawdown` | Inherited LDG-302 reader projection. Comparison 1 covered inputs only. [Preparation 31](targeted_investigations.md#4-k3-and-k4-equity-readers) includes ten newly opened rows. All 5,027 projections agree on identical inputs. On own inputs 675 agree, 1,127 differ under Cut 44 and 3,225 lack current records. |
| K13 | `equity_curve.` | Original 30 rows unchanged. Comparison 1 inventories all fields: 10 original rows remain unavailable on the current side; 20 restart rows agree, now including stored P&L. |
| K14 | `ledger_events.` | Original 28 rows unchanged. Comparison 1 inventories all fields: 18 original rows remain unavailable on the current side; 10 restart rows give 120 value agreements and 190 paired absences. |
| K15 | `run_diagnostics.` | Original 159 rows unchanged. Comparison 1 inventories all fields: 69 original rows remain unavailable on the current side; 90 restart rows give 1,452 value agreements and 348 paired absences. Native/JSON one-sided fields stay unavailable. |
| K18 | `ledger_events.price` | [Preparation 34](whole_columns.md) confirms all 50 inventoried ledger-price column differences with the existing two-sided Cut 44 LDG-3346/3347 event-price replay (tickets.yml lines 22926 to 22936 and 23011 to 23022). Conditional on the recorded event inputs. |
| K19 | `ledger_events.cash_delta` | Reproduced all 52 residual cash-delta columns. Fifty use Cut 44 arithmetic, including six conditional on differing quantities or fees. Cut 57 posting order owns the other two. [Preparation 34 correction](whole_columns.md#second-pass). |
| K20 | `run_diagnostics.price` | All 50 columns reproduce under Cut 44. The four tight_cash rejection prices reproduce from the recorded open under each build rule. That price witness is conditional on the recorded rejection keys. |
| K21 | `fills.price` | [Preparation 34](whole_columns.md) confirms all 50 inventoried fill-price column differences with the existing two-sided Cut 44 LDG-3346/3347 event-price replay (tickets.yml lines 22926 to 22936 and 23011 to 23022). Conditional on the recorded event inputs. |
| K23 | `trades.price` | [Preparation 34](whole_columns.md) confirms all 27 inventoried trade-price column differences with the existing two-sided Cut 44 LDG-3346/3347 event-price replay (tickets.yml lines 22926 to 22936 and 23011 to 23022). Conditional on the recorded event inputs. |
| K26 | `ledger_events.cash_delta` | [Preparation 34 second pass](whole_columns.md#second-pass) reproduces both sides of both columns from own quantities, price rules and recorded fees. Cut 44 LDG-3346/3347, tickets.yml lines 22926-22936 and 23011-23022. |
| K28 | `run_diagnostics, instrument decisions by time and instrument.price` | [Preparation 34 second pass](whole_columns.md#second-pass) reproduces every differing key in all 48 columns using each build's own input-close rule. Cut 44 LDG-3346, tickets.yml lines 22926-22936. |
| K29 | `reader_refusal.` | Current-only reader refusal, no omitted pin value established |
| K32 | `run_diagnostics.target` | All 11 previously unresolved columns reproduce. Cut 54 owns the loose seed branch and Cut 44 owns the tight price effects. Nine previously confirmed columns consume differing non-price inputs. [Preparation 34 correction](whole_columns.md#second-pass). |
| K34 | `run_diagnostics.target_before_risk` | All 11 previously unresolved columns reproduce, including the Cut 54 loose seed branch. Nine previously confirmed columns consume differing non-price inputs. [Preparation 34 correction](whole_columns.md#second-pass). |
| K38 | `run_diagnostics, instrument decisions by time and instrument.target` | All six previously unresolved columns reproduce. Five are conditional on differing holdings. Cut 54 owns the loose seed branch. [Preparation 34 correction](whole_columns.md#second-pass). |
| K40 | `run_diagnostics, instrument decisions by time and instrument.target_before_risk` | All six previously unresolved columns reproduce. Five are conditional on differing holdings. Cut 54 owns the loose seed branch. [Preparation 34 correction](whole_columns.md#second-pass). |
| K46 | `ledger_events.price` | Two columns reproduce under Cut 44. The remaining s4_acq_held column reproduces under Cut 57 posting order. [Preparation 34 correction](whole_columns.md#second-pass). |
| K83 | `sweep.diagnostics` | LDG-3406 owns shape. Of the original 52 differing prices and four target leaves, [comparison 4](E:/ledgr-tmp/pin-port-all/prep23/4/comparison/price_sources.csv) attributes 26 worker prices to Cut 44 LDG-3346 (checkout tickets lines 22926-22936). [Preparation 31](targeted_investigations.md#3-k83-diagnostic-leaves) traces the remaining 26 prices and four targets under Cut 44. Attribution of the entire payload remains separate. |
| K105 | `run_diagnostics.mark_age` | Both sides missing on the K96 row, absence only. |
| K107 | `run_diagnostics.execution_ts_utc` | Both sides missing on the K96 row, absence only. |
| K108 | `run_diagnostics.event_seq` | Both sides missing on the K96 row, absence only. |
| K109 | `run_diagnostics, instrument decisions by time and instrument.` | No decisions on either side; absence only |
| K110 | `run_tags.` | Tag lookup on an unregistered run; no pin value established |
| K115 | `sweep.candidate_id` | Originally aligned by grid row. [Preparation 31](targeted_investigations.md#5-k115-k117-and-k118-labels) verifies 16 differing labels under each build's own rule. Cut 58 LDG-3437, 67690c1ee. The join uses regenerated identity. |
| K117 | `sweep_returns.candidate_id` | Originally aligned by grid row. [Preparation 31](targeted_investigations.md#5-k115-k117-and-k118-labels) verifies 360 differing labels under each build's own rule. Cut 58 LDG-3437, 67690c1ee. The join uses regenerated identity. |
| K118 | `sweep_trades.candidate_id` | Originally aligned by grid row. [Preparation 31](targeted_investigations.md#5-k115-k117-and-k118-labels) verifies 340 differing labels under each build's own rule. Cut 58 LDG-3437, 67690c1ee. The join uses regenerated identity. |

| Workload (single reporting home) | Compared scope / limitation |
| --- | --- |
| `avail_terminal_resume` | Restart path captures mutable restart_once environment; typed params cannot preserve shared mutation |
| `s2_sizing_prefix` | The recorded max_pulses field has no exported argument |
| `s3_prefix_declared` | The recorded max_pulses field has no exported argument |
| `s3_sched_prefix` | The recorded max_pulses field has no exported argument |
| `s3_tail_gap` | Requires internal experiment-window, history-substrate and run-window entries with the recorded execution tail |
| `s4_basis_unknown` | Sets private experiment field position_fact_unknown_basis; no exported argument |
| `s4_capacity_after_fill` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_capacity_fill` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_capacity_prefix` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_carried` | Requires unexported ledgr_walk_forward_experiment_with_opening for the recorded carried FIFO lots and position facts |
| `s4_carried_lots` | Requires unexported ledgr_walk_forward_experiment_with_opening for the recorded carried FIFO lots and position facts |
| `s4_life_capacity_p1` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_life_capacity_p1_ok` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_life_capacity_p1_ok_run` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_life_capacity_p1_run` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_life_capacity_p5` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_life_capacity_p5_ok` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_life_capacity_p5_ok_run` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_life_capacity_p5_run` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_prefix_dispose_stop` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_prefix_dispose_sweep` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_prefix_dividend_bought` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_prefix_dividend_run` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_prefix_dividend_stop` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_prefix_dividend_sweep` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_prefix_opening_run` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_prefix_opening_sweep` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_prefix_terminal_sweep` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_subset` | Captured mutable environment and/or private context mutation cannot be expressed as typed params without changing the recorded strategy |
| `s4_wrap_drain_run` | Rebinds the internal fold seat to alter or observe execution |
| `s4_wrap_life_p1` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_wrap_life_p1_eq` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_wrap_life_p1_eq_run` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_wrap_life_p1_run` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_wrap_life_p5` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_wrap_life_p5_eq` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_wrap_life_p5_eq_run` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_wrap_life_p5_run` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_wrap_plan_p1` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_wrap_plan_p1_eq` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_wrap_plan_p1_eq_run` | Rebinds the internal fold seat to alter or observe execution |
| `s4_wrap_plan_p1_run` | Rebinds the internal fold seat to alter or observe execution |
| `s4_wrap_plan_p5` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_wrap_plan_p5_eq` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s4_wrap_plan_p5_eq_run` | Rebinds the internal fold seat to alter or observe execution |
| `s4_wrap_plan_p5_run` | Rebinds the internal fold seat to alter or observe execution |
| `s5_compiled_capacity_at` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s5_compiled_capacity_over` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `s5_compiled_costs` | Rebinds ledgr_run_compiled_spot_fifo_batch to observe native dispatch; no public observation point |
| `s5_compiled_lots` | Rebinds ledgr_run_compiled_spot_fifo_batch to observe native dispatch; no public observation point |
| `s5_compiled_missing_native` | Rebinds the private native dispatch function to NULL |
| `s5_compiled_overflow` | Rebinds ledgr_run_compiled_spot_fifo_batch to observe native dispatch; no public observation point |
| `s5_reopen_incomplete` | Rebinds the internal fold seat to alter or observe execution |
| `s5_restart_running` | The recorded max_pulses field has no exported argument |
| `s5_walk_forward_costs` | Requires the unexported explicit fold-list constructor with the recorded windows |
| `s5_walk_forward_workers` | Requires the unexported explicit fold-list constructor with the recorded windows |
| `walk_forward` | Requires the unexported explicit fold-list constructor with the recorded windows |
| `witness_capacity` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `witness_checkpoint_control` | The checkpoint_every control was retired |
| `witness_checkpoint_null` | The checkpoint_every control was retired |
| `witness_error_cleanup` | Captured mutable environment and/or private context mutation cannot be expressed as typed params without changing the recorded strategy |
| `witness_error_cleanup_error` | Captured mutable environment and/or private context mutation cannot be expressed as typed params without changing the recorded strategy |
| `witness_error_cleanup_seeded` | Captured mutable environment and/or private context mutation cannot be expressed as typed params without changing the recorded strategy |
| `witness_error_custom` | Captured mutable environment and/or private context mutation cannot be expressed as typed params without changing the recorded strategy |
| `witness_max_pulses` | The recorded max_pulses field has no exported argument |
| `witness_prefix_reads` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `witness_prefix_reads_sweep` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `witness_retained_context` | Captured mutable environment and/or private context mutation cannot be expressed as typed params without changing the recorded strategy |
| `witness_state_refusal` | Requires internal fold observation points or capacity injection; probe not rebuilt |
| `witness_surface_seeded` | Captured mutable environment and/or private context mutation cannot be expressed as typed params without changing the recorded strategy |
| `witness_surface_unseeded` | Captured mutable environment and/or private context mutation cannot be expressed as typed params without changing the recorded strategy |
| `witness_sweep` | Captured mutable kept environment retains pulse contexts; typed params cannot preserve it |
| `witness_walk_forward` | Requires the unexported explicit fold-list constructor with the recorded windows |
| `witness_zero_pulses` | Rebinds the internal fold seat to alter or observe execution |

Preparation 18 adds 18 unresolved kinds: the twelve supplementary numeric kinds; K115/K117/K118 label regeneration; K3/K4 reader comparisons; and K83 numeric attribution. All 56 K83 differing leaves were literally compared. Comparison 4 attributes 26 on 5bec69a3e and preparation 31 attributes the remaining 30. The original `ledger_delta_records.csv` leaves 603 original recorded ledger/memory-event deltas unavailable. Comparison 2 establishes eight agreements for recovery (four per attempt), leaving 595. The historical 603 count and file are unchanged; zero recorded rows in a workload earns no comparison credit.

The [census](E:/ledgr-tmp/pin-port-all/prep20/review-1/unions/census.csv) retains 94 occurrences in 80 workloads, including 47 in the identity inventory. [Outside the inventory](E:/ledgr-tmp/pin-port-all/prep20/review-1/unions/union_values.csv), of 47 recorded unions in 45 workloads, the product supplied two current unions through public precompute. Both differ at member and hash level. The other 45 were empty on the pin. The current empty-set control differs under Cut 55, LDG-3404, but current emptiness is unobserved because those recipes did not run. LDG-3404 (`tickets.yml:27534-27536`) requires ?Change component producers with hash consumers, including prepared and composed strategies, captures, signal wrappers, alias mappings, indicator and precompute evidence, candidate and session keys,? with XDR v2 at line 27529. LDG-3397:27049-27055 covers indicator parameters. The separate producers are `40343f75:R/indicator.R:277-303` and `R/precompute-features.R:687-695`.

Historical [LDG-302](../../../../inst/design/ledgr_v0_1_2_spec_packet/v0_1_2_tickets.md#L938) owns both K3/K4 reader columns. `R/backtest-results.R` computes `running_max = cummax(equity)` and `drawdown = equity / running_max - 1` on both pin and current builds ([current reader](../../../../R/backtest-results.R#L288)). The audit reads pin storage and calls the current reader ([pin_port_all.R:196](pin_port_all.R#L196), [pin storage:279](pin_port_all.R#L279)). No v0.3.0 cut introducing either column was found. [Preparation 31](targeted_investigations.md#4-k3-and-k4-equity-readers) verifies both installed projection rules on identical recorded inputs. The 3,225 missing integrated rows per field remain unavailable.

### Current tests for the 46 historically uncovered engine-internal workloads

Attributed to section 5 of the independent check at `origin/plan/release-v0.3.0:dev/release/v0.3.0/parity_table_check.md` (check of `137a942e`). The grouped counts and remaining gaps below are its historical assessment. Every test title and path was confirmed in this checkout (`current_test_locations.csv`); this task did not rerun them. The historical 63-row map remains 0 full, 17 partial and 46 uncovered. Comparison 2 adds the recovery witness, giving an explicit current overlay of 1 full, 17 partial and 45 uncovered. Passing-current-test statements are attributed to the check on 40343f75 and use other fixtures.

| Behaviour | Confirmed current tests | Check evidence and remaining gap |
| --- | --- | --- |
| Scoring-tail gap (1), unknown basis (1) | [test-valuation-and-terminal-outcomes.R:90](../../../../tests/testthat/test-valuation-and-terminal-outcomes.R#L90), [test-fold-accounting.R:601](../../../../tests/testthat/test-fold-accounting.R#L601) | Related valuation and position-fact tests. Exact tail and private basis override remain open. |
| Carried lots (2) | [test-walk-forward-fold-lifecycle.R:52](../../../../tests/testthat/test-walk-forward-fold-lifecycle.R#L52), [test-walk-forward-fold-lifecycle.R:570](../../../../tests/testthat/test-walk-forward-fold-lifecycle.R#L570), [test-walk-forward-fold-lifecycle.R:383](../../../../tests/testthat/test-walk-forward-fold-lifecycle.R#L383) | Carry tests cover FIFO lots, ages and dividends. The recorded injections remain open. |
| Capacity and append wrappers (23) | [test-event-staging-and-parallel-sweeps.R:111](../../../../tests/testthat/test-event-staging-and-parallel-sweeps.R#L111), [test-event-staging-and-parallel-sweeps.R:50](../../../../tests/testthat/test-event-staging-and-parallel-sweeps.R#L50) | Event-staging tests cover capacity refusal and ordered transfer. Legacy wrapper routes and exact prefixes remain open. |
| Disposition/dividend before stop and drain order (3) | [test-fold-accounting.R:621](../../../../tests/testthat/test-fold-accounting.R#L621), [test-corporate-actions-and-valuation.R:235](../../../../tests/testthat/test-corporate-actions-and-valuation.R#L235) | Accounting and corporate-action tests cover the component behaviours. Exact combined prefixes remain open. |
| Compiled accounting (5) | [test-compiled-accounting.R:94](../../../../tests/testthat/test-compiled-accounting.R#L94), [test-compiled-accounting.R:124](../../../../tests/testthat/test-compiled-accounting.R#L124), [test-fold-accounting.R:819](../../../../tests/testthat/test-fold-accounting.R#L819) | The check reports the missing-native fixture test ran on 40343f75; multi-lot and overflow tests cover related behaviour. Exact capacity prefixes, overflow shape and dispatch counts remain open. |
| Recovery and incomplete reopen (2) | [test-persistence-telemetry-and-recovery.R:38](../../../../tests/testthat/test-persistence-telemetry-and-recovery.R#L38), [test-persistence-completion-evidence.R:41](../../../../tests/testthat/test-persistence-completion-evidence.R#L41), [test-persistence-completion-evidence.R:129](../../../../tests/testthat/test-persistence-completion-evidence.R#L129) | The check reports both have no-refold test evidence. Comparison 2 now supplies the recorded recovery witness. Same-ID incomplete reopen remains outside this comparison. |
| Forced prefixes and RUNNING replacement (2) | [test-persistence-fold-evidence.R:277](../../../../tests/testthat/test-persistence-fold-evidence.R#L277) | Empty RUNNING replacement is covered. Forced nonempty prefixes remain open. |
| Walk-forward selection (4) | [test-selection-status-and-eligibility.R:245](../../../../tests/testthat/test-selection-status-and-eligibility.R#L245), [test-walk-forward-fold-lifecycle.R:915](../../../../tests/testthat/test-walk-forward-fold-lifecycle.R#L915) | Comparison 3 supplies the recorded s5_walk_forward_costs windows, selection and test runs. The other three fixtures, including walk-forward worker dispatch, remain open. |
| Sweep prefix and state refusal (2) | [test-context-planes-and-strategy-state.R:4](../../../../tests/testthat/test-context-planes-and-strategy-state.R#L4), [test-context-planes-and-strategy-state.R:78](../../../../tests/testthat/test-context-planes-and-strategy-state.R#L78) | State tests cover typed refusal and candidate isolation. The recorded in-flight combinations remain open. |
| Zero pulses (1) | [test-fold-core.R:13](../../../../tests/testthat/test-fold-core.R#L13) | Opening-state preservation and absent completion are covered. Full return hashes remain open. |


### Audit guards and limits after preparation 19

These address the fifth check's script findings. The check found no effect on the recorded counts. Refusals stop with a named condition. The remaining limits below still bound the evidence.

| Script / gap | Guard or limit; baseline fact |
| --- | --- |
| `pin_exact_replay.R`: two invalid numbers could become both missing | Closed. `pin_audit_invalid_numeric` refuses invalid numeric text. Explicit missing tokens remain missing. The replay reproduces all 14,645 standings unchanged. |
| `pin_exact_replay.R`: price census walked pin keys and skipped absent tables | Closed for populated tables. Both path sets and both key sets are checked. Nonempty one-sided tables, duplicate keys and one-sided keys refuse with `pin_audit_price_population`. The baseline has no one-sided price rows. An empty pin table opposite an absent current table in `failures/run_abort` has no price rows and earns no table-equality credit. The 2,733 price pairs are unchanged. |
| `pin_port_attention.py:44`: duplicate grid mappings could overwrite | Closed. Duplicate raw grid rows or labels refuse with `PinAuditPopulationError`. The baseline has no duplicate raw grids; the direct and discrete counts are unchanged. |
| `pin_port_attention.py:72`: current-only committed run IDs could be omitted | Closed. Such IDs refuse with `PinAuditPopulationError`. The baseline has none; the direct and discrete counts are unchanged. |
| `pin_port_attention.py:137`: discrete population is filtered before counting | Stated limit. The 46,458 checks cover the 64 price-affected workloads selected from 87 captures. This is not a census of every discrete field. Widening that population would change the comparison's scope. The rerun retains 128 differences: 15 seed branches and 113 quantities. |
| `pin_port_bounds.py:134`: duplicate base keys pair by occurrence order | Stated limit. This older comparison pairs repeated base keys by row order. A base key alone need not identify a physical row; choosing another key needs field-specific work. The check found no duplicate raw grids or current-only committed ledger IDs in the baseline. That fact does not prove all base keys unique. The 12 supplementary kinds remain in class 5; no old bound closes them. |
| `pin_check_report.py:86`: port witness could mix sources | Closed. `PinAuditWitnessError` refuses a full witness assembled across sources. All 53 credited port records have a single coherent source. The evidence-only report rerun leaves all delta counts unchanged. |
| `pin_check_report.py:88`: capture credit uses row count and standing | Stated limit. This report does not independently join the capture's keys to all original recorded keys. Closing that needs the stored-table route below. Its baseline capture is 1,987 equal, 113 different and 37 unavailable; the historical report retains 603 unavailable original events. Comparison 2 independently supplies eight of these, leaving 595. The 109 differing original keys are separately joined to K31 in preparation 19. |
| `pin_owed_surfaces.R:14`: absent fingerprint input could become an empty vector | Closed. `pin_audit_fingerprint_input` refuses absent, null or invalid fingerprint input. Both arms supplied the fields in all six baseline cases. The current union rerun still matches all six; it does not rerun pin workloads. |

`--repair-evidence` reruns the report's evidence calculations in a fresh scratch input copy. It writes no table or earlier answer section. Guard probes and the unchanged-output comparisons are under `E:/ledgr-tmp/pin-port-all/prep19/`.

## Questions for the maintainer

Attributed to the fifth check's “For the maintainer” list at `origin/plan/release-v0.3.0:dev/release/v0.3.0/parity_table_check.md`. Its questions follow. A priced option is linked where it covers the proposed route; it does not price work outside that route.

| Question from the check | Corresponding priced option below |
| --- | --- |
| For the twelve supplementary kinds added to class 5, should the remaining prices, cash deltas and targets be closed by keyed endpoint comparisons first, followed by exact field rules only for the residual differences? | Unread stored values covers stored endpoint access. Exact residual field rules have no priced option here. |
| For K115/K117/K118, should grid-row alignment be supplemented by regenerating each build’s labels from its own original inputs and joining the retained returns and trades? | Authorized and completed in [preparation 31](targeted_investigations.md). |
| For K3/K4, should the inherited LDG-302 projections be closed by comparing both readers on keyed recorded equity, deriving the pin columns from stored equity where necessary? | Authorized and completed in [preparation 31](targeted_investigations.md). |
| For K83, should the 56 differing leaves be closed by tracing the 52 prices to their input bars and the four targets to their recorded decisions under each rule? | Authorized and completed in [preparation 31](targeted_investigations.md). |
| For the originally 603 unavailable deltas and remaining internal assertions, which original keys still need focused witnesses? Comparison 2 closes eight recovery deltas; 595 remain. | Unread stored values covers existing stored fields. See [preparation 31 estimates](remaining_pricing.md). |
| Should durable recovery and two-fold selection be closed by reusing the publication fault and private fold-list constructor with the recorded fixtures? | Comparisons 2 and 3 supplied both witnesses. See the integrated results below. |
| Which actual two-worker and unread stored fields should be closed through the existing worker sink and read-only keyed table access, where pin records exist? | Comparisons 1 and 4 reached the listed fields. Missing pin worker records remain unavailable. |
| Which witnesses survive the joint Cut 64 change, and which need repeating under the existing invalidation rules? | [Preparation 22](integrated_comparison.md) records the reruns. Applicability of comparisons 3 and 4 to the later release candidate remains to be assessed. |

The former locator-exclusion question is discharged by literal-location reruns. No relaxation, acceptance of remaining gaps or supported recommendation is implied. Earlier result files other than this table and the appended preparation 19 answer were left unchanged; no commit, push, branch or Git-configuration change was made.

The four options below retain preparation 18's planning estimates, not measured durations. None was built or run in preparations 18 or 19. Section 5 of the maintainer's 2026-12-30 decision authorizes all four. Preparation 20 ran the first two. Preparation 23 ran the other two under section 2 of the eleventh message. The pin digest condition, separate libraries/sessions and one-R-parent rule remain.

| Option | What would be written | What would be run | Rough price |
| --- | --- | --- | --- |
| Recovery after durable completion | A recorded-fixture adapter reusing the existing publication fault; keyed completion, run-status and economics comparison | Both recorded recovery attempts and a no-refold observation on the compared build, with the recorded run identity | 1-2 hours to prepare/review; 5-15 minutes of serial execution |
| Recorded two-fold selection | A thin adapter calling the existing private fold-list constructor with the recorded 24-hour gap and unequal two-fold windows; keyed scores, winners and test-run rows | Exact recorded folds and candidates, with the original seed and parameters, on pin/current in separate sessions | 1-2 hours to prepare/review; 10-30 minutes serial execution |
| Full two-worker traces | A worker-sink observation adapter limited to ledger events, all fills/lots, cash/position equity decomposition and all-pulse diagnostics; keyed comparison with actual pin worker records where available | The five named priority workloads with two workers; the parent recipe may launch its prescribed workers | 2-4 hours to prepare/review; 15-45 minutes execution; absent actual pin traces stay unavailable |
| Unread stored values | A read-only table/key/field inventory and comparator, with type and missing-side records; no persistent writes | Stored pin/current tables for the recorded P&L values, failed-attempt/failed-strategy rows and other fields omitted by the port | 2-4 hours to prepare/review; 10-30 minutes serial reads, subject to store availability |

## After the direct comparisons

Comparisons 1 and 2 ran on installed 40343f75. The before and after counts here are for those two comparisons only. Preparations 22 and 23 follow below. [Methods, counts by kind/workload and keyed evidence](direct_comparisons.md). Comparisons 1 and 2 found no unexplained change in their shared fields.

| Evidence class | Kinds before / after | Workloads before / after |
| --- | ---: | ---: |
| 1. Independently compared economic events | 8 / 18 | 92 / 93 |
| 2. Arithmetic conditional on those events | 36 / 36 | 63 / 63 |
| 3. Identity reconciliation | 8 / 8 | 5 / 5 |
| 4. Structural differences | 27 / 27 | 0 / 0 |
| 5. Outstanding coverage | 39 / 29 | 75 / 74 |

K96-K104 and K106 move to class 1. The ten kinds concern ten fields of one failed-strategy diagnostic row. K96 records its presence. K105, K107 and K108 remain in class 5 for absence only. Only `s5_recover_completion` changes workload home, from class 5 to class 1. The 118 kinds and 235 workloads are preserved. Internal coverage moves from 0/17/46 to 1/17/45 covered, partial and uncovered.

| Comparison by distinct key and field | Value agreements | Both missing | Attributed differences | Unavailable | Untested |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1. Stored values and 47 union keys | 2,358 | 566 | 1,910 | 15,179 | 0 |
| 2. Durable recovery | 206 | 46 | 0 | 0 | 0 |

The draft included paired absences in agreements. The corrected tables separate them. Before removing overlaps, [comparison 1](E:/ledgr-tmp/pin-port-all/prep20/review-1/stored/state_counts.csv) has 2,881 value agreements, 569 paired absences, 3,248 attributed differences, 18,404 unavailable and zero untested.

Of 47 recorded unions in 45 workloads, the product supplied two current unions through public precompute. Both differ at member and hash level. The other 45 were empty on the pin. The current empty-set control differs under Cut 55, LDG-3404, but current emptiness is unobserved because those recipes did not run. The pin and current checks use the same declarations for `witness_prefix_reads_sweep` and `witness_sweep`. They substitute `hold` without executing either sweep. See `40343f75:R/sweep.R:399,425,2158-2164` and [comparison 1](direct_comparisons.md#1-previously-unread-stored-values).

Comparison 1 reached 324 of 5,017 values per P&L field. The retained `failures` and `s2_cost_chain` stores lack commit IDs. All ledger columns and five equity columns match the `40343f75` captures. This binds values only. I found no preparation 6 log identifying the writer of these folders. The 570 P&L and 1,338 equity differences have keyed Cut 44 witnesses (LDG-3346/3347, `tickets.yml:13041`). The 10/18/69 unread K13/K14/K15 rows still lack current records, including failed restart rows. Comparison 2 adds 11 quantity agreements and [eight position delta agreements](E:/ledgr-tmp/pin-port-all/prep20/review-1/recovery/delta_coverage.csv) within the 206 agreements. This leaves 595 of the original 603 unavailable deltas.

Remaining unpriced work includes the K3/K4 two-reader comparison, exact residual rules and missing endpoints for the twelve supplementary kinds, K115/K117/K118 label regeneration and tracing the 52 prices and four targets in K83. Focused witnesses remain due for outstanding internal assertions and 595 unavailable deltas. The 45 unobserved current unions, missing endpoints, unported recipes and joint Cut 64 qualification still need separate work. This was the position after preparation 20. The integrated results and preparation 31 below supersede that list.

## On the integrated build 5bec69a3e

The [integrated comparison](integrated_comparison.md) found a change of behaviour against the pin. Cut 61, WS123, LDG-3444 (1305acead, integrated tickets lines 29985-29995) opens [four previously refused runs](E:/ledgr-tmp/pin-port-all/prep22/opened/refusals.csv). No other refusal changed. Cut 64, LDG-3448 (line 30218) withholds 16 previously differing rates. No further unowned change was found between the two current builds in the evidence compared. Preparation 31 subsequently reproduced the 139 walk-forward differences against the pin.

| Class | 40343f75 kinds / workloads | 5bec69a3e kinds / workloads |
| --- | ---: | ---: |
| 1. Independently compared economic events | 18 / 93 | 19 / 93 |
| 2. Arithmetic conditional on those events | 36 / 63 | 36 / 63 |
| 3. Identity reconciliation | 8 / 5 | 8 / 5 |
| 4. Structural differences | 27 / 0 | 27 / 0 |
| 5. Outstanding coverage | 29 / 74 | 28 / 74 |

The table above records preparation 22 before comparisons 3 and 4. Only K13 moves to class 1 for row presence on the integrated build. All 30 keys now have current rows. The added ten supply 50 matching values. Their 20 missing current P&L fields and 20 missing pin projections remain unavailable. Missing K14/K15 rows fall from 18/69 to 12/20. The 118 kinds and 235 workload homes are preserved.
The [new reader comparison](E:/ledgr-tmp/pin-port-all/prep23/review-2/integrated/reader_values.csv) has 1,241 value agreements, 386 paired absences and 440 unavailable pin fields. These overlap comparison 1. Its distinct stored and union counts are 3,243 agreements, 897 paired absences, 1,910 attributed differences and 14,081 unavailable. Comparison 2 retains 206 agreements and 46 paired absences. Neither has untested keys within its inventory.
All earlier tables retain their original scope. [Separate counts by workload and kind](E:/ledgr-tmp/pin-port-all/prep22/state_counts.csv) include both comparisons and both builds. The [reviewed pin port columns](integrated_comparison.md#results) supersede the historical port attribution counts. Partial price evidence leaves 129 columns open and complete reason replay closes four. Review 2 listed 523 observed column differences with incomplete attribution on each build. Preparation 31 and its first correction reconcile and close 24 label columns, leaving 499 observed differences with incomplete attribution. These are unresolved differences, distinct from missing evidence or unexecuted comparisons. The [corrected port](E:/ledgr-tmp/pin-port-all/prep23/review-2/integrated/port_review.csv) separates 82 paired absences from the former 11,082 integrated matches. The 11,000 remaining matches and 10,794 earlier matches count records. The opening joins confirm values in 142 integrated columns. The exact totals containing values are unknown. Integrated qualification remains a separate decision.

### After all four direct comparisons

[Comparison 3](direct_comparisons.md#3-recorded-two-fold-selection) ran on 5bec69a3e. Applicability to the later release candidate remains to be assessed. Both folds selected `large`. All 54 score values were reached. Six agree, 12 are missing on both sides and 36 differ and now reproduce on both arms. Including score metadata and test rows gives 1,554 value agreements, 762 paired absences, 233 differences, 530 unavailable and zero untested. Preparation 31 updates the attribution of the original 233 below.

| Comparison 3 | Verified seed fields | Reproduced prices | Downstream replayed | Downstream open |
| --- | ---: | ---: | ---: | ---: |
| [Review 2, seeds provisional](E:/ledgr-tmp/pin-port-all/prep23/review-2/walk/state_counts.csv) | 0 of 54 | 40 | 0 | 139 |
| [Preparation 31](targeted_investigations.md) | 54 of 54 | 40 | 139 | 0 |

[All 40 price roots](E:/ledgr-tmp/pin-port-all/prep23/review-1/prices/prices.csv) and [139 downstream fields](E:/ledgr-tmp/pin-port-all/prep31/1/single/keyed_values.csv) reproduce under Cut 44 LDG-3346/3347. The 115 test fields check the recorded opening buys, cost chain and fold carry. The other 24 changed training scores are exact conditional replays whose training events are assumed from fixed settings. Historical training events and their order remain unverified. In `origin/plan/release-v0.3.0:dev/release/v0.3.0/parity_check7.md`, reversing the assumed fill order for fold 2 small still reproduced all 139 values on both builds. All [54 seed fields](E:/ledgr-tmp/pin-port-all/prep31/3/run/seed_join.csv) now reproduce, replacing the provisional Cut 54 assignment. Cut 52 LDG-3378 separated the draws from strategy evidence. Cut 54 LDG-3394/3398 uses admitted fingerprints. Task 31's randomness conclusion rested on source inspection (`7f65733f:dev/lean_core/parity/loop_workloads_slice5.R:291-296`). As execution evidence, `origin/plan/release-v0.3.0:dev/release/v0.3.0/parity_check7.md` reports master-seed 3 versus 4 runs that changed all six draws per build while preserving all 54 scores, both winners, ten test equity rows and four ledger rows per build. Those runs were not repeated for this correction.
[Comparison 4](direct_comparisons.md#4-full-two-worker-traces) ran on 5bec69a3e. Applicability to the later release candidate remains to be assessed. Across 14 candidates there were 1,132 value agreements, 176 paired absences, 205 attributed differences, 46,146 unavailable pin fields and zero untested.
Every comparison 3 difference and each attributed comparison 4 difference also occurred on 40343f75. That establishes agreement between the current builds for those fields only.

| Class | Before 3 and 4, kinds / workloads | After 3 and 4, kinds / workloads |
| --- | ---: | ---: |
| 1. Independently compared economic events | 19 / 93 | 19 / 94 |
| 2. Arithmetic conditional on those events | 36 / 63 | 36 / 63 |
| 3. Identity reconciliation | 8 / 5 | 8 / 5 |
| 4. Structural differences | 27 / 0 | 27 / 0 |
| 5. Outstanding coverage | 28 / 74 | 28 / 73 |

Only `s5_walk_forward_costs` moves from class 5 to class 1. Its earlier listing describes 40343f75 before the authorized adapter. The five worker workload homes stand. At that stage K83 stayed in class 5. There are still 118 kinds and 235 workloads.

### After preparation 31

[Five targeted checks](targeted_investigations.md) update the evidence on 5bec69a3e. All 233 comparison 3 differences have named owners, up from 40 demonstrated, 54 provisional and 139 open. The 24 changed training scores have conditional attribution under assumed events. The checked test opening, cost chain and carry account for the other 115 downstream fields. These results establish attribution only at the verified keys within those limits.
The 716 generated label occurrences move K115/K117/K118 from outstanding coverage to identity reconciliation. The original 650 identity checks remain a separate inventory. K3/K4 retain missing endpoints and K83 retains a whole-payload obligation. No workload changes home.

| Class | Before, kinds / workloads | After, kinds / workloads |
| --- | ---: | ---: |
| 1. Independently compared economic events | 19 / 94 | 19 / 94 |
| 2. Conditional arithmetic | 36 / 63 | 36 / 63 |
| 3. Identity reconciliation | 8 / 5 | 11 / 5 |
| 4. Structural differences | 27 / 0 | 27 / 0 |
| 5. Outstanding coverage | 28 / 73 | 25 / 73 |

[Pricing and release claims](remaining_pricing.md) now exclude all 24 verified label columns from the historical 523 observed differences with incomplete attribution. Reconciliation by case, table and column matches all eight paths for each of K115/K117/K118, including each column's differing count, to the 716 verified label occurrences on each build. The remaining 499 observed differences comprise 316 numeric columns, 22 K83 payloads, 141 compound records and 20 shifted diagnostics. K83's 56 numeric witnesses leave all 22 whole-payload attributions open. Earlier inventory CSVs retain their historical counts.
### Observed differences, untested work and unavailable evidence

| Scope | Observed differences or untested work | Evidence unavailable |
| --- | --- | --- |
| Walk-forward selection | All 233 differences have attribution within the stated limits. The 24 changed training scores remain conditional on assumed events; historical training fill order is unverified. | 530 walk-forward fields, including implicit storage and completion endpoints. |
| Port | [Preparation 34 second pass](whole_columns.md#second-pass) confirms 363 of 499 columns, including 34 conditional witnesses that consume differing non-price operands and the conditional tight_cash price witness. It leaves 116 unresolved and retains 20 unavailable. All requested kinds were reached. | The 20 comparisons pair pin storage with an integrated completed-run reader capture. The check record reports both builds stored the diagnostic and both openers refused. |
| Stored and reader evidence | Both K3/K4 rules were checked. Missing live-reader endpoints remain outside the comparison. | Missing stored endpoints, 595 original deltas and the identity of the writer of the retained `failures` and `s2_cost_chain` stores. |
| Unions | [Preparation 34](union_sweeps.md) ran both original pin sweeps and reproduced all 23 table digests. Both unchanged strategies are refused at integrated admission under Cut 52 LDG-3377. Original-sweep execution parity remains untested. | The other 45 current unions remain unavailable. |
| Workers | Whether tracing affected scheduling, evaluation order or transient private state. | 46,146 pin worker fields. |
| Remaining scope | Outstanding internal assertions, unported recipes, joint qualification and applicability to the later release candidate. | Missing endpoints remain outside the equality counts. |

The four remaining groups comprise observed differences with incomplete attribution, untested behaviours and unavailable evidence. The revised estimates in [remaining_pricing.md](remaining_pricing.md) allocate strategy admission and record discovery once to the internal-assertion and recipe group. The other ranges cover only additional work using those shared results. No combined total has been measured. Each release claim is limited to the verified keys or assertions on a compared build. Release-candidate comparison remains mandatory. Neither missing evidence nor unresolved differences count as agreement.


### After preparation 34

The commissioned [original union sweeps](union_sweeps.md) ended with two integrated admission refusals for the captured `kept` environment. The pin scanner missed `kept` in the original strategy, and its implementation separately allowed resolved mutable objects at Tier 2. The stricter integrated contract explicitly refuses implicit captured data (contracts.md lines 2832 to 2841), with the binding rule in 0e07ad5a9 and activation in 36d210b87, Cut 52 WS86 LDG-3377 (tickets.yml lines 25692 to 25709). This is a contracted compatibility change. A present-day expression requires a rewritten recipe and earns no original-execution credit. Both original pin sweeps reproduced their full retained digests. No original integrated sweep or prefix observer ran. See `origin/plan/release-v0.3.0:dev/release/v0.3.0/parity_check8.md`.

The [499-column first pass](whole_columns.md) matched existing witnesses in the required priority and then stopped because 303 columns remained unresolved. It confirmed 176 attributions and recorded 20 unavailable public-reader columns. No independent agreement is credited to a missing side. The earlier 499 count is the input inventory, now partitioned below.

| Priority | Confirmed attribution | Unresolved observed difference | Unavailable evidence |
| --- | ---: | ---: | ---: |
| 316 numeric columns | 129 | 187 | 0 |
| 141 compound records | 47 | 94 | 0 |
| 20 shifted diagnostic columns | 0 | 0 | 20 |
| 22 K83 payloads | 0 | 22 | 0 |
| All 499 | 176 | 303 | 20 |

K18, K21 and K23 move from class 5 to class 2 because every differing event in their 50, 50 and 27 columns has the two-sided conditional price replay. Two K46 columns close but one remains unresolved, so that kind stays in class 5. The 47 K81 confirmations establish the full canonical attribute name vectors and their known additions and removals. K81 was already structural in class 4. No workload changes home.

| Class | Before preparation 34, kinds / workloads | After, kinds / workloads |
| --- | ---: | ---: |
| 1. Independently compared economic events | 19 / 94 | 19 / 94 |
| 2. Conditional arithmetic | 36 / 63 | 39 / 63 |
| 3. Identity reconciliation | 11 / 5 | 11 / 5 |
| 4. Structural differences | 27 / 0 | 27 / 0 |
| 5. Outstanding coverage | 25 / 73 | 22 / 73 |

The taxonomy still has 118 kinds and 235 workload homes. The 303 unresolved columns comprise K19 (52), K20 (50), K28 (48), K79 (47), K82 (47), K83 (22), K32/K34 (11 each), K38/K40 (six each), K26 (two) and K46 (one). [Each key and up to three examples](E:/ledgr-tmp/pin-port-all/prep34/columns/verified/unresolved.csv) remain recorded in the first-pass evidence.

The 20 unavailable comparisons pair pin storage with an integrated completed-run reader capture that skipped diagnostics when its opener refused, including key `a0-failures-bad/1`. In the fresh runs reported in `origin/plan/release-v0.3.0:dev/release/v0.3.0/parity_check8.md`, both builds stored this failed-strategy diagnostic row, and both openers returned `ledgr_run_not_complete`. The retained comparisons lack comparable endpoints; this capture asymmetry does not establish a product difference in row retention. K83's 56 numeric witnesses do not close its 22 whole-payload differences. The typed comparison retained 31 encoded differences whose historical codec lengths were invalid after capture sanitization. Those differences remain unresolved.

The stop precludes deeper investigation in this run. Internal assertions and unported recipes, missing endpoints, deltas and worker evidence were not commissioned or started. The release-candidate comparison remains mandatory. All earlier preparation files keep their historical scope.


### After preparation 34, second pass

The second pass reached all 303 previously unmatched columns. Check 9's correction adds eight confirmed columns to the original 179. Of the original 179, 34 consume differing non-price operands and supply conditional arithmetic witnesses, with 36 when counting attached but unused equity. See the [second-pass report](whole_columns.md#second-pass) and [operand joins](E:/ledgr-tmp/parity-check-9/inputs.csv).

| Second-pass population | Confirmed attribution | Unresolved observed difference | Unavailable evidence |
| --- | ---: | ---: | ---: |
| K19 and K26 cash delta | 54 | 0 | 0 |
| K20 and K28 prices | 98 | 0 | 0 |
| K32/K34/K38/K40 targets | 34 | 0 | 0 |
| K46 ledger price | 1 | 0 | 0 |
| K79 and K82 typed members | 0 | 94 | 0 |
| K83 whole payloads | 0 | 22 | 0 |
| Second pass, 303 columns | 187 | 116 | 0 |
| All 499 columns | 363 | 116 | 20 |

The [corrected numeric evidence](E:/ledgr-tmp/pin-port-all/prep34/second/report-notes/numeric_cells.csv) reproduces 27,142 side values. The named Cut 57 posting-order and Cut 54 seed changes merit explicit compatibility disclosure. K20 `tight_cash/run` closes under Cut 44 LDG-3346/3347 with a conditional price witness for the four insufficient-cash rejections. The 20 unavailable reader comparisons retain their historical scope.

| Class | Before second pass, kinds / workloads | After correction, kinds / workloads |
| --- | ---: | ---: |
| 1. Independently compared economic events | 19 / 94 | 19 / 94 |
| 2. Conditional arithmetic | 39 / 63 | 47 / 63 |
| 3. Identity reconciliation | 11 / 5 | 11 / 5 |
| 4. Structural differences | 27 / 0 | 28 / 0 |
| 5. Outstanding coverage | 22 / 73 | 13 / 73 |

K20, K26, K28 and K32/K34/K38/K40 move to class 2 with the scoped arithmetic and authored branch witnesses. K46 moves to class 4 because its final unmatched column is explained by the contracted posting order. K19 moves to class 2 for the arithmetic witnesses and records its two posting-order columns separately. The taxonomy retains 118 kinds and 235 workload homes.

K79 has 260 of 1,760 members attributed, K82 has 1,469 of 3,488 and K83 has 56 of 312. All 116 compound columns retain residue. The 171 attributed K82 order members have ordered witnesses. For 20 worker-path members, the local order witness uses retained captures together with check 9's independent verification. LDG-3409 is cited at tickets.yml line 27780 in the regenerated K81 and typed member rows. The [corrected report](E:/ledgr-tmp/pin-port-all/prep34/second/report-notes/columns.csv) labels historical unresolved counts separately. Release-candidate comparison remains mandatory.
