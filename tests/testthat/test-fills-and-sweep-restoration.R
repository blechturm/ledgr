# contracts.md#contract-result-fills-and-sweep-restoration, and the run-level dust
# cleanup of contracts.md#contract-execution-fills-and-lots
# Independent FIFO arithmetic, including the pilot-routed LTB-1077 reversal.

test_that("fills eagerly retain their full schema even when no fill occurred", {
  flat <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) ctx$flat())
  bought <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) c(AAA = 1))
  empty <- ledgr::ledgr_run_fills(flat)
  filled <- ledgr::ledgr_run_fills(bought)
  expect_identical(names(formals(ledgr::ledgr_run_fills)), "bt")
  expect_s3_class(empty, "tbl_df")
  expect_identical(names(empty), names(filled))
  expect_identical(nrow(empty), 0L)
  expect_type(empty$qty, "double")
  expect_type(empty$fee, "double")
  expect_type(empty$action, "character")
  expect_identical(filled$action, "OPEN")
  expect_identical(filled$realized_pnl, 0)
  expect_identical(filled$recording_pulse_ts_utc, filled$ts_utc)
  # The same columns and values as ledgr_results(bt, "fills"): run_id first,
  # typed character, the run's ID, also with no rows.
  columns <- function(x) stats::setNames(lapply(names(x), function(k) x[[k]]), names(x))
  for (case in list(list(flat, empty), list(bought, filled))) {
    expect_identical(columns(case[[2L]]), columns(ledgr::ledgr_results(case[[1L]], "fills")))
    expect_identical(names(case[[2L]])[[1L]], "run_id")
    expect_identical(case[[2L]]$run_id, rep(case[[1L]]$run_id, nrow(case[[2L]])))
  }
  expect_type(empty$run_id, "character")
})

test_that("reversal legs split source fees and realize their own gross FIFO P&L", {
  bt <- result_backtest(list(A = c(10, 10, 10), B = c(20, 20, 20)), function(ctx, params) ctx$flat())
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = bt$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  time <- as.POSIXct("2020-01-01", tz = "UTC") + 1:6
  # A: long 100 @10, reverse by selling 250 @12 fee10, cover 150 @11.
  # B: two half-unit lots @20/24, close 0.75 @28 -> 4 + 1 = 5.
  rows <- ledgr:::ledgr_accounting_rows(event_id = paste0("manual-", 1:6), run_id = bt$run_id,
    ts_utc = time, event_type = "FILL", instrument_id = c("A", "B", "B", "A", "B", "A"),
    side = c("BUY", "BUY", "BUY", "SELL", "SELL", "BUY"), qty = c(100, 0.5, 0.5, 250, 0.75, 150),
    price = c(10, 20, 24, 12, 28, 11), fee = c(0, 0, 0, 10, 0, 0),
    cash_delta = c(-1000, -10, -12, 2990, 21, -1650), position_delta = c(100, 0.5, 0.5, -250, -0.75, 150),
    event_seq = 1:6)
  DBI::dbAppendTable(con, "ledger_events", rows)
  fills <- ledgr::ledgr_run_fills(bt)
  a <- fills[fills$instrument_id == "A", ]
  expect_identical(a$action, c("OPEN", "CLOSE", "OPEN", "CLOSE"))
  expect_identical(a$qty, c(100, 100, 150, 150))
  expect_identical(a$fee, c(0, 4, 6, 0))
  expect_identical(a$realized_pnl, c(0, 200, 0, 150))
  expect_identical(fills$realized_pnl[fills$instrument_id == "B"], c(0, 0, 5))
  memory <- ledgr:::ledgr_fills_from_events(rows, pulses_posix = time)
  expect_identical(memory$realized_pnl, fills$realized_pnl)
  expect_identical(memory$fee, fills$fee)
  expect_identical(sum(a$fee), 10)
})

test_that("sweep review restores ranked risk lineage and leaves presentation top lineage free", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$qty),
    opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero(),
    risk_chain = ledgr::ledgr_risk_long_only())
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list(qty = 1)),
    two = list(strategy = list(qty = 2))))
  review <- ledgr::ledgr_sweep_review(sweep, -total_return, n = 1)
  expect_s3_class(review$ranked, "ledgr_sweep_results")
  expect_identical(review$ranked$candidate_id, c("two", "one"))
  for (key in c("risk_chain_hash", "risk_plan", "sweep_id")) {
    expect_identical(attr(review$ranked, key), attr(sweep, key))
    expect_null(attr(review$top, key))
  }
  plain <- tibble::as_tibble(sweep)
  attr(plain, "risk_chain_hash") <- NULL
  attr(plain, "risk_plan") <- NULL
  plain_review <- ledgr::ledgr_sweep_review(plain, -total_return)
  expect_null(attr(plain_review$ranked, "risk_chain_hash"))
  expect_null(attr(plain_review$ranked, "risk_plan"))
  selected <- sweep[2L, ]
  expect_identical(ledgr::ledgr_candidate(selected, 1L)$candidate_id, "two")
  expect_identical(attr(selected, "risk_chain_hash"), attr(sweep, "risk_chain_hash"))
  # H30: review$top is presentation only, and review leaves its source
  # sweep unchanged, in memory and reopened.
  ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = "reviewed")
  reopened <- ledgr::ledgr_sweep_open(snapshot, "reviewed")
  for (source in list(sweep, reopened)) {
    untouched <- source
    review <- ledgr::ledgr_sweep_review(source, -total_return, n = 1)
    expect_identical(source, untouched)
    expect_identical(review$top$candidate_id, "two")
    expect_error(ledgr::ledgr_candidate(review$top, 1L), class = "ledgr_invalid_sweep_candidate_input")
    expect_identical(ledgr::ledgr_candidate(review$ranked, 1L)$candidate_id, "two")
  }
})

test_that("a review choice preserves the full ordered population and its promotion audit", {
  s <- availability_snapshot(list(A = 10:16, B = c(30, 30, 31, rep(NA_real_, 4))),
    families = list(availability_terminal("B", 4L, "delisted")))
  on.exit(ledgr::ledgr_snapshot_close(s))
  exp <- ledgr::ledgr_experiment(s, function(ctx, params) {
    signalCondition(structure(list(), class = c("strategy_called", "condition")))
    c(A = params$a, B = params$b)
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  features = ledgr::ledgr_feature_map(average = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))),
  corporate_action_policy = ledgr::ledgr_corporate_actions(
    held_terminal_position = c(delisted = "refuse", default = "last_permissible")))
  grid <- ledgr::ledgr_grid_cross(features = ledgr::ledgr_feature_grid(n = 2L),
    strategy = data.frame(a = c(0, 1, 2, 0), b = c(0, 0, 0, 1)))
  sweep <- ledgr::ledgr_sweep(exp, grid, seed = 8L)
  expect_identical(sweep$status, c(rep("DONE", 3), "INCOMPLETE"))
  ledgr::ledgr_sweep_save(sweep, s, "review")
  reopened <- ledgr::ledgr_sweep_open(s, "review")
  plain <- tibble::new_tibble(lapply(sweep, identity), nrow = nrow(sweep))
  calls <- 0L
  key <- function(i) {
    calls <<- calls + 1L
    c("b", "b", "a")[i]
  }
  promote <- function(candidate, id) {
    run <- ledgr::ledgr_promote(exp, candidate, id)
    on.exit(close(run))
    ledgr::ledgr_promotion_context(run)
  }
  for (source in list(sweep, reopened, plain)) {
    review <- ledgr::ledgr_sweep_review(source, key(candidate_row), n = 1L)
    expect_identical(review$ranked$candidate_row, c(3L, 1L, 2L))
    expect_identical(review$top$candidate_row, 3L)
    if (identical(source, plain)) {
      expect_setequal(names(attributes(review$ranked)), c("names", "row.names", "class"))
    }
    id <- source$candidate_id[1L]
    select <- function(x, which) suppressMessages(ledgr::ledgr_candidate(x, which))
    ranked <- select(review$ranked, 2L)
    position <- select(review, 2)
    by_id <- select(review, id)
    expect_identical(position, ranked)
    expect_identical(by_id, select(review$ranked, id))
    expect_identical(position, by_id)
    expect_identical(position$selected_position, 2L)
    expect_identical(position$candidate_row, 1L)
    expect_identical(position$feature_params, list(n = 2L))
    expect_identical(position$execution_seed, source$execution_seed[1L])
    expect_identical(is.null(position$sweep_meta), identical(source, plain))
    expect_true(is.na(position$row$sharpe_ratio))
    original <- select(source, id)
    expect_identical(original$selected_position, 1L)
    expect_identical(ledgr::ledgr_candidate_reproduction_key(position),
                     ledgr::ledgr_candidate_reproduction_key(original))
    run_id <- paste0("ranked", calls)
    audit <- promote(ranked, run_id)
    expect_identical(audit$selected_position, 2L)
    expect_identical(vapply(audit$candidate_summary, `[[`, "", "candidate_id"),
                     source$candidate_id[c(3L, 1L, 2L)])
    withCallingHandlers({
      expect_identical(promote(position, run_id), audit)
      expect_identical(promote(by_id, run_id), audit)
      expect_error(promote(original, run_id), class = "ledgr_selection_conflict")
    }, strategy_called = function(e) fail("Retry executed the strategy"))
    expect_identical(ledgr::ledgr_run_promotion_context(exp, run_id), audit)
  }
  expect_identical(calls, 3L)
})

# LCL-0488 (run level): lots of 0.1, 0.2 and 0.3 units close with two sales
# of 0.3; the float residue of the first sale must not survive as a lot.
test_that("fractional lots closed by two sales leave a flat position on both clocks, also on reopening and reconstruction", {
  for (clock in c("bar_native", "declared_sessions")) {
    snapshot <- if (clock == "bar_native") {
      ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(10, 6))), db_path = tempfile(fileext = ".duckdb"))
    } else {
      availability_snapshot(list(AAA = rep(10, 6)), venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
    }
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      k <- ctx$state$k + 1L
      ledgr::ledgr_strategy_result(c(AAA = c(0.1, 0.3, 0.6, 0.3, 0, 0)[[k]]), k = k)
    }, portfolio_state = list(k = 0L), opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
    run <- ledgr::ledgr_run(exp, run_id = clock)
    fills <- ledgr::ledgr_results(run, "fills")
    expect_identical(fills$action, c("OPEN", "OPEN", "OPEN", "CLOSE", "CLOSE"), label = clock)
    expect_identical(fills$realized_pnl, rep(0, 5L))
    expect_identical(unique(ledgr::ledgr_results(run, "ledger")$event_type), "FILL")
    expect_identical(nrow(ledgr::ledgr_results(run, "trades")), 2L)
    equity <- as.data.frame(ledgr::ledgr_results(run, "equity"))
    # Holding 0.6 - 0.3 units leaves float residue in the day-5 value only (tolerance
    # 1e-12); the closing value is exactly zero.
    expect_equal(equity$positions_value, c(0, 1, 3, 6, 3, 0), tolerance = 1e-12)
    expect_identical(equity$positions_value[[6]], 0)
    expect_identical(equity$equity, rep(1000, 6))
    close(run)
    reopened <- ledgr::ledgr_run_open(snapshot, clock)
    expect_identical(as.data.frame(ledgr::ledgr_results(reopened, "equity")), equity)
    expect_identical(ledgr::ledgr_results(reopened, "fills")$action, c("OPEN", "OPEN", "OPEN", "CLOSE", "CLOSE"))
    close(reopened)
    state <- ledgr::ledgr_state_reconstruct(clock, ledgr:::get_connection(snapshot))
    expect_identical(state$positions$qty[state$positions$instrument_id == "AAA"], 0)
    ledgr::ledgr_snapshot_close(snapshot)
  }
})

test_that("optional dplyr row operations retain candidate association and risk lineage", {
  skip_if_not_installed("dplyr")
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(A = c(10, 11, 12))))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(A = params$qty),
    opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero(),
    risk_chain = ledgr::ledgr_risk_long_only())
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(a = list(strategy = list(qty = 1)),
    b = list(strategy = list(qty = 2))))
  for (view in list(dplyr::filter(sweep, candidate_id == "b"), dplyr::slice(sweep, 2),
                    dplyr::arrange(sweep, dplyr::desc(total_return)))) {
    expect_s3_class(view, "ledgr_sweep_results")
    expect_identical(ledgr::ledgr_candidate(view, 1L)$candidate_id, "b")
    expect_identical(attr(view, "risk_chain_hash"), attr(sweep, "risk_chain_hash"))
    expect_identical(attr(view, "risk_plan"), attr(sweep, "risk_plan"))
  }
})
