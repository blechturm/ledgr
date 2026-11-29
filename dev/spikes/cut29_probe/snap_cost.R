# What does a small test snapshot cost to build, and to reopen?
.libPaths(c("C:/Users/maxth/ledgr-wt/cut28-scratch/lib-ci", .libPaths()))
suppressPackageStartupMessages(library(ledgr))
bars <- ledgr_sim_bars(3L, 20L, seed = 1L, start = "2021-01-04", instrument_prefix = "A")
big <- ledgr_sim_bars(10L, 250L, seed = 1L, start = "2021-01-04", instrument_prefix = "B")
time <- function(expr, n = 5L) median(vapply(seq_len(n), function(i) system.time(force(expr()))[["elapsed"]], 0))
p1 <- tempfile(fileext = ".duckdb")
build <- function(b) function() { p <- tempfile(fileext = ".duckdb"); s <- ledgr_snapshot_from_df(b, db_path = p); close(s); p }
cat("build 3x20:  ", time(build(bars)), "s\n")
cat("build 10x250:", time(build(big)), "s\n")
p <- build(bars)(); q <- build(big)()
cat("open 3x20:   ", time(function() close(ledgr_snapshot_open(p))), "s\n")
cat("open 10x250: ", time(function() close(ledgr_snapshot_open(q))), "s\n")
cat("file copy:   ", time(function() file.copy(q, tempfile(fileext = ".duckdb"))), "s\n")
