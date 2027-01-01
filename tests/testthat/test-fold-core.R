# Fold core and output handlers: the planner, affordability and the
# target-change test, one fold core for runs and sweeps, the strategy
# context's decision-time values, aborts, diagnostics and their writer, the
# memory summary, the debug mode, and strategy schedules.
# contracts.md#contract-execution-fold-core
# contracts.md#contract-execution-entry-points (one fold core for run and sweep)
# contracts.md#contract-execution-decision-and-fill-contexts (decision-time context)
#
# Independent references: the pin's recorded outcomes in fixtures/fold-carrier/
# (tight-cash run, affordability scan; PROVENANCE.md there), and literals and
# hand arithmetic beside each assertion.

test_that("a fold without pulses preserves its opening state axis and writes no completion", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(A = c(10, 10), B = c(20, 20))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) stop("no callback is due"),
    opening = ledgr::ledgr_opening(cash = 100), asset_state = list(flag = FALSE),
    cost_model = ledgr::ledgr_cost_zero())
  spec <- fold_input(exp, as.POSIXct(character(), tz = "UTC"))
  spec$strategy_state <- list(axis = c("B", "A"), values = list(flag = c(B = TRUE, A = FALSE)))
  handler <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory("empty"))
  # A fold with no pulses completes; it does not enter the publication path.
  expect_no_error(result <- ledgr:::ledgr_fold_envelope(spec, handler))
  expect_identical(result$status, "DONE")
  expect_identical(result$processed, 0L)
  expect_identical(result$state$cash, 100)
  expect_identical(result$state$positions, c(A = 0, B = 0))
  expect_identical(result$strategy_state$flag, c(B = TRUE, A = FALSE))
  expect_identical(result$next_event_seq, 1L)
  expect_identical(result$equity_facts$n, 0L)
  expect_identical(result$equity_facts$ts, numeric())
  expect_identical(result$equity_facts$cash, numeric())
  expect_null(handler$diagnostics())
  expect_null(handler$completion())
})

# Compares a result table with a frozen one, column by column: numbers and
# instants exactly as numbers, everything else as text.
expect_frozen_table <- function(got, frozen, label) {
  testthat::expect_identical(nrow(got), nrow(frozen), label = paste(label, "rows"))
  for (k in names(frozen)) {
    want <- frozen[[k]]
    have <- got[[k]]
    if (inherits(want, "POSIXct") || is.numeric(want)) {
      have <- as.numeric(have)
      want <- as.numeric(want)
    } else {
      have <- as.character(have)
    }
    testthat::expect_identical(have, want, label = paste(label, k))
  }
}

test_that("the tight-cash run publishes the ledger, equity and diagnostics the pin recorded", {
  run <- tight_cash_run()
  expect_frozen_table(run$ledger[order(run$ledger$event_seq), ],
    fixture_table("fold-carrier", "tight-cash-ledger-events.csv",
                  numeric = c("event_seq", "qty", "price", "fee", "cash_delta", "position_delta"), time = "ts_utc"),
    "ledger")
  expect_frozen_table(run$equity[order(run$equity$ts_utc), ],
    fixture_table("fold-carrier", "tight-cash-equity-curve.csv", numeric = c("cash", "positions_value", "equity"),
                  time = "ts_utc"), "equity")
  # The logical diagnostics: each pulse's decisions, the insufficient-cash
  # rejections and fills in decision order, and its reconciliation detail.
  diagnostics <- fixture_table("fold-carrier", "tight-cash-diagnostics.csv",
    numeric = c("diagnostic_seq", "target", "quantity", "price", "event_seq"), time = "ts_utc")
  # Project the historical literal independently. The stored numbers are
  # double precision and the old pin spells every finite decimal in full.
  at <- which(diagnostics$stage == "reconciliation")
  expect_true(all(diagnostics$detail_json[-at] == "{}"))
  expect_identical(run$diagnostics$detail[-at], rep(list(list()), nrow(diagnostics) - length(at)))
  expect_identical(run$diagnostics$detail[at], vector("list", length(at)))
  expect_identical(run$reconciliation$ts_utc, diagnostics$ts_utc[at])
  expect_identical(run$reconciliation$diagnostic_seq, as.integer(diagnostics$diagnostic_seq[at]))
  expect_identical(run$reconciliation$exposure_basis, rep("decision_mark_gross", length(at)))
  for (field in names(run$reconciliation)[4:9]) {
    literal <- sub(paste0('.*"', field, '":([^,}]+).*'), "\\1", diagnostics$detail_json[at])
    expect_identical(run$reconciliation[[field]], as.numeric(literal), label = field)
  }
  diagnostics$detail_json <- NULL
  expect_frozen_table(run$diagnostics[order(run$diagnostics$diagnostic_seq), ], diagnostics, "diagnostics")
  expect_true("insufficient_cash" %in% diagnostics$reason_code)
})

test_that("the affordability scan accepts and rejects the pin's candidates", {
  frozen <- fixture_table("fold-carrier", "affordability.csv")
  logicals <- function(s) as.logical(strsplit(s, ";", fixed = TRUE)[[1L]])
  for (i in seq_len(nrow(frozen))) {
    a <- eval(str2lang(frozen$args[[i]]))
    got <- ledgr:::ledgr_plan_affordability(a$cash_delta, a$blocked, a$generator, a$axis[a$cand_pos], a$cash,
                                            ledgr:::ledgr_plan_id_perm(a$axis), a$cand_pos)
    expect_identical(got$accepted, logicals(frozen$accepted[[i]]), label = frozen$case[[i]])
    expect_identical(got$insufficient, logicals(frozen$insufficient[[i]]), label = frozen$case[[i]])
    expect_identical(got$final_cash, as.numeric(frozen$final_cash[[i]]), label = frozen$case[[i]])
  }
})

# One planner call over the run axis A, B, C, D at 10 a unit, one opening at
# `exec_ts`, a fee of 0.5 a fill and the cash given. With `view` the
# execution view restricts B with trading_halted (code 5) and marks A a
# nonmember at execution; without it nothing is restricted (a fixed basket).
plan <- function(context_pos, target, position, open = c(10, 10, 10, 10), cash = 0, exec_ts = 1704292200,
                 view = TRUE, cost = ledgr::ledgr_cost_fixed_fee(0.5)) {
  n <- length(context_pos)
  halted <- view & context_pos == 2L
  execution_view <- list(member = !view | context_pos != 1L, restricted = halted,
                         reason_offset = cumsum(c(0L, halted[-n]))[seq_len(n)], reason_count = as.integer(halted),
                         reason_code = rep(5L, sum(halted)))
  ledgr:::ledgr_plan_pulse(context_pos = context_pos, target_qty = target, position = position, actionable_k = seq_len(n),
    member = rep(TRUE, n), exec_ts = exec_ts, next_open = open, execution_view = execution_view,
    epoch_valid = ledgr:::ledgr_plan_epoch_valid(exec_ts), cost_resolver = ledgr:::ledgr_cost_resolver_from_model(cost),
    cash = cash, instrument_ids = c("A", "B", "C", "D"))
}
reasons <- function(p) ledgr:::.ledgr_plan_reason_levels[p$rejection$primary]

test_that("a pulse plan holds each decision once: fills in decision order, then early and affordability rejections", {
  # Decision order D, A, C, B: D sells its 5 (funding the rest), A buys 2 but
  # is no member at execution, C has no execution bar, B is halted.
  p <- plan(c(4L, 1L, 3L, 2L), target = c(0, 2, 1, 1), position = c(5, 0, 0, 0), open = c(10, 10, NA, 10))
  expect_identical(p$fill$k, 1:2)
  expect_identical(p$fill$pos, c(4L, 1L))
  expect_identical(p$fill$side, c(-1L, 1L))
  # A's fill carries membership_changed_before_execution (code 4) as info.
  expect_identical(p$fill$info_code, 4L)
  # The sale receives 5 x 10 - 0.5; the buy pays 2 x 10 + 0.5.
  expect_identical(p$fill$cash_delta, c(49.5, -20.5))
  expect_identical(p$rejection$k, 3:4)
  expect_identical(p$rejection$emit, 1:2)
  expect_identical(reasons(p), c("execution_bar_missing", "trading_halted"))
  # A plan with fills declares FILL (code 1); an empty plan declares nothing.
  expect_identical(p$economic_event_kinds, 1L)
  expect_identical(p$expected_final_cash, 0 + 49.5 - 20.5)
  empty <- plan(integer(), numeric(), numeric(), cash = 100)
  expect_identical(list(length(empty$fill$k), length(empty$rejection$k), empty$economic_event_kinds),
                   list(0L, 0L, integer()))
})

test_that("a plan rejects what it cannot fill instead of filling a non-finite or unaffordable row", {
  # The final pulse has no execution opportunity: every row is rejected.
  final <- plan(c(4L, 1L, 3L, 2L), c(0, 2, 1, 1), c(5, 0, 0, 0), open = rep(NA_real_, 4L), exec_ts = NA_real_,
                view = FALSE)
  expect_identical(reasons(final), rep("final_pulse_no_execution", 4L))
  expect_true(all(is.na(final$rejection$exec_ts)))
  # A NaN open is a missing execution bar, never a fill.
  expect_identical(reasons(plan(3L, 1, 0, open = c(10, 10, NaN, 10), cash = 1e300, view = FALSE)),
                   "execution_bar_missing")
  # A fee that overflows makes the buy unaffordable.
  overflow <- ledgr::ledgr_cost_chain(ledgr::ledgr_cost_fixed_fee(1e308), ledgr::ledgr_cost_notional_bps_fee(1e308))
  expect_identical(reasons(plan(c(3L, 4L), c(2, 1), c(0, 0), cash = 1000, view = FALSE, cost = overflow)),
                   rep("insufficient_cash", 2L))
})

test_that("the planner refuses an invalid row with the per-fill class, the earliest row first", {
  refusal <- function(...) class(tryCatch(plan(c(3L, 4L), ..., cash = 1000, view = FALSE), error = identity))[[1L]]
  big <- 1e308
  # Row 1 opens a short C; row 2's delta (1e308 - -1e308) is not finite.
  expect_identical(refusal(target = c(-1, big), position = c(0, -big)), "ledgr_short_exposure_unsupported")
  # The reverse: row 1's delta refuses first.
  expect_identical(refusal(target = c(big, -1), position = c(-big, 0)), "ledgr_invalid_fill_input")
  # Row 1 has no execution bar, so row 2's short refuses.
  expect_identical(refusal(target = c(big, -1), position = c(-big, 0), open = c(10, 10, NA, 10)),
                   "ledgr_short_exposure_unsupported")
  # An execution time with a fraction of a second refuses every executable plan.
  expect_identical(refusal(target = c(1, 1), position = c(0, 0), exec_ts = 1704292200.25), "LEDGR_SUBSECOND_TIMESTAMP")
  # Without an execution bar the epoch is never read: both rows are rejected.
  expect_length(plan(c(3L, 4L), c(1, 1), c(0, 0), open = rep(NA_real_, 4L), exec_ts = 1704292200.25, cash = 1000,
                     view = FALSE)$rejection$k, 2L)
})

test_that("a target change is absolute at small magnitude and relative above it", {
  tol <- sqrt(.Machine$double.eps)
  changed <- function(target, reference) ledgr:::ledgr_fold_target_changed(target, reference, tolerance = tol)
  expect_false(changed(tol, 0))
  expect_true(changed(tol + .Machine$double.eps, 0))
  expect_false(changed(100 + 100 * tol, 100))
  expect_true(changed(100 + 2 * 100 * tol, 100))
})

# AAA and BBB on six daily bars from 2020-01-01 (opens 100 + k and 50 + k,
# closes one above), a fixed fee of 0.25, 10,000 cash. Buys 10 AAA on day 1,
# sells 4 on day 3, buys 6 BBB on day 4 and asks for 1 more BBB on day 6, the
# final pulse.
one_core_experiment <- function(snapshot) {
  strategy <- function(ctx, params) {
    plan <- list("2020-01-01" = c(AAA = 10), "2020-01-03" = c(AAA = 6), "2020-01-04" = c(BBB = 6),
                 "2020-01-06" = c(BBB = 7))
    targets <- ctx$hold()
    step <- plan[[substr(ctx$ts_utc, 1L, 10L)]]
    if (!is.null(step)) targets[names(step)] <- step
    targets
  }
  ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 10000),
                          cost_model = ledgr::ledgr_cost_fixed_fee(0.25))
}
one_core_bars <- function() {
  k <- 0:5
  ts <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * k
  rbind(data.frame(instrument_id = "AAA", ts_utc = ts, open = 100 + k, high = 102 + k, low = 99 + k, close = 101 + k,
                   volume = 1000),
        data.frame(instrument_id = "BBB", ts_utc = ts, open = 50 + k, high = 52 + k, low = 49 + k, close = 51 + k,
                   volume = 1000))
}

test_that("a run and a sweep candidate of one experiment give the same equity, closed trades and final-pulse row", {
  snapshot <- ledgr::ledgr_snapshot_from_df(one_core_bars(), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- one_core_experiment(snapshot)
  bt <- ledgr::ledgr_run(exp, run_id = "one-core", seed = 7L)
  on.exit(close(bt), add = TRUE)
  run <- run_tables(bt)
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list())), seed = 7L,
                              retain = ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed"))
  expect_identical(sweep$status, "DONE")
  # Equity per pulse. Day 6 by hand: cash 10000 - (10 x 101 + 0.25) + (4 x 103
  # - 0.25) - (6 x 54 + 0.25) = 9077.25, plus 6 AAA and 6 BBB at 106 and 56.
  returns <- as.data.frame(ledgr::ledgr_sweep_returns(sweep))
  expect_identical(as.numeric(returns$ts_utc), as.numeric(run$equity$ts_utc))
  expect_identical(returns$equity, run$equity$equity)
  expect_identical(run$equity$equity[[6L]], 9077.25 + 6 * 106 + 6 * 56)
  expect_identical(sweep$final_equity, run$equity$equity[[6L]])
  # The one closed trade: 4 AAA bought at 101 and sold at 103; a fill's
  # realized P&L is gross of its fee.
  trades <- as.data.frame(ledgr::ledgr_sweep_trades(sweep))
  closes <- run$fills[run$fills$action == "CLOSE", ]
  expect_identical(trades$realized_pnl, closes$realized_pnl)
  expect_identical(trades$realized_pnl, 4 * (103 - 101))
  # The final pulse's decision is recorded by both sinks as the same row.
  final <- function(d) d[d$reason_code %in% "final_pulse_no_execution", , drop = FALSE]
  durable <- final(run$diagnostics)
  memory <- final(as.data.frame(sweep$diagnostics[[1L]]))
  expect_identical(c(nrow(durable), nrow(memory)), c(1L, 1L))
  for (k in c("diagnostic_seq", "instrument_id", "stage", "outcome", "target", "quantity")) {
    expect_identical(memory[[k]], durable[[k]], label = k)
  }
  expect_identical(as.numeric(memory$ts_utc), as.numeric(durable$ts_utc))
})

test_that("an error inside the fold reaches the caller and leaves no published result of the run or candidate", {
  snapshot <- ledgr::ledgr_snapshot_from_df(one_core_bars(), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  # Buys on day 1 (filled on day 2), then fails on day 4.
  strategy <- function(ctx, params) {
    if (substr(ctx$ts_utc, 1L, 10L) == "2020-01-04") stop("strategy failed on day 4")
    targets <- ctx$hold()
    targets[["AAA"]] <- 5
    targets
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 10000),
                                 cost_model = ledgr::ledgr_cost_zero())
  expect_error(ledgr::ledgr_run(exp, run_id = "aborted"), "strategy failed on day 4")
  count <- function(table) {
    store_rows(snapshot$db_path, sprintf("SELECT COUNT(*) AS n FROM %s WHERE run_id = 'aborted'", table))$n
  }
  expect_identical(store_rows(snapshot$db_path, "SELECT status FROM runs WHERE run_id = 'aborted'")$status, "FAILED")
  expect_equal(c(count("ledger_events"), count("equity_curve"), count("run_completion")), c(0, 0, 0), tolerance = 0)
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list())), seed = 1L,
                              retain = ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed"))
  expect_identical(sweep$status, "FAILED")
  expect_match(sweep$error_msg, "strategy failed on day 4", fixed = TRUE)
  expect_identical(sweep$final_equity, NA_real_)
  warning <- expect_warning(trades <- ledgr::ledgr_sweep_trades(sweep), class = "ledgr_sweep_trades_excluded")
  expect_identical(warning$excluded_candidate_ids, "one")
  expect_identical(c(nrow(ledgr::ledgr_sweep_returns(sweep)), nrow(trades)), c(0L, 0L))
  expect_identical(trades$status, character())
  expect_identical(trades$trade_seq, integer())
  expect_error(ledgr::ledgr_sweep_trades(sweep, "one"), class = "ledgr_sweep_trades_candidate_not_completed")
})

test_that("the strategy sees decision-time values only, and the fill takes the next open it could not see", {
  # Day 2's prices are 777 (high 778): no decision-time value may carry them.
  bars <- constant_bars(list(AAA = c(10, 777, 12)))
  bars$high <- bars$high + 1
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env()
  seen$values <- list()
  withCallingHandlers({
    strategy <- function(ctx, params) {
      fields <- c("cash", "equity", "open", "high", "low", "close", "volume", "position", "holding_value")
      signalCondition(structure(list(key = ctx$ts_utc, value = unlist(lapply(fields, function(f) ctx[[f]]))),
        class = c("decision_observed", "condition")))
      targets <- ctx$hold()
      targets[["AAA"]] <- 1
      targets
    }
    exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
                                   cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, run_id = "decision-time")
    on.exit(close(bt), add = TRUE)
    first <- seen$values[["2020-01-01T00:00:00Z"]]
    expect_false(any(first %in% c(777, 778)))
    expect_true(all(c(10, 11, 1000) %in% first))
    fills <- as.data.frame(ledgr::ledgr_results(bt, "fills"))
    expect_identical(fills$price[[1L]], 777)
  }, decision_observed = function(event) {
    seen$values[[event$key]] <- event$value })
})

test_that("an exception diagnostic after a rolled-back pulse continues the durable diagnostic sequence", {
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  ledgr:::ledgr_create_schema(con)
  DBI::dbExecute(con, paste("INSERT INTO runs (run_id, created_at_utc, engine_version, config_binding, config_hash,",
                            "status, snapshot_id, snapshot_hash, snapshot_source)",
                            "VALUES ('seq', ?, '0', NULL, 'h', 'CREATED', 'id', 'root', 'embedded')"),
                 params = list(as.POSIXct("2020-01-01", tz = "UTC")))
  stored_record(con, "seq", value = list())
  # A registered attempt has its empty summary; the exception evidence is
  # validated against it.
  ledgr:::ledgr_diagnostic_initialize_run(con, "seq")
  row <- function(seq, day, stage, outcome, reason) {
    ledgr:::ledgr_availability_diagnostic_row(run_id = "seq", diagnostic_seq = seq,
      ts_utc = as.POSIXct(day, tz = "UTC"), stage = stage, outcome = outcome, reason_code = reason)
  }
  DBI::dbAppendTable(con, "run_diagnostics", do.call(rbind, lapply(1:7, function(i) {
    row(i, "2020-01-01", "context", "passed", paste0("stored", i))
  })))
  handler <- ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_duckdb(con = con, run_id = "seq",
                                                                           run_wall_start = as.POSIXct("2020-01-01", tz = "UTC")))
  # The handler counts a pulse's diagnostic that its transaction then rolls back.
  expect_error(DBI::dbWithTransaction(con, {
    handler$write_run_diagnostics(row(20L, "2020-01-02", "decision", "recorded", "rolled_back"))
    stop("roll back the pulse", call. = FALSE)
  }), "roll back the pulse")
  handler$write_exception_diagnostic(ledgr:::ledgr_availability_diagnostic_row("seq", 1L,
    as.POSIXct("2020-01-02", tz = "UTC"), stage = "accounting", outcome = "error",
    reason_code = "fold_exception", condition_class = c("error", "condition"), message = "roll back the pulse"))
  stored <- DBI::dbGetQuery(con, "SELECT diagnostic_seq, reason_code FROM run_diagnostics ORDER BY diagnostic_seq")
  expect_identical(stored$diagnostic_seq, 1:8)
  expect_identical(stored$reason_code, c(paste0("stored", 1:7), "fold_exception"))
})

test_that("the fold's diagnostic writer hands rows to the sink in chunks of at most 65,536, in order", {
  writes <- list()
  sink <- list(write_run_diagnostics = function(rows) {
    writes[[length(writes) + 1L]] <<- rows
    invisible(TRUE)
  })
  # A block of 65,537 rows, numbered 1 to 65,537.
  n <- 65537L
  block <- ledgr:::ledgr_availability_diagnostic_columns(n)
  block$diagnostic_seq <- seq_len(n)
  block$stage <- rep("decision", n)
  writer <- ledgr:::ledgr_fold_diagnostic_writer("chunks", sink)
  writer$append_block(block)
  expect_identical(vapply(writes, nrow, 1L), 65536L)
  expect_identical(nrow(writer$drain()), 0L)
  expect_identical(vapply(writes, nrow, 1L), c(65536L, 1L))
  expect_identical(unlist(lapply(writes, `[[`, "diagnostic_seq"), use.names = FALSE), seq_len(n))
})

test_that("a diagnostic chunk whose write failed is kept and written once by the retry", {
  writes <- list()
  failures <- 1L
  sink <- list(write_run_diagnostics = function(rows) {
    if (failures > 0L) {
      failures <<- failures - 1L
      stop("the store refused the chunk", call. = FALSE)
    }
    writes[[length(writes) + 1L]] <<- rows
    invisible(TRUE)
  })
  block <- function(seq) {
    out <- ledgr:::ledgr_availability_diagnostic_columns(length(seq))
    out$diagnostic_seq <- seq
    out
  }
  writer <- ledgr:::ledgr_columnar_diagnostic_writer("retry", sink, chunk_rows = 2L)
  writer$append_block(block(1:2))
  expect_error(writer$append_block(block(3L)), "the store refused the chunk")
  writer$append_block(block(3L))
  writer$drain()
  expect_identical(unlist(lapply(writes, `[[`, "diagnostic_seq"), use.names = FALSE), 1:3)
})

test_that("the memory summary reads the fold's equity record with its values, UTC times and final equity", {
  # 300 valued pulses; equity = cash + positions value, unrealized = positions
  # value - cost basis, by hand.
  k <- seq_len(300L)
  ts <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (k - 1L)
  cash <- 1000 + k / 7
  value <- 50 + sqrt(k)
  realized <- k / 3
  basis <- 40 + k / 11
  record <- function(ts, cash, value, realized, basis) {
    ledgr:::ledgr_carrier_new(list(ts = as.numeric(ts), cash = cash, positions_value = value, realized_pnl = realized,
                                   cost_basis = basis, n = length(cash)), "equity", NA_integer_)
  }
  kernel <- ledgr:::ledgr_metric_kernel(context = ledgr::ledgr_metric_context(), pulses = ts)
  memory <- function(run_id) ledgr:::ledgr_output_handler(ledgr:::ledgr_output_sink_memory(run_id))
  summary <- memory("equity")$inline_summary(run_id = "equity", metric_kernel = kernel,
                                             equity = record(ts, cash, value, realized, basis))
  expect_identical(summary$equity, data.frame(run_id = "equity", ts_utc = ts, cash = cash, positions_value = value,
                                              equity = cash + value, realized_pnl = realized,
                                              unrealized_pnl = value - basis))
  expect_identical(attr(summary$equity$ts_utc, "tzone"), "UTC")
  expect_identical(summary$final_equity, cash[[300L]] + value[[300L]])
  # An empty record: the public reader's empty equity curve and a missing
  # final equity.
  empty <- memory("empty")$inline_summary(run_id = "empty", metric_kernel = kernel,
                                          equity = record(numeric(), numeric(), numeric(), numeric(), numeric()))
  expect_identical(nrow(empty$equity), 0L)
  expect_identical(names(empty$equity), c("ts_utc", "equity", "cash", "positions_value", "running_max", "drawdown"))
  expect_identical(empty$final_equity, NA_real_)
})

# One run from 1e16 cash at zero cost on three constant daily bars, holding
# `held` at basis 1 and returning `target` on every pulse. Returns the run's
# condition, stored status, ledger and equity rows, and its diagnostics and
# run info when it returned.
reconcile <- function(prices, held, target) {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(prices), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) params$target, cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 1e16, positions = held, cost_basis = stats::setNames(rep(1, length(held)), names(held))))
  bt <- tryCatch(ledgr::ledgr_run(exp, params = list(target = target), run_id = "reconcile"), error = identity)
  out <- list(condition = if (inherits(bt, "error")) bt,
              status = store_rows(snapshot$db_path, "SELECT status FROM runs WHERE run_id = 'reconcile'")$status,
              ledger = store_rows(snapshot$db_path, "SELECT event_type, instrument_id FROM ledger_events ORDER BY event_seq"),
              equity = store_rows(snapshot$db_path, "SELECT cash, positions_value FROM equity_curve ORDER BY ts_utc"))
  if (inherits(bt, "error")) return(out)
  on.exit(close(bt), add = TRUE)
  c(out, list(info = ledgr::ledgr_run_info(snapshot, "reconcile"),
              diagnostics = as.data.frame(ledgr::ledgr_results(bt, "diagnostics"))))
}

test_that("a pulse whose recorded cash differs from the affordability scan's stops INCOMPLETE at P3 with no P4 effect", {
  # Sell 1 A at 1 and buy 1 B at 1e16 - 2 from 1e16 cash. Recorded cash adds
  # the fills' sum, 1 - (1e16 - 2) = -(1e16 - 3), which rounds to -(1e16 - 4):
  # 1e16 - (1e16 - 4) = 4. The scan takes the sale first: 1e16 + 1 rounds to
  # 1e16, less 1e16 - 2 leaves 2.
  run <- reconcile(list(A = rep(1, 3), B = rep(1e16 - 2, 3)), c(A = 1), c(A = 0, B = 1))
  expect_null(run$condition)
  expect_identical(list(run$info$status, run$info$pulse_count), list("INCOMPLETE", 1L))
  stop_row <- run$diagnostics[run$diagnostics$outcome == "stopped", ]
  expect_identical(list(stop_row$stage, stop_row$reason_code), list("affordability", "affordability_reconciliation_failed"))
  expect_identical(stop_row$detail, list(list(cash_before = 1e16, recorded_final_cash = 4,
                                               virtual_final_cash = 2)))
  # The stopped pulse counts as processed and is valued, but nothing is filled.
  expect_identical(run$ledger$event_type, "CASHFLOW")
  expect_identical(list(run$equity$cash, run$equity$positions_value), list(1e16, 1))
})

test_that("P5 refuses a recorded cash that differs from the scan's cash, before the non-finite reconciliation check", {
  # Buy 1 A at 1e16 and sell 1 B at 1 from 1e16 cash. P3 agrees: recorded
  # 1e16 + (-1e16 + 1, which rounds to -1e16) = 0, and the scan, sale first,
  # 1e16 + 1 rounds to 1e16, less 1e16 leaves 0. P4's ordered cash scan in
  # fill order gives 1e16 - 1e16 + 1 = 1.
  message <- "Recorded cash does not reconcile with the availability affordability ledger."
  run <- reconcile(list(A = rep(1e16, 3), B = rep(1, 3)), c(B = 1), c(A = 1, B = 0))
  expect_s3_class(run$condition, "ledgr_affordability_reconciliation_failed")
  expect_s3_class(run$condition, "ledgr_invalid_fold_execution")
  expect_identical(conditionMessage(run$condition), message)
  expect_identical(run$status, "FAILED")
  expect_identical(run$ledger$event_type, "CASHFLOW")
  # A held C of 1e308 marked at 1.9 values to Inf, which P5's reconciliation
  # check would refuse as ledgr_config_non_finite; the cash refusal comes first.
  run <- reconcile(list(A = rep(1e16, 3), B = rep(1, 3), C = rep(1.9, 3)), c(B = 1, C = 1e308),
                   c(A = 1, B = 0, C = 1e308))
  expect_s3_class(run$condition, "ledgr_affordability_reconciliation_failed")
  expect_identical(conditionMessage(run$condition), message)
})

test_that("the debug mode accepts only unset, 0 and 1, and its debug-only post-risk check refuses a missing quantity", {
  expect_false(ledgr:::ledgr_internal_debug_parse(""))
  expect_false(ledgr:::ledgr_internal_debug_parse("0"))
  expect_true(ledgr:::ledgr_internal_debug_parse("1"))
  for (value in c("true", "2", " 1")) {
    expect_error(ledgr:::ledgr_internal_debug_parse(value), sprintf("not \"%s\"", value), fixed = TRUE,
                 class = "ledgr_invalid_internal_debug")
  }
  expect_error(ledgr:::ledgr_validate_post_risk_quantities(c(A = 1, B = NA), 2L), class = "ledgr_invalid_post_risk_targets")
  expect_silent(ledgr:::ledgr_validate_post_risk_quantities(c(A = 1, B = 0), 2L))
})

test_that("a worker that loads ledgr in another debug mode than its parent refuses", {
  # The expression a parallel worker evaluates to load ledgr, run by a fresh
  # R process that already loaded ledgr in the other mode.
  parent <- isTRUE(get(".ledgr_debug", envir = asNamespace("ledgr")))
  dir <- tempfile("debug-mismatch-")
  dir.create(dir)
  on.exit(unlink(dir, recursive = TRUE), add = TRUE)
  saveRDS(ledgr:::ledgr_parallel_ledgr_load_expr(NULL), file.path(dir, "load.rds"))
  writeLines(c(sprintf(".libPaths(%s)", paste(deparse(.libPaths()), collapse = "")),
               "suppressPackageStartupMessages(library(ledgr))",
               sprintf("out <- tryCatch(eval(readRDS(%s)), error = identity)", deparse(file.path(dir, "load.rds"))),
               sprintf("saveRDS(out, %s)", deparse(file.path(dir, "out.rds")))), file.path(dir, "worker.R"))
  withr::local_envvar(LEDGR_INTERNAL_DEBUG = if (parent) "0" else "1")
  rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
  expect_identical(system2(rscript, c("--vanilla", shQuote(file.path(dir, "worker.R")))), 0L)
  refused <- readRDS(file.path(dir, "out.rds"))
  expect_s3_class(refused, "ledgr_internal_debug_mismatch")
  expect_identical(conditionMessage(refused), sprintf("A ledgr worker runs with debug mode %s; the parent runs with %s.",
                                                      !parent, parent))
})

# Ten weekday sessions from Wednesday 2024-01-03 to Tuesday 2024-01-16.
schedule_days <- as.Date(c("2024-01-03", "2024-01-04", "2024-01-05", "2024-01-08", "2024-01-09", "2024-01-10",
                           "2024-01-11", "2024-01-12", "2024-01-15", "2024-01-16"))

test_that("one compiler maps each schedule rule onto the parent session axis with exact boundaries", {
  sessions <- data.frame(session_date = schedule_days, status = "open",
                         session_close = as.POSIXct(paste(schedule_days, "21:00:00"), tz = "UTC"))
  due <- function(rule, params = list(), pulses = sessions$session_close) {
    mask <- ledgr:::ledgr_compile_strategy_schedule(unclass(rule), params, sessions, pulses)$decision_due
    format(as.Date(pulses[mask]))
  }
  # The axis starts on a Wednesday mid-month: the first week and month prove
  # no start, and the axis ends mid-month, so no month end is proved.
  expect_identical(due(ledgr::ledgr_schedule_week_start()), c("2024-01-08", "2024-01-15"))
  expect_identical(due(ledgr::ledgr_schedule_month_start()), character())
  expect_identical(due(ledgr::ledgr_schedule_month_end()), character())
  expect_identical(due(ledgr::ledgr_schedule_from_param("when"), list(when = "week_start")), c("2024-01-08", "2024-01-15"))
  # Weekday anchors: Wednesday falls on the first session; a Saturday has no
  # open session later in its own week.
  expect_identical(due(ledgr::ledgr_schedule_weekday("wednesday")), c("2024-01-03", "2024-01-10"))
  expect_identical(due(ledgr::ledgr_schedule_weekday("saturday")), character())
  # Month-day anchors: the 5th is a session; the 6th (a Saturday) resolves to
  # Monday the 8th; the 2nd lies before the first session and proves nothing.
  expect_identical(due(ledgr::ledgr_schedule_month_day(5)), "2024-01-05")
  expect_identical(due(ledgr::ledgr_schedule_month_day(6)), "2024-01-08")
  expect_identical(due(ledgr::ledgr_schedule_month_day(2)), character())
  # Explicit dates on a weekend resolve to the next session; a date on a
  # session that is no pulse contributes no decision.
  expect_identical(due(ledgr::ledgr_schedule_dates(as.Date(c("2024-01-06", "2024-01-07")))), "2024-01-08")
  expect_identical(due(ledgr::ledgr_schedule_dates(as.Date("2024-01-03")), pulses = sessions$session_close[-1L]),
                   character())
  # Quarter and year starts are proved by the session before them.
  bound <- as.Date(c("2023-12-29", "2024-01-02", "2024-03-28", "2024-04-01"))
  bound_sessions <- data.frame(session_date = bound, status = "open",
                               session_close = as.POSIXct(paste(bound, "21:00:00"), tz = "UTC"))
  mask <- function(rule) {
    ledgr:::ledgr_compile_strategy_schedule(unclass(rule), list(), bound_sessions, bound_sessions$session_close)$decision_due
  }
  expect_identical(mask(ledgr::ledgr_schedule_quarter_start()), c(FALSE, TRUE, FALSE, TRUE))
  expect_identical(mask(ledgr::ledgr_schedule_year_start()), c(FALSE, TRUE, FALSE, FALSE))
  # Month boundaries on the weekdays from Monday 2024-01-29 to Wednesday
  # 2024-03-06: January's start lies before the axis and March's end after
  # it; 31 January and 29 February end their months (the next session is in
  # the next month), 1 February and 1 March start theirs.
  month_days <- seq(as.Date("2024-01-29"), as.Date("2024-03-06"), by = "day")
  month_days <- month_days[!format(month_days, "%u") %in% c("6", "7")]
  month_sessions <- data.frame(session_date = month_days, status = "open",
                               session_close = as.POSIXct(paste(month_days, "21:00:00"), tz = "UTC"))
  month_due <- function(rule, params = list()) {
    pulses <- month_sessions$session_close
    out <- ledgr:::ledgr_compile_strategy_schedule(unclass(rule), params, month_sessions, pulses)
    format(as.Date(pulses[out$decision_due]))
  }
  expect_identical(month_due(ledgr::ledgr_schedule_month_start()), c("2024-02-01", "2024-03-01"))
  expect_identical(month_due(ledgr::ledgr_schedule_month_end()), c("2024-01-31", "2024-02-29"))
  expect_identical(month_due(ledgr::ledgr_schedule_from_param("when"), list(when = "month_end")),
                   c("2024-01-31", "2024-02-29"))
  expect_identical(month_due(ledgr::ledgr_schedule_from_param("when"), list(when = "month_start")),
                   c("2024-02-01", "2024-03-01"))
  # No schedule: every pulse decides.
  none <- ledgr:::ledgr_compile_strategy_schedule(NULL, list(), NULL, sessions$session_close)
  expect_identical(list(none$decision_due, none$decision_pulse_count, none$scheduled_skip_count), list(NULL, 10L, 0L))
})

test_that("the schedule compiler and declarations refuse what they cannot resolve", {
  sessions <- data.frame(session_date = schedule_days, status = "open",
                         session_close = as.POSIXct(paste(schedule_days, "21:00:00"), tz = "UTC"))
  compile <- function(rule, params = list(), s = sessions, pulses = sessions$session_close) {
    ledgr:::ledgr_compile_strategy_schedule(unclass(rule), params, s, pulses)
  }
  week <- ledgr::ledgr_schedule_week_start()
  expect_error(compile(ledgr::ledgr_schedule_dates(as.Date("2024-02-01"))), class = "ledgr_schedule_date_out_of_range")
  expect_error(compile(ledgr::ledgr_schedule_dates(as.Date("2023-12-01"))), class = "ledgr_schedule_date_out_of_range")
  expect_error(compile(ledgr::ledgr_schedule_from_param("when")), class = "ledgr_schedule_param_unresolved")
  expect_error(compile(ledgr::ledgr_schedule_from_param("when"), list(when = "week_end")),
               class = "ledgr_schedule_param_unresolved")
  expect_error(compile(week, s = NULL), class = "ledgr_schedule_sessions_required")
  expect_error(compile(week, pulses = sessions$session_close[c(1L, 1L)]), class = "ledgr_schedule_intraday_unsupported")
  expect_error(compile(week, pulses = sessions$session_close + 60), class = "ledgr_schedule_axis_invalid")
  # Declarations: exact lowercase weekdays, whole month days 1 to 31, version 1.
  expect_error(ledgr::ledgr_schedule_weekday("Wednesday"), "exactly one of: monday", class = "ledgr_invalid_strategy_schedule")
  for (day in list(0, 32, 1.5)) {
    expect_error(ledgr::ledgr_schedule_month_day(day), "one whole number from 1 through 31",
                 class = "ledgr_invalid_strategy_schedule")
  }
  expect_error(ledgr:::ledgr_schedule_validate(list(type_id = "month_start", version = 2L, args = list())),
               class = "ledgr_invalid_strategy_schedule")
  expect_error(ledgr:::ledgr_schedule_validate(list(type_id = "dates", version = 1L, args = list(dates = "2024-13-45"))),
               class = "ledgr_invalid_strategy_schedule")
  # A valid declaration survives serialization unchanged.
  weekday <- ledgr:::ledgr_schedule_validate(ledgr::ledgr_schedule_weekday("monday"))
  expect_identical(unserialize(serialize(weekday, NULL)), weekday)
})

# AAA and BBB (opens and closes 10 + k and 20 + k on session k) on the ten
# weekday sessions; BBB has no print on sessions 5 and 6. Declared sessions
# open at 09:30 and close at 16:00 UTC.
schedule_snapshot <- function() {
  k <- seq_along(schedule_days)
  bars <- function(id, price, keep = k) {
    data.frame(ts_utc = as.POSIXct(paste(schedule_days[keep], "16:00:00"), tz = "UTC"), instrument_id = id,
               open = price[keep], high = price[keep] + 1, low = price[keep] - 1, close = price[keep], volume = 1000)
  }
  ledgr::ledgr_snapshot_from_df(rbind(bars("AAA", 10 + k), bars("BBB", 20 + k, setdiff(k, 5:6))),
    instruments_df = data.frame(instrument_id = c("AAA", "BBB")), facts = ledgr::ledgr_facts(session_facts(schedule_days)),
    price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb"))
}

test_that("a scheduled skip writes one skip row, decides and plans nothing, and still values and reconciles the pulse", {
  snapshot <- schedule_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  calls <- new.env()
  calls$ts <- character()
  # Each decision buys one more of everything; held BBB from the opening.
  withCallingHandlers({
    strategy <- function(ctx, params) {
      signalCondition(structure(list(value = substr(ctx$ts_utc, 1L, 10L)),
        class = c("decision_observed", "condition")))
      targets <- ctx$hold()
      targets[] <- targets + 1
      targets
    }
    opening <- ledgr::ledgr_opening(cash = 1000, positions = c(BBB = 2), cost_basis = c(BBB = 20))
    make <- function(schedule) {
      ledgr::ledgr_experiment(snapshot, strategy, opening = opening, cost_model = ledgr::ledgr_cost_zero(),
                              valuation_policy = ledgr::ledgr_valuation_stale(3), schedule = schedule)
    }
    bt <- ledgr::ledgr_run(make(ledgr::ledgr_schedule_week_start()), run_id = "weekly")
    on.exit(close(bt), add = TRUE)
    expect_identical(calls$ts, c("2024-01-08", "2024-01-15"))
    run <- run_tables(bt)
    d <- run$diagnostics
    skips <- d[d$reason_code == "scheduled_skip", ]
    skip_days <- format(as.Date(skips$ts_utc))
    expect_identical(skip_days, format(schedule_days[-c(4L, 9L)]))
    expected <- data.frame(instrument_id = "", stage = "decision", outcome = "skipped",
                           reasons = "scheduled_skip", row.names = 1L)
    expected$detail <- list(list())
    expect_identical(unique(skips[names(expected)]), expected)
    # No decision or execution row on a skip, and every pulse reconciles.
    decided <- d[d$stage %in% c("decision", "execution") & d$reason_code != "scheduled_skip", ]
    expect_false(any(format(as.Date(decided$ts_utc)) %in% skip_days))
    expect_identical(sum(d$stage == "reconciliation"), 10L)
    # BBB's stale marks on the skipped sessions 5 and 6 (its close of 24, one
    # and two sessions old) are written as valuation evidence.
    marks <- d[d$stage == "valuation", ]
    expect_identical(format(as.Date(marks$ts_utc)), c("2024-01-09", "2024-01-10"))
    expect_identical(list(marks$instrument_id, marks$outcome, marks$reason_code, marks$mark_source),
                     list(c("BBB", "BBB"), c("marked", "marked"), c("", ""), c("stale_close", "stale_close")))
    expect_identical(list(marks$quantity, marks$price, marks$mark_age), list(c(2, 2), c(24, 24), 1:2))
    # The two decisions fill at the next session's opening: AAA at 15 and 20, BBB at 30.
    expect_identical(list(run$fills$instrument_id, run$fills$price), list(c("AAA", "AAA", "BBB"), c(15, 20, 30)))
    info <- ledgr::ledgr_run_info(snapshot, "weekly")
    expect_identical(c(info$pulse_count, info$decision_pulse_count, info$scheduled_skip_count), c(10L, 2L, 8L))
    # The same decisions taken by hand on every pulse give the same economics.
    manual <- function(ctx, params) {
      targets <- ctx$hold()
      if (substr(ctx$ts_utc, 1L, 10L) %in% c("2024-01-08", "2024-01-15")) targets[] <- targets + 1
      targets
    }
    by_hand <- local({
      hand <- ledgr::ledgr_experiment(snapshot, manual, opening = opening, cost_model = ledgr::ledgr_cost_zero(),
                                      valuation_policy = ledgr::ledgr_valuation_stale(3))
      b <- ledgr::ledgr_run(hand, run_id = "by-hand")
      on.exit(close(b), add = TRUE)
      run_tables(b)
    })
    economic <- function(x) x[setdiff(names(x), c("event_id", "run_id"))]
    expect_identical(economic(by_hand$ledger), economic(run$ledger))
    expect_identical(economic(by_hand$equity), economic(run$equity))
    # The sweep candidate under the same schedule ends on the same equity.
    sweep <- ledgr::ledgr_sweep(make(ledgr::ledgr_schedule_week_start()), ledgr::ledgr_grid_named(one = list(strategy = list())))
    expect_identical(sweep$final_equity, run$equity$equity[[10L]])
    valuation <- summary(bt, what = "valuation")
    expect_identical(valuation$valuation_state, "stale")
    expect_identical(valuation$stale_instrument_sessions, 2L)
    expect_identical(valuation$longest_stale_age, 2L)
    expect_identical(sweep$valuation_state, "stale")
    expect_identical(sweep$frozen_instrument_sessions, 0L)
    expect_identical(sweep$assumed_terminal_outcomes, 0L)
  }, decision_observed = function(event) {
    calls$ts <- c(calls$ts, event$value) })
})

test_that("scheduled skips bind and settle dividends and a failed scheduled attempt restarts to clean economics", {
  at <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:5
  action <- ledgr::ledgr_facts_equity_corporate_actions(data.frame(fact_id = "skip-dividend",
    subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA", entitlement_time = at[[4L]],
    effective_time = at[[4L]], knowledge_time = at[[1L]] - 86400, complete = TRUE,
    provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 0.5, gross_cash_validated = TRUE))
  snapshot <- availability_snapshot(list(AAA = rep(10, 6)), families = list(action))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (!is.null(findRestart("ledgr.test.scheduled_failure"))) stop("scheduled attempt failed")
    ctx$hold()
  }, opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 8)),
    schedule = ledgr::ledgr_schedule_week_start(), cost_model = ledgr::ledgr_cost_zero())
  clean <- ledgr::ledgr_run(exp, run_id = "clean-schedule")
  on.exit(close(clean), add = TRUE)
  withRestarts(
    expect_error(ledgr::ledgr_run(exp, run_id = "restart-schedule"), "scheduled attempt failed", fixed = TRUE), ledgr.test.scheduled_failure = identity)
  expect_identical(ledgr::ledgr_run_info(snapshot, "restart-schedule")$status, "FAILED")
  restarted <- ledgr::ledgr_run(exp, run_id = "restart-schedule")
  on.exit(close(restarted), add = TRUE)
  for (bt in list(clean, restarted)) {
    ledger <- ledgr::ledgr_results(bt, "ledger")
    paid <- ledger[ledger$source %in% "corporate_action_cash", ]
    expect_identical(paid$source_fact_id, action$rows$fact_id)
    expect_identical(paid$entitled_quantity, 2)
    expect_identical(paid$cash_delta, 1)
    expect_identical(paid$ts_utc, at[[4L]])
    expect_identical(ledgr::ledgr_results(bt, "equity")$cash, c(100, 100, 100, 101, 101, 101))
    expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(120, 120, 120, 121, 121, 121))
    info <- ledgr::ledgr_run_info(snapshot, bt$run_id)
    expect_identical(c(info$decision_pulse_count, info$scheduled_skip_count), c(1L, 5L))
  }
  strip_ids <- function(x) as.data.frame(x)[setdiff(names(x), c("run_id", "event_id"))]
  for (table in c("ledger", "equity", "diagnostics")) {
    expect_identical(strip_ids(ledgr::ledgr_results(restarted, table)), strip_ids(ledgr::ledgr_results(clean, table)))
  }
})

test_that("a scheduled skip values, freezes, disposes and stops what is held, as the same decisions taken by hand do", {
  cases <- c("no_holding", "freeze_exit", "sold_frozen", "terminal", "held_nonmember", "reentry_state",
             "horizon_stop", "refusal_sold")
  runs <- lapply(stats::setNames(cases, cases), scheduled_skip_run)
  # The same decisions taken by a strategy that holds on every other session
  # give the same economics and end the same way; their hold rows differ from
  # skip rows by design and are not compared.
  economic <- function(x) x[setdiff(names(x), c("event_id", "run_id"))]
  ending <- c("completion_status", "stop_reason", "affected_exposure", "affected_exposure_ts_utc")
  for (case in cases) {
    by_hand <- scheduled_skip_run(case, by_hand = TRUE)
    expect_identical(economic(by_hand$ledger), economic(runs[[case]]$ledger), label = case)
    expect_identical(by_hand$equity, runs[[case]]$equity, label = case)
    expect_identical(by_hand$completion[ending], runs[[case]]$completion[ending], label = case)
  }
  session <- function(ts) as.integer(as.Date(ts) - as.Date("2019-12-31"))
  skipped <- function(case) {
    d <- runs[[case]]$diagnostics
    session(d$ts_utc[d$reason_code == "scheduled_skip"])
  }
  # The valuation rows of AAA, the only instrument these scenarios mark.
  marks <- function(case) {
    d <- runs[[case]]$diagnostics
    d <- d[d$stage == "valuation", ]
    stopifnot(all(d$instrument_id == "AAA"))
    data.frame(session = session(d$ts_utc), outcome = d$outcome, quantity = d$quantity, price = d$price,
               mark_source = d$mark_source, mark_age = d$mark_age)
  }
  rows <- function(session, outcome, quantity, price, mark_source, mark_age) {
    n <- length(session)
    data.frame(session = as.integer(session), outcome = outcome, quantity = rep_len(quantity, n),
               price = rep_len(price, n), mark_source = mark_source, mark_age = as.integer(mark_age))
  }
  equity <- function(case) runs[[case]]$equity$equity
  status <- function(case) unname(unlist(runs[[case]]$completion[c("completion_status", "stop_reason")]))

  # No holding: three skips, nothing to value, and the opening cash throughout.
  expect_identical(skipped("no_holding"), 1:3)
  expect_identical(nrow(marks("no_holding")), 0L)
  expect_identical(equity("no_holding"), rep(100, 4))

  # AAA's close of 10 is one session old on day 2: it freezes there, is valued
  # frozen on days 2 and 3, and leaves the frozen set at day 4's close of 13.
  frozen <- rows(c(2, 2, 3, 4), c("frozen", "marked", "marked", "exited"), 2, c(10, 10, 10, 13),
                 c("frozen_close", "frozen_close", "frozen_close", "current_close"), c(1, 1, 2, 0))
  expect_identical(skipped("freeze_exit"), 1:4)
  expect_identical(marks("freeze_exit"), frozen)
  expect_identical(equity("freeze_exit"), c(120, 120, 120, 126, 126))
  # The same holding as a nonmember of the universe.
  expect_identical(skipped("held_nonmember"), 1:3)
  expect_identical(marks("held_nonmember"), frozen)
  expect_identical(equity("held_nonmember"), c(120, 120, 120, 126))

  # Frozen on day 2 and sold by that day's decision at day 3's open of 12: the
  # skipped day 3 still writes the exit of a holding that has left the book.
  expect_identical(skipped("sold_frozen"), c(1L, 3L, 4L))
  expect_identical(marks("sold_frozen"), rows(2:3, c("frozen", "exited"), c(2, 0), c(10, 12),
                                              c("frozen_close", "current_close"), c(1, 0)))
  expect_identical(list(runs$sold_frozen$fills$side, runs$sold_frozen$fills$qty, runs$sold_frozen$fills$price),
                   list("SELL", 2, 12))
  expect_identical(equity("sold_frozen"), c(120, 120, 124, 124))

  # Known inactive from the skipped day 3: written off there, and its exit from
  # the frozen set follows the disposition.
  expect_identical(skipped("terminal"), 1:3)
  expect_identical(marks("terminal"), rows(c(2, 2, 3, 3), c("frozen", "marked", "disposed", "exited"), c(2, 2, 2, 0),
    c(10, 10, 0, NA), c("frozen_close", "frozen_close", "write_off", "expired_close"), c(1, 1, 0, 2)))
  disposed <- runs$terminal$ledger[runs$terminal$ledger$event_type == "DISPOSITION", ]
  expect_identical(list(session(disposed$ts_utc), disposed$instrument_id, disposed$position_delta, disposed$cash_delta),
                   list(3L, "AAA", -2, 0))
  expect_identical(equity("terminal"), c(120, 120, 100, 100))

  # AAA leaves the universe on the skipped day 2 and returns on day 3 with its
  # counter back at the default, so the day-4 decision buys it; BBB, seen on
  # day 1, is not bought again.
  expect_identical(skipped("reentry_state"), c(2L, 3L, 5L))
  fills <- runs$reentry_state$fills
  expect_identical(list(session(fills$ts_utc), fills$instrument_id, fills$qty, fills$price),
                   list(c(2L, 5L), c("BBB", "AAA"), c(1, 1), c(20, 10)))

  # A one-session horizon that refuses: stale on day 2, and the skipped day 3
  # stops the run on AAA's 20 of exposure.
  expect_identical(skipped("horizon_stop"), 1:2)
  expect_identical(marks("horizon_stop"), rows(2:3, c("marked", "stopped"), 2, 10, c("stale_close", "expired_close"), 1:2))
  expect_identical(status("horizon_stop"), c("INCOMPLETE", "valuation_horizon_exhausted"))
  expect_identical(runs$horizon_stop$completion$affected_exposure, 20)
  expect_identical(session(runs$horizon_stop$completion$affected_exposure_ts_utc), 3L)
  expect_identical(equity("horizon_stop"), c(120, 120))

  # Entitled on day 2 and sold at that day's open: the refused cash stops the
  # run there on an instrument that is no longer held, with its current mark.
  expect_identical(skipped("refusal_sold"), integer())
  expect_identical(marks("refusal_sold"), rows(2, "stopped", 0, 10, "current_close", 0))
  expect_identical(status("refusal_sold"), c("INCOMPLETE", "corporate_action_cash_refused"))
  expect_identical(runs$refusal_sold$completion$affected_exposure, 0)
  expect_identical(equity("refusal_sold"), 120)
})

test_that("a schedule with no due pulse refuses a flat run but runs a held opening, and needs declared sessions", {
  snapshot <- schedule_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  yearly <- function(opening) {
    ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), opening = opening,
                            cost_model = ledgr::ledgr_cost_zero(), schedule = ledgr::ledgr_schedule_year_start())
  }
  flat <- yearly(ledgr::ledgr_opening(cash = 1000))
  expect_error(ledgr::ledgr_run(flat, run_id = "never"), class = "ledgr_schedule_no_decision")
  sweep <- ledgr::ledgr_sweep(flat, ledgr::ledgr_grid_named(one = list(strategy = list())))
  expect_identical(sweep$status, "FAILED")
  expect_match(sweep$error_class, "ledgr_schedule_no_decision", fixed = TRUE)
  # Two AAA held from the opening are valued on every pulse (close 10 + k).
  bt <- ledgr::ledgr_run(yearly(ledgr::ledgr_opening(cash = 1000, positions = c(AAA = 2), cost_basis = c(AAA = 5))),
                         run_id = "held")
  on.exit(close(bt), add = TRUE)
  expect_identical(as.data.frame(ledgr::ledgr_results(bt, "equity"))$positions_value, 2 * (10 + 1:10))
  info <- ledgr::ledgr_run_info(snapshot, "held")
  expect_identical(list(info$status, info$decision_pulse_count, info$scheduled_skip_count), list("DONE", 0L, 10L))
  # A fact-free snapshot has no session axis to schedule on.
  dense <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(1, 2, 3))), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(dense), add = TRUE)
  expect_error(ledgr::ledgr_experiment(dense, function(ctx, params) ctx$hold(), opening = ledgr::ledgr_opening(cash = 1),
                                       cost_model = ledgr::ledgr_cost_zero(), schedule = ledgr::ledgr_schedule_week_start()),
               class = "ledgr_schedule_sessions_required")
})
