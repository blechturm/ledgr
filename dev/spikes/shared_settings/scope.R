# Investigation B: can one connection pin its own ordering and collation
# against a peer's setting on the same DuckDB instance?
#
# Usage: Rscript --vanilla dev/spikes/shared_settings/scope.R <out dir> [<library to put first>]
#
# Two DBI connections to one database file. "ours" stands for a connection
# ledgr owns; "peer" for the caller's. Writes scope_duckdb<version>.csv.
# No ledgr code. A second.

a <- commandArgs(trailingOnly = TRUE)
if (length(a) >= 2L) .libPaths(c(normalizePath(a[[2L]], winslash = "/"), .libPaths()))
out_dir <- a[[1L]]
path <- tempfile(fileext = ".duckdb")
driver <- duckdb::duckdb(dbdir = path)
ours <- DBI::dbConnect(driver); peer <- DBI::dbConnect(driver)
DBI::dbExecute(ours, "CREATE TABLE t AS SELECT * FROM (VALUES ('Alpha', 1), ('alpha', 2), ('BETA', 3)) v(id, n)")
try_sql <- function(con, sql) tryCatch({ DBI::dbExecute(con, sql); "ok" }, error = function(e) "REFUSED")
read <- function(con) c(
  order = paste(DBI::dbGetQuery(con, "SELECT id FROM t ORDER BY id")$id, collapse = " "),
  equal = as.character(DBI::dbGetQuery(con, "SELECT count(*) AS n FROM t WHERE id = 'Alpha'")$n),
  seen_order = DBI::dbGetQuery(con, "SELECT current_setting('default_order') AS s")$s,
  seen_collation = DBI::dbGetQuery(con, "SELECT current_setting('default_collation') AS s")$s)
rows <- list()
step <- function(label, ...) {
  result <- c(...)
  ours_now <- read(ours); peer_now <- read(peer)
  rows[[length(rows) + 1L]] <<- data.frame(step = label, statements = paste(result, collapse = "; "),
    ours_order = ours_now[["order"]], ours_equal = ours_now[["equal"]], ours_sees = paste(ours_now[3:4], collapse = "/"),
    peer_order = peer_now[["order"]], peer_equal = peer_now[["equal"]], peer_sees = paste(peer_now[3:4], collapse = "/"),
    stringsAsFactors = FALSE)
}
step("1. nothing set")
step("2. peer sets both, plain SET", try_sql(peer, "SET default_order = 'DESC'"), try_sql(peer, "SET default_collation = 'nocase'"))
step("3. ours pins both with SET SESSION", try_sql(ours, "SET SESSION default_order = 'ASC'"), try_sql(ours, "SET SESSION default_collation = ''"))
step("4. peer sets both again, SET GLOBAL", try_sql(peer, "SET GLOBAL default_order = 'DESC'"), try_sql(peer, "SET GLOBAL default_collation = 'nocase'"))
step("5. peer resets", try_sql(peer, "RESET default_order"), try_sql(peer, "RESET default_collation"),
  try_sql(peer, "RESET GLOBAL default_order"), try_sql(peer, "RESET GLOBAL default_collation"))
step("6. ours resets its session pins", try_sql(ours, "RESET SESSION default_order"), try_sql(ours, "RESET SESSION default_collation"))
out <- do.call(rbind, rows)
out$duckdb <- as.character(utils::packageVersion("duckdb"))
DBI::dbDisconnect(ours); DBI::dbDisconnect(peer, shutdown = TRUE)
utils::write.csv(out, file.path(out_dir, sprintf("scope_duckdb%s.csv", out$duckdb[[1L]])), row.names = FALSE, fileEncoding = "UTF-8")
options(width = 220)
print(out[setdiff(names(out), "duckdb")], row.names = FALSE, right = FALSE)
