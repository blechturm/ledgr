# Independent check: the parity table against the pin outcomes (2026-12-29)

Role: record. Commissioned by the release lead from an independent Codex
session on `dev/audit/ws3_ws9/parity/maintainer_table.md` at `dca5a3f0` on
`audit/ws3-ws9-v0.3.0`. The session reran the priority analysis, recomputed
the pin rerun digests, substituted single defects into captured rows and
ran both restart recipes on the installed build `40343f75`. Its answer
follows verbatim.

**Release lead's reading.** The table does not stand as a basis for the
maintainer's parity disposition.
- **Bounds.** No multiplier is fitted, but the derivations take inputs from
  the outputs under test, and in the workloads with risk and holding
  feedback the bound grows until it admits ordinary execution errors: in
  `s2_sizing_combo` it reaches 1,319.95 by the last date and a one-dollar
  error in final equity passes. "Attributed by bound" is therefore not
  evidence for those rows. They need an exact replay of the owned rule to
  the recorded value, as the sizing chain already has for its 324 values,
  or a bound that a realistic defect would exceed.
- **Restarts.** Both recipes port faithfully with caller-scoped fault
  injection and go from failed to done with the same strategy, parameters,
  run ID and seed. The parameter repair in the port was the cause of the
  refusal, not the product.
- **Port effects.** Twenty-one of the 26 projection kinds omit values the
  pin recorded. None has a complete alternate comparison.
- **Identity.** "Lack their original inputs" is too strong: the inputs of
  five non-feature workloads are recoverable; 490 changed occurrences are
  unreplayed.
- **Coverage.** Of ten sampled engine-internal workloads, each has a public
  counterpart for its economics and an uncovered internal assertion; two
  public paths are uncovered outright (recovery after durable completion,
  two-fold walk-forward selection).
The counts and the pin reruns reproduce. No parity requirement is relaxed.
The campaign owner revises the evidence and the table before the
maintainer is asked for a disposition.

---

TABLE DOES NOT STAND

The counts mostly reproduce, and both restart workloads can be ported without changing run identity. The bounds classification needs revision. Some late bounds admit ordinary execution errors, and several comparisons use reconstructed witnesses or omit recorded fields.

1. Bounds

I reran the priority analysis and reproduced `kind_rows.csv` and `all_sweep_numeric_rows.csv` byte for byte. I also reproduced the independent 324/324 literal sizing checks in `pin_port_prices.R` and the 558 history-element checks in `pin_port_history.R`.

I found no residual multiplier fitted to the observed differences. The reports disclose corrections made after initial runs, including changing the cash ULP scale from event delta to balance. The four-ULP multiplier stayed fixed. The derivations still depend on outputs under test. `pin_port_bounds.py:183–185,206–228,272–318` takes initial cash and subsequent cash deltas from output, can derive a price bound from emitted prices when the fixture-price check fails, and uses emitted equity in the risk cap without checking equity against reconstructed cash plus positions. These are conditional propagation checks. The independent sizing replay is stronger evidence within its own scope.

For positive finite bounds, the percentiles below are min, p25, p50, p75, p90, p95, p99 and max. Exact zero-bound pairs are excluded. The sweep rows overlap the kind rows.

- `kind_rows.csv`, 9,634 scalar ratios among 14,645 rows in the 36 kinds: 0, .00574, .08886, .57670, .99996, .99998, .999997, .999999. Above .5: 2,581. Above .99: 1,789.
- `all_sweep_numeric_rows.csv`, 1,886 ratios among 3,601 cells: .0000047, .04809, .15739, .39236, .99952, .99998, .999991, .999994. Above .5: 380. Above .99: 210.
- K53, replayed separately because the kind file stores reason rows: 558/558 above .5, 552/558 above .99, median .999993.

I substituted single defects in captured rows and compared them with the saved thresholds. These counts describe the affected cells; other checks may catch the same fault.

- `s2_cost_chain` caught a fee deferred one pulse in all 197 tested cash and 197 equity cells, and a next-bar mark substitution in 287/287 equity cells.
- `s2_sizing_batch` caught every tested one-unit fill error. A deferred fee fit 3 cash and 4 equity bounds. A FIFO lot swap fit one fill and one trade P&L bound, B event 33, with a .13504 difference against .14389.
- `s2_sizing_combo` and `s2_sizing_risk` each admitted four one-unit ledger quantity errors, four position-delta errors, four fill quantity errors and two trade quantity errors (K30/K31/K44/K45). Each admitted four next-bar marks in both equity and position value. FIFO swaps fit four fill and four trade P&Ls in combo, and three each in risk. In combo, deferred fees fit 7 cash and 8 equity bounds. Direct fee cells caught every tested deferral. Previous-bar fill prices failed all 60 batch and 74 combo fill/trade price tests.
- Growth is material. Combo’s K17 bound rises from 3.64e-12 on Jan 4 to 1,319.95 on Feb 2, and risk reaches 1,156.90. Recomputing the graph with a $1 final-equity error still passed in combo, risk and batch. By comparison, the 300-pulse cost-chain ends at 3.12e-6 and rejects $1. The risk/holding feedback drives the loss of sensitivity. I did not inject these defects into the engine itself.

2. Restarts

I ran both recipes on installed `40343f75`. The original `getOption()` implementations refuse at experiment construction with `ledgr_strategy_tier3`, under LDG-3374 and `contracts.md:2855–2866`. The existing adapter reaches the day-five fault, then hits `ledgr_run_hash_mismatch` because `.pin_option_2` changes (`pin_port_all.R:121–131`, `R/run-registration.R:77–81`, `contracts.md:2371–2379`).

I then used the caller-scoped `withRestarts()` / `findRestart()` fault injection already used in `tests/testthat/helper-workloads.R:327–353`. Only the fault trigger changed. Both retained the same strategy, parameters, run ID and seed across attempts and went `FAILED` → `DONE`. Shared second-attempt values matched, including ten equity rows each and six ledger events for opening versus four for plain. Raw tables and projection-only columns remain outside that comparison. The fresh restart follows `contracts.md:2129–2132`.

3. Six kinds labelled “reading only”

- K54 `source_fact_id`. Cut 57 predicts changed IDs and reordered ledger rows. The `s4_acq_held` economic permutation is evidenced. Exact attribution needs every old/new fact ID regenerated and joined to its economic fact. I did not replay the IDs.
- K77 `execution_seed`. Cut 54 predicts the demonstrated `dense_risk_features/loose` change and its 15 discrete effects. The 44 differing sweep paths still need both seed formulas evaluated on every effective candidate record, including port captures. I did not replay the full seed column.
- K78 `risk_chain_hash`. I joined the saved dual-rule replays to the actual sweep column. All 87 candidates matched on each arm. The reading-only label is stale.
- K85 `params`. I checked all 87 candidate pairs with types preserved. Root-key order and `.pin_port` explain the observed differences. The unchanged-grid replay matches 47/47 pin and 41/47 current paths. Proving equivalence of the six repairs still requires checking the added values against the original closure captures.
- K93 `feature_fingerprints`. The saved feature replays explain eight of ten changed occurrences. I reproduced both remaining `dense_risk_features` current records from their fixture. The two pin-side fingerprint lists still need regeneration.
- K116 `feature_params`. All 87 candidate pairs preserved typed values. The 16 changed feature-route records differed only in root-key order, as Cut 54 predicts.

4. Projection effects

I classified the 26 CSV kinds by the actual missing information. Zero have complete alternate comparisons in the table’s evidence. Twenty-one omit pin values: K1–K2, K13–K15, K59–K61 and K96–K108. Three are current-only outputs (K3, K4, K29). K109 reports zero decision rows on both sides and K110 is a tag lookup on a run that never existed. `failures/run` reconciles the 14 healthy diagnostic rows; its failed strategy row remains unread. Conditions and fill P&L provide partial evidence for some omissions. My restart test covers the missing second-attempt fills, trades and metrics in K59–K61.

5. Pin reruns

I recomputed all 56 and 62 digests from the original RDS tables and matched both digest columns in the saved `table_digests.csv` files. Both before/after inventories match byte for byte, and all 1,115 installed pin files still match their recorded size and mtime. The manifests cannot establish historical byte identity. I verified all 15 extracted recipe files against `e3751521` and traced execution to the installed pin. I found no later product-code load. The historical recipes temporarily rebind snapshot construction and worker dispatch in memory (`loop_workloads_features.R:54–65`, `loop_workloads_slice5.R:390–396`). “Without any change” should specify the on-disk library. I did not rerun the ten workloads.

6. Unexplained identities

K79–K82 remain open. The inventory leaves 490 changed occurrences across the nine fields unreplayed on each arm. “Lack their original inputs” is too strong. The pin digest matches already establish recoverable recipes for five non-feature workloads, and recorded grids, configs and fixture builders supply inputs. I regenerated current identity attributes and candidate provenance for `dense_risk_features`, `s2_sizing_sweep` and `s3_missing_sweep`. The remaining pin replays and any genuinely unavailable preimages still need to be identified by key.

7. Counts and wording

The CSVs support 235 total, 155 newly ported, 118 = 27 + 41 + 10 + 36 + 4 classified kinds, and 3,601 = 1,218 metric + 1,952 return/equity + 431 trade cells. I counted 46,458 / 2,362 / 9,058 discrete comparisons with 15 / 0 / 0 differences. All 47 candidate orders match by grid coordinate. Sixteen feature candidate IDs changed. The two workloads with no reported differences agree on refusal paths.

The five crossover equalities cover 480 shared-column comparisons on `4bbd890d`, with ten raw tables omitted (`README.md:125–150`). I found no crossover rerun on `40343f75`. Of 26 reader-open refusal workloads, 25 have explicit missing raw counterparts, including the two restarts. `s5_compiled_durable` never registered a run. Another 1,239 table/path entries were excluded in `_not_compared.csv`. The priority analysis uses current serial and committed witnesses gated by retained equity and close P&L/time. It does not directly compare full current two-worker traces.

8. Ten engine-internal workloads

I traced the `pin_port_classes.csv` entries behind `pin_port_map.md:72–92` to their pin recipes. I did not execute these internal workloads.

- `s2_sizing_prefix` and `s3_sched_prefix`: sizing and scheduled skips are public and have ported witnesses (`s2_sizing_batch`, `s3_skip_stop`). The forced unfinished prefix is uncovered.
- `s4_prefix_dividend_run` and `s4_prefix_opening_run`: public final economics are covered by `s4_dividend` and `s4_opening`. The in-flight prefix observations are uncovered.
- `s4_capacity_fill`: the public refusal is covered by `s4_capacity_fill_run`. The memory-prefix assertion is uncovered.
- `s4_basis_unknown`: the context consequence can be observed through a strategy. The private opening-basis override is uncovered by `s4_basis_known`.
- `s4_carried_lots`: carried-lot economics are publicly observable through walk-forward results. The carried FIFO opening is uncovered.
- `s5_compiled_costs`: `s2_cost_chain` covers public cost economics. The recorded native-dispatch assertion is uncovered.
- `s5_recover_completion`: recovery is publicly observable on repeat. No ported workload covers a failure after durable completion followed by recovery.
- `s5_walk_forward_costs`: fold scores, selection and committed test results are publicly observable. The two-fold selection path is uncovered.

For the maintainer

- Require independent endpoint reconciliation or a fault-sensitive bound wherever the current graph admits realistic errors.
- Replace the restart parameter repair with caller-scoped fault injection and include both successful attempts in the release comparison.
- Finish the fact-ID, seed, closure-capture and remaining pin fingerprint checks, and update the status of the reconciled fields.
- Decide how to verify the omitted stored values and the actual worker paths, including failed and incomplete run evidence.
- Replay the recoverable identity inputs and identify any genuinely unavailable preimage by occurrence.
- Decide which uncovered internal witnesses remain release obligations, including walk-forward selection and completion recovery.
- Repeat the comparison on the joint Cut 64 candidate, including the five crossover workloads.
