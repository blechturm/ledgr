# Bidirectional and join probes plus width-80 displays. Reopens stores written by cases.R.
# Historical (Cut 58): calls the focused readers Cut 58 retired; run it on a
# build at or before d22beb29.
suppressPackageStartupMessages(library(ledgr))
root <- "<scratch>/task4"
u <- function(x) as.POSIXct(x, tz = "UTC")
try_show <- function(label, expr) {
  cat("\n---", label, "---\n")
  tryCatch(print(expr), error = function(e) cat("ERROR <", class(e)[1], ">", conditionMessage(e), "\n"))
}
open_case <- function(name) {
  s <- ledgr_snapshot_open(file.path(root, "stores", paste0(name, ".duckdb")), name)
  list(s = s, bt = ledgr_run_open(s, name))
}

sink(file.path(root, "out", "extra.txt"))
options(width = 200, tibble.width = Inf)
for (name in c("c05_gap", "c07_sale_blocked", "c11_incomplete", "c11b_stop_before_decision", "c10_final")) {
  cat("\n################", name, "\n")
  r <- open_case(name); bt <- r$bt
  t_exec <- u("2025-01-07 14:30:00")
  try_show("explain BBB at the execution time (not a decision time)", as.data.frame(ledgr_run_explain(bt, "BBB", t_exec))[, c("ts_utc", "execution_ts_utc", "execution_outcome", "execution_reason")])
  try_show("explain BBB with a civil date string '2025-01-06'", as.data.frame(ledgr_run_explain(bt, "BBB", "2025-01-06"))[, c("ts_utc", "execution_outcome", "execution_reason")])
  try_show("explain BBB at the D3 decision 2025-01-08 21:00", as.data.frame(ledgr_run_explain(bt, "BBB", u("2025-01-08 21:00:00")))[, c("ts_utc", "execution_outcome", "execution_reason", "completion_status")])
  try_show("explain unknown instrument ZZZ", ledgr_run_explain(bt, "ZZZ"))
  # Reverse: both legs at one attempt time, via explain per instrument.
  both <- do.call(rbind, lapply(c("AAA", "BBB"), function(id) as.data.frame(ledgr_run_explain(bt, id))))
  at <- both$execution_ts_utc
  try_show("reverse via explain, both legs, attempts at D2 open", both[!is.na(at) & at == t_exec,
    c("instrument_id", "ts_utc", "execution_ts_utc", "quantity", "target_after_risk", "execution_outcome", "execution_reason", "resulting_position")])
  dg <- as.data.frame(ledgr_results(bt, "diagnostics"))[, c("run_id", "diagnostic_seq", "instrument_id", "stage", "outcome", "reason_code", "reasons", "target", "quantity", "price", "decision_ts_utc", "execution_ts_utc", "event_seq")]
  rc <- as.data.frame(ledgr_results(bt, "reconciliation"))
  ex <- dg[dg$stage == "execution", ]
  try_show("diagnostics execution rows (both legs) at D2 open", ex[!is.na(ex$execution_ts_utc) & ex$execution_ts_utc == t_exec, ])
  try_show("documented join diagnostics x reconciliation by run_id+diagnostic_seq: execution rows that match", nrow(merge(ex, rc, by = c("run_id", "diagnostic_seq"))))
  try_show("join execution rows to reconciliation by run_id + decision_ts_utc == reconciliation ts_utc",
    merge(ex, rc[, c("run_id", "ts_utc", "cash_before", "virtual_final_cash", "intended_gross_exposure", "actual_gross_exposure")],
          by.x = c("run_id", "decision_ts_utc"), by.y = c("run_id", "ts_utc"))[, c("instrument_id", "reason_code", "target", "price", "cash_before", "virtual_final_cash", "intended_gross_exposure", "actual_gross_exposure")])
  fl <- as.data.frame(ledgr_results(bt, "fills"))
  if (nrow(fl)) try_show("fill -> decision via event_seq", merge(fl[, c("event_seq", "ts_utc", "instrument_id", "side", "qty")], ex[, c("event_seq", "decision_ts_utc")], by = "event_seq"))
  close(bt); ledgr_snapshot_close(r$s)
}
sink()

# Width-80 displays for cases 5, 7 and 11.
disp <- file.path(root, "displays.txt"); unlink(disp)
options(width = 80, tibble.width = NULL)
for (name in c("c05_gap", "c07_sale_blocked", "c11_incomplete")) {
  r <- open_case(name); bt <- r$bt
  why <- ledgr_run_explain(bt, "BBB")
  out <- c(sprintf("################ %s ################", name),
    "> print(bt)", capture.output(print(bt)),
    "> summary(bt)", capture.output(summary(bt)),
    "> ledgr_run_explain(bt, \"BBB\")", capture.output(print(why)),
    "> ledgr_run_explain(bt, \"AAA\")", capture.output(print(ledgr_run_explain(bt, "AAA"))),
    "> ledgr_run_completion(bt)", capture.output(print(ledgr_run_completion(bt))), "")
  cat(out, file = disp, sep = "\n", append = TRUE)
  close(bt); ledgr_snapshot_close(r$s)
}
