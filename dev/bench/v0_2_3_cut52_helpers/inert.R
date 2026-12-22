# Rscript --vanilla inert.R on each installed arm. Disposable store only.
library(ledgr)
px <- as.numeric(10:18)
bars <- data.frame(instrument_id = "AAA", ts_utc = ledgr_utc("2020-01-01 16:00:00") + 86400 * 0:8,
                   open = px, high = px, low = px, close = px, volume = 10000)
s <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
marker <- tempfile()
# The marker path is in the executable itself. Any invocation, even with
# missing arguments, leaves a file. No mutation of provenance or economics.
fn <- eval(substitute(function(ctx, params) {
  file.create(PATH)
  c(AAA = 1)
}, list(PATH = marker)))
ex <- ledgr_experiment(s, fn, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
stopifnot(!file.exists(marker))
close(ledgr_run(ex, run_id = "stored"))
stopifnot(file.exists(marker), file.remove(marker))
record <- ledgr_run_strategy(s, "stored")
stopifnot(record$hash_verified, !file.exists(marker))
trusted <- ledgr_run_strategy(s, "stored", trust = TRUE)
stopifnot(!file.exists(marker), trusted$hash_verified,
          identical(trusted$strategy_function(NULL, NULL), c(AAA = 1)), file.exists(marker))
ledgr_snapshot_close(s)
cat("INERT PASS: stored function fired on run and deliberate call only\n")
