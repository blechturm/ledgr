# contracts.md#contract-persistence-completion-evidence
# contracts.md#contract-result-completion-and-valuation
# contracts.md#contract-snapshot-open-and-trust
#
# Reference: literal values, recorded fixtures and independent arithmetic.
# Invariant: identity, ordering and persistence relations on the stated inputs.
#
# Not tested here: seal identity and verification (test-snapshot-identity.R);
# invalid bars (test-snapshot-bar-validation.R).


make_manual_csv_bars <- function() {
  data.frame(
    instrument_id = rep(c("AAA", "BBB"), each = 4L),
    ts_utc = rep(
      c(
        "2020-04-01T00:00:00Z",
        "2020-04-02T00:00:00Z",
        "2020-04-03T00:00:00Z",
        "2020-04-04T00:00:00Z"
      ),
      2L
    ),
    open = c(100, 101, 102, 103, 50, 49, 48, 47),
    high = c(101, 102, 103, 104, 51, 50, 49, 48),
    low = c(99, 100, 101, 102, 49, 48, 47, 46),
    close = c(100, 102, 101, 104, 50, 48, 49, 47),
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

seal_manual_snapshot <- function(bars, meta = list(), snapshot_id = "manual_snapshot") {
  db_path <- tempfile(fileext = ".duckdb")
  con <- ledgr_db_init(db_path)
  on.exit(if (DBI::dbIsValid(con)) DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)

  ledgr_snapshot_create(con, snapshot_id = snapshot_id, meta = meta)
  ledgr_test_fill_snapshot(con, snapshot_id, bars)
  hash <- ledgr_snapshot_seal(con, snapshot_id)
  info <- ledgr_snapshot_info(con, snapshot_id)

  list(db_path = db_path, snapshot_id = snapshot_id, hash = hash, info = info)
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

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("restart replaces attempt output and matches a clean run", {
  ledgr_test_claim("LCL-1400", block = "LTB-1400",
    rule = "contract-persistence-completion-evidence", kind = "invariant",
    faults = c("batch_fault", "cost_columns_short", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  instrument_ids <- c("AAA")
  ts_utc <- c("2020-01-01 00:00:00", "2020-01-02 00:00:00", "2020-01-03 00:00:00", "2020-01-04 00:00:00")
  bars <- ledgr_test_make_bars(instrument_ids, ts_utc)

  db_resume <- ledgr_test_make_db(instrument_ids, ts_utc, bars_df = bars, shuffle = TRUE)
  cfg <- list(
    db_path = db_resume,
    engine = list(seed = 1L, tz = "UTC"),
    universe = list(instrument_ids = instrument_ids),
    backtest = list(
      start_ts_utc = "2020-01-01T00:00:00Z",
      end_ts_utc = "2020-01-04T00:00:00Z",
      pulse = "EOD",
      initial_cash = 1000
    ),
    fill_model = list(type = "next_open", spread_bps = 0, commission_fixed = 0),
    features = list(enabled = TRUE, defs = list(list(id = "sma_2"))),
    strategy = list(id = "hold_zero", params = list())
  )
  cfg <- ledgr_test_modernize_config(cfg)
  cfg <- ledgr_test_use_state_counter(cfg)
  cfg <- ledgr_test_snapshot_backed_config(cfg, bars, "at8_snapshot")

  run_id <- "at8-run-1"
  ledgr:::ledgr_run_fold(cfg, run_id = run_id, control = list(max_pulses = 1L),
    history_substrate = ledgr_test_config_substrate(cfg))
  gc()
  Sys.sleep(0.05)
  ledgr_run_config(cfg, run_id = run_id, history_substrate = ledgr_test_config_substrate(cfg))

  gc()
  Sys.sleep(0.05)

  h1 <- ledgr_test_open_duckdb(db_resume)
  on.exit(ledgr_test_close_duckdb(h1$con, h1$drv), add = TRUE)

  seqs <- DBI::dbGetQuery(h1$con, "SELECT event_seq FROM ledger_events WHERE run_id = ? ORDER BY event_seq", params = list(run_id))$event_seq
  testthat::expect_identical(as.integer(seqs), seq_along(seqs))

  ledger_resume <- ledgr_test_fetch_ledger_core(h1$con, run_id)
  eq_resume <- ledgr_test_fetch_equity_curve_core(h1$con, run_id)
  testthat::expect_false("strategy_state" %in% DBI::dbListTables(h1$con))

  db_clean <- ledgr_test_make_db(instrument_ids, ts_utc, bars_df = bars, shuffle = TRUE)
  cfg_clean <- cfg
  cfg_clean$db_path <- db_clean
  cfg_clean <- ledgr_test_snapshot_backed_config(cfg_clean, bars, "at8_snapshot_clean")
  ledgr_run_config(cfg_clean, run_id = run_id, history_substrate = ledgr_test_config_substrate(cfg_clean))

  gc()
  Sys.sleep(0.05)

  h2 <- ledgr_test_open_duckdb(db_clean)
  on.exit(ledgr_test_close_duckdb(h2$con, h2$drv), add = TRUE)

  ledger_clean <- ledgr_test_fetch_ledger_core(h2$con, run_id)
  eq_clean <- ledgr_test_fetch_equity_curve_core(h2$con, run_id)
  testthat::expect_equal(ledger_resume, ledger_clean)
  testthat::expect_equal(eq_resume, eq_clean)
})

testthat::test_that("an INCOMPLETE run with a fill after its achieved end reconstructs", {
  ledgr_test_claim("LCL-0219", block = "LTB-0219",
    rule = "contract-persistence-completion-evidence", kind = "reference",
    faults = c("batch_fault", "context_lost_at_growth", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "targets_wrong_refusal", "worker_capacity_lowered"))
  snapshot <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  days <- pit_consistency_days()
  # BBB bought for the day-5 open stops the run at day 6 (no bar, no stale
  # allowance); AAA decided on day 5 fills at day 6's open, after the achieved end.
  bbb_day <- as.character(days[[4]])
  aaa_day <- as.character(days[[5]])
  strategy <- function(ctx, params) {
    target <- ctx$hold()
    day <- substr(ctx$ts_utc, 1, 10)
    if (identical(day, bbb_day)) target[["BBB"]] <- 1
    if (identical(day, aaa_day)) target[["AAA"]] <- 1
    target
  }
  exp <- ledgr_experiment(
    snapshot, strategy,
    universe = ledgr_universe_members("u"),
    valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero(),
    opening = ledgr_opening(cash = 1000)
  )
  close(ledgr_run(exp, run_id = "post_prefix_fill"))
  stored <- pit_consistency_stored(con, "post_prefix_fill")
  testthat::expect_identical(stored$completion$intended_terminal_status, "INCOMPLETE")
  testthat::expect_true(stored$completion$last_executed_ts_utc > stored$completion$achieved_end_utc)
  fills <- DBI::dbGetQuery(con, "SELECT instrument_id FROM ledger_events WHERE run_id = 'post_prefix_fill' AND event_type = 'FILL' ORDER BY event_seq")
  testthat::expect_identical(fills$instrument_id, c("BBB", "AAA"))

  rebuilt <- ledgr_state_reconstruct("post_prefix_fill", con)
  after <- pit_consistency_stored(con, "post_prefix_fill")
  testthat::expect_equal(after$equity, stored$equity, tolerance = 0)
  qty <- stats::setNames(rebuilt$positions$qty, rebuilt$positions$instrument_id)
  testthat::expect_identical(unname(qty[["BBB"]]), 1)
  testthat::expect_identical(unname(qty[["AAA"]]), 0)
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("ledgr_snapshot_from_df allows custom snapshot IDs and warns on malformed generated-style IDs", {
  ledgr_test_claim("LCL-1423", block = "LTB-1413",
    rule = "contract-snapshot-open-and-trust", kind = "reference")
  expect_warning(
    snap <- ledgr_snapshot_from_df(test_bars, snapshot_id = "research_baseline"),
    NA
  )
  on.exit(ledgr_snapshot_close(snap), add = TRUE)

  expect_warning(
    snap_bad <- ledgr_snapshot_from_df(test_bars, snapshot_id = "snapshot_bad"),
    class = "ledgr_snapshot_id_noncanonical"
  )
  on.exit(ledgr_snapshot_close(snap_bad), add = TRUE)
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("Direct construction infers metadata and runs without rehashing selector bars", {
  ledgr_test_claim("LCL-1425", block = "LTB-1415",
    rule = "contract-snapshot-open-and-trust", kind = "reference",
    faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- seal_manual_snapshot(make_manual_csv_bars())
  on.exit(unlink(snapshot$db_path), add = TRUE)

  meta <- ledgr:::ledgr_json_read_nested(snapshot$info$meta_json[[1]])
  expect_equal(meta$n_bars, 8L)
  expect_equal(meta$n_instruments, 2L)
  expect_equal(meta$start_date, "2020-04-01T00:00:00Z")
  expect_equal(meta$end_date, "2020-04-04T00:00:00Z")

  loaded <- ledgr_snapshot_open(snapshot$db_path, snapshot$snapshot_id, verify = TRUE)
  on.exit(ledgr_snapshot_close(loaded), add = TRUE)
  expect_equal(loaded$metadata$start_date, "2020-04-01T00:00:00Z")
  expect_equal(loaded$metadata$end_date, "2020-04-04T00:00:00Z")

  strategy <- function(ctx, params) {
    ctx$flat()
  }
  exp <- ledgr_experiment(
    snapshot = loaded,
    strategy = strategy,
    opening = ledgr_opening(cash = 10000),
    universe = c("AAA", "BBB"),
  cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, params = list(), run_id = "manual-csv-run")
  on.exit(close(bt), add = TRUE)

  expect_s3_class(bt, "ledgr_backtest")
  expect_true(nrow(ledgr_results(bt, "equity")) > 0L)

  snapshot <- seal_manual_snapshot(
    make_manual_csv_bars(),
    meta = list(description = "manual research fixture", n_bars = 999L)
  )
  on.exit(unlink(snapshot$db_path), add = TRUE)

  meta <- ledgr:::ledgr_json_read_nested(snapshot$info$meta_json[[1]])
  expect_equal(meta$description, "manual research fixture")
  expect_equal(meta$n_bars, 999L)
  expect_equal(meta$n_instruments, 2L)
  expect_equal(meta$start_date, "2020-04-01T00:00:00Z")
  expect_equal(meta$end_date, "2020-04-04T00:00:00Z")
})

testthat::test_that("Snapshot creation persists metadata, generates IDs and refuses duplicates", {
  ledgr_test_claim("LCL-1431", block = "LTB-1421",
    rule = "contract-snapshot-open-and-trust", kind = "reference")
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  ledgr_create_schema(con)

  snapshot_id <- "snapshot_20250101_000000_abcd"
  out <- ledgr_snapshot_create(con, snapshot_id = snapshot_id, meta = list(a = 1, b = "x"))
  testthat::expect_identical(out, snapshot_id)

  row <- DBI::dbGetQuery(con, "SELECT snapshot_id, status, meta_json FROM snapshots WHERE snapshot_id = ?", params = list(snapshot_id))
  testthat::expect_equal(nrow(row), 1L)
  testthat::expect_identical(row$status[[1]], "CREATED")
  testthat::expect_identical(row$meta_json[[1]], as.character(canonical_json(list(a = 1, b = "x"))))

  id <- ledgr_snapshot_create(con, snapshot_id = NULL, meta = list())
  testthat::expect_true(is.character(id) && length(id) == 1 && nzchar(id))
  testthat::expect_match(id, "^snapshot_\\d{8}_\\d{6}_[0-9a-f]{4}$")

  testthat::expect_error(ledgr_snapshot_create(con, snapshot_id = snapshot_id, meta = list()),
    class = "ledgr_snapshot_exists")
})

testthat::test_that("Snapshot discovery returns metadata and counts through connections and paths", {
  ledgr_test_claim("LCL-1432", block = "LTB-1422",
    rule = "contract-snapshot-open-and-trust", kind = "reference")
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  ledgr_create_schema(con)

  snapshot_id <- "snapshot_20250101_000000_abcd"
  ledgr_snapshot_create(con, snapshot_id = snapshot_id, meta = list())

  df <- ledgr_snapshot_list(con)
  testthat::expect_true(is.data.frame(df))
  testthat::expect_s3_class(df, "tbl_df")
  required <- c(
    "snapshot_id",
    "status",
    "created_at_utc",
    "sealed_at_utc",
    "snapshot_hash",
    "bar_count",
    "instrument_count",
    "meta_json",
    "error_msg"
  )
  testthat::expect_true(all(required %in% names(df)))

  one <- df[df$snapshot_id == snapshot_id, , drop = FALSE]
  testthat::expect_equal(nrow(one), 1L)
  testthat::expect_identical(one$status[[1]], "CREATED")
  testthat::expect_true(grepl("^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$", one$created_at_utc[[1]]))
  testthat::expect_true(is.na(one$sealed_at_utc[[1]]))
  testthat::expect_true(is.na(one$snapshot_hash[[1]]) || !nzchar(one$snapshot_hash[[1]]))
  testthat::expect_equal(one$bar_count[[1]], 0L)
  testthat::expect_equal(one$instrument_count[[1]], 0L)

  created <- ledgr_snapshot_list(con, status = "CREATED")
  testthat::expect_s3_class(created, "tbl_df")
  testthat::expect_true(all(created$status == "CREATED"))
  empty <- ledgr_snapshot_list(con, status = "SEALED")
  testthat::expect_s3_class(empty, "tbl_df")
  testthat::expect_equal(nrow(empty), 0L)
  testthat::expect_error(ledgr_snapshot_list(con, status = "NOPE"), class = "ledgr_invalid_args")

  path <- tempfile(fileext = ".duckdb")
  disk <- ledgr_db_init(path)
  disk_id <- ledgr_snapshot_create(disk, snapshot_id = snapshot_id, meta = list())
  DBI::dbDisconnect(disk, shutdown = TRUE)
  from_path <- ledgr_snapshot_list(path)
  testthat::expect_s3_class(from_path, "tbl_df")
  testthat::expect_equal(nrow(from_path), 1L)
  testthat::expect_identical(from_path$snapshot_id[[1L]], disk_id)
})

testthat::test_that("ledgr_snapshot_info returns required columns and counts", {
  ledgr_test_claim("LCL-1434", block = "LTB-1424",
    rule = "contract-snapshot-open-and-trust", kind = "reference")
  db_path <- tempfile(fileext = ".duckdb")
  con <- ledgr_db_init(db_path)
  drv <- attr(con, "ledgr_duckdb_drv")
  on.exit(suppressWarnings(try(DBI::dbDisconnect(con, shutdown = TRUE), silent = TRUE)), add = TRUE)
  on.exit(suppressWarnings(try(duckdb::duckdb_shutdown(drv), silent = TRUE)), add = TRUE)

  snapshot_id <- ledgr_snapshot_create(con, snapshot_id = "snapshot_20250101_000000_abcd", meta = list(a = 1))

  info0 <- ledgr_snapshot_info(con, snapshot_id)
  testthat::expect_s3_class(info0, "tbl_df")
  testthat::expect_equal(
    names(info0),
    c(
      "snapshot_id",
      "status",
      "created_at_utc",
      "sealed_at_utc",
      "snapshot_hash",
      "hash_rule_version",
      "verified_in_process",
      "bar_count",
      "instrument_count",
      "off_session_bar_count",
      "start_date",
      "end_date",
      "meta_json",
      "error_msg"
    )
  )
  testthat::expect_equal(info0$status[[1]], "CREATED")
  testthat::expect_true(grepl("^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$", info0$created_at_utc[[1]]))
  testthat::expect_true(is.na(info0$sealed_at_utc[[1]]))
  testthat::expect_true(is.na(info0$snapshot_hash[[1]]))
  testthat::expect_identical(info0$hash_rule_version[[1]], 4L)
  testthat::expect_false(info0$verified_in_process[[1]])
  testthat::expect_equal(info0$bar_count[[1]], 0L)
  testthat::expect_equal(info0$instrument_count[[1]], 0L)
  testthat::expect_true(is.na(info0$start_date[[1]]))
  testthat::expect_true(is.na(info0$end_date[[1]]))

  instruments <- data.frame(
    instrument_id = "AAA",
    symbol = "AAA",
    currency = "USD",
    asset_class = "EQUITY",
    multiplier = 1,
    tick_size = 0.01,
    stringsAsFactors = FALSE
  )
  bars <- data.frame(
    instrument_id = "AAA",
    ts_utc = "2020-01-01T00:00:00Z",
    open = 1, high = 1, low = 1, close = 1, volume = 1,
    stringsAsFactors = FALSE
  )
  ledgr_test_fill_snapshot(con, snapshot_id, bars, instruments)

  ledgr_snapshot_seal(con, snapshot_id)

  info1 <- ledgr_snapshot_info(con, snapshot_id)
  testthat::expect_s3_class(info1, "tbl_df")
  testthat::expect_equal(info1$status[[1]], "SEALED")
  testthat::expect_true(grepl("^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$", info1$sealed_at_utc[[1]]))
  testthat::expect_true(is.character(info1$snapshot_hash[[1]]) && nzchar(info1$snapshot_hash[[1]]))
  testthat::expect_equal(info1$bar_count[[1]], 1L)
  testthat::expect_equal(info1$instrument_count[[1]], 1L)
  testthat::expect_equal(info1$start_date[[1]], "2020-01-01T00:00:00Z")
  testthat::expect_equal(info1$end_date[[1]], "2020-01-01T00:00:00Z")

  testthat::expect_error(ledgr_snapshot_info(con, "missing"), class = "LEDGR_SNAPSHOT_NOT_FOUND")

  lst <- ledgr_snapshot_list(con)
  testthat::expect_true(all(c("snapshot_id", "status", "created_at_utc", "instrument_count", "bar_count") %in% names(lst)))
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("Opening without an ID selects exactly one sealed snapshot or refuses ambiguity", {
  ledgr_test_claim("LCL-1435", block = "LTB-1425",
    rule = "contract-snapshot-open-and-trust", kind = "reference")
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  bars <- data.frame(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2,
    instrument_id = "AAA",
    open = c(100, 101, 102),
    high = c(101, 102, 103),
    low = c(99, 100, 101),
    close = c(100, 101, 102),
    volume = 1000
  )

  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
  snapshot_id <- snapshot$snapshot_id
  ledgr_snapshot_close(snapshot)

  loaded <- ledgr_snapshot_open(db_path)
  on.exit(ledgr_snapshot_close(loaded), add = TRUE)

  testthat::expect_identical(loaded$snapshot_id, snapshot_id)

  ledgr_snapshot_close(loaded)
  other <- ledgr_snapshot_from_df(bars, db_path = db_path, snapshot_id = "other-sealed")
  ledgr_snapshot_close(other)
  testthat::expect_error(ledgr_snapshot_open(db_path), "ledgr_snapshot_list", class = "ledgr_snapshot_id_required")

  empty_path <- tempfile(fileext = ".duckdb")
  empty_con <- ledgr_db_init(empty_path)
  ledgr_snapshot_create(empty_con, snapshot_id = "unsealed", meta = list())
  DBI::dbDisconnect(empty_con, shutdown = TRUE)
  testthat::expect_error(ledgr_snapshot_open(empty_path), "ledgr_snapshot_list", class = "ledgr_snapshot_not_found")
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("snapshot_load refuses missing and unsealed snapshots", {
  ledgr_test_claim("LCL-1436", block = "LTB-1426",
    rule = "contract-snapshot-open-and-trust", kind = "reference")
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  testthat::expect_error(
    ledgr_snapshot_open(db_path, "snapshot_20250101_000000_abcd"),
    class = "LEDGR_SNAPSHOT_DB_NOT_FOUND"
  )

  con <- ledgr_db_init(db_path)
  on.exit(if (DBI::dbIsValid(con)) DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  snapshot_id <- "snapshot_20250101_000000_abcd"
  ledgr_snapshot_create(con, snapshot_id = snapshot_id, meta = list())
  DBI::dbDisconnect(con, shutdown = TRUE)

  testthat::expect_error(
    ledgr_snapshot_open(db_path, snapshot_id),
    class = "LEDGR_SNAPSHOT_NOT_SEALED"
  )
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("a run that values no pulse keeps its prefix, opens and reruns", {
  ledgr_test_claim("LCL-1442", block = "LTB-0218",
    rule = "contract-persistence-completion-evidence", kind = "reference",
    faults = c("batch_fault", "fault_before_append", "wrong_origin"))
  snapshot <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  days <- pit_consistency_days()

  first <- ledgr_experiment(
    snapshot, function(ctx, params) ctx$hold(),
    universe = ledgr_universe_members("u"),
    valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero(),
    opening = ledgr_opening(cash = 1000, date = days[[6]], positions = c(BBB = 1), cost_basis = c(BBB = 20))
  )
  close(ledgr_run(first, run_id = "first_pulse_stop"))
  stored <- pit_consistency_stored(con, "first_pulse_stop")
  testthat::expect_identical(nrow(stored$equity), 0L)
  testthat::expect_identical(stored$completion$intended_terminal_status, "INCOMPLETE")
  testthat::expect_true(is.na(stored$completion$achieved_end_utc))
  reopened <- ledgr_run_open(snapshot, "first_pulse_stop")
  testthat::expect_true(any(grepl("no valued pulse", utils::capture.output(print(reopened)), fixed = TRUE)))
  close(reopened)
  close(ledgr_run(first, run_id = "first_pulse_stop"))
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("interrupted availability runs restart to what the uninterrupted run stores", {
  ledgr_test_claim("LCL-0243", block = "LTB-0245",
    rule = "contract-persistence-completion-evidence", kind = "reference",
    faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "cost_columns_short", "drop_hold", "fault_before_append", "targets_wrong_refusal"))
  snapshot <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  days <- pit_consistency_days()

  buy_day <- as.character(days[[4]])
  buy_then_stop <- function(ctx, params) {
    target <- ctx$hold()
    if (identical(substr(ctx$ts_utc, 1, 10), buy_day)) target[["BBB"]] <- 1
    if (identical(substr(ctx$ts_utc, 1, 10), getOption("ledgr.test.interrupt_on", ""))) {
      rlang::interrupt()
    }
    target
  }
  stopped <- ledgr_experiment(
    snapshot, buy_then_stop,
    universe = ledgr_universe_members("u"),
    valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero(),
    opening = ledgr_opening(cash = 1000)
  )
  old <- options(ledgr.test.interrupt_on = "")
  on.exit(options(old), add = TRUE)
  close(ledgr_run(stopped, run_id = "fresh_stop"))
  fresh <- pit_consistency_stored(con, "fresh_stop")
  testthat::expect_identical(fresh$completion$intended_terminal_status, "INCOMPLETE")
  testthat::expect_gt(nrow(fresh$equity), 0L)

  options(ledgr.test.interrupt_on = as.character(days[[5]]))
  got <- tryCatch(ledgr_run(stopped, run_id = "resumed_stop"), interrupt = function(e) "interrupted")
  testthat::expect_identical(got, "interrupted")
  testthat::expect_identical(ledgr_run_info(snapshot, "resumed_stop")$status, "FAILED")
  options(ledgr.test.interrupt_on = "")
  close(ledgr_run(stopped, run_id = "resumed_stop"))
  resumed <- pit_consistency_stored(con, "resumed_stop")
  testthat::expect_identical(resumed$equity, fresh$equity)
  testthat::expect_identical(resumed$completion, fresh$completion)
  testthat::expect_identical(resumed$ledger, fresh$ledger)
  testthat::expect_identical(resumed$diagnostics, fresh$diagnostics)
  close(ledgr_run_open(snapshot, "resumed_stop"))

  # A run interrupted at its last pulse restarts and still
  # finishes as the uninterrupted run does.
  hold_or_interrupt <- function(ctx, params) {
    if (identical(substr(ctx$ts_utc, 1, 10), getOption("ledgr.test.interrupt_on", ""))) {
      rlang::interrupt()
    }
    ctx$hold()
  }
  held <- ledgr_experiment(
    snapshot, hold_or_interrupt,
    universe = ledgr_universe_members("u"),
    valuation_policy = ledgr_valuation_stale(2), cost_model = ledgr_cost_zero(),
    opening = ledgr_opening(cash = 1000)
  )
  close(ledgr_run(held, run_id = "fresh_done"))
  options(ledgr.test.interrupt_on = as.character(days[[length(days)]]))
  got <- tryCatch(ledgr_run(held, run_id = "resumed_done"), interrupt = function(e) "interrupted")
  testthat::expect_identical(got, "interrupted")
  testthat::expect_identical(ledgr_run_info(snapshot, "resumed_done")$status, "FAILED")
  options(ledgr.test.interrupt_on = "")
  close(ledgr_run(held, run_id = "resumed_done"))
  done <- pit_consistency_stored(con, "fresh_done")
  testthat::expect_identical(done$completion$intended_terminal_status, "DONE")
  testthat::expect_identical(pit_consistency_stored(con, "resumed_done"), done)
  close(ledgr_run_open(snapshot, "resumed_done"))
})

# Several durable executions or the accepted review campaign.
# ledgr-test-profile: review
testthat::test_that("ledgr_compute_metrics() withholds annualized figures for incomplete performance", {
  ledgr_test_claim("LCL-1445", block = "LTB-0230",
    rule = "contract-result-completion-and-valuation", kind = "reference",
    faults = c("batch_fault", "context_lost_at_growth", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "marks_from_close", "targets_wrong_refusal", "zv_metrics_not_withheld"))
  days <- pit_consistency_days()
  snapshot <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  buy_day <- as.character(days[[4]])
  buy_bbb <- function(ctx, params) {
    target <- ctx$hold()
    if (identical(substr(ctx$ts_utc, 1, 10), buy_day)) target[["BBB"]] <- 1
    target
  }
  experiment <- function(policy) {
    ledgr_experiment(snapshot, buy_bbb,
      universe = ledgr_universe_members("u"), valuation_policy = policy,
      cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000)
    )
  }
  # BBB has no bar on the sixth session: refuse stops there, freeze runs on.
  stopped <- ledgr_run(experiment(ledgr_valuation_stale(0, exhausted = "refuse")), run_id = "metrics_incomplete")
  on.exit(close(stopped), add = TRUE)
  done <- ledgr_run(experiment(ledgr_valuation_stale(2)), run_id = "metrics_done")
  on.exit(close(done), add = TRUE)
  testthat::expect_identical(ledgr_run_completion(stopped)$completion_status, "INCOMPLETE")

  incomplete <- ledgr_compute_metrics(stopped)
  testthat::expect_true(all(is.na(c(incomplete$annualized_return, incomplete$volatility, incomplete$sharpe_ratio))))
  testthat::expect_identical(attr(incomplete, "withheld"), c("annualized_return", "volatility", "sharpe_ratio"))
  testthat::expect_true(is.finite(incomplete$total_return))
  printed <- utils::capture.output(print(incomplete))
  testthat::expect_true(any(grepl("Annualized Return: +withheld", printed)))

  complete <- ledgr_compute_metrics(done)
  testthat::expect_null(attr(complete, "withheld"))
  testthat::expect_true(is.finite(complete$annualized_return))
})
