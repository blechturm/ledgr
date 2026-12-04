# contracts.md#contract-execution-walk-forward-folds
# Reference: civil calendar boundaries and cash/quantity arithmetic below.

test_that("monthly and yearly boundaries derive from the original anchor without clamp drift", {
  for (folds in list(
    ledgr::ledgr_folds_rolling("2019-12-31", "2020-05-31", train_window = "1 month", test_window = "1 month"),
    ledgr::ledgr_folds_anchored("2019-12-31", "2020-05-31", train_window_initial = "1 month", test_window = "1 month"))) {
    starts <- vapply(folds, function(f) format(f$test_start_utc, "%Y-%m-%d", tz = "UTC"), "")
    expect_identical(starts, c("2020-01-31", "2020-02-29", "2020-03-31", "2020-04-30"))
    expect_identical(vapply(folds[-1], function(f) as.numeric(f$test_start_utc), 0),
      vapply(folds[-length(folds)], function(f) as.numeric(f$test_end_utc), 0) + 1)
  }
  years <- ledgr::ledgr_folds_rolling("2020-02-29", "2025-02-28", train_window = "1 year", test_window = "1 year")
  expect_identical(vapply(years, function(f) format(f$test_start_utc, "%Y-%m-%d", tz = "UTC"), ""),
    c("2021-02-28", "2022-02-28", "2023-02-28", "2024-02-29"))
})

test_that("carry refuses gaps and overlaps before writes while flat state accepts the layout", {
  snapshot <- availability_snapshot(list(AAA = as.numeric(10:21)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  first <- ledgr::ledgr_fold("2020-01-01", "2020-01-03", "2020-01-04", "2020-01-06T16:00:00Z", fold_seq = 1L)
  for (start in c("2020-01-08", "2020-01-06T16:00:00Z", "2020-01-05", "2020-01-03")) {
    second <- ledgr::ledgr_fold("2020-01-01", "2020-01-02T16:00:00Z", start, "2020-01-10", fold_seq = 2L)
    folds <- ledgr:::ledgr_fold_list(list(first, second), constructor = list(type_id = "explicit"))
    class <- if (start == "2020-01-08") "ledgr_walk_forward_gapped_carry" else "ledgr_walk_forward_overlapping_carry"
    e <- expect_error(ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
      ledgr::ledgr_rule_argmax("annualized_return")), class = class)
    expect_s3_class(e, "ledgr_walk_forward_invalid_fold_window")
    expect_match(conditionMessage(e), "flat_test_state", fixed = TRUE)
    expect_match(conditionMessage(e), "step", fixed = TRUE)
    expect_match(conditionMessage(e), "window 1", fixed = TRUE)
    expect_match(conditionMessage(e), "window 2", fixed = TRUE)
    expect_identical(nrow(ledgr::ledgr_run_list(snapshot)), 0L)
    expect_equal(DBI::dbGetQuery(ledgr:::get_connection(snapshot), "SELECT COUNT(*) AS n FROM walk_forward_sessions")$n, 0, tolerance = 0)
  }
  flat <- NULL
  expect_warning(flat <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
    ledgr::ledgr_rule_argmax("annualized_return"), opening_state_policy = "flat_test_state"),
    class = "ledgr_walk_forward_cold_start_warning")
  on.exit(lapply(flat$test_runs, close), add = TRUE)
  expect_identical(flat$status, "DONE")
  expect_true(flat$cold_start_distorted)
})

test_that("continuous carry executes a boundary decision and carries its separate FIFO lots", {
  snapshot <- availability_snapshot(list(AAA = as.numeric(seq(10, 90, 10))),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    c(AAA = if (ctx$ts_utc >= "2020-01-09") 3 else if (ctx$ts_utc >= "2020-01-06") 2 else 1)
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr:::ledgr_fold_list(list(
    ledgr::ledgr_fold("2020-01-01", "2020-01-03", "2020-01-04", "2020-01-06T16:00:00Z", fold_seq = 1L),
    ledgr::ledgr_fold("2020-01-04", "2020-01-06", "2020-01-07", "2020-01-09T23:59:59Z", fold_seq = 2L)),
    constructor = list(type_id = "explicit"))
  wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
    ledgr::ledgr_rule_argmax("annualized_return"), seed = 8L)
  on.exit(lapply(wf$test_runs, close), add = TRUE)
  expect_identical(wf$folds$selection_source, c("train", "train"))
  first <- wf$test_runs[[1]]
  second <- wf$test_runs[[2]]
  fills <- ledgr::ledgr_results(first, "fills")
  expect_identical(fills$qty, c(1, 1))
  expect_identical(fills$price, c(50, 70))
  expect_identical(fills$ts_utc, as.POSIXct(c("2020-01-05 09:30:00", "2020-01-07 09:30:00"), tz = "UTC"))
  expect_identical(second$config$opening$cash, 880)
  expect_identical(ledgr::ledgr_results(second, "equity")$equity, c(1020, 1040, 1060))
  opening <- ledgr::ledgr_results(second, "ledger")
  expect_identical(opening$position_delta, c(1, 1))
  expect_identical(opening$price, c(50, 70))
  expect_false("final_pulse_no_execution" %in% ledgr::ledgr_results(first, "diagnostics")$reason_code)
  # The last window's final target change (to 3) is recorded, not filled.
  expect_true("final_pulse_no_execution" %in% ledgr::ledgr_results(second, "diagnostics")$reason_code)
  expect_identical(nrow(ledgr::ledgr_results(second, "fills")), 0L)
  before <- DBI::dbGetQuery(ledgr:::get_connection(snapshot), "SELECT * FROM run_telemetry ORDER BY run_id")
  again <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
    ledgr::ledgr_rule_argmax("annualized_return"), seed = 8L)
  on.exit(lapply(again$test_runs, close), add = TRUE)
  expect_identical(again$session_id, wf$session_id)
  expect_identical(DBI::dbGetQuery(ledgr:::get_connection(snapshot), "SELECT * FROM run_telemetry ORDER BY run_id"), before)
})

test_that("no-selection folds reuse the latest selection and none folds create no test run", {
  snapshot <- availability_snapshot(list(AAA = c(10, 10, 20, 20, 10, 10, rep(10, 6)),
    BBB = c(30, 30, 20, 10, 20, 30, rep(30, 6))),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    targets <- ctx$flat()
    if (ctx$ts_utc < "2020-01-07") targets[[params$asset]] <- 1
    targets
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-13", train_window = "3 days", test_window = "3 days")
  wf <- ledgr::ledgr_walk_forward(exp, ledgr::ledgr_strategy_grid(asset = c("AAA", "BBB")), folds,
    ledgr::ledgr_rule_argmax("sharpe_ratio"))
  on.exit(lapply(wf$test_runs, close), add = TRUE)
  expect_identical(wf$no_selection, "previous")
  expect_identical(wf$folds$selection_source, c("train", "train", "previous"))
  expect_identical(vapply(1:3, function(k) ledgr::ledgr_candidate(wf, k)$params$asset, ""), c("AAA", "BBB", "BBB"))
  previous <- ledgr::ledgr_candidate(wf, 3L)
  expect_identical(previous$provenance$walk_forward$selection_source_fold_seq, 2L)
  expect_identical(previous$provenance$walk_forward$selected_train_metric_value, NA_real_)
  expect_true(all(is.na(wf$selected$sharpe_ratio[wf$selected$selection_source == "previous"])))
  # Fold 3's training strategy is flat: its stored score remains its own
  # 1000 equity, zero return/volatility and missing Sharpe, not fold 2's score.
  train <- DBI::dbGetQuery(ledgr:::get_connection(snapshot),
    'SELECT candidate_key, metric_name, metric_value, status FROM walk_forward_scores WHERE session_id = ? AND fold_seq = 3 AND "window" = ?',
    params = list(wf$session_id, "train"))
  selected <- train[train$candidate_key == wf$folds$selected_candidate_key[[3]], ]
  selected <- selected[order(selected$metric_name), ]
  expect_identical(selected$metric_name, c("annualized_return", "avg_trade", "final_equity", "max_drawdown",
    "sharpe_ratio", "time_in_market", "total_return", "volatility", "win_rate"))
  expect_identical(selected$metric_value, c(0, NA_real_, 1000, 0, NA_real_, 0, 0, 0, NA_real_))
  expect_identical(selected$status, rep("DONE", 9L))
  expect_identical(nrow(train), 18L)
  cash <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  none <- ledgr::ledgr_walk_forward(cash, data.frame(row.names = 1), folds, ledgr::ledgr_rule_argmax("sharpe_ratio"))
  expect_identical(none$folds$selection_source, rep("none", 3L))
  expect_identical(none$folds$test_run_id, rep(NA_character_, 3L))
  expect_identical(nrow(none$selected), 0L)
  expect_error(ledgr::ledgr_candidate(none, 1L), class = "ledgr_walk_forward_candidate_not_found")
  expect_error(ledgr::ledgr_walk_forward(cash, data.frame(row.names = 1), folds,
    ledgr::ledgr_rule_argmax("sharpe_ratio"), no_selection = "fail"), class = "ledgr_walk_forward_no_selection")
})

test_that("a failed test run restarts through the ordinary runner without duplicating its opening", {
  snapshot <- availability_snapshot(list(AAA = as.numeric(10:18)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr:::ledgr_fold_list(list(ledgr::ledgr_fold("2020-01-01", "2020-01-03",
    "2020-01-04", "2020-01-06T16:00:00Z", fold_seq = 1L)), constructor = list(type_id = "explicit"))
  reached <- FALSE
  local({
    append <- DBI::dbAppendTable
    local_mocked_bindings(dbAppendTable = function(conn, name, value, ...) {
      if (identical(name, "ledger_events") && any(value$event_type == "FILL")) {
        reached <<- TRUE
        stop("test write interrupted")
      }
      append(conn, name, value, ...)
    }, .package = "DBI")
    expect_error(ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
      ledgr::ledgr_rule_argmax("annualized_return")), "test write interrupted")
  })
  expect_true(reached)
  failed <- DBI::dbGetQuery(ledgr:::get_connection(snapshot), "SELECT run_id FROM runs WHERE status = 'FAILED'")
  expect_identical(nrow(failed), 1L)
  expect_error(ledgr:::ledgr_walk_forward_run_or_open(exp, params = list(changed = 1), feature_params = list(),
    window = ledgr:::ledgr_experiment_window(exp, "2020-01-04", "2020-01-06T16:00:00Z"),
    run_id = failed$run_id[[1]], seed = NULL), class = "ledgr_run_hash_mismatch")
  wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds, ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(lapply(wf$test_runs, close), add = TRUE)
  expect_identical(wf$status, "DONE")
  expect_identical(ledgr::ledgr_results(wf$test_runs[[1]], "fills")$qty, 1)
  expect_identical(ledgr::ledgr_results(wf$test_runs[[1]], "equity")$equity, c(1000, 1000, 1001))
})

test_that("cleanup failures preserve a session interruption after closing completed handles", {
  snapshot <- availability_snapshot(list(AAA = as.numeric(10:18)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-10", train_window = "3 days", test_window = "3 days")
  withr::local_options(list(ledgr.walk_forward_interrupt_after_completed_folds = 1L))
  states <- list()
  close_run <- ledgr:::close.ledgr_backtest
  local_mocked_bindings(close.ledgr_backtest = function(con, ...) {
    close_run(con, ...)
    states[[length(states) + 1L]] <<- con$.state
    stop("close failed after release")
  }, .package = "ledgr")
  e <- tryCatch(ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
    ledgr::ledgr_rule_argmax("annualized_return")), interrupt = identity, error = identity)
  expect_s3_class(e, "interrupt")
  expect_length(states, 1L)
  expect_true(states[[1]]$closed)
})

# LDG-3304, mined regression LTB-1877: ISO parsing discarded the creation time
# of day. Whole-second persistence permits only the fractional second loss.
test_that("session creation retains its UTC time of day", {
  fields <- as.list(stats::setNames(rep("identity", 9), c("session_id", "snapshot_hash", "experiment_hash",
    "param_grid_hash", "fold_list_hash", "selection_rule_hash", "metric_context_hash", "cost_model_hash", "risk_chain_hash")))
  before <- floor(as.numeric(Sys.time()))
  row <- ledgr:::ledgr_walk_forward_session_row(fields, master_seed = NULL,
    opening_state_policy = "carry_test_state", cold_start_distorted = FALSE)
  after <- ceiling(as.numeric(Sys.time()))
  expect_s3_class(row$created_at_utc, "POSIXct")
  expect_identical(attr(row$created_at_utc, "tzone"), "UTC")
  expect_gte(as.numeric(row$created_at_utc), before)
  expect_lte(as.numeric(row$created_at_utc), after)
})

test_that("an incomplete test run keeps its status when prefix metrics refuse", {
  snapshot <- availability_snapshot(list(AAA = c(10, 11, NA_real_, 13), CLOCK = rep(1, 4)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(1000, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
  run <- ledgr::ledgr_run(exp)
  on.exit(close(run), add = TRUE)
  expect_identical(ledgr::ledgr_run_info(snapshot, run$run_id)$status, "INCOMPLETE")
  local_mocked_bindings(ledgr_compute_metrics = function(...) {
    rlang::abort("prefix unavailable", class = "prefix_metric_failure")
  }, .package = "ledgr")
  score <- ledgr:::ledgr_walk_forward_test_score_wide(run)
  expect_identical(score$status, "INCOMPLETE")
  expect_identical(score$error_class, "prefix_metric_failure")
  expect_match(score$completion_json, "valuation_horizon_exhausted", fixed = TRUE)
})

test_that("continuous carry settles a previously bound dividend once in the next window", {
  dividend <- ledgr::ledgr_facts_equity_corporate_actions(data.frame(fact_id = "pending-dividend",
    subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA",
    entitlement_time = as.POSIXct("2020-01-05 16:00:00", tz = "UTC"),
    effective_time = as.POSIXct("2020-01-05 16:00:00", tz = "UTC"),
    knowledge_time = as.POSIXct("2020-01-08 09:00:00", tz = "UTC"), complete = TRUE,
    provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 0.5, gross_cash_validated = TRUE,
    source = "declared"))
  snapshot <- availability_snapshot(list(AAA = as.numeric(10:18)), families = list(dividend),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (ctx$state$k >= 3L) stop("strategy state crossed a window")
    ledgr::ledgr_strategy_result(ctx$hold(), k = ctx$state$k + 1L)
  }, portfolio_state = list(k = 0L),
    opening = ledgr::ledgr_opening(1000, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-10", train_window = "3 days", test_window = "3 days")
  wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
    ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(lapply(wf$test_runs, close), add = TRUE)
  equity <- ledgr::ledgr_results(wf$test_runs[[2]], "equity")
  expect_identical(equity$cash, c(1000, 1001, 1001))
  expect_identical(equity$equity, c(1032, 1035, 1037))
  ledger <- ledgr::ledgr_results(wf$test_runs[[2]], "ledger")
  posting <- ledger[ledger$source == "corporate_action_cash", ]
  expect_identical(posting$cash_delta, 1)
  # Knowledge delays acceptance to day 8, when the cash becomes postable.
  expect_identical(posting$ts_utc, as.POSIXct("2020-01-08 16:00:00", tz = "UTC"))
})

# Routed by LDG-3307 (LTB-1161, contracts.md#contract-context-pulse-data):
# carried windows keep the entry and exit anchors of earlier windows.
test_that("carried test windows continue entry and exit anchors and bar ages from earlier windows", {
  # AAA opens and closes at 10 + k on day k. Targets 1, 0 and 1 on days 4 to
  # 6 fill at the next opens: buy at 15, sell at 16, buy at 17 on day 7, the
  # last pulse of the first test window (days 4-7; then 8-10 and 11-13).
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 10 + 1:13)), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env()
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    seen[[paste(ctx$run_id, ctx$ts_utc)]] <- c(entry_at = as.numeric(ctx$entry_at[["AAA"]]),
      exit_at = as.numeric(ctx$exit_at[["AAA"]]), since_entry = ctx$bars_since_entry[["AAA"]],
      since_exit = ctx$bars_since_exit[["AAA"]], entry_price = ctx$entry_price[["AAA"]])
    target <- ctx$hold()
    day <- substr(ctx$ts_utc, 1L, 10L)
    if (day %in% c("2020-01-04", "2020-01-06")) target[["AAA"]] <- 1
    if (day == "2020-01-05") target[["AAA"]] <- 0
    target
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  day <- function(k) as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (k - 1)
  folds <- ledgr:::ledgr_fold_list(list(ledgr::ledgr_fold(day(1), day(3), day(4), day(7), fold_seq = 1L),
    ledgr::ledgr_fold(day(4), day(7), day(8), day(10), fold_seq = 2L),
    ledgr::ledgr_fold(day(8), day(10), day(11), day(13), fold_seq = 3L)), constructor = list(type_id = "explicit"))
  wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds, ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(lapply(wf$test_runs, close), add = TRUE)
  expect_identical(wf$folds$selection_source, rep("train", 3L))
  expect_identical(ledgr::ledgr_results(wf$test_runs[[1]], "fills")$price, c(15, 16, 17))
  facts <- function(window, k) unname(seen[[paste(wf$test_runs[[window]]$run_id, format(day(k), "%Y-%m-%dT%H:%M:%SZ"))]])
  # Entry anchor day 7 at 17 and exit anchor day 6, aged in bars since.
  expect_identical(facts(1, 7), c(as.numeric(day(7)), as.numeric(day(6)), 0, 1, 17))
  expect_identical(facts(2, 8), c(as.numeric(day(7)), as.numeric(day(6)), 1, 2, 17))
  expect_identical(facts(3, 11), c(as.numeric(day(7)), as.numeric(day(6)), 4, 5, 17))
  expect_identical(facts(3, 13), c(as.numeric(day(7)), as.numeric(day(6)), 6, 7, 17))
  expect_identical(nrow(ledgr::ledgr_results(wf$test_runs[[3]], "fills")), 0L)
  # 1000 - 15 + 16 - 17 = 984 cash carries; one share marks at 21 to 23.
  expect_identical(wf$test_runs[[3]]$config$opening$cash, 984)
  expect_identical(ledgr::ledgr_results(wf$test_runs[[3]], "equity")$equity, c(1005, 1006, 1007))
})
