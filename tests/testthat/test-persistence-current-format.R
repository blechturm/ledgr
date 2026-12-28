# contracts.md#contract-persistence-current-format
# Independent reference: frozen catalogue rows (DuckDB 2.0.1), plus the two
# schema-127 sweep range columns (LDG-3320), unchanged in schema 128, and the
# diagnostic tables of codec rule 2 in schema 129 (Cut 43, LDG-3342; the
# accepted DDL is the cut's decision (2), PROVENANCE.md beside the fixtures).
# Schema 130 adds the immutable run source (LDG-3366).
# LDG-3377 adds the run identity and saved parent source and identity in 131.
# LDG-3392 adds run_features in 132.
# LDG-3395 adds typed parameter storage and sweep membership in 133.
# LDG-3403 replaces the JSON fingerprint with typed markers in 134.

test_that("both schema constructors produce the frozen current catalogue and typed storage", {
  memory <- disposable_connection()
  file <- ledgr::ledgr_db_init(tempfile(fileext = ".duckdb"))
  on.exit(DBI::dbDisconnect(file, shutdown = TRUE), add = TRUE)
  expect_true(ledgr:::ledgr_create_schema(memory))
  golden <- utils::read.csv(testthat::test_path("fixtures", "persistence-current-format", "schema-current-golden-rows.csv"),
    colClasses = c("integer", rep("character", 3), "integer", "character", "character"),
    na.strings = character(), check.names = FALSE)
  expect_identical(unique(golden$schema_version), 136L)
  counts <- utils::read.csv(testthat::test_path("fixtures", "persistence-current-format", "schema-current-golden.csv"),
    colClasses = c("integer", "character", "character", "integer"), na.strings = character())
  for (con in list(memory, file)) {
    rows <- ledgr:::ledgr_schema_catalogue_rows(ledgr:::ledgr_schema_normalized_catalogue(con))
    expect_identical(rows, golden[c("dimension", "object", "position", "attribute", "value")])
    expect_identical(as.integer(table(factor(rows$dimension, levels = counts$dimension))), counts$rows)
    expect_true(ledgr:::ledgr_validate_schema(con))
    expect_identical(ledgr:::ledgr_experiment_store_version(con), 136L)
    expect_false("execution_mode" %in% DBI::dbListFields(con, "runs"))
    expect_false("execution_mode" %in% DBI::dbListFields(con, "run_telemetry"))
    expect_false("hydration_start_utc" %in% DBI::dbListFields(con, "walk_forward_folds"))
    expect_false(any(c("features", "strategy_state") %in% DBI::dbListTables(con)))
    expect_true(all(c("cash_delta", "position_delta", "event_seq", "qty", "fee") %in%
      DBI::dbListFields(con, "ledger_events")))
  }
  expect_identical(ledgr:::ledgr_saved_sweep_schema_version, 10L)
})

# LDG-3310 / LCL-0258 (Cut 14 LDG-3025): the marker gate reads only the store's markers.
test_that("marker gating ignores temporary markers on an unmarked populated store", {
  con <- disposable_connection()
  DBI::dbExecute(con, "CREATE TABLE runs(run_id VARCHAR, status VARCHAR CHECK(length(status) > 0))")
  DBI::dbExecute(con, "INSERT INTO runs VALUES ('kept', 'uninterpretable')")
  clean <- disposable_connection()
  ledgr:::ledgr_create_schema(clean)
  DBI::dbWriteTable(con, "ledgr_schema_metadata", DBI::dbReadTable(clean, "ledgr_schema_metadata"),
                    temporary = TRUE)
  err <- expect_error(ledgr:::ledgr_store_assert_current(con), class = "ledgr_store_rebuild_required")
  expect_identical(err$cause, "missing_marker")
  expect_identical(DBI::dbReadTable(con, "runs"), data.frame(run_id = "kept", status = "uninterpretable"))
})

test_that("marker gating precedes constraints while current markers leave missing tables to validation", {
  con <- disposable_connection()
  DBI::dbExecute(con, "CREATE TABLE runs(run_id VARCHAR, status VARCHAR CHECK(length(status) > 0))")
  DBI::dbExecute(con, "INSERT INTO runs VALUES ('kept', 'uninterpretable')")
  err <- expect_error(ledgr:::ledgr_create_schema(con), class = "ledgr_store_rebuild_required")
  expect_identical(err$cause, "missing_marker")
  expect_identical(DBI::dbReadTable(con, "runs"), data.frame(run_id = "kept", status = "uninterpretable"))
  current <- disposable_connection()
  ledgr:::ledgr_create_schema(current)
  DBI::dbExecute(current, "DROP TABLE bars")
  expect_true(ledgr:::ledgr_store_assert_current(current))
  expect_error(ledgr:::ledgr_validate_schema(current), "Missing table: bars", fixed = TRUE, class = "simpleError")
})

test_that("a stored identity-rule fingerprint mismatch names the identity binding", {
  con <- disposable_connection()
  ledgr:::ledgr_create_schema(con)
  DBI::dbExecute(con, "UPDATE ledgr_schema_metadata SET value = 4 WHERE key = 'ledgr_identity_rule_version'")
  err <- expect_error(ledgr:::ledgr_store_assert_current(con), class = "ledgr_store_rebuild_required")
  expect_identical(err$cause, "fingerprint_mismatch")
  expect_identical(err$differing_constants, "ledgr_identity_rule_version")
})

test_that("catalogue validation refuses changed defaults types and extra columns but ignores other catalogues", {
  cases <- list(c("ALTER TABLE runs ALTER COLUMN schema_version SET DEFAULT 120", "column_default"),
    c("ALTER TABLE runs ALTER COLUMN schema_version SET DATA TYPE BIGINT", "data_type"),
    c("ALTER TABLE runs ADD COLUMN surprise INTEGER", "extra column runs.surprise"))
  for (case in cases) local({
    con <- disposable_connection()
    ledgr:::ledgr_create_schema(con)
    DBI::dbExecute(con, "INSERT INTO runs(run_id, created_at_utc, status, snapshot_id, snapshot_hash, snapshot_source)
    VALUES ('kept', CURRENT_TIMESTAMP, 'CREATED', 'id', 'root', 'embedded')")
    DBI::dbExecute(con, case[[1L]])
    expect_error(ledgr:::ledgr_validate_schema(con), case[[2L]], fixed = TRUE, class = "simpleError")
    expect_identical(DBI::dbGetQuery(con, "SELECT run_id, status FROM runs"), data.frame(run_id = "kept", status = "CREATED"))
  })
  con <- disposable_connection()
  ledgr:::ledgr_create_schema(con)
  DBI::dbExecute(con, "CREATE TEMP TABLE unrelated(value INTEGER)")
  DBI::dbExecute(con, "CREATE TEMP TABLE runs(surprise INTEGER)")
  path <- tempfile(fileext = ".duckdb")
  DBI::dbExecute(con, paste("ATTACH", DBI::dbQuoteString(con, path), "AS foreign_catalog"))
  on.exit(DBI::dbExecute(con, "DETACH foreign_catalog"), add = TRUE, after = FALSE)
  DBI::dbExecute(con, "CREATE TABLE foreign_catalog.main.runs(surprise INTEGER)")
  expect_true(ledgr:::ledgr_validate_schema(con))
})

test_that("saved-sweep reopening validates the current catalogue and refuses an older identity rule", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list())))
  ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = "current-sweep")
  con <- disposable_connection(snapshot$db_path)
  expect_identical(attr(ledgr::ledgr_sweep_open(snapshot, "current-sweep"), "identity_rule_version"), 9L)
  DBI::dbExecute(con, "UPDATE sweeps SET sweep_schema_version = 6 WHERE sweep_id = 'current-sweep'")
  expect_error(ledgr::ledgr_sweep_open(snapshot, "current-sweep"), "schema version 6", fixed = TRUE,
    class = "ledgr_sweep_schema_incompatible")
  DBI::dbExecute(con, "UPDATE sweeps SET sweep_schema_version = 7 WHERE sweep_id = 'current-sweep'")
  expect_error(ledgr::ledgr_sweep_open(snapshot, "current-sweep"), "schema version 7", fixed = TRUE,
    class = "ledgr_sweep_schema_incompatible")
  DBI::dbExecute(con, "UPDATE sweeps SET sweep_schema_version = 8 WHERE sweep_id = 'current-sweep'")
  expect_error(ledgr::ledgr_sweep_open(snapshot, "current-sweep"), "schema version 8", fixed = TRUE,
    class = "ledgr_sweep_schema_incompatible")
  DBI::dbExecute(con, "UPDATE sweeps SET sweep_schema_version = 9 WHERE sweep_id = 'current-sweep'")
  expect_error(ledgr::ledgr_sweep_open(snapshot, "current-sweep"), "schema version 9", fixed = TRUE,
    class = "ledgr_sweep_schema_incompatible")
  DBI::dbExecute(con, "UPDATE sweeps SET sweep_schema_version = 10 WHERE sweep_id = 'current-sweep'")
  DBI::dbExecute(con, "UPDATE sweeps SET identity_rule_version = 4 WHERE sweep_id = 'current-sweep'")
  expect_error(ledgr::ledgr_sweep_open(snapshot, "current-sweep"), class = "ledgr_sweep_schema_incompatible")
  DBI::dbExecute(con, "UPDATE sweeps SET identity_rule_version = 7 WHERE sweep_id = 'current-sweep'")
  before <- DBI::dbReadTable(con, "sweeps")
  DBI::dbExecute(con, "ALTER TABLE sweeps ADD COLUMN surprise INTEGER")
  expect_error(ledgr::ledgr_sweep_open(snapshot, "current-sweep"), "extra column sweeps.surprise", fixed = TRUE,
    class = "simpleError")
  expect_identical(DBI::dbReadTable(con, "sweeps")[names(before)], before)
})

test_that("stored runs and walk-forward sessions refuse missing differently typed and older identity rules", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = as.numeric(10:18))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "current-rule")
  on.exit(close(bt), add = TRUE)
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-09", train_window = "3 days", test_window = "3 days")
  wf <- ledgr::ledgr_walk_forward(exp, ledgr::ledgr_grid_named(one = list(strategy = list())), folds,
    ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(lapply(wf$test_runs, close), add = TRUE)
  con <- disposable_connection(snapshot$db_path)
  meta <- DBI::dbGetQuery(con,
    "SELECT * FROM walk_forward_sessions WHERE session_id = ?", params = list(wf$session_id))
  expect_identical(meta$identity_rule_version, 9L)
  for (rule in list(NULL, "6", 4L, "7")) {
    config <- ledgr:::ledgr_parameter_residual(bt$config)
    config$identity_rule_version <- rule
    stored_record(con, "current-rule", value = config)
    expect_error(ledgr::ledgr_run_open(snapshot, "current-rule"), class = "ledgr_invalid_run")
    changed <- meta
    changed$identity_rule_version <- rule
    expect_error(ledgr:::ledgr_walk_forward_session_meta(changed), class = "ledgr_walk_forward_invalid_session")
    if (is.null(rule)) {
      expect_error(DBI::dbExecute(con, "UPDATE walk_forward_sessions SET identity_rule_version = NULL"),
                   class = "duckdb_error")
      next
    }
    DBI::dbExecute(con, "UPDATE walk_forward_sessions SET identity_rule_version = ? WHERE session_id = ?",
      params = list(as.integer(rule), wf$session_id))
    expect_error(ledgr::ledgr_walk_forward_open(snapshot, wf$session_id), class = "ledgr_walk_forward_invalid_session")
  }
})

test_that("noncurrent markers refuse with their cause and never repair a populated store", {
  cases <- list(list(NULL, "missing_marker", NA_integer_), list("broken", "invalid_marker", NA_integer_),
    list("120", "older", 120L), list("121", "older", 121L), list("122", "older", 122L),
    list("123", "older", 123L), list("124", "older", 124L), list("125", "older", 125L),
    list("126", "older", 126L), list("127", "older", 127L), list("128", "older", 128L),
    list("999", "newer", 999L), list("129", "older", 129L), list("130", "older", 130L),
    list("131", "older", 131L), list("132", "older", 132L), list("133", "older", 133L),
    list("134", "older", 134L), list("135", "older", 135L), list("136", "invalid_marker", 136L))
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

test_that("stale, extra, missing and retyped bindings are identified even after a valid open", {
  con <- disposable_connection()
  ledgr:::ledgr_create_schema(con)
  expect_true(ledgr:::ledgr_store_assert_current(con))
  DBI::dbExecute(con, "UPDATE ledgr_schema_metadata SET value = 999 WHERE key = 'ledgr_cost_schema_version'")
  DBI::dbExecute(con, "UPDATE ledgr_schema_metadata SET value = NULL, text_value = '1' WHERE key = 'ledgr_schedule_version'")
  DBI::dbExecute(con, "DELETE FROM ledgr_schema_metadata WHERE key = 'ledgr_diagnostic_codec_rule_version'")
  DBI::dbExecute(con, "INSERT INTO ledgr_schema_metadata VALUES ('unknown', 1, NULL, CURRENT_TIMESTAMP)")
  err <- expect_error(ledgr:::ledgr_store_assert_current(con, "refused.duckdb"),
                      class = "ledgr_store_rebuild_required")
  expect_match(err$path, "refused.duckdb", fixed = TRUE)
  expect_identical(err$cause, "fingerprint_mismatch")
  expect_identical(err$recorded_version, 136L)
  expect_null(err$recorded_fingerprint)
  expect_identical(err$differing_constants, c("ledgr_cost_schema_version",
    "ledgr_diagnostic_codec_rule_version", "ledgr_schedule_version", "unknown"))
})

test_that("damaged marker rows refuse even without the DDL constraints", {
  con <- disposable_connection()
  ledgr:::ledgr_create_schema(con)
  expect_error(DBI::dbExecute(con, "INSERT INTO ledgr_schema_metadata SELECT * FROM ledgr_schema_metadata"),
               class = "duckdb_error")
  expect_error(DBI::dbExecute(con, "INSERT INTO ledgr_schema_metadata VALUES ('both', 1, '1', CURRENT_TIMESTAMP)"),
               class = "duckdb_error")
  DBI::dbExecute(con, "ALTER TABLE ledgr_schema_metadata RENAME TO original")
  for (sql in c(
    "INSERT INTO ledgr_schema_metadata SELECT * FROM original WHERE key = 'experiment_store_schema_version'",
    "INSERT INTO ledgr_schema_metadata SELECT * FROM original WHERE key = 'ledgr_schedule_version'",
    "UPDATE ledgr_schema_metadata SET text_value = 'v3' WHERE key = 'experiment_store_schema_version'",
    "UPDATE ledgr_schema_metadata SET value = NULL WHERE key = 'ledgr_cost_schema_version'",
    "UPDATE ledgr_schema_metadata SET text_value = '' WHERE key = 'ledgr_fold_schema_version'",
    "UPDATE ledgr_schema_metadata SET key = NULL WHERE key = 'ledgr_fold_schema_version'",
    "ALTER TABLE ledgr_schema_metadata ALTER COLUMN value TYPE SMALLINT",
    "ALTER TABLE ledgr_schema_metadata ALTER COLUMN value TYPE VARCHAR",
    "ALTER TABLE ledgr_schema_metadata DROP COLUMN text_value"
  )) {
    DBI::dbExecute(con, "CREATE OR REPLACE TABLE ledgr_schema_metadata AS SELECT * FROM original")
    DBI::dbExecute(con, sql)
    err <- expect_error(ledgr:::ledgr_store_assert_current(con), class = "ledgr_store_rebuild_required")
    expect_identical(err$cause, "invalid_marker", info = sql)
  }
  DBI::dbExecute(con, "DROP TABLE ledgr_schema_metadata")
  DBI::dbExecute(con, "CREATE VIEW ledgr_schema_metadata AS SELECT * FROM original")
  DBI::dbExecute(con, "DROP TABLE original")
  expect_error(ledgr:::ledgr_store_assert_current(con), class = "duckdb_error")
})

test_that("failed marker publication rolls back DDL and all typed rows", {
  con <- disposable_connection()
  append <- ledgr:::ledgr_store_append
  testthat::with_mocked_bindings({
    expect_error(ledgr:::ledgr_create_schema(con), "after marker write", fixed = TRUE)
  }, ledgr_store_append = function(con, name, value) {
    append(con, name, value)
    stop("after marker write")
  }, .package = "ledgr")
  expect_identical(DBI::dbListTables(con), character())
  expect_true(ledgr:::ledgr_create_schema(con))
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
    if (startsWith(statement, "CREATE TABLE ") && grepl(".run_tags(", statement, fixed = TRUE)) {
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

# LDG-3403: the old empty-store check considered only main.
test_that("a nonempty database outside main is never initialized", {
  for (ddl in c("CREATE SCHEMA other", "CREATE SEQUENCE numbers", "CREATE MACRO plusone(x) AS x + 1",
                "CREATE TYPE season AS ENUM ('spring', 'summer')")) {
    con <- disposable_connection()
    DBI::dbExecute(con, ddl)
    if (ddl == "CREATE SCHEMA other") DBI::dbExecute(con, "CREATE TABLE other.keep AS SELECT 7 AS x")
    expect_error(ledgr:::ledgr_create_schema(con), class = "ledgr_store_rebuild_required")
    expect_false(DBI::dbExistsTable(con, "ledgr_schema_metadata"))
    if (ddl == "CREATE SCHEMA other") expect_identical(DBI::dbGetQuery(con, "SELECT x FROM other.keep")$x, 7L)
  }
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
      DBI::dbExecute(con, "INSERT INTO runs(run_id, created_at_utc, status, snapshot_id, snapshot_hash, snapshot_source)
    VALUES ('kept', CURRENT_TIMESTAMP, 'CREATED', 'id', 'root', 'embedded')")
      DBI::dbExecute(con, case[[1L]])
      expect_error(ledgr:::ledgr_validate_schema(con), case[[2L]], fixed = TRUE)
      expect_identical(DBI::dbGetQuery(con, "SELECT run_id, status FROM runs"),
        data.frame(run_id = "kept", status = "CREATED"))
    })
  }
  con <- disposable_connection()
  ledgr:::ledgr_create_schema(con)
  DBI::dbExecute(con, "INSERT INTO runs(run_id, created_at_utc, status, snapshot_id, snapshot_hash, snapshot_source)
    VALUES ('kept', CURRENT_TIMESTAMP, 'CREATED', 'id', 'root', 'embedded')")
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
  insert <- "INSERT INTO runs(run_id, created_at_utc, status, snapshot_id, snapshot_hash, snapshot_source)
    VALUES (?, CURRENT_TIMESTAMP, ?, 'id', 'root', 'embedded')"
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

test_that("schema creation targets its own database even when USE selects another", {
  con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), dbdir = tempfile(fileext = ".duckdb"))
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(con, "ATTACH ':memory:' AS caller")
  DBI::dbExecute(con, "USE caller")
  DBI::dbExecute(con, "CREATE TABLE sentinel AS SELECT 73 AS n")
  DBI::dbExecute(con, "CREATE TEMP TABLE runs AS SELECT 42 AS n")
  expect_true(ledgr:::ledgr_create_schema(con))
  expect_true(ledgr::ledgr_validate_schema(con))
  expect_true(ledgr:::ledgr_create_schema(con))
  expect_identical(DBI::dbGetQuery(con, "SELECT current_database() db")$db, "caller")
  expect_identical(DBI::dbGetQuery(con, "SELECT table_name FROM duckdb_tables()
    WHERE database_name = 'caller' AND NOT internal")$table_name, "sentinel")
  expect_identical(DBI::dbGetQuery(con, "SELECT n FROM runs")$n, 42L)
})

test_that("a durable run has exactly one source with the right locator shape", {
  con <- disposable_connection()
  ledgr:::ledgr_create_schema(con)
  insert <- function(id, source, path, snapshot = "s", root = "h") {
    DBI::dbExecute(con, paste(
      "INSERT INTO runs (run_id, created_at_utc, status, snapshot_id, snapshot_hash, snapshot_source, snapshot_locator)",
      "VALUES (?, CURRENT_TIMESTAMP, 'CREATED', ?, ?, ?, ?)"
    ), params = list(id, snapshot, root, source, path))
  }
  expect_equal(insert("local", "embedded", NA_character_), 1)
  for (path in c("/tmp/a", "D:/a", "C:\\a", "\\\\server\\share\\a")) {
    expect_equal(insert(path, "external", path), 1)
    expect_error(insert("bad", "embedded", path), class = "duckdb_error")
  }
  for (path in c(NA_character_, "", " ", "a", "../a", "C:a", "\\\\host")) {
    expect_error(insert("bad", "external", path), class = "duckdb_error")
  }
  expect_error(insert("bad", "other", NA_character_), class = "duckdb_error")
  expect_error(insert("bad", NA_character_, NA_character_), class = "duckdb_error")
  expect_error(insert("bad", "embedded", NA_character_, snapshot = NA_character_), class = "duckdb_error")
  expect_error(insert("bad", "embedded", NA_character_, root = NA_character_), class = "duckdb_error")
  expect_equal(DBI::dbGetQuery(con, "SELECT count(*) n FROM runs")$n, 5)
})

test_that("feature preparation distinguishes empty, unavailable, complete and contradictory sets", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = as.numeric(10:16))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$flat()
  custom <- ledgr::ledgr_indicator("range", function(window) mean(window$high - window$low),
    requires_bars = 2L, required_fields = c("high", "low"), history_class = "bounded",
    params = list(ttr_version = "0.0.1"))
  for (id in c("plain", "featured")) {
    features <- if (id == "plain") list() else list(custom, ledgr::ledgr_ind_sma(3L))
    exp <- ledgr::ledgr_experiment(snapshot, strategy, features = features,
      opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero())
    close(ledgr::ledgr_run(exp, run_id = id))
  }
  con <- disposable_connection(snapshot$db_path)
  DBI::dbExecute(con, "CREATE TEMP TABLE prepared AS SELECT * FROM run_features")
  DBI::dbExecute(con, "DELETE FROM run_features")
  read <- function(id = "featured") ledgr::ledgr_run_preparation(snapshot, id)
  expect_error(read("absent"), class = "ledgr_run_not_found")
  expect_error(read(NA_character_), class = "ledgr_invalid_args")

  columns <- c("run_id", "feature_id", "kind", "history_class", "input_carry",
    "required_fields", "params", "output", "requires_bars", "stable_after",
    "fingerprint", "params_hash", "provider_version", "provider_attested")
  types <- c(rep("character", 5L), "list", "list", "character",
    "integer", "integer", "character", "character", "character", "logical")
  for (status in c("CREATED", "RUNNING", "FAILED", "DONE", "INCOMPLETE")) {
    # Change only status and preparation rows to isolate the reader's matrix.
    DBI::dbExecute(con, "UPDATE runs SET status = ?", params = list(status))
    empty <- read("plain")
    expect_identical(attr(empty, "status"), status)
    expect_identical(nrow(empty), 0L)
    expect_identical(names(empty), columns)
    expect_identical(vapply(as.list(empty), typeof, "", USE.NAMES = FALSE), types)

    DBI::dbExecute(con, "INSERT INTO run_features SELECT * FROM prepared")
    if (status == "CREATED") {
      err <- expect_error(read(), class = "ledgr_run_preparation_unavailable")
      expect_identical(err$status, status)
    } else {
      out <- read()
      expect_identical(names(out), columns)
      expect_identical(attr(out, "status"), status)
      expect_match(capture.output(print(out))[1L], paste("Run status", status, sep = ": "), fixed = TRUE)
      expect_identical(out$run_id, rep("featured", 2L))
      expect_identical(out$feature_id, c("range", "sma_3"))
      expect_identical(out$kind, c("custom", "native"))
      expect_identical(out$history_class, rep("bounded", 2L))
      expect_identical(out$input_carry, rep("eligible", 2L))
      expect_identical(out$required_fields, list(c("high", "low"), "close"))
      expect_identical(out$params, list(list(ttr_version = "0.0.1"), list(n = 3L)))
      expect_identical(out$output, rep(NA_character_, 2L))
      expect_identical(out$requires_bars, c(2L, 3L))
      expect_identical(out$stable_after, c(2L, 3L))
      expect_identical(out$provider_version, c("0.0.1", NA_character_))
      expect_identical(out$provider_attested, c(FALSE, FALSE))
    }

    DBI::dbExecute(con, "UPDATE run_features SET required_fields = ['close'] WHERE feature_id = 'range'")
    expect_error(read(), "preparation fields disagree", class = "ledgr_invalid_run")
    DBI::dbExecute(con, "UPDATE run_features SET required_fields = ['low', 'high'] WHERE feature_id = 'range'")
    expect_error(read(), class = "ledgr_invalid_run")
    DBI::dbExecute(con, "DELETE FROM run_features WHERE feature_id = 'range'")
    expect_error(read(), class = "ledgr_invalid_run")
    DBI::dbExecute(con, "UPDATE run_features SET kind = '' WHERE feature_id = 'sma_3'")
    DBI::dbExecute(con, "INSERT INTO run_features SELECT * FROM prepared WHERE feature_id = 'range'")
    expect_error(read(), class = "ledgr_invalid_run")
    DBI::dbExecute(con, "DELETE FROM run_features")
    class <- if (status %in% c("DONE", "INCOMPLETE")) {
      "ledgr_invalid_run"
    } else {
      "ledgr_run_preparation_unavailable"
    }
    expect_error(read(), class = class)
    DBI::dbExecute(con, "
      INSERT INTO run_features VALUES ('plain', 'ghost', 'native', 'bounded', ['close'], 'eligible')")
    expect_error(read("plain"), class = "ledgr_invalid_run")
    DBI::dbExecute(con, "DELETE FROM run_features WHERE run_id = 'plain'")
  }
})
