# Rscript mask_probe.R <lib>: a store refusal inside the terminal ledger write
# (a duplicate event_seq in the ledger_events append, i.e. what DuckDB raises)
# -- which condition does the user see, and what does the store keep?
lib <- commandArgs(TRUE)[[1L]]
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
bars <- data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:5,
  instrument_id = "AAA", open = 10 + 0:5, high = 11 + 0:5, low = 9 + 0:5, close = 10 + 0:5, volume = 1e5)
db <- tempfile(fileext = ".duckdb")
snap <- ledgr_snapshot_from_df(bars, db_path = db)
exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e4), snap, function(ctx, params) {
  t <- ctx$hold(); t[["AAA"]] <- if (as.integer(format(as.POSIXct(ctx$ts_utc, tz = "UTC"), "%d")) %% 2L == 1L) 10 else 0; t
}, cost_model = ledgr_cost_zero())
orig <- ns$ledgr_store_append
calls <- 0L
fake <- function(con, table, rows, ...) {
  if (identical(table, "ledger_events")) {
    calls <<- calls + 1L
    if (calls == 1L) {
      # The real DuckDB error for a duplicate primary key, from the database.
      DBI::dbExecute(con, "CREATE TEMP TABLE IF NOT EXISTS dup_probe (k INTEGER PRIMARY KEY)")
      DBI::dbExecute(con, "INSERT INTO dup_probe VALUES (1)")
      DBI::dbExecute(con, "INSERT INTO dup_probe VALUES (1)")
    }
  }
  orig(con, table, rows, ...)
}
utils::assignInNamespace("ledgr_store_append", fake, "ledgr")
res <- tryCatch(ledgr_run(exp, run_id = "mask-probe"), error = function(e) e)
utils::assignInNamespace("ledgr_store_append", orig, "ledgr")
cat("debug:", ns$.ledgr_debug, " ledger_events append calls:", calls, "\n")
cat("user sees class:", paste(class(res), collapse = " "), "\n")
cat("user sees message:", substr(conditionMessage(res), 1, 300), "\n")
con <- DBI::dbConnect(duckdb::duckdb(), db, read_only = TRUE)
r <- DBI::dbGetQuery(con, "SELECT status, substr(error_msg, 1, 200) AS err FROM runs WHERE run_id = 'mask-probe'")
cat("store run row:", if (nrow(r)) paste(r$status, "|", r$err) else "(none)", "\n")
cat("ledger rows kept:", DBI::dbGetQuery(con, "SELECT count(*) AS n FROM ledger_events WHERE run_id = 'mask-probe'")$n, "\n")
DBI::dbDisconnect(con, shutdown = TRUE)
