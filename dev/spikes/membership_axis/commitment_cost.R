# Membership RFC, representation prototype: what the commitment costs.
#
# Usage: Rscript --vanilla dev/spikes/membership_axis/commitment_cost.R <out dir> [extra library]
#
# Synthetic and exploratory: no ledgr, no product store, one DuckDB at a time,
# serial, under 1.5 GB. Writes commitment_cost_duckdb<version>.csv. Times are
# medians of a few repeats on a shared, unpinned host: orders of magnitude,
# not records. Each SQL aggregation case runs in its own child process so its
# peak working set is its own.
#
#   r        the fold side: the list digest of n members; the sum digest's
#            per-instrument hashes (once per plan) and its cost per change;
#            the unchanged-list test
#   sql      the read side, over (epochs x members) rows: the count per epoch
#            the validation already takes, the list digest, the sum digest
#   join     attaching the commitment to H headers: P (on the header row)
#            and E (as-of join to an epoch table)
#   append   writing H headers with and without the digest column, and one
#            more relation of E rows
#   size     the stored size of H headers with and without the column

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) >= 1L)
out_dir <- a[[1L]]
extra <- if (length(a) >= 2L && !startsWith(a[[2L]], "child:")) a[[2L]] else ""
if (nzchar(extra)) .libPaths(c(normalizePath(extra, winslash = "/"), .libPaths()))
child <- grep("^child:", a, value = TRUE)
clock <- function() as.numeric(Sys.time())

if (length(child) == 1L) {
  spec <- strsplit(sub("^child:", "", child), ",", fixed = TRUE)[[1L]]
  members <- as.integer(spec[[2L]]); epochs <- as.integer(spec[[3L]])
  con <- DBI::dbConnect(duckdb::duckdb())
  id <- function(x) sprintf("'I' || lpad(CAST(%s AS VARCHAR), 6, '0')", x)
  DBI::dbExecute(con, sprintf("CREATE TABLE ax AS SELECT range AS axis_pos, %s AS instrument_id FROM range(%d)", id("range"), members + 7L))
  DBI::dbExecute(con, sprintf(paste("CREATE TABLE dict AS SELECT e.range AS ep, m.range + (e.range %% 7) AS axis_pos, %s AS instrument_id,",
    "m.range + 1 AS ordinal FROM range(%d) e, range(%d) m"), id("m.range + (e.range % 7)"), epochs, members))
  sql <- switch(spec[[1L]],
    count = "SELECT SUM(n) AS answer FROM (SELECT ep, COUNT(*) AS n FROM dict GROUP BY ep)",
    list = paste("SELECT COUNT(DISTINCT d) AS answer FROM (SELECT ep, sha256(COALESCE(string_agg(CAST(strlen(instrument_id) AS VARCHAR)",
      "|| ':' || instrument_id, '' ORDER BY ordinal ASC), '')) AS d FROM dict GROUP BY ep)"),
    # The sum digest: four position-weighted sums per epoch, one hash each.
    sum = paste0("WITH al AS (SELECT axis_pos, ",
      paste(sprintf("CAST(('0x' || substr(sha256(instrument_id), %d, 5)) AS BIGINT) AS l%d", c(1L, 6L, 11L, 16L), 1:4), collapse = ", "),
      " FROM ax) SELECT COUNT(DISTINCT d) AS answer FROM (SELECT d.ep, sha256(concat_ws('.', ",
      paste(sprintf("CAST(SUM(d.ordinal * a.l%d) AS VARCHAR)", 1:4), collapse = ", "),
      ")) AS d FROM dict d JOIN al a ON a.axis_pos = d.axis_pos GROUP BY d.ep)"),
    # For scale: any check that sorts each epoch's members, here on integers
    # (the decoder's ordinals against each instrument's byte-order rank).
    order_window = paste("WITH br AS (SELECT axis_pos, ROW_NUMBER() OVER (ORDER BY encode(instrument_id) ASC) AS r FROM ax)",
      "SELECT COUNT(*) AS answer FROM (SELECT b.r, LAG(b.r) OVER (PARTITION BY d.ep ORDER BY d.ordinal ASC) AS prior",
      "FROM dict d JOIN br b ON b.axis_pos = d.axis_pos) x WHERE prior >= r"))
  start <- clock()
  answer <- DBI::dbGetQuery(con, sql)$answer[[1L]]
  cat(sprintf("RESULT %.4f %.0f %.0f\n", clock() - start, unname(ps::ps_memory_info()[["peak_wset"]]), answer))
  DBI::dbDisconnect(con, shutdown = TRUE)
  quit(save = "no")
}

stopifnot(dir.exists(out_dir))
out <- list()
note <- function(part, case, measure, value) {
  out[[length(out) + 1L]] <<- data.frame(part = part, case = case, measure = measure, value = as.character(value), stringsAsFactors = FALSE)
}
# Median seconds of one evaluation, each timed over `reps` evaluations.
med <- function(fn, reps = 1L, times = 9L) stats::median(vapply(seq_len(times), function(i) {
  start <- clock(); for (j in seq_len(reps)) fn(); (clock() - start) / reps
}, 0))
sha <- function(text) digest::digest(charToRaw(text), algo = "sha256", serialize = FALSE)
list_digest <- function(ids) sha(if (length(ids) == 0L) "" else paste0(nchar(ids, type = "bytes"), ":", ids, collapse = ""))
limbs <- function(hex) matrix(strtoi(substring(rep(hex, each = 4L), c(1L, 6L, 11L, 16L), c(5L, 10L, 15L, 20L)), 16L), ncol = 4L, byrow = TRUE)

# --- r ------------------------------------------------------------------------
for (n in c(12L, 100L, 1000L, 10000L)) {
  ids <- sprintf("I%06d", seq_len(n)); pos <- seq_len(n); same <- seq_len(n) + 0L
  case <- sprintf("%d members", n)
  note("r", case, "list digest, per change, microseconds", round(1e6 * med(function() list_digest(ids), 20L), 1))
  note("r", case, "sum digest: hash every instrument once per plan, microseconds", round(1e6 * med(function() vapply(ids, sha, ""), 1L, 5L), 1))
  table <- limbs(vapply(ids, sha, ""))
  note("r", case, "sum digest, per change, microseconds",
    round(1e6 * med(function() sha(paste(sprintf("%.0f", colSums(as.numeric(pos) * table[pos, , drop = FALSE])), collapse = ".")), 20L), 1))
  note("r", case, "unchanged-list test, per pulse, microseconds", round(1e6 * med(function() identical(pos, same), 2000L), 3))
}

# --- sql (child processes) ------------------------------------------------------
script <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/")
for (shape in list(c(100L, 250L), c(500L, 500L), c(1000L, 1000L), c(3000L, 2500L))) for (kind in c("count", "list", "sum", "order_window")) {
  line <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", shQuote(script), shQuote(out_dir),
    if (nzchar(extra)) shQuote(extra), sprintf("child:%s,%d,%d", kind, shape[[1L]], shape[[2L]])), stdout = TRUE, stderr = FALSE))
  r <- strsplit(grep("^RESULT ", line, value = TRUE), " ", fixed = TRUE)[[1L]]
  case <- sprintf("%d members x %d epochs", shape[[1L]], shape[[2L]])
  label <- c(count = "count per epoch (taken today)", list = "list digest per epoch", sum = "sum digest per epoch",
    order_window = "a per-epoch sort of integers, for scale")[[kind]]
  note("sql", case, paste0(label, ", seconds"), round(as.numeric(r[[2L]]), 3))
  note("sql", case, paste0(label, ", peak working set MiB"), round(as.numeric(r[[3L]]) / 2^20, 1))
}

# --- join, append, size ---------------------------------------------------------
headers <- function(h, epochs) {
  ep <- (seq_len(h) - 1L) %/% max(1L, h %/% epochs)
  d <- vapply(seq_len(max(ep) + 1L), function(i) sha(sprintf("I%06d", i)), "")
  data.frame(run_id = "r", ts_utc = .POSIXct(1.7e9 + 60 * seq_len(h), tz = "UTC"), base_seq = seq_len(h), cells = 500L, holds = 400L,
    ep = ep, member_digest = d[ep + 1L], stringsAsFactors = FALSE)
}
plain <- c("run_id", "ts_utc", "base_seq", "cells", "holds")
for (shape in list(c(90L, 1L), c(252L, 4L), c(5000L, 100L), c(23400L, 1L), c(250000L, 1000L), c(1000000L, 2500L))) {
  h <- shape[[1L]]
  rows <- headers(h, shape[[2L]])
  case <- sprintf("%d headers, %d epochs", h, length(unique(rows$ep)))
  path <- tempfile(fileext = ".duckdb")
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
  ddl <- "(run_id VARCHAR, ts_utc TIMESTAMP, base_seq INTEGER NOT NULL, cells INTEGER NOT NULL, holds INTEGER NOT NULL%s, PRIMARY KEY(run_id, ts_utc))"
  DBI::dbExecute(con, paste("CREATE TABLE p0", sprintf(ddl, "")))
  DBI::dbExecute(con, paste("CREATE TABLE p1", sprintf(ddl, ", member_digest VARCHAR NOT NULL")))
  DBI::dbExecute(con, "CREATE TABLE e1(run_id VARCHAR, ts_utc TIMESTAMP, member_digest VARCHAR NOT NULL, PRIMARY KEY(run_id, ts_utc))")
  epoch_rows <- rows[!duplicated(rows$ep), c("run_id", "ts_utc", "member_digest")]
  if (h <= 23400L) {
    one <- function(t, x) stats::median(vapply(1:15, function(i) {
      DBI::dbExecute(con, paste("DELETE FROM", t)); DBI::dbBegin(con)
      start <- clock(); DBI::dbAppendTable(con, t, x); s <- clock() - start
      DBI::dbCommit(con); s
    }, 0))
    note("append", case, "headers without the column, ms", round(1000 * one("p0", rows[plain]), 2))
    note("append", case, "headers with the column (P), ms", round(1000 * one("p1", rows[c(plain, "member_digest")]), 2))
    note("append", case, "one more relation of epoch rows (E), ms", round(1000 * one("e1", epoch_rows), 2))
  }
  for (t in c("p0", "p1", "e1")) DBI::dbExecute(con, paste("DELETE FROM", t))
  DBI::dbAppendTable(con, "p0", rows[plain]); DBI::dbAppendTable(con, "p1", rows[c(plain, "member_digest")])
  DBI::dbAppendTable(con, "e1", epoch_rows)
  duckdb::duckdb_register(con, "dg_rows", data.frame(ep = unique(rows$ep), digest = unique(rows$member_digest)))
  duckdb::duckdb_register(con, "hep_rows", rows[c("ts_utc", "ep")])
  DBI::dbExecute(con, "CREATE TEMP TABLE dg AS SELECT * FROM dg_rows")
  DBI::dbExecute(con, "CREATE TEMP TABLE hep AS SELECT * FROM hep_rows")
  bad <- "COUNT(*) FILTER (WHERE c.member_digest IS DISTINCT FROM d.digest) AS differ"
  p <- paste("SELECT", bad, "FROM hep h JOIN p1 c ON c.ts_utc = h.ts_utc LEFT JOIN dg d ON d.ep = h.ep")
  e <- paste("SELECT", bad, "FROM hep h ASOF LEFT JOIN e1 c ON h.ts_utc >= c.ts_utc LEFT JOIN dg d ON d.ep = h.ep")
  base <- "SELECT COUNT(*) AS differ FROM hep h JOIN p0 c ON c.ts_utc = h.ts_utc LEFT JOIN dg d ON d.ep = h.ep WHERE d.ep IS NULL"
  stopifnot(DBI::dbGetQuery(con, p)$differ == 0, DBI::dbGetQuery(con, e)$differ == 0)
  note("join", case, "headers joined to their epoch, no commitment, ms", round(1000 * med(function() DBI::dbGetQuery(con, base), 1L, 7L), 2))
  note("join", case, "digest on the header row (P), ms", round(1000 * med(function() DBI::dbGetQuery(con, p), 1L, 7L), 2))
  note("join", case, "as-of join to epoch rows (E), ms", round(1000 * med(function() DBI::dbGetQuery(con, e), 1L, 7L), 2))
  if (h >= 250000L) {
    DBI::dbExecute(con, "CHECKPOINT")
    info <- function(t) DBI::dbGetQuery(con, sprintf("SELECT column_name, compression, block_id FROM pragma_storage_info('%s') WHERE segment_type <> 'VALIDITY'", t))
    column <- info("p1"); column <- column[column$column_name == "member_digest", ]
    note("size", case, "digest column: compression", paste(unique(column$compression), collapse = "+"))
    note("size", case, "digest column: blocks of 256 KiB", length(unique(column$block_id)))
    note("size", case, "header table without the column: blocks", length(unique(info("p0")$block_id)))
    note("size", case, "header table with the column: blocks", length(unique(info("p1")$block_id)))
  }
  DBI::dbDisconnect(con, shutdown = TRUE)
  unlink(c(path, paste0(path, ".wal")))
}

result <- do.call(rbind, out)
result$duckdb <- as.character(utils::packageVersion("duckdb"))
file <- file.path(out_dir, sprintf("commitment_cost_duckdb%s.csv", result$duckdb[[1L]]))
utils::write.csv(result, file, row.names = FALSE, fileEncoding = "UTF-8")
for (i in seq_len(nrow(result))) cat(sprintf("%-7s %-32s %-66s %s\n", result$part[[i]], result$case[[i]], result$measure[[i]], result$value[[i]]))
cat("Wrote", file, "\n")
