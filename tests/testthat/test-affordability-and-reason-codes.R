# contracts.md#contract-availability-affordability
# References: literal cash priorities, exact 1e-8 tolerance and cash arithmetic.

test_that("affordability credits accepted sales first and scans purchases in stable ID order before emitting axis order", {
  ids <- c("Zbuy", "Abuy", "Sell")
  plan <- ledgr:::ledgr_plan_pulse(context_pos = 1:3, target_qty = c(10, 10, 0), position = c(0, 0, 10),
    actionable_k = 1:3, member = rep(TRUE, 3), exec_ts = 1577957400, next_open = rep(10, 3),
    execution_view = list(member = rep(TRUE, 3), restricted = rep(FALSE, 3),
      reason_offset = integer(3), reason_count = integer(3), reason_code = integer()), epoch_valid = TRUE,
    cost_resolver = ledgr:::ledgr_cost_resolver_from_model(ledgr::ledgr_cost_zero()),
    cash = 0, instrument_ids = ids)
  expect_identical(ids[plan$fill$pos], c("Abuy", "Sell"))
  expect_equal(plan$fill$qty, c(10, 10), tolerance = 0)
  expect_equal(plan$expected_final_cash, 0, tolerance = 0)
  expect_identical(ids[plan$rejection$pos], "Zbuy")
  expect_identical(ledgr:::.ledgr_plan_reason_levels[plan$rejection$primary], "insufficient_cash")
})

test_that("rejected sales fund no purchases and no-bar execution never fabricates a price", {
  for (missing in c(FALSE, TRUE)) {
    reasons <- ledgr:::ledgr_carrier_segments(2L, if (missing) integer() else 1L, if (missing) integer() else 5L)
    plan <- ledgr:::ledgr_plan_pulse(context_pos = 1:2, target_qty = c(0, 10), position = c(10, 0),
      actionable_k = 1:2, member = rep(TRUE, 2), exec_ts = 1577957400,
      next_open = c(if (missing) NA_real_ else 10, 10),
      execution_view = list(member = rep(TRUE, 2), restricted = c(!missing, FALSE),
        reason_offset = reasons$offset, reason_count = reasons$count, reason_code = reasons$code), epoch_valid = TRUE,
      cost_resolver = ledgr:::ledgr_cost_resolver_from_model(ledgr::ledgr_cost_zero()),
      cash = 0, instrument_ids = c("Sell", "Buy"))
    expect_length(plan$fill$k, 0L)
    expect_equal(plan$expected_final_cash, 0, tolerance = 0)
    expect_identical(ledgr:::.ledgr_plan_reason_levels[plan$rejection$primary],
      c(if (missing) "execution_bar_missing" else "trading_halted", "insufficient_cash"))
  }
})

test_that("the fixed affordability tolerance admits a deficit below 1e-8 and rejects one above it", {
  for (price in c(5e-9, 2e-8)) {
    plan <- ledgr:::ledgr_plan_pulse(context_pos = 1L, target_qty = 1, position = 0, actionable_k = 1L,
      member = TRUE, exec_ts = 1577957400, next_open = price, epoch_valid = TRUE,
      execution_view = list(member = TRUE, restricted = FALSE, reason_offset = 0L, reason_count = 0L, reason_code = integer()),
      cost_resolver = ledgr:::ledgr_cost_resolver_from_model(ledgr::ledgr_cost_zero()),
      cash = 0, instrument_ids = "Buy")
    if (price == 5e-9) {
      expect_length(plan$fill$k, 1L)
      expect_equal(plan$expected_final_cash, -5e-9, tolerance = 0)
    } else {
      expect_length(plan$fill$k, 0L)
      expect_equal(plan$expected_final_cash, 0, tolerance = 0)
      expect_identical(ledgr:::.ledgr_plan_reason_levels[plan$rejection$primary], "insufficient_cash")
    }
  }
})

test_that("accepted fills keep decision order and reconciliation records both cash orders without an intrapulse cash floor", {
  # Decision axis Bbuy, Zsell, Abuy; C order Abuy, Bbuy, Zsell; the cash scan credits Zsell first.
  snapshot <- availability_snapshot(list(Bbuy = rep(10, 4), Zsell = rep(10, 4), Abuy = rep(10, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (ctx$ts_utc == "2020-01-01T16:00:00Z") c(Bbuy = 5, Zsell = 0, Abuy = 10) else ctx$hold()
  }, universe = c("Bbuy", "Zsell", "Abuy"),
    opening = ledgr::ledgr_opening(cash = 0, positions = c(Zsell = 20), cost_basis = c(Zsell = 10)),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  fills <- ledgr::ledgr_results(bt, "fills")
  # Emitted in axis order, so cash passes through -50 after Bbuy: no intrapulse floor.
  expect_identical(fills$instrument_id, c("Bbuy", "Zsell", "Abuy"))
  expect_identical(fills$side, c("BUY", "SELL", "BUY"))
  expect_equal(fills$qty, c(5, 20, 10), tolerance = 0)
  # 0 + 20 * 10 - 5 * 10 - 10 * 10 = 50 after the fills at the second open.
  expect_equal(ledgr::ledgr_results(bt, "equity")$cash, c(0, 50, 50, 50), tolerance = 0)
  expect_equal(ledgr::ledgr_results(bt, "equity")$equity, rep(200, 4), tolerance = 0)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  execution <- d[d$stage == "execution" & d$outcome == "filled", ]
  expect_identical(execution$reason_code, c("", "", ""))
  reconciliation <- d[d$reason_code == "affordability_reconciled", ]
  expect_equal(nrow(reconciliation), 4L)
  amounts <- ledgr::ledgr_results(bt, "reconciliation")
  expect_identical(amounts$diagnostic_seq, reconciliation$diagnostic_seq)
  expect_identical(amounts$ts_utc, reconciliation$ts_utc)
  expect_identical(reconciliation$detail, vector("list", 4L))
  detail <- amounts[1, ]
  expect_equal(detail$cash_before, 0, tolerance = 0)
  expect_equal(detail$virtual_final_cash, 50, tolerance = 0)
  expect_equal(detail$recorded_final_cash, 50, tolerance = 0)
})

test_that("publication refuses nonfinite reconciliation values in production", {
  expect_no_error(ledgr:::ledgr_fold_reconciliation_check(100, 90, 90, 10, 10, 10))
  for (field in 1:6) {
    values <- as.list(c(100, 90, 90, 10, 10, 10))
    values[[field]] <- Inf
    expect_error(do.call(ledgr:::ledgr_fold_reconciliation_check, values), class = "ledgr_config_non_finite")
  }
})
