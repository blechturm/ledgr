# Current store format: the one current catalogue, its creation and strict
# validation, the marker gate that refuses every other store, and validation
# once per session (contracts.md#contract-persistence-current-format); the
# format fingerprint's bindings and the one gate every persistent route
# reaches (contracts.md#contract-verification-store-and-codebase-gates).
#
# Reference: the recorded schema-126 catalogue (fixtures/schema-current-golden.csv
# and schema-current-golden-rows.csv, with the duckdb version that wrote
# them); the literal binding types and values; the validator's literal
# messages.
# Invariant: a created store's catalogue equals the definition's; creation and
# validation write nothing; a refused store is left as it was.
# Negative: ledgr_store_rebuild_required with its recorded cause for every
# non-current store, at every public entry that reads or writes one;
# DuckDB's own constraint errors are asserted by class only.
#
# Not tested here: snapshot sealing and the snapshot tables' content rules
# (test-snapshot-identity.R); the connection census of public calls
# (test-persistence-connections.R); the codebase gate's private-helper and
# condition-class detectors (test-verification-store-and-codebase-gates.R).

# DBI reads and writes issued while `code` runs, by statement.
trace_schema_dbi_calls <- function(code) {
  calls <- new.env(parent = emptyenv())
  calls$get <- character()
  calls$execute <- character()
  callback <- function(kind, statement) {
    calls[[kind]] <- c(calls[[kind]], as.character(statement)[[1L]])
    invisible(NULL)
  }
  option_name <- "ledgr.test.schema_dbi_trace"
  prior <- options(structure(list(callback), names = option_name))
  on.exit(options(prior), add = TRUE)
  get_tracer <- quote({
    callback <- getOption("ledgr.test.schema_dbi_trace")
    if (is.function(callback)) callback("get", statement)
  })
  execute_tracer <- quote({
    callback <- getOption("ledgr.test.schema_dbi_trace")
    if (is.function(callback)) callback("execute", statement)
  })
  suppressMessages(trace(
    "dbGetQuery",
    where = asNamespace("DBI"),
    tracer = get_tracer,
    print = FALSE
  ))
  on.exit(suppressMessages(untrace(
    "dbGetQuery",
    where = asNamespace("DBI")
  )), add = TRUE)
  suppressMessages(trace(
    "dbExecute",
    where = asNamespace("DBI"),
    tracer = execute_tracer,
    print = FALSE
  ))
  on.exit(suppressMessages(untrace(
    "dbExecute",
    where = asNamespace("DBI")
  )), add = TRUE)

  force(code)
  list(get = calls$get, execute = calls$execute)
}

# Renders the definition six times against the recorded catalogue; review, as the disposition kept it.
# ledgr-test-profile: review
testthat::test_that("the current schema definition matches the recorded schema-126 catalogue and a mutated definition names its changed object", {
  ledgr_test_claim("LCL-0256", block = "LTB-0258", rule = "contract-persistence-current-format", kind = "reference")
  connect <- function(path = ":memory:") {
    DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), dbdir = path)
  }
  render <- function(definition) {
    con <- connect()
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
    ledgr:::ledgr_schema_render_current(con, definition)
    ledgr:::ledgr_schema_normalized_catalogue(con)
  }

  definition <- ledgr:::ledgr_current_schema_definition()
  expected <- render(definition)

  root <- testthat::test_path("..", "..")
  golden <- utils::read.csv(
    file.path(root, "tests", "testthat", "fixtures", "schema-current-golden.csv"),
    stringsAsFactors = FALSE
  )
  # The fixtures record the duckdb version that generated them; the catalogue
  # rows and digests below are the guard, so any duckdb at or above the
  # DESCRIPTION floor may run this test.
  testthat::expect_identical(unique(golden$schema_version), 126L)
  golden_rows <- utils::read.csv(
    file.path(
      root, "tests", "testthat", "fixtures",
      "schema-current-golden-rows.csv"
    ),
    stringsAsFactors = FALSE,
    check.names = FALSE
  )
  testthat::expect_identical(unique(golden_rows$schema_version), 126L)
  golden_rows$schema_version <- NULL
  golden_rows$duckdb_version <- NULL
  expected_rows <- ledgr:::ledgr_schema_catalogue_rows(expected)
  row_key <- function(x) {
    do.call(paste, c(x, sep = "\r"))
  }
  missing <- golden_rows[
    is.na(match(row_key(golden_rows), row_key(expected_rows))),
    ,
    drop = FALSE
  ]
  extra <- expected_rows[
    is.na(match(row_key(expected_rows), row_key(golden_rows))),
    ,
    drop = FALSE
  ]
  testthat::expect_identical(
    nrow(missing),
    0L,
    info = paste(
      "missing schema-126 catalogue rows:",
      paste(paste(missing$dimension, missing$object), collapse = ", ")
    )
  )
  testthat::expect_identical(
    nrow(extra),
    0L,
    info = paste(
      "extra current-definition rows:",
      paste(paste(extra$dimension, extra$object), collapse = ", ")
    )
  )
  digest <- ledgr:::ledgr_schema_catalogue_digest(expected)
  rownames(digest) <- NULL
  testthat::expect_identical(
    digest,
    golden[c("dimension", "rows", "sha256")]
  )

  expect_named_difference <- function(mutant, dimension, object) {
    difference <- ledgr:::ledgr_schema_catalogue_difference(
      expected,
      render(mutant)
    )
    testthat::expect_true(any(
      difference$missing$dimension == dimension &
        grepl(object, difference$missing$object, fixed = TRUE)
    ))
  }

  mutant <- definition
  mutant$tables <- mutant$tables[names(mutant$tables) != "run_tags"]
  expect_named_difference(mutant, "table", "run_tags")

  mutant <- definition
  mutant$tables[["run_promotion_context"]] <- sub(
    "note VARCHAR",
    "note_changed VARCHAR",
    mutant$tables[["run_promotion_context"]],
    fixed = TRUE
  )
  expect_named_difference(mutant, "column", "run_promotion_context.note")

  mutant <- definition
  mutant$tables[["runs"]] <- sub(
    "DEFAULT(109)",
    "DEFAULT(110)",
    mutant$tables[["runs"]],
    fixed = TRUE
  )
  expect_named_difference(mutant, "column", "runs.schema_version")

  mutant <- definition
  mutant$tables[["snapshot_sessions"]] <- sub(
    "('open', 'closed')",
    "('open')",
    mutant$tables[["snapshot_sessions"]],
    fixed = TRUE
  )
  expect_named_difference(mutant, "constraint", "snapshot_sessions.CHECK")

  mutant <- definition
  mutant$indexes <- mutant$indexes[
    names(mutant$indexes) != "idx_snapshot_sessions_close"
  ]
  expect_named_difference(mutant, "index", "idx_snapshot_sessions_close")
})

testthat::test_that("a store created through either public entry has exactly the current catalogue, its markers and the catalogue shape rules", {
  ledgr_test_claim("LCL-1528", block = "LTB-1528", rule = "contract-persistence-current-format", kind = "invariant")
  connect <- function(path = ":memory:") {
    DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), dbdir = path)
  }
  rendered <- connect()
  on.exit(DBI::dbDisconnect(rendered, shutdown = TRUE), add = TRUE)
  ledgr:::ledgr_schema_render_current(rendered, ledgr:::ledgr_current_schema_definition())
  expected <- ledgr:::ledgr_schema_normalized_catalogue(rendered)

  # A store created through either public entry, on a file or in memory, has
  # exactly the definition's catalogue (so the recorded one), carries the
  # current markers and validates.
  path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(c(path, paste0(path, ".wal")), force = TRUE), add = TRUE)
  file_con <- ledgr_db_init(path)
  on.exit(DBI::dbDisconnect(file_con, shutdown = TRUE), add = TRUE)
  memory_con <- connect()
  on.exit(DBI::dbDisconnect(memory_con, shutdown = TRUE), add = TRUE)
  testthat::expect_true(ledgr_create_schema(memory_con))
  for (created in list(ledgr_db_init = file_con, ledgr_create_schema = memory_con)) {
    difference <- ledgr:::ledgr_schema_catalogue_difference(expected, ledgr:::ledgr_schema_normalized_catalogue(created))
    testthat::expect_identical(c(nrow(difference$missing), nrow(difference$extra)), c(0L, 0L),
      info = paste("created store differs from the definition:",
                   paste(c(difference$missing$object, difference$extra$object), collapse = ", ")))
    testthat::expect_invisible(ledgr_validate_schema(created))
    testthat::expect_identical(ledgr:::ledgr_experiment_store_version(created), ledgr:::ledgr_experiment_store_schema_version)
  }
  testthat::expect_identical(ledgr:::ledgr_saved_sweep_schema_version, 6L)
  # Shape rules the catalogue carries: runtime feature values are not a
  # durable table; walk-forward rows keep compact identity keys without the
  # cost or risk plan JSON; a sweep candidate row is not a run.
  tables <- DBI::dbGetQuery(memory_con, "SELECT table_name FROM information_schema.tables WHERE table_schema = 'main'")$table_name
  testthat::expect_false(any(c("features", "strategy_state") %in% tables))
  testthat::expect_true(all(names(ledgr:::ledgr_snapshot_availability_tables()) %in% tables))
  testthat::expect_false(any(c("persist_features", "feature_cache_hits", "feature_cache_misses") %in%
                               ledgr_test_store_columns(memory_con, "run_telemetry")))
  testthat::expect_true("hash_rule_version" %in% ledgr_test_store_columns(memory_con, "snapshots"))
  walk_forward_columns <- unlist(lapply(c("walk_forward_sessions", "walk_forward_folds", "walk_forward_scores"),
                                        ledgr_test_store_columns, con = memory_con))
  testthat::expect_true(all(c("session_id", "fold_id", "candidate_key", "cost_model_hash", "risk_chain_hash") %in%
                              walk_forward_columns))
  testthat::expect_false(any(c("cost_plan_json", "risk_plan_json") %in% walk_forward_columns))
  candidate_columns <- ledgr_test_store_columns(memory_con, "sweep_candidates")
  testthat::expect_true(all(c("candidate_id", "candidate_row", "risk_chain_hash", "risk_plan_json") %in% candidate_columns))
  testthat::expect_false("run_id" %in% candidate_columns)
})

# Seven mutated stores, a damaged file store opened twice and a two-candidate sweep, so review.
# ledgr-test-profile: review
testthat::test_that("strict validation compares the complete current catalogue and stored sweep rows keep compact keys", {
  ledgr_test_claim("LCL-0261", block = "LTB-0263", rule = "contract-persistence-current-format", kind = "negative",
                   faults = c("batch_fault", "control_unrelated", "cost_columns_short", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  connect_current <- function(path = ":memory:") {
    ledgr:::ledgr_store_open(path, mode = "create")
  }
  expect_mutation <- function(sql, message) {
    opened <- connect_current()
    on.exit(DBI::dbDisconnect(opened$con, shutdown = TRUE))
    for (statement in sql) DBI::dbExecute(opened$con, statement)
    error <- testthat::expect_error(ledgr_validate_schema(opened$con))
    testthat::expect_s3_class(error, "simpleError")
    testthat::expect_identical(conditionMessage(error), message)
  }

  expect_mutation(
    "ALTER TABLE runs DROP COLUMN label",
    "Missing columns in runs: label"
  )
  expect_mutation(
    "ALTER TABLE runs ALTER COLUMN schema_version SET DEFAULT 120",
    paste0(
      "Schema catalogue mismatch: column runs.schema_version differs in ",
      "column_default (expected 109, got 120)."
    )
  )
  expect_mutation(
    "ALTER TABLE runs ADD COLUMN surprise INTEGER",
    "Schema catalogue mismatch: extra column runs.surprise."
  )
  expect_mutation(
    "DROP TABLE bars",
    "Missing table: bars"
  )
  expect_mutation(
    "DROP INDEX idx_snapshot_sessions_close",
    paste0(
      "Schema catalogue mismatch: missing index ",
      "snapshot_sessions.idx_snapshot_sessions_close."
    )
  )

  expect_mutation(
    "ALTER TABLE runs ALTER COLUMN schema_version SET DATA TYPE BIGINT",
    paste0(
      "Schema catalogue mismatch: column runs.schema_version differs in ",
      "data_type (expected INTEGER, got BIGINT)."
    )
  )

  temporary <- connect_current()
  on.exit(DBI::dbDisconnect(temporary$con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(temporary$con, "CREATE TEMP TABLE transient(value INTEGER)")
  testthat::expect_true(ledgr_validate_schema(temporary$con))

  attached_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(c(attached_path, paste0(attached_path, ".wal"))), add = TRUE)
  DBI::dbExecute(
    temporary$con,
    paste0(
      "ATTACH ", DBI::dbQuoteString(temporary$con, attached_path),
      " AS foreign_catalog"
    )
  )
  on.exit(
    try(DBI::dbExecute(temporary$con, "DETACH foreign_catalog"), silent = TRUE),
    add = TRUE
  )
  DBI::dbExecute(
    temporary$con,
    "CREATE TABLE foreign_catalog.main.transient(value INTEGER)"
  )
  testthat::expect_true(ledgr_validate_schema(temporary$con))

  opened <- connect_current()
  on.exit(DBI::dbDisconnect(opened$con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(opened$con, "DROP TABLE snapshot_sessions")
  DBI::dbExecute(opened$con, paste(
    "CREATE TABLE snapshot_sessions (",
    "snapshot_id VARCHAR NOT NULL, venue_id VARCHAR NOT NULL,",
    "session_date DATE NOT NULL, effective_from TIMESTAMP NOT NULL,",
    "effective_to TIMESTAMP NOT NULL, knowledge_time TIMESTAMP,",
    "status VARCHAR NOT NULL CHECK (status IN ('open')),",
    "session_open TIMESTAMP, session_close TIMESTAMP,",
    "provenance_json VARCHAR NOT NULL,",
    "PRIMARY KEY (snapshot_id, venue_id, session_date))"
  ))
  testthat::expect_error(
    ledgr_validate_schema(opened$con),
    paste0(
      "snapshot_sessions.status must enforce status values ",
      "(open, closed)."
    ),
    fixed = TRUE
  )

  files <- function(path) c(path, paste0(path, ".wal"))
  path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(files(path), force = TRUE), add = TRUE)
  con <- ledgr_db_init(path)
  DBI::dbDisconnect(con, shutdown = TRUE)
  rm(
    list = ls(ledgr:::.ledgr_schema_validation_cache, all.names = TRUE),
    envir = ledgr:::.ledgr_schema_validation_cache
  )
  con <- ledgr_db_init(path)
  DBI::dbDisconnect(con, shutdown = TRUE)
  damaged <- DBI::dbConnect(
    duckdb::duckdb(shared_home = FALSE),
    dbdir = path
  )
  DBI::dbExecute(damaged, "DROP INDEX idx_snapshot_sessions_close")
  DBI::dbDisconnect(damaged, shutdown = TRUE)
  for (attempt in 1:2) {
    testthat::expect_error(
      ledgr_db_init(path),
      paste0(
        "Schema catalogue mismatch: missing index ",
        "snapshot_sessions.idx_snapshot_sessions_close."
      ),
      fixed = TRUE
    )
  }

  noncurrent <- connect_current()
  on.exit(DBI::dbDisconnect(noncurrent$con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(
    noncurrent$con,
    paste0(
      "UPDATE ledgr_schema_metadata SET value = '118' ",
      "WHERE key = 'experiment_store_schema_version'"
    )
  )
  DBI::dbExecute(noncurrent$con, "DROP TABLE bars")
  error <- testthat::expect_error(
    ledgr_validate_schema(noncurrent$con),
    class = "ledgr_store_rebuild_required"
  )
  testthat::expect_identical(error$cause, "older")

  # A disposable current store for the saved sweep rows.
  enforced <- connect_current()
  on.exit(DBI::dbDisconnect(enforced$con, shutdown = TRUE), add = TRUE)

  # Saved sweep rows keep compact keys: a first-pulse return is stored as
  # NULL, a repeated (sweep, candidate, pulse) return and a running
  # candidate are refused.
  bars <- data.frame(
    instrument_id = rep("AAA", 6L),
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:5,
    open = c(100, 101, 102, 103, 104, 105),
    high = c(101, 102, 103, 104, 105, 106),
    low = c(99, 100, 101, 102, 103, 104),
    close = c(100, 102, 101, 104, 103, 106),
    volume = 1000,
    stringsAsFactors = FALSE
  )
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))
  sweep <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("completed"))
  candidates <- ledgr:::ledgr_sweep_storage_candidate_rows(sweep)
  returns <- ledgr:::ledgr_sweep_storage_return_rows(sweep)
  DBI::dbAppendTable(enforced$con, "sweeps", ledgr:::ledgr_sweep_storage_parent_row(sweep))
  DBI::dbAppendTable(enforced$con, "sweep_candidates", candidates)
  DBI::dbAppendTable(enforced$con, "sweep_returns", returns)
  first_returns <- DBI::dbGetQuery(
    enforced$con,
    "SELECT candidate_row, pulse_index, period_return FROM sweep_returns WHERE pulse_index = 1 ORDER BY candidate_row"
  )
  testthat::expect_identical(first_returns$pulse_index, c(1L, 1L))
  testthat::expect_true(all(is.na(first_returns$period_return)))
  testthat::expect_error(DBI::dbAppendTable(enforced$con, "sweep_returns", returns[1, , drop = FALSE]))
  try(DBI::dbExecute(enforced$con, "ROLLBACK"), silent = TRUE)
  bad_candidate <- candidates[1, , drop = FALSE]
  bad_candidate$candidate_row <- 99L
  bad_candidate$candidate_id <- "bad-status"
  bad_candidate$status <- "RUNNING"
  testthat::expect_error(DBI::dbAppendTable(enforced$con, "sweep_candidates", bad_candidate))
})

testthat::test_that("validation refuses a missing evidence table or a runs status check without DONE, and DuckDB enforces the catalogue's keys, NOT NULL columns and status checks", {
  ledgr_test_claim("LCL-1529", block = "LTB-1529", rule = "contract-persistence-current-format", kind = "negative")
  connect_current <- function(path = ":memory:") {
    ledgr:::ledgr_store_open(path, mode = "create")
  }
  expect_mutation <- function(sql, message) {
    opened <- connect_current()
    on.exit(DBI::dbDisconnect(opened$con, shutdown = TRUE))
    for (statement in sql) DBI::dbExecute(opened$con, statement)
    error <- testthat::expect_error(ledgr_validate_schema(opened$con))
    testthat::expect_s3_class(error, "simpleError")
    testthat::expect_identical(conditionMessage(error), message)
  }
  expect_mutation(
    "DROP TABLE run_diagnostics",
    "Missing table: run_diagnostics"
  )

  # A runs table whose status check no longer admits DONE is refused the
  # same way.
  runs_check <- connect_current()
  on.exit(DBI::dbDisconnect(runs_check$con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(runs_check$con, "DROP TABLE runs")
  DBI::dbExecute(
    runs_check$con,
    "
    CREATE TABLE runs (
      run_id TEXT NOT NULL PRIMARY KEY,
      created_at_utc TIMESTAMP NOT NULL,
      engine_version TEXT,
      config_json TEXT,
      config_hash TEXT,
      snapshot_id TEXT,
      status TEXT NOT NULL CHECK (status IN ('CREATED','RUNNING','COMPLETED','FAILED')),
      error_msg TEXT,
      label TEXT,
      archived BOOLEAN,
      archived_at_utc TIMESTAMP,
      archive_reason TEXT,
      schema_version INTEGER,
      metric_context_json TEXT,
      metric_context_hash TEXT,
      metric_context_version INTEGER
    )
    "
  )
  testthat::expect_error(
    ledgr_validate_schema(runs_check$con),
    "runs.status must enforce status values",
    fixed = TRUE
  )

  # DuckDB enforces the keys, NOT NULL columns and status checks the
  # catalogue declares, in a disposable store.
  enforced <- connect_current()
  on.exit(DBI::dbDisconnect(enforced$con, shutdown = TRUE), add = TRUE)
  refused <- function(sql, params = NULL, what) {
    testthat::expect_error(DBI::dbExecute(enforced$con, sql, params = params), info = what)
    try(DBI::dbExecute(enforced$con, "ROLLBACK"), silent = TRUE)
  }
  accepted <- function(sql, params = NULL, what) {
    testthat::expect_error(DBI::dbExecute(enforced$con, sql, params = params), NA, info = what)
  }
  insert_run <- "INSERT INTO runs (run_id, created_at_utc, engine_version, config_json, config_hash, status, error_msg) VALUES (?, ?, '0.1.0', '{}', 'config-hash', ?, NULL)"
  at <- as.POSIXct("2020-01-01 00:00:00", tz = "UTC")
  refused(insert_run, list("run-invalid", at, "INVALID"), "runs.status admits only the four statuses")
  for (status in c("CREATED", "RUNNING", "DONE", "FAILED")) {
    accepted(insert_run, list(paste0("run-", tolower(status)), at, status), paste("runs.status admits", status))
  }
  insert_snapshot <- "INSERT INTO snapshots (snapshot_id, status, created_at_utc) VALUES (?, ?, TIMESTAMP '2020-01-01 00:00:00')"
  refused(insert_snapshot, list("snapshot-open", "OPEN"), "snapshots.status admits only the three statuses")
  for (status in c("CREATED", "SEALED", "FAILED")) {
    accepted(insert_snapshot, list(paste0("snapshot-", tolower(status)), status), paste("snapshots.status admits", status))
  }
  refused(insert_snapshot, list("snapshot-created", "CREATED"), "snapshots primary key")
  insert_bar <- "INSERT INTO snapshot_bars (snapshot_id, instrument_id, ts_utc, open, high, low, close, volume) VALUES ('s1', 'AAA', TIMESTAMP '2020-01-01 00:00:00', 1, 1, 1, %s, 1)"
  refused(sprintf(insert_bar, "NULL"), what = "snapshot_bars.close is NOT NULL")
  accepted(sprintf(insert_bar, "1"), what = "a complete snapshot bar")
  refused(sprintf(insert_bar, "1"), what = "snapshot_bars primary key")
  insert_plain_bar <- "INSERT INTO bars (instrument_id, ts_utc, open, high, low, close, volume) VALUES ('ABC', TIMESTAMP '2020-01-01 00:00:00', 1, 1, 1, 1, 100)"
  accepted(insert_plain_bar, what = "a bar")
  refused(insert_plain_bar, what = "bars primary key")
  insert_event <- paste(
    "INSERT INTO ledger_events (event_id, run_id, ts_utc, event_type, instrument_id, side, qty, price, fee,",
    "event_seq, cash_delta, position_delta) VALUES (?, 'run-1', TIMESTAMP '2020-01-02 00:00:00', 'FILL', 'AAA',",
    "'BUY', 1, 100, 0, 1, -100, 1)"
  )
  accepted(insert_event, list("run-1_00000001"), "a ledger event")
  refused(insert_event, list("run-1_00000002"), "ledger_events is unique in (run_id, event_seq)")
})

testthat::test_that("schema creation, repeated, and validation write nothing to the store", {
  ledgr_test_claim("LCL-1516", block = "LTB-0039", rule = "contract-persistence-current-format", kind = "negative")
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  testthat::expect_true(ledgr_create_schema(con))

  validate_calls <- trace_schema_dbi_calls(testthat::expect_true(ledgr_validate_schema(con)))
  create_calls <- trace_schema_dbi_calls(testthat::expect_true(ledgr_create_schema(con)))

  testthat::expect_length(validate_calls$execute, 0L)
  testthat::expect_length(create_calls$execute, 0L)
  testthat::expect_true(ledgr_validate_schema(con))
})

testthat::test_that("a schema catalogue is validated once per session until it changes", {
  ledgr_test_claim("LCL-0130", block = "LTB-0130", rule = "contract-persistence-current-format", kind = "invariant")
  # The cache is per session and per catalogue; start it empty so earlier
  # blocks cannot have validated this catalogue already.
  cache <- ledgr:::.ledgr_schema_validation_cache
  rm(list = ls(cache, all.names = TRUE), envir = cache)
  calls <- 0L
  full_validation <- ledgr:::ledgr_schema_validate_catalogue
  testthat::local_mocked_bindings(
    ledgr_schema_validate_catalogue = function(actual, expected = NULL) {
      calls <<- calls + 1L
      if (is.null(expected)) {
        full_validation(actual)
      } else {
        full_validation(actual, expected)
      }
    },
    .package = "ledgr"
  )
  validations <- function(expr) {
    before <- calls
    force(expr)
    calls - before
  }
  init_and_close <- function(path) {
    con <- ledgr_db_init(path)
    DBI::dbDisconnect(con, shutdown = TRUE)
    invisible(TRUE)
  }
  store_files <- function(path) c(path, paste0(path, ".wal"))

  path <- tempfile(fileext = ".duckdb")
  second <- tempfile(fileext = ".duckdb")
  copy <- tempfile(fileext = ".duckdb")
  view_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(c(
    store_files(path), store_files(second), store_files(copy),
    store_files(view_path)
  ), force = TRUE), add = TRUE)

  # Creating a store and opening it again and again validates once.
  testthat::expect_identical(validations(for (i in 1:4) init_and_close(path)), 1L)

  # A byte-for-byte copy at another path has the same catalogue: no new
  # validation.
  testthat::expect_true(file.copy(path, copy))
  testthat::expect_identical(validations(init_and_close(copy)), 0L)

  # A check constraint weakened on the same columns and keys is validated again
  # and fails.
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = copy)
  DBI::dbExecute(con, "DROP TABLE snapshot_sessions")
  DBI::dbExecute(con, "
    CREATE TABLE snapshot_sessions (
      snapshot_id TEXT NOT NULL,
      venue_id TEXT NOT NULL,
      session_date DATE NOT NULL,
      effective_from TIMESTAMP NOT NULL,
      effective_to TIMESTAMP NOT NULL,
      knowledge_time TIMESTAMP,
      status TEXT NOT NULL CHECK (status IN ('open')),
      session_open TIMESTAMP,
      session_close TIMESTAMP,
      provenance_json TEXT NOT NULL,
      PRIMARY KEY (snapshot_id, venue_id, session_date)
    )
  ")
  DBI::dbDisconnect(con, shutdown = TRUE)
  testthat::expect_identical(validations(testthat::expect_error(init_and_close(copy))), 1L)

  # A second store, and an in-memory store, with the same catalogue are not
  # validated again.
  testthat::expect_identical(validations(init_and_close(second)), 0L)
  testthat::expect_identical(validations({
    memory <- ledgr_db_init(":memory:")
    DBI::dbDisconnect(memory, shutdown = TRUE)
  }), 0L)

  # A new main-schema view changes the columns observed by full validation,
  # so it must also invalidate a previously successful signature.
  testthat::expect_identical(validations(init_and_close(view_path)), 0L)
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = view_path)
  DBI::dbExecute(con, "CREATE VIEW zz_view AS SELECT 1 AS x")
  DBI::dbDisconnect(con, shutdown = TRUE)
  testthat::expect_identical(
    validations(testthat::expect_error(
      init_and_close(view_path),
      "Schema catalogue mismatch: extra column zz_view.x.",
      fixed = TRUE
    )),
    1L
  )

  # A rewritten marker timestamp leaves the catalogue unchanged.
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = second)
  DBI::dbExecute(
    con,
    "UPDATE ledgr_schema_metadata
     SET updated_at_utc = updated_at_utc + INTERVAL 1 SECOND
     WHERE key = 'experiment_store_schema_version'"
  )
  DBI::dbDisconnect(con, shutdown = TRUE)
  testthat::expect_identical(validations(init_and_close(second)), 0L)

  # A store replaced at the same path with the same catalogue is not validated
  # again either.
  unlink(store_files(second), force = TRUE)
  testthat::expect_identical(validations(init_and_close(second)), 0L)

  # A changed catalogue is validated again, and a failing store fails on every
  # call with the same condition class.
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = second)
  DBI::dbExecute(con, "ALTER TABLE run_tags DROP COLUMN created_at_utc")
  DBI::dbDisconnect(con, shutdown = TRUE)
  failure_class <- function() class(tryCatch(init_and_close(second), error = identity))
  first_failure <- NULL
  testthat::expect_identical(validations(first_failure <- failure_class()), 1L)
  testthat::expect_true("error" %in% first_failure)
  testthat::expect_identical(validations(testthat::expect_identical(failure_class(), first_failure)), 1L)

  # A dropped nullable column carries no constraint, so only the column part
  # of the fingerprint sees it; it is validated and fails.
  unconstrained <- tempfile(fileext = ".duckdb")
  on.exit(unlink(store_files(unconstrained), force = TRUE), add = TRUE)
  init_and_close(unconstrained)
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = unconstrained)
  DBI::dbExecute(con, "ALTER TABLE runs DROP COLUMN label")
  DBI::dbDisconnect(con, shutdown = TRUE)
  testthat::expect_identical(validations(testthat::expect_error(init_and_close(unconstrained))), 1L)
})

# Switches the session collation through six locales; review, as the disposition kept it.
# ledgr-test-profile: review
testthat::test_that("the store format is bound by thirty-one scalar constants whose JSON ignores order and collation", {
  ledgr_test_claim("LCL-0257", block = "LTB-0259", rule = "contract-verification-store-and-codebase-gates", kind = "reference")
  expected_types <- c(
    ledgr_availability_execution_timing_rule_version = "integer",
    ledgr_business_objective_schema_version = "integer",
    ledgr_canonical_json_rule_version = "integer",
    ledgr_corporate_action_policy_schema_version = "integer",
    ledgr_cost_schema_version = "integer",
    ledgr_diagnostic_codec_rule_version = "integer",
    ledgr_experiment_store_schema_version = "integer",
    ledgr_fact_schema_version = "integer",
    ledgr_feature_history_rule_version = "integer",
    ledgr_fold_list_schema_version = "character",
    ledgr_fold_schema_version = "character",
    ledgr_history_axis_rule_version = "integer",
    ledgr_history_cutoff_rule_version = "integer",
    ledgr_history_policy_schema_version = "integer",
    ledgr_history_treatment_rule_version = "integer",
    ledgr_identity_rule_version = "integer",
    ledgr_objective_criterion_schema_version = "integer",
    ledgr_pulse_seed_rule_version = "integer",
    ledgr_risk_schema_version = "integer",
    ledgr_saved_sweep_schema_version = "integer",
    ledgr_selection_rule_schema_version = "character",
    ledgr_sizing_evidence_rule_version = "integer",
    ledgr_snapshot_content_hash_rule_version = "integer",
    ledgr_strategy_state_rule_version = "integer",
    ledgr_sweep_filter_schema_version = "integer",
    ledgr_sweep_retention_schema_version = "integer",
    ledgr_timing_schema_version = "integer",
    ledgr_universe_rule_schema_version = "integer",
    ledgr_valuation_policy_schema_version = "integer",
    ledgr_walk_forward_candidate_schema_version = "character",
    ledgr_walk_forward_schema_version = "character"
  )
  bindings <- ledgr:::ledgr_store_format_bindings()
  actual_types <- vapply(bindings, typeof, character(1))
  testthat::expect_identical(actual_types, expected_types)

  insertion_order <- bindings[rev(seq_along(bindings))]
  expected_json <- ledgr:::ledgr_store_format_json(bindings)
  testthat::expect_identical(
    ledgr:::ledgr_store_format_json(insertion_order),
    expected_json
  )
  parsed <- ledgr:::ledgr_json_read_config(expected_json)
  testthat::expect_identical(typeof(parsed[["ledgr_cost_schema_version"]]), "integer")
  testthat::expect_identical(typeof(parsed[["ledgr_fold_schema_version"]]), "character")

  old_locale <- Sys.getlocale("LC_COLLATE")
  on.exit(suppressWarnings(Sys.setlocale("LC_COLLATE", old_locale)), add = TRUE)
  candidates <- c(
    "C", "en_US.UTF-8", "English_United States.1252",
    "English_United States.utf8", "de_AT.UTF-8", "German_Germany.1252"
  )
  locale_rows <- lapply(candidates, function(candidate) {
    active <- suppressWarnings(Sys.setlocale("LC_COLLATE", candidate))
    if (is.na(active) || !nzchar(active)) return(NULL)
    list(
      active = active,
      ordinary = paste(order(c("a", "B")), collapse = ","),
      fingerprint = ledgr:::ledgr_store_format_json(insertion_order)
    )
  })
  locale_rows <- Filter(Negate(is.null), locale_rows)
  ordinary <- vapply(locale_rows, `[[`, character(1), "ordinary")
  fingerprints <- vapply(locale_rows, `[[`, character(1), "fingerprint")
  testthat::expect_gte(length(unique(ordinary)), 2L)
  testthat::expect_identical(length(unique(fingerprints)), 1L)

  changed <- bindings
  changed[["ledgr_cost_schema_version"]] <- 999L
  testthat::expect_identical(
    ledgr:::ledgr_store_differing_constants(changed, bindings),
    "ledgr_cost_schema_version"
  )

  testthat::expect_identical(length(bindings), 31L)
})

testthat::test_that("the store format binds the sizing-evidence rule at version 1", {
  ledgr_test_claim("LCL-1531", block = "LTB-1531", rule = "contract-verification-store-and-codebase-gates", kind = "reference")
  testthat::expect_identical(unname(ledgr:::ledgr_store_format_bindings()[["ledgr_sizing_evidence_rule_version"]]), 1L)
})

testthat::test_that("the store gate refuses every non-current marker state with its cause and leaves the store as it was", {
  ledgr_test_claim("LCL-0258", block = "LTB-0260", rule = "contract-persistence-current-format", kind = "negative")
  connect <- function(path = ":memory:") {
    DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), dbdir = path)
  }
  marker_store <- function(version, fingerprint = NULL) {
    con <- connect()
    DBI::dbExecute(
      con,
      paste0(
        "CREATE TABLE ledgr_schema_metadata(",
        "key VARCHAR PRIMARY KEY, value VARCHAR NOT NULL, ",
        "updated_at_utc TIMESTAMP NOT NULL)"
      )
    )
    if (!is.null(version)) {
      DBI::dbExecute(
        con,
        paste0(
          "INSERT INTO ledgr_schema_metadata VALUES ",
          "('experiment_store_schema_version', ?, CURRENT_TIMESTAMP)"
        ),
        params = list(version)
      )
    }
    if (!is.null(fingerprint)) {
      DBI::dbExecute(
        con,
        paste0(
          "INSERT INTO ledgr_schema_metadata VALUES ",
          "('format_fingerprint', ?, CURRENT_TIMESTAMP)"
        ),
        params = list(fingerprint)
      )
    }
    con
  }
  expect_cause <- function(con, cause, recorded_version = NA_integer_,
                           differing = character()) {
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
    error <- testthat::expect_error(
      ledgr:::ledgr_store_assert_current(con, "relative.duckdb"),
      class = "ledgr_store_rebuild_required"
    )
    testthat::expect_s3_class(error, "ledgr_invalid_store")
    testthat::expect_identical(error$cause, cause)
    testthat::expect_identical(error$recorded_version, recorded_version)
    testthat::expect_identical(error$differing_constants, differing)
    testthat::expect_true(grepl("relative.duckdb", error$path, fixed = TRUE))
    testthat::expect_match(
      conditionMessage(error),
      "rebuild it with this ledgr version",
      fixed = TRUE
    )
  }

  expect_cause(marker_store("119"), "older", 119L)
  expect_cause(marker_store("999"), "newer", 999L)
  expect_cause(marker_store(NULL), "missing_marker")

  temp_only <- connect()
  DBI::dbExecute(
    temp_only,
    paste0(
      "CREATE TEMP TABLE ledgr_schema_metadata(",
      "key VARCHAR, value VARCHAR, updated_at_utc TIMESTAMP)"
    )
  )
  expect_cause(temp_only, "missing_marker")
  expect_cause(marker_store("not-an-integer"), "invalid_marker")
  # Schemas 120 to 125 are older: the stored hydration column, the meaning
  # of corporate-action knowledge provenance, schedule provenance and
  # telemetry, the typed ledger columns and the stored execution_mode
  # columns changed in turn.
  expect_cause(marker_store("120"), "older", 120L)
  expect_cause(marker_store("121"), "older", 121L)
  expect_cause(marker_store("122"), "older", 122L)
  expect_cause(marker_store("123"), "older", 123L)
  expect_cause(marker_store("124"), "older", 124L)
  expect_cause(marker_store("125"), "older", 125L)
  expect_cause(marker_store("126"), "missing_marker", 126L)
  expect_cause(marker_store("126", "not-json"), "invalid_marker", 126L)

  current <- ledgr:::ledgr_store_format_bindings()
  prior_universe_rule <- current
  prior_universe_rule[["ledgr_universe_rule_schema_version"]] <- NULL
  expect_cause(
    marker_store("126", ledgr:::ledgr_store_format_json(prior_universe_rule)),
    "fingerprint_mismatch",
    126L,
    "ledgr_universe_rule_schema_version"
  )
  prior_ordering <- current
  prior_ordering[["ledgr_canonical_json_rule_version"]] <- NULL
  expect_cause(
    marker_store("126", ledgr:::ledgr_store_format_json(prior_ordering)),
    "fingerprint_mismatch",
    126L,
    "ledgr_canonical_json_rule_version"
  )
  prior_sizing <- current
  prior_sizing[["ledgr_sizing_evidence_rule_version"]] <- NULL
  expect_cause(
    marker_store("126", ledgr:::ledgr_store_format_json(prior_sizing)),
    "fingerprint_mismatch",
    126L,
    "ledgr_sizing_evidence_rule_version"
  )
  # A schema-126 store written before the diagnostic codec binding joined the
  # fingerprint is never current.
  prior_codec <- current
  prior_codec[["ledgr_diagnostic_codec_rule_version"]] <- NULL
  expect_cause(
    marker_store("126", ledgr:::ledgr_store_format_json(prior_codec)),
    "fingerprint_mismatch",
    126L,
    "ledgr_diagnostic_codec_rule_version"
  )
  changed <- current
  changed[["ledgr_cost_schema_version"]] <- 999L
  changed[["ledgr_business_objective_schema_version"]] <- 999L
  expect_cause(
    marker_store("126", ledgr:::ledgr_store_format_json(changed)),
    "fingerprint_mismatch",
    126L,
    c(
      "ledgr_business_objective_schema_version",
      "ledgr_cost_schema_version"
    )
  )

  # ledgr_create_schema() on an older or a newer store refuses before any
  # change: no row, marker, column or table is written.
  for (case in list(list(version = 112L, cause = "older"), list(version = 999L, cause = "newer"))) {
    con <- marker_store(as.character(case$version))
    DBI::dbExecute(con, "CREATE TABLE sentinel(value INTEGER)")
    DBI::dbExecute(con, "INSERT INTO sentinel VALUES (7)")
    DBI::dbExecute(
      con,
      "CREATE TABLE snapshots (snapshot_id TEXT PRIMARY KEY, status TEXT NOT NULL, created_at_utc TIMESTAMP NOT NULL,
       sealed_at_utc TIMESTAMP, snapshot_hash TEXT, meta_json TEXT, error_msg TEXT)"
    )
    error <- testthat::expect_error(ledgr_create_schema(con), class = "ledgr_store_rebuild_required")
    testthat::expect_identical(error$cause, case$cause)
    testthat::expect_identical(DBI::dbGetQuery(con, "SELECT value FROM sentinel")$value, 7L)
    testthat::expect_identical(
      DBI::dbGetQuery(con, "SELECT value FROM ledgr_schema_metadata WHERE key = 'experiment_store_schema_version'")$value,
      as.character(case$version)
    )
    testthat::expect_false("hash_rule_version" %in% ledgr_test_store_columns(con, "snapshots"))
    tables <- DBI::dbGetQuery(con, "SELECT table_name FROM information_schema.tables WHERE table_schema = 'main'")$table_name
    testthat::expect_false("snapshot_fact_families" %in% tables)
    DBI::dbDisconnect(con, shutdown = TRUE)
  }

  # An unmarked runs table is refused before its constraints are read, even
  # one whose status check the validator cannot interpret, and its row is
  # left unchanged.
  unmarked <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(unmarked, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(
    unmarked,
    "
    CREATE TABLE runs (
      run_id TEXT NOT NULL PRIMARY KEY,
      created_at_utc TIMESTAMP NOT NULL,
      engine_version TEXT,
      config_json TEXT,
      config_hash TEXT,
      snapshot_id TEXT,
      status TEXT NOT NULL CHECK (length(status) > 0),
      error_msg TEXT,
      label TEXT,
      archived BOOLEAN NOT NULL DEFAULT FALSE,
      archived_at_utc TIMESTAMP,
      archive_reason TEXT,
      execution_mode TEXT,
      schema_version INTEGER NOT NULL DEFAULT 108,
      metric_context_json TEXT,
      metric_context_hash TEXT,
      metric_context_version INTEGER
    )
    "
  )
  DBI::dbExecute(
    unmarked,
    "
    INSERT INTO runs (
      run_id, created_at_utc, engine_version, config_json, config_hash,
      snapshot_id, status, error_msg, label, archived,
      archived_at_utc, archive_reason, execution_mode, schema_version,
      metric_context_json, metric_context_hash, metric_context_version
    )
    VALUES (
      'bad-check', TIMESTAMP '2020-01-01 00:00:00', '0.1.0', '{}',
      'config', NULL, 'DONE', NULL, NULL, FALSE, NULL, NULL,
      NULL, 108, NULL, NULL, NULL
    )
    "
  )
  error <- testthat::expect_error(ledgr_create_schema(unmarked), class = "ledgr_store_rebuild_required")
  testthat::expect_identical(error$cause, "missing_marker")
  row <- DBI::dbGetQuery(unmarked, "SELECT run_id, status FROM runs")
  testthat::expect_identical(row$run_id, "bad-check")
  testthat::expect_identical(row$status, "DONE")

  # The gate reads only the markers; the validator reads the catalogue. A
  # current store that lost a marker is refused by the gate, one with an older
  # marker is refused without repair, and one with current markers but a
  # missing table passes the gate and is refused by the validator.
  con <- connect()
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  ledgr_create_schema(con)
  DBI::dbExecute(con, "DELETE FROM ledgr_schema_metadata WHERE key = 'experiment_store_schema_version'")
  missing <- testthat::expect_error(ledgr_create_schema(con), class = "ledgr_store_rebuild_required")
  testthat::expect_identical(missing$cause, "missing_marker")
  DBI::dbExecute(
    con,
    "INSERT INTO ledgr_schema_metadata (key, value, updated_at_utc)
     VALUES ('experiment_store_schema_version', ?, CURRENT_TIMESTAMP)",
    params = list(as.character(ledgr:::ledgr_experiment_store_schema_version - 1L))
  )
  DBI::dbExecute(con, "DROP TABLE bars")
  older <- testthat::expect_error(ledgr_create_schema(con), class = "ledgr_store_rebuild_required")
  testthat::expect_identical(older$cause, "older")
  testthat::expect_false("bars" %in% DBI::dbGetQuery(
    con, "SELECT table_name FROM information_schema.tables WHERE table_schema = 'main'"
  )$table_name)
  DBI::dbExecute(
    con,
    "UPDATE ledgr_schema_metadata SET value = ? WHERE key = 'experiment_store_schema_version'",
    params = list(as.character(ledgr:::ledgr_experiment_store_schema_version))
  )
  testthat::expect_no_error(ledgr_create_schema(con))
  testthat::expect_error(ledgr_validate_schema(con), "Missing table: bars", fixed = TRUE)
})

# Interrupts creation twice on mocked statements; review, as the disposition kept it.
# ledgr-test-profile: review
testthat::test_that("a store is created only when empty, in one transaction with both markers last", {
  ledgr_test_claim("LCL-0259", block = "LTB-0261", rule = "contract-persistence-current-format", kind = "negative")
  files <- function(path) c(path, paste0(path, ".wal"))
  empty <- tempfile(fileext = ".duckdb")
  on.exit(unlink(files(empty), force = TRUE), add = TRUE)
  testthat::expect_false(file.exists(empty))
  error <- testthat::expect_error(
    ledgr:::ledgr_store_open(empty, mode = "open"),
    class = "ledgr_store_rebuild_required"
  )
  testthat::expect_identical(error$cause, "missing_marker")
  testthat::expect_false(file.exists(empty))

  nonempty <- tempfile(fileext = ".duckdb")
  on.exit(unlink(files(nonempty), force = TRUE), add = TRUE)
  con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), dbdir = nonempty)
  DBI::dbExecute(con, "CREATE TABLE sentinel(value INTEGER)")
  DBI::dbDisconnect(con, shutdown = TRUE)
  error <- testthat::expect_error(
    ledgr:::ledgr_store_open(nonempty, mode = "create"),
    class = "ledgr_store_rebuild_required"
  )
  testthat::expect_identical(error$cause, "missing_marker")

  memory <- ledgr:::ledgr_store_open(":memory:", mode = "create")
  on.exit(DBI::dbDisconnect(memory$con, shutdown = TRUE), add = TRUE)
  testthat::expect_true(ledgr:::ledgr_store_assert_current(memory$con))
  testthat::expect_identical(
    names(ledgr:::ledgr_store_read_markers(memory$con)),
    c("experiment_store_schema_version", "format_fingerprint")
  )

  marker_interrupted <- DBI::dbConnect(
    duckdb::duckdb(shared_home = FALSE), dbdir = ":memory:"
  )
  on.exit(DBI::dbDisconnect(marker_interrupted, shutdown = TRUE), add = TRUE)
  marker_statements <- ledgr:::ledgr_current_schema_statements()
  marker_statement <- grep(
    "CREATE TABLE ledgr_schema_metadata",
    marker_statements,
    fixed = TRUE
  )
  testthat::expect_length(marker_statement, 1L)
  marker_statements[[marker_statement]] <- sub(
    "updated_at_utc TIMESTAMP NOT NULL)",
    paste0(
      "updated_at_utc TIMESTAMP NOT NULL, ",
      "CHECK(\"key\" <> 'format_fingerprint'))"
    ),
    marker_statements[[marker_statement]],
    fixed = TRUE
  )
  testthat::with_mocked_bindings(
    testthat::expect_error(
      ledgr:::ledgr_store_create_current(marker_interrupted),
      class = "duckdb_error"
    ),
    ledgr_current_schema_statements = function() marker_statements,
    .package = "ledgr"
  )
  testthat::expect_identical(
    DBI::dbGetQuery(
      marker_interrupted,
      paste0(
        "SELECT COUNT(*) AS n FROM information_schema.tables ",
        "WHERE table_catalog = current_database() AND table_schema = 'main'"
      )
    )$n[[1L]],
    0
  )
  testthat::expect_identical(
    ledgr:::ledgr_store_read_markers(marker_interrupted),
    character()
  )
  ledgr:::ledgr_store_create_current(marker_interrupted)
  testthat::expect_true(
    ledgr:::ledgr_store_assert_current(marker_interrupted)
  )
  expected <- ledgr:::ledgr_schema_normalized_catalogue(memory$con)
  reference <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), ":memory:")
  on.exit(DBI::dbDisconnect(reference, shutdown = TRUE), add = TRUE)
  ledgr:::ledgr_schema_render_current(reference)
  actual <- ledgr:::ledgr_schema_normalized_catalogue(reference)
  testthat::expect_identical(
    ledgr:::ledgr_schema_catalogue_difference(expected, actual),
    list(
      missing = ledgr:::ledgr_schema_catalogue_rows(expected)[0L, ],
      extra = ledgr:::ledgr_schema_catalogue_rows(actual)[0L, ]
    )
  )

  interrupted <- DBI::dbConnect(
    duckdb::duckdb(shared_home = FALSE), dbdir = ":memory:"
  )
  on.exit(DBI::dbDisconnect(interrupted, shutdown = TRUE), add = TRUE)
  statements <- ledgr:::ledgr_current_schema_statements()
  testthat::with_mocked_bindings(
    testthat::expect_error(ledgr:::ledgr_store_create_current(interrupted)),
    ledgr_current_schema_statements = function() {
      append(statements, "CREATE TABLE broken (", after = 5L)
    },
    .package = "ledgr"
  )
  testthat::expect_identical(
    DBI::dbGetQuery(
      interrupted,
      "SELECT COUNT(*) AS n FROM information_schema.tables WHERE table_schema = 'main'"
    )$n[[1L]],
    0
  )
  ledgr:::ledgr_store_create_current(interrupted)
  testthat::expect_true(ledgr:::ledgr_store_assert_current(interrupted))
})

testthat::test_that("every persistent store route reaches the one gate, and the public run entries refuse an unmarked store without changing it", {
  ledgr_test_claim("LCL-0260", block = "LTB-0262", rule = "contract-verification-store-and-codebase-gates", kind = "negative")
  package_dir <- testthat::test_path("..", "..", "R")
  package_files <- list.files(package_dir, pattern = "[.]R$", full.names = TRUE)
  source_rows <- unlist(lapply(package_files, function(path) {
    lines <- readLines(path, warn = FALSE)
    lines <- lines[!grepl("^\\s*#", lines)]
    paste(basename(path), trimws(lines), sep = ":")
  }))

  low_open <- source_rows[grepl("ledgr_open_duckdb_with_retry", source_rows, fixed = TRUE)]
  testthat::expect_identical(
    sort(sub(":.*$", "", low_open), method = "radix"),
    c("public-api.R", "store-gate.R")
  )
  direct_connect <- source_rows[grepl("DBI::dbConnect", source_rows, fixed = TRUE)]
  testthat::expect_identical(
    sort(sub(":.*$", "", direct_connect), method = "radix"),
    c(
      "csv-utils.R", "db-schema-validate.R",
      "public-api.R", "public-api.R"
    )
  )

  function_source <- function(name) {
    paste(deparse(get(name, envir = asNamespace("ledgr"))), collapse = "\n")
  }
  asserted_entries <- c(
    "ledgr_snapshot_create", "ledgr_snapshot_info", "ledgr_snapshot_list",
    "ledgr_snapshot_seal", "ledgr_state_reconstruct",
    "ledgr_validate_schema", "ledgr_corporate_action_summary",
    "ledgr_valuation_summary"
  )
  for (name in asserted_entries) {
    testthat::expect_match(
      function_source(name),
      "ledgr_store_assert_current",
      fixed = TRUE,
      info = name
    )
  }

  cached_entries <- c(
    "ledgr_snapshot_connection", "ledgr_backtest_open",
    "ledgr_backtest_read_connection", "ledgr_run_store_open"
  )
  for (name in cached_entries) {
    testthat::expect_match(
      function_source(name),
      "ledgr_store_assert_current|ledgr_store_open",
      perl = TRUE,
      info = name
    )
  }

  cached_source <- lapply(cached_entries, function(name) {
    function_source(name)
  })
  names(cached_source) <- cached_entries
  testthat::expect_match(
    cached_source$ledgr_snapshot_connection,
    "DBI::dbIsValid\\(con\\)[\\s\\S]+ledgr_store_assert_current\\(con",
    perl = TRUE
  )
  testthat::expect_match(
    cached_source$ledgr_snapshot_connection,
    "ledgr_held_store[\\s\\S]+ledgr_store_assert_current\\(held",
    perl = TRUE
  )
  testthat::expect_match(
    cached_source$ledgr_backtest_read_connection,
    "DBI::dbIsValid\\(state\\$con\\)[\\s\\S]+ledgr_store_assert_current\\(state\\$con",
    perl = TRUE
  )
  testthat::expect_match(
    cached_source$ledgr_backtest_read_connection,
    "ledgr_held_store[\\s\\S]+ledgr_store_assert_current\\(held_store",
    perl = TRUE
  )
  testthat::expect_match(
    cached_source$ledgr_run_store_open,
    paste0(
      "ledgr_held_store\\(db_path\\)",
      "[\\s\\S]+ledgr_store_assert_current\\(held, db_path\\)"
    ),
    perl = TRUE
  )
  testthat::expect_match(
    cached_source$ledgr_backtest_open,
    paste0(
      "DBI::dbIsValid\\(con\\)",
      "[\\s\\S]+ledgr_store_assert_current\\(con, bt\\$db_path\\)"
    ),
    perl = TRUE
  )

  attach_rows <- source_rows[grepl("ATTACH ", source_rows, fixed = TRUE)]
  testthat::expect_identical(
    sub(":.*$", "", attach_rows),
    "snapshot-source.R"
  )

  attach_source <- function_source("ledgr_prepare_snapshot_source_tables")
  testthat::expect_match(
    attach_source,
    paste0(
      "ATTACH[\\s\\S]+ledgr_store_assert_current\\(",
      "[\\s\\S]+catalog = \"ledgr_snapshot_src\"",
      "[\\s\\S]+CREATE TEMP VIEW"
    ),
    perl = TRUE
  )

  files <- function(path) c(path, paste0(path, ".wal"))
  run_path <- tempfile(fileext = ".duckdb")
  snapshot_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(c(files(run_path), files(snapshot_path)), force = TRUE),
    add = TRUE
  )
  run_con <- ledgr_db_init(run_path)
  on.exit({
    if (DBI::dbIsValid(run_con)) {
      DBI::dbDisconnect(run_con, shutdown = TRUE)
    }
  }, add = TRUE)
  snapshot_con <- ledgr_db_init(snapshot_path)
  DBI::dbExecute(
    snapshot_con,
    paste0(
      "UPDATE ledgr_schema_metadata SET value = '118' ",
      "WHERE key = 'experiment_store_schema_version'"
    )
  )
  DBI::dbDisconnect(snapshot_con, shutdown = TRUE)

  old_snapshot <- testthat::expect_error(
    ledgr:::ledgr_prepare_snapshot_source_tables(
      run_con,
      snapshot_path,
      run_path
    ),
    class = "ledgr_store_rebuild_required"
  )
  testthat::expect_identical(old_snapshot$cause, "older")
  testthat::expect_identical(
    DBI::dbGetQuery(
      run_con,
      paste0(
        "SELECT COUNT(*) AS n FROM duckdb_databases() ",
        "WHERE database_name = 'ledgr_snapshot_src'"
      )
    )$n[[1L]],
    0
  )
  testthat::expect_identical(
    DBI::dbGetQuery(
      run_con,
      "SELECT COUNT(*) AS n FROM duckdb_views() WHERE temporary AND NOT internal"
    )$n[[1L]],
    0
  )

  retired <- c(
    "ledgr_create_schema_legacy", "ledgr_experiment_store_migrate",
    "ledgr_experiment_store_upgrade_", "ledgr_experiment_store_ensure_",
    "ledgr_schema_template", "ledgr_schema_try_triggers"
  )
  package_source <- paste(source_rows, collapse = "\n")
  testthat::expect_false(any(vapply(
    retired, grepl, logical(1), x = package_source, fixed = TRUE
  )))

  # An unmarked store of an earlier layout (snapshot, instrument, bar, run
  # and equity tables, one completed run) is refused at every public entry
  # that reads or writes runs; no entry adds a table or changes the run row.
  legacy_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(files(legacy_path), force = TRUE), add = TRUE)
  opened <- ledgr_test_open_duckdb(legacy_path)
  for (statement in c(
    "CREATE TABLE snapshots (snapshot_id TEXT NOT NULL PRIMARY KEY, status TEXT NOT NULL,
       created_at_utc TIMESTAMP NOT NULL, sealed_at_utc TIMESTAMP, snapshot_hash TEXT, meta_json TEXT)",
    "CREATE TABLE snapshot_instruments (snapshot_id TEXT NOT NULL, instrument_id TEXT NOT NULL, meta_json TEXT,
       PRIMARY KEY (snapshot_id, instrument_id))",
    "CREATE TABLE snapshot_bars (snapshot_id TEXT NOT NULL, instrument_id TEXT NOT NULL, ts_utc TIMESTAMP NOT NULL,
       open DOUBLE NOT NULL, high DOUBLE NOT NULL, low DOUBLE NOT NULL, close DOUBLE NOT NULL, volume DOUBLE,
       PRIMARY KEY (snapshot_id, instrument_id, ts_utc))",
    "INSERT INTO snapshots (snapshot_id, status, created_at_utc, sealed_at_utc, snapshot_hash, meta_json)
       VALUES ('legacy-snapshot', 'SEALED', TIMESTAMP '2020-01-01 00:00:00', TIMESTAMP '2020-01-01 00:00:00',
       'legacy-hash', '{}')",
    "INSERT INTO snapshot_instruments (snapshot_id, instrument_id, meta_json) VALUES ('legacy-snapshot', 'TEST_A', '{}')",
    "CREATE TABLE runs (run_id TEXT NOT NULL PRIMARY KEY, created_at_utc TIMESTAMP NOT NULL, engine_version TEXT,
       config_json TEXT, config_hash TEXT, data_hash TEXT, snapshot_id TEXT, status TEXT NOT NULL, error_msg TEXT)",
    "INSERT INTO runs (run_id, created_at_utc, engine_version, config_json, config_hash, data_hash, snapshot_id,
       status, error_msg) VALUES ('legacy-run', TIMESTAMP '2020-01-01 00:00:00', '0.1.4', '{}', 'config-hash',
       'window-hash', 'legacy-snapshot', 'DONE', NULL)",
    "CREATE TABLE equity_curve (run_id TEXT NOT NULL, ts_utc TIMESTAMP NOT NULL, cash DOUBLE, positions_value DOUBLE,
       equity DOUBLE, realized_pnl DOUBLE, unrealized_pnl DOUBLE)",
    "INSERT INTO equity_curve (run_id, ts_utc, cash, positions_value, equity, realized_pnl, unrealized_pnl)
       VALUES ('legacy-run', TIMESTAMP '2020-01-01 00:00:00', 1000, 0, 1000, 0, 0)"
  )) DBI::dbExecute(opened$con, statement)
  ledgr_test_close_duckdb(opened$con, opened$drv)
  legacy_state <- function() {
    reopened <- ledgr_test_open_duckdb(legacy_path)
    on.exit(ledgr_test_close_duckdb(reopened$con, reopened$drv), add = TRUE)
    list(
      tables = DBI::dbGetQuery(reopened$con, "SELECT table_name FROM information_schema.tables WHERE table_schema = 'main' ORDER BY table_name")$table_name,
      runs = DBI::dbGetQuery(reopened$con, "SELECT * FROM runs ORDER BY run_id")
    )
  }
  before <- legacy_state()
  legacy <- new_ledgr_snapshot(legacy_path, "legacy-snapshot")
  on.exit(ledgr_snapshot_close(legacy), add = TRUE)
  legacy_entries <- list(
    ledgr_run_list = function() ledgr_run_list(legacy),
    ledgr_run_label = function() ledgr_run_label(legacy, "legacy-run", "legacy failed"),
    ledgr_run_archive = function() ledgr_run_archive(legacy, "legacy-run", reason = "cleanup"),
    ledgr_run_tags = function() ledgr_run_tags(legacy),
    ledgr_run_tag = function() ledgr_run_tag(legacy, "legacy-run", "legacy"),
    ledgr_run_compare = function() ledgr_run_compare(legacy, run_ids = "legacy-run"),
    ledgr_run_strategy = function() ledgr_run_strategy(legacy, "legacy-run"),
    ledgr_run_strategy_trusted = function() ledgr_run_strategy(legacy, "legacy-run", trust = TRUE)
  )
  for (entry in names(legacy_entries)) {
    refused <- tryCatch(legacy_entries[[entry]](), error = identity)
    testthat::expect_true(inherits(refused, "ledgr_store_rebuild_required"), info = entry)
    testthat::expect_identical(refused$cause, "missing_marker", info = entry)
  }
  testthat::expect_identical(legacy_state(), before, info = "a refusing entry changed the unmarked store")
  testthat::expect_false(any(c("run_provenance", "run_telemetry", "run_tags") %in% before$tables))
})
