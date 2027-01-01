# Feature resolution and explicit maps: alias-first reads of declared features
# and engine IDs, explicit-map conflicts in the inspection views, reserved
# names, and one resolver per run or sweep candidate on the current decision
# axis.
# contracts.md#contract-context-feature-resolution
#
# Independent references: hand SMA arithmetic on literal closes, literal
# refusal messages, and the pin's recorded refusals
# (fixtures/features/refusals.csv; PROVENANCE.md there).

# AAA and BBB on six daily bars from 2020-01-01, closing 110 + k and 120 + k.
resolution_snapshot <- function() {
  ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 110 + 1:6, BBB = 120 + 1:6)), db_path = tempfile(fileext = ".duckdb"))
}

test_that("reads resolve aliases first, a warm-up value is a plain NA and an unknown name refuses", {
  snapshot <- resolution_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    features = ledgr::ledgr_feature_map(fast = ledgr::ledgr_ind_sma(2), slow = ledgr::ledgr_ind_sma(3)),
    opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
  first <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-01T00:00:00Z")
  expect_identical(first$fast, c(AAA = NA_real_, BBB = NA_real_))
  later <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-04T00:00:00Z")
  # Day 4: SMA(2) of 113 and 114, SMA(3) of 112 to 114.
  expect_identical(later$fast, c(AAA = 113.5, BBB = 123.5))
  expect_identical(later[["sma_2"]], later$fast)
  expect_identical(later$slow, c(AAA = 113, BBB = 123))
  expect_identical(later[["sma_3"]], later$slow)
  expect_error(later$sma_4, class = "ledgr_unknown_context_field")
  expect_error(later$medium, class = "ledgr_unknown_context_field")
})

test_that("an explicit map adds a call-local alias but cannot redefine an active alias", {
  snapshot <- resolution_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  pulse <- ledgr::ledgr_pulse_snapshot(snapshot, universe = "AAA", ts_utc = as.POSIXct("2020-01-06", tz = "UTC"),
    features = ledgr::ledgr_feature_map(fast = ledgr::ledgr_ind_sma(2), slow = ledgr::ledgr_ind_sma(3)))
  message <- "Explicit feature alias `fast` requests `sma_3`, but that name already resolves to `sma_2` in this context."
  for (conflict in list(c(fast = "sma_3"), ledgr::ledgr_feature_map(fast = ledgr::ledgr_ind_sma(3)))) {
    expect_error(ledgr::ledgr_pulse_features(pulse, conflict), message, fixed = TRUE, class = "ledgr_invalid_feature_map")
    expect_error(ledgr::ledgr_pulse_wide(pulse, conflict), message, fixed = TRUE, class = "ledgr_invalid_feature_map")
  }
  # A call-local alias for a known feature, and an own-name mapping, are fine.
  local <- ledgr::ledgr_pulse_features(pulse, c(local_fast = "sma_2"))
  expect_identical(local$alias, "local_fast")
  expect_identical(local$feature_id, "sma_2")
  expect_identical(local$feature_value, pulse$fast[["AAA"]])
  expect_identical(ledgr::ledgr_pulse_features(pulse, c(fast = "sma_2"))$feature_value, 115.5)
  expect_true("AAA__feature_local_fast" %in% names(ledgr::ledgr_pulse_wide(pulse, c(local_fast = "sma_2"))))
  expect_identical(refusal_of(pulse$features), refusal_record("features", "pulse_retired_features"))
})

test_that("no alias or feature ID may shadow a reserved context field", {
  close_feature <- ledgr::ledgr_indicator(id = "close", fn = function(window) tail(window$close, 1L), requires_bars = 1L)
  expect_identical(refusal_of(ledgr::ledgr_feature_map(px = close_feature)), refusal_record("features", "map_concrete_close"))
  expect_error(ledgr::ledgr_feature_map(close = ledgr::ledgr_ind_sma(2)), "collides with a reserved pulse context field",
               fixed = TRUE, class = "ledgr_invalid_feature_map")
})

test_that("alias and concrete-ID reads agree in a run, and each sweep candidate resolves its own alias map", {
  snapshot <- resolution_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env()
  withCallingHandlers({
    strategy <- function(ctx, params) {
      concrete <- ctx[[paste0("sma_", params$n)]]
      if (!identical(ctx$signal, concrete) || !identical(ctx[["signal"]], concrete)) stop("alias and concrete ID disagree")
      signalCondition(structure(list(key = paste(params$n, ctx$ts_utc), value = ctx$signal[["AAA"]]),
        class = c("decision_observed", "condition")))
      ctx$flat()
    }
    exp <- ledgr::ledgr_experiment(snapshot, strategy, features = ledgr::ledgr_feature_map(signal = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))),
                                   opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
    close(ledgr::ledgr_run(exp, params = list(n = 2), feature_params = list(n = 2L), run_id = "resolved"))
    expect_identical(seen[["2 2020-01-05T00:00:00Z"]], 114.5)
    rm(list = ls(seen), envir = seen)
    grid <- ledgr::ledgr_grid_named(two = list(strategy = list(n = 2), feature = list(n = 2L)),
                                    three = list(strategy = list(n = 3), feature = list(n = 3L)))
    sweep <- ledgr::ledgr_sweep(exp, grid)
    expect_identical(sweep$status, c("DONE", "DONE"))
    # Day 5: SMA(2) of 114 and 115 is 114.5; SMA(3) of 113 to 115 is 114.
    expect_identical(seen[["2 2020-01-05T00:00:00Z"]], 114.5)
    expect_identical(seen[["3 2020-01-05T00:00:00Z"]], 114)
  }, decision_observed = function(event) {
    seen[[event$key]] <- event$value })
})

test_that("a feature read of an instrument off the current decision axis fails", {
  # AAA and BBB are members until session 3, AAA alone afterwards.
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12, 13), BBB = c(20, 21, 22, 23)),
                               membership = list("1" = c("AAA", "BBB"), "3" = "AAA"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr::ledgr_universe_members("u"),
    features = ledgr::ledgr_feature_map(signal = ledgr::ledgr_ind_sma(2)), valuation_policy = ledgr::ledgr_valuation_stale(1),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-06T21:00:00Z")
  expect_identical(ctx$universe, "AAA")
  expect_identical(ctx$signal, c(AAA = 11.5))
  for (id in list("BBB", NA_character_, "")) {
    expect_error(ctx[["signal"]][[id]], "subscript out of bounds", fixed = TRUE)
  }
})
