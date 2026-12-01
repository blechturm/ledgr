# ledgr-test-file-profile: review
# Result readers on a split store: a run written to its own store over a
# sealed snapshot in another validates both stores at most once per opened
# handle, refuses a later change to either, and reattaches the snapshot on a
# fresh connection (contracts.md#contract-result-read-surfaces).
#
# Negative: corruption of a referenced snapshot close and of a compact
# diagnostic price, each refused with its class on the next public read.
#
# Not tested here: the readers' once-per-handle validation on one store and
# every exported reader surface (test-diagnostic-decoder.R), and runs on a
# snapshot in the run's own store (test-fold-entry.R).
#
# Review profile: private-runner stores built with raw connections and
# checkpointed mutations.

make_snapshot_runner_db <- function(status = "SEALED") {
  path <- tempfile(fileext = ".duckdb")
  drv <- duckdb::duckdb()
  con <- DBI::dbConnect(drv, dbdir = path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  on.exit(duckdb::duckdb_shutdown(drv), add = TRUE)

  ledgr_create_schema(con)

  snapshot_id <- ledgr_snapshot_create(con, snapshot_id = "snapshot_20250101_000000_abcd", meta = list())

  instruments <- data.frame(
    instrument_id = c("AAA", "BBB"),
    symbol = c("AAA", "BBB"),
    currency = "USD",
    asset_class = "EQUITY",
    multiplier = 1,
    tick_size = 0.01,
    stringsAsFactors = FALSE
  )
  bars <- data.frame(
    instrument_id = rep(c("AAA", "BBB"), each = 3L),
    ts_utc = rep(
      c("2020-01-01T00:00:00Z", "2020-01-02T00:00:00Z", "2020-01-03T00:00:00Z"),
      times = 2L
    ),
    open = c(100, 101, 102, 200, 201, 202),
    high = c(100, 101, 102, 200, 201, 202),
    low = c(100, 101, 102, 200, 201, 202),
    close = c(100, 101, 102, 200, 201, 202),
    volume = 1,
    stringsAsFactors = FALSE
  )

  ledgr_test_fill_snapshot(con, snapshot_id, bars, instruments)

  if (identical(status, "SEALED")) {
    ledgr_snapshot_seal(con, snapshot_id)
  } else if (identical(status, "FAILED")) {
    DBI::dbExecute(con, "UPDATE snapshots SET status = 'FAILED' WHERE snapshot_id = ?", params = list(snapshot_id))
  } else if (identical(status, "CREATED")) {
    # leave as-is
  } else {
    stop("test helper: unknown status")
  }

  list(path = path, snapshot_id = snapshot_id)
}

runner_snapshot_config <- function(db_path, snapshot_id, universe_ids, snapshot_db_path = NULL) {
  data <- list(source = "snapshot", snapshot_id = snapshot_id)
  if (!is.null(snapshot_db_path)) data$snapshot_db_path <- snapshot_db_path

  cfg <- ledgr_test_modernize_config(list(
    db_path = db_path,
    engine = list(seed = 1L, tz = "UTC"),
    data = data,
    universe = list(instrument_ids = universe_ids),
    backtest = list(
      start_ts_utc = "2020-01-01T00:00:00Z",
      end_ts_utc = "2020-01-03T00:00:00Z",
      pulse = "EOD",
      initial_cash = 1000
    ),
    fill_model = list(type = "next_open", spread_bps = 0, commission_fixed = 0),
    features = list(enabled = FALSE, defs = list()),
    strategy = list(id = "hold_zero", params = list())
  ))
  cfg$identity_rule_version <- 6L
  if (!is.character(cfg$data$snapshot_hash) ||
      length(cfg$data$snapshot_hash) != 1L ||
      is.na(cfg$data$snapshot_hash) ||
      !nzchar(cfg$data$snapshot_hash)) {
    cfg$data$snapshot_hash <- "unsealed-test-snapshot"
  }
  cfg
}

testthat::test_that("a split run and snapshot store is validated once per handle and refuses a later change to either", {
  ledgr_test_claim("LCL-0913", block = "LTB-0564", rule = "contract-result-read-surfaces", kind = "negative")
  fx <- make_snapshot_runner_db(status = "SEALED")
  run_path <- tempfile(fileext = ".duckdb")
  cfg <- runner_snapshot_config(
    run_path,
    fx$snapshot_id,
    universe_ids = c("AAA"),
    snapshot_db_path = fx$path
  )

  out <- ledgr_run_config(cfg, run_id = "run-snapshot-split-db", history_substrate = ledgr_test_config_substrate(cfg))
  testthat::expect_identical(out$db_path, run_path)
  bt <- ledgr:::new_ledgr_backtest(
    run_id = out$run_id,
    db_path = out$db_path,
    config = cfg
  )
  close(bt)
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  original_order <- ledgr:::ledgr_diagnostic_decision_order_bad
  testthat::local_mocked_bindings(
    ledgr_diagnostic_decision_order_bad = function(...) {
      calls$n <- calls$n + 1L
      original_order(...)
    },
    .package = "ledgr"
  )
  testthat::expect_no_error(utils::capture.output(summary(bt)))
  testthat::expect_no_error(ledgr_results(bt, "diagnostics"))
  testthat::expect_identical(calls$n, 1L)
  testthat::expect_no_error(
    ledgr:::ledgr_backtest_terminal_evidence(bt)
  )
  # The proof token covers the attached snapshot store as well as the run
  # store.  Mutating a referenced current-close value on the same handle must
  # invalidate that proof and make the next public read refuse.
  snapshot_drv <- duckdb::duckdb()
  snapshot_con <- DBI::dbConnect(snapshot_drv, dbdir = fx$path)
  snapshot_row <- DBI::dbGetQuery(
    snapshot_con,
    paste(
      "SELECT instrument_id, ts_utc, close FROM snapshot_bars",
      "WHERE snapshot_id = ? AND instrument_id = 'AAA'",
      "ORDER BY ts_utc LIMIT 1"
    ),
    params = list(fx$snapshot_id)
  )
  DBI::dbExecute(
    snapshot_con,
    paste(
      "UPDATE snapshot_bars SET close = close + 1",
      "WHERE snapshot_id = ? AND instrument_id = ? AND ts_utc = ?"
    ),
    params = list(
      fx$snapshot_id,
      snapshot_row$instrument_id[[1L]],
      snapshot_row$ts_utc[[1L]]
    )
  )
  DBI::dbExecute(snapshot_con, "CHECKPOINT")
  DBI::dbDisconnect(snapshot_con, shutdown = TRUE)
  duckdb::duckdb_shutdown(snapshot_drv)
  gc()
  Sys.sleep(0.05)
  testthat::expect_error(
    ledgr_results(bt, "diagnostics"),
    class = "ledgr_diagnostic_corrupt"
  )
  snapshot_drv <- duckdb::duckdb()
  snapshot_con <- DBI::dbConnect(snapshot_drv, dbdir = fx$path)
  DBI::dbExecute(
    snapshot_con,
    paste(
      "UPDATE snapshot_bars SET close = ?",
      "WHERE snapshot_id = ? AND instrument_id = ? AND ts_utc = ?"
    ),
    params = list(
      snapshot_row$close[[1L]],
      fx$snapshot_id,
      snapshot_row$instrument_id[[1L]],
      snapshot_row$ts_utc[[1L]]
    )
  )
  DBI::dbExecute(snapshot_con, "CHECKPOINT")
  DBI::dbDisconnect(snapshot_con, shutdown = TRUE)
  duckdb::duckdb_shutdown(snapshot_drv)
  gc()
  Sys.sleep(0.05)
  # A fresh run-store connection must re-attach the sealed snapshot source
  # before the logical decoder validates compact current-close evidence.
  reopened <- ledgr:::ledgr_backtest_read_connection(bt)
  on.exit(reopened$close(), add = TRUE)
  ledgr:::ledgr_backtest_ensure_snapshot(bt, reopened$con)
  decoded <- ledgr:::ledgr_diagnostic_decode(
    reopened$con,
    "run-snapshot-split-db"
  )
  testthat::expect_gt(nrow(decoded), 0L)
  implicit <- DBI::dbGetQuery(
    reopened$con,
    paste(
      "SELECT decision_seq, decision_price FROM run_diagnostic_implicit",
      "WHERE run_id = ? ORDER BY decision_seq LIMIT 1"
    ),
    params = list("run-snapshot-split-db")
  )
  testthat::expect_equal(nrow(implicit), 1L)
  DBI::dbExecute(
    reopened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET decision_price = decision_price + 1",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list("run-snapshot-split-db", implicit$decision_seq[[1L]])
  )
  DBI::dbExecute(reopened$con, "CHECKPOINT")
  testthat::expect_error(
    ledgr_results(bt, "diagnostics"),
    class = "ledgr_diagnostic_corrupt"
  )
  DBI::dbExecute(
    reopened$con,
    paste(
      "UPDATE run_diagnostic_implicit SET decision_price = ?",
      "WHERE run_id = ? AND decision_seq = ?"
    ),
    params = list(
      implicit$decision_price[[1L]],
      "run-snapshot-split-db",
      implicit$decision_seq[[1L]]
    )
  )
  DBI::dbExecute(reopened$con, "CHECKPOINT")
  reopened$close()
  gc()
  Sys.sleep(0.05)

  drv <- duckdb::duckdb()
  con <- DBI::dbConnect(drv, dbdir = run_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  on.exit(duckdb::duckdb_shutdown(drv), add = TRUE)

  run <- DBI::dbGetQuery(con, "SELECT status, snapshot_id FROM runs WHERE run_id = ?", params = list("run-snapshot-split-db"))
  testthat::expect_equal(nrow(run), 1L)
  testthat::expect_identical(run$status[[1]], "DONE")
  testthat::expect_identical(run$snapshot_id[[1]], fx$snapshot_id)

  snapshot_rows <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM snapshots")$n[[1]]
  equity_rows <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM equity_curve WHERE run_id = ?", params = list("run-snapshot-split-db"))$n[[1]]
  testthat::expect_equal(as.integer(snapshot_rows), 0L)
  testthat::expect_gt(as.integer(equity_rows), 0L)
})
