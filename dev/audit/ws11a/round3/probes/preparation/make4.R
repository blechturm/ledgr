# Retry route: a FAILED run with rows is retried under the same run id and the
# retry fails during preparation. Usage: Rscript --vanilla make4.R <db_path>
suppressPackageStartupMessages({ library(ledgr); library(DBI) })
Sys.setenv(TZ = "UTC")
db <- commandArgs(TRUE)[1]
flag <- "<scratch>/prep/tmp/retry_flag"
if (file.exists(flag)) file.remove(flag)
s <- ledgr_snapshot_open(db, "main")
flaky <- ledgr_indicator("flaky_2", fn = function(window) {
  if (file.exists("<scratch>/prep/tmp/retry_flag")) stop("flaky indicator boom")
  mean(window$close)
}, requires_bars = 2L, history_class = "bounded", required_fields = "close")
st <- function(ctx, params) {
  if (ctx$ts_utc >= as.POSIXct("2020-01-08", tz = "UTC")) stop("strategy boom")
  t <- ctx$flat(); t[] <- 1; t
}
exp <- ledgr_experiment(s, st, features = list(flaky), opening = ledgr_opening(10000),
                        cost_model = ledgr_cost_zero())
rows <- function() {
  con <- dbConnect(duckdb::duckdb(dbdir = db, read_only = TRUE))
  on.exit(dbDisconnect(con, shutdown = TRUE))
  dbGetQuery(con, "SELECT r.status, (SELECT count(*) FROM run_features f WHERE f.run_id = r.run_id) AS n_rf,
    substr(r.error_msg, 1, 40) AS error_msg FROM runs r WHERE run_id = 'j_retry_prep'")
}
for (attempt in 1:2) {
  if (attempt == 2) file.create(flag)
  r <- tryCatch({ close(ledgr_run(exp, run_id = "j_retry_prep")); "returned" },
                error = function(e) conditionMessage(e))
  cat("attempt", attempt, ":", substr(r, 1, 80), "\n")
  ledgr_snapshot_close(s)
  print(rows())
  s <- ledgr_snapshot_open(db, "main")
}
ledgr_snapshot_close(s)
file.remove(flag)
