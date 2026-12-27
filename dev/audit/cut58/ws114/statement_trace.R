# Cut 58 WS114 F4 disposition: counts the DBI statements print(bt) and
# summary(bt) issue on one build, for a before/after comparison.
#
#   Rscript statement_trace.R <ledgr library dir | ledgr source tree> <out.csv> <work dir> [floor library]
#
# Traces DBI::dbGetQuery, dbSendQuery, dbExecute and dbSendStatement while
# each call runs on a freshly reopened run (cold) and again (warm). Four runs:
# bar-native with one refusal, declared sessions, a valuation stop, and a
# declared-session DONE run whose run_completion row is deleted.
args <- commandArgs(TRUE)
target <- normalizePath(args[[1]], winslash = "/", mustWork = TRUE)
out <- args[[2]]
work <- args[[3]]
floor_lib <- if (length(args) >= 4L) args[[4]] else "C:/Users/maxth/AppData/Local/R/win-library/4.6"
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]),
                              winslash = "/"))
if (file.exists(file.path(target, "DESCRIPTION"))) {
  .libPaths(c(floor_lib, .libPaths()))
  pkgload::load_all(target, export_all = FALSE, compile = FALSE, quiet = TRUE)
} else {
  .libPaths(c(target, floor_lib, .libPaths()))
  suppressPackageStartupMessages(library(ledgr))
}
source(file.path(here, "fixtures.R"))
Sys.setenv(TZ = "UTC")
unlink(work, recursive = TRUE)
dir.create(work, recursive = TRUE)

runs <- list()
s <- ws114_snapshot(list(AAA = c(10, 11, 12, 13)), file.path(work, "ordinary.duckdb"), "ordinary")
ex <- ledgr_experiment(s, function(ctx, params) c(AAA = 1), opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
close(ledgr_run(ex, run_id = "ordinary"))
close(ledgr_run(ex, run_id = "unevidenced"))
ledgr_snapshot_close(s)
con <- DBI::dbConnect(duckdb::duckdb(), dbdir = file.path(work, "ordinary.duckdb"))
stopifnot(DBI::dbExecute(con, "DELETE FROM run_completion WHERE run_id = 'unevidenced'") == 1)
DBI::dbDisconnect(con, shutdown = TRUE)
runs$ordinary <- list(db = "ordinary.duckdb", snapshot = "ordinary", run = "ordinary")
runs$unevidenced <- list(db = "ordinary.duckdb", snapshot = "ordinary", run = "unevidenced")
s <- ws114_snapshot(list(AAA = c(10, 10, NA, 10), BBB = rep(10, 4)), file.path(work, "stop.duckdb"), "stop")
ex <- ledgr_experiment(s, function(ctx, params) c(AAA = 2, BBB = 6),
  opening = ledgr_opening(50, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
  cost_model = ledgr_cost_zero(), valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"))
close(ledgr_run(ex, run_id = "stopped"))
ledgr_snapshot_close(s)
runs$stopped <- list(db = "stop.duckdb", snapshot = "stop", run = "stopped")
bars <- ws114_constant_bars(list(AAA = c(45, 60, 60)), start = "2025-01-06")
s <- ledgr_snapshot_from_df(bars, db_path = file.path(work, "dense.duckdb"), snapshot_id = "dense")
ex <- ledgr_experiment(s, function(ctx, params) c(AAA = 2), opening = ledgr_opening(100), cost_model = ledgr_cost_zero())
close(ledgr_run(ex, run_id = "refused"))
ledgr_snapshot_close(s)
runs$refused <- list(db = "dense.duckdb", snapshot = "dense", run = "refused")

counter <- new.env()
generics <- c("dbGetQuery", "dbSendQuery", "dbExecute", "dbSendStatement")
for (g in generics) {
  counter[[g]] <- 0L
  trace(g, tracer = bquote(assign(.(g), get(.(g), envir = .(counter)) + 1L, envir = .(counter))),
        where = asNamespace("DBI"), print = FALSE)
}
reset <- function() for (g in generics) counter[[g]] <- 0L
rows <- list()
for (name in names(runs)) for (call in c("print(bt)", "summary(bt)")) {
  r <- runs[[name]]
  s <- ledgr_snapshot_open(file.path(work, r$db), r$snapshot)
  bt <- ledgr_run_open(s, r$run)
  for (pass in c("cold", "warm")) {
    reset()
    # A build whose summary returns the handle prints while it reads.
    printed <- capture.output(if (identical(call, "print(bt)")) print(bt) else {
      value <- summary(bt)
      if (inherits(value, "ledgr_backtest_summary")) print(value)
    })
    rows[[length(rows) + 1L]] <- data.frame(run = name, call = call, pass = pass,
      dbGetQuery = counter$dbGetQuery, dbSendQuery = counter$dbSendQuery, dbExecute = counter$dbExecute,
      dbSendStatement = counter$dbSendStatement, status_line = grep("^Status:", printed, value = TRUE)[1L],
      stringsAsFactors = FALSE)
  }
  close(bt)
  ledgr_snapshot_close(s)
}
for (g in generics) untrace(g, where = asNamespace("DBI"))
write.csv(do.call(rbind, rows), out, row.names = FALSE)
cat("statement counts written to", out, "\n")
