# Pin reference values for test-fold-finalisation.R (fixtures/finalisation/),
# sourced by tools/extract-pin-reference.R, which provides the verified
# readers, fmt() and write().

# 1. Terminal outcomes, valuation stops and freezes, and the restart routes:
# gate workloads of dev/lean_core/parity/loop_workloads_slice3.R, _slice4.R
# and _slice5.R as the pin recorded them, A0 canonical text. Paths: "run" (the
# workload's run, or the second invocation of a restart workload) and
# "attempt1" (a restart workload's first invocation).
fin_runs <- list(
  s4_terminal_choices = "run", s4_terminal = "run", s4_blocked_group = "run", s4_terminal_unlabeled = "run",
  s4_terminal_no_mark = "run", s4_terminal_refuse = "run", s4_cash_acquisition = "run", s4_blocked_scheduled = "run",
  s4_frozen_writeoff = "run", s4_frozen_lastmark = "run", s4_frozen_refuse = "run", s3_freeze_exit = "run", s3_frozen_liquidate = "run",
  s3_sizing_liquidate_frozen = "run", s3_sizing_unpriced = "run", s3_frozen_increase = "run",
  s3_stop_refuse = "run", s3_mixed_transition = "run", s5_restart_opening = c("attempt1", "run"),
  s5_reopen_incomplete = c("attempt1", "run")
)
# Diagnostics: every row but the routine ones, whose content the ledger and
# equity carry: the affordability reconciliation and a clean decision (reason
# decision_recorded on a current close of age 0); all rows of the
# terminal-choices run, whose decision rows show each pulse's position before
# its strategy decision.
routine <- function(d) {
  d$reason_code %in% "affordability_reconciled" |
  (d$reason_code %in% "decision_recorded" & d$mark_source %in% "current_close" & d$mark_age %in% "0")
}
fin_tables <- list(
  ledger = list(table = "ledger_events", file = "ledger.csv"),
  equity = list(table = "equity_curve", file = "equity.csv"),
  completion = list(table = "run_completion", file = "completion.csv"),
  diagnostics = list(table = "run_diagnostics", file = "diagnostics.csv"),
  runs = list(table = "runs", file = "runs.csv", columns = c("run_id", "status", "error_msg")),
  telemetry = list(table = "run_telemetry", file = "telemetry.csv",
                   columns = c("run_id", "status", "pulse_count", "decision_pulse_count", "scheduled_skip_count")),
  conditions = list(table = "run_conditions", file = "conditions.csv", columns = c("run_id", "kind", "class", "message"))
)
for (t in fin_tables) {
  write(do.call(rbind, unlist(lapply(names(fin_runs), function(w) {
    lapply(fin_runs[[w]], function(p) {
    d <- pin_gate_table(w, p, t$table, t$columns)
    if (identical(t$table, "run_diagnostics") && !identical(w, "s4_terminal_choices")) d <- d[!routine(d), ]
    if (nrow(d) == 0L) return(NULL)
    data.frame(workload = w, path = p, d, stringsAsFactors = FALSE, check.names = FALSE)
  })
  }), recursive = FALSE)), t$file)
}

# 2. The zero-pulse fold: gate workload witness_zero_pulses (loop_workloads.R),
# the fold called on its own validated execution spec with no pulses, on the
# fold's state axis and on a reordered one: each returned field's rlang hash,
# the handler's diagnostic count and whether it holds completion evidence.
write(do.call(rbind, lapply(c("aligned", "reordered"), function(case) {
  data.frame(case = case, pin_gate_table("witness_zero_pulses", "run", paste0("zero_pulses_", case)), stringsAsFactors = FALSE)
})), "zero-pulses.csv")

# 3. Refusals whose literal message neither contracts.md nor a gate record
# carries: the pin's own conditions, recorded by dev/test_cut/pin_refusals/
# capture.R from the cases in dev/test_cut/pin_refusals/finalisation.R.
write(pin_refusals("finalisation"), "refusals.csv")

# 4. The lifetime-only capture budget: gate workloads s4_life_capacity_p1_run
# (budget 2) and s4_life_capacity_p1_ok_run (budget 3, the adjacent control)
# of loop_workloads_slice4.R, each a one-candidate sweep with no
# corporate-action plan: the candidate row's status, error class and message.
write(do.call(rbind, lapply(c("s4_life_capacity_p1_run", "s4_life_capacity_p1_ok_run"), function(w) {
  data.frame(workload = w, pin_gate_table(w, "sweep", "sweep", c("candidate_id", "status", "error_class", "error_msg")),
             stringsAsFactors = FALSE)
})), "life-capacity.csv")
