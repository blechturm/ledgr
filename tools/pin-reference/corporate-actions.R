# Pin reference values for test-fold-corporate-actions.R
# (fixtures/corporate-actions/), sourced by tools/extract-pin-reference.R,
# which provides the verified readers, fmt() and write().

# 1. Dividends, acquisitions, spin-offs, refusals and the carried opening:
# gate workloads of dev/lean_core/parity/loop_workloads_slice4.R as the pin
# recorded them (path "run"), A0 canonical text. Diagnostics keep every row
# but the routine ones, whose content the ledger and equity carry: the
# affordability reconciliation and a clean decision (reason decision_recorded
# on a current close of age 0).
ca_runs <- c("s4_dividend_mixed", "s4_dividend", "s4_dividend_bought", "s4_dividend_sessions", "s4_dividend_skip",
             "s4_dividend_next_open", "s4_dividend_late", "s4_dividend_unheld", "s4_bound_dispose", "s4_acq_held",
             "s4_acq_unheld", "s4_acq_fills", "s4_cash_refused", "s4_quantity_refused", "s4_cash_quantity_refused",
             "s4_quantity_reported", "s4_carried", "s4_clock_missing", "s4_entitlement_missing", "s4_cash_overflow")
ca_routine <- function(d) {
  d$reason_code %in% "affordability_reconciled" |
  (d$reason_code %in% "decision_recorded" & d$mark_source %in% "current_close" & d$mark_age %in% "0")
}
ca_tables <- list(
  list(table = "ledger_events", file = "ledger.csv"),
  list(table = "equity_curve", file = "equity.csv"),
  list(table = "run_completion", file = "completion.csv"),
  list(table = "run_diagnostics", file = "diagnostics.csv"),
  list(table = "runs", file = "runs.csv", columns = c("run_id", "status", "error_msg")),
  list(table = "run_telemetry", file = "telemetry.csv",
       columns = c("run_id", "status", "pulse_count", "decision_pulse_count", "scheduled_skip_count")),
  list(table = "run_conditions", file = "conditions.csv", columns = c("run_id", "kind", "class", "message"))
)
for (t in ca_tables) {
  write(do.call(rbind, lapply(ca_runs, function(w) {
    d <- pin_gate_table(w, "run", t$table, t$columns)
    if (identical(t$table, "run_diagnostics")) d <- d[!ca_routine(d), ]
    if (nrow(d) == 0L) return(NULL)
    data.frame(workload = w, d, stringsAsFactors = FALSE, check.names = FALSE)
  })), t$file)
}

# 2. Refusals whose literal message neither contracts.md nor a gate record
# carries: the pin's own conditions, recorded by dev/test_cut/pin_refusals/
# capture.R from the cases in dev/test_cut/pin_refusals/corporate-actions.R.
# (The compiled selector's event-kind refusal is read from fold-entry's
# compiled-refusals.csv, its one extraction.)
write(pin_refusals("corporate-actions"), "refusals.csv")
