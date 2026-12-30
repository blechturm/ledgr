# Parent records are bound independently. A strategy-only read needs no
# candidate payload. Parameter values keep their existing separate owners.
ledgr_sweep_strategy_evidence <- function(sweep) {
  a <- attributes(sweep)
  strategy <- list(capture_method = a$strategy_source_capture_method, identity = a$strategy_identity,
                   record = a$strategy_record, tier = a$reproducibility_level)
  execution <- a$execution_assumptions
  ledgr_strategy_verify_record(a$strategy_source, strategy, a$strategy_hash)
  if (!identical(a$strategy_hash, execution$promotion_identities$strategy_hash)) ledgr_strategy_mismatch()
  strategy
}

ledgr_sweep_records <- function(sweep) {
  a <- attributes(sweep)
  strategy <- ledgr_sweep_strategy_evidence(sweep)
  execution <- a$execution_assumptions
  if (!identical(a$strategy_schedule, execution$strategy_schedule) ||
      !identical(a$strategy_schedule_hash, execution$schedule_hash) ||
      !identical(ledgr_strategy_schedule_hash(a$strategy_schedule), execution$schedule_hash)) {
    ledgr_schedule_abort("Inconsistent sweep schedule.", "ledgr_schedule_identity_mismatch")
  }
  execution$timing_model <- unclass(execution$timing_model)
  execution$opening <- unclass(execution$opening)
  if (!is.list(a$cost_plan) || !is.list(a$risk_plan)) {
    rlang::abort("Saved sweeps require cost and risk plans.",
                 class = c("ledgr_sweep_storage_invalid_identity", "ledgr_invalid_args"))
  }
  if (!identical(ledgr_record_hash("ledgr.cost", a$cost_plan), a$cost_model_hash) ||
      !identical(ledgr_record_hash("ledgr.risk", a$risk_plan), a$risk_chain_hash) ||
      !identical(execution$cost_model_hash, a$cost_model_hash) ||
      !identical(ledgr_metric_context_hash(a$metric_context), a$metric_context_hash) ||
      !identical(a$metric_context$metric_context_version, a$metric_context_version)) ledgr_sweep_input_mismatch()
  parent <- list(context = ledgr_metric_context_record(a$metric_context), cost = a$cost_plan,
                 risk = a$risk_plan, universe = a$universe, strategy_name = a$strategy_name)
  definitions <- lapply(c("id", "fingerprint", "params_hash"), function(key) {
    vapply(a$sweep_definitions, `[[`, "", key, USE.NAMES = FALSE)
  })
  names(definitions) <- c("id", "fingerprint", "params_hash")
  values <- lapply(list(parent = parent, strategy = strategy, execution = execution,
                        definitions = definitions), ledgr_run_record)
  hashes <- vapply(names(values), function(role) ledgr_run_record_hash(values[[role]], role), "")
  list(values = values, bindings = stats::setNames(hashes, paste0(names(values), "_binding")))
}

ledgr_sweep_storage_parent_row <- function(sweep,
                                           sweep_id = attr(sweep, "sweep_id", exact = TRUE),
                                           snapshot_id = attr(sweep, "snapshot_id", exact = TRUE),
                                           snapshot_hash = attr(sweep, "snapshot_hash", exact = TRUE),
                                           note = NULL,
                                           created_at_utc = as.POSIXct(Sys.time(), tz = "UTC"),
                                           engine_version = as.character(utils::packageVersion("ledgr"))) {
  ledgr_sweep_storage_assert_sweep(sweep)
  records <- ledgr_sweep_records(sweep)
  retain <- ledgr_sweep_retention_normalize(attr(sweep, "sweep_retention", exact = TRUE))
  range <- attr(sweep, "scoring_range", exact = TRUE)
  bounds <- if (is.list(range) && ledgr_sweep_storage_scalar_chr(range[["start"]]) &&
      ledgr_sweep_storage_scalar_chr(range[["end"]])) {
    ledgr_history_utc_many(c(range[["start"]], range[["end"]]))
  } else {
    NULL
  }
  if (length(bounds) != 2L || !isTRUE(bounds[[1L]] <= bounds[[2L]])) {
    rlang::abort("Saved sweeps require a valid scoring range.", class = "ledgr_invalid_args")
  }
  out <- tibble::tibble(
    sweep_id = as.character(sweep_id),
    snapshot_id = as.character(snapshot_id),
    snapshot_hash = as.character(snapshot_hash),
    created_at_utc = as.POSIXct(created_at_utc, tz = "UTC"),
    engine_version = as.character(engine_version),
    sweep_schema_version = as.integer(ledgr_saved_sweep_schema_version),
    identity_rule_version = as.integer(
      attr(sweep, "identity_rule_version", exact = TRUE)
    ),
    note = note %||% NA_character_,
    retention_version = retain$retention_schema_version,
    retention_returns = retain$returns, retention_trades = retain$trades,
    !!!as.list(records$bindings),
    metric_context_hash = attr(sweep, "metric_context_hash", exact = TRUE),
    metric_context_version = attr(sweep, "metric_context_version", exact = TRUE),
    cost_model_hash = attr(sweep, "cost_model_hash", exact = TRUE),
    risk_chain_hash = attr(sweep, "risk_chain_hash", exact = TRUE),
    strategy_source = attr(sweep, "strategy_source", exact = TRUE),
    feature_union_hash = as.character(attr(sweep, "feature_union_hash", exact = TRUE)),
    feature_engine_version = as.character(attr(sweep, "feature_engine_version", exact = TRUE)),
    master_seed = attr(sweep, "master_seed", exact = TRUE) %||% NA_integer_,
    candidate_seed_contract = attr(sweep, "candidate_seed_contract", exact = TRUE),
    pulse_seed_contract = attr(sweep, "pulse_seed_contract", exact = TRUE),
    scoring_start_utc = bounds[[1L]],
    scoring_end_utc = bounds[[2L]]
  )
  attr(out, "records") <- records
  out
}

.ledgr_sweep_metrics <- c("final_equity", "total_return", "annualized_return", "volatility",
                          "sharpe_ratio", "max_drawdown", "n_trades", "win_rate", "avg_trade", "time_in_market")

# Keep the entire class sequence per warning. A saved record is inert,
# including when a reopened subset is saved again.
ledgr_warning_record <- function(w) {
  if (inherits(w, "condition")) list(class = class(w), message = conditionMessage(w)) else w
}

ledgr_sweep_storage_candidate_rows <- function(sweep, sweep_id = attr(sweep, "sweep_id", exact = TRUE)) {
  ledgr_sweep_storage_assert_sweep(sweep)
  a <- attributes(sweep)
  if (anyDuplicated(names(sweep)) || !all(.ledgr_horizon_rates %in% names(sweep))) {
    ledgr_sweep_invalid_completion()
  }
  ledgr_evaluation_eligible(sweep, ledgr_sweep_invalid_completion)
  columns <- as.data.frame(sweep)
  p <- columns$provenance
  # Only heterogeneous identities and warning lists require inspection by
  # member. Project all ordinary columns at once without slicing row frames.
  for (i in seq_along(p)) {
    row <- p[[i]]
    if (!is.list(row)) {
      rlang::abort("Sweep candidate provenance must be a record.",
                   class = c("ledgr_sweep_storage_invalid_provenance", "ledgr_invalid_args"))
    }
    ledgr_strategy_check_row(row, a$strategy_identity)
    ledgr_strategy_schedule_identity_assert(row, a$strategy_schedule, columns$params[[i]],
                                            allow_unresolved = columns$status[i] == "FAILED")
    if (!identical(row$provenance_version, ledgr_sweep_provenance_version) ||
        !identical(row$evaluation_scope, "exploratory") ||
        !identical(row$snapshot_hash, a$snapshot_hash) ||
        !identical(row$risk_chain_hash, columns$risk_chain_hash[i]) ||
        !identical(row$risk_chain_hash, a$risk_chain_hash) ||
        !identical(row$cost_model_hash, a$cost_model_hash) ||
        !identical(row$cost_plan, a$cost_plan) || !identical(row$risk_plan, a$risk_plan) ||
        !identical(row$quantity_step, a$execution_assumptions$quantity_step)) ledgr_sweep_input_mismatch()
  }
  warnings <- lapply(columns$warnings, function(x) lapply(x, ledgr_warning_record))
  classes <- lapply(warnings, function(x) lapply(x, `[[`, "class"))
  fields <- c("candidate_id", "candidate_row", "status", .ledgr_completion_fields,
              .ledgr_sweep_metrics, "execution_seed", "error_class", "error_msg")
  tibble::tibble(
    sweep_id = sweep_id, !!!columns[fields],
    warning_widths = lapply(classes, lengths),
    warning_classes = lapply(classes, function(x) as.character(unlist(x, use.names = FALSE))),
    warning_messages = lapply(warnings, function(x) vapply(x, `[[`, "", "message", USE.NAMES = FALSE)),
    feature_set_hash = vapply(p, `[[`, "", "feature_set_hash"),
    provenance_version = ledgr_sweep_provenance_version,
    candidate_seed_contract = a$candidate_seed_contract, pulse_seed_contract = a$pulse_seed_contract,
    resolved_schedule_hash = vapply(p, function(x) x$resolved_schedule_hash %||% NA_character_, ""),
    cost_model_hash = a$cost_model_hash, metric_context_hash = a$metric_context_hash,
    risk_chain_hash = columns$risk_chain_hash
  )
}

ledgr_sweep_storage_candidate_feature_rows <- function(candidate_features,
                                                       candidate_rows) {
  if (!"candidate_row" %in% names(candidate_features)) ledgr_sweep_input_mismatch()
  feature_candidate_row <- as.integer(candidate_features$candidate_row)
  valid <- !is.na(feature_candidate_row)
  groups <- split(
    which(valid),
    as.character(feature_candidate_row[valid]),
    drop = TRUE
  )
  lapply(candidate_rows, function(candidate_row) {
    if (is.na(candidate_row)) {
      return(candidate_features[
        candidate_features$candidate_row == candidate_row, , drop = FALSE
      ])
    }
    index <- groups[[as.character(candidate_row)]] %||% integer()
    candidate_features[index, , drop = FALSE]
  })
}

ledgr_sweep_storage_return_rows <- function(sweep,
                                            sweep_id = attr(sweep, "sweep_id", exact = TRUE)) {
  ledgr_sweep_storage_assert_sweep(sweep)
  returns <- attr(sweep, "sweep_returns", exact = TRUE)
  retain <- attr(sweep, "sweep_retention", exact = TRUE)
  if (retain$returns == "none") {
    if (!is.null(returns)) ledgr_sweep_retained_error("Unexpected retained history with retention disabled.")
    return(tibble::tibble(
      sweep_id = character(), candidate_row = integer(), pulse_index = integer(),
      ts_utc = as.POSIXct(character(), tz = "UTC"), equity = numeric(), period_return = numeric()
    ))
  }
  if (is.null(returns)) ledgr_sweep_missing_history(sweep$candidate_id, ledgr_sweep_retained_error)
  owner <- ledgr_sweep_observation_owners(sweep, returns, ledgr_sweep_retained_error)
  at <- ledgr_sweep_history(sweep, returns, owner, ledgr_sweep_retained_error)
  row <- returns$candidate_row[at]
  tibble::tibble(
    sweep_id = rep(as.character(sweep_id), length(row)), candidate_row = row,
    pulse_index = sequence(rle(row)$lengths),
    ts_utc = as.POSIXct(returns$ts_utc[at], tz = "UTC"),
    equity = as.numeric(returns$equity[at]), period_return = as.numeric(returns$period_return[at])
  )
}

ledgr_sweep_storage_trade_rows <- function(sweep,
                                           sweep_id = attr(sweep, "sweep_id", exact = TRUE)) {
  ledgr_sweep_storage_assert_sweep(sweep)
  trades <- attr(sweep, "sweep_trades", exact = TRUE)
  retain <- attr(sweep, "sweep_retention", exact = TRUE)
  if (retain$trades == "none") {
    if (!is.null(trades)) ledgr_sweep_retained_error("Unexpected trades with retention disabled.")
    return(tibble::tibble(
      sweep_id = character(),
      candidate_row = integer(),
      trade_seq = integer(),
      close_ts_utc = as.POSIXct(character(), tz = "UTC"),
      realized_pnl = numeric(),
      win_loss = character()
    ))
  }
  if (is.null(trades)) ledgr_sweep_missing_trades(sweep$candidate_id, ledgr_sweep_retained_error)
  owner <- ledgr_sweep_observation_owners(sweep, trades, ledgr_sweep_retained_error)
  at <- ledgr_sweep_closed_trades(sweep, trades, owner, ledgr_sweep_retained_error)
  tibble::tibble(
    sweep_id = rep(as.character(sweep_id), length(at)),
    candidate_row = trades$candidate_row[at],
    trade_seq = trades$trade_seq[at],
    close_ts_utc = trades$close_ts_utc[at],
    realized_pnl = trades$realized_pnl[at],
    win_loss = trades$win_loss[at]
  )
}

ledgr_sweep_storage_assert_sweep <- function(sweep) {
  if (!inherits(sweep, "ledgr_sweep_results")) {
    rlang::abort("`sweep` must be a ledgr_sweep_results object.", class = "ledgr_invalid_args")
  }
  ledgr_check_seed_markers(attributes(sweep))
  identity_rule <- attr(sweep, "identity_rule_version", exact = TRUE)
  if (!identical(identity_rule, ledgr_identity_rule_version)) {
    rlang::abort(
      "Saved sweeps require the current execution identity rule.",
      class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_args")
    )
  }
  invisible(TRUE)
}

ledgr_sweep_storage_scalar_chr <- function(x) {
  is.character(x) && length(x) == 1L && !is.na(x) && nzchar(x)
}
