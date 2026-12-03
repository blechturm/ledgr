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
                   "s3_stale_reduction", "s3_risk_mark_never")) {
  # s3_stop_refuse's ledger, equity and completion are finalisation's (one extraction).
  for (table in if (workload == "s3_stop_refuse") c("fills", "run_diagnostics") else names(columns)) {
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
write(pin_refusals("availability"), "refusals.csv")
