# contracts.md#contract-execution-window-start
# Independent reference: one share bought at 50 and marked at 60 earns 10.

# LDG-3329: sharing the header read must not change the order of refusals.
test_that("feature metadata preserves missing, unsealed, root and date refusal order", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  read_meta <- ledgr:::ledgr_precompute_snapshot_meta
  expect_identical(read_meta(snapshot), list(snapshot_hash = ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash,
    start = "2020-01-01T00:00:00Z", end = "2020-01-03T00:00:00Z"))
  expect_error(read_meta(NULL), "`snapshot` must be a ledgr_snapshot.",
    fixed = TRUE, class = "ledgr_invalid_args")
  missing <- snapshot
  missing$snapshot_id <- "absent"
  expect_error(read_meta(missing), "Snapshot not found: absent",
    fixed = TRUE, class = "LEDGR_SNAPSHOT_NOT_FOUND")
  missing$snapshot_id <- ""
  expect_error(read_meta(missing), "`snapshot_id` must be a non-empty character scalar.",
    fixed = TRUE, class = "ledgr_invalid_args")

  con <- ledgr:::get_connection(snapshot)
  hash <- ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash
  update <- function(status, root, metadata) {
    DBI::dbExecute(con, "UPDATE snapshots SET status = ?, snapshot_hash = ?, start_date = TRY_CAST(? AS TIMESTAMP) WHERE snapshot_id = ?",
      params = list(status, root, metadata, snapshot$snapshot_id))
  }
  update("CREATED", NA_character_, "{")
  feature <- list(ledgr::ledgr_ind_sma(2L))
  expect_error(ledgr::ledgr_feature_contract_check(snapshot, feature), "current status is CREATED.",
    fixed = TRUE, class = "ledgr_snapshot_not_sealed")
  expect_error(read_meta(snapshot), "current status is CREATED.", fixed = TRUE, class = "ledgr_snapshot_not_sealed")
  update("SEALED", NA_character_, "{")
  expect_error(read_meta(snapshot), "`snapshot` must have a stored snapshot_hash.",
    fixed = TRUE, class = "ledgr_invalid_snapshot")
  update("SEALED", hash, "{")
  expect_error(read_meta(snapshot), "`snapshot` must provide start/end metadata.",
    fixed = TRUE, class = "ledgr_invalid_snapshot")
  update("SEALED", hash, NA_character_)
  expect_error(read_meta(snapshot), "`snapshot` must provide start/end metadata.",
    fixed = TRUE, class = "ledgr_invalid_snapshot")
  DBI::dbExecute(con, "UPDATE ledgr_schema_metadata SET value = '127' WHERE key = 'experiment_store_schema_version'")
  err <- expect_error(read_meta(snapshot), class = "ledgr_store_rebuild_required")
  expect_identical(err$cause, "older")
  # For a direct public info call, the stale store wins even with a bad ID.
  err <- expect_error(ledgr::ledgr_snapshot_info(con, ""), class = "ledgr_store_rebuild_required")
  expect_identical(err$cause, "older")
})

test_that("dated openings bound scoring in runs, sweeps, promotion and windows", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 20, 30, 40, 50, 60))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  buy <- function(ctx, params) c(AAA = 1)
  exp <- ledgr::ledgr_experiment(snapshot, buy, opening = ledgr::ledgr_opening(1000, date = "2020-01-04"),
    cost_model = ledgr::ledgr_cost_zero())
  run <- ledgr::ledgr_run(exp, run_id = "dated")
  on.exit(close(run), add = TRUE)
  equity <- ledgr::ledgr_results(run, "equity")
  expect_identical(equity$equity, c(1000, 1000, 1010))
  expect_identical(equity$ts_utc, as.POSIXct("2020-01-04", tz = "UTC") + 86400 * 0:2)
  expect_identical(ledgr::ledgr_results(run, "fills")$price, 50)
  grid <- ledgr::ledgr_grid_named(one = list(strategy = list()))
  sweep <- ledgr::ledgr_sweep(exp, grid)
  expect_identical(sweep$final_equity, 1010)
  expect_identical(attr(sweep, "scoring_range"),
    list(start = "2020-01-04T00:00:00Z", end = "2020-01-06T00:00:00Z"))
  ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = "dated")
  reopened <- ledgr::ledgr_sweep_open(snapshot, "dated")
  promoted <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(reopened, "one"), run_id = "dated-promoted")
  on.exit(close(promoted), add = TRUE)
  expect_identical(ledgr::ledgr_results(promoted, "equity")$equity, c(1000, 1000, 1010))
  undated <- ledgr::ledgr_experiment(snapshot, buy, opening = ledgr::ledgr_opening(1000),
    cost_model = ledgr::ledgr_cost_zero())
  window <- ledgr:::ledgr_experiment_window(undated, "2020-01-04", "2020-01-06")
  expect_identical(ledgr:::ledgr_sweep_window(undated, grid, window)$final_equity, 1010)
})

# LDG-3320: without retained returns the old reader silently lost the range.
test_that("a saved sweep with default retention preserves its scoring range on reopening", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 20, 30, 40, 50, 60))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  buy <- function(ctx, params) c(AAA = 1)
  exp <- ledgr::ledgr_experiment(snapshot, buy, opening = ledgr::ledgr_opening(1000, date = "2020-01-04"),
    cost_model = ledgr::ledgr_cost_zero())
  grid <- ledgr::ledgr_grid_named(one = list(strategy = list()))
  sweep <- ledgr::ledgr_sweep(exp, grid)
  ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = "dated")
  reopened <- ledgr::ledgr_sweep_open(snapshot, "dated")
  expect_error(ledgr::ledgr_sweep_returns(reopened), class = "ledgr_sweep_returns_unretained")
  expect_identical(attr(reopened, "scoring_range"), attr(sweep, "scoring_range"))
  expect_identical(attr(reopened, "scoring_range"),
    list(start = "2020-01-04T00:00:00Z", end = "2020-01-06T00:00:00Z"))
})

# LDG-3316: the old guard asked the truncated substrate to define the required calendar.
test_that("the runner refuses genuine bar-native preparation that ends before its window", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = as.numeric(10:15))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero())
  window <- ledgr:::ledgr_experiment_window(exp, "2020-01-02", "2020-01-06")
  short <- ledgr:::ledgr_history_substrate_for_experiment(exp, end = as.POSIXct("2020-01-04", tz = "UTC"))
  full <- ledgr:::ledgr_history_substrate_for_experiment(exp)
  err <- expect_error(ledgr:::ledgr_run_window(exp, window = window,
    run_id = "short", history_substrate = short), class = "ledgr_invalid_history_substrate")
  expect_false(unname(err$ownership_checks[["end_covered"]]))
  supplied <- ledgr:::ledgr_run_window(exp, window = window, run_id = "full", history_substrate = full)
  on.exit(close(supplied), add = TRUE)
  ordinary <- ledgr:::ledgr_run_window(exp, window = window, run_id = "ordinary")
  on.exit(close(ordinary), add = TRUE)
  expect_identical(ledgr::ledgr_results(supplied, "equity")$equity, c(100, 100, 101, 102, 103))
  # Each table names its own run (M1); every other column is identical.
  expect_identical(ledgr::ledgr_results(supplied, "equity")[-1L], ledgr::ledgr_results(ordinary, "equity")[-1L])
})

test_that("a saved sweep with retained returns preserves its exact scoring range on reopening", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 20, 30, 40, 50, 60))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  buy <- function(ctx, params) c(AAA = 1)
  exp <- ledgr::ledgr_experiment(snapshot, buy, opening = ledgr::ledgr_opening(1000, date = "2020-01-04"),
    cost_model = ledgr::ledgr_cost_zero())
  grid <- ledgr::ledgr_grid_named(one = list(strategy = list()))
  sweep <- ledgr::ledgr_sweep(exp, grid, retain = ledgr::ledgr_sweep_retention(returns = "completed"))
  ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = "dated-retained")
  reopened <- ledgr::ledgr_sweep_open(snapshot, "dated-retained")
  expect_identical(attr(reopened, "scoring_range"), attr(sweep, "scoring_range"))
  expect_identical(attr(reopened, "scoring_range"),
    list(start = "2020-01-04T00:00:00Z", end = "2020-01-06T00:00:00Z"))
})

test_that("opening dates clamp, round forward to a pulse, or refuse a one-pulse run", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 20, 30, 40))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  make <- function(date) {
    ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
      opening = ledgr::ledgr_opening(1000, date = date), cost_model = ledgr::ledgr_cost_zero())
  }
  grid <- ledgr::ledgr_grid_named(one = list(strategy = list()))
  early <- ledgr::ledgr_run(make("2019-12-31"), run_id = "clamped")
  on.exit(close(early), add = TRUE)
  expect_identical(early$config$backtest$start_ts_utc, "2020-01-01T00:00:00Z")
  expect_identical(ledgr::ledgr_results(early, "equity")$equity, c(1000, 1000, 1010, 1020))
  between <- ledgr::ledgr_sweep(make("2020-01-02T12:00:00Z"), grid)
  expect_identical(attr(between, "scoring_range")$start, "2020-01-03T00:00:00Z")
  expect_identical(between$final_equity, 1000)
  expect_error(ledgr::ledgr_run(make("2020-01-04")), class = "ledgr_run_window_too_short")
  expect_error(ledgr::ledgr_sweep(make("2020-01-04"), grid), class = "ledgr_run_window_too_short")
})

test_that("window boundaries preserve sealed dates and refuse a different execution start", {
  snapshot <- availability_snapshot(list(AAA = c(10, 11, 12)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  window <- ledgr:::ledgr_experiment_window(exp, "2020-01-01", "2020-01-03T23:59:59Z")
  expect_identical(window$scoring_start_utc, as.POSIXct("2020-01-01 16:00:00", tz = "UTC"))
  expect_identical(window$scoring_end_utc, as.POSIXct("2020-01-03 16:00:00", tz = "UTC"))
  expect_false("hydration_start_utc" %in% names(window))
  e <- expect_error(ledgr:::ledgr_experiment_window(exp, "2019-12-31", "2020-01-03"),
    class = "ledgr_walk_forward_invalid_fold_window")
  expect_match(conditionMessage(e), "2019-12-31 to 2020-01-03", fixed = TRUE)
  expect_match(conditionMessage(e), "sealed snapshot range 2020-01-01 to 2020-01-03", fixed = TRUE)
  e <- expect_error(ledgr:::ledgr_experiment_window(exp, "2020-01-01", "2020-01-03",
    execution_start_utc = "2020-01-02"), class = "ledgr_unsupported_execution_start")
  expect_match(conditionMessage(e), "2020-01-02T00:00:00Z", fixed = TRUE)
  expect_match(conditionMessage(e), "omit `execution_start_utc`", fixed = TRUE)
  expect_s3_class(ledgr:::ledgr_experiment_window(exp, "2020-01-01", "2020-01-03", execution_start_utc = "2020-01-01"), "ledgr_experiment_window")
  meta <- ledgr:::ledgr_precompute_snapshot_meta(snapshot)
  expect_error(ledgr:::ledgr_precompute_scoring_range(meta, start = "2019-12-31"),
    class = "ledgr_invalid_precompute_range")
})

test_that("late scoring uses data-start feature history and precompute refuses mismatched causal inputs", {
  snapshot <- availability_snapshot(list(AAA = c(10, 20, 30, 40, 50, 60)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    if (is.na(ctx$average[["AAA"]])) stop("earlier history was lost")
    c(AAA = 1)
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy,
    features = ledgr::ledgr_feature_map(average = ledgr::ledgr_ind_sma(3)),
    opening = ledgr::ledgr_opening(1000, date = "2020-01-04"), cost_model = ledgr::ledgr_cost_zero())
  grid <- ledgr::ledgr_grid_named(one = list(strategy = list()))
  payload <- ledgr::ledgr_precompute_features(exp, grid)
  expect_null(payload$warmup_range)
  expect_identical(unname(payload$projection$feature_values$sma_3["AAA", ]),
    c(NA_real_, NA_real_, 20, 30, 40, 50))
  expect_identical(ledgr::ledgr_sweep(exp, grid, precomputed_features = payload)$final_equity, 1010)
  expect_identical(ledgr::ledgr_sweep(exp, grid)$final_equity, 1010)
  undated <- ledgr::ledgr_experiment(snapshot, strategy,
    features = ledgr::ledgr_feature_map(average = ledgr::ledgr_ind_sma(3)),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr:::ledgr_fold_list(list(ledgr::ledgr_fold("2020-01-03", "2020-01-04T16:00:00Z",
    "2020-01-05", "2020-01-06T16:00:00Z", fold_seq = 1L)), constructor = list(type_id = "explicit"))
  wf <- ledgr::ledgr_walk_forward(undated, grid, folds, ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  expect_identical(wf$folds$selection_source, "train")
  expect_identical(ledgr::ledgr_results(wf$test_runs[[1]], "fills")$price, 60)
  short <- ledgr::ledgr_precompute_features(exp, grid, end = "2020-01-05")
  expect_error(ledgr::ledgr_sweep(exp, grid, precomputed_features = short),
    class = "ledgr_precomputed_range_mismatch")
  changed <- payload
  changed$history_axis$axis_hash <- "wrong"
  expect_error(ledgr::ledgr_sweep(exp, grid, precomputed_features = changed),
    class = "ledgr_precomputed_history_mismatch")
  changed <- exp
  changed$history_policy <- ledgr::ledgr_history_policy(price_carry = 2L)
  expect_error(ledgr::ledgr_sweep(changed, grid, precomputed_features = payload),
    class = "ledgr_precomputed_history_mismatch")
  changed <- exp
  changed$features <- ledgr::ledgr_feature_map(average = ledgr::ledgr_ind_sma(2))
  expect_error(ledgr::ledgr_sweep(changed, grid, precomputed_features = payload),
    class = "ledgr_precomputed_feature_mismatch")
  changed <- payload
  changed$snapshot_hash <- "wrong"
  expect_error(ledgr::ledgr_sweep(exp, grid, precomputed_features = changed),
    class = "ledgr_precomputed_snapshot_mismatch")
  # A payload never serves a different substrate clock kind.
  expect_identical(payload$clock_kind, "declared_sessions")
  changed <- payload
  changed$clock_kind <- "bar_native"
  expect_error(ledgr::ledgr_sweep(exp, grid, precomputed_features = changed), "different execution clock",
    fixed = TRUE, class = "ledgr_precomputed_feature_mismatch")
})

test_that("a dated opening on declared sessions fills at the next open and scores stale marks inside its range", {
  # AAA closes and opens at 10 * k on day k; day 4 has no print.
  snapshot <- availability_snapshot(list(AAA = c(10, 20, 30, NA, 50, 60)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  buy <- function(ctx, params) c(AAA = 1)
  exp <- ledgr::ledgr_experiment(snapshot, buy, opening = ledgr::ledgr_opening(1000, date = "2020-01-02"),
    cost_model = ledgr::ledgr_cost_zero())
  run <- ledgr::ledgr_run(exp, run_id = "dated-sessions")
  on.exit(close(run), add = TRUE)
  expect_identical(run$config$backtest$start_ts_utc, "2020-01-02T00:00:00Z")
  # The day-2 decision fills at day 3's open (30); day 4 values the share at
  # day 3's close (stale, age 1), then 50 and 60.
  fills <- ledgr::ledgr_results(run, "fills")
  expect_identical(fills$ts_utc, as.POSIXct("2020-01-03 09:30:00", tz = "UTC"))
  expect_identical(fills$price, 30)
  equity <- ledgr::ledgr_results(run, "equity")
  expect_identical(equity$ts_utc, as.POSIXct("2020-01-02 16:00:00", tz = "UTC") + 86400 * 0:4)
  expect_identical(equity$equity, c(1000, 1000, 1000, 1020, 1030))
  diagnostics <- ledgr::ledgr_results(run, "diagnostics")
  stale <- diagnostics[diagnostics$stage == "decision" & diagnostics$mark_source == "stale_close", ]
  expect_identical(stale$ts_utc, as.POSIXct("2020-01-04 16:00:00", tz = "UTC"))
  expect_identical(stale$mark_age, 1L)
  expect_identical(stale$price, 30)
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list())))
  expect_identical(sweep$final_equity, 1030)
  expect_identical(attr(sweep, "scoring_range"), list(start = "2020-01-02T16:00:00Z", end = "2020-01-06T16:00:00Z"))
  # Scoring from day 4, the held opening share is first valued at day 3's
  # close, before the scoring start: 1000 cash plus 30.
  later <- ledgr::ledgr_experiment(snapshot, buy, cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(1000, date = "2020-01-04", positions = c(AAA = 1), cost_basis = c(AAA = 30)))
  late <- ledgr::ledgr_run(later, run_id = "dated-stale")
  on.exit(close(late), add = TRUE)
  expect_identical(ledgr::ledgr_results(late, "equity")$equity, c(1030, 1050, 1060))
  first <- ledgr::ledgr_results(late, "diagnostics")
  first <- first[first$stage == "decision", ][1, ]
  expect_identical(first$mark_source, "stale_close")
  expect_identical(first$mark_age, 1L)
  expect_identical(first$price, 30)
})
