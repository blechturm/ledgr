# Bar validation: what sealing and the bar adapters accept, store and refuse.
# contracts.md#contract-snapshot-bar-validation
#
# Independent reference: the pin's recorded refusals in
# fixtures/snapshot-validation (inputs as in
# dev/test_cut/pin_refusals/snapshot-validation.R), the frozen scalar
# ledgr_utc() results in fixtures/utc-oracle, and literals written by hand.

bars_header <- "instrument_id,ts_utc,open,high,low,close,volume"

csv_file <- function(lines) {
  path <- tempfile(fileext = ".csv")
  writeLines(lines, path, useBytes = TRUE)
  path
}

# Seals a bars CSV (and an optional instruments CSV) and returns the stored
# instruments and bar instrument IDs.
seal_csv <- function(lines, instruments = NULL) {
  snapshot <- ledgr::ledgr_snapshot_from_csv(csv_file(lines),
                                             instruments_csv_path = if (!is.null(instruments)) csv_file(instruments),
                                             db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  list(instruments = DBI::dbGetQuery(con, "SELECT * FROM snapshot_instruments ORDER BY instrument_id"),
       bar_ids = DBI::dbGetQuery(con, "SELECT DISTINCT instrument_id FROM snapshot_bars ORDER BY 1")$instrument_id)
}

recorded <- function(id) {
  refusals <- fixture_table("snapshot-validation", "refusals.csv")
  refusals[refusals$id == id, c("class", "message")]
}
expect_recorded <- function(condition, id) {
  expect_s3_class(condition, "error")
  expect_identical(paste(class(condition), collapse = "/"), recorded(id)$class, label = id)
  expect_identical(conditionMessage(condition), recorded(id)$message, label = id)
}

test_that("sealing refuses invalid directly appended bars and publishes no root or sealed status", {
  # BBB and AAA on 2020-01-01, then one change per case.
  bars <- data.frame(instrument_id = c("BBB", "AAA"), ts_utc = as.POSIXct("2020-01-01", tz = "UTC"),
                     open = c(10, 1), high = c(11, 1.1), low = c(9, 0.9), close = c(10.5, 1.05), volume = c(100, 200))
  cases <- list(
    seal_zero = "UPDATE snapshot_bars SET low = 0, close = 0 WHERE instrument_id = 'AAA'",
    seal_negative = "UPDATE snapshot_bars SET open = -1, low = -1 WHERE instrument_id = 'AAA'",
    seal_high = "UPDATE snapshot_bars SET high = low - 1 WHERE instrument_id = 'AAA'",
    seal_low = "UPDATE snapshot_bars SET low = high + 1 WHERE instrument_id = 'BBB'",
    seal_subsecond = "UPDATE snapshot_bars SET ts_utc = CAST('2020-01-01 00:00:00.250' AS TIMESTAMP) WHERE instrument_id = 'AAA'",
    seal_instrument = paste("INSERT INTO snapshot_bars (snapshot_id, instrument_id, ts_utc, open, high, low, close, volume)",
                            "SELECT snapshot_id, 'ZZZ', ts_utc, 1, 1, 1, 1, 1 FROM snapshot_bars WHERE instrument_id = 'AAA'"),
    seal_empty = NA_character_
  )
  for (id in names(cases)) {
    built <- if (is.na(cases[[id]])) {
      direct_snapshot(instrument_rows(character()), bars[0, ], seal = FALSE)
    } else {
      direct_snapshot(instrument_rows(c("AAA", "BBB")), bars, seal = FALSE)
    }
    with_store(built$path, function(con) {
      if (!is.na(cases[[id]])) DBI::dbExecute(con, cases[[id]])
      expect_recorded(tryCatch(ledgr::ledgr_snapshot_seal(con, built$snapshot_id), error = identity), id)
      row <- DBI::dbGetQuery(con, "SELECT status, sealed_at_utc, snapshot_hash, error_msg FROM snapshots")
      expect_identical(row$status, "CREATED", label = id)
      expect_true(is.na(row$sealed_at_utc), label = id)
      expect_identical(row$snapshot_hash, NA_character_, label = id)
      expect_identical(row$error_msg, NA_character_, label = id)
    })
  }
})

test_that("no non-positive price becomes a mark, while zero volume with positive prices is valid", {
  pulses <- as.POSIXct("2024-01-01 16:00:00", tz = "UTC") + 86400 * 0:3
  sessions <- ledgr::ledgr_facts(ledgr::ledgr_facts_sessions(data.frame(
    session_date = as.Date(pulses), status = "open", session_open = "09:30:00", session_close = "16:00:00",
    knowledge_time = pulses - 86400), venue_id = "XNYS"))
  bars <- function(field, value) {
    b <- constant_bars(list(AAA = c(10, 11, 12, 13), BBB = c(20, 21, 22, 23)), start = "2024-01-01 16:00:00")
    b[b$instrument_id == "AAA" & b$ts_utc == pulses[[3L]], field] <- value
    b
  }
  # A positive low of 4e-9 is a price: both lanes admit it and store it as given.
  for (facts in list(NULL, sessions)) {
    tiny <- ledgr::ledgr_snapshot_from_df(bars("low", 4e-9), facts = facts, db_path = tempfile(fileext = ".duckdb"))
    expect_identical(DBI::dbGetQuery(ledgr:::get_connection(tiny), "SELECT MIN(low) AS low FROM snapshot_bars")$low, 4e-9)
    ledgr::ledgr_snapshot_close(tiny)
  }
  # Zero and negative prices.
  edits <- list(list(c("low", "close"), 0), list(c("open", "low"), -1))
  for (edit in edits) {
    refused <- tryCatch(ledgr::ledgr_snapshot_from_df(bars(edit[[1L]], edit[[2L]]), facts = sessions,
                                                      db_path = tempfile(fileext = ".duckdb")), error = identity)
    expect_s3_class(refused, "ledgr_availability_validation_failed")
    expect_match(conditionMessage(refused), "ohlc_non_positive", fixed = TRUE)
    expect_error(ledgr::ledgr_snapshot_from_df(bars(edit[[1L]], edit[[2L]]), db_path = tempfile(fileext = ".duckdb")),
                 class = "ledgr_ohlc_non_positive")
  }
  # Under quarantine the row is excluded with its reason; no non-positive price is stored.
  quarantined <- ledgr::ledgr_snapshot_from_df(bars(c("low", "close"), 0), facts = sessions,
                                               invalid_observations = "quarantine", db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(quarantined), add = TRUE)
  expect_identical(ledgr::ledgr_snapshot_quarantine(quarantined)$reason, "ohlc_non_positive")
  expect_identical(DBI::dbGetQuery(ledgr:::get_connection(quarantined),
                                   "SELECT COUNT(*) AS n FROM snapshot_bars WHERE low <= 0 OR close <= 0")$n, 0)

  zero_volume <- bars("volume", 0)
  zero_volume$volume[zero_volume$instrument_id == "AAA"] <- 0
  snapshot <- ledgr::ledgr_snapshot_from_df(zero_volume, facts = sessions, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  buy <- function(ctx, params) {
    targets <- ctx$hold()
    if (identical(substr(ctx$ts_utc, 1L, 10L), "2024-01-02")) targets[["AAA"]] <- 1
    targets
  }
  bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, buy, opening = ledgr::ledgr_opening(cash = 1000),
                                                 cost_model = ledgr::ledgr_cost_zero()), run_id = "zero-volume")
  on.exit(close(bt), add = TRUE)
  fills <- as.data.frame(ledgr::ledgr_results(bt, "fills"))
  expect_identical(fills$instrument_id, "AAA")
  expect_identical(fills$price, 12)
})

test_that("sub-second instants refuse at the adapter and in timestamp normalization", {
  expect_recorded(tryCatch(ledgr::ledgr_snapshot_from_df(data.frame(
    instrument_id = "AAA", ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + c(0.25, 86400),
    open = 1, high = 1, low = 1, close = 1, volume = 1), db_path = tempfile(fileext = ".duckdb")), error = identity),
    "adapter_subsecond")
  expect_recorded(tryCatch(ledgr:::ledgr_snapshot_normalize_ts_utc(as.POSIXct("2020-01-01", tz = "UTC") + c(0, 0.5)),
                           error = identity), "normalize_subsecond")
})

test_that("hashing refuses wrong timestamp types and non-integral stored instants", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(1, 2, 3))),
                                          db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  DBI::dbExecute(con, "CREATE TABLE substitute AS SELECT * FROM snapshot_bars")
  DBI::dbExecute(con, "DROP TABLE snapshot_bars")
  DBI::dbExecute(con, "ALTER TABLE substitute RENAME TO snapshot_bars")
  DBI::dbExecute(con, "UPDATE snapshot_bars SET ts_utc = ts_utc + INTERVAL 1 MICROSECOND")
  expect_error(ledgr:::ledgr_snapshot_validate(snapshot), class = "ledgr_snapshot_hash_invalid_timestamp")
  DBI::dbExecute(con, "ALTER TABLE snapshot_bars ALTER ts_utc TYPE VARCHAR")
  expect_error(ledgr:::ledgr_snapshot_validate(snapshot), class = "ledgr_snapshot_hash_encoding_invalid")
})

test_that("integer-backed and double-backed POSIXct inputs store the same bars, sessions and root", {
  dates <- as.Date("2020-01-01") + 0:5
  double_bars <- constant_bars(list(AAA = 10 + 0:5, BBB = 20 + 0:5), start = "2020-01-01 16:00:00")
  integer_bars <- double_bars
  storage.mode(integer_bars$ts_utc) <- "integer"
  expect_identical(typeof(integer_bars$ts_utc), "integer")
  knowledge <- as.POSIXct(dates - 1, tz = "UTC")
  integer_knowledge <- knowledge
  storage.mode(integer_knowledge) <- "integer"
  facts <- function(known) {
    ledgr::ledgr_facts(ledgr::ledgr_facts_sessions(data.frame(session_date = dates, status = "open",
      session_open = "09:30:00", session_close = "16:00:00", knowledge_time = known), venue_id = "TEST", timezone = "UTC"))
  }
  stored <- function(bars, known) {
    snapshot <- ledgr::ledgr_snapshot_from_df(bars, facts = facts(known), db_path = tempfile(fileext = ".duckdb"))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    con <- ledgr:::get_connection(snapshot)
    list(bars = DBI::dbGetQuery(con, "SELECT * EXCLUDE (snapshot_id) FROM snapshot_bars ORDER BY instrument_id, ts_utc"),
         sessions = DBI::dbGetQuery(con, "SELECT * EXCLUDE (snapshot_id) FROM snapshot_sessions ORDER BY session_date"),
         root = ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash)
  }
  expect_identical(stored(integer_bars, integer_knowledge), stored(double_bars, knowledge))

  missing <- integer_bars
  missing$ts_utc[[1L]] <- NA_integer_
  expect_error(ledgr::ledgr_snapshot_from_df(missing, db_path = tempfile(fileext = ".duckdb")),
               "must be valid POSIXt values", class = "ledgr_invalid_args")
})

test_that("the adapters store prices as given, round only volume, and agree with directly appended rows", {
  stored_prices <- function(con) {
    unlist(DBI::dbGetQuery(con, "SELECT open, high, low, close, volume FROM snapshot_bars"), use.names = FALSE)
  }
  csv <- ledgr::ledgr_snapshot_from_csv(csv_file(c(
    bars_header, "AAA,2020-01-01T00:00:00Z,1.000000001,1.000000009,1.000000001,1.000000005,10.000000009")),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(csv), add = TRUE)
  # The four prices are the parsed doubles; volume is rounded to eight decimals.
  expect_identical(stored_prices(ledgr:::get_connection(csv)),
                   c(1.000000001, 1.000000009, 1.000000001, 1.000000005, 10.00000001))

  # Prices differing only past the eighth decimal are different bars with a different root.
  bars <- constant_bars(list(AAA = c(1.1, 1.2, 1.3)))
  nudged <- bars
  nudged[c("open", "high", "low", "close")] <- nudged[c("open", "high", "low", "close")] + 1e-10
  root <- function(b) {
    snapshot <- ledgr::ledgr_snapshot_from_df(b, db_path = tempfile(fileext = ".duckdb"))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash
  }
  expect_false(identical(root(nudged), root(bars)))

  # The same doubles on both import lanes and appended directly: equal stored
  # prices on all three; the lanes round volume, a direct append keeps it.
  bar <- data.frame(instrument_id = "AAA", ts_utc = as.POSIXct("2020-01-01 16:00:00", tz = "UTC"),
                    open = 1.000000001, high = 1.000000009, low = 1.000000001, close = 1.000000005, volume = 10.000000009)
  given <- c(1.000000001, 1.000000009, 1.000000001, 1.000000005)
  for (facts in list(NULL, ledgr::ledgr_facts(session_facts("2020-01-01")))) {
    lane <- ledgr::ledgr_snapshot_from_df(bar, facts = facts, db_path = tempfile(fileext = ".duckdb"))
    expect_identical(stored_prices(ledgr:::get_connection(lane)), c(given, 10.00000001))
    ledgr::ledgr_snapshot_close(lane)
  }
  direct <- direct_snapshot(instrument_rows("AAA"), bar)
  expect_identical(with_store(direct$path, stored_prices), c(given, 10.000000009))

  # A high below the close by 3e-9 is a bounds violation on the values as
  # given; no rounding makes it pass.
  hidden <- bar
  hidden[c("open", "high", "low", "close")] <- list(1, 1.000000001, 1, 1.000000004)
  expect_error(ledgr::ledgr_snapshot_from_df(hidden, db_path = tempfile(fileext = ".duckdb")),
               "OHLC violation", class = "ledgr_invalid_args")
  refused <- tryCatch(ledgr::ledgr_snapshot_from_df(hidden, facts = ledgr::ledgr_facts(session_facts("2020-01-01")),
                                                    db_path = tempfile(fileext = ".duckdb")), error = identity)
  expect_s3_class(refused, "ledgr_availability_validation_failed")
  expect_match(conditionMessage(refused), "ohlc_invalid", fixed = TRUE)
})

test_that("bars must be chronological per instrument and timestamps normalize to literal ISO-Z text", {
  unordered <- data.frame(instrument_id = "AAA", ts_utc = c("2020-01-02", "2020-01-01"), open = 1, high = 1, low = 1,
                          close = 1, volume = 1)
  expect_error(ledgr::ledgr_snapshot_from_df(unordered, db_path = tempfile(fileext = ".duckdb")), "chronological",
               class = "ledgr_invalid_args")

  normalized <- ledgr:::ledgr_snapshot_normalize_ts_utc(c("2020-01-02T00:00:00Z", "2020-01-01", "2020-01-03T14:30:00",
                                                          "2020-01-01"))
  expect_identical(normalized$ts_utc, c("2020-01-02T00:00:00Z", "2020-01-01T00:00:00Z", "2020-01-03T14:30:00Z",
                                        "2020-01-01T00:00:00Z"))
  expect_identical(normalized$ts_posix, as.POSIXct(c("2020-01-02 00:00:00", "2020-01-01 00:00:00", "2020-01-03 14:30:00",
                                                     "2020-01-01 00:00:00"), tz = "UTC"))
  same_text <- list(
    as.POSIXct(c("2020-01-01 00:00:00", "2020-01-02 14:30:37"), tz = "UTC"),
    c("2020-01-01T00:00:00Z", "2020-01-02T14:30:37Z"),
    c("2020-01-01T00:00:00", "2020-01-02T14:30:37")
  )
  for (input in same_text) {
    expect_identical(ledgr:::ledgr_snapshot_normalize_ts_utc(input)$ts_utc, c("2020-01-01T00:00:00Z", "2020-01-02T14:30:37Z"))
  }
  expect_identical(ledgr:::ledgr_snapshot_normalize_ts_utc(as.Date(c("2020-01-01", "2020-01-02")))$ts_utc,
                   c("2020-01-01T00:00:00Z", "2020-01-02T00:00:00Z"))

  refusals <- list(
    list(c("2020-01-01", NA_character_), "must be non-empty timestamps", "ledgr_invalid_args"),
    list(c("2020-01-01", ""), "must be non-empty timestamps", "ledgr_invalid_args"),
    list(c("2020-13-45", "2020-13-46"), "contains invalid dates", "ledgr_invalid_args"),
    list(c("not a time", "also not"), "must be a UTC timestamp", "ledgr_invalid_timestamp"),
    list(as.POSIXct(c("2020-01-01", NA), tz = "UTC"), "must be valid POSIXt values", "ledgr_invalid_args"),
    list(as.Date(c("2020-01-01", NA)), "must be valid Date values", "ledgr_invalid_args"),
    list(c(1, 2), "must be a non-empty ISO 8601 string", "ledgr_invalid_timestamp"),
    list(factor(c("2020-01-01", "2020-01-02")), "must be a non-empty ISO 8601 string", "ledgr_invalid_timestamp")
  )
  for (case in refusals) {
    expect_error(ledgr:::ledgr_snapshot_normalize_ts_utc(case[[1L]]), case[[2L]], fixed = TRUE, class = case[[3L]])
  }
})

test_that("ledgr_iso_utc and ledgr_utc convert supported instants and refuse the rest", {
  expect_identical(ledgr::ledgr_iso_utc(as.Date("2020-01-01")), "2020-01-01T00:00:00Z")
  expect_identical(ledgr::ledgr_iso_utc(as.POSIXct("2020-01-01 12:34:56", tz = "UTC")), "2020-01-01T12:34:56Z")
  expect_identical(ledgr::ledgr_iso_utc("2020-01-01"), "2020-01-01T00:00:00Z")
  expect_identical(ledgr::ledgr_iso_utc("2020-01-01T12:34:56"), "2020-01-01T12:34:56Z")
  expect_error(ledgr::ledgr_iso_utc("01/02/2020"), "trailing `Z`", fixed = TRUE)
  expect_error(ledgr::ledgr_iso_utc("2016-12-31T23:59:60Z"), "UTC timestamp", fixed = TRUE)
  expect_error(ledgr::ledgr_iso_utc(NA_character_), "non-empty", fixed = TRUE)

  x <- ledgr::ledgr_utc(c("2020-01-01", "2020-01-01 09:30:00", "2020-01-01T10:30:00Z"))
  expect_s3_class(x, "POSIXct")
  expect_identical(attr(x, "tzone"), "UTC")
  expect_identical(as.numeric(x), c(1577836800, 1577871000, 1577874600))
  expect_identical(as.numeric(ledgr::ledgr_utc(as.Date(c("2020-01-01", "2020-01-02")))), c(1577836800, 1577923200))
  expect_null(names(ledgr::ledgr_utc(c(a = "2020-01-01", b = "2020-01-02T00:00:00Z"))))
  expect_identical(ledgr::ledgr_utc(character()), structure(numeric(0), class = c("POSIXct", "POSIXt"), tzone = "UTC"))
  # Arabic-Indic digits match no accepted form.
  expect_error(ledgr::ledgr_utc("٢٠٢٠-01-01"), class = "ledgr_invalid_timestamp")
})

test_that("ledgr_utc reproduces the frozen scalar results, alone and inside a vector", {
  oracle <- fixture_table("utc-oracle", "ledgr-utc-oracle.csv", numeric = "seconds")
  valid <- oracle[oracle$set == "valid500", ]
  edge <- oracle[oracle$set == "edge", ]
  expect_identical(nrow(valid), 500L)
  expect_identical(nrow(edge), 32L)
  expect_identical(as.numeric(ledgr::ledgr_utc(valid$input)), valid$seconds)
  refused <- nzchar(edge$class)
  expect_identical(sum(refused), 21L)
  expect_identical(as.numeric(ledgr::ledgr_utc(edge$input[!refused])), edge$seconds[!refused])
  for (i in which(refused)) {
    for (at in c(-1L, 0L, 2L, 5L)) {
      input <- if (at < 0L) edge$input[[i]] else append(valid$input[1:5], edge$input[[i]], after = at)
      condition <- tryCatch(ledgr::ledgr_utc(input), error = identity)
      expect_s3_class(condition, edge$class[[i]])
      expect_identical(conditionMessage(condition), edge$message[[i]], label = paste(edge$input[[i]], at))
    }
  }
})

test_that("CSV text columns keep all-numeric values and a literal NA ticker as text", {
  # Regression (v0.2.0.2 workstream 9, LDG-2800 and close review W9-F2):
  # numeric type inference stored the persisted text '0001' as 1.
  coded <- seal_csv(c(bars_header, "AAA,2020-01-01T00:00:00Z,1,1,1,1,10", "AAA,2020-01-02T00:00:00Z,1,1,1,1,10"),
                    c("instrument_id,symbol,currency,asset_class,multiplier,tick_size,meta_json", "AAA,0001,0002,0003,2,0.05,0004"))
  expect_identical(unlist(coded$instruments[c("symbol", "currency", "asset_class", "meta_json")], use.names = FALSE),
                   c("0001", "0002", "0003", "0004"))
  expect_identical(c(coded$instruments$multiplier, coded$instruments$tick_size), c(2, 0.05))
  numeric_ids <- seal_csv(c(bars_header, "0001,2020-01-01T00:00:00Z,1,1,1,1,10", "0002,2020-01-01T00:00:00Z,2,2,2,2,10"))
  expect_identical(numeric_ids$bar_ids, c("0001", "0002"))
  expect_identical(numeric_ids$instruments$symbol, c("0001", "0002"))

  # Regression (same workstream, close review W9-F2/W9-F3): the literal
  # ticker NA was read as a missing field. An empty ID is missing and refuses.
  expect_identical(seal_csv(c(bars_header, "NA,2020-01-01T00:00:00Z,1,1,1,1,10", "NA,2020-01-02T00:00:00Z,1,1,1,1,10"))$bar_ids,
                   "NA")
  expect_error(seal_csv(c(bars_header, ",2020-01-01T00:00:00Z,1,1,1,1,10", ",2020-01-02T00:00:00Z,1,1,1,1,10")),
               "must be non-empty strings", fixed = TRUE, class = "ledgr_invalid_args")
  # A numeric column's NA is missing and refuses; a ts_utc NA is text that is no timestamp.
  expect_error(seal_csv(c(bars_header, "AAA,2020-01-01T00:00:00Z,NA,1,1,1,10", "AAA,2020-01-02T00:00:00Z,1,1,1,1,10")),
               "must be finite numeric values", fixed = TRUE, class = "ledgr_invalid_args")
  expect_error(seal_csv(c(bars_header, "AAA,NA,1,1,1,1,10", "AAA,NA,1,1,1,1,10")), "must be a UTC timestamp", fixed = TRUE,
               class = "ledgr_invalid_timestamp")
  instrument_text <- function(column, value) {
    seal_csv(c(bars_header, "AAA,2020-01-01T00:00:00Z,1,1,1,1,10"), c(paste0("instrument_id,", column), paste0("AAA,", value)))
  }
  for (column in c("symbol", "currency", "asset_class", "meta_json")) {
    expect_identical(instrument_text(column, "NA")$instruments[[column]], "NA", label = column)
  }
  # The `metadata` spelling must be valid JSON; `meta_json` is stored as text.
  expect_identical(instrument_text("metadata", "42")$instruments$meta_json, "42")
  expect_identical(instrument_text("metadata", "\"{}\"")$instruments$meta_json, "{}")
  for (value in c("NA", "0001")) {
    invisible(capture.output(expect_error(instrument_text("metadata", value), "not valid JSON", fixed = TRUE,
      class = "ledgr_config_invalid_json")))
  }
  expect_identical(instrument_text("meta_json", "abc")$instruments$meta_json, "abc")
})

test_that("the CSV reader refuses a bad path, a non-UTF-8 encoding and each malformed file", {
  expect_error(ledgr::ledgr_snapshot_from_csv(file.path(tempdir(), "no-such-ledgr-file.csv")), "CSV file not found",
               fixed = TRUE, class = "ledgr_invalid_args")
  expect_error(ledgr:::ledgr_read_csv_strict(csv_file(c(bars_header, "AAA,2020-01-01T00:00:00Z,1,1,1,1,10")), encoding = "latin1"),
               "ledgr reads CSV files as UTF-8", fixed = TRUE, class = "ledgr_invalid_args")
  cases <- list(
    list(c("instrument_id,ts_utc,open,high,low", "AAA,2020-01-01T00:00:00Z,1,1,1"), "missing required column", "ledgr_invalid_args"),
    list(c("ts_utc,open,high,low,close", "2020-01-01T00:00:00Z,1,1,1,1"), "missing required column", "ledgr_invalid_args"),
    list(character(0), "missing required column", "ledgr_invalid_args"),
    list(c(bars_header, "AAA,2020-01-01T00:00:00Z,1"), "missing required column", "ledgr_invalid_args"),
    list(c(bars_header, "AAA,2020-01-01T00:00:00Z,abc,1,1,1,10"), "OHLC columns must be finite numeric values",
         "ledgr_invalid_args"),
    list(c(bars_header, "AAA,2020-01-01T00:00:00Z,10,5,9,10,1"), "OHLC violation", "ledgr_invalid_args"),
    list(c(bars_header, "AAA,2020-01-01T00:00:00Z,1,1,1,1,10", "AAA,2020-01-01T00:00:00Z,1,1,1,1,10"),
         "duplicate (instrument_id, ts_utc) rows", "ledgr_invalid_args"),
    list(c(bars_header, "AAA,not-a-time,1,1,1,1,10"), "must be a UTC timestamp", "ledgr_invalid_timestamp"),
    list(bars_header, "at least one bar", "LEDGR_SNAPSHOT_EMPTY")
  )
  for (case in cases) {
    expect_error(suppressWarnings(seal_csv(case[[1L]])), case[[2L]], fixed = TRUE, class = case[[3L]])
  }
  # A malformed number far past the reader's type sample still refuses.
  stamps <- format(as.POSIXct("2000-01-01", tz = "UTC") + (seq_len(40000L) - 1L) * 86400, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  opens <- rep("1", 40000L)
  opens[[35000L]] <- "abc"
  expect_error(seal_csv(c(bars_header, paste0("AAA,", stamps, ",", opens, ",1,1,1,10"))), "Failed to read CSV", fixed = TRUE,
               class = "ledgr_invalid_args")
})

test_that("a CSV timestamp without Z and a UTF-8 byte-order mark are accepted", {
  no_z <- ledgr::ledgr_snapshot_from_csv(csv_file(c("instrument_id,ts_utc,open,high,low,close",
                                                    "AAA,2020-01-01T00:00:00,1,1,1,1", "AAA,2020-01-02T00:00:00,1,1,1,1")),
                                         db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(no_z), add = TRUE)
  expect_identical(c(no_z$metadata$start_date, no_z$metadata$end_date), c("2020-01-01T00:00:00Z", "2020-01-02T00:00:00Z"))
  expect_identical(seal_csv(c(paste0("﻿", "instrument_id,ts_utc,open,high,low,close"), "AAA,2020-01-01T00:00:00Z,1,1,1,1"))$bar_ids,
                   "AAA")
})

test_that("a quarantined row keeps its extra columns in its saved copy, outside the root", {
  facts <- ledgr::ledgr_facts(ledgr::ledgr_facts_sessions(data.frame(
    session_date = as.Date("2024-01-01") + 0:4, status = c("closed", "open", "open", "open", "open"),
    session_open = c(NA, rep("09:30:00", 4L)), session_close = c(NA, rep("16:00:00", 4L)),
    knowledge_time = as.POSIXct("2023-12-01", tz = "UTC")), venue_id = "XNYS", timezone = "America/New_York"))
  # The 2024-01-03 row has high below open and is quarantined.
  rows <- c("AAA,2024-01-02,10,11,9,10,100", "AAA,2024-01-03,11,8,10,11,100", "AAA,2024-01-04,12,13,11,12,100")
  seal <- function(header = bars_header, body = rows) {
    snapshot <- ledgr::ledgr_snapshot_from_csv(csv_file(c(header, body)), facts = facts, invalid_observations = "quarantine",
                                               db_path = tempfile(fileext = ".duckdb"))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    list(root = ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash, saved = ledgr::ledgr_snapshot_quarantine(snapshot)$original_row_json)
  }
  baseline <- seal()
  expect_length(baseline$saved, 1L)
  # Each extra value is kept as the reader typed it: 1 a number, the rest text.
  extras <- list(list("extra", "1", 1), list("extra", "0001", "0001"), list("extra", "NA", "NA"),
                 list("note", "anything", "anything"))
  for (extra in extras) {
    with_extra <- seal(paste0(bars_header, ",", extra[[1L]]), paste0(rows, ",", extra[[2L]]))
    expect_identical(with_extra$root, baseline$root)
    saved <- yyjsonr::read_json_str(with_extra$saved)
    expect_identical(saved[[extra[[1L]]]], extra[[3L]], label = extra[[2L]])
    expect_identical(c(saved$instrument_id, saved$ts_utc), c("AAA", "2024-01-03"))
    expect_identical(c(saved$open, saved$high, saved$low, saved$close, saved$volume), c(11, 8, 10, 11, 100))
  }
  # The quarantine itself is hashed: without the invalid row the root differs.
  clean <- seal(body = sub(",8,", ",12,", rows, fixed = TRUE))
  expect_false(identical(clean$root, baseline$root))

  # The saved copy must be an object carrying the bar keys.
  project <- ledgr:::ledgr_snapshot_quarantine_hashed_row
  keys <- "\"instrument_id\":\"AAA\",\"ts_utc\":\"2024-01-03\",\"open\":11.0,\"high\":8.0,\"low\":10.0,\"close\":11.0"
  expect_identical(project(paste0("{", keys, ",\"volume\":100.0,\"extra\":1}")),
                   project(paste0("{", keys, ",\"volume\":100.0,\"other\":\"x\"}")))
  for (bad in list("42", "[]", "null", "\"text\"", "not-json", NA_character_, "",
                   paste0("{", sub("\"close\":11.0", "\"unused\":0", keys, fixed = TRUE), "}"))) {
    invisible(capture.output(expect_error(project(bad), class = "ledgr_snapshot_fact_json_invalid")))
  }
})

test_that("simulated bars are seeded, typed and argument-checked", {
  a <- ledgr::ledgr_sim_bars(n_instruments = 3, n_days = 20, seed = 42)
  expect_identical(ledgr::ledgr_sim_bars(n_instruments = 3, n_days = 20, seed = 42), a)
  expect_false(identical(ledgr::ledgr_sim_bars(n_instruments = 3, n_days = 20, seed = 43), a))
  expect_s3_class(a, "tbl_df")
  expect_identical(names(a), c("ts_utc", "instrument_id", "open", "high", "low", "close", "volume"))
  expect_identical(attr(a$ts_utc, "tzone"), "UTC")
  expect_identical(nrow(a), 60L)
  expect_true(all(a$high >= pmax(a$open, a$close) & a$low <= pmin(a$open, a$close) & a$low > 0 & a$volume > 0))
  expect_error(ledgr::ledgr_sim_bars(n_instruments = 0), class = "ledgr_invalid_args")
  expect_error(ledgr::ledgr_sim_bars(n_days = 1.5), class = "ledgr_invalid_args")
  expect_error(ledgr::ledgr_sim_bars(seed = NA), class = "ledgr_invalid_args")
  expect_error(ledgr::ledgr_sim_bars(start = "not-a-date"), class = "ledgr_invalid_args")
})

test_that("Yahoo extraction returns one instrument's bars with ISO-Z instants", {
  skip_if_not_installed("xts")
  x <- xts::xts(cbind(AAPL.Open = c(100, 101), AAPL.High = c(102, 103), AAPL.Low = c(99, 100), AAPL.Close = c(101, 102),
                      AAPL.Volume = c(1000, 1100), AAPL.Adjusted = c(101, 102)),
                order.by = as.Date(c("2020-01-01", "2020-01-02")))
  out <- ledgr:::ledgr_yahoo_extract_bars(x, "AAPL")
  expect_identical(out$instrument_id, c("AAPL", "AAPL"))
  expect_identical(out$ts_utc, c("2020-01-01T00:00:00Z", "2020-01-02T00:00:00Z"))
  expect_identical(c(out$open, out$close), c(100, 101, 101, 102))
})
