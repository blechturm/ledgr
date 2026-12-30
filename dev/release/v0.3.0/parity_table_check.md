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

---

# Independent check of the exact replay (2026-12-29, late evening)

Independent Codex session on `dev/audit/ws3_ws9/parity/pin_exact_replay.R`
and the revised table at `a0b5d522`. It read the script, reran it
(14,645 of 14,645 reproduced), and injected single defects into scratch
copies of the captured tables. Verbatim below.

**Release lead's reading.** The replay is real evidence and it is weaker
than "14,645 rows exact". It does not stand as independent proof for all
of them.
- **What it proves:** given the current build's event sequence and, in 57
  workloads, its fill quantities, the prices, fees, cash and equity follow
  from the fixture under the pin's rounded-price rule to the pin's
  recorded values, and without that rule to the current values, by literal
  equality. Cut 44's rule is implemented as documented. With the
  comparison targets refreshed, it flags most injected defects.
- **What it does not prove:**
  - 6,154 rows depend on fill quantities and opening lots read from the
    current build's ledger. The replay does not derive them, and the
    discrete comparison omits fill quantity. They need the pin-against-
    current comparison of those quantities shown per workload.
  - 328 of 390 reason-text checks copy the current value into both arms.
    That is a copy check.
  - 1,061 rows are equal because both sides are missing.
  - The replay compares against saved comparison columns. A changed table
    does not change them, so the targets must be regenerated from the
    tables on every run.
  - A previous-bar fill price in two workloads and a pin-side quantity
    defect passed, because the corrupted fields lie outside the 36 kinds.
    Whether another comparison covers those fields must be shown.
  - Two further differences between the arms (live lot quantities
    re-summed; a copied disposition price rounded) need their own
    attribution, though neither changes a comparison here.
No behavioural difference was found. No parity requirement is relaxed.

---

REPLAY DOES NOT STAND

**1. Inputs.** I read `pin_exact_replay.R` end to end.

- Fixture bars supply `instrument_id`, `ts_utc`, `open` and `close`. History uses the last three closes per instrument, with a two-bar SMA for `s3_hist_offset_feature` (lines 74–86, 275–284).
- Hardcoded recipe inputs supply opening cash, spread, fixed and notional fees, risk caps, sizing pulses, weights and investment fraction. Metric constants include the risk-free rate, 252 periods and the exposure cutoff (33–46, 59–74, 166–170, 204).
- Current `now` tables or candidate `probes` supply ledger `event_seq`, `ts_utc`, `event_type`, `instrument_id`, `side`, `source`, `qty`, `price`, `fee`, `cash_delta` and `position_delta`. Fill arithmetic replaces several of those fields. Opening events retain their supplied quantity and price. Equity supplies the pulse grid. Fills supply `event_seq` and `action`, with trades selected from `CLOSE` fills. Diagnostics supply `diagnostic_seq`, `ts_utc`, `decision_ts_utc`, `instrument_id`, `stage`, `event_seq`, `quantity`, `position_before`, `position_after`, `price`, `target_before_risk`, `target_after_risk`, `mark_source` and `reasons`. Several act as presence checks or hold markers. `public_completion` supplies `complete_performance` (48–54, 88–219).
- The inventory supplies `kind`, `workload`, `path`, `table`, `column` and `key`. Row keys use available run/candidate IDs, timestamps, instrument IDs, sequence fields and metric names. The candidate-label CSV maps recorded labels to current probes. The run label also selects the dense-risk cap. The pin’s economic values enter only as the CSV’s `recorded` comparison column. Current targets likewise come from the CSV’s `current` column, so changing a captured table alone can leave its comparison target stale (9–12, 19–25, 227–263, 301–309).
- **328 of 390 K53 checks copy the current reason into both arms**, including 42 empty strings. The current comparison for those rows is a copy check. The other 62 strings are rebuilt from bars. I found zero finite diagnostic quantities using the direct copy fallback in the inventoried rows (187–190, 269–284).

**2. Literal comparison.** Numeric targets are parsed as doubles and compared with `==`. There is no `all.equal`, comparison tolerance, `signif` or rounding of target doubles. `sprintf("%.17g")` logs numeric results. K53 reconstructs text with `format(..., digits = 17)` and compares strings. Both-NA counts as equal. I counted **1,019 paired numeric missings** and **42 paired empty K53 strings** (1,061 rows with blank endpoints). The 36-kind filter is explicit. `match()` takes the first match and some indexed lookups can yield an `NA` that passes against missing targets. The baseline had no duplicate lookup keys, unmatched fill links or missing metric, return or trade lookups (18–30, 286–312).

**3. Defects.** R reproduced **14,645/14,645**, using a scratch copy with only the output-path guard changed. I injected isolated output defects into scratch table copies and refreshed the affected inventory cells where present. The counts below are **pin/current rows flagged**. Zero means the defect passed.

| Workload | Fill +1 | Fee delayed | Next-bar mark | FIFO swap | Previous-bar fill price | Cash +$0.01 |
|---|---:|---:|---:|---:|---:|---:|
| `s2_sizing_combo` | 4/4 | 7/7 | 3/3 | 2/2 | 3/3 | 1/1 |
| `s2_sizing_risk` | 4/4 | No fee | 2/2 | 2/2 | **0/0** | 1/1 |
| `s2_sizing_batch` | 4/4 | 7/7 | 3/3 | 2/2 | 3/3 | 1/1 |
| `s2_cost_chain` | **0/609** | 2/2 | 1/1 | No eligible two-lot close | **0/0** | 1/1 |

The passing price defects were risk event 4 and cost-chain event 7. The passing pin quantity defect was cost-chain event 1. Those corrupted fields were outside the selected inventory. The 609 current quantity flags were downstream mismatches after the replay consumed the bad quantity. With the saved CSV endpoints left untouched, every applicable table-only injection passed except that current quantity case. These were capture-level tests.

**4. Fixed quantities.** The 57 workloads without quantity feedback contribute 7,603 rows. Perturbing their supplied fill quantities demonstrated dependence in **6,154** rows:

- K16 1,272, K17 1,252, K22 396, K24 396, K25 252, K27 694.
- K33 4, K35 3, K36 3, K37 4, K84 29, K86 417.
- K87 32, K88 32, K89 24, K90 32, K91 32, K92 24, K94 626, K95 626, K114 4.

Zero rows used non-instrument cash. The discrete check compares **185 sizing-helper quantities** (101 in these workloads) and checks fill instrument, side and time. It omits fill quantity (`pin_port_attention.py:165–175`). Separate port records do compare some quantities, including all 313 cost-chain ledger and fill quantities (`pin_port_all_40343f75.csv:386,464`). The replay leaves the derivation of fixed fill quantities and opening lots unverified.

**5. Cut 44.** The old rule rounds imported prices and the final booked fill price to eight decimals. Fees use the transformed price before booking round. The replay implements those rules for its fixture prices. The sources agree (`contracts.md:801–807,1316–1322`, `tickets.yml:8668–8679,8896–8903`, `NEWS.md:273–287`, pin `cost-model.R:415–432`). Two additional switches exist. The current arm re-sums live FIFO quantities (line 131, Cut 44 LDG-3353, `tickets.yml:8524–8529`). The rounded arm also rounds a copied disposition price (line 107), which needs separate attribution if used. Forcing either reduction on both arms changed zero comparisons, and the inputs contained no dispositions. Fee rounding, FIFO match order and cash/equity summation order are shared.

**6. Coverage.** I matched the earlier `kind_rows.csv` to the fresh `exact_rows.csv`. All 14,645 original keys and rows were present exactly once. `pin_exact_replay.csv` matched the checked-in 458 kind/workload aggregates. It contains aggregate counts rather than individual keys.

**7. Restart.** Both recorded recipes went `FAILED` → `DONE`. The pin configuration bytes and hashes matched across attempts. The current port reused one strategy and experiment per recipe, empty params, the same run ID and seed 21 (`pin_check_restart.R:15–39`, `restart_status.csv`). I recomputed the completed shared-column comparisons from saved tables. Both matched by value across equity, ledger, diagnostics, fills, trades and metrics. Failed-attempt raw rows and projection-only columns remain outside that check.

**For the maintainer.** The replay reproduces the selected saved values and catches many pricing and accounting defects when the comparison targets are refreshed. Its evidence is conditional on the captured event inputs and inventory coverage. The copied reasons and the quantity and price defects that passed prevent treating all 14,645 matches as independent parity proof.

---

# Independent check of the repaired evidence and the five-class table (2026-12-29, night)

Independent Codex session on `audit/ws3-ws9-v0.3.0` at `137a942e`. It reran
the replay and the direct comparator, regenerated the earlier reviewer's
substitutions and added two of its own, recomputed the locator reruns'
digests, and read the tests behind the uncovered engine-internal
workloads. Verbatim below.

**Release lead's reading.** The repair holds where it was aimed, and the
table does not stand yet. What remains is a short, specific list.
- **Holds:** the quantity comparison (1,859 ledger and 1,859 fill-reader
  quantities literally equal in the 57 supplied-quantity workloads); the
  counts (13,298 conditional, 286 direct reason strings, 1,061 both
  missing); the refusals on stale targets and bad keys; all 44 earlier
  substitutions flagged; the locator reruns under the unchanged digest
  rule (90 of 90 and 388 of 388; 650 identity matches); the class
  inventories (8, 48, 11, 30, 21 kinds); none of the eight class 1 kinds
  rests on the replay.
- **Does not hold:**
  1. one new substitution passes on both arms: a ledger `position_delta`
     changed by one alone, because the direct comparator checks that field
     only for opening lots;
  2. some class 2 kinds still rest on the earlier bounds (some K19, and
     K32, K34, K38, K40), and K26's eight-decimal agreement does not
     establish the cash-delta rule; twelve supplementary kinds need
     field-specific evidence;
  3. class 3 credits three kinds (K115, K117, K118) by aligning labels
     without regenerating them;
  4. class 4 has two kinds without an owning cut (K3, K4) and one whose
     payload leaves lack a literal comparison (K83);
  5. the table still states 15 discrete differences; with fill quantity
     included the run flags 128 of 46,458 (the 15 and 113 quantity
     differences in the workloads with sizing feedback);
  6. 3,602 numeric pairs and 24 price pairs that the replay covers are
     directly equal between the pin's record and the current build, so
     they need no reconstructed arithmetic and belong in class 1.
- **Useful for the maintainer's disposition:** for each group of the 46
  uncovered engine-internal workloads, the current test that covers the
  behaviour and what stays open; both public obstructions are confirmed,
  and each has a passing current test of the behaviour on a different
  fixture.
No behavioural difference was found. No parity requirement is relaxed.

---

**DOES NOT STAND**

The repaired replay reproduces its scoped results. The table still credits some differences supported only by the earlier bounds, and one additional substitution passed on both arms.

### 1. Replay

- I reran the replay and direct comparator. In the 57 supplied-quantity workloads, 1,859 ledger quantities and 1,859 fill-reader quantities compare literally equal, with zero opening lots. Each 1,859 includes 977 committed-run rows and 882 committed candidate-witness rows. Across 87 captures, the quantity counts are 3,899 equal, 226 different and 61 unavailable.
- Fill quantity is now discrete at `pin_port_attention.py:166`. The updated discrete run flags **128 of 46,458**, comprising the earlier 15 seed-branch differences and 113 fill-quantity differences. `maintainer_table.md:27` still gives the historical 15.
- Fresh output matches the owner’s `exact_rows.csv` byte for byte. It contains **13,298 conditional exact**, **286 directly equal reason strings**, and **1,061 both missing**. The latter includes 1,019 numeric pairs and 42 empty reason pairs. The other 62 reason strings were rebuilt from bars.
- On scratch copies, stale targets, duplicate and unmatched endpoint keys, a missing endpoint column and a missing fill link refused. The endpoint gate reads both tables on each run. The separate direct comparator reports one-sided keys as unavailable.
- Cut 44 / LDG-3353 owns the live-lot re-sum at `pin_exact_replay.R:146`. The 63 workloads’ captured ledgers, memory events and candidate probes contain zero dispositions. Removing the copied-price calculation is right for this scope. A valid injected disposition refused at line 122.

### 2. Substituted values

I reproduced the owner’s reruns and regenerated the earlier reviewer’s exact substitutions. Counts are **replay / supplemental price / direct rows flagged**. A single triple applies to both arms. Arrows show pin → current. A row can appear in more than one check.

| Workload | Fill +1 | Fee next pulse | Next-bar mark | FIFO swap | Previous-bar price | Cash +$0.01 |
|---|---:|---:|---:|---:|---:|---:|
| `s2_sizing_combo` | 4/0/2 | 7/0/0 | 3/0/0 | 2/0/0 | 3/3/0 | 1/0/0 |
| `s2_sizing_risk` | 4/0/2 | No fee | 2/0/0 | 2/0/0 | 0/3/0 | 1/0/0 |
| `s2_sizing_batch` | 4/0/2 | 7/0/0 | 3/0/0 | 2/0/0 | 3/3/0 | 1/0/0 |
| `s2_cost_chain` | 0/0/2 → 609/0/2 | 2/0/0 | 1/0/0 | No eligible close | 0/3/0 | 1/0/0 |

All 44 applicable earlier cases flagged, including risk price event 4, cost-chain price event 7 and cost-chain quantity event 1. Two additional substitutions at `s2_cost_spread/run`, event 1:

| Substitution | Pin | Current |
|---|---:|---:|
| Ledger `position_delta` +1 only | **0/0/0** | **0/0/0** |
| Fill-reader `qty` +1 only | 0/0/1 | 0/0/1 |

The first is a gap in the repaired checks. The replay derives fill deltas from quantity and the direct comparator checks `position_delta` only for opening lots. The older port CSV already has a literal comparison of all 313 `s2_cost_spread` ledger deltas.

### 3. Locators

I recomputed the recorded digests and matched both saved digest columns, **90/90 overflow and 388/388 fact tables**. The recorded digests also match the earlier gates. `pin_capture_probe.R:64` still hashes all keyed columns and their recorded types, including both locator fields. I reran the joins and reproduced 650 pin identity matches, 54 fact references per arm and 23 equal fact multisets.

Both supervisors point to the installed pin library. Their before/after inventories agree, and all 1,115 installed files still match recorded size and mtime. Historical byte identity remains unverified. I did not rerun at the recorded locations because those runs write outside the authorized scratch directory. The repair’s changed files have zero home-path hits and the reports use `<recorded location>`. The full committed text tree has pre-existing hits in 1,433 files, including `dev/audit/cut58/closeout/repro_partial_sharpe.R:10`. The redacted list is in `parity-repair-check/committed-home-path-hits.txt`.

### 4. Five classes

The inventories add up. Kinds are **8/48/11/30/21**, workloads **92/63/5/0/75**, with no duplicate reporting homes.

1. **Direct.** K55–K58 reproduce by economic key in `s4_acq_held` and `s4_dividend_mixed`. K59–K62 use direct restart comparisons, including metrics and conditions. None of the eight rests on replay.
2. **Conditional.** Prices and fees use the event keys and fixture/cost inputs. Cash, equity, FIFO P&L and metrics also use the pulse grid, fill actions and quantities. Diagnostics and history also use current decision timing, raw targets, mark state or field presence. Class 1 covers keyed fills, supplied quantities and observed opening lots within its scope. It leaves full pulse/decision sequences, raw targets, mark and completion inputs, and actual worker traces uncovered. The 12 supplementary kinds need field-specific evidence at `maintainer_table.md:168–195`. In particular, some K19 and K32/K34/K38/K40 differences still rest on bounds. K26’s eight-decimal agreement alone does not establish the cash-delta rule.
3. **Identity.** K115/K117/K118 align candidate labels by grid row without regenerating them. K85/K116 compare typed parameters and order. The 47 port effects are separately identified. Six `feature_union_hash` rows at `pin_identity_replay_compare.py:147` reuse a hash after checking its fingerprint inputs. I regenerated all six from the original-grid inputs on `40343f75` and they matched.
4. **Structure.** Cut 55 / LDG-3406 and LDG-3408 predict the diagnostic and completion fields observed. The 47 attribute sets reproduce the named +9/−3 changes under Cuts 52/54/55. K111–K113 match the Cut 57 literal change and recorded refusal class. K3/K4 are observed reader projections with no owning cut cited. K83 has shape evidence. Its 52 price and four target leaves still lack a literal comparison in the cited evidence.
5. **Outstanding.** Add the unresolved numeric attributions, K83 payload leaves and candidate-label regeneration. The table already discloses unread stored values, unavailable worker traces and joint Cut 64 parity.

### 5. Current coverage

Both public obstructions are accurate. `ledgr_run()` exposes no post-commit fault hook. “A post-fold error survives telemetry failure and committed completion recovers without replay” passed on `40343f75`. Both exported fold makers impose a one-second gap and the recorded folds use 24 hours. “Continuous carry executes a boundary decision and carries its separate FIFO lots” and the training-ranking test passed on that build. They use different fixtures from the recorded selection workload. Installed exports confirm the full actual worker trace has no reader.

The map’s **0 full, 17 partial, 46 uncovered** describes its port evidence. Reading the tests gives this coverage for those 46:

| Behaviour | Current test evidence |
|---|---|
| Scoring-tail gap (1), unknown basis (1) | Related valuation and position-fact tests. Exact tail and private basis override remain open. |
| Carried lots (2) | Carry tests cover FIFO lots, ages and dividends. The recorded injections remain open. |
| Capacity and append wrappers (23) | Event-staging tests cover capacity refusal and ordered transfer. Legacy wrapper routes and exact prefixes remain open. |
| Disposition/dividend before stop and drain order (3) | Accounting and corporate-action tests cover the component behaviours. Exact combined prefixes remain open. |
| Compiled accounting (5) | `test-compiled-accounting.R:94` passed against the pin’s missing-native fixture. Multi-lot and overflow tests cover related behaviour. Exact capacity prefixes, overflow shape and dispatch counts remain open. |
| Recovery and incomplete reopen (2) | Both have passing no-refold tests in the persistence topics. |
| Forced prefixes and RUNNING replacement (2) | `test-persistence-fold-evidence.R:277` covers empty RUNNING replacement. Forced nonempty prefixes remain open. |
| Walk-forward selection (4) | Current selection tests pass. Recorded windows and worker dispatch remain open. |
| Sweep prefix and state refusal (2) | State tests cover typed refusal and candidate isolation. The recorded in-flight combinations remain open. |
| Zero pulses (1) | `test-fold-core.R:13` covers opening-state preservation and absent completion. Full return hashes remain open. |

### 6–7. Reuse and remaining claims

The replay is **418 lines**. Direct equality discharges **3,602** of its numeric pairs and **24** supplemental price pairs. The keyed lists are `directly_equal_replay_rows.csv` and `directly_equal_price_rows.csv` in scratch. They include cash, equity, FIFO P&L, diagnostic quantities and holdings, metrics and returns. Those rows require no reconstructed engine arithmetic. The bound-only attributions, label regeneration and unflagged delta are the remaining corrections to the closure claims. The checkout is clean.

### For the maintainer

The repair establishes literal quantity parity within its stated witness scope and exact arithmetic conditional on captured inputs. The locator reruns satisfy the unchanged digest gate and release the fact-ID joins. The table still leaves some numeric attributions, stored values, actual worker traces and joint-build parity open.

- Which internal assertions remain release obligations, given the current tests and pinned missing-native fixture, and can each retained assertion be discharged with a focused comparison to its recorded fields?
- Does durable-completion recovery still need a pin comparison, given the passing no-refold test, in which case would reusing its publication fault with the recorded fixture suffice?
- Does two-fold selection need exact pin parity, in which case can the existing private fold-list constructor supply the recorded windows for comparing scores, winners and test-run rows?
- Are full two-worker traces required, in which case can the existing worker sink be observed for the named fields and compared with actual pin worker records where available?
- Which unread values must be discharged through a read-only keyed comparison of the stored pin and current tables?


---

## Fifth check: the six corrections (2026-12-30, 03:00)

Subject: `audit/ws3-ws9-v0.3.0` at `185c183f`
(`dev/audit/ws3_ws9/parity/repair_check_answer.md` and the corrected
`maintainer_table.md`). Independent check by a Codex session commissioned
by the release lead; prompt in the release lead's scratch files. Verbatim
below.

**Release lead's reading.** The six corrections hold. Four further
corrections are owed, none of them a behavioural difference: (1) state the
overlapping counts (134 price cells repeated from the inventory; 1,624
physical cells repeated across four diagnostics and projection pairs);
(2) name K3 and K4 as inherited reader projections owned by LDG-302, with
the comparison that would close them; (3) link the 109 position-delta and
113 fill-quantity differences to their exact conditional rows under Cut 44,
and state the scope of the four `dense_risk_features` repeats; (4) make the
substitution counter ignore a row that already differed before the
substitution (six direct flags). Outstanding coverage stands at 39 of 118
kinds. The guard gaps the check names in the scripts had no effect on the
recorded counts; they are to be closed or stated.

### Verbatim

HOLD WITH FURTHER CORRECTIONS — disclose overlapping counts, identify K3/K4 as inherited reader projections, and link the delta and quantity attributions to their exact witnesses. Fix the substitution counter so a pre-existing difference cannot earn a new flag.

1. **Identity.** I reran the union script and identity join. The script regenerates the current arm and reads the pin value from an earlier digest-gated rerun. I separately extracted each arm’s own fingerprints and ran both installed builds’ hash rules. All six inputs on each arm were empty unions, and all 12 results matched their respective endpoints. The join reproduced 650 pin matches, 603 current matches and 47 port effects. K115/K117/K118 are in class 5. K85/K116 claim typed comparisons, with parameter changes kept as port effects. `pin_identity_replay_compare.py:149,180,220` and `maintainer_table.md:298,300,310,413`.

2. **K83 and K3/K4.** I decoded the captures and independently got 52 price, two target and two post-risk target differences. The shared nested detail numerics also compared equal. All 56 differences stay in class 5. Class 4 mentions the shape owner without crediting those leaves. For K3/K4, historical LDG-302 explicitly owns both reader columns, and `R/backtest-results.R:288` computes both on the pin and current builds. The audit compares pin storage with a current reader projection. I found no v0.3.0 cut introducing either column. `v0_1_2_tickets.md:938`, `pin_port_all.R:196,279` and `maintainer_table.md:379,397`.

3. **Test locations.** I checked all 20 files, titles, line references and bodies across the ten groups. All exist and support the stated scope. The known-basis opening test, disposition and dividend component tests, and state tests leave the private unknown-basis override, combined drain prefix and recorded in-flight sweep prefix open, as the table indicates. I did not run the suite. `maintainer_table.md:497`.

4. **Script review.** Count sources are `pin_port_inventory.R:14`, `pin_port_attention.py:165,374,385`, `pin_owed_surfaces.R:20`, `pin_exact_replay.R:343,435` and `pin_check_report.py:34,66,103,132,134,141,195,259`. The direct numeric comparisons use literal equality. Eight-decimal rounding and FIFO tolerances are inside the conditional calculations. I found these guard gaps:
   - `pin_exact_replay.R:13,343` can classify two parse failures as both missing. Its price census at lines 415–424 walks pin keys and skips absent tables. I found no one-sided price rows in the baseline census.
   - `pin_port_attention.py:44,72,137` can overwrite duplicate grid mappings, omit current-only run IDs and filter the discrete population before counting. `pin_port_bounds.py:134` pairs duplicate base keys by occurrence order. The baseline had no duplicate raw grids or current-only committed ledger IDs.
   - `pin_check_report.py:86` can assemble a port witness across sources and line 88 credits a capture by count and standing. The 53 credited port records each had a single coherent source. `pin_owed_surfaces.R:14` can turn an absent fingerprint input into an empty vector. Both arms supplied the fingerprint fields in these six cases.

5. **`position_delta`.** A fresh raw inventory and join reproduced 198,486 of 199,089 compared, with 198,377 equal and 109 different. The fresh capture comparison reproduced 1,987 equal, 113 different and 37 unavailable. All 603 unavailable recorded events are in class 5, including 52 workloads with recorded events and zero comparisons. Both event-1 delta-only substitutions flagged exactly one row. The 109 differences join to exact conditional K31 results under Cut 44. The other four repeat both endpoints of events 6 and 8 for `dense_risk_features/tight` on two committed candidate witnesses. The table should state that link and scope. `maintainer_table.md:153,183,495`.

6. **Supplementary kinds.** All twelve are in class 5. The corrected table grants no closure from the earlier bounds or K26’s eight-decimal agreement. `maintainer_table.md:161,384`.

7. **Discrete count.** The fresh run reproduced 128 of 46,458. Cut 54 / LDG-3398’s recorded seed-branch evidence covers 15. The other 113 are quantity-only differences across six workloads. Of those, 109 join to exact conditional K30/K44 rows and four repeat the `dense_risk_features` witness values above. Cut 44 explicitly requires tracing changed quantities through price, cash and sizing feedback. LDG-3353 owns the lot re-sum, whose separate effect these rows do not establish. `pin_port_attention.md:17`, `tickets.yml:13041` and `maintainer_table.md:155,169,182,192`.

8. **Direct before replay.** Fresh replay files matched byte for byte. I independently checked 3,602 direct numeric pairs, 286 direct text pairs, 9,696 differing inventory pairs and 1,061 both-missing rows, totaling 14,645 occurrences. The 24 direct prices and 2,709 differing prices also reproduce. The price census repeats **134** inventory cells: 81 K49 and 53 K51. Within the inventory, four diagnostics/projection pairs repeat **1,624** physical cells: 872 direct and 752 conditional. State these as overlapping counts. `pin_exact_replay.R:410,414` and `maintainer_table.md:161,165`.

9. **Class counts.** The table has 8 / 36 / 8 / 27 / 39 kinds and 92 / 63 / 5 / 0 / 75 workloads, with one inventory home each. `row_homes.csv` covers only 36 kinds and 63 workloads. All 14,645 occurrence keys have one row there. It assigns class 2 to the 1,061 both-missing rows, whose standing explicitly gives them no arithmetic credit.

10. **Substitutions.** The fresh run reproduced all 44 flags and all four lookup refusals. Both risk arms had zero charged fills. Neither cost-chain arm had an eligible two-lot close. Six direct fill `+1` flags were already different at baseline, across both arms of combo, risk and batch. Their replay flags independently catch all six substitutions. The pin cost-chain fill case genuinely needs its direct flag. `pin_replay_injections.R:44,91,136,153`.

11. **Priced options.** All four state the proposed adapter, run scope, expected evidence and effort ranges. The ranges have a scope basis and remain unmeasured estimates. The section recommends no relaxation. `maintainer_table.md:526`.

12. **Closure.** The overstated credit I found is the overlapping counts and the six pre-existing direct flags above. I did not rerun historical product workloads or re-establish historical library byte identity. Scratch copies changed only the output-path guards needed for the authorized reruns.

13. **Local paths.** I searched all eight changed committed files and found no home-directory path. The detached checkout remained clean at `185c183f`.

**For the maintainer**

The evidence establishes literal agreement for the keyed values that compare equal. It also reproduces many differences with exact arithmetic given the captured event sequence and stated inputs. The identity join reconciles its inventoried leaves, with 47 current port effects recorded separately. Release-wide parity remains open for unread values, unavailable events and actual worker traces, unported assertions and the joint Cut 64 build.

- For the twelve supplementary kinds added to class 5, should the remaining prices, cash deltas and targets be closed by keyed endpoint comparisons first, followed by exact field rules only for the residual differences?
- For K115/K117/K118, should grid-row alignment be supplemented by regenerating each build’s labels from its own original inputs and joining the retained returns and trades?
- For K3/K4, should the inherited LDG-302 projections be closed by comparing both readers on keyed recorded equity, deriving the pin columns from stored equity where necessary?
- For K83, should the 56 differing leaves be closed by tracing the 52 prices to their input bars and the four targets to their recorded decisions under each rule?
- For the 603 unavailable deltas and remaining internal assertions, which original keys still need focused witnesses, given the direct comparisons and the current tests on related fixtures?
- Should durable recovery and two-fold selection be closed by reusing the publication fault and private fold-list constructor with the recorded fixtures?
- Which actual two-worker and unread stored fields should be closed through the existing worker sink and read-only keyed table access, where pin records exist?
- Which witnesses survive the joint Cut 64 change, and which need repeating under the existing invalidation rules?
---

## Release lead's read of the answer to the fifth check (2026-12-30, 03:17)

Subject: `audit/ws3-ws9-v0.3.0` at `d6a21c42`, diff against `185c183f` in
`dev/audit/ws3_ws9/parity/` (the table, the answer's "Preparation 19"
section and five scripts). The whole diff was read; no R was run. No sixth
commissioned check: no recorded count changed.

| Owed by the fifth check | In the diff |
|---|---|
| Overlapping counts stated | Yes: 134 price cells (81 K49, 53 K51); 1,624 repeated cells in four diagnostics and projection pairs, 406 each (872 direct, 752 conditional) |
| K3 and K4 named as inherited reader projections | Yes: LDG-302; both stay in outstanding coverage; the closing comparison is named and not run |
| Delta and quantity differences linked to exact rows | Yes: 109 deltas to K31 plus four witness repeats; 113 quantities to K30 and K44 (226 join rows); the table says these rows do not establish LDG-3353's lot re-sum effect |
| Substitution counter ignores rows that already differed | Yes, in `pin_replay_injections.R`: direct flags fall from eight to two; all 44 applicable cases stay caught (43 by a replay comparator, one by the direct comparator alone) |
| Guard gaps | Six closed with a named refusal (invalid numeric text, price census population, duplicate grid mappings, current-only run IDs, mixed-source witness, absent fingerprint input); three stated as limits (discrete population filter, occurrence-order pairing in the old bounds script, capture credit by count and standing) |
| Both-missing rows | Stated: 1,061 rows sit in class 2 in `row_homes.csv` and earn no arithmetic credit |
| Questions for the maintainer | The fifth check's eight questions, each with the priced option that covers it or "none" |

**Not verified by this read:** the guard probes and the unchanged-output
comparison (WS3/WS9 did not rerun them either; the Codex task that wrote
them reports them). The figures above are internally consistent.

**One sentence still missing from the table,** taken from the fifth
check's first finding: the six regenerated `feature_union_hash` values are
all hashes of empty unions on both arms. They show that both builds hash
an empty union alike; they say nothing about a non-empty union. Asked of
WS3/WS9.

**Standing.** Five independent checks and this read found no behavioural
difference between the pin and the current build. Outstanding coverage is
39 of 118 kinds and 75 of 235 workloads. The joint Cut 64 comparison is
owed. The table can go to the maintainer with its questions.

### Addition (2026-12-30, 03:21): the union hashes

WS3/WS9 added the owed sentence at `3364111d` and, with it, a read-only
census of the recorded outcomes (`parity/pin_union_census.R`). Reported by
WS3/WS9; not independently checked:

- The pin recorded 94 `feature_union_hash` values in 80 workloads. The
  inventory holds 47 of them in 35 workloads.
- Of those 47, 37 are empty unions and ten are not (`fe_bar_native` four,
  `fe_declared` four, `dense_risk_features` two). WS3/WS9 states the ten
  were regenerated on each arm under its own rule and match. The fifth
  check ran both hash rules on the six empty ones only, so the ten rest on
  WS3/WS9's own regeneration.
- **The other 47, in 45 workloads with no port, are not compared at all:**
  45 are the pin's empty-union hash and two are non-empty
  (`witness_prefix_reads_sweep` and `witness_sweep`, one shared value).
  Whether those two can be regenerated is not established.

No count in the table changed. For the maintainer this belongs to
outstanding coverage: 47 recorded union hashes uncompared, two of them
non-empty.

## Independent repeat of the ten non-empty union hashes (2026-12-30, 09:56)

Commissioned by the release lead under the maintainer's decision 5 of
2026-12-30. A fresh Codex session, with its own replay script and scratch
folder (`E:/ledgr-tmp/union-repeat/`), on the audit branch at `3a7233fff`.
Result: **HOLDS WITH LIMITS.**

- **Established by running.** All ten recorded occurrences
  (`fe_bar_native` four, `fe_declared` four, `dense_risk_features` two)
  were read from the pin's recorded outcomes without loading ledgr. The pin
  build reproduces all ten recorded values. The current build reproduces
  all ten current values. Each worker count was run separately; the `_w2`
  runs returned worker staging evidence.
- **Same union on both arms.** The declared feature identifiers match on
  every row (17 features for the two feature workloads, one for
  `dense_risk_features`; two identifiers carry a parameter suffix that
  differs by build). The fingerprints differ on every row, and so does the
  final hash rule: the current build hashes a record with a domain and a
  version. So both the fingerprint rule and the union-hash rule changed
  between the builds; the declared features did not.
- **The rule on each arm.** Each build's installed `ledgr_feature_set_hash()`
  called directly on the sweep's union returns the recorded hash (20 of 20).
- **The comparison can fail.** One RSI window changed from 5 to 6 in a
  scratch copy changes the hash on both arms.
- **Read, not run.** The owner's comparison scripts compare regenerated
  values with recorded ones, not a value with itself. One limit in them:
  the earlier replay ran one-worker sweeps only and mapped each `_w2` row
  to the one-worker result. The independent run closes that for these ten.
- **Limit of the repeat.** The pin source tree lacks
  `loop_workloads_features.R`; the checker recovered the recipe and corpus
  from the recording commit `e3751521` and verified them byte for byte
  before use. The owner's pipeline itself was not rerun.

Unchanged and still open, as the maintainer asked to keep visible: the 47
recorded union hashes outside the identity inventory are not compared; two
of them are non-empty (`witness_prefix_reads_sweep`, `witness_sweep`, one
shared value).
