# Inspection and signal views: feature contracts and the contract check, the
# long and wide pulse views, ledgr_pulse_snapshot() as a run's first pulse,
# the wrapping of strategy errors, and read-only interactive tools.
# contracts.md#contract-context-inspection
# contracts.md#contract-context-feature-path (interactive tools are read-only)
#
# Independent references: literal aliases, IDs and column names, hand SMA
# arithmetic, and the pin's recorded refusals (fixtures/features/refusals.csv;
# PROVENANCE.md there).

test_that("a Date cutoff settles a due dividend at that session close just as the first execution pulse", {
  at <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC")
  dividend <- ledgr::ledgr_facts_equity_corporate_actions(data.frame(fact_id = "due", subtype = "ordinary_cash_dividend",
    parent_instrument_id = "AAA", entitlement_time = at, effective_time = at, knowledge_time = at - 86400,
    complete = TRUE, provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 0.5,
    gross_cash_validated = TRUE, source = "test"))
  snapshot <- availability_snapshot(families = list(dividend))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env()
  withCallingHandlers({
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      signalCondition(structure(list(value = c(cash = ctx$cash, equity = ctx$equity, quantity = ctx$position[["AAA"]])),
        class = c("decision_observed", "condition")))
      ctx$hold()
    }, opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      cost_model = ledgr::ledgr_cost_zero())
    con <- ledgr:::get_connection(snapshot)
    counts <- function() {
      vapply(c("runs", "ledger_events", "equity_curve", "run_diagnostics"), function(table) {
        DBI::dbGetQuery(con, paste("SELECT COUNT(*) AS n FROM", table))$n
      }, numeric(1))
    }
    before <- counts()
    pulse <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = as.Date("2020-01-01"))
    expect_identical(pulse$ts_utc, "2020-01-01T16:00:00Z")
    expect_identical(c(cash = pulse$cash, equity = pulse$equity, quantity = pulse$position[["AAA"]]),
      c(cash = 101, equity = 121, quantity = 2))
    expect_identical(counts(), before)
    expect_null(seen$first)
    close(ledgr::ledgr_run(exp))
    expect_identical(seen$first, c(cash = 101, equity = 121, quantity = 2))
  }, decision_observed = function(event) {
    if (is.null(seen$first)) seen$first <- event$value })
})

# AAA and BBB on eight daily bars from 2020-01-01, closing 110 + k and 120 + k.
inspection_snapshot <- function() {
  ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 110 + 1:8, BBB = 120 + 1:8)), db_path = tempfile(fileext = ".duckdb"))
}

test_that("feature contracts list alias, ID, source and warmup for maps, lists and custom indicators", {
  contracts <- ledgr::ledgr_feature_contracts(ledgr::ledgr_feature_map(ret = ledgr::ledgr_ind_returns(5),
                                                                       sma = ledgr::ledgr_ind_sma(10)))
  expect_s3_class(contracts, "tbl_df")
  expect_identical(names(contracts), c("alias", "feature_id", "source", "requires_bars", "stable_after"))
  expect_identical(contracts$alias, c("ret", "sma"))
  expect_identical(contracts$feature_id, c("return_5", "sma_10"))
  expect_identical(contracts$source, c("ledgr", "ledgr"))
  # A five-session return needs six bars.
  expect_identical(contracts$requires_bars, c(6L, 10L))
  unnamed <- ledgr::ledgr_feature_contracts(list(ledgr::ledgr_ind_sma(3)))
  expect_identical(unnamed$alias, NA_character_)
  custom <- ledgr::ledgr_indicator(id = "custom_close", fn = function(window) tail(window$close, 1L), requires_bars = 1L)
  expect_identical(ledgr::ledgr_feature_contracts(list(signal = custom))$source, "custom")
  expect_error(ledgr::ledgr_feature_contracts(list(bad = "not an indicator")), class = "ledgr_invalid_args")
})

test_that("the contract check reports each instrument's bars and warmup feasibility without changing the snapshot", {
  # BBB stops after day 4, so it has four bars and cannot warm SMA(6).
  bars <- constant_bars(list(AAA = 110 + 1:8, BBB = 120 + 1:8))
  bars <- bars[!(bars$instrument_id == "BBB" & bars$ts_utc > as.POSIXct("2020-01-04", tz = "UTC")), ]
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  before <- ledgr::ledgr_snapshot_info(snapshot)$bar_count
  check <- ledgr::ledgr_feature_contract_check(snapshot, ledgr::ledgr_feature_map(ret = ledgr::ledgr_ind_returns(3),
                                                                                 sma = ledgr::ledgr_ind_sma(6)))
  expect_identical(names(check), c("alias", "instrument_id", "feature_id", "source", "requires_bars", "stable_after",
                                   "available_bars", "warmup_achievable"))
  expect_identical(check$instrument_id, c("AAA", "AAA", "BBB", "BBB"))
  expect_identical(check$feature_id, c("return_3", "sma_6", "return_3", "sma_6"))
  expect_identical(check$available_bars, c(8L, 8L, 4L, 4L))
  expect_identical(check$warmup_achievable, c(TRUE, TRUE, TRUE, FALSE))
  expect_identical(ledgr::ledgr_snapshot_info(snapshot)$bar_count, before)
})

test_that("inspection refuses unresolved parameterized maps and factories, and resolves feature params like a run", {
  snapshot <- inspection_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  map <- ledgr::ledgr_feature_map(fast = ledgr::ledgr_ind_sma(ledgr::ledgr_param("fast_n")), baseline = ledgr::ledgr_ind_sma(4))
  message <- "`features` contains parameterized declarations. Supply concrete values through `feature_params` before inspection."
  expect_error(ledgr::ledgr_feature_contracts(map), message, fixed = TRUE, class = "ledgr_feature_factory_requires_params")
  expect_error(ledgr::ledgr_feature_contract_check(snapshot, map), message, fixed = TRUE,
               class = "ledgr_feature_factory_requires_params")
  expect_identical(refusal_of(ledgr::ledgr_feature_contract_check(snapshot, function(params) list(ledgr::ledgr_ind_sma(params$n)))),
                   refusal_record("features", "check_factory"))
  expect_error(ledgr::ledgr_feature_contracts(map, feature_params = 2L), "`feature_params` must be NULL or a list.",
               fixed = TRUE, class = "ledgr_invalid_args")

  contracts <- ledgr::ledgr_feature_contracts(map, feature_params = list(fast_n = 2L))
  expect_identical(contracts$feature_id, c("sma_2", "sma_4"))
  check <- ledgr::ledgr_feature_contract_check(snapshot, map, feature_params = list(fast_n = 2L))
  expect_identical(unique(check$feature_id), c("sma_2", "sma_4"))

  seen <- new.env()
  withCallingHandlers({
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      signalCondition(structure(list(key = ctx$ts_utc, value = ctx$fast),
        class = c("decision_observed", "condition")))
      ctx$flat()
    }, features = map, opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
    close(ledgr::ledgr_run(exp, feature_params = list(fast_n = 2L), run_id = "resolved"))
    pulse <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-05T00:00:00Z", feature_params = list(fast_n = 2L))
    # Day 5: SMA(2) of 114 and 115.
    expect_identical(pulse$fast, c(AAA = 114.5, BBB = 124.5))
    expect_identical(seen[["2020-01-05T00:00:00Z"]], pulse$fast)
    for (field in c("feature_params", "active_alias_map", "alias_map_json", "alias_map_hash", "alias_map_version")) {
      expect_error(pulse[[field]], class = "ledgr_unknown_context_field", label = field)
    }
  }, decision_observed = function(event) {
    seen[[event$key]] <- event$value })
})

test_that("long and wide pulse views name and order rows and columns as contracted and equal the flat reads", {
  snapshot <- inspection_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  ctx <- ledgr::ledgr_pulse_snapshot(snapshot, universe = c("BBB", "AAA"), ts_utc = as.POSIXct("2020-01-06", tz = "UTC"),
    features = ledgr::ledgr_feature_map(z_ret = ledgr::ledgr_ind_returns(2), a_sma = ledgr::ledgr_ind_sma(3)), cash = 1000)
  long <- ledgr::ledgr_pulse_features(ctx)
  expect_identical(names(long), c("ts_utc", "instrument_id", "feature_id", "feature_value", "alias"))
  expect_s3_class(long$ts_utc, "POSIXct")
  # Decision-axis order, then map declaration order.
  expect_identical(long$instrument_id, c("BBB", "BBB", "AAA", "AAA"))
  expect_identical(long$alias, c("z_ret", "a_sma", "z_ret", "a_sma"))
  expect_identical(long$feature_id, c("return_2", "sma_3", "return_2", "sma_3"))
  # Day 6: SMA(3) of 114 to 116 is 115 for AAA, 125 for BBB.
  expect_identical(long$feature_value[long$alias == "a_sma"], c(125, 115))
  wide <- ledgr::ledgr_pulse_wide(ctx)
  # Wide blocks in radix instrument order.
  expect_identical(names(wide), c("ts_utc", "cash", "equity",
    paste0("AAA__", c("ohlcv_open", "ohlcv_high", "ohlcv_low", "ohlcv_close", "ohlcv_volume", "feature_z_ret", "feature_a_sma")),
    paste0("BBB__", c("ohlcv_open", "ohlcv_high", "ohlcv_low", "ohlcv_close", "ohlcv_volume", "feature_z_ret", "feature_a_sma"))))
  expect_identical(nrow(wide), 1L)
  expect_identical(wide$AAA__ohlcv_close, ctx$close[["AAA"]])
  expect_identical(wide$BBB__feature_z_ret, ctx$z_ret[["BBB"]])
  expect_identical(wide$AAA__feature_a_sma, 115)
  # Unmapped, rows follow radix concrete-ID order and use the engine ID.
  unmapped <- ledgr::ledgr_pulse_snapshot(snapshot, universe = "AAA", ts_utc = as.POSIXct("2020-01-06", tz = "UTC"),
    features = list(ledgr::ledgr_ind_sma(3), ledgr::ledgr_ind_returns(2)))
  expect_identical(ledgr::ledgr_pulse_features(unmapped)$feature_id, c("return_2", "sma_3"))
  expect_true(all(c("AAA__feature_return_2", "AAA__feature_sma_3") %in% names(ledgr::ledgr_pulse_wide(unmapped))))
  expect_error(ledgr::ledgr_pulse_features(ctx, c(x = "sma_9")), class = "ledgr_unknown_feature_id")
})

test_that("a known mapped feature over an empty decision axis gives typed empty views", {
  # The universe's only member leaves at session 2.
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12)), days = as.Date("2021-01-04") + 0:2,
                               membership = list("1" = "AAA", "2" = character()))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr::ledgr_universe_members("u"),
    features = ledgr::ledgr_feature_map(ret = ledgr::ledgr_ind_returns(1)), valuation_policy = ledgr::ledgr_valuation_stale(3),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  ctx <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-05T21:00:00Z")
  long <- ledgr::ledgr_pulse_features(ctx, c(ret = "return_1"))
  expect_identical(names(long), c("ts_utc", "instrument_id", "feature_id", "feature_value", "alias"))
  expect_identical(nrow(long), 0L)
  expect_s3_class(long$ts_utc, "POSIXct")
  expect_identical(names(ledgr::ledgr_pulse_wide(ctx, c(ret = "return_1"))), c("ts_utc", "cash", "equity"))
  expect_error(ledgr::ledgr_pulse_features(ctx, c(x = "return_9")), class = "ledgr_unknown_feature_id")
})

test_that("a pulse snapshot is the context a run starting at the cutoff passes its strategy, and it writes nothing", {
  snapshot <- inspection_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env()
  withCallingHandlers({
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      signalCondition(structure(list(value = list(cash = ctx$cash, equity = ctx$equity, hold = ctx$hold(), fast = ctx$fast,
        buyable = ctx$buyable)),
        class = c("decision_observed", "condition")))
      ctx$hold()
    }, features = ledgr::ledgr_feature_map(fast = ledgr::ledgr_ind_sma(3)),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(BBB = 2, AAA = 1), cost_basis = c(BBB = 120, AAA = 110)),
    cost_model = ledgr::ledgr_cost_zero())
    pulse <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-01T00:00:00Z")
    expect_identical(ledgr::ledgr_run_list(snapshot)$run_id, character())
    close(ledgr::ledgr_run(exp, run_id = "first-pulse"))
    expect_identical(pulse$cash, seen$first$cash)
    expect_identical(pulse$equity, seen$first$equity)
    # 100 + 2 * 121 + 1 * 111.
    expect_identical(pulse$equity, 453)
    expect_identical(pulse$hold(), seen$first$hold)
    expect_identical(pulse$fast, seen$first$fast)
    expect_identical(pulse$buyable, seen$first$buyable)

    expect_error(ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-02T00:00:00Z", universe = "AAA"), class = "ledgr_invalid_args")
    expect_error(ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-02T00:00:00Z", cash = 5), class = "ledgr_invalid_args")
    expect_error(ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-02T12:00:00Z"), class = "ledgr_history_outside_axis")
  }, decision_observed = function(event) {
    if (is.null(seen$first)) seen$first <- event$value })
})

# LDG-3466: the longest pulse label shifted its value out of the value column.
test_that("pulse prints keep the declared session second, exact balances and aligned context counts", {
  days <- as.Date("2020-01-01") + 0:2
  prices <- list(AAA = c(10, 11, 12), BBB = c(20, 21, 22))
  bars <- constant_bars(prices)
  bars$ts_utc <- bars$ts_utc + 21 * 3600 + 5
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, facts = ledgr::ledgr_facts(session_facts(days, close = "21:00:05")),
    price_basis = "split_adjusted")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(1234567.5), features = ledgr::ledgr_feature_map(fast = ledgr::ledgr_ind_sma(2)),
    cost_model = ledgr::ledgr_cost_zero())
  pulse <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-02T21:00:05Z")
  on.exit(close(pulse), add = TRUE)
  expect_identical(pulse$cash, 1234567.5)
  for (width in c(48L, 80L, 120L)) {
    withr::local_options(width = width)
    printed <- capture.output(shown <- withVisible(print(pulse)))
    expect_false(shown$visible)
    expect_s3_class(shown$value, "ledgr_pulse_context")
    expect_identical(shown$value, pulse)
    expect_identical(pulse$cash, 1234567.5)
    expect_true(all(nchar(printed, type = "width") <= width))
    expect_match(printed[1L], "^Pulse [|] 2020-01-02 21:00:05 UTC$")
    expect_match(grep("Universe:", printed, value = TRUE), "AAA, BBB$")
    expect_match(grep("Instruments:", printed, value = TRUE), paste0(" +", length(pulse$universe), "$"))
    expect_match(grep("Features:", printed, value = TRUE), " +1 feature$")
    expect_match(grep("Cash:", printed, value = TRUE), " +1,234,567[.]5$")
    expect_match(grep("Equity:", printed, value = TRUE), " +1,234,567[.]5$")
    expect_match(grep("State:", printed, value = TRUE), " none$")
    expect_match(grep("Nonzero holdings:", printed, value = TRUE), " 0$")
    entries <- grep("^  (Cash|Equity|Nonzero holdings):", printed, value = TRUE)
    value_columns <- attr(regexpr("^  [^:]+: +", entries), "match.length") + 1L
    expect_identical(value_columns, rep(value_columns[1L], 3L))
    expect_false(any(grepl("Daxis|columns", printed)))
  }
})

test_that("a pulse snapshot whose observe-and-settle stops before the context refuses", {
  # BBB is held from the opening but has no mark until session 3.
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12), BBB = c(NA, NA, 30)), days = as.Date("2021-01-04") + 0:2)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr::ledgr_universe_members("u"),
    valuation_policy = ledgr::ledgr_valuation_stale(3),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(BBB = 2), cost_basis = c(BBB = 25)),
    cost_model = ledgr::ledgr_cost_zero())
  expect_error(ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2021-01-04T21:00:00Z"), class = "ledgr_pulse_inspection_stopped")
})

test_that("a strategy error is wrapped naming the run, the pulse, the instruments and the feature IDs", {
  snapshot <- inspection_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (ctx$ts_utc == "2020-01-03T00:00:00Z") stop("boom")
    ctx$flat()
  }, features = ledgr::ledgr_feature_map(fast = ledgr::ledgr_ind_sma(2)), opening = ledgr::ledgr_opening(cash = 1000),
  cost_model = ledgr::ledgr_cost_zero())
  e <- tryCatch(ledgr::ledgr_run(exp, run_id = "wrapped"), error = identity)
  expect_s3_class(e, "ledgr_strategy_error")
  for (part in c("run_id=wrapped", "ts_utc=2020-01-03T00:00:00Z", "Instruments: AAA, BBB", "Available feature IDs: sma_2")) {
    expect_match(conditionMessage(e), part, fixed = TRUE)
  }
  expect_identical(conditionMessage(e$parent), "boom")
})

test_that("the indicator development window holds exactly the lookback rows and changes nothing", {
  snapshot <- inspection_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  before <- ledgr::ledgr_snapshot_info(snapshot)
  dev <- ledgr::ledgr_indicator_dev(snapshot, "AAA", "2020-01-06T00:00:00Z", lookback = 3)
  expect_identical(dev$window$close, c(114, 115, 116))
  expect_output(got <- dev$test(function(window) mean(window$close)), "Result: 115", fixed = TRUE)
  expect_identical(got, 115)
  expect_output(print(dev), "Indicator Development", fixed = TRUE)
  expect_identical(ledgr::ledgr_snapshot_info(snapshot), before)
  expect_identical(ledgr::ledgr_run_list(snapshot)$run_id, character())
})

test_that("strategy cleanup finishes before its error receives pulse context", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    # Cleanup changes the existing lookup's error disclosure. The wrapper
    # must read that disclosure after unwinding the strategy callback.
    on.exit({
      lookup <- .subset2(ctx, ".pulse_lookup")
      lookup$feature_lookup$available_message <- "cleanup-complete"
    })
    stop("primary failure", call. = FALSE)
  }
  expect_error(ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero()), class = "ledgr_strategy_tier3")
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  # Exercise the internal fold producer: public strategy preflight correctly
  # rejects private lookup access, which this unwind input needs.
  exp$strategy <- strategy
  spec <- fold_input(exp)
  handler <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("cleanup"))
  error <- tryCatch(ledgr:::ledgr_fold_envelope(spec, handler), error = identity)
  expect_s3_class(error, "ledgr_strategy_error")
  expect_match(conditionMessage(error), "Available feature IDs: cleanup-complete", fixed = TRUE)
  expect_identical(conditionMessage(error$parent), "primary failure")
  expect_identical(error$original_error, error$parent)
})
