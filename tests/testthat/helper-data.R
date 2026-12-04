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

# A caller-owned temporary connection, closed even when its test fails.
disposable_connection <- function(path = ":memory:", envir = parent.frame()) {
  con <- DBI::dbConnect(duckdb::duckdb(), path)
  withr::defer(if (DBI::dbIsValid(con)) DBI::dbDisconnect(con, shutdown = TRUE), envir = envir)
  con
}

# Declared daily sessions at 16:00 UTC. Missing prices omit bars; the calendar
# still includes those sessions. Extra facts can declare membership or events.
session_snapshot <- function(prices, extra_facts = list(), start = "2020-01-01") {
  bars <- constant_bars(prices, start)
  bars$ts_utc <- bars$ts_utc + 16 * 3600
  bars <- bars[!is.na(bars$close), ]
  dates <- as.Date(start) + seq_along(prices[[1L]]) - 1L
  sessions <- ledgr::ledgr_facts_sessions(data.frame(
    session_date = dates, status = "open", session_open = "09:30:00", session_close = "16:00:00",
    knowledge_time = as.POSIXct(dates, tz = "UTC") - 1), venue_id = "V")
  ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(prices)),
    facts = do.call(ledgr::ledgr_facts, c(list(sessions), extra_facts)), price_basis = "split_adjusted",
    db_path = tempfile(fileext = ".duckdb"))
}

# One known inactive lifetime assertion, known before its effective close.
terminal_lifetime <- function(id = "AAA", day = 3L, label = "bankruptcy") {
  at <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + (day - 1L) * 86400
  ledgr::ledgr_facts_lifetime(data.frame(instrument_id = id, effective_from = at, knowledge_time = at - 1,
    assertion = "known_inactive", terminal_event = label))
}

# Locate the authored documentation when tests run in a checkout or in the
# source tree retained by R CMD check. This reads documentation fixtures only.
documentation_root <- function() {
  candidates <- c(testthat::test_path("..", ".."), testthat::test_path("..", "..", "00_pkg_src", "ledgr"),
    Sys.getenv("R_PACKAGE_SOURCE"))
  found <- candidates[file.exists(file.path(candidates, "man", "ledgr_strategy_context.Rd"))]
  if (!length(found)) stop("The authored documentation source tree is unavailable.")
  found[[1L]]
}
