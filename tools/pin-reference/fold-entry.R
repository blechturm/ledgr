# Pin reference values for test-fold-entry.R (fixtures/fold-entry/), sourced
# by tools/extract-pin-reference.R, which provides the verified readers,
# fmt() and write().

# 1. The spot_fifo selector's refusals (dev/lean_core/parity/
# loop_workloads_slice5.R): the native routine missing at fold entry
# (s5_compiled_missing_native) and a corporate-action plan's CASHFLOW kind
# (s5_compiled_event_kinds), each as the sweep's FAILED candidate row and as
# the condition escaping with stop_on_error; a committed durable run under
# the selector (s5_compiled_durable), refused at entry with no run row.
rows <- list()
for (w in c("s5_compiled_missing_native", "s5_compiled_event_kinds")) {
  s <- pin_gate_table(w, "sweep_row", "sweep", c("candidate_id", "status", "error_class", "error_msg"))
  e <- pin_gate_table(w, "escaped_escape", "condition")
  rows[[length(rows) + 1L]] <- data.frame(workload = w, form = "candidate_row", status = s$status, class = s$error_class,
                                          message = s$error_msg, stringsAsFactors = FALSE)
  rows[[length(rows) + 1L]] <- data.frame(workload = w, form = "stop_on_error", status = NA_character_, class = e$class,
                                          message = e$message, stringsAsFactors = FALSE)
}
d <- pin_gate_table("s5_compiled_durable", "entry", "condition")
runs <- pin_gate_table("s5_compiled_durable", "entry", "runs")
rows[[length(rows) + 1L]] <- data.frame(workload = "s5_compiled_durable", form = "ledgr_run", status = sprintf("%d run rows", nrow(runs)),
                                        class = d$class, message = d$message, stringsAsFactors = FALSE)
write(do.call(rbind, rows), "compiled-refusals.csv")

# 2. A fold with no pulses (loop_workloads.R, witness_zero_pulses): the
# validated execution spec of a run on the 14-bar witness snapshot, its
# pulses removed, entered on the run's own state axis and on a reversed one;
# per returned field (telemetry aside) its rlang::hash(), the handler's
# diagnostic count and whether its completion is NULL.
for (case in c("aligned", "reordered")) {
  write(pin_gate_table("witness_zero_pulses", "run", paste0("zero_pulses_", case)), sprintf("zero-pulses-%s.csv", case))
}

# 3. An opening book (loop_workloads_slice4.R, s4_opening): positions A = 10
# at 28 and B = 5 at 47 with 10,000 cash, added to, partly sold and
# liquidated through the opening lots; the run's fills, ledger events and
# equity curve.
write(pin_gate_table("s4_opening", "run", "fills",
                     c("event_seq", "ts_utc", "instrument_id", "side", "qty", "price", "fee", "realized_pnl", "action")),
      "opening-fills.csv")
write(pin_gate_table("s4_opening", "run", "ledger_events",
                     c("event_seq", "ts_utc", "event_type", "instrument_id", "side", "qty", "price", "fee", "cash_delta",
                       "position_delta", "source")),
      "opening-ledger-events.csv")
write(pin_gate_table("s4_opening", "run", "equity_curve", c("ts_utc", "cash", "positions_value", "equity")),
      "opening-equity-curve.csv")

# The pin's recorded refusals of this topic (dev/test_cut/pin_refusals/fold-entry.R,
# recorded by capture.R): class chain and message per case.
write(pin_refusals("fold-entry"), "refusals.csv")
