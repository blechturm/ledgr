# Cut 70 Type 2: focused rerun of the ON CONFLICT result and setting scopes.
# Usage: Rscript engine_probe2.R <scratch-dir>
args <- commandArgs(trailingOnly = TRUE)
scratch <- if (length(args)) args[[1L]] else stop("scratch dir required")
dir.create(scratch, recursive = TRUE, showWarnings = FALSE)
Sys.setenv(TMPDIR = scratch)
.libPaths(c("E:/ledgr-tmp/q1/libC", .libPaths()))
suppressPackageStartupMessages({ library(DBI); library(duckdb) })
cat("duckdb", as.character(packageVersion("duckdb")), "\n")
path <- file.path(scratch, sprintf("engine2_%d.duckdb", Sys.getpid()))
drv <- duckdb::duckdb(dbdir = path, shared_home = FALSE)
a <- dbConnect(drv); b <- dbConnect(drv)
q <- function(con, sql, ...) invisible(dbExecute(con, sql, ...))

cat("\n## ON CONFLICT target under the instance collation (a has no session pin)\n")
upsert_case <- function(coll) {
  q(a, "DROP TABLE IF EXISTS tele")
  q(a, "CREATE TABLE tele(run_id VARCHAR PRIMARY KEY, status VARCHAR)")
  q(a, "INSERT INTO tele VALUES ('Alpha', 'DONE'), ('alpha', 'DONE')")
  q(b, sprintf("SET GLOBAL default_collation = '%s'", coll))
  q(a, "INSERT INTO tele VALUES (?, ?) ON CONFLICT (run_id) DO UPDATE SET status = excluded.status",
    params = list("ALPHA", "INCOMPLETE"))
  q(b, "RESET GLOBAL default_collation")
  r <- dbGetQuery(a, "SELECT run_id, status FROM tele ORDER BY encode(run_id)")
  cat(sprintf("instance collation %-8s upsert ALPHA -> %s\n", sprintf("'%s'", coll),
              paste(r$run_id, r$status, sep = "=", collapse = ", ")))
}
upsert_case("")
upsert_case("nocase")

cat("\n## Same upsert with a session pin on a, peer nocase\n")
q(a, "SET SESSION default_collation = ''")
q(a, "DROP TABLE IF EXISTS tele")
q(a, "CREATE TABLE tele(run_id VARCHAR PRIMARY KEY, status VARCHAR)")
q(a, "INSERT INTO tele VALUES ('Alpha', 'DONE'), ('alpha', 'DONE')")
q(b, "SET GLOBAL default_collation = 'nocase'")
q(a, "INSERT INTO tele VALUES (?, ?) ON CONFLICT (run_id) DO UPDATE SET status = excluded.status",
  params = list("ALPHA", "INCOMPLETE"))
r <- dbGetQuery(a, "SELECT run_id, status FROM tele ORDER BY encode(run_id)")
cat("pinned a: ", paste(r$run_id, r$status, sep = "=", collapse = ", "), "\n")
q(b, "RESET GLOBAL default_collation")
q(a, "RESET SESSION default_collation")

cat("\n## Scope of preserve_insertion_order and threads\n")
for (s in c("SET SESSION preserve_insertion_order = true", "SET SESSION threads = 1")) {
  res <- tryCatch({ q(a, s); "accepted" }, error = function(e) conditionMessage(e))
  cat(sprintf("%-46s %s\n", s, gsub("\n", " ", res)))
}
q(b, "SET GLOBAL preserve_insertion_order = false")
cat("a reads preserve_insertion_order =",
    dbGetQuery(a, "SELECT current_setting('preserve_insertion_order') v")$v, "\n")
q(b, "RESET GLOBAL preserve_insertion_order")
dbDisconnect(a); dbDisconnect(b); duckdb::duckdb_shutdown(drv)
cat("\ndone\n")
