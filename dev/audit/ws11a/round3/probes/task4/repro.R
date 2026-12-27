# Minimal reproduction of the Task 4 evidence findings. Public API only.
# Each line printed is "<finding>: <observed value>".
# Historical (Cut 58): calls the focused readers Cut 58 retired; run it on a
# build at or before d22beb29.
suppressPackageStartupMessages(library(ledgr))
D <- as.Date("2025-01-06") + 0:3
facts <- ledgr_facts(ledgr_facts_sessions(data.frame(session_date = D, status = "open",
  session_open = "14:30:00", session_close = "21:00:00"), venue_id = "XTST", knowledge = "assume_effective"))
bars <- function(id, days, px = 12) data.frame(ts_utc = as.POSIXct(paste(days, "21:00:00"), tz = "UTC"),
  instrument_id = id, open = px, high = px, low = px, close = px, volume = 1000)
rotate <- function(ctx, params) {
  if (as.Date(ctx$ts_utc) != as.Date("2025-01-06")) return(ctx$hold())
  t <- ctx$flat(); t[["BBB"]] <- 9; t
}
weights <- function(ctx, params) {
  if (as.Date(ctx$ts_utc) != as.Date("2025-01-06")) return(ctx$hold())
  ledgr_target_rebalance(ctx, weights = c(AAA = 0, BBB = 0.9), index_leavers = "sell")
}
run <- function(id, b, strategy = rotate, risk = ledgr_risk_none()) {
  s <- ledgr_snapshot_from_df(b, snapshot_id = id, facts = facts, price_basis = "split_adjusted")
  ex <- ledgr_experiment(s, strategy, opening = ledgr_opening(1, positions = c(AAA = 10), cost_basis = c(AAA = 12)),
    cost_model = ledgr_cost_zero(), risk_chain = risk, valuation_policy = ledgr_valuation_stale())
  list(s = s, bt = ledgr_run(ex, params = list(), run_id = id))
}

# F1: the AAA sale has no bar at the execution open; the dependent BBB purchase
# is labelled insufficient_cash and increments the primary refusal count.
r <- run("sale_blocked", rbind(bars("AAA", D[c(1, 3, 4)]), bars("BBB", D)))
w <- ledgr_run_explain(r$bt, "BBB")[1, ]
cat("F1 BBB execution_reason:", w$execution_reason, "| reasons:", w$execution_reasons, "\n")
cat("F1 insufficient_cash_count:", ledgr_run_completion(r$bt)$insufficient_cash_count, "\n")
cat("F1 AAA execution_reason:", ledgr_run_explain(r$bt, "AAA")$execution_reason[1], "\n")
# F4: the documented join reaches only reconciliation marker rows.
dg <- ledgr_results(r$bt, "diagnostics"); rc <- ledgr_results(r$bt, "reconciliation")
ex <- dg[dg$stage == "execution", setdiff(names(dg), c("detail", "feature_identity"))]
cat("F4 execution rows matched by run_id+diagnostic_seq:", nrow(merge(ex, rc, by = c("run_id", "diagnostic_seq"))), "\n")
close(r$bt); ledgr_snapshot_close(r$s)

# F2: BBB has no close at the decision; the recorded decision reason is
# sizing_unavailable but the explanation reports no_action / no_target_change.
r <- run("sizing_missing", rbind(bars("AAA", D), bars("BBB", D[2:4])), strategy = weights)
dg <- ledgr_results(r$bt, "diagnostics")
cat("F2 diagnostics BBB decision reason_code:", dg$reason_code[dg$stage == "decision" & dg$instrument_id == "BBB"][1], "\n")
w <- ledgr_run_explain(r$bt, "BBB")[1, ]
cat("F2 explain:", w$execution_outcome, "/", w$execution_reason, "| mark_source:", w$mark_source, "\n")
close(r$bt); ledgr_snapshot_close(r$s)

# F3: ledgr_risk_max_weight() returns a fractional quantity that fills, while
# summary(bt) discloses whole-unit quantity steps; no risk-stage reason row.
r <- run("risk", rbind(bars("AAA", D), bars("BBB", D)), risk = ledgr_risk_max_weight(0.5))
f <- ledgr_results(r$bt, "fills")
cat("F3 BBB fill qty:", format(f$qty[f$instrument_id == "BBB"], digits = 10), "\n")
cat("F3 summary quantity line:", grep("Quantity steps", capture.output(summary(r$bt)), value = TRUE), "\n")
dg <- ledgr_results(r$bt, "diagnostics")
cat("F3 risk-stage rows:", sum(dg$stage == "risk"), "\n")
close(r$bt); ledgr_snapshot_close(r$s)
