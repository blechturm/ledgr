# Pulse-frozen reads from the pin, including the unforced columns of contexts
# retained at pulses 1/4. Every selected record is verified by the core reader.
d <- pin_gate_table("witness_retained_context", "run", "run_diagnostics", c("ts_utc", "reason_code", "reasons"))
write(d[!is.na(d$reason_code) & d$reason_code == "strategy_intent", c("ts_utc", "reasons")], "retained-reads.csv")
write(pin_gate_table("witness_retained_context", "run", "fills",
  c("event_seq", "ts_utc", "instrument_id", "side", "qty", "price", "fee", "realized_pnl", "action")), "retained-fills.csv")
write(pin_gate_table("witness_retained_context", "run", "equity_curve", c("ts_utc", "cash", "positions_value", "equity")),
      "retained-equity.csv")
# These complete tiny diagnostic streams carry implicit holds after P1
# non-fill changes, across two move-buffer growths and at both publish bounds.
for (workload in c("s4_moves_growth", "s4_acq_fills")) {
  write(pin_gate_table(workload, "run", "run_diagnostics",
    c("diagnostic_seq", "ts_utc", "instrument_id", "stage", "outcome", "reason_code", "target_before_risk",
      "target_after_risk", "position_before", "position_after", "quantity", "event_seq")), paste0(workload, "-diagnostics.csv"))
  write(pin_gate_table(workload, "run", "ledger_events",
    c("event_seq", "ts_utc", "event_type", "instrument_id", "side", "qty", "price", "fee", "cash_delta", "position_delta")),
    paste0(workload, "-ledger.csv"))
}
refusal <- pin_cut18_case("R3|helper_axis_invalid")$error
write(data.frame(class = paste(refusal$class, collapse = "/"), message = refusal$fields$message), "duplicate-axis-refusal.csv")
write(pin_refusals("context"), "refusals.csv")
