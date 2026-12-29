# Cut 70 Type 2: which caller-side schedules reach a ledgr statement.
# Usage: Rscript reach_probe.R <scratch-dir>
# Uses the public API on a caller-supplied connection plus a peer connection
# on the same DuckDB instance. No trace hooks.
args <- commandArgs(trailingOnly = TRUE)
scratch <- if (length(args)) args[[1L]] else stop("scratch dir required")
dir.create(scratch, recursive = TRUE, showWarnings = FALSE)
Sys.setenv(TMPDIR = scratch)
.libPaths(c("E:/ledgr-tmp/q1/libC", .libPaths()))
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
suppressPackageStartupMessages({ library(DBI); library(ledgr) })
cat("ledgr", as.character(packageVersion("ledgr")), "| duckdb",
    as.character(packageVersion("duckdb")), "| debug", Sys.getenv("LEDGR_INTERNAL_DEBUG"), "\n")

path <- file.path(scratch, sprintf("reach_%d.duckdb", Sys.getpid()))
con <- ledgr_db_init(path)
peer <- dbConnect(con@driver)
for (id in c("snap_a", "snap_b", "snap_c")) ledgr_snapshot_create(con, snapshot_id = id)
ids <- function(x) paste(x$snapshot_id, collapse = ",")
setting <- function() dbGetQuery(peer, "SELECT current_setting('default_order') v")$v

base <- ids(ledgr_snapshot_list(con))
cat("1 baseline list                                  :", base, "\n")

# A lazy argument that changes and restores the instance setting inside one
# evaluation. Single-threaded R: no ledgr statement runs inside the window.
same <- ids(ledgr_snapshot_list(con, status = {
  dbExecute(peer, "SET GLOBAL default_order = 'DESC'")
  s <- "CREATED"
  dbExecute(peer, "RESET GLOBAL default_order")
  s
}))
cat("2 set+restore inside one lazy argument           :", same, "| equal:", identical(same, base),
    "| setting after:", setting(), "\n")

# A finalizer that changes and restores inside one run, forced mid-call by gc().
flag <- new.env()
flag$ran <- FALSE
holder <- new.env()
invisible(reg.finalizer(holder, function(e) {
  dbExecute(peer, "SET GLOBAL default_order = 'DESC'")
  invisible(dbGetQuery(peer, "SELECT 1"))
  dbExecute(peer, "RESET GLOBAL default_order")
  flag$ran <- TRUE
}))
rm(holder)
fin <- ids(ledgr_snapshot_list(con, status = { invisible(gc()); "CREATED" }))
cat("3 set+restore inside one finalizer during the call:", fin, "| equal:", identical(fin, base),
    "| finalizer ran:", flag$ran, "| setting after:", setting(), "\n")

# A lazy argument that changes the setting and leaves it changed: the
# persistent schedule. Today this returns a silently different order; the
# proposal's recheck before return is what must catch it.
pers <- ids(ledgr_snapshot_list(con, status = {
  dbExecute(peer, "SET GLOBAL default_order = 'DESC'")
  "CREATED"
}))
cat("4 persistent change inside one lazy argument     :", pers, "| equal:", identical(pers, base),
    "| setting after:", setting(), "\n")
dbExecute(peer, "RESET GLOBAL default_order")

dbDisconnect(peer)
DBI::dbDisconnect(con, shutdown = TRUE)
cat("done\n")
