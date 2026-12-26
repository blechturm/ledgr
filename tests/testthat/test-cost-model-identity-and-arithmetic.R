# contracts.md#contract-execution-cost-model
# Arithmetic of resolution is in test-fold-accounting.R. Here the independent
# hash is SHA-256 over the stored canonical plan string in R serialization,
# using digest directly. Raw JSON-byte hashing is not this identity format.

test_that("cost chains flatten no-ops, preserve order and reject invalid costs", {
  for (bad in c(-1, NA_real_, NaN, Inf)) {
    expect_error(ledgr::ledgr_cost_spread_bps(bad), class = "ledgr_invalid_cost_model")
    expect_error(ledgr::ledgr_cost_fixed_fee(bad), class = "ledgr_invalid_cost_model")
    expect_error(ledgr::ledgr_cost_notional_bps_fee(bad), class = "ledgr_invalid_cost_model")
  }
  model <- ledgr::ledgr_cost_chain(ledgr::ledgr_cost_spread_bps(20),
    ledgr::ledgr_cost_chain(ledgr::ledgr_cost_zero(), ledgr::ledgr_cost_fixed_fee(2)))
  steps <- ledgr::ledgr_cost_steps(model)
  expect_identical(vapply(steps, `[[`, "", "type_id"), c("spread_bps", "fixed_fee"))
  expect_identical(vapply(steps, `[[`, "", "stage"), c("price_transform", "fee_adder"))
  expect_length(ledgr::ledgr_cost_steps(ledgr::ledgr_cost_chain()), 0L)
  expect_error(ledgr::ledgr_cost_chain(ledgr::ledgr_cost_fixed_fee(2), ledgr::ledgr_cost_spread_bps(20)),
    class = "ledgr_invalid_cost_chain_order")
})

test_that("saved candidates, promotion and direct runs preserve cost identity and arithmetic", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) c(AAA = params$qty)
  model <- ledgr::ledgr_cost_chain(ledgr::ledgr_cost_spread_bps(20), ledgr::ledgr_cost_fixed_fee(2))
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(1000), cost_model = model)
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(two = list(strategy = list(qty = 2))), seed = 4L)
  # Buy two at 10 plus half of 20 bps (about 10.01), fee 2: cash 977.98,
  # marked value 24, equity 1001.98.
  expect_equal(sweep$final_equity, 1001.98, tolerance = 0)
  ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = "cost")
  candidate <- ledgr::ledgr_candidate(ledgr::ledgr_sweep_open(snapshot, "cost"), "two")
  promoted <- ledgr::ledgr_promote(exp, candidate, run_id = "cost-promoted")
  on.exit(close(promoted), add = TRUE)
  direct <- ledgr::ledgr_run(exp, params = list(qty = 2), seed = candidate$execution_seed, run_id = "cost-direct")
  on.exit(close(direct), add = TRUE)
  plan <- promoted$config$cost_model$cost_plan
  ordered <- list(args = list(), cost_schema_version = 1L, steps = list(
    list(args = list(bps = 20), stage = "price_transform", type_id = "spread_bps", version = 1L),
    list(args = list(amount = 2), stage = "fee_adder", type_id = "fixed_fee", version = 1L)
  ), type_id = "chain", version = 1L)
  bytes <- serialize(list("ledgr.cost", 1L, ordered), NULL, version = 2L, xdr = TRUE)
  hash <- digest::digest(bytes[-(1:14)], algo = "sha256", serialize = FALSE)
  expect_identical(promoted$config$cost_model$cost_model_hash, hash)
  expect_identical(direct$config$cost_model, promoted$config$cost_model)
  expect_identical(candidate$provenance$cost_model_hash, hash)
  expect_identical(candidate$provenance$cost_plan, plan)
  expect_identical(ledgr:::ledgr_record_projection(candidate$provenance$cost_plan), ordered)
  expect_identical(plan, ledgr:::ledgr_cost_model_payload(model))
  expect_identical(exp$cost_model_hash, hash)
  fills <- ledgr::ledgr_results(promoted, "fills")
  expect_identical(fills$qty, 2)
  # The booked price is the open times one plus half the spread, unrounded.
  expect_identical(fills$price, 10 * (1 + 20 / 20000))
  expect_identical(fills$fee, 2)
  expect_equal(tail(ledgr::ledgr_results(direct, "equity")$equity, 1), 1001.98, tolerance = 0)
  different <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(1000),
    cost_model = ledgr::ledgr_cost_fixed_fee(3))
  expect_false(identical(different$cost_model_hash, hash))
})
