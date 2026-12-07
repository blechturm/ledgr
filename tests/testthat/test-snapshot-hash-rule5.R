# Contract: exact snapshot hash rule-5 bytes; the R reference and literals do
# not call the SQL encoder. Proof and store-gate checks use the public paths.
test_that("rule 5 matches independent bar and fact block and section literals", {
  con <- disposable_connection()
  bar <- data.frame(instrument_id = "A", ts_utc = as.POSIXct(-1, origin = "1970-01-01", tz = "UTC"),
                    open = 1, high = 2, low = 0.5, close = 1, volume = -0)
  fact <- data.frame(family = "caf\u00e9", scope_id = "", family_schema_version = 1L, metadata_json = "{}")
  expected <- list(
    snapshot_bars = c(paste0("0101014200017FFFFFFFFFFFFFFF01BFF000000000000001C000000000000000",
                            "01BFE000000000000001BFF0000000000000018000000000000000019000"),
                      "faad9c503e9fcf6cc0751778373d0d7f36bec005146abae29e24b8bba6cd06d8"),
    snapshot_fact_families = c("010101646267C4AA0001000180000001017C7E0000",
                               "8c77e121b412deab1244fd94703193353a7842e2f0b00244b0ca50526c2a3caa")
  )
  for (table in names(expected)) {
    bars <- table == "snapshot_bars"
    frame <- if (bars) bar else fact
    DBI::dbWriteTable(con, table, frame)
    if (bars) DBI::dbExecute(con, "UPDATE snapshot_bars SET volume = '-0.0'::DOUBLE")
    # Bind the expected TIMESTAMP (not TIMESTAMPTZ) for the public witness.
    if (bars) DBI::dbExecute(con, "ALTER TABLE snapshot_bars ALTER ts_utc TYPE TIMESTAMP")
    row <- ledgr:::ledgr_r5_row(ledgr:::ledgr_r5_layout[[table]], bars)
    raw <- DBI::dbGetQuery(con, paste0("WITH numbered AS (SELECT 1 rn, ", row, " AS content FROM ", table,
      ") SELECT hex(", ledgr:::ledgr_r5_bytes(), ") AS bytes FROM numbered"))$bytes
    expect_identical(raw, expected[[table]][[1L]])
    ref <- r5_reference_block(frame, fact = !bars)
    expect_identical(paste(sprintf("%02X", as.integer(ref)), collapse = ""), raw)
    order <- if (bars) "instrument_id ASC NULLS LAST" else "family ASC NULLS LAST"
    section <- ledgr:::ledgr_r5_section_sql(table, ledgr:::ledgr_r5_block_sql(table, row, order, table))
    expect_identical(DBI::dbGetQuery(con, section)$digest, expected[[table]][[2L]])
    expect_identical(r5_reference_section(frame, table), expected[[table]][[2L]])
  }
})

test_that("the rule-5 canary runs once and refuses drift before seal or proof", {
  built <- direct_snapshot(instrument_rows("AAA"), constant_bars(list(AAA = c(1, 2, 3))), seal = FALSE)
  ledgr:::ledgr_snapshot_verified_reset()
  calls <- 0L
  original <- ledgr:::ledgr_r5_engine_read
  broken <- TRUE
  local_mocked_bindings(ledgr_r5_engine_read = function(con) {
    calls <<- calls + 1L
    ret <- original(con)
    if (broken) ret$bytes <- "00"
    ret
  }, .package = "ledgr")
  with_store(built$path, function(con) {
    expect_error(ledgr::ledgr_snapshot_seal(con, built$snapshot_id),
                 class = "ledgr_snapshot_hash_engine_incompatible")
    info <- ledgr::ledgr_snapshot_info(con, built$snapshot_id)
    expect_identical(info$status, "CREATED")
    expect_true(is.na(info$snapshot_hash))
    expect_false(info$verified_in_process)
    broken <<- FALSE
    ledgr::ledgr_snapshot_seal(con, built$snapshot_id)
  })
  opened <- ledgr::ledgr_snapshot_open(built$path, built$snapshot_id, verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(opened), add = TRUE)
  expect_identical(calls, 2L)
  ledgr:::ledgr_snapshot_verified_reset()
  broken <- TRUE
  expect_error(ledgr:::ledgr_snapshot_validate(opened), class = "ledgr_snapshot_hash_engine_incompatible")
  expect_false(ledgr::ledgr_snapshot_info(opened)$verified_in_process)
  expect_identical(calls, 3L)
})

test_that("borrowed and attached verification keep canonical order and the actual thread setting", {
  ids <- c("B", "a", "A")
  bars <- constant_bars(setNames(rep(list(c(1, 2, 3)), length(ids)), ids))
  candidate <- direct_snapshot(instrument_rows(ids), bars, seal = FALSE)
  baseline <- direct_snapshot(instrument_rows(ids), bars)
  threads <- function(con) DBI::dbGetQuery(con, "SELECT current_setting('threads') n")$n
  with_store(candidate$path, function(con) {
    DBI::dbExecute(con, "SET threads = 2")
    brother <- DBI::dbConnect(con@driver, dbdir = candidate$path)
    on.exit(DBI::dbDisconnect(brother), add = TRUE)
    DBI::dbExecute(con, "SET default_order='DESC'")
    DBI::dbExecute(con, "SET default_null_order='NULLS_FIRST'")
    DBI::dbExecute(con, "SET default_collation='NOCASE'")
    # A caller macro must never replace a built-in even after the engine
    # check has already succeeded on a different connection.
    DBI::dbExecute(con, "CREATE MACRO sha256(x) AS 'wrong'")
    expect_identical(ledgr::ledgr_snapshot_seal(con, candidate$snapshot_id), baseline$root)
    expect_identical(r5_reference_root(con, candidate$snapshot_id), baseline$root)
    expect_equal(threads(con), 2)
    expect_equal(threads(brother), 2)
  })
  run_path <- tempfile(fileext = ".duckdb")
  with_store(run_path, function(con) {
    DBI::dbExecute(con, "SET threads = 2")
    ledgr:::ledgr_prepare_snapshot_source_tables(con, candidate$path, run_path)
    expect_identical(ledgr:::ledgr_snapshot_ensure_verified(con, candidate$snapshot_id,
      snapshot_db_path = candidate$path, force = TRUE), baseline$root)
    expect_equal(threads(con), 2)
  })
})

test_that("rule 5 refuses malformed ordinary evidence and keeps unrelated DBI errors", {
  built <- direct_snapshot(instrument_rows("AAA"), constant_bars(list(AAA = c(1, 2, 3))))
  with_store(built$path, function(con) {
    hash <- function() ledgr:::ledgr_snapshot_hash(con, built$snapshot_id)
    DBI::dbExecute(con, "UPDATE snapshot_bars SET volume = 'nan'::DOUBLE")
    expect_error(hash(), class = "ledgr_snapshot_hash_encoding_invalid")
    DBI::dbExecute(con, "UPDATE snapshot_bars SET volume = 0")
    for (date in c("infinity", "-infinity")) {
      DBI::dbExecute(con, paste0("INSERT INTO snapshot_sessions VALUES ('direct','V', DATE '", date,
        "', TIMESTAMP '2020-01-01', TIMESTAMP '2020-01-02', NULL, 'closed', NULL, NULL, '{}')"))
      expect_error(hash(), class = "ledgr_snapshot_hash_invalid_timestamp")
      DBI::dbExecute(con, "DELETE FROM snapshot_sessions")
    }
    DBI::dbExecute(con, "CREATE TABLE substitute AS SELECT * FROM snapshot_bars")
    DBI::dbExecute(con, "DROP TABLE snapshot_bars")
    DBI::dbExecute(con, "ALTER TABLE substitute RENAME TO snapshot_bars")
    DBI::dbExecute(con, "INSERT INTO snapshot_bars SELECT * FROM snapshot_bars LIMIT 1")
    expect_error(hash(), class = "ledgr_snapshot_hash_order_invalid")
    expect_error(ledgr:::ledgr_r5_query(con, "SELECT error('prefix ledgr-r5:invalid-timestamp')"),
                 class = "duckdb_error")
  })
})

test_that("binary composite ranges do not lose rows when the first key changes", {
  con <- disposable_connection()
  expect_true(ledgr:::ledgr_create_schema(con))
  id <- ledgr::ledgr_snapshot_create(con, "ranged")
  DBI::dbAppendTable(con, "snapshot_instruments", cbind(snapshot_id = id, instrument_rows(c("B", "A", "a"))))
  DBI::dbExecute(con, paste(
    "INSERT INTO snapshot_bars SELECT 'ranged', CASE WHEN i % 4 = 0 THEN 'B' WHEN i % 4 = 1 THEN 'A' ELSE 'a' END,",
    "TIMESTAMP '2000-01-01' + i * INTERVAL 1 MINUTE, 1, 1, 1, 1, i::DOUBLE",
    "FROM range(23000) q(i) ORDER BY i DESC"
  ))
  ref <- r5_reference_root(con, id)
  DBI::dbExecute(con, "SET default_order='DESC'")
  DBI::dbExecute(con, "SET default_collation='NOCASE'")
  expect_identical(ledgr:::ledgr_snapshot_hash(con, id, batch_rows = 10000L), ref)
  expect_identical(ledgr:::ledgr_snapshot_hash(con, id, batch_rows = 20000L), ref)
})
