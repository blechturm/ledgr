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

# The carry-window refusals of tests/testthat/test-fold-finalisation.R
# (LTB-0481): an availability experiment on declared weekday sessions of the
# first half of 2020 (one membership set "u", flat closes of 10) and a
# bar-native one on the same weekdays (closes 10 + k / 100 on weekday k); the
# fold lists refuse before any work.
wf_utc <- function(x) as.POSIXct(paste(x, "21:00:00"), tz = "UTC")
wf_calendar <- seq(as.Date("2020-01-01"), as.Date("2020-06-30"), by = "day")
wf_days <- wf_calendar[as.integer(format(wf_calendar, "%u")) <= 5L]
wf_bars <- function(close = 10) do.call(rbind, lapply(c("AAA", "BBB"), function(id) {
  data.frame(instrument_id = id, ts_utc = wf_utc(wf_days), open = close, high = close, low = close, close = close, volume = 100)
}))
wf_experiment <- function(dense = FALSE) {
  path <- tempfile("wf-carry-", fileext = ".duckdb")
  if (dense) {
    snapshot <- ledgr::ledgr_snapshot_from_df(wf_bars(10 + seq_along(wf_days) / 100), db_path = path)
    return(ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), cost_model = ledgr::ledgr_cost_zero(),
                                   opening = ledgr::ledgr_opening(cash = 1000)))
  }
  open <- wf_calendar %in% wf_days
  membership <- data.frame(effective_from = wf_utc(wf_calendar[[1]] - 1), knowledge_time = wf_utc(wf_calendar[[1]] - 1),
                           source = "d")
  membership$members <- I(list(c("AAA", "BBB")))
  facts <- ledgr::ledgr_facts(
    ledgr::ledgr_facts_sessions(data.frame(session_date = wf_calendar, status = ifelse(open, "open", "closed"),
      session_open = ifelse(open, "14:30:00", NA), session_close = ifelse(open, "21:00:00", NA)),
      venue_id = "V", timezone = "UTC", knowledge = "assume_effective"),
    ledgr::ledgr_facts_membership_snapshots(membership, universe_id = "u", complete = TRUE, knowledge = "assume_effective"))
  snapshot <- ledgr::ledgr_snapshot_from_df(wf_bars(), data.frame(instrument_id = c("AAA", "BBB")), db_path = path,
                                            facts = facts, price_basis = "split_adjusted")
  ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), universe = ledgr::ledgr_universe_members("u"),
                          valuation_policy = ledgr::ledgr_valuation_stale(2L), cost_model = ledgr::ledgr_cost_zero(),
                          opening = ledgr::ledgr_opening(cash = 1000))
}
wf_public <- function(folds, dense = FALSE) {
  exp <- wf_experiment(dense)
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ledgr::ledgr_walk_forward(exp, ledgr::ledgr_strategy_grid(f = 0.5), folds, ledgr::ledgr_rule_argmax("sharpe_ratio"), seed = 1L)
}
wf_check <- function(folds) {
  exp <- wf_experiment()
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  ledgr:::ledgr_walk_forward_refuse_noncontiguous_carry(exp, folds)
}
wf_explicit <- function(a, b) {
  ledgr:::ledgr_fold_list(list(do.call(ledgr::ledgr_fold, c(as.list(a), list(fold_seq = 1L))),
                               do.call(ledgr::ledgr_fold, c(as.list(b), list(fold_seq = 2L)))),
                          constructor = list(type_id = "explicit"))
}
cases <- c(cases, list(
  carry_gapped = function() wf_public(ledgr::ledgr_folds_rolling("2020-01-02", "2020-06-30", train_window = "1 month",
    test_window = "1 month", step = "2 months")),
  carry_overlapping = function() wf_public(ledgr::ledgr_folds_rolling("2020-01-02", "2020-06-30", train_window = "1 month",
    test_window = "2 months", step = "1 month")),
  carry_reverse = function() wf_check(wf_explicit(c("2020-03-02", "2020-03-31", "2020-04-01", "2020-04-30"),
    c("2020-01-02", "2020-01-31", "2020-02-01", "2020-02-29"))),
  carry_touching = function() wf_check(wf_explicit(c("2020-01-02", "2020-01-31", "2020-02-01", "2020-03-01T00:00:00Z"),
    c("2020-01-02", "2020-02-29", "2020-03-01T00:00:00Z", "2020-03-31"))),
  carry_dense_gapped = function() wf_public(ledgr::ledgr_folds_rolling("2020-01-02", "2020-06-30", train_window = "1 month",
    test_window = "1 month", step = "2 months"), dense = TRUE)
))
