strategy_context_projection_capture <- function(ctx, params) {
  retired_names <- c(
    ".feature_projection", ".feature_pulse_idx", ".feature_ids"
  )
  context_values <- unclass(ctx)
  exposed_value <- function(value) {
    !is.function(value) && inherits(value, "ledgr_runtime_projection")
  }
  exposed_container <- function(value) {
    if (is.function(value)) return(FALSE)
    nested <- if (is.environment(value)) {
      as.list.environment(value, all.names = TRUE)
    } else if (is.list(value)) {
      unclass(value)
    } else {
      return(FALSE)
    }
    any(c(
      retired_names %in% names(nested),
      vapply(nested, exposed_value, logical(1))
    ))
  }
  projection_exposed <- any(c(
    retired_names %in% names(context_values),
    vapply(context_values, exposed_value, logical(1)),
    vapply(context_values, exposed_container, logical(1))
  ))
  scalar <- ctx[["sma_2"]][["AAA"]]
  plane <- ctx[["sma_2"]][[1L]]
  bundle <- ctx$signal[["AAA"]]
  encode <- function(value) {
    if (is.na(value)) "NA" else format(value, digits = 17, trim = TRUE)
  }
  entry <- paste(vapply(c(scalar, plane, bundle), encode, character(1)),
                 collapse = "|")
  ledgr_strategy_result(
    ctx$hold(), entry = entry, projection_exposed = projection_exposed
  )
}

strategy_context_projection_run <- function(experiment, seen) {
  # Seam seed v3 Section 7.2 (LDG-3286 rows R107-R109): an S2 wrap of the
  # envelope's p2_decide keeps, at each decided exit (not a skip or stop), a
  # copy of the returned state update.
  rec <- ledgr_test_fold_probe(wrap = list(p2_decide = list(exit = function(ev, value) {
    if (!isTRUE(value$skip) && !isTRUE(value$stop)) {
      seen$state <- append(seen$state, list(unclass(value$result$state_update)))
    }
    value
  })))
  out <- ledgr_run(experiment)
  ledgr_test_probe_check(rec, fired = "p2_decide")
  out
}

testthat::test_that("[LTB-0089] strategy contexts expose only current feature values", {
  pulses <- as.POSIXct("2026-01-01", tz = "UTC") + 86400 * 0:2
  projection <- ledgr:::ledgr_runtime_projection(
    feature_values = list(
      signal = matrix(c(NA, NA, 11, 21, 12, 22), nrow = 2L)
    ),
    universe = c("AAA", "BBB"),
    pulses_posix = pulses
  )
  bars <- data.frame(
    instrument_id = c("AAA", "BBB"),
    ts_utc = rep(pulses[[1L]], 2L),
    open = c(10, 20), high = c(10, 20), low = c(10, 20),
    close = c(10, 20), volume = c(100, 100),
    stringsAsFactors = FALSE
  )
  ctx <- ledgr:::ledgr_pulse_context(
    "bounded", pulses[[1L]], c("AAA", "BBB"), bars,
    cash = 100, equity = 100
  )
  ctx <- ledgr_test_context_build(
    ctx,
    bars = bars,
    universe = c("AAA", "BBB"),
    projection = projection,
    pulse_idx = 1L,
    feature_ids = "signal"
  )

  testthat::expect_error(ctx$.feature_projection, class = "ledgr_unknown_context_field")
  testthat::expect_error(ctx$.feature_pulse_idx, class = "ledgr_unknown_context_field")
  testthat::expect_error(ctx$.feature_ids, class = "ledgr_unknown_context_field")
  testthat::expect_false(any(vapply(
    unclass(ctx),
    function(value) inherits(value, "ledgr_runtime_projection"),
    logical(1)
  )))
  testthat::expect_error(ctx$.feature_table_current, class = "ledgr_unknown_context_field")
  testthat::expect_identical(ctx[["signal"]][["AAA"]], NA_real_)
  testthat::expect_identical(ctx[["signal"]], c(AAA = NA_real_, BBB = NA_real_))
  first_table <- ledgr_pulse_features(ctx)
  testthat::expect_true(all(first_table$ts_utc == pulses[[1L]]))
  testthat::expect_equal(first_table$feature_value, c(NA_real_, NA_real_))
  testthat::expect_error(
    ctx[["future_signal"]][["AAA"]],
    class = "ledgr_unknown_context_field"
  )

  second_bars <- bars
  second_bars$ts_utc <- pulses[[2L]]
  second <- ctx
  # The retired feature frame no longer supplies the fixture pulse clock;
  # advance the context scalar before the primitive helper lookup is refreshed.
  second$ts_utc <- ledgr_iso_utc(pulses[[2L]])
  second <- ledgr_test_context_build(
    second,
    bars = second_bars,
    universe = c("AAA", "BBB"),
    projection = projection,
    pulse_idx = 2L,
    feature_ids = "signal"
  )
  testthat::expect_identical(second[["signal"]], c(AAA = 11, BBB = 21))
  second_table <- ledgr_pulse_features(second)
  testthat::expect_true(all(second_table$ts_utc == pulses[[2L]]))
  testthat::expect_equal(second_table$feature_value, c(11, 21))

  # LDG-3286 row R107: the filtered context comes from the fold's context
  # builder with the fold's filtered-context inputs: the context IDs and the
  # feature vector read at their positions in the private universe.
  raw <- unclass(second)
  context_pos <- match("AAA", c("AAA", "BBB"))
  filtered_vector <- function(feature_name, default = NA_real_) {
    raw$.feature_vector(feature_name, default = default)[context_pos]
  }
  raw$.pulse_lookup$feature_vector <- filtered_vector
  filtered <- ledgr:::ledgr_pulse_context_build(
    raw$run_id, raw$ts_utc, "AAA", raw$.pulse_lookup, raw$.positions[context_pos],
    raw$cash, raw$equity, raw$state,
    feature_vector = filtered_vector
  )
  filtered_table <- ledgr_pulse_features(filtered)
  testthat::expect_identical(unique(filtered_table$instrument_id), "AAA")

  dates <- as.Date("2026-01-01") + 0:4
  dense_bars <- data.frame(
    ts_utc = as.POSIXct(paste(dates, "21:00:00"), tz = "UTC"),
    instrument_id = "AAA",
    open = 101:105, high = 101:105, low = 101:105,
    close = 101:105, volume = 1000,
    stringsAsFactors = FALSE
  )
  dense_snapshot <- ledgr_snapshot_from_df(dense_bars)
  availability_snapshot <- availability_runtime_fixture(days = 5L)
  on.exit(ledgr_snapshot_close(dense_snapshot), add = TRUE)
  on.exit(ledgr_snapshot_close(availability_snapshot), add = TRUE)
  features <- ledgr_feature_map(signal = ledgr_ind_sma(2))
  dense_seen <- new.env(parent = emptyenv())
  dense_seen$state <- list()
  availability_seen <- new.env(parent = emptyenv())
  availability_seen$state <- list()
  dense_run <- strategy_context_projection_run(ledgr_experiment(opening = ledgr_opening(cash = 100000),
    dense_snapshot,
    strategy_context_projection_capture,
    features = features,
    cost_model = ledgr_cost_zero(),
    portfolio_state = list(entry = "", projection_exposed = FALSE)
  ), dense_seen)
  availability_run <- strategy_context_projection_run(ledgr_experiment(opening = ledgr_opening(cash = 100000),
    availability_snapshot,
    strategy_context_projection_capture,
    features = features,
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero(),
    portfolio_state = list(entry = "", projection_exposed = FALSE)
  ), availability_seen)
  on.exit(close(dense_run), add = TRUE)
  on.exit(close(availability_run), add = TRUE)
  expected <- c(
    "NA|NA|NA", "101.5|101.5|101.5", "102.5|102.5|102.5",
    "103.5|103.5|103.5", "104.5|104.5|104.5"
  )
  dense_state <- dense_seen$state
  availability_state <- availability_seen$state
  testthat::expect_identical(vapply(dense_state, `[[`, character(1L), "entry"), expected)
  testthat::expect_identical(
    vapply(availability_state, `[[`, character(1L), "entry"),
    expected
  )
  testthat::expect_identical(
    vapply(dense_state, `[[`, logical(1L), "projection_exposed"),
    rep(FALSE, length(expected))
  )
  testthat::expect_identical(
    vapply(availability_state, `[[`, logical(1L), "projection_exposed"),
    rep(FALSE, length(expected))
  )
})
