# contracts.md#contract-availability-units-and-universe
# contracts.md#contract-snapshot-bar-validation
#
# Reference: literal values, recorded fixtures and independent arithmetic.
# Invariant: identity, ordering and persistence relations on the stated inputs.
# Negative: literal refusal witnesses and pin-recorded class/message pairs
# in fixtures/snapshot-validation/ and fixtures/snapshot-evidence/.
#
# Not tested here: content roots and stored proof (test-snapshot-identity.R);
# civil fact clocks (test-snapshot-point-in-time-facts.R).


csvc_header <- "instrument_id,ts_utc,open,high,low,close,volume"
csvc_bars <- c(csvc_header,
  "AAA,2020-01-01T00:00:00Z,1,1,1,1,10",
  "AAA,2020-01-02T00:00:00Z,1,1,1,1,10")

csvc_file <- function(lines, bom = FALSE) {
  path <- tempfile(fileext = ".csv")
  if (isTRUE(bom) && length(lines) > 0L) {
    lines[[1]] <- paste0("﻿", lines[[1]])
  }
  writeLines(lines, path, useBytes = TRUE)
  path
}

csvc_read <- function(lines, bom = FALSE, path = NULL) {
  p <- if (is.null(path)) csvc_file(lines, bom = bom) else path
  ledgr:::ledgr_read_csv_strict(p, encoding = "UTF-8", strict = TRUE)
}

csvc_seal <- function(lines, instruments = NULL, bom = FALSE) {
  bars_path <- csvc_file(lines, bom = bom)
  inst_path <- if (is.null(instruments)) NULL else csvc_file(instruments)
  snap <- ledgr_snapshot_from_csv(bars_path, instruments_csv_path = inst_path)
  on.exit(ledgr_snapshot_close(snap), add = TRUE)
  con <- ledgr_db_init(snap$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  list(
    hash = ledgr_snapshot_info(con, snap$snapshot_id)$snapshot_hash,
    bars = DBI::dbGetQuery(
      con,
      "SELECT DISTINCT instrument_id FROM snapshot_bars WHERE snapshot_id = ? ORDER BY 1",
      params = list(snap$snapshot_id)
    ),
    instruments = DBI::dbGetQuery(
      con,
      "SELECT * FROM snapshot_instruments WHERE snapshot_id = ? ORDER BY instrument_id",
      params = list(snap$snapshot_id)
    ),
    start = snap$metadata$start_date,
    n_bars = snap$metadata$n_bars
  )
}

pit_consistency_days <- function() as.Date("2021-01-04") + c(0:4, 7:11, 14:18)

pit_consistency_stored <- function(con, run_id) {
  list(
    equity = DBI::dbGetQuery(
      con,
      "SELECT ts_utc, cash, positions_value, equity FROM equity_curve WHERE run_id = ? ORDER BY ts_utc",
      params = list(run_id)
    ),
    completion = DBI::dbGetQuery(
      con,
      paste(
        "SELECT intended_terminal_status, achieved_start_utc, achieved_end_utc,",
        "last_fully_valued_ts_utc, last_executed_ts_utc, stop_reason FROM run_completion WHERE run_id = ?"
      ),
      params = list(run_id)
    ),
    ledger = DBI::dbGetQuery(
      con,
      paste(
        "SELECT * EXCLUDE (event_id, run_id)",
        "FROM ledger_events WHERE run_id = ? ORDER BY event_seq"
      ),
      params = list(run_id)
    ),
    diagnostics = DBI::dbGetQuery(
      con,
      paste(
        "SELECT diagnostic_seq, ts_utc, instrument_id, stage, outcome, reason_code, reasons,",
        "quantity, price, position_before, position_after, detail_json",
        "FROM run_diagnostics WHERE run_id = ? ORDER BY diagnostic_seq"
      ),
      params = list(run_id)
    )
  )
}

make_csv_file <- function(lines, bom = FALSE) {
  path <- tempfile(fileext = ".csv")
  if (isTRUE(bom)) {
    lines[[1]] <- paste0("﻿", lines[[1]])
  }
  writeLines(lines, path, useBytes = TRUE)
  path
}

seal_from_csv <- function(lines, bom = FALSE) {
  ledgr_snapshot_from_csv(make_csv_file(lines, bom = bom))
}

read_bars <- function(snap, cols = "open, high, low, close, volume") {
  con <- ledgr_db_init(snap$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbGetQuery(
    con,
    sprintf(
      "SELECT %s FROM snapshot_bars WHERE snapshot_id = ? ORDER BY instrument_id, ts_utc",
      cols
    ),
    params = list(snap$snapshot_id)
  )
}

make_snapshot_with_data_seal <- function(con, snapshot_id) {
  ledgr_create_schema(con)
  ledgr_snapshot_create(con, snapshot_id = snapshot_id, meta = list())

  instruments <- data.frame(
    instrument_id = c("AAA", "BBB"),
    symbol = c("AAA", "BBB"),
    currency = "USD",
    asset_class = "EQUITY",
    multiplier = 1,
    tick_size = 0.01,
    stringsAsFactors = FALSE
  )

  bars <- data.frame(
    instrument_id = c("BBB", "AAA"),
    ts_utc = "2020-01-01T00:00:00Z",
    open = c(10, 1),
    high = c(11, 1.1),
    low = c(9, 0.9),
    close = c(10.5, 1.05),
    volume = c(100, 200),
    stringsAsFactors = FALSE
  )

  ledgr_test_fill_snapshot(con, snapshot_id, bars, instruments)

  invisible(TRUE)
}

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("the reader rejects a bad path and a non-UTF-8 encoding", {
  ledgr_test_claim("LCL-1402", block = "LTB-1402",
    rule = "contract-snapshot-bar-validation", kind = "reference")
  expect_error(
    csvc_read(NULL, path = file.path(tempdir(), "no-such-ledgr-file.csv")),
    "CSV file not found",
    class = "ledgr_invalid_args"
  )
  expect_error(
    ledgr:::ledgr_read_csv_strict(csvc_file(csvc_bars), encoding = "latin1"),
    "ledgr reads CSV files as UTF-8",
    class = "ledgr_invalid_args"
  )
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("every persisted instrument text column keeps an all-numeric value verbatim", {
  ledgr_test_claim("LCL-1403", block = "LTB-1403",
    rule = "contract-snapshot-bar-validation", kind = "reference",
    defect = "Numeric CSV inference discarded leading zeros from persisted text.")
  out <- csvc_seal(
    csvc_bars,
    instruments = c(
      "instrument_id,symbol,currency,asset_class,multiplier,tick_size,meta_json",
      "AAA,0001,0002,0003,2,0.05,0004"
    )
  )
  expect_identical(out$instruments$symbol, "0001")
  expect_identical(out$instruments$currency, "0002")
  expect_identical(out$instruments$asset_class, "0003")
  expect_identical(out$instruments$meta_json, "0004")
  expect_equal(out$instruments$multiplier, 2)
  expect_equal(out$instruments$tick_size, 0.05)

  quoted <- csvc_read(c(csvc_header, "\"A,B\",2020-01-01T00:00:00Z,1.5,2.5,0.5,1.5,10.5"))
  expect_identical(quoted$instrument_id, "A,B")

  out <- csvc_seal(c(
    csvc_header,
    "0001,2020-01-01T00:00:00Z,1,1,1,1,10",
    "0002,2020-01-01T00:00:00Z,2,2,2,2,10"
  ))
  expect_identical(out$bars$instrument_id, c("0001", "0002"))
  expect_identical(out$instruments$instrument_id, c("0001", "0002"))
  expect_identical(out$instruments$symbol, c("0001", "0002"))
  expect_identical(out$instruments$currency, c("USD", "USD"))
  expect_identical(out$instruments$asset_class, c("EQUITY", "EQUITY"))

  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  bars_path <- tempfile(fileext = ".csv")
  utils::write.csv(
    data.frame(
      instrument_id = rep(c("AAA", "BBB"), each = 2L),
      ts_utc = rep(c("2020-01-01T00:00:00Z", "2020-01-02T00:00:00Z"), 2L),
      open = c(100, 101, 200, 201),
      high = c(101, 102, 201, 202),
      low = c(99, 100, 199, 200),
      close = c(100, 101, 200, 201),
      volume = 1000,
      stringsAsFactors = FALSE
    ),
    bars_path,
    row.names = FALSE
  )

  inst_path <- tempfile(fileext = ".csv")
  utils::write.csv(
    data.frame(
      instrument_id = c("AAA", "BBB"),
      symbol = c("ALPHA", "BETA"),
      currency = c("EUR", "USD"),
      asset_class = c("EQUITY", "EQUITY"),
      multiplier = c(2, 1),
      tick_size = c(0.05, 0.01),
      stringsAsFactors = FALSE
    ),
    inst_path,
    row.names = FALSE
  )

  snap <- ledgr_snapshot_from_csv(
    bars_path,
    instruments_csv_path = inst_path,
    db_path = db_path
  )
  on.exit(ledgr_snapshot_close(snap), add = TRUE)

  expect_equal(snap$metadata$n_instruments, 2L)

  con <- ledgr_db_init(snap$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  inst <- DBI::dbGetQuery(
    con,
    "SELECT instrument_id, symbol, currency, asset_class, multiplier, tick_size
     FROM snapshot_instruments WHERE snapshot_id = ? ORDER BY instrument_id",
    params = list(snap$snapshot_id)
  )
  expect_identical(inst$instrument_id, c("AAA", "BBB"))
  expect_identical(inst$symbol, c("ALPHA", "BETA"))
  expect_identical(inst$currency, c("EUR", "USD"))
  expect_equal(inst$multiplier, c(2, 1))
  expect_equal(inst$tick_size, c(0.05, 0.01))
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("an empty field is missing and a literal NA is text", {
  ledgr_test_claim("LCL-1404", block = "LTB-1404",
    rule = "contract-snapshot-bar-validation", kind = "reference",
    defect = "The literal NA ticker was read as a missing field.")
  expect_error(
    csvc_seal(c(
      csvc_header,
      ",2020-01-01T00:00:00Z,1,1,1,1,10",
      ",2020-01-02T00:00:00Z,1,1,1,1,10"
    )),
    "must be non-empty strings",
    fixed = TRUE,
    class = "ledgr_invalid_args"
  )

  literal_na <- csvc_seal(c(
    csvc_header,
    "NA,2020-01-01T00:00:00Z,1,1,1,1,10",
    "NA,2020-01-02T00:00:00Z,1,1,1,1,10"
  ))
  expect_identical(literal_na$bars$instrument_id, "NA")

  # A numeric column is inferred, so its NA token is still missing and the
  # finite-value check rejects it.
  expect_error(
    csvc_seal(c(
      csvc_header,
      "AAA,2020-01-01T00:00:00Z,NA,1,1,1,10",
      "AAA,2020-01-02T00:00:00Z,1,1,1,1,10"
    )),
    "must be finite numeric values",
    fixed = TRUE,
    class = "ledgr_invalid_args"
  )

  # The bars side. ts_utc is forced text too, so its NA token reaches the
  # timestamp parser as the string "NA" and is rejected there.
  expect_error(
    csvc_seal(c(csvc_header, "AAA,NA,1,1,1,1,10", "AAA,NA,1,1,1,1,10")),
    "must be a UTC timestamp",
    fixed = TRUE,
    class = "ledgr_invalid_timestamp"
  )

  # The instruments side. Four columns store the literal token; the metadata
  # spelling rejects it, because "NA" is not valid JSON.
  stored <- function(col) {
    persisted <- if (identical(col, "metadata")) "meta_json" else col
    csvc_seal(
      csvc_bars,
      instruments = c(paste0("instrument_id,", col), "AAA,NA")
    )$instruments[[persisted]]
  }
  for (col in c("symbol", "currency", "asset_class", "meta_json")) {
    expect_identical(stored(col), "NA", info = col)
  }
  expect_error(
    stored("metadata"),
    "not valid JSON",
    fixed = TRUE,
    class = "ledgr_config_invalid_json"
  )

  meta <- function(col, value) {
    csvc_seal(
      csvc_bars,
      instruments = c(paste0("instrument_id,", col), paste0("AAA,", value))
    )$instruments$meta_json
  }

  expect_identical(meta("metadata", "42"), "42")
  expect_identical(meta("metadata", "\"{}\""), "{}")
  expect_error(
    meta("metadata", "0001"),
    "not valid JSON",
    fixed = TRUE,
    class = "ledgr_config_invalid_json"
  )

  expect_identical(meta("meta_json", "0001"), "0001")
  expect_identical(meta("meta_json", "abc"), "abc")
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("each malformed file fails with its recorded class and message", {
  ledgr_test_claim("LCL-1405", block = "LTB-1405",
    rule = "contract-snapshot-bar-validation", kind = "reference")
  cases <- list(
    list(nm = "missing_required_column",
         lines = c("instrument_id,ts_utc,open,high,low", "AAA,2020-01-01T00:00:00Z,1,1,1"),
         cls = "ledgr_invalid_args", msg = "bars_df missing required column"),
    list(nm = "no_instrument_id_column",
         lines = c("ts_utc,open,high,low,close", "2020-01-01T00:00:00Z,1,1,1,1"),
         cls = "ledgr_invalid_args", msg = "bars_df missing required column"),
    list(nm = "no_ts_utc_column",
         lines = c("instrument_id,open,high,low,close", "AAA,1,1,1,1"),
         cls = "ledgr_invalid_args", msg = "bars_df missing required column"),
    list(nm = "empty_file", lines = character(0),
         cls = "ledgr_invalid_args", msg = "bars_df missing required column"),
    list(nm = "ragged_row", lines = c(csvc_header, "AAA,2020-01-01T00:00:00Z,1"),
         cls = "ledgr_invalid_args", msg = "bars_df missing required column"),
    list(nm = "malformed_numeric_in_sample",
         lines = c(csvc_header, "AAA,2020-01-01T00:00:00Z,abc,1,1,1,10"),
         cls = "ledgr_invalid_args", msg = "OHLC columns must be finite numeric values"),
    list(nm = "ohlc_violation",
         lines = c(csvc_header, "AAA,2020-01-01T00:00:00Z,10,5,9,10,1"),
         cls = "ledgr_invalid_args", msg = "OHLC violation"),
    list(nm = "duplicate_key",
         lines = c(csvc_header, "AAA,2020-01-01T00:00:00Z,1,1,1,1,10",
                   "AAA,2020-01-01T00:00:00Z,1,1,1,1,10"),
         cls = "ledgr_invalid_args", msg = "duplicate (instrument_id, ts_utc) rows"),
    list(nm = "unparseable_timestamp",
         lines = c(csvc_header, "AAA,not-a-time,1,1,1,1,10"),
         cls = "ledgr_invalid_timestamp", msg = "must be a UTC timestamp"),
    list(nm = "header_only", lines = csvc_header,
         cls = "LEDGR_SNAPSHOT_EMPTY", msg = "at least one bar")
  )
  for (case in cases) {
    expect_error(
      suppressWarnings(csvc_seal(case$lines)),
      case$msg,
      fixed = TRUE,
      class = case$cls,
      info = case$nm
    )
  }

  bars_csv <- make_csv_file(c(
    "instrument_id,ts_utc,open,high,low", # close missing
    "AAA,2020-01-01T00:00:00Z,1,1,1"
  ))

  testthat::expect_error(
    ledgr_snapshot_from_csv(bars_csv),
    "missing required column",
    class = "ledgr_invalid_args"
  )
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("a malformed numeric past the type sample still fails, at the reader", {
  ledgr_test_claim("LCL-1406", block = "LTB-1406",
    rule = "contract-snapshot-bar-validation", kind = "reference")
  n <- 40000L
  stamps <- format(
    as.POSIXct("2000-01-01", tz = "UTC") + (seq_len(n) - 1L) * 86400,
    "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"
  )
  opens <- rep("1", n)
  opens[[35000L]] <- "abc"

  expect_error(
    csvc_seal(c(csvc_header, paste0("AAA,", stamps, ",", opens, ",1,1,1,10"))),
    "Failed to read CSV",
    fixed = TRUE,
    class = "ledgr_invalid_args"
  )
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("a quarantined row's extra columns do not reach the snapshot hash", {
  ledgr_test_claim("LCL-1407", block = "LTB-1407",
    rule = "contract-snapshot-bar-validation", kind = "reference")
  sessions <- data.frame(
    session_date = as.Date("2024-01-01") + 0:4,
    status = c("closed", "open", "open", "open", "open"),
    session_open = c(NA_character_, rep("09:30:00", 4L)),
    session_close = c(NA_character_, rep("16:00:00", 4L)),
    knowledge_time = as.POSIXct("2023-12-01", tz = "UTC"),
    stringsAsFactors = FALSE
  )
  facts <- ledgr_facts(ledgr_facts_sessions(
    sessions, venue_id = "XNYS", timezone = "America/New_York"
  ))

  seal <- function(extra_header = NULL, extra_values = NULL) {
    header <- "instrument_id,ts_utc,open,high,low,close,volume"
    rows <- c("AAA,2024-01-02,10,11,9,10,100",
              "AAA,2024-01-03,11,8,10,11,100",   # high below open: quarantined
              "AAA,2024-01-04,12,13,11,12,100")
    if (!is.null(extra_header)) {
      header <- paste0(header, ",", extra_header)
      rows <- paste0(rows, ",", extra_values)
    }
    snap <- ledgr_snapshot_from_csv(
      csvc_file(c(header, rows)), facts = facts, invalid_observations = "quarantine"
    )
    on.exit(ledgr_snapshot_close(snap), add = TRUE)
    con <- ledgr_db_init(snap$db_path)
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
    list(
      hash = ledgr_snapshot_info(con, snap$snapshot_id)$snapshot_hash,
      saved = DBI::dbGetQuery(
        con,
        "SELECT original_row_json FROM snapshot_observation_quarantine WHERE snapshot_id = ?",
        params = list(snap$snapshot_id)
      )$original_row_json
    )
  }

  baseline <- seal()
  expect_equal(length(baseline$saved), 1L)

  for (case in list(
    list(h = "extra", v = "1"),
    list(h = "extra", v = "0001"),
    list(h = "extra", v = "NA"),
    list(h = "note", v = "anything")
  )) {
    got <- seal(case$h, case$v)
    expect_identical(got$hash, baseline$hash, info = paste(case$h, case$v))
    # The copy still carries the column; only the hash ignores it.
    expect_true(grepl(case$h, got$saved, fixed = TRUE), info = case$h)
  }

  # The quarantine itself still changes the hash, so this has not simply
  # stopped hashing the availability tables.
  clean <- ledgr_snapshot_from_csv(
    csvc_file(c("instrument_id,ts_utc,open,high,low,close,volume",
                "AAA,2024-01-02,10,11,9,10,100",
                "AAA,2024-01-03,11,12,10,11,100",
                "AAA,2024-01-04,12,13,11,12,100")),
    facts = facts, invalid_observations = "quarantine"
  )
  on.exit(ledgr_snapshot_close(clean), add = TRUE)
  con <- ledgr_db_init(clean$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  expect_false(identical(
    ledgr_snapshot_info(con, clean$snapshot_id)$snapshot_hash, baseline$hash
  ))
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("a quarantined row's saved copy must be an object with the bar keys", {
  ledgr_test_claim("LCL-1408", block = "LTB-1408",
    rule = "contract-snapshot-bar-validation", kind = "reference")
  project <- ledgr:::ledgr_snapshot_quarantine_hashed_row
  required <- '"instrument_id":"AAA","ts_utc":"2024-01-03","open":11.0,"high":8.0,"low":10.0,"close":11.0'

  # Accepted: the canonical keys, with or without volume, extras ignored.
  expect_identical(
    project(paste0("{", required, ',"volume":100.0,"extra":1}')),
    project(paste0("{", required, ',"volume":100.0,"other":"x"}'))
  )
  expect_true(nzchar(project(paste0("{", required, "}"))))

  # Rejected: every shape that cannot carry the row's values.
  for (bad in list("42", "[]", "null", '"text"', "not-json", NA_character_, "",
                   paste0("{", sub('"close":11.0', '"unused":0', required), "}"))) {
    expect_error(
      project(bad),
      class = "ledgr_snapshot_fact_json_invalid",
      info = if (is.na(bad)) "NA" else bad
    )
  }
})

testthat::test_that("Synthetic bars are deterministic, schema compatible and argument checked", {
  ledgr_test_claim("LCL-1409", block = "LTB-1409",
    rule = "contract-snapshot-bar-validation", kind = "invariant")
  a <- ledgr_sim_bars(n_instruments = 3, n_days = 20, seed = 42)
  b <- ledgr_sim_bars(n_instruments = 3, n_days = 20, seed = 42)
  c <- ledgr_sim_bars(n_instruments = 3, n_days = 20, seed = 43)

  testthat::expect_identical(a, b)
  testthat::expect_false(identical(a, c))
  testthat::expect_identical(
    names(a),
    c("ts_utc", "instrument_id", "open", "high", "low", "close", "volume")
  )
  testthat::expect_s3_class(a, "tbl_df")
  testthat::expect_s3_class(a$ts_utc, "POSIXct")
  testthat::expect_identical(attr(a$ts_utc, "tzone"), "UTC")
  testthat::expect_identical(nrow(a), 60L)
  testthat::expect_identical(length(unique(a$instrument_id)), 3L)
  testthat::expect_true(all(a$high >= pmax(a$open, a$close)))
  testthat::expect_true(all(a$low <= pmin(a$open, a$close)))
  testthat::expect_true(all(a$low > 0))
  testthat::expect_true(all(a$volume > 0))

  testthat::expect_error(ledgr_sim_bars(n_instruments = 0), class = "ledgr_invalid_args")
  testthat::expect_error(ledgr_sim_bars(n_days = 1.5), class = "ledgr_invalid_args")
  testthat::expect_error(ledgr_sim_bars(seed = NA), class = "ledgr_invalid_args")
  testthat::expect_error(ledgr_sim_bars(start = "not-a-date"), class = "ledgr_invalid_args")
})

testthat::test_that("ledgr_snapshot_from_df rejects sub-second POSIXct bars", {
  ledgr_test_claim("LCL-1422", block = "LTB-1412",
    rule = "contract-snapshot-bar-validation", kind = "negative")
  bad <- test_bars
  bad$ts_utc <- as.POSIXct(bad$ts_utc, tz = "UTC")
  bad$ts_utc[[1]] <- bad$ts_utc[[1]] + 0.25

  condition <- expect_error(
    ledgr_snapshot_from_df(bad),
    class = "LEDGR_SUBSECOND_TIMESTAMP"
  )

  normalized <- expect_error(
    ledgr:::ledgr_snapshot_normalize_ts_utc(
      as.POSIXct("2020-01-01 00:00:00", tz = "UTC") + c(0, 0.5)
    ),
    class = "ledgr_invalid_args"
  )
  ledgr_test_expect_refusal("snapshot-validation", "adapter_subsecond", stop(condition))
  ledgr_test_expect_refusal("snapshot-validation", "normalize_subsecond", stop(normalized))
})

testthat::test_that("integer-backed POSIXct seals with canonical identity", {
  ledgr_test_claim("LCL-0113", block = "LTB-0113",
    rule = "contract-snapshot-bar-validation", kind = "reference")
  dates <- as.Date("2020-01-01") + 0:5
  double_bars <- ledgr_test_make_bars(
    c("AAA", "BBB"),
    dates
  )
  double_bars$ts_utc <- as.POSIXct(double_bars$ts_utc, tz = "UTC")
  integer_bars <- double_bars
  storage.mode(integer_bars$ts_utc) <- "integer"
  expect_identical(typeof(double_bars$ts_utc), "double")
  expect_identical(typeof(integer_bars$ts_utc), "integer")

  double_knowledge <- as.POSIXct(dates - 1, tz = "UTC")
  integer_knowledge <- double_knowledge
  storage.mode(integer_knowledge) <- "integer"
  expect_identical(typeof(double_knowledge), "double")
  expect_identical(typeof(integer_knowledge), "integer")
  make_facts <- function(knowledge_time) {
    ledgr_facts(ledgr_facts_sessions(
      data.frame(
        session_date = dates,
        status = rep("open", length(dates)),
        session_open = rep("09:30:00", length(dates)),
        session_close = rep("16:00:00", length(dates)),
        knowledge_time = knowledge_time,
        stringsAsFactors = FALSE
      ),
      venue_id = "TEST",
      timezone = "UTC"
    ))
  }
  double_facts <- make_facts(double_knowledge)
  integer_facts <- make_facts(integer_knowledge)
  expect_identical(
    typeof(integer_facts$families[[1L]]$rows$knowledge_time),
    "double"
  )

  double_snapshot <- ledgr_snapshot_from_df(double_bars, facts = double_facts)
  integer_snapshot <- ledgr_snapshot_from_df(integer_bars, facts = integer_facts)
  on.exit(ledgr_snapshot_close(double_snapshot), add = TRUE)
  on.exit(ledgr_snapshot_close(integer_snapshot), add = TRUE)

  read_bars <- function(snapshot) {
    DBI::dbGetQuery(
      ledgr:::get_connection(snapshot),
      paste(
        "SELECT instrument_id, ts_utc, open, high, low, close, volume",
        "FROM snapshot_bars WHERE snapshot_id = ?",
        "ORDER BY instrument_id, ts_utc"
      ),
      params = list(snapshot$snapshot_id)
    )
  }
  expect_identical(read_bars(integer_snapshot), read_bars(double_snapshot))
  read_sessions <- function(snapshot) {
    DBI::dbGetQuery(
      ledgr:::get_connection(snapshot),
      paste(
        "SELECT venue_id, session_date, effective_from, effective_to,",
        "knowledge_time, status, session_open, session_close, provenance_json",
        "FROM snapshot_sessions WHERE snapshot_id = ?",
        "ORDER BY venue_id, session_date"
      ),
      params = list(snapshot$snapshot_id)
    )
  }
  expect_identical(
    read_sessions(integer_snapshot),
    read_sessions(double_snapshot)
  )
  expect_identical(
    ledgr_snapshot_info(integer_snapshot)$snapshot_hash,
    ledgr_snapshot_info(double_snapshot)$snapshot_hash
  )

  invalid <- integer_bars
  invalid$ts_utc[[1L]] <- NA_integer_
  expect_error(
    ledgr_snapshot_from_df(invalid),
    "must be valid POSIXt values",
    class = "ledgr_invalid_args"
  )
})

testthat::test_that("ledgr_snapshot_from_df requires chronological bars per instrument", {
  ledgr_test_claim("LCL-1424", block = "LTB-1414",
    rule = "contract-snapshot-bar-validation", kind = "negative")
  bad <- test_bars
  idx <- which(bad$instrument_id == "TEST_A")
  bad[idx, ] <- bad[rev(idx), ]

  expect_error(
    ledgr_snapshot_from_df(bad),
    "chronological"
  )
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("Yahoo snapshots preserve extracted bars and their declared price basis", {
  ledgr_test_claim("LCL-0033", block = "LTB-0038",
    rule = "contract-availability-units-and-universe", kind = "reference")
  if (!requireNamespace("quantmod", quietly = TRUE)) {
    expect_error(ledgr_snapshot_from_yahoo(symbols = "AAPL", from = "2020-01-01", to = "2020-01-02"),
      "quantmod package required")
    return(invisible(NULL))
  }
  skip_if_not_installed("quantmod")
  skip_if_not_installed("xts")
  dates <- as.Date("2020-01-01") + 0:4
  yahoo_rows <- xts::xts(
    cbind(
      yahoo_mock.Open = 100 + 0:4,
      yahoo_mock.High = 101 + 0:4,
      yahoo_mock.Low = 99 + 0:4,
      yahoo_mock.Close = 100 + 0:4,
      yahoo_mock.Volume = rep(1000, 5L),
      yahoo_mock.Adjusted = 100 + 0:4
    ),
    order.by = dates
  )
  observed <- new.env(parent = emptyenv())
  observed$calls <- 0L
  testthat::local_mocked_bindings(
    getSymbols = function(...) {
      observed$calls <- observed$calls + 1L
      yahoo_rows
    },
    .package = "quantmod"
  )
  snap <- ledgr_snapshot_from_yahoo(
    symbols = "yahoo_mock",
    from = "2020-01-01",
    to = "2020-01-05",
    db_path = tempfile(fileext = ".duckdb")
  )
  on.exit(ledgr_snapshot_close(snap), add = TRUE)
  expect_s3_class(snap, "ledgr_snapshot")
  expect_equal(snap$metadata$n_bars, 5L)
  expect_equal(snap$metadata$n_instruments, 1L)
  expect_identical(snap$metadata$price_basis, "split_adjusted")
  expect_identical(observed$calls, 1L)

  undeclared <- ledgr_snapshot_from_yahoo(
    symbols = "yahoo_mock",
    from = "2020-01-01",
    to = "2020-01-05",
    db_path = tempfile(fileext = ".duckdb"),
    price_basis = NULL
  )
  on.exit(ledgr_snapshot_close(undeclared), add = TRUE)
  expect_null(undeclared$metadata$price_basis)
  expect_identical(observed$calls, 2L)

  skip_if_not_installed("xts")

  dates <- as.Date(c("2020-01-01", "2020-01-02"))
  x <- xts::xts(
    x = cbind(
      AAPL.Open = c(100, 101),
      AAPL.High = c(102, 103),
      AAPL.Low = c(99, 100),
      AAPL.Close = c(101, 102),
      AAPL.Volume = c(1000, 1100),
      AAPL.Adjusted = c(101, 102)
    ),
    order.by = dates
  )

  out <- ledgr:::ledgr_yahoo_extract_bars(x, "AAPL")
  expect_equal(nrow(out), 2)
  expect_equal(out$instrument_id[[1]], "AAPL")
  expect_equal(out$ts_utc[[1]], "2020-01-01T00:00:00Z")
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("bars CSV rounds OHLCV to 8 decimals", {
  ledgr_test_claim("LCL-1426", block = "LTB-1416",
    rule = "contract-snapshot-bar-validation", kind = "reference")
  snap <- seal_from_csv(c(
    "instrument_id,ts_utc,open,high,low,close,volume",
    "AAA,2020-01-01T00:00:00Z,1.000000001,1.000000009,1.000000001,1.000000005,10.000000009"
  ))
  on.exit(ledgr_snapshot_close(snap), add = TRUE)

  row <- read_bars(snap)
  testthat::expect_equal(nrow(row), 1L)
  testthat::expect_equal(as.numeric(row$open[[1]]), round(1.000000001, 8), tolerance = 1e-12)
  testthat::expect_equal(as.numeric(row$high[[1]]), round(1.000000009, 8), tolerance = 1e-12)
  testthat::expect_equal(as.numeric(row$close[[1]]), round(1.000000005, 8), tolerance = 1e-12)
  testthat::expect_equal(as.numeric(row$volume[[1]]), round(10.000000009, 8), tolerance = 1e-12)

  csv_path <- tempfile(fileext = ".csv")
  on.exit(unlink(csv_path), add = TRUE)
  utils::write.csv(test_bars, csv_path, row.names = FALSE)

  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  snap <- ledgr_snapshot_from_csv(csv_path, db_path = db_path)
  on.exit(ledgr_snapshot_close(snap), add = TRUE)

  expect_s3_class(snap, "ledgr_snapshot")
  expect_true(file.exists(snap$db_path))
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("a timestamp without a trailing Z is accepted and normalized", {
  ledgr_test_claim("LCL-1427", block = "LTB-1417",
    rule = "contract-snapshot-bar-validation", kind = "reference")
  snap <- seal_from_csv(c(
    "instrument_id,ts_utc,open,high,low,close",
    "AAA,2020-01-01T00:00:00,1,1,1,1",
    "AAA,2020-01-02T00:00:00,1,1,1,1"
  ))
  on.exit(ledgr_snapshot_close(snap), add = TRUE)

  testthat::expect_identical(snap$metadata$start_date, "2020-01-01T00:00:00Z")
  testthat::expect_identical(snap$metadata$end_date, "2020-01-02T00:00:00Z")
  testthat::expect_equal(nrow(read_bars(snap)), 2L)

  testthat::expect_identical(
    format(read_bars(snap, cols = "ts_utc")$ts_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    c("2020-01-01T00:00:00Z", "2020-01-02T00:00:00Z")
  )
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("UTF-8 BOM in bars CSV header is tolerated", {
  ledgr_test_claim("LCL-1428", block = "LTB-1418",
    rule = "contract-snapshot-bar-validation", kind = "reference")
  snap <- seal_from_csv(
    c(
      "instrument_id,ts_utc,open,high,low,close",
      "AAA,2020-01-01T00:00:00Z,1,1,1,1"
    ),
    bom = TRUE
  )
  on.exit(ledgr_snapshot_close(snap), add = TRUE)

  testthat::expect_equal(nrow(read_bars(snap, cols = "instrument_id")), 1L)

  testthat::expect_identical(as.character(read_bars(snap, cols = "instrument_id")$instrument_id), "AAA")
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("the mixed-form fallback produces literal canonical timestamps", {
  ledgr_test_claim("LCL-1429", block = "LTB-1419",
    rule = "contract-snapshot-bar-validation", kind = "reference")
  input <- c(
    "2020-01-02T00:00:00Z",
    "2020-01-01",
    "2020-01-03T14:30:00",
    "2020-01-01"
  )
  got <- ledgr:::ledgr_snapshot_normalize_ts_utc(input)

  expect_identical(
    got$ts_utc,
    c(
      "2020-01-02T00:00:00Z",
      "2020-01-01T00:00:00Z",
      "2020-01-03T14:30:00Z",
      "2020-01-01T00:00:00Z"
    )
  )
  expect_identical(
    got$ts_posix,
    as.POSIXct(
      c("2020-01-02 00:00:00", "2020-01-01 00:00:00",
        "2020-01-03 14:30:00", "2020-01-01 00:00:00"),
      tz = "UTC"
    )
  )

  expect_identical(
    ledgr:::ledgr_snapshot_normalize_ts_utc(
      as.POSIXct(c("2020-01-01 00:00:00", "2020-01-02 14:30:00"), tz = "UTC")
    )$ts_utc,
    c("2020-01-01T00:00:00Z", "2020-01-02T14:30:00Z")
  )
  expect_identical(
    ledgr:::ledgr_snapshot_normalize_ts_utc(as.Date(c("2020-01-01", "2020-01-02")))$ts_utc,
    c("2020-01-01T00:00:00Z", "2020-01-02T00:00:00Z")
  )
  expect_identical(
    ledgr:::ledgr_snapshot_normalize_ts_utc(c("2020-01-01", "2020-01-02"))$ts_utc,
    c("2020-01-01T00:00:00Z", "2020-01-02T00:00:00Z")
  )
  expect_identical(
    ledgr:::ledgr_snapshot_normalize_ts_utc(
      c("2020-01-01T00:00:00Z", "2020-01-02T14:30:37Z")
    )$ts_utc,
    c("2020-01-01T00:00:00Z", "2020-01-02T14:30:37Z")
  )
  expect_identical(
    ledgr:::ledgr_snapshot_normalize_ts_utc(
      c("2020-01-01T00:00:00", "2020-01-02T14:30:37")
    )$ts_utc,
    c("2020-01-01T00:00:00Z", "2020-01-02T14:30:37Z")
  )
  expect_identical(
    ledgr:::ledgr_snapshot_normalize_ts_utc(
      as.POSIXct(c("2020-01-01 00:00:00", "2020-01-02 14:30:37"), tz = "UTC")
    )$ts_utc,
    c("2020-01-01T00:00:00Z", "2020-01-02T14:30:37Z")
  )
  expect_identical(
    ledgr:::ledgr_snapshot_normalize_ts_utc(
      c("2020-01-01T00:00:00", "2020-01-02T14:30:00")
    )$ts_utc,
    c("2020-01-01T00:00:00Z", "2020-01-02T14:30:00Z")
  )
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("Invalid timestamp inputs refuse with the declared classes and messages", {
  ledgr_test_claim("LCL-1430", block = "LTB-1420",
    rule = "contract-snapshot-bar-validation", kind = "negative")
  args <- "ledgr_invalid_args"
  rejections <- list(
    list(input = c("2020-01-01", NA_character_), msg = "must be non-empty timestamps", cls = args),
    list(input = c("2020-01-01", ""), msg = "must be non-empty timestamps", cls = args),
    # Shaped like a date, so it reaches the date branch and fails there.
    list(input = c("2020-13-45", "2020-13-46"), msg = "contains invalid dates", cls = args),
    list(input = c("not a time", "also not"), msg = "must be a UTC timestamp",
         cls = "ledgr_invalid_timestamp"),
    list(input = as.POSIXct(c("2020-01-01", NA), tz = "UTC"), msg = "must be valid POSIXt values", cls = args),
    list(input = as.Date(c("2020-01-01", NA)), msg = "must be valid Date values", cls = args),
    list(input = c(1, 2), msg = "must be a non-empty ISO 8601 string",
         cls = "ledgr_invalid_timestamp"),
    list(input = factor(c("2020-01-01", "2020-01-02")),
         msg = "must be a non-empty ISO 8601 string", cls = "ledgr_invalid_timestamp")
  )

  for (case in rejections) {
    expect_error(
      ledgr:::ledgr_snapshot_normalize_ts_utc(case$input),
      case$msg,
      class = case$cls,
      info = case$msg
    )
  }
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("Invalid bars refuse sealing without publishing a hash or sealed status", {
  ledgr_test_claim("LCL-1439", block = "LTB-0222",
    rule = "contract-snapshot-bar-validation", kind = "negative",
    faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "cost_columns_short", "drop_hold", "fault_before_append", "targets_wrong_refusal"))
  cases <- list(
    list(update = "SET low = 0, close = 0", class = "ledgr_ohlc_non_positive"),
    list(update = "SET open = -1, low = -1", class = "ledgr_ohlc_non_positive"),
    list(update = "SET high = low - 1", class = "LEDGR_SNAPSHOT_OHLC_INVALID"),
    list(update = "SET low = high + 1", class = "LEDGR_SNAPSHOT_OHLC_INVALID"),
    list(update = "SET ts_utc = CAST('2020-01-01 00:00:00.250' AS TIMESTAMP)", class = "LEDGR_SNAPSHOT_SUBSECOND_TS"),
    list(update = "SET instrument_id = 'ZZZ'", class = "LEDGR_SNAPSHOT_REFERENTIAL_INTEGRITY"),
    list(update = NULL, class = "LEDGR_SNAPSHOT_EMPTY")
  )
  ids <- c("seal_zero", "seal_negative", "seal_high", "seal_low", "seal_subsecond", "seal_instrument", "seal_empty")
  for (i in seq_along(cases)) {
    case <- cases[[i]]
    con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
    snapshot_id <- "snapshot_20250101_000000_abcd"
    if (is.null(case$update)) {
      ledgr_create_schema(con)
      ledgr_snapshot_create(con, snapshot_id = snapshot_id, meta = list())
    } else {
      make_snapshot_with_data_seal(con, snapshot_id)
      DBI::dbExecute(con, paste("UPDATE snapshot_bars", case$update,
        "WHERE snapshot_id = ? AND instrument_id = 'AAA'"), params = list(snapshot_id))
    }
    condition <- testthat::expect_error(ledgr_snapshot_seal(con, snapshot_id), class = case$class, info = case$class)
    ledgr_test_expect_refusal("snapshot-validation", ids[[i]], stop(condition))
    row <- DBI::dbGetQuery(con,
      "SELECT status, sealed_at_utc, snapshot_hash, error_msg FROM snapshots WHERE snapshot_id = ?",
      params = list(snapshot_id))
    testthat::expect_identical(row$status, "CREATED", info = case$class)
    testthat::expect_true(is.na(row$sealed_at_utc[[1L]]), info = case$class)
    testthat::expect_true(is.na(row$snapshot_hash[[1L]]), info = case$class)
    testthat::expect_true(is.na(row$error_msg[[1L]]), info = case$class)
    DBI::dbDisconnect(con, shutdown = TRUE)
  }

  local({
  bars_csv <- make_csv_file(c(
    "instrument_id,ts_utc,open,high,low,close",
    "AAA,2020-01-01T00:00:00Z,10,5,9,10"
  ))

  testthat::expect_error(
    ledgr_snapshot_from_csv(bars_csv),
    "OHLC violation",
    class = "ledgr_invalid_args"
  )
  })

  local({
  days <- pit_consistency_days()
  at <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  set_aaa <- function(field, value, day = days[[3]]) {
    function(bars) {
      k <- bars$instrument_id == "AAA" & bars$ts_utc == at(day)
      bars[k, field] <- value
      bars
    }
  }
  # A fact-bearing snapshot refuses a zero, a negative, or a price that rounds
  # to zero at the stored 8 digits, naming the reason.
  for (edit in list(set_aaa(c("low", "close"), 0), set_aaa(c("open", "low"), -1), set_aaa("low", 4e-9))) {
    err <- testthat::expect_error(scale_test_events_snapshot(edit_bars = edit), class = "ledgr_availability_validation_failed")
    testthat::expect_match(conditionMessage(err), "ohlc_non_positive", fixed = TRUE)
  }
  # Under quarantine the row is excluded and recorded with its reason.
  quarantined <- scale_test_events_snapshot(edit_bars = set_aaa(c("low", "close"), 0), invalid_observations = "quarantine")
  on.exit(ledgr_snapshot_close(quarantined), add = TRUE)
  testthat::expect_identical(ledgr_snapshot_quarantine(quarantined)$reason, "ohlc_non_positive")
  testthat::expect_identical(
    DBI::dbGetQuery(ledgr:::get_connection(quarantined), "SELECT COUNT(*) AS n FROM snapshot_bars WHERE close <= 0 OR low <= 0")$n,
    0
  )
  # Zero volume with positive prices seals and fills.
  zero_volume <- scale_test_events_snapshot(edit_bars = function(bars) {
    bars$volume[bars$instrument_id == "AAA"] <- 0
    bars
  })
  on.exit(ledgr_snapshot_close(zero_volume), add = TRUE)
  buy_day <- as.character(days[[2]])
  buy <- function(ctx, params) {
    target <- ctx$hold()
    if (identical(substr(ctx$ts_utc, 1, 10), buy_day)) target[["AAA"]] <- 1
    target
  }
  exp <- ledgr_experiment(
    zero_volume, buy,
    universe = ledgr_universe_members("u"),
    valuation_policy = ledgr_valuation_stale(2), cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000)
  )
  close(ledgr_run(exp, run_id = "zero_volume_fill"))
  fills <- DBI::dbGetQuery(ledgr:::get_connection(zero_volume), "SELECT instrument_id FROM ledger_events WHERE run_id = 'zero_volume_fill' AND event_type = 'FILL'")
  testthat::expect_identical(fills$instrument_id, "AAA")

  dense <- data.frame(
    instrument_id = "AAA", ts_utc = at(days[1:3]), open = c(10, 11, 12), high = c(10, 11, 12),
    low = c(10, 11, 12), close = c(10, 11, 12), volume = c(100, 0, 100)
  )
  for (edit in list(set_aaa(c("low", "close"), 0), set_aaa(c("open", "low"), -1), set_aaa("low", 4e-9))) {
    testthat::expect_error(
      ledgr_snapshot_from_df(edit(dense), db_path = tempfile(fileext = ".duckdb")),
      class = "ledgr_ohlc_non_positive"
    )
  }
  dense_ok <- ledgr_snapshot_from_df(dense, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(dense_ok), add = TRUE)
  testthat::expect_identical(ledgr_snapshot_info(dense_ok)$status, "SEALED")
  })
})

testthat::test_that("UTC conversion preserves supported instants and refuses invalid timestamp strings", {
  ledgr_test_claim("LCL-1440", block = "LTB-1429",
    rule = "contract-snapshot-bar-validation", kind = "reference")
  expect_equal(ledgr_iso_utc(as.Date("2020-01-01")), "2020-01-01T00:00:00Z")

  ts <- as.POSIXct("2020-01-01 12:34:56", tz = "UTC")
  expect_equal(ledgr_iso_utc(ts), "2020-01-01T12:34:56Z")

  expect_equal(ledgr_iso_utc("2020-01-01"), "2020-01-01T00:00:00Z")
  expect_equal(ledgr_iso_utc("2020-01-01T00:00:00Z"), "2020-01-01T00:00:00Z")
  expect_equal(ledgr_iso_utc("2020-01-01T12:34:56"), "2020-01-01T12:34:56Z")

  expect_error(ledgr_iso_utc("01/02/2020"), "trailing `Z`")
  expect_error(ledgr_iso_utc("2020-01-01T12:34"), "2020-01-01T00:00:00Z", fixed = TRUE)
  expect_error(ledgr_iso_utc("2016-12-31T23:59:60Z"), "UTC timestamp")
  expect_error(ledgr_iso_utc(NA_character_), "non-empty")

  x <- ledgr_utc(c("2020-01-01", "2020-01-01 09:30:00", "2020-01-01T10:30:00Z"))
  expect_s3_class(x, "POSIXct")
  expect_identical(attr(x, "tzone"), "UTC")
  expect_identical(
    format(x, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    c("2020-01-01T00:00:00Z", "2020-01-01T09:30:00Z", "2020-01-01T10:30:00Z")
  )

  d <- ledgr_utc(as.Date(c("2020-01-01", "2020-01-02")))
  expect_identical(
    format(d, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    c("2020-01-01T00:00:00Z", "2020-01-02T00:00:00Z")
  )
  expect_error(ledgr_utc("not-a-date"), class = "ledgr_invalid_timestamp")
  expect_error(ledgr_utc(NA_character_), class = "ledgr_invalid_timestamp")
})

testthat::test_that("Vector UTC parsing matches the recorded scalar values and refusals", {
  ledgr_test_claim("LCL-0548", block = "LTB-0566",
    rule = "contract-snapshot-bar-validation", kind = "reference")
  oracle <- utils::read.csv(
    testthat::test_path("fixtures", "ledgr-utc-oracle.csv"),
    stringsAsFactors = FALSE, na.strings = "NA", encoding = "UTF-8"
  )
  valid <- oracle[oracle$set == "valid500", ]
  edge <- oracle[oracle$set == "edge", ]
  testthat::expect_identical(nrow(valid), 500L)
  testthat::expect_identical(nrow(edge), 32L)

  whole <- ledgr_utc(valid$input)
  testthat::expect_s3_class(whole, "POSIXct")
  testthat::expect_identical(attr(whole, "tzone"), "UTC")
  testthat::expect_identical(as.numeric(whole), valid$seconds)

  refused <- nzchar(edge$class)
  testthat::expect_identical(sum(refused), 21L)
  for (i in which(!refused)) {
    testthat::expect_identical(as.numeric(ledgr_utc(edge$input[[i]])), edge$seconds[[i]], info = edge$input[[i]])
  }
  for (i in which(refused)) {
    alone <- tryCatch(ledgr_utc(edge$input[[i]]), error = identity)
    testthat::expect_s3_class(alone, edge$class[[i]])
    testthat::expect_identical(conditionMessage(alone), edge$message[[i]], info = edge$input[[i]])
    for (at in c(0L, 2L, 5L)) {
      mixed <- append(valid$input[1:5], edge$input[[i]], after = at)
      err <- tryCatch(ledgr_utc(mixed), error = identity)
      testthat::expect_s3_class(err, edge$class[[i]])
      testthat::expect_identical(conditionMessage(err), edge$message[[i]], info = paste(edge$input[[i]], at))
    }
  }

  # Arabic-Indic digits match no accepted form after parsing.
  testthat::expect_error(ledgr_utc("\u0662\u0660\u0662\u0660-01-01"), class = "ledgr_invalid_timestamp")
  named <- ledgr_utc(c(a = "2020-01-01", b = "2020-01-02T00:00:00Z"))
  testthat::expect_null(names(named))
  for (x in list(c("2020-01-01", "2020-01-02"),
                 c("2020-01-01T00:00:00", "2020-01-02T00:00:00Z"),
                 c("2020-01-01", "2020-01-02 09:30:00", "2020-01-03T10:30:00Z"))) {
    testthat::expect_identical(ledgr_utc(I(x)), ledgr_utc(x))
    testthat::expect_identical(ledgr_utc(I(stats::setNames(x, seq_along(x)))), ledgr_utc(x))
  }
  testthat::expect_error(ledgr_utc(I(c("2020-01-01", "2020-02-30"))), class = "ledgr_invalid_timestamp")
  testthat::expect_identical(
    ledgr_utc(character()),
    structure(numeric(0), class = c("POSIXct", "POSIXt"), tzone = "UTC")
  )
})
