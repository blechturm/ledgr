# contracts.md#contract-persistence-connections
# contracts.md#contract-persistence-durability (fresh metadata visibility)
# Independent reference: one share at 10, cash 100, zero fees.

# The compression methods DuckDB reports as disabled, as sorted lower-case tokens.
disabled_compression <- function(con) {
  value <- DBI::dbGetQuery(con, "SELECT current_setting('disabled_compression_methods') AS v")$v
  sort(tolower(trimws(strsplit(value, ",", fixed = TRUE)[[1L]])))
}

test_that("owned drivers keep secret storage inside the current R session when supported", {
  opened <- ledgr:::ledgr_store_open(tempfile(fileext = ".duckdb"), mode = "create")
  on.exit(DBI::dbDisconnect(opened$con, shutdown = TRUE), add = TRUE)
  expect_true(DBI::dbIsValid(opened$con))
  if ("shared_home" %in% names(formals(duckdb::duckdb))) {
    settings <- DBI::dbGetQuery(opened$con, "SELECT value FROM duckdb_settings() WHERE name = 'secret_directory'")
    expect_identical(nrow(settings), 1L)
    directory <- gsub("/+", "/", chartr("\\", "/", settings$value))
    session <- gsub("/+", "/", chartr("\\", "/", tempdir()))
    expect_true(startsWith(directory, paste0(session, "/")))
  }
  expect_identical(disabled_compression(opened$con), "roaring")
})

test_that("composite sweep promotion precompute walk-forward and development reads release their store connections", {
  snapshot <- availability_snapshot(list(AAA = as.numeric(10:18)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    features = list(ledgr::ledgr_ind_sma(2)), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  grid <- ledgr::ledgr_grid_named(one = list(strategy = list()))
  sweep <- ledgr::ledgr_sweep(exp, grid)
  payload <- ledgr::ledgr_precompute_features(exp, grid)
  promoted <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(sweep, 1L), run_id = "released-promotion")
  on.exit(close(promoted), add = TRUE)
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-09", train_window = "3 days", test_window = "3 days")
  wf <- ledgr::ledgr_walk_forward(exp, grid, folds, ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  reopened <- ledgr::ledgr_walk_forward_open(snapshot, wf$session_id)
  ledgr::ledgr_walk_forward_folds(snapshot, wf$session_id)
  ledgr::ledgr_walk_forward_scores(snapshot, wf$session_id)
  pulse <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = as.Date("2020-01-03"))
  dev <- ledgr::ledgr_indicator_dev(snapshot, "AAA", "2020-01-03T16:00:00Z", lookback = 2L)
  # Keep the returned objects alive: eager reads may not need user cleanup.
  expect_s3_class(payload, "ledgr_precomputed_features")
  expect_s3_class(reopened, "ledgr_walk_forward_results")
  expect_s3_class(pulse, "ledgr_pulse_context")
  expect_s3_class(dev, "ledgr_indicator_dev")
  script <- tempfile(fileext = ".R")
  on.exit(unlink(script), add = TRUE)
  writeLines(c(sprintf(".libPaths(%s)", paste(deparse(.libPaths()), collapse = "")),
    sprintf("con <- DBI::dbConnect(duckdb::duckdb(), dbdir = %s)", deparse(snapshot$db_path)),
    "DBI::dbExecute(con, \"UPDATE runs SET label = 'fresh writer' WHERE run_id = 'released-promotion'\")",
    "DBI::dbDisconnect(con, shutdown = TRUE)", "cat('WRITER_OK\\n')"), script)
  rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
  expect_true("WRITER_OK" %in% suppressWarnings(system2(rscript, c("--vanilla", shQuote(script)),
    stdout = TRUE, stderr = TRUE)))
  expect_identical(ledgr::ledgr_run_info(snapshot, "released-promotion")$label, "fresh writer")
})

test_that("dependency connection errors reach the caller with their original class and message", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  failure <- structure(list(message = "driver connection failed", call = NULL),
    class = c("driver_connection_error", "error", "condition"))
  testthat::with_mocked_bindings({
    expect_error(ledgr::ledgr_snapshot_info(snapshot), "driver connection failed", fixed = TRUE,
      class = "driver_connection_error")
  }, dbConnect = function(...) stop(failure), .package = "DBI")
})

test_that("completed economics and metadata are durable before the handle is closed", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 10))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) c(AAA = 1)
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "durable")
  on.exit(close(bt), add = TRUE)
  # Every call opens a fresh connection, before any explicit close(bt).
  read <- function(sql) {
    con <- disposable_connection(snapshot$db_path)
    DBI::dbGetQuery(con, sql)
  }
  expect_identical(read("SELECT status FROM runs")$status, "DONE")
  events <- read("SELECT qty, price, cash_delta, position_delta FROM ledger_events WHERE event_type = 'FILL'")
  expect_identical(events$qty, 1)
  expect_identical(events$price, 10)
  expect_identical(events$cash_delta, -10)
  expect_identical(events$position_delta, 1)
  equity <- read("SELECT cash, positions_value, equity FROM equity_curve ORDER BY ts_utc")
  expect_identical(equity$cash, c(100, 90, 90))
  expect_identical(equity$positions_value, c(0, 10, 10))
  expect_identical(equity$equity, rep(100, 3))

  ledgr::ledgr_run_label(snapshot, "durable", "baseline")
  expect_identical(read("SELECT label FROM runs")$label, "baseline")
  ledgr::ledgr_run_archive(snapshot, "durable", reason = "kept evidence")
  expect_identical(read("SELECT archived, archive_reason FROM runs"),
    data.frame(archived = TRUE, archive_reason = "kept evidence"))
  ledgr::ledgr_run_tag(snapshot, "durable", c(" demo ", "baseline", "demo"))
  expect_identical(read("SELECT tag FROM run_tags ORDER BY tag")$tag, c("baseline", "demo"))
  ledgr::ledgr_run_untag(snapshot, "durable", "demo")
  expect_identical(read("SELECT tag FROM run_tags")$tag, "baseline")
})

test_that("ledgr joins a caller's DuckDB instance and leaves its connection usable", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 10))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  drv <- duckdb::duckdb(config = list(extension_directory = tempfile(), secret_directory = tempfile()))
  con <- DBI::dbConnect(drv, snapshot$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(con, "SET disabled_compression_methods = 'rle'")
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "joined")
  on.exit(close(bt), add = TRUE)
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, rep(100, 3))
  close(bt)
  ledgr::ledgr_snapshot_close(snapshot)
  expect_true(DBI::dbIsValid(con))
  expect_identical(DBI::dbGetQuery(con, "SELECT run_id FROM runs")$run_id, "joined")
  expect_identical(disabled_compression(con), c("rle", "roaring"))
})

test_that("closing a borrower releases no resource owned by a held store", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  release <- ledgr:::ledgr_store_hold(snapshot$db_path)
  on.exit(release(), add = TRUE)
  borrower <- ledgr::ledgr_snapshot_open(snapshot$db_path)
  con <- ledgr:::get_connection(borrower)
  ledgr::ledgr_snapshot_close(borrower)
  expect_true(DBI::dbIsValid(con))
  release()
  expect_false(DBI::dbIsValid(con))
})
