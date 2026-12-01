# Artifact durability: a durable backtest handle is a locator that close()
# releases without changing evidence, that a new session reopens without
# executing the strategy, and whose readers leave no lock behind
# (contracts.md#contract-persistence-durability, with run open from
# contracts.md#contract-persistence-run-lifecycle); summary() diagnostics that
# change nothing (contracts.md#contract-result-read-surfaces).
#
# Invariant: every store table equal before and after close, reads and
# reopening; the strategy's call count unchanged after the run.
# Reference: the warmup requirement and the bars available, from the input.
#
# Not tested here: connection counts per call (test-persistence-connections.R);
# run labels, archives, tags and refusals of run_open
# (test-persistence-run-lifecycle.R).

# Two durable runs and a snapshot reopened with verification, so review.
# ledgr-test-profile: review
testthat::test_that("a closed durable handle stays a read-only locator that a new session reopens without running anything", {
  ledgr_test_claim("LCL-0012", block = "LTB-0012", rule = "contract-persistence-durability", kind = "invariant",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  snapshot <- ledgr_snapshot_from_df(ledgr_test_compact_bars(), db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  snapshot_id <- snapshot$snapshot_id
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  strategy <- function(ctx, params) {
    calls$n <- calls$n + 1L
    targets <- ctx$flat()
    targets["TEST_A"] <- 1
    targets
  }

  bt <- ledgr_test_run(
    snapshot = snapshot,
    strategy = strategy,
    start = "2020-01-01",
    end = "2020-01-05",
    db_path = db_path,
    run_id = "close-idempotent",
    cost_model = ledgr_cost_zero()
  )
  calls_after_run <- calls$n
  testthat::expect_gt(calls_after_run, 0L)
  locator <- bt[c("run_id", "db_path")]
  expected_equity <- ledgr_results(bt, what = "equity")
  expected_fills <- ledgr_results(bt, what = "fills")

  store_contents <- function() {
    opened <- ledgr:::ledgr_run_store_open(db_path)
    on.exit(ledgr:::ledgr_run_store_close(opened), add = TRUE)
    tables <- DBI::dbGetQuery(
      opened$con,
      paste(
        "SELECT table_name FROM information_schema.tables",
        "WHERE table_schema = 'main' AND table_type = 'BASE TABLE'",
        "ORDER BY table_name"
      )
    )$table_name
    stats::setNames(
      lapply(
        tables,
        function(table) {
          sql <- paste(
            "SELECT * FROM",
            DBI::dbQuoteIdentifier(opened$con, table),
            "ORDER BY ALL"
          )
          DBI::dbGetQuery(opened$con, sql)
        }
      ),
      tables
    )
  }

  before <- store_contents()
  ledgr:::ledgr_backtest_open(bt)
  testthat::expect_true(DBI::dbIsValid(bt$.state$con))

  testthat::expect_error(close(bt), NA)
  testthat::expect_error(close(bt), NA)
  testthat::expect_true(is.null(bt$.state$con))
  testthat::expect_true(is.null(bt$.state$drv))
  testthat::expect_identical(bt[c("run_id", "db_path")], locator)
  testthat::expect_identical(ledgr_results(bt, what = "equity"), expected_equity)
  testthat::expect_identical(ledgr_results(bt, what = "fills"), expected_fills)
  testthat::expect_true(is.null(bt$.state$con))

  info <- ledgr_run_info(snapshot, "close-idempotent")
  testthat::expect_identical(info$status, "DONE")
  testthat::expect_identical(calls$n, calls_after_run)
  testthat::expect_identical(store_contents(), before)

  ledgr_snapshot_close(snapshot)
  reopened_snapshot <- ledgr_snapshot_open(db_path, snapshot_id, verify = TRUE)
  on.exit(ledgr_snapshot_close(reopened_snapshot), add = TRUE)
  reopened <- ledgr_run_open(reopened_snapshot, "close-idempotent")
  on.exit(close(reopened), add = TRUE)

  testthat::expect_s3_class(reopened, "ledgr_backtest")
  testthat::expect_s3_class(reopened$config, "ledgr_config")
  testthat::expect_identical(reopened[c("run_id", "db_path")], locator)
  testthat::expect_identical(
    ledgr_results(reopened, what = "equity"),
    expected_equity
  )
  testthat::expect_identical(
    ledgr_results(reopened, what = "fills"),
    expected_fills
  )
  testthat::expect_true(any(grepl("ledgr Backtest Summary", utils::capture.output(summary(reopened)), fixed = TRUE)))
  for (what in c("equity", "ledger", "fills")) {
    testthat::expect_s3_class(tibble::as_tibble(reopened, what = what), "tbl_df")
  }
  testthat::expect_s3_class(ledgr_results(reopened, what = "trades"), "tbl_df")
  if (requireNamespace("ggplot2", quietly = TRUE)) {
    ledgr_test_local_graphics_device()
    testthat::expect_error(plot_obj <- plot(reopened), NA)
    testthat::expect_true(
      inherits(plot_obj, "ggplot") || inherits(plot_obj, "gtable") || inherits(plot_obj, "grob")
    )
  }
  testthat::expect_true(is.null(reopened$.state$con))
  testthat::expect_identical(calls$n, calls_after_run)
  testthat::expect_identical(store_contents(), before)

  # Reading results and the summary left no lock: a second run on the same
  # store completes while the reopened handle is still unclosed.
  second <- ledgr_test_run(
    snapshot = reopened_snapshot,
    strategy = strategy,
    start = "2020-01-01",
    end = "2020-01-05",
    db_path = db_path,
    run_id = "result-access-second",
    cost_model = ledgr_cost_zero()
  )
  on.exit(close(second), add = TRUE)
  testthat::expect_identical(ledgr_run_info(reopened_snapshot, "result-access-second")$status, "DONE")

  # The safety net for an open durable handle the session dropped
  # checkpoints it, says so, and releases its connection.
  ledgr:::ledgr_backtest_open(second)
  state <- second$.state
  assign("auto_checkpoint_message_emitted", FALSE, envir = ledgr:::.ledgr_backtest_lifecycle_registry)
  testthat::expect_message(
    ledgr:::ledgr_backtest_auto_checkpoint_state(state),
    "ledgr auto-checkpointed durable run 'result-access-second'",
    fixed = TRUE
  )
  testthat::expect_true(isTRUE(state$auto_checkpointed))
  testthat::expect_true(is.null(state$con))
  testthat::expect_true(is.null(state$drv))
  testthat::expect_identical(ledgr_run_info(reopened_snapshot, "result-access-second")$status, "DONE")
})

# A durable run with a feature, read through summary, results and metrics; review, as the disposition kept it.
# ledgr-test-profile: review
testthat::test_that("summary reports a warmup the data cannot reach and changes no result, metric or run row", {
  ledgr_test_claim("LCL-1518", block = "LTB-1518", rule = "contract-result-read-surfaces", kind = "reference",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  ts <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:9
  bars <- data.frame(
    ts_utc = ts,
    instrument_id = "AAA",
    open = 100 + seq_along(ts),
    high = 101 + seq_along(ts),
    low = 99 + seq_along(ts),
    close = 100 + seq_along(ts),
    volume = 1000,
    stringsAsFactors = FALSE
  )
  features <- list(ledgr_ind_sma(20))
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    value <- ctx[["sma_20"]][["AAA"]]
    if (is.finite(value)) {
      targets["AAA"] <- 1
    }
    targets
  }

  bt <- ledgr_test_run(
    data = bars,
    strategy = strategy,
    features = features,
    db_path = db_path,
    run_id = "warmup-diagnostic-run",
    cost_model = ledgr_cost_zero()
  )
  on.exit(close(bt), add = TRUE)

  # SMA(20) needs 20 bars; AAA has 10.
  diagnostics <- ledgr:::ledgr_backtest_warmup_diagnostics(bt)
  testthat::expect_s3_class(diagnostics, "ledgr_warmup_diagnostics")
  testthat::expect_equal(nrow(diagnostics), 1L)
  testthat::expect_identical(diagnostics$feature_id[[1]], "sma_20")
  testthat::expect_identical(diagnostics$instrument_id[[1]], "AAA")
  testthat::expect_identical(diagnostics$required_bars[[1]], 20L)
  testthat::expect_identical(diagnostics$available_bars[[1]], 10L)

  fills_before <- ledgr_results(bt, what = "fills")
  trades_before <- ledgr_results(bt, what = "trades")
  metrics_before <- ledgr_compute_metrics(bt)
  opened <- ledgr:::ledgr_backtest_read_connection(bt)
  on.exit(opened$close(), add = TRUE)
  run_before <- DBI::dbGetQuery(
    opened$con,
    "SELECT status, config_hash, snapshot_id FROM runs WHERE run_id = ?",
    params = list(bt$run_id)
  )

  out <- utils::capture.output(summary(bt))
  testthat::expect_true(any(grepl("Warmup Diagnostics", out, fixed = TRUE)))
  testthat::expect_true(any(grepl("sma_20", out, fixed = TRUE)))
  testthat::expect_true(any(grepl("AAA", out, fixed = TRUE)))
  testthat::expect_true(any(grepl("required bars 20", out, fixed = TRUE)))
  testthat::expect_true(any(grepl("available bars 10", out, fixed = TRUE)))

  testthat::expect_equal(ledgr_results(bt, what = "fills"), fills_before)
  testthat::expect_equal(ledgr_results(bt, what = "trades"), trades_before)
  testthat::expect_equal(ledgr_compute_metrics(bt), metrics_before)
  run_after <- DBI::dbGetQuery(
    opened$con,
    "SELECT status, config_hash, snapshot_id FROM runs WHERE run_id = ?",
    params = list(bt$run_id)
  )
  testthat::expect_equal(run_after, run_before)
  testthat::expect_equal(nrow(trades_before), 0L)

  broken_diagnostic_bt <- bt
  broken_diagnostic_bt$config$backtest$start_ts_utc <- "not-a-timestamp"
  testthat::expect_error(utils::capture.output(summary(broken_diagnostic_bt)), NA)
})

testthat::test_that("warmup diagnostics match each instrument with its own bar count", {
  ledgr_test_claim("LCL-1530", block = "LTB-1530", rule = "contract-result-read-surfaces", kind = "reference")
  # Each instrument is matched with its own sample: of two features, only
  # sma_20 on AAA (10 bars) misses its warmup; BBB's 25 bars cover both.
  feature_contracts <- tibble::tibble(
    feature_id = c("sma_20", "return_5"),
    required_bars = c(20L, 6L),
    stable_after = c(20L, 6L)
  )
  bar_counts <- tibble::tibble(
    instrument_id = c("AAA", "BBB"),
    available_bars = c(10L, 25L)
  )
  uneven <- ledgr:::ledgr_warmup_diagnostics_from_counts(feature_contracts, bar_counts)
  testthat::expect_s3_class(uneven, "ledgr_warmup_diagnostics")
  testthat::expect_equal(nrow(uneven), 1L)
  testthat::expect_identical(uneven$feature_id[[1]], "sma_20")
  testthat::expect_identical(uneven$instrument_id[[1]], "AAA")
})
