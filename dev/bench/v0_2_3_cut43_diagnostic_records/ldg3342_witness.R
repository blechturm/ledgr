# Cut 43, LDG-3342: what the store holds in each state of a run under codec
# rule 2, and that a fault planted in the terminal write or at attempt
# initialization is refused before the fold commits. Prints one line per state
# and one line of stored counts. The refusals on a read are the suite's
# (test-persistence-fold-evidence.R); ldg3342_gut.R removes one detector.
#
#   Rscript ldg3342_witness.R --lib=<library holding ledgr>
#
# A planted fault is made by wrapping the store's append.

here <- normalizePath(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])), winslash = "/")
source(file.path(here, "lib.R"))
suppressPackageStartupMessages(library(ledgr, lib.loc = c43_arg("lib")))
options(ledgr.debug = FALSE)
ns <- asNamespace("ledgr")
env <- new.env()
sys.source(file.path(here, "..", "..", "..", "tests", "testthat", "helper-data.R"), envir = env)
zero <- ledgr::ledgr_cost_zero()

say <- function(state, ...) cat(sprintf("%-44s %s\n", state, paste0(...)))
outcome <- function(expr) tryCatch({
  force(expr)
  "returned"
}, error = function(e) sprintf("error %s: %s", class(e)[[1L]], substr(gsub("\\s+", " ", conditionMessage(e)), 1L, 60L)))
# What the store holds for a run. `stray` anchors are anchors whose event is
# not a position-affecting ledger event of the run; `next` is the sequence the
# next stored row would take, which passes the last stored row where the
# trace ends in rebuilt holds.
stored <- function(path, id) {
  n <- function(sql) env$store_rows(path, sql, list(id))[[1L]]
  count <- function(table, where = "") n(sprintf("SELECT COUNT(*) FROM %s WHERE run_id = ?%s", table, where))
  con <- DBI::dbConnect(duckdb::duckdb(), path, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  sprintf(paste("status %s, coverage %s, last stored row %d, next %d; stored rows %d, pairs %d, headers %d (holds %d);",
    "anchors %d/%d/%d (opening/P1/P4), stray %d; ledger %d opening, %d fill or disposition"),
    paste(n("SELECT status FROM runs WHERE run_id = ?"), collapse = ""),
    paste(n("SELECT logical_count FROM run_diagnostic_coverage WHERE run_id = ?"), collapse = ""),
    as.integer(n(paste("SELECT GREATEST(COALESCE((SELECT MAX(diagnostic_seq) FROM run_diagnostics WHERE run_id = $1), 0),",
      "COALESCE((SELECT MAX(execution_seq) FROM run_diagnostic_implicit WHERE run_id = $1), 0))"))),
    as.integer(ns$ledgr_diagnostic_next_seq(con, id)),
    count("run_diagnostics"), count("run_diagnostic_implicit"), count("run_diagnostic_pulses"),
    n("SELECT COALESCE(SUM(holds), 0) FROM run_diagnostic_pulses WHERE run_id = ?"),
    count("run_diagnostic_anchors", " AND phase = 0"), count("run_diagnostic_anchors", " AND phase = 1"),
    count("run_diagnostic_anchors", " AND phase = 4"),
    n(paste("SELECT COUNT(*) FROM run_diagnostic_anchors a WHERE a.run_id = ? AND NOT EXISTS (SELECT 1 FROM ledger_events e",
      "WHERE e.run_id = a.run_id AND e.event_seq = a.event_seq AND e.instrument_id = a.instrument_id",
      "AND (e.position_delta <> 0 OR e.event_type = 'DISPOSITION'))")),
    count("ledger_events", " AND source = 'opening_position'"),
    count("ledger_events", " AND event_type IN ('FILL', 'DISPOSITION')"))
}
rebind <- function(name, f) {
  unlockBinding(name, ns)
  assign(name, f, envir = ns)
  lockBinding(name, ns)
}
planted <- function(change, expr) {
  original <- get("ledgr_store_append", envir = ns)
  rebind("ledgr_store_append", function(con, name, value) original(con, name, change(name, value)))
  on.exit(rebind("ledgr_store_append", original), add = TRUE)
  force(expr)
}
# One row less of a table, or of one phase of the anchors.
lose <- function(table, phase = NULL) function(name, value) {
  if (!identical(name, table)) return(value)
  hit <- if (is.null(phase)) seq_len(nrow(value)) else which(value$phase == phase)
  if (length(hit)) value[-hit[[1L]], , drop = FALSE] else value
}
bars <- function(prices) ledgr::ledgr_snapshot_from_df(env$constant_bars(prices), db_path = tempfile(fileext = ".duckdb"))
finish <- function(snapshot, id, state, result) {
  ledgr::ledgr_snapshot_close(snapshot)
  say(state, result)
  say("", stored(snapshot$db_path, id))
}
buy_one <- function(ctx, params) {
  x <- ctx$hold()
  x[["AAA"]] <- 1
  x
}
held <- ledgr::ledgr_opening(cash = 1000, positions = c(BBB = 3), cost_basis = c(BBB = 5))

# complete: an opening position in BBB, one fill of AAA; clean and with one
# row lost on its way into the store.
faults <- list(clean = NULL, "a header lost in the write" = lose("run_diagnostic_pulses"),
  "a pair lost in the write" = lose("run_diagnostic_implicit"),
  "the fill's anchor lost in the write" = lose("run_diagnostic_anchors", 4L),
  "the opening anchor lost at initialization" = lose("run_diagnostic_anchors", 0L),
  # The fold's own summary (the attempt's empty one has no decision).
  "the summary lost in the write" = function(name, value) {
    if (identical(name, "run_diagnostic_summary") && value$decisions[[1L]] > 0) value[0L, , drop = FALSE] else value
  },
  "the summary's hash changed in the write" = function(name, value) {
    if (identical(name, "run_diagnostic_summary") && value$decisions[[1L]] > 0) value$summary_hash <- "damaged"
    value
  })
for (fault in names(faults)) local({
  exp <- ledgr::ledgr_experiment(bars(list(AAA = c(10, 11, 12, 13), BBB = c(5, 5, 5, 5))), buy_one, opening = held, cost_model = zero)
  bt <- NULL
  run <- function() bt <<- ledgr::ledgr_run(exp, run_id = "complete")
  result <- outcome(if (is.null(faults[[fault]])) run() else planted(faults[[fault]], run()))
  if (!is.null(bt)) close(bt)
  finish(exp$snapshot, "complete", paste0("complete, ", fault), result)
})

# weekly: a hold decided once a week over ten days. In the write, the header's
# time is moved onto the next day's bar (a scheduled skip), or the first
# stored row's time is moved a day before the run. Every count stays as it
# was: the stored row after a header's block names its pulse, and a physical
# row's recording time is its decision time.
weekly <- list("its header's time moved a day" = function(name, value) {
  if (identical(name, "run_diagnostic_pulses")) value$ts_utc <- value$ts_utc + 86400
  value
}, "its first row's time moved a day back" = function(name, value) {
  if (identical(name, "run_diagnostics") && any(value$diagnostic_seq == 1L)) {
    value$ts_utc[value$diagnostic_seq == 1L] <- value$ts_utc[value$diagnostic_seq == 1L] - 86400
  }
  value
})
for (fault in names(weekly)) local({
  exp <- ledgr::ledgr_experiment(env$availability_snapshot(list(AAA = rep(10, 10))), function(ctx, params) ctx$hold(),
    schedule = ledgr::ledgr_schedule_week_start(), opening = ledgr::ledgr_opening(cash = 1000), cost_model = zero)
  bt <- NULL
  result <- outcome(planted(weekly[[fault]], bt <<- ledgr::ledgr_run(exp, run_id = "weekly")))
  if (!is.null(bt)) close(bt)
  finish(exp$snapshot, "weekly", paste0("weekly hold, ", fault), result)
})

# stopped: a valuation stop on the second pulse; clean and with its header lost.
for (fault in c(FALSE, TRUE)) local({
  exp <- ledgr::ledgr_experiment(env$availability_snapshot(list(AAA = c(10, NA, NA, 12), CLOCK = rep(1, 4))),
    function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = zero)
  bt <- NULL
  run <- function() bt <<- ledgr::ledgr_run(exp, run_id = "stopped")
  result <- outcome(if (fault) planted(lose("run_diagnostic_pulses"), run()) else run())
  if (!is.null(bt)) close(bt)
  finish(exp$snapshot, "stopped", paste0("stopped", if (fault) ", a header lost in the write" else ", clean"), result)
})

# raised, then restarted: the strategy fails on the third pulse after a fill;
# the failed attempt keeps its opening posting and anchor and nothing of the
# fold; the second attempt replaces both.
local({
  snapshot <- bars(list(AAA = c(10, 11, 12, 13), BBB = c(5, 5, 5, 5)))
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (isTRUE(getOption("c43.fail")) && substr(ctx$ts_utc, 1L, 10L) == "2020-01-03") stop("strategy failed on day 3")
    x <- ctx$hold()
    x[["AAA"]] <- 1
    x
  }, opening = held, cost_model = zero)
  options(c43.fail = TRUE)
  result <- outcome(close(ledgr::ledgr_run(exp, run_id = "raised")))
  say("raised after a fill", result)
  say("", stored(snapshot$db_path, "raised"))
  options(c43.fail = FALSE)
  result <- outcome(close(ledgr::ledgr_run(exp, run_id = "raised")))
  finish(snapshot, "raised", "the same run, second attempt", result)
})

# preparation failure: a feature that fails before the fold starts.
local({
  snapshot <- bars(list(AAA = c(10, 11, 12), BBB = c(5, 5, 5)))
  feature <- ledgr::ledgr_indicator("early", requires_bars = 1L, fn = function(window) stop("preparation failed"))
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), features = list(feature), opening = held, cost_model = zero)
  result <- outcome(close(ledgr::ledgr_run(exp, run_id = "early")))
  finish(snapshot, "early", "preparation fails", result)
})

# zero openings: positions configured as zero and negative zero post nothing.
local({
  snapshot <- bars(list(AAA = c(10, 11, 12), BBB = c(5, 5, 5), CCC = c(7, 7, 7)))
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 1000, positions = c(AAA = 0, BBB = 3, CCC = -0), cost_basis = c(AAA = 10, BBB = 5, CCC = 7)),
    cost_model = zero)
  result <- outcome(close(ledgr::ledgr_run(exp, run_id = "zero")))
  finish(snapshot, "zero", "openings of zero, three and negative zero", result)
  # Sequence allocation over header tails: the same trace cut after its last
  # block, which is all holds, inside a transaction that is rolled back.
  con <- DBI::dbConnect(duckdb::duckdb(), snapshot$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  tail <- DBI::dbGetQuery(con, "SELECT MAX(base_seq + cells) AS t FROM run_diagnostic_pulses WHERE run_id = 'zero'")$t
  DBI::dbBegin(con)
  DBI::dbExecute(con, "DELETE FROM run_diagnostics WHERE run_id = 'zero' AND diagnostic_seq > ?", params = list(tail))
  last <- DBI::dbGetQuery(con, "SELECT MAX(diagnostic_seq) AS s FROM run_diagnostics WHERE run_id = 'zero'")$s
  say("the same trace cut after its last hold block", sprintf("last header tail %d, last stored row %d, next %d",
    as.integer(tail), as.integer(last), as.integer(ns$ledgr_diagnostic_next_seq(con, "zero"))))
  DBI::dbRollback(con)
})

# no pulse: a durable fold without a pulse.
local({
  snapshot <- bars(list(A = c(10, 10), B = c(20, 20)))
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) stop("no callback is due"),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = zero)
  spec <- env$fold_input(exp, as.POSIXct(character(), tz = "UTC"))
  opened <- ns$ledgr_store_open(snapshot$db_path, mode = "open")
  con <- opened$con
  DBI::dbExecute(con, paste("INSERT INTO runs (run_id, created_at_utc, engine_version, config_json, config_hash, status)",
    "VALUES ('fold-input', ?, '0', '{}', 'h', 'CREATED')"), params = list(as.POSIXct("2020-01-01", tz = "UTC")))
  ns$ledgr_diagnostic_initialize_run(con, "fold-input")
  handler <- ns$ledgr_output_handler(ns$ledgr_output_sink_duckdb(con = con, run_id = "fold-input",
    run_wall_start = as.POSIXct("2020-01-01", tz = "UTC")))
  result <- outcome(ns$ledgr_fold_envelope(spec, handler))
  ns$ledgr_close_duckdb(opened$con, opened$drv)
  finish(snapshot, "fold-input", "no pulse", result)
})
