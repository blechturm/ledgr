# contracts.md#contract-persistence-connections
# contracts.md#contract-persistence-durability (fresh metadata visibility)
# Independent reference: one share at 10, cash 100, zero fees.

# The compression methods DuckDB reports as disabled, as sorted lower-case tokens.
disabled_compression <- function(con) {
  value <- DBI::dbGetQuery(con, "SELECT current_setting('disabled_compression_methods') AS v")$v
  sort(tolower(trimws(strsplit(value, ",", fixed = TRUE)[[1L]])))
}

test_that("owned drivers keep secret storage inside the current R session when supported", {
  opened <- ledgr:::ledgr_store_open(tempfile(fileext = ".duckdb"), mode = "create")
  on.exit(DBI::dbDisconnect(opened$con, shutdown = TRUE), add = TRUE)
  expect_true(DBI::dbIsValid(opened$con))
  if ("shared_home" %in% names(formals(duckdb::duckdb))) {
    settings <- DBI::dbGetQuery(opened$con, "SELECT value FROM duckdb_settings() WHERE name = 'secret_directory'")
    expect_identical(nrow(settings), 1L)
    directory <- gsub("/+", "/", chartr("\\", "/", settings$value))
    session <- gsub("/+", "/", chartr("\\", "/", tempdir()))
    expect_true(startsWith(directory, paste0(session, "/")))
  }
  expect_identical(disabled_compression(opened$con), "roaring")
})

test_that("composite sweep promotion precompute walk-forward and development reads release their store connections", {
  snapshot <- availability_snapshot(list(AAA = as.numeric(10:18)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    features = list(ledgr::ledgr_ind_sma(2)), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  grid <- ledgr::ledgr_grid_named(one = list(strategy = list()))
  sweep <- ledgr::ledgr_sweep(exp, grid)
  payload <- ledgr::ledgr_precompute_features(exp, grid)
  promoted <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(sweep, 1L), run_id = "released-promotion")
  on.exit(close(promoted), add = TRUE)
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-09", train_window = "3 days", test_window = "3 days")
  wf <- ledgr::ledgr_walk_forward(exp, grid, folds, ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(lapply(wf$test_runs, close), add = TRUE)
  reopened <- ledgr::ledgr_walk_forward_open(snapshot, wf$session_id)
  ledgr::ledgr_walk_forward_folds(snapshot, wf$session_id)
  ledgr::ledgr_walk_forward_scores(snapshot, wf$session_id)
  pulse <- ledgr::ledgr_pulse_snapshot(exp, ts_utc = as.Date("2020-01-03"))
  dev <- ledgr::ledgr_indicator_dev(snapshot, "AAA", "2020-01-03T16:00:00Z", lookback = 2L)
  # Keep the returned objects alive: eager reads may not need user cleanup.
  expect_s3_class(payload, "ledgr_precomputed_features")
  expect_s3_class(reopened, "ledgr_walk_forward_results")
  expect_s3_class(pulse, "ledgr_pulse_context")
  expect_s3_class(dev, "ledgr_indicator_dev")
  script <- tempfile(fileext = ".R")
  on.exit(unlink(script), add = TRUE)
  writeLines(c(sprintf(".libPaths(%s)", paste(deparse(.libPaths()), collapse = "")),
    sprintf("con <- DBI::dbConnect(duckdb::duckdb(), dbdir = %s)", deparse(snapshot$db_path)),
    "DBI::dbExecute(con, \"UPDATE runs SET label = 'fresh writer' WHERE run_id = 'released-promotion'\")",
    "DBI::dbDisconnect(con, shutdown = TRUE)", "cat('WRITER_OK\\n')"), script)
  rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
  expect_true("WRITER_OK" %in% suppressWarnings(system2(rscript, c("--vanilla", shQuote(script)),
    stdout = TRUE, stderr = TRUE)))
  expect_identical(ledgr::ledgr_run_info(snapshot, "released-promotion")$label, "fresh writer")
})

test_that("dependency connection errors reach the caller with their original class and message", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  failure <- structure(list(message = "driver connection failed", call = NULL),
    class = c("driver_connection_error", "error", "condition"))
  testthat::with_mocked_bindings({
    expect_error(ledgr::ledgr_snapshot_info(snapshot), "driver connection failed", fixed = TRUE,
      class = "driver_connection_error")
  }, dbConnect = function(...) stop(failure), .package = "DBI")
})

test_that("completed economics and metadata are durable before the handle is closed", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 10))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) c(AAA = 1)
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "durable")
  on.exit(close(bt), add = TRUE)
  # Every call opens a fresh connection, before any explicit close(bt).
  read <- function(sql) {
    con <- disposable_connection(snapshot$db_path)
    DBI::dbGetQuery(con, sql)
  }
  expect_identical(read("SELECT status FROM runs")$status, "DONE")
  events <- read("SELECT qty, price, cash_delta, position_delta FROM ledger_events WHERE event_type = 'FILL'")
  expect_identical(events$qty, 1)
  expect_identical(events$price, 10)
  expect_identical(events$cash_delta, -10)
  expect_identical(events$position_delta, 1)
  equity <- read("SELECT cash, positions_value, equity FROM equity_curve ORDER BY ts_utc")
  expect_identical(equity$cash, c(100, 90, 90))
  expect_identical(equity$positions_value, c(0, 10, 10))
  expect_identical(equity$equity, rep(100, 3))

  ledgr::ledgr_run_label(snapshot, "durable", "baseline")
  expect_identical(read("SELECT label FROM runs")$label, "baseline")
  ledgr::ledgr_run_archive(snapshot, "durable", reason = "kept evidence")
  expect_identical(read("SELECT archived, archive_reason FROM runs"),
    data.frame(archived = TRUE, archive_reason = "kept evidence"))
  ledgr::ledgr_run_tag(snapshot, "durable", c(" demo ", "baseline", "demo"))
  expect_identical(read("SELECT tag FROM run_tags ORDER BY tag")$tag, c("baseline", "demo"))
  ledgr::ledgr_run_untag(snapshot, "durable", "demo")
  expect_identical(read("SELECT tag FROM run_tags")$tag, "baseline")
})

test_that("ledgr joins a caller's DuckDB instance and leaves its connection usable", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 10))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  drv <- duckdb::duckdb(config = list(extension_directory = tempfile(), secret_directory = tempfile()))
  con <- DBI::dbConnect(drv, snapshot$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(con, "SET disabled_compression_methods = 'rle'")
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "joined")
  on.exit(close(bt), add = TRUE)
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, rep(100, 3))
  close(bt)
  ledgr::ledgr_snapshot_close(snapshot)
  expect_true(DBI::dbIsValid(con))
  expect_identical(DBI::dbGetQuery(con, "SELECT run_id FROM runs")$run_id, "joined")
  expect_identical(disabled_compression(con), c("rle", "roaring"))
})

# The three settings as a connection sees them: order, null order, collation.
settings_seen <- function(con) {
  unlist(DBI::dbGetQuery(con, paste("SELECT current_setting('default_order') AS default_order,",
    "current_setting('default_null_order') AS default_null_order,",
    "current_setting('default_collation') AS default_collation")))
}

# What other code on the same instance can do: every later statement on the
# instance sorts descending, nulls first, and compares text without case.
set_instance <- function(con) {
  DBI::dbExecute(con, "SET GLOBAL default_order = 'DESC'")
  DBI::dbExecute(con, "SET GLOBAL default_null_order = 'NULLS_FIRST'")
  DBI::dbExecute(con, "SET GLOBAL default_collation = 'nocase'")
}

# Cut 70 LDG-3459 (investigation B). A setting made by other code on the same
# DuckDB instance reached ledgr's own connections: lists came back reversed
# and IDs that differ only in case were treated as one.
test_that("connections ledgr opens are pinned for their session and a peer keeps its own settings", {
  bars <- constant_bars(list(alpha = c(10, 11, 12), Alpha = c(20, 21, 22)))
  build <- function(path) {
    snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "b_second")
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(alpha = 1, Alpha = 2),
      opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, run_id = "pinned")
    on.exit(close(bt), add = TRUE)
    list(root = ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash, equity = ledgr::ledgr_results(bt, "equity")$equity,
         fills = as.data.frame(ledgr::ledgr_results(bt, "fills")[c("instrument_id", "qty", "price")]))
  }
  clean <- build(tempfile(fileext = ".duckdb"))

  path <- tempfile(fileext = ".duckdb")
  peer <- disposable_connection(path)
  set_instance(peer)
  shared <- build(path)
  expect_identical(shared, clean)
  # Independent arithmetic: 1 share bought at 11 and 2 at 21, marked at 12 and 22.
  expect_identical(clean$equity, c(100, 100, 103))

  opened <- ledgr:::ledgr_store_open(path, mode = "open")
  on.exit(ledgr:::ledgr_run_store_close(opened), add = TRUE)
  expect_identical(settings_seen(opened$con), c(default_order = "ASC", default_null_order = "NULLS_LAST", default_collation = ""))
  expect_identical(settings_seen(peer), c(default_order = "DESC", default_null_order = "NULLS_FIRST", default_collation = "nocase"))
  # A path makes ledgr open its own connection: the list is in creation order.
  ledgr::ledgr_snapshot_create(opened$con, "a_first")
  DBI::dbExecute(opened$con, "UPDATE snapshots SET created_at_utc = TIMESTAMP '2000-01-01 00:00:00' WHERE snapshot_id = 'a_first'")
  expect_identical(ledgr::ledgr_snapshot_list(path)$snapshot_id, c("a_first", "b_second"))
})

# Cut 70 LDG-3459. A connection the caller supplies cannot be pinned without
# changing the caller's session, so a refused value stops the call instead.
test_that("a supplied connection with another order, null order or collation is refused with the setting and its value", {
  path <- tempfile(fileext = ".duckdb")
  con <- ledgr::ledgr_db_init(path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  ledgr::ledgr_snapshot_create(con, "kept")
  refused <- list(c("default_order", "DESC"), c("default_null_order", "NULLS_FIRST"),
    c("default_null_order", "NULLS_LAST_ON_ASC_FIRST_ON_DESC"), c("default_collation", "nocase"),
    c("default_collation", "binary"))
  for (case in refused) {
    DBI::dbExecute(con, sprintf("SET %s = '%s'", case[[1L]], case[[2L]]))
    for (call in list(function() ledgr::ledgr_snapshot_list(con), function() ledgr::ledgr_validate_schema(con),
                      function() ledgr::ledgr_snapshot_info(con, "kept"), function() ledgr::ledgr_snapshot_seal(con, "kept"),
                      function() ledgr::ledgr_snapshot_create(con, "refused"),
                      # An argument refusal that runs after the gate follows the settings refusal.
                      function() ledgr::ledgr_snapshot_list(con, status = "no such status"))) {
      e <- expect_error(call(), class = "ledgr_duckdb_setting_unsupported")
      expect_s3_class(e, "ledgr_invalid_con")
      expect_identical(c(e$setting, e$value), case)
    }
    DBI::dbExecute(con, paste("RESET", case[[1L]]))
  }
  # Nothing was written by the refused calls.
  expect_identical(ledgr::ledgr_snapshot_list(con)[c("snapshot_id", "status")],
    tibble::tibble(snapshot_id = "kept", status = "CREATED"))
  # The other spellings of the accepted values pass.
  for (accepted in c("default_order = 'ASCENDING'", "default_order = 'asc'", "default_null_order = 'nulls_last'")) {
    DBI::dbExecute(con, paste("SET", accepted))
    expect_true(ledgr::ledgr_validate_schema(con))
  }
  # A format refusal comes first: an unmarked store says to rebuild, not to reset.
  other <- disposable_connection(tempfile(fileext = ".duckdb"))
  DBI::dbExecute(other, "CREATE TABLE unrelated (x INTEGER)")
  DBI::dbExecute(other, "SET default_order = 'DESC'")
  expect_error(ledgr::ledgr_snapshot_list(other), class = "ledgr_store_rebuild_required")
})

# Cut 70 LDG-3459. The gate runs before a lazy argument is evaluated, so a
# setting that evaluation leaves changed decided the rows returned or sealed.
test_that("a setting left changed during a call is refused before the return or the commit and never marks a snapshot FAILED", {
  built <- direct_snapshot(instrument_rows("AAA"), constant_bars(list(AAA = c(10, 11))), seal = FALSE)
  con <- ledgr::ledgr_db_init(built$path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  setting <- "ledgr_duckdb_setting_unsupported"
  # Evaluating the argument changes the instance and leaves it changed.
  leaving <- function(value) {
    DBI::dbExecute(con, "SET default_order = 'DESC'")
    value
  }
  status_of <- function() {
    DBI::dbExecute(con, "RESET default_order")
    ledgr::ledgr_snapshot_info(con, "direct")$status
  }
  expect_error(ledgr::ledgr_snapshot_list(con, status = leaving(NULL)), class = setting)
  expect_identical(status_of(), "CREATED")
  # An empty list is a result too: no snapshot here is FAILED.
  expect_error(ledgr::ledgr_snapshot_list(con, status = leaving("FAILED")), class = setting)
  expect_identical(status_of(), "CREATED")
  expect_error(ledgr::ledgr_snapshot_info(con, leaving("direct")), class = setting)
  expect_identical(status_of(), "CREATED")
  testthat::with_mocked_bindings(
    expect_error(ledgr::ledgr_validate_schema(con), class = setting),
    ledgr_schema_validate_catalogue = function(actual) leaving(TRUE), .package = "ledgr"
  )
  expect_identical(status_of(), "CREATED")

  # Seal, not yet sealed: refused, and the snapshot stays CREATED.
  expect_error(ledgr::ledgr_snapshot_seal(con, leaving("direct")), class = setting)
  expect_identical(status_of(), "CREATED")
  # The setting changes inside seal's own transaction, at the hash boundary,
  # after every gate has passed: refused before the commit.
  hash <- ledgr:::ledgr_snapshot_hash
  testthat::with_mocked_bindings(
    expect_error(ledgr::ledgr_snapshot_seal(con, "direct"), class = setting),
    ledgr_snapshot_hash = function(con, snapshot_id) leaving(hash(con, snapshot_id)), .package = "ledgr"
  )
  expect_identical(status_of(), "CREATED")
  # The same, and the hash then fails: no FAILED marker, and the settings
  # refusal carries the seal error.
  testthat::with_mocked_bindings({
    e <- expect_error(ledgr::ledgr_snapshot_seal(con, "direct"), class = setting)
    expect_s3_class(e$parent, "LEDGR_SNAPSHOT_SEAL_FAILED")
    expect_match(conditionMessage(e$parent), "hash engine stopped", fixed = TRUE)
  }, ledgr_snapshot_hash = function(con, snapshot_id) leaving(stop("hash engine stopped")), .package = "ledgr")
  expect_identical(status_of(), "CREATED")

  # Sealed under admitted settings; then the already-sealed return is refused too.
  root <- ledgr::ledgr_snapshot_seal(con, "direct")
  expect_error(ledgr::ledgr_snapshot_seal(con, leaving("direct")), class = setting)
  DBI::dbExecute(con, "RESET default_order")
  expect_identical(ledgr::ledgr_snapshot_seal(con, "direct"), root)

  # A seal that fails under admitted settings still marks the snapshot FAILED.
  genuine <- direct_snapshot(instrument_rows("AAA"), constant_bars(list(AAA = c(10, 11))), seal = FALSE)
  other <- ledgr::ledgr_db_init(genuine$path)
  on.exit(DBI::dbDisconnect(other, shutdown = TRUE), add = TRUE)
  testthat::with_mocked_bindings(
    expect_error(ledgr::ledgr_snapshot_seal(other, "direct"), class = "LEDGR_SNAPSHOT_SEAL_FAILED"),
    ledgr_snapshot_hash = function(con, snapshot_id) stop("hash engine stopped"), .package = "ledgr"
  )
  expect_identical(ledgr::ledgr_snapshot_info(other, "direct")$status, "FAILED")
})

# Cut 70 LDG-3459. ledgr_db_init() hands its connection to the caller: it
# must not carry ledgr's pin, and releasing the pin must not touch the peer.
test_that("ledgr_db_init creates under its pin and returns a connection that follows the instance", {
  path <- tempfile(fileext = ".duckdb")
  peer <- disposable_connection(path)
  set_instance(peer)
  before <- settings_seen(peer)
  con <- ledgr::ledgr_db_init(path)
  on.exit(DBI::dbDisconnect(con), add = TRUE)
  expect_identical(settings_seen(peer), before)
  expect_identical(settings_seen(con), before)
  # The returned connection is a supplied connection from now on.
  expect_error(ledgr::ledgr_validate_schema(con), class = "ledgr_duckdb_setting_unsupported")
  # It follows a later instance setting, and the reset of a refused value.
  for (name in names(before)) DBI::dbExecute(peer, paste("RESET GLOBAL", name))
  expect_true(ledgr::ledgr_validate_schema(con))
  DBI::dbExecute(peer, "SET GLOBAL default_collation = 'nocase'")
  expect_identical(settings_seen(con)[["default_collation"]], "nocase")
})

test_that("closing a borrower releases no resource owned by a held store", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  release <- ledgr:::ledgr_store_hold(snapshot$db_path)
  on.exit(release(), add = TRUE)
  borrower <- ledgr::ledgr_snapshot_open(snapshot$db_path)
  con <- ledgr:::get_connection(borrower)
  ledgr::ledgr_snapshot_close(borrower)
  expect_true(DBI::dbIsValid(con))
  release()
  expect_false(DBI::dbIsValid(con))
})
