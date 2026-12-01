# Pulse inspection and non-fill position facts.
# contracts.md#contract-context-inspection
# contracts.md#contract-context-pulse-data
# Reference: named pulse columns, account arithmetic and position transitions.
# Invariant: admitted axes and retained context representation.
# Negative: typed empty inspection axes and pin-recorded field refusals.
# Not tested here: feature preparation (test-fold-preparation.R)
# or callback-context ownership (test-fold-context.R).



# ledgr-test-profile: review
testthat::test_that("mapped inspection returns typed empty axes", {
  ledgr_test_claim("LCL-0537", block = "LTB-0548", rule = "contract-context-inspection", kind = "reference", faults = c("batch_fault", "drop_hold", "fault_before_append", "targets_wrong_refusal"))
  dates <- as.Date("2020-01-01") + 0:3
  closes <- as.POSIXct(paste(dates, "16:00:00"), tz = "UTC")
  sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open", session_open = "09:30:00", session_close = "16:00:00",
      knowledge_time = as.POSIXct(dates, tz = "UTC") - 1), venue_id = "XNYS")
  membership <- ledgr_facts_membership_snapshots(data.frame(instrument_id = c("AAA", NA_character_), effective_from = closes[c(1L,
      3L)] - 3600, knowledge_time = closes[c(1L, 3L)] - 7200), universe_id = "empty", complete = TRUE)
  bars <- data.frame(ts_utc = closes, instrument_id = "AAA", open = 100:103, high = 101:104, low = 99:102, close = 100:103,
      volume = 1000)
  snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = "AAA"), facts = ledgr_facts(sessions,
      membership), price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  captured <- new.env(parent = emptyenv())
  experiment <- ledgr_experiment(snapshot, function(ctx, params) {
      if (length(ctx$universe) == 0L)
          captured$ctx <- ctx
      ctx$hold()
  }, universe = ledgr_universe_members("empty"), features = ledgr_feature_map(ret = ledgr_ind_returns(1)), opening = ledgr_opening(cash = 1000),
      cost_model = ledgr_cost_zero())
  run <- ledgr_run(experiment, run_id = "ws20-empty-axis")
  on.exit(close(run), add = TRUE)
  ctx <- captured$ctx
  testthat::expect_length(ctx$universe, 0L)
  long <- ledgr_pulse_features(ctx, c(ret = "return_1"))
  wide <- ledgr_pulse_wide(ctx, c(ret = "return_1"))
  testthat::expect_identical(names(long), c("ts_utc", "instrument_id", "feature_id", "feature_value", "alias"))
  testthat::expect_identical(nrow(long), 0L)
  testthat::expect_s3_class(long$ts_utc, "POSIXct")
  testthat::expect_identical(names(wide), c("ts_utc", "cash", "equity"))
  testthat::expect_error(ledgr_pulse_features(ctx, c(bad = "not_registered")), class = "ledgr_unknown_feature_id")
})

testthat::test_that("non-fill transitions invalidate entry without fabricating exit", {
  ledgr_test_claim("LCL-1105", block = "LTB-1104", rule = "contract-context-pulse-data", kind = "reference")
  facts <- ledgr:::ledgr_position_fact_state(1L, entry_bar = 3L, exit_bar = 2L)
  facts <- ledgr:::ledgr_position_facts_apply(facts, 1L, 2, 0, 4L, FALSE)
  testthat::expect_true(is.na(facts$entry_bar))
  testthat::expect_identical(facts$exit_bar, 2L)
  facts <- ledgr:::ledgr_position_facts_apply(facts, 1L, 0, 5, 5L, FALSE)
  testthat::expect_true(is.na(facts$entry_bar))
  testthat::expect_identical(facts$exit_bar, 2L)
  local({
    facts <- ledgr:::ledgr_position_fact_state(1L)
    facts <- ledgr:::ledgr_position_facts_apply(facts, 1L, 0, 2, 3L, TRUE)
    testthat::expect_identical(facts$entry_bar, 3L)
    facts <- ledgr:::ledgr_position_facts_apply(facts, 1L, 2, 0, 3L, TRUE)
    testthat::expect_true(is.na(facts$entry_bar))
    testthat::expect_identical(facts$exit_bar, 3L)
    facts <- ledgr:::ledgr_position_facts_apply(facts, 1L, 0, 1, 3L, TRUE)
    testthat::expect_identical(facts$entry_bar, 3L)
    testthat::expect_identical(facts$exit_bar, 3L)
  })
  local({
    facts <- ledgr:::ledgr_position_fact_state(2L, entry_bar = c(2L, NA), exit_bar = c(1L, 1L))
    split <- ledgr:::ledgr_position_facts_apply(facts, 1L, 2, 4, 3L, FALSE)
    testthat::expect_identical(split, facts)
    recipient <- ledgr:::ledgr_position_facts_apply(facts, c(1L, 2L), c(2, 0), c(0, 2), 4L, FALSE)
    testthat::expect_true(all(is.na(recipient$entry_bar)))
    testthat::expect_identical(recipient$exit_bar, c(1L, 1L))
    recipient_as_fill <- ledgr:::ledgr_position_facts_apply(facts, c(1L, 2L), c(2, 0), c(0, 2), 4L, TRUE)
    testthat::expect_false(identical(recipient_as_fill, recipient))
  })
  local({
    axis <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:5
    state <- ledgr:::ledgr_position_fact_state(2L, entry_bar = c(2L, NA), exit_bar = c(1L, NA))
    carried <- ledgr:::ledgr_position_facts_carried(state, c("AAA", "BBB"), axis)
    rebuilt <- ledgr:::ledgr_position_facts_from_carried(list(position_facts = carried), c("AAA", "BBB"), axis)
    testthat::expect_identical(rebuilt, state)
    external <- ledgr:::ledgr_position_facts_from_carried(list(position_facts = NULL), c("AAA", "BBB"), axis)
    testthat::expect_true(all(is.na(external$entry_bar)))
    testthat::expect_true(all(is.na(external$exit_bar)))
  })
})

testthat::test_that("projection contexts manifest inspection only on demand", {
  ledgr_test_claim("LCL-1109", block = "LTB-1108", rule = "contract-context-inspection", kind = "invariant")
  pulses <- as.POSIXct("2020-01-01", tz = "UTC")
  universe <- c("AAA", "BBB")
  projection <- ledgr:::ledgr_runtime_projection(feature_values = list(signal = matrix(c(1, 2), nrow = 2L)), universe = universe,
      pulses_posix = pulses)
  bars <- data.frame(instrument_id = universe, ts_utc = rep(pulses[[1]], 2L), open = c(10, 20), high = c(11, 21),
      low = c(9, 19), close = c(10.5, 20.5), volume = c(100, 200), stringsAsFactors = FALSE)
  ctx <- ledgr:::ledgr_pulse_context(run_id = "run-1", ts_utc = pulses[[1]], universe = universe, bars = bars, cash = 1000,
      equity = 1000)
  ctx <- ledgr_test_context_build(ctx, bars = bars, universe = universe, projection = projection, pulse_idx = 1L,
      feature_ids = "signal")
  testthat::expect_s3_class(ctx, "ledgr_pulse_context")
  ledgr_test_expect_refusal("context", "field_feature_table", ctx$feature_table)
  ledgr_test_expect_refusal("context", "field_features_wide", ctx$features_wide)
  testthat::expect_equal(ctx[["signal"]][["AAA"]], 1)
  testthat::expect_equal(unname(ctx[["signal"]]), c(1, 2))
  testthat::expect_equal(ledgr_pulse_features(ctx)$feature_value, c(1, 2))
  testthat::expect_equal(ledgr_pulse_wide(ctx)$AAA__feature_signal, 1)
})

testthat::test_that("pulse context exposes active aliases as flat columns", {
  ledgr_test_claim("LCL-1111", block = "LTB-1110", rule = "contract-context-pulse-data", kind = "reference")
  ts <- "2020-01-02T00:00:00Z"
  bars <- data.frame(instrument_id = c("AAA", "BBB"), ts_utc = c(ts, ts), open = c(10, 20), high = c(11, 21), low = c(9,
      19), close = c(10.5, 20.5), volume = c(100, 200), stringsAsFactors = FALSE)
  features <- data.frame(instrument_id = c("AAA", "AAA", "BBB", "BBB"), ts_utc = rep(ts, 4), feature_name = rep(c("sma_2",
      "return_2"), 2), feature_value = c(10.25, NA_real_, 20.25, 0.05), stringsAsFactors = FALSE)
  feature_map <- ledgr_feature_map(trend = ledgr_ind_sma(2), ret = ledgr_ind_returns(2))
  ctx <- ledgr:::ledgr_pulse_context(run_id = "run-1", ts_utc = ts, universe = c("AAA", "BBB"), bars = bars, features = features,
      cash = 1000, equity = 1000)
  ctx <- ledgr_test_context_build(ctx, features = features, active_alias_map = c(trend = "sma_2", ret = "return_2"))
  x_aaa <- c(trend = ctx$trend[["AAA"]], ret = ctx$ret[["AAA"]])
  x_bbb <- c(trend = ctx$trend[["BBB"]], ret = ctx$ret[["BBB"]])
  testthat::expect_identical(names(x_aaa), c("trend", "ret"))
  testthat::expect_equal(x_aaa[["trend"]], 10.25)
  testthat::expect_true(is.na(x_aaa[["ret"]]))
  testthat::expect_false(ledgr_passed_warmup(x_aaa))
  testthat::expect_true(ledgr_passed_warmup(x_bbb))
  testthat::expect_equal(x_bbb[["ret"]], 0.05)
  testthat::expect_equal(ctx[["return_2"]][["BBB"]], x_bbb[["ret"]])
  testthat::expect_equal(ctx$sma_2[["AAA"]], 10.25)
  testthat::expect_true(is.na(ctx$return_2[["AAA"]]))
  local({
    ts <- "2020-01-02T00:00:00Z"
    bars <- data.frame(instrument_id = "AAA", ts_utc = ts, open = 10, high = 11, low = 9, close = 10.5, volume = 100,
        stringsAsFactors = FALSE)
    features <- data.frame(instrument_id = "AAA", ts_utc = ts, feature_name = "return_20", feature_value = NA_real_,
        stringsAsFactors = FALSE)
    ctx <- ledgr:::ledgr_pulse_context(run_id = "run-1", ts_utc = ts, universe = "AAA", bars = bars, features = features,
        cash = 1000, equity = 1000)
    testthat::expect_true(is.na(ctx[["return_20"]][["AAA"]]))
    testthat::expect_true(is.na(ctx[["return_20"]][[1L]]))
    testthat::expect_error(ctx[["returns_20"]][["AAA"]], class = "ledgr_unknown_context_field")
    testthat::expect_error(ctx[["returns_20"]][["AAA"]], "Unknown pulse context field `returns_20`.", fixed = TRUE)
    testthat::expect_error(ctx[["returns_20"]], class = "ledgr_unknown_context_field")
  })
  local({
    ts <- "2020-01-02T00:00:00Z"
    bars <- data.frame(instrument_id = "AAA", ts_utc = ts, open = 10, high = 11, low = 9, close = 10.5, volume = 100,
        stringsAsFactors = FALSE)
    features <- data.frame(instrument_id = "AAA", ts_utc = ts, feature_name = "sma_2", feature_value = 10.25, stringsAsFactors = FALSE)
    ctx <- ledgr:::ledgr_pulse_context(run_id = "run-1", ts_utc = ts, universe = "AAA", bars = bars, features = features,
        cash = 1000, equity = 1000)
    ledgr_test_expect_refusal("context", "field_features", ctx$features)
    ledgr_test_expect_refusal("context", "retired_feature", ctx$feature)
    testthat::expect_equal(ctx$sma_2[["AAA"]], 10.25)
  })
})

testthat::test_that("interactive pulse snapshots expose strategy authoring helpers", {
  ledgr_test_claim("LCL-1113", block = "LTB-1112", rule = "contract-context-pulse-data", kind = "invariant", faults = c("reused_lookup"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snap <- ledgr_snapshot_from_df(test_bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snap), add = TRUE)
  universe <- c("TEST_A", "TEST_B")
  ts_utc <- ledgr_iso_utc(test_bars$ts_utc[[10]])
  ctx <- ledgr_pulse_snapshot(snapshot = snap, universe = universe, ts_utc = ts_utc, features = list(ledgr_ind_sma(2)),
      cash = 1000)
  on.exit(close(ctx), add = TRUE)
  testthat::expect_s3_class(ctx, "ledgr_pulse_context")
  testthat::expect_true(is.numeric(ctx$close))
  testthat::expect_true(is.numeric(ctx$position))
  testthat::expect_true(is.function(ctx$flat))
  testthat::expect_true(is.function(ctx$hold))
  ledgr_test_expect_refusal("context", "field_features", ctx$features)
  bar_ts <- vapply(test_bars$ts_utc, ledgr_iso_utc, character(1))
  testthat::expect_equal(ctx$close[["TEST_A"]], test_bars$close[test_bars$instrument_id == "TEST_A" & bar_ts == ts_utc])
  testthat::expect_equal(ctx$position[["TEST_A"]], 0)
  testthat::expect_identical(ctx$flat(), stats::setNames(c(0, 0), universe))
  testthat::expect_identical(ctx$hold(), stats::setNames(c(0, 0), universe))
  testthat::expect_error(ctx[["sma_200"]][["TEST_A"]], class = "ledgr_unknown_context_field")
  testthat::expect_true(is.environment(ctx$.pulse_lookup))
})

testthat::test_that("pulse snapshots match fold state and valuation", {
  ledgr_test_claim("LCL-0094", block = "LTB-0094", rule = "contract-context-inspection", kind = "reference", faults = c("batch_fault", "drop_hold", "fault_before_append", "reused_lookup", "sizing_skip_recorded", "targets_wrong_refusal"))
  ts <- as.POSIXct("2026-01-01", tz = "UTC") + 86400 * 0:2
  bars <- do.call(rbind, lapply(seq_along(ts), function(i) {
      data.frame(ts_utc = rep(ts[[i]], 2L), instrument_id = c("AAA", "BBB"), open = c(10, 20), high = c(10, 20),
          low = c(10, 20), close = c(10, 20), volume = c(1000, 1000), stringsAsFactors = FALSE)
  }))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  observed <- new.env(parent = emptyenv())
  observed$pulse <- 0L
  weights <- ledgr_weights(c(AAA = 0.5, BBB = 0.5))
  strategy <- function(ctx, params) {
      observed$pulse <- observed$pulse + 1L
      if (observed$pulse == 1L) {
          observed$first <- list(cash = ctx$cash, equity = ctx$equity, positions = ctx$hold(), target = ledgr_target_rebalance(ctx,
              weights = weights))
          return(ledgr_strategy_result(ctx$hold(), pulses_seen = 3L))
      }
      else {
          observed$state <- ctx$state
      }
      ctx$hold()
  }
  experiment <- ledgr_experiment(snapshot = snapshot, strategy = strategy, opening = ledgr_opening(cash = 100, positions = c(BBB = 2,
      AAA = 1), cost_basis = c(BBB = 20, AAA = 10)), cost_model = ledgr_cost_zero(), portfolio_state = list(pulses_seen = 0L))
  backtest <- ledgr_run(experiment, run_id = "pulse-snapshot-fold-oracle")
  on.exit(close(backtest), add = TRUE)
  pulse <- ledgr_pulse_snapshot(snapshot, universe = c("AAA", "BBB"), ts_utc = ts[[1L]], cash = 100, positions = c(BBB = 2,
      AAA = 1))
  on.exit(close(pulse), add = TRUE)
  testthat::expect_identical(pulse$cash, observed$first$cash)
  testthat::expect_identical(pulse$equity, observed$first$equity)
  testthat::expect_identical(pulse$hold(), observed$first$positions)
  testthat::expect_identical(ledgr_target_rebalance(pulse, weights = weights), observed$first$target)
  state_pulse <- ledgr_pulse_snapshot(snapshot, universe = c("AAA", "BBB"), ts_utc = ts[[2L]], cash = 100, positions = c(BBB = 2,
      AAA = 1), portfolio_state = list(pulses_seen = 3L))
  on.exit(close(state_pulse), add = TRUE)
  testthat::expect_identical(state_pulse$state$pulses_seen, observed$state$pulses_seen)
  testthat::expect_false("initial_cash" %in% names(formals(ledgr_pulse_snapshot)))
  testthat::expect_error(ledgr_pulse_snapshot(snapshot, universe = c("AAA", "BBB"), ts_utc = ts[[1L]], initial_cash = 100),
      regexp = "Unused pulse-inspection argument")
  testthat::expect_error(ledgr_experiment(snapshot = snapshot, strategy = function(ctx, params) ctx$hold(), opening = ledgr_opening(cash = 100),
      cost_model = ledgr_cost_zero(), portfolio_state = list(callback = function() NULL)), class = "ledgr_invalid_strategy_state")
  testthat::expect_error(ledgr_pulse_snapshot(snapshot, universe = c("AAA", "BBB"), ts_utc = ts[[1L]], portfolio_state = list(callback = function() NULL)),
      class = "ledgr_invalid_strategy_state")
  printed <- capture.output(print(state_pulse))
  testthat::expect_true(any(grepl("Cash:      100", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("Equity:    150", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("Positions: 2 nonzero", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("State:     declared", printed, fixed = TRUE)))
  testthat::expect_false(any(grepl("pulses_seen", printed, fixed = TRUE)))
  local({
    bars <- ledgr_test_make_bars(c("AAA", "BBB"), as.Date("2020-01-01") + 0:4)
    snapshot <- ledgr_snapshot_from_df(bars)
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    pulse <- ledgr_pulse_snapshot(snapshot, c("AAA", "BBB"), max(bars$ts_utc), positions = c(AAA = 2))
    on.exit(close(pulse), add = TRUE)
    testthat::expect_identical(pulse$position, c(AAA = 2, BBB = 0))
    testthat::expect_true(all(is.na(pulse$entry_price)))
    testthat::expect_true(all(is.na(pulse$entry_at)))
    testthat::expect_true(all(is.na(pulse$exit_at)))
  })
})

testthat::test_that("retired context names stay absent and rule hashes stay stable", {
  ledgr_test_claim("LCL-0084", block = "LTB-0084", rule = "contract-context-pulse-data", kind = "reference")
  universe <- c("AAA", "BBB")
  bars <- data.frame(instrument_id = universe, ts_utc = as.POSIXct(rep("2026-01-02 21:00:00", 2L), tz = "UTC"), open = c(10,
      20), high = c(11, 21), low = c(9, 19), close = c(10.5, 20.5), volume = c(100, 200), stringsAsFactors = FALSE)
  ctx <- ledgr:::ledgr_pulse_context(run_id = "surface", ts_utc = bars$ts_utc[[1L]], universe = universe, bars = bars,
      positions = c(AAA = 0, BBB = 3), cash = 100, equity = 161.5)
  ledgr_test_expect_refusal("context", "field_positions", ctx$positions)
  ledgr_test_expect_refusal("context", "field_targets", ctx$targets)
  ledgr_test_expect_refusal("context", "field_current_targets", ctx$current_targets)
  ledgr_test_expect_refusal("context", "field_safety_state", ctx$safety_state)
  testthat::expect_identical(ctx$position, c(AAA = 0, BBB = 3))
  intent <- ctx$hold()
  intent[["BBB"]] <- 0
  testthat::expect_identical(ctx$position[["BBB"]], 3)
  testthat::expect_identical(ctx$position[[2L]], 3)
  exports <- getNamespaceExports("ledgr")
  testthat::expect_true(all(c("ledgr_rule_argmax", "ledgr_rule_argmin") %in% exports))
  testthat::expect_false(any(c("ledgr_select_argmax", "ledgr_select_argmin") %in% exports))
  rule <- ledgr_rule_argmax("sharpe_ratio")
  testthat::expect_identical(ledgr:::ledgr_selection_rule_payload(rule), list(type_id = "argmax", schema_version = "v1",
      metric = "sharpe_ratio", direction = "max"))
  testthat::expect_identical(rule$selection_rule_hash, "cc82a9145ed03d08af24c05dbca0dadc824af9772131386868e335a2e28bbd57")
})
