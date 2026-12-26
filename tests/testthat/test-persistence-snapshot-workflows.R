# contracts.md#contract-persistence-snapshot-workflows
# Independent reference: literal CSV prices and public CREATED/SEALED lifecycle.

test_that("CSV snapshots preserve seal metadata through verified reopen and execute later", {
  csv <- tempfile(fileext = ".csv")
  writeLines(c("instrument_id,ts_utc,open,high,low,close,volume",
    "AAA,2020-01-01T00:00:00Z,10,10,10,10,1000",
    "AAA,2020-01-02T00:00:00Z,11,11,11,11,1000",
    "AAA,2020-01-03T00:00:00Z,12,12,12,12,1000"), csv)
  snapshot <- ledgr::ledgr_snapshot_from_csv(csv, db_path = tempfile(fileext = ".duckdb"), snapshot_id = "csv")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  info <- ledgr::ledgr_snapshot_info(snapshot)
  expect_identical(info$status, "SEALED")
  expect_false(is.na(info$sealed_at_utc))
  ledgr::ledgr_snapshot_close(snapshot)
  reopened <- ledgr::ledgr_snapshot_open(snapshot$db_path, "csv", verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(reopened), add = TRUE)
  later <- ledgr::ledgr_snapshot_info(reopened)
  expect_identical(later$snapshot_hash, info$snapshot_hash)
  expect_identical(later$sealed_at_utc, info$sealed_at_utc)
  exp <- ledgr::ledgr_experiment(reopened, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "after-csv")
  on.exit(close(bt), add = TRUE)
  expect_identical(ledgr::ledgr_results(bt, "fills")$price, 11)
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(100, 100, 101))
  expect_error(ledgr::ledgr_run_list(snapshot$db_path), "ledgr_snapshot_open",
    class = "ledgr_snapshot_required")
})

test_that("direct snapshot construction exposes CREATED until sealing", {
  con <- ledgr::ledgr_db_init(tempfile(fileext = ".duckdb"))
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  id <- ledgr::ledgr_snapshot_create(con, snapshot_id = "direct")
  expect_identical(DBI::dbGetQuery(con, "SELECT status FROM snapshots")$status, "CREATED")
  bars <- constant_bars(list(AAA = c(10, 10)))
  DBI::dbAppendTable(con, "snapshot_instruments", data.frame(snapshot_id = id, instrument_id = "AAA", symbol = "AAA",
    currency = "USD", asset_class = "EQUITY", multiplier = 1, tick_size = 0.01, source_text = NA_character_))
  DBI::dbAppendTable(con, "snapshot_bars", cbind(snapshot_id = id, bars))
  ledgr::ledgr_snapshot_seal(con, id)
  row <- DBI::dbGetQuery(con, "SELECT status, snapshot_hash FROM snapshots")
  expect_identical(row$status, "SEALED")
  expect_match(row$snapshot_hash, "^[0-9a-f]{64}$")
})
