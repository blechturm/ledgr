#' Freeze a pulse snapshot for strategy development
#'
#' `ledgr_pulse_snapshot()` constructs one strategy context outside execution
#' so that an author can inspect it or call a strategy manually. It is an
#' external development and inspection helper: a strategy never calls it.
#'
#' Called with an availability-aware `ledgr_experiment`, it derives everything
#' from that experiment and its concrete parameters: snapshot, universe,
#' features, history policy, data start and opening state. It returns the
#' context that a run of the experiment starting at `ts_utc` passes to its
#' strategy on that first pulse, built by the same observe-and-settle and
#' context stages over the same shared preparation. It calls no strategy and
#' creates no fills, events, run rows or other durable state. The context
#' supports [ledgr_history_frame()].
#'
#' Called with a `ledgr_snapshot`, the snapshot-and-universe form builds a
#' dense context from the given universe, features and positions. That form
#' has no causal history: [ledgr_history_frame()] refuses it.
#'
#' Quantity steps follow the same split. There is no `quantity_step` argument
#' here: with an experiment, the sizing verbs called on the returned context
#' size on the steps that experiment declares
#' (`ledgr_experiment(quantity_step = )`), as they do in its run; the snapshot
#' form always sizes in whole units.
#'
#' @param snapshot A `ledgr_snapshot`, or an availability-aware
#'   `ledgr_experiment` for experiment-derived inspection. With an experiment,
#'   supply only `ts_utc` (by name), `params` and `feature_params`.
#' @param universe Character vector of instruments (snapshot form only).
#' @param ts_utc Timestamp to freeze at. For an experiment it must name one
#'   session close of the declared venue; a `Date` selects that session's
#'   close.
#' @param features List of `ledgr_indicator` objects to compute.
#' @param feature_params Named list used to resolve parameterized feature
#'   declarations when `features` (or the experiment's features) is a feature
#'   map.
#' @param params Named strategy parameters used to resolve the experiment's
#'   feature factory and risk plan, as in [ledgr_run()] (experiment form
#'   only).
#' @param cash Cash held alongside `positions`. The snapshot-form default is
#'   synthetic inspection-only cash: it is not an investor default and never
#'   enters run identity. Cash is not total account value; pulse equity is
#'   `cash + sum(positions * current close)`.
#' @param positions Named numeric vector of positions (NULL = flat).
#' @param asset_state,portfolio_state Flat named lists declaring typed scalar
#'   strategy-state defaults. Asset fields become vectors over the inspection
#'   axis; portfolio fields remain scalar.
#' @param ... Reserved. The retired `state_prev` argument is refused here with
#'   no compatibility alias.
#'
#' @return A `ledgr_pulse_context` object with the accessors and planes of the
#'   strategy context (see `?ledgr_strategy_context`). The snapshot form makes
#'   every instrument a member.
#' @examples
#' bars <- data.frame(
#'   ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3,
#'   instrument_id = "AAA",
#'   open = 100:103,
#'   high = 101:104,
#'   low = 99:102,
#'   close = 100:103,
#'   volume = 1000
#' )
#' snapshot <- ledgr_snapshot_from_df(bars)
#' pulse <- ledgr_pulse_snapshot(
#'   snapshot,
#'   universe = "AAA",
#'   ts_utc = "2020-01-03T00:00:00Z",
#'   features = list(ledgr_ind_sma(2)),
#'   positions = c(AAA = 2),
#'   portfolio_state = list(pulses_seen = 1L)
#' )
#' pulse$close[["AAA"]]
#' pulse$sma_2[["AAA"]]
#' pulse$state$pulses_seen
#' close(pulse)
#' ledgr_snapshot_close(snapshot)
#' @export
ledgr_pulse_snapshot <- function(snapshot,
                                 universe,
                                 ts_utc,
                                 features = list(),
                                 feature_params = list(),
                                 cash = 100000,
                                 positions = NULL,
                                 asset_state = list(),
                                 portfolio_state = list(),
                                 params = NULL,
                                 ...) {
  ledgr_rng_force_args()
  universe_missing <- missing(universe)
  features_missing <- missing(features)
  cash_missing <- missing(cash)
  positions_missing <- missing(positions)
  asset_state_missing <- missing(asset_state)
  portfolio_state_missing <- missing(portfolio_state)
  ledgr_rng_preserve_caller(ledgr_pulse_snapshot_impl(
    snapshot = snapshot,
    universe = universe,
    ts_utc = ts_utc,
    features = features,
    feature_params = feature_params,
    cash = cash,
    positions = positions,
    asset_state = asset_state,
    portfolio_state = portfolio_state,
    params = if (missing(params) && inherits(snapshot, "ledgr_experiment")) list() else params,
    extras = list(...),
    supplied = c(
      universe = !universe_missing,
      features = !features_missing,
      cash = !cash_missing,
      positions = !positions_missing,
      asset_state = !asset_state_missing,
      portfolio_state = !portfolio_state_missing
    )
  ))
}

ledgr_pulse_snapshot_impl <- function(snapshot,
                                      universe,
                                      ts_utc,
                                      features,
                                      feature_params,
                                      cash,
                                      positions,
                                      asset_state,
                                      portfolio_state,
                                      params,
                                      extras,
                                      supplied) {
  if (length(extras) > 0L) {
    retired <- intersect(names(extras), "state_prev")
    if (length(retired) > 0L) {
      ledgr_strategy_state_abort(
        "`state_prev` is retired; declare `asset_state` and `portfolio_state` and read `ctx$state`."
      )
    }
    rlang::abort("Unused pulse-inspection argument.", class = "ledgr_invalid_args")
  }
  if (inherits(snapshot, "ledgr_experiment")) {
    if (any(supplied)) {
      rlang::abort(
        sprintf(
          paste(
            "An experiment is the configuration authority for pulse inspection;",
            "supply only `ts_utc`, `params` and `feature_params`, not %s."
          ),
          paste(sprintf("`%s`", names(supplied)[supplied]), collapse = ", ")
        ),
        class = "ledgr_invalid_args"
      )
    }
    return(ledgr_pulse_inspection(snapshot, ts_utc, params, feature_params))
  }
  if (!inherits(snapshot, "ledgr_snapshot")) {
    rlang::abort(
      "`snapshot` must be a ledgr_snapshot object or ledgr_experiment.",
      class = "ledgr_invalid_args"
    )
  }
  if (!is.null(params)) {
    rlang::abort(
      "`params` applies only to experiment-derived pulse inspection.",
      class = "ledgr_invalid_args"
    )
  }
  if (!is.character(universe) || length(universe) < 1 || anyNA(universe) || any(!nzchar(universe))) {
    rlang::abort("`universe` must be a non-empty character vector.", class = "ledgr_invalid_args")
  }
  if (anyDuplicated(universe)) {
    rlang::abort("`universe` must not contain duplicate instrument_ids.", class = "ledgr_invalid_args")
  }
  feature_params <- ledgr_effective_features(features, feature_params)
  feature_declaration <- features
  if (inherits(features, "ledgr_feature_map")) {
    ledgr_validate_feature_params_for_declarations(features, feature_params)
    features <- ledgr_resolve_feature_map(features, feature_params = feature_params)
    features <- ledgr_feature_map_indicators(features)
  }
  if (!is.list(features)) {
    rlang::abort("`features` must be a list or ledgr_feature_map.", class = "ledgr_invalid_args")
  }
  for (ind in features) {
    if (!inherits(ind, "ledgr_indicator")) {
      rlang::abort("`features` must contain ledgr_indicator objects.", class = "ledgr_invalid_args")
    }
  }
  if (!is.numeric(cash) || length(cash) != 1 || is.na(cash) || !is.finite(cash)) {
    rlang::abort("`cash` must be a finite numeric scalar.", class = "ledgr_invalid_args")
  }
  ledgr_strategy_state_normalize(asset_state, portfolio_state)
  ts_norm <- ledgr_normalize_ts_utc(ts_utc)

  if (is.null(positions)) {
    positions <- stats::setNames(rep(0, length(universe)), universe)
  } else {
    if (!is.numeric(positions) || is.null(names(positions)) || anyNA(names(positions)) ||
        any(!nzchar(names(positions)))) {
      rlang::abort("`positions` must be a named numeric vector.", class = "ledgr_invalid_args")
    }
    if (anyDuplicated(names(positions))) {
      rlang::abort("`positions` must have unique instrument_id names.", class = "ledgr_invalid_args")
    }
    if (anyNA(positions) || any(!is.finite(positions))) {
      rlang::abort("`positions` must contain finite numeric quantities.", class = "ledgr_invalid_args")
    }
    extra <- setdiff(names(positions), universe)
    if (length(extra) > 0L) {
      rlang::abort(
        sprintf("`positions` contains instrument_ids outside `universe`: %s.", paste(extra, collapse = ", ")),
        class = "ledgr_invalid_args"
      )
    }
  }

  # Snapshot-form inspection is a convenience constructor over the same
  # experiment-derived preparation and P1/P2 path as a run. It does not keep a
  # second dense reader or feature engine.
  release <- ledgr_snapshot_hold(snapshot)
  on.exit(release(), add = TRUE)
  inspection_cost_basis <- if (length(positions) > 0L) {
    stats::setNames(rep(0, length(positions)), names(positions))
  } else {
    NULL
  }
  inspection <- ledgr_experiment(
    snapshot = snapshot,
    universe = universe,
    strategy = ledgr_pulse_inspection_noop,
    opening = ledgr_opening(
      cash = cash,
      positions = positions,
      cost_basis = inspection_cost_basis
    ),
    features = feature_declaration,
    cost_model = ledgr_cost_zero(),
    asset_state = asset_state,
    portfolio_state = portfolio_state
  )
  # Zero is required only to construct an internally valid opening book. It is
  # not evidence of the caller's cost basis and must not leak as entry_price.
  inspection$position_fact_unknown_basis <- names(positions)[positions != 0]
  out <- ledgr_pulse_inspection(
    inspection,
    ts_utc = ts_norm,
    params = list(),
    feature_params = feature_params
  )
  out$.history <- NULL
  out
}

ledgr_pulse_inspection_noop <- function(ctx, params) ctx$flat()

#' Print a pulse snapshot context
#'
#' @param x A `ledgr_pulse_context` object.
#' @param ... Unused.
#' @return The input object, invisibly.
#' @examples
#' bars <- data.frame(
#'   ts_utc = as.POSIXct(c("2020-01-01", "2020-01-02"), tz = "UTC"),
#'   instrument_id = c("AAA", "AAA"),
#'   open = c(100, 101),
#'   high = c(101, 102),
#'   low = c(99, 100),
#'   close = c(100, 101),
#'   volume = c(1000, 1100)
#' )
#' snapshot <- ledgr_snapshot_from_df(bars)
#' pulse <- ledgr_pulse_snapshot(snapshot, universe = "AAA", ts_utc = "2020-01-02T00:00:00Z")
#' print(pulse)
#' close(pulse)
#' ledgr_snapshot_close(snapshot)
#' @export
print.ledgr_pulse_context <- function(x, ...) {
  width <- ledgr_display_width()
  entry <- function(label, value) ledgr_display_entry(label, value, width, label_width = 17L)
  instant <- as.POSIXct(x$ts_utc, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  universe <- paste(x$universe, collapse = ", ")
  instruments <- length(x$universe)
  features <- length(ledgr_pulse_context_feature_columns(x$.pulse_lookup))
  cat(c(paste("Pulse |", ledgr_display_time(instant, seconds = TRUE), "UTC"),
        if (any(ledgr_text_width(x$universe) >= width)) {
          c("  Universe:", unlist(lapply(paste0(x$universe, ifelse(seq_len(instruments) < instruments, ",", "")),
                                          ledgr_wrap_identifier, width = width), use.names = FALSE))
        } else {
          entry("Universe:", if (instruments) universe else "none")
        },
        entry("Instruments:", ledgr_display_quantity(instruments)),
        entry("Features:", paste(ledgr_display_quantity(features), if (features == 1L) "feature" else "features")),
        entry("State:", if (length(x$state)) "declared" else "none"),
        "",
        entry("Cash:", ledgr_display_quantity(x$cash)),
        entry("Equity:", ledgr_display_quantity(x$equity)),
        entry("Nonzero holdings:", ledgr_display_quantity(sum(as.numeric(x$position) != 0)))), sep = "\n")
  invisible(x)
}

#' Close pulse context
#'
#' @param con A `ledgr_pulse_context` object.
#' @param ... Unused.
#' @return The input object, invisibly.
#' @examples
#' bars <- data.frame(
#'   ts_utc = as.POSIXct(c("2020-01-01", "2020-01-02"), tz = "UTC"),
#'   instrument_id = c("AAA", "AAA"),
#'   open = c(100, 101),
#'   high = c(101, 102),
#'   low = c(99, 100),
#'   close = c(100, 101),
#'   volume = c(1000, 1100)
#' )
#' snapshot <- ledgr_snapshot_from_df(bars)
#' pulse <- ledgr_pulse_snapshot(snapshot, universe = "AAA", ts_utc = "2020-01-02T00:00:00Z")
#' close(pulse)
#' ledgr_snapshot_close(snapshot)
#' @export
close.ledgr_pulse_context <- function(con, ...) {
  if (is.environment(con) && !is.null(con$.snapshot)) {
    ledgr_snapshot_close(con$.snapshot)
    con$.con <- NULL
    con$.snapshot <- NULL
  }
  invisible(con)
}

ledgr_open_dedicated_snapshot <- function(snapshot) {
  temp <- new_ledgr_snapshot(snapshot$db_path, snapshot$snapshot_id, metadata = list())
  con <- get_connection(temp)
  list(con = con, snapshot = temp)
}

ledgr_simplify_indicator_values <- function(values) {
  is_scalar_atomic <- vapply(
    values,
    function(x) {
      !is.null(x) && is.atomic(x) && !is.list(x) && length(x) == 1L
    },
    logical(1)
  )

  if (!all(is_scalar_atomic)) {
    return(I(values))
  }

  unlist(values, recursive = FALSE, use.names = FALSE)
}

# Experiment-derived pulse inspection (v12 Section 8, Cut 16 decision 10).
# It prepares exactly what a run of `exp` starting at the cutoff prepares, runs
# the shared fold core for that first pulse and stops when P2 hands the
# context to the strategy: P1 observe-and-settle and P2 context construction
# run, no strategy is called and P3 through P5 never run. The memory output
# handler is discarded, so no event, fill or run row is kept.
ledgr_pulse_inspection <- function(exp, ts_utc, params, feature_params) {
  ledgr_quantity_step_policy(exp$quantity_step, "The experiment's `quantity_step`")
  release <- ledgr_snapshot_hold(exp$snapshot)
  on.exit(release(), add = TRUE)
  ledgr_snapshot_ensure_handle(exp$snapshot, expected_root = exp$snapshot_hash)
  meta <- ledgr_precompute_snapshot_meta(exp$snapshot)
  params <- ledgr_parameter_value(params, "strategy")
  feature_params <- ledgr_effective_features(exp$features, feature_params)
  feature_result <- ledgr_experiment_materialize_feature_result(
    exp,
    params = params,
    feature_params = feature_params
  )
  cutoff <- ledgr_history_utc(
    ledgr_snapshot_resolve_civil_boundary(exp$snapshot, ts_utc, edge = "close")
  )
  substrate <- ledgr_history_substrate_for_experiment(
    exp,
    meta,
    end = meta$end,
    coverage_start = cutoff
  )
  calendar <- ledgr_availability_calendar(
    list(sessions = substrate$sessions), meta$start, meta$end
  )
  first <- match(as.numeric(cutoff), as.numeric(calendar$pulses_posix))
  if (length(cutoff) != 1L || is.na(first)) {
    rlang::abort(
      sprintf(
        "Pulse inspection cutoff %s is not a session close on the experiment's prepared venue axis.",
        if (length(cutoff) == 1L && !is.na(cutoff)) ledgr_normalize_ts_utc(cutoff) else "NA"
      ),
      class = c("ledgr_history_outside_axis", "ledgr_invalid_args")
    )
  }
  n_pulses <- length(calendar$pulses_posix)
  pulses_posix <- calendar$pulses_posix[seq.int(first, n_pulses)]
  opportunities <- calendar$execution_opportunities_posix
  opportunities <- if (first < n_pulses) {
    opportunities[seq.int(first, n_pulses - 1L)]
  } else {
    opportunities[0L]
  }
  unique_defs <- ledgr_precompute_unique_feature_defs(
    list(list(feature_defs = feature_result$features))
  )
  projection <- ledgr_projection_from_feature_matrix(
    feature_matrix = ledgr_history_compute_feature_series(
      substrate, unique_defs,
      calculation_start = ledgr_history_calculation_start(substrate),
      calculation_end = cutoff
    ),
    universe = exp$universe,
    pulses_posix = substrate$axis,
    feature_engine_version = ledgr_feature_engine_version(),
    definitions = unique_defs
  )
  substrate <- ledgr_history_substrate_bind_features(substrate, projection)
  exp_payload <- ledgr_sweep_exp_payload(exp)
  exp_payload$strategy <- ledgr_pulse_inspection_capture
  prepared <- ledgr_sweep_candidate_execution(
    exp = exp_payload,
    run_id = "pulse_inspection",
    params = params,
    feature_params = feature_params,
    execution_seed = NA_integer_,
    pulses_posix = pulses_posix,
    pulses_iso = ledgr_projection_pulse_names(pulses_posix),
    metric_kernel = NULL,
    candidate = list(
      feature_defs = feature_result$features,
      alias_map = feature_result$alias_map
    ),
    candidate_feature_row = NULL,
    snapshot_hash = meta$snapshot_hash,
    strategy_hash = NA_character_,
    master_seed = NULL,
    candidate_id = "pulse_inspection",
    candidate_row = 1L,
    retain = ledgr_sweep_retention(),
    history_substrate = substrate,
    availability_config = ledgr_sweep_availability_config(exp),
    execution_opportunities_posix = opportunities,
    corporate_action_rows = ledgr_corporate_action_rows(
      get_connection(exp$snapshot),
      exp$snapshot$snapshot_id
    )
  )
  captured <- tryCatch(
    {
      ledgr_execute_fold(prepared$execution, prepared$output_handler)
      NULL
    },
    ledgr_internal_pulse_inspection_capture = function(cnd) cnd$ctx
  )
  if (!inherits(captured, "ledgr_pulse_context")) {
    completion <- prepared$output_handler$completion()
    rlang::abort(
      sprintf(
        "Pulse inspection stopped in observe-and-settle at %s (%s) before the context was built.",
        ledgr_normalize_ts_utc(cutoff),
        as.character(completion$stop_reason %||% "no stop reason")
      ),
      class = c("ledgr_pulse_inspection_stopped", "ledgr_invalid_args")
    )
  }
  captured
}

ledgr_pulse_inspection_capture <- function(ctx, params) {
  signalCondition(structure(
    class = c("ledgr_internal_pulse_inspection_capture", "condition"),
    list(message = "pulse inspection capture", call = NULL, ctx = ctx)
  ))
  rlang::abort(
    "Pulse inspection capture was not handled.",
    class = "ledgr_invalid_fold_execution"
  )
}
