# Probe for the rebuild cut draft: a plain test file, no helpers, run by
# dev/test_cut/fault_run.R. Not a product test.

bars <- data.frame(
  ts_utc = rep(as.POSIXct(c("2020-01-02", "2020-01-03", "2020-01-06", "2020-01-07"), tz = "UTC"), each = 2L),
  instrument_id = rep(c("AAA", "BBB"), 4L),
  open = c(10, 20, 11, 21, 12, 22, 13, 23),
  high = c(10, 20, 11, 21, 12, 22, 13, 23) + 1,
  low = c(10, 20, 11, 21, 12, 22, 13, 23) - 1,
  close = c(10.5, 20.5, 11.5, 21.5, 12.5, 22.5, 13.5, 23.5),
  volume = 1000
)

buy_aaa <- function(ctx, params) {
  targets <- ctx$flat()
  targets["AAA"] <- 10
  targets
}

test_that("a fixed fee is charged once on the next-open fill", {
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, snapshot_id = "probe", db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(
    snapshot = snapshot, strategy = buy_aaa,
    opening = ledgr::ledgr_opening(cash = 1000),
    cost_model = ledgr::ledgr_cost_fixed_fee(1)
  )
  bt <- ledgr::ledgr_run(exp, params = list(), run_id = "probe_run")
  fills <- as.data.frame(ledgr::ledgr_results(bt, what = "fills"))
  expect_equal(nrow(fills), 1L)
  expect_identical(fills$instrument_id, "AAA")
  expect_equal(fills$qty, 10)
  expect_equal(fills$price, 11) # next open after the first decision
  expect_equal(fills$fee, 1)
  equity <- as.data.frame(ledgr::ledgr_results(bt, what = "equity"))
  # last bar: cash 1000 - 10 * 11 - 1 = 889, AAA marked at close 13.5
  expect_equal(equity$equity[nrow(equity)], 889 + 10 * 13.5)
})
