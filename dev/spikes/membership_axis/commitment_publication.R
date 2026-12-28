# Membership RFC, seed v2: what each representation adds to publishing and
# reading one durable book, measured beside real runs.
#
# Usage: Rscript --vanilla dev/spikes/membership_axis/commitment_publication.R <ledgr library> <out dir> [extra library]
#
# Exploratory: an installed build, disposable stores, serial, unpinned shared
# host. Medians of a few repeats; orders of magnitude, not records. Nothing
# in the product changes: candidate rows live in temporary tables on the
# store's own connection, and the comparisons read the product's axis query.
# Writes commitment_publication_<build>_duckdb<version>.csv.
#
# Two fixtures, each a durable trading book on a membership universe:
#   short   12 instruments, about 90 sessions, 3 member lists
#   wide    200 instruments, about 500 sessions, 24 member lists of 100
# Per fixture:
#   book        seconds of a warm durable run; its appends and their seconds
#   validation  the whole-trace validation the fold already runs before commit
#   compare     each candidate comparison statement, alone
#   write       E: one more append of epoch rows, in a transaction
#               P: the run's own header rows appended with and without a
#                  digest column, in a transaction
#   digest      the fold side in R: list digest per change; sum digest
#               (hash each instrument once, then four sums per change)

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) >= 2L)
lib <- normalizePath(a[[1L]], winslash = "/"); out_dir <- a[[2L]]
stopifnot(dir.exists(out_dir))
if (length(a) >= 3L) .libPaths(c(normalizePath(a[[3L]], winslash = "/"), .libPaths()))
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
build <- substr(trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]]), 1L, 8L)
ns <- asNamespace("ledgr")
internal <- function(name) get(name, envir = ns)
clock <- function() as.numeric(Sys.time())
med_ms <- function(fn, times = 9L) round(1000 * stats::median(vapply(seq_len(times), function(i) { s <- clock(); fn(); clock() - s }, 0)), 2)
sha <- function(text) digest::digest(charToRaw(enc2utf8(text)), algo = "sha256", serialize = FALSE)
list_digest <- function(ids) sha(if (length(ids) == 0L) "" else paste0(nchar(ids, type = "bytes"), ":", ids, collapse = ""))
limbs <- function(hex) matrix(strtoi(substring(rep(hex, each = 4L), c(1L, 6L, 11L, 16L), c(5L, 10L, 15L, 20L)), 16L), ncol = 4L, byrow = TRUE)
sum_of <- function(positions, table) sha(paste(sprintf("%.0f", colSums(as.numeric(seq_along(positions)) * table[positions, , drop = FALSE])), collapse = "."))
sql_list <- "sha256(COALESCE(string_agg(CAST(strlen(instrument_id) AS VARCHAR) || ':' || instrument_id, '' ORDER BY ordinal ASC), ''))"
sql_limbs <- paste(sprintf("CAST(('0x' || substr(sha256(instrument_id), %d, 5)) AS BIGINT) AS l%d", c(1L, 6L, 11L, 16L), 1:4), collapse = ", ")
sql_sum <- sprintf("sha256(concat_ws('.', %s))", paste(sprintf("CAST(COALESCE(SUM(d.ordinal * a.l%d), 0) AS VARCHAR)", 1:4), collapse = ", "))

out <- list()
note <- function(fixture, part, measure, value) {
  out[[length(out) + 1L]] <<- data.frame(fixture = fixture, part = part, measure = measure, value = as.character(value), stringsAsFactors = FALSE)
  cat(sprintf("%-6s %-11s %-62s %s\n", fixture, part, measure, value))
}
trade <- function(ctx, params) {
  target <- ctx$flat()
  target[ctx$buyable] <- 1
  target
}

observe <- function(fixture, n_inst, to, lists, size) {
  ids <- sprintf("I%04d", seq_len(n_inst))
  pit <- ledgr_sim_pit_inputs(ids, from = "2023-01-03", to = to, seed = 7L, cases = character())
  days <- sort(unique(pit$bars$ts_utc))
  starts <- days[unique(round(seq(1, length(days), length.out = lists + 1L)))[seq_len(lists)]]
  members <- do.call(rbind, lapply(seq_len(lists), function(i) {
    when <- if (i == 1L) as.POSIXct("2022-12-01", tz = "UTC") else starts[[i]] - 86400
    data.frame(instrument_id = ids[((seq_len(size) + (i - 1L) * max(1L, size %/% 10L) - 1L) %% n_inst) + 1L],
      effective_from = when, knowledge_time = when, source = "probe", set_id = sprintf("s%03d", i), stringsAsFactors = FALSE)
  }))
  facts <- ledgr_facts(ledgr_facts_sessions(pit$sessions, venue_id = "DEMO_VENUE", knowledge = "evidenced", timezone = "UTC"),
    ledgr_facts_membership_snapshots(members, universe_id = "U", complete = TRUE))
  path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(pit$bars, instruments_df = pit$instruments, db_path = path, snapshot_id = "pub", facts = facts)
  on.exit({ try(ledgr_snapshot_close(snapshot), silent = TRUE); unlink(c(path, paste0(path, ".wal"))) }, add = TRUE)
  experiment <- function() ledgr_experiment(snapshot, trade, opening = ledgr_opening(cash = 1e7), cost_model = ledgr_cost_zero(),
    universe = ledgr_universe_members("U"))

  # book: warm runs, with the store appends of the last one counted.
  appends <- new.env(); appends$n <- 0L; appends$seconds <- 0; appends$started <- 0
  one <- function(i) { s <- clock(); bt <- ledgr_run(experiment(), run_id = sprintf("book_%02d", i)); close(bt); clock() - s }
  one(1L)
  warm <- vapply(2:5, one, 0)
  suppressMessages(trace("ledgr_store_append", where = ns, print = FALSE,
    tracer = bquote({ e <- .(appends); e$n <- e$n + 1L; e$started <- as.numeric(Sys.time()) }),
    exit = bquote({ e <- .(appends); e$seconds <- e$seconds + as.numeric(Sys.time()) - e$started })))
  traced <- one(6L)
  suppressMessages(untrace("ledgr_store_append", where = ns))
  note(fixture, "book", "warm durable run, seconds (median of 4)", round(stats::median(warm), 3))
  note(fixture, "book", "store appends in one warm run", appends$n)
  note(fixture, "book", "seconds inside those appends", round(appends$seconds, 3))

  con <- internal("ledgr_snapshot_connection")(snapshot)$con
  run_id <- "book_05"
  meta <- internal("ledgr_diagnostic_run_axis")(con, run_id)
  axis <- internal("ledgr_diagnostic_register")(con, "ws3_axis_", meta$axis)
  on.exit(axis$release(), add = TRUE)
  cte <- internal("ledgr_diagnostic_axis_cte")(con, meta, axis$relation)
  headers <- DBI::dbGetQuery(con, paste0("WITH ", cte, " SELECT h.ts_utc, h.base_seq, h.cells, h.holds, h.ep, ",
    "COALESCE(string_agg(d.instrument_id, ' ' ORDER BY d.ordinal ASC), '') AS members ",
    "FROM hx h LEFT JOIN dict d ON d.ep IS NOT DISTINCT FROM h.ep GROUP BY ALL ORDER BY h.ts_utc ASC"))
  shown <- strsplit(headers$members, " ", fixed = TRUE)
  change <- c(TRUE, headers$members[-1L] != headers$members[-nrow(headers)])
  note(fixture, "book", "decision headers", nrow(headers))
  note(fixture, "book", "member lists (epochs)", sum(change))
  note(fixture, "book", "members per list, median", stats::median(lengths(shown[change])))

  # digest: the fold side.
  note(fixture, "digest", "list digest, all changes of the run, ms", med_ms(function() vapply(shown[change], list_digest, "")))
  key <- sort(unique(unlist(shown)), method = "radix")
  note(fixture, "digest", "sum digest: hash every member instrument once, ms", med_ms(function() vapply(key, sha, ""), 5L))
  table <- limbs(vapply(key, sha, ""))
  sum_all <- function() vapply(shown[change], function(ids) sum_of(match(ids, key), table), "")
  note(fixture, "digest", "sum digest, all changes of the run, ms", med_ms(sum_all))
  rows <- data.frame(run_id = run_id, ts_utc = headers$ts_utc, base_seq = headers$base_seq, cells = headers$cells, holds = headers$holds,
    list_digest = vapply(shown[change], list_digest, "")[cumsum(change)], sum_digest = sum_all()[cumsum(change)], stringsAsFactors = FALSE)
  duckdb::duckdb_register(con, "ws3_rows", cbind(rows, epoch_start = change))
  DBI::dbExecute(con, "CREATE OR REPLACE TEMP TABLE ws3_commit_p AS SELECT ts_utc, list_digest, sum_digest FROM ws3_rows")
  DBI::dbExecute(con, "CREATE OR REPLACE TEMP TABLE ws3_commit_e AS SELECT ts_utc, list_digest, sum_digest FROM ws3_rows WHERE epoch_start")
  duckdb::duckdb_unregister(con, "ws3_rows")

  # validation: what the fold already runs before commit.
  logical <- DBI::dbGetQuery(con, internal("ledgr_sql")(con, "SELECT logical_count FROM {run}run_diagnostic_coverage WHERE run_id = ?"),
    params = list(run_id))$logical_count
  note(fixture, "validation", "whole-trace validation today, ms", med_ms(function() internal("ledgr_diagnostic_validate_run")(con, run_id, logical)))

  # compare: each candidate statement alone; all must report no difference.
  compare <- function(layout, kind) {
    join <- if (layout == "P") "JOIN temp.ws3_commit_p c ON c.ts_utc = h.ts_utc" else
      "ASOF LEFT JOIN (SELECT *, LEAD(ts_utc) OVER (ORDER BY ts_utc ASC) AS next_ts FROM temp.ws3_commit_e) c ON h.ts_utc >= c.ts_utc"
    dg <- if (kind == "list") paste0("dg AS (SELECT ep, ", sql_list, " AS digest FROM dict GROUP BY ep)") else
      paste0("al AS (SELECT axis_pos, ", sql_limbs, " FROM ax), ",
        "dg AS (SELECT d.ep, ", sql_sum, " AS digest FROM dict d JOIN al a ON a.axis_pos = d.axis_pos GROUP BY d.ep)")
    sql <- paste0("WITH ", cte, ", ", dg, " SELECT COUNT(*) FILTER (WHERE c.", kind, "_digest IS DISTINCT FROM d.digest) AS differ, ",
      "COUNT(*) AS headers FROM hx h ", join, " LEFT JOIN dg d ON d.ep IS NOT DISTINCT FROM h.ep")
    stopifnot(DBI::dbGetQuery(con, sql)$differ == 0)
    med_ms(function() DBI::dbGetQuery(con, sql))
  }
  axis_only <- paste0("WITH ", cte, " SELECT COUNT(*) AS headers, SUM(member_n) AS cells FROM hx")
  note(fixture, "compare", "the axis query alone (headers and member counts), ms", med_ms(function() DBI::dbGetQuery(con, axis_only)))
  note(fixture, "compare", "P, sum digest: digest on the header row, ms", compare("P", "sum"))
  note(fixture, "compare", "P, list digest, ms", compare("P", "list"))
  note(fixture, "compare", "E, sum digest: as-of join with successor, ms", compare("E", "sum"))
  note(fixture, "compare", "E, list digest: as-of join with successor, ms", compare("E", "list"))

  # write: appends inside a transaction on the store's connection.
  DBI::dbExecute(con, "CREATE OR REPLACE TEMP TABLE ws3_e(run_id VARCHAR, first_ts_utc TIMESTAMP, digest VARCHAR NOT NULL, PRIMARY KEY(run_id, first_ts_utc))")
  DBI::dbExecute(con, "CREATE OR REPLACE TEMP TABLE ws3_p0(run_id VARCHAR, ts_utc TIMESTAMP, base_seq INTEGER NOT NULL, cells INTEGER NOT NULL, holds INTEGER NOT NULL, PRIMARY KEY(run_id, ts_utc))")
  DBI::dbExecute(con, "CREATE OR REPLACE TEMP TABLE ws3_p1(run_id VARCHAR, ts_utc TIMESTAMP, base_seq INTEGER NOT NULL, cells INTEGER NOT NULL, holds INTEGER NOT NULL, member_digest VARCHAR NOT NULL, PRIMARY KEY(run_id, ts_utc))")
  append_ms <- function(table, frame) round(1000 * stats::median(vapply(1:15, function(i) {
    DBI::dbExecute(con, paste("DELETE FROM temp.", table, sep = "")); DBI::dbBegin(con)
    s <- clock(); DBI::dbAppendTable(con, DBI::Id(catalog = "temp", table = table), frame); took <- clock() - s
    DBI::dbCommit(con); took
  }, 0)), 2)
  plain <- rows[c("run_id", "ts_utc", "base_seq", "cells", "holds")]
  note(fixture, "write", "E: one more append, the epoch rows, ms",
    append_ms("ws3_e", data.frame(run_id = run_id, first_ts_utc = rows$ts_utc[change], digest = rows$sum_digest[change])))
  note(fixture, "write", "the header append as today, ms", append_ms("ws3_p0", plain))
  note(fixture, "write", "P: the header append with the digest column, ms", append_ms("ws3_p1", cbind(plain, member_digest = rows$sum_digest)))
  invisible(NULL)
}

observe("short", 12L, "2023-05-12", 3L, 8L)
observe("wide", 200L, "2024-12-20", 24L, 100L)
result <- do.call(rbind, out)
result$build <- build
result$duckdb <- as.character(utils::packageVersion("duckdb"))
file <- file.path(out_dir, sprintf("commitment_publication_%s_duckdb%s.csv", build, result$duckdb[[1L]]))
utils::write.csv(result, file, row.names = FALSE, fileEncoding = "UTF-8")
cat("Wrote", file, "\n")
