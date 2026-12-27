# Add the remaining routes to the probe store (public API only).
# Usage: Rscript --vanilla make2.R <db_path>
suppressPackageStartupMessages(library(ledgr))
Sys.setenv(TZ = "UTC")
db <- commandArgs(TRUE)[1]
s <- ledgr_snapshot_open(db, "main")
s2 <- ledgr_snapshot_open(db, "sess")
try_run <- function(case, expr) {
  res <- tryCatch({ bt <- force(expr); if (inherits(bt, "ledgr_backtest")) close(bt); "returned" },
                  error = function(e) paste0("ERROR [", class(e)[1], "] ", conditionMessage(e)))
  cat(sprintf("%-22s %s\n", case, substr(res, 1, 300)))
}
hold <- function(ctx, params) ctx$hold()
# f2/f3: schedule with no decision pulse, no opening position. Features are
# computed before the schedule check and before the attempt transaction.
for (wf in c(TRUE, FALSE)) {
  id <- if (wf) "f2_failed_sched_feat" else "f3_failed_sched_nofeat"
  ex <- tryCatch(ledgr_experiment(s2, hold, universe = "AAA",
    features = if (wf) list(ledgr_ind_sma(2)) else list(),
    schedule = ledgr_schedule_dates(as.Date("2021-06-01")),
    opening = ledgr_opening(100), cost_model = ledgr_cost_zero()), error = identity)
  if (inherits(ex, "error")) { cat(id, "experiment error:", conditionMessage(ex), "\n"); next }
  try_run(id, ledgr_run(ex, run_id = id))
}
# h2: walk-forward test runs with features
custom <- ledgr_indicator("hl_range_2", fn = function(window) mean(window$high - window$low),
                          requires_bars = 2L, history_class = "bounded",
                          required_fields = c("high", "low"), params = list(note = "user"))
qty <- function(ctx, params) { t <- ctx$flat(); t["AAA"] <- params$qty; t }
expq <- ledgr_experiment(s, qty, features = list(ledgr_ind_sma(3), custom),
  opening = ledgr_opening(10000), cost_model = ledgr_cost_zero())
folds <- ledgr_folds_rolling("2020-01-01", "2020-01-15", train_window = "5 days", test_window = "4 days")
wfr <- tryCatch(ledgr_walk_forward(expq, ledgr_strategy_grid(qty = c(1, 2)), folds,
  ledgr_rule_argmax("annualized_return")), error = identity)
if (inherits(wfr, "error")) cat("walk-forward error:", conditionMessage(wfr), "\n") else {
  for (x in wfr$test_runs) try(close(x), silent = TRUE)
  cat("walk-forward test runs:", paste(vapply(wfr$test_runs, function(x) x$run_id, ""), collapse = ", "), "\n")
}
print(as.data.frame(ledgr_run_list(s))[, c("run_id", "status")])
print(as.data.frame(ledgr_run_list(s2))[, c("run_id", "status")])
ledgr_snapshot_close(s2)
ledgr_snapshot_close(s)
cat("done\n")
