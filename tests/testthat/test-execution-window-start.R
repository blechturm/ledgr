# Execution window start.
# contracts.md#contract-execution-window-start
#
# Reference: literal fields, hand arithmetic and preserved recorded expectations.
# Invariant: identity, round trips and parity with canonical R runs.
# Negative: contracted refusals and forbidden writes or partial results.
#
# Not tested here: calendar and carried state (test-execution-walk-forward-folds.R),
# and causal preparation and scoring parity (test-fold-preparation.R).

ledgr_wf_test_bars <- function() {
  dates <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:9
  data.frame(
    ts_utc = dates,
    instrument_id = "AAA",
    open = 100 + seq_along(dates),
    high = 101 + seq_along(dates),
    low = 99 + seq_along(dates),
    close = 100 + seq_along(dates),
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

ledgr_wf_strategy <- function(ctx, params) {
  targets <- ctx$flat()
  if (ctx$close[["AAA"]] >= params$threshold) {
    targets["AAA"] <- params$qty
  }
  targets
}

# Durable execution matrix belongs to the heavy protocol.
# ledgr-test-profile: heavy_protocol
testthat::test_that("experiment windows validate pulse coverage and derive fold windows", {
  ledgr_test_claim("LCL-1864", block = "LTB-1864",
    rule = "contract-execution-window-start", kind = "reference")
  bars <- utils::head(ledgr_wf_test_bars(), 7L)
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, ledgr_wf_strategy, cost_model = ledgr_cost_zero())
  fold <- ledgr_fold("2020-01-02", "2020-01-04", "2020-01-05", "2020-01-07")

  train <- ledgr:::ledgr_experiment_window_from_fold(exp, fold, window = "train")
  test <- ledgr:::ledgr_experiment_window_from_fold(exp, fold, window = "test")

  testthat::expect_s3_class(train, "ledgr_experiment_window")
  testthat::expect_false("hydration_start_utc" %in% names(train))
  testthat::expect_identical(ledgr:::ledgr_walk_forward_iso(train$scoring_start_utc), "2020-01-02T00:00:00Z")
  testthat::expect_identical(ledgr:::ledgr_walk_forward_iso(train$scoring_end_utc), "2020-01-04T00:00:00Z")
  testthat::expect_identical(ledgr:::ledgr_walk_forward_iso(train$execution_start_utc), "2020-01-02T00:00:00Z")
  testthat::expect_identical(ledgr:::ledgr_walk_forward_iso(test$scoring_start_utc), "2020-01-05T00:00:00Z")
  testthat::expect_identical(ledgr:::ledgr_walk_forward_iso(test$scoring_end_utc), "2020-01-07T00:00:00Z")

  testthat::expect_error(
    ledgr:::ledgr_experiment_window(exp, "2020-01-02", "2020-01-02"),
    class = "ledgr_run_window_too_short"
  )
  testthat::expect_error(
    ledgr:::ledgr_experiment_window(exp, "2019-12-31", "2020-01-03"),
    class = "ledgr_walk_forward_invalid_fold_window"
  )
})
