# The supported strategy surface
# (contracts.md#contract-strategy-supported-surface): the explicit signal
# wrapper, the function(ctx, params) signature and the refusal of legacy
# strategy objects; and a strategy reading an undeclared alias
# (contracts.md#contract-context-pulse-data).
#
# Reference: literal target quantities from literal signals.
# Negative: the pin's recorded class chain and literal message
# (fixtures/strategy-surface/refusals.csv), and the literal signature and
# unknown-field messages.
#
# Not tested here: target validation of a strategy's return value
# (test-fold-strategy-outputs.R), the wrapper on eligibility and restricted
# IDs (test-strategy-context-entrances.R), the wrapper's preflight tier
# (test-strategy-reproducibility.R) and strategy provenance
# (test-strategy-provenance.R).

testthat::test_that("ledgr_signal_strategy maps scalar and named signals to the configured target quantities", {
  ledgr_test_claim("LCL-1919", block = "LTB-1919", rule = "contract-strategy-supported-surface",
                   kind = "reference")
  ts <- "2020-01-02T00:00:00Z"
  one_ctx <- ledgr:::ledgr_pulse_context(
    run_id = "run-1",
    ts_utc = ts,
    universe = "AAA",
    bars = data.frame(instrument_id = "AAA", ts_utc = ts, close = 1, stringsAsFactors = FALSE),
    cash = 1000,
    equity = 1000
  )

  scalar <- ledgr_signal_strategy(function(ctx, params) "LONG", long_qty = 5)
  testthat::expect_identical(scalar(one_ctx), c(AAA = 5))

  multi_ctx <- ledgr:::ledgr_pulse_context(
    run_id = "run-2",
    ts_utc = ts,
    universe = c("AAA", "BBB"),
    bars = data.frame(
      instrument_id = c("AAA", "BBB"),
      ts_utc = c(ts, ts),
      close = c(1, 2),
      stringsAsFactors = FALSE
    ),
    cash = 1000,
    equity = 1000
  )

  vectorized <- ledgr_signal_strategy(
    function(ctx, params) c(AAA = "LONG", BBB = "FLAT"),
    long_qty = 2,
    flat_qty = 0
  )
  targets <- vectorized(multi_ctx)
  testthat::expect_identical(targets, c(AAA = 2, BBB = 0))
  testthat::expect_error(
    ledgr:::ledgr_validate_strategy_targets(targets, c("AAA", "BBB")),
    NA
  )

})

# A durable run.
# ledgr-test-profile: review
testthat::test_that("a ledgr_signal_strategy wrapper runs through the backtest path, every fill buying the long quantity", {
  ledgr_test_claim("LCL-1939", block = "LTB-1939", rule = "contract-strategy-supported-surface", kind = "reference",
                   faults = c("batch_fault", "cost_columns_short", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  bars <- ledgr_test_make_bars(
    instrument_ids = c("AAA", "BBB"),
    ts_utc = c("2020-01-01", "2020-01-02", "2020-01-03", "2020-01-06")
  )
  wrapped <- ledgr_signal_strategy(
    function(ctx, params) stats::setNames(rep("LONG", length(ctx$universe)), ctx$universe),
    long_qty = 1
  )
  bt <- ledgr_test_run(
    data = bars,
    strategy = wrapped,
    start = "2020-01-01",
    end = "2020-01-03",
    db_path = db_path,
    cost_model = ledgr_cost_zero()
  )
  fills <- ledgr_run_fills(bt)
  testthat::expect_s3_class(fills, "tbl_df")
  testthat::expect_true(nrow(fills) > 0)
  testthat::expect_true(all(fills$qty == 1))
})

testthat::test_that("ledgr_signal_strategy refuses a scalar signal on several instruments and an unknown signal code", {
  ledgr_test_claim("LCL-1920", block = "LTB-1920", rule = "contract-strategy-supported-surface",
                   kind = "negative")
  ts <- "2020-01-02T00:00:00Z"
  ctx <- ledgr:::ledgr_pulse_context(
    run_id = "run-1",
    ts_utc = ts,
    universe = c("AAA", "BBB"),
    bars = data.frame(
      instrument_id = c("AAA", "BBB"),
      ts_utc = c(ts, ts),
      close = c(1, 2),
      stringsAsFactors = FALSE
    ),
    cash = 1000,
    equity = 1000
  )

  ambiguous <- ledgr_signal_strategy(function(ctx, params) "LONG")
  ledgr_test_expect_refusal("strategy-surface", "wrapper_scalar_on_two", ambiguous(ctx))

  unknown <- ledgr_signal_strategy(function(ctx, params) c(AAA = "BUY", BBB = "FLAT"))
  ledgr_test_expect_refusal("strategy-surface", "wrapper_unknown_code", unknown(ctx))
})

# Two ledgr_test_run() calls, each sealing a snapshot before the refusal.
# ledgr-test-profile: review
testthat::test_that("a strategy with another signature, or params holding a function, refuses at construction", {
  ledgr_test_claim("LCL-1921", block = "LTB-1921", rule = "contract-strategy-supported-surface",
                   kind = "negative")
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  bad_signature <- function(ctx, params, extra) ctx$flat()
  ledgr_test_expect_refusal("strategy-surface", "signature_extra_argument",
    ledgr_test_run(
      data = test_bars,
      strategy = bad_signature,
      start = "2020-01-01",
      end = "2020-01-05",
      db_path = db_path,
      cost_model = ledgr_cost_zero()
    ))

  strategy <- function(ctx, params) ctx$flat()
  ledgr_test_expect_refusal("strategy-surface", "params_function",
    ledgr_test_run(
      data = test_bars,
      strategy = strategy,
      strategy_params = list(fn = function() 1),
      start = "2020-01-01",
      end = "2020-01-05",
      db_path = tempfile(fileext = ".duckdb"),
      cost_model = ledgr_cost_zero()
    ))
})

testthat::test_that("a legacy strategy object refuses with the function(ctx, params) message instead of being stored", {
  ledgr_test_claim("LCL-1922", block = "LTB-1922", rule = "contract-strategy-supported-surface",
                   kind = "negative")
  # The refusal is the experiment constructor's, whatever the bars: a fresh
  # copy of the shared three_daily fixture carries it.
  snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("three_daily"), ledgr_test_fixtures$three_daily$snapshot_id)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  legacy_strategy <- list(on_pulse = function(ctx) ctx$flat())
  testthat::expect_error(
    ledgr_experiment(snapshot, legacy_strategy, opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero()),
    "`strategy` must be a function with signature function(ctx, params).",
    fixed = TRUE,
    class = "ledgr_invalid_experiment_strategy"
  )
})

# Two refused runs; kept outside the ordinary lanes by the accepted disposition.
# ledgr-test-profile: heavy_protocol
testthat::test_that("the demo SMA crossover strategy refuses at run when its fast alias is undeclared", {
  ledgr_test_claim("LCL-1923", block = "LTB-1923", rule = "contract-context-pulse-data",
                   kind = "negative",
                   faults = c("lost_parent"))
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:1)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  no_alias_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot = snapshot,
    strategy = ledgr_demo_sma_crossover_strategy(),
    features = list(ledgr_ind_sma(2)),
    cost_model = ledgr_cost_zero()
  )
  # Without a feature map the strategy's flat alias column is absent.
  no_alias_err <- testthat::expect_error(
    ledgr_run(no_alias_exp, params = list(qty = 1, threshold = 0), run_id = "demo_no_alias"),
    class = "ledgr_unknown_context_field"
  )
  testthat::expect_match(
    conditionMessage(no_alias_err),
    "Unknown pulse context field `fast`.",
    fixed = TRUE
  )

  wrong_alias_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot = snapshot,
    strategy = ledgr_demo_sma_crossover_strategy(),
    features = ledgr_feature_map(
      quick = ledgr_ind_sma(ledgr_param("fast_n")),
      slow = ledgr_ind_sma(ledgr_param("slow_n"))
    ),
    cost_model = ledgr_cost_zero()
  )
  wrong_alias_err <- testthat::expect_error(
    ledgr_run(
      wrong_alias_exp,
      feature_params = list(fast_n = 2L, slow_n = 4L),
      params = list(qty = 1, threshold = 0),
      run_id = "demo_missing_fast_alias"
    ),
    class = "ledgr_unknown_context_field"
  )
  testthat::expect_match(
    conditionMessage(wrong_alias_err),
    "Unknown pulse context field `fast`.",
    fixed = TRUE
  )
})
