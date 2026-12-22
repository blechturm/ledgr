ledgr_sweep_storage_json_columns <- c(
  "retention_json",
  "metric_context_json",
  "strategy_identity_json",
  "execution_assumptions_json",
  "candidate_features_json",
  "grid_json",
  "cost_plan_json",
  "risk_plan_json",
  "metrics_json",
  "params_json",
  "feature_params_json",
  "warnings_json",
  "feature_fingerprints_json",
  "provenance_json"
)

ledgr_sweep_storage_json <- function(x) {
  as.character(canonical_json(x))
}

ledgr_sweep_storage_fingerprints_json <- function(x) {
  ledgr_sweep_storage_json(as.list(x))
}

ledgr_sweep_storage_parent_row <- function(sweep,
                                           sweep_id = attr(sweep, "sweep_id", exact = TRUE),
                                           snapshot_id = attr(sweep, "snapshot_id", exact = TRUE),
                                           snapshot_hash = attr(sweep, "snapshot_hash", exact = TRUE),
                                           note = NULL,
                                           created_at_utc = as.POSIXct(Sys.time(), tz = "UTC"),
                                           engine_version = as.character(utils::packageVersion("ledgr"))) {
  ledgr_sweep_storage_assert_sweep(sweep)
  strategy <- ledgr_sweep_strategy_evidence(sweep)
  cost_model_hash <- attr(sweep, "cost_model_hash", exact = TRUE)
  cost_plan_json <- attr(sweep, "cost_plan_json", exact = TRUE)
  if (!ledgr_sweep_storage_scalar_chr(cost_model_hash) ||
      !ledgr_sweep_storage_scalar_chr(cost_plan_json)) {
    rlang::abort(
      "Saved sweeps require non-empty cost identity metadata.",
      class = c("ledgr_sweep_storage_invalid_identity", "ledgr_invalid_args")
    )
  }
  risk_identity <- ledgr_sweep_storage_sweep_risk_identity(sweep)
  metric_context <- attr(sweep, "metric_context", exact = TRUE)
  metric_context_record <- if (inherits(metric_context, "ledgr_metric_context")) {
    ledgr_metric_context_record(metric_context)
  } else if (is.list(metric_context)) {
    metric_context
  } else {
    list()
  }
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
  tibble::tibble(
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
    retention_json = ledgr_sweep_storage_json(attr(sweep, "sweep_retention", exact = TRUE)),
    metric_context_json = ledgr_sweep_storage_json(metric_context_record),
    metric_context_hash = as.character(attr(sweep, "metric_context_hash", exact = TRUE)),
    metric_context_version = as.integer(attr(sweep, "metric_context_version", exact = TRUE)),
    cost_model_hash = as.character(cost_model_hash),
    cost_plan_json = ledgr_sweep_storage_json(cost_plan_json),
    risk_chain_hash = risk_identity$risk_chain_hash,
    risk_plan_json = ledgr_sweep_storage_json(risk_identity$risk_plan_json),
    strategy_source = strategy$source, strategy_identity_json = strategy$json,
    execution_assumptions_json = ledgr_sweep_storage_json(attr(sweep, "execution_assumptions", exact = TRUE)),
    feature_union_hash = as.character(attr(sweep, "feature_union_hash", exact = TRUE)),
    feature_engine_version = as.character(attr(sweep, "feature_engine_version", exact = TRUE)),
    candidate_features_json = ledgr_sweep_storage_json(
      ledgr_sweep_storage_records(attr(sweep, "candidate_features", exact = TRUE))
    ),
    grid_json = ledgr_sweep_storage_json(ledgr_sweep_storage_grid_records(sweep)),
    scoring_start_utc = bounds[[1L]],
    scoring_end_utc = bounds[[2L]]
  )
}

ledgr_sweep_storage_candidate_rows <- function(sweep,
                                               sweep_id = attr(sweep, "sweep_id", exact = TRUE)) {
  ledgr_sweep_storage_assert_sweep(sweep)
  candidate_features <- tibble::as_tibble(attr(sweep, "candidate_features", exact = TRUE))
  candidate_rows <- as.integer(sweep$candidate_row)
  feature_rows <- ledgr_sweep_storage_candidate_feature_rows(
    candidate_features, candidate_rows
  )
  cost_model_hash <- attr(sweep, "cost_model_hash", exact = TRUE)
  metric_context_hash <- attr(sweep, "metric_context_hash", exact = TRUE)
  sweep_risk_identity <- ledgr_sweep_storage_sweep_risk_identity(sweep)
  # Every row still checks its own hashes, schedule and parameters. Avoid
  # reconstructing a sweep (including all its parent metadata) per row.
  columns <- as.data.frame(sweep)
  rows <- lapply(seq_len(nrow(sweep)), function(i) {
    row <- columns[i, , drop = FALSE]
    candidate_row <- as.integer(row$candidate_row[[1]])
    feature_row <- feature_rows[[i]]
    provenance <- row$provenance[[1]]
    if (!is.list(provenance)) {
      rlang::abort(
        "Sweep candidate provenance must be a list before persistence.",
        class = c("ledgr_sweep_storage_invalid_provenance", "ledgr_invalid_args")
      )
    }
    ledgr_strategy_check_row(provenance, attr(sweep, "strategy_identity", exact = TRUE))
    risk_identity <- ledgr_sweep_storage_validate_candidate_identity(
      row = row,
      feature_row = feature_row,
      provenance = provenance,
      cost_model_hash = cost_model_hash,
      metric_context_hash = metric_context_hash,
      sweep_risk_identity = sweep_risk_identity
    )
    list(
      sweep_id = as.character(sweep_id),
      candidate_id = as.character(row$candidate_id[[1]]),
      candidate_row = candidate_row,
      status = as.character(row$status[[1]]),
      completion_json = if ("completion_json" %in% names(row)) {
        ledgr_sweep_storage_chr(row$completion_json[[1]])
      } else {
        NA_character_
      },
      final_equity = ledgr_sweep_storage_num(row$final_equity[[1]]),
      metrics_json = ledgr_sweep_storage_json(ledgr_sweep_storage_metric_record(row)),
      total_return = ledgr_sweep_storage_num(row$total_return[[1]]),
      annualized_return = ledgr_sweep_storage_num(row$annualized_return[[1]]),
      volatility = ledgr_sweep_storage_num(row$volatility[[1]]),
      sharpe_ratio = ledgr_sweep_storage_num(row$sharpe_ratio[[1]]),
      max_drawdown = ledgr_sweep_storage_num(row$max_drawdown[[1]]),
      n_trades = ledgr_sweep_storage_int(row$n_trades[[1]]),
      win_rate = ledgr_sweep_storage_num(row$win_rate[[1]]),
      avg_trade = ledgr_sweep_storage_num(row$avg_trade[[1]]),
      time_in_market = ledgr_sweep_storage_num(row$time_in_market[[1]]),
      execution_seed = ledgr_sweep_storage_int(row$execution_seed[[1]]),
      error_class = ledgr_sweep_storage_chr(row$error_class[[1]]),
      error_msg = ledgr_sweep_storage_chr(row$error_msg[[1]]),
      params_json = ledgr_sweep_storage_json(row$params[[1]]),
      feature_params_json = ledgr_sweep_storage_json(row$feature_params[[1]] %||% list()),
      warnings_json = ledgr_sweep_storage_json(ledgr_sweep_storage_warning_records(row$warnings[[1]])),
      feature_set_hash = as.character(provenance$feature_set_hash),
      feature_fingerprints_json = ledgr_sweep_storage_fingerprints_json(
        row$feature_fingerprints[[1]]
      ),
      provenance_json = ledgr_sweep_storage_json(provenance),
      cost_model_hash = as.character(cost_model_hash),
      metric_context_hash = as.character(metric_context_hash),
      risk_chain_hash = risk_identity$risk_chain_hash,
      risk_plan_json = risk_identity$risk_plan_json
    )
  })
  tibble::as_tibble(do.call(rbind.data.frame, c(rows, stringsAsFactors = FALSE)))
}

ledgr_sweep_storage_candidate_feature_rows <- function(candidate_features,
                                                       candidate_rows) {
  if (!"candidate_row" %in% names(candidate_features)) {
    return(lapply(seq_along(candidate_rows), function(i) {
      candidate_features[i, , drop = FALSE]
    }))
  }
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
  if (is.null(returns) || nrow(returns) == 0L) {
    return(tibble::tibble(
      sweep_id = character(),
      candidate_row = integer(),
      pulse_index = integer(),
      ts_utc = as.POSIXct(character(), tz = "UTC"),
      equity = numeric(),
      period_return = numeric()
    ))
  }
  returns <- tibble::as_tibble(returns)
  split_rows <- split(returns, returns$candidate_row)
  out <- lapply(split_rows, function(candidate_returns) {
    candidate_returns <- candidate_returns[order(as.POSIXct(candidate_returns$ts_utc, tz = "UTC")), , drop = FALSE]
    data.frame(
      sweep_id = rep(as.character(sweep_id), nrow(candidate_returns)),
      candidate_row = as.integer(candidate_returns$candidate_row),
      pulse_index = seq_len(nrow(candidate_returns)),
      ts_utc = as.POSIXct(candidate_returns$ts_utc, tz = "UTC"),
      equity = as.numeric(candidate_returns$equity),
      period_return = as.numeric(candidate_returns$period_return),
      stringsAsFactors = FALSE
    )
  })
  tibble::as_tibble(do.call(rbind, out))
}

ledgr_sweep_storage_trade_rows <- function(sweep,
                                           sweep_id = attr(sweep, "sweep_id", exact = TRUE)) {
  ledgr_sweep_storage_assert_sweep(sweep)
  trades <- attr(sweep, "sweep_trades", exact = TRUE)
  if (is.null(trades) || nrow(trades) == 0L) {
    return(tibble::tibble(
      sweep_id = character(),
      candidate_row = integer(),
      trade_seq = integer(),
      close_ts_utc = as.POSIXct(character(), tz = "UTC"),
      realized_pnl = numeric(),
      win_loss = character()
    ))
  }
  trades <- tibble::as_tibble(trades)
  trades <- trades[order(as.integer(trades$candidate_row), as.integer(trades$trade_seq)), , drop = FALSE]
  tibble::tibble(
    sweep_id = rep(as.character(sweep_id), nrow(trades)),
    candidate_row = as.integer(trades$candidate_row),
    trade_seq = as.integer(trades$trade_seq),
    close_ts_utc = as.POSIXct(trades$close_ts_utc, tz = "UTC"),
    realized_pnl = as.numeric(trades$realized_pnl),
    win_loss = as.character(trades$win_loss)
  )
}

ledgr_sweep_storage_assert_sweep <- function(sweep) {
  if (!inherits(sweep, "ledgr_sweep_results")) {
    rlang::abort("`sweep` must be a ledgr_sweep_results object.", class = "ledgr_invalid_args")
  }
  identity_rule <- attr(sweep, "identity_rule_version", exact = TRUE)
  if (!identical(identity_rule, ledgr_identity_rule_version)) {
    rlang::abort(
      "Saved sweeps require the current execution identity rule.",
      class = c("ledgr_sweep_schema_incompatible", "ledgr_invalid_args")
    )
  }
  invisible(TRUE)
}

ledgr_sweep_storage_records <- function(x) {
  if (is.null(x)) {
    return(list())
  }
  x <- tibble::as_tibble(x)
  if (nrow(x) == 0L) {
    return(list())
  }
  lapply(seq_len(nrow(x)), function(i) {
    row <- x[i, , drop = FALSE]
    stats::setNames(lapply(names(row), function(name) row[[name]][[1]]), names(row))
  })
}

ledgr_sweep_storage_grid_records <- function(sweep) {
  lapply(seq_len(nrow(sweep)), function(i) {
    list(
      candidate_id = as.character(sweep$candidate_id[[i]]),
      candidate_row = as.integer(sweep$candidate_row[[i]]),
      params = sweep$params[[i]],
      feature_params = sweep$feature_params[[i]] %||% list(),
      execution_seed = as.integer(sweep$execution_seed[[i]])
    )
  })
}

ledgr_sweep_storage_metric_record <- function(row) {
  list(
    total_return = ledgr_sweep_storage_json_scalar(row$total_return[[1]]),
    annualized_return = ledgr_sweep_storage_json_scalar(row$annualized_return[[1]]),
    volatility = ledgr_sweep_storage_json_scalar(row$volatility[[1]]),
    sharpe_ratio = ledgr_sweep_storage_json_scalar(row$sharpe_ratio[[1]]),
    max_drawdown = ledgr_sweep_storage_json_scalar(row$max_drawdown[[1]]),
    n_trades = ledgr_sweep_storage_json_scalar(row$n_trades[[1]], integer = TRUE),
    win_rate = ledgr_sweep_storage_json_scalar(row$win_rate[[1]]),
    avg_trade = ledgr_sweep_storage_json_scalar(row$avg_trade[[1]]),
    time_in_market = ledgr_sweep_storage_json_scalar(row$time_in_market[[1]])
  )
}

ledgr_sweep_storage_warning_records <- function(warnings) {
  if (length(warnings) == 0L) {
    return(list())
  }
  lapply(warnings, function(warning) {
    list(
      class = ledgr_condition_class(warning),
      message = conditionMessage(warning)
    )
  })
}

ledgr_sweep_storage_validate_candidate_identity <- function(row,
                                                            feature_row,
                                                            provenance,
                                                            cost_model_hash,
                                                            metric_context_hash,
                                                            sweep_risk_identity) {
  candidate_id <- if ("candidate_id" %in% names(row) &&
    length(row$candidate_id) == 1L &&
    !is.na(row$candidate_id[[1]])) {
    as.character(row$candidate_id[[1]])
  } else {
    "<unknown>"
  }
  if (nrow(feature_row) != 1L) {
    rlang::abort(
      paste0(
        "Sweep candidate '", candidate_id,
        "' must have one candidate-feature identity row."
      ),
      class = c("ledgr_sweep_storage_invalid_identity", "ledgr_invalid_args")
    )
  }
  feature_set_hash <- feature_row$feature_set_hash[[1]]
  if (!identical(as.character(feature_set_hash), as.character(provenance$feature_set_hash))) {
    rlang::abort(
      paste0(
        "Sweep candidate '", candidate_id,
        "' feature_set_hash does not match provenance feature_set_hash."
      ),
      class = c("ledgr_sweep_storage_identity_mismatch", "ledgr_invalid_args")
    )
  }
  if (!identical(as.character(cost_model_hash), as.character(provenance$cost_model_hash))) {
    rlang::abort(
      paste0(
        "Sweep candidate '", candidate_id,
        "' cost_model_hash does not match sweep cost_model_hash."
      ),
      class = c("ledgr_sweep_storage_identity_mismatch", "ledgr_invalid_args")
    )
  }
  if (!ledgr_sweep_storage_scalar_chr(metric_context_hash)) {
    rlang::abort(
      paste0(
        "Sweep candidate '", candidate_id,
        "' requires a non-empty metric_context_hash."
      ),
      class = c("ledgr_sweep_storage_invalid_identity", "ledgr_invalid_args")
    )
  }
  risk_identity <- ledgr_sweep_storage_candidate_risk_identity(row, provenance, sweep_risk_identity)
  if (!identical(risk_identity$risk_chain_hash, sweep_risk_identity$risk_chain_hash)) {
    rlang::abort(
      paste0(
        "Sweep candidate '", candidate_id,
        "' risk_chain_hash does not match sweep risk_chain_hash."
      ),
      class = c("ledgr_sweep_storage_identity_mismatch", "ledgr_invalid_args")
    )
  }
  if (!identical(risk_identity$risk_plan_json, sweep_risk_identity$risk_plan_json)) {
    rlang::abort(
      paste0(
        "Sweep candidate '", candidate_id,
        "' risk_plan_json does not match sweep risk_plan_json."
      ),
      class = c("ledgr_sweep_storage_identity_mismatch", "ledgr_invalid_args")
    )
  }
  invisible(risk_identity)
}

ledgr_sweep_storage_sweep_risk_identity <- function(sweep) {
  risk_chain_hash <- attr(sweep, "risk_chain_hash", exact = TRUE)
  risk_plan_json <- attr(sweep, "risk_plan_json", exact = TRUE)
  if (is.null(risk_chain_hash) && "risk_chain_hash" %in% names(sweep)) {
    risk_chain_hash <- unique(as.character(sweep$risk_chain_hash))
    risk_chain_hash <- risk_chain_hash[!is.na(risk_chain_hash)]
    if (length(risk_chain_hash) == 1L) {
      risk_chain_hash <- risk_chain_hash[[1]]
    }
  }
  if (is.null(risk_plan_json)) {
    plans <- vapply(
      sweep$provenance,
      function(provenance) if (is.list(provenance)) as.character(provenance$risk_plan_json %||% NA_character_) else NA_character_,
      character(1)
    )
    plans <- unique(plans[!is.na(plans) & nzchar(plans)])
    if (length(plans) == 1L) {
      risk_plan_json <- plans[[1]]
    }
  }
  ledgr_sweep_storage_validate_risk_identity(risk_chain_hash, risk_plan_json)
}

ledgr_sweep_storage_candidate_risk_identity <- function(row, provenance, parent) {
  row_hash <- if ("risk_chain_hash" %in% names(row)) as.character(row$risk_chain_hash[[1]]) else NULL
  provenance_hash <- provenance$risk_chain_hash %||% NULL
  risk_chain_hash <- row_hash %||% provenance_hash
  risk_plan_json <- provenance$risk_plan_json %||% NULL
  # Byte-identical pairs inherit the already checked digest. Other
  # spellings still need canonical validation and parent comparison.
  out <- if (identical(risk_chain_hash, parent$risk_chain_hash) &&
             identical(risk_plan_json, parent$risk_plan_json)) {
    parent
  } else ledgr_sweep_storage_validate_risk_identity(risk_chain_hash, risk_plan_json)
  if (!is.null(row_hash) && !is.null(provenance_hash) &&
      !identical(as.character(row_hash), as.character(provenance_hash))) {
    rlang::abort(
      "Sweep candidate risk_chain_hash does not match provenance risk_chain_hash.",
      class = c("ledgr_sweep_storage_identity_mismatch", "ledgr_invalid_args")
    )
  }
  out
}

ledgr_sweep_storage_validate_risk_identity <- function(risk_chain_hash, risk_plan_json) {
  if (!ledgr_sweep_storage_scalar_chr(risk_chain_hash) ||
      !grepl("^[0-9a-f]{64}$", risk_chain_hash)) {
    rlang::abort(
      "Saved sweeps require a valid risk_chain_hash.",
      class = c("ledgr_sweep_storage_invalid_identity", "ledgr_invalid_args")
    )
  }
  if (!ledgr_sweep_storage_scalar_chr(risk_plan_json)) {
    rlang::abort(
      "Saved sweeps require non-empty risk_plan_json metadata.",
      class = c("ledgr_sweep_storage_invalid_identity", "ledgr_invalid_args")
    )
  }
  canonical_plan <- as.character(canonical_json(risk_plan_json))
  if (!identical(digest::digest(canonical_plan, algo = "sha256"), as.character(risk_chain_hash))) {
    rlang::abort(
      "Saved sweep risk_chain_hash must match risk_plan_json.",
      class = c("ledgr_sweep_storage_identity_mismatch", "ledgr_invalid_args")
    )
  }
  list(
    risk_chain_hash = as.character(risk_chain_hash),
    risk_plan_json = canonical_plan
  )
}

ledgr_sweep_storage_scalar_chr <- function(x) {
  is.character(x) && length(x) == 1L && !is.na(x) && nzchar(x)
}

ledgr_sweep_storage_chr <- function(x) {
  if (length(x) != 1L || is.na(x)) {
    return(NA_character_)
  }
  as.character(x)
}

ledgr_sweep_storage_num <- function(x) {
  if (length(x) != 1L || is.na(x)) {
    return(NA_real_)
  }
  as.numeric(x)
}

ledgr_sweep_storage_int <- function(x) {
  if (length(x) != 1L || is.na(x)) {
    return(NA_integer_)
  }
  as.integer(x)
}

ledgr_sweep_storage_json_scalar <- function(x, integer = FALSE) {
  if (length(x) != 1L || is.na(x) || (is.numeric(x) && !is.finite(x))) {
    return(NULL)
  }
  if (isTRUE(integer)) {
    return(as.integer(x))
  }
  if (is.numeric(x)) {
    return(as.numeric(x))
  }
  if (is.character(x)) {
    return(as.character(x))
  }
  if (is.logical(x)) {
    return(as.logical(x))
  }
  NULL
}

ledgr_sweep_strategy_evidence <- function(sweep) {
  source <- attr(sweep, "strategy_source", exact = TRUE)
  json <- attr(sweep, "strategy_identity_json", exact = TRUE)
  key <- attr(sweep, "strategy_hash", exact = TRUE)
  evidence <- ledgr_strategy_evidence(source, json, key)
  if (!identical(evidence$capture_method, attr(sweep, "strategy_source_capture_method", exact = TRUE)) ||
      !identical(evidence$identity, attr(sweep, "strategy_identity", exact = TRUE)) ||
      !identical(key, attr(sweep, "execution_assumptions", exact = TRUE)$promotion_identities$strategy_hash)) {
    ledgr_strategy_mismatch()
  }
  list(source = source, json = json)
}
