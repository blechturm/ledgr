# Probe for the diagnostic-records seed v2 (2026-12-13). What does the
# diagnostic validation cost on its own, as a first read of a stored run
# pays it, and does a DuckDB memory limit or thread count bound it?
# Aggregates only: counts, seconds, MiB. Run from the repository root with an
# installed build; CUT36_INPUTS names the private input registry the timing
# harness uses. One measurement per line, not a timing record.
#   Rscript dev/spikes/diagnostic_records/seed_v2_probe/check_probe.R make  <library> <work dir> <scheduled|unscheduled>
#   Rscript dev/spikes/diagnostic_records/seed_v2_probe/check_probe.R check <library> <work dir> <memory limit|default> <threads|default>
#   Rscript dev/spikes/diagnostic_records/seed_v2_probe/check_probe.R batched <library> <work dir> <pulses per range, 0 = all> <bars: all|range>
#   Rscript dev/spikes/diagnostic_records/seed_v2_probe/check_probe.R reduced <library> <work dir> <rows: all|d1|fills> <session check: keep|drop>
# "make" runs the full-history Sharadar cell once and keeps its store in the
# work folder. "check" opens that store read-only in a fresh process and
# calls ledgr_diagnostic_require_coverage() once. "batched" runs the
# decision-order query over consecutive ranges of pulses.
a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) >= 4L)
mode <- a[[1L]]; lib <- a[[2L]]; work <- a[[3L]]
Sys.setenv(LEDGR_INTERNAL_DEBUG = "0")
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
options(ledgr.debug = FALSE)
ns <- asNamespace("ledgr")
path <- file.path(work, "working.duckdb")
peak <- function() unname(ps::ps_memory_info()[["peak_wset"]]) / 2^20

if (identical(mode, "make")) {
  unscheduled <- identical(a[[4L]], "unscheduled")
  env <- new.env()
  sys.source("dev/bench/timing/protocols/cut41-reading-removals-2/workloads.R", envir = env)
  inputs <- utils::read.csv(Sys.getenv("CUT36_INPUTS"), stringsAsFactors = FALSE)
  input <- inputs[inputs$schema == get("ledgr_experiment_store_schema_version", envir = ns) &
    inputs$fixture == "sharadar", , drop = FALSE]
  stopifnot(nrow(input) == 1L)
  unlink(work, recursive = TRUE); dir.create(work, recursive = TRUE)
  stopifnot(file.copy(input$path, path))
  snapshot <- ledgr_snapshot_open(path, input$id, verify = TRUE)
  exp <- ledgr_experiment(snapshot, env$cut36_momentum, features = list(ledgr_ind_returns(252L)),
    opening = ledgr_opening(1e6),
    schedule = if (unscheduled) NULL else ledgr_schedule_month_start(),
    universe = ledgr_universe_members(input$universe),
    valuation_policy = ledgr_valuation_stale(5L), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(exp, params = list(n = 10L), seed = 420L)
  writeLines(bt$run_id, file.path(work, "run_id.txt"))
  try(close(bt), silent = TRUE)
  ledgr_snapshot_close(snapshot)
  invisible(gc())
  con <- DBI::dbConnect(duckdb::duckdb(), path, read_only = TRUE)
  n <- DBI::dbGetQuery(con, paste(
    "SELECT (SELECT COUNT(*) FROM run_diagnostic_implicit) AS compact,",
    "(SELECT COUNT(*) FROM run_diagnostics) AS full_rows,",
    "(SELECT COUNT(*) FROM snapshot_bars) AS bars"))
  DBI::dbDisconnect(con, shutdown = TRUE)
  cat(sprintf("CHECK_PROBE sharadar %s: stored; compact rows %d, full rows %d, sealed bars %d\n",
    a[[4L]], n$compact, n$full_rows, n$bars))
} else if (identical(mode, "check")) {
  stopifnot(length(a) == 5L)
  limit <- a[[4L]]; threads <- a[[5L]]
  run_id <- readLines(file.path(work, "run_id.txt"))[[1L]]
  con <- DBI::dbConnect(duckdb::duckdb(), path, read_only = TRUE)
  spill <- file.path(work, "spill"); dir.create(spill, showWarnings = FALSE)
  DBI::dbExecute(con, sprintf("SET temp_directory = '%s'", spill))
  if (!identical(limit, "default")) DBI::dbExecute(con, sprintf("SET memory_limit = '%s'", limit))
  if (!identical(threads, "default")) DBI::dbExecute(con, sprintf("SET threads = %d", as.integer(threads)))
  set <- DBI::dbGetQuery(con, "SELECT current_setting('memory_limit') AS m, current_setting('threads') AS t")
  before <- peak()
  t0 <- proc.time()[["elapsed"]]
  outcome <- tryCatch({
    get("ledgr_diagnostic_require_coverage", envir = ns)(con, run_id)
    "passes"
  }, error = function(e) paste("refuses:", class(e)[[1L]]))
  secs <- proc.time()[["elapsed"]] - t0
  cat(sprintf("CHECK_PROBE   memory limit %s, threads %s: %.2f s, peak working set %.0f -> %.0f MiB, %s\n",
    set$m, set$t, secs, before, peak(), outcome))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else if (identical(mode, "batched")) {
  # The decision-order query alone (the largest of the validation's queries),
  # run over consecutive ranges of pulses. Temporary views of the same names
  # shadow the two trace tables (and optionally the sealed bars) so that the
  # package's own unmodified query sees one range at a time. Each call
  # re-reads the run's configuration, so the seconds are an upper bound.
  stopifnot(length(a) == 5L)
  per <- as.integer(a[[4L]]); bars <- a[[5L]]
  run_id <- readLines(file.path(work, "run_id.txt"))[[1L]]
  con <- DBI::dbConnect(duckdb::duckdb(), path, read_only = TRUE)
  times <- DBI::dbGetQuery(con,
    "SELECT DISTINCT epoch(ts_utc) AS s FROM run_diagnostic_implicit ORDER BY 1")$s
  if (per <= 0L) per <- length(times)
  starts <- seq.int(1L, length(times), by = per)
  check <- get("ledgr_diagnostic_decision_order_bad", envir = ns)
  db <- as.character(DBI::dbQuoteIdentifier(con,
    DBI::dbGetQuery(con, "SELECT current_database() AS d")$d[[1L]]))
  before <- peak(); bad <- 0L
  t0 <- proc.time()[["elapsed"]]
  for (s in starts) {
    lo <- times[[s]]; hi <- times[[min(length(times), s + per - 1L)]]
    range <- sprintf("WHERE epoch(ts_utc) BETWEEN %.0f AND %.0f", lo, hi)
    for (tab in c("run_diagnostic_implicit", "run_diagnostics", if (identical(bars, "range")) "snapshot_bars")) {
      DBI::dbExecute(con, sprintf("CREATE OR REPLACE TEMP VIEW %s AS SELECT * FROM %s.main.%s %s", tab, db, tab, range))
    }
    bad <- bad + nrow(check(con, run_id))
  }
  secs <- proc.time()[["elapsed"]] - t0
  cat(sprintf("CHECK_PROBE   decision-order query in %d ranges of up to %d pulses, bars %s: %.2f s, peak working set %.0f -> %.0f MiB, bad rows %d\n",
    length(starts), per, bars, secs, before, peak(), bad))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else if (identical(mode, "reduced")) {
  # What would today's row checks cost on the rows a redesigned store keeps?
  # A temporary view shadows the compact table with a subset: all rows, the
  # rows D1 keeps (no zero-position clean hold) or the fills alone. The
  # association query (copied from ledgr_diagnostic_require_coverage) and
  # the package's decision-order query then run once. "session drop"
  # replaces the decision-order query's session-existence expression with
  # TRUE. Verdicts are not read: the queries are not written for a reduced
  # store, so this is a cost proxy only.
  stopifnot(length(a) == 5L)
  rows <- a[[4L]]; session <- a[[5L]]
  stopifnot(rows %in% c("all", "d1", "fills"), session %in% c("keep", "drop"))
  run_id <- readLines(file.path(work, "run_id.txt"))[[1L]]
  con <- DBI::dbConnect(duckdb::duckdb(), path, read_only = TRUE)
  db <- as.character(DBI::dbQuoteIdentifier(con,
    DBI::dbGetQuery(con, "SELECT current_database() AS d")$d[[1L]]))
  keep <- c(all = "TRUE", fills = "execution_seq IS NOT NULL",
    d1 = "NOT (execution_seq IS NULL AND \"target\" = 0 AND position_before = 0)")[[rows]]
  DBI::dbExecute(con, sprintf(
    "CREATE OR REPLACE TEMP VIEW run_diagnostic_implicit AS SELECT * FROM %s.main.run_diagnostic_implicit WHERE %s", db, keep))
  kept <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM run_diagnostic_implicit")$n
  if (identical(session, "drop")) {
    suppressMessages(trace("ledgr_diagnostic_db_get_query", where = ns, print = FALSE, tracer = quote({
      statement <- sub("EXISTS \\(SELECT 1 FROM snapshot_sessions.*AS session_ok", "TRUE AS session_ok", statement)
    })))
  }
  association <- paste0(
    "SELECT DISTINCT i.run_id FROM run_diagnostic_implicit i ",
    "JOIN runs r ON r.run_id = i.run_id ",
    "LEFT JOIN snapshot_bars b ON b.snapshot_id = r.snapshot_id ",
    "AND b.instrument_id = i.instrument_id AND b.ts_utc = i.ts_utc ",
    "LEFT JOIN ledger_events e ON e.run_id = i.run_id AND e.event_seq = i.event_seq ",
    "WHERE i.run_id IN (?) AND (",
    "i.decision_mark_source <> 'current_close' OR i.decision_mark_age <> 0 OR ",
    "b.ts_utc IS NULL OR b.close IS DISTINCT FROM i.decision_price OR ",
    "(i.execution_seq IS NOT NULL AND (",
    "e.event_seq IS NULL OR e.event_type <> 'FILL' OR ",
    "e.instrument_id IS DISTINCT FROM i.instrument_id OR ",
    "e.ts_utc IS DISTINCT FROM i.execution_ts_utc OR ",
    "e.qty IS DISTINCT FROM i.fill_quantity OR ",
    "e.price IS DISTINCT FROM i.fill_price OR ",
    "i.position_after IS DISTINCT FROM (i.position_before + e.position_delta) OR ",
    "i.target IS DISTINCT FROM i.position_after OR ",
    "i.decision_seq >= i.execution_seq)) OR ",
    "(i.execution_seq IS NULL AND (i.target IS DISTINCT FROM i.position_before OR ",
    "i.position_after IS DISTINCT FROM i.position_before))) ",
    "ORDER BY i.run_id LIMIT 1")
  before <- peak()
  t0 <- proc.time()[["elapsed"]]
  a_bad <- nrow(DBI::dbGetQuery(con, association, params = list(run_id)))
  t1 <- proc.time()[["elapsed"]]
  after_association <- peak()
  invisible(get("ledgr_diagnostic_decision_order_bad", envir = ns)(con, run_id))
  t2 <- proc.time()[["elapsed"]]
  cat(sprintf("CHECK_PROBE   rows %s (%d kept), session check %s: association %.2f s to %.0f MiB (bad %d), decision order %.2f s to %.0f MiB; both %.2f s, peak working set %.0f -> %.0f MiB\n",
    rows, kept, session, t1 - t0, after_association, a_bad, t2 - t1, peak(), t2 - t0, before, peak()))
  DBI::dbDisconnect(con, shutdown = TRUE)
} else {
  stop("mode must be make, check, batched or reduced")
}
