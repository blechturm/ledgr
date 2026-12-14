# Cut 43, LDG-3341: where the validation before commit runs, shown on one
# build. Prints one line per state; the same lines are expected from the base
# build and from the candidate, and other lines from a candidate whose two
# explicit validation calls are removed (ldg3341_gut.R).
#
#   Rscript ldg3341_witness.R --lib=<library holding ledgr>
#
# States. `registered`: a run registered and never executed. `no pulse`: a
# durable fold with no pulse, clean and with a stray stored row. `complete`
# and `stopped`: a run whose terminal write loses one hold row. `raised`: a
# fold that raises, clean and with its exception row stored under another
# sequence. A planted fault is made by wrapping the store's append.

here <- normalizePath(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])), winslash = "/")
source(file.path(here, "lib.R"))
suppressPackageStartupMessages(library(ledgr, lib.loc = c43_arg("lib")))
options(ledgr.debug = FALSE)
ns <- asNamespace("ledgr")
env <- new.env()
sys.source(file.path(here, "..", "..", "..", "tests", "testthat", "helper-data.R"), envir = env)
zero <- ledgr::ledgr_cost_zero()
hold <- function(ctx, params) ctx$hold()

say <- function(state, ...) cat(sprintf("%-30s %s\n", state, paste0(...)))
outcome <- function(expr) tryCatch({
  force(expr)
  "returned"
}, error = function(e) sprintf("error %s: %s", class(e)[[1L]], substr(gsub("\\s+", " ", conditionMessage(e)), 1L, 70L)))
# What the store holds for a run: its status, logical count, stored rows and
# the digest of its summary row.
stored <- function(path, id) {
  q <- function(sql) env$store_rows(path, sql, list(id))
  summary <- q("SELECT * FROM run_diagnostic_summary WHERE run_id = ?")
  sprintf("status %s, coverage %s, stored rows %d and %d, ledger %d, summary %s (decisions %s)",
    paste(q("SELECT status FROM runs WHERE run_id = ?")$status, collapse = ""),
    paste(q("SELECT logical_count FROM run_diagnostic_coverage WHERE run_id = ?")$logical_count, collapse = ""),
    q("SELECT count(*) AS n FROM run_diagnostics WHERE run_id = ?")$n,
    q("SELECT count(*) AS n FROM run_diagnostic_implicit WHERE run_id = ?")$n,
    q("SELECT count(*) AS n FROM ledger_events WHERE run_id = ?")$n,
    substr(c43_sha(c43_lines(summary)), 1L, 12L), paste(summary$decisions, collapse = ""))
}
rebind <- function(name, f) {
  unlockBinding(name, ns)
  assign(name, f, envir = ns)
  lockBinding(name, ns)
}
# Whether the validation runs after a fold's exception row is stored: its
# refusal there is swallowed in favour of the fold's own error, so the call
# itself is what can be observed.
seen <- new.env()
seen$exception <- FALSE
seen$after <- 0L
local({
  append <- get("ledgr_store_append", envir = ns)
  rebind("ledgr_store_append", function(con, name, value) {
    if (identical(name, "run_diagnostics") && any(value$outcome %in% "error")) seen$exception <- TRUE
    append(con, name, value)
  })
  validate <- get("ledgr_diagnostic_require_coverage", envir = ns)
  rebind("ledgr_diagnostic_require_coverage", function(...) {
    if (seen$exception) seen$after <- seen$after + 1L
    validate(...)
  })
})
# Wraps the store's append for the length of `expr`.
planted <- function(change, expr) {
  original <- get("ledgr_store_append", envir = ns)
  rebind("ledgr_store_append", function(con, name, value) original(con, name, change(name, value)))
  on.exit(rebind("ledgr_store_append", original), add = TRUE)
  force(expr)
}
drop_hold <- function(name, value) {
  if (identical(name, "run_diagnostic_implicit") && any(is.na(value$execution_seq))) value[-which(is.na(value$execution_seq))[[1L]], , drop = FALSE] else value
}
shift_exception <- function(name, value) {
  if (identical(name, "run_diagnostics") && any(value$outcome %in% "error")) value$diagnostic_seq <- value$diagnostic_seq + 5L
  value
}
bars <- function(prices) ledgr::ledgr_snapshot_from_df(env$constant_bars(prices), db_path = tempfile(fileext = ".duckdb"))
finish <- function(snapshot, id, state, result) {
  ledgr::ledgr_snapshot_close(snapshot)
  say(state, result)
  say("", stored(snapshot$db_path, id))
}

# registered: a run registered and never executed.
local({
  snapshot <- bars(list(AAA = c(10, 11, 12)))
  exp <- ledgr::ledgr_experiment(snapshot, hold, opening = ledgr::ledgr_opening(cash = 1000), cost_model = zero)
  clean <- ledgr::ledgr_run(exp, run_id = "clean")
  con <- DBI::dbConnect(duckdb::duckdb(), snapshot$db_path)
  result <- outcome(ns$ledgr_run_registration(con, cfg = clean$config, run_id = "registered", seed = NULL,
    snapshot_id = snapshot$snapshot_id, metric_context = ledgr::ledgr_metric_context()))
  DBI::dbDisconnect(con, shutdown = TRUE)
  close(clean)
  finish(snapshot, "registered", "registered", result)
})

# no pulse: a durable fold without a pulse, clean and with a stray stored row.
for (stray in c(FALSE, TRUE)) local({
  snapshot <- bars(list(A = c(10, 10), B = c(20, 20)))
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) stop("no callback is due"),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = zero)
  spec <- env$fold_input(exp, as.POSIXct(character(), tz = "UTC"))
  opened <- ns$ledgr_store_open(snapshot$db_path, mode = "open")
  con <- opened$con
  DBI::dbExecute(con, paste("INSERT INTO runs (run_id, created_at_utc, engine_version, config_json, config_hash, status)",
    "VALUES ('fold-input', ?, '0', '{}', 'h', 'CREATED')"), params = list(as.POSIXct("2020-01-01", tz = "UTC")))
  ns$ledgr_diagnostic_initialize_run(con, "fold-input")
  if (stray) DBI::dbAppendTable(con, "run_diagnostics", ns$ledgr_availability_diagnostic_row(run_id = "fold-input",
    diagnostic_seq = 1L, ts_utc = as.POSIXct("2020-01-01", tz = "UTC"), stage = "context", outcome = "passed", reason_code = "stray"))
  handler <- ns$ledgr_output_handler(ns$ledgr_output_sink_duckdb(con = con, run_id = "fold-input",
    run_wall_start = as.POSIXct("2020-01-01", tz = "UTC")))
  result <- outcome(ns$ledgr_fold_envelope(spec, handler))
  ns$ledgr_close_duckdb(opened$con, opened$drv)
  finish(snapshot, "fold-input", if (stray) "no pulse, stray stored row" else "no pulse", result)
})

# complete and stopped: the terminal write loses one hold row.
runs <- list(
  complete = function() ledgr::ledgr_experiment(bars(list(AAA = c(10, 11, 12), BBB = c(5, 5, 5))), function(ctx, params) {
    x <- ctx$hold()
    x[["AAA"]] <- 1
    x
  }, opening = ledgr::ledgr_opening(cash = 1000), cost_model = zero),
  stopped = function() ledgr::ledgr_experiment(env$availability_snapshot(list(AAA = c(10, NA, NA, 12), CLOCK = rep(1, 4))), hold,
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = zero))
for (kind in names(runs)) for (fault in c(FALSE, TRUE)) local({
  exp <- runs[[kind]]()
  bt <- NULL
  run <- function() bt <<- ledgr::ledgr_run(exp, run_id = kind)
  result <- outcome(if (fault) planted(drop_hold, run()) else run())
  read <- if (is.null(bt)) "" else sprintf("; a later read of the trace: %s", outcome(ledgr::ledgr_results(bt, "diagnostics")))
  if (!is.null(bt)) close(bt)
  finish(exp$snapshot, kind, paste0(kind, if (fault) ", one hold row lost" else ""), paste0(result, read))
})

# raised: the strategy fails on day four.
for (fault in c(FALSE, TRUE)) local({
  k <- 0:5
  ts <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * k
  snapshot <- ledgr::ledgr_snapshot_from_df(rbind(
    data.frame(instrument_id = "AAA", ts_utc = ts, open = 100 + k, high = 102 + k, low = 99 + k, close = 101 + k, volume = 1000),
    data.frame(instrument_id = "BBB", ts_utc = ts, open = 50 + k, high = 52 + k, low = 49 + k, close = 51 + k, volume = 1000)),
    db_path = tempfile(fileext = ".duckdb"))
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (substr(ctx$ts_utc, 1L, 10L) == "2020-01-04") stop("strategy failed on day 4")
    targets <- ctx$hold()
    targets[["AAA"]] <- 5
    targets
  }, opening = ledgr::ledgr_opening(cash = 10000, positions = c(BBB = 3), cost_basis = c(BBB = 50)), cost_model = zero)
  run <- function() close(ledgr::ledgr_run(exp, run_id = "raised"))
  seen$exception <- FALSE
  seen$after <- 0L
  result <- outcome(if (fault) planted(shift_exception, run()) else run())
  finish(snapshot, "raised", paste0("raised", if (fault) ", its row misnumbered" else ""),
    sprintf("%s; validated after the exception row: %s", result, if (seen$after > 0L) "yes" else "no"))
})
