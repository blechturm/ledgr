ledgr_sweep_persistence_parity_bars <- function(n_days = 8L) {
  n_days <- as.integer(n_days)
  stopifnot(length(n_days) == 1L, !is.na(n_days), n_days >= 6L, n_days <= 8L)
  take <- seq_len(n_days)
  dates <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (take - 1L)
  rbind(
    data.frame(
      instrument_id = "AAA",
      ts_utc = dates,
      open = c(100, 101, 103, 102, 104, 107, 106, 108)[take],
      high = c(101, 103, 104, 103, 106, 108, 108, 109)[take],
      low = c(99, 100, 101, 101, 103, 106, 105, 107)[take],
      close = c(100, 102, 103, 102, 105, 107, 106, 108)[take],
      volume = 1000,
      stringsAsFactors = FALSE
    ),
    data.frame(
      instrument_id = "BBB",
      ts_utc = dates,
      open = c(50, 51, 50, 49, 48, 50, 52, 51)[take],
      high = c(51, 52, 51, 50, 49, 51, 53, 52)[take],
      low = c(49, 50, 49, 48, 47, 49, 51, 50)[take],
      close = c(50, 51, 50, 49, 48, 50, 52, 51)[take],
      volume = 2000,
      stringsAsFactors = FALSE
    )
  )
}

ledgr_sweep_persistence_parity_exp <- function(snapshot) {
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    day <- substr(ctx$ts_utc, 1L, 10L)
    if (identical(day, "2020-01-01")) {
      targets["AAA"] <- params$aaa_qty
      targets["BBB"] <- params$bbb_qty
    } else if (identical(day, "2020-01-03")) {
      targets["AAA"] <- params$aaa_partial_qty
      targets["BBB"] <- params$bbb_qty
    } else if (identical(day, "2020-01-05") && isTRUE(params$close_day5)) {
      targets["AAA"] <- 0
      targets["BBB"] <- 0
    }
    targets
  }
  ledgr_experiment(
    snapshot = snapshot,
    strategy = strategy,
    opening = ledgr_opening(cash = 10000),
    universe = c("AAA", "BBB"),
    cost_model = ledgr_cost_chain(ledgr_cost_spread_bps(5), ledgr_cost_fixed_fee(1))
  )
}

ledgr_sweep_persistence_parity_grid <- function(candidate_ids = NULL) {
  cases <- list(
    flat = list(aaa_qty = 0, aaa_partial_qty = 0, bbb_qty = 0, close_day5 = TRUE),
    partial = list(aaa_qty = 4, aaa_partial_qty = 2, bbb_qty = 2, close_day5 = TRUE),
    open_end = list(aaa_qty = 1, aaa_partial_qty = 1, bbb_qty = 0, close_day5 = FALSE)
  )
  if (!is.null(candidate_ids)) cases <- cases[candidate_ids]
  specs <- lapply(cases, function(x) list(strategy = x))
  do.call(ledgr_grid_named, specs)
}

ledgr_sweep_persistence_parity_fixture <- function(compiled_accounting_model = NULL,
                                                   n_days = 8L,
                                                   candidate_ids = NULL) {
  db_path <- tempfile(fileext = ".duckdb")
  bars <- ledgr_sweep_persistence_parity_bars(n_days)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
  exp <- ledgr_sweep_persistence_parity_exp(snapshot)
  sweep <- ledgr_sweep(
    exp,
    ledgr_sweep_persistence_parity_grid(candidate_ids),
    seed = 2591L,
    retain = ledgr_sweep_retention("completed"),
    compiled_accounting_model = compiled_accounting_model
  )
  list(db_path = db_path, bars = bars, snapshot = snapshot, exp = exp, sweep = sweep)
}

ledgr_sweep_persistence_with_compiled <- function(expr) {
  tryCatch(
    eval.parent(substitute(expr)),
    error = function(e) {
      if (inherits(e, "ledgr_compiled_spot_fifo_unavailable")) {
        testthat::skip(conditionMessage(e))
      }
      stop(e)
    }
  )
}

ledgr_sweep_persistence_close_matrix <- function(bars, universe) {
  pulses <- sort(unique(as.POSIXct(bars$ts_utc, tz = "UTC")))
  out <- matrix(
    NA_real_,
    nrow = length(universe),
    ncol = length(pulses),
    dimnames = list(universe, vapply(pulses, ledgr:::ledgr_normalize_ts_utc, character(1)))
  )
  for (j in seq_along(universe)) {
    rows <- bars[as.character(bars$instrument_id) == universe[[j]], , drop = FALSE]
    rows <- rows[order(as.POSIXct(rows$ts_utc, tz = "UTC")), , drop = FALSE]
    out[j, ] <- as.numeric(rows$close)
  }
  out
}

ledgr_sweep_persistence_expected_returns <- function(equity, sweep_id, candidate_id) {
  equity_values <- as.numeric(equity$equity)
  tibble::tibble(
    sweep_id = rep(as.character(sweep_id), length(equity_values)),
    candidate_id = rep(as.character(candidate_id), length(equity_values)),
    status = rep("DONE", length(equity_values)),
    ts_utc = as.POSIXct(equity$ts_utc, tz = "UTC"),
    equity = equity_values,
    period_return = c(NA_real_, ledgr:::compute_period_returns(equity_values))
  )
}

ledgr_sweep_persistence_expect_summary_parity <- function(sweep) {
  returns <- ledgr_sweep_returns(sweep)
  testthat::expect_identical(unique(as.character(returns$candidate_id)), as.character(sweep$candidate_id))
  for (candidate_id in as.character(sweep$candidate_id)) {
    retained <- ledgr_sweep_returns(sweep, candidates = candidate_id)
    row <- sweep[as.character(sweep$candidate_id) == candidate_id, , drop = FALSE]
    testthat::expect_equal(
      retained$equity[[nrow(retained)]],
      row$final_equity[[1]],
      tolerance = 1e-12,
      info = candidate_id
    )
    testthat::expect_true(is.na(retained$period_return[[1]]), info = candidate_id)
    testthat::expect_equal(
      retained$period_return[-1],
      ledgr:::compute_period_returns(retained$equity),
      tolerance = 1e-12,
      info = candidate_id
    )
  }
}

ledgr_sweep_persistence_expect_ordered_event_parity <- function(fixture, candidate_id, run_prefix) {
  sweep <- fixture$sweep
  exp <- fixture$exp
  candidate <- ledgr_candidate(sweep, candidate_id)
  run_id <- paste(run_prefix, candidate_id, sep = "-")
  # This helper compares retained series against ordered-event reconstruction;
  # final-bar warnings are asserted directly in the edge-case test below.
  bt <- suppressWarnings(ledgr_run(
    exp,
    params = candidate$params,
    feature_params = candidate$feature_params,
    run_id = run_id,
    seed = candidate$execution_seed
  ))
  on.exit(close(bt), add = TRUE)

  retained <- ledgr_sweep_returns(sweep, candidates = candidate_id)
  persistent_equity <- ledgr_results(bt, "equity")
  testthat::expect_equal(
    retained,
    ledgr_sweep_persistence_expected_returns(persistent_equity, attr(sweep, "sweep_id"), candidate_id),
    tolerance = 1e-12
  )

  pulses <- sort(unique(as.POSIXct(fixture$bars$ts_utc, tz = "UTC")))
  reconstructed <- ledgr:::ledgr_equity_from_events(
    events = ledgr_results(bt, "ledger"),
    pulses_posix = pulses,
    close_mat = ledgr_sweep_persistence_close_matrix(fixture$bars, exp$universe),
    initial_cash = exp$opening$cash,
    instrument_ids = exp$universe,
    run_id = run_id
  )
  testthat::expect_equal(
    retained,
    ledgr_sweep_persistence_expected_returns(reconstructed, attr(sweep, "sweep_id"), candidate_id),
    tolerance = 1e-12
  )
}

# ledgr-test-profile: review
testthat::test_that("retained series match inline-memory summary on R accounting", {
  fixture <- ledgr_sweep_persistence_parity_fixture()
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  on.exit(unlink(fixture$db_path), add = TRUE)

  ledgr_sweep_persistence_expect_summary_parity(fixture$sweep)
})

# ledgr-test-profile: review
testthat::test_that("[LTB-0017] retained series match inline-memory summary on compiled spot FIFO", {
  fixture <- ledgr_sweep_persistence_with_compiled(
    ledgr_sweep_persistence_parity_fixture(compiled_accounting_model = "spot_fifo")
  )
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  on.exit(unlink(fixture$db_path), add = TRUE)

  # LR-25: the compiled selector is inert until WS14, so this block runs the R
  # lot kernel under the spot_fifo selector; LTB-0017's compiled-arm claim is
  # suspended until WS14 installs or retires the compiled FIFO (LCL-0014).
  ledgr_sweep_persistence_expect_summary_parity(fixture$sweep)
  testthat::expect_identical(
    attr(fixture$sweep, "execution_assumptions")$compiled_accounting_model,
    "spot_fifo"
  )
})

# ledgr-test-profile: heavy_protocol
testthat::test_that("retained series match ordered-event reconstruction on R accounting", {
  fixture <- ledgr_sweep_persistence_parity_fixture()
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  on.exit(unlink(fixture$db_path), add = TRUE)

  for (candidate_id in as.character(fixture$sweep$candidate_id)) {
    ledgr_sweep_persistence_expect_ordered_event_parity(fixture, candidate_id, "r-reconstructed")
  }
})

# ledgr-test-profile: fast
testthat::test_that("[LTB-0014] retained series match ordered-event reconstruction on compiled spot FIFO", {
  fixture <- ledgr_sweep_persistence_with_compiled(
    ledgr_sweep_persistence_parity_fixture(
      compiled_accounting_model = "spot_fifo",
      n_days = 6L,
      candidate_ids = c("partial", "open_end")
    )
  )
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  on.exit(unlink(fixture$db_path), add = TRUE)

  # Durable compiled ledgr_run() is not available in v0.1.9.2. This compares
  # compiled sweep retained series with the canonical R ordered-event
  # reconstruction for the same candidate reproduction key. The partial case
  # retains OPEN, REDUCE and CLOSE transitions; open_end retains a live lot at
  # the horizon. LTB-0017 keeps the full flat/partial/open_end, eight-pulse
  # compiled retained-series matrix in review.
  # LR-25: while the compiled selector is inert (until WS14) this compares the
  # R lot kernel with R reconstruction; the old compiled arm is not reproduced.
  for (candidate_id in as.character(fixture$sweep$candidate_id)) {
    ledgr_sweep_persistence_expect_ordered_event_parity(fixture, candidate_id, "compiled-reconstructed")
  }
})

# ledgr-test-profile: heavy_protocol
testthat::test_that("retained-series parity matrix covers final-bar and failed-candidate edges", {
  bars <- ledgr_sweep_persistence_parity_bars()
  bars <- bars[bars$ts_utc <= as.POSIXct("2020-01-05", tz = "UTC"), , drop = FALSE]
  snapshot <- ledgr_snapshot_from_df(
    bars,
    db_path = tempfile(fileext = ".duckdb")
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    if (isTRUE(params$fail)) {
      stop("candidate failed")
    }
    targets <- ctx$flat()
    if (identical(substr(ctx$ts_utc, 1L, 10L), "2020-01-05")) {
      targets["AAA"] <- params$qty
    }
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, universe = c("AAA", "BBB"), cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(
    final_bar = list(strategy = list(qty = 1, fail = FALSE)),
    failed = list(strategy = list(qty = 1, fail = TRUE))
  )
  sweep <- ledgr_sweep(exp, grid, seed = 2591L, retain = ledgr_sweep_retention("completed"))

  testthat::expect_identical(as.character(sweep$status), c("DONE", "FAILED"))
  retained <- ledgr_sweep_returns(sweep)
  testthat::expect_identical(unique(as.character(retained$candidate_id)), "final_bar")
  testthat::expect_identical(nrow(retained), length(unique(bars$ts_utc)))
  testthat::expect_equal(retained$equity[[nrow(retained)]], sweep$final_equity[[1]], tolerance = 1e-12)
  testthat::expect_true("final_pulse_no_execution" %in%
    sweep$diagnostics[[1]]$reason_code)
  testthat::expect_error(
    ledgr_sweep_returns(sweep, candidates = "failed"),
    class = "ledgr_sweep_returns_candidate_not_completed"
  )
})
