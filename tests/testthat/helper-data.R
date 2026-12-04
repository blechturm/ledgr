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

# The recorded refusal `id` of fixtures/<dir>/refusals.csv: its class chain
# (joined by "/") and literal message.
refusal_record <- function(dir, id) {
  x <- utils::read.csv(testthat::test_path("fixtures", dir, "refusals.csv"), colClasses = "character",
                       na.strings = character(), fileEncoding = "UTF-8")
  row <- x[x$id == id, , drop = FALSE]
  if (nrow(row) != 1L) stop("no recorded refusal ", dir, "/", id, call. = FALSE)
  c(class = row$class, message = row$message)
}

# The class chain and message of the condition `expr` raises, in the form of
# refusal_record(), or class "none" when it raises none.
refusal_of <- function(expr) {
  e <- tryCatch({
    force(expr)
    NULL
  }, error = identity)
  if (is.null(e)) return(c(class = "none", message = NA_character_))
  c(class = paste(class(e), collapse = "/"), message = conditionMessage(e))
}

# A sealed snapshot on declared venue sessions: closes at 21:00 UTC on `days`
# (open sessions; the days between are closed), open = high = low = close and
# volume 100. `closes` is a named list of numeric vectors aligned to `days`;
# NA means no print that session. `membership` is a list of member vectors for
# universe "u", each effective from the session its name gives (from before
# the first session when unnamed). With `halted`, every instrument gets a
# trading status, halted for those named and active otherwise. `lifetime` is
# a data frame of lifetime facts (ledgr_facts_lifetime()).
session_snapshot <- function(closes, days = as.Date("2021-01-04") + 0:3, membership = list(names(closes)),
                             halted = NULL, lifetime = NULL) {
  utc <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  bars <- do.call(rbind, lapply(names(closes), function(id) {
    ok <- !is.na(closes[[id]])
    data.frame(instrument_id = id, ts_utc = utc(days[ok]), open = closes[[id]][ok], high = closes[[id]][ok],
               low = closes[[id]][ok], close = closes[[id]][ok], volume = 100, stringsAsFactors = FALSE)
  }))
  calendar <- seq(min(days), max(days), by = "day")
  open <- calendar %in% days
  sessions <- data.frame(session_date = calendar, status = ifelse(open, "open", "closed"),
                         session_open = ifelse(open, "14:30:00", NA), session_close = ifelse(open, "21:00:00", NA))
  from <- if (is.null(names(membership))) rep(1L, length(membership)) else as.integer(names(membership))
  start <- ifelse(from == 1L, utc(days[[1L]] - 1), utc(days[from]) - 6.5 * 3600)
  members <- data.frame(effective_from = as.POSIXct(start, origin = "1970-01-01", tz = "UTC"), source = "t")
  members$knowledge_time <- members$effective_from
  members$members <- I(unname(membership))
  families <- list(
    ledgr::ledgr_facts_sessions(sessions, venue_id = "V", knowledge = "assume_effective"),
    ledgr::ledgr_facts_membership_snapshots(members, universe_id = "u", complete = TRUE, knowledge = "assume_effective"))
  if (!is.null(halted)) {
    status <- data.frame(instrument_id = names(closes), effective_from = utc(days[[1L]] - 1),
                         status = ifelse(names(closes) %in% halted, "halted", "active"), source = "t")
    families <- c(families, list(ledgr::ledgr_facts_trading_status(status, knowledge = "assume_effective")))
  }
  if (!is.null(lifetime)) families <- c(families, list(ledgr::ledgr_facts_lifetime(lifetime)))
  ledgr::ledgr_snapshot_from_df(bars, data.frame(instrument_id = names(closes)), db_path = tempfile(fileext = ".duckdb"),
                                facts = do.call(ledgr::ledgr_facts, families), price_basis = "split_adjusted")
}
