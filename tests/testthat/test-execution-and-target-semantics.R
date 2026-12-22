# contracts.md#contract-availability-targets
# References: literal target vectors and hand allocation arithmetic.

test_that("restricted holdings allow hold or exit and held nonmembers may reduce without reversing", {
  current <- c(M = 0, L = 10, H = 4)
  view <- list(member = c(M = TRUE, L = FALSE, H = TRUE), target_restricted = c(M = FALSE, L = FALSE, H = TRUE))
  expect_invisible(ledgr:::ledgr_availability_validate_strategy_targets(c(M = 2, L = 5, H = 0), current, view))
  expect_invisible(ledgr:::ledgr_availability_validate_strategy_targets(c(M = 2, L = 10, H = 4), current, view))
  for (target in list(c(M = 0, L = 11, H = 4), c(M = 0, L = -1, H = 4))) {
    e <- expect_error(ledgr:::ledgr_availability_validate_strategy_targets(target, current, view),
      class = "ledgr_invalid_strategy_result")
    expect_identical(e$reason, "nonmember_exposure_increase")
    expect_identical(e$instrument_ids, "L")
  }
  e <- expect_error(ledgr:::ledgr_availability_validate_strategy_targets(c(M = 0, L = 5, H = 2), current, view),
    class = "ledgr_invalid_strategy_result")
  expect_identical(e$reason, "restricted_target")
  expect_identical(e$instrument_ids, "H")
})

test_that("post-risk targets can only shrink strategy intent and existing shorts may hold or cover", {
  expect_invisible(ledgr:::ledgr_availability_validate_post_risk(c(A = 0, B = 3), c(A = -2, B = 5)))
  for (target in c(-1, 3)) {
    e <- expect_error(ledgr:::ledgr_availability_validate_post_risk(c(A = target), c(A = 2)),
      class = "ledgr_post_risk_inadmissible")
    expect_identical(e$reason, "post_risk_inadmissible")
  }
  for (target in c(-2, -1, 0)) {
    expect_invisible(ledgr:::ledgr_availability_validate_short_exposure(c(A = target), c(A = -2)))
  }
  for (pair in list(c(-3, -2), c(-1e-9, 0))) {
    e <- expect_error(ledgr:::ledgr_availability_validate_short_exposure(c(A = pair[1]), c(A = pair[2])),
      class = "ledgr_short_exposure_unsupported")
    expect_identical(e$reason, "short_exposure_unsupported")
  }
})

test_that("short exposure refuses before any fill and declared sessions refuse compiled spot FIFO at preparation", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 4), BBB = rep(10, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = -1, BBB = 2),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
  expect_error(ledgr::ledgr_run(exp, run_id = "short-refused"), class = "ledgr_short_exposure_unsupported")
  con <- ledgr:::get_connection(snapshot)
  expect_equal(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM ledger_events WHERE run_id = 'short-refused'")$n, 0)
  expect_error(ledgr::ledgr_run(exp, compiled_accounting_model = "spot_fifo"),
    class = "ledgr_compiled_availability_unsupported")
})

test_that("rebalance and adjust reserve preserved exposure once and distinguish remaining from total capital", {
  ctx <- list(universe = c("A", "B"), equity = 1000, close = c(A = 10, B = 20),
    position = c(A = 20, B = 0), holding_value = c(A = 200, B = 0),
    member = c(A = TRUE, B = TRUE), buyable = c(A = TRUE, B = TRUE))
  expect_error(ledgr::ledgr_target_rebalance(ctx, weights = c(B = 1), keep = "A"),
    "capital_base", class = "ledgr_invalid_strategy_helper")
  remaining <- ledgr::ledgr_target_rebalance(ctx, weights = c(B = 1), keep = "A", capital_base = "remaining_equity")
  total <- ledgr::ledgr_target_rebalance(ctx, weights = c(B = 0.5), keep = "A", capital_base = "total_equity")
  expect_equal(as.numeric(remaining), c(20, 40), tolerance = 0)
  expect_identical(names(remaining), c("A", "B"))
  expect_equal(as.numeric(total), c(20, 25), tolerance = 0)
  adjust <- ledgr::ledgr_target_adjust(ctx, weights = c(B = 0.5))
  expect_equal(as.numeric(adjust), c(20, 25), tolerance = 0)
  rebalance <- ledgr::ledgr_target_rebalance(ctx, weights = c(B = 0.5), invest_fraction = 0.8)
  expect_equal(as.numeric(rebalance), c(0, 20), tolerance = 0)
})

test_that("unpriced rebalance weights remain unspent and held skipped exposure caps priced allocations", {
  ctx <- list(universe = c("A", "B"), equity = 1000, close = c(A = 10, B = NA_real_),
    position = c(A = 0, B = 0), holding_value = c(A = 0, B = 0), availability_active = TRUE,
    members = c("A", "B"), member = c(A = TRUE, B = TRUE), buyable = c(A = TRUE, B = TRUE))
  unheld <- ledgr::ledgr_target_rebalance(ctx, weights = c(A = 0.5, B = 0.5), invest_fraction = 0.9)
  expect_equal(as.numeric(unheld), c(45, 0), tolerance = 0)
  expect_identical(attr(unheld, "sizing_skipped"), "B")
  ctx$position <- c(A = 10, B = 45)
  ctx$holding_value <- c(A = 100, B = 900)
  held <- ledgr::ledgr_target_rebalance(ctx, weights = c(A = 0.5, B = 0.5))
  # E=900, V=500, s=(1000-900)/500=.2: floor(.2*500/10)=10.
  expect_equal(as.numeric(held), c(10, 45), tolerance = 0)
  ctx$holding_value["B"] <- NA_real_
  expect_error(ledgr::ledgr_target_rebalance(ctx, weights = c(A = 0.5, B = 0.5)),
    class = "ledgr_target_sizing_unavailable")
})

# LDG-2973: skipping an unpriced member is observable even after as.numeric/c().
test_that("sizing skips survive raw target conversion in committed and memory diagnostics", {
  snapshot <- availability_snapshot(list(AAA = rep(10, 4), BBB = c(NA, 20, 20, NA)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    c(ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 0.5, BBB = 0.5), invest_fraction = 0.9))
  }, opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  fills <- ledgr::ledgr_results(bt, "fills")
  expect_identical(fills$instrument_id, c("AAA", "BBB"))
  expect_equal(fills$qty, c(45, 22), tolerance = 0)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  skipped <- d[d$stage == "decision" & d$reason_code == "sizing_unavailable", ]
  expect_identical(skipped$instrument_id, c("BBB", "BBB"))
  expect_equal(skipped$target, c(0, 22), tolerance = 0)
  expect_identical(skipped$ts_utc, as.POSIXct(c("2020-01-01 16:00:00", "2020-01-04 16:00:00"), tz = "UTC"))
  candidate <- ledgr::ledgr_candidate(ledgr::ledgr_sweep(exp, data.frame(qty = 1)), 1L)
  memory <- candidate$diagnostics
  memory <- memory[memory$stage == "decision" & memory$reason_code == "sizing_unavailable", ]
  expect_identical(memory$instrument_id, "BBB")
  expect_equal(memory$target, 22, tolerance = 0)
})

# Quantity steps (Cut 44): the book decisions are those of whole units; only
# the sized quantity moves onto the step grid. Hand arithmetic beside each.
test_that("fractional steps keep, reserve, sell and skip exactly as whole units and size on their grid", {
  # A held off its 0.01 grid at 0.123456 (marked 3), B unheld on 0.1 steps
  # at 7, L a held leaver at 4.
  ctx <- list(universe = c("A", "B", "L"), equity = 1000, close = c(A = 3, B = 7, L = 4),
    position = c(A = 0.123456, B = 0, L = 1.5), holding_value = c(A = 0.123456 * 3, B = 0, L = 6),
    member = c(A = TRUE, B = TRUE, L = FALSE), buyable = c(A = TRUE, B = TRUE, L = FALSE),
    .quantity_digits = c(A = 2L, B = 1L, L = 1L))
  whole <- ctx
  whole$.quantity_digits <- NULL
  # A kept and reserved once (0.370368); L sold. B: 0.5 * (1000 - 0.370368)
  # = 499.814816; 71.4 * 7 = 499.8 fits, 71.5 * 7 = 500.5 does not; whole 71.
  stepped <- ledgr::ledgr_target_rebalance(ctx, weights = c(B = 0.5), keep = "A", index_leavers = "sell",
    capital_base = "remaining_equity")
  expect_identical(c(stepped), c(A = 0.123456, B = 71.4, L = 0))
  expect_identical(c(ledgr::ledgr_target_rebalance(whole, weights = c(B = 0.5), keep = "A", index_leavers = "sell",
    capital_base = "remaining_equity")), c(A = 0.123456, B = 71, L = 0))
  expect_identical(attr(stepped, "sizing_evidence")$reason_code[attr(stepped, "sizing_evidence")$instrument_id == "L"],
    "sizing_liquidation")

  # The off-grid holding: an add of 0.001 (0.00033 units, under one 0.01
  # step) keeps it exactly as rounded; an add of 1 buys 33 steps
  # (0.33 * 3 = 0.99 fits, 0.34 * 3 = 1.02 does not) onto H, not onto the grid;
  # a zero weight sells it all.
  kept <- ledgr::ledgr_target_adjust(ctx, add_value = c(A = 0.001))
  expect_identical(c(kept)[["A"]], 0.123456)
  expect_identical(attr(kept, "sizing_evidence")$reason_code, "sizing_rounded")
  expect_identical(c(ledgr::ledgr_target_adjust(ctx, add_value = c(A = 1)))[["A"]], 0.123456 + 0.33)
  zero <- ledgr::ledgr_target_rebalance(ctx, weights = c(A = 0), index_leavers = "sell")
  expect_identical(c(zero)[["A"]], 0)
  expect_identical(attr(zero, "sizing_evidence")$reason_code[attr(zero, "sizing_evidence")$instrument_id == "A"],
    "sizing_liquidation")

  # An unpriced held member keeps its 8 and caps the priced allocation:
  # E = 80, V = 40, s = (100 - 80) / 40 = 0.5, so A's budget is 20;
  # 6.6 * 3 = 19.8 fits, 6.7 * 3 = 20.1 does not; whole units give 6.
  unpriced <- list(universe = c("A", "C"), equity = 100, close = c(A = 3, C = NA_real_),
    position = c(A = 0, C = 8), holding_value = c(A = 0, C = 80), availability_active = TRUE,
    members = c("A", "C"), member = c(A = TRUE, C = TRUE), buyable = c(A = TRUE, C = TRUE),
    .quantity_digits = c(A = 1L, C = 1L))
  held <- ledgr::ledgr_target_rebalance(unpriced, weights = c(A = 0.4, C = 0.2))
  expect_identical(c(held), c(A = 6.6, C = 8))
  evidence <- attr(held, "sizing_evidence")
  expect_identical(evidence$reason_code, c("sizing_rounded", "sizing_unavailable"))
  expect_identical(evidence$requested_quantity[[1L]], 40 / 3)
  expect_identical(evidence$pre_floor_quantity[[1L]], 40 * 0.5 / 3)
  expect_identical(attr(held, "sizing_skipped"), "C")
})

test_that("a fractional holding bought on its step meets its terminal outcome at that quantity", {
  # Day 1 adds 25 of A at 10 on 0.1 steps: 2.5 exactly, filled at day 2's
  # open. A has no close after day 2 and is known bankrupt at day 4; the
  # default writes it off at 0, a realized loss of 25.
  snapshot <- availability_snapshot(list(A = c(10, 10, NA, NA), C = rep(1, 4)),
    families = list(availability_terminal("A", day = 4L)), venue_id = "XNYS", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    if (ctx$ts_utc == "2020-01-01T16:00:00Z") ledgr::ledgr_target_adjust(ctx, add_value = c(A = 25)) else ctx$hold()
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(1),
    quantity_step = c(A = 0.1))
  bt <- ledgr::ledgr_run(exp, run_id = "fractional-terminal")
  on.exit(close(bt), add = TRUE)
  fills <- ledgr::ledgr_results(bt, "fills")
  expect_identical(fills$instrument_id, "A")
  expect_identical(fills$qty, 2.5)
  ledger <- ledgr::ledgr_results(bt, "ledger")
  expect_identical(ledger$position_delta[ledger$event_type == "DISPOSITION"], -2.5)
  outcome <- ledgr::ledgr_corporate_action_summary(bt)$terminal_outcomes
  expect_identical(outcome$choice, "write_off")
  expect_identical(outcome$proceeds, 0)
  expect_identical(outcome$realized_model_pnl, -25)
})

test_that("a frozen holding remains visible and the rebalance reserves its exposure once", {
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, NA), BBB = rep(20, 4)),
    venue_id = "V", knowledge_time = NULL)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    if (ctx$ts_utc != "2020-01-03T16:00:00Z") return(ctx$hold())
    if (!ctx$held[["AAA"]] || ctx$buyable[["AAA"]] || ctx$holding_value[["AAA"]] != 20) stop("frozen context lost")
    ledgr::ledgr_target_rebalance(ctx, c(BBB = 1), capital_base = "remaining_equity")
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy,
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(1), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "reserved")
  on.exit(close(bt), add = TRUE)
  fills <- ledgr::ledgr_results(bt, "fills")
  expect_identical(fills$instrument_id, "BBB")
  expect_identical(fills$qty, 5)
  expect_identical(tail(ledgr::ledgr_results(bt, "equity")$cash, 1), 0)
})

# The optional sizing basis in scheduled runs, sweeps and promotion (Cut 45),
# on the synthesis's rotation book (basis_book(), helper-data.R): one
# month-start decision on 2024-02-01 resizes BBB, CCC and DDD on 90 percent of
# remaining equity, exits EEE and caps the entrant DDD. The direct strategy
# computes the same budget by hand and calls the bare verb.
basis_rotation <- function(ctx, params) {
  resize <- c("BBB", "CCC", "DDD")
  b <- ledgr::ledgr_adjust_basis(ctx, resize, capital_base = "remaining_equity",
    invest_fraction = params$invested, exit = ctx$universe == "EEE")
  if (b$budget == 0) return(ctx$hold())
  w <- ledgr::ledgr_weight_equal(resize)
  entrant <- !ctx$held[resize]
  w[entrant] <- pmin(w[entrant], params$entrant_cap / b$budget)
  ledgr::ledgr_target_adjust(ctx, weights = w, basis = b)
}

direct_rotation <- function(ctx, params) {
  resize <- c("BBB", "CCC", "DDD")
  exit <- ctx$universe == "EEE"
  kept <- setdiff(ctx$universe[ctx$held & !exit], resize)
  budget <- params$invested * (ctx$equity - sum(abs(ctx$holding_value[kept])))
  w <- ledgr::ledgr_weight_equal(resize)
  entrant <- !ctx$held[resize]
  w[entrant] <- pmin(w[entrant], params$entrant_cap / budget)
  ledgr::ledgr_target_adjust(ctx, weights = w, exit = exit, capital_base = "remaining_equity",
    invest_fraction = params$invested)
}

test_that("a basis strategy runs, sweeps and promotes to the direct strategy's quantities, fills and diagnostics", {
  results <- function(bt) {
    lapply(c(fills = "fills", equity = "equity", diagnostics = "diagnostics"), function(what) {
      x <- as.data.frame(ledgr::ledgr_results(bt, what))
      x[setdiff(names(x), "run_id")]
    })
  }
  for (case in list(list(absent = FALSE, cap = 2000), list(absent = TRUE, cap = 2000),
                    list(absent = TRUE, cap = 1e6))) local({
    book <- basis_book("rotation", absent_sale_bar = case$absent)
    withr::defer(ledgr::ledgr_snapshot_close(book$snapshot))
    params <- list(invested = 0.9, entrant_cap = case$cap)
    experiment <- function(strategy) {
      ledgr::ledgr_experiment(book$snapshot, strategy, opening = book$opening, cost_model = ledgr::ledgr_cost_zero(),
        schedule = ledgr::ledgr_schedule_month_start())
    }
    tag <- paste0(if (case$absent) "absent" else "present", "-", case$cap)
    basis_exp <- experiment(basis_rotation)
    with_basis <- ledgr::ledgr_run(basis_exp, params = params, run_id = paste0("basis-", tag))
    withr::defer(close(with_basis))
    direct <- ledgr::ledgr_run(experiment(direct_rotation), params = params, run_id = paste0("direct-", tag))
    withr::defer(close(direct))
    expect_identical(results(with_basis), results(direct))
    fills <- as.data.frame(ledgr::ledgr_results(with_basis, "fills"))
    diagnostics <- as.data.frame(ledgr::ledgr_results(with_basis, "diagnostics"))
    rejected <- diagnostics[diagnostics$reason_code %in% c("execution_bar_missing", "insufficient_cash"), ]
    expect_identical(ledgr::ledgr_run_completion(with_basis)$insufficient_cash_count,
      if (case$absent && case$cap > 2000) 1L else 0L)
    bought <- function(id) sum(fills$qty[fills$instrument_id == id & fills$side == "BUY"])
    if (!case$absent) {
      # BBB 30 -> 23, CCC 12 -> 23, DDD 0 -> 20, EEE 10 -> 0, AAA kept.
      expect_identical(bought("DDD"), 20)
      expect_identical(sum(fills$qty[fills$instrument_id == "EEE"]), 10)
      expect_identical(nrow(rejected), 0L)
    } else if (case$cap == 2000) {
      # EEE's sale has no next-open bar; the rest fills as intended.
      expect_identical(rejected$instrument_id, "EEE")
      expect_identical(rejected$reason_code, "execution_bar_missing")
      expect_identical(bought("DDD"), 20)
    } else {
      # Uncapped, DDD's 23 shares need EEE's missing proceeds.
      expect_identical(sort(rejected$instrument_id), c("DDD", "EEE"))
      expect_identical(rejected$reason_code[rejected$instrument_id == "DDD"], "insufficient_cash")
      expect_identical(bought("DDD"), 0)
    }
    sweep <- ledgr::ledgr_sweep(basis_exp, ledgr::ledgr_grid_named(one = list(strategy = params)))
    expect_identical(sweep$final_equity, utils::tail(ledgr::ledgr_results(with_basis, "equity")$equity, 1L))
    promoted <- ledgr::ledgr_promote(basis_exp, ledgr::ledgr_candidate(sweep, "one"), run_id = paste0("promoted-", tag))
    withr::defer(close(promoted))
    expect_identical(results(promoted), results(with_basis))
  })
})

# The synthesis's turnover books: CORE is kept outside the estimation and,
# on the drop book, held DROP fails the twelve-session history read. Both
# strategies resize the admitted AAA and BBB to 0.75 and 0.25 of 90 percent
# of remaining equity; the direct one calls the bare verb.
basis_turnover <- function(ctx, params) {
  active <- setdiff(ctx$universe[ctx$buyable], "CORE")
  returns <- ledgr::ledgr_history_matrix(ctx, feature = "return_1", instruments = active, lookback = 12L,
    min_instruments = 2L)
  if (!ledgr::ledgr_passed_warmup(returns)) return(ctx$hold())
  b <- ledgr::ledgr_adjust_basis(ctx, returns, capital_base = "remaining_equity", invest_fraction = 0.9)
  if (b$budget == 0) return(ctx$hold())
  ledgr::ledgr_target_adjust(ctx, weights = ledgr::ledgr_align_weights(c(AAA = 0.75, BBB = 0.25), returns),
    basis = b)
}

direct_turnover <- function(ctx, params) {
  active <- setdiff(ctx$universe[ctx$buyable], "CORE")
  returns <- ledgr::ledgr_history_matrix(ctx, feature = "return_1", instruments = active, lookback = 12L,
    min_instruments = 2L)
  if (!ledgr::ledgr_passed_warmup(returns)) return(ctx$hold())
  ledgr::ledgr_target_adjust(ctx, weights = ledgr::ledgr_align_weights(c(AAA = 0.75, BBB = 0.25), returns),
    capital_base = "remaining_equity", invest_fraction = 0.9)
}

test_that("a history-derived basis keeps CORE and an excluded DROP in runs, sweeps and promotion", {
  results <- function(bt) {
    lapply(c(fills = "fills", equity = "equity", diagnostics = "diagnostics"), function(what) {
      x <- as.data.frame(ledgr::ledgr_results(bt, what))
      x[setdiff(names(x), "run_id")]
    })
  }
  # Next opens of 100: core 600 -> 540 AAA and 120 -> 180 BBB; drop 600 -> 506
  # AAA and 120 -> 168 BBB. CORE and DROP do not trade.
  for (case in list(list(geometry = "core", aaa = 60, bbb = 60), list(geometry = "drop", aaa = 94, bbb = 48))) local({
    book <- basis_book(case$geometry)
    withr::defer(ledgr::ledgr_snapshot_close(book$snapshot))
    experiment <- function(strategy) {
      ledgr::ledgr_experiment(book$snapshot, strategy, opening = book$opening,
        features = list(ledgr::ledgr_ind_returns(1L)), cost_model = ledgr::ledgr_cost_zero(),
        schedule = ledgr::ledgr_schedule_month_start())
    }
    basis_exp <- experiment(basis_turnover)
    with_basis <- ledgr::ledgr_run(basis_exp, run_id = paste0("basis-", case$geometry))
    withr::defer(close(with_basis))
    direct <- ledgr::ledgr_run(experiment(direct_turnover), run_id = paste0("direct-", case$geometry))
    withr::defer(close(direct))
    fills <- as.data.frame(ledgr::ledgr_results(with_basis, "fills"))
    expect_identical(fills$instrument_id, c("AAA", "BBB"))
    expect_identical(fills$side, c("SELL", "BUY"))
    expect_identical(fills$qty, c(case$aaa, case$bbb))
    expect_identical(results(with_basis), results(direct))
    sweep <- ledgr::ledgr_sweep(basis_exp, ledgr::ledgr_grid_named(one = list(strategy = list())))
    expect_identical(sweep$final_equity, utils::tail(ledgr::ledgr_results(with_basis, "equity")$equity, 1L))
    promoted <- ledgr::ledgr_promote(basis_exp, ledgr::ledgr_candidate(sweep, "one"),
      run_id = paste0("promoted-", case$geometry))
    withr::defer(close(promoted))
    expect_identical(results(promoted), results(with_basis))
  })
})

test_that("a basis kept from an earlier live pulse refuses on the next one", {
  book <- basis_book("rotation")
  withr::defer(ledgr::ledgr_snapshot_close(book$snapshot))
  seen <- new.env()
  withCallingHandlers({
    strategy <- function(ctx, params) {
      signalCondition(structure(list(ctx = ctx),
        class = c("basis_pulse", "condition")))
      ctx$hold()
    }
    exp <- ledgr::ledgr_experiment(book$snapshot, strategy, opening = book$opening, cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, run_id = "kept-basis")
    withr::defer(close(bt))
    expect_identical(seen$class, "ledgr_invalid_adjust_basis")
  }, basis_pulse = function(event) {
    if (is.null(seen$basis)) {
      seen$basis <- ledgr::ledgr_adjust_basis(event$ctx, "BBB", capital_base = "total_equity")
    } else if (is.null(seen$class)) {
      seen$class <- tryCatch({
        ledgr::ledgr_target_adjust(event$ctx, weights = c(BBB = 0.1), basis = seen$basis)
        "accepted"
      }, error = function(e) class(e)[[1L]])
    }
  })
})
