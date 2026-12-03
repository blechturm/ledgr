# Strategy outputs and helper values (contracts.md#contract-strategy-outputs):
# the reference helper pipeline (return signal, top and lowest selection,
# equal weights), the ctx-first target verbs and their book policy, and the
# helper value types; and the executed minimum-variance article
# (contracts.md#contract-documentation-strategy-context).
#
# Reference: literal IDs, weights and target quantities written from literal
# scores, prices, equity and holdings; the article's targets against an
# independently enumerated long-only minimum-variance solution.
# Negative: the pin's recorded class chain and literal message for the helper
# value types (fixtures/strategy-surface/refusals.csv); the contracted refusal
# classes of the selection and target helpers.
#
# Not tested here: target validation of a strategy's return value and the
# structured result (test-fold-strategy-outputs.R), the context-mode helper
# entrances and eligibility (test-strategy-context-entrances.R) and the
# signal wrapper (test-strategy-supported-surface.R).

# A hand-built context: four instruments, OLD a held nonmember and MISS
# without a close, 1000 of equity and 400 of cash.
target_context <- function() {
  list(
    universe = c("AAA", "BBB", "OLD", "MISS"),
    equity = 1000,
    cash = 400,
    close = c(AAA = 10, BBB = 20, OLD = 5, MISS = NA_real_),
    position = c(AAA = 10, BBB = 5, OLD = 4, MISS = 2),
    held = c(AAA = TRUE, BBB = TRUE, OLD = TRUE, MISS = TRUE),
    member = c(AAA = TRUE, BBB = TRUE, OLD = FALSE, MISS = TRUE),
    buyable = c(AAA = TRUE, BBB = TRUE, OLD = FALSE, MISS = TRUE),
    holding_value = c(AAA = 100, BBB = 100, OLD = 20, MISS = 30),
    .notes = new.env(parent = emptyenv())
  )
}

# A runtime pulse context on 2020-01-03 over `bars`, with 1000 of cash and
# equity.
pulse_context <- function(bars, features = data.frame()) {
  ledgr:::ledgr_pulse_context(
    "helper-run",
    ledgr_utc("2020-01-03"),
    bars$instrument_id,
    bars,
    features = features,
    cash = 1000,
    equity = 1000
  )
}

pulse_bars <- function(open, close = open) {
  ids <- names(open)
  data.frame(ts_utc = ledgr_utc("2020-01-03"), instrument_id = ids, open = unname(open), high = unname(open),
             low = unname(open), close = unname(close), volume = 1000)
}

testthat::test_that("ledgr_signal_return reads a registered return feature and refuses an unregistered lookback", {
  ledgr_test_claim("LCL-1917", block = "LTB-1917", rule = "contract-strategy-outputs", kind = "reference")
  bars <- pulse_bars(c(AAA = 100, BBB = 100))
  features <- data.frame(
    ts_utc = rep(ledgr_utc("2020-01-03"), 2),
    instrument_id = c("AAA", "BBB"),
    feature_name = rep("return_2", 2),
    feature_value = c(0.02, NA_real_)
  )
  ctx <- pulse_context(bars, features)

  signal <- ledgr_signal_return(ctx, lookback = 2)
  testthat::expect_s3_class(signal, "ledgr_signal")
  testthat::expect_identical(as.numeric(signal), c(0.02, NA_real_))
  testthat::expect_identical(names(signal), c("AAA", "BBB"))

  testthat::expect_error(
    ledgr_signal_return(ctx, lookback = 3),
    class = "ledgr_unknown_context_field"
  )
})

testthat::test_that("selection ranks plain scores by count or fraction within a pool, ties in C-locale order, and weights equally", {
  ledgr_test_claim("LCL-0519", block = "LTB-0529", rule = "contract-strategy-outputs", kind = "reference")
  score <- c(z = 2, A = 2, b = NA_real_, q = 1)
  testthat::expect_identical(ledgr_select_top(score, n = 2), c("A", "z"))
  testthat::expect_identical(ledgr_select_lowest(score, n = 2), c("q", "A"))
  testthat::expect_identical(ledgr_select_top(score, n = 0), character())
  testthat::expect_identical(
    ledgr_select_top(score, fraction = 0.25),
    "A"
  )
  testthat::expect_identical(
    ledgr_select_top(c(A = 3, B = 2, C = 1), fraction = 0.5),
    "A"
  )
  testthat::expect_identical(
    ledgr_select_top(score, n = 4, within = c(q = TRUE, z = NA, A = TRUE, b = FALSE)),
    c("A", "q")
  )
  testthat::expect_identical(
    ledgr_select_lowest(score, n = 2, within = c("z", "q")),
    c("q", "z")
  )
  testthat::expect_identical(ledgr_weight_equal(c("A", "q")), c(A = 0.5, q = 0.5))
  testthat::expect_identical(ledgr_weight_equal(c("A", "q"), each = 0.2), c(A = 0.2, q = 0.2))
  testthat::expect_identical(ledgr_weight_equal(character()), stats::setNames(numeric(), character()))

  for (bad in list(
    quote(ledgr_select_top(score, n = 1, fraction = 0.5)),
    quote(ledgr_select_top(score, n = -1)),
    quote(ledgr_select_top(score, n = .Machine$integer.max + 1)),
    quote(ledgr_select_top(score, fraction = 0)),
    quote(ledgr_select_top(score, n = 1, within = c(TRUE, FALSE))),
    quote(ledgr_select_top(score, n = 1, within = c(nope = TRUE))),
    quote(ledgr_weight_equal(c("A", "A"))),
    quote(ledgr_weight_equal(c("A", "q"), each = 0.6))
  )) {
    testthat::expect_error(eval(bad), class = "rlang_error", info = deparse(bad))
  }
  testthat::expect_false(inherits(ledgr_select_top(score, n = 1), "ledgr_selection"))
  testthat::expect_false(inherits(ledgr_weight_equal("A"), "ledgr_weights"))

  # Missing scores drop out, a count beyond the scored names takes them all,
  # and an all-missing ranking is an empty selection whose rebalance targets
  # zero on the whole axis.
  short <- c(BBB = 0.3, AAA = 0.3, CCC = NA_real_, DDD = 0.1)
  testthat::expect_identical(ledgr_select_top(short, n = 2), c("AAA", "BBB"))
  testthat::expect_identical(ledgr_select_top(short, n = 4), c("AAA", "BBB", "DDD"))
  testthat::expect_identical(ledgr_select_top(short, fraction = 0.5), c("AAA", "BBB"))
  empty <- ledgr_select_top(c(AAA = NA_real_, BBB = NA_real_), n = 1)
  testthat::expect_identical(empty, character())
  empty_weights <- ledgr_weight_equal(empty)
  testthat::expect_identical(empty_weights, stats::setNames(numeric(), character()))
  target <- ledgr_target_rebalance(pulse_context(pulse_bars(c(AAA = 100, BBB = 50))),
                                   weights = empty_weights, invest_fraction = 0.5)
  testthat::expect_s3_class(target, "ledgr_target")
  testthat::expect_identical(as.numeric(target), c(0, 0))
  testthat::expect_identical(names(target), c("AAA", "BBB"))
  testthat::expect_identical(attr(target, "origin")$invest_fraction, 0.5)

  # Ties follow byte order of the IDs under every collation the host has.
  ids <- c("b2", "B1", "a3", "A4")
  signal <- ledgr_signal(stats::setNames(rep(1, 4), ids), origin = "tie")
  old <- Sys.getlocale("LC_COLLATE")
  on.exit(suppressWarnings(Sys.setlocale("LC_COLLATE", old)), add = TRUE)
  picked <- list()
  for (locale in c("C", "English_United States.1252", "en_US.UTF-8")) {
    if (!nzchar(suppressWarnings(Sys.setlocale("LC_COLLATE", locale)))) next
    picked[[locale]] <- ledgr_select_top(signal, 2)
  }
  testthat::expect_gte(length(picked), 2L)
  for (locale in names(picked)) {
    testthat::expect_identical(sort(picked[[locale]], method = "radix"), c("A4", "B1"), info = locale)
  }
})

testthat::test_that("the ctx-first target verbs size full-axis targets once, with explicit leaver policy and unpriced members held", {
  ledgr_test_claim("LCL-0520", block = "LTB-0530", rule = "contract-strategy-outputs", kind = "reference")
  ctx <- target_context()
  rebalance <- ledgr_target_rebalance(
    ctx,
    weights = c(AAA = 0.5, BBB = 0.5),
    keep = "OLD",
    index_leavers = "sell",
    capital_base = "remaining_equity",
    invest_fraction = 0.8
  )
  piped <- c(AAA = 0.5, BBB = 0.5) |>
    ledgr_target_rebalance(
      ctx,
      weights = _,
      keep = "OLD",
      index_leavers = "sell",
      capital_base = "remaining_equity",
      invest_fraction = 0.8
    )
  testthat::expect_identical(rebalance, piped)
  testthat::expect_identical(
    stats::setNames(as.numeric(rebalance), names(rebalance)),
    c(AAA = 39, BBB = 19, OLD = 4, MISS = 0)
  )
  testthat::expect_identical(attr(rebalance, "origin")$capital_base, "remaining_equity")
  testthat::expect_identical(attr(rebalance, "origin")$invest_fraction, 0.8)

  # Character keeps decide named leavers before the general policy. Logical
  # keeps never do, so the general sell still wins for OLD.
  character_keep <- ledgr_target_rebalance(ctx, keep = "OLD", index_leavers = "sell")
  logical_keep <- ledgr_target_rebalance(
    ctx,
    keep = c(AAA = TRUE, BBB = TRUE, OLD = TRUE, MISS = TRUE),
    index_leavers = "sell"
  )
  general_keep <- ledgr_target_rebalance(ctx, index_leavers = "keep")
  testthat::expect_identical(as.numeric(character_keep), c(0, 0, 4, 0))
  testthat::expect_identical(as.numeric(logical_keep), c(10, 5, 0, 2))
  testthat::expect_identical(as.numeric(general_keep), c(0, 0, 4, 0))

  testthat::expect_error(
    ledgr_target_rebalance(ctx, weights = c(AAA = 1)),
    class = "ledgr_invalid_strategy_result",
    regexp = "leavers"
  )
  testthat::expect_error(
    ledgr_target_rebalance(
      ctx, weights = c(AAA = 1), keep = "OLD", index_leavers = "sell"
    ),
    class = "ledgr_invalid_args",
    regexp = "capital_base"
  )
  testthat::expect_error(
    ledgr_target_rebalance(
      ctx, weights = c(OLD = 0.5), keep = "OLD", index_leavers = "sell"
    ),
    class = "ledgr_invalid_strategy_helper"
  )
  testthat::expect_error(
    ledgr_target_adjust(ctx, weights = c(AAA = 0.5), exit = c(TRUE, FALSE, FALSE, FALSE)),
    class = "ledgr_invalid_strategy_result"
  )
  testthat::expect_error(
    ledgr_target_rebalance(
      ctx,
      weights = c(AAA = 0.5),
      keep = c(AAA = TRUE, BBB = FALSE, OLD = FALSE, MISS = FALSE),
      index_leavers = "sell"
    ),
    class = "ledgr_invalid_strategy_result"
  )
  testthat::expect_error(
    ledgr_target_adjust(ctx, weights = c(AAA = 0.5), add_value = c(AAA = 20)),
    class = "ledgr_invalid_strategy_result"
  )
  testthat::expect_error(
    ledgr_target_adjust(
      ctx,
      add_value = c(AAA = 20),
      exit = c(AAA = TRUE, BBB = FALSE, OLD = FALSE, MISS = FALSE)
    ),
    class = "ledgr_invalid_strategy_result"
  )

  held <- ledgr_target_adjust(ctx)
  testthat::expect_identical(as.numeric(held), as.numeric(ctx$position))
  testthat::expect_identical(attr(held, "origin")$capital_base, "not_required")
  cleared <- ledgr_target_rebalance(ctx, keep = "OLD", index_leavers = "sell")
  testthat::expect_identical(as.numeric(cleared), c(0, 0, 4, 0))
  adjusted <- ledgr_target_adjust(
    ctx,
    weights = c(AAA = 0.5),
    add_value = c(BBB = 40),
    capital_base = "total_equity"
  )
  testthat::expect_identical(as.numeric(adjusted), c(50, 7, 4, 2))

  # P, A and U each reserve exactly once. Existing BBB exposure is in P and
  # the requested 40 currency units are in A, leaving 810 for AAA.
  once_only <- ledgr_target_adjust(
    ctx,
    weights = c(AAA = 1),
    add_value = c(BBB = 40),
    capital_base = "remaining_equity"
  )
  testthat::expect_identical(as.numeric(once_only), c(81, 7, 4, 2))

  zero_unpriced <- ledgr_target_rebalance(
    ctx,
    weights = c(MISS = 0),
    keep = "OLD",
    index_leavers = "sell"
  )
  testthat::expect_identical(as.numeric(zero_unpriced), c(0, 0, 4, 0))

  unavailable <- ledgr_target_adjust(
    ctx,
    weights = c(MISS = 0.2),
    capital_base = "total_equity"
  )
  testthat::expect_identical(unavailable[["MISS"]], 2)
  testthat::expect_identical(attr(unavailable, "sizing_skipped"), "MISS")
  testthat::expect_identical(ctx$.notes$sizing_skipped, "MISS")

  # An unavailable request is not redistributed even when there is no guard
  # scaling: AAA keeps its requested 40% of total equity.
  unguarded <- target_context()
  unguarded$position[["MISS"]] <- 0
  unguarded$holding_value[["MISS"]] <- 0
  no_redistribution <- ledgr_target_adjust(
    unguarded,
    weights = c(AAA = 0.4, MISS = 0.2),
    capital_base = "total_equity"
  )
  testthat::expect_identical(no_redistribution[["AAA"]], 40)
  testthat::expect_identical(no_redistribution[["MISS"]], 0)

  guard_ctx <- target_context()
  guard_ctx$holding_value[["MISS"]] <- 300
  guarded <- ledgr_target_adjust(
    guard_ctx,
    weights = c(AAA = 0.8, MISS = 0.2),
    capital_base = "total_equity"
  )
  testthat::expect_identical(as.numeric(guarded), c(70, 5, 4, 2))

  unmarked <- target_context()
  unmarked$holding_value[["OLD"]] <- NA_real_
  testthat::expect_error(
    ledgr_target_adjust(unmarked),
    class = "ledgr_target_sizing_unavailable"
  )

  # On a runtime context with closes 100, 50 and none: weights become
  # floor(weight * 1000 / close) on the full axis, an empty rebalance is all
  # zero, an unpriced CCC is skipped without a warning, and negative,
  # overallocated or unknown weights refuse.
  runtime <- pulse_context(pulse_bars(c(AAA = 100, BBB = 50, CCC = 25), close = c(100, 50, NA)))
  sized <- ledgr_target_rebalance(runtime, weights = c(AAA = 0.5, BBB = 0.25))
  testthat::expect_s3_class(sized, "ledgr_target")
  testthat::expect_identical(stats::setNames(as.numeric(sized), names(sized)), c(AAA = 5, BBB = 5, CCC = 0))
  empty <- ledgr_target_rebalance(runtime)
  testthat::expect_identical(stats::setNames(as.numeric(empty), names(empty)), c(AAA = 0, BBB = 0, CCC = 0))
  testthat::expect_no_warning(
    bad_price <- ledgr_target_rebalance(runtime, weights = c(CCC = 0.25))
  )
  testthat::expect_identical(as.numeric(bad_price), c(0, 0, 0))
  testthat::expect_identical(names(bad_price), c("AAA", "BBB", "CCC"))
  testthat::expect_identical(attr(bad_price, "sizing_skipped", exact = TRUE), "CCC")
  for (weights in list(c(AAA = -0.1), c(AAA = 0.8, BBB = 0.3), c(ZZZ = 0.1))) {
    testthat::expect_error(
      ledgr_target_rebalance(runtime, weights = weights),
      class = "ledgr_invalid_strategy_type",
      info = paste(names(weights), weights, collapse = ",")
    )
  }
})

testthat::test_that("the four helper value types validate their shape and print their class", {
  ledgr_test_claim("LCL-1918", block = "LTB-1918", rule = "contract-strategy-outputs", kind = "negative")
  signal <- ledgr_signal(c(BBB = 0.2, AAA = NA_real_), universe = c("AAA", "BBB"), origin = "test_signal")
  selection <- ledgr_selection(c(AAA = TRUE, BBB = FALSE), universe = c("AAA", "BBB"))
  empty_selection <- ledgr_selection(logical())
  weights <- ledgr_weights(c(AAA = 0.5, BBB = 0.5), universe = c("AAA", "BBB"))
  empty_weights <- ledgr_weights(numeric())
  target <- ledgr_target(c(BBB = 2, AAA = 1), universe = c("AAA", "BBB"), origin = "test_target")

  testthat::expect_s3_class(signal, "ledgr_signal")
  testthat::expect_s3_class(selection, "ledgr_selection")
  testthat::expect_s3_class(empty_selection, "ledgr_selection")
  testthat::expect_s3_class(weights, "ledgr_weights")
  testthat::expect_s3_class(empty_weights, "ledgr_weights")
  testthat::expect_s3_class(target, "ledgr_target")

  testthat::expect_output(print(signal), "<ledgr_signal>", fixed = TRUE)
  testthat::expect_output(print(selection), "<ledgr_selection>", fixed = TRUE)
  testthat::expect_output(print(weights), "<ledgr_weights>", fixed = TRUE)
  testthat::expect_output(print(target), "<ledgr_target>", fixed = TRUE)

  ledgr_test_expect_refusal("strategy-surface", "signal_infinite", ledgr_signal(c(AAA = Inf)))
  ledgr_test_expect_refusal("strategy-surface", "signal_unnamed", ledgr_signal(c(0.2, 0.5)))
  ledgr_test_expect_refusal("strategy-surface", "selection_missing", ledgr_selection(c(AAA = NA)))
  ledgr_test_expect_refusal("strategy-surface", "weights_missing", ledgr_weights(c(AAA = NA_real_)))
  ledgr_test_expect_refusal("strategy-surface", "target_missing_instrument",
                            ledgr_target(c(AAA = 1), universe = c("AAA", "BBB")))
})

# The executed minimum-variance article: its strategy is evaluated from the
# article's own source chunk, so the checks protect the code readers see.

mv_strategy <- function() {
  testthat::skip_if_not_installed("quadprog")
  path <- file.path(ledgr_test_source_root(), "vignettes", "minimum-variance.qmd")
  testthat::skip_if_not(file.exists(path), "article sources not available during installed-package tests")
  lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
  label <- grep("^#\\|\\s*label:\\s*strategy\\s*$", lines)
  testthat::expect_length(label, 1L)
  fence <- grep("^```\\s*$", lines)
  end <- fence[fence > label][1L]
  code <- lines[(label + 1L):(end - 1L)]
  env <- new.env(parent = globalenv())
  eval(parse(text = code[!startsWith(code, "#|")], keep.source = FALSE), envir = env)
  env$min_variance
}

# Weekdays from Wednesday 13 January to 9 April 2021.
mv_days <- function() {
  days <- seq(as.Date("2021-01-13"), as.Date("2021-04-09"), by = "day")
  days[!format(days, "%u") %in% c("6", "7")]
}

# Four instruments on smooth deterministic daily returns around a common term.
mv_closes <- function(days = mv_days()) {
  k <- seq_along(days)
  common <- 0.004 * sin(0.31 * k)
  returns <- cbind(
    AAA = 0.010 * sin(0.9 * k) + common,
    BBB = 0.012 * sin(1.7 * k + 1) + common,
    CCC = 0.015 * sin(2.3 * k + 2) + common,
    DDD = 0.020 * sin(0.55 * k + 3) + common
  )
  returns[1L, ] <- 0
  closes <- exp(apply(log1p(returns), 2L, cumsum))
  sweep(closes, 2L, c(50, 60, 70, 80), "*")
}

mv_utc <- function(date) as.POSIXct(paste(date, "16:00:00"), tz = "UTC")

# A sealed snapshot of `closes` with every calendar day declared (weekends
# closed) and a complete membership set, and the article's experiment on it:
# one-day returns, the membership universe, zero cost, month-start schedule.
mv_fixture <- function(closes, strategy, days = mv_days(), membership = NULL) {
  ids <- colnames(closes)
  bars <- data.frame(
    instrument_id = rep(ids, each = length(days)),
    ts_utc = rep(mv_utc(days), length(ids)),
    close = as.vector(closes),
    stringsAsFactors = FALSE
  )
  bars <- bars[!is.na(bars$close), , drop = FALSE]
  bars$open <- bars$high <- bars$low <- bars$close
  bars$volume <- 1000
  calendar <- seq(min(days), max(days), by = "day")
  is_open <- calendar %in% days
  sessions <- data.frame(
    session_date = calendar,
    status = ifelse(is_open, "open", "closed"),
    session_open = ifelse(is_open, "09:30:00", NA),
    session_close = ifelse(is_open, "16:00:00", NA)
  )
  if (is.null(membership)) {
    membership <- data.frame(
      effective_from = mv_utc(days[[1L]] - 1),
      knowledge_time = mv_utc(days[[1L]] - 1)
    )
    membership$members <- I(list(ids))
  }
  facts <- ledgr_facts(
    ledgr_facts_sessions(sessions, venue_id = "V", knowledge = "assume_effective"),
    ledgr_facts_membership_snapshots(membership, universe_id = "u", complete = TRUE, knowledge = "assume_effective")
  )
  snapshot <- ledgr_snapshot_from_df(
    bars,
    data.frame(instrument_id = ids),
    db_path = tempfile(fileext = ".duckdb"),
    facts = facts,
    price_basis = "split_adjusted"
  )
  experiment <- ledgr_experiment(
    snapshot,
    strategy,
    features = list(ledgr_ind_returns(1L)),
    universe = ledgr_universe_members("u"),
    cost_model = ledgr_cost_zero(),
    opening = ledgr_opening(cash = 100000),
    schedule = ledgr_schedule_month_start()
  )
  list(snapshot = snapshot, exp = experiment, days = days, closes = closes)
}

mv_params <- function(values = list()) {
  utils::modifyList(
    list(lookback = 10L, min_instruments = 2L, covariance_shrinkage = 0.5, equity_fraction = 0.95),
    values
  )
}

# One decision of the strategy on an interactive pulse of `day`.
mv_decide <- function(strategy, experiment, day, params = list()) {
  params <- mv_params(params)
  ctx <- ledgr_pulse_snapshot(experiment, ts_utc = as.Date(day), params = params)
  on.exit(close(ctx), add = TRUE)
  result <- strategy(ctx, params)
  structured <- is.list(result) && !is.null(result$targets)
  list(
    target = if (structured) c(result$targets) else c(result),
    reason = if (structured && !is.null(result$intent_reason)) result$intent_reason else NA_character_,
    hold = c(ctx$hold())
  )
}

# The independent oracle: the long-only minimum-variance weights by
# enumerating active sets and checking the optimality conditions.
mv_long_only <- function(sigma) {
  n <- ncol(sigma)
  for (size in rev(seq_len(n))) {
    for (set in utils::combn(n, size, simplify = FALSE)) {
      inverse_one <- solve(sigma[set, set, drop = FALSE], rep(1, length(set)))
      if (any(inverse_one <= 0)) next
      weights <- numeric(n)
      weights[set] <- inverse_one / sum(inverse_one)
      lambda <- 1 / sum(inverse_one)
      gradient <- drop(sigma %*% weights)
      if (all(gradient[-set] >= lambda - 1e-12)) {
        return(stats::setNames(weights, colnames(sigma)))
      }
    }
  }
  stop("no long-only solution")
}

mv_fill <- function(run, id, day) {
  fills <- as.data.frame(ledgr_results(run, "fills"))
  hit <- fills[fills$instrument_id == id & format(as.Date(fills$ts_utc)) == day, , drop = FALSE]
  if (nrow(hit) == 0L) return(NULL)
  list(side = hit$side, qty = hit$qty)
}

# Four snapshots, a durable run and its reopen.
# ledgr-test-profile: review
testthat::test_that("the minimum-variance article solves the long-only problem on month starts, holds an insufficient sample, excludes incomplete windows and sells a leaver", {
  ledgr_test_claim("LCL-0425", block = "LTB-0435", rule = "contract-documentation-strategy-context",
                   kind = "reference",
                   faults = c("batch_fault", "cost_columns_short", "fault_before_append", "fill_price_ulp", "raw_notice_with_evidence", "reused_lookup", "sizing_rows_after_decisions", "skip_calls_strategy", "targets_wrong_refusal", "worker_capacity_lowered"))
  strategy <- mv_strategy()
  params <- mv_params()

  # CCC moves as three times AAA's return plus a small term, so its
  # unconstrained weight is negative: the long-only solution gives it zero,
  # and clipping the unconstrained solution would not reproduce the targets.
  closes <- mv_closes()
  leader_return <- c(0, diff(log(closes[, "AAA"])))
  redundant_return <- 3 * leader_return + 0.0001 * sin(seq_along(leader_return))
  closes[, "CCC"] <- closes[1L, "CCC"] * exp(cumsum(redundant_return))
  fixture <- mv_fixture(closes, strategy)
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  decision <- mv_decide(strategy, fixture$exp, "2021-03-01", params)
  testthat::expect_identical(decision$reason, "rebalanced")
  ids <- colnames(fixture$closes)
  at <- match(as.Date("2021-03-01"), fixture$days)
  returns <- rbind(NA_real_, fixture$closes[-1L, , drop = FALSE] / fixture$closes[-nrow(fixture$closes), , drop = FALSE] - 1)
  returns <- returns[(at - params$lookback + 1L):at, ids, drop = FALSE]
  sample <- stats::cov(returns)
  sigma <- (1 - params$covariance_shrinkage) * sample + params$covariance_shrinkage * diag(diag(sample))
  weights <- mv_long_only(sigma)
  unconstrained <- solve(sigma, rep(1, ncol(sigma)))
  unconstrained <- unconstrained / sum(unconstrained)
  clipped <- pmax(unconstrained, 0)
  clipped <- clipped / sum(clipped)
  prices <- fixture$closes[at, ids]
  expected <- floor(weights * params$equity_fraction * 100000 / prices)
  clipped_target <- floor(clipped * params$equity_fraction * 100000 / prices)
  testthat::expect_lte(max(abs(decision$target[ids] - expected)), 1)
  testthat::expect_lt(unconstrained[["CCC"]], 0)
  testthat::expect_equal(unname(weights[["CCC"]]), 0, tolerance = 1e-12)
  testthat::expect_gt(max(abs(decision$target[ids] - clipped_target)), 1)
  testthat::expect_true(all(weights >= 0))
  testthat::expect_equal(sum(weights), 1, tolerance = 1e-12)

  # Before a complete sample the strategy holds with insufficient_sample.
  early <- mv_decide(strategy, fixture$exp, "2021-01-13")
  testthat::expect_identical(early$reason, "insufficient_sample")
  testthat::expect_identical(early$target, early$hold)

  # A declared one-instrument minimum solves a single-member universe.
  single <- data.frame(effective_from = mv_utc(mv_days()[[1L]] - 1), knowledge_time = mv_utc(mv_days()[[1L]] - 1))
  single$members <- I(list("AAA"))
  one <- mv_fixture(mv_closes(), strategy, membership = single)
  on.exit(ledgr_snapshot_close(one$snapshot), add = TRUE)
  one_decision <- mv_decide(strategy, one$exp, "2021-03-01", list(min_instruments = 1L))
  testthat::expect_identical(one_decision$reason, "rebalanced")
  testthat::expect_gt(one_decision$target[["AAA"]], 0)

  # Without input carry, DDD's missing closes make its ten-session window
  # incomplete: the one return-matrix read excludes it and it gets zero.
  gappy <- mv_closes()
  gappy[mv_days() %in% as.Date(c("2021-02-18", "2021-02-22")), "DDD"] <- NA
  excluded <- mv_fixture(gappy, strategy)
  on.exit(ledgr_snapshot_close(excluded$snapshot), add = TRUE)
  excluded_decision <- mv_decide(strategy, excluded$exp, "2021-03-01")
  testthat::expect_identical(excluded_decision$reason, "rebalanced")
  testthat::expect_identical(unname(excluded_decision$target[["DDD"]]), 0)
  testthat::expect_gt(sum(excluded_decision$target[c("AAA", "BBB", "CCC")]), 0)
  ctx <- ledgr_pulse_snapshot(excluded$exp, ts_utc = as.Date("2021-03-01"), params = mv_params())
  on.exit(close(ctx), add = TRUE)
  matrix <- ledgr_history_matrix(ctx, feature = "return_1", lookback = 10L, min_instruments = 2L)
  testthat::expect_identical(ledgr_history_info(matrix)$included_ids, c("AAA", "BBB", "CCC"))

  # DDD leaves the membership effective 15 February. The run decides only on
  # the month starts, fills at the next opens, records one sparse reason per
  # decision, and sells DDD in full after the 1 March decision.
  days <- mv_days()
  leaving <- data.frame(
    effective_from = c(mv_utc(days[[1L]] - 1), mv_utc(as.Date("2021-02-15"))),
    knowledge_time = c(mv_utc(days[[1L]] - 1), mv_utc(as.Date("2021-02-15")))
  )
  leaving$members <- I(list(c("AAA", "BBB", "CCC", "DDD"), c("AAA", "BBB", "CCC")))
  leaver <- mv_fixture(mv_closes(days), strategy, membership = leaving)
  on.exit(ledgr_snapshot_close(leaver$snapshot), add = TRUE)
  run <- ledgr_run(leaver$exp, params = params, run_id = "mv-leaver")
  on.exit(close(run), add = TRUE, after = FALSE)
  fills <- as.data.frame(ledgr_results(run, "fills"))
  testthat::expect_identical(
    sort(unique(format(as.Date(fills$ts_utc)))),
    c("2021-02-02", "2021-03-02", "2021-04-02")
  )
  read_reasons <- function(x) {
    diagnostics <- as.data.frame(ledgr_results(x, "diagnostics"))
    intent <- diagnostics[diagnostics$reason_code == "strategy_intent", , drop = FALSE]
    testthat::expect_identical(intent$detail_json, rep("{}", nrow(intent)))
    testthat::expect_identical(format(as.Date(intent$ts_utc)), c("2021-02-01", "2021-03-01", "2021-04-01"))
    as.character(intent$reasons)
  }
  live <- read_reasons(run)
  testthat::expect_identical(unname(live), rep("rebalanced", 3L))
  info <- ledgr_run_info(leaver$snapshot, "mv-leaver")
  testthat::expect_identical(info$decision_pulse_count[[1L]], 3L)
  testthat::expect_identical(info$scheduled_skip_count[[1L]], length(leaver$days) - 3L)
  bought <- mv_fill(run, "DDD", "2021-02-02")
  sold <- mv_fill(run, "DDD", "2021-03-02")
  testthat::expect_identical(bought$side, "BUY")
  testthat::expect_gt(bought$qty, 0)
  testthat::expect_identical(sold$side, "SELL")
  testthat::expect_identical(sold$qty, bought$qty)
  testthat::expect_null(mv_fill(run, "DDD", "2021-04-02"))
  reopened <- ledgr_run_open(leaver$snapshot, "mv-leaver")
  on.exit(close(reopened), add = TRUE, after = FALSE)
  testthat::expect_identical(read_reasons(reopened), live)
})
