#' Define an opening portfolio state
#'
#' `ledgr_opening()` creates the explicit starting state used by the v0.1.7
#' experiment-first workflow. It records starting cash and, optionally, existing
#' long positions and cost basis.
#'
#' @param cash Finite non-negative cash balance. Zero is valid when explicit
#'   non-zero opening positions are supplied.
#' @param date Optional opening timestamp or civil Date. It is also the scoring
#'   start for runs, sweeps, promotion and feature precompute. The scoring start
#'   bounds decisions, fills, equity and metric input. Features warm from earlier
#'   eligible history at the data start. For an availability-aware experiment a
#'   Date resolves to the unique declared venue-session
#'   open and refuses if there is no unique match; POSIXct remains an exact
#'   instant. `NULL`, or an exact instant before the snapshot, starts at the
#'   snapshot start.
#' @param positions Optional named numeric vector of starting long positions.
#' @param cost_basis Optional named numeric vector with the same names as
#'   `positions`.
#' @return A `ledgr_opening` object.
#' @examples
#' ledgr_opening(cash = 100000)
#' ledgr_opening(
#'   cash = 25000,
#'   positions = c(AAA = 10, BBB = 5),
#'   cost_basis = c(AAA = 101.25, BBB = 98.50)
#' )
#' @export
ledgr_opening <- function(cash,
                          date = NULL,
                          positions = NULL,
                          cost_basis = NULL) {
  if (!is.numeric(cash) || length(cash) != 1L || is.na(cash) || !is.finite(cash)) {
    rlang::abort("`cash` must be a finite numeric scalar.", class = "ledgr_invalid_opening")
  }
  if (cash < 0) {
    rlang::abort("`cash` must be >= 0.", class = "ledgr_invalid_opening")
  }

  date_iso <- NULL
  date_civil <- NULL
  if (!is.null(date)) {
    if (inherits(date, "Date") && !inherits(date, "POSIXt")) {
      date_civil <- as.character(date)
    }
    date_iso <- tryCatch(
      ledgr_iso_utc(date),
      error = function(e) {
        rlang::abort("`date` must be a parseable timestamp.", class = "ledgr_invalid_opening", parent = e)
      }
    )
  }

  positions <- ledgr_opening_normalize_positions(positions)
  if (cash == 0 && !any(positions != 0)) {
    rlang::abort(
      "`cash = 0` requires explicit opening positions.",
      class = "ledgr_invalid_opening"
    )
  }
  cost_basis <- ledgr_opening_normalize_cost_basis(cost_basis, positions)

  structure(
    list(
      cash = as.numeric(cash),
      date = date_iso,
      date_civil = date_civil,
      positions = positions,
      cost_basis = cost_basis
    ),
    class = "ledgr_opening"
  )
}

ledgr_opening_normalize_positions <- function(positions) {
  if (is.null(positions)) {
    return(stats::setNames(numeric(), character()))
  }
  if (!is.numeric(positions) || length(positions) < 1L) {
    rlang::abort("`positions` must be NULL or a named numeric vector.", class = "ledgr_invalid_opening")
  }
  position_names <- names(positions)
  if (is.null(position_names) ||
      length(position_names) != length(positions) ||
      anyNA(position_names) ||
      any(!nzchar(position_names)) ||
      anyDuplicated(position_names)) {
    rlang::abort(
      "`positions` must have unique non-empty instrument names.",
      class = "ledgr_invalid_opening"
    )
  }
  if (anyNA(positions) || any(!is.finite(positions))) {
    rlang::abort("`positions` must contain finite numeric quantities.", class = "ledgr_invalid_opening")
  }
  if (any(positions < 0)) {
    rlang::abort("Negative opening positions are not supported in v0.1.7.", class = "ledgr_invalid_opening")
  }
  as.numeric(positions) |>
    stats::setNames(position_names)
}

ledgr_opening_normalize_cost_basis <- function(cost_basis, positions) {
  if (is.null(cost_basis)) {
    return(NULL)
  }
  if (length(positions) < 1L) {
    rlang::abort("`cost_basis` requires non-empty `positions`.", class = "ledgr_invalid_opening")
  }
  if (!is.numeric(cost_basis) || length(cost_basis) != length(positions)) {
    rlang::abort(
      "`cost_basis` must be a numeric vector with one value per opening position.",
      class = "ledgr_invalid_opening"
    )
  }
  basis_names <- names(cost_basis)
  if (is.null(basis_names) ||
      length(basis_names) != length(cost_basis) ||
      anyNA(basis_names) ||
      any(!nzchar(basis_names)) ||
      anyDuplicated(basis_names)) {
    rlang::abort("`cost_basis` must have unique non-empty instrument names.", class = "ledgr_invalid_opening")
  }
  if (!setequal(basis_names, names(positions))) {
    rlang::abort("`cost_basis` names must match `positions` names.", class = "ledgr_invalid_opening")
  }
  if (anyNA(cost_basis) || any(!is.finite(cost_basis))) {
    rlang::abort("`cost_basis` must contain finite numeric values.", class = "ledgr_invalid_opening")
  }
  as.numeric(cost_basis[names(positions)]) |>
    stats::setNames(names(positions))
}

#' Print an opening portfolio state
#'
#' @param x A `ledgr_opening` object.
#' @param ... Unused.
#' @return The input object, invisibly.
#' @export
print.ledgr_opening <- function(x, ...) {
  if (!inherits(x, "ledgr_opening")) {
    rlang::abort("`x` must be a ledgr_opening object.", class = "ledgr_invalid_opening")
  }
  n_positions <- length(x$positions)
  cat("ledgr_opening\n")
  cat("==============\n")
  cat("Cash:       ", format(x$cash, scientific = FALSE, trim = TRUE), "\n", sep = "")
  cat("Date:       ", if (is.null(x$date)) "<auto>" else x$date, "\n", sep = "")
  cat("Positions:  ", n_positions, "\n", sep = "")
  if (n_positions > 0L) {
    shown <- paste(utils::head(names(x$positions), 5L), collapse = ", ")
    if (n_positions > 5L) shown <- paste0(shown, ", ...")
    cat("Instruments:", shown, "\n")
  }
  invisible(x)
}

#' Define a reusable ledgr experiment
#'
#' `ledgr_experiment()` bundles a sealed snapshot, strategy, features, opening
#' state and execution options. Construction checks the strategy and builds the
#' function used for every decision. It may load package namespaces and run
#' their hooks. It never calls the strategy or writes a run. With a matching
#' [ledgr_pulse_snapshot()], try `ex$strategy(pulse, params)` to check a single
#' decision. See [ledgr_strategy_preflight()] for checks and limitations.
#'
#' @param snapshot A sealed `ledgr_snapshot`.
#' @param strategy A function with signature `function(ctx, params)`.
#' @param schedule Optional declaration from a `ledgr_schedule_*()` helper.
#'   When supplied, the outer scheduler invokes the strategy only on due
#'   pulses. Omit it for every-pulse or mixed-cadence callbacks.
#' @param asset_state,portfolio_state Flat named lists of typed scalar defaults
#'   for declared strategy state. Asset fields are exposed as ID-named vectors
#'   over each pulse's decision axis; portfolio fields remain scalar.
#' @param features List of `ledgr_indicator`/`ledgr_indicator_bundle` objects, a
#'   single indicator or bundle, or a `ledgr_feature_map`. Compatibility note:
#'   `function(params)` feature factories remain supported for old flat-grid and
#'   advanced exact-ID workflows, but new parameterized feature sweeps should use
#'   `ledgr_feature_map()` with `ledgr_param()`, `ledgr_feature_grid()`,
#'   `ledgr_strategy_grid()`, and `ledgr_grid_cross()`.
#' @param opening A `ledgr_opening` object.
#' @param universe Character vector of instrument IDs, `NULL` for all
#'   instruments in the snapshot, or a rule from [ledgr_universe_members()].
#' @param valuation_policy Optional policy from [ledgr_valuation_stale()]. When
#'   snapshot facts make the experiment availability-aware and it is `NULL`,
#'   `ledgr_valuation_stale()` with its defaults (5 sessions, `"freeze"`) is
#'   used and disclosed as a default. Supplying a policy on a snapshot without
#'   availability facts activates availability-aware execution and requires a
#'   complete declared session calendar.
#' @param corporate_action_policy Corporate-action settlement policy. Defaults
#'   to [ledgr_corporate_actions_research()].
#' @param history_policy Causal history policy from [ledgr_history_policy()].
#'   The default enables five expected sessions of price-input carry, no output
#'   carry, and the default segment guard. It is part of execution identity.
#' @param timing_model Timing model object. Defaults to
#'   `ledgr_timing_next_open()`. The timing model proposes fills; cost models
#'   resolve fill prices and explicit fees.
#' @param cost_model Required ledgr cost model object. Use `ledgr_cost_zero()`
#'   for explicit zero-cost execution. `ledgr_cost_spread_bps()` treats
#'   `spread_bps` as a quoted bid/ask spread: buys cross half the spread above
#'   the reference price and sells cross half the spread below it, so a round
#'   trip crosses approximately `spread_bps` basis points before explicit fees.
#' @param risk_chain Target-risk chain object. Defaults to
#'   `ledgr_risk_none()` for explicit no-risk execution.
#' @param metric_context Optional `ledgr_metric_context` object or scalar
#'   annual risk-free rate shorthand. `NULL` uses the default metric context.
#' @param risk_free_rate Optional shorthand for the annual risk-free rate.
#'   Supply either `metric_context` or `risk_free_rate`, not both.
#' @param quantity_step Optional quantity steps: a numeric vector named by
#'   instrument ID, each value exactly one of `1`, `0.1`, `0.01`, `0.001`,
#'   `1e-4`, `1e-5`, `1e-6` or `1e-7`. [ledgr_target_rebalance()] and
#'   [ledgr_target_adjust()] size a named instrument on that grid; an
#'   instrument that is not named, and every instrument when this is `NULL`,
#'   is sized in whole units. A step is a simulation assumption of the
#'   experiment, not a fact of the data: it is part of execution identity,
#'   and omitting the argument, `NULL` and a step of `1` for every instrument
#'   are the same experiment, as is a step named for an instrument outside
#'   `universe`. There is no unnamed form and no `ledgr_param()`
#'   value. Targets a strategy returns itself, and targets a risk step
#'   transforms, are executed as given and are not put on the grid; the
#'   printed quantity-step line says so. Any other value, an unknown or repeated name
#'   refuses with `ledgr_invalid_quantity_step`.
#' @param helpers An explicitly named list of plain R functions used by
#'   a functional strategy. Supply this argument by its full name. Check
#'   the list with [ledgr_strategy_preflight()] and rebuild it after edits.
#'   Construction stores the reachable definitions with the strategy.
#'   Signal wrappers, indicators and policies do not accept helpers.
#' @param ... Takes no further arguments. The retired controls
#'   `execution_mode`, `event_mode`, `db_live`, `checkpoint_every` and
#'   `telemetry_stride` are refused with class `ledgr_retired_control`: ledgr
#'   runs one execution and write path. Any other argument refuses with
#'   `ledgr_invalid_args`.
#' @return A `ledgr_experiment` object. Its `data_identity$price_basis` field
#'   records `"split_adjusted"` or `NULL` when the sealed bars did not declare
#'   a basis; an availability-aware experiment on undeclared bars runs on the
#'   split-adjusted share-unit model as a disclosed default (see
#'   [ledgr_experiment_plan()]). Distribution-adjusted bars are refused at
#'   construction.
#' @section Articles:
#' Strategy authoring:
#' `vignette("strategy-development", package = "ledgr")`
#' `system.file("doc", "strategy-development.html", package = "ledgr")`
#'
#' Durable experiment stores:
#' `vignette("experiment-store", package = "ledgr")`
#' `system.file("doc", "experiment-store.html", package = "ledgr")`
#'
#' Reproducibility model:
#' `vignette("reproducibility", package = "ledgr")`
#' `system.file("doc", "reproducibility.html", package = "ledgr")`
#' @examples
#' bars <- data.frame(
#'   ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2,
#'   instrument_id = "AAA",
#'   open = c(100, 101, 102),
#'   high = c(101, 102, 103),
#'   low = c(99, 100, 101),
#'   close = c(100, 101, 102),
#'   volume = 1000
#' )
#' snapshot <- ledgr_snapshot_from_df(bars)
#' size_order <- function(price, limit) as.numeric(price < limit)
#' strategy <- function(ctx, params) {
#'   stats::setNames(size_order(ctx$close, params$limit), ctx$universe)
#' }
#' exp <- ledgr_experiment(
#'   snapshot, strategy, helpers = list(size_order = size_order),
#'   opening = ledgr_opening(cash = 100000), cost_model = ledgr_cost_zero()
#' )
#' inherits(exp, "ledgr_experiment")
#' ledgr_snapshot_close(snapshot)
#' @export
ledgr_experiment <- function(snapshot,
                             strategy,
                             features = list(),
                             opening,
                             schedule = NULL,
                             asset_state = list(),
                             portfolio_state = list(),
                             universe = NULL,
                             valuation_policy = NULL,
                             timing_model = ledgr_timing_next_open(),
                             cost_model,
                             risk_chain = ledgr_risk_none(),
                             metric_context = NULL,
                             risk_free_rate = NULL,
                             corporate_action_policy = ledgr_corporate_actions_research(),
                             history_policy = ledgr_history_policy(),
                             quantity_step = NULL,
                             ...,
                             helpers = list()) {
  ledgr_refuse_dots(...names(), ...length(), "ledgr_experiment()")
  if (missing(opening) || is.null(opening)) {
    rlang::abort(
      "`opening` is required because it describes the investor's starting capital. Supply `opening = ledgr_opening(cash = ...)`.",
      class = "ledgr_invalid_experiment"
    )
  }
  if (missing(cost_model) || is.null(cost_model)) {
    ledgr_cost_model_unspecified()
  }
  if (!inherits(snapshot, "ledgr_snapshot")) {
    rlang::abort("`snapshot` must be a ledgr_snapshot object.", class = "ledgr_invalid_experiment")
  }
  if (!is.null(metric_context) && !is.null(risk_free_rate)) {
    rlang::abort(
      "Supply either `metric_context` or `risk_free_rate`, not both.",
      class = "ledgr_invalid_experiment"
    )
  }
  metric_context <- if (!is.null(risk_free_rate)) {
    ledgr_metric_context(risk_free_rate = risk_free_rate)
  } else {
    ledgr_metric_context_resolve(metric_context)
  }
  release <- ledgr_snapshot_hold(snapshot)
  on.exit(release(), add = TRUE)
  opened <- ledgr_snapshot_connection(snapshot)
  if (isTRUE(opened$opened_new)) on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  sealed <- ledgr_experiment_validate_snapshot(snapshot, opened$con)
  price_basis <- sealed$price_basis
  ledgr_validate_corporate_action_policy(corporate_action_policy)
  history_policy <- ledgr_history_policy_normalize(history_policy)
  strategy_state <- ledgr_strategy_state_normalize(asset_state, portfolio_state)

  universe_all <- ledgr_experiment_snapshot_universe(snapshot, opened$con)
  availability <- ledgr_availability_validate_experiment(
    snapshot,
    universe,
    valuation_policy,
    headers = ledgr_fact_headers_read(opened$con, snapshot$snapshot_id)
  )
  if (isTRUE(availability$active) && !is.null(opening$date_civil)) {
    opening$date <- ledgr_snapshot_resolve_civil_boundary(
      snapshot,
      as.Date(opening$date_civil),
      edge = "open"
    )
  }
  # Accounting assumes split-adjusted share units (no split event acts); an
  # undeclared basis runs on that model and is disclosed as an assumed default
  # (LDG-3013). data_identity keeps it undeclared.
  universe_rule <- availability$universe_rule
  execution_universe <- if (is.null(universe_rule)) {
    ledgr_experiment_normalize_universe(universe, universe_all)
  } else {
    universe_all
  }
  ledgr_experiment_validate_strategy(strategy)
  if (!is.null(attr(strategy, "ledgr_schedule", exact = TRUE)) ||
      inherits(strategy, "ledgr_scheduled_strategy")) {
    ledgr_schedule_abort(
      "Supply strategy schedules through the `schedule` argument to `ledgr_experiment()`.",
      "ledgr_schedule_identity_mismatch"
    )
  }
  schedule <- if (is.null(schedule)) NULL else ledgr_schedule_validate(schedule)
  if (!is.null(schedule) && !isTRUE(availability$active)) {
    ledgr_schedule_abort(
      "A strategy schedule requires an availability-aware experiment with declared sessions.",
      "ledgr_schedule_sessions_required"
    )
  }
  admitted <- ledgr_strategy_admit(strategy, helpers)
  strategy <- admitted$fn
  if (!is.null(schedule)) {
    attr(strategy, "ledgr_schedule") <- unclass(schedule)
    class(strategy) <- unique(c("ledgr_scheduled_strategy", class(strategy)))
  }
  features_mode <- ledgr_experiment_validate_features(features)
  features <- ledgr_experiment_copy_features(features, features_mode)
  if (isTRUE(availability$active)) {
    ledgr_availability_validate_features(features, features_mode)
  }

  if (!inherits(opening, "ledgr_opening")) {
    rlang::abort("`opening` must be a ledgr_opening object.", class = "ledgr_invalid_experiment")
  }
  ledgr_experiment_validate_opening(opening, execution_universe)
  # NULL for whole units; otherwise the normalized policy (quantity-step.R).
  step_policy <- ledgr_quantity_step_normalize(quantity_step, universe_all, execution_universe)

  timing_model <- ledgr_experiment_normalize_timing_model(timing_model)
  cost_model <- ledgr_experiment_normalize_cost_model(cost_model)
  risk_chain <- ledgr_experiment_normalize_risk_chain(risk_chain)
  cost_identity <- list(
    cost_model_hash = ledgr_cost_model_hash(cost_model),
    cost_plan = ledgr_cost_model_payload(cost_model)
  )
  risk_identity <- ledgr_config_risk_identity(
    risk_chain_hash = ledgr_risk_chain_hash(risk_chain),
    risk_plan = ledgr_risk_plan_payload(risk_chain)
  )

  out <- list(
      snapshot = snapshot,
      strategy = strategy,
      strategy_admission = admitted,
      schedule = schedule,
      features = features,
      features_mode = features_mode,
      opening = opening,
      universe = execution_universe,
      timing_model = timing_model,
      cost_model = cost_model,
      cost_model_hash = cost_identity$cost_model_hash,
      cost_plan = cost_identity$cost_plan,
      risk_chain = risk_chain,
      risk_chain_hash = risk_identity$risk_chain_hash,
      risk_plan = risk_identity$risk_plan,
      metric_context = metric_context,
      corporate_action_policy = corporate_action_policy,
      history_policy = history_policy,
      strategy_state = strategy_state,
      data_identity = list(price_basis = price_basis),
      # Read once here so runs bind the content hash without reopening (LDG-3004).
      snapshot_hash = sealed$snapshot_hash
    )
  if (isTRUE(availability$active)) {
    out$availability <- list(
      active = TRUE,
      declared_families = availability$declared_families,
      headers = availability$headers,
      execution_timing_version = ledgr_availability_execution_timing_rule_version
    )
    out$universe_rule <- universe_rule
    out$valuation_policy <- availability$valuation_policy
  }
  # A whole-unit experiment carries no step field, so it is the experiment it
  # was before quantity steps existed.
  if (!is.null(step_policy)) out$quantity_step <- step_policy
  structure(out, class = "ledgr_experiment")
}

ledgr_snapshot_resolve_civil_boundary <- function(snapshot,
                                                  value,
                                                  edge = c("open", "close")) {
  edge <- match.arg(edge)
  if (!inherits(value, "Date") || inherits(value, "POSIXt")) {
    return(ledgr_iso_utc(value))
  }
  if (length(value) != 1L || is.na(value)) {
    rlang::abort(
      "A civil boundary must be one non-missing Date.",
      class = c("ledgr_session_boundary_unresolved", "ledgr_invalid_args")
    )
  }
  release <- ledgr_snapshot_hold(snapshot)
  on.exit(release(), add = TRUE)
  column <- if (identical(edge, "open")) "session_open" else "session_close"
  rows <- DBI::dbGetQuery(
    get_connection(snapshot),
    sprintf(
      paste(
        ledgr_sql(get_connection(snapshot), "SELECT venue_id, %s AS boundary FROM {source}snapshot_sessions", format = TRUE),
        "WHERE snapshot_id = ? AND session_date = ? AND status = 'open'",
        "AND %s IS NOT NULL"
      ),
      column,
      column
    ),
    params = list(snapshot$snapshot_id, value)
  )
  if (nrow(rows) != 1L) {
    rlang::abort(
      sprintf(
        "Date %s must resolve to exactly one declared open session; found %d.",
        as.character(value), nrow(rows)
      ),
      class = c("ledgr_session_boundary_unresolved", "ledgr_invalid_args"),
      civil_date = as.character(value),
      match_count = nrow(rows)
    )
  }
  ledgr_iso_utc(as.POSIXct(rows$boundary[[1L]], tz = "UTC"))
}

ledgr_experiment_validate_snapshot <- function(snapshot, con) {
  # Verification requires the sealed header, not the display counts.
  info <- ledgr_snapshot_read_header(con, snapshot$snapshot_id)
  if (!identical(info$status[[1]], "SEALED")) {
    rlang::abort(
      sprintf("`snapshot` must be SEALED; current status is %s.", info$status[[1]]),
      class = "ledgr_invalid_experiment"
    )
  }
  snapshot_hash <- ledgr_snapshot_ensure_verified(
    con,
    snapshot$snapshot_id
  )
  invisible(list(
    price_basis = ledgr_snapshot_execution_price_basis(snapshot, info),
    snapshot_hash = as.character(snapshot_hash)
  ))
}

ledgr_experiment_snapshot_universe <- function(snapshot, con) {
  universe <- DBI::dbGetQuery(
    con,
    ledgr_sql(con, "SELECT instrument_id FROM {source}snapshot_instruments WHERE snapshot_id = ? ORDER BY instrument_id"),
    params = list(snapshot$snapshot_id)
  )$instrument_id
  universe <- as.character(universe)
  universe <- universe[!is.na(universe) & nzchar(universe)]
  if (length(universe) < 1L) {
    rlang::abort("`snapshot` contains no instruments.", class = "ledgr_invalid_experiment")
  }
  universe
}

ledgr_experiment_normalize_universe <- function(universe, universe_all) {
  if (is.null(universe)) {
    return(universe_all)
  }
  if (!is.character(universe) || length(universe) < 1L || anyNA(universe) || any(!nzchar(universe))) {
    rlang::abort("`universe` must be NULL or a non-empty character vector.", class = "ledgr_invalid_experiment")
  }
  if (anyDuplicated(universe)) {
    rlang::abort("`universe` must not contain duplicates.", class = "ledgr_invalid_experiment")
  }
  missing <- setdiff(universe, universe_all)
  if (length(missing) > 0L) {
    rlang::abort(
      sprintf(
        "`universe` contains instruments not present in the snapshot: %s. Available instruments: %s.",
        paste(missing, collapse = ", "),
        paste(universe_all, collapse = ", ")
      ),
      class = "ledgr_invalid_experiment"
    )
  }
  universe
}

ledgr_experiment_validate_strategy <- function(strategy) {
  if (!is.function(strategy)) {
    rlang::abort(
      "`strategy` must be a function with signature function(ctx, params).",
      class = "ledgr_invalid_experiment_strategy"
    )
  }
  args <- names(formals(strategy))
  if (is.null(args)) args <- character()
  if (!identical(args, c("ctx", "params"))) {
    rlang::abort(
      paste0(
        "`strategy` must use signature function(ctx, params) in the v0.1.7 experiment workflow. ",
        "Unsupported signature: function(",
        paste(args, collapse = ", "),
        ")."
      ),
      class = "ledgr_invalid_experiment_strategy"
    )
  }
  invisible(TRUE)
}

ledgr_experiment_validate_features <- function(features) {
  if (is.function(features)) {
    args <- names(formals(features))
    if (is.null(args)) args <- character()
    if (!identical(args, "params")) {
      rlang::abort(
        "`features` functions must have signature function(params).",
        class = "ledgr_invalid_experiment_features"
      )
    }
    return("function")
  }
  if (inherits(features, "ledgr_feature_map")) {
    ledgr_validate_feature_map_object(features)
    return("feature_map")
  }
  ledgr_flatten_feature_list(
    features,
    context = "`features`",
    class = "ledgr_invalid_experiment_features"
  )
  "list"
}

ledgr_experiment_copy_features <- function(features, features_mode) {
  if (identical(features_mode, "function")) {
    return(features)
  }
  if (identical(features_mode, "feature_map")) {
    return(features)
  }
  if (identical(features_mode, "list")) {
    return(ledgr_flatten_feature_list(
      features,
      context = "`features`",
      class = "ledgr_invalid_experiment_features"
    ))
  }
  rlang::abort("Unknown experiment feature mode.", class = "ledgr_invalid_experiment_features")
}

ledgr_experiment_materialize_feature_result <- function(exp, params, feature_params = params) {
  if (!inherits(exp, "ledgr_experiment")) {
    rlang::abort("`exp` must be a ledgr_experiment object.", class = "ledgr_invalid_experiment")
  }
  features <- exp$features
  if (identical(exp$features_mode, "function")) {
    ledgr_validate_feature_factory_params(params, feature_params)
    features <- features(params)
  }
  mode <- ledgr_experiment_validate_features(features)
  if (identical(mode, "feature_map")) {
    ledgr_validate_feature_params_for_declarations(features, feature_params)
    alias_identity_map <- ledgr_alias_identity_map_from_feature_map(features)
    features <- ledgr_resolve_feature_map(features, feature_params = feature_params)
    alias_storage <- ledgr_alias_map_storage(
      ledgr_alias_map_from_feature_map(features),
      identity_map = alias_identity_map
    )
    return(c(
      list(features = ledgr_feature_map_indicators(features)),
      alias_storage
    ))
  }
  if (!identical(mode, "list")) {
    rlang::abort(
      "`features` must resolve to a list of ledgr_indicator objects.",
      class = "ledgr_invalid_experiment_features"
    )
  }
  features <- ledgr_flatten_feature_list(
    features,
    context = "`features`",
    class = "ledgr_invalid_experiment_features"
  )
  c(
    list(features = features),
    ledgr_alias_map_storage(NULL)
  )
}

ledgr_experiment_materialize_features <- function(exp, params, feature_params = params) {
  ledgr_experiment_materialize_feature_result(exp, params, feature_params = feature_params)$features
}

ledgr_validate_feature_factory_params <- function(params, feature_params) {
  if (length(feature_params) < 1L || identical(feature_params, params)) {
    return(invisible(TRUE))
  }
  ledgr_abort_feature_factory_feature_params()
}

ledgr_validate_feature_factory_grid <- function(exp, param_grid) {
  if (!inherits(exp, "ledgr_experiment") || !identical(exp$features_mode, "function")) {
    return(invisible(TRUE))
  }
  if (!inherits(param_grid, "ledgr_executable_grid")) {
    return(invisible(TRUE))
  }
  has_feature_params <- vapply(param_grid$params, function(params) {
    is.list(params) && !is.data.frame(params) && is.list(params$feature_params) && length(params$feature_params) > 0L
  }, logical(1))
  if (any(has_feature_params)) {
    ledgr_abort_feature_factory_feature_params()
  }
  invisible(TRUE)
}

ledgr_abort_feature_factory_feature_params <- function() {
  rlang::abort(
    paste(
      "Feature factories use strategy parameters and cannot receive separate `feature_params`.",
      "Use `ledgr_feature_map()` with active aliases plus `ledgr_feature_grid()`, `ledgr_strategy_grid()`, and `ledgr_grid_cross()` for parameterized feature sweeps,",
      "or keep feature-factory inputs in the strategy grid."
    ),
    class = c(
      "ledgr_legacy_feature_factory_feature_params_unsupported",
      "ledgr_invalid_executable_grid",
      "ledgr_invalid_args"
    )
  )
}

ledgr_experiment_validate_opening <- function(opening, universe) {
  if (length(opening$positions) > 0L) {
    missing <- setdiff(names(opening$positions), universe)
    if (length(missing) > 0L) {
      rlang::abort(
        sprintf("`opening` positions contain instruments outside `universe`: %s.", paste(missing, collapse = ", ")),
        class = "ledgr_invalid_experiment"
      )
    }
  }
  invisible(TRUE)
}

#' Print a ledgr experiment
#'
#' @param x A `ledgr_experiment` object.
#' @param ... Unused.
#' @return The input object, invisibly.
#' @export
print.ledgr_experiment <- function(x, ...) {
  if (!inherits(x, "ledgr_experiment")) {
    rlang::abort("`x` must be a ledgr_experiment object.", class = "ledgr_invalid_experiment")
  }
  feature_desc <- if (identical(x$features_mode, "function")) {
    "function(params)"
  } else if (identical(x$features_mode, "feature_map")) {
    paste0(length(x$features$aliases), " mapped")
  } else {
    paste0(length(x$features), " fixed")
  }
  cat("ledgr_experiment\n")
  cat("================\n")
  cat("Snapshot ID: ", x$snapshot$snapshot_id, "\n", sep = "")
  cat("Database:    ", x$snapshot$db_path, "\n", sep = "")
  cat("Universe:    ", length(x$universe), " instrument", if (length(x$universe) == 1L) "" else "s", "\n", sep = "")
  cat("Features:    ", feature_desc, "\n", sep = "")
  cat("Opening:     cash=", format(x$opening$cash, scientific = FALSE, trim = TRUE),
      ", positions=", length(x$opening$positions), "\n", sep = "")
  cat(
    "Costs:       supplied; ",
    gsub("\n", "; ", ledgr_cost_describe(x$cost_model), fixed = TRUE),
    "\n",
    sep = ""
  )
  cat(ledgr_quantity_step_lines(x$quantity_step), sep = "\n")
  cat("Clock:       ", if (isTRUE(x$availability$active)) "declared_sessions" else "bar_native", "\n", sep = "")
  cat(
    "Price basis: ",
    if (is.null(x$data_identity$price_basis) && !isTRUE(x$availability$active)) {
      "<undeclared>"
    } else {
      basis <- ledgr_price_basis_label(x$data_identity$price_basis, TRUE)
      ledgr_price_basis_display(basis$value, basis$default)
    },
    "\n",
    sep = ""
  )
  # The valuation stale-mark horizon and the history policy follow the price
  # basis, as the plan discloses them (LDG-3081).
  cat(ledgr_experiment_plan_policy_lines(ledgr_experiment_plan(x), width = 13L), sep = "")
  cat("Metrics:     ", ledgr_calendar_display(x$metric_context$calendar), "\n", sep = "")
  strategy_schedule <- x$schedule %||% ledgr_strategy_schedule_declaration(x$strategy)
  cat(
    "Strategy schedule: ",
    ledgr_strategy_schedule_label(strategy_schedule),
    "\n",
    sep = ""
  )
  invisible(x)
}

#' Create opening state from a broker adapter
#'
#' This is a reserved adapter hook for the experiment-first workflow. v0.1.7
#' does not ship broker integrations; unsupported objects fail clearly instead
#' of opening network connections or guessing adapter semantics.
#'
#' @param x Broker adapter object.
#' @param ... Reserved for future adapter methods.
#' @return A `ledgr_opening` object for supported adapters.
#' @examples
#' try(ledgr_opening_from_broker(list()), silent = TRUE)
#' @export
ledgr_opening_from_broker <- function(x, ...) {
  rlang::abort(
    "`ledgr_opening_from_broker()` is a reserved adapter hook. v0.1.7 does not ship built-in broker adapters; use `ledgr_opening()` for explicit opening state.",
    class = "ledgr_broker_adapter_not_supported"
  )
}
