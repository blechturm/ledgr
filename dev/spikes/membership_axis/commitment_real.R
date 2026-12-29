# WS132 readiness: what the accepted membership digest costs beside a real
# unscheduled run, measured on a registered private input before any product
# change. Three stages, each in its own fresh process:
#
#   run      copies the registered store, runs Cut 43's unscheduled experiment
#            on the copy and records the validation the fold runs before
#            commit (seconds and process peak at its entry and exit), as
#            Cut 43's own watch does.
#   commit   plays the publication side: resolves each membership epoch of the
#            stored run through the product's axis query, computes the
#            accepted digest in R and keeps one digest per decision header
#            in the private work directory.
#   compare  plays a verification site, cold: loads the kept digests into a
#            temporary table and runs the comparison a cut would fold into
#            the validation (digest of the list SQL resolves, per header,
#            against the kept one). Seconds cold and warm, the process peak
#            at entry and exit of the first call, the axis query alone for
#            the floor, and a damaged digest as the positive control.
#
# Usage:
#   Rscript --vanilla dev/spikes/membership_axis/commitment_real.R <stage>
#     <ledgr library> <registry csv> <work dir> <out dir>
#
# <registry csv> is a local input registry in the form Cut 43's protocol
# reads (schema, fixture, path, id, root, universe, source); the row of the
# loaded build's store schema and fixture `sharadar` is used. <work dir> is a
# private directory: the store copy and the kept digests stay there. Only
# aggregates reach <out dir>, as ws132_<stage>_<source>.csv. Nothing in the
# product changes and the registered store is only copied.
#
# The digest is the accepted one: lowercase hex SHA-256 of the tag
# "ledgr:membership-axis:1", a line feed, then for each member in the order
# shown its UTF-8 byte length in decimal, a colon and its bytes.

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 5L, a[[1L]] %in% c("run", "commit", "compare"))
stage <- a[[1L]]
lib <- normalizePath(a[[2L]], winslash = "/")
Sys.setenv(CUT43_INPUTS = normalizePath(a[[3L]], winslash = "/"))
work <- a[[4L]]
out_dir <- a[[5L]]
if (!dir.exists(work)) dir.create(work, recursive = TRUE)
stopifnot(dir.exists(work), dir.exists(out_dir))
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
repo <- normalizePath(file.path(dirname(script), "..", "..", ".."), winslash = "/")
source(file.path(repo, "dev", "bench", "timing", "protocols",
                 "cut43-diagnostic-records-1", "workloads.R"))
options(ledgr.debug = FALSE)
ns <- asNamespace("ledgr")
internal <- function(name) get(name, envir = ns)
build <- substr(trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]]), 1L, 8L)
input <- cut43_input("sharadar")
store <- file.path(work, "working.duckdb")
kept <- file.path(work, "kept_digests.rds")
peak <- function() unname(ps::ps_memory_info()[["peak_wset"]])
mib <- function(bytes) round(bytes / 2^20, 1)

tag <- "ledgr:membership-axis:1"
sha <- function(text) digest::digest(charToRaw(enc2utf8(text)), algo = "sha256", serialize = FALSE)
list_digest <- function(ids) {
  sha(paste0(tag, "\n", if (length(ids)) paste0(nchar(ids, type = "bytes"), ":", ids, collapse = "") else ""))
}
empty_digest <- "9a1efa23634224562d127a4111ca02381e43b950ce56cb56911cd045ee986bd2"
stopifnot(identical(list_digest(character()), empty_digest))
sql_digest <- paste0("sha256('", tag, "' || chr(10) || COALESCE(string_agg(",
  "CAST(strlen(instrument_id) AS VARCHAR) || ':' || instrument_id, '' ORDER BY ordinal ASC), ''))")

rows <- list()
note <- function(measure, value) {
  rows[[length(rows) + 1L]] <<- data.frame(stage = stage, measure = measure,
    value = as.character(value), stringsAsFactors = FALSE)
  cat(sprintf("%-8s %-58s %s\n", stage, measure, value))
}
finish <- function() {
  head <- data.frame(stage = stage,
    measure = c("ledgr build", "store schema", "duckdb", "input source label"),
    value = c(build, input$schema, as.character(utils::packageVersion("duckdb")), input$source),
    stringsAsFactors = FALSE)
  utils::write.csv(rbind(head, do.call(rbind, rows)),
    file.path(out_dir, sprintf("ws132_%s_%s.csv", stage, input$source)), row.names = FALSE)
}

# The run's membership axis through the product's own query.
axis_of <- function(snapshot) {
  con <- internal("ledgr_snapshot_connection")(snapshot)$con
  meta <- internal("ledgr_diagnostic_run_axis")(con, "ws132")
  axis <- internal("ledgr_diagnostic_register")(con, "ws132_axis_", meta$axis)
  list(con = con, release = axis$release,
       cte = internal("ledgr_diagnostic_axis_cte")(con, meta, axis$relation))
}

if (identical(stage, "run")) {
  if (file.exists(store)) stop("The work directory already holds a store copy.")
  if (!file.copy(input$path, store)) stop("The registered store was not copied.")
  log <- cut43_watch()
  snapshot <- cut43_open(store, input)
  exp <- cut43_experiment(snapshot, input, TRUE, "long", "none")
  t0 <- cut43_clock()
  bt <- ledgr::ledgr_run(exp, params = list(n = 10L), seed = 420L, run_id = "ws132")
  seconds <- cut43_clock() - t0
  v <- cut43_validation(log)
  equity <- ledgr::ledgr_results(bt, "equity")
  fills <- ledgr::ledgr_results(bt, "fills")
  close(bt)
  ledgr::ledgr_snapshot_close(snapshot)
  note("unscheduled run, seconds", round(seconds, 2))
  note("pulses", nrow(equity))
  note("fills", nrow(fills))
  note("validation calls", v[["validation_calls"]])
  note("validation before commit, seconds (longest call)", round(v[["validation_s"]], 3))
  note("process peak at validation entry, MiB", mib(v[["validation_peak_in_bytes"]]))
  note("process peak at validation exit, MiB", mib(v[["validation_peak_out_bytes"]]))
  note("process peak at the end, MiB", mib(peak()))
  note("store after the run, MiB", mib(file.info(store)$size))
  finish()
}

if (identical(stage, "commit")) {
  snapshot <- ledgr::ledgr_snapshot_open(store, input$id, verify = TRUE)
  x <- axis_of(snapshot)
  t0 <- cut43_clock()
  dict <- DBI::dbGetQuery(x$con, paste0("WITH ", x$cte,
    " SELECT CAST(ep AS VARCHAR) AS ep, ordinal, instrument_id FROM dict ORDER BY 1 ASC, ordinal ASC"))
  headers <- DBI::dbGetQuery(x$con, paste0("WITH ", x$cte,
    " SELECT ts_utc, CAST(ep AS VARCHAR) AS ep FROM hx ORDER BY ts_utc ASC"))
  read_s <- cut43_clock() - t0
  lists <- split(dict$instrument_id, dict$ep)
  t0 <- cut43_clock()
  digests <- vapply(lists, list_digest, "")
  digest_s <- cut43_clock() - t0
  at <- match(headers$ep, names(digests))
  member_digest <- ifelse(is.na(at), empty_digest, digests[at])
  saveRDS(data.frame(ts_utc = headers$ts_utc, member_digest = unname(member_digest),
                     stringsAsFactors = FALSE), kept)
  x$release()
  ledgr::ledgr_snapshot_close(snapshot)
  note("decision headers", nrow(headers))
  note("membership epochs with members", length(lists))
  note("headers with an empty member list", sum(is.na(at)))
  note("members per epoch, median", stats::median(lengths(lists)))
  note("members per epoch, max", max(lengths(lists)))
  note("epoch-member rows (the dictionary)", nrow(dict))
  note("reading the dictionary and headers, seconds", round(read_s, 3))
  note("accepted digest of every epoch in R, seconds", round(digest_s, 3))
  finish()
}

if (identical(stage, "compare")) {
  snapshot <- ledgr::ledgr_snapshot_open(store, input$id, verify = TRUE)
  x <- axis_of(snapshot)
  duckdb::duckdb_register(x$con, "ws132_kept", readRDS(kept))
  DBI::dbExecute(x$con, "CREATE OR REPLACE TEMP TABLE ws132_commit AS SELECT ts_utc, member_digest FROM ws132_kept")
  duckdb::duckdb_unregister(x$con, "ws132_kept")
  compare <- paste0("WITH ", x$cte, ", dg AS (SELECT ep, ", sql_digest, " AS digest FROM dict GROUP BY ep) ",
    "SELECT COUNT(*) FILTER (WHERE c.member_digest IS DISTINCT FROM COALESCE(d.digest, '", empty_digest, "')) AS differ, ",
    "COUNT(c.ts_utc) AS committed, COUNT(*) AS headers ",
    "FROM hx h LEFT JOIN temp.ws132_commit c ON c.ts_utc = h.ts_utc LEFT JOIN dg d ON d.ep IS NOT DISTINCT FROM h.ep")
  axis_only <- paste0("WITH ", x$cte, " SELECT COUNT(*) AS headers, SUM(member_n) AS cells FROM hx")
  timed <- function(sql) { t0 <- cut43_clock(); got <- DBI::dbGetQuery(x$con, sql); list(s = cut43_clock() - t0, got = got) }
  peak_in <- peak()
  first <- timed(compare)
  peak_out <- peak()
  later <- vapply(1:5, function(i) timed(compare)$s, 0)
  floor <- vapply(1:5, function(i) timed(axis_only)$s, 0)
  note("headers compared", first$got$headers)
  note("headers with a kept digest", first$got$committed)
  note("headers whose digest differs", first$got$differ)
  note("comparison, first call in a fresh process, seconds", round(first$s, 3))
  note("comparison, later calls, median seconds", round(stats::median(later), 3))
  note("the axis query alone, median seconds", round(stats::median(floor), 3))
  note("process peak at entry of the first comparison, MiB", mib(peak_in))
  note("process peak at exit of the first comparison, MiB", mib(peak_out))
  # Positive control: one damaged digest must be counted, and no other.
  DBI::dbExecute(x$con, paste("UPDATE temp.ws132_commit SET member_digest = repeat('0', 64)",
    "WHERE ts_utc = (SELECT MIN(ts_utc) FROM temp.ws132_commit)"))
  note("headers that differ after damaging one kept digest", timed(compare)$got$differ)
  x$release()
  ledgr::ledgr_snapshot_close(snapshot)
  finish()
  if (first$got$differ != 0 || first$got$committed != first$got$headers) quit(save = "no", status = 1L)
}
