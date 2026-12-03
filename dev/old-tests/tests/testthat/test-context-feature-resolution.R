# Feature resolution and explicit maps
# (contracts.md#contract-context-feature-resolution): alias-first reads agree
# across run, pulse inspection, sweep and walk-forward; an explicit map adds a
# call-local alias but never redefines a known name; prepared lookup state
# stays inside one sweep candidate; and feature reads keep to the current
# decision axis.
#
# Reference: literal refusal messages and the concrete IDs a map resolves to.
# Invariant: alias, concrete-ID and per-instrument reads of one feature are
# identical inside every route's strategy.
# Negative: map conflicts and reserved-name shadowing refuse with their
# literal messages (the pin's record in fixtures/features/refusals.csv where
# the old block had none); off-axis reads fail; a candidate's prepared state
# is never another candidate's.
#
# Not tested here: the flat context columns and retired readers
# (test-fold-context.R), map construction (test-strategy-feature-maps.R) and
# the inspection views' layout (test-context-inspection.R).

resolution_bars <- function(ids = c("AAA", "BBB"), n = 6L) {
  pulses <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * seq_len(n) - 86400
  data.frame(
    instrument_id = rep(ids, times = n),
    ts_utc = rep(pulses, each = length(ids)),
    open = rep(seq_len(n) + 99, each = length(ids)),
    high = rep(seq_len(n) + 100, each = length(ids)),
    low = rep(seq_len(n) + 98, each = length(ids)),
    close = rep(seq_len(n) + 99, each = length(ids)),
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

testthat::test_that("an explicit map adds call-local aliases but cannot redefine an active alias or engine ID", {
  ledgr_test_claim("LCL-0185", block = "LTB-0185", rule = "contract-context-feature-resolution", kind = "negative", faults = "feat_alias_swapped")
  bars <- ledgr_test_fixtures$pair_six_daily$bars()
  snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("pair_six_daily"), "pair_six_daily")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  features <- ledgr_feature_map(fast = ledgr_ind_sma(2L), slow = ledgr_ind_sma(3L))
  pulse <- ledgr_pulse_snapshot(snapshot, universe = "AAA", ts_utc = max(bars$ts_utc), features = features)
  on.exit(close(pulse), add = TRUE)
  conflict <- c(fast = "sma_3")
  object_conflict <- ledgr_feature_map(fast = ledgr_ind_sma(3L))
  message <- paste(
    "Explicit feature alias `fast` requests `sma_3`, but that name",
    "already resolves to `sma_2` in this context."
  )
  consumers <- list(
    long_character = function() ledgr_pulse_features(pulse, conflict),
    long_object = function() ledgr_pulse_features(pulse, object_conflict),
    wide_character = function() ledgr_pulse_wide(pulse, conflict),
    wide_object = function() ledgr_pulse_wide(pulse, object_conflict)
  )
  for (name in names(consumers)) {
    testthat::expect_error(consumers[[name]](), message, class = "ledgr_invalid_feature_map", fixed = TRUE,
                           info = name)
  }
  ledgr_test_expect_refusal("features", "pulse_retired_features", pulse$features)

  # A call-local alias reads the feature it names; an own-name mapping is valid.
  own <- pulse$fast[["AAA"]]
  local <- ledgr_pulse_features(pulse, c(local_fast = "sma_2"))$feature_value[[1L]]
  reused_local <- ledgr_pulse_features(pulse, c(local_fast = "sma_3"))$feature_value[[1L]]
  testthat::expect_identical(own, local)
  testthat::expect_false(identical(local, reused_local))
  long <- ledgr_pulse_features(pulse, c(local_fast = "sma_2"))
  wide <- ledgr_pulse_wide(pulse, c(local_fast = "sma_2"))
  testthat::expect_identical(unique(long$alias), "local_fast")
  testthat::expect_identical(unique(long$feature_id), "sma_2")
  testthat::expect_true("AAA__feature_local_fast" %in% names(wide))

  unmapped <- ledgr_pulse_snapshot(snapshot, universe = "AAA", ts_utc = max(bars$ts_utc),
                                   features = list(ledgr_ind_sma(2L)))
  on.exit(close(unmapped), add = TRUE)
  testthat::expect_true("AAA__feature_sma_2" %in% names(ledgr_pulse_wide(unmapped)))

  # No concrete ID may shadow a reserved context field, also under an alias.
  close_feature <- ledgr_indicator(id = "close", fn = function(window) tail(window$close, 1L), requires_bars = 1L)
  ledgr_test_expect_refusal("features", "map_concrete_close", ledgr_feature_map(px = close_feature))
})

# One run, one sweep and one walk-forward on a small snapshot.
# ledgr-test-profile: review
testthat::test_that("alias, concrete-ID and per-instrument reads agree in a run, a pulse, a sweep and a walk-forward", {
  ledgr_test_claim("LCL-0184", block = "LTB-0184", rule = "contract-context-feature-resolution", kind = "invariant",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded",
                              "targets_wrong_refusal"))
  bars <- resolution_bars()
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  features <- ledgr_feature_map(signal = ledgr_ind_sma(ledgr_param("n")))
  strategy <- function(ctx, params) {
    alias <- ctx[["signal"]]
    exact <- ctx[[paste0("sma_", params$n)]]
    scalar <- vapply(ctx$universe, function(id) ctx[["signal"]][[id]], numeric(1))
    bundle <- ctx$signal
    if (!identical(as.numeric(alias), as.numeric(exact)) ||
        !identical(as.numeric(alias), as.numeric(scalar)) ||
        !identical(as.numeric(alias), as.numeric(bundle))) {
      stop("singular feature reads diverged")
    }
    ctx$flat()
  }
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, features = features,
                                 cost_model = ledgr_cost_zero())
  run <- ledgr_run(experiment, params = list(n = 2L), feature_params = list(n = 2L), run_id = "feature-read-surface")
  on.exit(close(run), add = TRUE)
  testthat::expect_s3_class(run, "ledgr_backtest")

  pulse <- ledgr_pulse_snapshot(snapshot, universe = c("AAA", "BBB"), ts_utc = max(bars$ts_utc),
                                features = features, feature_params = list(n = 2L))
  on.exit(close(pulse), add = TRUE)
  testthat::expect_identical(pulse$signal, pulse$sma_2)

  sweep_experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot,
    function(ctx, params) {
      alias <- ctx[["signal"]]
      scalar <- vapply(ctx$universe, function(id) ctx[["signal"]][[id]], numeric(1))
      if (!identical(as.numeric(alias), as.numeric(scalar)) ||
          !identical(as.numeric(alias), as.numeric(ctx$signal))) {
        stop("candidate-local alias resolution diverged")
      }
      ctx$flat()
    },
    features = features, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_cross(features = ledgr_feature_grid(n = c(2L, 3L)), strategy = ledgr_strategy_grid(unused = 1L))
  sweep <- ledgr_sweep(sweep_experiment, grid, workers = 1L, seed = 1L)
  testthat::expect_true(all(sweep$status == "DONE"))
  maps <- attr(sweep, "candidate_features")$alias_map
  testthat::expect_true(any(vapply(maps, identical, logical(1), c(signal = "sma_2"))))
  testthat::expect_true(any(vapply(maps, identical, logical(1), c(signal = "sma_3"))))

  folds <- ledgr:::ledgr_fold_list(
    list(ledgr_fold("2020-01-01", "2020-01-04", "2020-01-05", "2020-01-06", fold_seq = 1L)),
    constructor = list(type_id = "explicit")
  )
  walk_experiment <- ledgr_experiment(snapshot,
    function(ctx, params) {
      target <- ctx$flat()
      target[is.finite(ctx[["signal"]])] <- 1
      target
    },
    features = features, opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero())
  walk_forward <- suppressWarnings(ledgr_walk_forward(walk_experiment, grid = grid, folds = folds,
                                                      selection_rule = ledgr_rule_argmax("sharpe_ratio"), seed = 1L))
  on.exit(lapply(walk_forward$test_runs, close), add = TRUE)
  testthat::expect_identical(walk_forward$folds$status, "DONE")
})

# A sweep of two candidates with a counting wrapper around the preparation.
# ledgr-test-profile: review
testthat::test_that("each sweep candidate prepares its own feature lookup with its own alias map", {
  ledgr_test_claim("LCL-0140", block = "LTB-0140", rule = "contract-context-feature-resolution", kind = "invariant",
                   faults = c("batch_fault", "cost_columns_short", "fault_before_append", "sizing_skip_recorded",
                              "targets_wrong_refusal"))
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:5)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  features <- ledgr_feature_map(signal = ledgr_ind_sma(ledgr_param("n")))
  strategy <- function(ctx, params) {
    value <- ctx$signal[["AAA"]]
    targets <- ctx$flat()
    if (is.finite(value)) targets[["AAA"]] <- 1
    targets
  }
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, features = features,
                                 cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_cross(features = ledgr_feature_grid(n = c(2L, 3L)), strategy = ledgr_strategy_grid(unused = 1))

  seen <- list()
  original_prepare <- ledgr:::ledgr_projection_feature_lookup_state
  testthat::local_mocked_bindings(
    ledgr_projection_feature_lookup_state = function(...) {
      value <- original_prepare(...)
      seen[[length(seen) + 1L]] <<- value
      value
    },
    .package = "ledgr"
  )
  result <- ledgr_sweep(experiment, grid, workers = 1L, seed = 1L)

  testthat::expect_true(all(result$status == "DONE"))
  maps <- lapply(seen, function(x) x$active_lookup$value)
  testthat::expect_true(any(vapply(maps, identical, logical(1), c(signal = "sma_2"))))
  testthat::expect_true(any(vapply(maps, identical, logical(1), c(signal = "sma_3"))))
  environments <- lapply(seen, function(x) x$instrument_rows)
  if (length(environments) > 1L) {
    testthat::expect_false(any(vapply(environments[-1L], identical, logical(1), environments[[1L]])))
  }
})

# A run on a declared-session snapshot whose membership shrinks.
# ledgr-test-profile: review
testthat::test_that("a feature read for an instrument off the current decision axis fails, and retired readers refuse", {
  ledgr_test_claim("LCL-0191", block = "LTB-0191", rule = "contract-context-feature-resolution", kind = "negative",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "reused_lookup",
                              "targets_wrong_refusal"))
  dates <- as.Date("2020-01-01") + 0:3
  pulses <- as.POSIXct(paste(dates, "16:00:00"), tz = "UTC")
  sessions <- ledgr_facts_sessions(
    data.frame(session_date = dates, status = "open", session_open = "09:30:00", session_close = "16:00:00",
               knowledge_time = as.POSIXct(dates, tz = "UTC") - 1, stringsAsFactors = FALSE),
    venue_id = "XNYS"
  )
  membership_input <- data.frame(effective_from = pulses[c(1L, 3L)], knowledge_time = pulses[c(1L, 3L)] - 1,
                                 source = "decision-axis-witness", stringsAsFactors = FALSE)
  membership_input$members <- I(list(c("AAA", "BBB"), "AAA"))
  membership <- ledgr_facts_membership_snapshots(membership_input, universe_id = "shrinking", complete = TRUE)
  snapshot <- ledgr_snapshot_from_df(ledgr_test_make_bars(c("AAA", "BBB"), pulses),
                                     facts = ledgr_facts(sessions, membership), price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  observed <- new.env(parent = emptyenv())
  strategy <- function(ctx, params) {
    capture <- function(call) {
      tryCatch({
        call()
        list(class = NA_character_, message = NA_character_)
      }, error = function(err) list(class = class(err)[[1L]], message = conditionMessage(err)))
    }
    if (identical(ctx$ts_utc, "2020-01-03T16:00:00Z")) {
      observed$universe <- ctx$universe
      observed$checks <- list(
        scalar = capture(function() ctx[["signal"]][["BBB"]]),
        bundle = capture(function() ctx$features),
        explicit = capture(function() ctx$feature),
        scalar_na = capture(function() ctx[["signal"]][[NA_character_]]),
        scalar_empty = capture(function() ctx[["signal"]][[""]]),
        bundle_numeric = capture(function() ctx$vec)
      )
    }
    ctx$flat()
  }
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy,
                                 universe = ledgr_universe_members("shrinking"),
                                 features = ledgr_feature_map(signal = ledgr_ind_sma(2L)),
                                 valuation_policy = ledgr_valuation_stale(1L), cost_model = ledgr_cost_zero())
  backtest <- ledgr_run(experiment, run_id = "shrinking-feature-axis")
  on.exit(close(backtest), add = TRUE)

  testthat::expect_identical(observed$universe, "AAA")
  testthat::expect_identical(observed$checks$scalar$class, "subscriptOutOfBoundsError")
  for (name in c("bundle", "explicit", "bundle_numeric")) {
    testthat::expect_identical(observed$checks[[name]]$class, "ledgr_unknown_context_field", info = name)
  }
  out_of_bounds <- list(class = "subscriptOutOfBoundsError", message = "subscript out of bounds")
  testthat::expect_identical(observed$checks$scalar_na, out_of_bounds)
  testthat::expect_identical(observed$checks$scalar_empty, out_of_bounds)
})
