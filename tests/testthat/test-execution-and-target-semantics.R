# contracts.md#contract-availability-targets
# References: literal target vectors and hand allocation arithmetic.

test_that("restricted holdings allow hold or exit and held nonmembers may reduce without reversing", {
  current <- c(M = 0, L = 10, H = 4)
  view <- list(member = c(M = TRUE, L = FALSE, H = TRUE), target_restricted = c(M = FALSE, L = FALSE, H = TRUE))
  expect_invisible(ledgr:::ledgr_availability_validate_strategy_targets(c(M = 2, L = 5, H = 0), current, view))
  expect_invisible(ledgr:::ledgr_availability_validate_strategy_targets(c(M = 2, L = 10, H = 4), current, view))
  for (target in list(c(M = 0, L = 11, H = 4), c(M = 0, L = -1, H = 4))) {
    e <- expect_error(ledgr:::ledgr_availability_validate_strategy_targets(target, current, view),
      class = "ledgr_invalid_strategy_result")
    expect_identical(e$reason, "nonmember_exposure_increase")
    expect_identical(e$instrument_ids, "L")
  }
  e <- expect_error(ledgr:::ledgr_availability_validate_strategy_targets(c(M = 0, L = 5, H = 2), current, view),
    class = "ledgr_invalid_strategy_result")
  expect_identical(e$reason, "restricted_target")
  expect_identical(e$instrument_ids, "H")
})

test_that("post-risk targets can only shrink strategy intent and existing shorts may hold or cover", {
  expect_invisible(ledgr:::ledgr_availability_validate_post_risk(c(A = 0, B = 3), c(A = -2, B = 5)))
  for (target in c(-1, 3)) {
    e <- expect_error(ledgr:::ledgr_availability_validate_post_risk(c(A = target), c(A = 2)),
      class = "ledgr_post_risk_inadmissible")
    expect_identical(e$reason, "post_risk_inadmissible")
  }
  for (target in c(-2, -1, 0)) {
    expect_invisible(ledgr:::ledgr_availability_validate_short_exposure(c(A = target), c(A = -2)))
  }
  for (pair in list(c(-3, -2), c(-1e-9, 0))) {
    e <- expect_error(ledgr:::ledgr_availability_validate_short_exposure(c(A = pair[1]), c(A = pair[2])),
      class = "ledgr_short_exposure_unsupported")
    expect_identical(e$reason, "short_exposure_unsupported")
  }
})

test_that("short exposure refuses before any fill and declared sessions refuse compiled spot FIFO at preparation", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 4), BBB = rep(10, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = -1, BBB = 2),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  expect_error(ledgr::ledgr_run(exp, run_id = "short-refused"), class = "ledgr_short_exposure_unsupported")
  con <- ledgr:::get_connection(snapshot)
  expect_equal(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM ledger_events WHERE run_id = 'short-refused'")$n, 0)
  expect_error(ledgr::ledgr_run(exp, compiled_accounting_model = "spot_fifo"),
    class = "ledgr_compiled_availability_unsupported")
})

test_that("rebalance and adjust reserve preserved exposure once and distinguish remaining from total capital", {
  ctx <- list(universe = c("A", "B"), equity = 1000, close = c(A = 10, B = 20),
    position = c(A = 20, B = 0), holding_value = c(A = 200, B = 0),
    member = c(A = TRUE, B = TRUE), buyable = c(A = TRUE, B = TRUE))
  expect_error(ledgr::ledgr_target_rebalance(ctx, weights = c(B = 1), keep = "A"),
    "capital_base", class = "ledgr_invalid_strategy_helper")
  remaining <- ledgr::ledgr_target_rebalance(ctx, weights = c(B = 1), keep = "A", capital_base = "remaining_equity")
  total <- ledgr::ledgr_target_rebalance(ctx, weights = c(B = 0.5), keep = "A", capital_base = "total_equity")
  expect_equal(as.numeric(remaining), c(20, 40), tolerance = 0)
  expect_identical(names(remaining), c("A", "B"))
  expect_equal(as.numeric(total), c(20, 25), tolerance = 0)
  adjust <- ledgr::ledgr_target_adjust(ctx, weights = c(B = 0.5))
  expect_equal(as.numeric(adjust), c(20, 25), tolerance = 0)
  rebalance <- ledgr::ledgr_target_rebalance(ctx, weights = c(B = 0.5), invest_fraction = 0.8)
  expect_equal(as.numeric(rebalance), c(0, 20), tolerance = 0)
})

test_that("unpriced rebalance weights remain unspent and held skipped exposure caps priced allocations", {
  ctx <- list(universe = c("A", "B"), equity = 1000, close = c(A = 10, B = NA_real_),
    position = c(A = 0, B = 0), holding_value = c(A = 0, B = 0), availability_active = TRUE,
    members = c("A", "B"), member = c(A = TRUE, B = TRUE), buyable = c(A = TRUE, B = TRUE))
  unheld <- ledgr::ledgr_target_rebalance(ctx, weights = c(A = 0.5, B = 0.5), invest_fraction = 0.9)
  expect_equal(as.numeric(unheld), c(45, 0), tolerance = 0)
  expect_identical(attr(unheld, "sizing_skipped"), "B")
  ctx$position <- c(A = 10, B = 45)
  ctx$holding_value <- c(A = 100, B = 900)
  held <- ledgr::ledgr_target_rebalance(ctx, weights = c(A = 0.5, B = 0.5))
  # E=900, V=500, s=(1000-900)/500=.2: floor(.2*500/10)=10.
  expect_equal(as.numeric(held), c(10, 45), tolerance = 0)
  ctx$holding_value["B"] <- NA_real_
  expect_error(ledgr::ledgr_target_rebalance(ctx, weights = c(A = 0.5, B = 0.5)),
    class = "ledgr_target_sizing_unavailable")
})

# LDG-2973: skipping an unpriced member is observable even after as.numeric/c().
test_that("sizing skips survive raw target conversion in committed and memory diagnostics", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 4), BBB = c(NA, 20, 20, NA)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    c(ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 0.5, BBB = 0.5), invest_fraction = 0.9))
  }, opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  fills <- ledgr::ledgr_results(bt, "fills")
  expect_identical(fills$instrument_id, c("AAA", "BBB"))
  expect_equal(fills$qty, c(45, 22), tolerance = 0)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  skipped <- d[d$stage == "decision" & d$reason_code == "sizing_unavailable", ]
  expect_identical(skipped$instrument_id, c("BBB", "BBB"))
  expect_equal(skipped$target, c(0, 22), tolerance = 0)
  expect_identical(skipped$ts_utc, as.POSIXct(c("2020-01-01 16:00:00", "2020-01-04 16:00:00"), tz = "UTC"))
  candidate <- ledgr::ledgr_candidate(ledgr::ledgr_sweep(exp, data.frame(qty = 1)), 1L)
  memory <- candidate$diagnostics
  memory <- memory[memory$stage == "decision" & memory$reason_code == "sizing_unavailable", ]
  expect_identical(memory$instrument_id, "BBB")
  expect_equal(memory$target, 22, tolerance = 0)
})

test_that("a frozen holding remains visible and the rebalance reserves its exposure once", {
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, NA), BBB = rep(20, 4)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    if (ctx$ts_utc != "2020-01-03T16:00:00Z") return(ctx$hold())
    if (!ctx$held[["AAA"]] || ctx$buyable[["AAA"]] || ctx$holding_value[["AAA"]] != 20) stop("frozen context lost")
    ledgr::ledgr_target_rebalance(ctx, c(BBB = 1), capital_base = "remaining_equity")
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy,
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(1), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "reserved")
  on.exit(close(bt), add = TRUE)
  fills <- ledgr::ledgr_results(bt, "fills")
  expect_identical(fills$instrument_id, "BBB")
  expect_identical(fills$qty, 5)
  expect_identical(tail(ledgr::ledgr_results(bt, "equity")$cash, 1), 0)
})
