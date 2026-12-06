# R1 module outcomes from cut18_witness.R, read through the verified reader.
# Only the value, or refusal class and message, is selected; calls are excluded.
cases <- c("max_weight_binding", "max_weight_nonbinding", "max_weight_bits",
  "max_weight_negative_reducing_short", "max_weight_equity_zero", "long_only_clips",
  "order_long_only_first_bad_price", "order_max_weight_first_bad_price",
  "max_weight_equity_negative", "max_weight_equity_na", "max_weight_price_zero_on_target",
  "max_weight_price_na_on_zero_target", "short_refused_after_risk")
write(do.call(rbind, lapply(cases, function(id) {
  r <- pin_cut18_case(paste0("R1|", id))
  data.frame(case = id, value = if (is.null(r$error)) paste(deparse(r$value,
    control = c("keepNA", "keepInteger", "showAttributes", "digits17")), collapse = "\n") else NA_character_,
    class = if (is.null(r$error)) NA_character_ else r$error$class[[1L]],
    message = if (is.null(r$error)) NA_character_ else r$error$fields$message)
})), "risk-cases.csv")

# The existing costed run also exercises a binding max-weight step in the fold.
d <- pin_gate_table("s2_sizing_combo", "run", "run_diagnostics",
  c("diagnostic_seq", "ts_utc", "instrument_id", "stage", "target_before_risk", "target_after_risk", "position_before"))
write(d[d$stage == "decision", ], "risk-decisions.csv")
# The entry population is the first strategy read after the opening. The
# wrapped one-instrument, three-pulse workload refuses four captured rows.
write(pin_gate_table("s4_life_capacity_p1", "sweep", "prefix_reads", c("ts_utc", "events"))[1L, ], "retaining-entry.csv")
write(pin_gate_table("s4_wrap_plan_p1", "sweep", "sweep", c("error_class", "error_msg")), "retaining-refusal.csv")
# At its room (three incoming rows) the same workload captures them and reaches its strategy.
write(pin_gate_table("s4_wrap_plan_p1_eq", "sweep", "sweep", c("error_class", "error_msg")), "retaining-at-room.csv")
# The pin's recorded refusals (dev/test_cut/pin_refusals/risk.R, recorded by
# dev/test_cut/pin_refusals/capture.R): class chain and message per case.
write(pin_refusals("risk"), "refusals.csv")
