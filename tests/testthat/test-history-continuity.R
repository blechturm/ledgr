# Trading-month fold boundaries.
# contracts.md#contract-execution-walk-forward-folds
# Reference: literal session dates and contiguous training/test boundaries.
# Not tested here: fold execution timing (test-fold-execution-timing.R)
# or historical feature preparation (test-fold-preparation.R).

# Checks anchored month boundaries over long and short-month fold schedules.
# ledgr-test-profile: review
testthat::test_that("calendar-month folds derive every boundary from the anchor", {
  ledgr_test_claim("LCL-0299", block = "LTB-0305", rule = "contract-execution-walk-forward-folds", kind = "reference")
  expected_test_starts <- c("2020-01-31", "2020-02-29", "2020-03-31", "2020-04-30", "2020-05-31", "2020-06-30", "2020-07-31",
      "2020-08-31", "2020-09-30", "2020-10-31", "2020-11-30", "2020-12-31")
  days <- seq(as.Date("2019-12-31"), as.Date("2021-01-31"), by = "day")
  sessions <- as.POSIXct(paste(days, "21:00:00"), tz = "UTC")
  check <- function(folds, scheme) {
      testthat::expect_identical(length(folds), 12L, info = scheme)
      train_start <- vapply(folds, function(f) as.numeric(f$train_start_utc), numeric(1))
      testthat::expect_identical(format(as.POSIXct(train_start, origin = "1970-01-01", tz = "UTC"), "%Y-%m-%d"),
          if (identical(scheme, "rolling"))
              c("2019-12-31", expected_test_starts[-12L])
          else rep("2019-12-31", 12L), info = scheme)
      test_start <- vapply(folds, function(f) as.numeric(f$test_start_utc), numeric(1))
      test_end <- vapply(folds, function(f) as.numeric(f$test_end_utc), numeric(1))
      testthat::expect_identical(format(as.POSIXct(test_start, origin = "1970-01-01", tz = "UTC"), "%Y-%m-%d"), expected_test_starts,
          info = scheme)
      testthat::expect_identical(test_start[-1L], test_end[-length(test_end)] + 1, info = scheme)
      covered <- sessions[as.numeric(sessions) >= test_start[[1L]] & as.numeric(sessions) <= test_end[[12L]]]
      hits <- vapply(as.numeric(covered), function(s) sum(s >= test_start & s <= test_end), integer(1))
      testthat::expect_true(all(hits == 1L), info = scheme)
  }
  check(ledgr_folds_rolling("2019-12-31", "2021-01-31", train_window = "1 month", test_window = "1 month"), "rolling")
  check(ledgr_folds_anchored("2019-12-31", "2021-01-31", train_window_initial = "1 month", test_window = "1 month"),
      "anchored")
})
