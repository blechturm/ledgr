# Compiled accounting dispatch: the spot_fifo selector's admission, its
# refusals and its equality with the canonical R path.
# contracts.md#contract-execution-compiled-accounting
#
# Independent references: the pin's recorded refusals
# (fixtures/fold-entry/compiled-refusals.csv and refusals.csv; PROVENANCE.md
# there), and the canonical R path of the same sweep.

# A one-candidate spot_fifo sweep as the pin ran it: the FAILED candidate
# row, then the condition escaping with stop_on_error (its classes without
# rlang_error, error and condition), as the pin recorded both.
spot_fifo_outcomes <- function(exp) {
  sweep <- function(stop_on_error) {
    ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(a = list(strategy = list(k = 1L))), seed = 5L,
      retain = ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed"),
      compiled_accounting_model = "spot_fifo", stop_on_error = stop_on_error)
  }
  row <- as.data.frame(sweep(FALSE))
  escaped <- tryCatch(sweep(TRUE), error = identity)
  if (!inherits(escaped, "error")) escaped <- simpleCondition("<no error>")
  data.frame(form = c("candidate_row", "stop_on_error"), status = c(row$status, NA_character_),
             class = c(row$error_class, paste(setdiff(class(escaped), c("rlang_error", "error", "condition")), collapse = "/")),
             message = c(row$error_msg, conditionMessage(escaped)), stringsAsFactors = FALSE)
}
recorded <- function(workload) {
  pin <- fixture_table("fold-entry", "compiled-refusals.csv", na = "status")
  out <- pin[pin$workload == workload, setdiff(names(pin), "workload")]
  rownames(out) <- NULL
  out
}
# Holds, with a target of 2 A.
hold_buy <- function(ctx, params) {
  targets <- ctx$hold()
  targets[["A"]] <- 2
  targets
}

test_that("a committed durable run refuses the spot_fifo selector at entry and writes no run row", {
  snapshot <- slice4_snapshot("s5_compiled")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, hold_buy, opening = ledgr::ledgr_opening(cash = 1e4),
                                 cost_model = ledgr::ledgr_cost_zero())
  refused <- tryCatch(ledgr::ledgr_run(exp, run_id = "s5-durable", compiled_accounting_model = "spot_fifo"),
                      error = identity)
  got <- data.frame(form = "ledgr_run", status = sprintf("%d run rows", nrow(ledgr::ledgr_run_list(snapshot))),
                    class = paste(setdiff(class(refused), c("rlang_error", "error", "condition")), collapse = "/"),
                    message = conditionMessage(refused), stringsAsFactors = FALSE)
  expect_identical(got, recorded("s5_compiled_durable"))
})

test_that("spot_fifo canonicalizes a fractional opening close to an exactly zero holding", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = rep(1, 4))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env(parent = emptyenv())
  withCallingHandlers({
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      signalCondition(structure(list(value = unname(ctx$position)),
        class = c("decision_observed", "condition")))
      c(AAA = 0)
    },
      opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 0.1 + 0.2), cost_basis = c(AAA = 1)),
      cost_model = ledgr::ledgr_cost_zero())
    for (model in list(NULL, "spot_fifo")) {
      seen$position <- numeric()
      sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list())),
        compiled_accounting_model = model, retain = ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed"))
      expect_identical(sweep$status, "DONE")
      expect_identical(sweep$final_equity, 100.3)
      trades <- ledgr::ledgr_sweep_trades(sweep)
      expect_identical(nrow(trades), 1L)
      expect_identical(trades$realized_pnl, 0)
      expect_identical(seen$position, c(0.1 + 0.2, 0, 0, 0))
    }
  }, decision_observed = function(event) {
    seen$position <- c(seen$position, event$value) })
})

test_that("a spot_fifo sweep refuses a corporate-action plan's CASHFLOW kind at fold entry", {
  # A cash dividend on A, entitled on day 3 and paid on day 6, held from the opening.
  at <- function(k) as.POSIXct(paste(as.Date("2020-01-01") + k - 1L, "16:00:00"), tz = "UTC")
  dividend <- data.frame(fact_id = "s5-div", subtype = "ordinary_cash_dividend", parent_instrument_id = "A",
    entitlement_time = at(3L), effective_time = at(6L), knowledge_time = at(1L) - 3600, complete = TRUE,
    refusal_reason = NA_character_, provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 0.5,
    gross_cash_validated = TRUE, recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE,
    source = "s4", stringsAsFactors = FALSE)
  snapshot <- slice4_snapshot("s5_compiled_event_kinds",
                              ledgr::ledgr_facts(ledgr::ledgr_facts_equity_corporate_actions(dividend)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, hold_buy, cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 1e4, positions = c(A = 3), cost_basis = c(A = 28)))
  expect_identical(spot_fifo_outcomes(exp), recorded("s5_compiled_event_kinds"))
})

test_that("a spot_fifo sweep refuses at fold entry when the compiled routine is missing from the install", {
  snapshot <- slice4_snapshot("s5_compiled")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  # The compiled C++ routine is the dependency boundary made absent.
  testthat::local_mocked_bindings(ledgr_cpp_spot_fifo_batch = NULL, .package = "ledgr")
  exp <- ledgr::ledgr_experiment(snapshot, hold_buy, opening = ledgr::ledgr_opening(cash = 1e4),
                                 cost_model = ledgr::ledgr_cost_zero())
  expect_identical(spot_fifo_outcomes(exp), recorded("s5_compiled_missing_native"))
})

test_that("an accounting model other than spot_fifo fails closed before any candidate runs", {
  snapshot <- slice4_snapshot("unsupported")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  called <- new.env()
  called$n <- 0L
  withCallingHandlers({
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      signalCondition(structure(list(),
        class = c("strategy_called", "condition")))
      ctx$hold()
    }, opening = ledgr::ledgr_opening(cash = 5000), cost_model = ledgr::ledgr_cost_zero())
    refused <- tryCatch(ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(a = list(strategy = list())),
                                           compiled_accounting_model = "futures_margin"), error = identity)
    pin <- fixture_table("fold-entry", "refusals.csv")
    expect_identical(c(paste(class(refused), collapse = "/"), conditionMessage(refused)),
                     unlist(pin[pin$id == "unsupported_accounting_model", c("class", "message")], use.names = FALSE))
    expect_identical(called$n, 0L)
  }, strategy_called = function(event) {
    called$n <- called$n + 1L })
})

test_that("a spot_fifo sweep accounts multi-lot partial closes exactly as the canonical R path", {
  # A, B and C on the slice-4 bars from 10,000 cash: a ten-day plan of
  # partial closes and re-openings, A and C flat at the end.
  snapshot <- slice4_snapshot("s5_compiled_lots")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    days <- format(as.POSIXct(paste(as.Date("2020-01-01") + 0:9, "16:00:00"), tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
    plan <- list(c(A = 4, B = 3), c(A = 9, C = 2), c(A = 6, B = 7), c(A = 12, C = 5), c(A = 3, B = 2), c(A = 8, C = 1),
                 c(A = 2, B = 6), c(A = 10, C = 4), c(A = 5, B = 1), c(A = 0, C = 0))
    targets <- ctx$hold()
    step <- plan[[match(ctx$ts_utc, days)]]
    targets[names(step)] <- step
    targets
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1e4),
                                 cost_model = ledgr::ledgr_cost_fixed_fee(0.25))
  sweep <- function(model) {
    ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(a = list(strategy = list())), seed = 5L,
                       retain = ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed"),
                       compiled_accounting_model = model)
  }
  r_path <- sweep(NULL)
  selected <- sweep("spot_fifo")
  expect_identical(selected$status, "DONE")
  expect_identical(selected$final_equity, r_path$final_equity)
  expect_identical(selected$n_trades, r_path$n_trades)
  drop_id <- function(x) as.data.frame(x)[setdiff(names(x), "sweep_id")]
  expect_identical(drop_id(ledgr::ledgr_sweep_returns(selected)), drop_id(ledgr::ledgr_sweep_returns(r_path)))
  trades <- drop_id(ledgr::ledgr_sweep_trades(selected))
  expect_identical(trades, drop_id(ledgr::ledgr_sweep_trades(r_path)))
  expect_gt(nrow(trades), 5L)
  # The selector is recorded when it is passed as an argument, and only then.
  expect_identical(attr(selected, "execution_assumptions")$compiled_accounting_model, "spot_fifo")
  expect_null(attr(r_path, "execution_assumptions")$compiled_accounting_model)
  withr::local_options(list(ledgr.internal.compiled_accounting_model = "spot_fifo"))
  ignored <- sweep(NULL)
  expect_null(attr(ignored, "execution_assumptions")$compiled_accounting_model)
  expect_identical(ignored$final_equity, r_path$final_equity)
})

test_that("a spot_fifo sweep with fractional quantity steps equals the R path in retained returns and closed trades", {
  # A on 0.01 steps, B on 0.001: a weighted buy, an add, a partial
  # reduction, a full sale with a weighted re-entry, another add, then holds.
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(A = c(10, 12, 11, 13, 9, 10, 11),
    B = c(5, 5.5, 6, 5, 4, 4.5, 5))), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    k <- ctx$state$k + 1L
    targets <- switch(as.character(k),
      "1" = ledgr::ledgr_target_rebalance(ctx, weights = c(A = 0.5, B = 0.3)),
      "2" = ledgr::ledgr_target_adjust(ctx, add_value = c(A = 100)),
      "3" = ledgr::ledgr_target_adjust(ctx, weights = c(A = 0.1)),
      "4" = ledgr::ledgr_target_rebalance(ctx, weights = c(B = 0.5)),
      "5" = ledgr::ledgr_target_adjust(ctx, add_value = c(B = 50)),
      ledgr::ledgr_target_adjust(ctx))
    ledgr::ledgr_strategy_result(targets, k = k)
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
    cost_model = ledgr::ledgr_cost_fixed_fee(0.25), portfolio_state = list(k = 0L),
    quantity_step = c(A = 0.01, B = 0.001))
  sweep <- function(model) {
    ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(a = list(strategy = list())), seed = 5L,
                       retain = ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed"),
                       compiled_accounting_model = model)
  }
  r_path <- sweep(NULL)
  selected <- sweep("spot_fifo")
  expect_identical(selected$status, "DONE")
  expect_identical(selected$final_equity, r_path$final_equity)
  drop_id <- function(x) as.data.frame(x)[setdiff(names(x), "sweep_id")]
  expect_identical(drop_id(ledgr::ledgr_sweep_returns(selected)), drop_id(ledgr::ledgr_sweep_returns(r_path)))
  trades <- drop_id(ledgr::ledgr_sweep_trades(selected))
  expect_identical(trades, drop_id(ledgr::ledgr_sweep_trades(r_path)))
  expect_gt(nrow(trades), 1L)
  # The quantities really are fractional: the committed run of the same
  # experiment fills off whole units.
  bt <- ledgr::ledgr_run(exp, run_id = "fractional-lots")
  on.exit(close(bt), add = TRUE)
  expect_true(any(ledgr::ledgr_results(bt, "fills")$qty %% 1 != 0))
})

test_that("a spot_fifo sweep under a parameterized weight cap equals the R path, a failing candidate included", {
  # AAA rises one unit a day from 100; 1,000 AAA are wanted on the first day
  # under a cap of 10 or 20 percent of 100,000 equity.
  bars <- constant_bars(list(AAA = 100 + 0:5))
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  buy_first <- function(ctx, params) {
    targets <- ctx$hold()
    if (identical(ctx$ts_utc, "2020-01-01T00:00:00Z")) targets[["AAA"]] <- 1000
    targets
  }
  exp <- ledgr::ledgr_experiment(snapshot, buy_first, opening = ledgr::ledgr_opening(cash = 1e5),
                                 risk_chain = ledgr::ledgr_risk_max_weight(ledgr::ledgr_param("cap")),
                                 cost_model = ledgr::ledgr_cost_zero())
  grid <- ledgr::ledgr_grid_named(low = list(strategy = list(cap = 0.10)), high = list(strategy = list(cap = 0.20)),
                                  bad = list(strategy = list(cap = 2)))
  r_path <- ledgr::ledgr_sweep(exp, grid, seed = 123L)
  selected <- ledgr::ledgr_sweep(exp, grid, seed = 123L, compiled_accounting_model = "spot_fifo")
  expect_identical(selected$status, c("DONE", "DONE", "FAILED"))
  expect_identical(selected$status, r_path$status)
  expect_identical(selected$error_class, r_path$error_class)
  expect_identical(selected$final_equity, r_path$final_equity)
  expect_identical(selected$risk_chain_hash, r_path$risk_chain_hash)
  # The cap binds: the two caps end on different equity.
  expect_false(identical(selected$final_equity[[1L]], selected$final_equity[[2L]]))
})
