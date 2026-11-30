# The finalisation topic's refusals whose literal message neither contracts.md
# nor a pin gate record carries, made on the pin by capture.R. Each case
# builds its own input and makes the call that tests/testthat/
# test-fold-finalisation.R makes (LTB-0810, LTB-0812, LTB-0813).
day <- function(k) as.Date("2020-01-01") + k - 1L
at <- function(k, time = "16:00:00") as.POSIXct(paste(day(k), time), tz = "UTC")

# Equity rows of run `run_id` on sessions `index`, shifted by `offset`.
rows <- function(index, run_id = "prefix-run", offset = 0) {
  v <- index + offset
  data.frame(run_id = run_id, ts_utc = at(index), cash = 1000 + v, positions_value = 10 + v, equity = 1010 + 2 * v,
             realized_pnl = v, unrealized_pnl = 10 + v)
}
calendar <- list(pulses_posix = at(1:5))
merge <- function(prior, current, end = 5L) {
  ledgr:::ledgr_run_equity_prefix_merge(prior, current, "prefix-run", calendar, calendar$pulses_posix[[end]])
}
conflicting <- function() {
  x <- rows(3:5)
  x$cash[[1L]] <- x$cash[[1L]] + 1
  x
}
out_of_calendar <- function() {
  x <- rows(3:5)
  x$ts_utc[[3L]] <- x$ts_utc[[3L]] + 86400 * 10
  x
}

cases <- list(
  # The pin's s5_reopen_incomplete input (A has no bars from session 5; a
  # one-session horizon that refuses), run once to INCOMPLETE; with its
  # completion row deleted, the repeat refuses.
  reopen_missing_completion = function() {
    k <- 1:10
    closes <- list(A = 30 + k / 4, B = 45 - k / 5, C = 12 + (k %% 3))
    closes$A[5:10] <- NA
    bars <- do.call(rbind, lapply(names(closes), function(id) {
      j <- which(!is.na(closes[[id]]))
      data.frame(ts_utc = at(j), instrument_id = id, open = closes[[id]][j], high = closes[[id]][j] + 1,
                 low = closes[[id]][j] - 1, close = closes[[id]][j], volume = 1000)
    }))
    d <- day(1:10)
    sessions <- ledgr::ledgr_facts_sessions(data.frame(session_date = d, status = "open", session_open = "09:30:00",
      session_close = "16:00:00", knowledge_time = as.POSIXct(d, tz = "UTC") - 1), venue_id = "XNYS")
    path <- tempfile("s5_reopen_incomplete-", fileext = ".duckdb")
    ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(closes)),
      facts = ledgr::ledgr_facts(sessions), price_basis = "split_adjusted", db_path = path, snapshot_id = "s5_reopen_incomplete"))
    snapshot <- ledgr::ledgr_snapshot_open(path, "s5_reopen_incomplete")
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    strategy <- function(ctx, params) {
      target <- ctx$hold()
      if (identical(ctx$ts_utc, "2020-01-02T16:00:00Z")) target[["A"]] <- 5
      if (identical(ctx$ts_utc, "2020-01-03T16:00:00Z")) target[["C"]] <- if (stats::runif(1L) > 0.5) 3 else 2
      if (identical(ctx$ts_utc, "2020-01-04T16:00:00Z")) target[["B"]] <- 2
      if (identical(ctx$ts_utc, "2020-01-07T16:00:00Z")) target[["A"]] <- 1
      target
    }
    experiment <- ledgr::ledgr_experiment(snapshot, strategy,
      opening = ledgr::ledgr_opening(cash = 5000, positions = c(A = 3), cost_basis = c(A = 28)),
      cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(1L, exhausted = "refuse"))
    close(ledgr::ledgr_run(experiment, run_id = "s5-reopen", seed = 8L))
    DBI::dbExecute(ledgr:::get_connection(snapshot), "DELETE FROM run_completion WHERE run_id = 's5-reopen'")
    ledgr::ledgr_run(experiment, run_id = "s5-reopen", seed = 8L)
  },
  merge_conflicting_duplicate = function() merge(rows(1:3), conflicting()),
  merge_missing_pulse = function() merge(rows(1:2), rows(4:5)),
  merge_extra_pulse = function() merge(rows(1:2), rows(3:4), 3L),
  merge_not_monotone = function() merge(rows(1:2), rows(c(4L, 3L, 5L))),
  merge_out_of_calendar = function() merge(rows(1:2), out_of_calendar()),
  merge_foreign_run = function() merge(rows(1:2), rows(3:5, run_id = "another-run")),
  # A scratch store holding two equity rows of a RUNNING run; the current
  # prefix conflicts on the overlapping pulse.
  commit_conflicting_duplicate = function() {
    con <- DBI::dbConnect(duckdb::duckdb(), tempfile("prefix-commit-", fileext = ".duckdb"))
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
    DBI::dbExecute(con, paste("CREATE TABLE equity_curve (run_id TEXT NOT NULL, ts_utc TIMESTAMP NOT NULL, cash DOUBLE,",
      "positions_value DOUBLE, equity DOUBLE, realized_pnl DOUBLE, unrealized_pnl DOUBLE, PRIMARY KEY (run_id, ts_utc))"))
    DBI::dbExecute(con, "CREATE TABLE runs (run_id TEXT PRIMARY KEY, status TEXT NOT NULL)")
    DBI::dbExecute(con, "INSERT INTO runs VALUES ('prefix-run', 'RUNNING')")
    DBI::dbAppendTable(con, "equity_curve", rows(1:2))
    current <- rows(2:5)
    current$equity[[1L]] <- current$equity[[1L]] + 1
    ledgr:::ledgr_run_equity_prefix_commit(con, "prefix-run", current, calendar, at(5L),
      record_status = function() DBI::dbExecute(con, "UPDATE runs SET status = 'DONE'"))
  }
)
