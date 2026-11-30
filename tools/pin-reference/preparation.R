# The public feature values in witness_surface_seeded's recorded intent.
# Only pulses carrying an intent with column reads are selected. The first
# '#' group is the vector digest; fields 16/17 are fast/sma_5. No ledgr loads.
d <- pin_gate_table("witness_surface_seeded", "run", "run_diagnostics", c("ts_utc", "reason_code", "reasons"))
d <- d[!is.na(d$reason_code) & d$reason_code == "strategy_intent" & grepl("#", d$reasons, fixed = TRUE), ]
v <- strsplit(sub("#.*", "", d$reasons), ";", fixed = TRUE)
write(data.frame(ts_utc = d$ts_utc, fast = vapply(v, `[[`, "", 16L), slow = vapply(v, `[[`, "", 17L)),
      "feature-columns.csv")
write(pin_gate_table("witness_surface_seeded", "run", "fills",
  c("event_seq", "ts_utc", "instrument_id", "side", "qty", "price", "fee", "realized_pnl", "action")), "surface-fills.csv")
write(pin_gate_table("witness_surface_seeded", "run", "equity_curve", c("ts_utc", "cash", "positions_value", "equity")),
      "surface-equity.csv")
