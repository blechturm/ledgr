ledgr_current_schema_definition <- function() {
  sql <- function(...) paste(..., collapse = " ")
  completion <- sql(
    "completion_evidence_available BOOLEAN NOT NULL, completion_status VARCHAR,",
    "requested_start_utc TIMESTAMP, requested_end_utc TIMESTAMP,",
    "achieved_start_utc TIMESTAMP, achieved_end_utc TIMESTAMP, stop_reason VARCHAR,",
    "last_fully_valued_ts_utc TIMESTAMP, last_executed_ts_utc TIMESTAMP,",
    "complete_performance BOOLEAN, affected_instrument_ids VARCHAR[] NOT NULL,",
    "affected_exposure DOUBLE, affected_exposure_ts_utc TIMESTAMP,",
    "affected_exposure_basis VARCHAR, assumptions_available BOOLEAN,",
    "valuation_state VARCHAR, frozen_instrument_sessions INTEGER,",
    "max_frozen_equity_weight DOUBLE, frozen_at_end_value DOUBLE,",
    "assumed_terminal_outcomes INTEGER,"
  )

  list(
    tables = c(
      instruments = sql(
        "CREATE TABLE instruments(",
        "instrument_id VARCHAR PRIMARY KEY, symbol VARCHAR,",
        "currency VARCHAR, asset_class VARCHAR DEFAULT('EQUITY'))"
      ),
      equity_curve = sql(
        "CREATE TABLE equity_curve(",
        "run_id VARCHAR, ts_utc TIMESTAMP, cash DOUBLE,",
        "positions_value DOUBLE, equity DOUBLE, realized_pnl DOUBLE,",
        "unrealized_pnl DOUBLE, PRIMARY KEY(run_id, ts_utc))"
      ),
      snapshots = sql(
        "CREATE TABLE snapshots(",
        "snapshot_id VARCHAR PRIMARY KEY, status VARCHAR NOT NULL,",
        "created_at_utc TIMESTAMP NOT NULL, sealed_at_utc TIMESTAMP,",
        "snapshot_hash VARCHAR, hash_rule_version INTEGER,",
        "created_at TIMESTAMP, start_date TIMESTAMP, end_date TIMESTAMP,",
        "n_bars INTEGER, n_instruments INTEGER, fact_family_count INTEGER,",
        "quarantined_observation_count INTEGER, price_basis VARCHAR,",
        "snapshot_hash_rule_version INTEGER, user_fingerprint VARCHAR NOT NULL,",
        "metadata_mask INTEGER NOT NULL,",
        "error_msg VARCHAR,",
        "CHECK((status IN ('CREATED', 'SEALED', 'FAILED'))))"
      ),
      snapshot_instruments = sql(
        "CREATE TABLE snapshot_instruments( snapshot_id VARCHAR, instrument_id VARCHAR, symbol",
        "VARCHAR, currency VARCHAR, asset_class VARCHAR, multiplier DOUBLE, tick_size DOUBLE,",
        "provider VARCHAR, exchange_short_name VARCHAR, instrument_id_policy VARCHAR,",
        "source_priority VARCHAR, source_text VARCHAR, PRIMARY KEY(snapshot_id, instrument_id))"
      ),
      snapshot_bars = sql(
        "CREATE TABLE snapshot_bars(",
        "snapshot_id VARCHAR, instrument_id VARCHAR, ts_utc TIMESTAMP,",
        "open DOUBLE NOT NULL, high DOUBLE NOT NULL, low DOUBLE NOT NULL,",
        "\"close\" DOUBLE NOT NULL, volume DOUBLE,",
        "PRIMARY KEY(snapshot_id, instrument_id, ts_utc))"
      ),
      runs = sql(
        "CREATE TABLE runs(",
        "run_id VARCHAR PRIMARY KEY, created_at_utc TIMESTAMP NOT NULL,",
        "engine_version VARCHAR, config_binding VARCHAR, config_hash VARCHAR,",
        "config_snapshot_id VARCHAR, config_snapshot_hash VARCHAR, config_schedule_hash VARCHAR,",
        "feature_set_hash VARCHAR, timing_type VARCHAR, availability_active BOOLEAN,",
        "provider_version VARCHAR, execution_timing_version INTEGER,",
        "snapshot_id VARCHAR NOT NULL, snapshot_hash VARCHAR NOT NULL,",
        "snapshot_source VARCHAR NOT NULL, snapshot_locator VARCHAR,",
        "status VARCHAR NOT NULL, error_msg VARCHAR,",
        "\"label\" VARCHAR,",
        "archived BOOLEAN DEFAULT(CAST('f' AS BOOLEAN)) NOT NULL,",
        "archived_at_utc TIMESTAMP, archive_reason VARCHAR,",
        "schema_version INTEGER DEFAULT(109) NOT NULL,",
        "context_binding VARCHAR, metric_context_hash VARCHAR,",
        "metric_context_version INTEGER,",
        "CHECK ((snapshot_source = 'embedded' AND snapshot_locator IS NULL)",
        "OR (snapshot_source = 'external' AND snapshot_locator IS NOT NULL",
        "AND regexp_matches(replace(snapshot_locator, chr(92), '/'),",
        "'^(/[^/]|[A-Za-z]:/|//[^/]+/[^/]+)'))),",
        "CHECK((status IN",
        "('CREATED', 'RUNNING', 'DONE', 'INCOMPLETE', 'FAILED'))))"
      ),
      bars = sql(
        "CREATE TABLE bars(",
        "instrument_id VARCHAR, ts_utc TIMESTAMP, open DOUBLE NOT NULL,",
        "high DOUBLE NOT NULL, low DOUBLE NOT NULL,",
        "\"close\" DOUBLE NOT NULL, volume DOUBLE,",
        "gap_type VARCHAR DEFAULT('NONE') NOT NULL,",
        "is_synthetic BOOLEAN DEFAULT(CAST('f' AS BOOLEAN)) NOT NULL,",
        "CHECK((gap_type IN",
        "('NONE', 'MISSING', 'SOURCE_ERROR', 'HOLIDAY_MISMATCH'))),",
        "PRIMARY KEY(instrument_id, ts_utc))"
      ),
      ledger_events = sql(
        "CREATE TABLE ledger_events(",
        "event_id VARCHAR PRIMARY KEY, run_id VARCHAR NOT NULL,",
        "ts_utc TIMESTAMP NOT NULL, event_type VARCHAR NOT NULL,",
        "instrument_id VARCHAR NOT NULL, side VARCHAR, qty DOUBLE, price DOUBLE,",
        "fee DOUBLE NOT NULL, event_seq INTEGER NOT NULL,",
        "cash_delta DOUBLE NOT NULL, position_delta DOUBLE NOT NULL,",
        "source VARCHAR, source_fact_id VARCHAR, entitled_quantity DOUBLE,",
        "gross_cash_per_parent_unit DOUBLE, amount_policy_id VARCHAR,",
        "posting_policy_id VARCHAR, late_arrival BOOLEAN,",
        "affected_marked_exposure DOUBLE, terminal_event VARCHAR,",
        "matched_label VARCHAR, disposition_policy_id VARCHAR,",
        "disposition_choice VARCHAR, disposition_basis VARCHAR,",
        "mark_source VARCHAR, mark_source_ts_utc TIMESTAMP, mark_age INTEGER,",
        "haircut_fraction DOUBLE, position_before DOUBLE,",
        "realized_model_pnl DOUBLE,",
        "CHECK((event_type IN ('FILL', 'CASHFLOW', 'DISPOSITION'))),",
        "CHECK((side IN ('BUY', 'SELL'))),",
        "CHECK((source IN ('opening_position', 'corporate_action_cash',",
        "'corporate_action_disposition', 'lifetime_terminal_disposition'))),",
        "UNIQUE(run_id, event_seq))"
      ),
      ledgr_schema_metadata = sql(
        "CREATE TABLE ledgr_schema_metadata(",
        "\"key\" VARCHAR PRIMARY KEY, \"value\" INTEGER, text_value VARCHAR,",
        "updated_at_utc TIMESTAMP NOT NULL,",
        "CHECK ((\"value\" IS NULL) <> (text_value IS NULL)))"
      ),
      run_promotion_context = sql(
        "CREATE TABLE run_promotion_context(",
        "run_id VARCHAR PRIMARY KEY,",
        "promotion_context_version VARCHAR NOT NULL,",
        "\"source\" VARCHAR NOT NULL, promoted_at_utc TIMESTAMP NOT NULL,",
        "note VARCHAR, selected_position INTEGER NOT NULL,",
        "source_binding VARCHAR NOT NULL, member_count INTEGER NOT NULL)"
      ),
      run_promotion_members = sql(
        "CREATE TABLE run_promotion_members(",
        "run_id VARCHAR, member INTEGER, candidate_row INTEGER,",
        "strategy_hash VARCHAR NOT NULL, feature_hash VARCHAR NOT NULL, summary_binding VARCHAR NOT NULL,",
        "final_equity DOUBLE, total_return DOUBLE, annualized_return DOUBLE, volatility DOUBLE,",
        "sharpe_ratio DOUBLE, max_drawdown DOUBLE, n_trades INTEGER, win_rate DOUBLE,",
        "avg_trade DOUBLE, time_in_market DOUBLE,",
        "session_id VARCHAR, fold_id VARCHAR, fold_seq INTEGER,",
        "train_candidate_key VARCHAR, test_candidate_key VARCHAR, test_run_id VARCHAR,",
        "selection_metric VARCHAR, selected_train_metric_value DOUBLE, selected_test_metric_value DOUBLE,",
        "selection_rationale VARCHAR, selection_source VARCHAR, selection_source_fold_seq INTEGER,",
        "PRIMARY KEY(run_id, member))"
      ),
      run_provenance = sql(
        "CREATE TABLE run_provenance(",
        "run_id VARCHAR PRIMARY KEY, strategy_type VARCHAR,",
        "strategy_source VARCHAR, strategy_source_hash VARCHAR, identity_binding VARCHAR,",
        "strategy_source_capture_method VARCHAR,",
        "strategy_params_hash VARCHAR,",
        "schedule_type VARCHAR, schedule_version INTEGER, schedule_day INTEGER,",
        "schedule_text VARCHAR, schedule_dates VARCHAR[], schedule_hash VARCHAR,",
        "reproducibility_level VARCHAR, ledgr_version VARCHAR,",
        "R_version VARCHAR, versions_binding VARCHAR,",
        "created_at_utc TIMESTAMP)"
      ),
      run_telemetry = sql(
        "CREATE TABLE run_telemetry(",
        "run_id VARCHAR PRIMARY KEY, status VARCHAR,",
        "elapsed_sec DOUBLE, pulse_count INTEGER,",
        "decision_pulse_count INTEGER, scheduled_skip_count INTEGER,",
        "updated_at_utc TIMESTAMP)"
      ),
      run_tags = sql(
        "CREATE TABLE run_tags(",
        "run_id VARCHAR, tag VARCHAR, created_at_utc TIMESTAMP NOT NULL,",
        "PRIMARY KEY(run_id, tag))"
      ),
      parameter_owners = sql(
        "CREATE TABLE parameter_owners(",
        "owner_kind VARCHAR, parent_id VARCHAR, member INTEGER, role VARCHAR,",
        "fingerprint VARCHAR NOT NULL, node_count INTEGER NOT NULL,",
        "element_count INTEGER NOT NULL, binding VARCHAR NOT NULL,",
        "PRIMARY KEY(owner_kind, parent_id, member, role))"
      ),
      parameter_nodes = sql(
        "CREATE TABLE parameter_nodes(",
        "owner_kind VARCHAR, parent_id VARCHAR, member INTEGER, role VARCHAR,",
        "node INTEGER, parent_node INTEGER NOT NULL, sibling INTEGER NOT NULL,",
        "kind VARCHAR NOT NULL, backing VARCHAR, size INTEGER NOT NULL,",
        "named BOOLEAN NOT NULL, labels VARCHAR[], levels VARCHAR[],",
        "flags BOOLEAN[], ints INTEGER[], doubles DOUBLE[], strings VARCHAR[],",
        "PRIMARY KEY(owner_kind, parent_id, member, role, node))"
      ),
      sweep_parameter_map = sql(
        "CREATE TABLE sweep_parameter_map(",
        "sweep_id VARCHAR, map_position INTEGER, candidate_row INTEGER NOT NULL,",
        "label VARCHAR NOT NULL, strategy_hash VARCHAR NOT NULL, feature_hash VARCHAR NOT NULL,",
        "resolution VARCHAR NOT NULL, definition_links INTEGER[] NOT NULL,",
        "feature_set_hash VARCHAR, error_class VARCHAR, error_msg VARCHAR,",
        "aliases VARCHAR[] NOT NULL, feature_ids VARCHAR[] NOT NULL, identities VARCHAR[] NOT NULL,",
        "alias_map_hash VARCHAR, alias_map_version INTEGER,",
        "PRIMARY KEY(sweep_id, map_position))"
      ),
      sweeps = sql(
        "CREATE TABLE sweeps(",
        "sweep_id VARCHAR PRIMARY KEY, snapshot_id VARCHAR NOT NULL,",
        "snapshot_hash VARCHAR NOT NULL, created_at_utc TIMESTAMP NOT NULL,",
        "engine_version VARCHAR NOT NULL,",
        "sweep_schema_version INTEGER NOT NULL,",
        "identity_rule_version INTEGER NOT NULL, note VARCHAR,",
        "retention_version INTEGER NOT NULL, retention_returns VARCHAR NOT NULL,",
        "retention_trades VARCHAR NOT NULL, parent_binding VARCHAR NOT NULL,",
        "metric_context_hash VARCHAR NOT NULL,",
        "metric_context_version INTEGER NOT NULL,",
        "cost_model_hash VARCHAR NOT NULL,",
        "risk_chain_hash VARCHAR NOT NULL,",
        "strategy_source VARCHAR NOT NULL, strategy_binding VARCHAR NOT NULL,",
        "execution_binding VARCHAR NOT NULL,",
        "feature_union_hash VARCHAR NOT NULL,",
        "feature_engine_version VARCHAR NOT NULL,",
        "definitions_binding VARCHAR NOT NULL, master_seed INTEGER,",
        "candidate_seed_contract VARCHAR NOT NULL, pulse_seed_contract VARCHAR NOT NULL,",
        "scoring_start_utc TIMESTAMP NOT NULL, scoring_end_utc TIMESTAMP NOT NULL,",
        "map_count INTEGER, map_digest VARCHAR, saved_count INTEGER, saved_digest VARCHAR)"
      ),
      sweep_candidates = sql(
        "CREATE TABLE sweep_candidates(",
        "sweep_id VARCHAR, candidate_id VARCHAR NOT NULL,",
        "candidate_row INTEGER, status VARCHAR NOT NULL,",
        completion, "final_equity DOUBLE,",
        "total_return DOUBLE,",
        "annualized_return DOUBLE, volatility DOUBLE, sharpe_ratio DOUBLE,",
        "max_drawdown DOUBLE, n_trades INTEGER, win_rate DOUBLE,",
        "avg_trade DOUBLE, time_in_market DOUBLE, execution_seed INTEGER,",
        "error_class VARCHAR, error_msg VARCHAR, warning_widths INTEGER[] NOT NULL,",
        "warning_classes VARCHAR[] NOT NULL, warning_messages VARCHAR[] NOT NULL,",
        "feature_set_hash VARCHAR,",
        "provenance_version VARCHAR NOT NULL, candidate_seed_contract VARCHAR NOT NULL,",
        "pulse_seed_contract VARCHAR NOT NULL, resolved_schedule_hash VARCHAR,",
        "cost_model_hash VARCHAR NOT NULL,",
        "metric_context_hash VARCHAR NOT NULL, risk_chain_hash VARCHAR,",
        "saved_position INTEGER, map_position INTEGER,",
        "CHECK((status IN ('DONE', 'INCOMPLETE', 'FAILED'))),",
        "PRIMARY KEY(sweep_id, candidate_row),",
        "UNIQUE(sweep_id, candidate_id))"
      ),
      sweep_returns = sql(
        "CREATE TABLE sweep_returns(",
        "sweep_id VARCHAR, candidate_row INTEGER, pulse_index INTEGER,",
        "ts_utc TIMESTAMP NOT NULL, equity DOUBLE NOT NULL,",
        "period_return DOUBLE,",
        "PRIMARY KEY(sweep_id, candidate_row, pulse_index))"
      ),
      sweep_trades = sql(
        "CREATE TABLE sweep_trades(",
        "sweep_id VARCHAR, candidate_row INTEGER, trade_seq INTEGER,",
        "close_ts_utc TIMESTAMP NOT NULL, realized_pnl DOUBLE,",
        "win_loss VARCHAR,",
        "PRIMARY KEY(sweep_id, candidate_row, trade_seq))"
      ),
      walk_forward_sessions = sql(
        "CREATE TABLE walk_forward_sessions(",
        "session_id VARCHAR PRIMARY KEY, snapshot_hash VARCHAR NOT NULL,",
        "experiment_hash VARCHAR NOT NULL, param_grid_hash VARCHAR NOT NULL,",
        "fold_list_hash VARCHAR NOT NULL, selection_rule_hash VARCHAR NOT NULL,",
        "metric_context_hash VARCHAR NOT NULL, cost_model_hash VARCHAR NOT NULL,",
        "risk_chain_hash VARCHAR NOT NULL, master_seed INTEGER,",
        "opening_state_policy VARCHAR NOT NULL,",
        "created_at_utc TIMESTAMP NOT NULL, ledgr_version VARCHAR NOT NULL,",
        "status VARCHAR NOT NULL, cold_start_distorted BOOLEAN NOT NULL,",
        "selection_metric VARCHAR, no_selection VARCHAR NOT NULL,",
        "walk_forward_schema_version VARCHAR NOT NULL, candidate_schema_version VARCHAR NOT NULL,",
        "strategy_hash VARCHAR NOT NULL, candidate_seed_contract VARCHAR NOT NULL,",
        "pulse_seed_contract VARCHAR NOT NULL, identity_rule_version INTEGER NOT NULL,",
        "grid_count INTEGER NOT NULL, grid_binding VARCHAR NOT NULL,",
        "CHECK((opening_state_policy IN",
        "('carry_test_state', 'flat_test_state'))))"
      ),
      walk_forward_grid = sql(
        "CREATE TABLE walk_forward_grid(",
        "session_id VARCHAR, member INTEGER, candidate_label VARCHAR NOT NULL,",
        "params_hash VARCHAR NOT NULL, feature_params_hash VARCHAR NOT NULL,",
        "PRIMARY KEY(session_id, member))"
      ),
      walk_forward_folds = sql(
        "CREATE TABLE walk_forward_folds(",
        "session_id VARCHAR, fold_id VARCHAR NOT NULL, fold_seq INTEGER,",
        "scheme VARCHAR NOT NULL, train_start_utc TIMESTAMP NOT NULL,",
        "train_end_utc TIMESTAMP NOT NULL, test_start_utc TIMESTAMP NOT NULL,",
        "test_end_utc TIMESTAMP NOT NULL,",
        "train_scoring_start_utc TIMESTAMP NOT NULL,",
        "test_scoring_start_utc TIMESTAMP NOT NULL,",
        "opening_state_policy VARCHAR NOT NULL,",
        "selected_candidate_key VARCHAR, selected_at_utc TIMESTAMP,",
        "test_run_id VARCHAR, status VARCHAR NOT NULL,",
        "selection_source VARCHAR,",
        "CHECK((opening_state_policy IN",
        "('carry_test_state', 'flat_test_state'))),",
        "CHECK((status IN ('DONE', 'FAILED', 'INTERRUPTED', 'PARTIAL'))),",
        "CHECK(((selection_source IS NULL) OR",
        "(selection_source IN ('train', 'previous', 'none')))),",
        "PRIMARY KEY(session_id, fold_seq), UNIQUE(session_id, fold_id))"
      ),
      walk_forward_evaluations = sql(
        "CREATE TABLE walk_forward_evaluations(",
        "session_id VARCHAR, fold_id VARCHAR NOT NULL, fold_seq INTEGER,",
        "candidate_key VARCHAR, candidate_label VARCHAR,",
        "params_hash VARCHAR NOT NULL, feature_params_hash VARCHAR NOT NULL,",
        "feature_set_hash VARCHAR, alias_map_hash VARCHAR NOT NULL,",
        "metric_context_hash VARCHAR NOT NULL, cost_model_hash VARCHAR NOT NULL,",
        "risk_chain_hash VARCHAR NOT NULL, \"window\" VARCHAR,",
        "n_trades INTEGER, status VARCHAR NOT NULL,", completion, "error_class VARCHAR,",
        "error_msg VARCHAR, execution_seed INTEGER,",
        "CHECK((\"window\" IN ('train', 'test'))),",
        "CHECK((status IN ('DONE', 'INCOMPLETE', 'FAILED'))),",
        "PRIMARY KEY(session_id, fold_seq, \"window\", candidate_key))"
      ),
      walk_forward_scores = sql(
        "CREATE TABLE walk_forward_scores(",
        "session_id VARCHAR, fold_seq INTEGER, \"window\" VARCHAR, candidate_key VARCHAR,",
        "metric_name VARCHAR, metric_value DOUBLE,",
        "CHECK((\"window\" IN ('train', 'test'))),",
        "PRIMARY KEY(session_id, fold_seq, \"window\", candidate_key,",
        "metric_name))"
      ),
      snapshot_fact_families = sql(
        "CREATE TABLE snapshot_fact_families( snapshot_id VARCHAR, \"family\" VARCHAR, scope_id",
        "VARCHAR, family_schema_version INTEGER NOT NULL, knowledge VARCHAR,",
        "knowledge_assumption VARCHAR, shape VARCHAR, contract VARCHAR, snapshot_bound BOOLEAN,",
        "upstream_vintage_bound BOOLEAN, calendar_id VARCHAR, timezone VARCHAR, coverage_start",
        "DATE, coverage_end DATE, schedule_basis VARCHAR, provider VARCHAR, provider_version",
        "VARCHAR, calendar_name VARCHAR, adapter_normalization_version INTEGER,",
        "declared_session_open VARCHAR, declared_session_close VARCHAR, schedule_source",
        "VARCHAR, schedule_source_text VARCHAR, schedule_source_metadata_id VARCHAR,",
        "disposition VARCHAR, invalid_observations VARCHAR, acknowledged BOOLEAN, row_count",
        "INTEGER, PRIMARY KEY(snapshot_id, \"family\", scope_id))"
      ),
      snapshot_source_metadata = sql(
        "CREATE TABLE snapshot_source_metadata( snapshot_id VARCHAR, \"family\" VARCHAR,",
        "scope_id VARCHAR, source_metadata_id VARCHAR, canonical_build_id VARCHAR,",
        "adapter_policy_version VARCHAR, translation_policy_version VARCHAR,",
        "source_membership_policy_version VARCHAR, source_lifecycle_policy_version VARCHAR,",
        "source_lineage_hash VARCHAR, knowledge_policy VARCHAR, representation_limit VARCHAR,",
        "availability_lag_days INTEGER, PRIMARY KEY(snapshot_id, \"family\", scope_id,",
        "source_metadata_id))"
      ),
      snapshot_session_overrides = sql(
        "CREATE TABLE snapshot_session_overrides( snapshot_id VARCHAR, venue_id VARCHAR,",
        "session_date DATE, status VARCHAR NOT NULL, session_open VARCHAR, session_close",
        "VARCHAR, knowledge_time TIMESTAMP, \"source\" VARCHAR NOT NULL, source_text VARCHAR,",
        "source_metadata_id VARCHAR, PRIMARY KEY(snapshot_id, venue_id, session_date))"
      ),
      snapshot_membership_sets = sql(
        "CREATE TABLE snapshot_membership_sets( snapshot_id VARCHAR, universe_id VARCHAR,",
        "set_id VARCHAR, effective_from TIMESTAMP NOT NULL, knowledge_time TIMESTAMP, complete",
        "BOOLEAN NOT NULL, effective_from_civil_date DATE, effective_from_calendar_id VARCHAR,",
        "effective_from_timezone VARCHAR, effective_from_venue_id VARCHAR,",
        "knowledge_time_civil_date DATE, knowledge_time_calendar_id VARCHAR,",
        "knowledge_time_timezone VARCHAR, knowledge_time_venue_id VARCHAR, \"source\" VARCHAR",
        "NOT NULL, knowledge VARCHAR NOT NULL, knowledge_reason VARCHAR, source_text VARCHAR,",
        "source_metadata_id VARCHAR, PRIMARY KEY(snapshot_id, universe_id, set_id))"
      ),
      snapshot_membership = sql(
        "CREATE TABLE snapshot_membership( snapshot_id VARCHAR, fact_id VARCHAR, instrument_id",
        "VARCHAR NOT NULL, universe_id VARCHAR NOT NULL, set_id VARCHAR, effective_from",
        "TIMESTAMP NOT NULL, effective_to TIMESTAMP, knowledge_time TIMESTAMP, member BOOLEAN",
        "NOT NULL, effective_from_civil_date DATE, effective_from_calendar_id VARCHAR,",
        "effective_from_timezone VARCHAR, effective_from_venue_id VARCHAR,",
        "effective_to_civil_date DATE, effective_to_calendar_id VARCHAR, effective_to_timezone",
        "VARCHAR, effective_to_venue_id VARCHAR, knowledge_time_civil_date DATE,",
        "knowledge_time_calendar_id VARCHAR, knowledge_time_timezone VARCHAR,",
        "knowledge_time_venue_id VARCHAR, \"source\" VARCHAR NOT NULL, knowledge VARCHAR NOT",
        "NULL, knowledge_reason VARCHAR, source_text VARCHAR, source_metadata_id VARCHAR,",
        "PRIMARY KEY(snapshot_id, fact_id))"
      ),
      snapshot_trading_status = sql(
        "CREATE TABLE snapshot_trading_status( snapshot_id VARCHAR, fact_id VARCHAR,",
        "instrument_id VARCHAR NOT NULL, effective_from TIMESTAMP NOT NULL, effective_to",
        "TIMESTAMP, knowledge_time TIMESTAMP, status VARCHAR NOT NULL, \"source\" VARCHAR NOT",
        "NULL, precedence INTEGER NOT NULL, revision_id VARCHAR, supersedes_fact_id VARCHAR,",
        "effective_from_civil_date DATE, effective_from_calendar_id VARCHAR,",
        "effective_from_timezone VARCHAR, effective_from_venue_id VARCHAR,",
        "effective_to_civil_date DATE, effective_to_calendar_id VARCHAR, effective_to_timezone",
        "VARCHAR, effective_to_venue_id VARCHAR, knowledge_time_civil_date DATE,",
        "knowledge_time_calendar_id VARCHAR, knowledge_time_timezone VARCHAR,",
        "knowledge_time_venue_id VARCHAR, knowledge VARCHAR NOT NULL, knowledge_reason VARCHAR,",
        "source_text VARCHAR, source_metadata_id VARCHAR, CHECK((status IN ('active', 'halted',",
        "'quotation_only'))), PRIMARY KEY(snapshot_id, fact_id))"
      ),
      snapshot_lifetime = sql(
        "CREATE TABLE snapshot_lifetime( snapshot_id VARCHAR, fact_id VARCHAR, instrument_id",
        "VARCHAR NOT NULL, effective_from TIMESTAMP NOT NULL, effective_to TIMESTAMP,",
        "knowledge_time TIMESTAMP, \"assertion\" VARCHAR NOT NULL, terminal_event VARCHAR,",
        "effective_from_civil_date DATE, effective_from_calendar_id VARCHAR,",
        "effective_from_timezone VARCHAR, effective_from_venue_id VARCHAR,",
        "effective_to_civil_date DATE, effective_to_calendar_id VARCHAR, effective_to_timezone",
        "VARCHAR, effective_to_venue_id VARCHAR, knowledge_time_civil_date DATE,",
        "knowledge_time_calendar_id VARCHAR, knowledge_time_timezone VARCHAR,",
        "knowledge_time_venue_id VARCHAR, \"source\" VARCHAR NOT NULL, knowledge VARCHAR NOT",
        "NULL, knowledge_reason VARCHAR, source_text VARCHAR, source_metadata_id VARCHAR,",
        "CHECK((\"assertion\" IN ('known_active', 'known_inactive', 'unknown'))), PRIMARY",
        "KEY(snapshot_id, fact_id))"
      ),
      snapshot_equity_corporate_actions = sql(
        "CREATE TABLE snapshot_equity_corporate_actions( snapshot_id VARCHAR, fact_id VARCHAR,",
        "subtype VARCHAR NOT NULL, parent_instrument_id VARCHAR NOT NULL, entitlement_time",
        "TIMESTAMP, effective_time TIMESTAMP, knowledge_time TIMESTAMP, payment_time TIMESTAMP,",
        "complete BOOLEAN NOT NULL, refusal_reason VARCHAR, provenance_tier VARCHAR NOT NULL,",
        "upstream_build_id VARCHAR, bar_vintage_id VARCHAR, gross_cash_per_parent_unit DOUBLE,",
        "gross_cash_validated BOOLEAN NOT NULL, recipient_instrument_id VARCHAR,",
        "recipient_identity_validated BOOLEAN NOT NULL, recipient_quantity_per_parent_unit",
        "DOUBLE, recipient_quantity_validated BOOLEAN NOT NULL, entitlement_time_civil_date",
        "DATE, entitlement_time_calendar_id VARCHAR, entitlement_time_timezone VARCHAR,",
        "entitlement_time_venue_id VARCHAR, effective_time_civil_date DATE,",
        "effective_time_calendar_id VARCHAR, effective_time_timezone VARCHAR,",
        "effective_time_venue_id VARCHAR, knowledge_time_civil_date DATE,",
        "knowledge_time_calendar_id VARCHAR, knowledge_time_timezone VARCHAR,",
        "knowledge_time_venue_id VARCHAR, payment_time_civil_date DATE,",
        "payment_time_calendar_id VARCHAR, payment_time_timezone VARCHAR, payment_time_venue_id",
        "VARCHAR, \"source\" VARCHAR NOT NULL, knowledge VARCHAR NOT NULL, knowledge_reason",
        "VARCHAR, source_text VARCHAR, source_metadata_id VARCHAR, CHECK((provenance_tier IN",
        "('snapshot_bound', 'upstream_vintage_bound'))), PRIMARY KEY(snapshot_id, fact_id))"
      ),
      snapshot_sessions = sql(
        "CREATE TABLE snapshot_sessions( snapshot_id VARCHAR, venue_id VARCHAR, session_date",
        "DATE, effective_from TIMESTAMP NOT NULL, effective_to TIMESTAMP NOT NULL,",
        "knowledge_time TIMESTAMP, status VARCHAR NOT NULL, session_open TIMESTAMP,",
        "session_close TIMESTAMP, \"source\" VARCHAR NOT NULL, knowledge VARCHAR NOT NULL,",
        "knowledge_reason VARCHAR, source_text VARCHAR, source_metadata_id VARCHAR,",
        "CHECK((status IN ('open', 'closed'))), PRIMARY KEY(snapshot_id, venue_id,",
        "session_date))"
      ),
      snapshot_observation_quarantine = sql(
        "CREATE TABLE snapshot_observation_quarantine( snapshot_id VARCHAR, quarantine_id",
        "VARCHAR, supplied_instrument_id VARCHAR, supplied_ts_utc TIMESTAMP, reason VARCHAR NOT",
        "NULL, \"source\" VARCHAR NOT NULL, disposition VARCHAR NOT NULL, PRIMARY",
        "KEY(snapshot_id, quarantine_id))"
      ),
      snapshot_observation_fields = sql(
        "CREATE TABLE snapshot_observation_fields( snapshot_id VARCHAR, quarantine_id VARCHAR,",
        "field_name VARCHAR, \"ordinal\" INTEGER NOT NULL, kind VARCHAR NOT NULL, \"state\"",
        "VARCHAR NOT NULL, \"text\" VARCHAR, integer_value INTEGER, \"number\" DOUBLE, \"flag\"",
        "BOOLEAN, \"zone\" VARCHAR, backing VARCHAR, PRIMARY KEY(snapshot_id, quarantine_id,",
        "field_name))"
      ),
      snapshot_observation_levels = sql(
        "CREATE TABLE snapshot_observation_levels( snapshot_id VARCHAR, field_name VARCHAR,",
        "level_index INTEGER, label VARCHAR, PRIMARY KEY(snapshot_id, field_name, level_index))"
      ),
      run_features = sql(
        "CREATE TABLE run_features(",
        "run_id VARCHAR NOT NULL, feature_id VARCHAR NOT NULL,",
        "kind VARCHAR NOT NULL, history_class VARCHAR NOT NULL,",
        "required_fields VARCHAR[] NOT NULL, input_carry VARCHAR NOT NULL,",
        "PRIMARY KEY(run_id, feature_id))"
      ),
      run_completion = sql(
        "CREATE TABLE run_completion(",
        "run_id VARCHAR PRIMARY KEY, intended_start_utc TIMESTAMP NOT NULL,",
        "intended_end_utc TIMESTAMP NOT NULL, achieved_start_utc TIMESTAMP,",
        "achieved_end_utc TIMESTAMP, intended_terminal_status VARCHAR NOT NULL,",
        "stop_reason VARCHAR, affected_exposure DOUBLE,",
        "affected_exposure_ts_utc TIMESTAMP, affected_exposure_basis VARCHAR,",
        "last_fully_valued_ts_utc TIMESTAMP, last_executed_ts_utc TIMESTAMP,",
        "complete_performance BOOLEAN NOT NULL,",
        "CHECK((intended_terminal_status IN ('DONE', 'INCOMPLETE'))))"
      ),
      run_diagnostics = sql(
        "CREATE TABLE run_diagnostics(",
        "run_id VARCHAR, diagnostic_seq INTEGER, ts_utc TIMESTAMP NOT NULL,",
        "instrument_id VARCHAR NOT NULL, stage VARCHAR NOT NULL,",
        "outcome VARCHAR NOT NULL, reason_code VARCHAR NOT NULL,",
        "reasons VARCHAR NOT NULL, \"target\" DOUBLE, quantity DOUBLE,",
        "price DOUBLE, mark_source VARCHAR, mark_age INTEGER,",
        "decision_ts_utc TIMESTAMP, execution_ts_utc TIMESTAMP,",
        "event_seq INTEGER, target_before_risk DOUBLE,",
        "target_after_risk DOUBLE, position_before DOUBLE,",
        "position_after DOUBLE, cash_before DOUBLE, virtual_final_cash DOUBLE,",
        "recorded_final_cash DOUBLE, intended_gross_exposure DOUBLE,",
        "post_risk_gross_exposure DOUBLE, actual_gross_exposure DOUBLE,",
        "exposure_basis VARCHAR, source_ts_utc TIMESTAMP, mark_permissible BOOLEAN,",
        "contribution DOUBLE, risk_step VARCHAR, condition_class VARCHAR[], message VARCHAR,",
        "feature_set_hash VARCHAR, feature_fingerprints VARCHAR[],",
        "PRIMARY KEY(run_id, diagnostic_seq))"
      ),
      run_diagnostic_implicit = sql(
        "CREATE TABLE run_diagnostic_implicit(",
        "run_id VARCHAR, decision_seq INTEGER, execution_seq INTEGER NOT NULL,",
        "decision_order BIGINT NOT NULL,",
        "ts_utc TIMESTAMP NOT NULL, instrument_id VARCHAR NOT NULL,",
        "\"target\" DOUBLE NOT NULL, position_before DOUBLE NOT NULL,",
        "decision_price DOUBLE, decision_mark_source VARCHAR NOT NULL,",
        "decision_mark_age INTEGER, fill_quantity DOUBLE NOT NULL,",
        "fill_price DOUBLE NOT NULL, execution_ts_utc TIMESTAMP NOT NULL,",
        "event_seq INTEGER NOT NULL, position_after DOUBLE NOT NULL,",
        "PRIMARY KEY(run_id, decision_seq),",
        "UNIQUE(run_id, execution_seq))"
      ),
      run_diagnostic_pulses = sql(
        "CREATE TABLE run_diagnostic_pulses(",
        "run_id VARCHAR, ts_utc TIMESTAMP, base_seq INTEGER NOT NULL,",
        "cells INTEGER NOT NULL, holds INTEGER NOT NULL,",
        "CHECK((base_seq >= 0)), CHECK((cells >= 1)),",
        "CHECK(((holds >= 0) AND (holds <= cells))),",
        "PRIMARY KEY(run_id, ts_utc))"
      ),
      run_diagnostic_anchors = sql(
        "CREATE TABLE run_diagnostic_anchors(",
        "run_id VARCHAR, instrument_id VARCHAR, ts_utc TIMESTAMP,",
        "phase INTEGER, net DOUBLE NOT NULL, event_seq INTEGER NOT NULL,",
        "CHECK((phase IN (0, 1, 4))),",
        "PRIMARY KEY(run_id, instrument_id, ts_utc, phase),",
        "UNIQUE(run_id, event_seq))"
      ),
      run_diagnostic_coverage = sql(
        "CREATE TABLE run_diagnostic_coverage(",
        "run_id VARCHAR PRIMARY KEY, logical_count INTEGER NOT NULL,",
        "codec_rule_version INTEGER NOT NULL)"
      ),
      run_diagnostic_summary = sql(
        "CREATE TABLE run_diagnostic_summary(",
        "run_id VARCHAR PRIMARY KEY, decisions INTEGER NOT NULL,",
        "stale INTEGER NOT NULL, frozen INTEGER NOT NULL, assumed INTEGER NOT NULL,",
        "sizing_available BOOLEAN NOT NULL, evidenced_decisions INTEGER NOT NULL,",
        "unavailable_decisions INTEGER NOT NULL, no_instruction_decisions INTEGER NOT NULL,",
        "raw_intent_unavailable BOOLEAN NOT NULL,",
        "rounded_to_zero_instructions INTEGER NOT NULL,",
        "pooled_numerator DOUBLE, pooled_denominator DOUBLE,",
        "minimum_decision_coverage DOUBLE, last_decision_coverage DOUBLE,",
        "requested_value_diagnostic DOUBLE, post_guard_value_diagnostic DOUBLE,",
        "rounded_value_diagnostic DOUBLE, reconciliation_hash VARCHAR NOT NULL, summary_hash VARCHAR NOT NULL)"
      )
    ),
    indexes = c(
      idx_sweep_returns_timestamp = paste(
        "CREATE INDEX idx_sweep_returns_timestamp ON sweep_returns",
        "(sweep_id, candidate_row, ts_utc)"
      ),
      idx_sweep_trades_close_ts = paste(
        "CREATE INDEX idx_sweep_trades_close_ts ON sweep_trades",
        "(sweep_id, candidate_row, close_ts_utc)"
      ),
      idx_walk_forward_evaluations_fold = paste(
        "CREATE INDEX idx_walk_forward_evaluations_fold ON walk_forward_evaluations",
        "(session_id, fold_seq, \"window\", status)"
      ),
      idx_snapshot_membership_cutoff = paste(
        "CREATE INDEX idx_snapshot_membership_cutoff ON snapshot_membership",
        "(snapshot_id, universe_id, effective_from, knowledge_time)"
      ),
      idx_snapshot_status_cutoff = paste(
        "CREATE INDEX idx_snapshot_status_cutoff ON snapshot_trading_status",
        "(snapshot_id, instrument_id, effective_from, knowledge_time)"
      ),
      idx_snapshot_lifetime_cutoff = paste(
        "CREATE INDEX idx_snapshot_lifetime_cutoff ON snapshot_lifetime",
        "(snapshot_id, instrument_id, effective_from, knowledge_time)"
      ),
      idx_snapshot_corporate_action_cutoff = paste(
        "CREATE INDEX idx_snapshot_corporate_action_cutoff",
        "ON snapshot_equity_corporate_actions",
        "(snapshot_id, parent_instrument_id, entitlement_time, knowledge_time)"
      ),
      idx_snapshot_sessions_close = paste(
        "CREATE INDEX idx_snapshot_sessions_close ON snapshot_sessions",
        "(snapshot_id, venue_id, session_close)"
      ),
      idx_snapshot_bars_ts = paste(
        "CREATE INDEX idx_snapshot_bars_ts ON snapshot_bars",
        "(snapshot_id, ts_utc)"
      )
    )
  )
}

ledgr_current_schema_statements <- function(definition = ledgr_current_schema_definition()) {
  unname(c(definition$tables, definition$indexes))
}

ledgr_schema_render_current <- function(con,
                                        definition = ledgr_current_schema_definition()) {
  # All definitions are package literals. Qualify the table in each DDL
  # statement, including the target after ON (DuckDB infers the index schema).
  statements <- ledgr_current_schema_statements(definition)
  target <- regexpr("^(CREATE TABLE |CREATE INDEX [a-z_]+ ON )", statements)
  stopifnot(all(target == 1L))
  ends <- attr(target, "match.length")
  qualified <- paste0(substr(statements, 1L, ends), ledgr_run_database(con)$prefix,
                      substring(statements, ends + 1L))
  vapply(qualified, DBI::dbExecute, numeric(1), conn = con)
  invisible(TRUE)
}

ledgr_schema_normalized_catalogue <- function(con, schema = "main",
                                              catalog = NULL) {
  whitespace <- function(x) {
    x[is.na(x)] <- ""
    trimws(gsub("[[:space:]]+", " ", x))
  }
  catalog <- ledgr_store_catalog(catalog) %||% ledgr_run_database(con)$name
  catalog_predicate <- "?"
  query <- function(sql) {
    DBI::dbGetQuery(
      con, sql, params = list(catalog, schema)
    )
  }

  tables <- query(
    "SELECT table_name
     FROM system.information_schema.tables
     WHERE table_catalog = %s AND table_schema = ?
       AND table_type = 'BASE TABLE'
     ORDER BY table_name" |>
      sprintf(catalog_predicate)
  )
  columns <- query(
    "SELECT table_name, column_name, ordinal_position, data_type,
            is_nullable, coalesce(column_default, '') AS column_default
     FROM system.information_schema.columns
     WHERE table_catalog = %s AND table_schema = ?
     ORDER BY table_name, ordinal_position" |>
      sprintf(catalog_predicate)
  )
  constraints <- query(
    "SELECT table_name, constraint_type,
            coalesce(array_to_string(constraint_column_names, '|'), '')
              AS column_names,
            coalesce(referenced_table, '') AS referenced_table,
            coalesce(array_to_string(referenced_column_names, '|'), '')
              AS referenced_column_names,
            coalesce(expression, '') AS expression,
            coalesce(constraint_text, '') AS constraint_text
     FROM system.main.duckdb_constraints()
     WHERE database_name = %s AND schema_name = ?
       AND constraint_type <> 'NOT NULL'
     ORDER BY table_name, constraint_type, column_names, referenced_table,
              referenced_column_names, expression, constraint_text" |>
      sprintf(catalog_predicate)
  )
  indexes <- query(
    "SELECT index_name, table_name, is_unique, is_primary,
            coalesce(expressions, '') AS expressions,
            coalesce(sql, '') AS sql
     FROM system.main.duckdb_indexes()
     WHERE database_name = %s AND schema_name = ?
     ORDER BY index_name" |>
      sprintf(catalog_predicate)
  )

  columns$data_type <- toupper(whitespace(columns$data_type))
  columns$is_nullable <- toupper(whitespace(columns$is_nullable))
  columns$column_default <- whitespace(columns$column_default)
  constraints$expression <- whitespace(constraints$expression)
  constraints$constraint_text <- whitespace(constraints$constraint_text)
  indexes$expressions <- whitespace(indexes$expressions)
  indexes$sql <- whitespace(indexes$sql)

  list(
    tables = tables,
    columns = columns,
    constraints = constraints,
    indexes = indexes
  )
}

ledgr_schema_catalogue_rows <- function(catalogue) {
  frame_rows <- function(dimension, frame, key_columns) {
    if (nrow(frame) == 0L) {
      return(data.frame(
        dimension = character(), object = character(), position = integer(),
        attribute = character(), value = character(),
        stringsAsFactors = FALSE
      ))
    }
    values <- lapply(names(frame), function(attribute) {
      value <- frame[[attribute]]
      if (is.logical(value)) value <- ifelse(value, "true", "false")
      value <- as.character(value)
      data.frame(
        dimension = dimension,
        object = do.call(paste, c(frame[key_columns], sep = ".")),
        position = seq_len(nrow(frame)),
        attribute = attribute,
        value = value,
        stringsAsFactors = FALSE
      )
    })
    do.call(rbind, values)
  }

  rows <- rbind(
    frame_rows("table", catalogue$tables, "table_name"),
    frame_rows(
      "column", catalogue$columns,
      c("table_name", "column_name")
    ),
    frame_rows(
      "constraint", catalogue$constraints,
      c(
        "table_name", "constraint_type", "column_names",
        "referenced_table", "referenced_column_names", "expression",
        "constraint_text"
      )
    ),
    frame_rows("index", catalogue$indexes, c("table_name", "index_name"))
  )
  rownames(rows) <- NULL
  rows
}

ledgr_schema_catalogue_difference <- function(expected, actual) {
  expected_rows <- ledgr_schema_catalogue_rows(expected)
  actual_rows <- ledgr_schema_catalogue_rows(actual)
  key <- function(x) {
    paste(
      x$dimension, x$object, x$attribute, x$value,
      sep = "\r"
    )
  }
  expected_key <- key(expected_rows)
  actual_key <- key(actual_rows)
  list(
    missing = expected_rows[is.na(match(expected_key, actual_key)), , drop = FALSE],
    extra = actual_rows[is.na(match(actual_key, expected_key)), , drop = FALSE]
  )
}

ledgr_schema_catalogue_digest <- function(catalogue) {
  rows <- ledgr_schema_catalogue_rows(catalogue)
  dimensions <- c("table", "column", "constraint", "index")
  data.frame(
    dimension = dimensions,
    rows = vapply(
      dimensions,
      function(dimension) sum(rows$dimension == dimension),
      integer(1)
    ),
    sha256 = vapply(dimensions, function(dimension) {
      payload <- rows[rows$dimension == dimension, , drop = FALSE]
      digest::digest(
        ledgr_json_write_canonical_ndjson(payload),
        algo = "sha256",
        serialize = FALSE
      )
    }, character(1)),
    stringsAsFactors = FALSE
  )
}
