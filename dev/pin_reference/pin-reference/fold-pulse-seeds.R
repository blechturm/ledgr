# Pin reference values for test-fold-pulse-seeds.R (fixtures/fold-pulse-seeds/),
# sourced by tools/extract-pin-reference.R, which provides the verified
# readers, fmt() and write().

# The surface witnesses (dev/lean_core/parity/loop_workloads.R,
# witness_surface_seeded and witness_surface_unseeded): the same strategy and
# 14-bar snapshot, seed 5 and unseeded. The strategy writes the pulse seed and
# its first draw into the intent reason of every pulse whose number is 2 or 3
# modulo 6; its second draw sets C's target, so the fills carry every pulse's
# draw.
for (case in c("seeded", "unseeded")) {
  w <- paste0("witness_surface_", case)
  d <- pin_gate_table(w, "run", "run_diagnostics", c("ts_utc", "reason_code", "reasons"))
  d <- d[d$reason_code == "strategy_intent", c("ts_utc", "reasons")]
  rownames(d) <- NULL
  write(d, sprintf("surface-%s-intents.csv", case))
  write(pin_gate_table(w, "run", "fills",
                       c("event_seq", "ts_utc", "instrument_id", "side", "qty", "price", "fee", "realized_pnl", "action")),
        sprintf("surface-%s-fills.csv", case))
  write(pin_gate_table(w, "run", "equity_curve", c("ts_utc", "cash", "positions_value", "equity")),
        sprintf("surface-%s-equity.csv", case))
  write(pin_gate_table(w, "run", "rng_after"), sprintf("surface-%s-rng-after.csv", case))
  # The run configuration's pulse-seed fields: engine.pulse_seed_rule (absent
  # in an unseeded configuration) and engine.seed, as members of the recorded
  # config_json's engine object.
  config <- pin_gate_table(w, "run", "runs", "config_json")$config_json
  engine <- regmatches(config, regexpr("\"engine\":[{][^}]*[}]", config))
  member <- function(key) {
    hit <- regmatches(engine, regexpr(sprintf("\"%s\":[^,}]*", key), engine))
    if (length(hit)) sub("^[^:]*:", "", hit) else "<absent>"
  }
  write(data.frame(field = c("engine.pulse_seed_rule", "engine.seed"), value = c(member("pulse_seed_rule"), member("seed")),
                   stringsAsFactors = FALSE), sprintf("surface-%s-config.csv", case))
}

# A fresh rerun of a failed seeded attempt (dev/lean_core/parity/
# loop_workloads_slice5.R, s5_restart_plain): seed 21; the first attempt's
# strategy fails on day 5, after a seeded draw on day 3 set C's target; the
# second invocation, under the same run ID, completes. The first attempt's
# status, the rerun's status, fills and equity curve.
first <- pin_gate_table("s5_restart_plain", "attempt1", "runs", c("status"))
second <- pin_gate_table("s5_restart_plain", "run", "runs", c("status"))
write(data.frame(attempt = c("first", "rerun"), status = c(first$status, second$status), stringsAsFactors = FALSE),
      "restart-status.csv")
write(pin_gate_table("s5_restart_plain", "run", "fills",
                     c("event_seq", "ts_utc", "instrument_id", "side", "qty", "price", "fee", "realized_pnl", "action")),
      "restart-fills.csv")
write(pin_gate_table("s5_restart_plain", "run", "equity_curve", c("ts_utc", "cash", "positions_value", "equity")),
      "restart-equity-curve.csv")

# The pin's recorded refusals of this topic (dev/test_cut/pin_refusals/fold-pulse-seeds.R,
# recorded by capture.R): class chain and message per case.
write(pin_refusals("fold-pulse-seeds"), "refusals.csv")
