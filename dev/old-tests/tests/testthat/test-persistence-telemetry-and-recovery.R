# Every block but the collapse one commits a durable run; the file is review, as the disposition kept it.
# ledgr-test-file-profile: review
# Telemetry: completed and failed runs persist compact run_telemetry, and run
# info reports it with the completion evidence and the original error
# (contracts.md#contract-persistence-telemetry-and-recovery, with run info
# from contracts.md#contract-persistence-run-discovery); ledgr's scoped
# collapse settings leave the caller's settings and values alone
# (contracts.md#contract-strategy-reproducibility).
#
# Reference: the pulse count of a five-day run, the error the strategy
# raised, the collapse settings ledgr declares.
# Invariant: the caller's collapse settings equal before and after a scoped
# call, on success and on error.
#
# Not tested here: publication recovery after a failure past the fold and
# the restart from pulse one (test-fold-publication.R, test-fold-finalisation.R);
# caller RNG state around snapshot ingestion and result reads
# (test-rng-isolation.R).

testthat::test_that("a completed run persists compact telemetry that run info reports with its completion evidence", {
  ledgr_test_claim("LCL-1525", block = "LTB-1525", rule = "contract-persistence-telemetry-and-recovery", kind = "reference",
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
    run_id = "telemetry-success",
    cost_model = ledgr_cost_zero()
  )
  on.exit(close(bt), add = TRUE)
  snapshot <- ledgr_test_snapshot_for_run(db_path, bt)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  printed_bt <- utils::capture.output(print(bt))
  testthat::expect_false(any(grepl("Execution Mode:", printed_bt, fixed = TRUE)))
  testthat::expect_false(any(grepl("audit_log", printed_bt, fixed = TRUE)))

  info <- ledgr_run_info(snapshot, "telemetry-success")
  testthat::expect_s3_class(info, "ledgr_run_info")
  testthat::expect_identical(info$run_id, "telemetry-success")
  testthat::expect_identical(info$status, "DONE")
  testthat::expect_true(is.finite(info$elapsed_sec))
  testthat::expect_identical(as.integer(info$pulse_count), 5L)
  testthat::expect_identical(info$telemetry_missing, FALSE)
  testthat::expect_false("execution_mode" %in% names(info))
  testthat::expect_true(info$completion_evidence_available)
  testthat::expect_identical(info$completion_status, "DONE")
  testthat::expect_s3_class(info$requested_start_utc, "POSIXct")
  testthat::expect_s3_class(info$requested_end_utc, "POSIXct")
  testthat::expect_true(info$complete_performance)
  testthat::expect_identical(info$affected_instrument_ids, character())
  testthat::expect_match(info$strategy_source_hash, "^[0-9a-f]{64}$")
  testthat::expect_true(all(c("config_json", "dependency_versions_json") %in% names(info)))

  printed <- utils::capture.output(print(info))
  testthat::expect_true(any(grepl("ledgr Run Info", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("Reproducibility:", printed, fixed = TRUE)))

  # Run info of a run marked failed prints the recorded error.
  opened <- ledgr_test_open_duckdb(db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  DBI::dbExecute(
    opened$con,
    "UPDATE runs SET status = 'FAILED', error_msg = 'simulated failure' WHERE run_id = 'telemetry-success'"
  )
  failed_info <- ledgr_run_info(snapshot, "telemetry-success")
  testthat::expect_identical(failed_info$status, "FAILED")
  testthat::expect_true(any(grepl("simulated failure", utils::capture.output(print(failed_info)), fixed = TRUE)))
})

testthat::test_that("a failed run persists its telemetry row and run info reports the original error", {
  ledgr_test_claim("LCL-1526", block = "LTB-1526", rule = "contract-persistence-telemetry-and-recovery", kind = "reference")
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  bad_strategy <- function(ctx, params) {
    stop("strategy boom")
  }

  testthat::expect_error(
    ledgr_test_run(
      data = test_bars,
      strategy = bad_strategy,
      start = "2020-01-01",
      end = "2020-01-05",
      db_path = db_path,
      run_id = "telemetry-failed",
      cost_model = ledgr_cost_zero()
    ),
    "strategy boom"
  )
  opened_snapshot <- ledgr_test_open_duckdb(db_path)
  snapshot_id <- DBI::dbGetQuery(
    opened_snapshot$con,
    "SELECT snapshot_id FROM runs WHERE run_id = 'telemetry-failed'"
  )$snapshot_id[[1]]
  ledgr_test_close_duckdb(opened_snapshot$con, opened_snapshot$drv)
  snapshot <- ledgr_snapshot_open(db_path, snapshot_id)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  info <- ledgr_run_info(snapshot, "telemetry-failed")
  testthat::expect_identical(info$status, "FAILED")
  testthat::expect_identical(info$telemetry_missing, FALSE)
  testthat::expect_true(is.finite(info$elapsed_sec))
  testthat::expect_match(info$error_msg, "strategy boom", fixed = TRUE)

  opened <- ledgr_test_open_duckdb(db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  row <- DBI::dbGetQuery(
    opened$con,
    "SELECT status, elapsed_sec FROM run_telemetry WHERE run_id = 'telemetry-failed'"
  )
  testthat::expect_identical(nrow(row), 1L)
  testthat::expect_identical(row$status[[1]], "FAILED")
  testthat::expect_true(is.finite(row$elapsed_sec[[1]]))
})

testthat::test_that("ledgr's scoped collapse settings restore the caller's on success and on error, and hostile settings cannot change a scoped value", {
  ledgr_test_claim("LCL-1527", block = "LTB-1527", rule = "contract-strategy-reproducibility", kind = "invariant")
  testthat::skip_if_not_installed("collapse")
  original <- collapse::set_collapse()
  on.exit(do.call(collapse::set_collapse, original), add = TRUE)
  x <- c(1, NA_real_, 3)
  deterministic <- ledgr:::ledgr_with_collapse_deterministic({
    collapse::fmean(x)
  })

  hostile <- original
  hostile$nthreads <- 2L
  hostile$na.rm <- TRUE
  hostile$sort <- FALSE
  hostile$stable.algo <- FALSE
  hostile$verbose <- 0L
  do.call(collapse::set_collapse, hostile)

  observed <- ledgr:::ledgr_with_collapse_deterministic({
    collapse::set_collapse()
  })
  testthat::expect_identical(observed, ledgr:::ledgr_collapse_deterministic_state())
  testthat::expect_identical(collapse::set_collapse(), hostile)

  testthat::expect_error(
    ledgr:::ledgr_with_collapse_deterministic({
      rlang::abort("boom", class = "ledgr_test_error")
    }),
    class = "ledgr_test_error"
  )
  testthat::expect_identical(collapse::set_collapse(), hostile)

  # Under the hostile settings fmean drops the NA; inside the scope it does not.
  testthat::expect_false(identical(collapse::fmean(x), deterministic))
  wrapped_hostile <- ledgr:::ledgr_with_collapse_deterministic({
    collapse::fmean(x)
  })
  testthat::expect_identical(wrapped_hostile, deterministic)
  testthat::expect_true(is.na(wrapped_hostile))
})
