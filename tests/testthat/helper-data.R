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
