# Usage: Rscript --vanilla probe.R <build> <out dir> <libraries root> [gut]
# <build> is 4bbd890d or v0.2.2; <libraries root> holds lib-<build>/ with an
# installed ledgr and a SOURCE_COMMIT.txt. Stores go to the session tempdir().
# Portable entry point (2026-12-29): the first recorded version named one
# machine's paths. The recorded CSVs are unchanged.
args <- commandArgs(TRUE)
stopifnot(length(args) >= 3L)
out <- args[2]
gut <- "gut" %in% args
lib <- normalizePath(file.path(args[3], paste0("lib-", args[1])), winslash = "/")
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
commit <- readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[1]
stopifnot(args[1] %in% c("4bbd890d", "v0.2.2"), dir.exists(out))
cat(commit, R.version.string, R.version$platform, "\n")
print(vapply(c("ledgr", "duckdb", "DBI"), function(x) as.character(packageVersion(x)), ""))
save_rows <- function(x, name) {
  write.csv(x, file.path(out, paste0(name, "-", args[1], ".csv")), row.names = FALSE)
}
ids <- c("AAA", "BBB")
pit <- ledgr_sim_pit_inputs(ids, from = "2024-01-02", to = "2024-01-12", seed = 7L, cases = character())
when <- as.POSIXct("2023-12-01", tz = "UTC")
members <- data.frame(instrument_id = ids, effective_from = when, knowledge_time = when,
                      source = c("one", "two"), set_id = c("set_a", "Set_B"))
facts <- ledgr_facts(
  ledgr_facts_sessions(pit$sessions, venue_id = "DEMO_VENUE", knowledge = "evidenced", timezone = "UTC"),
  ledgr_facts_membership_snapshots(members, universe_id = "U", complete = TRUE))
path <- tempfile(fileext = ".duckdb")
snap <- ledgr_snapshot_from_df(pit$bars, instruments_df = pit$instruments, db_path = path,
                               snapshot_id = "tie", facts = facts)
strategy <- function(ctx, params) {
  target <- ctx$flat()
  cat("AXIS", names(target), "\n")
  target
}
probe <- function(locale, run) {
  stopifnot(nzchar(Sys.setlocale("LC_COLLATE", locale)))
  resolved <- ledgr_facts_resolve(snap, "membership", "U", at = min(pit$bars$ts_utc))$rows
  ex <- ledgr_experiment(snap, strategy, opening = ledgr_opening(cash = 1e6),
                         cost_model = ledgr_cost_zero(), universe = ledgr_universe_members("U"))
  lines <- capture.output(bt <- ledgr_run(ex, run_id = run))
  on.exit(close(bt))
  axis <- trimws(sub("^AXIS ", "", grep("^AXIS ", lines, value = TRUE)))
  d <- as.data.frame(ledgr_results(bt, "diagnostics"))
  d <- d[d$stage == "decision", ]
  stopifnot(length(axis) == nrow(d), nrow(resolved) == 1L)
  ix <- match(paste(axis, d$ts_utc), paste(pit$bars$instrument_id, pit$bars$ts_utc))
  data.frame(locale, run, root = ledgr_snapshot_info(snap)$snapshot_hash,
             first_resolved = resolved$instrument_id, ts = as.numeric(d$ts_utc),
             seq = d$diagnostic_seq, axis, axis_close = sprintf("%.17g", pit$bars$close[ix]),
             decoded = d$instrument_id, price = sprintf("%.17g", d$price))
}
first <- probe("C", "run1")
second <- probe("English_United States.utf8", "run2")
save_rows(rbind(first, second), "holds")
ledgr_snapshot_close(snap)
if (args[1] == "v0.2.2") quit(save = "no")
fixed <- function(ctx, params) {
  x <- ctx$flat()
  x[1L] <- 1
  x
}
plain <- ledgr_snapshot_from_df(pit$bars, instruments_df = pit$instruments, db_path = path,
                                snapshot_id = "plain", facts = ledgr_facts(
                                  ledgr_facts_sessions(pit$sessions, venue_id = "DEMO_VENUE",
                                                       knowledge = "evidenced", timezone = "UTC")))
make <- function(cash = 1e6) ledgr_experiment(plain, fixed, opening = ledgr_opening(cash = cash),
                                              cost_model = ledgr_cost_zero())
book <- ledgr_run(make(), run_id = "Alpha")
other <- ledgr_run(make(2e6), run_id = "alpha")
close(other)
con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
reopen <- function() {
  bt <- ledgr_run_open(snap, "run2")
  on.exit(close(bt))
  d <- ledgr_results(bt, "diagnostics")
  paste(d$instrument_id[d$stage == "decision"], collapse = "/")
}
observe <- function(expr) tryCatch(expr, error = function(e) class(e)[1])
control <- ledgr_results(book, "equity")
print(DBI::dbGetQuery(con, paste("SELECT run_id, sum(holds) AS omitted, sum(cells) AS cells",
                               "FROM run_diagnostic_pulses GROUP BY run_id ORDER BY run_id ASC")))
inspect <- function(sql) {
  DBI::dbExecute(con, sql)
  # Independent projection on a scratch store, after public execution.
  # Gut only the explicit direction. Do not edit the installed product.
  check <- DBI::dbGetQuery(con, paste(
    "SELECT ts_utc, equity FROM equity_curve WHERE encode(run_id) = encode('Alpha') ORDER BY ts_utc",
    if (gut) "" else "ASC"))
  r <- observe(ledgr_results(book, "returns"))
  e <- observe(ledgr_results(book, "equity"))
  data.frame(sql, universe = paste(make()$universe, collapse = "/"),
             run2 = observe(reopen()), equity = if (is.character(e)) e else nrow(e),
             min_drawdown = if (is.data.frame(e)) sprintf("%.17g", min(e$drawdown)) else NA,
             returns = if (is.character(r)) r else nrow(r),
             first_day = if (is.data.frame(r)) as.character(as.Date(r$ts_utc[1])) else NA,
             jan03_return = if (is.data.frame(r))
               sprintf("%.17g", r$period_return[as.Date(r$ts_utc) == "2024-01-03"]) else NA,
             key_matches = DBI::dbGetQuery(con, "SELECT count(*) n FROM runs WHERE run_id='Alpha'")$n,
             explicit_matches = identical(check$ts_utc, control$ts_utc) &&
               identical(check$equity, control$equity))
}
settings <- c("SET default_order='ASC'", "SET default_order='DESC'", "RESET default_order",
              "SET default_collation='nocase'", "RESET default_collation")
save_rows(do.call(rbind, lapply(settings, inspect)), "settings")
v <- DBI::dbGetQuery(con, paste(
  "SELECT ts_utc, close, sum(close ORDER BY ts_utc ASC) OVER",
  "(ORDER BY ts_utc ASC ROWS UNBOUNDED PRECEDING) AS total",
  "FROM snapshot_bars WHERE snapshot_id='plain' AND instrument_id='AAA' ORDER BY ts_utc ASC"))
save_rows(data.frame(ts = as.numeric(v$ts_utc), close = sprintf("%a", v$close),
                     r = sprintf("%a", vapply(seq_len(nrow(v)), function(i) sum(v$close[1:i]), 0)),
                     sql = sprintf("%a", v$total)), "prefix")
# Inspect the default driver's retained R object without using it for a product read.
fetch <- function(copies) {
  q <- DBI::dbSendQuery(con, paste(
    "SELECT instrument_id, ts_utc + i * INTERVAL '30 days' AS stamp, open, high, low, close, volume",
    "FROM snapshot_bars CROSS JOIN range(?) t(i) WHERE snapshot_id='plain'",
    "ORDER BY instrument_id ASC, stamp ASC"), params = list(copies))
  on.exit(DBI::dbClearResult(q))
  state <- function() data.frame(copies, fetched = q@env$rows_fetched,
    frame = is.data.frame(q@env$resultset), retained = nrow(q@env$resultset),
    bytes = as.numeric(object.size(q@env$resultset)))
  before <- state()
  invisible(DBI::dbFetch(q, n = 10000L))
  rbind(before, state())
}
save_rows(rbind(fetch(5000L), fetch(10000L)), "fetch")
DBI::dbDisconnect(con, shutdown = TRUE)
close(book)
ledgr_snapshot_close(plain)
ledgr_snapshot_close(snap)
cat("peak MiB", ps::ps_memory_info()[["peak_wset"]] / 2^20, "\n")
