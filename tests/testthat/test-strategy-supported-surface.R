# The supported strategy surface: the explicit signal wrapper, the
# function(ctx, params) signature, canonical-JSON params and the refusal of
# legacy strategy objects; a strategy reading an undeclared alias.
# contracts.md#contract-strategy-supported-surface
# contracts.md#contract-context-pulse-data (an undeclared alias)
#
# Raw signal strings returned as targets refuse in test-strategy-outputs.R
# (the character-target case) and negative targets in test-fold-accounting.R
# (short exposure).
#
# Independent references: literal quantities, and the pin's recorded refusals
# (fixtures/strategy-surface/refusals.csv; PROVENANCE.md there).

# A context on AAA and BBB (closes 1 and 2) or on AAA alone, cash 1000.
wrapper_context <- function(ids = c("AAA", "BBB")) {
  ts <- "2020-01-02T00:00:00Z"
  ledgr:::ledgr_pulse_context(run_id = "run-1", ts_utc = ts, universe = ids,
    bars = data.frame(instrument_id = ids, ts_utc = ts, close = seq_along(ids), stringsAsFactors = FALSE),
    cash = 1000, equity = 1000)
}

surface_snapshot <- function() {
  ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12, 13, 14, 15), BBB = c(20, 21, 22, 23, 24, 25))),
                                db_path = tempfile(fileext = ".duckdb"))
}

test_that("the signal wrapper maps scalar and named signals to its configured quantities", {
  long <- ledgr::ledgr_signal_strategy(function(ctx, params) "LONG", long_qty = 5)
  expect_identical(long(wrapper_context("AAA"), list()), c(AAA = 5))
  named <- ledgr::ledgr_signal_strategy(function(ctx, params) c(AAA = "LONG", BBB = "FLAT"), long_qty = 2, flat_qty = 0)
  expect_identical(named(wrapper_context(), list()), c(AAA = 2, BBB = 0))

  scalar_on_two <- ledgr::ledgr_signal_strategy(function(ctx, params) "LONG")
  expect_identical(refusal_of(scalar_on_two(wrapper_context(), list())),
                   refusal_record("strategy-surface", "wrapper_scalar_on_two"))
  unknown <- ledgr::ledgr_signal_strategy(function(ctx, params) c(AAA = "BUY", BBB = "FLAT"))
  expect_identical(refusal_of(unknown(wrapper_context(), list())), refusal_record("strategy-surface", "wrapper_unknown_code"))
})

test_that("a signal-wrapper strategy runs through ledgr_run, every fill buying the long quantity", {
  snapshot <- surface_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- ledgr::ledgr_signal_strategy(function(ctx, params) c(AAA = "LONG", BBB = "LONG"), long_qty = 1)
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
                                 cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "wrapped")
  on.exit(close(bt), add = TRUE)
  fills <- as.data.frame(ledgr::ledgr_results(bt, "fills"))
  # A target of 1 from day 1 on fills once per instrument, at day 2's open.
  expect_identical(sort(fills$instrument_id), c("AAA", "BBB"))
  expect_identical(fills$qty, c(1, 1))
  expect_identical(unique(fills$side), "BUY")
})

test_that("another signature, params holding a function and a legacy strategy object refuse", {
  snapshot <- surface_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  make <- function(strategy) {
    ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 100000), cost_model = ledgr::ledgr_cost_zero())
  }
  expect_identical(refusal_of(make(function(ctx, params, extra) ctx$flat())),
                   refusal_record("strategy-surface", "signature_extra_argument"))
  exp <- make(function(ctx, params) ctx$flat())
  error <- expect_error(ledgr::ledgr_run(exp, params = list(fn = function() 1)),
                        class = "ledgr_invalid_parameter_value")
  expect_s3_class(error, "ledgr_invalid_strategy_params")
  expect_identical(error$path, 'params[["fn"]]')
  expect_error(make(list(on_pulse = function(ctx) ctx$flat())),
               "`strategy` must be a function with signature function(ctx, params).", fixed = TRUE,
               class = "ledgr_invalid_experiment_strategy")
  expect_identical(ledgr::ledgr_run_list(snapshot)$run_id, character())
})

test_that("the demo SMA crossover refuses at run when its fast alias is undeclared", {
  snapshot <- surface_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  for (features in list(list(ledgr::ledgr_ind_sma(2)), ledgr::ledgr_feature_map(quick = ledgr::ledgr_ind_sma(2),
                                                                                 slow = ledgr::ledgr_ind_sma(3)))) {
    exp <- ledgr::ledgr_experiment(snapshot, ledgr::ledgr_demo_sma_crossover_strategy(), features = features,
                                   opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
    expect_error(ledgr::ledgr_run(exp, params = list(qty = 1, threshold = 0)), "Unknown pulse context field `fast`.",
                 fixed = TRUE, class = "ledgr_unknown_context_field")
  }
})
