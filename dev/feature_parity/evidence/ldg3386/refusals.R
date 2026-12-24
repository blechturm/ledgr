# R_LIBS names the base installation. Check the actual store on both clocks.
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
stopifnot(normalizePath(find.package("ledgr")) == normalizePath(file.path(Sys.getenv("R_LIBS"), "ledgr")), identical(ns$.ledgr_debug, FALSE))
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))))
source(file.path(here, "../..", "corpus.R"))
one <- function(clock, build) {
 strategy <- fx_spy
 bad <- build(tempfile(fileext=".duckdb"), strategy, c(fx_e2e_features(), list(fx_lookahead_feature())))
 s <- bad$snapshot
 on.exit(ledgr_snapshot_close(s))
 con <- ns$get_connection(s)
 tables <- function() {
  nms <- sort(DBI::dbListTables(con))
  setNames(vapply(nms, function(t)digest::digest(DBI::dbReadTable(con, t), algo="sha256"), ""), nms)
 }
 grid <- ledgr_grid_named(a=list(strategy=list(tag="a")), b=list(strategy=list(tag="b")))
 observe <- function(what, expr) {
  calls <- 0L
  before <- tables()
  result <- withCallingHandlers(tryCatch(force(expr), error=identity), oracle_entry = function(e)calls <<- calls + 1L)
  after <- tables()
  cat(clock, what, class(result)[1], calls, "calls", length(before), length(after), "tables, unchanged", identical(before, after), "\n")
  stopifnot(inherits(result, "ledgr_feature_lookahead_detected"), calls == 0L)
  if (what!="run") stopifnot(identical(before, after))
 }
 observe("run", ledgr_run(bad$exp, params=list(tag="bad"), run_id="refuse"))
 stopifnot(ledgr_run_info(s, "refuse")$status == "FAILED")
 for (t in c("ledger_events", "equity_curve")) stopifnot(nrow(DBI::dbReadTable(con, t)) == 0L)
 observe("sweep", ledgr_sweep(bad$exp, grid, stop_on_error=TRUE))
 observe("precompute", ledgr_precompute_features(bad$exp, grid))
 ok <- build(tempfile(fileext=".duckdb"), strategy, fx_e2e_features())
 on.exit(ledgr_snapshot_close(ok$snapshot), add=TRUE)
 n <- 0L
 bt <- withCallingHandlers(ledgr_run(ok$exp, params=list(tag="good"), run_id="good"), oracle_entry = function(e)n <<- n + 1L)
 close(bt)
 cat(clock, "positive", n, "calls\n")
 stopifnot(n == length(ok$axis))
}
one("bar_native", fx_bar_native)
one("declared_sessions", fx_declared)
