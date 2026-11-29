# ledgr-test-file-profile: review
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

testthat::test_that("runner can use a SEALED snapshot and a subset universe; run stores runs.snapshot_id", {
  fx <- make_snapshot_runner_db(status = "SEALED")
  cfg <- runner_snapshot_config(fx$path, fx$snapshot_id, universe_ids = c("AAA"))

  out <- ledgr_run_config(cfg, run_id = "run-snapshot-1", history_substrate = ledgr_test_config_substrate(cfg))
  testthat::expect_identical(out$run_id, "run-snapshot-1")
  gc()
  Sys.sleep(0.05)

  drv <- duckdb::duckdb()
  con <- DBI::dbConnect(drv, dbdir = fx$path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  on.exit(duckdb::duckdb_shutdown(drv), add = TRUE)

  run <- DBI::dbGetQuery(con, "SELECT status, snapshot_id FROM runs WHERE run_id = ?", params = list("run-snapshot-1"))
  testthat::expect_equal(nrow(run), 1L)
  testthat::expect_identical(run$status[[1]], "DONE")
  testthat::expect_identical(run$snapshot_id[[1]], fx$snapshot_id)
})

testthat::test_that("[LTB-0564] runner validates split run and snapshot stores once", {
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

testthat::test_that("[LTB-0001] tamper detection fails loud when SEALED snapshot is mutated after seal", {
  fx <- make_snapshot_runner_db(status = "SEALED")
  gc()
  Sys.sleep(0.05)

  drv <- duckdb::duckdb()
  con <- DBI::dbConnect(drv, dbdir = fx$path)
  DBI::dbExecute(
    con,
    "
    UPDATE snapshot_bars
    SET close = close + 1
    WHERE snapshot_id = ? AND instrument_id = 'BBB' AND ts_utc = CAST('2020-01-02 00:00:00' AS TIMESTAMP)
    ",
    params = list(fx$snapshot_id)
  )
  DBI::dbDisconnect(con, shutdown = TRUE)
  duckdb::duckdb_shutdown(drv)
  gc()
  Sys.sleep(0.05)

  # Raw DBI mutation is outside the supported sealed-snapshot contract. A
  # fresh process starts without the seal-time proof and must detect it.
  ledgr:::ledgr_snapshot_verified_reset()

  cfg <- runner_snapshot_config(fx$path, fx$snapshot_id, universe_ids = c("AAA"))
  testthat::expect_error(
    ledgr_run_config(cfg, run_id = "run-snapshot-tamper", history_substrate = ledgr_test_config_substrate(cfg)),
    class = "LEDGR_SNAPSHOT_CORRUPTED"
  )
  gc()
  Sys.sleep(0.05)

  drv <- duckdb::duckdb()
  con <- DBI::dbConnect(drv, dbdir = fx$path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  on.exit(duckdb::duckdb_shutdown(drv), add = TRUE)
  # Cut 28 amendment_ws49 (3), option (a), LDG-3286 row R211: the tamper is
  # refused at preparation, before the run is registered, so no FAILED run
  # row is written.
  run <- DBI::dbGetQuery(con, "SELECT status, error_msg FROM runs WHERE run_id = ?", params = list("run-snapshot-tamper"))
  testthat::expect_identical(nrow(run), 0L)
})

testthat::test_that("coverage validation fails loud for ragged per-instrument coverage", {
  path <- tempfile(fileext = ".duckdb")
  drv <- duckdb::duckdb()
  con <- DBI::dbConnect(drv, dbdir = path)
  ledgr_create_schema(con)

  snapshot_id <- ledgr_snapshot_create(con, snapshot_id = "snapshot_20250101_000000_abcd", meta = list())

  # AAA has 3 days; BBB starts late (missing 2020-01-01).
  DBI::dbAppendTable(
    con,
    "snapshot_instruments",
    data.frame(
      snapshot_id = rep(snapshot_id, 2L),
      instrument_id = c("AAA", "BBB"),
      symbol = c("AAA", "BBB"),
      currency = c("USD", "USD"),
      asset_class = c("EQUITY", "EQUITY"),
      multiplier = c(1, 1),
      tick_size = c(0.01, 0.01),
      meta_json = c(NA_character_, NA_character_),
      stringsAsFactors = FALSE
    )
  )
  DBI::dbAppendTable(
    con,
    "snapshot_bars",
    data.frame(
      snapshot_id = c(rep(snapshot_id, 3L), rep(snapshot_id, 2L)),
      instrument_id = c("AAA", "AAA", "AAA", "BBB", "BBB"),
      ts_utc = as.POSIXct(
        c("2020-01-01 00:00:00", "2020-01-02 00:00:00", "2020-01-03 00:00:00", "2020-01-02 00:00:00", "2020-01-03 00:00:00"),
        tz = "UTC"
      ),
      open = c(100, 101, 102, 201, 202),
      high = c(100, 101, 102, 201, 202),
      low = c(100, 101, 102, 201, 202),
      close = c(100, 101, 102, 201, 202),
      volume = c(1, 1, 1, 1, 1),
      stringsAsFactors = FALSE
    )
  )
  ledgr_snapshot_seal(con, snapshot_id)

  DBI::dbDisconnect(con, shutdown = TRUE)
  duckdb::duckdb_shutdown(drv)
  gc()
  Sys.sleep(0.05)

  cfg <- runner_snapshot_config(path, snapshot_id, universe_ids = c("AAA", "BBB"))
  # Cut 28 amendment_ws49 (2), LDG-3286 row R211: the private runner requires
  # a prepared substrate (holistic A H4), and preparation refuses ragged
  # coverage first with the snapshot-coverage class, before the runner's
  # ledgr_missing_bars check could run.
  testthat::expect_error(
    ledgr_run_config(cfg, run_id = "run-snapshot-coverage", history_substrate = ledgr_test_config_substrate(cfg)),
    class = "LEDGR_SNAPSHOT_COVERAGE_ERROR"
  )
})

testthat::test_that("runner rejects non-SEALED snapshots", {
  fx <- make_snapshot_runner_db(status = "CREATED")
  cfg <- runner_snapshot_config(fx$path, fx$snapshot_id, universe_ids = c("AAA"))

  testthat::expect_error(
    ledgr_run_config(cfg, run_id = "run-snapshot-not-sealed", history_substrate = ledgr_test_config_substrate(cfg)),
    class = "LEDGR_SNAPSHOT_NOT_SEALED"
  )
})
