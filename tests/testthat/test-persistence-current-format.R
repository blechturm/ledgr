# contracts.md#contract-persistence-current-format
# Independent reference: frozen schema-126 catalogue rows (DuckDB 2.0.1),
# moved unchanged from the archive; literal format versions and SQL constraints.

test_that("both schema constructors produce the frozen current catalogue and typed storage", {
  memory <- disposable_connection()
  file <- ledgr::ledgr_db_init(tempfile(fileext = ".duckdb"))
  on.exit(DBI::dbDisconnect(file, shutdown = TRUE), add = TRUE)
  expect_true(ledgr:::ledgr_create_schema(memory))
  golden <- utils::read.csv(testthat::test_path("fixtures", "persistence-current-format", "schema-current-golden-rows.csv"),
    colClasses = c("integer", rep("character", 3), "integer", "character", "character"),
    na.strings = character(), check.names = FALSE)
  expect_identical(unique(golden$schema_version), 126L)
  counts <- utils::read.csv(testthat::test_path("fixtures", "persistence-current-format", "schema-current-golden.csv"),
    colClasses = c("integer", "character", "character", "integer", "character"), na.strings = character())
  for (con in list(memory, file)) {
    rows <- ledgr:::ledgr_schema_catalogue_rows(ledgr:::ledgr_schema_normalized_catalogue(con))
    expect_identical(rows, golden[c("dimension", "object", "position", "attribute", "value")])
    expect_identical(as.integer(table(factor(rows$dimension, levels = counts$dimension))), counts$rows)
    expect_true(ledgr:::ledgr_validate_schema(con))
    expect_identical(ledgr:::ledgr_experiment_store_version(con), 126L)
    expect_false("execution_mode" %in% DBI::dbListFields(con, "runs"))
    expect_false("execution_mode" %in% DBI::dbListFields(con, "run_telemetry"))
    expect_false("hydration_start_utc" %in% DBI::dbListFields(con, "walk_forward_folds"))
    expect_false(any(c("features", "strategy_state") %in% DBI::dbListTables(con)))
    expect_true(all(c("cash_delta", "position_delta", "event_seq", "qty", "fee") %in%
      DBI::dbListFields(con, "ledger_events")))
  }
  expect_identical(ledgr:::ledgr_saved_sweep_schema_version, 6L)
})

test_that("noncurrent markers refuse with their cause and never repair a populated store", {
  cases <- list(list(NULL, "missing_marker", NA_integer_), list("broken", "invalid_marker", NA_integer_),
    list("120", "older", 120L), list("121", "older", 121L), list("122", "older", 122L),
    list("123", "older", 123L), list("124", "older", 124L), list("125", "older", 125L),
    list("999", "newer", 999L), list("126", "missing_marker", 126L))
  for (case in cases) {
    local({
      con <- disposable_connection()
      DBI::dbExecute(con, "CREATE TABLE sentinel(x INTEGER)")
      DBI::dbExecute(con, "INSERT INTO sentinel VALUES (7)")
      DBI::dbExecute(con, "CREATE TABLE ledgr_schema_metadata(key VARCHAR PRIMARY KEY, value VARCHAR NOT NULL, updated_at_utc TIMESTAMP NOT NULL)")
      if (!is.null(case[[1L]])) DBI::dbExecute(con,
        "INSERT INTO ledgr_schema_metadata VALUES ('experiment_store_schema_version', ?, CURRENT_TIMESTAMP)",
        params = list(case[[1L]]))
      before <- DBI::dbReadTable(con, "ledgr_schema_metadata")
      err <- expect_error(ledgr:::ledgr_create_schema(con), "rebuild it with this ledgr version",
        fixed = TRUE, class = "ledgr_store_rebuild_required")
      expect_s3_class(err, "ledgr_invalid_store")
      expect_identical(err$cause, case[[2L]])
      expect_identical(err$recorded_version, case[[3L]])
      expect_identical(DBI::dbReadTable(con, "sentinel")$x, 7L)
      expect_identical(DBI::dbReadTable(con, "ledgr_schema_metadata"), before)
      expect_setequal(DBI::dbListTables(con), c("sentinel", "ledgr_schema_metadata"))
    })
  }
})

test_that("invalid and mismatched fingerprints fail closed and identify changed constants", {
  con <- disposable_connection()
  ledgr:::ledgr_create_schema(con)
  original <- DBI::dbGetQuery(con,
    "SELECT value FROM ledgr_schema_metadata WHERE key = 'format_fingerprint'")$value
  for (fingerprint in c("not-json", sub('"ledgr_cost_schema_version":1',
    '"ledgr_cost_schema_version":999', original, fixed = TRUE),
    sub('"ledgr_diagnostic_codec_rule_version":1,', "", original, fixed = TRUE))) {
    DBI::dbExecute(con, "UPDATE ledgr_schema_metadata SET value = ? WHERE key = 'format_fingerprint'",
      params = list(fingerprint))
    err <- expect_error(ledgr:::ledgr_store_assert_current(con, "refused.duckdb"),
      class = "ledgr_store_rebuild_required")
    expect_match(err$path, "refused.duckdb", fixed = TRUE)
    if (identical(fingerprint, "not-json")) {
      expect_identical(err$cause, "invalid_marker")
    } else {
      expect_identical(err$cause, "fingerprint_mismatch")
      expect_identical(err$differing_constants, if (grepl("999", fingerprint)) {
        "ledgr_cost_schema_version"
      } else {
        "ledgr_diagnostic_codec_rule_version"
      })
    }
  }
})

test_that("store creation is empty-only and a dependency failure rolls its DDL back", {
  missing <- tempfile(fileext = ".duckdb")
  expect_error(ledgr:::ledgr_store_open(missing, mode = "open"), class = "ledgr_store_rebuild_required")
  expect_false(file.exists(missing))
  con <- disposable_connection()
  real_execute <- DBI::dbExecute
  reached <- FALSE
  testthat::with_mocked_bindings({
    expect_error(ledgr:::ledgr_create_schema(con), "creation interrupted", fixed = TRUE)
  }, dbExecute = function(conn, statement, ...) {
    if (grepl("CREATE TABLE run_tags", statement, fixed = TRUE)) {
      reached <<- TRUE
      stop("creation interrupted")
    }
    real_execute(conn, statement, ...)
  }, .package = "DBI")
  expect_true(reached)
  expect_identical(DBI::dbListTables(con), character())
  expect_true(ledgr:::ledgr_create_schema(con))
  expect_true(ledgr:::ledgr_store_assert_current(con))
  populated <- disposable_connection()
  DBI::dbExecute(populated, "CREATE TABLE sentinel(x INTEGER)")
  expect_error(ledgr:::ledgr_create_schema(populated), class = "ledgr_store_rebuild_required")
  expect_identical(DBI::dbListTables(populated), "sentinel")
})

test_that("validation detects a changed catalogue after a successful open and leaves rows intact", {
  for (case in list(c("DROP TABLE run_diagnostics", "Missing table: run_diagnostics"),
    c("ALTER TABLE runs DROP COLUMN label", "Missing columns in runs: label"),
    c("ALTER TABLE runs ALTER COLUMN status DROP NOT NULL", "Expected NOT NULL constraints missing for runs: status"),
    c("DROP INDEX idx_snapshot_sessions_close", "missing index snapshot_sessions.idx_snapshot_sessions_close"))) {
    local({
      con <- disposable_connection()
      ledgr:::ledgr_create_schema(con)
      expect_true(ledgr:::ledgr_validate_schema(con))
      DBI::dbExecute(con, "INSERT INTO runs(run_id, created_at_utc, status) VALUES ('kept', CURRENT_TIMESTAMP, 'CREATED')")
      DBI::dbExecute(con, case[[1L]])
      expect_error(ledgr:::ledgr_validate_schema(con), case[[2L]], fixed = TRUE)
      expect_identical(DBI::dbGetQuery(con, "SELECT run_id, status FROM runs"),
        data.frame(run_id = "kept", status = "CREATED"))
    })
  }
  con <- disposable_connection()
  ledgr:::ledgr_create_schema(con)
  DBI::dbExecute(con, "INSERT INTO runs(run_id, created_at_utc, status) VALUES ('kept', CURRENT_TIMESTAMP, 'CREATED')")
  before <- DBI::dbReadTable(con, "runs")
  expect_true(ledgr:::ledgr_create_schema(con))
  expect_true(ledgr:::ledgr_validate_schema(con))
  expect_identical(DBI::dbReadTable(con, "runs"), before)
  expect_identical(nrow(DBI::dbReadTable(con, "ledger_events")), 0L)
  # A public open after a successful one must notice a later change to the same file.
  path <- tempfile(fileext = ".duckdb")
  DBI::dbDisconnect(ledgr::ledgr_db_init(path), shutdown = TRUE)
  opened <- ledgr::ledgr_db_init(path)
  DBI::dbExecute(opened, "DROP INDEX idx_snapshot_sessions_close")
  DBI::dbDisconnect(opened, shutdown = TRUE)
  expect_error(ledgr::ledgr_db_init(path), "missing index snapshot_sessions.idx_snapshot_sessions_close", fixed = TRUE)
})

test_that("DuckDB enforces current status, not-null, primary and event sequence constraints", {
  con <- disposable_connection()
  ledgr:::ledgr_create_schema(con)
  insert <- "INSERT INTO runs(run_id, created_at_utc, status) VALUES (?, CURRENT_TIMESTAMP, ?)"
  for (status in c("CREATED", "RUNNING", "DONE", "INCOMPLETE", "FAILED")) {
    expect_equal(DBI::dbExecute(con, insert, params = list(status, status)), 1)
  }
  expect_error(DBI::dbExecute(con, insert, params = list("bad", "INVALID")), class = "duckdb_error")
  expect_error(DBI::dbExecute(con, insert, params = list("DONE", "DONE")), class = "duckdb_error")
  expect_error(DBI::dbExecute(con, insert, params = list("null", NA_character_)), class = "duckdb_error")
  event <- paste("INSERT INTO ledger_events(event_id, run_id, ts_utc, event_type, instrument_id,",
    "side, qty, price, fee, event_seq, cash_delta, position_delta)",
    "VALUES (?, 'DONE', CURRENT_TIMESTAMP, 'FILL', 'AAA', 'BUY', 1, 10, 0, 1, -10, 1)")
  expect_equal(DBI::dbExecute(con, event, params = list("one")), 1)
  expect_error(DBI::dbExecute(con, event, params = list("two")), class = "duckdb_error")
})
