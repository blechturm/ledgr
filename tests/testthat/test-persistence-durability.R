# contracts.md#contract-persistence-durability
# Independent reference: a share bought at 10 and held through a close of 12.

test_that("closed handles stay locators and verified reopen executes no strategy or writes", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "locator")
  on.exit(close(bt), add = TRUE)
  path <- bt$db_path
  close(bt)
  close(bt)
  expect_identical(bt$run_id, "locator")
  expect_identical(bt$db_path, path)
  expect_null(bt$.state$con)
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(100, 100, 102))
  ledgr::ledgr_snapshot_close(snapshot)
  reopened <- ledgr::ledgr_snapshot_open(path, snapshot$snapshot_id, verify = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(reopened), add = TRUE)
  con <- disposable_connection(path)
  before <- DBI::dbGetQuery(con, "SELECT * FROM runs ORDER BY run_id")
  no_work <- function(...) stop("reopen attempted execution or persistence")
  testthat::with_mocked_bindings({
    again <- ledgr::ledgr_run_open(reopened, "locator")
    on.exit(close(again), add = TRUE)
    expect_s3_class(again, "ledgr_backtest")
    expect_identical(again$db_path, path)
    expect_identical(ledgr::ledgr_results(again, "equity")$equity, c(100, 100, 102))
    expect_identical(ledgr::ledgr_results(again, "fills")$qty, 1)
    expect_null(again$.state$con)
    expect_identical(summary(again)$metrics$n_trades, 0L)
  }, ledgr_fold_envelope = no_work, .package = "ledgr")
  expect_identical(DBI::dbGetQuery(con, "SELECT * FROM runs ORDER BY run_id"), before)
  # Eager reads left no cursor lock; another committed run can write now.
  second <- ledgr::ledgr_run(exp, run_id = "second")
  on.exit(close(second), add = TRUE)
  expect_identical(ledgr::ledgr_run_info(reopened, "second")$status, "DONE")
  # The explicit safety-net boundary reports its action and releases the
  # durable handle. Fresh reads establish visibility, not that CHECKPOINT ran.
  ledgr:::ledgr_backtest_open(second)
  registry <- ledgr:::.ledgr_backtest_lifecycle_registry
  previous <- registry$auto_checkpoint_message_emitted
  on.exit(assign("auto_checkpoint_message_emitted", previous, envir = registry), add = TRUE)
  registry$auto_checkpoint_message_emitted <- FALSE
  expect_message(ledgr:::ledgr_backtest_auto_checkpoint_state(second$.state),
    "'second'", fixed = TRUE)
  expect_true(second$.state$auto_checkpointed)
  expect_null(second$.state$con)
  expect_null(second$.state$drv)
  expect_identical(ledgr::ledgr_run_info(reopened, "second")$status, "DONE")
})

test_that("uninterpretable constraint metadata refuses instead of changing durable rows", {
  con <- disposable_connection()
  ledgr:::ledgr_create_schema(con)
  DBI::dbExecute(con, "DROP TABLE runs")
  DBI::dbExecute(con, paste("CREATE TABLE runs(run_id VARCHAR PRIMARY KEY, created_at_utc TIMESTAMP,",
    "engine_version VARCHAR, config_binding VARCHAR, config_hash VARCHAR, config_snapshot_id VARCHAR,",
    "config_snapshot_hash VARCHAR, config_schedule_hash VARCHAR, feature_set_hash VARCHAR, timing_type VARCHAR,",
    "availability_active BOOLEAN, provider_version VARCHAR, execution_timing_version INTEGER, snapshot_id VARCHAR,",
    "snapshot_hash VARCHAR NOT NULL, snapshot_source VARCHAR NOT NULL, snapshot_locator VARCHAR,",
    "status VARCHAR CHECK(length(status) > 0), error_msg VARCHAR, label VARCHAR, archived BOOLEAN,",
    "archived_at_utc TIMESTAMP, archive_reason VARCHAR, schema_version INTEGER, context_binding VARCHAR,",
    "metric_context_hash VARCHAR, metric_context_version INTEGER)"))
  DBI::dbExecute(con, "INSERT INTO runs(run_id, created_at_utc, status, snapshot_id, snapshot_hash, snapshot_source)
    VALUES ('kept', CURRENT_TIMESTAMP, 'DONE', 'id', 'root', 'embedded')")
  before <- DBI::dbReadTable(con, "runs")
  expect_error(ledgr:::ledgr_validate_schema(con), "runs.status", fixed = TRUE)
  expect_identical(DBI::dbReadTable(con, "runs"), before)
})
