# Self-contained reproduction attempt with synthetic data only: bulk-append
# about 3.6 million rows whose five "fill" columns are NULL in ~98% of rows,
# inside one transaction, commit, and read the five columns back.
#   Rscript duck_synth.R <tries> [optimistic: true|false] [library with another duckdb, or ""] [pattern: scatter|runs|runs_jitter]
a <- commandArgs(trailingOnly = TRUE)
tries <- as.integer(a[[1L]])
optimistic <- if (length(a) >= 2L) a[[2L]] else "false"
if (length(a) >= 3L && nzchar(a[[3L]])) .libPaths(c(a[[3L]], .libPaths()))
pattern <- if (length(a) >= 4L) a[[4L]] else "scatter"
set.seed(1L)
pulses <- 7200L; width <- 503L; n <- pulses * width
is_fill <- logical(n)
if (identical(pattern, "scatter")) {
  # ten single filled rows at random places in every 503 rows
  is_fill[as.vector(vapply(seq_len(pulses), function(p) (p - 1L) * width + sample.int(width, 10L), integer(10L)))] <- TRUE
} else if (identical(pattern, "runs")) {
  # one block of 11 consecutive filled rows at the end of every 503 rows
  is_fill[as.vector(vapply(seq_len(pulses), function(p) p * width - 10:0, integer(11L)))] <- TRUE
} else if (identical(pattern, "runs_jitter")) {
  # blocks of 8 to 14 consecutive filled rows separated by 470 to 510 NULL rows
  at <- 0L
  while (at < n) {
    at <- at + sample(470:510, 1L); len <- sample(8:14, 1L)
    if (at + len > n) break
    is_fill[at + seq_len(len)] <- TRUE; at <- at + len
  }
} else stop("unknown pattern")
day <- as.POSIXct("2000-01-03 21:00:00", tz = "UTC") + 86400 * (rep(seq_len(pulses), each = width) - 1L)
na_where <- function(x) { x[!is_fill] <- NA; x }
data <- data.frame(
  run_id = "run-1",
  decision_seq = seq_len(n),
  execution_seq = na_where(n + seq_len(n)),
  decision_order = as.numeric(sample.int(1000000L, n, replace = TRUE)),
  ts_utc = day,
  instrument_id = rep(sprintf("I%04d", seq_len(width)), pulses),
  target = ifelse(is_fill, round(runif(n, 1, 500)), 0),
  position_before = 0,
  decision_price = round(runif(n, 5, 500), 2),
  decision_mark_source = "current_close",
  decision_mark_age = 0L,
  fill_quantity = na_where(round(runif(n, 1, 500))),
  fill_price = na_where(round(runif(n, 5, 500), 2)),
  execution_ts_utc = na_where(day + 86400),
  event_seq = na_where(seq_len(n)),
  position_after = 0,
  stringsAsFactors = FALSE
)
batches <- split(seq_len(n), (seq_len(n) - 1L) %/% 65536L)
ddl <- paste(
  "CREATE TABLE t(run_id VARCHAR, decision_seq INTEGER, execution_seq INTEGER,",
  "decision_order BIGINT NOT NULL, ts_utc TIMESTAMP NOT NULL, instrument_id VARCHAR NOT NULL,",
  "\"target\" DOUBLE NOT NULL, position_before DOUBLE NOT NULL, decision_price DOUBLE,",
  "decision_mark_source VARCHAR NOT NULL, decision_mark_age INTEGER, fill_quantity DOUBLE,",
  "fill_price DOUBLE, execution_ts_utc TIMESTAMP, event_seq INTEGER, position_after DOUBLE NOT NULL,",
  "PRIMARY KEY(run_id, decision_seq), UNIQUE(run_id, execution_seq))")
cols <- c("execution_seq", "fill_quantity", "fill_price", "execution_ts_utc", "event_seq")
path <- tempfile(fileext = ".duckdb")
failed <- 0L
cat(sprintf("SYNTH_START %s pattern=%s rows=%d fills=%d tries=%d optimistic=%s duckdb=%s\n", format(Sys.time(), "%H:%M:%S"),
  pattern, n, sum(is_fill), tries, optimistic, as.character(utils::packageVersion("duckdb"))))
for (k in seq_len(tries)) {
  unlink(c(path, paste0(path, ".wal")))
  drv <- duckdb::duckdb(dbdir = path, shared_home = FALSE)
  con <- DBI::dbConnect(drv)
  DBI::dbExecute(con, ddl)
  DBI::dbExecute(con, "CREATE INDEX t_instrument ON t(run_id, instrument_id, decision_seq)")
  DBI::dbExecute(con, sprintf("SET enable_optimistic_write = %s", optimistic))
  DBI::dbBegin(con)
  for (b in batches) DBI::dbAppendTable(con, "t", data[b, , drop = FALSE])
  DBI::dbCommit(con)
  bad <- vapply(cols, function(cl) tryCatch({
    DBI::dbGetQuery(con, sprintf("SELECT count(%s), sum(hash(%s)) FROM t", cl, cl)); ""
  }, error = function(e) substr(gsub("\\s+", " ", conditionMessage(e)), 1L, 90L)), "")
  if (any(nzchar(bad))) {
    failed <- failed + 1L
    cat(sprintf("SYNTH_FAIL try=%d %s columns=%s %s\n", k, format(Sys.time(), "%H:%M:%S"),
      paste(cols[nzchar(bad)], collapse = ","), bad[nzchar(bad)][[1L]]))
  }
  DBI::dbDisconnect(con); duckdb::duckdb_shutdown(drv)
  if (k %% 25L == 0L) cat(sprintf("SYNTH_PROGRESS try=%d %s failed=%d\n", k, format(Sys.time(), "%H:%M:%S"), failed))
}
unlink(c(path, paste0(path, ".wal")))
cat(sprintf("SYNTH_DONE pattern=%s optimistic=%s failed=%d of %d\n", pattern, optimistic, failed, tries))
