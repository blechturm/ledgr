# Small data helpers shared by the test files. They build inputs and read
# frozen fixtures; they compute no expected value.

# Reads a frozen fixture table (every cell is stored as text; see the
# folder's PROVENANCE.md). Columns named in `numeric`, `integer` or `time`
# are converted explicitly; every other column stays character, so a literal
# "NA" identifier and a missing value stay distinct only where the caller
# says so (`na` lists the columns whose "NA" cells are missing values).
fixture_table <- function(dir, file, numeric = character(), integer = character(), time = character(),
                          na = c(numeric, integer, time)) {
  x <- utils::read.csv(testthat::test_path("fixtures", dir, file), colClasses = "character",
                       na.strings = character(), fileEncoding = "UTF-8")
  for (k in na) x[[k]][x[[k]] == "NA"] <- NA_character_
  for (k in numeric) x[[k]] <- as.numeric(x[[k]])
  for (k in integer) x[[k]] <- as.integer(x[[k]])
  for (k in time) x[[k]] <- as.POSIXct(x[[k]], format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  x
}

# Daily bars from `start` with one constant price per instrument and day
# (open = high = low = close), volume 1000. `prices` is a named list of
# numeric vectors, one per instrument, all of the same length.
constant_bars <- function(prices, start = "2020-01-01") {
  ts <- as.POSIXct(start, tz = "UTC") + 86400 * (seq_along(prices[[1L]]) - 1L)
  do.call(rbind, lapply(names(prices), function(id) {
    data.frame(instrument_id = id, ts_utc = ts, open = prices[[id]], high = prices[[id]],
               low = prices[[id]], close = prices[[id]], volume = 1000, stringsAsFactors = FALSE)
  }))
}

# A declared daily session calendar at 09:30/16:00 UTC. Missing prices omit
# that instrument's bar, while keeping the session and instrument declared.
# Extra fact families are supplied by the caller, unchanged.
session_snapshot <- function(prices, facts = list()) {
  bars <- constant_bars(prices, start = "2020-01-01 16:00:00")
  bars <- bars[!is.na(bars$close), ]
  dates <- as.Date("2020-01-01") + seq_along(prices[[1L]]) - 1L
  sessions <- ledgr::ledgr_facts_sessions(data.frame(session_date = dates, status = "open",
    session_open = "09:30:00", session_close = "16:00:00",
    knowledge_time = as.POSIXct(dates, tz = "UTC") - 1), venue_id = "XNYS")
  ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(prices)),
    facts = do.call(ledgr::ledgr_facts, c(list(sessions), facts)), price_basis = "split_adjusted",
    db_path = tempfile(fileext = ".duckdb"))
}

# A temporary bar-native run. Both handles close even if the caller's test
# fails; callers inspect the returned handle directly, without cached output.
result_backtest <- function(prices, strategy, cash = 1000, positions = NULL, cost_basis = NULL,
                            cost_model = ledgr::ledgr_cost_zero(), metric_context = ledgr::ledgr_metric_context(),
                            envir = parent.frame()) {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(prices), db_path = tempfile(fileext = ".duckdb"))
  withr::defer(ledgr::ledgr_snapshot_close(snapshot), envir = envir)
  exp <- ledgr::ledgr_experiment(snapshot, strategy,
    opening = ledgr::ledgr_opening(cash = cash, positions = positions, cost_basis = cost_basis),
    cost_model = cost_model, metric_context = metric_context)
  bt <- ledgr::ledgr_run(exp, run_id = "result")
  withr::defer(close(bt), envir = envir)
  bt
}

# Two completed candidates (one freezes then writes off A), one terminal
# refusal on B, and one strategy error; all share the liquid clock C.
mixed_result_experiment <- function(envir = parent.frame()) {
  at <- as.POSIXct(c("2020-01-05 16:00:00", "2020-01-04 16:00:00"), tz = "UTC")
  lifetime <- ledgr::ledgr_facts_lifetime(data.frame(instrument_id = c("A", "B"), effective_from = at,
    knowledge_time = at - 1, assertion = "known_inactive", terminal_event = c("bankruptcy", "delisted")))
  snapshot <- session_snapshot(list(A = c(10, 11, rep(NA_real_, 8)), B = c(20, 21, 22, rep(NA_real_, 7)),
    C = c(5, 6, 5, 7, 6, 8, 7, 9, 8, 10)), facts = list(lifetime))
  withr::defer(ledgr::ledgr_snapshot_close(snapshot), envir = envir)
  strategy <- function(ctx, params) {
    if (params$mode == "error" && ctx$ts_utc == "2020-01-03T16:00:00Z") stop("deliberate candidate failure")
    target <- ctx$hold()
    target[["C"]] <- params$qty
    if (ctx$ts_utc == "2020-01-01T16:00:00Z") {
      if (params$mode == "freeze") target[["A"]] <- 1
      if (params$mode == "refuse") target[["B"]] <- 1
    }
    target
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(1),
    corporate_action_policy = ledgr::ledgr_corporate_actions(
      held_terminal_position = c(delisted = "refuse", default = "last_permissible")))
  list(snapshot = snapshot, exp = exp)
}
