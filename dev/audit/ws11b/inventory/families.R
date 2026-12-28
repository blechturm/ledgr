# Editorial mapping for E1. First matching rule wins. Numbers are the six
# workflow questions in the maintainer brief, with no usage scoring.
families <- read.delim(header = TRUE, sep = "~", quote = "", text = "
pattern~responsibility~tasks~adjacent~owns~alternative
^ledgr_(demo_|sim_|temp_store$)~Fixtures and teaching~1 2 3 4 5 6~ledgr_snapshot_from_df; ledgr_experiment~Fixture or store setup; no research evidence authority~Analyst-built synthetic inputs or temporary paths
^ledgr_(opening_from_broker|db_init|state_reconstruct|validate_schema|backtest_bench|candidate_reproduction_key|iso_utc|utc)$~Recovery and low-level utilities~3 4 5 6~ledgr_run_open; ledgr_snapshot_open; ledgr_opening~Recovery and validation, identity or telemetry where documented; broker placeholder always refuses~Use ordinary public handle readers or ledgr_opening for ordinary workflows
^ledgr_(snapshot|facts|calendar($|_))~Data ingestion, calendars and sealing~1 2 3 4 5 6~ledgr_snapshot_from_df; ledgr_facts_validate; ledgr_experiment~Input and chronology validation, snapshot identity, sealing or verified views~External tools can acquire and reshape data before sealing
^ledgr_(cost|risk_(?!free_rate)|valuation_stale|timing|corporate_actions($|_)|universe_members|opening$|experiment($|_plan))~Experiment and execution policy~1 3 4 5 6~ledgr_experiment; ledgr_opening; ledgr_run~Policy declarations and validation or projection of the effective plan~External models can inform the supplied assumptions; core applies them
^ledgr_(ind_|indicator|adapter_|feature_contract|feature_id$|param$|parameters$|pulse_(features|wide|snapshot)$)~Features and indicator authoring~1 2 3 6~ledgr_indicator; ledgr_feature_map; ledgr_run_preparation~Definition, identity, warm-up, eligibility or point-in-time inspection~Independent R or TTR computation for numerical checks
^ledgr_(adjust_basis|align_weights|feature_map|history_|passed_warmup|schedule_|select_|selection$|signal|strategy_(preflight|result)|target|weight)~Strategy authoring and causal context~1 2 3 4 5 6~ledgr_experiment; ledgr_strategy_preflight; ledgr_run~Axis alignment, causal reads, declared sizing or reproducible authoring~Ordinary R for computation, with ledgr outputs and context contract
^ledgr_(run_strategy|sweep_strategy)$~Strategy recovery~1 5 6~ledgr_strategy_preflight; ledgr_sweep_open; ledgr_run_open~Verified source and requirements; explicit trust for function recovery~Original code alone lacks recorded identity and requirements
^ledgr_(run$|run_(archive|compare|info|label|list|open|tag|tags|untag)$)~Committed run and store lifecycle~1 3 4 5 6~ledgr_snapshot_open; ledgr_run; ledgr_results~Execution, cataloguing and validated durable reads~Ordinary R can filter and join published rows
^ledgr_(run_(explain|fills|preparation)$|results$|compute_metrics$|metric_|risk_free_rate$)~Run inspection and metrics~1 2 3 4 5 6~summary(bt); ledgr_results; ledgr_run_info~Verified evidence reconstruction, metric interpretation or an inspection projection~Ordinary R over documented tables; recorded evidence comes from ledgr
^ledgr_(walk_forward|fold|rule_arg)~Walk-forward design and inspection~5 6~ledgr_walk_forward; ledgr_walk_forward_open; ledgr_candidate~Fold geometry and selected-run lineage, or views and catalogue~Analyst-defined chronological windows through public fold constructors
^ledgr_(business_objective|objective_|sweep_filter|pbo|dsr|k_ratio|min_track_record|effective_trials|return_panel)~Validation and business objectives~5 6~ledgr_sweep_returns_panel; ledgr_sweep_filter; ledgr_sweep_review~Evidence alignment and estimator or criterion semantics~External statistics consume qualified return panels
^ledgr_(feature_grid|strategy_grid|grid_|precompute_features|sweep|candidate$|promote$|promotion_context$|run_promotion_context$)~Sweep, retention and promotion~5 6~ledgr_sweep; ledgr_candidate; ledgr_promote~Candidate parameters, ordered populations, retention, identity or durable promotion evidence~Ordinary R for exploration of qualified public tables
")

# Kind is the role of the export. surface_type separately preserves the
# namespace accounting so, for example, a projection remains an export.
fixture_pattern <- "^ledgr_(demo_|sim_|temp_store$)"
low_level_pattern <- "^ledgr_(opening_from_broker|db_init|state_reconstruct|validate_schema|backtest_bench|candidate_reproduction_key|iso_utc|utc)$"
extension_pattern <- paste0(
  "^ledgr_(snapshot_(create|from_df|from_csv|from_yahoo|seal)$|facts($|_)(?!inspect|history|resolve|validate)|",
  "adapter_|indicator($|_register|_remove)|experiment$|signal_strategy$|feature_map$|",
  "cost_(chain|fixed_fee|notional_bps_fee|spread_bps|zero)$|risk_(chain|long_only|max_weight|none)$|",
  "strategy_grid$|feature_grid$|objective_|business_objective$|fold($|s_)|rule_arg)"
)
projection_pattern <- paste0(
  "^ledgr_(results|run_fills|pulse_wide|sweep_returns_(data_frame|matrix|panel|wide|xts)|",
  "cost_(describe|steps)|history_frame|run_compare|walk_forward_(folds|scores|grid))$"
)

# Projections can still own schema, validation or source requirements.
specific <- read.delim(header = TRUE, sep = "|", quote = "", text = "
name|owns|alternative
ledgr_opening_from_broker|No broker interpretation; documented classed refusal|ledgr_opening accepts explicitly mapped cash, positions and cost basis
ledgr_results|Project the as_tibble backtest dispatcher; its result kinds carry different evidence and source requirements|tibble::as_tibble(bt, what = ...)
ledgr_run_fills|Dedicated fill reader; same columns and values as results fills, different class in the witness|ledgr_results(bt, what = 'fills') for ordinary tabular access
ledgr_pulse_wide|One-row projection with public name encoding and collision checks|Reshape ledgr_pulse_features after preserving feature and instrument keys
ledgr_history_frame|Causal history frame adapter with long and wide layouts|ledgr_history_matrix for axis-preserving matrix workflows
ledgr_sweep_returns_wide|Timestamp/candidate wide layout with public naming and baseline admissibility rules|Reshape qualified long rows with explicit candidate and time keys
ledgr_sweep_returns_panel|Aligned panel, completion and rectangularity checks; input to validation|ledgr_return_panel for qualified external evidence
ledgr_sweep_returns_matrix|Matrix projection of aligned panel with panel admission checks|ledgr_sweep_returns_panel and its documented matrix component
ledgr_sweep_returns_data_frame|Data-frame projection of aligned panel with timestamps|ledgr_sweep_returns_panel then ordinary R conversion
ledgr_sweep_returns_xts|Optional xts projection of aligned panel with time index|ledgr_sweep_returns_panel plus xts conversion after checking axis
ledgr_run_preparation|Verifies persisted concrete preparation and attestation of the exposed attempt|No equivalent in pulse inspection or strategy recovery
ledgr_sweep_strategy|Verifies saved sweep strategy and direct requirements without a committed run|ledgr_run_strategy requires a committed run and answers a different provenance question
ledgr_walk_forward_list|Discovers sessions for a sealed snapshot; validates headers and discloses invalid evidence without hydration|ledgr_walk_forward_open requires a known session ID
ledgr_walk_forward_grid|Reads and verifies persisted grid settings without evaluating candidates|Original experiment grid lacks resolved persisted settings
ledgr_walk_forward_folds|By-ID read of fold evidence|ledgr_walk_forward_open and documented folds component when other evidence is needed
ledgr_walk_forward_scores|By-ID read of score evidence|ledgr_walk_forward_open and documented scores component when other evidence is needed
ledgr_promotion_context|Promotion provenance from a backtest handle|ledgr_run_promotion_context reads by experiment and run ID
ledgr_run_promotion_context|Promotion provenance without a backtest handle|ledgr_promotion_context for an existing handle
ledgr_candidate|S3 extraction with selection and provenance checks|An ordinary table row is suitable for analysis; promotion uses a verified candidate
ledgr_metric_context|Assumption constructor and S3 extraction of recorded contexts|External analytics can use the published assumptions
")

# Documented surfaces that have no namespace entry of their own. Topic names
# anchor the full input, output and validation descriptions in the Rd files.
documented <- read.delim(header = TRUE, sep = "|", quote = "", text = "
name|kind|topic|owner|owns
summary(bt)$overview|documented component/table schema|summary.ledgr_backtest|ledgr_compute_metrics|Metrics and completion, valuation, actions and sizing with durable context; one held connection
summary(bt, what = 'completion')|documented component/table schema|ledgr_run_completion|ledgr_run_explain|Completion status, requested and achieved dates, refusal counts and stop evidence
summary(bt, what = 'valuation')|documented component/table schema|ledgr_valuation_summary|ledgr_run_explain|Valuation state, frozen/assumed exposure and associated evidence
summary(bt, what = 'actions')|documented component/table schema|ledgr_corporate_action_summary|ledgr_run_explain|Fidelity, recorded corporate-action policy and outcomes
summary(bt, what = 'sizing')|documented component/table schema|summary.ledgr_backtest|ledgr_run_explain|Coverage, rounding and invested exposure on recorded clocks
summary(bt)$schedule/warmup/execution_timing/quantity_step/off_session_bars|documented component/table schema|summary.ledgr_backtest|ledgr_run_info|Recorded run configuration and evidence disclosures
summary(bt)$withheld/withheld_reason|documented component/table schema|summary.ledgr_backtest|ledgr_compute_metrics|Repeats withheld metric evidence as fields for ordinary R
metrics@withheld/withheld_reason|documented attribute|ledgr_compute_metrics|ledgr_compute_metrics|Names and reason for metrics withheld on partial evidence
preparation@status|documented attribute|ledgr_run_preparation|ledgr_run_preparation|Recorded run status even with zero prepared features
preparation$columns|documented component/table schema|ledgr_run_preparation|ledgr_run_preparation|Ordered verified feature definitions and provider attestations
wf$candidate_comparison|documented component/table schema|print.ledgr_candidate_comparison|ledgr_walk_forward|Fold/candidate identity, selection lineage and separate train and actual test outcomes
wf$folds|documented component/table schema|ledgr_walk_forward_open|ledgr_walk_forward_folds|Recorded fold windows, selected candidate and linked test ID
wf$scores|documented component/table schema|ledgr_walk_forward_open|ledgr_walk_forward_scores|Recorded train and test scores
wf$selected|documented component/table schema|ledgr_walk_forward|ledgr_walk_forward|Selection records by fold
wf$degradation|documented component/table schema|print.ledgr_walk_forward_degradation|ledgr_walk_forward|Selected train versus held-out score and warning flags
wf$test_runs|documented component/table schema|ledgr_walk_forward_open|ledgr_walk_forward_open|Live handles and reopened run ID strings under the documented lifecycle
walk_forward_sessions$columns|documented component/table schema|ledgr_walk_forward_list|ledgr_walk_forward_list|Session ID, snapshot hash, status, opening policy, metric, creation time, fold count and integrity flag
review$top/ranked/issues|documented component/table schema|ledgr_sweep_review|ledgr_sweep_review|Preview, full ranked population and failure disclosure
strategy$record and identity fields|documented component/table schema|ledgr_run_strategy|ledgr_sweep_strategy|Verified source and effective identity, direct requirements and recovered function on explicit trust
strategy callback result|documented component/table schema|ledgr_strategy_result|ledgr_strategy_result|Full target vector plus declared-state patch/reset and optional intent note
experiment$data_identity$price_basis|documented component/table schema|ledgr_experiment|ledgr_experiment|Declared snapshot basis propagated to the experiment
snapshot_facts$family_schemas|documented component/table schema|ledgr_facts|ledgr_facts|Point-in-time fact clocks, keys, provenance and family-specific values
sweep$rows|documented component/table schema|ledgr_sweep|ledgr_sweep|Candidate settings, status, metrics and terminal evidence
sweep@strategy_record|documented attribute|ledgr_sweep_save|ledgr_sweep_save|Readable strategy evidence
sweep@reproducibility_level|documented attribute|ledgr_sweep_save|ledgr_sweep_save|Recorded reproducibility tier
history@ledgr_history|documented attribute|ledgr_history_frame|ledgr_history_frame|Structural source, cutoff, time axis and alignment metadata; read via ledgr_history_info
signal@eligible|documented attribute|ledgr_signal|ledgr_signal|Axis-aligned eligibility distinct from the numerical signal
comparison@selection_counts|documented attribute|ledgr_run_compare|ledgr_run_compare|Counts for attempted, done, incomplete and failed selected runs
comparison@fill_timing_comparable|documented attribute|ledgr_run_compare|ledgr_run_compare|Compatibility of recorded fill timing conventions
comparison@fill_timing_comparability_reason|documented attribute|ledgr_run_compare|ledgr_run_compare|Reason for timing comparability classification
wf@db_path/snapshot_id/snapshot_hash|documented attribute|ledgr_identity_fields|ledgr_walk_forward|Resolve-at-call locator strings; consumers use the public candidate reader
results:equity|documented component/table schema|ledgr_results|ledgr_results|Public equity curve; run_id character first
results:returns|documented component/table schema|ledgr_results|ledgr_results|Adjacent-equity returns, first NA; run_id character first
results:fills|documented component/table schema|ledgr_results|ledgr_run_fills|Execution actions and economics; run_id character first even on zero rows
results:trades|documented component/table schema|ledgr_results|ledgr_results|Closed fills with typed fill schema; run_id character first
results:availability|documented component/table schema|ledgr_results|ledgr_results|Reconstructed availability plane; run_id character first
results:ledger|documented component/table schema|ledgr_results|ledgr_results|Ordered typed posted effects and run_id
results:diagnostics|documented component/table schema|ledgr_results|ledgr_results|Trace with run_id and diagnostic_seq, detail and evidence
results:reconciliation|documented component/table schema|ledgr_results|ledgr_results|Recorded cash/exposure amounts and run_id/diagnostic_seq join
run_explanation$columns|documented component/table schema|ledgr_run_explain|ledgr_run_explain|Instrument/decision trace with run, intent, execution, position and valuation evidence
run_list$columns|documented component/table schema|ledgr_run_list|ledgr_run_list|Discover stored runs and their status with run IDs
run_comparison$columns|documented component/table schema|ledgr_run_compare|ledgr_run_compare|Comparison across committed runs under comparable metric assumptions
")
