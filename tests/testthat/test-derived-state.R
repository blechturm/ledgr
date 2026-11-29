insert_test_run_ds <- function(con, run_id, cfg) {
  DBI::dbExecute(
    con,
    "
    INSERT INTO runs (
      run_id,
      created_at_utc,
      engine_version,
      config_json,
      config_hash,
      status,
      error_msg
    ) VALUES (?, ?, ?, ?, ?, ?, ?)
    ",
    params = list(
      run_id,
      as.POSIXct("2020-01-01 00:00:00", tz = "UTC"),
      "0.1.0",
      canonical_json(cfg),
      "config-hash",
      "CREATED",
      NA_character_
    )
  )
}

insert_bars_for_ts <- function(con, instrument_id, ts_utc, close, open = close, high = close, low = close, volume = 1) {
  DBI::dbExecute(
    con,
    "
    INSERT INTO bars (instrument_id, ts_utc, open, high, low, close, volume)
    VALUES (?, ?, ?, ?, ?, ?, ?)
    ",
    params = list(
      instrument_id,
      as.POSIXct(ts_utc, tz = "UTC"),
      as.numeric(open),
      as.numeric(high),
      as.numeric(low),
      as.numeric(close),
      as.numeric(volume)
    )
  )
}

read_equity_curve <- function(con, run_id) {
  df <- DBI::dbGetQuery(
    con,
    "
    SELECT *
    FROM equity_curve
    WHERE run_id = ?
    ORDER BY ts_utc
    ",
    params = list(run_id)
  )
  df$ts_utc <- format(as.POSIXct(df$ts_utc, tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  df
}

testthat::test_that("derived state reconstructs positions, cash, and equity_curve deterministically", {
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  ledgr_create_schema(con)

  run_id <- "run-derived-1"
  initial_cash <- 1000
  cfg <- list(
    db_path = ":memory:",
    engine = list(seed = 1L, tz = "UTC"),
    universe = list(instrument_ids = c("AAA")),
    backtest = list(
      start_ts_utc = "2020-01-02T00:00:00Z",
      end_ts_utc = "2020-01-03T00:00:00Z",
      pulse = "EOD",
      initial_cash = initial_cash
    ),
    fill_model = list(type = "next_open", spread_bps = 0, commission_fixed = 1),
    strategy = list(id = "hold_zero")
  )
  cfg <- ledgr_test_modernize_config(cfg, ledgr_cost_fixed_fee(1))
  insert_test_run_ds(con, run_id, cfg)

  DBI::dbAppendTable(con, "instruments", data.frame(instrument_id = "AAA"))
  insert_bars_for_ts(con, "AAA", "2020-01-02 00:00:00", close = 101)
  insert_bars_for_ts(con, "AAA", "2020-01-03 00:00:00", close = 102)

  fill_buy <- ledgr_test_next_open_fill(
    desired_qty_delta = 2,
    next_bar = list(instrument_id = "AAA", ts_utc = "2020-01-02T00:00:00Z", open = 100),
    spread_bps = 0,
    commission_fixed = 1
  )
  fill_sell <- ledgr_test_next_open_fill(
    desired_qty_delta = -1,
    next_bar = list(instrument_id = "AAA", ts_utc = "2020-01-03T00:00:00Z", open = 110),
    spread_bps = 0,
    commission_fixed = 1
  )

  # Cut 28 deletes the db_live writer ledgr_write_fill_events() (pulse
  # plumbing Section 7): the same one-row fill groups are published through
  # the surviving durable path, the output handler's write_fill_events() then
  # flush_pulse_events() and flush_pending(), as the fold's terminal transfer
  # does (ledgr_facts_emit(), R/fold-facts.R).
  handler <- ledgr:::ledgr_output_handler(
    ledgr:::ledgr_output_sink_duckdb(
      con = con,
      run_id = run_id,
      run_wall_start = as.POSIXct("2020-01-01 00:00:00", tz = "UTC")
    )
  )
  handler$init_buffers(2L)
  publish <- function(fill, event_seq) {
    handler$write_fill_events(fill$fill, fill$i, fill$instrument_id, event_seq, use_transaction = FALSE)
    handler$flush_pulse_events()
    if (handler$pending_event_count() > 0L) handler$flush_pending()
  }
  publish(fill_buy, 1L)
  publish(fill_sell, 2L)

  before_ledger <- DBI::dbGetQuery(con, "SELECT * FROM ledger_events WHERE run_id = ? ORDER BY event_seq", params = list(run_id))

  ds1 <- ledgr:::ledgr_rebuild_derived_state(con, run_id, initial_cash = initial_cash)
  testthat::expect_true(is.list(ds1))
  testthat::expect_equal(ds1$positions[["AAA"]], 1)

  expected_cash <- initial_cash + (-(2 * 100 + 1)) + (+(1 * 110 - 1))
  testthat::expect_equal(ds1$cash, expected_cash)

  eq1 <- read_equity_curve(con, run_id)
  testthat::expect_equal(nrow(eq1), 2L)
  testthat::expect_identical(eq1$ts_utc, c("2020-01-02T00:00:00Z", "2020-01-03T00:00:00Z"))
  testthat::expect_equal(eq1$equity[[1]], eq1$cash[[1]] + eq1$positions_value[[1]])
  testthat::expect_equal(eq1$equity[[2]], eq1$cash[[2]] + eq1$positions_value[[2]])
  testthat::expect_equal(eq1$positions_value[[2]], 1 * 102)

  ds2 <- ledgr:::ledgr_rebuild_derived_state(con, run_id, initial_cash = initial_cash)
  eq2 <- read_equity_curve(con, run_id)
  testthat::expect_equal(eq2, eq1)
  testthat::expect_equal(ds2$positions[["AAA"]], ds1$positions[["AAA"]])
  testthat::expect_equal(ds2$cash, ds1$cash)

  after_ledger <- DBI::dbGetQuery(con, "SELECT * FROM ledger_events WHERE run_id = ? ORDER BY event_seq", params = list(run_id))
  testthat::expect_equal(after_ledger, before_ledger)
})

testthat::test_that("empty ledger produces empty equity_curve and preserves initial_cash", {
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  ledgr_create_schema(con)

  run_id <- "run-derived-empty"
  initial_cash <- 500
  cfg <- list(
    db_path = ":memory:",
    engine = list(seed = 1L, tz = "UTC"),
    universe = list(instrument_ids = c("AAA", "BBB")),
    backtest = list(
      start_ts_utc = "2020-01-01T00:00:00Z",
      end_ts_utc = "2020-01-03T00:00:00Z",
      pulse = "EOD",
      initial_cash = initial_cash
    ),
    fill_model = list(type = "next_open", spread_bps = 0, commission_fixed = 0),
    strategy = list(id = "hold_zero")
  )
  cfg <- ledgr_test_modernize_config(cfg)
  insert_test_run_ds(con, run_id, cfg)

  DBI::dbExecute(con, "INSERT INTO instruments (instrument_id) VALUES ('AAA'), ('BBB')")
  for (ts in c("2020-01-01 00:00:00", "2020-01-02 00:00:00", "2020-01-03 00:00:00")) {
    insert_bars_for_ts(con, "AAA", ts, close = 1)
    insert_bars_for_ts(con, "BBB", ts, close = 2)
  }

  ds <- ledgr:::ledgr_rebuild_derived_state(con, run_id, initial_cash = initial_cash)
  testthat::expect_equal(length(ds$positions), 0L)
  testthat::expect_equal(ds$cash, initial_cash)

  eq <- read_equity_curve(con, run_id)
  testthat::expect_equal(nrow(eq), 3L)
  testthat::expect_true(all(eq$cash == initial_cash))
  testthat::expect_true(all(eq$positions_value == 0))
  testthat::expect_true(all(eq$equity == initial_cash))
})

testthat::test_that("rebuild failure does not delete existing equity_curve rows", {
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  ledgr_create_schema(con)

  run_id <- "run-derived-err"
  initial_cash <- 100
  cfg <- list(
    db_path = ":memory:",
    engine = list(seed = 1L, tz = "UTC"),
    universe = list(instrument_ids = c("AAA")),
    backtest = list(
      start_ts_utc = "2020-01-02T00:00:00Z",
      end_ts_utc = "2020-01-03T00:00:00Z",
      pulse = "EOD",
      initial_cash = initial_cash
    ),
    fill_model = list(type = "next_open", spread_bps = 0, commission_fixed = 0),
    strategy = list(id = "hold_zero")
  )
  cfg <- ledgr_test_modernize_config(cfg)
  insert_test_run_ds(con, run_id, cfg)

  DBI::dbAppendTable(con, "instruments", data.frame(instrument_id = "AAA"))
  insert_bars_for_ts(con, "AAA", "2020-01-02 00:00:00", close = 10)
  insert_bars_for_ts(con, "AAA", "2020-01-03 00:00:00", close = 10)

  # Insert a structurally complete fill whose typed effects are wrong, so the
  # accounting boundary fails before replacing existing derived rows.
  DBI::dbExecute(
    con,
    "
    INSERT INTO ledger_events (
      event_id, run_id, ts_utc, event_type, instrument_id,
      side, qty, price, fee, event_seq, cash_delta, position_delta
    ) VALUES (
      'bad_00000001', ?, TIMESTAMP '2020-01-02 00:00:00', 'FILL', 'AAA',
      'BUY', 1, 10, 0, 1, 0, 0
    )
    ",
    params = list(run_id)
  )

  # Seed an existing derived row to ensure we don't delete it on failure.
  DBI::dbExecute(
    con,
    "
    INSERT INTO equity_curve (run_id, ts_utc, cash, positions_value, equity, realized_pnl, unrealized_pnl)
    VALUES (?, ?, ?, ?, ?, ?, ?)
    ",
    params = list(
      run_id,
      as.POSIXct("2000-01-01 00:00:00", tz = "UTC"),
      1, 0, 1, 0, 0
    )
  )

  testthat::expect_error(
    ledgr:::ledgr_rebuild_derived_state(con, run_id, initial_cash = initial_cash),
    class = "ledgr_invalid_ledger_meta"
  )

  eq <- read_equity_curve(con, run_id)
  testthat::expect_equal(nrow(eq), 1L)
  testthat::expect_identical(eq$ts_utc[[1]], "2000-01-01T00:00:00Z")
})

testthat::test_that("[LTB-0238] the dense close map is one indexed pass with per-pulse checks in order", {
  con <- DBI::dbConnect(duckdb::duckdb(), ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  ts <- as.POSIXct("2020-01-01 21:00:00", tz = "UTC") + 86400 * 0:3
  ids <- c("AAA", "BBB")
  close_map <- function(bars) {
    DBI::dbWriteTable(con, "bars", bars, overwrite = TRUE)
    ids_sql <- paste(DBI::dbQuoteString(con, ids), collapse = ", ")
    ledgr:::ledgr_derived_state_dense_close_map(con, ids_sql, ids, ts, ts[[1]], ts[[4]])
  }
  full <- data.frame(instrument_id = rep(ids, each = 4L), ts_utc = rep(ts, 2L), close = c(1, 2, 3, 4, 11, 12, 13, 14))
  marks <- close_map(full[sample(nrow(full)), ])
  testthat::expect_identical(marks, matrix(c(1, 11, 2, 12, 3, 13, 4, 14), 2L, dimnames = list(ids, NULL)))
  testthat::expect_identical(marks[, 3], c(AAA = 3, BBB = 13))

  # Pulse 2 lacks BBB and pulse 3 has a non-finite close: the earlier pulse wins.
  gap <- full[!(full$instrument_id == "BBB" & full$ts_utc == ts[[2]]), ]
  gap$close[gap$instrument_id == "AAA" & gap$ts_utc == ts[[3]]] <- NaN
  testthat::expect_error(close_map(gap), "Missing bars.close for universe at ts_utc=2020-01-02T21:00:00Z.",
                         fixed = TRUE, class = "ledgr_missing_bars")
  # A duplicated AAA row keeps the count but leaves BBB missing.
  dup <- rbind(full[!(full$instrument_id == "BBB" & full$ts_utc == ts[[3]]), ], full[full$instrument_id == "AAA" & full$ts_utc == ts[[3]], ])
  testthat::expect_error(close_map(dup), "Missing bars.close for some instruments at ts_utc=2020-01-03T21:00:00Z.",
                         fixed = TRUE, class = "ledgr_missing_bars")
  bad <- full
  bad$close[bad$instrument_id == "BBB" & bad$ts_utc == ts[[4]]] <- Inf
  testthat::expect_error(close_map(bad), "bars.close must be finite (no NA) at ts_utc=2020-01-04T21:00:00Z for mark-to-market.",
                         fixed = TRUE, class = "ledgr_missing_bars")
})
