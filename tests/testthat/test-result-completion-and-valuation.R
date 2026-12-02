# Completed-run comparison and timestamp display
# contracts.md#contract-result-completion-and-valuation
#
# Reference: stored artifacts, numeric comparison fields and print-only timestamp choices. Negative:
# incomplete selection and invalid print options refuse.
#
# Not tested here: diagnostic reconstruction (test-result-read-surfaces.R); metric formulas
# (test-result-standard-metrics.R).

ledgr_compare_test_table_counts <- function(con) {
  tables <- c("runs", "run_provenance", "run_telemetry", "ledger_events", "equity_curve")
  stats::setNames(
    vapply(tables, function(table) {
      if (!table %in% ledgr_test_store_tables(con)) return(NA_integer_)
      as.integer(DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) AS n FROM %s", table))$n[[1]])
    }, integer(1)),
    tables
  )
}

testthat::test_that("ledgr result table timestamp display is compact for EOD only", {
  ledgr_test_claim("LCL-1621", block = "LTB-1621",
    rule = "contract-result-completion-and-valuation", kind = "reference")
  eod <- ledgr_result_table(
    tibble::tibble(
      ts_utc = ledgr_utc(c("2020-01-01", "2020-01-02")),
      value = c(1, 2)
    ),
    what = "equity"
  )
  testthat::expect_s3_class(eod, "ledgr_result_table")
  testthat::expect_s3_class(eod$ts_utc, "POSIXct")

  printed <- utils::capture.output(print(eod))
  testthat::expect_true(any(grepl("2020-01-01", printed, fixed = TRUE)))
  testthat::expect_false(any(grepl("00:00:00", printed, fixed = TRUE)))

  raw <- tibble::as_tibble(eod)
  testthat::expect_s3_class(raw$ts_utc, "POSIXct")
  testthat::expect_false(inherits(raw, "ledgr_result_table"))

  intraday <- ledgr_result_table(
    tibble::tibble(
      ts_utc = ledgr_utc(c("2020-01-01 09:30:00", "2020-01-01 10:30:00")),
      value = c(1, 2)
    ),
    what = "fills"
  )
  printed_intraday <- utils::capture.output(print(intraday))
  testthat::expect_true(any(grepl("09:30:00", printed_intraday, fixed = TRUE)))

  old <- getOption("ledgr.print_ts_utc")
  on.exit(options(ledgr.print_ts_utc = old), add = TRUE)

  options(ledgr.print_ts_utc = "datetime")
  printed <- utils::capture.output(print(eod))
  testthat::expect_true(any(grepl("00:00:00", printed, fixed = TRUE)))

  options(ledgr.print_ts_utc = "auto")
  printed_auto <- utils::capture.output(print(eod))
  testthat::expect_false(any(grepl("00:00:00", printed_auto, fixed = TRUE)))

  options(ledgr.print_ts_utc = "date")
  testthat::expect_error(print(eod), class = "ledgr_invalid_option")
})

# Several durable runs supply completed-run comparison and stored-result checks.
# ledgr-test-profile: heavy_protocol
testthat::test_that("ledgr_run_compare compares stored completed runs without recomputation", {
  ledgr_test_claim("LCL-1622", block = "LTB-1622",
    rule = "contract-result-completion-and-valuation", kind = "reference",
    faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snapshot <- ledgr_snapshot_from_df(ledgr_test_compact_bars(), db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  strategy <- function(ctx, params) {
    calls$n <- calls$n + 1L
    targets <- ctx$flat()
    targets["TEST_A"] <- params$qty
    targets
  }

  bt_a <- ledgr_test_run(
    snapshot = snapshot,
    strategy = strategy,
    strategy_params = list(qty = 1),
    start = "2020-01-01",
    end = "2020-01-05",
    db_path = db_path,
    run_id = "compare-qty-1",
  cost_model = ledgr_cost_zero()
  )
  on.exit(close(bt_a), add = TRUE)
  bt_b <- ledgr_test_run(
    snapshot = snapshot,
    strategy = strategy,
    strategy_params = list(qty = 2),
    start = "2020-01-01",
    end = "2020-01-05",
    db_path = db_path,
    run_id = "compare-qty-2",
  cost_model = ledgr_cost_zero()
  )
  on.exit(close(bt_b), add = TRUE)
  snapshot <- ledgr_test_snapshot_for_run(db_path, bt_a)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  before_calls <- calls$n
  opened <- ledgr_test_open_duckdb(db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  before_counts <- ledgr_compare_test_table_counts(opened$con)

  cmp <- ledgr_run_compare(snapshot, run_ids = c("compare-qty-2", "compare-qty-1"))

  after_counts <- ledgr_compare_test_table_counts(opened$con)
  testthat::expect_identical(calls$n, before_calls)
  testthat::expect_identical(after_counts, before_counts)
  testthat::expect_identical(cmp$run_id, c("compare-qty-2", "compare-qty-1"))
  testthat::expect_true(all(c(
    "final_equity", "total_return", "annualized_return", "volatility",
    "sharpe_ratio", "max_drawdown", "n_trades", "win_rate", "avg_trade",
    "time_in_market",
    "elapsed_sec", "strategy_source_hash",
    "strategy_params_hash", "config_hash", "snapshot_hash"
  ) %in% names(cmp)))
  testthat::expect_false("execution_mode" %in% names(cmp))
  testthat::expect_true(all(cmp$status == "DONE"))
  testthat::expect_true(all(is.finite(cmp$final_equity)))
  testthat::expect_type(cmp$total_return, "double")
  testthat::expect_type(cmp$max_drawdown, "double")
  testthat::expect_type(cmp$sharpe_ratio, "double")
  testthat::expect_identical(
    cmp$run_id[order(cmp$total_return, decreasing = TRUE)],
    cmp$run_id[order(as.numeric(cmp$total_return), decreasing = TRUE)]
  )
  testthat::expect_true(all(!is.na(cmp$strategy_params_hash)))

  buy_two <- function(ctx, params) {
    targets <- ctx$flat()
    targets["TEST_A"] <- 2
    targets
  }
  bt_c <- ledgr_test_run(snapshot = snapshot, strategy = buy_two,
    start = "2020-01-01", end = "2020-01-05", db_path = db_path,
    run_id = "compare-strategy-b", cost_model = ledgr_cost_zero())
  on.exit(close(bt_c), add = TRUE)
  strategies <- ledgr_run_compare(snapshot, run_ids = c("compare-qty-1", "compare-strategy-b"))
  testthat::expect_identical(nrow(strategies), 2L)
  testthat::expect_false(identical(strategies$strategy_source_hash[[1L]], strategies$strategy_source_hash[[2L]]))

  testthat::expect_s3_class(cmp, "ledgr_comparison")
  testthat::expect_s3_class(cmp, "tbl_df")
  testthat::expect_type(cmp$total_return, "double")
  testthat::expect_type(cmp$max_drawdown, "double")
  testthat::expect_type(cmp$annualized_return, "double")
  testthat::expect_type(cmp$volatility, "double")
  testthat::expect_type(cmp$sharpe_ratio, "double")
  testthat::expect_type(cmp$avg_trade, "double")
  testthat::expect_type(cmp$time_in_market, "double")
  testthat::expect_type(cmp$win_rate, "double")
  testthat::expect_true("strategy_source_hash" %in% names(cmp))

  printed <- utils::capture.output(print(cmp))
  testthat::expect_true(any(grepl("# ledgr comparison", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("%", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("sharpe_ratio", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("Full identity and telemetry columns", printed, fixed = TRUE)))
  testthat::expect_s3_class(tibble::as_tibble(cmp), "tbl_df")
})

# Several durable runs supply archived and incomplete-run reader checks.
# ledgr-test-profile: review
testthat::test_that("ledgr_run_compare respects archive and incomplete-run rules", {
  ledgr_test_claim("LCL-1623", block = "LTB-1623",
    rule = "contract-result-completion-and-valuation", kind = "reference",
    faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  strategy <- function(ctx, params) ctx$flat()
  bt <- ledgr_test_run(
    data = test_bars,
    strategy = strategy,
    start = "2020-01-01",
    end = "2020-01-05",
    db_path = db_path,
    run_id = "compare-archived",
  cost_model = ledgr_cost_zero()
  )
  on.exit(close(bt), add = TRUE)
  snapshot <- ledgr_test_snapshot_for_run(db_path, bt)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  ledgr_run_archive(snapshot, "compare-archived", reason = "test")

  testthat::expect_false("compare-archived" %in% ledgr_run_compare(snapshot)$run_id)
  testthat::expect_true("compare-archived" %in% ledgr_run_compare(snapshot, include_archived = TRUE)$run_id)
  testthat::expect_true("compare-archived" %in% ledgr_run_compare(snapshot, run_ids = "compare-archived")$run_id)
  duplicate <- ledgr_run_compare(snapshot, run_ids = c("compare-archived", "compare-archived"))
  testthat::expect_identical(duplicate$run_id, c("compare-archived", "compare-archived"))

  bad_strategy <- function(ctx, params) stop("compare failure")
  testthat::expect_error(
    ledgr_test_run(
      snapshot = snapshot,
      strategy = bad_strategy,
      start = "2020-01-01",
      end = "2020-01-05",
      db_path = db_path,
      run_id = "compare-failed",
    cost_model = ledgr_cost_zero()
    ),
    "compare failure",
    fixed = TRUE
  )

  testthat::expect_error(
    ledgr_run_compare(snapshot, run_ids = "compare-failed"),
    "Use ledgr_run_info()",
    class = "ledgr_run_not_complete"
  )
  default_comparison <- ledgr_run_compare(snapshot)
  testthat::expect_false("compare-failed" %in% default_comparison$run_id)
  testthat::expect_error(
    ledgr_run_compare(snapshot, run_ids = "missing-run"),
    class = "ledgr_run_not_found"
  )
  testthat::expect_error(
    ledgr_run_compare(snapshot, metrics = "experimental"),
    class = "ledgr_invalid_args"
  )
})
