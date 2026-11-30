# Pin reference values for test-fold-execution-timing.R
# (fixtures/fold-execution-timing/), sourced by tools/extract-pin-reference.R,
# which provides the verified readers, fmt() and write().

# A declared-session run (dev/lean_core/parity/loop_workloads_slice4.R,
# s4_opening_sessions): ten open sessions (09:30 to 16:00 UTC), an opening of
# 6 A at 29, A to 3 on day 4 and 9 B on day 7. Its fills (with the derived
# recording pulse), ledger events and equity curve, and the configuration's
# availability.execution_timing_version, a member of the recorded
# config_json's availability object.
w <- "s4_opening_sessions"
write(pin_gate_table(w, "run", "fills", c("event_seq", "ts_utc", "recording_pulse_ts_utc", "instrument_id", "side", "qty",
                                          "price", "fee", "realized_pnl", "action")),
      "sessions-fills.csv")
write(pin_gate_table(w, "run", "ledger_events",
                     c("event_seq", "ts_utc", "event_type", "instrument_id", "side", "qty", "price", "fee", "cash_delta",
                       "position_delta", "source")),
      "sessions-ledger-events.csv")
write(pin_gate_table(w, "run", "equity_curve", c("ts_utc", "cash", "positions_value", "equity")), "sessions-equity-curve.csv")
config <- pin_gate_table(w, "run", "runs", "config_json")$config_json
version <- regmatches(config, regexpr("\"execution_timing_version\":[^,}]*", config))
write(data.frame(field = "availability.execution_timing_version", value = sub("^[^:]*:", "", version),
                 stringsAsFactors = FALSE), "sessions-config.csv")

# The pin's recorded refusals of this topic (dev/test_cut/pin_refusals/fold-execution-timing.R,
# recorded by capture.R): class chain and message per case.
write(pin_refusals("fold-execution-timing"), "refusals.csv")
