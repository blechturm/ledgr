source("dev/audit/m1/common.R")
ordinary <- "--ordinary" %in% commandArgs(TRUE)
if (ordinary) {
  s <- ledgr_snapshot_from_df(constant_bars(list(A = rep(50.01,3), B = rep(150.01,3))))
  ex <- ledgr_experiment(s, function(ctx,params) c(A=0,B=1000000),
    opening = ledgr_opening(cash=99999949.99,positions=c(A=1000001),cost_basis=c(A=50.01)),
    cost_model = ledgr_cost_zero())
} else {
  s <- ledgr_snapshot_from_df(constant_bars(list(A = rep(1,3), B = rep(1e16 - 2,3))))
  ex <- ledgr_experiment(s, function(ctx,params) c(A=0,B=1),
    opening = ledgr_opening(cash=1e16,positions=c(A=1),cost_basis=c(A=1)),cost_model = ledgr_cost_zero())
}
attempt <- function() ledgr_run(ex, run_id = "p3")
bt <- attempt()
base <- ledgr_run_completion(bt)
stopifnot(base$completion_status == "INCOMPLETE", base$stop_reason == "affordability_reconciliation_failed")
print(base)
d <- as.data.frame(ledgr_results(bt,"diagnostics"))
print(d$detail[d$outcome == "stopped"])
print(ledgr_results(bt,"equity"))
close(bt)
ledgr_snapshot_close(s)
s <- ledgr_snapshot_open(s$db_path,verify=TRUE)
ok <- TRUE
for (f in list(attempt, function() ledgr_run_open(s,"p3"))) {
  b <- tryCatch(f(),error = identity)
  if (inherits(b,"error")) {
    ok <- FALSE
    cat(class(b),conditionMessage(b),"\n")
  } else {
    stopifnot(identical(base,ledgr_run_completion(b)))
    cat("Matched live completion\n")
    close(b)
  }
}
print(ledgr_run_info(s,"p3")$status)
ledgr_snapshot_close(s)
if ("--require-reopen" %in% commandArgs(TRUE)) stopifnot(ok)
