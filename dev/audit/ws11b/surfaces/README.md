# WS11b surfaces: H4 and H1 review, private adapter audit (E3)

Agent D. Agent-drafted Type 2 evidence for the maintainer's WS11b brief,
Sections 8 and 9 (E3). Recommendations are provisional. They are not accepted
decisions, tickets or contract changes. Baseline `4bbd890d` (product equals
Cut 58 `e062efe0`), installed audit build ledgr 0.3.0, R 4.6.1, DuckDB
2.0.1 ([environment](../environment.md)). Private runs used
`<private-research>` and the private Sharadar lake read only. Their outputs
stay on the scratch drive. This folder holds public call shapes, counts,
equalities, timings and condition classes only.

M1 tags: `baseline` is current installed behaviour. `pending-M1` marks
accepted M1 behaviour that is not yet integrated. `new` marks a WS11b
finding. `revalidate` means the observation must be repeated after M1
integration.

## Escalation and attention items

1. **`ledgr_run_promotion_context(exp, run_id)` returns `NULL` for a
   run_id that does not exist** (`new`, minor correctness defect in a
   read-only reader). Help promises "`NULL` for direct runs". An unknown or
   mistyped ID therefore looks exactly like "this run was not promoted". The
   same ID refuses with `ledgr_run_not_found` in `ledgr_run_info()` and
   `ledgr_run_open()`. The reader also never checks the experiment: an
   unrelated experiment on the same store returns the same record.
   Evidence: [synthetic_notes.csv](synthetic_notes.csv), rows `H1-3`;
   `R/promotion-context.R:416-443`. Two possible repairs. The smallest one
   adds a run-existence check that refuses with `ledgr_run_not_found`. The
   other retires the reader (see H1-3 below). Escalated because it is a
   previously unknown defect. No evidence or result is changed.
2. **The private Sharadar adapter's production entry point fails on the
   Cut 58 baseline** (`new` for the adapter, from accepted core direction).
   Cut 58's snapshot rule 6 (WS111, `e8287b3b`) removed the `provenance`
   input from the public fact constructors, so the call stops with base R
   `unused argument (provenance = lineage)`. NEWS 0.3.0 introduces
   `source_metadata` but does not name the removed argument. A scratch copy
   migrated at 6 call sites to the public `source_metadata_id` and
   `source_metadata` inputs builds and seals in 70 s. It reopens with
   verification in 4.2 s. Not escalated: the adapter needs no private
   function, and the public boundary is sufficient. See E3.
3. **`ledgr_indicator_dev()` silently disagrees with the engine on
   point-in-time gaps** (`new`). On a `ledgr_sim_pit_inputs()` snapshot,
   take the same `mean(window$close)` function. `dev$test()` and the
   engine's value for that window differ for 5 sessions after a missing
   observation (dev vs engine: 68.32 vs 68.15, then 68.16 vs 67.94). They match on a control
   instrument and once the gap leaves the window. The dev window is the
   last N raw bars. The engine's window is session-aligned and
   policy-treated. Help documents neither this difference nor
   `$test_dates`, `$window` and `$plot`. Not escalated. No article teaches
   the helper as a workflow; one article mentions it for random-number
   state only. Its behaviour matches its literal argument description
   ("bars"). This is the strongest H4-5 evidence.

## H4 dispositions

Production lines are `wc -l` of the named files at the baseline. Caller
counts come from [callers.csv](callers.csv) ([callers.R](callers.R)). Read
them as a cost-of-change signal, not a verdict. The real-data runs use one
private Sharadar point-in-time sweep. It is monthly top-N momentum on
`ledgr_ind_returns()` over the dynamic S&P 500 universe, 6 candidates
(`lookback` 126/252 x `n` 10/20/40), 2018-01-02 to 2026-09-04, with
retained returns and trades. The runs also include one promotion and one
5-fold anchored walk-forward study
([h4_sharadar.R](h4_sharadar.R), [sharadar_notes.csv](sharadar_notes.csv),
[h4_sharadar_followup.R](h4_sharadar_followup.R),
[sharadar_followup_notes.csv](sharadar_followup_notes.csv)).

| H4 area | Real callers and research task | Alternative tested | Recommendation | Reason | Rejected alternative | M1 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 Validation toolkit and PBO (`ledgr_pbo`, `_dsr`, `_min_track_record`, `_k_ratio`, `_effective_trials`, `ledgr_return_panel`; 1,349 lines) | Task 5 (selection integrity). Articles use 2-8 lines per name (Selection Integrity), with 4-27 test lines and 0-2 private research lines each. On the Sharadar sweep each diagnostic ran in under 0.1 s. They ran from the live and the reopened saved sweep. | `pbo::pbo()` on `ledgr_sweep_returns_matrix()`. With the same metric it equals `ledgr_pbo()` exactly, for both mean return and Sharpe. `ledgr_pbo()` refuses a plain matrix (`ledgr_invalid_return_panel_input`). `ledgr_return_panel(matrix, ts)` reproduces the PBO. | **Keep; improve documentation.** | External packages can compute the numbers. They lose what only ledgr has: the binding to sweep evidence (`panel_hash`, `sweep_id`, metric/cost/risk hashes) and the hashed hand-off into `ledgr_objective_diagnostic_threshold()`. Real-data friction: the default `ledgr_dsr(sweep)` refuses (`ledgr_validation_dsr_invalid_effective_trials`) because clustering found 1 effective trial among 6 correlated variants. The message talks about an argument the user did not supply. `ledgr_k_ratio()` requires `periods_per_year` even though the sweep carries a metric context. Both are WS12 or v0.3.1 matters. | Retire in favour of `pbo` and PerformanceAnalytics: this loses evidence binding and the objective hand-off. Moving to a companion package is weighed by agent E, but the objective chain in core depends on it. | `pending-M1` (A1 ordered IDs, A2 direct source); `revalidate` |
| 2 Business objectives (`ledgr_business_objective` + 8 criteria; 1,323 lines) | Task 5. Selection Integrity article, 12 test lines for the chain, private scripts (3). On real data five criteria produced a 30 x 19 audit table in 0.08 s. A strict objective kept 3 of 6 candidates. | Plain `dplyr::filter()` on sweep columns. It reproduces the scalar criteria exactly (`max_drawdown`, `min_trades`), but not trajectory, stable runs, even trades/profit or the stable-region lattice, which read retained equity and trades. | **Keep; improve documentation.** | The filter result refuses `ledgr_candidate()` (`ledgr_sweep_filter_evidence_only`) by design. The working route is: eligible IDs, then `filter()` on the sweep (class kept), then `ledgr_sweep_review()`, then `ledgr_candidate(review$ranked, 1)`, then `ledgr_promote()`. Promotion records the filtered population (3 of 3) and the note. It does not record the objective hash or the ranking expression. Teach the route in WS12. Recording the objective with the promotion is a selection-provenance question, so reconcile it with M1's candidate-admission and Q6 work and do not repair it here. | Retire the scalar criteria as "just dplyr": they are only two of eight criteria and share the audit table. | `pending-M1` (A2 mixed rows; Q6 provenance) |
| 3 Sweep filtering, review and retention (`ledgr_sweep_filter`, `ledgr_sweep_review`, `ledgr_sweep_retention`, `ledgr_sweep_returns`, `ledgr_sweep_trades`; 2,342 lines including projections) | Tasks 5 and 6. Sweeps article, Selection Integrity, 22-23 test lines (review, retention), private scripts. | `sw \|> filter(status == "DONE") \|> arrange(desc(sharpe_ratio))`. It gives the same order, keeps `ledgr_sweep_results`, and yields the same candidate and selection view (6 rows) as `review$ranked`. | **Keep.** Projections are in H1-1. | `review` adds bounded `top`, `issues` and `counts` presentation and is the anchor of the accepted Q6 operation. Retention is required by areas 1 and 2. `ledgr_candidate(review, 1)` currently fails with an unclassed `tibble_error_incompatible_size`. That is the pending Q6 shape, so it belongs to M1. | Retire `ledgr_sweep_review()` as "dplyr can do it": this conflicts with accepted Q6. | `pending-M1` (Q6 `ledgr_candidate(review, i)`) |
| 4 Synthetic point-in-time inputs (`ledgr_sim_pit_inputs`, 650 lines; `ledgr_sim_bars`) | Teaching and tests. Two articles call it directly (3 lines). Four more use `ledgr_demo_pit_inputs`, which is one generator call (`data-raw/make_demo_pit_inputs.R`, verified equal). 5 test lines, 1 private experiment. | The shipped dataset alone (fixed: 5 instruments, January 2020). From the generator's output to a sealed snapshot takes 7 public calls (5 fact constructors, `ledgr_facts`, `ledgr_snapshot_from_df`). | **Keep.** | The generator is the source of truth for the shipped data and lets articles vary window and size offline, as CRAN vignettes must. The 7-call assembly is the public adapter path the articles teach. | A one-call "simulated snapshot" helper: it would hide the adapter seam the articles teach (Defer, no demonstrated need). Moving it to a companion package would break offline articles. | `baseline` |
| 5 Indicator development (`ledgr_indicator_dev`, 207 lines; `ledgr_indicator`, registry, `ledgr_feature_contract_check` are covered by agent E) | Task 2 in principle. No article workflow, 5 test lines, no private caller. | `ledgr_pulse_snapshot(exp, ts_utc = d)` with `ledgr_pulse_features()` gives the engine's own value. `ledgr_history_frame(ctx, bar = "close", lookback = 5)` gives the engine-aligned window (5 non-missing closes in each probe). | **Retire before CRAN; improve documentation now.** | See attention item 3. The helper reads raw snapshot bars with its own SQL. It returns `ts_utc` as character and prints via `cat()`. Its sub-API is undocumented. The pulse route answers the same question with engine semantics. | Rebuild the helper on the engine window: this duplicates pulse inspection. Keep it unchanged: it gives answers that differ from the engine near gaps. | `new` |
| 6 Signal helpers (`ledgr_signal_strategy`, `ledgr_signal`, `ledgr_signal_return`, selection verbs) | Task 1. Articles use `ledgr_signal_return` (6 lines) and `ledgr_signal_strategy` (1 line). 24-26 test lines for the wrapper and the signal class. Private momentum scripts and experiments use `ledgr_signal_return` (12 lines) and `ledgr_select_top`. | A plain `function(ctx, params)` returning the same targets. Fills and equity are identical. | **Keep.** | The wrapper is recorded in strategy identity (`kind = "signal"`, long/flat/short quantities as identity components). Invalid and `NA` signals refuse with `ledgr_invalid_strategy_result`, never a silent zero. Removing it would change identity components. | Moving it to a companion package conflicts with the one-way rule, because identity binding lives in core. | `baseline` |
| 7 Walk-forward inspection (`ledgr_walk_forward_open`, `_scores`, `_folds`, `_grid`, `_list`; 946 lines) | Tasks 5 and 6. The walk-forward article uses `_grid`; `_scores` and `_folds` have no article use, 10 and 4 test lines, and private scripts (4 lines each). Real study: 5 folds, 315 score rows. | `ledgr_walk_forward_open(s, id)$scores` and `$folds`. They are `identical()` to the by-ID readers and equal to the live values. Each read costs 0.56-0.72 s, so the by-ID readers save no work. All three refuse an unknown ID with `ledgr_walk_forward_session_not_found`. | **Keep `open`, `grid`, `list`; consolidate `_scores` and `_folds` into `open()` before CRAN (Defer timing).** | The by-ID readers duplicate `open()` at equal cost on a complete session. The macro plan requires a working alternative: `open()$scores` and `open()$folds` are verified. Do not retire before M1's retry and incomplete-reopen repairs land. M1 notes that a by-ID read may still work where a terminal test cannot open, so damaged and partial sessions must be compared again (agent C1 holds those fixtures). | Keep both names unchanged. Add an `open(..., what =)` argument: no demonstrated need. | `revalidate` (M1 retry, incomplete reopen) |

## H1 dispositions

| H1 surface | Callers | Alternative tested (equivalence) | Recommendation | Reason | Rejected alternative | M1 |
| --- | --- | --- | --- | --- | --- | --- |
| Retained returns: long, wide, panel, matrix, data frame, xts | Articles teach wide (1 line) and the panel (1 line). Matrix, data frame and xts have no article use and 0-1 test lines. Private research uses wide (2 lines) and matrix (4 lines). | On real data: long 13,086 x 6, wide 2,181 x 7, matrix 2,180 x 6 (first row dropped). `pivot_wider(long)` reproduces wide and, minus row 1, the matrix. The matrix, data frame and xts values equal `panel$matrix`. The matrix carries an extra `ledgr_return_panel` attribute. `as.matrix(panel)` is not a method: base R coerces the 18-element list. Diagnostics accept only a panel or a sweep. | **Keep long, trades and panel. Consolidate matrix, data frame, xts and wide before CRAN (Defer timing).** | The panel is the evidence carrier for every diagnostic and records hashes. The other four names are reshapes of `panel$matrix` or of the long table. The export audit F1 shape still holds. The audit's assumed `as.matrix()` method does not exist yet. A consolidation must add it or teach `panel$matrix`. | Retire the panel: this loses diagnostic evidence identity. Repair now: M1 owns the retained return, equity and trade export corrections (A1 ordered IDs). | `pending-M1`, `revalidate` |
| Interactive feature inspection: `ledgr_pulse_features()` vs `ledgr_pulse_wide()` | Articles use 4 and 2 lines, tests 9 and 6. | `pivot_wider()` of the long table reproduces the wide feature columns. The wide OHLCV, cash and equity blocks equal the pulse accessors. Both refuse the parameterized feature map that built the pulse (`ledgr_unresolved_feature_id`); calling them without the map works. | **Keep both for v0.3.0; improve documentation (map argument).** | Both are taught and cheap. The contract binds the `__` naming. There is no demonstrated research obstruction. Export audit F2 (a `layout =` argument) stays a pre-CRAN option, not a v0.3.0 repair. Agent C2 owns pulse teaching. | Retire `_wide` now: it is taught and bound by contract, and the scope freeze rules a retirement out. | `baseline` |
| Promotion inspection: `ledgr_promotion_context(bt)` vs `ledgr_run_promotion_context(exp, id)` | Handle reader: 5 article lines, 31 test lines. Experiment reader: 1 article line (a table row in Metrics and Accounting), 9 test lines, and the Cut 58 install comparison script. | Live, reopened and real data give the same record in three places: the handle reader, the experiment reader and `ledgr_run_info(snapshot, id)$promotion_context` (documented, same class). Costs: experiment reader 0.14-0.19 s; `ledgr_run_info` 0.25-0.37 s; open, read and close 0.33-0.42 s. | **Keep the handle reader. Retire `ledgr_run_promotion_context()` before CRAN, with `ledgr_run_info(snapshot, run_id)$promotion_context` as the replacement. Repair the unknown-ID `NULL` if the reader survives into v0.3.0.** | The experiment reader's only unique value is about 0.1-0.2 s per read. It needs an experiment object only to locate the store and never checks it. It misreports unknown IDs (attention item 1). The replacement needs only the snapshot, which a colleague always has. It refuses unknown IDs. | Merge into an S3 generic `ledgr_promotion_context(x, run_id)` (export audit F3): this adds dispatch, where an existing documented field already serves. Agent C1 owns the item-by-item C4 comparison. | `new` (unknown-ID `NULL`); Q6 provenance `pending-M1` |
| Fills: `ledgr_run_fills()` vs `ledgr_results(x, "fills")` | Run fills: 2 article lines, 18 test lines, 0 other help pages, 1 private line. | On live, closed and reopened handles and the real-data run (5,259 fills), both give the same columns and order (Cut 58) and equal values. The run-fills result is a plain `tbl_df`; the results reader gives a `ledgr_result_fills`/`ledgr_result_table` subclass with `ledgr_result_type`. They are `identical()` after `as_tibble()`. Both refuse a non-backtest with `ledgr_invalid_backtest`, and both take about 0.15-0.2 s. | **Retire `ledgr_run_fills()` before CRAN (Defer timing); improve its help now (the class differs).** | It is a second name for one read with no unique validation, cost or source advantage. The replacement returns a superset class. Contract sentences at `contract-result-reconstruction` and `contract-result-fills-and-sweep-restoration` move with it (export audit F4). | Keep it as a documented alias: this permanently doubles the help and the tests. Retire it in v0.3.0: no scope-freeze criterion applies. | `baseline` |
| Broker opening: `ledgr_opening_from_broker()` | 0 articles, 0 other help pages, 1 test asserting refusal; listed in pkgdown Experiment Workflow; help says "v0.1.7". | Every input refuses with `ledgr_broker_adapter_not_supported`. The function is not an S3 generic: no `UseMethod()` and no registered methods. | **Retire before CRAN** (v0.3.1 symbol-surface line, or with C9). | It is not an extension point, because no package can register an adapter through it. The documented alternative `ledgr_opening()` is what users call. OMS and live trading are parked. | Convert it to a generic now: there is no adapter and no accepted design. | `baseline` |
| Walk-forward: by-ID folds and scores vs opening a session once | See H4-7. | See H4-7. | See H4-7. | See H4-7. | See H4-7. | `revalidate` |
| `strategy_identity`: digest vs record | Run and sweep source readers; sweep attributes; candidate, promotion and run-info records. | The digest is a character string on `ledgr_run_strategy()` and `ledgr_sweep_strategy()`. Everywhere else it is a record `list(components, digest, version)`: sweep attributes, `ledgr_candidate()` provenance, promotion `selected_candidate` and `candidate_summary`, and `ledgr_run_info()$promotion_context`. The digest equals `record$digest` everywhere and equals the sweep's `strategy_hash`. | **Simplify before CRAN: name the extracted strategy's digest `strategy_hash`, and keep `strategy_identity` for the record.** For v0.3.0, the accepted synthesis's documentation route is enough. | The package already calls the digest `strategy_hash` (the sweep attribute, `identity_check$candidate$strategy_hash`, `source_sweep$strategy_hash`). Only the two extracted-strategy readers break that rule. Renaming one field in two readers is smaller than changing every record. | Make the extracted field the record: this changes more fields (`strategy_components` would duplicate). Rename the record everywhere: this touches stored formats. | `baseline` |

## E3: private adapters

**What they call.** [e3_scan.R](e3_scan.R) scans `<private-research>` and
the public crypto spike. It records the ledgr names reached through
`ledgr::`, `ledgr:::`, reflection (`getFromNamespace`, `get(...,
asNamespace)`, `trace(..., where =)`) and attached unqualified calls. It also
builds the static closure of the Sharadar adapter's production entry point,
the snapshot builder (56 of 504 adapter functions, in 9 files).
Results: [e3_summary.csv](e3_summary.csv), [e3_names.csv](e3_names.csv).

| Role | Files | Exported names | Internal names reached | Absent (retired or deleted) names |
| --- | ---: | ---: | ---: | ---: |
| Adapter production closure | 9 | 6 | 0 | 0 |
| Adapter R/, other code | 45 | 26 | 10 (in 3 files, outside the closure) | 1 |
| Adapter tests | 66 | 26 | 2 | 4 |
| Sharadar scripts (historical batches) | 29 | 95 | 6 | 5 |
| Experiments (historical probes, timing harnesses) | 53 | 48 | 23 | 8 |
| Cut 44 private replay folder | 2 | 18 | 4 | 2 |
| Public crypto spike (`dev/spikes/crypto-readiness`) | 3 | 37 | 0 | 4 |

- **Current production paths use public functions only.** The snapshot
  builder calls `ledgr_facts`, `ledgr_facts_sessions_qlcal`,
  `ledgr_facts_membership_snapshots`, `ledgr_facts_lifetime`,
  `ledgr_facts_equity_corporate_actions` and `ledgr_snapshot_from_df`. It
  reads no ledgr table and uses no internal. Internal access sits in a
  baselines experiment harness inside the package (availability provider,
  validators, snapshot connection), in timing harnesses (`trace()` hooks)
  and in tests of deleted internals. Do not promote these historical
  probes to API requirements.
- **Runtime (Sharadar).** The unchanged adapter fails on the baseline
  ([e3_build_unmigrated_notes.csv](e3_build_unmigrated_notes.csv)) because
  of the removed `provenance` input (attention item 2). A static scan cannot
  see that. The migrated scratch copy builds, seals and reopens
  ([e3_build.R](e3_build.R), [e3_build_notes.csv](e3_build_notes.csv)). The
  snapshot hash differs from the Cut 57 build, as NEWS announces for rule 6.
  The migration itself is kept private. It replaces the `provenance`
  argument and the three `provenance` list-columns with `source_metadata_id`
  and one `source_metadata` frame (`canonical_build_id`,
  `adapter_policy_version`). The adapter's `DESCRIPTION` still declares
  `ledgr (>= 0.2.2)`. Every later study in this folder uses that migrated
  snapshot.
- **Runtime (crypto).** The private Cut 44 replay script, unchanged, seals
  through public fact constructors and completes its run. It then stops at
  `ledgr_run_completion()`, which Cut 58 retired.
  [e3_crypto_shim.R](e3_crypto_shim.R) maps the two retired readers to the
  documented `summary(bt, what = "completion"/"actions")`. The replay then
  passes: DONE, and fills and equity reread equal after `ledgr_run_open()`
  ([e3_crypto_notes.csv](e3_crypto_notes.csv)). Its one remaining internal
  call, `ledgr:::ledgr_run_sizing_summary()`, has the public replacement
  `summary(bt, what = "sizing")`. Its other internal reach is a printed
  identity-rule version and an env-gated diagnosis trace.
- **Vendor concerns in core.** Core's closed `source_metadata` vocabulary
  (`canonical_build_id`, `adapter_policy_version`,
  `translation_policy_version`, `source_*_policy_version`,
  `source_lineage_hash`, `representation_limit`, ...) is taken from the
  Sharadar adapter's lineage fields (`cut57_design.md`, accepted). Unknown
  fields refuse. This is the one place where one vendor's vocabulary shapes
  a core schema. A second provider must fit these names or use
  `source`/`source_text`; the crypto replay used none. It is an existing
  accepted design. Record it as an input to the C10 decision on provider
  metadata governance (agent E). It is not a defect.
- **What independent maintenance needs.** No private function. Both
  adapters broke on public changes made under the pre-CRAN no-compatibility
  policy: a removed argument and two retired readers. Each repair is small,
  but nothing announces it to an adapter author. NEWS 0.3.0 names the
  retired readers but not the removed `provenance` input. C10 input:
  companion compatibility needs a rule for naming removed public arguments
  and classes in NEWS, plus a declared ledgr version floor that the
  companion tests against. Agent E owns the ADR.

## Classification summary (brief Section 10)

| Item | Classification | Route |
| --- | --- | --- |
| Experiment promotion reader returns `NULL` for an unknown run | Confirmed correctness defect (minor, read-only) | Escalated. Smallest repair: refuse with `ledgr_run_not_found`, or retire the reader |
| Private adapter breaks on the removed `provenance` input | Existing accepted obligation (rule 6; "production lake rebuild stays after freeze") | Private adapter owner; NEWS disclosure to WS12 |
| `ledgr_indicator_dev()` diverges from the engine near gaps | Discoverability or teaching now, retirement before CRAN | WS12 (help), symbol-surface line |
| Default DSR refusal on correlated families; K-ratio `periods_per_year` | Discoverability or teaching | WS12; message wording v0.3.1 |
| Objective not recorded with promotion | Existing accepted obligation (selection provenance) | Reconcile with M1 (Q6, candidate admission) |
| Redundant names (`run_fills`, by-ID walk-forward readers, return projections, broker placeholder, experiment promotion reader, digest field name) | Useful convenience improvement | v0.3.1 or pre-CRAN symbol-surface pass; C9 stays deferred |
| Pulse map-argument refusal | Discoverability or teaching | WS12 (agent C2) |

No item here meets the scope-freeze criteria for a v0.3.0 export change,
except the escalated reader if the maintainer treats it as a correctness
defect.

## Evidence index and reproduction

Run with the installed audit library only (`common.R` puts it first and
sets `R_LIBS` for parallel workers). Private arguments are written as
placeholders.

| File | Purpose |
| --- | --- |
| [common.R](common.R) | Library, scratch, note log, `attempt()` |
| [callers.R](callers.R), [callers.csv](callers.csv) | Caller census of 50 H4/H1 names |
| [synthetic.R](synthetic.R), [synthetic_notes.csv](synthetic_notes.csv) | H1-2, H1-3, H1-4, H1-5, `strategy_identity`, H4-4, H4-5, H4-6 on synthetic fixtures |
| [h4_sharadar.R](h4_sharadar.R), [sharadar_notes.csv](sharadar_notes.csv) | H4-1, -2, -3, -7 and H1-1, -3, -4, -6 on the private sweep, promotion and walk-forward study. Rows 32-33 and 52-53 are superseded by the follow-up (base `as.matrix()` false positive; external PBO run with a different metric) |
| [h4_sharadar_followup.R](h4_sharadar_followup.R), [sharadar_followup_notes.csv](sharadar_followup_notes.csv) | Reopened saved sweep, PBO parity with `pbo`, `as.matrix(panel)`, strict objective to promotion |
| [e3_scan.R](e3_scan.R), [e3_summary.csv](e3_summary.csv), [e3_names.csv](e3_names.csv) | Static reach of the private adapters |
| [e3_build.R](e3_build.R), [e3_build_unmigrated_notes.csv](e3_build_unmigrated_notes.csv), [e3_build_notes.csv](e3_build_notes.csv) | Adapter entry point on the baseline, unchanged and migrated |
| [e3_crypto_shim.R](e3_crypto_shim.R), [e3_crypto_notes.csv](e3_crypto_notes.csv) | Private crypto replay, unchanged and with the two documented replacements |

```text
Rscript callers.R <worktree> <private-research> callers.csv
Rscript synthetic.R synthetic_notes.csv
Rscript e3_scan.R <audit-lib> <private-research> <worktree> <out-dir> <entry-point-name>
Rscript e3_build.R <private-research> <private-data-root> <reference build-state.json> <new scratch dir> [<migrated adapter copy>]
Rscript h4_sharadar.R <build-state.json from e3_build> <new private scratch dir> <notes.csv>
Rscript h4_sharadar_followup.R <build-state.json> <same private scratch dir> <notes.csv>
Rscript e3_crypto_shim.R <audit-lib> <new scratch dir> <private crypto replay script>
```

Timings are single observations on a shared host with other agents running
and are only for relative comparison within one script. Credits:
[export shape audit](../../../../inst/design/audits/v0_2_2_export_shape_audit.md)
F1-F4 and F6 (reproduced against the current build: F1 and F3 hold with the
corrections above, F4's columns were aligned by Cut 58 but the class still
differs, and F6 holds). The [WS11 first pass](../../../../inst/design/ledgr_v0_2_3_spec_packet/ws11_surface_audit.md)
candidates table is resolved row by row above. [Cut 58 WS119](../../cut58/ws119/README.md)
finding 3 covers fills. The M1 [audit](https://github.com/blechturm/ledgr/blob/a6da27b7/dev/audit/m1/README.md)
covers A1, A2 and D1.
