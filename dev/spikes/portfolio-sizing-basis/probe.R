# Stage 1 design evidence, not a product test or an API implementation.
# Run with an installed release/v0.2.3 development build, NMOF and quadprog
# visible in .libPaths(). Uses synthetic data and temporary DuckDB stores only.
library(ledgr)

# Five callbacks, all using currently available public ledgr entry points.

plain_minvar <- function(ctx, params) {
  returns <- ledgr_history_matrix(
    ctx, feature = "return_1", lookback = params$lookback, min_instruments = 2L
  )
  if (!ledgr_passed_warmup(returns)) return(ctx$hold())
  weights <- ledgr_align_weights(NMOF::minvar(cov(returns)), returns)
  ledgr_target_rebalance(ctx, weights = weights, invest_fraction = params$invested)
}

turnover_minvar <- function(ctx, params) {
  active <- setdiff(ctx$universe[ctx$buyable], params$keep)
  returns <- ledgr_history_matrix(
    ctx, feature = "return_1", instruments = active,
    lookback = params$lookback, min_instruments = 2L
  )
  if (!ledgr_passed_warmup(returns)) return(ctx$hold())
  ids <- colnames(returns)
  kept <- setdiff(ctx$universe[ctx$held], ids)
  budget <- params$invested * (ctx$equity - sum(abs(ctx$holding_value[kept])))
  if (!is.finite(budget) || budget <= 0) return(ctx$hold())
  current <- ctx$holding_value[ids] / budget
  n <- length(ids)
  solution <- quadprog::solve.QP(
    Dmat = 2 * (cov(returns) + diag(params$penalty, n)),
    dvec = 2 * params$penalty * current,
    Amat = cbind(rep(1, n), diag(n)), bvec = c(1, rep(0, n)), meq = 1L
  )$solution
  solution <- pmax(solution, 0)
  weights <- ledgr_align_weights(solution / sum(solution), returns)
  ledgr_target_adjust(
    ctx, weights = weights, capital_base = "remaining_equity",
    invest_fraction = params$invested
  )
}

momento_cap <- function(ctx, params) {
  picks <- ledgr_select_top(ctx$return_5, n = params$n, within = ctx$buyable)
  if (length(picks) < params$n) return(ctx$hold())
  reference <- ledgr_weight_equal(picks) * params$invested
  current <- ctx$holding_value[picks] / ctx$equity
  resize <- picks[!ctx$held[picks] | abs(reference - current) > params$band]
  exit <- ctx$held & !(ctx$universe %in% picks) & params$sell_leaver

  kept <- setdiff(ctx$universe[ctx$held & !exit], resize)
  budget <- params$invested * (ctx$equity - sum(abs(ctx$holding_value[kept])))
  if (!is.finite(budget)) return(ctx$hold())
  weights <- ledgr_weight_equal(resize)
  entrants <- !ctx$held[resize]
  if (budget > 0) {
    weights[entrants] <- pmin(weights[entrants], params$entrant_cap / budget)
  }
  ledgr_target_adjust(
    ctx, weights = weights, exit = exit,
    capital_base = "remaining_equity", invest_fraction = params$invested
  )
}

fixed_mix_band <- function(ctx, params) {
  current <- ctx$holding_value[names(params$reference)] / ctx$equity
  move <- abs(params$reference - current) > params$band
  ledgr_target_adjust(
    ctx, weights = params$reference[move], capital_base = "total_equity"
  )
}

partial_move <- function(ctx, params) {
  if (params$alpha == 0) return(ctx$hold())
  current <- ctx$holding_value[names(params$reference)] / ctx$equity
  weights <- (1 - params$alpha) * current + params$alpha * params$reference
  ledgr_target_adjust(ctx, weights = weights, capital_base = "total_equity")
}

# Prototype stand-ins, NOT installed API. Trial sizing recovers the *native*
# base and reservation; a real API must share the resolver, not size twice.
# The prototype is for long-only adjustments without add_value only.

balance_at <- function(ctx) {
  list(ctx$ts_utc, ctx$universe, ctx$equity, ctx$position,
    ctx$holding_value, ctx$buyable, ctx$close)
}

adjust_basis <- function(ctx, instruments, exit = NULL,
                         capital_base = "remaining_equity", invest_fraction = 1) {
  ids <- if (is.matrix(instruments)) colnames(instruments) else instruments
  stopifnot(length(ids) > 0L)
  preview <- ledgr_target_adjust(
    ctx, weights = ledgr_weight_equal(ids), exit = exit,
    capital_base = capital_base, invest_fraction = invest_fraction
  )
  sizing <- attr(preview, "sizing", exact = TRUE)
  budget <- sizing$capital_base_value * invest_fraction
  stopifnot(is.finite(budget), budget > 0)
  list(instruments = ids, exit = exit, capital_base = capital_base,
    invest_fraction = invest_fraction, budget = budget,
    current_weights = ctx$holding_value[ids] / budget, balance = balance_at(ctx))
}

read_adjustment <- function(...) {
  view <- adjust_basis(...)
  view[c("budget", "current_weights")]
}

adjust_using_basis <- function(ctx, weights, basis) {
  if (!identical(balance_at(ctx), basis$balance)) stop("basis is from a different decision")
  if (anyDuplicated(names(weights)) || !setequal(names(weights), basis$instruments)) {
    stop("basis instrument set changed")
  }
  ledgr_target_adjust(
    ctx, weights = weights, exit = basis$exit,
    capital_base = basis$capital_base, invest_fraction = basis$invest_fraction
  )
}

turnover_weights <- function(returns, current, penalty) {
  n <- ncol(returns)
  solution <- quadprog::solve.QP(
    Dmat = 2 * (cov(returns) + diag(penalty, n)), dvec = 2 * penalty * current,
    Amat = cbind(rep(1, n), diag(n)), bvec = c(1, rep(0, n)), meq = 1L
  )$solution
  solution <- pmax(solution, 0)
  ledgr_align_weights(solution / sum(solution), returns)
}

turnover_proposed <- function(ctx, p, bound) {
  active <- setdiff(ctx$universe[ctx$buyable], p$keep)
  returns <- ledgr_history_matrix(
    ctx, feature = "return_1", instruments = active,
    lookback = p$lookback, min_instruments = 2L
  )
  if (!ledgr_passed_warmup(returns)) return(ctx$hold())
  prepare <- if (bound) adjust_basis else read_adjustment
  basis <- prepare(ctx, instruments = returns, invest_fraction = p$invested)
  weights <- turnover_weights(returns, basis$current_weights, p$penalty)
  target <- if (bound) {
    adjust_using_basis(ctx, weights, basis)
  } else {
    ledgr_target_adjust(ctx, weights = weights,
      capital_base = "remaining_equity", invest_fraction = p$invested)
  }
  list(budget = basis$budget, ids = colnames(returns), target = target)
}

momento_proposed <- function(ctx, p, bound, change_exits = FALSE) {
  picks <- ledgr_select_top(ctx$return_5, n = p$n, within = ctx$buyable)
  reference <- ledgr_weight_equal(picks) * p$invested
  current <- ctx$holding_value[picks] / ctx$equity
  resize <- picks[!ctx$held[picks] | abs(reference - current) > p$band]
  exit <- ctx$held & !(ctx$universe %in% picks) & p$sell_leaver
  prepare <- if (bound) adjust_basis else read_adjustment
  basis <- prepare(ctx, instruments = resize, exit = exit, invest_fraction = p$invested)
  weights <- ledgr_weight_equal(resize)
  entrants <- !ctx$held[resize]
  weights[entrants] <- pmin(weights[entrants], p$entrant_cap / basis$budget)
  target <- if (bound) {
    adjust_using_basis(ctx, weights, basis)
  } else {
    if (change_exits) exit[] <- FALSE
    ledgr_target_adjust(ctx, weights = weights, exit = exit,
      capital_base = "remaining_equity", invest_fraction = p$invested)
  }
  list(budget = basis$budget, target = target, basis = basis, weights = weights)
}

make_book <- function(geometry, absent_sale_bar = FALSE) {
  dates <- seq(as.Date("2024-01-08"), as.Date("2024-02-08"), by = "day")
  is_open <- as.POSIXlt(dates)$wday %in% 1:5
  midnight <- as.POSIXct(dates, tz = "UTC")
  close <- midnight + 16 * 3600
  calendar <- data.frame(
    session_date = dates, status = ifelse(is_open, "open", "closed"),
    session_open = midnight + 10 * 3600, session_close = close
  )
  calendar[!is_open, c("session_open", "session_close")] <- NA
  open_dates <- dates[is_open]
  k <- which(open_dates == as.Date("2024-02-01"))
  n <- length(open_dates)
  if (geometry == "rotation") {
    old <- c(AAA = 90, BBB = 80, CCC = 85, DDD = 75, EEE = 105)
    prices <- lapply(old, function(p) ifelse(open_dates < as.Date("2024-01-31"), p, 100))
    positions <- c(AAA = 22, BBB = 30, CCC = 12, EEE = 10)
    cash <- 2600
  } else {
    paths <- list(
      AAA = cumsum(rep(c(1, -1, 1, -1) * 0.008, length.out = n)),
      BBB = cumsum(rep(c(1, 1, -1, -1) * 0.008, length.out = n))
    )
    if (geometry != "plain") paths$CORE <- numeric(n)
    if (geometry %in% c("complete", "drop")) {
      paths$DROP <- cumsum(rep(c(1, -1, -1, 1) * 0.008, length.out = n))
    }
    prices <- lapply(paths, function(p) 100 * exp(p - p[k]))
    positions <- switch(geometry, plain = NULL,
      core = c(AAA = 600, BBB = 120, CORE = 200),
      c(AAA = 600, BBB = 120, CORE = 200, DROP = 50))
    cash <- 100000 - sum(positions) * 100
  }
  bars <- do.call(rbind, lapply(names(prices), function(id) {
    p <- prices[[id]]
    open <- p
    open[k + 1L] <- 100
    data.frame(instrument_id = id, ts_utc = close[is_open], open = open,
      high = pmax(p, open), low = pmin(p, open), close = p, volume = 100000)
  }))
  if (geometry == "drop") {
    bad <- bars$instrument_id == "DROP" & as.Date(bars$ts_utc, tz = "UTC") ==
      as.Date("2024-01-23")
    bars <- bars[!bad, ]
  }
  if (absent_sale_bar) {
    bad <- bars$instrument_id == "EEE" & as.Date(bars$ts_utc, tz = "UTC") ==
      as.Date("2024-02-02")
    bars <- bars[!bad, ]
  }
  snapshot <- ledgr_snapshot_from_df(
    bars, db_path = tempfile(fileext = ".duckdb"), snapshot_id = "ws10_exercises",
    facts = ledgr_facts(ledgr_facts_sessions(
      calendar, venue_id = "TEST", knowledge = "assume_effective", timezone = "UTC"
    )),
    price_basis = "split_adjusted"
  )
  list(snapshot = snapshot, opening = ledgr_opening(
    cash = cash, positions = positions,
    cost_basis = if (is.null(positions)) NULL else positions * 0 + 100
  ))
}

run_case <- function(label, book, strategy, p, lookback = 1L) {
  exp <- ledgr_experiment(
    book$snapshot, strategy, opening = book$opening,
    features = list(ledgr_ind_returns(lookback)), cost_model = ledgr_cost_zero(),
    schedule = ledgr_schedule_month_start()
  )
  ctx <- ledgr_pulse_snapshot(exp, ts_utc = ledgr_utc("2024-02-01 16:00:00"), params = p)
  target <- strategy(ctx, p)
  bt <- ledgr_run(exp, params = p)
  on.exit(close(bt))
  fills <- ledgr_results(bt, "fills")
  diag <- ledgr_results(bt, "diagnostics")
  actual <- ctx$position
  for (i in seq_len(nrow(fills))) {
    id <- fills$instrument_id[[i]]
    actual[[id]] <- actual[[id]] + if (fills$side[[i]] == "BUY") fills$qty[[i]] else -fills$qty[[i]]
  }
  sizing <- attr(target, "sizing", exact = TRUE)
  origin <- attr(target, "origin", exact = TRUE)
  budget <- if (!is.null(sizing)) sizing$capital_base_value * origin$invest_fraction else NA_real_
  n_decisions <- ledgr_run_info(book$snapshot, bt$run_id)$decision_pulse_count
  stopifnot(n_decisions == 1L)
  cat("\n", label, " equity=", ctx$equity, " budget=", budget, "\n", sep = "")
  print(rbind(before = as.numeric(ctx$position), target = as.numeric(target),
    filled = as.numeric(actual)), quote = FALSE)
  cat("Axis:", ctx$universe, "\n")
  print(as.data.frame(fills[, c("instrument_id", "side", "qty")]))
  list(ctx = ctx, exp = exp, target = target, actual = actual, budget = budget, diag = diag)
}

same_qty <- function(a, b) {
  identical(as.numeric(a), as.numeric(b)) &&
    (is.null(names(a)) || is.null(names(b)) || identical(names(a), names(b)))
}

check_turnover <- function(result, p, budget, ids) {
  ro <- turnover_proposed(result$ctx, p, bound = FALSE)
  bound <- turnover_proposed(result$ctx, p, bound = TRUE)
  stopifnot(same_qty(ro$target, result$target), same_qty(bound$target, result$target),
    same_qty(result$target, result$actual),
    identical(ro$ids, ids), identical(bound$ids, ids),
    ro$budget == budget, bound$budget == budget, result$budget == budget)
  cat("Read-only and bound targets match; admitted IDs:", ids, "\n")
}

main <- function() {
  plain_book <- make_book("plain")
  core_book <- make_book("core")
  complete_book <- make_book("complete")
  drop_book <- make_book("drop")
  rotation_book <- make_book("rotation")
  missing_book <- make_book("rotation", absent_sale_bar = TRUE)
  on.exit(for (book in list(plain_book, core_book, complete_book, drop_book, rotation_book, missing_book)) {
    ledgr_snapshot_close(book$snapshot)
  })

  p <- list(keep = "CORE", invested = .90, lookback = 12L, penalty = .0002)
  plain <- run_case("1 Plain GMV", plain_book, plain_minvar, p)
  stopifnot(plain$budget == 90000, same_qty(plain$target, plain$actual),
    all(abs(as.numeric(plain$target) - 450) <= 1))

  core <- run_case("2 Turnover GMV; keep CORE", core_book, turnover_minvar, p)
  check_turnover(core, p, 72000, c("AAA", "BBB"))
  stopifnot(same_qty(core$target, c(537, 182, 200)))
  complete <- run_case("2a Paired book; DROP has history", complete_book, turnover_minvar, p)
  check_turnover(complete, p, 72000, c("AAA", "BBB", "DROP"))
  drop <- run_case("2b Same opening book; DROP fails history admission", drop_book, turnover_minvar, p)
  check_turnover(drop, p, 67500, c("AAA", "BBB"))
  stopifnot(drop$actual[["DROP"]] == 50, drop$actual[["CORE"]] == 200)

  p <- list(n = 4L, invested = .90, band = .02, sell_leaver = TRUE, entrant_cap = 2000)
  sell <- run_case("3 Momento; sell leaver, cap entrant", rotation_book, momento_cap, p, 5L)
  ro <- momento_proposed(sell$ctx, p, bound = FALSE)
  bound <- momento_proposed(sell$ctx, p, bound = TRUE)
  stopifnot(sell$budget == 7020, ro$budget == 7020, bound$budget == 7020,
    same_qty(sell$actual, c(22, 23, 23, 20, 0)),
    same_qty(sell$target, ro$target), same_qty(sell$target, bound$target))
  mismatch <- momento_proposed(sell$ctx, p, bound = FALSE, change_exits = TRUE)
  stopifnot(mismatch$budget == 7020, !same_qty(mismatch$target, sell$target),
    mismatch$target[["EEE"]] == 10)
  refused <- tryCatch(adjust_using_basis(sell$ctx, bound$weights[names(bound$weights) != "BBB"], bound$basis),
    error = conditionMessage)
  stopifnot(identical(refused, "basis instrument set changed"))
  next_pulse <- ledgr_pulse_snapshot(
    sell$exp, ts_utc = ledgr_utc("2024-02-02 16:00:00"), params = p
  )
  stale <- tryCatch(adjust_using_basis(next_pulse, bound$weights, bound$basis),
    error = conditionMessage)
  stopifnot(identical(stale, "basis is from a different decision"))
  cat("Silent read-only exit mismatch target (same old 7020 basis):",
    as.numeric(mismatch$target), "\nBound changed-instrument refusal:", refused,
    "\nBound later-pulse refusal:", stale, "\n")
  p$sell_leaver <- FALSE
  keep <- run_case("3a Keep leaver instead", rotation_book, momento_cap, p, 5L)
  stopifnot(keep$budget == 6120, same_qty(keep$actual, c(22, 20, 20, 20, 10)),
    same_qty(momento_proposed(keep$ctx, p, bound = TRUE)$target, keep$target))

  p$sell_leaver <- TRUE
  missing <- run_case("3b Intended exit has no next-open bar", missing_book, momento_cap, p, 5L)
  rejected <- missing$diag[missing$diag$reason_code %in% c("execution_bar_missing", "insufficient_cash"),
    c("instrument_id", "reason_code")]
  print(as.data.frame(rejected))
  stopifnot(missing$budget == 7020, same_qty(missing$target, sell$target),
    missing$actual[["EEE"]] == 10,
    same_qty(momento_proposed(missing$ctx, p, bound = TRUE)$target, missing$target),
    any(rejected$instrument_id == "EEE" & rejected$reason_code == "execution_bar_missing"))

  p$entrant_cap <- 1e6
  cash <- run_case("3c Failed sale leaves too little cash for an otherwise valid target",
    missing_book, momento_cap, p, 5L)
  rejected <- cash$diag[cash$diag$reason_code %in% c("execution_bar_missing", "insufficient_cash"),
    c("instrument_id", "reason_code")]
  print(as.data.frame(rejected))
  stopifnot(cash$budget == 7020, cash$target[["DDD"]] == 23,
    cash$actual[["DDD"]] == 0, cash$actual[["EEE"]] == 10,
    any(rejected$instrument_id == "DDD" & rejected$reason_code == "insufficient_cash"),
    same_qty(momento_proposed(cash$ctx, p, bound = TRUE)$target, cash$target))

  p <- list(reference = c(AAA = .22, BBB = .27, CCC = .15, EEE = .10), band = .02)
  band <- run_case("4 Fixed mix, whole-equity band", rotation_book, fixed_mix_band, p)
  stopifnot(same_qty(band$actual, c(22, 27, 15, 0, 10)))
  resize <- c("BBB", "CCC")
  # Alternative sizing policy must be explicit, not induced by the band.
  remaining <- adjust_basis(band$ctx, resize, invest_fraction = .90)
  as_share_of_budget <- p$reference[resize] * band$ctx$equity / remaining$budget
  same_intent <- adjust_using_basis(band$ctx, as_share_of_budget, remaining)
  wrongly_normalized <- adjust_using_basis(band$ctx,
    p$reference[resize] / sum(p$reference[resize]), remaining)
  stopifnot(remaining$budget == 6120, same_qty(same_intent, band$target),
    !same_qty(wrongly_normalized, band$target))
  cat("Same dollars on remaining basis:", as.numeric(same_intent),
    "\nWrongly re-normalizing uses budget differently:", as.numeric(wrongly_normalized), "\n")

  p <- list(reference = c(AAA = .25, BBB = .125, CCC = .125, DDD = .25, EEE = 0))
  expected <- list(c(22, 30, 12, 0, 10), c(23, 21, 12, 12, 5), c(25, 12, 12, 25, 0))
  for (i in seq_along(expected)) {
    p$alpha <- c(0, .5, 1)[[i]]
    part <- run_case(paste("5 Partial adjustment alpha", p$alpha), rotation_book, partial_move, p)
    stopifnot(same_qty(part$target, expected[[i]]), same_qty(part$actual, expected[[i]]))
  }
  cat("\nWS10_EXERCISES_OK\n")
}

main()
