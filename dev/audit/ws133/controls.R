# One-off removal evidence, not suite tests. Argument: checkout or library;
# optional second argument 2.0.0 selects the floor before loading DuckDB.
setwd(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]))), "..", "..", ".."))
source("dev/audit/ws133/runtime.R")
version <- as.character(utils::packageVersion("duckdb"))
pin <- get("ledgr_store_settings_pin", ns)
gate <- get("ledgr_store_assert_current", ns)
unchecked_gate <- without_call("ledgr_store_assert_current", "ledgr_store_settings_refuse")
check <- get("ledgr_store_settings_check", ns)
list_fn <- get("ledgr_snapshot_list", ns)
unchecked_list <- without_call("ledgr_snapshot_list", "ledgr_store_settings_check", 2L)
recover <- get("ledgr_recover_run", ns)
unchecked_recover <- without_call("ledgr_recover_run", "ledgr_store_settings_check", 1L)
rows <- list()
record <- function(control, arm, surface, observed, verdict) {
  rows[[length(rows) + 1L]] <<- data.frame(duckdb = version, control, arm, surface,
    observed = describe(observed), verdict, stringsAsFactors = FALSE)
  cat(control, arm, verdict, "\n")
}
fixture <- function(control) {
  path <- scratch()
  bars <- bars3()
  facts <- NULL
  if (control == "cross-snapshot marks") {
    bars$ts_utc <- bars$ts_utc + 16 * 3600
    facts <- ledgr::ledgr_facts(ledgr::ledgr_facts_sessions(data.frame(
      session_date = as.Date("2020-01-01") + 0:2, status = "open",
      session_open = "09:30:00", session_close = "16:00:00",
      knowledge_time = as.POSIXct("2019-12-01", tz = "UTC")), "TEST", timezone = "UTC"))
  }
  s <- ledgr::ledgr_snapshot_from_df(bars, facts = facts, db_path = path, snapshot_id = "Book")
  if (control == "cross-snapshot marks") {
    sibling <- ledgr::ledgr_snapshot_from_df(transform(bars, open = open + 30,
      high = high + 30, low = low + 30, close = close + 30), facts = facts, db_path = path, snapshot_id = "book")
    ledgr::ledgr_snapshot_close(sibling)
  }
  strategy <- if (control == "reversed order") function(ctx, params) {
    c(A = if (ctx$ts_utc < "2020-01-02T00:00:00Z") 1 else 2)
  } else function(ctx, params) c(A = 1)
  exp <- ledgr::ledgr_experiment(s, strategy,
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "Alpha")
  close(bt)
  if (control == "case-distinct identity") {
    exp2 <- ledgr::ledgr_experiment(s, function(ctx, params) c(A = 2),
      opening = ledgr::ledgr_opening(cash = 200), cost_model = ledgr::ledgr_cost_zero())
    for (id in c("alpha", "\u00c9", "\u00e9")) {
      bt <- ledgr::ledgr_run(exp2, run_id = id)
      close(bt)
    }
  }
  ledgr::ledgr_snapshot_close(s)
  peer <- ledgr::ledgr_db_init(path)
  if (control == "reversed order") {
    ledgr::ledgr_snapshot_create(peer, "a")
    DBI::dbExecute(peer, "UPDATE snapshots SET created_at_utc = TIMESTAMP '2000-01-01'")
  }
  list(path = path, peer = peer, pulses = bars$ts_utc)
}
# These are existing SQL producers, called after the real store gate. They
# isolate the inventory statements whose defects the outer proof can mask.
# No invented execution engine or substituted expected result is used.
producer <- function(control, con, f) {
  if (control == "case-distinct identity") {
    read <- ledgr:::ledgr_backtest_equity(con, "Alpha")
    DBI::dbExecute(con, "BEGIN")
    on.exit(DBI::dbExecute(con, "ROLLBACK"), add = TRUE)
    ledgr:::ledgr_publish_status(con, "Alpha", "FAILED",
      list(decision_pulse_count = 7L, scheduled_skip_count = 9L))
    changed <- DBI::dbGetQuery(con, paste("SELECT run_id, status FROM runs",
      "WHERE status = 'FAILED' ORDER BY encode(run_id) ASC"))
    telemetry <- DBI::dbGetQuery(con, paste("SELECT run_id, decision_pulse_count, scheduled_skip_count",
      "FROM run_telemetry ORDER BY encode(run_id) ASC"))
    # Existing repair producer exercises the delete, retaining no effects.
    blank <- ledgr:::ledgr_run_equity_prefix_read(con, "Alpha")[FALSE, ]
    ledgr:::ledgr_repair_equity(con, "Alpha", blank)
    survivors <- DBI::dbGetQuery(con, "SELECT first(run_id) AS run_id, count(*)::INTEGER AS n FROM equity_curve GROUP BY encode(run_id) ORDER BY encode(first(run_id)) ASC")
    identities <- DBI::dbGetQuery(con, "SELECT run_id FROM runs ORDER BY encode(run_id) ASC")$run_id
    return(list(run_id = identities, cash = read$cash, equity = read$equity,
      changed = changed, telemetry = telemetry, equity_survivors = survivors))
  }
  if (control == "cross-snapshot marks") {
    return(ledgr:::ledgr_derived_state_availability_marks(con, "'A'", "A", f$pulses,
      tail(f$pulses, 1L), "Book", f$pulses))
  }
  list(axis = ledgr:::ledgr_pulse_timestamps(con, "Book", "A", f$pulses[[1L]], f$pulses[[3L]]),
       replay = DBI::dbGetQuery(con, "SELECT event_seq FROM ledger_events WHERE run_id = 'Alpha' ORDER BY event_seq")$event_seq,
       equity = ledgr:::ledgr_backtest_equity(con, "Alpha")$equity)
}
# Keep the historical f_lazy arm names. Recovery has no lazy argument after
# its gates: inject at an existing internal boundary, inside its transaction.
recovery_arm <- function(control, remove) {
  f <- fixture(control)
  con <- f$peer
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  publish <- get("ledgr_publish_status", ns)
  marks <- get("ledgr_derived_state_availability_marks", ns)
  execute <- get("dbExecute", asNamespace("DBI"))
  on.exit({
    set_binding("ledgr_recover_run", recover)
    set_binding("ledgr_publish_status", publish)
    set_binding("ledgr_derived_state_availability_marks", marks)
    set_binding("dbExecute", execute, asNamespace("DBI"))
  }, add = TRUE)
  # A committed fold with interrupted publication. All fixture changes are
  # byte-scoped, before the observation; sibling books remain sentinels.
  DBI::dbExecute(con, "UPDATE runs SET status = 'FAILED', error_msg = 'target' WHERE encode(run_id) = encode('Alpha')")
  DBI::dbExecute(con, "DELETE FROM equity_curve WHERE encode(run_id) = encode('Alpha')")
  DBI::dbExecute(con, "DELETE FROM run_telemetry WHERE encode(run_id) = encode('Alpha')")
  if (control == "case-distinct identity") {
    DBI::dbExecute(con, "UPDATE runs SET status = 'RUNNING', error_msg = 'sibling' WHERE encode(run_id) = encode('alpha')")
    DBI::dbExecute(con, paste("UPDATE run_telemetry SET status = 'RUNNING', decision_pulse_count = 17,",
      "scheduled_skip_count = 19 WHERE encode(run_id) = encode('alpha')"))
  }
  capture <- function(con = f$peer) list(
    runs = DBI::dbGetQuery(con, "SELECT * FROM runs ORDER BY encode(run_id) ASC"),
    equity = DBI::dbGetQuery(con, "SELECT * FROM equity_curve ORDER BY encode(run_id) ASC, ts_utc ASC"),
    telemetry = DBI::dbGetQuery(con, "SELECT * FROM run_telemetry ORDER BY encode(run_id) ASC"),
    ledger = DBI::dbGetQuery(con, "SELECT * FROM ledger_events ORDER BY encode(run_id) ASC, event_seq ASC"),
    snapshots = DBI::dbGetQuery(con, "SELECT * FROM snapshots ORDER BY encode(snapshot_id) ASC"),
    bars = DBI::dbGetQuery(con, paste("SELECT * FROM snapshot_bars",
      "ORDER BY encode(snapshot_id) ASC, encode(instrument_id) ASC, ts_utc ASC")))
  summary <- function(x) list(runs = x$runs[c("run_id", "status", "error_msg")],
    equity = x$equity, telemetry = x$telemetry[c("run_id", "status", "decision_pulse_count", "scheduled_skip_count")])
  before <- capture()
  reached <- FALSE
  in_transaction <- FALSE
  read_marks <- NULL
  failed_statement <- NULL
  set_binding("ledgr_recover_run", if (remove) unchecked_recover else recover)
  change_inside <- function(con) {
    reached <<- TRUE
    in_transaction <<- ledgr:::ledgr_diagnostic_explicit_transaction(con)
    stopifnot(in_transaction)
    DBI::dbExecute(con, "SET SESSION default_collation = 'nocase'")
  }
  if (control == "case-distinct identity") {
    set_binding("ledgr_publish_status", function(con, ...) {
      change_inside(con)
      publish(con, ...)
    })
  } else {
    set_binding("ledgr_derived_state_availability_marks", function(con, ...) {
      change_inside(con)
      read_marks <<- marks(con, ...)
      read_marks
    })
  }
  # Observe, without changing, the actual failing write if another refusal
  # precedes the recovery check. Preserve DuckDB's original error condition.
  prefix <- ledgr:::ledgr_run_database(con)$prefix
  set_binding("dbExecute", function(conn, statement, ...) {
    tryCatch(execute(conn, statement, ...), error = function(e) {
      failed_statement <<- gsub(prefix, "{run}", statement, fixed = TRUE)
      stop(e)
    })
  }, asNamespace("DBI"))
  result <- attempt(ledgr::ledgr_state_reconstruct("Alpha", con))
  set_binding("dbExecute", execute, asNamespace("DBI"))
  DBI::dbExecute(con, "RESET SESSION default_collation")
  after <- capture()
  unchanged <- identical(before, after)
  outside_transaction <- !ledgr:::ledgr_diagnostic_explicit_transaction(con)
  observer <- ledgr::ledgr_db_init(f$path)
  observer_rows <- tryCatch(capture(observer), finally = DBI::dbDisconnect(observer, shutdown = FALSE))
  visible_to_peer <- identical(after, observer_rows)
  siblings <- function(x) lapply(x[c("runs", "equity", "telemetry", "ledger")],
    function(rows) {out <- rows[rows$run_id != "Alpha", , drop = FALSE]; rownames(out) <- NULL; out})
  siblings_unchanged <- identical(siblings(before), siblings(after))
  source_and_ledger_unchanged <- identical(before[c("snapshots", "bars", "ledger")],
    after[c("snapshots", "bars", "ledger")])
  refusal <- inherits(result, "condition")
  wrong <- !refusal && (!siblings_unchanged ||
    !identical(result$equity_curve$equity, c(100, 100, 101)))
  outcome <- if (refusal) list(class = class(result)[[1L]], message = conditionMessage(result),
    statement = failed_statement) else result
  record(control, paste0("f_lazy_check_", if (remove) "removed" else "present"),
    paste("public ledgr_state_reconstruct; injection at", if (control == "case-distinct identity")
      "ledgr_publish_status before writes" else "ledgr_derived_state_availability_marks before SELECT"),
    list(boundary_reached = reached, inside_transaction = in_transaction, returned = outcome,
      marks_read = read_marks, all_captured_rows_unchanged = unchanged,
      outside_transaction = outside_transaction, visible_to_new_connection = visible_to_peer,
      other_books_unchanged = siblings_unchanged, source_and_ledger_unchanged = source_and_ledger_unchanged,
      before = summary(before), after = summary(after)),
    if (inherits(result, "ledgr_duckdb_setting_unsupported")) "settings_refusal_rollback" else
      if (refusal) "other_refusal_rollback" else if (wrong) "DEFECT_COMMITTED" else "exact_reference")
  stopifnot(reached, in_transaction, outside_transaction, visible_to_peer, source_and_ledger_unchanged)
  if (!remove) stopifnot(inherits(result, "ledgr_duckdb_setting_unsupported"), unchanged)
  if (refusal) stopifnot(unchanged)
}
run_control <- function(control) {
  f <- fixture(control)
  peer <- f$peer
  on.exit(DBI::dbDisconnect(peer, shutdown = TRUE), add = TRUE)
  setting <- if (control == "reversed order") "default_order" else "default_collation"
  bad <- if (control == "reversed order") "DESC" else "nocase"
  change <- function() DBI::dbExecute(peer, sprintf("SET GLOBAL %s = '%s'", setting, bad))
  reset <- function() DBI::dbExecute(peer, paste("RESET GLOBAL", setting))
  on.exit({set_binding("ledgr_store_settings_pin", pin); set_binding("ledgr_store_assert_current", gate);
    set_binding("ledgr_snapshot_list", list_fn)}, add = TRUE)
  reference <- local({
    o <- ledgr:::ledgr_store_open(f$path)
    on.exit(ledgr:::ledgr_run_store_close(o))
    producer(control, o$con, f)
  })
  for (arm in c("a_owned_pin", "b_owned_no_pin", "c_owned_no_pin_no_gate", "d_owned_between_statements",
                "e_supplied_gate", "e_supplied_no_gate")) {
    reset()
    set_binding("ledgr_store_settings_pin", if (arm == "a_owned_pin") pin else function(con) invisible(TRUE))
    set_binding("ledgr_store_assert_current", if (arm %in% c("c_owned_no_pin_no_gate", "e_supplied_no_gate")) unchecked_gate else gate)
    if (arm != "d_owned_between_statements") change()
    observed <- attempt(local({
      if (startsWith(arm, "e_")) {
        ledgr:::ledgr_store_assert_current(peer)
        con <- peer
      } else {
        o <- ledgr:::ledgr_store_open(f$path)
        on.exit(ledgr:::ledgr_run_store_close(o))
        con <- o$con
      }
      if (arm == "d_owned_between_statements") change()
      producer(control, con, f)
    }))
    verdict <- if (inherits(observed, "ledgr_duckdb_setting_unsupported")) "settings_refusal" else
      if (inherits(observed, "condition")) "other_refusal" else if (identical(observed, reference)) "exact_reference" else "DEFECT_RETURNED"
    record(control, arm, "existing producer after actual owned/supplied store gate; mutation rolled back", observed, verdict)
    if (arm == "a_owned_pin" && verdict != "exact_reference") stop("protected producer defect: ", control)
    if (arm %in% c("b_owned_no_pin", "e_supplied_gate") && verdict != "settings_refusal") stop("gate did not refuse")
    if (arm %in% c("c_owned_no_pin_no_gate", "d_owned_between_statements", "e_supplied_no_gate") && verdict != "DEFECT_RETURNED") {
      record(control, arm, "control qualification", "Unprotected producer did not reproduce its defect", "NOT_A_CONTROL")
    }
  }
  # Also record the complete exported recovery entry rather than pretending
  # the isolated producer is end-to-end recovery. Proof can refuse first.
  reset(); change()
  set_binding("ledgr_store_assert_current", unchecked_gate)
  record(control, "e_supplied_no_gate_public", "ledgr_state_reconstruct",
    attempt(ledgr::ledgr_state_reconstruct("Alpha", peer)), "observed_public_entry")
  reset()
  set_binding("ledgr_store_assert_current", gate)
  if (control == "reversed order") {
    for (remove in c(FALSE, TRUE)) {
      set_binding("ledgr_snapshot_list", if (remove) unchecked_list else list_fn)
      reset()
      leaving <- function() {change(); NULL}
      obs <- attempt(ledgr::ledgr_snapshot_list(peer, status = leaving())$snapshot_id)
      record(control, paste0("f_lazy_return_check_", if (remove) "removed" else "present"),
        "ledgr_snapshot_list", obs, if (inherits(obs, "ledgr_duckdb_setting_unsupported")) "settings_refusal" else "DEFECT_RETURNED")
    }
  } else {
    set_binding("ledgr_store_settings_pin", pin)
    for (remove in c(FALSE, TRUE)) recovery_arm(control, remove)
  }
  reset()
}
for (control in c("case-distinct identity", "cross-snapshot marks", "reversed order")) run_control(control)
out <- do.call(rbind, rows)
utils::write.csv(out, file.path("dev/audit/ws133", paste0("controls_", version, ".csv")), row.names = FALSE, fileEncoding = "UTF-8")
cat("Rows", nrow(out), "\n")
