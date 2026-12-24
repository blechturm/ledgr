# contracts.md#contract-persistence-telemetry-and-recovery
# Independent reference: three flat pulses, or one buy at 10 and equity 100.

test_that("compact success and failure telemetry persists while detailed clocks are session-scoped", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(10, 3))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (params$fail) stop("strategy error")
    ctx$flat()
  }, opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, params = list(fail = FALSE), run_id = "success")
  on.exit(close(bt), add = TRUE)
  info <- ledgr::ledgr_run_info(snapshot, "success")
  expect_false(info$telemetry_missing)
  expect_identical(info$status, "DONE")
  expect_equal(info$pulse_count, 3)
  expect_equal(info$decision_pulse_count, 3)
  expect_equal(info$scheduled_skip_count, 0)
  expect_true(is.finite(info$elapsed_sec) && info$elapsed_sec >= 0)
  bench <- ledgr::ledgr_backtest_bench(bt)
  expect_setequal(bench$component, c("t_pre", "t_loop", "t_post"))
  expect_identical(bench$mean, bench$median)
  expect_identical(bench$mean, bench$p99)
  expect_true(all(is.finite(bench$mean) & bench$mean >= 0))
  expect_error(ledgr::ledgr_run(exp, params = list(fail = TRUE), run_id = "failure"), "strategy error")
  failed <- ledgr::ledgr_run_info(snapshot, "failure")
  expect_identical(failed$status, "FAILED")
  expect_false(failed$telemetry_missing)
  expect_match(failed$error_msg, "strategy error", fixed = TRUE)
  con <- disposable_connection(snapshot$db_path)
  expect_setequal(DBI::dbGetQuery(con, "SELECT status FROM run_telemetry")$status, c("DONE", "FAILED"))
  expect_false(any(c("t_pre", "t_loop", "t_post", "execution_mode") %in% DBI::dbListFields(con, "run_telemetry")))
})

# Publication recovery regression: valid completion evidence must finish a
# failed finalisation without folding again (Cut 12 LDG-2994).
test_that("a post-fold error survives telemetry failure and committed completion recovers without replay", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 4)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    features = list(ledgr::ledgr_ind_sma(2)),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  con <- disposable_connection(snapshot$db_path)
  execute <- DBI::dbExecute
  finalize_telemetry <- ledgr:::ledgr_finalize_fold_telemetry
  finalization_failed <- telemetry_failed <- FALSE
  testthat::with_mocked_bindings({
    testthat::with_mocked_bindings({
      expect_error(ledgr::ledgr_run(exp, run_id = "recover"), "publication failed", fixed = TRUE)
    }, dbExecute = function(conn, statement, ...) {
      if (grepl("DELETE FROM .*equity_curve WHERE run_id =", statement)) {
        finalization_failed <<- TRUE
        stop("publication failed")
      }
      execute(conn, statement, ...)
    }, .package = "DBI")
  }, ledgr_finalize_fold_telemetry = function(..., status) {
    if (identical(status, "FAILED")) {
      telemetry_failed <<- TRUE
      stop("secondary telemetry error")
    }
    finalize_telemetry(..., status = status)
  }, .package = "ledgr")
  expect_true(finalization_failed)
  expect_true(telemetry_failed)
  expect_identical(DBI::dbGetQuery(con, "SELECT status, error_msg FROM runs"),
    data.frame(status = "FAILED", error_msg = "publication failed"))
  expect_identical(nrow(DBI::dbReadTable(con, "run_completion")), 1L)
  expect_identical(nrow(DBI::dbReadTable(con, "equity_curve")), 0L)
  events <- DBI::dbReadTable(con, "ledger_events")
  expect_identical(events$cash_delta[events$event_type == "FILL"], -10)
  features <- DBI::dbReadTable(con, "run_features")
  expect_identical(features$feature_id, "sma_2")
  no_work <- function(...) stop("recovery repeated preparation or fold")
  testthat::local_mocked_bindings(ledgr_history_compute_feature_series = no_work,
    ledgr_fold_envelope = no_work, ledgr_run_restart_nonterminal = no_work, .package = "ledgr")
  # Exercise a failed publication and a successful retry at both entry
  # points. RUNNING models a crash after the completion commit.
  status <- function() DBI::dbGetQuery(con, "SELECT status, error_msg FROM runs")
  for (reconstruct in c(FALSE, TRUE)) for (from in c("FAILED", "RUNNING")) {
    if (status()$status == "DONE") {
      DBI::dbExecute(con, "UPDATE runs SET status = ?, error_msg = ?",
        params = list(from, if (from == "FAILED") "publication failed" else NA_character_))
      DBI::dbExecute(con, "DELETE FROM equity_curve")
    }
    prior <- status()
    expect_identical(prior$status, from)
    recover <- function() {
      if (reconstruct) return(ledgr::ledgr_state_reconstruct("recover", con)$equity_curve$equity)
      bt <- ledgr::ledgr_run(exp, run_id = "recover")
      on.exit(close(bt))
      ledgr::ledgr_results(bt, "equity")$equity
    }
    testthat::with_mocked_bindings({
      expect_error(recover(), "publication interrupted")
    }, ledgr_publish_status = function(...) stop("publication interrupted"), .package = "ledgr")
    expect_identical(status(), prior)
    expect_identical(nrow(DBI::dbReadTable(con, "equity_curve")), 0L)
    expect_identical(DBI::dbReadTable(con, "run_features"), features)
    expect_identical(recover(), rep(100, 4))
    expect_identical(DBI::dbReadTable(con, "run_features"), features)
    expect_identical(DBI::dbReadTable(con, "runs")$status, "DONE")
  }
  expect_identical(DBI::dbReadTable(con, "ledger_events"), events)
  expect_identical(DBI::dbGetQuery(con, "SELECT status FROM runs")$status, "DONE")
})

test_that("ingestion and eager reads preserve both a present seed and its absence", {
  withr::local_preserve_seed()
  for (present in c(TRUE, FALSE)) {
    set.seed(87)
    expected_draw <- runif(1)
    set.seed(87)
    if (!present) rm(".Random.seed", envir = .GlobalEnv)
    before <- if (present) get(".Random.seed", envir = .GlobalEnv) else NULL
    snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(10, 3))),
      db_path = tempfile(fileext = ".duckdb"))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    expect_identical(exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE), present)
    if (present) expect_identical(get(".Random.seed", envir = .GlobalEnv), before)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
      opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, run_id = "rng", seed = 1L)
    on.exit(close(bt), add = TRUE)
    ledgr::ledgr_results(bt, "fills")
    ledgr::ledgr_results(bt, "trades")
    expect_identical(exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE), present)
    if (present) {
      expect_identical(get(".Random.seed", envir = .GlobalEnv), before)
      expect_identical(runif(1), expected_draw)
    }
    close(bt)
    ledgr::ledgr_snapshot_close(snapshot)
  }
})

test_that("a failed success-telemetry write leaves DONE economics and completion durable", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 3)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  finalize <- ledgr:::ledgr_finalize_fold_telemetry
  reached <- FALSE
  testthat::with_mocked_bindings({
    expect_error(ledgr::ledgr_run(exp, run_id = "telemetry-lost"), "telemetry persistence failed", fixed = TRUE)
  }, ledgr_finalize_fold_telemetry = function(..., status) {
    if (identical(status, "DONE")) {
      reached <<- TRUE
      stop("telemetry persistence failed")
    }
    finalize(..., status = status)
  }, .package = "ledgr")
  expect_true(reached)
  info <- ledgr::ledgr_run_info(snapshot, "telemetry-lost")
  expect_identical(info$status, "DONE")
  expect_true(info$telemetry_missing)
  expect_true(info$complete_performance)
  bt <- ledgr::ledgr_run_open(snapshot, "telemetry-lost")
  on.exit(close(bt), add = TRUE)
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, rep(100, 3))
  expect_identical(ledgr::ledgr_results(bt, "fills")$qty, 1)
})
