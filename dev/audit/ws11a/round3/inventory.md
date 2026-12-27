# WS11a inventory

[Findings](README.md) · [Console gallery](gallery.md) · [Exports](#exports) · [Fallbacks](#fallbacks)

## Display methods

One exercised case per registered method. Each size pair gives logical lines and the widest line in display columns before terminal wrapping. Local paths are measured before masking. The gallery records the returned value and visibility.

| Method | Source | Example | Width 80 | Width 120 |
| --- | --- | --- | ---: | ---: |
| `format.ledgr_metrics` | [backtest-results.R:455](../../../../R/backtest-results.R#L455) | [formatted](gallery.md#formatted) | 11 / 103 | 11 / 103 |
| `print.ledgr_adjust_basis` | [strategy-helpers.R:618](../../../../R/strategy-helpers.R#L618) | [basis](gallery.md#basis) | 8 / 29 | 8 / 29 |
| `print.ledgr_backtest` | [backtest-results.R:645](../../../../R/backtest-results.R#L645) | [flat](gallery.md#flat) | 21 / 105 | 21 / 105 |
| `print.ledgr_business_objective` | [business-objective.R:55](../../../../R/business-objective.R#L55) | [objective](gallery.md#objective) | 6 / 35 | 6 / 35 |
| `print.ledgr_calendar` | [metric-context.R:77](../../../../R/metric-context.R#L77) | [calendar](gallery.md#calendar) | 7 / 31 | 7 / 31 |
| `print.ledgr_comparison` | [run-store.R:740](../../../../R/run-store.R#L740) | [comparison](gallery.md#comparison) | 15 / 92 | 14 / 101 |
| `print.ledgr_config` | [backtest-config.R:427](../../../../R/backtest-config.R#L427) | [config](gallery.md#config) | 8 / 57 | 8 / 57 |
| `print.ledgr_dsr` | [validation-dsr.R:264](../../../../R/validation-dsr.R#L264) | [dsr](gallery.md#dsr) | 17 / 74 | 16 / 86 |
| `print.ledgr_effective_trials` | [validation-dsr.R:116](../../../../R/validation-dsr.R#L116) | [trials](gallery.md#trials) | 16 / 40 | 16 / 40 |
| `print.ledgr_executable_grid` | [param-grid.R:406](../../../../R/param-grid.R#L406) | [grid](gallery.md#grid) | 4 / 21 | 4 / 21 |
| `print.ledgr_experiment` | [experiment.R:698](../../../../R/experiment.R#L698) | [experiment](gallery.md#experiment) | 13 / 83 | 13 / 83 |
| `print.ledgr_experiment_plan` | [availability-policy.R:380](../../../../R/availability-policy.R#L380) | [plan](gallery.md#plan) | 11 / 84 | 11 / 84 |
| `print.ledgr_extracted_strategy` | [strategy-extract.R:293](../../../../R/strategy-extract.R#L293) | [strategy](gallery.md#strategy) | 22 / 85 | 22 / 85 |
| `print.ledgr_fact_family` | [availability-facts.R:1460](../../../../R/availability-facts.R#L1460) | [sessions](gallery.md#sessions) | 4 / 17 | 4 / 17 |
| `print.ledgr_facts` | [availability-facts.R:1479](../../../../R/availability-facts.R#L1479) | [facts](gallery.md#facts) | 3 / 28 | 3 / 28 |
| `print.ledgr_facts_history` | [availability-inspection.R:147](../../../../R/availability-inspection.R#L147) | [versions](gallery.md#versions) | 30 / 103 | 18 / 103 |
| `print.ledgr_facts_report` | [availability-facts.R:1490](../../../../R/availability-facts.R#L1490) | [validation](gallery.md#validation) | 12 / 41 | 12 / 41 |
| `print.ledgr_facts_resolution` | [availability-inspection.R:160](../../../../R/availability-inspection.R#L160) | [resolution](gallery.md#resolution) | 14 / 78 | 11 / 98 |
| `print.ledgr_feature_map` | [feature-map.R:299](../../../../R/feature-map.R#L299) | [map](gallery.md#map) | 4 / 17 | 4 / 17 |
| `print.ledgr_fold` | [walk-forward-folds.R:240](../../../../R/walk-forward-folds.R#L240) | [fold](gallery.md#fold) | 7 / 52 | 7 / 52 |
| `print.ledgr_fold_list` | [walk-forward-folds.R:255](../../../../R/walk-forward-folds.R#L255) | [folds](gallery.md#folds) | 10 / 57 | 10 / 57 |
| `print.ledgr_history` | [history-frame.R:1812](../../../../R/history-frame.R#L1812) | [history-raw](gallery.md#history-raw) | 52 / 77 | 30 / 118 |
| `print.ledgr_history_info` | [history-frame.R:1692](../../../../R/history-frame.R#L1692) | [history-info-raw](gallery.md#history-info-raw) | 11 / 50 | 11 / 50 |
| `print.ledgr_history_policy` | [history-policy.R:164](../../../../R/history-policy.R#L164) | [carry](gallery.md#carry) | 5 / 40 | 5 / 40 |
| `print.ledgr_indicator` | [indicator.R:244](../../../../R/indicator.R#L244) | [indicator](gallery.md#indicator) | 8 / 45 | 8 / 45 |
| `print.ledgr_indicator_bundle` | [indicator-bundle.R:8](../../../../R/indicator-bundle.R#L8) | [bundle](gallery.md#bundle) | 9 / 22 | 9 / 22 |
| `print.ledgr_indicator_dev` | [indicator-dev.R:170](../../../../R/indicator-dev.R#L170) | [development](gallery.md#development) | 5 / 35 | 5 / 35 |
| `print.ledgr_k_ratio` | [validation-k-ratio.R:97](../../../../R/validation-k-ratio.R#L97) | [k](gallery.md#k) | 16 / 74 | 16 / 74 |
| `print.ledgr_metric_context` | [metric-context.R:282](../../../../R/metric-context.R#L282) | [metrics-setup](gallery.md#metrics-setup) | 6 / 80 | 6 / 80 |
| `print.ledgr_metrics` | [backtest-results.R:502](../../../../R/backtest-results.R#L502) | [metrics](gallery.md#metrics) | 13 / 96 | 13 / 96 |
| `print.ledgr_min_track_record` | [validation-min-track-record.R:97](../../../../R/validation-min-track-record.R#L97) | [track](gallery.md#track) | 18 / 74 | 17 / 110 |
| `print.ledgr_objective_criterion` | [business-objective.R:246](../../../../R/business-objective.R#L246) | [criterion](gallery.md#criterion) | 4 / 27 | 4 / 27 |
| `print.ledgr_opening` | [experiment.R:140](../../../../R/experiment.R#L140) | [opening](gallery.md#opening) | 5 / 18 | 5 / 18 |
| `print.ledgr_param_ref` | [feature-parameters.R:26](../../../../R/feature-parameters.R#L26) | [parameter](gallery.md#parameter) | 3 / 11 | 3 / 11 |
| `print.ledgr_pbo` | [validation-pbo.R:139](../../../../R/validation-pbo.R#L139) | [pbo](gallery.md#pbo) | 14 / 80 | 12 / 106 |
| `print.ledgr_precomputed_features` | [precompute-features.R:145](../../../../R/precompute-features.R#L145) | [precomputed](gallery.md#precomputed) | 7 / 56 | 7 / 56 |
| `print.ledgr_pulse_context` | [pulse-snapshot.R:277](../../../../R/pulse-snapshot.R#L277) | [pulse](gallery.md#pulse) | 9 / 31 | 9 / 31 |
| `print.ledgr_result_table` | [result-table.R:69](../../../../R/result-table.R#L69) | [flat-fills](gallery.md#flat-fills) | 4 / 78 | 3 / 113 |
| `print.ledgr_risk_free_rate` | [metric-context.R:131](../../../../R/metric-context.R#L131) | [risk-free](gallery.md#risk-free) | 4 / 21 | 4 / 21 |
| `print.ledgr_risk_model` | [risk-model.R:85](../../../../R/risk-model.R#L85) | [risk](gallery.md#risk) | 5 / 19 | 5 / 19 |
| `print.ledgr_run_completion` | [availability-results.R:197](../../../../R/availability-results.R#L197) | [flat-completion](gallery.md#flat-completion) | 13 / 64 | 13 / 64 |
| `print.ledgr_run_explanation` | [availability-results.R:859](../../../../R/availability-results.R#L859) | [flat-why](gallery.md#flat-why) | 10 / 70 | 9 / 105 |
| `print.ledgr_run_info` | [run-store.R:1012](../../../../R/run-store.R#L1012) | [run-info](gallery.md#run-info) | 32 / 82 | 32 / 82 |
| `print.ledgr_run_list` | [run-store.R:882](../../../../R/run-store.R#L882) | [empty](gallery.md#empty) | 7 / 214 | 7 / 214 |
| `print.ledgr_selection` | [strategy-types.R:593](../../../../R/strategy-types.R#L593) | [selection](gallery.md#selection) | 4 / 28 | 4 / 28 |
| `print.ledgr_selection_rule` | [walk-forward-selection.R:27](../../../../R/walk-forward-selection.R#L27) | [rule](gallery.md#rule) | 5 / 25 | 5 / 25 |
| `print.ledgr_signal` | [strategy-types.R:588](../../../../R/strategy-types.R#L588) | [signal](gallery.md#signal) | 4 / 25 | 4 / 25 |
| `print.ledgr_snapshot` | [snapshot.R:261](../../../../R/snapshot.R#L261) | [snapshot](gallery.md#snapshot) | 9 / 59 | 9 / 59 |
| `print.ledgr_strategy_grid` | [param-grid.R:401](../../../../R/param-grid.R#L401) | [large-grid](gallery.md#large-grid) | 5 / 148 | 5 / 148 |
| `print.ledgr_strategy_preflight` | [strategy-preflight.R:116](../../../../R/strategy-preflight.R#L116) | [preflight](gallery.md#preflight) | 6 / 62 | 6 / 62 |
| `print.ledgr_sweep_candidate` | [sweep.R:914](../../../../R/sweep.R#L914) | [candidate](gallery.md#candidate) | 12 / 82 | 12 / 82 |
| `print.ledgr_sweep_filter_result` | [sweep-filter.R:123](../../../../R/sweep-filter.R#L123) | [filtered](gallery.md#filtered) | 15 / 80 | 12 / 120 |
| `print.ledgr_sweep_info` | [sweep-persistence.R:219](../../../../R/sweep-persistence.R#L219) | [sweep-info](gallery.md#sweep-info) | 20 / 83 | 20 / 83 |
| `print.ledgr_sweep_list` | [sweep-persistence.R:255](../../../../R/sweep-persistence.R#L255) | [saved](gallery.md#saved) | 9 / 76 | 7 / 117 |
| `print.ledgr_sweep_results` | [sweep.R:946](../../../../R/sweep.R#L946) | [sweep](gallery.md#sweep) | 20 / 697 | 19 / 697 |
| `print.ledgr_sweep_review` | [sweep-review.R:95](../../../../R/sweep-review.R#L95) | [review](gallery.md#review) | 27 / 74 | 27 / 119 |
| `print.ledgr_target` | [strategy-types.R:603](../../../../R/strategy-types.R#L603) | [large-target](gallery.md#large-target) | 4 / 54 | 4 / 54 |
| `print.ledgr_universe_rule` | [availability-policy.R:120](../../../../R/availability-policy.R#L120) | [universe](gallery.md#universe) | 2 / 30 | 2 / 30 |
| `print.ledgr_valuation_policy` | [availability-policy.R:128](../../../../R/availability-policy.R#L128) | [valuation](gallery.md#valuation) | 3 / 28 | 3 / 28 |
| `print.ledgr_valuation_summary` | [valuation-summary.R:363](../../../../R/valuation-summary.R#L363) | [incomplete-valuation](gallery.md#incomplete-valuation) | 19 / 140 | 19 / 140 |
| `print.ledgr_walk_forward_degradation` | [walk-forward-inspection.R:785](../../../../R/walk-forward-inspection.R#L785) | [degradation](gallery.md#degradation) | 8 / 117 | 7 / 118 |
| `print.ledgr_walk_forward_grid` | [walk-forward-grid.R:129](../../../../R/walk-forward-grid.R#L129) | [wf-grid](gallery.md#wf-grid) | 4 / 85 | 4 / 85 |
| `print.ledgr_walk_forward_results` | [walk-forward.R:352](../../../../R/walk-forward.R#L352) | [walk](gallery.md#walk) | 18 / 87 | 17 / 118 |
| `print.ledgr_weights` | [strategy-types.R:598](../../../../R/strategy-types.R#L598) | [weights](gallery.md#weights) | 4 / 26 | 4 / 26 |
| `str.ledgr_pulse_context` | [pulse-context.R:253](../../../../R/pulse-context.R#L253) | [pulse-str](gallery.md#pulse-str) | 28 / 30 | 28 / 30 |
| `summary.ledgr_backtest` | [backtest-results.R:830](../../../../R/backtest-results.R#L830) | [flat-summary](gallery.md#flat-summary) | 60 / 85 | 60 / 85 |
| `summary.ledgr_snapshot` | [snapshot.R:332](../../../../R/snapshot.R#L332) | [snapshot-summary](gallery.md#snapshot-summary) | 13 / 59 | 13 / 59 |

## Fallbacks

Public results observed without an applicable ledgr print method. Base matrices and lists may print attributes in full. Ordinary tibbles, vectors and other unclassed results remain in the gallery.

| Class chain | Example | Width 80 | Width 120 |
| --- | --- | ---: | ---: |
| `ledgr_history_matrix/matrix/array` | [matrix-raw](gallery.md#matrix-raw) | 111 / 79 | 105 / 119 |
| `ledgr_history_matrix/matrix/array` | [matrix-default](gallery.md#matrix-default) | 111 / 79 | 105 / 119 |
| `ledgr_cost_zero/ledgr_cost_model` | [cost](gallery.md#cost) | 20 / 41 | 20 / 41 |
| `ledgr_timing_next_open/ledgr_timing_model` | [timing](gallery.md#timing) | 14 / 53 | 14 / 53 |
| `ledgr_corporate_action_policy/list` | [actions-policy](gallery.md#actions-policy) | 46 / 73 | 46 / 73 |
| `ledgr_sweep_retention/list` | [retention](gallery.md#retention) | 11 / 51 | 11 / 51 |
| `ledgr_strategy_schedule_rule/list` | [schedule](gallery.md#schedule) | 11 / 65 | 11 / 65 |
| `ledgr_corporate_action_summary/list` | [corporate-actions](gallery.md#corporate-actions) | 98 / 80 | 89 / 120 |
| `ledgr_return_panel/ledgr_sweep_returns_panel/list` | [panel](gallery.md#panel) | 104 / 80 | 101 / 118 |
| `ledgr_promotion_context/list` | [promotion](gallery.md#promotion) | 947 / 76 | 947 / 76 |
| `ledgr_promotion_context/list` | [by-id](gallery.md#by-id) | 947 / 76 | 947 / 76 |

## Exports

Each name links to its Rd topic. The last two columns count files with a literal call on one line in the README and source vignettes, then top-level test and helper R files. This includes examples and comments. Dynamic calls and external consumers are outside the count. Zero is insufficient grounds for removal.

| Export and help | Definition | Guides | Tests |
| --- | --- | ---: | ---: |
| [`ledgr_adapter_csv`](../../../../man/ledgr_adapter_csv.Rd) | [indicator-adapters.R:104](../../../../R/indicator-adapters.R#L104) | 1 | 1 |
| [`ledgr_adapter_r`](../../../../man/ledgr_adapter_r.Rd) | [indicator-adapters.R:22](../../../../R/indicator-adapters.R#L22) | 2 | 1 |
| [`ledgr_adjust_basis`](../../../../man/ledgr_adjust_basis.Rd) | [strategy-helpers.R:504](../../../../R/strategy-helpers.R#L504) | 2 | 2 |
| [`ledgr_align_weights`](../../../../man/ledgr_align_weights.Rd) | [history-frame.R:1766](../../../../R/history-frame.R#L1766) | 2 | 3 |
| [`ledgr_backtest_bench`](../../../../man/ledgr_backtest_bench.Rd) | [backtest-results.R:329](../../../../R/backtest-results.R#L329) | 0 | 1 |
| [`ledgr_business_objective`](../../../../man/ledgr_business_objective.Rd) | [business-objective.R:22](../../../../R/business-objective.R#L22) | 1 | 2 |
| [`ledgr_calendar`](../../../../man/ledgr_calendar.Rd) | [metric-context.R:28](../../../../R/metric-context.R#L28) | 0 | 1 |
| [`ledgr_calendar_crypto`](../../../../man/ledgr_calendar.Rd) | [metric-context.R:66](../../../../R/metric-context.R#L66) | 0 | 0 |
| [`ledgr_calendar_us_equity`](../../../../man/ledgr_calendar.Rd) | [metric-context.R:54](../../../../R/metric-context.R#L54) | 1 | 0 |
| [`ledgr_candidate`](../../../../man/ledgr_candidate.Rd) | [sweep.R:512](../../../../R/sweep.R#L512) | 5 | 21 |
| [`ledgr_candidate_reproduction_key`](../../../../man/ledgr_candidate_reproduction_key.Rd) | [sweep.R:617](../../../../R/sweep.R#L617) | 1 | 6 |
| [`ledgr_compute_metrics`](../../../../man/ledgr_compute_metrics.Rd) | [backtest-results.R:425](../../../../R/backtest-results.R#L425) | 2 | 9 |
| [`ledgr_corporate_action_summary`](../../../../man/ledgr_corporate_action_summary.Rd) | [corporate-action-results.R:432](../../../../R/corporate-action-results.R#L432) | 3 | 8 |
| [`ledgr_corporate_actions`](../../../../man/ledgr_corporate_action_policy.Rd) | [corporate-action-policy.R:196](../../../../R/corporate-action-policy.R#L196) | 1 | 11 |
| [`ledgr_corporate_actions_research`](../../../../man/ledgr_corporate_action_policy.Rd) | [corporate-action-policy.R:247](../../../../R/corporate-action-policy.R#L247) | 1 | 5 |
| [`ledgr_corporate_actions_strict`](../../../../man/ledgr_corporate_action_policy.Rd) | [corporate-action-policy.R:253](../../../../R/corporate-action-policy.R#L253) | 1 | 4 |
| [`ledgr_cost_chain`](../../../../man/ledgr_cost_spread_bps.Rd) | [cost-model.R:85](../../../../R/cost-model.R#L85) | 1 | 4 |
| [`ledgr_cost_describe`](../../../../man/ledgr_cost_steps.Rd) | [cost-model.R:140](../../../../R/cost-model.R#L140) | 1 | 0 |
| [`ledgr_cost_fixed_fee`](../../../../man/ledgr_cost_spread_bps.Rd) | [cost-model.R:55](../../../../R/cost-model.R#L55) | 1 | 10 |
| [`ledgr_cost_notional_bps_fee`](../../../../man/ledgr_cost_spread_bps.Rd) | [cost-model.R:65](../../../../R/cost-model.R#L65) | 2 | 4 |
| [`ledgr_cost_spread_bps`](../../../../man/ledgr_cost_spread_bps.Rd) | [cost-model.R:45](../../../../R/cost-model.R#L45) | 2 | 4 |
| [`ledgr_cost_steps`](../../../../man/ledgr_cost_steps.Rd) | [cost-model.R:120](../../../../R/cost-model.R#L120) | 0 | 1 |
| [`ledgr_cost_zero`](../../../../man/ledgr_cost_spread_bps.Rd) | [cost-model.R:75](../../../../R/cost-model.R#L75) | 23 | 75 |
| [`ledgr_db_init`](../../../../man/ledgr_db_init.Rd) | [public-api.R:118](../../../../R/public-api.R#L118) | 1 | 6 |
| [`ledgr_demo_sma_crossover_strategy`](../../../../man/ledgr_demo_sma_crossover_strategy.Rd) | [demo-strategies.R:35](../../../../R/demo-strategies.R#L35) | 2 | 2 |
| [`ledgr_dsr`](../../../../man/ledgr_dsr.Rd) | [validation-dsr.R:155](../../../../R/validation-dsr.R#L155) | 1 | 3 |
| [`ledgr_effective_trials`](../../../../man/ledgr_effective_trials.Rd) | [validation-dsr.R:24](../../../../R/validation-dsr.R#L24) | 1 | 2 |
| [`ledgr_experiment`](../../../../man/ledgr_experiment.Rd) | [experiment.R:271](../../../../R/experiment.R#L271) | 23 | 75 |
| [`ledgr_experiment_plan`](../../../../man/ledgr_experiment_plan.Rd) | [availability-policy.R:315](../../../../R/availability-policy.R#L315) | 2 | 4 |
| [`ledgr_facts`](../../../../man/ledgr_facts.Rd) | [availability-facts.R:1000](../../../../R/availability-facts.R#L1000) | 8 | 15 |
| [`ledgr_facts_equity_corporate_actions`](../../../../man/ledgr_facts.Rd) | [availability-facts.R:615](../../../../R/availability-facts.R#L615) | 5 | 16 |
| [`ledgr_facts_history`](../../../../man/ledgr_facts_inspection.Rd) | [availability-inspection.R:42](../../../../R/availability-inspection.R#L42) | 3 | 1 |
| [`ledgr_facts_lifetime`](../../../../man/ledgr_facts.Rd) | [availability-facts.R:348](../../../../R/availability-facts.R#L348) | 4 | 9 |
| [`ledgr_facts_membership_intervals`](../../../../man/ledgr_facts.Rd) | [availability-facts.R:113](../../../../R/availability-facts.R#L113) | 1 | 4 |
| [`ledgr_facts_membership_snapshots`](../../../../man/ledgr_facts.Rd) | [availability-facts.R:167](../../../../R/availability-facts.R#L167) | 4 | 8 |
| [`ledgr_facts_resolve`](../../../../man/ledgr_facts_inspection.Rd) | [availability-inspection.R:93](../../../../R/availability-inspection.R#L93) | 2 | 2 |
| [`ledgr_facts_sessions`](../../../../man/ledgr_facts.Rd) | [availability-facts.R:718](../../../../R/availability-facts.R#L718) | 6 | 11 |
| [`ledgr_facts_sessions_qlcal`](../../../../man/ledgr_facts_sessions_qlcal.Rd) | [availability-facts.R:862](../../../../R/availability-facts.R#L862) | 1 | 1 |
| [`ledgr_facts_trading_status`](../../../../man/ledgr_facts.Rd) | [availability-facts.R:281](../../../../R/availability-facts.R#L281) | 4 | 7 |
| [`ledgr_facts_validate`](../../../../man/ledgr_facts_validate.Rd) | [availability-facts.R:1445](../../../../R/availability-facts.R#L1445) | 1 | 1 |
| [`ledgr_feature_contract_check`](../../../../man/ledgr_feature_contract_check.Rd) | [feature-inspection.R:102](../../../../R/feature-inspection.R#L102) | 1 | 2 |
| [`ledgr_feature_contracts`](../../../../man/ledgr_feature_contracts.Rd) | [feature-inspection.R:34](../../../../R/feature-inspection.R#L34) | 3 | 2 |
| [`ledgr_feature_grid`](../../../../man/ledgr_feature_grid.Rd) | [param-grid.R:37](../../../../R/param-grid.R#L37) | 2 | 5 |
| [`ledgr_feature_id`](../../../../man/ledgr_feature_id.Rd) | [indicator.R:204](../../../../R/indicator.R#L204) | 5 | 2 |
| [`ledgr_feature_map`](../../../../man/ledgr_feature_map.Rd) | [feature-map.R:50](../../../../R/feature-map.R#L50) | 6 | 19 |
| [`ledgr_fold`](../../../../man/ledgr_fold.Rd) | [walk-forward-folds.R:54](../../../../R/walk-forward-folds.R#L54) | 0 | 12 |
| [`ledgr_folds_anchored`](../../../../man/ledgr_fold.Rd) | [walk-forward-folds.R:174](../../../../R/walk-forward-folds.R#L174) | 0 | 1 |
| [`ledgr_folds_rolling`](../../../../man/ledgr_fold.Rd) | [walk-forward-folds.R:106](../../../../R/walk-forward-folds.R#L106) | 2 | 10 |
| [`ledgr_grid_add_baseline`](../../../../man/ledgr_feature_grid.Rd) | [param-grid.R:120](../../../../R/param-grid.R#L120) | 0 | 1 |
| [`ledgr_grid_cross`](../../../../man/ledgr_feature_grid.Rd) | [param-grid.R:67](../../../../R/param-grid.R#L67) | 2 | 5 |
| [`ledgr_grid_named`](../../../../man/ledgr_feature_grid.Rd) | [param-grid.R:105](../../../../R/param-grid.R#L105) | 1 | 39 |
| [`ledgr_history_frame`](../../../../man/ledgr_history_frame.Rd) | [history-frame.R:969](../../../../R/history-frame.R#L969) | 3 | 8 |
| [`ledgr_history_info`](../../../../man/ledgr_history_info.Rd) | [history-frame.R:1659](../../../../R/history-frame.R#L1659) | 1 | 5 |
| [`ledgr_history_matrix`](../../../../man/ledgr_history_matrix.Rd) | [history-frame.R:1479](../../../../R/history-frame.R#L1479) | 2 | 5 |
| [`ledgr_history_policy`](../../../../man/ledgr_history_policy.Rd) | [history-policy.R:22](../../../../R/history-policy.R#L22) | 3 | 10 |
| [`ledgr_ind_ema`](../../../../man/ledgr_ind_ema.Rd) | [indicator-builtins.R:51](../../../../R/indicator-builtins.R#L51) | 1 | 2 |
| [`ledgr_ind_returns`](../../../../man/ledgr_ind_returns.Rd) | [indicator-builtins.R:145](../../../../R/indicator-builtins.R#L145) | 8 | 14 |
| [`ledgr_ind_rsi`](../../../../man/ledgr_ind_rsi.Rd) | [indicator-builtins.R:97](../../../../R/indicator-builtins.R#L97) | 2 | 1 |
| [`ledgr_ind_sma`](../../../../man/ledgr_ind_sma.Rd) | [indicator-builtins.R:14](../../../../R/indicator-builtins.R#L14) | 10 | 28 |
| [`ledgr_ind_ttr`](../../../../man/ledgr_ind_ttr.Rd) | [indicator-ttr.R:146](../../../../R/indicator-ttr.R#L146) | 3 | 3 |
| [`ledgr_ind_ttr_outputs`](../../../../man/ledgr_ind_ttr_outputs.Rd) | [indicator-ttr.R:499](../../../../R/indicator-ttr.R#L499) | 2 | 4 |
| [`ledgr_ind_ttr_warmup_rules`](../../../../man/ledgr_ind_ttr_warmup_rules.Rd) | [indicator-ttr.R:13](../../../../R/indicator-ttr.R#L13) | 1 | 1 |
| [`ledgr_indicator`](../../../../man/ledgr_indicator.Rd) | [indicator.R:90](../../../../R/indicator.R#L90) | 3 | 12 |
| [`ledgr_indicator_dev`](../../../../man/ledgr_indicator_dev.Rd) | [indicator-dev.R:25](../../../../R/indicator-dev.R#L25) | 1 | 3 |
| [`ledgr_indicator_get`](../../../../man/ledgr_indicator_get.Rd) | [indicator.R:481](../../../../R/indicator.R#L481) | 0 | 2 |
| [`ledgr_indicator_list`](../../../../man/ledgr_indicator_list.Rd) | [indicator.R:528](../../../../R/indicator.R#L528) | 0 | 2 |
| [`ledgr_indicator_register`](../../../../man/ledgr_indicator_register.Rd) | [indicator.R:376](../../../../R/indicator.R#L376) | 0 | 1 |
| [`ledgr_indicator_remove`](../../../../man/ledgr_indicator_remove.Rd) | [indicator.R:436](../../../../R/indicator.R#L436) | 0 | 1 |
| [`ledgr_iso_utc`](../../../../man/ledgr_iso_utc.Rd) | [timestamp.R:17](../../../../R/timestamp.R#L17) | 0 | 1 |
| [`ledgr_k_ratio`](../../../../man/ledgr_k_ratio.Rd) | [validation-k-ratio.R:29](../../../../R/validation-k-ratio.R#L29) | 1 | 1 |
| [`ledgr_metric_context`](../../../../man/ledgr_metric_context.Rd) | [metric-context.R:186](../../../../R/metric-context.R#L186) | 3 | 6 |
| [`ledgr_metric_context_hash`](../../../../man/ledgr_metric_context_hash.Rd) | [metric-context.R:330](../../../../R/metric-context.R#L330) | 1 | 1 |
| [`ledgr_metric_crypto`](../../../../man/ledgr_metric_context.Rd) | [metric-context.R:346](../../../../R/metric-context.R#L346) | 1 | 3 |
| [`ledgr_metric_us_equity`](../../../../man/ledgr_metric_context.Rd) | [metric-context.R:337](../../../../R/metric-context.R#L337) | 1 | 1 |
| [`ledgr_min_track_record`](../../../../man/ledgr_min_track_record.Rd) | [validation-min-track-record.R:26](../../../../R/validation-min-track-record.R#L26) | 1 | 2 |
| [`ledgr_objective_diagnostic_threshold`](../../../../man/ledgr_objective_criteria.Rd) | [business-objective.R:222](../../../../R/business-objective.R#L222) | 1 | 1 |
| [`ledgr_objective_even_profit`](../../../../man/ledgr_objective_criteria.Rd) | [business-objective.R:153](../../../../R/business-objective.R#L153) | 0 | 1 |
| [`ledgr_objective_even_trades`](../../../../man/ledgr_objective_criteria.Rd) | [business-objective.R:143](../../../../R/business-objective.R#L143) | 0 | 1 |
| [`ledgr_objective_max_drawdown`](../../../../man/ledgr_objective_criteria.Rd) | [business-objective.R:182](../../../../R/business-objective.R#L182) | 1 | 2 |
| [`ledgr_objective_min_trades`](../../../../man/ledgr_objective_criteria.Rd) | [business-objective.R:202](../../../../R/business-objective.R#L202) | 1 | 1 |
| [`ledgr_objective_positive_trajectory`](../../../../man/ledgr_objective_criteria.Rd) | [business-objective.R:212](../../../../R/business-objective.R#L212) | 1 | 1 |
| [`ledgr_objective_stable_region`](../../../../man/ledgr_objective_criteria.Rd) | [business-objective.R:163](../../../../R/business-objective.R#L163) | 0 | 0 |
| [`ledgr_objective_stable_runs`](../../../../man/ledgr_objective_criteria.Rd) | [business-objective.R:192](../../../../R/business-objective.R#L192) | 0 | 1 |
| [`ledgr_opening`](../../../../man/ledgr_opening.Rd) | [experiment.R:29](../../../../R/experiment.R#L29) | 22 | 75 |
| [`ledgr_opening_from_broker`](../../../../man/ledgr_opening_from_broker.Rd) | [experiment.R:762](../../../../R/experiment.R#L762) | 0 | 1 |
| [`ledgr_param`](../../../../man/ledgr_param.Rd) | [feature-parameters.R:18](../../../../R/feature-parameters.R#L18) | 4 | 14 |
| [`ledgr_parameters`](../../../../man/ledgr_parameters.Rd) | [feature-parameters.R:336](../../../../R/feature-parameters.R#L336) | 0 | 1 |
| [`ledgr_passed_warmup`](../../../../man/ledgr_passed_warmup.Rd) | [feature-map.R:369](../../../../R/feature-map.R#L369) | 7 | 7 |
| [`ledgr_pbo`](../../../../man/ledgr_pbo.Rd) | [validation-pbo.R:33](../../../../R/validation-pbo.R#L33) | 1 | 3 |
| [`ledgr_precompute_features`](../../../../man/ledgr_precompute_features.Rd) | [precompute-features.R:55](../../../../R/precompute-features.R#L55) | 2 | 9 |
| [`ledgr_promote`](../../../../man/ledgr_promote.Rd) | [sweep.R:790](../../../../R/sweep.R#L790) | 4 | 15 |
| [`ledgr_promotion_context`](../../../../man/ledgr_promotion_context.Rd) | [promotion-context.R:301](../../../../R/promotion-context.R#L301) | 4 | 6 |
| [`ledgr_pulse_features`](../../../../man/ledgr_pulse_features.Rd) | [feature-inspection.R:355](../../../../R/feature-inspection.R#L355) | 2 | 2 |
| [`ledgr_pulse_snapshot`](../../../../man/ledgr_pulse_snapshot.Rd) | [pulse-snapshot.R:79](../../../../R/pulse-snapshot.R#L79) | 7 | 18 |
| [`ledgr_pulse_wide`](../../../../man/ledgr_pulse_wide.Rd) | [feature-inspection.R:490](../../../../R/feature-inspection.R#L490) | 1 | 2 |
| [`ledgr_results`](../../../../man/ledgr_results.Rd) | [backtest-results.R:1350](../../../../R/backtest-results.R#L1350) | 14 | 55 |
| [`ledgr_return_panel`](../../../../man/ledgr_return_panel.Rd) | [sweep-retention.R:373](../../../../R/sweep-retention.R#L373) | 1 | 3 |
| [`ledgr_risk_chain`](../../../../man/ledgr_risk_chain.Rd) | [risk-model.R:41](../../../../R/risk-model.R#L41) | 1 | 1 |
| [`ledgr_risk_free_rate`](../../../../man/ledgr_risk_free_rate.Rd) | [metric-context.R:110](../../../../R/metric-context.R#L110) | 1 | 1 |
| [`ledgr_risk_long_only`](../../../../man/ledgr_risk_chain.Rd) | [risk-model.R:68](../../../../R/risk-model.R#L68) | 2 | 2 |
| [`ledgr_risk_max_weight`](../../../../man/ledgr_risk_chain.Rd) | [risk-model.R:77](../../../../R/risk-model.R#L77) | 1 | 9 |
| [`ledgr_risk_none`](../../../../man/ledgr_risk_chain.Rd) | [risk-model.R:59](../../../../R/risk-model.R#L59) | 1 | 1 |
| [`ledgr_rule_argmax`](../../../../man/ledgr_rule_argmax.Rd) | [walk-forward-selection.R:16](../../../../R/walk-forward-selection.R#L16) | 2 | 21 |
| [`ledgr_rule_argmin`](../../../../man/ledgr_rule_argmax.Rd) | [walk-forward-selection.R:22](../../../../R/walk-forward-selection.R#L22) | 0 | 1 |
| [`ledgr_run`](../../../../man/ledgr_run.Rd) | [backtest.R:118](../../../../R/backtest.R#L118) | 21 | 70 |
| [`ledgr_run_archive`](../../../../man/ledgr_run_archive.Rd) | [run-store.R:1285](../../../../R/run-store.R#L1285) | 1 | 4 |
| [`ledgr_run_compare`](../../../../man/ledgr_run_compare.Rd) | [run-store.R:645](../../../../R/run-store.R#L645) | 6 | 7 |
| [`ledgr_run_completion`](../../../../man/ledgr_run_completion.Rd) | [availability-results.R:148](../../../../R/availability-results.R#L148) | 3 | 11 |
| [`ledgr_run_explain`](../../../../man/ledgr_run_explain.Rd) | [availability-results.R:699](../../../../R/availability-results.R#L699) | 4 | 6 |
| [`ledgr_run_fills`](../../../../man/ledgr_run_fills.Rd) | [backtest-fills.R:61](../../../../R/backtest-fills.R#L61) | 1 | 7 |
| [`ledgr_run_info`](../../../../man/ledgr_run_info.Rd) | [run-store.R:969](../../../../R/run-store.R#L969) | 5 | 31 |
| [`ledgr_run_label`](../../../../man/ledgr_run_label.Rd) | [run-store.R:1242](../../../../R/run-store.R#L1242) | 2 | 3 |
| [`ledgr_run_list`](../../../../man/ledgr_run_list.Rd) | [run-store.R:820](../../../../R/run-store.R#L820) | 3 | 28 |
| [`ledgr_run_open`](../../../../man/ledgr_run_open.Rd) | [run-store.R:1111](../../../../R/run-store.R#L1111) | 4 | 21 |
| [`ledgr_run_promotion_context`](../../../../man/ledgr_run_promotion_context.Rd) | [promotion-context.R:325](../../../../R/promotion-context.R#L325) | 1 | 2 |
| [`ledgr_run_strategy`](../../../../man/ledgr_run_strategy.Rd) | [strategy-extract.R:152](../../../../R/strategy-extract.R#L152) | 3 | 4 |
| [`ledgr_run_tag`](../../../../man/ledgr_run_tag.Rd) | [run-tags.R:56](../../../../R/run-tags.R#L56) | 1 | 4 |
| [`ledgr_run_tags`](../../../../man/ledgr_run_tags.Rd) | [run-tags.R:162](../../../../R/run-tags.R#L162) | 0 | 1 |
| [`ledgr_run_untag`](../../../../man/ledgr_run_untag.Rd) | [run-tags.R:111](../../../../R/run-tags.R#L111) | 0 | 2 |
| [`ledgr_schedule_dates`](../../../../man/ledgr_schedule_month_start.Rd) | [strategy-schedule.R:70](../../../../R/strategy-schedule.R#L70) | 1 | 8 |
| [`ledgr_schedule_due`](../../../../man/ledgr_schedule_due.Rd) | [strategy-schedule.R:137](../../../../R/strategy-schedule.R#L137) | 0 | 1 |
| [`ledgr_schedule_from_param`](../../../../man/ledgr_schedule_month_start.Rd) | [strategy-schedule.R:108](../../../../R/strategy-schedule.R#L108) | 0 | 3 |
| [`ledgr_schedule_month_day`](../../../../man/ledgr_schedule_month_start.Rd) | [strategy-schedule.R:95](../../../../R/strategy-schedule.R#L95) | 1 | 2 |
| [`ledgr_schedule_month_end`](../../../../man/ledgr_schedule_month_start.Rd) | [strategy-schedule.R:46](../../../../R/strategy-schedule.R#L46) | 0 | 1 |
| [`ledgr_schedule_month_start`](../../../../man/ledgr_schedule_month_start.Rd) | [strategy-schedule.R:42](../../../../R/strategy-schedule.R#L42) | 2 | 4 |
| [`ledgr_schedule_quarter_start`](../../../../man/ledgr_schedule_month_start.Rd) | [strategy-schedule.R:54](../../../../R/strategy-schedule.R#L54) | 0 | 1 |
| [`ledgr_schedule_week_start`](../../../../man/ledgr_schedule_month_start.Rd) | [strategy-schedule.R:50](../../../../R/strategy-schedule.R#L50) | 1 | 3 |
| [`ledgr_schedule_weekday`](../../../../man/ledgr_schedule_month_start.Rd) | [strategy-schedule.R:80](../../../../R/strategy-schedule.R#L80) | 1 | 2 |
| [`ledgr_schedule_year_start`](../../../../man/ledgr_schedule_month_start.Rd) | [strategy-schedule.R:58](../../../../R/strategy-schedule.R#L58) | 0 | 1 |
| [`ledgr_select_lowest`](../../../../man/ledgr_select_top.Rd) | [strategy-helpers.R:108](../../../../R/strategy-helpers.R#L108) | 1 | 1 |
| [`ledgr_select_top`](../../../../man/ledgr_select_top.Rd) | [strategy-helpers.R:102](../../../../R/strategy-helpers.R#L102) | 4 | 3 |
| [`ledgr_selection`](../../../../man/ledgr_selection.Rd) | [strategy-types.R:432](../../../../R/strategy-types.R#L432) | 5 | 3 |
| [`ledgr_signal`](../../../../man/ledgr_signal.Rd) | [strategy-types.R:346](../../../../R/strategy-types.R#L346) | 0 | 2 |
| [`ledgr_signal_return`](../../../../man/ledgr_signal_return.Rd) | [strategy-helpers.R:72](../../../../R/strategy-helpers.R#L72) | 4 | 4 |
| [`ledgr_signal_strategy`](../../../../man/ledgr_signal_strategy.Rd) | [signal-strategy.R:51](../../../../R/signal-strategy.R#L51) | 1 | 6 |
| [`ledgr_sim_bars`](../../../../man/ledgr_sim_bars.Rd) | [sim-bars.R:21](../../../../R/sim-bars.R#L21) | 1 | 2 |
| [`ledgr_sim_pit_inputs`](../../../../man/ledgr_sim_pit_inputs.Rd) | [sim-pit-inputs.R:60](../../../../R/sim-pit-inputs.R#L60) | 2 | 2 |
| [`ledgr_snapshot_close`](../../../../man/ledgr_snapshot_close.Rd) | [snapshot.R:199](../../../../R/snapshot.R#L199) | 25 | 77 |
| [`ledgr_snapshot_create`](../../../../man/ledgr_snapshot_create.Rd) | [snapshots-create.R:36](../../../../R/snapshots-create.R#L36) | 0 | 5 |
| [`ledgr_snapshot_from_csv`](../../../../man/ledgr_snapshot_from_csv.Rd) | [snapshot_adapters.R:473](../../../../R/snapshot_adapters.R#L473) | 1 | 2 |
| [`ledgr_snapshot_from_df`](../../../../man/ledgr_snapshot_from_df.Rd) | [snapshot_adapters.R:42](../../../../R/snapshot_adapters.R#L42) | 25 | 62 |
| [`ledgr_snapshot_from_yahoo`](../../../../man/ledgr_snapshot_from_yahoo.Rd) | [snapshot_adapters.R:704](../../../../R/snapshot_adapters.R#L704) | 1 | 0 |
| [`ledgr_snapshot_info`](../../../../man/ledgr_snapshot_info.Rd) | [snapshots-info.R:57](../../../../R/snapshots-info.R#L57) | 2 | 13 |
| [`ledgr_snapshot_list`](../../../../man/ledgr_snapshot_list.Rd) | [snapshots-list.R:27](../../../../R/snapshots-list.R#L27) | 1 | 1 |
| [`ledgr_snapshot_open`](../../../../man/ledgr_snapshot_open.Rd) | [snapshots-list.R:179](../../../../R/snapshots-list.R#L179) | 8 | 22 |
| [`ledgr_snapshot_quarantine`](../../../../man/ledgr_snapshot_quarantine.Rd) | [snapshot-quarantine.R:20](../../../../R/snapshot-quarantine.R#L20) | 1 | 3 |
| [`ledgr_snapshot_seal`](../../../../man/ledgr_snapshot_seal.Rd) | [snapshots-seal.R:71](../../../../R/snapshots-seal.R#L71) | 0 | 5 |
| [`ledgr_state_reconstruct`](../../../../man/ledgr_state_reconstruct.Rd) | [public-api.R:201](../../../../R/public-api.R#L201) | 1 | 8 |
| [`ledgr_strategy_grid`](../../../../man/ledgr_feature_grid.Rd) | [param-grid.R:52](../../../../R/param-grid.R#L52) | 4 | 8 |
| [`ledgr_strategy_preflight`](../../../../man/ledgr_strategy_preflight.Rd) | [strategy-preflight.R:108](../../../../R/strategy-preflight.R#L108) | 5 | 6 |
| [`ledgr_strategy_result`](../../../../man/ledgr_strategy_result.Rd) | [strategy-state.R:398](../../../../R/strategy-state.R#L398) | 2 | 7 |
| [`ledgr_sweep`](../../../../man/ledgr_sweep.Rd) | [sweep.R:108](../../../../R/sweep.R#L108) | 9 | 44 |
| [`ledgr_sweep_filter`](../../../../man/ledgr_sweep_filter.Rd) | [sweep-filter.R:30](../../../../R/sweep-filter.R#L30) | 1 | 2 |
| [`ledgr_sweep_info`](../../../../man/ledgr_sweep_save.Rd) | [sweep-persistence.R:179](../../../../R/sweep-persistence.R#L179) | 1 | 0 |
| [`ledgr_sweep_list`](../../../../man/ledgr_sweep_save.Rd) | [sweep-persistence.R:116](../../../../R/sweep-persistence.R#L116) | 2 | 1 |
| [`ledgr_sweep_open`](../../../../man/ledgr_sweep_save.Rd) | [sweep-persistence.R:95](../../../../R/sweep-persistence.R#L95) | 1 | 15 |
| [`ledgr_sweep_retention`](../../../../man/ledgr_sweep_retention.Rd) | [sweep-retention.R:20](../../../../R/sweep-retention.R#L20) | 2 | 13 |
| [`ledgr_sweep_returns`](../../../../man/ledgr_sweep_returns.Rd) | [sweep-retention.R:270](../../../../R/sweep-retention.R#L270) | 1 | 10 |
| [`ledgr_sweep_returns_data_frame`](../../../../man/ledgr_sweep_returns.Rd) | [sweep-retention.R:510](../../../../R/sweep-retention.R#L510) | 0 | 0 |
| [`ledgr_sweep_returns_matrix`](../../../../man/ledgr_sweep_returns.Rd) | [sweep-retention.R:494](../../../../R/sweep-retention.R#L494) | 0 | 0 |
| [`ledgr_sweep_returns_panel`](../../../../man/ledgr_sweep_returns.Rd) | [sweep-retention.R:413](../../../../R/sweep-retention.R#L413) | 1 | 3 |
| [`ledgr_sweep_returns_wide`](../../../../man/ledgr_sweep_returns.Rd) | [sweep-retention.R:291](../../../../R/sweep-retention.R#L291) | 1 | 1 |
| [`ledgr_sweep_returns_xts`](../../../../man/ledgr_sweep_returns.Rd) | [sweep-retention.R:528](../../../../R/sweep-retention.R#L528) | 0 | 1 |
| [`ledgr_sweep_review`](../../../../man/ledgr_sweep_review.Rd) | [sweep-review.R:29](../../../../R/sweep-review.R#L29) | 1 | 3 |
| [`ledgr_sweep_save`](../../../../man/ledgr_sweep_save.Rd) | [sweep-persistence.R:58](../../../../R/sweep-persistence.R#L58) | 1 | 15 |
| [`ledgr_sweep_strategy`](../../../../man/ledgr_run_strategy.Rd) | [strategy-extract.R:208](../../../../R/strategy-extract.R#L208) | 1 | 1 |
| [`ledgr_sweep_trades`](../../../../man/ledgr_sweep_returns.Rd) | [sweep-retention.R:278](../../../../R/sweep-retention.R#L278) | 0 | 5 |
| [`ledgr_target`](../../../../man/ledgr_target.Rd) | [strategy-types.R:571](../../../../R/strategy-types.R#L571) | 0 | 1 |
| [`ledgr_target_adjust`](../../../../man/ledgr_target_adjust.Rd) | [strategy-helpers.R:405](../../../../R/strategy-helpers.R#L405) | 2 | 5 |
| [`ledgr_target_quantity`](../../../../man/ledgr_target_quantity.Rd) | [strategy-helpers.R:1232](../../../../R/strategy-helpers.R#L1232) | 5 | 2 |
| [`ledgr_target_rebalance`](../../../../man/ledgr_target_rebalance.Rd) | [strategy-helpers.R:345](../../../../R/strategy-helpers.R#L345) | 6 | 8 |
| [`ledgr_temp_store`](../../../../man/ledgr_temp_store.Rd) | [sweep-review.R:206](../../../../R/sweep-review.R#L206) | 7 | 0 |
| [`ledgr_timing_next_open`](../../../../man/ledgr_timing_next_open.Rd) | [cost-model.R:174](../../../../R/cost-model.R#L174) | 1 | 0 |
| [`ledgr_universe_members`](../../../../man/ledgr_availability_policy.Rd) | [availability-policy.R:42](../../../../R/availability-policy.R#L42) | 4 | 20 |
| [`ledgr_utc`](../../../../man/ledgr_utc.Rd) | [timestamp.R:95](../../../../R/timestamp.R#L95) | 21 | 6 |
| [`ledgr_validate_schema`](../../../../man/ledgr_validate_schema.Rd) | [db-schema-validate.R:14](../../../../R/db-schema-validate.R#L14) | 0 | 2 |
| [`ledgr_valuation_stale`](../../../../man/ledgr_availability_policy.Rd) | [availability-policy.R:56](../../../../R/availability-policy.R#L56) | 3 | 33 |
| [`ledgr_valuation_summary`](../../../../man/ledgr_valuation_summary.Rd) | [valuation-summary.R:53](../../../../R/valuation-summary.R#L53) | 2 | 9 |
| [`ledgr_walk_forward`](../../../../man/ledgr_walk_forward.Rd) | [walk-forward.R:90](../../../../R/walk-forward.R#L90) | 2 | 19 |
| [`ledgr_walk_forward_folds`](../../../../man/ledgr_walk_forward_open.Rd) | [walk-forward-inspection.R:101](../../../../R/walk-forward-inspection.R#L101) | 0 | 3 |
| [`ledgr_walk_forward_grid`](../../../../man/ledgr_walk_forward_grid.Rd) | [walk-forward-grid.R:66](../../../../R/walk-forward-grid.R#L66) | 1 | 4 |
| [`ledgr_walk_forward_open`](../../../../man/ledgr_walk_forward_open.Rd) | [walk-forward-inspection.R:57](../../../../R/walk-forward-inspection.R#L57) | 0 | 8 |
| [`ledgr_walk_forward_scores`](../../../../man/ledgr_walk_forward_open.Rd) | [walk-forward-inspection.R:95](../../../../R/walk-forward-inspection.R#L95) | 0 | 5 |
| [`ledgr_weight_equal`](../../../../man/ledgr_weight_equal.Rd) | [strategy-helpers.R:224](../../../../R/strategy-helpers.R#L224) | 4 | 4 |
| [`ledgr_weights`](../../../../man/ledgr_weights.Rd) | [strategy-types.R:531](../../../../R/strategy-types.R#L531) | 0 | 2 |
