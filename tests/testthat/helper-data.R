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

# Instrument rows as snapshot_instruments stores them (USD equities,
# multiplier 1, tick 0.01, empty metadata).
instrument_rows <- function(ids) {
  n <- length(ids)
  data.frame(instrument_id = ids, symbol = ids, currency = rep("USD", n), asset_class = rep("equity", n), multiplier = rep(1, n),
             tick_size = rep(0.01, n), meta_json = rep("{}", n), stringsAsFactors = FALSE)
}

# A snapshot built the low-level way: ledgr_snapshot_create() in a new store,
# `instruments` and `bars` appended to its tables exactly as given, then sealed
# unless `seal = FALSE`. Returns the store path, the snapshot ID and the root
# the seal returned (NULL when not sealed); the connection is closed on return.
direct_snapshot <- function(instruments, bars, path = tempfile(fileext = ".duckdb"), snapshot_id = "direct",
                            threads = 1L, seal = TRUE) {
  con <- ledgr::ledgr_db_init(path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(con, sprintf("SET threads = %d", as.integer(threads)))
  id <- ledgr::ledgr_snapshot_create(con, snapshot_id)
  if (nrow(instruments)) {
    DBI::dbAppendTable(con, "snapshot_instruments", cbind(snapshot_id = id, instruments, stringsAsFactors = FALSE))
  }
  if (nrow(bars)) DBI::dbAppendTable(con, "snapshot_bars", cbind(snapshot_id = id, bars, stringsAsFactors = FALSE))
  root <- if (seal) ledgr::ledgr_snapshot_seal(con, id) else NULL
  list(path = path, snapshot_id = id, root = root)
}

# Runs `code(con)` on a fresh connection to the store at `path`, closing it on
# exit (also on error).
with_store <- function(path, code) {
  con <- ledgr::ledgr_db_init(path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  code(con)
}
