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
    record(control, "f_lazy_check_present", "ledgr_state_reconstruct", "run_id is forced before its gate; no lazy argument after the gate", "UNREACHABLE_ARM")
    record(control, "f_lazy_check_removed", "ledgr_state_reconstruct", "recovery pre-commit check deferred; no such check to remove at this commit", "UNREACHABLE_ARM")
  }
  reset()
}
for (control in c("case-distinct identity", "cross-snapshot marks", "reversed order")) run_control(control)
out <- do.call(rbind, rows)
utils::write.csv(out, file.path("dev/audit/ws133", paste0("controls_", version, ".csv")), row.names = FALSE, fileEncoding = "UTF-8")
cat("Rows", nrow(out), "\n")
