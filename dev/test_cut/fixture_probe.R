# Cut 29, LDG-3296: re-records measured input (c), the shared-fixture facts
# decision 6 rests on, on an installed build (the probe of 2026-11-29,
# dev/spikes/cut29_probe/, made one script with the library as an argument).
#   Rscript fixture_probe.R --lib=<installed build>  (from a neutral directory)
lib <- sub("^--lib=", "", grep("^--lib=", commandArgs(TRUE), value = TRUE)[[1L]])
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
say <- function(...) cat(sprintf(...), "\n")
d <- tempfile("probe"); dir.create(d)
master <- file.path(d, "master.duckdb")
close(ledgr_snapshot_from_df(ledgr_sim_bars(3L, 30L, seed = 1L, start = "2021-01-04", instrument_prefix = "A"), db_path = master))
copy <- function(name) { p <- file.path(d, name); stopifnot(file.copy(master, p, copy.mode = FALSE)); p }
strat <- function(ctx, params) { t <- ctx$flat(); t[[1L]] <- 5; t }
run_on <- function(path, id) tryCatch({
  s <- ledgr_snapshot_open(path); on.exit(close(s))
  bt <- ledgr_run(ledgr_experiment(s, strat, opening = ledgr_opening(cash = 1e4), cost_model = ledgr_cost_zero()), run_id = id)
  eq <- ledgr_results(bt, "equity"); h <- ledgr_run_info(s, id)$config_hash; close(bt)
  list(status = "ran", eq = eq, hash = h, after_close = nrow(ledgr_results(bt, "equity")), runs = nrow(ledgr_run_list(s)))
}, error = function(e) list(status = paste("refused:", class(e)[[1L]])))
tamper <- function(path) {
  con <- DBI::dbConnect(duckdb::duckdb(), path)
  DBI::dbExecute(con, "UPDATE snapshot_bars SET close = close + 1 WHERE rowid = 0")
  DBI::dbDisconnect(con, shutdown = TRUE)
}
info <- function(path) { s <- ledgr_snapshot_open(path); on.exit(close(s)); ledgr_snapshot_info(s) }
runs_in <- function(path) { s <- ledgr_snapshot_open(path); on.exit(close(s)); nrow(ledgr_run_list(s)) }

say("build: %s", lib)
a <- copy("a.duckdb"); b <- copy("b.duckdb")
say("1. a copy keeps the snapshot ID and hash: %s", identical(info(master)[c("snapshot_id", "snapshot_hash")], info(a)[c("snapshot_id", "snapshot_hash")]))
ra <- run_on(a, "r1"); rb <- run_on(b, "r1")
say("2. runs on two copies give identical equity and config_hash: %s, %s", identical(ra$eq, rb$eq), identical(ra$hash, rb$hash))
say("3. runs are written into the snapshot's own file: runs in a %d, in b %d, in the master %d", run_on(a, "r2")$runs, runs_in(b), runs_in(master))
say("4. results stay readable after the run handle is closed: %s equity rows", ra$after_close)
f <- copy("fresh.duckdb"); tamper(f)
say("5. a copy tampered before its first run: %s", run_on(f, "x")$status)
v <- copy("verified.duckdb"); invisible(run_on(v, "y1")); tamper(v)
say("6. a copy run once, then tampered, run again in the same process: %s", run_on(v, "y2")$status)
tamper(master)
say("7. the master, sealed in this process, then tampered: %s", run_on(master, "z")$status)
unlink(a); a2 <- copy("a.duckdb"); tamper(a2)
say("8. a fresh copy written to a path verified before, then tampered: %s", run_on(a2, "w")$status)
ro_master <- file.path(d, "ro.duckdb")
close(ledgr_snapshot_from_df(ledgr_sim_bars(2L, 10L, seed = 2L, start = "2021-01-04"), db_path = ro_master))
Sys.chmod(ro_master, "0444")
r <- tryCatch({ s <- ledgr_snapshot_open(ro_master); close(s); "opened" }, error = function(e) "refused")
say("9. a write-protected master opens: %s", r)
p1 <- file.path(d, "ro_copy_default.duckdb"); invisible(file.copy(ro_master, p1))
p2 <- file.path(d, "ro_copy_mode_false.duckdb"); invisible(file.copy(ro_master, p2, copy.mode = FALSE))
say("10. a copy is writable: default copy.mode %s, copy.mode = FALSE %s", file.access(p1, 2L) == 0L, file.access(p2, 2L) == 0L)
Sys.chmod(c(ro_master, p1), "0644")
unlink(d, recursive = TRUE)
