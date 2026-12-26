# Opening, listing and describing snapshots, and the store a verification
# entry belongs to.
# contracts.md#contract-snapshot-open-and-trust
#
# Independent reference: the documented columns, statuses, ID pattern and
# refusal classes, as literals.

info_columns <- c("snapshot_id", "status", "created_at_utc", "sealed_at_utc", "snapshot_hash", "hash_rule_version",
                  "verified_in_process", "bar_count", "instrument_count", "off_session_bar_count", "start_date", "end_date",
                  "meta_json", "error_msg")
iso_z <- "^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"

test_that("a custom snapshot ID needs no warning and a malformed generated-style ID warns", {
  bars <- constant_bars(list(AAA = c(10, 11, 12)))
  expect_no_warning(custom <- ledgr::ledgr_snapshot_from_df(bars, snapshot_id = "research_baseline",
                                                            db_path = tempfile(fileext = ".duckdb")))
  on.exit(ledgr::ledgr_snapshot_close(custom), add = TRUE)
  expect_identical(custom$snapshot_id, "research_baseline")
  expect_warning(malformed <- ledgr::ledgr_snapshot_from_df(bars, snapshot_id = "snapshot_bad",
                                                            db_path = tempfile(fileext = ".duckdb")),
                 class = "ledgr_snapshot_id_noncanonical")
  on.exit(ledgr::ledgr_snapshot_close(malformed), add = TRUE)
})

test_that("creation stores a CREATED row with canonical metadata, generates IDs and refuses a duplicate", {
  con <- ledgr::ledgr_db_init(":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  id <- "snapshot_20250101_000000_abcd"
  expect_identical(ledgr::ledgr_snapshot_create(con, snapshot_id = id, meta = list(b = "x", a = 1)), id)
  row <- DBI::dbGetQuery(con, "SELECT status, meta_json FROM snapshots WHERE snapshot_id = ?", params = list(id))
  expect_identical(row$status, "CREATED")
  expect_identical(row$meta_json, "{\"a\":1.0,\"b\":\"x\"}")
  expect_match(ledgr::ledgr_snapshot_create(con, snapshot_id = NULL), "^snapshot_\\d{8}_\\d{6}_[0-9a-f]{4}$")
  expect_error(ledgr::ledgr_snapshot_create(con, snapshot_id = id), class = "ledgr_snapshot_exists")
})

test_that("snapshot info returns its columns in order before and after sealing", {
  built <- direct_snapshot(instrument_rows("AAA"), constant_bars(list(AAA = c(1, 2))), seal = FALSE)
  with_store(built$path, function(con) {
    before <- ledgr::ledgr_snapshot_info(con, built$snapshot_id)
    expect_s3_class(before, "tbl_df")
    expect_identical(names(before), info_columns)
    expect_identical(before$status, "CREATED")
    expect_match(before$created_at_utc, iso_z)
    expect_identical(c(before$sealed_at_utc, before$snapshot_hash, before$start_date, before$end_date), rep(NA_character_, 4L))
    expect_identical(before$hash_rule_version, 5L)
    expect_false(before$verified_in_process)
    expect_identical(c(before$bar_count, before$instrument_count, before$off_session_bar_count), c(2L, 1L, 0L))

    ledgr::ledgr_snapshot_seal(con, built$snapshot_id)
    after <- ledgr::ledgr_snapshot_info(con, built$snapshot_id)
    expect_identical(after$status, "SEALED")
    expect_match(after$sealed_at_utc, iso_z)
    expect_match(after$snapshot_hash, "^[0-9a-f]{64}$")
    expect_identical(c(after$start_date, after$end_date), c("2020-01-01T00:00:00Z", "2020-01-02T00:00:00Z"))
    expect_error(ledgr::ledgr_snapshot_info(con, "missing"), "Snapshot not found: missing",
      fixed = TRUE, class = "LEDGR_SNAPSHOT_NOT_FOUND")
    expect_error(ledgr::ledgr_snapshot_info(con, ""), "`snapshot_id` must be a non-empty character scalar.",
      fixed = TRUE, class = "ledgr_invalid_args")
  })
})

test_that("snapshots are listed through a connection or a path, by status, and the path is closed again", {
  path <- tempfile(fileext = ".duckdb")
  with_store(path, function(con) {
    ledgr::ledgr_snapshot_create(con, snapshot_id = "unsealed")
    all <- ledgr::ledgr_snapshot_list(con)
    expect_s3_class(all, "tbl_df")
    expect_true(all(c("snapshot_id", "status", "created_at_utc", "sealed_at_utc", "snapshot_hash", "bar_count",
                      "instrument_count", "meta_json", "error_msg") %in% names(all)))
    expect_identical(all$snapshot_id, "unsealed")
    expect_identical(c(all$bar_count, all$instrument_count), c(0L, 0L))
    expect_identical(all$sealed_at_utc, NA_character_)
    expect_identical(ledgr::ledgr_snapshot_list(con, status = "CREATED")$snapshot_id, "unsealed")
    sealed <- ledgr::ledgr_snapshot_list(con, status = "SEALED")
    expect_s3_class(sealed, "tbl_df")
    expect_identical(nrow(sealed), 0L)
    expect_identical(names(sealed), names(all))
    expect_error(ledgr::ledgr_snapshot_list(con, status = "NOPE"), class = "ledgr_invalid_args")
  })
  from_path <- ledgr::ledgr_snapshot_list(path)
  expect_identical(from_path$snapshot_id, "unsealed")
  # The path was opened for discovery and closed: the store opens for writing.
  with_store(path, function(con) expect_identical(ledgr::ledgr_snapshot_create(con, "second"), "second"))
})

test_that("opening takes the only sealed snapshot and never creates a store or opens an unsealed snapshot", {
  path <- tempfile(fileext = ".duckdb")
  expect_error(ledgr::ledgr_snapshot_open(path, "snapshot_20250101_000000_abcd"), class = "LEDGR_SNAPSHOT_DB_NOT_FOUND")
  expect_false(file.exists(path))

  only <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))), db_path = path, snapshot_id = "only")
  on.exit(ledgr::ledgr_snapshot_close(only), add = TRUE)
  ledgr::ledgr_snapshot_close(only)
  opened <- ledgr::ledgr_snapshot_open(path)
  on.exit(ledgr::ledgr_snapshot_close(opened), add = TRUE)
  expect_identical(opened$snapshot_id, "only")
  ledgr::ledgr_snapshot_close(opened)
  other <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))), db_path = path, snapshot_id = "other")
  on.exit(ledgr::ledgr_snapshot_close(other), add = TRUE)
  ledgr::ledgr_snapshot_close(other)
  expect_error(ledgr::ledgr_snapshot_open(path), "ledgr_snapshot_list", fixed = TRUE, class = "ledgr_snapshot_id_required")

  unsealed_path <- tempfile(fileext = ".duckdb")
  with_store(unsealed_path, function(con) ledgr::ledgr_snapshot_create(con, snapshot_id = "unsealed"))
  expect_error(ledgr::ledgr_snapshot_open(unsealed_path), "ledgr_snapshot_list", fixed = TRUE,
               class = "ledgr_snapshot_not_found")
  expect_error(ledgr::ledgr_snapshot_open(unsealed_path, "unsealed"), class = "LEDGR_SNAPSHOT_NOT_SEALED")
  with_store(unsealed_path, function(con) expect_identical(ledgr::ledgr_snapshot_info(con, "unsealed")$status, "CREATED"))
})

test_that("a snapshot built by direct appends records its metadata, reopens verified and runs", {
  bars <- constant_bars(list(AAA = c(10, 11, 12, 13), BBB = c(20, 21, 22, 23)), start = "2020-04-01")
  built <- direct_snapshot(instrument_rows(c("AAA", "BBB")), bars, seal = FALSE)
  with_store(built$path, function(con) {
    DBI::dbExecute(con, "UPDATE snapshots SET meta_json = ? WHERE snapshot_id = ?",
                   params = list("{\"description\":\"manual research fixture\"}", built$snapshot_id))
    ledgr::ledgr_snapshot_seal(con, built$snapshot_id)
  })
  snapshot <- ledgr::ledgr_snapshot_open(built$path, built$snapshot_id, verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  meta <- ledgr:::ledgr_json_read_nested(ledgr::ledgr_snapshot_info(snapshot)$meta_json)
  expect_identical(meta$description, "manual research fixture")
  expect_identical(c(as.integer(meta$n_bars), as.integer(meta$n_instruments)), c(8L, 2L))
  expect_identical(c(meta$start_date, meta$end_date), c("2020-04-01T00:00:00Z", "2020-04-04T00:00:00Z"))
  expect_identical(c(snapshot$metadata$start_date, snapshot$metadata$end_date), c("2020-04-01T00:00:00Z", "2020-04-04T00:00:00Z"))
  bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
                                                 opening = ledgr::ledgr_opening(cash = 10000),
                                                 cost_model = ledgr::ledgr_cost_zero()), run_id = "direct-run")
  on.exit(close(bt), add = TRUE)
  expect_identical(nrow(ledgr::ledgr_results(bt, "equity")), 4L)
})

test_that("a run store over a separate snapshot store keys its verification by the snapshot store", {
  snapshot_path <- tempfile(fileext = ".duckdb")
  run_path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))), db_path = snapshot_path,
                                            snapshot_id = "split")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  root <- ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash
  ledgr:::ledgr_snapshot_verified_reset()
  with_store(run_path, function(run_con) {
    bound <- ledgr:::ledgr_bind_source(run_con, list(kind = "external", locator = snapshot_path,
      id = "split", root = root))
    on.exit(bound$release(), add = TRUE)
    ledgr:::ledgr_prove_source(bound$con)
  })
  expect_true(ledgr::ledgr_snapshot_info(snapshot)$verified_in_process)
  expect_true(ledgr:::ledgr_snapshot_verified_contains(ledgr:::ledgr_store_key(snapshot_path), "split", root, 5L))
  expect_false(ledgr:::ledgr_snapshot_verified_contains(ledgr:::ledgr_store_key(run_path), "split", root, 5L))
})

test_that("external attachment distinguishes missing, inaccessible, invalid and incompatible files", {
  run <- ledgr::ledgr_db_init(tempfile(fileext = ".duckdb"))
  on.exit(DBI::dbDisconnect(run, shutdown = TRUE), add = TRUE)
  path <- tempfile(fileext = ".duckdb")
  check <- function() {
    bound <- ledgr:::ledgr_bind_source(run, list(id = "absent", root = "expected",
      kind = "external", locator = path))
    on.exit(bound$release(), add = TRUE)
    ledgr:::ledgr_prove_source(bound$con)
  }
  expect_error(check(), "missing", class = "ledgr_snapshot_source_unavailable")
  expect_false(file.exists(path))
  for (n in c(3L, 65536L)) {
    writeBin(rep(as.raw(77), n), path)
    expect_error(check(), class = "ledgr_store_rebuild_required")
    expect_identical(readBin(path, "raw", n), rep(as.raw(77), n))
  }
  path <- tempfile(fileext = ".duckdb")
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
  DBI::dbExecute(con, "CREATE TABLE sentinel AS SELECT 42 AS n")
  DBI::dbDisconnect(con, shutdown = TRUE)
  expect_error(check(), class = "ledgr_store_rebuild_required")
  expect_equal(store_rows(path, "SELECT n FROM sentinel")$n, 42)
  # LDG-3392. Check old schemas, a future one and a corrupt current fingerprint.
  for (version in c("129", "130", "131", "132", "133", "135", "bad", "134")) {
    path <- tempfile(fileext = ".duckdb")
    with_store(path, function(con) {
      if (version == "134") {
        DBI::dbExecute(con, "UPDATE ledgr_schema_metadata SET text_value = '' WHERE key = 'ledgr_sweep_provenance_version'")
      } else if (version == "bad") {
        DBI::dbExecute(con, "UPDATE ledgr_schema_metadata SET value = NULL, text_value = 'bad' WHERE key = 'experiment_store_schema_version'")
      } else {
        DBI::dbExecute(con, "UPDATE ledgr_schema_metadata SET value = ? WHERE key = 'experiment_store_schema_version'",
          params = list(version))
      }
    })
    before <- store_rows(path, "SELECT * FROM ledgr_schema_metadata ORDER BY key")
    expect_error(check(), class = "ledgr_store_rebuild_required")
    expect_identical(store_rows(path, "SELECT * FROM ledgr_schema_metadata ORDER BY key"), before)
  }
  # A second connection in this process can still attach the file on
  # Linux. Hold a real writer lock in a separate process on both systems.
  path <- tempfile(fileext = ".duckdb")
  with_store(path, function(con) {
    DBI::dbExecute(con, "INSERT INTO instruments (instrument_id) VALUES ('caller')")
  })
  local({
    worker <- parallel::makePSOCKcluster(1L)
    on.exit(parallel::stopCluster(worker), add = TRUE)
    libs <- .libPaths()
    parallel::clusterExport(worker, c("path", "libs"), envir = environment())
    parallel::clusterEvalQ(worker, {
      .libPaths(libs)
      writer <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), dbdir = path)
      DBI::dbExecute(writer, "INSERT INTO instruments (instrument_id) VALUES ('worker')")
    })
    on.exit(parallel::clusterEvalQ(worker, DBI::dbDisconnect(writer, shutdown = TRUE)),
      add = TRUE, after = FALSE)
    expect_error(check(), "inaccessible", class = "ledgr_snapshot_source_unavailable")
  })
  expect_identical(store_rows(path, "SELECT instrument_id FROM instruments ORDER BY 1")$instrument_id,
    c("caller", "worker"))
  expect_error(check(), class = "ledgr_run_snapshot_mismatch")
  expect_equal(DBI::dbGetQuery(run, "SELECT count(*) n FROM duckdb_databases() WHERE NOT internal")$n, 1)
})
