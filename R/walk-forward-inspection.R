#' Inspect a persisted walk-forward session
#'
#' These helpers reopen compact walk-forward evidence from the experiment store
#' without recomputing, rerunning, or mutating stored artifacts.
#'
#' @param snapshot A sealed `ledgr_snapshot` locating the experiment store.
#' @param session_id Walk-forward session identifier.
#' @return `ledgr_walk_forward_open()` returns a
#'   `ledgr_walk_forward_results` list. Reopened sessions do not rehydrate live
#'   backtest objects in `test_runs`; that field contains linked test `run_id`
#'   strings. The reopened object includes the same programmatic `degradation`
#'   table fields used by print. `ledgr_walk_forward_scores()` and
#'   `ledgr_walk_forward_folds()` return tibbles. Score rows derive
#'   `stop_reason`, `affected_instrument_ids`, and the valuation flags
#'   (`valuation_state`, `frozen_instrument_sessions`,
#'   `max_frozen_equity_weight`, `frozen_at_end_value`,
#'   `assumed_terminal_outcomes`) from `completion_json`, and print reports
#'   attempted, done, incomplete, and failed counts per window.
#' @examples
#' bars <- ledgr_sim_bars(n_instruments = 2, n_days = 60, seed = 1)
#' snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
#' strategy <- function(ctx, params) {
#'   targets <- ctx$flat()
#'   targets[] <- params$qty
#'   targets
#' }
#' exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
#' grid <- data.frame(qty = c(1, 2))
#' folds <- ledgr_folds_rolling(
#'   start = min(bars$ts_utc),
#'   end = max(bars$ts_utc),
#'   train_window = "5 weeks",
#'   test_window = "3 weeks",
#'   step = "3 weeks"
#' )
#' wf <- ledgr_walk_forward(
#'   exp,
#'   grid = grid,
#'   folds = folds,
#'   selection_rule = ledgr_rule_argmax("sharpe_ratio"),
#'   seed = 1L
#' )
#'
#' reopened <- ledgr_walk_forward_open(snapshot, wf$session_id)
#' reopened$status
#' ledgr_walk_forward_scores(snapshot, wf$session_id)
#' ledgr_walk_forward_folds(snapshot, wf$session_id)
#'
#' ledgr_snapshot_close(snapshot)
#' @export
ledgr_walk_forward_open <- function(snapshot, session_id) {
  data <- ledgr_walk_forward_read_session(snapshot, session_id)
  selected <- ledgr_walk_forward_selected_from_rows(data$folds, data$scores, data$meta$selection_metric %||% NULL)
  out <- structure(
    list(
      session_id = data$session$session_id[[1]],
      status = data$status,
      opening_state_policy = data$session$opening_state_policy[[1]],
      no_selection = data$meta$no_selection,
      cold_start_distorted = isTRUE(data$meta$cold_start_distorted),
      folds = data$folds,
      scores = data$scores,
      degradation = ledgr_walk_forward_degradation_table(
        folds = data$folds,
        scores = data$scores,
        selection_metric = data$meta$selection_metric %||% NULL,
        cold_start_distorted = isTRUE(data$meta$cold_start_distorted)
      ),
      selected = selected,
      test_runs = as.list(as.character(data$folds$test_run_id[
        !is.na(data$folds$test_run_id) &
          nzchar(as.character(data$folds$test_run_id)) &
          as.character(data$folds$status) %in% c("DONE", "PARTIAL")
      ]))
    ),
    class = c("ledgr_walk_forward_results", "list")
  )
  # Opening passed the store gate, so the session was written under the
  # current pulse-seed rule constant.
  attr(out, "candidate_seed_contract") <- data$meta$candidate_seed_contract
  attr(out, "pulse_seed_contract") <- data$meta$pulse_seed_contract
  ledgr_walk_forward_attach_locator(out, snapshot, data$session$snapshot_hash[[1]])
}

#' @rdname ledgr_walk_forward_open
#' @export
ledgr_walk_forward_scores <- function(snapshot, session_id) {
  ledgr_walk_forward_read_session(snapshot, session_id)$scores
}

#' @rdname ledgr_walk_forward_open
#' @export
ledgr_walk_forward_folds <- function(snapshot, session_id) {
  ledgr_walk_forward_read_session(snapshot, session_id)$folds
}

#' @rdname ledgr_candidate
#' @export
ledgr_candidate.ledgr_walk_forward_results <- function(results,
                                                       fold_seq,
                                                       selection_rationale = NULL,
                                                       snapshot = NULL,
                                                       ...) {
  ledgr_rng_force_args()
  fold_seq_missing <- missing(fold_seq)
  ledgr_rng_preserve_caller(ledgr_candidate_walk_forward_impl(
    results = results,
    fold_seq = fold_seq,
    fold_seq_missing = fold_seq_missing,
    selection_rationale = selection_rationale,
    snapshot = snapshot,
    ...
  ))
}

ledgr_candidate_walk_forward_impl <- function(results,
                                              fold_seq,
                                              fold_seq_missing,
                                              selection_rationale,
                                              snapshot,
                                              ...) {
  dots <- list(...)
  if (length(dots) > 0L) {
    rlang::abort("Unused argument(s) supplied to `ledgr_candidate()`.", class = "ledgr_invalid_args")
  }
  if (isTRUE(fold_seq_missing)) {
    rlang::abort("`fold_seq` is required.", class = "ledgr_invalid_args")
  }
  release <- if (is.null(snapshot)) {
    ledgr_store_hold(ledgr_walk_forward_locator(results)$db_path)
  } else {
    ledgr_snapshot_hold(snapshot)
  }
  on.exit(release(), add = TRUE)
  resolved <- ledgr_walk_forward_resolve_candidate_snapshot(results, snapshot)
  if (isTRUE(resolved$close)) {
    on.exit(ledgr_snapshot_close(resolved$snapshot), add = TRUE)
  }
  ledgr_walk_forward_candidate_from_snapshot(
    snapshot = resolved$snapshot,
    session_id = results$session_id,
    fold_seq = fold_seq,
    selection_rationale = selection_rationale,
    candidate_seed_contract = attr(results, "candidate_seed_contract", exact = TRUE),
    pulse_seed_contract = attr(results, "pulse_seed_contract", exact = TRUE)
  )
}

ledgr_walk_forward_candidate_from_snapshot <- function(snapshot,
                                                       session_id,
                                                       fold_seq,
                                                       selection_rationale = NULL,
                                                       candidate_seed_contract = NULL,
                                                       pulse_seed_contract = NULL) {
  data <- ledgr_walk_forward_read_session(snapshot, session_id, extract = fold_seq)
  if (!identical(candidate_seed_contract, data$meta$candidate_seed_contract) ||
      !identical(pulse_seed_contract, data$meta$pulse_seed_contract)) {
    rlang::abort("Walk-forward result seed rules disagree with the session.", class = "ledgr_seed_rule_mismatch")
  }
  rationale <- ledgr_walk_forward_selection_rationale(selection_rationale)
  fold_seq <- ledgr_walk_forward_resolve_extract_fold(data$folds, fold_seq, rationale)
  fold <- data$folds[data$folds$fold_seq == fold_seq, , drop = FALSE]
  if (nrow(fold) != 1L ||
      !identical(as.character(fold$status[[1]]), "DONE") ||
      ledgr_walk_forward_is_missing_text(fold$selected_candidate_key[[1]]) ||
      ledgr_walk_forward_is_missing_text(fold$test_run_id[[1]])) {
    rlang::abort(
      sprintf("Walk-forward fold %s does not contain a completed selected candidate.", fold_seq),
      class = "ledgr_walk_forward_candidate_not_found"
    )
  }

  train_rows <- data$scores[
    data$scores$fold_seq == fold_seq &
      data$scores$window == "train" &
      data$scores$candidate_key == fold$selected_candidate_key[[1]],
    ,
    drop = FALSE
  ]
  test_rows <- data$scores[
    data$scores$fold_seq == fold_seq &
      data$scores$window == "test",
    ,
    drop = FALSE
  ]
  run <- data$linked_run
  cfg <- run$config
  cost_identity <- ledgr_walk_forward_config_cost_identity(cfg)
  risk_identity <- ledgr_walk_forward_config_risk_identity(cfg)

  selection_metric <- data$meta$selection_metric %||% NULL
  selection_source <- ledgr_walk_forward_fold_source(fold)
  source_fold_seq <- as.integer(fold_seq)
  if (identical(selection_source, "previous")) {
    earlier <- data$folds$fold_seq < fold_seq
    sources <- if ("selection_source" %in% names(data$folds)) data$folds$selection_source else rep("train", nrow(data$folds))
    trained <- data$folds$fold_seq[earlier & as.character(sources) %in% "train"]
    source_fold_seq <- if (length(trained)) as.integer(max(trained)) else NA_integer_
  }
  train_metric <- if (identical(selection_source, "previous")) {
    NA_real_
  } else {
    ledgr_walk_forward_metric_value(train_rows, selection_metric)
  }
  test_metric <- ledgr_walk_forward_metric_value(test_rows, selection_metric)
  test_metrics <- ledgr_walk_forward_metric_values(test_rows)
  train_metrics <- ledgr_walk_forward_metric_values(train_rows)
  test_seed <- as.integer(cfg$engine$seed %||% NA_integer_)

  candidate_id <- as.character(train_rows$candidate_label[[1]])
  if (ledgr_walk_forward_is_missing_text(candidate_id)) {
    candidate_id <- sprintf("fold_%s_candidate", fold_seq)
  }
  strategy_hash <- ledgr_walk_forward_config_strategy_hash(cfg)
  feature_fingerprints <- ledgr_walk_forward_config_feature_fingerprints(cfg)
  provenance <- list(
    provenance_version = paste0(
      "ledgr_walk_forward_candidate_",
      ledgr_walk_forward_candidate_schema_version
    ),
    snapshot_hash = data$session$snapshot_hash[[1]],
    strategy_hash = strategy_hash,
    strategy_identity = run$strategy_identity,
    feature_set_hash = train_rows$feature_set_hash[[1]],
    alias_map_hash = train_rows$alias_map_hash[[1]],
    alias_map_version = cfg$alias_map_version %||% NA_integer_,
    cost_model_hash = cost_identity$cost_model_hash,
    cost_plan_json = cost_identity$cost_plan_json,
    risk_chain_hash = risk_identity$risk_chain_hash,
    risk_plan_json = risk_identity$risk_plan_json,
    master_seed = as.integer(data$session$master_seed[[1]]),
    params_hash = cfg$strategy_params_hash,
    feature_params_hash = cfg$feature_params_hash,
    candidate_seed_contract = data$meta$candidate_seed_contract,
    evaluation_scope = "walk_forward",
    walk_forward = list(
      session_id = data$session$session_id[[1]],
      fold_id = fold$fold_id[[1]],
      fold_seq = fold_seq,
      train_candidate_key = fold$selected_candidate_key[[1]],
      test_candidate_key = test_rows$candidate_key[[1]],
      test_run_id = fold$test_run_id[[1]],
      selection_metric = selection_metric,
      selected_train_metric_value = train_metric,
      selected_test_metric_value = test_metric,
      selection_rationale = rationale,
      selection_source = selection_source,
      selection_source_fold_seq = source_fold_seq
    )
  )
  # Copied from the results object, never re-derived from the constant, so a
  # results object without the current marker yields a candidate without it.
  provenance$pulse_seed_contract <- pulse_seed_contract
  schedule <- cfg$strategy_schedule %||% NULL
  schedule_identity <- ledgr_strategy_schedule_identity(
    schedule,
    cfg$params
  )
  if (!is.null(schedule_identity)) provenance <- c(provenance, schedule_identity)
  # The linked test run's recorded quantity steps, read strictly; absent for
  # whole units (quantity-step.R).
  quantity_step <- ledgr_quantity_step_recorded(
    cfg[["sizing"]],
    "The linked walk-forward run's quantity-step policy"
  )
  if (!is.null(quantity_step)) provenance$quantity_step <- quantity_step

  candidate_row <- tibble::tibble(
    candidate_id = candidate_id,
    candidate_row = as.integer(fold_seq),
    status = "DONE",
    final_equity = as.numeric(test_metrics$final_equity %||% NA_real_),
    total_return = as.numeric(test_metrics$total_return %||% NA_real_),
    annualized_return = as.numeric(test_metrics$annualized_return %||% NA_real_),
    volatility = as.numeric(test_metrics$volatility %||% NA_real_),
    sharpe_ratio = as.numeric(test_metrics$sharpe_ratio %||% NA_real_),
    max_drawdown = as.numeric(test_metrics$max_drawdown %||% NA_real_),
    n_trades = as.integer(test_rows$n_trades[[1]] %||% NA_integer_),
    win_rate = as.numeric(test_metrics$win_rate %||% NA_real_),
    avg_trade = as.numeric(test_metrics$avg_trade %||% NA_real_),
    time_in_market = as.numeric(test_metrics$time_in_market %||% NA_real_),
    execution_seed = as.integer(test_seed),
    params = list(cfg$params),
    feature_params = list(cfg$feature_params),
    warnings = list(character()),
    feature_fingerprints = list(feature_fingerprints),
    risk_chain_hash = risk_identity$risk_chain_hash,
    provenance = list(provenance)
  )
  attr(candidate_row, "sweep_id") <- data$session$session_id[[1]]
  attr(candidate_row, "snapshot_id") <- ledgr_run_store_snapshot_id(snapshot)
  attr(candidate_row, "snapshot_hash") <- data$session$snapshot_hash[[1]]
  attr(candidate_row, "scoring_range") <- list(
    start = fold$train_scoring_start_utc[[1]],
    end = fold$train_end_utc[[1]]
  )
  attr(candidate_row, "universe") <- cfg$universe$instrument_ids %||% character()
  attr(candidate_row, "master_seed") <- as.integer(data$session$master_seed[[1]])
  attr(candidate_row, "candidate_seed_contract") <- data$meta$candidate_seed_contract
  attr(candidate_row, "strategy_identity") <- run$strategy_identity
  attr(candidate_row, "pulse_seed_contract") <- pulse_seed_contract
  attr(candidate_row, "evaluation_scope") <- "walk_forward"
  attr(candidate_row, "strategy_hash") <- strategy_hash
  if (!is.null(schedule)) {
    attr(candidate_row, "strategy_schedule") <- schedule
    attr(candidate_row, "strategy_schedule_hash") <- schedule_identity$schedule_hash
  }
  attr(candidate_row, "feature_union") <- feature_fingerprints
  attr(candidate_row, "feature_union_hash") <- cfg$features$feature_set_hash %||% train_rows$feature_set_hash[[1]]
  attr(candidate_row, "feature_engine_version") <- ledgr_feature_engine_version()
  attr(candidate_row, "metric_context_hash") <- data$session$metric_context_hash[[1]]
  attr(candidate_row, "metric_context_version") <- as.integer(run$metric_context_version %||% NA_integer_)
  attr(candidate_row, "cost_model_hash") <- cost_identity$cost_model_hash
  attr(candidate_row, "cost_plan_json") <- cost_identity$cost_plan_json
  attr(candidate_row, "risk_chain_hash") <- risk_identity$risk_chain_hash
  attr(candidate_row, "risk_plan_json") <- risk_identity$risk_plan_json
  attr(candidate_row, "walk_forward_train_metrics") <- train_metrics
  attr(candidate_row, "walk_forward_test_metrics") <- test_metrics
  class(candidate_row) <- c("ledgr_sweep_results", class(candidate_row))

  ledgr_candidate(candidate_row, which = 1L)
}

ledgr_walk_forward_attach_locator <- function(results, snapshot, snapshot_hash = NULL) {
  ledgr_walk_forward_validate_snapshot(snapshot)
  if (is.null(snapshot_hash)) {
    snapshot_hash <- ledgr_precompute_snapshot_meta(snapshot)$snapshot_hash
  }
  attr(results, "db_path") <- as.character(ledgr_run_store_snapshot_path(snapshot))
  attr(results, "snapshot_id") <- as.character(ledgr_run_store_snapshot_id(snapshot))
  attr(results, "snapshot_hash") <- as.character(snapshot_hash)
  results
}

ledgr_walk_forward_locator <- function(results) {
  out <- list(
    db_path = attr(results, "db_path", exact = TRUE),
    snapshot_id = attr(results, "snapshot_id", exact = TRUE),
    snapshot_hash = attr(results, "snapshot_hash", exact = TRUE)
  )
  bad <- names(out)[!vapply(out, ledgr_walk_forward_is_non_empty_scalar, logical(1))]
  if (length(bad) > 0L) {
    rlang::abort(
      sprintf("Walk-forward result locator is missing required field(s): %s.", paste(bad, collapse = ", ")),
      class = "ledgr_walk_forward_invalid_session"
    )
  }
  lapply(out, as.character)
}

ledgr_walk_forward_is_non_empty_scalar <- function(x) {
  is.character(x) && length(x) == 1L && !is.na(x) && nzchar(x)
}

ledgr_walk_forward_resolve_candidate_snapshot <- function(results, snapshot = NULL) {
  locator <- ledgr_walk_forward_locator(results)
  if (!is.null(snapshot)) {
    ledgr_walk_forward_validate_snapshot(snapshot)
    override_id <- ledgr_run_store_snapshot_id(snapshot)
    override_hash <- ledgr_precompute_snapshot_meta(snapshot)$snapshot_hash
    if (!identical(as.character(override_id), locator$snapshot_id) ||
        !identical(as.character(override_hash), locator$snapshot_hash)) {
      rlang::abort(
        "Walk-forward snapshot override does not match the result locator.",
        class = "ledgr_walk_forward_snapshot_override_mismatch"
      )
    }
    return(list(snapshot = snapshot, close = FALSE))
  }
  snapshot <- ledgr_snapshot_open(locator$db_path, locator$snapshot_id, verify = FALSE)
  tryCatch(
    ledgr_walk_forward_verify_snapshot_hash(snapshot, locator$snapshot_hash),
    error = function(cnd) {
      ledgr_snapshot_close(snapshot)
      stop(cnd)
    }
  )
  list(snapshot = snapshot, close = TRUE)
}

ledgr_walk_forward_read_session <- function(snapshot, session_id, extract = NULL) {
  ledgr_walk_forward_validate_snapshot(snapshot)
  release <- ledgr_snapshot_hold(snapshot)
  on.exit(release(), add = TRUE)
  if (!is.character(session_id) || length(session_id) != 1L || is.na(session_id) || !nzchar(session_id)) {
    rlang::abort("`session_id` must be a non-empty character scalar.", class = "ledgr_invalid_args")
  }
  opened <- ledgr_run_store_open(ledgr_run_store_snapshot_path(snapshot))
  on.exit(ledgr_run_store_close(opened), add = TRUE)

  session <- DBI::dbGetQuery(
    opened$con,
    ledgr_sql(opened$con, "SELECT * FROM {run}walk_forward_sessions WHERE session_id = ?"),
    params = list(session_id)
  )
  if (nrow(session) != 1L) {
    rlang::abort(sprintf("Walk-forward session not found: %s", session_id), class = "ledgr_walk_forward_session_not_found")
  }
  ledgr_walk_forward_verify_snapshot_hash(snapshot, session$snapshot_hash[[1]])
  meta <- ledgr_walk_forward_parse_session_meta(session$meta_json[[1]])
  folds <- tibble::as_tibble(DBI::dbGetQuery(
    opened$con,
    ledgr_sql(opened$con, "SELECT * FROM {run}walk_forward_folds WHERE session_id = ? ORDER BY fold_seq"),
    params = list(session_id)
  ))
  scores <- tibble::as_tibble(DBI::dbGetQuery(
    opened$con,
    ledgr_sql(opened$con, "SELECT * FROM {run}walk_forward_scores WHERE session_id = ? ORDER BY fold_seq, \"window\", candidate_key, metric_name"),
    params = list(session_id)
  ))
  if (!all(scores$window %in% c("train", "test"))) ledgr_walk_forward_invalid_evidence()
  # Scores repeat each candidate over metrics. Verify the distinct draw
  # coordinates once, including rows that were never selected.
  if (nrow(scores)) {
    missing <- is.na(scores$feature_set_hash)
    if (any(missing & (scores$status != "FAILED" | is.na(scores$error_class) |
                       is.na(scores$error_msg) | scores$window != "train"))) {
      rlang::abort("Missing resolved feature identity.", class = "ledgr_walk_forward_invalid_session")
    }
    draws <- unique(scores[c("fold_seq", "window", "params_hash", "feature_params_hash", "execution_seed")])
    expected <- vapply(seq_len(nrow(draws)), function(i) {
      ledgr_walk_forward_execution_seed(session$master_seed, draws$fold_seq[[i]], draws$window[[i]],
                                        draws$params_hash[[i]], draws$feature_params_hash[[i]])
    }, 0L)
    if (!identical(draws$execution_seed, expected)) ledgr_seed_mismatch()
  }
  run <- ledgr_walk_forward_verify_linked_runs(opened$con, snapshot, session, folds, scores, extract)
  scores <- ledgr_add_completion_columns(scores)
  list(
    linked_run = run,
    session = tibble::as_tibble(session),
    folds = folds,
    scores = scores,
    meta = meta,
    status = as.character(meta$status %||% NA_character_)
  )
}

ledgr_walk_forward_validate_snapshot <- function(snapshot) {
  if (!inherits(snapshot, "ledgr_snapshot")) {
    rlang::abort("`snapshot` must be a ledgr_snapshot object.", class = "ledgr_invalid_args")
  }
}

ledgr_walk_forward_verify_snapshot_hash <- function(snapshot, expected_hash) {
  meta <- ledgr_precompute_snapshot_meta(snapshot)
  if (!identical(meta$snapshot_hash, as.character(expected_hash))) {
    rlang::abort(
      "Walk-forward session snapshot hash does not match `snapshot`.",
      class = "ledgr_walk_forward_snapshot_hash_mismatch"
    )
  }
}

ledgr_walk_forward_parse_session_meta <- function(meta_json) {
  if (!is.character(meta_json) || length(meta_json) != 1L || is.na(meta_json) || !nzchar(meta_json)) {
    rlang::abort("Walk-forward session meta_json is missing.", class = "ledgr_walk_forward_invalid_session")
  }
  meta <- tryCatch(
    ledgr_json_read_nested(meta_json),
    error = function(e) {
      rlang::abort("Walk-forward session meta_json is invalid.", class = "ledgr_walk_forward_invalid_session", parent = e)
    }
  )
  if (!identical(meta[["walk_forward_schema_version"]], ledgr_walk_forward_schema_version)) {
    rlang::abort("Walk-forward session schema version is not supported.", class = "ledgr_walk_forward_invalid_session")
  }
  candidate_schema_version <- meta[["candidate_schema_version"]]
  if (!identical(candidate_schema_version, ledgr_walk_forward_candidate_schema_version)) {
    rlang::abort(
      sprintf(
        "Walk-forward candidate schema version %s is not current; required %s.",
        candidate_schema_version %||% "<missing>",
        ledgr_walk_forward_candidate_schema_version
      ),
      class = "ledgr_walk_forward_invalid_session"
    )
  }
  if (!identical(meta[["identity_rule_version"]], ledgr_identity_rule_version)) {
    rlang::abort(
      "Walk-forward session identity rule is not supported.",
      class = "ledgr_walk_forward_invalid_session"
    )
  }
  if (!ledgr_strategy_scalar(meta$strategy_hash) || !grepl("^[0-9a-f]{64}$", meta$strategy_hash) ||
      !identical(meta$candidate_seed_contract, ledgr_candidate_seed_contract()) ||
      !identical(meta$pulse_seed_contract, ledgr_seed_contract_current())) {
    rlang::abort("Missing or stale walk-forward strategy or seed evidence.",
                 class = "ledgr_walk_forward_invalid_session")
  }
  if (is.null(meta$no_selection)) meta$no_selection <- "fail"
  meta
}

# The selection source of one fold row; folds from a store without the
# column were selected in training.
ledgr_walk_forward_fold_source <- function(fold) {
  if (!"selection_source" %in% names(fold)) return("train")
  source <- as.character(fold$selection_source[[1L]])
  if (is.na(source)) NA_character_ else source
}

ledgr_walk_forward_read_run_config <- function(con, snapshot, run_id) {
  row <- DBI::dbGetQuery(
    con,
    paste(
      "SELECT r.run_id, r.status, r.config_json, p.strategy_params_hash, r.metric_context_hash, r.metric_context_version,",
      "r.snapshot_id, r.snapshot_hash, r.snapshot_source, r.snapshot_locator,",
      "p.strategy_type, p.strategy_source, p.strategy_source_hash, p.strategy_identity_json,",
      ledgr_sql(con, "p.strategy_source_capture_method, p.reproducibility_level FROM {run}runs r"),
      ledgr_sql(con, "LEFT JOIN {run}run_provenance p ON p.run_id = r.run_id"),
      "WHERE r.run_id = ? AND r.snapshot_id = ?"
    ),
    params = list(run_id, ledgr_run_store_snapshot_id(snapshot))
  )
  if (nrow(row) != 1L) {
    rlang::abort(sprintf("Linked walk-forward run not found: %s", run_id),
                 class = c("ledgr_walk_forward_evidence_invalid", "ledgr_walk_forward_invalid_session"))
  }
  if (!as.character(row$status[[1]]) %in% c("DONE", "INCOMPLETE")) {
    rlang::abort(sprintf("Linked walk-forward run '%s' is not terminal.", run_id),
                 class = c("ledgr_walk_forward_evidence_invalid", "ledgr_walk_forward_invalid_session"))
  }
  cfg <- tryCatch(
    ledgr_json_read_config(row$config_json[[1]]),
    error = function(e) {
      rlang::abort(sprintf("Linked walk-forward run '%s' has invalid config_json.", run_id), class = "ledgr_walk_forward_invalid_session", parent = e)
    }
  )
  record <- ledgr_recorded_source(row, cfg)
  # Session test runs are committed by ledgr_run_window in the session
  # file. A changed link cannot redirect inspection to an external store.
  if (record$kind != "embedded") ledgr_snapshot_mismatch()
  ledgr_check_embedded_header(con, record)
  cfg <- ledgr_run_parameters(con, run_id, cfg)
  if (!identical(row$strategy_params_hash[[1L]], cfg$strategy_params_hash)) ledgr_strategy_mismatch()
  cfg$db_path <- ledgr_store_path(con)
  cfg$data$snapshot_db_path <- cfg$db_path
  if (is.list(cfg$alias_map_order) && length(cfg$alias_map_order) == 0L) {
    cfg$alias_map_order <- character()
  }
  class(cfg) <- unique(c("ledgr_config", class(cfg)))
  tryCatch(
    validate_ledgr_config(cfg),
    error = function(e) {
      rlang::abort(sprintf("Linked walk-forward run '%s' has invalid config_json.", run_id), class = "ledgr_walk_forward_invalid_session", parent = e)
    }
  )
  evidence <- ledgr_strategy_run_evidence(row, cfg)
  list(
    strategy_identity = evidence$identity,
    run_id = row$run_id[[1]],
    status = row$status[[1]],
    config = cfg,
    metric_context_hash = row$metric_context_hash[[1]],
    metric_context_version = as.integer(row$metric_context_version[[1]])
  )
}

ledgr_walk_forward_invalid_evidence <- function() {
  rlang::abort("Walk-forward selection, test scores and linked run do not agree.",
               class = c("ledgr_walk_forward_evidence_invalid", "ledgr_walk_forward_invalid_session"))
}

ledgr_walk_forward_verify_linked_runs <- function(con, snapshot, session, folds, scores, extract) {
  invalid <- ledgr_walk_forward_invalid_evidence
  # Collapse repeated metric rows once. Each test must identify one evaluation,
  # including when the run committed but subsequent scoring failed.
  at <- match(scores$fold_seq, folds$fold_seq)
  if (anyNA(at) || anyDuplicated(folds$fold_seq) ||
      !identical(scores$fold_id, folds$fold_id[at]) ||
      anyDuplicated(scores[c("fold_seq", "window", "candidate_key", "metric_name")])) invalid()
  testing <- scores$window == "test"
  selected <- !testing & scores$candidate_key == folds$selected_candidate_key[at]
  finished <- folds$status %in% c("DONE", "PARTIAL")
  required <- finished & folds$selection_source %in% c("train", "previous")
  if (any(finished & !required & (!folds$selection_source %in% "none" |
                                 !is.na(folds$test_run_id) | !is.na(folds$selected_candidate_key)))) invalid()
  test <- unique(scores[testing, c("fold_seq", "candidate_key", "candidate_label",
                                  "params_hash", "feature_params_hash", "execution_seed")])
  pos <- match(test$fold_seq, folds$fold_seq)
  if (!all(which(required) %in% pos)) invalid()
  if (!length(pos)) return(NULL)
  if (anyDuplicated(pos) ||
      !all(folds$selection_source[pos] %in% c("train", "previous")) ||
      anyNA(folds$test_run_id[pos]) || anyNA(test$candidate_key) ||
      !identical(test$candidate_label, folds$test_run_id[pos]) ||
      !identical(ledgr_walk_forward_test_run_id(session$session_id, test$fold_seq,
                                                test$candidate_key), folds$test_run_id[pos])) {
    invalid()
  }
  train <- unique(scores[which(selected), c("fold_seq", "params_hash", "feature_params_hash")])
  index <- match(test$fold_seq, train$fold_seq)
  if (anyDuplicated(train$fold_seq) || anyNA(index) ||
      !identical(train$params_hash[index], test$params_hash) ||
      !identical(train$feature_params_hash[index], test$feature_params_hash)) invalid()
  previous <- which(folds$selection_source[pos] == "previous")
  if (length(previous)) {
    origin <- cummax(ifelse(folds$selection_source[pos] == "train", seq_along(pos), 0L))[previous]
    if (any(origin == 0L) ||
        !identical(test$params_hash[previous], test$params_hash[origin]) ||
        !identical(test$feature_params_hash[previous], test$feature_params_hash[origin])) invalid()
  }
  # Each linked run owns its own typed records. Keep only the requested
  # configuration for extraction, avoiding a second read or a grid payload.
  result <- NULL
  if (identical(extract, "latest")) {
    done <- test$fold_seq[folds$status[pos] == "DONE"]
    extract <- if (length(done)) max(done)
  }
  for (i in seq_along(pos)) {
    run <- ledgr_walk_forward_read_run_config(con, snapshot, folds$test_run_id[pos[i]])
    ledgr_walk_forward_verify_run_identity(
      session = session, run = run,
      cost_identity = ledgr_walk_forward_config_cost_identity(run$config),
      risk_identity = ledgr_walk_forward_config_risk_identity(run$config)
    )
    if (!identical(run$config$strategy_params_hash, test$params_hash[i]) ||
        !identical(run$config$feature_params_hash, test$feature_params_hash[i])) invalid()
    if (!identical(as.integer(run$config$engine$seed %||% NA_integer_), test$execution_seed[i])) {
      ledgr_seed_mismatch()
    }
    if (is.numeric(extract) && isTRUE(extract == test$fold_seq[i])) result <- run
  }
  result
}

ledgr_walk_forward_verify_run_identity <- function(session, run, cost_identity, risk_identity) {
  meta <- ledgr_walk_forward_parse_session_meta(session$meta_json[[1L]])
  if (!identical(run$strategy_identity$digest, meta$strategy_hash)) {
    rlang::abort("Linked run strategy differs from the session.", class = "ledgr_walk_forward_invalid_session")
  }
  if (!identical(run$config$data$snapshot_hash, session$snapshot_hash[[1L]])) ledgr_snapshot_mismatch()
  if (!identical(cost_identity$cost_model_hash, session$cost_model_hash[[1]])) {
    rlang::abort("Linked walk-forward run cost identity does not match session identity.", class = "ledgr_walk_forward_invalid_session")
  }
  if (!identical(risk_identity$risk_chain_hash, session$risk_chain_hash[[1]])) {
    rlang::abort("Linked walk-forward run risk identity does not match session identity.", class = "ledgr_walk_forward_invalid_session")
  }
  metric_hash <- as.character(run$metric_context_hash %||% NA_character_)
  if (!identical(metric_hash, as.character(session$metric_context_hash[[1]]))) {
    rlang::abort("Linked walk-forward run metric identity does not match session identity.", class = "ledgr_walk_forward_invalid_session")
  }
  invisible(TRUE)
}

ledgr_walk_forward_config_cost_identity <- function(cfg) {
  cost_hash <- cfg$cost_model$cost_model_hash
  cost_plan <- cfg$cost_model$cost_plan_json
  ledgr_cost_plan_reconstruct(cost_plan)
  # The stored cost_plan_json is the durable byte identity. Reconstructing a
  # singleton cost model can normalize it to a chain-shaped runtime model, so
  # validate by hashing the canonicalized stored bytes rather than the model.
  canonical_plan <- as.character(canonical_json(cost_plan))
  if (!identical(digest::digest(canonical_plan, algo = "sha256"), cost_hash)) {
    rlang::abort("Linked walk-forward run cost identity does not match cost_plan_json.", class = "ledgr_walk_forward_invalid_session")
  }
  list(cost_model_hash = cost_hash, cost_plan_json = canonical_plan)
}

ledgr_walk_forward_config_risk_identity <- function(cfg) {
  risk_hash <- cfg$risk_chain$risk_chain_hash
  risk_plan <- cfg$risk_chain$risk_plan_json
  risk <- ledgr_risk_plan_reconstruct(risk_plan)
  canonical_plan <- ledgr_risk_plan_json(risk)
  if (!identical(canonical_plan, as.character(canonical_json(risk_plan))) ||
      !identical(ledgr_risk_chain_hash(risk), risk_hash)) {
    rlang::abort("Linked walk-forward run risk identity does not match risk_plan_json.", class = "ledgr_walk_forward_invalid_session")
  }
  list(risk_chain_hash = risk_hash, risk_plan_json = canonical_plan)
}

ledgr_walk_forward_selected_from_rows <- function(folds, scores, selection_metric = NULL) {
  if (nrow(folds) < 1L || nrow(scores) < 1L) {
    return(tibble::tibble())
  }
  selected <- folds[as.character(folds$status) == "DONE" &
                     !is.na(folds$selected_candidate_key) &
                     nzchar(as.character(folds$selected_candidate_key)), , drop = FALSE]
  if (nrow(selected) < 1L) {
    return(tibble::tibble())
  }
  rows <- lapply(seq_len(nrow(selected)), function(i) {
    fold <- selected[i, , drop = FALSE]
    score <- scores[
      scores$fold_seq == fold$fold_seq[[1]] &
        scores$window == "train" &
        scores$candidate_key == fold$selected_candidate_key[[1]],
      ,
      drop = FALSE
    ]
    label <- if (nrow(score) > 0L) as.character(score$candidate_label[[1]]) else NA_character_
    out <- data.frame(
      fold_seq = as.integer(fold$fold_seq[[1]]),
      candidate_key = as.character(fold$selected_candidate_key[[1]]),
      candidate_id = label,
      test_run_id = as.character(fold$test_run_id[[1]]),
      selection_source = ledgr_walk_forward_fold_source(fold),
      stringsAsFactors = FALSE
    )
    if (!is.null(selection_metric) && !ledgr_walk_forward_is_missing_text(selection_metric)) {
      # A previous-sourced fold did not select on this score.
      out[[as.character(selection_metric)]] <- if (identical(out$selection_source, "previous")) {
        NA_real_
      } else {
        ledgr_walk_forward_metric_value(score, selection_metric)
      }
      out <- out[, c("fold_seq", "candidate_key", "candidate_id", as.character(selection_metric), "test_run_id", "selection_source"), drop = FALSE]
    }
    out
  })
  tibble::as_tibble(do.call(rbind, rows))
}

ledgr_walk_forward_degradation_core_columns <- function() {
  c(
    "fold_seq", "selection_metric", "train_metric_value", "test_metric_value",
    "metric_diff_abs", "warning_flags", "selected_candidate"
  )
}

ledgr_new_walk_forward_degradation <- function(x) {
  x <- tibble::as_tibble(x)
  attr(x, "ledgr_complete_names") <- names(x)
  class(x) <- union("ledgr_walk_forward_degradation", class(x))
  x
}

#' Print a walk-forward degradation table
#'
#' Shows the core train-versus-test columns and notes which columns are hidden.
#' The object remains a full tibble; use [tibble::as_tibble()] for every column.
#'
#' @param x A `ledgr_walk_forward_degradation` table.
#' @param ... Passed to the tibble print method.
#' @return `x`, invisibly.
#' @export
print.ledgr_walk_forward_degradation <- function(x, ...) {
  core <- ledgr_walk_forward_degradation_core_columns()
  hidden <- setdiff(names(x), core)
  footer <- if (length(hidden) > 0L) {
    sprintf(
      "Hidden columns: %s. Use as_tibble() for the full table.",
      paste(hidden, collapse = ", ")
    )
  } else {
    character()
  }
  ledgr_print_curated_tibble(
    "# ledgr walk-forward degradation",
    x,
    cols = core,
    footer = footer,
    footer_requires_complete = rep(TRUE, length(footer)),
    ...
  )
}

ledgr_walk_forward_degradation_table <- function(folds,
                                                 scores,
                                                 selection_metric,
                                                 cold_start_distorted = FALSE) {
  folds <- tibble::as_tibble(folds)
  scores <- tibble::as_tibble(scores)
  if (nrow(folds) < 1L || nrow(scores) < 1L ||
      is.null(selection_metric) || ledgr_walk_forward_is_missing_text(selection_metric)) {
    return(ledgr_new_walk_forward_degradation(tibble::tibble(
      fold_seq = integer(),
      train_window = character(),
      test_window = character(),
      selected_candidate = character(),
      selection_metric = character(),
      train_metric_value = numeric(),
      test_metric_value = numeric(),
      metric_diff_abs = numeric(),
      metric_diff_pct = numeric(),
      warning_flags = character(),
      selection_source = character()
    )))
  }
  rows <- lapply(seq_len(nrow(folds)), function(i) {
    fold <- folds[i, , drop = FALSE]
    selected_key <- as.character(fold$selected_candidate_key[[1]])
    train_rows <- scores[
      scores$fold_seq == fold$fold_seq[[1]] &
        scores$window == "train" &
        scores$candidate_key == selected_key,
      ,
      drop = FALSE
    ]
    test_rows <- scores[
      scores$fold_seq == fold$fold_seq[[1]] &
        scores$window == "test",
      ,
      drop = FALSE
    ]
    source <- ledgr_walk_forward_fold_source(fold)
    train_value <- if (identical(source, "previous")) {
      NA_real_
    } else {
      ledgr_walk_forward_metric_value(train_rows, selection_metric)
    }
    test_value <- ledgr_walk_forward_metric_value(test_rows, selection_metric)
    diff_abs <- test_value - train_value
    diff_pct <- if (is.finite(train_value) && abs(train_value) > .Machine$double.eps) {
      diff_abs / abs(train_value)
    } else {
      NA_real_
    }
    test_days <- as.numeric(difftime(
      as.POSIXct(fold$test_end_utc[[1]], tz = "UTC"),
      as.POSIXct(fold$test_start_utc[[1]], tz = "UTC"),
      units = "days"
    ))
    flags <- character()
    if (is.finite(test_days) && test_days < 90) {
      flags <- c(flags, "short_test_window")
    }
    if (isTRUE(cold_start_distorted)) {
      flags <- c(flags, "cold_start_distorted")
    }
    candidate <- if (nrow(train_rows) > 0L) as.character(train_rows$candidate_label[[1]]) else NA_character_
    data.frame(
      fold_seq = as.integer(fold$fold_seq[[1]]),
      train_window = sprintf("%s/%s", ledgr_walk_forward_iso(fold$train_start_utc[[1]]), ledgr_walk_forward_iso(fold$train_end_utc[[1]])),
      test_window = sprintf("%s/%s", ledgr_walk_forward_iso(fold$test_start_utc[[1]]), ledgr_walk_forward_iso(fold$test_end_utc[[1]])),
      selected_candidate = candidate,
      selection_metric = as.character(selection_metric),
      train_metric_value = as.numeric(train_value),
      test_metric_value = as.numeric(test_value),
      metric_diff_abs = as.numeric(diff_abs),
      metric_diff_pct = as.numeric(diff_pct),
      # Keep storage/export scalar; use ledgr_walk_forward_has_flag() for membership.
      warning_flags = paste(flags, collapse = ","),
      selection_source = source,
      stringsAsFactors = FALSE
    )
  })
  ledgr_new_walk_forward_degradation(do.call(rbind, rows))
}

ledgr_walk_forward_selection_rationale <- function(x) {
  if (is.null(x)) return(NULL)
  if (!is.character(x) || length(x) != 1L || is.na(x)) {
    rlang::abort("`selection_rationale` must be NULL or a character scalar.", class = "ledgr_invalid_args")
  }
  x <- trimws(x)
  if (!nzchar(x)) return(NULL)
  x
}

ledgr_walk_forward_resolve_extract_fold <- function(folds, fold_seq, selection_rationale) {
  if (is.character(fold_seq) && length(fold_seq) == 1L && identical(fold_seq, "latest")) {
    if (is.null(selection_rationale)) {
      rlang::abort(
        "`selection_rationale` is required when `fold_seq = \"latest\"`.",
        class = "ledgr_walk_forward_latest_without_rationale"
      )
    }
    eligible <- folds[
      as.character(folds$status) == "DONE" &
        !is.na(folds$selected_candidate_key) &
        nzchar(as.character(folds$selected_candidate_key)),
      ,
      drop = FALSE
    ]
    if (nrow(eligible) < 1L) {
      rlang::abort("No completed walk-forward fold is available for latest extraction.", class = "ledgr_walk_forward_candidate_not_found")
    }
    return(max(as.integer(eligible$fold_seq)))
  }
  if (!is.numeric(fold_seq) || length(fold_seq) != 1L || is.na(fold_seq) ||
      !is.finite(fold_seq) || fold_seq != as.integer(fold_seq) || fold_seq < 1L) {
    rlang::abort("`fold_seq` must be a positive integer or \"latest\".", class = "ledgr_invalid_args")
  }
  as.integer(fold_seq)
}

ledgr_walk_forward_metric_values <- function(rows) {
  out <- as.list(rows$metric_value)
  names(out) <- as.character(rows$metric_name)
  out
}

ledgr_walk_forward_metric_value <- function(rows, metric) {
  if (is.null(metric) || ledgr_walk_forward_is_missing_text(metric)) {
    return(NA_real_)
  }
  idx <- which(as.character(rows$metric_name) == as.character(metric))
  if (length(idx) < 1L) return(NA_real_)
  as.numeric(rows$metric_value[[idx[[1L]]]])
}

ledgr_walk_forward_is_missing_text <- function(x) {
  is.null(x) || length(x) != 1L || is.na(x) || !nzchar(as.character(x))
}

ledgr_walk_forward_has_flag <- function(warning_flags, flag) {
  vapply(warning_flags, function(x) {
    if (ledgr_walk_forward_is_missing_text(x)) return(FALSE)
    flag %in% strsplit(as.character(x), ",", fixed = TRUE)[[1L]]
  }, logical(1))
}

ledgr_walk_forward_config_strategy_hash <- function(cfg) {
  cfg$strategy$params$strategy_key
}

ledgr_walk_forward_check_prior <- function(snapshot, identity) {
  # The session entry already holds the checked snapshot connection.
  con <- snapshot_state(snapshot)$con
  prior <- DBI::dbGetQuery(con,
    ledgr_sql(con, "SELECT meta_json FROM {run}walk_forward_sessions WHERE session_id = ?"),
    params = list(identity$session_id))
  if (nrow(prior)) {
    meta <- ledgr_walk_forward_parse_session_meta(prior$meta_json[[1L]])
    if (!identical(meta$strategy_hash, identity$strategy_hash)) ledgr_strategy_mismatch()
  }
  invisible(TRUE)
}

ledgr_walk_forward_config_feature_fingerprints <- function(cfg) {
  defs <- cfg$features$defs %||% list()
  if (length(defs) < 1L) return(character())
  out <- vapply(defs, function(def) as.character(def$fingerprint %||% NA_character_), character(1))
  out[!is.na(out) & nzchar(out)]
}
