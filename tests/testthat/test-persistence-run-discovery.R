# contracts.md#contract-persistence-run-discovery
# Independent reference: literal inventory shape and recorded schedule evidence.

test_that("empty and unfinished inventories retain typed unknown completion and telemetry", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(10, 3))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  empty <- ledgr::ledgr_run_list(snapshot)
  expect_identical(nrow(empty), 0L)
  expect_type(empty$tags, "character")
  expect_type(empty$completion_evidence_available, "logical")
  expect_s3_class(empty$requested_start_utc, "POSIXct")
  expect_type(empty$affected_instrument_ids, "list")
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "recorded")
  on.exit(close(bt), add = TRUE)
  con <- disposable_connection(snapshot$db_path)
  rows <- ledgr::ledgr_run_list(snapshot)
  completion_fields <- c("completion_evidence_available", "completion_status", "requested_start_utc",
    "requested_end_utc", "achieved_start_utc", "achieved_end_utc", "stop_reason", "last_fully_valued_ts_utc",
    "last_executed_ts_utc", "complete_performance", "affected_instrument_ids", "valuation_state",
    "frozen_instrument_sessions", "max_frozen_equity_weight", "frozen_at_end_value", "assumed_terminal_outcomes")
  expect_identical(tail(names(rows), 16), completion_fields)
  completed <- rows[rows$run_id == "recorded", ]
  expect_true(completed$completion_evidence_available)
  expect_identical(completed$affected_instrument_ids[[1L]], character())
  expect_false("execution_mode" %in% names(rows))
  DBI::dbExecute(con, "DELETE FROM run_telemetry WHERE run_id = 'recorded'")
  info <- ledgr::ledgr_run_info(snapshot, "recorded")
  expect_true(info$telemetry_missing)
  expect_identical(info$elapsed_sec, NA_real_)
  expect_identical(info$risk_chain_hash, bt$config$risk$risk_chain_hash)
  expect_false("risk_plan_json" %in% names(info))
})

test_that("a preparation failure remains discoverable with unknown completion evidence", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(10, 3))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  feature <- ledgr::ledgr_indicator("bad", requires_bars = 1L, fn = function(window) stop("preparation failed"))
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), features = list(feature),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  expect_error(ledgr::ledgr_run(exp, run_id = "unfinished"), "preparation failed")
  rows <- ledgr::ledgr_run_list(snapshot)
  expect_identical(rows$run_id, "unfinished")
  expect_identical(rows$status, "FAILED")
  expect_identical(unname(rows$complete_performance), NA)
  expect_identical(rows$affected_instrument_ids[[1L]], NA_character_)
})

test_that("scheduled completed readers verify declarations and counts while unfinished counts may be missing", {
  snapshot <- session_snapshot(list(AAA = rep(10, 8)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    schedule = ledgr::ledgr_schedule_week_start(), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "scheduled")
  on.exit(close(bt), add = TRUE)
  info <- ledgr::ledgr_run_info(snapshot, "scheduled")
  expect_equal(info$decision_pulse_count, 1)
  expect_equal(info$scheduled_skip_count, 7)
  expect_identical(info$strategy_schedule$type_id, "week_start")
  expect_match(info$schedule_hash, "^[0-9a-f]{64}$")
  con <- disposable_connection(snapshot$db_path)
  DBI::dbExecute(con, "UPDATE run_telemetry SET scheduled_skip_count = -1 WHERE run_id = 'scheduled'")
  expect_error(ledgr::ledgr_run_info(snapshot, "scheduled"), class = "ledgr_schedule_identity_mismatch")
  expect_error(ledgr::ledgr_run_list(snapshot), class = "ledgr_schedule_identity_mismatch")
  DBI::dbExecute(con, "UPDATE runs SET status = 'FAILED', error_msg = 'original' WHERE run_id = 'scheduled'")
  DBI::dbExecute(con, "DELETE FROM run_telemetry WHERE run_id = 'scheduled'")
  failed <- ledgr::ledgr_run_info(snapshot, "scheduled")
  expect_identical(failed$error_msg, "original")
  expect_true(is.na(failed$decision_pulse_count))
  expect_identical(failed$strategy_schedule$type_id, "week_start")
  DBI::dbExecute(con, "UPDATE run_provenance SET schedule_json = NULL WHERE run_id = 'scheduled'")
  expect_error(ledgr::ledgr_run_info(snapshot, "scheduled"), class = "ledgr_schedule_identity_mismatch")
})
