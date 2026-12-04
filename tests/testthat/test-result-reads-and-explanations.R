# contracts.md#contract-result-read-surfaces
# Hand-sized runs, logical diagnostics and stored evidence, no source probes.

test_that("result wrappers expose all seven raw tables with UTC times and reject unknown tables", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) ctx$flat())
  before <- bt$config
  tables <- c("equity", "returns", "fills", "trades", "ledger", "diagnostics", "availability")
  original <- lapply(tables, function(what) tibble::as_tibble(bt, what = what))
  for (i in seq_along(tables)) {
    wrapped <- ledgr::ledgr_results(bt, tables[[i]])
    expect_s3_class(wrapped, "tbl_df")
    expect_identical(tibble::as_tibble(wrapped), original[[i]])
    if ("ts_utc" %in% names(wrapped)) {
      expect_s3_class(wrapped$ts_utc, "POSIXct")
      expect_identical(attr(wrapped$ts_utc, "tzone"), "UTC")
    }
  }
  expect_identical(nrow(original[[3L]]), 0L)
  expect_identical(nrow(original[[4L]]), 0L)
  expect_error(ledgr::ledgr_results(bt, "metrics"), "ledgr_compute_metrics", class = "ledgr_invalid_result_table")
  expect_error(ledgr::ledgr_results(bt, "positions"), "positions", class = "ledgr_invalid_result_table")
  invisible(capture.output(print(bt)))
  invisible(capture.output(summary(bt)))
  expect_identical(bt$config, before)
  expect_identical(lapply(tables, function(what) tibble::as_tibble(bt, what = what)), original)
  # Another process can write to the store after result inspection, before
  # close(bt); a connection left open would lock the file against it.
  script <- tempfile(fileext = ".R")
  on.exit(unlink(script), add = TRUE)
  writeLines(c(sprintf(".libPaths(%s)", paste(deparse(.libPaths()), collapse = "")),
    sprintf("con <- DBI::dbConnect(duckdb::duckdb(), dbdir = %s)", deparse(bt$db_path)),
    "DBI::dbExecute(con, 'CREATE TABLE later_writer(x INTEGER)')",
    "DBI::dbDisconnect(con, shutdown = TRUE)", "cat('WRITER_OK\\n')"), script)
  rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
  expect_true("WRITER_OK" %in% suppressWarnings(system2(rscript, c("--vanilla", shQuote(script)),
    stdout = TRUE, stderr = TRUE)))
  close(bt)
  expect_identical(tibble::as_tibble(bt, what = "diagnostics"), original[[6L]])
})

test_that("unchanged targets explain as no action and explanations survive reopen without callbacks", {
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  strategy <- function(ctx, params) {
    calls$n <- calls$n + 1L
    ctx$hold()
  }
  bt <- result_backtest(list(AAA = c(10, 11, 12)), strategy)
  n <- calls$n
  diag <- tibble::as_tibble(bt, what = "diagnostics")
  expect_true(nrow(diag) > 0L)
  expect_identical(diag$diagnostic_seq, seq_len(nrow(diag)))
  expect_identical(names(diag), c("run_id", "diagnostic_seq", "ts_utc", "instrument_id", "stage", "outcome",
    "reason_code", "reasons", "target", "quantity", "price", "mark_source", "mark_age", "decision_ts_utc",
    "execution_ts_utc", "event_seq", "target_before_risk", "target_after_risk", "position_before", "position_after",
    "feature_identity_json", "detail_json"))
  decisions <- diag[diag$stage == "decision", ]
  expect_identical(decisions$instrument_id, rep("AAA", 3))
  expect_identical(decisions$target, rep(0, 3))
  expect_identical(decisions$position_before, rep(0, 3))
  expect_type(diag$mark_age, "integer")
  expect_type(diag$price, "double")
  explained <- ledgr::ledgr_run_explain(bt, "AAA", "2020-01-01")
  expect_identical(explained$execution_outcome, "no_action")
  expect_identical(explained$execution_reason, "no_target_change")
  expect_false("no_target_change" %in% diag$reason_code)
  close(bt)
  snapshot <- ledgr::ledgr_snapshot_open(bt$db_path, bt$config$data$snapshot_id)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  reopened <- ledgr::ledgr_run_open(snapshot, bt$run_id)
  on.exit(close(reopened), add = TRUE)
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = bt$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  queries <- c("SELECT * FROM runs ORDER BY run_id", "SELECT * FROM ledger_events ORDER BY event_seq",
    "SELECT * FROM equity_curve ORDER BY ts_utc", "SELECT * FROM run_diagnostics ORDER BY diagnostic_seq")
  stored <- lapply(queries, function(sql) DBI::dbGetQuery(con, sql))
  expect_identical(ledgr::ledgr_run_explain(reopened, "AAA", "2020-01-01"), explained)
  invisible(ledgr::ledgr_run_compare(snapshot))
  invisible(capture.output(summary(reopened)))
  expect_identical(lapply(queries, function(sql) DBI::dbGetQuery(con, sql)), stored)
  expect_identical(calls$n, n)
  expect_error(ledgr::ledgr_run_explain(reopened, "AAA", "2019-01-01"),
    class = "ledgr_run_explanation_unavailable")
})

# Routed by LDG-3305: durable completed-result reads need no snapshot content trust.
test_that("a DONE run reopens and reads durable results with an unsupported snapshot hash-rule marker", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
  equity <- tibble::as_tibble(bt, what = "equity")
  fills <- ledgr::ledgr_run_fills(bt)
  close(bt)
  snapshot <- ledgr::ledgr_snapshot_open(bt$db_path, bt$config$data$snapshot_id, verify = FALSE)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = bt$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(con, "UPDATE snapshots SET hash_rule_version = 99")
  ledgr:::ledgr_snapshot_verified_reset()
  # The same store refuses content verification, while the DONE read is allowed.
  expect_error(ledgr::ledgr_snapshot_open(bt$db_path, bt$config$data$snapshot_id, verify = TRUE),
    class = "ledgr_snapshot_hash_rule_unsupported")
  reopened <- ledgr::ledgr_run_open(snapshot, bt$run_id)
  on.exit(close(reopened), add = TRUE)
  expect_s3_class(reopened, "ledgr_backtest")
  expect_identical(tibble::as_tibble(reopened, what = "equity"), equity)
  expect_identical(ledgr::ledgr_run_fills(reopened), fills)
})

test_that("selected display columns preserve order and summary leaves stored evidence untouched", {
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) ctx$flat())
  snapshot <- ledgr::ledgr_snapshot_open(bt$db_path, bt$config$data$snapshot_id)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  cmp <- ledgr::ledgr_run_compare(snapshot)
  selected <- cmp[c("n_trades", "run_id", "total_return")]
  raw <- tibble::as_tibble(selected)
  output <- capture.output(print(selected, width = Inf))
  expect_match(paste(output, collapse = "\n"), "n_trades\\s+run_id\\s+total_return")
  expect_identical(tibble::as_tibble(selected), raw)
  expect_type(selected$total_return, "double")
  info <- ledgr::ledgr_run_info(snapshot, bt$run_id)
  elapsed <- info$elapsed_sec
  invisible(capture.output(print(info)))
  expect_identical(info$elapsed_sec, elapsed)
  info$elapsed_sec <- 0.430000000000001
  shown <- capture.output(print(info))
  expect_true(any(grepl("0.430", shown, fixed = TRUE)))
  expect_false(any(grepl("0.430000000000001", shown, fixed = TRUE)))
  before <- ledgr::ledgr_results(bt, "equity")
  output <- capture.output(summary(bt))
  expect_true(any(grepl("[Mm]etrics|[Rr]eturn", output)))
  # Semantic ordering, without fixing whitespace or whole print transcripts.
  metrics <- grep("Metrics|Total Return", output)
  evidence <- grep("Evidence", output)
  expect_true(length(metrics) > 0L && length(evidence) > 0L)
  expect_lt(max(metrics), min(evidence))
  expect_identical(ledgr::ledgr_results(bt, "equity"), before)
})

test_that("plotting produces a plot without altering run evidence", {
  skip_if_not_installed("ggplot2")
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) ctx$flat())
  before <- ledgr::ledgr_results(bt, "equity")
  expect_s3_class(plot(bt), "grob")
  expect_identical(ledgr::ledgr_results(bt, "equity"), before)
})

test_that("diagnostic query failures retain caller memory settings and classify real backend exhaustion", {
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(con, "SET memory_limit = '1MB'")
  before <- DBI::dbGetQuery(con, "SELECT current_setting('memory_limit') AS value")$value
  expect_identical(ledgr:::ledgr_diagnostic_query(DBI::dbGetQuery(con, "SELECT 1 AS n"))$n, 1L)
  expect_error(ledgr:::ledgr_diagnostic_query(stop("ordinary query failure")), "ordinary query failure")
  # A list of a million integers exceeds this connection's limit. The real
  # dependency refusal reaches the existing diagnostic query boundary.
  expect_error(ledgr:::ledgr_diagnostic_query(DBI::dbGetQuery(con,
    "SELECT list(i) FROM range(1000000) AS x(i)")), "exhausted DuckDB's available memory",
    class = "ledgr_diagnostic_resource_exhausted")
  expect_identical(DBI::dbGetQuery(con, "SELECT current_setting('memory_limit') AS value")$value, before)
})
