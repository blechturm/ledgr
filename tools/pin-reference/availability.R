# Availability selections from the verified pin readers supplied by
# tools/extract-pin-reference.R. No ledgr code runs here.
columns <- list(
  fills = c("event_seq", "ts_utc", "instrument_id", "side", "qty", "price", "fee", "realized_pnl", "action"),
  ledger_events = c("event_seq", "ts_utc", "event_type", "instrument_id", "side", "qty", "price", "fee", "cash_delta", "position_delta"),
  equity_curve = c("ts_utc", "cash", "positions_value", "equity"),
  run_diagnostics = c("diagnostic_seq", "ts_utc", "instrument_id", "stage", "outcome", "reason_code", "reasons",
    "target", "quantity", "price", "mark_source", "mark_age", "decision_ts_utc", "execution_ts_utc", "event_seq",
    "target_before_risk", "target_after_risk", "position_before", "position_after", "detail_json"),
  run_completion = c("intended_start_utc", "intended_end_utc", "achieved_start_utc", "achieved_end_utc",
    "intended_terminal_status", "stop_reason", "affected_exposure", "affected_exposure_ts_utc", "affected_exposure_basis",
    "last_fully_valued_ts_utc", "last_executed_ts_utc", "complete_performance"))
for (workload in c("s4_state_context", "s4_halt", "s4_membership", "s4_stale_facts", "s3_stop_refuse",
                   "s3_stale_reduction", "s3_risk_mark_never", "tight_cash")) {
  for (table in if (workload == "tight_cash") setdiff(names(columns), "run_completion") else names(columns)) {
    write(pin_gate_table(workload, "run", table, columns[[table]]), paste0(workload, "-", table, ".csv"))
  }
}
# The condition record already contains the complete class vector, literal
# message, parent and unwind ordering. Keep its seven rows, including RNG.
write(pin_gate_table("witness_error_cleanup", "run", "error_boundary"), "cleanup-condition.csv")
write(pin_gate_table("s4_nonmember_increase", "run", "condition"), "nonmember-condition.csv")
write(pin_gate_table("s4_restricted_target", "run", "condition"), "restricted-condition.csv")
short <- pin_cut18_case("R1|short_refused_after_risk")$error
write(data.frame(class = paste(short$class, collapse = "/"), message = short$fields$message,
  reason = short$fields$reason, instrument_ids = paste(short$fields$instrument_ids, collapse = ",")), "short-condition.csv")

# The module cases carry inputs explicitly from cut18_witness.R's W4
# calls. The expected booleans and final cash come only from the record.
axis <- c("ZETA", "alpha", "Beta", "B10", "B9", "caf\u00e9", "CAFE", "a")
cases <- list(
  mixed_generators = list(c(1L, 3L, 5L, 6L), c(500, -300, 200, -900), rep(FALSE, 4), c(TRUE, FALSE, TRUE, FALSE), 400),
  insufficient_cash = list(c(2L, 4L, 7L), c(-300, -200, -150), rep(FALSE, 3), rep(FALSE, 3), 400),
  blocked_generator = list(c(8L, 2L, 6L), c(300, -500, -100), c(TRUE, FALSE, FALSE), c(TRUE, FALSE, FALSE), 200),
  all_generators = list(c(6L, 1L, 4L), c(10, 20, 30), rep(FALSE, 3), rep(TRUE, 3), 0),
  no_generators = list(8:1, -(1:8) * 10, rep(FALSE, 8), rep(FALSE, 8), 250),
  tolerance_edge = list(c(3L, 5L), c(-100, -1e-9), c(FALSE, FALSE), c(FALSE, FALSE), 100),
  one_candidate = list(7L, -50, FALSE, FALSE, 10))
write(do.call(rbind, lapply(names(cases), function(name) {
  a <- cases[[name]]
  out <- pin_cut18_case(paste0("W4|", name))$value
  data.frame(case = name, row = seq_along(a[[1L]]), instrument_id = axis[a[[1L]]], pos = a[[1L]],
    cash_delta = fmt(a[[2L]]), blocked = a[[3L]], generator = a[[4L]], cash = fmt(a[[5L]]),
    accepted = out$accepted, insufficient = out$insufficient, final_cash = fmt(out$final_cash))
})), "affordability.csv")
