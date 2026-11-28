ledgr_run_prepare_config <- function(config) {
  validate_ledgr_config(config)

  cfg <- if (is.character(config)) {
    ledgr_json_read_config(config)
  } else {
    config
  }
  if (!is.list(cfg)) {
    rlang::abort(
      "`config` must be a list (or JSON string).",
      class = "ledgr_invalid_config"
    )
  }
  ledgr_execution_timing_require_current(cfg)
  ledgr_policy_schema_require_current(cfg)

  opening_positions <- ledgr_config_opening_positions(cfg)
  carried <- ledgr_config_opening_carried(cfg)
  list(
    config = cfg,
    db_path = cfg$db_path,
    instrument_ids = cfg$universe$instrument_ids,
    start_ts_utc = cfg$backtest$start_ts_utc,
    end_ts_utc = cfg$backtest$end_ts_utc,
    initial_cash = as.numeric(cfg$backtest$initial_cash),
    opening_positions = opening_positions,
    opening_cost_basis = ledgr_config_opening_cost_basis(
      cfg,
      opening_positions
    ),
    opening_carried = carried,
    final_execution_ts_utc = cfg$backtest$final_execution_ts_utc,
    seed = cfg$engine$seed,
    compiled_accounting_model = ledgr_public_compiled_accounting_model(
      cfg$engine$compiled_accounting_model
    )
  )
}

ledgr_run_prepare_engine <- function(cfg, db_path) {
  list(
    snapshot_id = cfg$data$snapshot_id,
    snapshot_db_path = ledgr_snapshot_db_path_from_config(cfg, db_path)
  )
}

ledgr_run_prepare_control <- function(control) {
  max_pulses <- control$max_pulses
  if (is.null(max_pulses)) max_pulses <- Inf

  list(max_pulses = max_pulses)
}

