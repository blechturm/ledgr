# Answer to the independent parity-table check

Role: preparation 13 result, 2026-12-29. The check was read verbatim from `origin/plan/release-v0.3.0:dev/release/v0.3.0/parity_table_check.md`. IDs below split its numbered findings where the execution status differs. No parity disposition is made.

| Check finding | Status | Result / evidence |
| --- | --- | --- |
| 1: numeric graph depends on pin outputs and admits real defects | done | Replaced the 36 bound standings with exact replay: 14,645/14,645 rows; 458 kind/workload groups. No pin value enters replay. `pin_exact_replay.csv`; prep13/replay/exact_rows.csv. |
| 1: equity not checked against reconstructed cash plus positions | done | Both endpoints reconstructed and literally checked on all 1,517 K17 equity rows; cash K16 1,520 and positions K27 920 also exact. prep13/replay/equity_reconstruction.csv and exact_rows.csv. |
| 1: 324 sizing and 558 history-element evidence | done | Broader replay includes the sizing chain and all 390 full reason strings, including those 558 elements. No four-ULP acceptance remains. |
| 1: bounds admit quantity, next-mark, dollar and FIFO faults | done | No bound remains credited; smallest rejected bound defect is inapplicable. Every nonmatching replay is scripted as not established. No claim is made that engine fault injections were run. |
| 2: original option strategy refuses | done | Retained distinction: getOption is Tier 3 under strategy reproducibility. Caller-scoped marker is a different, explicitly authorized mechanism. |
| 2: port parameter repair causes restart mismatch | done | Common adapters replace that repair for both recipes. Same strategy, params, run ID and seed; FAILED then DONE. prep13/restart/restart_status.csv; restart-full-port run. |
| 2: successful second attempts absent | done | Eight fills, two trades, 18 metrics, 20 shared equity rows, ten ledger events and 90 shared diagnostic rows compare equal. First-attempt statuses/conditions compare; failed raw tables remain omitted. |
| 3: K54 complete old/new fact-ID reconciliation | not done | After priority points 1/2, regeneration and economic-fact joins across all 23 differing paths remain owed. K54 source_fact_id is not promoted to complete execution evidence. |
| 3: K77 both seed formulas on effective candidates | not done | All 44 changed paths, including repaired parameters, still require both formula evaluations. Existing dense-risk branch proof is a subset. |
| 3: K78 reading-only label stale | done | All 87 candidates join to each arm's saved executed replay, 174 literal matches. prep13/inventory-complete/risk_hash_checks.csv. |
| 3: K85 six repaired capture equivalences | not done | Port effects remain identified; original closure values versus all six added params records still need execution. Unchanged-grid checks do not prove equivalence. |
| 3: K93 two pin fingerprint lists missing | done | Preparation 11 already executed both; joined all ten dual-rule list replays back to endpoint lists here. fingerprint_checks.csv. |
| 3: K116 typed feature params | done | All 87 typed pairs checked; 16 root-key order changes. feature_params_checks.csv. |
| 4: 21 projection kinds omit pin values | done | Each is individually listed with counts in maintainer_table.md. K59-K61 now fully compared; K13-K15 partly repaired by restarts. Other omissions explicitly say recorded by the pin, not compared. |
| 4: failures/run failed strategy row unread | done | Explicitly not compared: a0-failures-bad/diagnostic_seq=1. K96-K108 overlap that one row; 14 healthy keyed rows remain the compared scope. |
| 4: other projection kinds | done | K3/K4/K29 current-only; K109 no decisions; K110 lookup on an unregistered run. None closes omitted pin fields. |
| 5: digest and installed-file evidence scope | done | Reuse unchanged 56+62 table-digest evidence; no new pin execution. Size/mtime inventories do not establish historical byte identity. |
| 5: in-memory recipe rebinding omitted from wording | done | Table names fixed-ID snapshot-constructor rebinding, worker-dispatch counting/delegation, and historical observation seats. On-disk library is the unchanged object. |
| 6: 490 identity occurrences called missing inputs | done | Preparation 11 attempted them: 440 additionally gated, 50 withheld. Whole inventory: 600/650 credited pin, 603 current matches, 47 documented port effects. |
| 6: overflow digest condition | done | Exactly runs.config_json db_path and data.snapshot_db_path differ; every other field/table equal. Original absolute locations/config bytes would need recreation. All 50 occurrences remain withheld; locator exclusion is the maintainer's question. |
| 6: K79-K82 standing | done | K80/K81 complete structure evidence; K79/K82 not established for withheld leaves. Older aggregate four-unexplained wording replaced. |
| 7: 235 workload and 118-kind counts | done | Retained original taxonomy; 23 projection + 4 restart-closed + 41 owned + 12 evidence + 36 exact + 2 not established = 118. No claim of whole-workload equality from projected counts. |
| 7: crossover comparison on wrong build | done | Reran all five on lib-40343f75: 480 shared-column equalities; 50 raw table instances omitted; 30 old-only/30 current-only column instances. prep13/crossover/. |
| 7: failed/incomplete raw data omitted | done | Corrected scope and counted remaining K13-K15 rows (10/18/69); successful restart data now compared, failed-attempt raw evidence still unread. |
| 7: 1,239 excluded entries unclassified | done | 1,065 durable run metadata/completion/diagnostic/provenance/telemetry/promotion entries plus 174 memory/probe entries; table-class inventory retained. |
| 7: full current two-worker trace gap | done | Explicitly stated as not compared. Exact arithmetic uses current serial/committed witnesses, not full worker traces. This is the brief's permitted scope statement, not a closed trace gap. |
| 8: all 63 internal behaviors mapped to named public ports and uncovered assertions | not done | Exhaustive reviewed mapping remains after the priority work; all 63 remain unported. No sampled counterpart is promoted into complete coverage. |
| 8: failure after durable completion followed by recovery | not done | Public port and comparison remain owed; restart after absent completion is a different path and is not substituted. |
| 8: two-fold walk-forward selection | not done | Public port and comparison remain owed. The recorded recipe uses an unexported explicit fold-list constructor with unequal test windows; no substitute windows were compared. |
| Maintainer: repeat joint Cut 64 candidate | not done | This task compares installed 40343f75 only; joint candidate evidence must be produced separately. |

The revised table ends with options on internal obligations, omitted stored values, locator exclusion and current worker traces, without an unsupported recommendation. Commands and arithmetic corrections are recorded there. Scripts have usage lines; earlier results except the requested table were left untouched. No product/test/design files changed and no commit was made.
