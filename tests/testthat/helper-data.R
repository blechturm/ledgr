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

# Declared daily sessions and bars. NA prices mean an absent observation,
# while the snapshot's instrument table still declares that instrument.
availability_sessions <- function(days = 4L, timezone = "UTC", knowledge = "evidenced") {
  rows <- data.frame(session_date = as.Date("2020-01-01") + seq_len(days) - 1L,
    status = "open", session_open = "09:30:00", session_close = "16:00:00")
  if (knowledge == "evidenced") rows$knowledge_time <- as.POSIXct("2019-12-01", tz = "UTC")
  ledgr::ledgr_facts_sessions(rows, "TEST", timezone = timezone, knowledge = knowledge)
}

availability_snapshot <- function(prices = list(AAA = rep(10, 4)), families = list(),
                                  sessions = availability_sessions(length(prices[[1L]])),
                                  price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb")) {
  bars <- constant_bars(prices)
  bars$ts_utc <- bars$ts_utc + 16 * 3600
  bars <- bars[!is.na(bars$close), ]
  facts <- c(if (!is.null(sessions)) list(sessions), families)
  ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(prices)),
    facts = if (length(facts)) do.call(ledgr::ledgr_facts, facts) else NULL,
    price_basis = price_basis, db_path = db_path)
}

# A small membership schedule, including explicit empty complete sets.
availability_membership <- function(members, days = seq_along(members), known_days = days,
                                    complete = TRUE) {
  rows <- data.frame(effective_from = as.POSIXct("2020-01-01", tz = "UTC") + (days - 1) * 86400,
    knowledge_time = as.POSIXct("2020-01-01", tz = "UTC") + (known_days - 1) * 86400,
    set_id = paste0("set-", seq_along(members)))
  rows$members <- members
  ledgr::ledgr_facts_membership_snapshots(rows, "U", complete = complete)
}

# One known-inactive lifetime assertion, effective at a declared close.
availability_terminal <- function(ids = "AAA", day = 2L, label = "bankruptcy") {
  at <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + (day - 1) * 86400
  ledgr::ledgr_facts_lifetime(data.frame(instrument_id = ids, effective_from = at,
    knowledge_time = at - 1, assertion = "known_inactive", terminal_event = label))
}
