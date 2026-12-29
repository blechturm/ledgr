# One-off probe for the decision on a read transaction (review round 2,
# finding 2). Plain DuckDB, no ledgr. Three questions:
#   1. When does a transaction's snapshot begin: at BEGIN or at its first
#      statement?
#   2. After another connection's commit returns, do the size and the
#      modification time of the store file and its WAL, read by path, differ
#      from before, every time? Same process, WAL still open by the writer.
#      A second process is tried too.
#   3. Can a commit leave size and time of both files unchanged?
#
# Usage: Rscript dev/audit/ws132/snapshot_probe.R [--duckdb-lib=<library>]
# Writes dev/audit/ws132/snapshot_probe_<duckdb version>.txt beside itself.
a <- commandArgs(trailingOnly = TRUE)
lib <- sub("^--duckdb-lib=", "", grep("^--duckdb-lib=", a, value = TRUE))
if (length(lib)) .libPaths(c(lib[[1L]], .libPaths()))
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
version <- as.character(utils::packageVersion("duckdb"))
out <- file(file.path(here, sprintf("snapshot_probe_%s.txt", version)), open = "wt")
say <- function(...) {
  line <- paste0(...)
  cat(line, "\n", sep = "")
  writeLines(line, out)
}
say("duckdb ", version)
dir <- file.path(Sys.getenv("TEMP", tempdir()), paste0("ws132-snapshot-probe-", Sys.getpid()))
dir.create(dir, recursive = TRUE, showWarnings = FALSE)
path <- file.path(normalizePath(dir, winslash = "/"), "probe.duckdb")
drv <- duckdb::duckdb(path)
c1 <- DBI::dbConnect(drv)
c2 <- DBI::dbConnect(drv)
DBI::dbExecute(c1, "CREATE TABLE t(k INTEGER PRIMARY KEY, v VARCHAR)")
DBI::dbExecute(c1, "INSERT INTO t VALUES (1, 'aaaaaaaa')")
value <- function(con) DBI::dbGetQuery(con, "SELECT v FROM t WHERE k = 1")$v
stat <- function() {
  files <- c(path, paste0(path, ".wal"))
  info <- file.info(files)
  paste(sprintf("%s size=%s mtime=%.7f", c("db", "wal"), ifelse(is.na(info$size), "absent", format(info$size)),
                as.numeric(info$mtime)), collapse = " | ")
}

# 1. Snapshot start.
DBI::dbExecute(c1, "BEGIN TRANSACTION")
DBI::dbExecute(c2, "UPDATE t SET v = 'bbbbbbbb' WHERE k = 1")
say("1a. BEGIN, then the other connection commits, then the first read sees: ", value(c1),
    "  (aaaaaaaa: snapshot fixed at BEGIN; bbbbbbbb: fixed at the first statement)")
DBI::dbExecute(c1, "ROLLBACK")
DBI::dbExecute(c1, "BEGIN TRANSACTION")
invisible(DBI::dbGetQuery(c1, "SELECT 1"))
DBI::dbExecute(c2, "UPDATE t SET v = 'cccccccc' WHERE k = 1")
say("1b. BEGIN, SELECT 1, commit elsewhere, read sees: ", value(c1), "  (bbbbbbbb: a statement on no table fixes it)")
DBI::dbExecute(c1, "ROLLBACK")
DBI::dbExecute(c1, "BEGIN TRANSACTION")
invisible(value(c1))
DBI::dbExecute(c2, "UPDATE t SET v = 'dddddddd' WHERE k = 1")
say("1c. BEGIN, read of the table, commit elsewhere, read sees: ", value(c1), "  (cccccccc: fixed by then)")
DBI::dbExecute(c1, "ROLLBACK")
# The statement ledgr issues right after its own BEGIN.
DBI::dbExecute(c1, "BEGIN TRANSACTION")
invisible(DBI::dbGetQuery(c1, "SELECT current_transaction_id() AS transaction_id"))
DBI::dbExecute(c2, "UPDATE t SET v = 'eeeeeeee' WHERE k = 1")
say("1d. BEGIN, SELECT current_transaction_id(), commit elsewhere, read sees: ", value(c1),
    "  (dddddddd: reading the transaction id fixes the snapshot; eeeeeeee: it does not)")
DBI::dbExecute(c1, "ROLLBACK")

# 2. Does the token see a commit at once? Twenty commits, same process.
missed <- 0L
for (i in 1:20) {
  before <- stat()
  DBI::dbExecute(c2, sprintf("UPDATE t SET v = '%s' WHERE k = 1", strrep(letters[[i]], 8L)))
  after <- stat()
  if (identical(before, after)) {
    missed <- missed + 1L
    say("2.  commit ", i, " left the file token unchanged: ", after)
  }
}
say("2a. same process, 20 same-size commits: ", missed, " left size and time of both files unchanged")
say("    last token: ", stat())
# Commits in quick succession, checked pairwise.
tokens <- character(50)
for (i in 1:50) {
  DBI::dbExecute(c2, sprintf("UPDATE t SET v = '%s' WHERE k = 1", sprintf("%08d", i)))
  tokens[[i]] <- stat()
}
say("2b. 50 same-size commits in quick succession: ", sum(tokens[-1L] == tokens[-50L]), " consecutive pairs with an identical token")
# A second process cannot open the store while this one holds it.
rscript <- file.path(R.home("bin"), "Rscript")
code <- sprintf("%stryCatch({con <- DBI::dbConnect(duckdb::duckdb(), '%s'); cat('OPENED'); DBI::dbDisconnect(con, shutdown = TRUE)}, error = function(e) cat('REFUSED:', substr(conditionMessage(e), 1, 26)))",
                if (length(lib)) sprintf(".libPaths(c('%s', .libPaths())); ", lib[[1L]]) else "", path)
say("2c. a second process opening the same store: ", paste(system2(rscript, c("--vanilla", "-e", shQuote(code)), stdout = TRUE, stderr = FALSE), collapse = " "))

# 3. A commit that leaves the token unchanged: checkpoint, then look for an
# update whose write does not move size or time.
DBI::dbExecute(c2, "CHECKPOINT")
say("3a. after CHECKPOINT: ", stat())
before <- stat()
DBI::dbExecute(c2, "UPDATE t SET v = 'zzzzzzzz' WHERE k = 1")
say("3b. one same-size commit after a checkpoint: token ", if (identical(before, stat())) "UNCHANGED" else "changed", " | ", stat())
before <- stat()
DBI::dbExecute(c2, "UPDATE t SET v = 'yyyyyyyy' WHERE k = 1")
DBI::dbExecute(c2, "CHECKPOINT")
say("3c. commit then CHECKPOINT (WAL folded into the file): token ", if (identical(before, stat())) "UNCHANGED" else "changed", " | ", stat())
same <- 0L
for (i in 1:30) {
  DBI::dbExecute(c2, "CHECKPOINT")
  before <- stat()
  DBI::dbExecute(c2, sprintf("UPDATE t SET v = '%s' WHERE k = 1", sprintf("%08d", i)))
  DBI::dbExecute(c2, "CHECKPOINT")
  if (identical(before, stat())) same <- same + 1L
}
say("3d. 30 times checkpoint, commit, checkpoint: ", same, " left size and time of both files unchanged")
# A commit that changes no value: an update of a column to itself.
before <- stat()
n <- DBI::dbExecute(c2, "UPDATE t SET v = v WHERE k = 1")
say("3e. an update of a column to itself (", n, " row): token ", if (identical(before, stat())) "UNCHANGED" else "changed")

DBI::dbDisconnect(c1)
DBI::dbDisconnect(c2, shutdown = TRUE)
unlink(dir, recursive = TRUE)
close(out)
