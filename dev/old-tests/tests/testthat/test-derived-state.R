# The derived-state rebuild (contracts.md#contract-result-reconstruction):
# positions, cash and the equity curve rebuilt from stored ledger events and
# bars, the empty-ledger case, atomic replacement and the dense close map.
#
# Reference: hand arithmetic on two literal fills, literal equity rows and
# the close map's literal matrix and messages.
# Invariant: a second rebuild changes nothing and the ledger is never written.
# Negative: invalid typed fill effects refuse without deleting stored rows;
# the close map's checks refuse in pulse order.
#
# Not tested here: ledgr_state_reconstruct() on fold runs with stale or frozen
# marks (test-fold-finalisation.R) and the result readers (the result-* files).

insert_test_run_ds <- function(con, run_id, cfg) {
  DBI::dbExecute(
    con,
    "INSERT INTO runs (run_id, created_at_utc, engine_version, config_json, config_hash, status, error_msg)
     VALUES (?, ?, ?, ?, ?, ?, ?)",
    params = list(run_id, as.POSIXct("2020-01-01 00:00:00", tz = "UTC"), "0.1.0", canonical_json(cfg),
                  "config-hash", "CREATED", NA_character_)
  )
}

insert_bars_for_ts <- function(con, instrument_id, ts_utc, close, open = close, high = close, low = close, volume = 1) {
  DBI::dbExecute(
    con,
    "INSERT INTO bars (instrument_id, ts_utc, open, high, low, close, volume) VALUES (?, ?, ?, ?, ?, ?, ?)",
    params = list(instrument_id, as.POSIXct(ts_utc, tz = "UTC"), as.numeric(open), as.numeric(high),
                  as.numeric(low), as.numeric(close), as.numeric(volume))
  )
}

read_equity_curve <- function(con, run_id) {
  df <- DBI::dbGetQuery(con, "SELECT * FROM equity_curve WHERE run_id = ? ORDER BY ts_utc", params = list(run_id))
  df$ts_utc <- format(as.POSIXct(df$ts_utc, tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  df
}

# A bar-native run's stored config: one window, next-open fills.
derived_state_cfg <- function(ids, start, end, initial_cash, commission_fixed, cost_model = ledgr_cost_zero()) {
  ledgr_test_modernize_config(list(
    db_path = ":memory:",
    engine = list(seed = 1L, tz = "UTC"),
    universe = list(instrument_ids = ids),
    backtest = list(start_ts_utc = start, end_ts_utc = end, pulse = "EOD", initial_cash = initial_cash),
    fill_model = list(type = "next_open", spread_bps = 0, commission_fixed = commission_fixed),
    strategy = list(id = "hold_zero")
  ), cost_model)
}

testthat::test_that("a rebuild replays stored fills into positions, fee-adjusted cash and marked equity, idempotently; an empty ledger keeps the opening cash, also through ledgr_state_reconstruct()", {
  ledgr_test_claim("LCL-1311", block = "LTB-1311", rule = "contract-result-reconstruction", kind = "reference")
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  ledgr_create_schema(con)

  run_id <- "run-derived-1"
  initial_cash <- 1000
  insert_test_run_ds(con, run_id, derived_state_cfg("AAA", "2020-01-02T00:00:00Z", "2020-01-03T00:00:00Z",
                                                    initial_cash, 1, ledgr_cost_fixed_fee(1)))
  DBI::dbAppendTable(con, "instruments", data.frame(instrument_id = "AAA"))
  insert_bars_for_ts(con, "AAA", "2020-01-02 00:00:00", close = 101)
  insert_bars_for_ts(con, "AAA", "2020-01-03 00:00:00", close = 102)
  fill <- function(qty, ts, open) {
    ledgr_test_next_open_fill(desired_qty_delta = qty, next_bar = list(instrument_id = "AAA", ts_utc = ts, open = open),
                              spread_bps = 0, commission_fixed = 1)
  }
  # The fills are published through the durable output handler, as the fold's
  # terminal transfer does.
  handler <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_duckdb(
    con = con, run_id = run_id, run_wall_start = as.POSIXct("2020-01-01 00:00:00", tz = "UTC")))
  handler$init_buffers(2L)
  publish <- function(fill, event_seq) {
    handler$write_fill_events(fill$fill, fill$i, fill$instrument_id, event_seq, use_transaction = FALSE)
    handler$flush_pulse_events()
    if (handler$pending_event_count() > 0L) handler$flush_pending()
  }
  publish(fill(2, "2020-01-02T00:00:00Z", 100), 1L)
  publish(fill(-1, "2020-01-03T00:00:00Z", 110), 2L)
  ledger <- function() DBI::dbGetQuery(con, "SELECT * FROM ledger_events WHERE run_id = ? ORDER BY event_seq", params = list(run_id))
  before_ledger <- ledger()

  ds1 <- ledgr:::ledgr_rebuild_derived_state(con, run_id, initial_cash = initial_cash)
  testthat::expect_true(is.list(ds1))
  testthat::expect_equal(ds1$positions[["AAA"]], 1)
  # Buy 2 at 100 with a fee of 1, sell 1 at 110 with a fee of 1.
  testthat::expect_equal(ds1$cash, initial_cash + (-(2 * 100 + 1)) + (+(1 * 110 - 1)))
  eq1 <- read_equity_curve(con, run_id)
  testthat::expect_equal(nrow(eq1), 2L)
  testthat::expect_identical(eq1$ts_utc, c("2020-01-02T00:00:00Z", "2020-01-03T00:00:00Z"))
  testthat::expect_equal(eq1$equity, eq1$cash + eq1$positions_value)
  testthat::expect_equal(eq1$positions_value[[2]], 1 * 102)

  ds2 <- ledgr:::ledgr_rebuild_derived_state(con, run_id, initial_cash = initial_cash)
  testthat::expect_equal(read_equity_curve(con, run_id), eq1, info = "a second rebuild changes nothing")
  testthat::expect_equal(ds2$positions[["AAA"]], ds1$positions[["AAA"]])
  testthat::expect_equal(ds2$cash, ds1$cash)
  testthat::expect_equal(ledger(), before_ledger, info = "the rebuild never writes the ledger")

  # A second run with no ledger events on two instruments and three bars.
  empty <- "run-derived-empty"
  insert_test_run_ds(con, empty, derived_state_cfg(c("AAA", "BBB"), "2020-01-01T00:00:00Z", "2020-01-03T00:00:00Z", 500, 0))
  DBI::dbExecute(con, "INSERT INTO instruments (instrument_id) VALUES ('BBB')")
  insert_bars_for_ts(con, "AAA", "2020-01-01 00:00:00", close = 1)
  for (ts in c("2020-01-01 00:00:00", "2020-01-02 00:00:00", "2020-01-03 00:00:00")) insert_bars_for_ts(con, "BBB", ts, close = 2)
  ds <- ledgr:::ledgr_rebuild_derived_state(con, empty, initial_cash = 500)
  testthat::expect_equal(length(ds$positions), 0L)
  testthat::expect_equal(ds$cash, 500)
  eq <- read_equity_curve(con, empty)
  testthat::expect_equal(nrow(eq), 3L)
  testthat::expect_true(all(eq$cash == 500))
  testthat::expect_true(all(eq$positions_value == 0))
  testthat::expect_true(all(eq$equity == 500))
  # The public wrapper rebuilds the same run and returns its state: one
  # position row per universe instrument and the three persisted equity rows.
  out <- ledgr_state_reconstruct(empty, con)
  testthat::expect_true(all(c("positions", "cash", "pnl", "equity_curve") %in% names(out)))
  testthat::expect_equal(nrow(out$positions), 2)
  testthat::expect_equal(nrow(out$equity_curve), 3)
  testthat::expect_equal(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM equity_curve WHERE run_id = ?", params = list(empty))$n[[1]], 3)
})

testthat::test_that("a rebuild that refuses invalid typed fill effects keeps the stored equity rows", {
  ledgr_test_claim("LCL-1312", block = "LTB-1312", rule = "contract-result-reconstruction", kind = "negative")
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  ledgr_create_schema(con)

  run_id <- "run-derived-err"
  insert_test_run_ds(con, run_id, derived_state_cfg("AAA", "2020-01-02T00:00:00Z", "2020-01-03T00:00:00Z", 100, 0))
  DBI::dbAppendTable(con, "instruments", data.frame(instrument_id = "AAA"))
  insert_bars_for_ts(con, "AAA", "2020-01-02 00:00:00", close = 10)
  insert_bars_for_ts(con, "AAA", "2020-01-03 00:00:00", close = 10)
  # A structurally complete fill whose typed effects are wrong (zero cash and
  # position deltas for a buy), so the accounting boundary fails before any
  # derived row is replaced.
  DBI::dbExecute(con, "
    INSERT INTO ledger_events (event_id, run_id, ts_utc, event_type, instrument_id, side, qty, price, fee, event_seq,
      cash_delta, position_delta)
    VALUES ('bad_00000001', ?, TIMESTAMP '2020-01-02 00:00:00', 'FILL', 'AAA', 'BUY', 1, 10, 0, 1, 0, 0)",
    params = list(run_id))
  DBI::dbExecute(con, "
    INSERT INTO equity_curve (run_id, ts_utc, cash, positions_value, equity, realized_pnl, unrealized_pnl)
    VALUES (?, ?, ?, ?, ?, ?, ?)",
    params = list(run_id, as.POSIXct("2000-01-01 00:00:00", tz = "UTC"), 1, 0, 1, 0, 0))

  testthat::expect_error(ledgr:::ledgr_rebuild_derived_state(con, run_id, initial_cash = 100),
                         class = "ledgr_invalid_ledger_meta")
  eq <- read_equity_curve(con, run_id)
  testthat::expect_equal(nrow(eq), 1L, info = "a refused rebuild deletes no stored row")
  testthat::expect_identical(eq$ts_utc[[1]], "2000-01-01T00:00:00Z")
})

testthat::test_that("the dense close map is one indexed pass with per-pulse checks in order", {
  ledgr_test_claim("LCL-0236", block = "LTB-0238", rule = "contract-result-reconstruction", kind = "negative")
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
