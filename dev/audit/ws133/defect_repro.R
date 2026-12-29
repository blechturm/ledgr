# Cut 70 (LDG-3459): the defect the cut fixes, shown on one build. What ledgr
# does on a store whose DuckDB instance carries a setting another connection
# made. Disposable stores, serial, seconds.
#
# Usage: Rscript dev/audit/ws133/defect_repro.R <installed ledgr library | ledgr checkout> [--duckdb-lib=<library>]
#
# For each setting, alone and combined, a peer connection opens an empty
# store file and sets it for the instance. Then:
#   1. ledgr builds a snapshot in that store by path and runs a two-instrument
#      strategy on it (instruments `alpha` and `Alpha`; expected equity 100,
#      100, 103 from one share bought at 11 and two at 21);
#   2. ledgr_db_init() opens a second such store;
#   3. ledgr_validate_schema() is called on the connection ledgr_db_init()
#      returned, which follows the instance's settings.

# An optional `--duckdb-lib=<library>` puts another DuckDB version first on
# the library path before anything loads duckdb.
dir.create("E:/ledgr-tmp/ws133", recursive = TRUE, showWarnings = FALSE)
Sys.setenv(TMPDIR = "E:/ledgr-tmp/ws133", TMP = "E:/ledgr-tmp/ws133", TEMP = "E:/ledgr-tmp/ws133",
  LEDGR_INTERNAL_DEBUG = "1")
args <- commandArgs(trailingOnly = TRUE)
duckdb_lib <- sub("^--duckdb-lib=", "", grep("^--duckdb-lib=", args, value = TRUE))
args <- args[!grepl("^--duckdb-lib=", args)]
if (length(duckdb_lib)) .libPaths(c(duckdb_lib[[1L]], .libPaths()))
where <- args[[1L]]
if (file.exists(file.path(where, "DESCRIPTION"))) {
  suppressMessages(pkgload::load_all(where, quiet = TRUE))
  cat("ledgr loaded from the checkout", normalizePath(where, winslash = "/"), "\n")
} else {
  suppressPackageStartupMessages(library(ledgr, lib.loc = where))
  cat("ledgr build", substr(readLines(file.path(where, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]], 1L, 8L), "\n")
}
cat("duckdb", as.character(utils::packageVersion("duckdb")), "\n")
outcome <- function(expr) {
  tryCatch({
    force(expr)
    "ok"
  }, error = function(e) paste0(class(e)[[1L]], ": ", substr(conditionMessage(e), 1L, 80L)))
}
price <- c(10, 11, 12, 20, 21, 22)
bars <- data.frame(instrument_id = rep(c("alpha", "Alpha"), each = 3L),
  ts_utc = rep(as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2, 2L),
  open = price, high = price, low = price, close = price, volume = 1000, stringsAsFactors = FALSE)
single <- c("default_order = 'DESC'", "default_null_order = 'NULLS_FIRST'", "default_collation = 'nocase'")
cases <- c(list(character()), as.list(single), list(single))
peer_store <- function(case) {
  path <- tempfile(fileext = ".duckdb")
  peer <- DBI::dbConnect(duckdb::duckdb(), path)
  for (one in case) DBI::dbExecute(peer, paste("SET GLOBAL", one))
  list(path = path, peer = peer)
}
for (case in cases) {
  first <- peer_store(case)
  built <- outcome({
    snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = first$path, snapshot_id = "s")
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(alpha = 1, Alpha = 2),
      opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, run_id = "r")
    equity <- ledgr::ledgr_results(bt, "equity")$equity
    close(bt)
    ledgr::ledgr_snapshot_close(snapshot)
    if (!identical(equity, c(100, 100, 103))) stop("equity is ", paste(equity, collapse = " "))
  })
  second <- peer_store(case)
  con <- NULL
  initialised <- outcome(con <- ledgr::ledgr_db_init(second$path))
  validated <- if (is.null(con)) "not reached" else outcome(ledgr::ledgr_validate_schema(con))
  cat(sprintf("peer: %s\n  1. snapshot and run by path: %s\n  2. ledgr_db_init:            %s\n  3. validate its connection:  %s\n",
              if (length(case)) paste(case, collapse = "; ") else "no setting", built, initialised, validated))
  if (!is.null(con)) DBI::dbDisconnect(con)
  DBI::dbDisconnect(first$peer, shutdown = TRUE)
  DBI::dbDisconnect(second$peer, shutdown = TRUE)
}
