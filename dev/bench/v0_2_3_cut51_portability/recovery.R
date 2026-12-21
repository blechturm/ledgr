# Rscript --vanilla dev/bench/v0_2_3_cut51_portability/recovery.R
# Run from the checkout with the installed package on R_LIBS. Synthetic only.
library(ledgr)
source("tests/testthat/helper-data.R")
s <- ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))), snapshot_id = "study")
exp <- ledgr_experiment(s, function(ctx, params) c(AAA = 1),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
bt <- ledgr_run(exp, run_id = "original")
close(bt)
ledgr_snapshot_close(s)
drv <- duckdb::duckdb(dbdir = s$db_path)
con <- DBI::dbConnect(drv)
other <- DBI::dbConnect(drv)
rows <- function(db) DBI::dbGetQuery(db, "SELECT rowid, * FROM equity_curve ORDER BY ts_utc")
original <- rows(con)
stopifnot(identical(original$equity, c(1000, 1000, 1001)))
ns <- asNamespace("ledgr")
seen <- new.env(parent = emptyenv())
seen$hash <- seen$append <- 0L
seen$edit <- FALSE
trace("rapi_prepare", where = asNamespace("duckdb"), print = FALSE,
  tracer = quote(seen$sql <- c(seen$sql, as.character(query))))
trace("ledgr_store_append", where = ns, print = FALSE,
  tracer = quote(seen$append <- seen$append + 1L))
trace("ledgr_snapshot_hash", where = ns, print = FALSE,
  tracer = quote(seen$hash <- seen$hash + 1L))
# Force an independently committed edit after acquiring the proof. Only the
# other connection may see 42 until the recovery transaction has finished.
trace("ledgr_prove_source", where = ns, print = FALSE, exit = quote({
  if (seen$edit) {
    seen$edit <- FALSE
    stopifnot(DBI::dbExecute(other, paste("UPDATE snapshot_bars SET close = 42",
      "WHERE ts_utc = (SELECT max(ts_utc) FROM snapshot_bars)")) == 1L)
    stopifnot(DBI::dbGetQuery(other, "SELECT max(close) n FROM snapshot_bars")$n == 42)
  }
}))
recover <- function() {
  seen$sql <- character()
  ledgr_state_reconstruct("original", con)
}
deletes <- function() sum(grepl("DELETE FROM .*equity_curve", seen$sql, ignore.case = TRUE))
for (i in 1:2) {
  stopifnot(identical(recover()$equity_curve$equity, original$equity),
    deletes() == 0L, seen$append == 0L, seen$hash == i, identical(rows(other), original))
}
DBI::dbExecute(con, "DELETE FROM equity_curve WHERE equity = 1001")
seen$edit <- TRUE
x <- recover()
stopifnot(!seen$edit, seen$hash == 3L, deletes() == 1L, seen$append == 1L,
  identical(x$equity_curve$equity, original$equity),
  identical(rows(other)[-1L], original[-1L]),
  DBI::dbGetQuery(con, "SELECT max(close) n FROM snapshot_bars")$n == 42)
failure <- tryCatch(recover(), error = identity)
stopifnot(inherits(failure, "LEDGR_SNAPSHOT_CORRUPTED"), seen$hash == 4L,
          deletes() == 0L, seen$append == 1L)
DBI::dbDisconnect(other, shutdown = FALSE)
DBI::dbDisconnect(con, shutdown = TRUE)
stopifnot(identical(store_rows(s$db_path, "SELECT * FROM equity_curve ORDER BY ts_utc"), original[-1L]))
cat("RECOVERY_PASS hashes=4 equal_writes=0 repair=1 concurrent_close=42 final_equity=1001\n")
