# contracts.md#contract-execution-walk-forward-folds and contracts.md#contract-persistence-run-lifecycle
# with the walk-forward parts of
# contracts.md#contract-result-return-panels (PARTIAL folds and sessions),
# contracts.md#contract-persistence-run-discovery (inherited metric withholding) and
# contracts.md#contract-result-read-surfaces (carry-window final execution)
# contracts.md#contract-result-reconstruction and contracts.md#contract-execution-fold-carrier
# contracts.md#contract-persistence-completion-evidence
# Reference: civil calendar boundaries and cash/quantity arithmetic below.

# LDG-3455: compact indexing could silently return a later fold's test.
expect_fold_test_slots <- function(wf, exposed, live = FALSE) {
  expect_identical(class(wf$test_runs), "list")
  expect_length(wf$test_runs, nrow(wf$folds))
  expect_identical(names(wf$test_runs), as.character(wf$folds$fold_seq))
  expected <- vector("list", nrow(wf$folds))
  expected[exposed] <- as.list(wf$folds$test_run_id[exposed])
  if (live) {
    expect_identical(which(vapply(unname(wf$test_runs), inherits, logical(1), "ledgr_backtest")), exposed)
  } else {
    expect_identical(which(vapply(unname(wf$test_runs), is.character, logical(1))), exposed)
  }
  ids <- lapply(wf$test_runs, function(run) {
    if (inherits(run, "ledgr_backtest")) run$run_id else run
  })
  expect_identical(unname(ids), expected)
}

copy_walk_snapshot <- function(snapshot) {
  ledgr::ledgr_snapshot_close(snapshot)
  path <- tempfile(fileext = ".duckdb")
  expect_true(file.copy(snapshot$db_path, path))
  ledgr::ledgr_snapshot_open(path, snapshot$snapshot_id, verify = TRUE)
}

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
  on.exit(close_walk_test_runs(flat$test_runs), add = TRUE)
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
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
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
  # Completion evidence and the explanation read the boundary execution from
  # the first run's own final execution instant (contract-result-read-surfaces).
  info <- ledgr::ledgr_run_info(snapshot, first$run_id)
  expect_identical(info$completion_status, "DONE")
  expect_identical(info$last_executed_ts_utc, as.POSIXct("2020-01-07 09:30:00", tz = "UTC"))
  boundary <- ledgr::ledgr_run_explain(first, "AAA", as.POSIXct("2020-01-06 16:00:00", tz = "UTC"))
  expect_identical(boundary$execution_outcome, "filled")
  expect_identical(boundary$resulting_position, 2)
  before <- DBI::dbGetQuery(ledgr:::get_connection(snapshot), "SELECT * FROM run_telemetry ORDER BY run_id")
  again <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
    ledgr::ledgr_rule_argmax("annualized_return"), seed = 8L)
  on.exit(close_walk_test_runs(again$test_runs), add = TRUE)
  expect_identical(again$session_id, wf$session_id)
  expect_identical(DBI::dbGetQuery(ledgr:::get_connection(snapshot), "SELECT * FROM run_telemetry ORDER BY run_id"), before)
})

# LDG-3339 (Cut 46): the next window opens from positions that are exactly
# the nets of its carried lots, so a delisting before its first trade
# disposes of the whole carried position. The net is the left-to-right sum
# of the lots in FIFO order, computed here with Reduce().
test_that("a carried position after fractional trading equals its lots and a later delisting disposes all of it", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 14)),
    families = list(availability_terminal(day = 12L, label = "delisted")))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    targets <- c(.1, 1000.1, .1, .3, 10.1, 1000.1, .3)
    z <- ctx$hold()
    k <- as.integer(as.Date(substr(ctx$ts_utc, 1, 10)) - as.Date("2020-01-04")) + 1L
    if (k >= 1L && k <= length(targets)) z[["AAA"]] <- targets[[k]]
    z
  }, opening = ledgr::ledgr_opening(1e6), cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr:::ledgr_fold_list(list(
    ledgr::ledgr_fold("2020-01-01", "2020-01-03", "2020-01-04", "2020-01-10T16:00:00Z", fold_seq = 1L),
    ledgr::ledgr_fold("2020-01-04", "2020-01-10T16:00:00Z", "2020-01-11", "2020-01-14T23:59:59Z", fold_seq = 2L)),
    constructor = list(type_id = "explicit"))
  wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds, ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  second <- wf$test_runs[[2]]
  lots <- second$config$opening$carried$lots
  expect_identical(unname(unlist(second$config$opening$positions)), Reduce(`+`, unlist(lots$qty)))
  expect_identical(summary(second, what = "completion")$completion_status, "DONE")
  expect_identical(nrow(ledgr::ledgr_results(second, "fills")), 0L)
  ledger <- ledgr::ledgr_results(second, "ledger")
  disposed <- ledger[ledger$event_type == "DISPOSITION", ]
  expect_identical(nrow(disposed), 1L)
  expect_identical(disposed$qty, disposed$position_before)
  expect_equal(disposed$qty, 0.3, tolerance = 1e-12)
  expect_identical(tail(ledgr::ledgr_results(second, "equity")$positions_value, 1L), 0)
})

# LDG-3339 (Cut 46): a carried opening that supplies FIFO lots names exactly
# its nonzero positions in them, and each position equals its lots' FIFO-order
# net exactly; anything else refuses before a run row is written. Three lots
# .1, .2, .3 have the net (.1 + .2) + .3 = 0.6000000000000001, while sum()
# gives 0.6. One unit in the last place at 100.5 is 64 * .Machine$double.eps.
test_that("a carried opening refuses positions that are not exactly the nets of its lots", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 4), BBB = rep(10, 4)),
    families = list(availability_terminal(day = 2L, label = "delisted")))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  carried <- function(positions, lots) {
    opening <- ledgr::ledgr_opening(cash = 1000, positions = positions, cost_basis = positions * 0 + 10)
    opening$carried <- list(lots = if (!is.null(lots)) {
      list(instrument_id = names(lots), qty = unname(lots), price = rep(10, length(lots)))
    })
    opening
  }
  run_rows <- function() DBI::dbGetQuery(ledgr:::get_connection(snapshot), "SELECT COUNT(*) AS n FROM runs")$n
  run <- function(opening, run_id) {
    ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), opening = opening,
      cost_model = ledgr::ledgr_cost_zero()), run_id = run_id)
  }
  refused <- list(
    three_lots_sum = carried(c(AAA = 0.6), c(AAA = .1, AAA = .2, AAA = .3)),
    one_ulp = carried(c(AAA = 100.5 + 64 * .Machine$double.eps), c(AAA = 100.5)),
    two_ulp = carried(c(AAA = 100.5 + 128 * .Machine$double.eps), c(AAA = 100.5)),
    lot_without_position = carried(c(AAA = 0.5), c(AAA = .5, BBB = .25)),
    lot_against_zero = carried(c(AAA = 0.5, BBB = 0), c(AAA = .5, BBB = .25)),
    position_without_lot = carried(c(AAA = 0.5, BBB = 0.25), c(AAA = .5)),
    # Finite lots whose book overflows (1e308 * 10, 2 * 1e308) cannot match.
    overflow_qty = carried(c(AAA = 1), c(AAA = 1e308)),
    overflow_price = local({
      opening <- carried(c(AAA = 2), c(AAA = 2))
      opening$carried$lots$price <- 1e308
      opening
    }),
    # A duplicated position name is not a position of its lots.
    duplicate_position = local({
      opening <- carried(c(AAA = 0.5), c(AAA = .5))
      opening$positions <- c(AAA = 0.5, AAA = 0.75)
      opening$cost_basis <- c(AAA = 10, AAA = 10)
      opening
    }))
  for (case in names(refused)) {
    expect_error(run(refused[[case]], case), "Config field opening.carried.lots must sum to opening.positions.",
      fixed = TRUE, class = "ledgr_invalid_config")
  }
  expect_identical(run_rows(), 0)

  # Accepted: the exact three-lot net, also after the stored configuration's
  # JSON round trip; an extra explicitly named zero; NULL lots, whose book is
  # built from the positions.
  bt <- run(carried(c(AAA = 0.6000000000000001), c(AAA = .1, AAA = .2, AAA = .3)), "three-lots")
  on.exit(close(bt), add = TRUE)
  disposed <- ledgr::ledgr_results(bt, "ledger")
  expect_identical(disposed$qty[disposed$event_type == "DISPOSITION"], 0.6000000000000001)
  stored <- stored_record(ledgr:::get_connection(snapshot), "three-lots")
  # Reopening validates the stored configuration again (its carried check).
  reopened <- ledgr::ledgr_run_open(snapshot, "three-lots")
  on.exit(close(reopened), add = TRUE)
  expect_identical(reopened$run_id, "three-lots")
  opening <- stored$opening
  expect_identical(unname(unlist(opening$positions)), 0.6000000000000001)
  expect_identical(unlist(opening$carried$lots$qty), c(.1, .2, .3))
  zero <- run(carried(c(AAA = 0.5, BBB = 0), c(AAA = .5)), "explicit-zero")
  on.exit(close(zero), add = TRUE)
  expect_identical(summary(zero, what = "completion")$completion_status, "DONE")
  null_lots <- run(carried(c(AAA = 0.5), NULL), "null-lots")
  on.exit(close(null_lots), add = TRUE)
  ledger <- ledgr::ledgr_results(null_lots, "ledger")
  expect_identical(ledger$position_delta[ledger$event_type == "CASHFLOW"], 0.5)
  expect_identical(ledger$qty[ledger$event_type == "DISPOSITION"], 0.5)
  expect_identical(run_rows(), 3)
})

# LDG-3438: a scored but unclassified metric previously escaped as a subscript error.
test_that("ineligible walk-forward selection metrics list the eligible metrics", {
  snapshot <- availability_snapshot(list(AAA = as.numeric(10:21)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-09",
    train_window = "3 days", test_window = "3 days")
  for (metric in c("time_in_market", "n_trades")) {
    err <- expect_error(ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1),
      folds, ledgr::ledgr_rule_argmax(metric)),
      class = "ledgr_walk_forward_metric_class_invalid")
    expect_match(conditionMessage(err), paste0("`", metric, "`"), fixed = TRUE)
    expect_match(conditionMessage(err),
      "Eligible metrics are `annualized_return`, `volatility`, `sharpe_ratio`, `win_rate`, `avg_trade`.",
      fixed = TRUE)
  }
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
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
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
    'SELECT candidate_key, metric_name, metric_value, status FROM walk_forward_scores JOIN walk_forward_evaluations USING(session_id, fold_seq, "window", candidate_key) WHERE session_id = ? AND fold_seq = 3 AND "window" = ?',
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
  on.exit(close_walk_test_runs(none$test_runs), add = TRUE)
  expect_identical(none$folds$selection_source, rep("none", 3L))
  expect_identical(none$folds$test_run_id, rep(NA_character_, 3L))
  expect_identical(nrow(none$selected), 0L)
  expect_error(ledgr::ledgr_candidate(none, 1L), class = "ledgr_walk_forward_candidate_not_found")
  expect_error(ledgr::ledgr_walk_forward(cash, data.frame(row.names = 1), folds,
    ledgr::ledgr_rule_argmax("sharpe_ratio"), no_selection = "fail"), class = "ledgr_walk_forward_no_selection")
  copy <- copy_walk_snapshot(snapshot)
  on.exit(ledgr::ledgr_snapshot_close(copy), add = TRUE)
  expect_fold_test_slots(wf, 1:3, live = TRUE)
  expect_fold_test_slots(none, integer(), live = TRUE)
  for (s in list(snapshot, copy)) {
    expect_fold_test_slots(ledgr::ledgr_walk_forward_open(s, wf$session_id), 1:3)
    expect_fold_test_slots(ledgr::ledgr_walk_forward_open(s, none$session_id), integer())
  }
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
      if (inherits(name, "Id") && identical(name@name[["table"]], "ledger_events") && any(value$event_type == "FILL")) {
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
  # Before the retry: the fold whose selected test run failed is stored FAILED
  # with its selection, in a FAILED session.
  stored <- DBI::dbGetQuery(ledgr:::get_connection(snapshot), paste("SELECT f.session_id, f.status, f.selection_source,",
    "f.selected_candidate_key, s.status AS session_status FROM walk_forward_folds f JOIN walk_forward_sessions s USING (session_id)"))
  expect_identical(stored$status, "FAILED")
  expect_identical(stored$selection_source, "train")
  expect_match(stored$selected_candidate_key, "^[0-9a-f]{64}$")
  expect_identical(stored$session_status, "FAILED")
  expect_identical(nrow(ledgr::ledgr_walk_forward_grid(snapshot, stored$session_id)), 1L)
  training_only <- ledgr::ledgr_walk_forward_open(snapshot, stored$session_id)
  expect_identical(unique(training_only$scores$window), "train")
  expect_identical(training_only$folds$test_run_id, failed$run_id)
  # The failed invocation left a selection and an intended run, but no test.
  row <- training_only$candidate_comparison
  expect_identical(nrow(row), 1L)
  expect_true(row$selected)
  expect_identical(c(row$fold_status, row$selection_state, row$train_score_state, row$test_score_state),
                   c("FAILED", "observed", "observed", "no_test"))
  expect_identical(row$test_run_id, failed$run_id)
  expect_identical(c(row$test_candidate_key, row$test_status), c(NA_character_, NA_character_))
  expect_identical(row$test_score, NA_real_)
  expect_error(ledgr::ledgr_candidate(training_only, 1L), class = "ledgr_walk_forward_candidate_not_found")
  copy <- copy_walk_snapshot(snapshot)
  on.exit(ledgr::ledgr_snapshot_close(copy), add = TRUE)
  expect_fold_test_slots(training_only, integer())
  expect_fold_test_slots(ledgr::ledgr_walk_forward_open(copy, stored$session_id), integer())
  # The ordinary runner refuses the changed settings. Fold evaluation retains
  # that same execution failure for FAILED publication before rethrowing it.
  changed <- function(run) {
    run(exp, params = list(changed = 1), feature_params = list(),
      window = ledgr:::ledgr_experiment_window(exp, "2020-01-04", "2020-01-06T16:00:00Z"),
      run_id = failed$run_id[[1]], seed = NULL)
  }
  expect_error(changed(ledgr:::ledgr_run_window), class = "ledgr_run_hash_mismatch")
  expect_s3_class(changed(ledgr:::ledgr_walk_forward_run_or_open), "ledgr_run_hash_mismatch")
  wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds, ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  expect_identical(wf$status, "DONE")
  expect_identical(wf$folds$selected_candidate_key, stored$selected_candidate_key)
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
  borrowed <- ledgr:::get_connection(snapshot)
  independent <- ledgr::ledgr_run(exp, run_id = "independent")
  equity <- ledgr::ledgr_results(independent, "equity")
  states <- list()
  close_run <- ledgr:::close.ledgr_backtest
  on.exit(close_run(independent), add = TRUE)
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
  expect_null(states[[1]]$con)
  expect_true(DBI::dbIsValid(borrowed))
  expect_identical(ledgr::ledgr_results(independent, "equity"), equity)
})

# LDG-3304, mined regression LTB-1877: ISO parsing discarded the creation time
# of day. Whole-second persistence permits only the fractional second loss.
test_that("session creation retains its UTC time of day", {
  fields <- as.list(stats::setNames(rep("identity", 10), c("strategy_hash", "session_id", "snapshot_hash", "experiment_hash",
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
  expect_identical(score$stop_reason, "valuation_horizon_exhausted")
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
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  equity <- ledgr::ledgr_results(wf$test_runs[[2]], "equity")
  expect_identical(equity$cash, c(1000, 1001, 1001))
  expect_identical(equity$equity, c(1032, 1035, 1037))
  ledger <- ledgr::ledgr_results(wf$test_runs[[2]], "ledger")
  posting <- ledger[ledger$source == "corporate_action_cash", ]
  expect_identical(posting$cash_delta, 1)
  # Knowledge delays acceptance to day 8, when the cash becomes postable.
  expect_identical(posting$ts_utc, as.POSIXct("2020-01-08 16:00:00", tz = "UTC"))
})

late_dividend_snapshot <- function(day, entitled, amount) {
  facts <- ledgr::ledgr_facts_equity_corporate_actions(data.frame(
    fact_id = paste0("div-", entitled), subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA",
    entitlement_time = day[entitled], effective_time = day[entitled],
    knowledge_time = as.POSIXct("2020-01-08 09:00:00", tz = "UTC"), complete = TRUE,
    provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = amount,
    gross_cash_validated = TRUE, source = "declared"))
  availability_snapshot(list(AAA = 9 + seq_along(day)), families = list(facts),
    venue_id = "V", knowledge_time = day[1] - 86400)
}

# LDG-3364: a sale at the handover must not erase a previously bound dividend.
test_that("a flat successor receives the original dividend after the boundary sale", {
  day <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:8
  snapshot <- late_dividend_snapshot(day, 5L, 0.5)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (ctx$ts_utc == "2020-01-06T16:00:00Z") c(AAA = 0) else ctx$hold()
  }, opening = ledgr::ledgr_opening(1000, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero())
  single <- ledgr::ledgr_run(exp, seed = 8L)
  on.exit(close(single), add = TRUE)
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-10", train_window = "3 days", test_window = "3 days")
  wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
    ledgr::ledgr_rule_argmax("annualized_return"), seed = 8L)
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  first <- wf$test_runs[[1L]]
  second <- wf$test_runs[[2L]]
  sale <- ledgr::ledgr_results(first, "fills")
  expect_identical(sale$ts_utc, as.POSIXct("2020-01-07 09:30:00", tz = "UTC"))
  expect_identical(sale$side, "SELL")
  expect_identical(sale$qty, 2)
  expect_identical(sale$price, 16)
  why <- ledgr::ledgr_run_explain(first, "AAA", day[6])
  expect_identical(why$execution_outcome, "filled")
  expect_identical(why$execution_ts_utc, sale$ts_utc)
  expect_identical(nrow(ledgr::ledgr_results(second, "fills")), 0L)
  opening <- second$config$opening
  expect_length(opening$positions, 0L)
  expect_identical(opening$cash, 1032)
  pending <- opening$carried$pending
  expect_identical(pending$quantity, 2)
  expect_identical(pending$posting_ts_utc, "2020-01-05T16:00:00Z")
  ledger <- ledgr::ledgr_results(second, "ledger")
  credit <- ledger[ledger$source %in% "corporate_action_cash", ]
  expect_identical(credit$source_fact_id, pending$fact_id)
  expect_identical(credit$entitled_quantity, 2)
  expect_identical(credit$late_arrival, TRUE)
  expect_identical(credit$ts_utc, day[8])
  expect_identical(credit$cash_delta, 1)
  equity <- do.call(rbind, lapply(unname(wf$test_runs), ledgr::ledgr_results, "equity"))
  expect_identical(equity$cash, c(1000, 1000, 1000, 1032, 1033, 1033))
  expect_identical(equity$equity, c(1026, 1028, 1030, 1032, 1033, 1033))
  # Each window names its own run (M1); every other column matches the single run.
  expect_identical(equity[-1L], ledgr::ledgr_results(single, "equity")[4:9, -1L])
})

# LDG-3364: adding a batch total instead of each credit changed the next window's trade.
test_that("same-pulse dividends give identical cash and decisions through the next handover", {
  day <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:11
  snapshot <- late_dividend_snapshot(day, 4:5, c(0.1, 0.2))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (ctx$ts_utc == "2020-01-10T16:00:00Z" && ctx$cash > 1000.3) c(AAA = 2) else ctx$hold()
  }, opening = ledgr::ledgr_opening(1000, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero())
  single <- ledgr::ledgr_run(exp, seed = 8L)
  on.exit(close(single), add = TRUE)
  grid <- ledgr::ledgr_grid_named(only = list(strategy = list()))
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-13", train_window = "3 days", test_window = "3 days")
  wf <- ledgr::ledgr_walk_forward(exp, grid, folds, ledgr::ledgr_rule_argmax("annualized_return"), seed = 8L)
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  runs <- wf$test_runs
  ledger <- ledgr::ledgr_results(single, "ledger")
  credit <- ledger[ledger$source %in% "corporate_action_cash", ]
  expect_identical(credit$source_fact_id, runs[[2]]$config$opening$carried$pending$fact_id)
  expect_identical(credit$ts_utc, day[c(8, 8)])
  expect_identical(credit$late_arrival, c(TRUE, TRUE))
  expect_identical(credit$entitled_quantity, c(1, 1))
  expect_identical(credit$cash_delta, c(0.1, 0.2))

  # Each effect rounds to double before the next addition. Only the ordered
  # result exceeds the threshold, so the day 10 decision buys at day 11 open.
  paid <- (1000 + 0.1) + 0.2
  cash <- c(rep(1000, 7), rep(paid, 3), rep(paid - 20, 2))
  equity <- ledgr::ledgr_results(single, "equity")
  expect_identical(equity$cash[8], paid)
  expect_identical(equity$cash, cash)
  expect_identical(equity$equity, cash + c(10:19, 40, 42))
  expect_identical(ledgr::ledgr_results(runs[[2]], "equity")$cash, c(1000, paid, paid))
  expect_identical(runs[[3]]$config$opening$cash, paid)
  expect_identical(ledgr::ledgr_sweep(exp, grid, seed = 8L)$final_equity, (paid - 20) + 42)

  for (bt in list(single, runs[[3]])) {
    events <- ledgr::ledgr_results(bt, "ledger")
    buy <- events[events$event_type == "FILL", ]
    diag <- ledgr::ledgr_results(bt, "diagnostics")
    expect_identical(diag$target[diag$stage == "decision" & diag$ts_utc == day[10]], 2)
    expect_identical(buy$side, "BUY")
    expect_identical(buy$qty, 1)
    expect_identical(buy$price, 20)
    expect_identical(buy$ts_utc, as.POSIXct("2020-01-11 09:30:00", tz = "UTC"))
    execution <- diag[diag$stage == "execution", ]
    expect_identical(execution$decision_ts_utc, day[10])
    expect_identical(execution$execution_ts_utc, buy$ts_utc)
    expect_identical(execution$event_seq, buy$event_seq)
  }

  # Openings and identifiers are local to each run. Keep the financial rows
  # in their original order and compare the entire test suffix.
  chain <- function(what) do.call(rbind, lapply(runs, ledgr::ledgr_results, what))
  financial <- function(x) {
    x[x$event_type == "FILL" | x$source %in% "corporate_action_cash",
      setdiff(names(x), c("run_id", "event_id", "event_seq"))]
  }
  decisions <- function(x) {
    x[x$stage == "decision" & x$ts_utc >= day[4],
      setdiff(names(x), c("run_id", "diagnostic_seq", "event_seq"))]
  }
  expect_identical(financial(chain("ledger")), financial(ledger))
  expect_identical(chain("equity")[-1L], equity[4:12, -1L])
  expect_identical(chain("availability")[-1L], ledgr::ledgr_results(single, "availability")[4:12, -1L])
  expect_identical(decisions(chain("diagnostics")), decisions(ledgr::ledgr_results(single, "diagnostics")))

  # Save the original before recovery to compare every rebuilt window.
  for (bt in c(list(single), runs)) {
    original <- ledgr::ledgr_results(bt, "equity")
    reopened <- ledgr::ledgr_run_open(snapshot, bt$run_id)
    tryCatch(expect_identical(ledgr::ledgr_results(reopened, "equity"), original),
      finally = close(reopened))
    rebuilt <- ledgr::ledgr_state_reconstruct(bt$run_id, ledgr:::get_connection(snapshot))$equity_curve
    expect_identical(rebuilt$cash, original$cash)
    expect_identical(rebuilt$equity, original$equity)
  }
})

# LDG-3364: a reversed scan and a batch total both round down at this boundary.
test_that("a late credit crossing 1024 follows the earlier credit in ledger order", {
  day <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:11
  snapshot <- late_dividend_snapshot(day, 4:5, c(0.07, 24))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(1000, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, seed = 8L)
  on.exit(close(bt), add = TRUE)
  ledger <- ledgr::ledgr_results(bt, "ledger")
  expect_identical(ledger$cash_delta[ledger$source %in% "corporate_action_cash"], c(0.07, 24))
  forward <- (1000 + 0.07) + 24
  expect_gt(forward, (1000 + 24) + 0.07)
  expect_gt(forward, 1000 + (0.07 + 24))
  expect_identical(ledgr::ledgr_results(bt, "equity")$cash[8], forward)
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
  withCallingHandlers({
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      signalCondition(structure(list(key = paste(ctx$run_id, ctx$ts_utc), value = c(entry_at = as.numeric(ctx$entry_at[["AAA"]]),
        exit_at = as.numeric(ctx$exit_at[["AAA"]]), since_entry = ctx$bars_since_entry[["AAA"]],
        since_exit = ctx$bars_since_exit[["AAA"]], entry_price = ctx$entry_price[["AAA"]])),
        class = c("decision_observed", "condition")))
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
    on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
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
  }, decision_observed = function(event) {
    seen[[event$key]] <- event$value })
})

test_that("a fold before any training selection runs no test and the next fold opens from the original opening", {
  # Flat training on days 1-3 has no finite Sharpe; from day 4 the strategy
  # holds one AAA. AAA closes and opens at 10 until day 4, then 11 to 16.
  snapshot <- availability_snapshot(list(AAA = c(10, 10, 10, 10, 11, 12, 13, 14, 15, 16)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = if (ctx$ts_utc >= "2020-01-04") 1 else 0),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-10", train_window = "3 days", test_window = "3 days")
  wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds, ledgr::ledgr_rule_argmax("sharpe_ratio"))
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  expect_identical(wf$status, "DONE")
  expect_identical(wf$folds$status, c("DONE", "DONE"))
  expect_identical(wf$folds$selection_source, c("none", "train"))
  expect_identical(is.na(wf$folds$test_run_id), c(TRUE, FALSE))
  copy <- copy_walk_snapshot(snapshot)
  on.exit(ledgr::ledgr_snapshot_close(copy), add = TRUE)
  expect_fold_test_slots(wf, 2L, live = TRUE)
  expect_fold_test_slots(ledgr::ledgr_walk_forward_open(snapshot, wf$session_id), 2L)
  expect_fold_test_slots(ledgr::ledgr_walk_forward_open(copy, wf$session_id), 2L)
  run <- wf$test_runs[[2]]
  # The none fold carried the original opening: one AAA bought on day 8 at 14.
  expect_identical(run$config$opening$cash, 1000)
  expect_identical(ledgr::ledgr_results(run, "fills")$price, 14)
  expect_identical(ledgr::ledgr_results(run, "equity")$equity, c(1000, 1000, 1001))
  text <- paste(capture.output(print(wf)), collapse = "\n")
  expect_match(text, "Fold selections: 1 from training, 0 from a previous fold, 1 without a candidate.", fixed = TRUE)
  expect_match(text, "1 fold(s) had no candidate yet and ran no test window.", fixed = TRUE)
  # The default is fail. Removing a previously bound nondefault policy changes identity.
  expect_identical(ledgr::ledgr_walk_forward_open(snapshot, wf$session_id)$no_selection, "previous")
  con <- ledgr:::get_connection(snapshot)
  meta <- DBI::dbGetQuery(con, "SELECT * FROM walk_forward_sessions")
  expect_identical(meta$no_selection, "previous")
  expect_error(DBI::dbExecute(con, "UPDATE walk_forward_sessions SET no_selection = NULL"), class = "duckdb_error")
  DBI::dbExecute(con, "UPDATE walk_forward_sessions SET no_selection = 'fail'")
  expect_error(ledgr::ledgr_walk_forward_open(snapshot, wf$session_id),
               class = "ledgr_walk_forward_invalid_session")
  DBI::dbExecute(con, "UPDATE walk_forward_sessions SET no_selection = 'previous'")
  # Under "fail" the session ends FAILED and its fold records no selection source.
  expect_error(ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds, ledgr::ledgr_rule_argmax("sharpe_ratio"),
    no_selection = "fail"), class = "ledgr_walk_forward_no_selection")
  failed <- DBI::dbGetQuery(con, paste("SELECT f.status, f.selection_source, s.status AS session_status, s.session_id FROM walk_forward_folds f",
    "JOIN walk_forward_sessions s USING (session_id) WHERE s.session_id <> ?"), params = list(wf$session_id))
  expect_identical(failed$status, "FAILED")
  expect_identical(failed$selection_source, NA_character_)
  expect_identical(failed$session_status, "FAILED")
  expect_identical(nrow(ledgr::ledgr_walk_forward_grid(snapshot, failed$session_id)), 1L)
})

test_that("later tests keep numeric and named ownership and readers refuse a fold gap", {
  days <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:14
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = cumsum(rep(1:3, 5)))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    c(AAA = as.numeric(ctx$ts_utc >= "2020-01-07" && ctx$ts_utc < "2020-01-10"))
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr::ledgr_folds_rolling(days[1L], days[15L] + 86399, "3 days", "3 days")
  wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
    ledgr::ledgr_rule_argmax("sharpe_ratio"))
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  expect_identical(wf$folds$selection_source, c("none", "none", "train", "previous"))
  copy <- copy_walk_snapshot(snapshot)
  on.exit(ledgr::ledgr_snapshot_close(copy), add = TRUE)
  reopened <- ledgr::ledgr_walk_forward_open(snapshot, wf$session_id)
  copied <- ledgr::ledgr_walk_forward_open(copy, wf$session_id)
  expect_fold_test_slots(wf, 3:4, live = TRUE)
  for (view in list(reopened, copied)) expect_fold_test_slots(view, 3:4)
  for (view in list(wf, reopened, copied)) {
    slots <- view$test_runs
    expect_null(slots[[2L]])
    expect_null(slots[["2"]])
    numeric_slot <- tryCatch(slots[[3L]], error = identity)
    named_slot <- slots[["3"]]
    expect_identical(numeric_slot, named_slot)
    expect_identical(if (inherits(named_slot, "ledgr_backtest")) named_slot$run_id else named_slot,
      wf$folds$test_run_id[3L])
    expect_true("2" %in% names(slots))
    expect_false("unknown" %in% names(slots))
    expect_null(slots[["unknown"]])
  }

  # Delete both the skipped middle fold and its children. The surviving
  # folds, evaluations and run links still agree with each other.
  expect_identical(ledgr::ledgr_walk_forward_scores(copy, wf$session_id), copied$scores)
  expect_identical(ledgr::ledgr_walk_forward_folds(copy, wf$session_id), copied$folds)
  expect_identical(ledgr::ledgr_candidate(wf, 3L, snapshot = copy)$provenance$walk_forward$fold_seq, 3L)
  ledgr::ledgr_snapshot_close(copy)
  con <- disposable_connection(copy$db_path)
  for (table in c("walk_forward_scores", "walk_forward_evaluations", "walk_forward_folds")) {
    expect_gt(DBI::dbExecute(con, paste("DELETE FROM", table, "WHERE fold_seq = 2")), 0)
  }
  DBI::dbDisconnect(con, shutdown = TRUE)
  for (reader in list(ledgr::ledgr_walk_forward_open, ledgr::ledgr_walk_forward_folds,
                      ledgr::ledgr_walk_forward_scores)) {
    expect_error(reader(copy, wf$session_id), "contiguous prefix", class = "ledgr_walk_forward_evidence_invalid")
  }
  expect_error(ledgr::ledgr_candidate(wf, 3L, snapshot = copy), "contiguous prefix",
    class = "ledgr_walk_forward_evidence_invalid")
})

test_that("a many-fold session print states status, criterion, counts and warnings first and one line per fold", {
  # Nine contiguous two-day test windows after four training days; every test
  # window is shorter than 90 days.
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 10 + (1:22) %% 5)),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$qty),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-22", train_window = "4 days", test_window = "2 days")
  wf <- ledgr::ledgr_walk_forward(exp, data.frame(qty = c(1, 2)), folds, ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  n <- nrow(wf$folds)
  expect_gte(n, 8L)
  withr::local_options(width = 80)
  lines <- capture.output(print(wf))
  expect_true(all(nchar(lines, type = "width") <= 80L))
  first <- function(pattern) match(TRUE, grepl(pattern, lines, fixed = TRUE))
  expect_identical(first("Status: DONE"), 4L)
  expect_lte(first("Selection metric: annualized_return, chosen on each fold's training window"), 20L)
  expect_lte(first(sprintf("Fold selections: %d from training, 0 from a previous fold, 0 without a candidate.", n)), 20L)
  expect_lte(first(sprintf("%d train evaluations attempted: %d done, 0 incomplete, 0 failed.", 2L * n, 2L * n)), 20L)
  expect_lte(first(sprintf("%d test runs attempted: %d done, 0 incomplete, 0 failed.", n, n)), 20L)
  expect_lte(first("Health warning: one or more test windows are shorter than 90 calendar days."), 20L)
  # Each visible fold shows its source, selected candidate and test value together.
  rows <- grep("^ +[0-9]+ DONE +train ", lines, value = TRUE)
  expect_length(rows, min(n, 10L))
  # Annualized returns print as signed percentages of the returned values.
  percent <- function(v) sprintf("%+.1f%%", 100 * v)
  for (k in seq_along(rows)) {
    expect_identical(strsplit(trimws(rows[[k]]), " +")[[1L]], c(as.character(k), "DONE", "train",
      percent(wf$degradation$train_metric_value[[k]]), percent(wf$degradation$test_metric_value[[k]]),
      wf$degradation$selected_candidate[[k]]))
  }
  # Below the fold table the print names the per-fold candidate route.
  after <- paste(lines[seq(max(grep("^ +[0-9]+ DONE +train ", lines)) + 1L, length(lines))], collapse = " ")
  expect_match(after, "x$candidate_comparison", fixed = TRUE)
  expect_s3_class(wf$candidate_comparison, "ledgr_candidate_comparison")
  # A promoted fold reports both scores in the same units.
  promoted <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(wf, fold_seq = 2L), run_id = "fold-two")
  on.exit(close(promoted), add = TRUE)
  walk <- ledgr::ledgr_promotion_context(promoted)$selected_candidate$provenance$walk_forward
  expect_true(sprintf("Scores:     annualized_return train %s, test %s", percent(walk$selected_train_metric_value),
    percent(walk$selected_test_metric_value)) %in% capture.output(print(ledgr::ledgr_promotion_context(promoted))))
  # A wide-character candidate label keeps the fold lines within 80 columns.
  wide <- wf
  wide$degradation$selected_candidate <- strrep("界", 45L)
  shown <- capture.output(print(wide))
  expect_true(all(nchar(shown, type = "width") <= 80L))
  expect_true(any(grepl("界\\.\\.\\.界", shown)))
})

# One AAA is bought on day 4 at 14 and carried; AAA is delisted on day 8
# under a refuse policy, so the second test window stops after day 7.
terminal_settlement_book <- function(outcome = "refuse") {
  snapshot <- availability_snapshot(list(AAA = c(10:17, rep(NA_real_, 4)), CLOCK = rep(1, 12)),
    families = list(availability_terminal("AAA", day = 8L, label = "delisted")),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    targets <- ctx$hold()
    if (ctx$ts_utc < "2020-01-08") targets[["AAA"]] <- 1
    targets
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  corporate_action_policy = ledgr::ledgr_corporate_actions(
    held_terminal_position = c(delisted = outcome, default = "last_permissible")))
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-12T23:59:59Z", train_window = "3 days", test_window = "3 days")
  list(snapshot = snapshot, exp = exp, folds = folds)
}

# LDG-3443: a lookup or open error used to publish FAILED over the prior
# scores even when the error itself reached the caller unchanged.
test_that("a later test refusal preserves the entire published study and closes earlier handles", {
  check <- function(outcome, status) {
    book <- terminal_settlement_book(outcome)
    s <- book$snapshot
    on.exit(ledgr::ledgr_snapshot_close(s))
    folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-10", train_window = "3 days", test_window = "3 days")
    evaluate <- function() {
      ledgr::ledgr_walk_forward(book$exp, data.frame(size = 1L), folds,
        ledgr::ledgr_rule_argmax("annualized_return"), seed = 8L)
    }
    first <- evaluate()
    close_walk_test_runs(first$test_runs)
    expect_identical(first$status, status)
    expect_identical(first$folds$status, c("DONE", status))
    expect_identical(sum(first$scores$window == "test"), 18L)
    id <- first$session_id
    ids <- first$folds$test_run_id
    con <- ledgr:::get_connection(s)
    grid <- ledgr::ledgr_walk_forward_grid(s, id)
    before <- walk_publication_rows(con, id)

    # Reuse rescores the same committed runs. Only session wall times may differ.
    executed <- published <- FALSE
    write <- ledgr:::ledgr_walk_forward_write_session
    local_mocked_bindings(
      ledgr_run_window = function(...) {
        executed <<- TRUE
        stop("unexpected test execution")
      },
      ledgr_walk_forward_write_session = function(...) {
        published <<- TRUE
        write(...)
      }, .package = "ledgr")
    retry <- evaluate()
    close_walk_test_runs(retry$test_runs)
    expect_true(published)
    expect_false(executed)
    expect_identical(retry$status, status)
    expect_identical(retry$folds$test_run_id, ids)
    expect_identical(retry$selected, first$selected)
    expect_identical(retry$scores, first$scores)
    expect_identical(ledgr::ledgr_walk_forward_grid(s, id), grid)
    original <- walk_publication_rows(con, id)
    after <- original
    before$walk_forward_sessions$created_at_utc <- after$walk_forward_sessions$created_at_utc <- NULL
    before$walk_forward_folds$selected_at_utc <- after$walk_forward_folds$selected_at_utc <- NULL
    expect_identical(after, before)

    view <- ledgr::ledgr_walk_forward_open(s, id)
    lookup <- ledgr:::ledgr_walk_forward_run_status
    open <- ledgr::ledgr_run_open
    for (stage in c("lookup", "open")) {
      published <- FALSE
      refusal <- simpleError(paste("second test refused at", stage))
      checked <- opened <- character()
      states <- list()
      error <- local({
        local_mocked_bindings(
          ledgr_walk_forward_run_status = function(exp, run_id) {
            checked <<- c(checked, run_id)
            if (stage == "lookup" && run_id == ids[2L]) stop(refusal)
            lookup(exp, run_id)
          },
          ledgr_run_open = function(snapshot, run_id, ...) {
            if (stage == "open" && run_id == ids[2L]) stop(refusal)
            test <- open(snapshot, run_id, ...)
            opened <<- c(opened, run_id)
            states[[length(states) + 1L]] <<- test$.state
            test
          }, .package = "ledgr")
        tryCatch(evaluate(), error = identity)
      })
      expect_identical(error, refusal)
      expect_identical(checked, ids)
      expect_identical(opened, ids[1L])
      expect_true(states[[1L]]$closed)
      expect_true(DBI::dbIsValid(con))
      expect_false(executed)
      expect_false(published)
      expect_identical(walk_publication_rows(con, id), original)
      expect_identical(ledgr::ledgr_walk_forward_open(s, id), view)
      expect_identical(ledgr::ledgr_walk_forward_grid(s, id), grid)
      expect_identical(ledgr::ledgr_walk_forward_scores(s, id), first$scores)
    }
  }
  check("last_permissible", "DONE")
  check("refuse", "PARTIAL")
})

test_that("an incomplete test run marks fold and session PARTIAL, ends the carry chain and withholds rate metrics", {
  book <- terminal_settlement_book()
  snapshot <- book$snapshot
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- book$exp
  folds <- book$folds
  expect_length(folds, 3L)
  wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds, ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  expect_identical(wf$status, "PARTIAL")
  # The third fold is never constructed.
  expect_identical(wf$folds$fold_seq, 1:2)
  expect_identical(wf$folds$status, c("DONE", "PARTIAL"))
  expect_length(wf$test_runs, 2L)
  expect_identical(wf$test_runs[[2]]$config$opening$cash, 986)
  test <- wf$scores[wf$scores$window == "test" & wf$scores$fold_seq == 2L, ]
  value <- stats::setNames(test$metric_value, test$metric_name)
  expect_identical(unique(test$status), "INCOMPLETE")
  expect_identical(unique(test$stop_reason), "terminal_settlement_unsupported")
  expect_identical(test$affected_instrument_ids[[1]], "AAA")
  # Rate metrics are withheld; prefix total return and drawdown stay, as in a run.
  expect_identical(unname(value[c("annualized_return", "volatility", "sharpe_ratio")]), rep(NA_real_, 3L))
  expect_identical(unname(value[c("total_return", "max_drawdown", "final_equity")]), c(0, 0, 1002))
  # The comparison shows the withheld held-out criterion on the selected row.
  picked <- wf$candidate_comparison[wf$candidate_comparison$fold_seq == 2L, ]
  expect_identical(c(picked$fold_status, picked$test_status, picked$test_score_state),
                   c("PARTIAL", "INCOMPLETE", "withheld"))
  expect_identical(picked$test_score, NA_real_)
  # Genuine withholding: no scoring error is recorded.
  expect_true(all(is.na(test$error_class) & is.na(test$error_msg)))
  expect_true("# Test scores: 1 observed, 1 withheld." %in% capture.output(print(wf$candidate_comparison)))
  text <- paste(capture.output(print(wf)), collapse = "\n")
  expect_match(text, "Status: PARTIAL", fixed = TRUE)
  expect_match(text, "2 test runs attempted: 1 done, 1 incomplete, 0 failed.", fixed = TRUE)
  # Reopening reads the stored session as it was and writes nothing.
  count <- function() {
    vapply(c("runs", "walk_forward_sessions", "walk_forward_folds", "walk_forward_evaluations", "walk_forward_scores"), function(table) {
      store_rows(snapshot$db_path, paste("SELECT COUNT(*) AS n FROM", table))$n
    }, 0)
  }
  ledgr::ledgr_snapshot_close(snapshot)
  before <- count()
  reopened <- ledgr::ledgr_walk_forward_open(snapshot, wf$session_id)
  for (field in c("status", "folds", "scores", "degradation", "candidate_comparison")) {
    expect_identical(reopened[[field]], wf[[field]], label = field)
  }
  expect_fold_test_slots(wf, 1:2, live = TRUE)
  expect_fold_test_slots(reopened, 1:2)
  expect_identical(count(), before)
  expect_error(ledgr::ledgr_walk_forward_open(snapshot, "no-such-session"), class = "ledgr_walk_forward_session_not_found")
  copy <- copy_walk_snapshot(snapshot)
  on.exit(ledgr::ledgr_snapshot_close(copy), add = TRUE)
  expect_fold_test_slots(ledgr::ledgr_walk_forward_open(copy, wf$session_id), 1:2)
  # LDG-3370: an intact first fold and matching session hash cannot vouch for
  # the second link if its registered binding changes.
  con <- disposable_connection(snapshot$db_path)
  id <- wf$test_runs[[2L]]$run_id
  DBI::dbExecute(con, "UPDATE runs SET snapshot_source = 'external', snapshot_locator = ? WHERE run_id = ?",
    params = list(normalizePath(tempdir(), winslash = "/"), id))
  expect_error(ledgr::ledgr_walk_forward_open(snapshot, wf$session_id), class = "ledgr_run_snapshot_mismatch")
  DBI::dbExecute(con, paste("UPDATE runs SET snapshot_source = 'embedded', snapshot_locator = NULL,",
    "snapshot_hash = 'other' WHERE run_id = ?"), params = list(id))
  expect_error(ledgr::ledgr_walk_forward_scores(snapshot, wf$session_id), class = "ledgr_run_snapshot_mismatch")
  expect_error(ledgr::ledgr_walk_forward_folds(snapshot, wf$session_id), class = "ledgr_run_snapshot_mismatch")
})

test_that("a recorded held-out scoring error is a failed score, never withheld, live and reopened", {
  book <- terminal_settlement_book()
  snapshot <- book$snapshot
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  # Metric production fails after the terminal check of the incomplete test
  # run; status, metrics and selection stay as the producer records them.
  terminal <- ledgr:::ledgr_backtest_terminal_evidence
  compute <- ledgr:::ledgr_compute_metrics
  wf <- local({
    local_mocked_bindings(ledgr_compute_metrics = function(bt, ...) {
      if (identical(terminal(bt)$status, "INCOMPLETE")) {
        rlang::abort("planted metric production failure", class = "planted_score_error")
      }
      compute(bt, ...)
    }, .package = "ledgr")
    ledgr::ledgr_walk_forward(book$exp, data.frame(row.names = 1), book$folds,
      ledgr::ledgr_rule_argmax("annualized_return"))
  })
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  expect_identical(wf$status, "PARTIAL")
  expect_identical(wf$folds$status, c("DONE", "PARTIAL"))
  test <- wf$scores[wf$scores$window == "test" & wf$scores$fold_seq == 2L, ]
  expect_identical(unique(test$status), "INCOMPLETE")
  expect_identical(unique(test$error_class), "planted_score_error")
  expect_identical(test$completion_status, rep("INCOMPLETE", 9L))
  expect_identical(test$metric_value, rep(NA_real_, 9L))
  ledgr::ledgr_snapshot_close(snapshot)
  reopened <- ledgr::ledgr_walk_forward_open(snapshot, wf$session_id)
  expect_identical(reopened$scores, wf$scores)
  for (cmp in list(wf$candidate_comparison, reopened$candidate_comparison)) {
    picked <- cmp[cmp$fold_seq == 2L, ]
    expect_identical(c(picked$fold_status, picked$test_status, picked$test_score_state),
                     c("PARTIAL", "INCOMPLETE", "failed"))
    expect_identical(picked$test_score, NA_real_)
    text <- capture.output(print(cmp))
    expect_true("# Test scores: 1 failed, 1 observed." %in% text)
    expect_false(any(grepl("withheld", text, fixed = TRUE)))
  }
  expect_identical(reopened$candidate_comparison, wf$candidate_comparison)
  copy <- copy_walk_snapshot(snapshot)
  on.exit(ledgr::ledgr_snapshot_close(copy), add = TRUE)
  expect_fold_test_slots(wf, 1:2, live = TRUE)
  expect_fold_test_slots(reopened, 1:2)
  expect_fold_test_slots(ledgr::ledgr_walk_forward_open(copy, wf$session_id), 1:2)
})

test_that("an interrupted session reopens PARTIAL with its completed fold", {
  snapshot <- availability_snapshot(list(AAA = as.numeric(10:18)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-10", train_window = "3 days", test_window = "3 days")
  e <- withr::with_options(list(ledgr.walk_forward_interrupt_after_completed_folds = 1L),
    tryCatch(ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
      ledgr::ledgr_rule_argmax("annualized_return")), interrupt = identity))
  expect_s3_class(e, "interrupt")
  session <- DBI::dbGetQuery(ledgr:::get_connection(snapshot), "SELECT session_id FROM walk_forward_sessions")$session_id
  expect_length(session, 1L)
  reopened <- ledgr::ledgr_walk_forward_open(snapshot, session)
  expect_identical(reopened$status, "PARTIAL")
  expect_identical(ledgr::ledgr_walk_forward_grid(snapshot, session)$params, list(list()))
  expect_identical(reopened$folds$fold_seq, 1L)
  expect_identical(reopened$folds$status, "DONE")
  expect_identical(as.vector(table(reopened$scores$window)), c(9L, 9L))
  copy <- copy_walk_snapshot(snapshot)
  on.exit(ledgr::ledgr_snapshot_close(copy), add = TRUE)
  expect_fold_test_slots(reopened, 1L)
  expect_fold_test_slots(ledgr::ledgr_walk_forward_open(copy, session), 1L)
  # LDG-3443: replay training but execute only the missing second test.
  executed <- character()
  window <- ledgr:::ledgr_run_window
  local_mocked_bindings(ledgr_run_window = function(..., run_id) {
    executed <<- c(executed, run_id)
    window(..., run_id = run_id)
  }, .package = "ledgr")
  resumed <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
    ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(close_walk_test_runs(resumed$test_runs), add = TRUE)
  expect_identical(resumed$status, "DONE")
  expect_identical(resumed$session_id, session)
  expect_identical(resumed$folds$test_run_id[1L], reopened$folds$test_run_id)
  expect_identical(executed, resumed$folds$test_run_id[2L])
  expect_identical(resumed$scores[resumed$scores$fold_seq == 1L, ], reopened$scores)
  expect_identical(as.vector(table(resumed$scores$window)), c(18L, 18L))
})

test_that("an interruption before a fold finishes publishes a named empty test list", {
  snapshot <- availability_snapshot(list(AAA = as.numeric(10:18)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-09T23:59:59Z", "3 days", "3 days")
  interruption <- structure(list(message = "before first fold", call = NULL), class = c("interrupt", "condition"))
  e <- local({
    local_mocked_bindings(ledgr_walk_forward_eval_fold = function(...) stop(interruption), .package = "ledgr")
    tryCatch(ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
      ledgr::ledgr_rule_argmax("annualized_return")), interrupt = identity)
  })
  expect_identical(e, interruption)
  session <- ledgr::ledgr_walk_forward_list(snapshot)
  expect_identical(session$status, "INTERRUPTED")
  copy <- copy_walk_snapshot(snapshot)
  on.exit(ledgr::ledgr_snapshot_close(copy), add = TRUE)
  for (s in list(snapshot, copy)) {
    opened <- ledgr::ledgr_walk_forward_open(s, session$session_id)
    expect_identical(opened$folds$fold_seq, integer())
    expect_identical(nrow(opened$scores), 0L)
    expect_fold_test_slots(opened, integer())
  }
})

test_that("failed invocation and failed scoring keep recorded IDs but expose no test handle", {
  for (stage in c("invocation", "scoring")) local({
    snapshot <- availability_snapshot(list(AAA = as.numeric(10:18)))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1),
      opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
    folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-09T23:59:59Z", "3 days", "3 days")
    expect_length(folds, 2L)
    states <- list()
    run_window <- ledgr:::ledgr_run_window
    score <- ledgr:::ledgr_compute_metrics
    close_run <- ledgr:::close.ledgr_backtest
    local_mocked_bindings(
      ledgr_run_window = function(..., run_id) {
        if (stage == "invocation" && grepl("_fold_2_", run_id, fixed = TRUE)) {
          rlang::abort("test invocation failed", class = "planted_test_failure")
        }
        run_window(..., run_id = run_id)
      },
      ledgr_compute_metrics = function(bt, ...) {
        if (stage == "scoring" && grepl("_fold_2_", bt$run_id, fixed = TRUE)) {
          rlang::abort("test scoring failed", class = "planted_test_failure")
        }
        score(bt, ...)
      },
      close.ledgr_backtest = function(con, ...) {
        close_run(con, ...)
        states[[con$run_id]] <<- con$.state
      }, .package = "ledgr")
    expect_error(ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
      ledgr::ledgr_rule_argmax("annualized_return")), class = "planted_test_failure")
    sessions <- ledgr::ledgr_walk_forward_list(snapshot)
    opened <- ledgr::ledgr_walk_forward_open(snapshot, sessions$session_id)
    expect_identical(opened$status, "FAILED")
    expect_identical(opened$folds$status, c("DONE", "FAILED"))
    ids <- opened$folds$test_run_id
    expect_match(ids[2L], "_fold_2_", fixed = TRUE)
    expect_setequal(names(states), if (stage == "scoring") ids else ids[1L])
    for (state in states) {
      expect_true(state$closed)
      expect_null(state$con)
    }
    if (stage == "scoring") {
      run <- ledgr::ledgr_run_open(snapshot, ids[2L])
      on.exit(close(run), add = TRUE)
      expect_identical(ledgr::ledgr_run_info(snapshot, run$run_id)$status, "DONE")
    } else {
      expect_error(ledgr::ledgr_run_open(snapshot, ids[2L]), class = "ledgr_run_not_found")
    }
    copy <- copy_walk_snapshot(snapshot)
    on.exit(ledgr::ledgr_snapshot_close(copy), add = TRUE)
    expect_fold_test_slots(opened, 1L)
    expect_fold_test_slots(ledgr::ledgr_walk_forward_open(copy, opened$session_id), 1L)
  })
})

# A continued window's last trade executes at the next open, outside equity.
test_that("recovery keeps a boundary fill outside the valued prefix on both clocks", {
  for (declared in c(FALSE, TRUE)) local({
    prices <- list(AAA = 10 + 1:10)
    s <- if (declared) availability_snapshot(prices) else
      ledgr::ledgr_snapshot_from_df(constant_bars(prices))
    on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
    exp <- ledgr::ledgr_experiment(s, function(ctx, params) {
      c(AAA = as.numeric(substr(ctx$ts_utc, 1, 10) >= "2020-01-07"))
    }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
    day <- function(k) as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (k - 1) + 57600 * declared
    folds <- ledgr:::ledgr_fold_list(list(
      ledgr::ledgr_fold(day(1), day(3), day(4), day(7), fold_seq = 1L),
      ledgr::ledgr_fold(day(4), day(7), day(8), day(10), fold_seq = 2L)
    ), constructor = list(type_id = "explicit"))
    wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds,
      ledgr::ledgr_rule_argmax("annualized_return"))
    on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
    bt <- wf$test_runs[[1L]]
    con <- ledgr:::get_connection(s)
    id <- bt$run_id
    fills <- ledgr::ledgr_run_fills(bt)
    expect_identical(fills$price, 18)
    expect_identical(summary(bt, what = "completion")$last_executed_ts_utc, day(8) - 23400 * declared)
    expect_identical(wf$test_runs[[2L]]$config$opening$cash, 982)
    # LDG-3446: a verified carry fill may execute beyond the scored close.
    pick <- ledgr::ledgr_candidate(wf, 1L)
    expect_identical(pick$row$requested_end_utc, day(7))
    expect_identical(pick$row$last_executed_ts_utc, day(8) - 23400 * declared)
    reopened <- ledgr::ledgr_walk_forward_open(s, wf$session_id)
    expect_identical(ledgr::ledgr_candidate(reopened, 1L)$row, pick$row)
    # A test label alone cannot authorize an arbitrary late execution.
    bad <- pick
    bad$row$last_executed_ts_utc <- bad$selection_view$last_executed_ts_utc <- day(10)
    expect_error(ledgr::ledgr_promote(exp, bad, "invalid"), class = "ledgr_invalid_sweep_candidate_input")
    read <- function() {
      DBI::dbGetQuery(con,
        "SELECT rowid, * FROM equity_curve WHERE run_id = ? ORDER BY ts_utc", params = list(id))
    }
    original <- read()
    expect_identical(original$equity, rep(1000, 4))
    for (damage in c("equal", "absent", "partial")) {
      if (damage != "equal") DBI::dbExecute(con, paste("DELETE FROM equity_curve WHERE run_id = ?",
        if (damage == "partial") "AND ts_utc >= TIMESTAMP '2020-01-07'" else ""), params = list(id))
      state <- ledgr::ledgr_state_reconstruct(id, con)
      expect_identical(state$positions$qty, 0)
      expect_identical(state$cash$cash, rep(1000, 4))
      expect_identical(read()[-1L], original[-1L])
      if (damage == "equal") expect_identical(read(), original)
      expect_identical(ledgr::ledgr_run_fills(bt), fills)
    }
  })
})

# Each named candidate buys one share of its asset on day 6 and holds it. AAA
# (flat) and DDD are delisted on day 10 under a refusing policy, so their
# day 6-10 windows stop INCOMPLETE; CCC's bankruptcy settles at the last
# permissible price (one assumed terminal outcome); "none" stays flat and
# "boom" raises. Nothing trades before day 6 or after day 10.
comparison_states_book <- function() {
  na <- rep(NA_real_, 10)
  terminal <- ledgr::ledgr_facts_lifetime(data.frame(instrument_id = c("AAA", "CCC", "DDD"),
    effective_from = as.POSIXct("2020-01-10 16:00:00", tz = "UTC"),
    knowledge_time = as.POSIXct("2020-01-10 15:59:59", tz = "UTC"),
    assertion = "known_inactive", terminal_event = c("delisted", "bankruptcy", "delisted")))
  snapshot <- availability_snapshot(list(AAA = c(rep(10, 10), na),
    BBB = c(rep(10, 6), 11, 13, 14, 17, rep(17, 10)), CCC = c(rep(30, 6), 29, 27, 28, 25, na),
    DDD = c(rep(20, 6), 21, 23, 22, 24, na)), families = list(terminal), venue_id = "V",
    knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    t <- ctx$hold()
    if (params$asset == "boom") stop("planted training failure")
    if (params$asset != "none" && substr(ctx$ts_utc, 1L, 10L) == "2020-01-06") t[[params$asset]] <- 1
    t
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  corporate_action_policy = ledgr::ledgr_corporate_actions(
    held_terminal_position = c(delisted = "refuse", default = "last_permissible")))
  assets <- c("AAA", "BBB", "CCC", "DDD", "none", "boom")
  grid <- do.call(ledgr::ledgr_grid_named,
    stats::setNames(lapply(assets, function(a) list(strategy = list(asset = a))), assets))
  list(snapshot = snapshot, exp = exp, grid = grid)
}

# LDG-3448: otherwise valid sessions admitted numeric rates on stopped evaluations.
test_that("a stale rate on a stopped alternative or test refuses the whole session", {
  check <- function(role) {
    if (role == "train") {
      book <- comparison_states_book()
      folds <- ledgr::ledgr_folds_rolling("2020-01-06", "2020-01-15T23:59:59Z", "5 days", "5 days")
      grid <- data.frame(asset = c("BBB", "DDD"))
    } else {
      book <- terminal_settlement_book()
      folds <- book$folds
      grid <- data.frame(row.names = 1)
    }
    s <- book$snapshot
    on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
    wf <- ledgr::ledgr_walk_forward(book$exp, grid, folds, ledgr::ledgr_rule_argmax("annualized_return"))
    invisible(lapply(wf$test_runs, close))
    id <- wf$session_id
    rows <- wf$scores[wf$scores$window == role & wf$scores$status == "INCOMPLETE", ]
    expect_identical(nrow(rows), 9L)
    # The producer and the projection join must reject the same damage.
    wide <- rows[1L, setdiff(names(rows), c("metric_name", "metric_value"))]
    wide[rows$metric_name] <- as.list(rows$metric_value)
    expect_error(ledgr:::ledgr_walk_forward_split_scores(wide[setdiff(names(wide), "volatility")]),
      class = "ledgr_walk_forward_evidence_invalid")
    wide$annualized_return <- Inf
    expect_error(ledgr:::ledgr_walk_forward_split_scores(wide), class = "ledgr_walk_forward_evidence_invalid")
    # Two evaluations, one projected metric each, in reverse order.
    pair <- wf$scores[wf$scores$metric_name == "volatility", ]
    pair <- pair[c(which(pair$status == "INCOMPLETE"), which(pair$status == "DONE")[1L]), ]
    ev <- pair[setdiff(names(pair), c("metric_name", "metric_value"))]
    met <- pair[2:1, c("session_id", "fold_seq", "window", "candidate_key", "metric_name", "metric_value")]
    met$metric_value <- c(0, NA_real_)
    expect_identical(ledgr:::ledgr_walk_forward_join_scores(ev, met)$metric_value, c(0, NA_real_))
    met$metric_value[2] <- NaN
    expect_error(ledgr:::ledgr_walk_forward_join_scores(ev, met), class = "ledgr_walk_forward_evidence_invalid")

    # Fold one is extractable even when a later test stopped.
    expect_no_error(ledgr::ledgr_candidate(wf, 1L))
    db <- ledgr:::get_connection(s)
    sql <- paste('UPDATE walk_forward_scores SET metric_value = CAST(? AS DOUBLE)',
                 'WHERE session_id = ? AND fold_seq = ? AND "window" = ? AND candidate_key = ? AND metric_name = ?')
    stale <- c(annualized_return = "0", volatility = "Inf", sharpe_ratio = "NaN")
    for (metric in names(stale)) {
      key <- list(id, rows$fold_seq[[1]], role, rows$candidate_key[[1]], metric)
      expect_identical(DBI::dbExecute(db, sql, params = c(list(stale[[metric]]), key)), 1)
      for (read in list(ledgr::ledgr_walk_forward_open, ledgr::ledgr_walk_forward_scores,
                        ledgr::ledgr_walk_forward_folds)) {
        expect_error(read(s, id), class = "ledgr_walk_forward_evidence_invalid")
      }
      expect_error(ledgr::ledgr_candidate(wf, 1L), class = "ledgr_walk_forward_evidence_invalid")
      original <- rows$metric_value[rows$metric_name == metric]
      expect_identical(DBI::dbExecute(db, sql, params = c(list(original), key)), 1)
    }
    expect_identical(ledgr::ledgr_walk_forward_scores(s, id), wf$scores)
  }
  check("train")
  check("test")
})

# LDG-3448: flat and varying stopped training previously disagreed on Sharpe availability.
test_that("the candidate comparison keeps every score state, selection source and qualifier on live and reopened rows", {
  book <- comparison_states_book()
  s <- book$snapshot
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  run <- function(folds, metric) {
    wf <- ledgr::ledgr_walk_forward(book$exp, book$grid, folds, ledgr::ledgr_rule_argmax(metric))
    on.exit(close_walk_test_runs(wf$test_runs))
    expect_identical(ledgr::ledgr_walk_forward_open(s, wf$session_id)$candidate_comparison, wf$candidate_comparison)
    wf
  }
  at <- function(wf, k, label) {
    x <- wf$candidate_comparison
    x[x$fold_seq == k & x$candidate_label == label, ]
  }
  score <- function(wf, k, label, metric) {
    x <- wf$scores
    x$metric_value[x$window == "train" & x$fold_seq == k & x$candidate_label == label & x$metric_name == metric]
  }
  states <- function(wf, k, labels) vapply(labels, function(l) at(wf, k, l)$train_score_state, "")
  labels <- c("AAA", "BBB", "CCC", "DDD", "none", "boom")

  # Unseeded rolling folds: none, then a training selection, then previous.
  rolling <- run(ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-20T23:59:59Z",
    train_window = "5 days", test_window = "5 days"), "sharpe_ratio")
  cmp <- rolling$candidate_comparison
  expect_identical(nrow(cmp), 18L)
  expect_identical(rolling$folds$selection_source, c("none", "train", "previous"))
  quiet <- c(AAA = "undefined", BBB = "undefined", CCC = "undefined", DDD = "undefined", none = "undefined", boom = "failed")
  expect_identical(states(rolling, 1L, labels), quiet)
  expect_identical(states(rolling, 3L, labels), quiet)
  expect_identical(states(rolling, 2L, labels), c(AAA = "withheld", BBB = "observed", CCC = "observed",
    DDD = "withheld", none = "undefined", boom = "failed"))
  expect_identical(vapply(labels, function(l) at(rolling, 2L, l)$train_status, ""),
    c(AAA = "INCOMPLETE", BBB = "DONE", CCC = "DONE", DDD = "INCOMPLETE", none = "DONE", boom = "FAILED"))
  for (l in c("BBB", "CCC", "DDD")) expect_identical(at(rolling, 2L, l)$train_score, score(rolling, 2L, l, "sharpe_ratio"))
  for (label in c("AAA", "DDD")) {
    expect_identical(at(rolling, 2L, label)$train_score, NA_real_)
    for (rate in c("annualized_return", "volatility", "sharpe_ratio")) {
      expect_identical(score(rolling, 2L, label, rate), NA_real_)
    }
  }
  # DDD buys at 21 on day 7. The last valued price is 22 on day 9.
  expect_identical(score(rolling, 2L, "DDD", "final_equity"), 1001)
  expect_identical(score(rolling, 2L, "AAA", "total_return"), 0)
  # The none fold selects nothing and has no test.
  expect_false(any(cmp$selected[cmp$fold_seq == 1L]))
  expect_identical(unique(cmp$selection_source[cmp$fold_seq == 1L]), "none")
  expect_identical(unique(cmp$test_score_state[cmp$fold_seq == 1L]), "no_test")
  picked <- cmp[cmp$selected, ]
  expect_identical(picked$candidate_label, c("BBB", "BBB"))
  expect_identical(picked$selection_state, c("observed", "previous"))
  expect_identical(picked$selection_score, c(score(rolling, 2L, "BBB", "sharpe_ratio"), NA_real_))
  expect_identical(picked$source_fold_seq, c(2L, 2L))
  # A flat held-out window has no defined Sharpe ratio.
  expect_identical(picked$test_status, c("DONE", "DONE"))
  expect_identical(picked$test_score_state, c("undefined", "undefined"))

  # A filtered view keeps its qualifiers; one row rests on an assumed
  # terminal outcome, the other has no valuation evidence.
  view <- cmp[cmp$fold_seq == 2L & cmp$candidate_label %in% c("CCC", "boom"), ]
  fold <- rolling$folds[rolling$folds$fold_seq == 2L, ]
  flags <- c("valuation_state", "frozen_instrument_sessions", "max_frozen_equity_weight",
             "frozen_at_end_value", "assumed_terminal_outcomes")
  flag_types <- c("character", "integer", "numeric", "numeric", "integer")
  role <- function(prefix) {
    stats::setNames(c("character", "character", flag_types, "numeric", "character"),
      paste0(prefix, c("candidate_key", "status", flags, "score", "score_state")))
  }
  schema <- c(session_id = "character", fold_seq = "integer", fold_id = "character",
    train_start_utc = "POSIXct", train_end_utc = "POSIXct", test_start_utc = "POSIXct", test_end_utc = "POSIXct",
    opening_state_policy = "character", selection_source = "character", selection_metric = "character",
    fold_status = "character", candidate_label = "character", params_hash = "character",
    feature_params_hash = "character", selected = "logical", source_fold_seq = "integer",
    selection_score = "numeric", selection_state = "character", test_run_id = "character",
    role("train_"), role("test_"))
  evidence <- rolling$scores[rolling$scores$window == "train" & rolling$scores$fold_seq == 2L &
    rolling$scores$metric_name == "sharpe_ratio", ]
  for (v in list(view, head(view, 1L))) {
    expect_s3_class(v, "ledgr_candidate_comparison")
    # The ordered schema, with no parameter payload or other list column.
    expect_identical(vapply(v, function(x) class(x)[[1L]], ""), schema)
    expect_false(any(vapply(v, is.list, TRUE)))
    expect_true(all(v$selection_metric == "sharpe_ratio"))
    expect_true(all(v$opening_state_policy == "carry_test_state"))
    for (b in c("train_start_utc", "train_end_utc", "test_start_utc", "test_end_utc")) {
      expect_identical(v[[b]], rep(fold[[b]], nrow(v)))
      expect_identical(attr(v[[b]], "tzone"), "UTC")
    }
    expect_false(anyNA(v$train_score_state) || anyNA(v$test_score_state))
    # Both role groups: training flags as scored, no test flags on alternatives.
    for (i in seq_len(nrow(v))) {
      e <- evidence[evidence$candidate_label == v$candidate_label[i], ]
      expect_identical(nrow(e), 1L)
      for (f in flags) {
        expect_identical(v[[paste0("train_", f)]][i], e[[f]])
        expect_identical(v[[paste0("test_", f)]][i], e[[f]][NA_integer_])
      }
    }
  }
  ccc <- view[view$candidate_label == "CCC", ]
  boom <- view[view$candidate_label == "boom", ]
  expect_identical(ccc$train_valuation_state, "current")
  expect_identical(ccc$train_assumed_terminal_outcomes, 1L)
  expect_identical(c(boom$train_valuation_state, boom$train_frozen_instrument_sessions,
    boom$train_max_frozen_equity_weight, boom$train_frozen_at_end_value, boom$train_assumed_terminal_outcomes),
    rep(NA_character_, 5L))
  text <- capture.output(print(view))
  expect_true(all(c("# 2 row(s) in 1 fold(s); 0 selected (by source: none).",
    "# Criterion: sharpe_ratio. Opening: carry_test_state.",
    "# Train bounds: 2020-01-06..2020-01-10.", "# Test bounds: 2020-01-11..2020-01-15.",
    "# Train scores: 1 failed, 1 observed.", "# Test scores: 2 no_test.",
    "# Exact training ties select the lowest candidate key.",
    "# Scores use each window's own opening equity; returns are not compounded.") %in% text))
  expect_true("# 1 row(s) in 1 fold(s); 0 selected (by source: none)." %in% capture.output(print(head(view, 1L))))
  # Counts cover every row received, before the display shows three.
  text <- capture.output(print(cmp, n = 3))
  expect_true(all(c("# 18 row(s) in 3 fold(s); 2 selected (by source: 1 previous, 1 train).",
    "# Train scores: 3 failed, 2 observed, 11 undefined, 2 withheld.",
    "# Test scores: 16 no_test, 2 undefined.") %in% text))
  expect_true(any(grepl("15 more rows", text, fixed = TRUE)))
  # Material valuation warnings, counted from every row received and worded
  # as the walk-forward print words them, sit within the first 20 lines at
  # 80 columns, live and reopened, in a filtered and a truncated view.
  first_screen <- function(x, ...) {
    withr::local_options(width = 80)
    lines <- capture.output(print(x, ...))
    expect_true(all(nchar(lines, type = "width") <= 80L))
    paste(sub("^# ( {2})?", "", head(lines, 20L)), collapse = " ")
  }
  warning_for <- function(x, prefix, noun) {
    done <- x[[paste0(prefix, "status")]] %in% "DONE"
    frozen <- sum(done & x[[paste0(prefix, "valuation_state")]] %in% "frozen")
    assumed <- sum(done & x[[paste0(prefix, "assumed_terminal_outcomes")]] > 0L, na.rm = TRUE)
    if (!frozen && !assumed) return(character())
    sprintf("Of the done %s, %d froze a holding and %d used an assumed terminal outcome; see %svaluation_state and %sassumed_terminal_outcomes.",
            noun, frozen, assumed, prefix, prefix)
  }
  walk_print <- paste(capture.output(print(rolling)), collapse = " ")
  reopened_cmp <- ledgr::ledgr_walk_forward_open(s, rolling$session_id)$candidate_comparison
  for (full in list(cmp, reopened_cmp)) {
    filtered <- full[full$fold_seq == 2L & full$candidate_label %in% c("CCC", "boom"), ]
    expected <- warning_for(full, "train_", "train evaluations")
    expect_identical(expected, paste("Of the done train evaluations, 0 froze a holding and 1 used an assumed",
      "terminal outcome; see train_valuation_state and train_assumed_terminal_outcomes."))
    expect_identical(warning_for(full, "test_", "test runs"), character())
    # The parent print states the same counts in the same words.
    expect_true(grepl(sub("see train_valuation_state and train_", "see valuation_state and ", expected),
                      gsub(" +", " ", walk_print), fixed = TRUE))
    for (screen in list(first_screen(filtered), first_screen(full, n = 3))) {
      expect_true(grepl(expected, screen, fixed = TRUE))
      expect_false(grepl("Of the done test runs", screen, fixed = TRUE))
    }
    # A comparison without such rows states none.
    expect_false(grepl("Of the done", first_screen(full[full$candidate_label != "CCC", ]), fixed = TRUE))
  }

  # One fold over days 6-15 by annualized return: a flat candidate scores
  # an observed zero in training and the flat held-out window scores zero;
  # incomplete training withholds annualized return.
  single <- ledgr:::ledgr_fold_list(list(ledgr::ledgr_fold("2020-01-06", "2020-01-10T23:59:59Z",
    "2020-01-11", "2020-01-15T23:59:59Z", fold_seq = 1L)), constructor = list(type_id = "explicit"))
  annual <- run(single, "annualized_return")
  expect_identical(states(annual, 1L, labels), c(AAA = "withheld", BBB = "observed", CCC = "observed",
    DDD = "withheld", none = "observed", boom = "failed"))
  expect_identical(at(annual, 1L, "none")$train_score, 0)
  expect_identical(c(at(annual, 1L, "AAA")$train_score, at(annual, 1L, "DDD")$train_score), c(NA_real_, NA_real_))
  best <- at(annual, 1L, "BBB")
  expect_true(best$selected)
  expect_identical(best$test_score, 0)
  expect_identical(best$test_score_state, "observed")

  volatility <- run(single, "volatility")
  expect_identical(states(volatility, 1L, c("AAA", "DDD", "none")),
                   c(AAA = "withheld", DDD = "withheld", none = "observed"))
  expect_identical(at(volatility, 1L, "none")$train_score, 0)
  # No trade closed in these windows. Only a complete sample establishes undefined.
  trades <- run(single, "avg_trade")
  expect_identical(states(trades, 1L, c("AAA", "DDD", "none")),
                   c(AAA = "unknown", DDD = "unknown", none = "undefined"))

  # Anchored folds grow the training window from one start.
  anchored <- run(ledgr::ledgr_folds_anchored("2020-01-01", "2020-01-20T23:59:59Z",
    train_window_initial = "5 days", test_window = "5 days"), "sharpe_ratio")
  grown <- anchored$candidate_comparison
  expect_identical(nrow(grown), 18L)
  expect_length(unique(grown$train_start_utc), 1L)
  expect_identical(grown$train_score[grown$train_status == "INCOMPLETE"], rep(NA_real_, 4L))
  expect_identical(anchored$folds$selection_source, c("none", "train", "train"))
  expect_identical(grown$source_fold_seq[grown$selected], c(2L, 3L))
  expect_identical(states(anchored, 3L, labels), c(AAA = "withheld", BBB = "observed", CCC = "observed",
    DDD = "withheld", none = "undefined", boom = "failed"))
})

# Regression for LDG-3430. Candidate comparison print dropped intraday fold bounds.
test_that("the candidate comparison print keeps intraday fold bounds within 80 columns", {
  s <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = as.numeric(10:18))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) {
    t <- ctx$flat()
    t[] <- 1
    t
  }, opening = ledgr::ledgr_opening(100), cost_model = ledgr::ledgr_cost_zero())
  timed <- ledgr::ledgr_fold("2020-01-01T10:00:00Z", "2020-01-03T16:30:00Z",
    "2020-01-04T15:15:00Z", "2020-01-08T16:45:00Z")
  wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1),
    ledgr:::ledgr_fold_list(list(timed), constructor = list(type_id = "explicit")),
    ledgr::ledgr_rule_argmax("annualized_return"))
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  cmp <- wf$candidate_comparison
  expect_identical(cmp$train_start_utc, as.POSIXct("2020-01-01 10:00:00", tz = "UTC"))
  expect_identical(cmp$test_end_utc, as.POSIXct("2020-01-08 16:45:00", tz = "UTC"))
  withr::local_options(width = 80)
  text <- capture.output(print(cmp))
  expect_true(all(c("# Train bounds: 2020-01-01T10:00:00Z..2020-01-03T16:30:00Z.",
    "# Test bounds: 2020-01-04T15:15:00Z..2020-01-08T16:45:00Z.") %in% text))
  expect_true(all(nchar(text) <= 80L))
})
