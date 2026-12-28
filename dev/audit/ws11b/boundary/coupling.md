# E2 · Coupling and ownership at the Cut 58 baseline

## Measurement

[coupling.R](coupling.R) measures the package at `4bbd890d` (product
`e062efe0`) and compares it with v0.2.2 `7539be45`. The [recorded report](coupling.txt)
lists exports, registered methods, immediate package references and reachable
package references for each logical group. The unit is the source span of a
top-level `name <- function(...)` assignment. It includes internal comments
and blanks and excludes preceding roxygen, non-function assignments, generated
`R/cpp11.R`, C++, fixtures, tests, rendered guides and private vendor code.
Mixed files are split by symbol, for example TTR catalogue vs call bridge,
sweep review vs text formatting, and the Yahoo connector vs snapshot
admission. Groups are disjoint. The same canonical seam serves multiple
proposed companions and should be counted once. `Other core` is the residual.

Call counts are lexical, based on bare function calls in bodies and literal
namespace references or loads. An edge can be shadowed and a reachable package
can belong to an alternate branch. Dynamic `adapter$candidates` and `cert$segment`,
S3 dispatch, `do.call`, callbacks, function values passed into `lapply` and
provider-supplied packages require the source checks below. Each responsibility
lists nested implementation lines once. Package dependencies refer to
[DESCRIPTION](../../../../DESCRIPTION). The hard imports are `collapse`,
`codetools`, `DBI`, `digest`, `duckdb`, `rlang` and `tibble`. `cpp11` is a
build dependency. `stats`, `utils` and `base` are part of R. The static source
scan and graph have no CI or enforcement role.

## Source-verified boundaries

| Responsibility and measured span | Public entry and verified dependency path | Shared rules, tests, docs and maintenance |
| --- | --- | --- |
| **Indicator adapters**. TTR bridge 888 lines, catalogue and warmup 166, custom R and CSV wrappers 133. Shared feature rules 3,571, native definitions 249, durable preparation receipt 137. | `ledgr_ind_ttr()`, `ledgr_ind_ttr_outputs()`, `ledgr_ind_ttr_warmup_rules()` and `ledgr_adapter_r()`/`ledgr_adapter_csv()`. `ledgr_feature_adapters()` supplies candidate and segment callbacks. `ledgr_feature_certify()` matches the concrete definition, `ledgr_history_compute_feature_series()` calls the selected path and `ledgr_run_preparation()` checks the stored record. The graph misses some of these callback edges, including access to the constructor through parameter binding. TTR is suggested. The TTR 0.24.4 installation imports `xts`, `zoo` and `curl`, with `xts` also depending on `zoo`. The generic wrappers can resolve an author-supplied package dynamically. [Adapter list](../../../../R/feature-adapters.R) · [Certification](../../../../R/history-features.R) · [Receipt](../../../../R/run-preparation.R) | `ledgr_indicator` and `ledgr_indicator_bundle` have `print` dispatch, the preparation result has typed tibble columns and a classed header. Feature declarations, checked provenance, local sharing of compatible outputs and engine invalidation are owned by core. Basic R authoring stays public. Dedicated TTR integration and cross-path tests, backend-version witnesses, help and CI obligations are detailed in [E6](README.md#e6--indicator-case-study). |
| **Validation and diagnostics**. Statistical diagnostics 1,168 lines, objectives and filters 1,602, retained sweep evidence 1,194, review and ranking 206. Shared metric conventions 585. | The five diagnostics `ledgr_pbo()`, `ledgr_dsr()`, `ledgr_effective_trials()`, `ledgr_k_ratio()` and `ledgr_min_track_record()` resolve a `ledgr_return_panel` or a retained sweep. `ledgr_return_panel_resolve()` checks panel type/shape and calls `ledgr_return_panel_validate()` or the qualified sweep extractor. The resulting panel uses ordered labels and a content hash. Objective construction snapshots diagnostic evidence. The filter independently checks it against the actual sweep's panel, and uses retained trades, equity and settings for other criteria. Production diagnostic math uses R `stats`, `rlang` and `tibble`, with `digest` reached through identity. `pbo` and `PerformanceAnalytics` are suggested reference packages. `xts` is an optional projection. [PBO](../../../../R/validation-pbo.R) · [DSR](../../../../R/validation-dsr.R) · [Return panels](../../../../R/sweep-retention.R) · [Filter](../../../../R/sweep-filter.R) | Each diagnostic class has `print` and `as_tibble`. Objectives and criteria are distinct classed, hashed plans. The filter's `ledgr_candidate` method refuses treating filter evidence as the selection population. A standard formula is portable. Preserving candidate order, completion, matrix alignment, retention, linked diagnostics and promotion would cost an independent interface and duplicate its conformance work. [Diagnostic tests](../../../../tests/testthat/test-validation-diagnostics.R) · [Objective tests](../../../../tests/testthat/test-business-objectives.R) · [Selection integrity guide](../../../../vignettes/selection-integrity.qmd) · [Return panels contract](../../../../inst/design/contracts.md#contract-result-return-panels) · [Objectives contract](../../../../inst/design/contracts.md#contract-result-business-objectives) |
| **Reporting and visualisation**. Text presentation 2,280 lines across package families, plot 38, result-projection entry points and selected helpers 109. | `plot.ledgr_backtest()` calls `ledgr_compute_equity_curve()` and then `ggplot2`, optionally `gridExtra`. `as_tibble.ledgr_backtest()` exposes the same equity and drawdown helper through `ledgr_results(bt, "equity")` with the run ID. DBI and DuckDB are reached via the verified result reader. `print.ledgr_backtest()` and `summary.ledgr_backtest()` also use headline SQL or core diagnostics for status, sizing, valuation, execution timing and completion. `print.ledgr_sweep_review()` presents a limited preview of an independently ranked population. [Plot](../../../../R/plot.R) · [Backtest results](../../../../R/backtest-results.R) · [Sweep review](../../../../R/sweep-review.R) | Standard result classes and their `print`, `summary` and `as_tibble` dispatch carry the package's first-screen disclosures and failure semantics. A chart using public tables has one public dependency boundary and needs no handle when the caller provides the table. Moving registered prints costs default discoverability and repeats disclosure and reopen tests. [WS11a first screens and query probes](../../ws11a/round3/README.md) · [Result reader tests](../../../../tests/testthat/test-result-reads-and-explanations.R) · [Metrics guide](../../../../vignettes/metrics-and-accounting.qmd) |
| **Research utilities**. Synthetic and teaching inputs 715 lines, signal and selection helpers 782, target sizing 745, indicator development and registry 227. | `ledgr_sim_bars()` preserves the caller RNG, and `ledgr_sim_pit_inputs()` constructs typed facts and a reusable case manifest with R `stats`, `rlang` and `tibble`. `ledgr_signal_strategy()` carries mapping settings into strategy preparation, and the ranking, weight and target helpers use the checked context axis, `collapse`, `rlang` and shared sizing. `ledgr_indicator_dev()` obtains a verified snapshot, owns a dedicated read resource and queries a bounded historical window through DBI and DuckDB. [Synthetic PIT](../../../../R/sim-pit-inputs.R) · [Signal wrapper](../../../../R/signal-strategy.R) · [Target sizing](../../../../R/strategy-helpers.R) · [Development handle](../../../../R/indicator-dev.R) | `ledgr_signal`, `ledgr_selection`, `ledgr_weights`, `ledgr_target` have prints. `ledgr_indicator_dev` has `print` and `close` and owns its handle lifetime. Pure examples are easy to teach or reuse. Eligibility, rounding, input shapes and deterministic strategy admission require shared conformance. [Strategy output tests](../../../../tests/testthat/test-strategy-outputs.R) · [Strategy tools guide](../../../../vignettes/strategy-authoring-tools.qmd) · [Custom indicators guide](../../../../vignettes/custom-indicators.qmd) |
| **Sharadar seam**. Zero provider-specific R lines in core. Shared canonical input, seal and fact reads 5,483 lines; optional qlcal bridge 129. | Adapter maps bars and instrument metadata, membership, calendar, lifetime, status and corporate actions to `ledgr_facts_*()`, validates them, and uses `ledgr_snapshot_from_df()` / the sealed snapshot readers. `ledgr_facts_sessions_qlcal()` materializes a caller-owned calendar into facts, with qlcal in Suggests. Compare Yahoo's 84 separate connector lines using optional `quantmod`/`zoo` and calling the same snapshot constructor. Canonical code directly uses DBI/DuckDB, tibble, rlang and digest. [Facts](../../../../R/availability-facts.R) · [Snapshot adapters](../../../../R/snapshot_adapters.R) · [Canonical evidence](../../../../R/snapshot-native.R) | Core owns normalized timing, typed family scope, provenance, fact and snapshot identity, sealing, validated reopen and `ledgr_fact_family` / `ledgr_facts` / `ledgr_snapshot` presentation and lifecycle. Provider owner supplies licensing, mapping, currency/share basis, coverage and alignment evidence and independent conformance examples. [Earlier adapter survey](../../../../inst/design/ledgr_v0_2_2_spec_packet/sharadar_adapter_survey.md) · [Snapshot tests](../../../../tests/testthat/test-snapshot-point-in-time-facts.R) · [Provider how-to](../../../../vignettes/corporate-action-adapter-authoring.qmd) |
| **Crypto seam**. Zero `crypto2` provider-specific R lines. Uses the same 5,483-line canonical seam plus shared spot rules 2,155, metric conventions 585 and target sizing 745. | `ledgr_facts_sessions()`, membership snapshots, lifetime and trading status feed the sealed snapshot path. `ledgr_experiment(quantity_step = , valuation_policy = , metric_context = ledgr_metric_crypto())`, core cost constructors and standard target helpers feed the same fold. `ledgr_calendar_crypto()`/`ledgr_metric_crypto()` supply typed conventions and have zero provider dependency. `quantity_step` binds the public experiment to quantity validation, target sizing and durable identity. [Steps](../../../../R/quantity-step.R) · [Metric context](../../../../R/metric-context.R) · [Availability rules](../../../../R/availability-economics.R) | Calendar, metric and snapshot class/dispatch obligations stay with core. The provider owns downloader retries/coverage, stable IDs, UTC mapping, rank publication lags and migration mappings. Earlier private studies admitted only well-described spot history. Tests should exercise synthetic round-trip, fractional sizing, missed venue data and disclosed assumptions under the public interfaces. [Readiness spike](../../../spikes/crypto-readiness/closeout.md) · [Strategy output tests](../../../../tests/testthat/test-strategy-outputs.R) |
| **ledgr.ml seam**. Zero learner-specific production lines. Shared causal history 3,542, shared feature rules 3,571 and walk-forward orchestration/evidence 3,494. | Current `ledgr_history_frame()`, `ledgr_history_matrix()`, `ledgr_history_info()`, feature declarations, `ledgr_pulse_snapshot()`, strategy helpers, result and walk-forward readers serve public research input/inspection. `ledgr_walk_forward_impl()` normalizes the executable grid and uses the existing sweep and run. The graph sees core dependencies through snapshot preparation, metric-context identity, parallel work and retained evidence. `mirai`/`nanotime` are conditional paths, and `pkgload` is a worker development route. Learner and tensor dependencies belong to the companion. [History](../../../../R/history-frame.R) · [Walk-forward](../../../../R/walk-forward.R) · [Workers](../../../../R/parallel-workers.R) | `ledgr_history_matrix` has matrix/arithmetic/subset dispatch, `ledgr_walk_forward_results` has candidate/print dispatch. A full supervised experiment also needs a public panel with eligibility, label maturity and explicit split membership plus validation of score rows, vintages and clocks. These future core responsibilities are covered by the accepted direction. The future companion owns fit/predict framework conversion and isolated dispatch. [Causal history guide](../../../../vignettes/causal-history.qmd) · [Walk-forward guide](../../../../vignettes/walk-forward.qmd) · [Panel boundary](../../../../inst/design/rfc/rfc_feature_projection_shape_and_lookback_v0_1_8_x_synthesis.md#ml-panel-boundary) |

## Revision 61 and M1

[Revision 61](../../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-61)
asks for maintainer evidence across the current sources. M1's [advisory comparison](https://github.com/blechturm/ledgr/blob/a6da27b75f6ff4fa2d3ec64150925ad8bb072d2d/dev/audit/m1/followup/revision61.md)
used `e3a31fe5`, a distinct M1 candidate incorporating research corrections
and lacking the integrated Cut 58 product tracks. Its v0.2.2 counts match
this reproduction. Integrated Cut 58 has 167 R files and 2,192 named
definitions versus 163 and 2,139 in M1's candidate. The p95 function span
remains 82 versus 98 on v0.2.2. Decisions excluding/including nested bodies
are 5,327/6,100 on Cut 58, 5,197/5,926 on the M1 candidate and 4,659/5,147 on
v0.2.2. The latest Cut 58 count is 239 nonlocal writes in 29 definitions.
Exactly equal bodies account for 16 definitions in seven groups. This
compares deparsed bodies and ignores arguments and near-duplicates. Most
frequent observed co-changes include runner with fold engine (22), output
handler (22) and sweep (20), and sweep with walk-forward (19 on Cut 58 versus
17 in the M1 comparison). These histories include deliberate migrations and
deletions and convey no direction of dependency.

The 1,134-line fold envelope still has 12 outer and 145 total decisions,
and 112 nonlocal assignments. Use M1's [phase ownership map](https://github.com/blechturm/ledgr/blob/a6da27b75f6ff4fa2d3ec64150925ad8bb072d2d/dev/audit/m1/ownership.md)
for cash, FIFO, positions, valuation, effects, and rollback/publication.
Cash is installed on settlement and adjusted on the committed fill path in
the same fold. The diagnostics and effects buffers capture the accepted prefix
for replay and publication. The boundary map retains those responsibilities
together. `ledgr_carrier_problem()` still has 83 outer decisions. Walk-forward's
236-line implementation still has 20 outer and 21 total. Shared validation or
an apparent cross-file edge alone supplies no case for extraction.

`pending-M1` · Input agreement belongs with diagnostic construction and
panel-to-sweep evidence agreement belongs with the filter. M1's advisory
findings independently traced both responsibilities. Accepted performance
admissibility Q1–Q6 binds completion evidence, retained data exports, a
coordinated current-format transition and explicit candidate extraction from
review. `revalidate-after-M1` · Refresh the diagnostic/reporting paths that
read completed eligible populations, compare existing selection provenance
after reopening and rerun ownership counts against the actual integrated
source as part of the existing verification. The displayed review preview
has a separate role from the selectable ranked population. The installed
baseline has no `ledgr_candidate.ledgr_sweep_review` registration.
[M1 maintainer decisions](https://github.com/blechturm/ledgr/blob/70ff12a2/inst/design/rfc/rfc_performance_admissibility_v0_3_0_maintainer_decisions.md)
