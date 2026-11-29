# Tampering a fixture copy: detected at the first run, unless this process
# already verified that copy (the contracted process-local verified entry).
.libPaths(c("C:/Users/maxth/ledgr-wt/cut28-scratch/lib-ci", .libPaths()))
suppressPackageStartupMessages(library(ledgr))
say <- function(...) cat(sprintf(...), "\n")
d <- tempfile("fx"); dir.create(d)
bars <- ledgr_sim_bars(3L, 30L, seed = 1L, start = "2021-01-04", instrument_prefix = "A")
pa <- file.path(d, "a.duckdb"); close(ledgr_snapshot_from_df(bars, db_path = pa))
strat <- function(ctx, params) { t <- ctx$flat(); t[[1L]] <- 5; t }
run_on <- function(path, id) tryCatch({
  s <- ledgr_snapshot_open(path); on.exit(close(s))
  bt <- ledgr_run(ledgr_experiment(s, strat, opening = ledgr_opening(cash = 1e4), cost_model = ledgr_cost_zero()), run_id = id)
  close(bt); "ran"
}, error = function(e) paste("refused:", class(e)[1]))
tamper <- function(path) {
  con <- DBI::dbConnect(duckdb::duckdb(), path)
  DBI::dbExecute(con, "UPDATE snapshot_bars SET close = close + 1 WHERE rowid = 0")
  DBI::dbDisconnect(con, shutdown = TRUE)
}
pf <- file.path(d, "fresh.duckdb"); invisible(file.copy(pa, pf)); tamper(pf)
say("A. fresh copy tampered, then run: %s", run_on(pf, "x"))
pv <- file.path(d, "verified.duckdb"); invisible(file.copy(pa, pv))
say("B. copy run once: %s", run_on(pv, "y1")); tamper(pv)
say("   then tampered and run again in the same process: %s", run_on(pv, "y2"))
say("C. the original after sealing in this process, tampered, run: %s", { tamper(pa); run_on(pa, "z") })
cat(pv, "\n", file = file.path(tempdir(), "..", "tamper_path.txt"))
saveRDS(pv, "C:/Users/maxth/ledgr-wt/cut28-scratch/tamper_path.rds")
