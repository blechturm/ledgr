# Cut 42 (LDG-3338): an initially empty store created through an installed
# build's own opener, populated with the made-up rows of duck_synth.R
# (pattern runs_jitter), checkpointed and closed. inventory.R then counts
# its compression in a fresh process. Made-up data only.
#   Rscript inventory_synth.R <library with ledgr> <new store file>
a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 2L, !file.exists(a[[2L]]))
lib <- normalizePath(a[[1L]], winslash = "/"); path <- a[[2L]]
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
stopifnot(identical(tolower(normalizePath(dirname(getNamespaceInfo(asNamespace("ledgr"), "path")), winslash = "/")),
  tolower(lib)))
set.seed(1L)
pulses <- 7200L; width <- 503L; n <- pulses * width
is_fill <- logical(n)
at <- 0L
while (at < n) {
  at <- at + sample(470:510, 1L); len <- sample(8:14, 1L)
  if (at + len > n) break
  is_fill[at + seq_len(len)] <- TRUE; at <- at + len
}
day <- as.POSIXct("2000-01-03 21:00:00", tz = "UTC") + 86400 * (rep(seq_len(pulses), each = width) - 1L)
na_where <- function(x) { x[!is_fill] <- NA; x }
data <- data.frame(
  run_id = "run-1", decision_seq = seq_len(n), execution_seq = na_where(n + seq_len(n)),
  decision_order = as.numeric(sample.int(1000000L, n, replace = TRUE)), ts_utc = day,
  instrument_id = rep(sprintf("I%04d", seq_len(width)), pulses),
  target = ifelse(is_fill, round(runif(n, 1, 500)), 0), position_before = 0,
  decision_price = round(runif(n, 5, 500), 2), decision_mark_source = "current_close",
  decision_mark_age = 0L, fill_quantity = na_where(round(runif(n, 1, 500))),
  fill_price = na_where(round(runif(n, 5, 500), 2)), execution_ts_utc = na_where(day + 86400),
  event_seq = na_where(seq_len(n)), position_after = 0, stringsAsFactors = FALSE
)
con <- ledgr::ledgr_db_init(path)
cat(sprintf("INVENTORY_SYNTH ledgr %s from %s, duckdb %s, disabled compression after open: '%s'\n",
  as.character(utils::packageVersion("ledgr")), basename(lib), as.character(utils::packageVersion("duckdb")),
  DBI::dbGetQuery(con, "SELECT current_setting('disabled_compression_methods') AS v")$v))
invisible(DBI::dbExecute(con, paste(
  "CREATE TABLE cut42_made_up(run_id VARCHAR, decision_seq INTEGER, execution_seq INTEGER,",
  "decision_order BIGINT NOT NULL, ts_utc TIMESTAMP NOT NULL, instrument_id VARCHAR NOT NULL,",
  "\"target\" DOUBLE NOT NULL, position_before DOUBLE NOT NULL, decision_price DOUBLE,",
  "decision_mark_source VARCHAR NOT NULL, decision_mark_age INTEGER, fill_quantity DOUBLE,",
  "fill_price DOUBLE, execution_ts_utc TIMESTAMP, event_seq INTEGER, position_after DOUBLE NOT NULL,",
  "PRIMARY KEY(run_id, decision_seq), UNIQUE(run_id, execution_seq))")))
invisible(DBI::dbBegin(con))
for (b in split(seq_len(n), (seq_len(n) - 1L) %/% 65536L)) DBI::dbAppendTable(con, "cut42_made_up", data[b, , drop = FALSE])
invisible(DBI::dbCommit(con))
invisible(DBI::dbExecute(con, "CHECKPOINT"))
DBI::dbDisconnect(con, shutdown = TRUE)
cat(sprintf("INVENTORY_SYNTH wrote %d rows, %d filled\n", n, sum(is_fill)))
