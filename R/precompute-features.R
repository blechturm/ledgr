#' Precompute feature payloads for a parameter grid
#'
#' `ledgr_precompute_features()` resolves the feature definitions required by a
#' parameter grid, deduplicates identical indicators by fingerprint, computes
#' their series once against a sealed snapshot, and returns a typed payload for
#' future sweep execution.
#'
#' The payload is validated by `ledgr_sweep()` against the snapshot hash,
#' universe, scoring range, causal-history identity, feature engine version,
#' grid labels, and resolved feature fingerprints. Use it for larger exploratory grids; `ledgr_sweep()`
#' warns when more than 20 combinations run without precomputed features.
#'
#' The payload is computed through the same causal history substrate, history
#' policy and calculation bounds as the experiment's runs and sweeps: feature
#' state starts at the substrate's data start, whatever the scoring start. For
#' a fixed basket this includes sealed bars before a dated opening. The payload
#' records its causal axis (data start, first calculated session, cutoff and
#' session stamps). A sweep reuses it only when that axis, the cutoff, the
#' history policy, the snapshot and every candidate's feature identity match
#' exactly; otherwise it refuses before any candidate runs. A bar-native
#' payload never serves a declared-session sweep, nor the reverse.
#'
#' A payload never serves an experiment with a different execution-clock kind.
#'
#' @section Articles:
#' Exploratory sweeps and promotion:
#' `vignette("sweeps", package = "ledgr")`
#' `system.file("doc", "sweeps.html", package = "ledgr")`
#'
#' @param exp A `ledgr_experiment` object.
#' @param param_grid An ordinary rectangular data frame, a
#'   `ledgr_strategy_grid`, or a `ledgr_executable_grid`.
#' @param start Optional scoring-range start. Defaults to the experiment's opening
#'   date, or to the snapshot start when the opening is undated.
#' @param end Optional scoring-range end. Defaults to the snapshot end.
#' @return A `ledgr_precomputed_features` object.
#' @examples
#' bars <- data.frame(
#'   ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:4,
#'   instrument_id = "AAA",
#'   open = 100:104,
#'   high = 101:105,
#'   low = 99:103,
#'   close = 100:104,
#'   volume = 1000
#' )
#' snapshot <- ledgr_snapshot_from_df(bars)
#' strategy <- function(ctx, params) ctx$flat()
#' exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, features = list(ledgr_ind_sma(2)), cost_model = ledgr_cost_zero())
#' grid <- data.frame(qty = c(1, 2))
#' features <- ledgr_precompute_features(exp, grid)
#' print(features)
#' ledgr_snapshot_close(snapshot)
#' @export
ledgr_precompute_features <- function(exp, param_grid, start = NULL, end = NULL) {
  ledgr_rng_force_args()
  ledgr_rng_preserve_caller(ledgr_precompute_features_impl(
    exp = exp,
    param_grid = param_grid,
    start = start,
    end = end
  ))
}

ledgr_precompute_features_impl <- function(exp, param_grid, start, end) {
  if (!inherits(exp, "ledgr_experiment")) {
    rlang::abort("`exp` must be a ledgr_experiment object.", class = "ledgr_invalid_args")
  }
  param_grid <- ledgr_executable_grid_normalize(param_grid)
  ledgr_validate_feature_factory_grid(exp, param_grid)
  release <- ledgr_snapshot_hold(exp$snapshot)
  on.exit(release(), add = TRUE)

  ledgr_snapshot_ensure_handle(exp$snapshot, expected_root = exp$snapshot_hash)
  meta <- ledgr_precompute_snapshot_meta(exp$snapshot)
  range <- ledgr_precompute_scoring_range(
    meta,
    start = start %||% ledgr_experiment_scoring_start(exp, meta$start),
    end = end,
    exp = exp
  )
  resolved <- ledgr_precompute_resolve_grid(exp, param_grid)
  unique_defs <- resolved$unique_defs
  feature_engine_version <- ledgr_feature_engine_version()
  substrate <- ledgr_history_substrate_for_experiment(
    exp, meta,
    end = range$scoring_end,
    coverage_start = range$scoring_start
  )
  calculation_start <- ledgr_history_calculation_start(substrate)
  values <- ledgr_history_compute_feature_series(
    substrate, unique_defs,
    calculation_start = calculation_start,
    calculation_end = range$scoring_end
  )
  available <- ledgr_precompute_available_counts(
    substrate$instrument_ids,
    substrate$bars$observed,
    substrate$axis,
    range$scoring_start
  )
  planes <- attr(values, "ledgr_feature_planes")
  projection <- ledgr_projection_from_feature_matrix(
    feature_matrix = values,
    universe = exp$universe,
    pulses_posix = substrate$axis,
    feature_engine_version = feature_engine_version,
    definitions = unique_defs
  )
  rm(values)
  payload <- ledgr_history_precompute_payload(
    projection$feature_values, planes, unique_defs, substrate$instrument_ids
  )
  history_axis <- ledgr_precompute_history_axis(
    substrate, calculation_start, range$scoring_end, projection$pulses_iso
  )
  warmup <- ledgr_precompute_warmup_table(resolved$candidates, available)

  out <- list(
    snapshot_id = exp$snapshot$snapshot_id,
    snapshot_hash = meta$snapshot_hash,
    universe = exp$universe,
    history_identity = ledgr_history_policy_identity(exp$history_policy),
    scoring_range = list(start = range$scoring_start, end = range$scoring_end),
    feature_engine_version = feature_engine_version,
    grid_labels = param_grid$labels,
    feature_union = ledgr_precompute_feature_union(unique_defs),
    candidate_features = resolved$candidate_features,
    definitions = resolved$definitions,
    warmup = warmup,
    projection = projection,
    payload = payload,
    history_axis = history_axis,
    clock_kind = substrate$clock_kind
  )
  structure(out, class = c("ledgr_precomputed_features", "list"))
}

#' Print a precomputed feature payload
#'
#' @param x A `ledgr_precomputed_features` object.
#' @param ... Unused.
#' @return The input object, invisibly.
#' @export
print.ledgr_precomputed_features <- function(x, ...) {
  if (!inherits(x, "ledgr_precomputed_features")) {
    rlang::abort("`x` must be a ledgr_precomputed_features object.", class = "ledgr_invalid_args")
  }
  cat("ledgr_precomputed_features\n")
  cat("===========================\n")
  cat("Snapshot:   ", x$snapshot_id, "\n", sep = "")
  cat("Candidates: ", length(x$grid_labels), "\n", sep = "")
  cat("Features:   ", nrow(x$feature_union), "\n", sep = "")
  cat("Universe:   ", paste(x$universe, collapse = ", "), "\n", sep = "")
  cat("Scoring:    ", x$scoring_range$start, " to ", x$scoring_range$end, "\n", sep = "")
  invisible(x)
}

ledgr_validate_precomputed_features <- function(precomputed,
                                                exp,
                                                param_grid,
                                                start = NULL,
                                                end = NULL,
                                                window = NULL,
                                                resolve_features = TRUE) {
  if (!inherits(precomputed, "ledgr_precomputed_features")) {
    rlang::abort("`precomputed_features` must be a ledgr_precomputed_features object.", class = "ledgr_invalid_precomputed_features")
  }
  if (!inherits(exp, "ledgr_experiment")) {
    rlang::abort("`exp` must be a ledgr_experiment object.", class = "ledgr_invalid_args")
  }
  param_grid <- ledgr_executable_grid_normalize(param_grid)

  window <- ledgr_experiment_window_resolve(exp, window)
  meta <- ledgr_precompute_snapshot_meta(exp$snapshot)
  range <- if (is.null(window)) {
    ledgr_precompute_scoring_range(
      meta,
      start = start %||% ledgr_experiment_scoring_start(exp, meta$start),
      end = end,
      exp = exp
    )
  } else {
    ledgr_precompute_scoring_range(
      meta,
      start = window$scoring_start_utc,
      end = window$scoring_end_utc,
      exp = exp
    )
  }
  if (!identical(precomputed$snapshot_hash, meta$snapshot_hash)) {
    rlang::abort("`precomputed_features` was built for a different snapshot hash.", class = "ledgr_precomputed_snapshot_mismatch")
  }
  if (!identical(precomputed$universe, exp$universe)) {
    rlang::abort("`precomputed_features` universe does not match the experiment universe.", class = "ledgr_precomputed_universe_mismatch")
  }
  expected_history <- ledgr_history_policy_identity(exp$history_policy)
  if (!identical(precomputed$history_identity, expected_history)) {
    rlang::abort(
      paste(
        "`precomputed_features` causal-history identity does not match the",
        "experiment. Rerun ledgr_precompute_features()."
      ),
      class = c(
        "ledgr_precomputed_history_mismatch",
        "ledgr_precomputed_feature_mismatch"
      )
    )
  }
  ledgr_precompute_validate_window_coverage(precomputed, range, window)
  if (!identical(precomputed$grid_labels, param_grid$labels)) {
    rlang::abort("`precomputed_features` candidate labels do not match `param_grid`.", class = "ledgr_precomputed_grid_mismatch")
  }
  if (!identical(
    precomputed$feature_engine_version,
    ledgr_feature_engine_version()
  )) {
    rlang::abort(
      "`precomputed_features` was built with a different feature engine version. Rerun ledgr_precompute_features().",
      class = "ledgr_precomputed_engine_mismatch"
    )
  }
  expected_clock <- if (isTRUE(exp$availability$active)) {
    "declared_sessions"
  } else {
    "bar_native"
  }
  if (!identical(precomputed$clock_kind, expected_clock)) {
    rlang::abort(
      "`precomputed_features` was built for a different execution clock.",
      class = "ledgr_precomputed_feature_mismatch"
    )
  }
  inputs <- ledgr_precompute_inputs(exp, param_grid)
  stored <- precomputed$candidate_features
  if (!identical(stored$candidate_label, param_grid$labels) ||
      !identical(stored$candidate_row, seq_along(inputs$pairs)) ||
      !identical(stored$params_hash, inputs$strategy) ||
      !identical(stored$feature_params_hash, inputs$feature) ||
      !identical(stored$params, lapply(inputs$pairs, `[[`, "strategy_params"), num.eq = FALSE) ||
      !identical(stored$feature_params, lapply(inputs$pairs, `[[`, "feature_params"), num.eq = FALSE)) {
    rlang::abort(
      "`precomputed_features` candidate parameter hashes do not match `param_grid`.",
      class = "ledgr_precomputed_feature_mismatch"
    )
  }

  if (!isTRUE(resolve_features)) {
    return(invisible(TRUE))
  }

  resolved <- ledgr_precompute_resolve_grid(exp, param_grid, inputs)
  if (!identical(precomputed$definitions, resolved$definitions, num.eq = FALSE) ||
      !identical(stored$definition_links, resolved$candidate_features$definition_links) ||
      !identical(stored$feature_ids, resolved$candidate_features$feature_ids) ||
      !identical(stored$feature_set_hash, resolved$candidate_features$feature_set_hash) ||
      !identical(stored$status, resolved$candidate_features$status) ||
      !identical(names(precomputed$projection$feature_values) %||% character(),
                 vapply(resolved$definitions, `[[`, "", "id", USE.NAMES = FALSE))) {
    rlang::abort("Precomputed indicator definitions changed.", class = "ledgr_precomputed_feature_mismatch")
  }
  current_candidates <- resolved$candidate_features
  stored_candidates <- precomputed$candidate_features
  # Keep this candidate-local so the refusal names the first offending
  # candidate without resolving the grid or scanning either table again.
  for (i in seq_len(nrow(current_candidates))) {
    fingerprints_match <- identical(
      stored_candidates$feature_fingerprints[[i]],
      current_candidates$feature_fingerprints[[i]]
    )
    alias_map_hash_matches <- identical(
      stored_candidates$alias_map_hash[[i]],
      current_candidates$alias_map_hash[[i]]
    )
    alias_map_matches <- identical(stored_candidates$alias_map[[i]], current_candidates$alias_map[[i]]) &&
      identical(stored_candidates$alias_identity_map[[i]], current_candidates$alias_identity_map[[i]])
    if (!fingerprints_match || !alias_map_hash_matches || !alias_map_matches) {
      rlang::abort(
        sprintf(
          paste(
            "`precomputed_features` candidate '%s' no longer matches its",
            "resolved feature fingerprints and alias map. Rerun",
            "ledgr_precompute_features()."
          ),
          param_grid$labels[[i]]
        ),
        class = "ledgr_precomputed_feature_mismatch"
      )
    }
  }
  required <- sort(unique(unlist(lapply(resolved$candidates, function(candidate) {
    vapply(candidate$feature_defs, ledgr_feature_def_fingerprint, character(1))
  }), use.names = FALSE)), method = "radix")
  available <- sort(
    unique(as.character(precomputed$feature_union$fingerprint)),
    method = "radix"
  )
  missing <- setdiff(required, available)
  if (length(missing) > 0L) {
    rlang::abort(
      sprintf("`precomputed_features` does not cover required feature fingerprint(s): %s.", paste(missing, collapse = ", ")),
      class = "ledgr_precomputed_feature_mismatch"
    )
  }

  invisible(resolved)
}

ledgr_precompute_validate_history_axis <- function(precomputed, expected) {
  stored <- precomputed$history_axis
  fields <- c("data_start_utc", "calculation_start_utc", "cutoff_utc", "sessions", "axis_hash")
  same <- vapply(fields, function(field) identical(stored[[field]], expected[[field]]), logical(1))
  if (!all(same)) {
    changed <- fields[!same]
    rlang::abort(
      sprintf(
        paste(
          "`precomputed_features` was prepared on a different causal axis",
          "(%s). Rerun ledgr_precompute_features() for this range."
        ),
        paste(changed, collapse = ", ")
      ),
      class = if (any(changed %in% c("calculation_start_utc", "cutoff_utc"))) {
        c("ledgr_precomputed_range_mismatch", "ledgr_precomputed_feature_mismatch")
      } else {
        c("ledgr_precomputed_history_mismatch", "ledgr_precomputed_feature_mismatch")
      },
      changed_fields = changed
    )
  }
  invisible(TRUE)
}

ledgr_precompute_validate_window_coverage <- function(precomputed, range, window = NULL) {
  if (!is.null(precomputed$history_axis)) {
    # Availability payloads carry their exact cutoff and calculation start;
    # the sweep checks them against its own prepared axis before any
    # candidate runs.
    return(invisible(TRUE))
  }
  if (is.null(window)) {
    if (!identical(precomputed$scoring_range$start, range$scoring_start) ||
        !identical(precomputed$scoring_range$end, range$scoring_end)) {
      rlang::abort("`precomputed_features` scoring range does not match the requested sweep range.", class = "ledgr_precomputed_range_mismatch")
    }
    return(invisible(TRUE))
  }

  pre_scoring_start <- ledgr_precompute_posix(precomputed$scoring_range$start)
  pre_scoring_end <- ledgr_precompute_posix(precomputed$scoring_range$end)
  req_scoring_start <- ledgr_precompute_posix(range$scoring_start)
  req_scoring_end <- ledgr_precompute_posix(range$scoring_end)
  if (req_scoring_start < pre_scoring_start || req_scoring_end > pre_scoring_end) {
    rlang::abort(
      "`precomputed_features` scoring range does not cover the requested fold scoring window.",
      class = "ledgr_precomputed_range_mismatch"
    )
  }
  # A window may consume only the scoring range whose preparation produced the
  # payload. History itself starts at the shared substrate data boundary.
  if (!identical(as.numeric(req_scoring_start), as.numeric(pre_scoring_start))) {
    rlang::abort(
      sprintf(
        paste(
          "`precomputed_features` starts its scoring range at %s, but the",
          "window scores from %s. Precompute with `start` equal to the",
          "window's scoring start."
        ),
        ledgr_walk_forward_iso(pre_scoring_start),
        ledgr_walk_forward_iso(req_scoring_start)
      ),
      class = "ledgr_precomputed_range_mismatch"
    )
  }
  invisible(TRUE)
}

ledgr_precompute_posix <- function(x) {
  as.POSIXct(ledgr_iso_utc(x), tz = "UTC", format = "%Y-%m-%dT%H:%M:%SZ")
}

ledgr_warn_large_grid_without_precomputed_features <- function(param_grid, precomputed_features, threshold = 20L) {
  if (!inherits(param_grid, "ledgr_executable_grid") || !is.null(precomputed_features)) {
    return(invisible(FALSE))
  }
  if (length(param_grid$params) > threshold) {
    rlang::warn(
      sprintf(
        "Parameter grid has %d combinations and no precomputed features. Use ledgr_precompute_features(exp, param_grid) to compute shared feature series once.",
        length(param_grid$params)
      ),
      class = "ledgr_missing_precomputed_features_warning"
    )
    return(invisible(TRUE))
  }
  invisible(FALSE)
}

ledgr_precompute_snapshot_meta <- function(snapshot) {
  info <- ledgr_feature_snapshot_header(snapshot)
  snapshot_hash <- info$snapshot_hash[[1L]]
  if (!is.character(snapshot_hash) || length(snapshot_hash) != 1L || is.na(snapshot_hash) || !nzchar(snapshot_hash)) {
    rlang::abort("`snapshot` must have a stored snapshot_hash.", class = "ledgr_invalid_snapshot")
  }
  metadata <- ledgr_snapshot_info_parse_meta(info$meta_json[[1L]])
  start <- ledgr_snapshot_info_meta_chr(metadata, "start_date")
  end <- ledgr_snapshot_info_meta_chr(metadata, "end_date")
  if (!is.character(start) || length(start) != 1L || is.na(start) || !nzchar(start) ||
      !is.character(end) || length(end) != 1L || is.na(end) || !nzchar(end)) {
    rlang::abort("`snapshot` must provide start/end metadata.", class = "ledgr_invalid_snapshot")
  }
  list(snapshot_hash = snapshot_hash, start = ledgr_normalize_ts_utc(start), end = ledgr_normalize_ts_utc(end))
}

# The scoring start an experiment declares without an explicit window: its
# opening date, or NULL for the snapshot start. Durable runs, sweeps and
# feature precompute share it so every entry point evaluates from one pulse.
# An opening date before the snapshot start begins at the snapshot start, as a
# durable run's bar fetch does, when `snapshot_start` is supplied.
ledgr_experiment_scoring_start <- function(exp, snapshot_start = NULL) {
  date <- exp$opening$date
  if (is.null(date) || is.null(snapshot_start)) {
    return(date)
  }
  date_posix <- as.POSIXct(ledgr_normalize_ts_utc(date), tz = "UTC", format = "%Y-%m-%dT%H:%M:%SZ")
  start_posix <- as.POSIXct(ledgr_normalize_ts_utc(snapshot_start), tz = "UTC", format = "%Y-%m-%dT%H:%M:%SZ")
  if (date_posix < start_posix) snapshot_start else date
}

# Bars carry their session-close stamp, so a boundary given as the first or
# last sealed date (midnight of the first date, or late on the last) names the
# first or last session: it resolves to the sealed start or end. A boundary on
# any date outside the sealed range refuses and names the range.
ledgr_sealed_range_window <- function(start, end, snapshot_start, snapshot_end, what, class) {
  first_date <- as.Date(snapshot_start, tz = "UTC")
  last_date <- as.Date(snapshot_end, tz = "UTC")
  if (as.Date(start, tz = "UTC") < first_date || as.Date(end, tz = "UTC") > last_date) {
    rlang::abort(
      sprintf(
        "%s %s to %s must lie inside the sealed snapshot range %s to %s.",
        what, format(as.Date(start, tz = "UTC")), format(as.Date(end, tz = "UTC")),
        format(first_date), format(last_date)
      ),
      class = class
    )
  }
  if (start < snapshot_start) start <- snapshot_start
  if (end > snapshot_end) end <- snapshot_end
  list(start = start, end = end)
}

ledgr_precompute_scoring_range <- function(meta, start = NULL, end = NULL,
                                           exp = NULL) {
  if (!is.null(exp) && isTRUE(exp$availability$active)) {
    if (inherits(start, "Date") && !inherits(start, "POSIXt")) {
      start <- ledgr_snapshot_resolve_civil_boundary(
        exp$snapshot,
        start,
        edge = "open"
      )
    }
    if (inherits(end, "Date") && !inherits(end, "POSIXt")) {
      end <- ledgr_snapshot_resolve_civil_boundary(
        exp$snapshot,
        end,
        edge = "close"
      )
    }
  }
  scoring_start <- if (is.null(start)) meta$start else ledgr_iso_utc(start)
  scoring_end <- if (is.null(end)) meta$end else ledgr_iso_utc(end)
  start_posix <- as.POSIXct(scoring_start, tz = "UTC", format = "%Y-%m-%dT%H:%M:%SZ")
  end_posix <- as.POSIXct(scoring_end, tz = "UTC", format = "%Y-%m-%dT%H:%M:%SZ")
  meta_start <- as.POSIXct(meta$start, tz = "UTC", format = "%Y-%m-%dT%H:%M:%SZ")
  meta_end <- as.POSIXct(meta$end, tz = "UTC", format = "%Y-%m-%dT%H:%M:%SZ")
  if (start_posix > end_posix) {
    rlang::abort("`start` must be <= `end`.", class = "ledgr_invalid_precompute_range")
  }
  sealed <- ledgr_sealed_range_window(
    start_posix, end_posix, meta_start, meta_end,
    "Precompute scoring range", "ledgr_invalid_precompute_range"
  )
  if (!identical(as.numeric(sealed$start), as.numeric(start_posix))) scoring_start <- meta$start
  if (!identical(as.numeric(sealed$end), as.numeric(end_posix))) scoring_end <- meta$end
  list(scoring_start = scoring_start, scoring_end = scoring_end)
}

ledgr_precompute_fetch_bars_frame <- function(snapshot, universe, start, end) {
  release <- ledgr_snapshot_hold(snapshot)
  on.exit(release(), add = TRUE)
  con <- get_connection(snapshot)
  placeholders <- paste(rep("?", length(universe)), collapse = ", ")
  rows <- DBI::dbGetQuery(
    con,
    sprintf(
      ledgr_sql(con, "
      SELECT instrument_id, ts_utc, open, high, low, close, volume
      FROM {source}snapshot_bars
      WHERE snapshot_id = ?
        AND instrument_id IN (%s)
        AND ts_utc >= ?
        AND ts_utc <= ?
      ORDER BY instrument_id, ts_utc
      ", format = TRUE),
      placeholders
    ),
    params = c(list(snapshot$snapshot_id), as.list(universe), list(start, end))
  )
  if (nrow(rows) == 0L) {
    rlang::abort("No snapshot bars cover the requested precompute range.", class = "ledgr_precomputed_coverage_error")
  }
  rows$instrument_id <- as.character(rows$instrument_id)
  rows$ts_utc <- as.POSIXct(rows$ts_utc, tz = "UTC")
  rows
}

ledgr_precompute_inputs <- function(exp, param_grid) {
  keys <- ledgr_feature_scalar_keys(exp$features)
  # One admission per distinct record position. Their shapes are unrelated.
  pairs <- lapply(param_grid$params, function(x) {
    list(strategy_params = ledgr_parameter_value(ledgr_grid_candidate_strategy_params(x)),
         feature_params = ledgr_effective_features(exp$features, ledgr_grid_candidate_feature_params(x), keys))
  })
  strategy <- vapply(pairs, function(x) ledgr_parameter_hash(x$strategy_params, "strategy"), "")
  feature <- vapply(pairs, function(x) ledgr_parameter_hash(x$feature_params, "feature"), "")
  key <- paste0(strategy, feature)
  j <- anyDuplicated(key)
  if (j) {
    i <- match(key[[j]], key)
    if (!identical(pairs[[i]], pairs[[j]], num.eq = FALSE)) {
      rlang::abort("Distinct inputs produced the same fingerprint pair.", class = "ledgr_internal_error")
    }
    rlang::abort(sprintf("Grid rows %d and %d have identical effective parameters.", i, j),
                 class = c("ledgr_duplicate_effective_candidate", "ledgr_invalid_grid", "ledgr_invalid_args"),
                 rows = c(i, j))
  }
  list(pairs = pairs, strategy = strategy, feature = feature)
}

# Refusals are about the submitted grid, never a failed trial.
ledgr_grid_error <- function(e) {
  if (inherits(e, c("ledgr_invalid_parameter_value", "ledgr_invalid_parameter_capture",
                    "ledgr_identity_encoding_unsupported", "ledgr_duplicate_effective_candidate",
                    "ledgr_internal_error", "ledgr_seed_rule_mismatch"))) stop(e)
  e
}

ledgr_sweep_definitions <- function(defs) {
  # Only declarations, never functions, worker environments or source code.
  unname(lapply(defs, function(d) {
    list(id = d$id, fingerprint = ledgr_feature_def_fingerprint(d),
         params_hash = ledgr_parameter_hash(d$params, "indicator"), params = d$params)
  }))
}


ledgr_precompute_resolve_grid <- function(exp, param_grid, inputs = ledgr_precompute_inputs(exp, param_grid)) {
  ledgr_resolve_feature_candidates(exp, param_grid, stop_on_error = TRUE, inputs = inputs)
}

ledgr_resolve_feature_candidates <- function(exp, param_grid, stop_on_error = FALSE,
                                             inputs = ledgr_precompute_inputs(exp, param_grid)) {
  if (!inherits(exp, "ledgr_experiment")) {
    rlang::abort("`exp` must be a ledgr_experiment object.", class = "ledgr_invalid_experiment")
  }
  if (!inherits(param_grid, "ledgr_executable_grid")) {
    rlang::abort("`param_grid` must be a normalized executable grid.", class = "ledgr_invalid_args")
  }
  if (!is.logical(stop_on_error) || length(stop_on_error) != 1L || is.na(stop_on_error)) {
    rlang::abort("`stop_on_error` must be TRUE or FALSE.", class = "ledgr_invalid_args")
  }

  candidates <- vector("list", length(param_grid$params))
  candidate_labels <- character(length(param_grid$params))
  statuses <- character(length(param_grid$params))
  error_classes <- character(length(param_grid$params))
  error_msgs <- character(length(param_grid$params))
  feature_ids <- vector("list", length(param_grid$params))
  feature_fingerprints <- vector("list", length(param_grid$params))
  feature_set_hashes <- character(length(param_grid$params))
  feature_params <- vector("list", length(param_grid$params))
  strategy_params <- vector("list", length(param_grid$params))
  alias_maps <- vector("list", length(param_grid$params))
  alias_identity_maps <- vector("list", length(param_grid$params))
  alias_map_hash <- character(length(param_grid$params))
  alias_map_version <- integer(length(param_grid$params))
  for (i in seq_along(param_grid$params)) {
    params <- inputs$pairs[[i]]
    label <- param_grid$labels[[i]]
    candidate_labels[[i]] <- label
    feature_params[[i]] <- ledgr_grid_candidate_feature_params(params)
    strategy_params[[i]] <- ledgr_grid_candidate_strategy_params(params)
    resolved <- tryCatch(
      ledgr_resolve_candidate_features(exp, params, label),
      error = function(e) {
        if (isTRUE(stop_on_error)) stop(e)
        ledgr_grid_error(e)
      }
    )
    if (inherits(resolved, "error")) {
      candidates[[i]] <- list(label = label, params = params, feature_defs = list(), fingerprints = character(), error = resolved)
      statuses[[i]] <- "failed"
      error_classes[[i]] <- ledgr_condition_class(resolved)
      error_msgs[[i]] <- conditionMessage(resolved)
      feature_ids[[i]] <- character()
      feature_fingerprints[[i]] <- character()
      feature_set_hashes[[i]] <- NA_character_
      alias_maps[i] <- list(NULL)
      alias_identity_maps[i] <- list(NULL)
      alias_map_hash[[i]] <- NA_character_
      alias_map_version[[i]] <- NA_integer_
    } else {
      candidates[[i]] <- resolved
      statuses[[i]] <- "ok"
      error_classes[[i]] <- NA_character_
      error_msgs[[i]] <- NA_character_
      feature_ids[[i]] <- resolved$feature_ids
      feature_fingerprints[[i]] <- resolved$fingerprints
      feature_set_hashes[[i]] <- resolved$feature_set_hash
      alias_maps[i] <- list(resolved$alias_map)
      alias_identity_maps[i] <- list(resolved$alias_identity_map)
      alias_map_hash[[i]] <- resolved$alias_map_hash
      alias_map_version[[i]] <- resolved$alias_map_version
    }
  }
  unique_defs <- ledgr_precompute_unique_feature_defs(candidates)
  definitions <- ledgr_sweep_definitions(unique_defs)
  fingerprints <- vapply(definitions, `[[`, "", "fingerprint")
  widths <- lengths(feature_fingerprints)
  links <- match(unlist(feature_fingerprints, use.names = FALSE), fingerprints)
  list(
    candidates = candidates,
    unique_defs = unique_defs,
    definitions = definitions,
    candidate_features = tibble::tibble(
      definition_links = unname(split(links, factor(rep.int(seq_along(widths), widths),
                                                    levels = seq_along(widths)))),
      candidate_label = candidate_labels,
      candidate_row = seq_along(candidate_labels),
      params_hash = inputs$strategy,
      feature_params_hash = inputs$feature,
      status = statuses,
      error_class = error_classes,
      error_msg = error_msgs,
      feature_params = feature_params,
      params = strategy_params,
      feature_ids = feature_ids,
      feature_fingerprints = feature_fingerprints,
      feature_set_hash = feature_set_hashes,
      alias_map = alias_maps,
      alias_identity_map = alias_identity_maps,
      alias_map_hash = alias_map_hash,
      alias_map_version = alias_map_version
    )
  )
}

ledgr_resolve_candidate_features <- function(exp, params, candidate_label = NULL) {
  feature_result <- ledgr_experiment_materialize_feature_result(
    exp,
    params = ledgr_grid_candidate_strategy_params(params),
    feature_params = ledgr_grid_candidate_feature_params(params)
  )
  feature_defs <- ledgr_precompute_feature_defs_from_indicators(feature_result$features)
  if (isTRUE(exp$availability$active)) {
    feature_defs <- lapply(feature_defs, function(def) {
      def$fingerprint <- ledgr_active_feature_fingerprint(def)
      def
    })
  }
  fingerprints <- unname(vapply(feature_defs, ledgr_feature_def_fingerprint, character(1)))
  feature_ids <- unname(vapply(feature_defs, function(def) def$id, character(1)))
  list(
    label = candidate_label,
    params = params,
    feature_defs = feature_defs,
    feature_ids = feature_ids,
    fingerprints = fingerprints,
    feature_set_hash = ledgr_feature_set_hash(fingerprints),
    alias_map = feature_result$alias_map,
    alias_identity_map = feature_result$alias_identity_map,
    alias_map_hash = feature_result$alias_map_hash,
    alias_map_version = feature_result$alias_map_version
  )
}

ledgr_feature_set_hash <- function(feature_fingerprints) {
  if (is.null(feature_fingerprints)) {
    feature_fingerprints <- character()
  }
  if (!is.character(feature_fingerprints) || anyNA(feature_fingerprints) || any(!nzchar(feature_fingerprints))) {
    rlang::abort("`feature_fingerprints` must be a character vector of non-empty strings.", class = "ledgr_invalid_args")
  }
  normalized <- sort(unique(unname(feature_fingerprints)), method = "radix")
  ledgr_record_hash("ledgr.feature_set", normalized)
}

ledgr_condition_class <- function(condition) {
  classes <- class(condition)
  classes <- classes[!classes %in% c("rlang_error", "error", "condition")]
  if (length(classes) < 1L) {
    return(class(condition)[[1]])
  }
  classes[[1]]
}

ledgr_precompute_feature_defs_from_indicators <- function(indicators) {
  indicators <- ledgr_flatten_feature_list(
    indicators,
    context = "Resolved features",
    class = "ledgr_invalid_experiment_features"
  )
  if (length(indicators) < 1L) {
    return(list())
  }
  ids <- vapply(indicators, function(ind) ind$id, character(1))
  ledgr_abort_duplicate_feature_ids(ids)
  lapply(indicators, ledgr_precompute_feature_def_from_indicator)
}

ledgr_precompute_feature_def_from_indicator <- function(indicator) {
  declarations <- ledgr_feature_def_declarations(indicator)
  list(
    id = indicator$id,
    fn = indicator$fn,
    series_fn = indicator$series_fn,
    requires_bars = indicator$requires_bars,
    stable_after = indicator$stable_after,
    source = ledgr_indicator_source(indicator),
    params = indicator$params,
    fingerprint = ledgr_indicator_fingerprint(indicator),
    gap_contract = declarations$gap_contract,
    history_class = declarations$history_class,
    history_source = declarations$history_source,
    required_fields = declarations$required_fields,
    required_fields_source = declarations$required_fields_source,
    tolerance = declarations$tolerance,
    input_carry = declarations$input_carry,
    input_carry_source = declarations$input_carry_source
  )
}

ledgr_precompute_unique_feature_defs <- function(candidates) {
  by_fingerprint <- list()
  for (candidate in candidates) {
    for (def in candidate$feature_defs) {
      fingerprint <- ledgr_feature_def_fingerprint(def)
      if (is.null(by_fingerprint[[fingerprint]])) {
        by_fingerprint[[fingerprint]] <- def
      }
    }
  }
  by_fingerprint
}

ledgr_precompute_feature_union <- function(unique_defs) {
  if (length(unique_defs) == 0L) {
    return(tibble::tibble(
      feature_id = character(),
      fingerprint = character(),
      source = character(),
      requires_bars = integer(),
      stable_after = integer()
    ))
  }
  rows <- lapply(unique_defs, function(def) {
    tibble::tibble(
      feature_id = def$id,
      fingerprint = ledgr_feature_def_fingerprint(def),
      source = def$source,
      requires_bars = as.integer(def$requires_bars),
      stable_after = as.integer(def$stable_after)
    )
  })
  out <- tibble::as_tibble(do.call(rbind, rows))
  out[order(out$feature_id, out$fingerprint, method = "radix"), , drop = FALSE]
}

ledgr_precompute_available_counts <- function(instrument_ids, observed, axis, scoring_start) {
  keep <- as.numeric(axis) <= as.numeric(ledgr_history_utc(scoring_start))
  stats::setNames(
    as.integer(rowSums(observed[, keep, drop = FALSE])),
    instrument_ids
  )
}

ledgr_precompute_warmup_table <- function(candidates, available) {
  defs <- unlist(lapply(candidates, function(candidate) {
    lapply(candidate$feature_defs, function(def) list(label = candidate$label, def = def))
  }), recursive = FALSE)
  if (length(defs) == 0L || length(available) == 0L) {
    return(tibble::tibble(
      candidate_label = character(),
      instrument_id = character(),
      feature_id = character(),
      fingerprint = character(),
      stable_after = integer(),
      available_bars_at_scoring_start = integer(),
      warmup_achievable = logical()
    ))
  }
  n_inst <- length(available)
  label <- vapply(defs, function(x) as.character(x$label %||% NA_character_), character(1))
  feature_id <- vapply(defs, function(x) x$def$id, character(1))
  fingerprint <- vapply(defs, function(x) ledgr_feature_def_fingerprint(x$def), character(1))
  stable_after <- vapply(defs, function(x) as.integer(x$def$stable_after), integer(1))
  each <- function(x) rep(x, each = n_inst)
  counts <- rep(as.integer(available), times = length(defs))
  required <- each(stable_after)
  tibble::tibble(
    candidate_label = each(label),
    instrument_id = rep(names(available), times = length(defs)),
    feature_id = each(feature_id),
    fingerprint = each(fingerprint),
    stable_after = required,
    available_bars_at_scoring_start = counts,
    warmup_achievable = counts >= required
  )
}

# The causal axis an availability payload was prepared on: its data start,
# feature calculation start, cutoff and the exact session stamps between.
# `pulse_names`, when given, is the projection's formatted substrate axis.
ledgr_precompute_history_axis <- function(substrate, calculation_start, cutoff, pulse_names = NULL) {
  cutoff <- ledgr_history_utc(cutoff)
  keep <- as.numeric(substrate$axis) <= as.numeric(cutoff)
  sessions <- substrate$axis[keep]
  # Equivalent bounds name the same first calculated session.
  first <- sessions[as.numeric(sessions) >= as.numeric(ledgr_history_utc(calculation_start))]
  list(
    data_start_utc = ledgr_normalize_ts_utc(substrate$data_start_utc),
    calculation_start_utc = if (length(first) > 0L) {
      ledgr_normalize_ts_utc(first[[1L]])
    } else {
      NA_character_
    },
    cutoff_utc = if (length(sessions) > 0L) {
      ledgr_normalize_ts_utc(sessions[[length(sessions)]])
    } else {
      NA_character_
    },
    sessions = length(sessions),
    axis_hash = digest::digest(
      if (is.null(pulse_names)) ledgr_projection_pulse_names(sessions) else pulse_names[keep],
      algo = "sha256"
    )
  )
}
