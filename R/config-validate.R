ledgr_config_named_numeric <- function(x) {
  if (is.null(x)) {
    return(stats::setNames(numeric(), character()))
  }
  if (is.list(x) && !is.data.frame(x)) {
    x <- unlist(x, use.names = TRUE)
  }
  if (!is.numeric(x) || length(x) < 1L) {
    return(stats::setNames(numeric(), character()))
  }
  x_names <- names(x)
  if (is.null(x_names)) {
    return(stats::setNames(numeric(), character()))
  }
  valid <- !is.na(x_names) & nzchar(x_names) & !is.na(x) & is.finite(x)
  as.numeric(x[valid]) |>
    stats::setNames(x_names[valid])
}

validate_ledgr_config <- function(config) {

  if (!is.list(config)) {
    rlang::abort("`config` must be a list.", class = "ledgr_invalid_config")
  }
  ledgr_strategy_state_from_identity(config$strategy_state)
  cfg_get <- function(path) {
    cur <- config
    for (key in path) {
      if (!is.list(cur) || is.null(cur[[key]])) {
        rlang::abort(
          sprintf("Missing required config field: %s", paste(path, collapse = ".")),
          class = "ledgr_invalid_config"
        )
      }
      cur <- cur[[key]]
    }
    cur
  }

  assert_scalar_chr <- function(x, path) {
    if (!is.character(x) || length(x) != 1 || is.na(x) || !nzchar(x)) {
      rlang::abort(
        sprintf("Config field %s must be a non-empty character scalar.", path),
        class = "ledgr_invalid_config"
      )
    }
    invisible(TRUE)
  }

  assert_scalar_num <- function(x, path) {
    if (!is.numeric(x) || length(x) != 1 || is.na(x) || !is.finite(x)) {
      rlang::abort(
        sprintf("Config field %s must be a finite numeric scalar.", path),
        class = "ledgr_invalid_config"
      )
    }
    invisible(TRUE)
  }

  db_path <- cfg_get(c("db_path"))
  assert_scalar_chr(db_path, "db_path")

  seed <- config$engine$seed
  if (!is.null(seed) &&
      (!is.numeric(seed) || length(seed) != 1 || is.na(seed) || !is.finite(seed) || (seed %% 1) != 0)) {
    rlang::abort(
      "Config field engine.seed must be NULL or an integer-like scalar.",
      class = "ledgr_invalid_config"
    )
  }
  if (!is.null(seed)) {
    # A seeded configuration names the pulse-seed rule it runs under. An old
    # or missing rule is refused, with no compatibility path (decision (7)).
    rule <- config$engine$pulse_seed_rule
    current_rule <- is.numeric(rule) && length(rule) == 1L && !is.na(rule) &&
      identical(as.numeric(rule), as.numeric(ledgr_pulse_seed_rule_version))
    if (!isTRUE(current_rule)) {
      rlang::abort(
        sprintf(
          "Config field engine.pulse_seed_rule must be %d for a seeded run; found %s.",
          ledgr_pulse_seed_rule_version,
          if (is.null(rule)) "<missing>" else paste(format(rule), collapse = ", ")
        ),
        class = c("ledgr_seed_rule_mismatch", "ledgr_invalid_config")
      )
    }
  }
  ledgr_public_compiled_accounting_model(config$engine$compiled_accounting_model)

  cfg_get(c("corporate_actions"))
  ledgr_policy_schema_require_current(config)
  ledgr_validate_corporate_action_policy_identity(config$corporate_actions)

  # A config either has no `sizing` field (whole units) or exactly one current
  # quantity-step policy in it; the strict reader refuses anything else
  # (quantity-step.R).
  if ("sizing" %in% names(config)) {
    sizing <- config[["sizing"]]
    if (!is.list(sizing) || !identical(names(sizing), "quantity_step") || is.null(sizing[["quantity_step"]])) {
      rlang::abort(
        "Config field sizing must hold exactly the member quantity_step, with a policy.",
        class = c("ledgr_invalid_quantity_step_policy", "ledgr_invalid_config")
      )
    }
    ledgr_quantity_step_policy(sizing[["quantity_step"]], "Config field sizing.quantity_step")
  }

  if (!is.null(config$availability)) {
    availability <- config$availability
    allowed_families <- c("membership", "sessions", "trading_status", "lifetime")
    if (!is.list(availability) || !isTRUE(availability$active) ||
        !is.character(availability$declared_families) ||
        anyNA(availability$declared_families) ||
        anyDuplicated(availability$declared_families) ||
        !all(availability$declared_families %in% allowed_families) ||
        !"sessions" %in% availability$declared_families ||
        !is.list(availability$valuation_policy) ||
        !identical(availability$provider_version, ledgr_availability_provider_version())) {
      rlang::abort(
        "Config field availability must contain an active, session-backed availability plan.",
        class = "ledgr_invalid_config"
      )
    }
    if (!identical(
      ledgr_valuation_policy_record_version(availability$valuation_policy),
      ledgr_valuation_policy_schema_version
    )) {
      rlang::abort(
        "`valuation_policy` must be created by `ledgr_valuation_stale()`.",
        class = c("ledgr_invalid_valuation_policy", "ledgr_invalid_experiment")
      )
    }
    timing_version <- availability$execution_timing_version
    if (!is.null(timing_version) &&
        (!is.numeric(timing_version) || length(timing_version) != 1L ||
         is.na(timing_version) || !is.finite(timing_version) ||
         timing_version != ledgr_availability_execution_timing_rule_version)) {
      rlang::abort(
        "Config field availability.execution_timing_version must be 2 when recorded.",
        class = "ledgr_invalid_config"
      )
    }
    rule <- availability$universe_rule
    if (!is.null(rule) &&
        (!is.list(rule) ||
         !identical(as.integer(rule$schema_version), ledgr_universe_rule_schema_version) ||
         !identical(rule$type_id, "membership_universe") ||
         !is.character(rule$universe_id) || length(rule$universe_id) != 1L ||
         is.na(rule$universe_id) || !nzchar(rule$universe_id))) {
      rlang::abort(
        "Config field availability.universe_rule must be a membership-universe rule or NULL.",
        class = "ledgr_invalid_config"
      )
    }
    if (identical(config$engine$compiled_accounting_model, "spot_fifo")) {
      rlang::abort(
        "Compiled spot-FIFO execution is not supported for availability-aware experiments.",
        class = c("ledgr_compiled_availability_unsupported", "ledgr_invalid_config")
      )
    }
  }

  tz <- cfg_get(c("engine", "tz"))
  assert_scalar_chr(tz, "engine.tz")
  if (!identical(tz, "UTC")) {
    rlang::abort("Config field engine.tz must be 'UTC'.", class = "ledgr_invalid_config")
  }

  instrument_ids <- cfg_get(c("universe", "instrument_ids"))
  if (!is.character(instrument_ids) || length(instrument_ids) < 1 || any(!nzchar(instrument_ids)) || anyNA(instrument_ids)) {
    rlang::abort(
      "Config field universe.instrument_ids must be a non-empty character vector of non-empty strings.",
      class = "ledgr_invalid_config"
    )
  }

  opening_positions <- ledgr_config_named_numeric(config$opening$positions)
  opening_positions <- opening_positions[opening_positions != 0]
  if (length(opening_positions) > 0L) {
    missing_opening <- setdiff(names(opening_positions), instrument_ids)
    if (length(missing_opening) > 0L) {
      rlang::abort(
        sprintf(
          "Config field opening.positions contains instruments outside universe.instrument_ids: %s.",
          paste(missing_opening, collapse = ", ")
        ),
        class = "ledgr_invalid_config"
      )
    }
  }

  start_ts <- cfg_get(c("backtest", "start_ts_utc"))
  end_ts <- cfg_get(c("backtest", "end_ts_utc"))
  assert_scalar_chr(start_ts, "backtest.start_ts_utc")
  assert_scalar_chr(end_ts, "backtest.end_ts_utc")

  iso8601_utc <- "^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"
  if (!grepl(iso8601_utc, start_ts)) {
    rlang::abort(
      "Config field backtest.start_ts_utc must be an ISO8601 UTC timestamp like 'YYYY-mm-ddTHH:MM:SSZ'.",
      class = "ledgr_invalid_config"
    )
  }
  if (!grepl(iso8601_utc, end_ts)) {
    rlang::abort(
      "Config field backtest.end_ts_utc must be an ISO8601 UTC timestamp like 'YYYY-mm-ddTHH:MM:SSZ'.",
      class = "ledgr_invalid_config"
    )
  }

  start_parsed <- as.POSIXct(start_ts, tz = "UTC")
  end_parsed <- as.POSIXct(end_ts, tz = "UTC")
  if (is.na(start_parsed) || is.na(end_parsed)) {
    rlang::abort(
      "Config fields backtest.start_ts_utc and backtest.end_ts_utc must be parseable timestamps.",
      class = "ledgr_invalid_config"
    )
  }
  if (start_parsed > end_parsed) {
    rlang::abort(
      "Config field backtest.start_ts_utc must be <= backtest.end_ts_utc.",
      class = "ledgr_invalid_config"
    )
  }

  final_execution <- config$backtest$final_execution_ts_utc
  if (!is.null(final_execution)) {
    # A continued carry window may execute after its last decision pulse on
    # either prepared clock; the instant is parsed exactly, never truncated.
    if (!is.character(final_execution) || length(final_execution) != 1L ||
        !grepl(iso8601_utc, final_execution) ||
        !isTRUE(ledgr_history_utc(final_execution) > ledgr_history_utc(end_ts))) {
      rlang::abort(
        paste(
          "Config field backtest.final_execution_ts_utc must be an ISO8601 UTC",
          "instant after backtest.end_ts_utc."
        ),
        class = "ledgr_invalid_config"
      )
    }
  }
  # A carried opening's positions are the nets of its FIFO lots exactly, by
  # the reduction the run's opening book uses (left to right in FIFO order;
  # sum() accumulates in extended precision and can differ). A position the
  # lots do not reproduce would evade the whole close of Cut 44 and leave a
  # live lot at a disposition or a sale to zero (Cut 46, LDG-3339). A
  # duplicated position name, or lots whose book overflows, cannot match.
  carried <- ledgr_opening_carried_normalize(config$opening$carried)
  if (!is.null(carried$lots)) {
    lot_ids <- unique(carried$lots$instrument_id)
    exact <- !anyDuplicated(names(opening_positions)) &&
      setequal(lot_ids, names(opening_positions)) &&
      tryCatch(
        all(ledgr_lot_book_from_opening(lot_ids, lots = carried$lots)$net_by_inst ==
              as.numeric(opening_positions[lot_ids])),
        ledgr_lot_state_invariant = function(e) FALSE
      )
    if (!isTRUE(exact)) {
      rlang::abort(
        "Config field opening.carried.lots must sum to opening.positions.",
        class = "ledgr_invalid_config"
      )
    }
  }
  if (length(setdiff(carried$frozen, instrument_ids)) > 0L) {
    rlang::abort(
      "Config field opening.carried.frozen names instruments outside the universe.",
      class = "ledgr_invalid_config"
    )
  }
  if (!is.null(carried$position_facts) &&
      length(setdiff(carried$position_facts$instrument_id, instrument_ids)) > 0L) {
    rlang::abort(
      "Config field opening.carried.position_facts names instruments outside the universe.",
      class = "ledgr_invalid_config"
    )
  }

  pulse <- cfg_get(c("backtest", "pulse"))
  assert_scalar_chr(pulse, "backtest.pulse")
  if (!identical(pulse, "EOD")) {
    rlang::abort("Config field backtest.pulse must be 'EOD'.", class = "ledgr_invalid_config")
  }

  initial_cash <- cfg_get(c("backtest", "initial_cash"))
  assert_scalar_num(initial_cash, "backtest.initial_cash")
  if (initial_cash < 0) {
    rlang::abort("Config field backtest.initial_cash must be >= 0.", class = c("ledgr_invalid_args", "ledgr_invalid_config"))
  }
  if (initial_cash == 0 && length(opening_positions) == 0L) {
    rlang::abort(
      "Config field backtest.initial_cash may be zero only with opening positions.",
      class = c("ledgr_invalid_args", "ledgr_invalid_config")
    )
  }

  timing_type <- cfg_get(c("timing_model", "type_id"))
  assert_scalar_chr(timing_type, "timing_model.type_id")
  if (!identical(timing_type, "next_open")) {
    rlang::abort("Config field timing_model.type_id must be 'next_open'.", class = "ledgr_invalid_config")
  }
  timing_version <- cfg_get(c("timing_model", "version"))
  assert_scalar_num(timing_version, "timing_model.version")
  if (as.integer(timing_version) != 1L) {
    rlang::abort("Config field timing_model.version must be 1.", class = "ledgr_invalid_config")
  }

  cost_model_hash <- cfg_get(c("cost_model", "cost_model_hash"))
  cost_plan_json <- cfg_get(c("cost_model", "cost_plan_json"))
  assert_scalar_chr(cost_model_hash, "cost_model.cost_model_hash")
  assert_scalar_chr(cost_plan_json, "cost_model.cost_plan_json")
  if (!grepl("^[0-9a-f]{64}$", cost_model_hash)) {
    rlang::abort("Config field cost_model.cost_model_hash must be a 64-character lowercase hex string.", class = "ledgr_invalid_config")
  }
  reconstructed_hash <- tryCatch(
    digest::digest(cost_plan_json, algo = "sha256"),
    error = function(e) NA_character_
  )
  if (!identical(reconstructed_hash, cost_model_hash)) {
    rlang::abort("Config field cost_model.cost_model_hash must match cost_model.cost_plan_json.", class = "ledgr_invalid_config")
  }
  tryCatch(
    ledgr_cost_plan_reconstruct(cost_plan_json),
    error = function(e) {
      rlang::abort("Config field cost_model.cost_plan_json is not a valid ledgr cost plan.", class = "ledgr_invalid_config", parent = e)
    }
  )

  risk_chain_hash <- cfg_get(c("risk_chain", "risk_chain_hash"))
  risk_plan_json <- cfg_get(c("risk_chain", "risk_plan_json"))
  assert_scalar_chr(risk_chain_hash, "risk_chain.risk_chain_hash")
  assert_scalar_chr(risk_plan_json, "risk_chain.risk_plan_json")
  if (!grepl("^[0-9a-f]{64}$", risk_chain_hash)) {
    rlang::abort("Config field risk_chain.risk_chain_hash must be a 64-character lowercase hex string.", class = "ledgr_invalid_config")
  }
  reconstructed_risk_hash <- tryCatch(
    digest::digest(risk_plan_json, algo = "sha256"),
    error = function(e) NA_character_
  )
  if (!identical(reconstructed_risk_hash, risk_chain_hash)) {
    rlang::abort("Config field risk_chain.risk_chain_hash must match risk_chain.risk_plan_json.", class = "ledgr_invalid_config")
  }
  tryCatch(
    ledgr_risk_plan_reconstruct(risk_plan_json),
    error = function(e) {
      rlang::abort("Config field risk_chain.risk_plan_json is not a valid ledgr risk plan.", class = "ledgr_invalid_config", parent = e)
    }
  )

  strategy_id <- cfg_get(c("strategy", "id"))
  assert_scalar_chr(strategy_id, "strategy.id")
  if (!is.null(config$strategy_schedule)) {
    ledgr_schedule_validate(config$strategy_schedule)
    if (!isTRUE(config$availability$active)) {
      ledgr_schedule_abort(
        "A strategy schedule requires an availability-aware config with declared sessions.",
        "ledgr_schedule_sessions_required"
      )
    }
  }
  if (!is.null(config$strategy$params$call_signature)) {
    assert_scalar_chr(config$strategy$params$call_signature, "strategy.params.call_signature")
    if (!config$strategy$params$call_signature %in% c("ctx", "ctx_params")) {
      rlang::abort(
        "Config field strategy.params.call_signature must be 'ctx' or 'ctx_params'.",
        class = "ledgr_invalid_config"
      )
    }
  }
  if (!is.null(config$strategy_params) && (!is.list(config$strategy_params) || is.data.frame(config$strategy_params))) {
    rlang::abort("Config field strategy_params must be a list.", class = "ledgr_invalid_config")
  }
  if (!is.null(config$strategy_params_json)) {
    assert_scalar_chr(config$strategy_params_json, "strategy_params_json")
  }
  if (!is.null(config$strategy_params_hash)) {
    assert_scalar_chr(config$strategy_params_hash, "strategy_params_hash")
  }
  if (!is.null(config$feature_params) && (!is.list(config$feature_params) || is.data.frame(config$feature_params))) {
    rlang::abort("Config field feature_params must be a list.", class = "ledgr_invalid_config")
  }
  if (!is.null(config$feature_params_json)) {
    assert_scalar_chr(config$feature_params_json, "feature_params_json")
  }
  if (!is.null(config$feature_params_hash)) {
    assert_scalar_chr(config$feature_params_hash, "feature_params_hash")
  }
  if (!is.null(config$alias_map_json) && !is.na(config$alias_map_json)) {
    assert_scalar_chr(config$alias_map_json, "alias_map_json")
  }
  if (!is.null(config$alias_map_hash) && !is.na(config$alias_map_hash)) {
    assert_scalar_chr(config$alias_map_hash, "alias_map_hash")
  }
  if (!is.null(config$alias_map_version) && !is.na(config$alias_map_version)) {
    if (!is.numeric(config$alias_map_version) || length(config$alias_map_version) != 1L ||
        is.na(config$alias_map_version) || !is.finite(config$alias_map_version) ||
        config$alias_map_version %% 1 != 0) {
      rlang::abort("Config field alias_map_version must be an integer scalar.", class = "ledgr_invalid_config")
    }
  }
  if (!is.null(config$alias_map_order) && (!is.character(config$alias_map_order) || anyNA(config$alias_map_order))) {
    rlang::abort("Config field alias_map_order must be a character vector.", class = "ledgr_invalid_config")
  }

  # Modern execution is sealed-snapshot-only. Raw data first enters through
  # `ledgr_snapshot_from_df()`; low-level raw `bars` configs fail before fold
  # entry.
  if (is.null(config$data) || !is.list(config$data)) {
    rlang::abort(
      "Config field data must specify sealed snapshot data (`data.source = 'snapshot'` and `data.snapshot_id`).",
      class = "ledgr_snapshot_required"
    )
  }

  data <- config[["data"]]
  data_source <- data[["source"]]
  snapshot_id <- data[["snapshot_id"]]

  assert_scalar_chr(data_source, "data.source")
  if (!identical(data_source, "snapshot")) {
    rlang::abort("Config field data.source must be 'snapshot'.", class = "ledgr_snapshot_required")
  }

  assert_scalar_chr(snapshot_id, "data.snapshot_id")

  price_basis <- ledgr_price_basis_normalize(config$data$price_basis)
  if (identical(price_basis, "distribution_adjusted")) {
    rlang::abort(
      "Config field data.price_basis cannot be distribution_adjusted for execution.",
      class = c(
        "ledgr_distribution_adjusted_bars_unsupported",
        "ledgr_invalid_config"
      )
    )
  }

  if (!is.null(config$data$snapshot_db_path)) {
    assert_scalar_chr(config$data$snapshot_db_path, "data.snapshot_db_path")
  }

  identity_rule <- config[["identity_rule_version"]]
  if (!is.integer(identity_rule) || length(identity_rule) != 1L ||
      is.na(identity_rule) ||
      !identical(identity_rule, ledgr_identity_rule_version)) {
    rlang::abort(
      sprintf(
        "Config field identity_rule_version must be the integer %dL.",
        ledgr_identity_rule_version
      ),
      class = "ledgr_invalid_config"
    )
  }
  # The identity rule has no mode or checkpoint field (LR-12, LR-20): a config
  # carrying one is not a current-rule config, and is refused, not trimmed.
  if (is.list(config$engine)) {
    stale <- intersect(names(config$engine), ledgr_retired_control_keys)
    if (length(stale) > 0L) {
      rlang::abort(
        sprintf(
          "Config field engine.%s is retired; a current identity rule %d config does not carry it.",
          stale[[1L]],
          ledgr_identity_rule_version
        ),
        class = "ledgr_invalid_config"
      )
    }
    if (is.list(config$engine$control)) {
      ledgr_refuse_retired_controls(names(config$engine$control), "in config field engine.control")
    }
  }
  assert_scalar_chr(data[["snapshot_hash"]], "data.snapshot_hash")

  ledgr_history_identity_require_current(config$history)

  if (!is.null(config$features) && is.list(config$features) && isTRUE(config$features$enabled)) {
    defs <- config$features$defs
    if (is.null(defs) || !is.list(defs) || length(defs) < 1) {
      rlang::abort("Config field features.defs must be a non-empty list when features.enabled is TRUE.", class = "ledgr_invalid_config")
    }
    ids <- vapply(defs, function(d) {
      if (!is.list(d)) {
        return(NA_character_)
      }
      id <- d$id
      if (is.null(id)) id <- d$name
      if (is.null(id) || !is.character(id) || length(id) != 1L) NA_character_ else id
    }, character(1))
    if (anyNA(ids) || any(!nzchar(ids))) {
      rlang::abort("Each feature def must include `id` (or `name`) as a non-empty string.", class = "ledgr_invalid_config")
    }
    ledgr_abort_duplicate_feature_ids(ids)
  }

  invisible(TRUE)
}

ledgr_validate_config <- function(config) {
  validate_ledgr_config(config)
  invisible(TRUE)
}

ledgr_policy_schema_require_current <- function(config, run_id = NULL) {
  identity <- config$corporate_actions
  corporate_schema <- if (is.list(identity)) {
    identity$policy_schema_version
  } else {
    NULL
  }
  if (!identical(
    corporate_schema,
    ledgr_corporate_action_policy_schema_version
  )) {
    subject <- if (is.null(run_id)) "Config" else sprintf("Run '%s'", run_id)
    rlang::abort(
      sprintf("%s must use corporate-action policy schema 2.", subject),
      class = c("ledgr_policy_schema_mismatch", "ledgr_invalid_config")
    )
  }
  valuation <- if (is.list(config$availability)) {
    config$availability$valuation_policy
  } else {
    NULL
  }
  if (!is.null(valuation) &&
      (!is.list(valuation) ||
       !identical(
         valuation$schema_version,
         ledgr_valuation_policy_schema_version
       ))) {
    subject <- if (is.null(run_id)) "Config" else sprintf("Run '%s'", run_id)
    rlang::abort(
      sprintf("%s must use valuation policy schema 2.", subject),
      class = c("ledgr_policy_schema_mismatch", "ledgr_invalid_config")
    )
  }
  invisible(TRUE)
}
