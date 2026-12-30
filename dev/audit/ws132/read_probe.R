# Where the read cost of LDG-3458 sits: later history and later point reads
# of the Cut 43 unscheduled run, timed in one process on one installed build,
# as the build does them and, where the build has it, with the R view check
# switched off in the loaded namespace. Preparation only; shared machine.
#
# Usage: Rscript dev/audit/ws132/read_probe.R <ledgr library> <registry csv> <work dir>
#          --protocol=<Cut 43 protocol folder>
a <- commandArgs(trailingOnly = TRUE)
lib <- normalizePath(a[[1L]], winslash = "/")
Sys.setenv(CUT43_INPUTS = normalizePath(a[[2L]], winslash = "/", mustWork = TRUE))
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
options(ledgr.debug = FALSE)
protocol <- sub("^--protocol=", "", grep("^--protocol=", a, value = TRUE))
source(file.path(protocol, "workloads.R"))
build <- substr(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]], 1L, 8L)
work <- file.path(a[[3L]], paste0("probe-", build, "-", format(Sys.time(), "%H%M%S")))
dir.create(work, recursive = TRUE)
on.exit(unlink(work, recursive = TRUE), add = TRUE)
input <- cut43_input("sharadar")
path <- file.path(work, "working.duckdb")
stopifnot(file.copy(input$path, path))
snapshot <- cut43_open(path, input)
bt <- ledgr::ledgr_run(cut43_experiment(snapshot, input, TRUE, "long", "none"), params = list(n = 10L), seed = 420L,
                       run_id = "cut43")
requests <- cut43_requests(as.data.frame(ledgr::ledgr_results(bt, "ledger")), ledgr::ledgr_results(bt, "equity")$ts_utc)
one <- requests$instrument_id[requests$read == "history"][[1L]]
at <- as.POSIXct(requests$ts_utc[requests$read == "point"], tz = "UTC", format = "%Y-%m-%dT%H:%M:%SZ")
reads <- list(
  history = function(i) ledgr::ledgr_run_explain(bt, one),
  point = function(i) ledgr::ledgr_run_explain(bt, requests$instrument_id[requests$read == "point"][[i]], at[[i]]),
  full = function(i) ledgr::ledgr_results(bt, "diagnostics"))
timed <- function(label) {
  for (name in names(reads)) {
    n <- if (name == "point") length(at) else 5L
    invisible(reads[[name]](1L))                       # the first read of a kind is not a later read
    s <- vapply(seq_len(n), function(i) {
      t0 <- as.numeric(Sys.time())
      invisible(reads[[name]](i))
      as.numeric(Sys.time()) - t0
    }, 0)
    cat(sprintf("%s | %-28s | later %-7s | median %.3f s | min %.3f | max %.3f | n %d\n",
                build, label, name, stats::median(s), min(s), max(s), n))
  }
}
timed("as built")
if ("--profile" %in% a) {
  # Where a later history read spends its time, by function, three reads.
  prof <- tempfile()
  Rprof(prof, interval = 0.005)
  for (i in 1:3) invisible(reads$history(1L))
  Rprof(NULL)
  top <- summaryRprof(prof)$by.total
  print(utils::head(top[order(-top$total.time), c("total.time", "self.time")], 40L))
}
if ("--point-parts" %in% a) {
  # The statement of a point read, in parts, on a second connection: the
  # stored rows alone (the former pre-read), the membership resolution, the
  # header with its digests, the held nonmembers, the proof alone, and the
  # whole statement as built. Median of five each, for two requests.
  con <- DBI::dbConnect(duckdb::duckdb(), path)
  meta <- ledgr:::ledgr_diagnostic_run_axis(con, "cut43")
  axis <- ledgr:::ledgr_diagnostic_register(con, "probe_axis_", meta$axis)
  ids <- requests$instrument_id[requests$read == "point"]
  for (k in c(1L, 4L)) {
    ts <- sprintf("TIMESTAMP '%s'", format(at[[k]], "%Y-%m-%d %H:%M:%S", tz = "UTC"))
    filter <- sprintf(paste("WHERE run_id COLLATE C IN ('cut43') AND instrument_id COLLATE C = '%s'",
      "AND stage IN ('decision', 'execution') AND ((stage = 'decision' AND ts_utc = %s)",
      "OR (stage = 'execution' AND decision_ts_utc = %s))"), ids[[k]], ts, ts)
    logical <- ledgr:::ledgr_diagnostic_logical_sql(con)
    cte <- ledgr:::ledgr_diagnostic_axis_cte(con, meta, axis$relation, header_ts = at[[k]])
    whole <- ledgr:::ledgr_diagnostic_axis_cte(con, meta, axis$relation)
    holds <- ledgr:::ledgr_diagnostic_holds_cte(con, meta, axis$relation, instrument_id = ids[[k]], header_ts = at[[k]])
    # A candidate: for a point, only the sets and intervals eligible by its
    # pulse can decide its members. Tried here by editing the statement text.
    upto <- sub("FROM sets WHERE knowledge_time IS NOT NULL)",
      paste0("FROM sets WHERE knowledge_time IS NOT NULL AND GREATEST(effective_from, knowledge_time) <= ", ts, ")"),
      cte, fixed = TRUE)
    upto <- sub("AND m.knowledge_time IS NOT NULL), ",
      paste0("AND m.knowledge_time IS NOT NULL AND GREATEST(m.effective_from, m.knowledge_time) <= ", ts, "), "),
      upto, fixed = TRUE)
    stopifnot(!identical(upto, cte))
    same <- identical(DBI::dbGetQuery(con, paste0("WITH ", cte, " SELECT member_n, axis_digest, member_digest FROM hx")),
                      DBI::dbGetQuery(con, paste0("WITH ", upto, " SELECT member_n, axis_digest, member_digest FROM hx")))
    cat(sprintf("%s | point %d | sets up to the pulse give the same header digest: %s\n", build, k, same))
    parts <- list(
      "spans, sets up to the pulse" = paste0("WITH ", upto, " SELECT COUNT(*) FROM mspans"),
      "proof, sets up to the pulse" = paste0("WITH ", upto, ", unproved AS (SELECT MIN(h.ts_utc) AS ts_utc FROM hx h ",
        "LEFT JOIN (SELECT ts_utc, COUNT(*) AS n FROM extras GROUP BY ts_utc) x ON x.ts_utc = h.ts_utc ",
        "WHERE h.member_digest IS DISTINCT FROM h.axis_digest OR h.cells <> h.member_n + COALESCE(x.n, 0)) ",
        "SELECT ts_utc FROM unproved"),
      "stored rows only" = paste0("SELECT * FROM (", logical, ") logical ", filter, " ORDER BY diagnostic_seq ASC"),
      "anchors" = paste0("WITH ", cte, " SELECT COUNT(*) FROM arange"),
      "membership spans" = paste0("WITH ", cte, " SELECT COUNT(*) FROM mspans"),
      "header and digests" = paste0("WITH ", cte, " SELECT COUNT(*), MIN(axis_digest) FROM hx"),
      "held nonmembers" = paste0("WITH ", cte, " SELECT (SELECT COUNT(*) FROM extras), (SELECT COUNT(*) FROM hx)"),
      "proof alone" = paste0("WITH ", holds, " SELECT ts_utc FROM unproved"),
      "stored rows and proof" = paste0("WITH ", holds, " SELECT * FROM (", logical, ") logical ", filter,
        " UNION ALL BY NAME SELECT 0::INTEGER AS diagnostic_seq, ts_utc FROM unproved WHERE ts_utc IS NOT NULL",
        " ORDER BY diagnostic_seq ASC"),
      "as built" = paste0("WITH ", holds, " SELECT * FROM (", logical, " UNION ALL BY NAME SELECT * FROM holds) logical ",
        filter, " UNION ALL BY NAME SELECT 0::INTEGER AS diagnostic_seq, ts_utc FROM unproved WHERE ts_utc IS NOT NULL",
        " ORDER BY diagnostic_seq ASC"),
      "whole axis, every header" = paste0("WITH ", whole, " SELECT COUNT(*), MIN(axis_digest) FROM hx"))
    for (name in names(parts)) {
      rows <- nrow(DBI::dbGetQuery(con, parts[[name]]))
      s <- vapply(1:5, function(i) {
        t0 <- as.numeric(Sys.time())
        DBI::dbGetQuery(con, parts[[name]])
        as.numeric(Sys.time()) - t0
      }, 0)
      cat(sprintf("%s | point %d | %-26s | median %.3f s | min %.3f | rows %d\n", build, k, name, stats::median(s), min(s), rows))
    }
  }
  axis$release()
  DBI::dbDisconnect(con)
}
ns <- asNamespace("ledgr")
if (exists("ledgr_availability_require_axis", envir = ns, inherits = FALSE)) {
  unlockBinding("ledgr_availability_require_axis", ns)
  assign("ledgr_availability_require_axis", function(...) invisible(TRUE), envir = ns)
  lockBinding("ledgr_availability_require_axis", ns)
  timed("R view check off")
}
close(bt)
ledgr::ledgr_snapshot_close(snapshot)
