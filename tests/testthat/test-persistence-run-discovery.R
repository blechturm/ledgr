# contracts.md#contract-persistence-run-discovery
# Independent reference: literal inventory shape and recorded schedule evidence.

test_that("empty and unfinished inventories retain typed unknown completion and telemetry", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(10, 3))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  empty <- ledgr::ledgr_run_list(snapshot)
  expect_identical(nrow(empty), 0L)
  expect_false(any(grepl("INCOMPLETE metrics", capture.output(print(empty)))))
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
  expect_output(print(info),
    "Inspect feature preparation with ledgr_run_preparation(snapshot, run_id).", fixed = TRUE)
  # Registration and restart must themselves publish empty codec evidence
  # before their CREATED/RUNNING rows become discoverable (archived LTB-0557).
  ledgr:::ledgr_run_registration(con = con, cfg = bt$config, run_id = "created",
    seed = bt$config$engine$seed, snapshot_id = snapshot$snapshot_id, metric_context = ledgr::ledgr_metric_context())
  ledgr:::ledgr_run_restart_nonterminal(con = con, run_id = "recorded", is_restart = TRUE,
    start_ts_utc = ledgr::ledgr_utc("2020-01-01"), opening_positions = numeric(), opening_cost_basis = numeric())
  DBI::dbExecute(con, "UPDATE runs SET status = 'RUNNING' WHERE run_id = 'recorded'")
  for (id in c("created", "recorded")) {
    status <- if (id == "created") "CREATED" else "RUNNING"
    inventory <- ledgr::ledgr_run_list(snapshot)
    expect_identical(inventory$status[inventory$run_id == id], status)
    expect_true(is.na(inventory$valuation_state[inventory$run_id == id]))
    expect_identical(ledgr::ledgr_run_info(snapshot, id)$status, status)
    decoded <- ledgr:::ledgr_diagnostic_decode(con, id)
    expect_identical(nrow(decoded), 0L)
    expect_type(decoded$instrument_id, "character")
    expect_s3_class(decoded$ts_utc, "POSIXct")
  }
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
  expect_false(any(grepl("INCOMPLETE metrics", capture.output(print(rows)))))
  expect_identical(unname(rows$complete_performance), NA)
  expect_identical(rows$affected_instrument_ids[[1L]], NA_character_)
})

test_that("FAILED inventory rows expose retained real completion and run info reads without callbacks or writes", {
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA), CLOCK = rep(1, 3)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  withCallingHandlers({
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      signalCondition(structure(list(),
        class = c("strategy_called", "condition")))
      ctx$hold()
    }, opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, run_id = "retained-prefix")
    on.exit(close(bt), add = TRUE)
    con <- disposable_connection(snapshot$db_path)
    DBI::dbExecute(con, "UPDATE runs SET status = 'FAILED', error_msg = 'publication failed' WHERE run_id = 'retained-prefix'")
    tables <- DBI::dbListTables(con)
    before <- lapply(stats::setNames(tables, tables), function(table) DBI::dbReadTable(con, table))
    invoked <- calls$n
    inventory <- ledgr::ledgr_run_list(snapshot)
    info <- ledgr::ledgr_run_info(snapshot, "retained-prefix")
    for (surface in list(inventory, info)) {
      expect_identical(surface$status, "FAILED")
      expect_true(surface$completion_evidence_available)
      expect_identical(unname(surface$completion_status), "INCOMPLETE")
      expect_false(surface$complete_performance)
      expect_identical(unname(surface$stop_reason), "valuation_horizon_exhausted")
      expect_identical(unname(surface$achieved_end_utc), as.POSIXct("2020-01-01 16:00:00", tz = "UTC"))
    }
    expect_identical(inventory$affected_instrument_ids[[1L]], "AAA")
    # Retained evidence does not make the failed run an INCOMPLETE inventory row.
    expect_false(any(grepl("INCOMPLETE metrics", capture.output(print(inventory)))))
    expect_identical(info$error_msg, "publication failed")
    expect_identical(calls$n, invoked)
    after <- lapply(stats::setNames(tables, tables), function(table) DBI::dbReadTable(con, table))
    expect_identical(after, before)
  }, strategy_called = function(event) {
    calls$n <- calls$n + 1L })
})

test_that("scheduled completed readers verify declarations and counts while unfinished counts may be missing", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 8)),
    venue_id = "V", knowledge_time = NULL)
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
  DBI::dbExecute(con, "UPDATE runs SET status = 'FAILED', error_msg = 'original' WHERE run_id = 'scheduled'")
  DBI::dbExecute(con, "DELETE FROM run_telemetry WHERE run_id = 'scheduled'")
  failed <- ledgr::ledgr_run_info(snapshot, "scheduled")
  expect_identical(failed$error_msg, "original")
  expect_true(is.na(failed$decision_pulse_count))
  expect_identical(failed$strategy_schedule$type_id, "week_start")
  DBI::dbExecute(con, "UPDATE run_provenance SET schedule_type = NULL WHERE run_id = 'scheduled'")
  expect_error(ledgr::ledgr_run_info(snapshot, "scheduled"), class = "ledgr_schedule_identity_mismatch")
})

# LDG-3321: inventory flags invalid schedule evidence without refusing other rows.
test_that("inventories flag invalid schedules and print flagged IDs outside the shown rows", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 8)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    schedule = ledgr::ledgr_schedule_week_start(), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  expect_identical(ledgr::ledgr_run_list(snapshot)$schedule_evidence_invalid, logical())
  for (id in c("healthy", "unfinished", "z-bad")) close(ledgr::ledgr_run(exp, run_id = id))
  unscheduled <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero())
  close(ledgr::ledgr_run(unscheduled, run_id = "unscheduled"))
  con <- disposable_connection(snapshot$db_path)
  DBI::dbExecute(con, "UPDATE runs SET created_at_utc = TIMESTAMP '2024-01-01'")
  DBI::dbExecute(con, "UPDATE runs SET status = 'RUNNING' WHERE run_id = 'unfinished'")
  DBI::dbExecute(con, "DELETE FROM run_telemetry WHERE run_id = 'unfinished'")
  DBI::dbExecute(con, "UPDATE run_telemetry SET scheduled_skip_count = -1 WHERE run_id = 'z-bad'")
  inventory <- ledgr::ledgr_run_list(snapshot)
  expect_identical(inventory$run_id, c("healthy", "unfinished", "unscheduled", "z-bad"))
  expect_identical(inventory$schedule_evidence_invalid, c(FALSE, FALSE, FALSE, TRUE))
  expect_identical(inventory$scheduled_skip_count[[4L]], -1L)
  expect_identical(match("schedule_evidence_invalid", names(inventory)) + 1L,
    match("completion_evidence_available", names(inventory)))
  expect_output(print(inventory, n = 1L), "Invalid schedule evidence: z-bad", fixed = TRUE)
  expect_no_warning(invisible(capture.output(print(inventory[, c("run_id", "status")]))))
  expect_error(ledgr::ledgr_run_info(snapshot, "z-bad"), class = "ledgr_schedule_identity_mismatch")
  expect_error(ledgr::ledgr_run_open(snapshot, "z-bad"), class = "ledgr_schedule_identity_mismatch")
  close(ledgr::ledgr_run_open(snapshot, "healthy"))

  DBI::dbExecute(con, "UPDATE run_telemetry SET scheduled_skip_count = 7 WHERE run_id = 'z-bad'")
  DBI::dbExecute(con, "UPDATE run_provenance SET schedule_type = NULL, schedule_hash = NULL WHERE run_id = 'z-bad'")
  expect_identical(ledgr::ledgr_run_list(snapshot)$schedule_evidence_invalid, c(FALSE, FALSE, FALSE, TRUE))
  expect_error(ledgr::ledgr_run_info(snapshot, "z-bad"), class = "ledgr_schedule_identity_mismatch")
  expect_error(ledgr::ledgr_run_open(snapshot, "z-bad"), class = "ledgr_schedule_identity_mismatch")

  other <- unclass(ledgr::ledgr_schedule_month_start())
  DBI::dbExecute(con, "UPDATE run_provenance SET schedule_type = ?, schedule_hash = ? WHERE run_id = 'z-bad'",
    params = list(other$type_id, ledgr:::ledgr_strategy_schedule_hash(other)))
  expect_identical(ledgr::ledgr_run_list(snapshot)$schedule_evidence_invalid, c(FALSE, FALSE, FALSE, TRUE))
  expect_error(ledgr::ledgr_run_info(snapshot, "z-bad"), "disagrees with the run configuration", fixed = TRUE,
    class = "ledgr_schedule_identity_mismatch")
  expect_error(ledgr::ledgr_run_open(snapshot, "z-bad"), class = "ledgr_schedule_identity_mismatch")
  ledgr::ledgr_run_archive(snapshot, "z-bad")
  expect_identical(ledgr::ledgr_run_list(snapshot)$run_id, c("healthy", "unfinished", "unscheduled"))
  archived <- ledgr::ledgr_run_list(snapshot, include_archived = TRUE)
  expect_identical(archived$schedule_evidence_invalid, c(FALSE, FALSE, FALSE, TRUE))
  expect_output(print(archived, n = 1L), "Invalid schedule evidence: z-bad", fixed = TRUE)
})

test_that("an incomplete drawdown retains prefix metrics and prints completion before identity", {
  snapshot <- availability_snapshot(list(AAA = c(10, 8, NA), CLOCK = rep(1, 3)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
  bt <- ledgr::ledgr_run(exp, run_id = "drawdown-prefix")
  on.exit(close(bt), add = TRUE)
  info <- ledgr::ledgr_run_info(snapshot, bt$run_id)
  expect_identical(info$status, "INCOMPLETE")
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(120, 116))
  metrics <- ledgr::ledgr_compute_metrics(bt)
  # Floating division of the two hand equity marks; allow rounding at machine precision.
  expect_equal(metrics$total_return, -1 / 30, tolerance = 1e-14)
  expect_equal(metrics$max_drawdown, -4 / 120, tolerance = 1e-14)
  expect_true(all(is.na(unlist(metrics[c("annualized_return", "volatility", "sharpe_ratio")]))))
  expect_setequal(attr(metrics, "withheld"), c("annualized_return", "volatility", "sharpe_ratio"))
  output <- capture.output(summary(bt))
  expect_true(any(grepl("^Valued .* to 2020-01-02 16:00:00 UTC$", output)))
  expect_true(any(grepl("Total Return.*-3[.]33%", output)))
  expect_true(any(grepl("Max.*Drawdown.*-3[.]33%", output)))
  for (field in c("Annualized Return", "Volatility", "Sharpe")) {
    expect_true(any(grepl(paste0(field, ".*withheld"), output, ignore.case = TRUE)))
  }
  printed <- capture.output(print(info))
  completion <- grep("completion|achieved|complete_performance", printed, ignore.case = TRUE)
  identity <- grep("snapshot|config.hash|feature.set.hash|risk.chain.hash", printed, ignore.case = TRUE)
  status <- grep("^\\s*(\\$status|Status\\s*:)", printed, ignore.case = TRUE)
  expect_gt(length(completion), 0L)
  expect_gt(length(identity), 0L)
  expect_gt(length(status), 0L)
  expect_lt(min(completion), min(identity))
  expect_lt(min(status), min(identity))
  inventory <- capture.output(print(ledgr::ledgr_run_list(snapshot)))
  expect_true(any(grepl("achieved.prefix", inventory, ignore.case = TRUE)))

  # LDG-3361: the footer used to appear even when no listed run was incomplete.
  note <- "# i INCOMPLETE metrics describe the achieved prefix only."
  expect_identical(sum(inventory == note), 1L)
  done <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero(),
    valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
  close(ledgr::ledgr_run(done, run_id = "done"))
  mixed <- ledgr::ledgr_run_list(snapshot)
  mixed <- mixed[match(c("done", "drawdown-prefix"), mixed$run_id), ]
  lines <- capture.output(out <- withVisible(print(mixed, n = 1L)))
  expect_identical(out, list(value = mixed, visible = FALSE))
  expect_identical(sum(lines == note), 1L)
  expect_true(any(grepl("1 done, 1 incomplete", lines, fixed = TRUE)))
  expect_true(any(grepl("Full identity", lines, fixed = TRUE)))
  projected <- capture.output(print(mixed["status"]))
  expect_identical(sum(projected == note), 1L)
  expect_false(any(grepl("Full identity", projected, fixed = TRUE)))
  expect_false(note %in% capture.output(print(mixed["run_id"])))
  expect_false(note %in% capture.output(print(mixed[mixed$status == "DONE", ])))
  unknown <- mixed
  unknown$status[2L] <- NA_character_
  expect_false(note %in% capture.output(print(unknown)))
  ledgr::ledgr_run_archive(snapshot, "drawdown-prefix")
  expect_false(note %in% capture.output(print(ledgr::ledgr_run_list(snapshot))))
  archived <- ledgr::ledgr_run_list(snapshot, include_archived = TRUE)
  expect_identical(sum(capture.output(print(archived)) == note), 1L)
  expect_true(archived$archived[archived$run_id == "drawdown-prefix"])
})

# LDG-3369: the registered root must survive header substitution and discovery
# must keep healthy neighbours visible without ranking inconsistent evidence.
test_that("inventory reports local disagreements and comparison refuses just the selected mismatches", {
  s <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))), snapshot_id = "study")
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  empty <- ledgr::ledgr_run_list(s)
  expect_identical(empty$snapshot_source, character())
  expect_identical(empty$snapshot_evidence_invalid, logical())
  expect_identical(empty$snapshot_hash, character())
  expect_identical(tail(names(empty), 19L)[1:3],
    c("snapshot_source", "snapshot_evidence_invalid", "schedule_evidence_invalid"))
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  for (id in c("ok", "bad-id", "bad-root", "unreadable")) close(ledgr::ledgr_run(exp, run_id = id))
  con <- disposable_connection(s$db_path)
  DBI::dbExecute(con, "UPDATE runs SET created_at_utc = TIMESTAMP '2024-01-01'")
  good <- ledgr::ledgr_run_compare(s, c("ok", "ok"))
  expect_identical(good$final_equity, c(1001, 1001))
  expect_identical(good$total_return, rep(1001 / 1000 - 1, 2L))
  expect_true(isTRUE(attr(good, "fill_timing_comparable")))
  DBI::dbExecute(con, "UPDATE runs SET config_snapshot_id = 'other' WHERE run_id = 'bad-id'")
  DBI::dbExecute(con, "UPDATE runs SET config_snapshot_hash = 'wrong' WHERE run_id = 'bad-root'")
  DBI::dbExecute(con, "UPDATE runs SET config_binding = '', status = 'FAILED' WHERE run_id = 'unreadable'")
  listed <- ledgr::ledgr_run_list(s)
  expect_identical(listed$run_id, c("bad-id", "bad-root", "ok", "unreadable"))
  expect_identical(listed$snapshot_source, rep("embedded", 4L))
  expect_identical(listed$snapshot_hash, rep(exp$snapshot_hash, 4L))
  expect_identical(listed$snapshot_evidence_invalid, c(TRUE, TRUE, FALSE, TRUE))
  expect_identical(listed$schedule_evidence_invalid, c(FALSE, FALSE, FALSE, TRUE))
  expect_false("snapshot_locator" %in% names(listed))
  expect_output(print(listed, n = 1L), "Invalid snapshot evidence: bad-id, bad-root, unreadable", fixed = TRUE)
  expect_error(ledgr::ledgr_run_info(s, "unreadable"), class = "ledgr_schedule_identity_mismatch")
  info <- ledgr::ledgr_run_info(s, "bad-root")
  expect_identical(tail(names(info), 13L)[1:3],
    c("snapshot_source", "snapshot_evidence_invalid", "completion_evidence_available"))
  expect_identical(info$snapshot_hash, exp$snapshot_hash)
  expect_identical(info$snapshot_source, "embedded")
  expect_true(info$snapshot_evidence_invalid)
  expect_output(print(info), "Snapshot evidence.*invalid")
  expect_error(ledgr::ledgr_run_open(s, "bad-id"), class = "ledgr_run_snapshot_mismatch")
  expect_error(ledgr::ledgr_run_compare(s), "bad-id, bad-root", class = "ledgr_run_snapshot_mismatch")
  expect_error(ledgr::ledgr_run_compare(s, c("bad-id", "missing")), class = "ledgr_run_not_found")
  expect_error(ledgr::ledgr_run_compare(s, c("bad-id", "unreadable")), class = "ledgr_run_not_complete")
  ledgr::ledgr_run_archive(s, "bad-root")
  expect_error(ledgr::ledgr_run_compare(s, c("bad-root", "ok", "bad-id", "bad-root")),
    "bad-root, bad-id$", class = "ledgr_run_snapshot_mismatch")
  expect_error(ledgr::ledgr_run_compare(s, include_archived = TRUE), "bad-id, bad-root",
    class = "ledgr_run_snapshot_mismatch")
  ledgr::ledgr_run_archive(s, "bad-id")
  expect_identical(ledgr::ledgr_run_compare(s, c("ok", "ok")), good)
  default <- ledgr::ledgr_run_compare(s)
  expect_identical(default$run_id, "ok")
  expect_equal(attr(default, "selection_counts")$failed, 1)
  DBI::dbExecute(con, "UPDATE runs SET config_binding = NULL WHERE run_id = 'unreadable'")
  expect_identical(ledgr::ledgr_run_list(s)$snapshot_evidence_invalid, c(FALSE, TRUE))

  # A genuinely sealed replacement with the same ID and different prices.
  other <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(42, 3))), snapshot_id = "study")
  on.exit(ledgr::ledgr_snapshot_close(other), add = TRUE)
  src <- ledgr:::get_connection(other)
  for (table in c("snapshots", "snapshot_bars")) {
    DBI::dbExecute(con, paste("DELETE FROM", table))
    DBI::dbAppendTable(con, table, DBI::dbReadTable(src, table))
  }
  replacement <- ledgr::ledgr_snapshot_open(s$db_path, "study", verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(replacement), add = TRUE)
  for (sql in c("SELECT 1", "UPDATE snapshots SET status = 'CREATED'", "DELETE FROM snapshots")) {
    DBI::dbExecute(con, sql)
    expect_true(all(ledgr::ledgr_run_list(replacement)$snapshot_evidence_invalid))
    info <- ledgr::ledgr_run_info(replacement, "ok")
    expect_true(info$snapshot_evidence_invalid)
    expect_identical(info$snapshot_hash, exp$snapshot_hash)
    expect_error(ledgr::ledgr_run_open(replacement, "ok"), class = "ledgr_run_snapshot_mismatch")
  }
  DBI::dbExecute(con, "UPDATE run_diagnostic_coverage SET logical_count = logical_count + 1 WHERE run_id = 'ok'")
  expect_error(ledgr::ledgr_run_list(s), class = "ledgr_diagnostic_corrupt")
  DBI::dbExecute(con, "UPDATE run_diagnostic_coverage SET logical_count = logical_count - 1 WHERE run_id = 'ok'")
  DBI::dbExecute(con, "UPDATE run_diagnostic_summary SET frozen = 5 WHERE run_id = 'ok'")
  expect_error(ledgr::ledgr_run_info(s, "ok"), class = "ledgr_diagnostic_corrupt")
})
