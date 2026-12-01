# Cost-model construction and identity (contracts.md#contract-execution-cost-model)
# and the experiment's required cost and timing arguments
# (contracts.md#contract-config-construction).
#
# Reference: literal constructor fields, step orders and descriptions.
# Invariant: a chain's identity is the same for equal content (nested or
# zero-interleaved) and differs for different content.
# Negative: the constructor, chain-order and experiment-argument refusal classes.
#
# Not tested here: cost resolution of prices and fees (test-fold-accounting.R)
# and cost identity carried through runs, sweeps and promotion
# (test-fold-accounting.R).

testthat::test_that("cost constructors store their canonical type, stage and arguments and refuse invalid amounts", {
  ledgr_test_claim("LCL-1070", block = "LTB-1070", rule = "contract-execution-cost-model", kind = "reference")
  steps <- list(ledgr_cost_spread_bps(5), ledgr_cost_fixed_fee(1.25), ledgr_cost_notional_bps_fee(2), ledgr_cost_zero())
  for (s in steps) testthat::expect_s3_class(s, "ledgr_cost_model")
  testthat::expect_identical(vapply(steps, `[[`, "", "type_id"), c("spread_bps", "fixed_fee", "notional_bps_fee", "zero"))
  testthat::expect_identical(vapply(steps, `[[`, "", "stage"), c("price_transform", "fee_adder", "fee_adder", "identity"))
  testthat::expect_equal(c(steps[[1L]]$args$bps, steps[[2L]]$args$amount, steps[[3L]]$args$bps), c(5, 1.25, 2))
  testthat::expect_error(ledgr_cost_spread_bps(-1), class = "ledgr_invalid_cost_model")
  testthat::expect_error(ledgr_cost_fixed_fee(NA_real_), class = "ledgr_invalid_cost_model")
  testthat::expect_error(ledgr_cost_notional_bps_fee(Inf), class = "ledgr_invalid_cost_model")
  # A fixed fee reaches the fill; a negative one refuses at construction.
  bar <- list(instrument_id = "AAA", ts_utc = "2020-01-02T00:00:00Z", open = 100)
  fill <- function(fee) ledgr_test_next_open_fill(desired_qty_delta = 1, next_bar = bar, spread_bps = 0, commission_fixed = fee)
  testthat::expect_equal(fill(2.5)$fill$fee, 2.5)
  testthat::expect_error(fill(-0.1), class = "ledgr_invalid_cost_model")
  # The description is one line naming every step; the zero model is zero cost.
  desc <- ledgr_cost_describe(ledgr_cost_chain(ledgr_cost_spread_bps(5), ledgr_cost_fixed_fee(1)))
  testthat::expect_length(desc, 1L)
  testthat::expect_type(desc, "character")
  testthat::expect_match(desc, "ledgr cost model: 2 step\\(s\\)")
  testthat::expect_match(desc, "spread_bps")
  testthat::expect_match(desc, "fixed_fee")
  testthat::expect_match(ledgr_cost_describe(ledgr_cost_zero()), "zero cost")
})

testthat::test_that("a cost chain keeps its step order, refuses a fee before a price transform and has a content identity", {
  ledgr_test_claim("LCL-1071", block = "LTB-1071", rule = "contract-execution-cost-model", kind = "invariant")
  flat <- ledgr_cost_chain(ledgr_cost_spread_bps(5), ledgr_cost_fixed_fee(1), ledgr_cost_notional_bps_fee(2))
  testthat::expect_s3_class(flat, "ledgr_cost_model")
  testthat::expect_identical(flat$type_id, "chain")
  steps <- ledgr_cost_steps(flat)
  testthat::expect_identical(vapply(steps, `[[`, "", "type_id"), c("spread_bps", "fixed_fee", "notional_bps_fee"))
  testthat::expect_identical(vapply(steps, `[[`, "", "stage"), c("price_transform", "fee_adder", "fee_adder"))
  testthat::expect_error(ledgr_cost_chain(ledgr_cost_fixed_fee(1), ledgr_cost_spread_bps(5)), class = "ledgr_invalid_cost_chain_order")
  testthat::expect_s3_class(ledgr_cost_chain(), "ledgr_cost_model")
  testthat::expect_length(ledgr_cost_steps(ledgr_cost_chain()), 0L)
  # Nested and zero-interleaved chains flatten to the same three steps and hash.
  hash <- ledgr:::ledgr_cost_model_hash
  nested <- ledgr_cost_chain(ledgr_cost_chain(ledgr_cost_spread_bps(5), ledgr_cost_fixed_fee(1)), ledgr_cost_notional_bps_fee(2))
  zeroed <- ledgr_cost_chain(ledgr_cost_spread_bps(5), ledgr_cost_zero(), ledgr_cost_fixed_fee(1), ledgr_cost_notional_bps_fee(2))
  testthat::expect_length(ledgr_cost_steps(nested), 3L)
  testthat::expect_length(ledgr_cost_steps(zeroed), 3L)
  testthat::expect_identical(hash(nested), hash(flat))
  testthat::expect_identical(hash(zeroed), hash(flat))
  # The identity is a 64-digit hash, equal for equal content, different for a
  # changed spread or step; the plan names its schema and step types.
  a <- ledgr_cost_chain(ledgr_cost_spread_bps(5), ledgr_cost_fixed_fee(1))
  testthat::expect_match(hash(a), "^[0-9a-f]{64}$")
  testthat::expect_identical(hash(a), hash(ledgr_cost_chain(ledgr_cost_spread_bps(5), ledgr_cost_fixed_fee(1))))
  testthat::expect_false(identical(hash(a), hash(ledgr_cost_chain(ledgr_cost_spread_bps(6), ledgr_cost_fixed_fee(1)))))
  testthat::expect_false(identical(hash(a), hash(ledgr_cost_chain(ledgr_cost_fixed_fee(1), ledgr_cost_notional_bps_fee(2)))))
  plan <- ledgr:::ledgr_cost_plan_json(a)
  testthat::expect_type(plan, "character")
  for (field in c('"cost_schema_version":1', '"type_id":"chain"', '"type_id":"spread_bps"')) {
    testthat::expect_match(plan, field, fixed = TRUE)
  }
})

# ledgr-test-profile: heavy_protocol
testthat::test_that("an experiment refuses an omitted cost model and an unclassed timing model", {
  ledgr_test_claim("LCL-1072", block = "LTB-1072", rule = "contract-config-construction", kind = "negative")
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:1)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$flat()
  experiment <- function(...) ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot, strategy = strategy, ...)
  testthat::expect_error(experiment(), class = "ledgr_cost_model_unspecified")
  testthat::expect_error(ledgr_test_run(data = ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:4), strategy = strategy),
                         class = "ledgr_cost_model_unspecified")
  timing <- ledgr_timing_next_open()
  exp <- experiment(timing_model = timing, cost_model = ledgr_cost_zero())
  testthat::expect_s3_class(timing, "ledgr_timing_model")
  testthat::expect_s3_class(exp$timing_model, "ledgr_timing_model")
  testthat::expect_identical(exp$timing_model$type_id, "next_open")
  testthat::expect_error(experiment(timing_model = list(type_id = "next_open"), cost_model = ledgr_cost_zero()),
                         class = "ledgr_invalid_timing_model")
})
