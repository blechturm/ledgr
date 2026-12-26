# Simulate a hard process exit (no unwinding, no on.exit) during a run.
# Usage: Rscript --vanilla crash.R <db_path> <mode: prep|fold>
#   prep: quit() inside a custom indicator during feature preparation
#   fold: quit() inside the strategy at a later pulse
suppressPackageStartupMessages(library(ledgr))
Sys.setenv(TZ = "UTC")
args <- commandArgs(TRUE)
db <- args[1]; mode <- args[2]
days <- as.Date("2020-01-01") + 0:14
if (!file.exists(db)) {
  p <- 10 + seq_along(days)
  bars <- data.frame(ts_utc = as.POSIXct(days, tz = "UTC"), instrument_id = "AAA",
                     open = p, high = p + 1, low = p - 1, close = p + 0.5, volume = 1000)
  s <- ledgr_snapshot_from_df(bars, db_path = db, snapshot_id = "main")
} else {
  s <- ledgr_snapshot_open(db, "main")
}
if (mode == "prep") {
  die <- ledgr_indicator("die_ind", fn = function(window) quit(save = "no", status = 7),
                         requires_bars = 2L, history_class = "bounded", required_fields = "close")
  ex <- ledgr_experiment(s, function(ctx, params) ctx$hold(), features = list(ledgr_ind_sma(3), die),
                         opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  ledgr_run(ex, run_id = "g_crash_prep")
} else {
  st <- function(ctx, params) {
    if (ctx$ts_utc >= as.POSIXct("2020-01-08", tz = "UTC")) quit(save = "no", status = 8)
    t <- ctx$flat(); t[] <- 1; t
  }
  ex <- ledgr_experiment(s, st, features = list(ledgr_ind_sma(3)),
                         opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  ledgr_run(ex, run_id = "g_crash_fold")
}
cat("not reached\n")
