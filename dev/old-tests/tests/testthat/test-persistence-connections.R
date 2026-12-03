# Connections: how many store connections a public call opens, that it leaves
# none open, that a held or borrowed connection is reused and not closed, and
# that a fresh connection sees what a run and a metadata write committed
# (contracts.md#contract-persistence-connections, with the metadata
# visibility rule of contracts.md#contract-persistence-durability).
#
# Reference: the expected number of opens per call, counted at
# DBI::dbConnect().
# Invariant: no connection opened by a call is still valid after it; rows
# read back on a new connection equal what was written.
#
# Not tested here: the store gate every connection passes
# (test-persistence-current-format.R); closed handles as locators
# (test-persistence-durability.R).

testthat::test_that("public calls open the store once, plus once per committed run, and leave no connection open", {
  ledgr_test_claim("LCL-0131", block = "LTB-0131", rule = "contract-persistence-connections", kind = "reference",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  # Prime the process-wide schema oracle before counting file-store opens. Its
  # one in-memory DuckDB connection is package setup, not a user store open.
  ledgr:::ledgr_current_schema_catalogue()
  connections <- new.env(parent = emptyenv())
  connections$all <- list()
  real_connect <- DBI::dbConnect
  testthat::local_mocked_bindings(
    dbConnect = function(drv, ...) {
      con <- real_connect(drv, ...)
      connections$all[[length(connections$all) + 1L]] <- con
      con
    },
    .package = "DBI"
  )
  # Opens made by one public call, after checking that no connection opened
  # so far, by this call or an earlier one, is still live.
  opens <- function(expr) {
    before <- length(connections$all)
    force(expr)
    live <- vapply(connections$all, DBI::dbIsValid, logical(1))
    testthat::expect_false(any(live))
    length(connections$all) - before
  }

  bars <- data.frame(
    ts_utc = rep(as.POSIXct(paste(as.Date("2026-02-02") + 0:3, "16:00:00"), tz = "UTC"), each = 2L),
    instrument_id = rep(c("AAA", "BBB"), 4L),
    open = 10, high = 10, low = 10, close = 10, volume = 1000
  )
  path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(c(path, paste0(path, ".wal")), force = TRUE), add = TRUE)
  strategy <- function(ctx, params) ctx$flat()
  grid <- ledgr_grid_named(a = list(strategy = list()), b = list(strategy = list()))

  testthat::expect_identical(opens(
    snapshot <- ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "lifecycle")
  ), 1L)
  testthat::expect_identical(opens(
    exp <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero())
  ), 1L)
  testthat::expect_identical(opens(bt <- ledgr_run(exp, run_id = "lifecycle_run")), 1L)
  testthat::expect_identical(opens(utils::capture.output(summary(bt))), 1L)
  testthat::expect_identical(opens(ledgr_results(bt, "fills")), 1L)
  testthat::expect_identical(opens(close(bt)), 1L)
  testthat::expect_identical(opens(ledgr_snapshot_info(snapshot)), 1L)
  # Sweeps, precompute, the data-first wrapper, walk-forward, promotion and
  # the interactive contexts are counted by LTB-0241 (review).

  # A connection the caller opened stays open and is reused, not reopened.
  held <- ledgr:::get_connection(snapshot)
  testthat::expect_identical(length(connections$all), 8L)
  ledgr_snapshot_info(snapshot)
  ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero())
  testthat::expect_true(DBI::dbIsValid(held))
  testthat::expect_identical(length(connections$all), 8L)
  ledgr_snapshot_close(snapshot)
  testthat::expect_false(DBI::dbIsValid(held))

  # A snapshot that borrowed a call's held connection does not close it.
  release <- ledgr:::ledgr_store_hold(path)
  borrower <- ledgr_snapshot_open(path)
  held_store <- ledgr:::get_connection(borrower)
  ledgr_snapshot_close(borrower)
  testthat::expect_true(DBI::dbIsValid(held_store))
  release()
  testthat::expect_false(DBI::dbIsValid(held_store))
})

# Sweeps, a walk-forward, promotion and interactive contexts on two stores, so review.
# ledgr-test-profile: review
testthat::test_that("composite and interactive calls open the store once per read or commit and leave none open", {
  ledgr_test_claim("LCL-0239", block = "LTB-0241", rule = "contract-persistence-connections", kind = "reference",
                   faults = c("batch_fault", "control_unrelated", "cost_columns_short", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  ledgr:::ledgr_current_schema_catalogue()
  connections <- new.env(parent = emptyenv())
  connections$all <- list()
  real_connect <- DBI::dbConnect
  testthat::local_mocked_bindings(
    dbConnect = function(drv, ...) {
      con <- real_connect(drv, ...)
      connections$all[[length(connections$all) + 1L]] <- con
      con
    },
    .package = "DBI"
  )
  # Opens made by one public call, after checking that no connection opened
  # so far, by this call or an earlier one, is still live.
  opens <- function(expr) {
    before <- length(connections$all)
    force(expr)
    live <- vapply(connections$all, DBI::dbIsValid, logical(1))
    testthat::expect_false(any(live))
    length(connections$all) - before
  }

  bars <- data.frame(
    ts_utc = rep(as.POSIXct(paste(as.Date("2026-02-02") + 0:3, "16:00:00"), tz = "UTC"), each = 2L),
    instrument_id = rep(c("AAA", "BBB"), 4L),
    open = 10, high = 10, low = 10, close = 10, volume = 1000
  )
  path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(c(path, paste0(path, ".wal")), force = TRUE), add = TRUE)
  strategy <- function(ctx, params) ctx$flat()
  grid <- ledgr_grid_named(a = list(strategy = list()), b = list(strategy = list()))

  testthat::expect_identical(opens(
    snapshot <- ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "lifecycle")
  ), 1L)
  testthat::expect_identical(opens(
    exp <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero())
  ), 1L)
  testthat::expect_identical(opens(ledgr_feature_contract_check(snapshot, list(ledgr_ind_returns(1)))), 1L)
  testthat::expect_identical(opens(precomputed <- ledgr_precompute_features(exp, grid)), 1L)
  testthat::expect_identical(opens(ledgr_sweep(exp, grid)), 1L)
  testthat::expect_identical(opens(ledgr_sweep(exp, grid, precomputed_features = precomputed)), 1L)
  # The data-first wrapper prepares and commits through one held store;
  # close() is the second open.
  testthat::expect_identical(opens(close(ledgr_test_run(
    snapshot = snapshot, strategy = strategy, initial_cash = 1000, cost_model = ledgr_cost_zero()
  ))), 2L)

  # Composite calls hold one store connection across preparation, candidate
  # execution and committed runs; readers of what they wrote open once.
  wf_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(c(wf_path, paste0(wf_path, ".wal")), force = TRUE), add = TRUE)
  wf_bars <- data.frame(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:11,
    instrument_id = "AAA",
    open = 100 + 1:12, high = 101 + 1:12, low = 99 + 1:12, close = 100 + 1:12, volume = 1000
  )
  wf_snapshot <- ledgr_snapshot_from_df(wf_bars, db_path = wf_path)
  wf_strategy <- function(ctx, params) {
    targets <- ctx$flat()
    if (ctx$close[["AAA"]] >= params$threshold) targets["AAA"] <- params$qty
    targets
  }
  wf_exp <- ledgr_experiment(
    wf_snapshot, wf_strategy,
    opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero()
  )
  folds <- ledgr:::ledgr_fold_list(
    list(
      ledgr_fold("2020-01-01", "2020-01-04", "2020-01-05", "2020-01-07", fold_seq = 1L),
      ledgr_fold("2020-01-04", "2020-01-07", "2020-01-08", "2020-01-10", fold_seq = 2L)
    ),
    constructor = list(type_id = "explicit")
  )
  testthat::expect_identical(opens(wf <- ledgr_walk_forward(
    wf_exp,
    grid = ledgr_grid_named(trade = list(strategy = list(qty = 1, threshold = 101))),
    folds = folds,
    selection_rule = ledgr_rule_argmax("sharpe_ratio"),
    seed = 101L
  )), 1L)
  testthat::expect_identical(opens(invisible(lapply(wf$test_runs, close))), 2L)
  testthat::expect_identical(opens(ledgr_walk_forward_open(wf_snapshot, wf$session_id)), 1L)
  testthat::expect_identical(opens(ledgr_walk_forward_scores(wf_snapshot, wf$session_id)), 1L)
  testthat::expect_identical(opens(ledgr_walk_forward_folds(wf_snapshot, wf$session_id)), 1L)
  testthat::expect_identical(opens(candidate <- ledgr_candidate(wf, fold_seq = 1L)), 1L)
  testthat::expect_identical(opens(ledgr_candidate(wf, fold_seq = 1L, snapshot = wf_snapshot)), 1L)
  testthat::expect_identical(opens(
    promoted <- ledgr_promote(wf_exp, candidate, run_id = "lifecycle_promoted")
  ), 1L)
  testthat::expect_identical(opens(close(promoted)), 1L)

  # Interactive contexts read what they need when built and keep no connection.
  testthat::expect_identical(opens(
    pulse <- ledgr_pulse_snapshot(wf_snapshot, "AAA", "2020-01-05T00:00:00Z")
  ), 1L)
  testthat::expect_identical(opens(close(pulse)), 0L)
  testthat::expect_identical(opens(
    dev <- ledgr_indicator_dev(wf_snapshot, "AAA", "2020-01-06T00:00:00Z", lookback = 3)
  ), 1L)
  testthat::expect_identical(opens(dev$test_dates(
    function(window) mean(window$close),
    c("2020-01-05T00:00:00Z", "2020-01-06T00:00:00Z")
  )), 1L)
  testthat::expect_identical(opens(close(dev)), 0L)
  ledgr_snapshot_close(wf_snapshot)
  ledgr_snapshot_close(snapshot)
})

# Two durable runs on a user-held store, so review (the fast-lane budget).
# ledgr-test-profile: review
testthat::test_that("ledgr opens a store the user holds open with their own DuckDB connection", {
  ledgr_test_claim("LCL-0132", block = "LTB-0132", rule = "contract-persistence-connections", kind = "invariant",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  bars <- data.frame(
    ts_utc = rep(as.POSIXct(paste(as.Date("2026-02-02") + 0:3, "16:00:00"), tz = "UTC"), each = 2L),
    instrument_id = rep(c("AAA", "BBB"), 4L),
    open = 10, high = 10, low = 10, close = 10, volume = 1000
  )
  path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(c(path, paste0(path, ".wal")), force = TRUE), add = TRUE)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = path, snapshot_id = "user_held")
  ledgr_snapshot_close(snapshot)

  # A connection whose instance settings differ from ledgr's. DuckDB's own
  # defaults differ from them on some platforms only, so the block sets its own
  # storage directories, under the session's temporary directory.
  drv <- duckdb::duckdb(config = list(
    extension_directory = file.path(tempdir(), "ledgr-user-extensions"),
    secret_directory = file.path(tempdir(), "ledgr-user-secrets")
  ))
  con <- DBI::dbConnect(drv, dbdir = path)
  on.exit(duckdb::duckdb_shutdown(drv), add = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)

  exp <- ledgr_experiment(
    snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, run_id = "user_held_run")
  testthat::expect_identical(nrow(ledgr_results(bt, "equity")), 4L)
  close(bt)
  testthat::expect_true(DBI::dbIsValid(con))
  testthat::expect_identical(
    DBI::dbGetQuery(con, "SELECT run_id FROM runs")$run_id,
    "user_held_run"
  )
  # Closing the joined connections left the user's database registered:
  # ledgr joins it again.
  bt_again <- ledgr_run(exp, run_id = "user_held_again")
  close(bt_again)
  testthat::expect_identical(
    sort(DBI::dbGetQuery(con, "SELECT run_id FROM runs")$run_id),
    c("user_held_again", "user_held_run")
  )

  # Only DuckDB's own settings-mismatch error is joined, and joining does not
  # hide DuckDB's messages.
  refused <- tryCatch(
    DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), dbdir = path),
    error = identity
  )
  testthat::expect_s3_class(refused, "error")
  # The join builds its driver from `dbdir` alone; `dbConnect()` also calls
  # `duckdb()` internally, positionally, outside the join's control.
  real_duckdb <- duckdb::duckdb
  testthat::local_mocked_bindings(
    duckdb = function(...) {
      if (identical(...names(), "dbdir")) message("duckdb driver message")
      real_duckdb(...)
    },
    .package = "duckdb"
  )
  testthat::expect_message(
    joined <- ledgr:::ledgr_join_open_duckdb(path, refused),
    "duckdb driver message"
  )
  testthat::expect_true(DBI::dbIsValid(joined$con))
  testthat::expect_null(joined$drv)
  DBI::dbDisconnect(joined$con, shutdown = TRUE)
  testthat::expect_true(DBI::dbIsValid(con))
  unrelated <- tempfile(fileext = ".duckdb")
  testthat::expect_null(ledgr:::ledgr_join_open_duckdb(
    unrelated,
    simpleError("unrelated object which already exists")
  ))
  read_only <- simpleError(paste(
    "`read_only`, `config$extension_directory` can't be applied to the database",
    "instance for `x`, which already exists. These settings take effect only",
    "when the instance is created."
  ))
  testthat::expect_null(ledgr:::ledgr_join_open_duckdb(unrelated, read_only))
  not_a_refusal <- simpleError("`config$extension_directory` is not writable.")
  testthat::expect_null(ledgr:::ledgr_join_open_duckdb(unrelated, not_a_refusal))
  testthat::expect_false(file.exists(unrelated))
})

# A durable run and four metadata writes read back on a new connection; heavy protocol, as the disposition kept it.
# ledgr-test-profile: heavy_protocol
testthat::test_that("a completed run, its ledger and equity rows and its label, archive and tags are visible from a fresh connection", {
  ledgr_test_claim("LCL-1517", block = "LTB-1517", rule = "contract-persistence-connections", kind = "invariant",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  snapshot <- ledgr_snapshot_from_df(ledgr_test_compact_bars(), db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["TEST_A"] <- 1
    targets
  }
  exp <- ledgr_experiment(
    snapshot = snapshot,
    strategy = strategy,
    opening = ledgr_opening(cash = 10000),
    universe = c("TEST_A", "TEST_B"),
    cost_model = ledgr_cost_zero()
  )

  bt <- ledgr_run(exp, params = list(), run_id = "fresh-run")
  on.exit(close(bt), add = TRUE)
  ledgr_run_label(snapshot, "fresh-run", "baseline")
  ledgr_run_archive(snapshot, "fresh-run", reason = "fresh read")
  ledgr_run_tag(snapshot, "fresh-run", c("demo", "release-gate"))
  ledgr_run_untag(snapshot, "fresh-run", "demo")

  opened <- ledgr_test_open_duckdb(db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)

  run_row <- DBI::dbGetQuery(
    opened$con,
    "SELECT status, config_json, config_hash, snapshot_id, error_msg, label, archived, archive_reason
     FROM runs WHERE run_id = 'fresh-run'"
  )
  ledger_n <- DBI::dbGetQuery(
    opened$con,
    "SELECT COUNT(*) AS n FROM ledger_events WHERE run_id = 'fresh-run'"
  )$n[[1]]
  equity_n <- DBI::dbGetQuery(
    opened$con,
    "SELECT COUNT(*) AS n FROM equity_curve WHERE run_id = 'fresh-run'"
  )$n[[1]]
  tags <- DBI::dbGetQuery(opened$con, "SELECT tag FROM run_tags WHERE run_id = 'fresh-run' ORDER BY tag")

  testthat::expect_identical(nrow(run_row), 1L)
  testthat::expect_identical(run_row$status[[1]], "DONE")
  testthat::expect_true(nzchar(run_row$config_json[[1]]))
  testthat::expect_true(nzchar(run_row$config_hash[[1]]))
  testthat::expect_identical(run_row$snapshot_id[[1]], snapshot$snapshot_id)
  testthat::expect_true(is.na(run_row$error_msg[[1]]))
  testthat::expect_gt(ledger_n, 0)
  testthat::expect_gt(equity_n, 0)
  testthat::expect_identical(run_row$label[[1]], "baseline")
  testthat::expect_true(isTRUE(run_row$archived[[1]]))
  testthat::expect_identical(run_row$archive_reason[[1]], "fresh read")
  testthat::expect_identical(tags$tag, "release-gate")
})
