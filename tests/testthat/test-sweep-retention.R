ledgr_sweep_retention_test_bars <- function(n_pulses = 6L) {
  offsets <- seq_len(n_pulses) - 1L
  data.frame(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * offsets,
    instrument_id = "AAA",
    open = 100 + offsets,
    high = 101 + offsets,
    low = 99 + offsets,
    close = 100 + offsets,
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

ledgr_sweep_retention_comparable_rows <- function(x) {
  volatile <- c("t_engine", "t_results", "t_fills_extract")
  out <- as.data.frame(x[, !names(x) %in% volatile, drop = FALSE])
  out$params <- vapply(out$params, ledgr:::canonical_json, character(1))
  out$feature_params <- vapply(out$feature_params, ledgr:::canonical_json, character(1))
  out$warnings <- vapply(out$warnings, ledgr:::canonical_json, character(1))
  if ("diagnostics" %in% names(out)) {
    out$diagnostics <- vapply(out$diagnostics, ledgr:::canonical_json, character(1))
  }
  out$feature_fingerprints <- vapply(
    out$feature_fingerprints,
    function(x) ledgr:::canonical_json(as.list(x)),
    character(1)
  )
  out$provenance <- vapply(out$provenance, ledgr:::canonical_json, character(1))
  attr(out, "sweep_id") <- NULL
  attr(out, "sweep_retention") <- NULL
  attr(out, "sweep_returns") <- NULL
  attr(out, "sweep_trades") <- NULL
  out
}

ledgr_sweep_retention_comparable_key <- function(key) {
  key$source_sweep$sweep_id <- "<sweep-id>"
  key
}

testthat::test_that("ledgr_sweep_retention constructs stable retention objects", {
  default <- ledgr_sweep_retention()
  explicit_none <- ledgr_sweep_retention("none")
  completed <- ledgr_sweep_retention("completed")
  trade_retention <- ledgr_sweep_retention(returns = "completed", trades = "closed")

  testthat::expect_s3_class(default, "ledgr_sweep_retention")
  testthat::expect_identical(default, explicit_none)
  testthat::expect_identical(default$retention_schema_version, 2L)
  testthat::expect_identical(default$returns, "none")
  testthat::expect_identical(default$trades, "none")
  testthat::expect_identical(completed$returns, "completed")
  testthat::expect_identical(trade_retention$trades, "closed")
  testthat::expect_identical(
    ledgr:::canonical_json(completed),
    ledgr:::canonical_json(ledgr_sweep_retention("completed"))
  )
})

testthat::test_that("ledgr_sweep_retention fails loudly on invalid values", {
  testthat::expect_error(
    ledgr_sweep_retention("bad"),
    class = "ledgr_invalid_sweep_retention"
  )
  testthat::expect_error(
    ledgr_sweep_retention(c("none", "completed")),
    class = "ledgr_invalid_sweep_retention"
  )
  testthat::expect_error(
    ledgr_sweep_retention(NA_character_),
    class = "ledgr_invalid_sweep_retention"
  )
  testthat::expect_error(
    ledgr_sweep_retention(1),
    class = "ledgr_invalid_sweep_retention"
  )
  testthat::expect_error(
    ledgr_sweep_retention(trades = "bad"),
    class = "ledgr_invalid_sweep_retention"
  )
})

# ledgr-test-profile: heavy_protocol
testthat::test_that("ledgr_sweep attaches retention metadata without changing default rows", {
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_retention_test_bars(3L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))

  out <- ledgr_sweep(exp, grid, seed = 123L)

  testthat::expect_s3_class(out, "ledgr_sweep_results")
  testthat::expect_identical(
    names(out),
    c(
      "candidate_id", "candidate_row", "status", "completion_json",
      # LDG-2960 derives these from completion_json on every sweep table.
      "stop_reason", "affected_instrument_ids", "valuation_state",
      "frozen_instrument_sessions", "max_frozen_equity_weight",
      "frozen_at_end_value", "assumed_terminal_outcomes", "final_equity", "total_return",
      "annualized_return", "volatility", "sharpe_ratio", "max_drawdown",
      "n_trades", "win_rate", "avg_trade", "time_in_market",
      "execution_seed", "error_class", "error_msg", "params",
      "feature_params", "warnings", "diagnostics", "feature_fingerprints", "risk_chain_hash",
      "provenance", "t_engine", "t_results", "t_fills_extract"
    )
  )
  testthat::expect_identical(attr(out, "sweep_retention"), ledgr_sweep_retention())
  testthat::expect_null(attr(out, "execution_assumptions")$sweep_retention)
})

# ledgr-test-profile: heavy_protocol
testthat::test_that("completed retention is accepted without changing scalar identity", {
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_retention_test_bars(3L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))

  none <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("none"))
  completed <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("completed"))

  testthat::expect_identical(attr(none, "sweep_retention"), ledgr_sweep_retention("none"))
  testthat::expect_identical(attr(completed, "sweep_retention"), ledgr_sweep_retention("completed"))
  testthat::expect_equal(
    ledgr_sweep_retention_comparable_rows(completed),
    ledgr_sweep_retention_comparable_rows(none)
  )
  testthat::expect_identical(
    attr(completed, "execution_assumptions"),
    attr(none, "execution_assumptions")
  )
  testthat::expect_null(attr(completed, "execution_assumptions")$sweep_retention)

  key_none <- ledgr_candidate_reproduction_key(ledgr_candidate(none, "a"))
  key_completed <- ledgr_candidate_reproduction_key(ledgr_candidate(completed, "a"))
  testthat::expect_equal(
    ledgr_sweep_retention_comparable_key(key_completed),
    ledgr_sweep_retention_comparable_key(key_none)
  )
})

# ledgr-test-profile: heavy_protocol
testthat::test_that("completed retention exposes long and wide return series", {
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_retention_test_bars(3L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))

  out <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("completed"))
  long <- ledgr_sweep_returns(out)

  testthat::expect_s3_class(long, "tbl_df")
  testthat::expect_identical(
    names(long),
    c("sweep_id", "candidate_id", "status", "ts_utc", "equity", "period_return")
  )
  testthat::expect_identical(unique(long$sweep_id), attr(out, "sweep_id"))
  testthat::expect_identical(unique(long$candidate_id), c("a", "b"))
  testthat::expect_identical(nrow(long), length(unique(long$ts_utc)) * 2L)

  for (candidate_id in c("a", "b")) {
    rows <- long[long$candidate_id == candidate_id, , drop = FALSE]
    summary_row <- out[out$candidate_id == candidate_id, , drop = FALSE]
    testthat::expect_true(is.na(rows$period_return[[1]]))
    testthat::expect_equal(
      rows$period_return[-1],
      ledgr:::compute_period_returns(rows$equity),
      tolerance = 1e-12
    )
    testthat::expect_equal(rows$equity[[nrow(rows)]], summary_row$final_equity[[1]], tolerance = 1e-12)
  }

  only_b <- ledgr_sweep_returns(out, candidates = "b")
  testthat::expect_identical(unique(only_b$candidate_id), "b")

  legacy <- out
  legacy_returns <- attr(legacy, "sweep_returns", exact = TRUE)
  legacy_returns$status <- NULL
  attr(legacy, "sweep_returns") <- legacy_returns
  legacy_long <- ledgr_sweep_returns(legacy)
  testthat::expect_identical(unique(legacy_long$status), "DONE")

  wide_returns <- ledgr_sweep_returns_wide(out, candidates = c("b", "a"))
  testthat::expect_identical(names(wide_returns), c("ts_utc", "b", "a"))
  testthat::expect_true(is.na(wide_returns$b[[1]]))
  testthat::expect_equal(
    wide_returns$b,
    only_b$period_return,
    tolerance = 1e-12
  )

  wide_equity <- ledgr_sweep_returns_wide(out, candidates = c("b", "a"), value = "equity")
  testthat::expect_identical(names(wide_equity), c("ts_utc", "b", "a"))
  testthat::expect_equal(wide_equity$b, only_b$equity, tolerance = 1e-12)

  panel <- ledgr_sweep_returns_panel(out, candidates = c("b", "a"))
  testthat::expect_s3_class(panel, "ledgr_sweep_returns_panel")
  testthat::expect_identical(panel$candidate_ids, c("b", "a"))
  testthat::expect_identical(panel$completed_candidate_ids, c("a", "b"))
  testthat::expect_identical(panel$excluded_candidate_ids, character())
  testthat::expect_true(panel$first_row_dropped)
  testthat::expect_identical(colnames(panel$matrix), c("b", "a"))
  testthat::expect_identical(nrow(panel$matrix), length(unique(long$ts_utc)) - 1L)
  testthat::expect_equal(unname(panel$matrix[, "b"]), only_b$period_return[-1L], tolerance = 1e-12)
  testthat::expect_identical(
    rownames(panel$matrix),
    format(as.POSIXct(only_b$ts_utc[-1L], tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )

  projected_matrix <- ledgr_sweep_returns_matrix(out, candidates = c("b", "a"))
  testthat::expect_identical(dimnames(projected_matrix), dimnames(panel$matrix))
  projected_matrix_values <- projected_matrix
  attr(projected_matrix_values, "ledgr_return_panel") <- NULL
  testthat::expect_equal(projected_matrix_values, panel$matrix, tolerance = 1e-12)
  testthat::expect_identical(attr(projected_matrix, "ledgr_return_panel")$candidate_ids, c("b", "a"))
  testthat::expect_identical(attr(projected_matrix, "ledgr_return_panel")$value, "returns")

  projected_frame <- ledgr_sweep_returns_data_frame(out, candidates = c("b", "a"))
  testthat::expect_true(is.data.frame(projected_frame))
  testthat::expect_false(inherits(projected_frame, "tbl_df"))
  testthat::expect_identical(names(projected_frame), c("b", "a"))
  testthat::expect_equal(projected_frame$b, only_b$period_return[-1L], tolerance = 1e-12)

  # LR-25: the compiled selector is inert until WS14, so this equality is
  # vacuous for the compiled kernel (both runs use the R lot kernel).
  compiled <- ledgr_sweep(
    exp,
    grid,
    seed = 123L,
    retain = ledgr_sweep_retention("completed"),
    compiled_accounting_model = "spot_fifo"
  )
  compiled_long <- ledgr_sweep_returns(compiled)
  testthat::expect_equal(compiled_long$equity, long$equity, tolerance = 1e-12)
  testthat::expect_equal(compiled_long$period_return, long$period_return, tolerance = 1e-12)
})

testthat::test_that("ledgr_return_panel constructs source-neutral return evidence", {
  returns <- cbind(
    a = c(0.01, -0.02, 0.03, 0.00),
    b = c(0.02, -0.01, 0.01, 0.02)
  )
  panel <- ledgr_return_panel(returns)

  testthat::expect_s3_class(panel, "ledgr_return_panel")
  testthat::expect_identical(panel$source, "user_return_panel")
  testthat::expect_identical(panel$value, "returns")
  testthat::expect_identical(panel$labels, sprintf("period_%06d", 1:4))
  testthat::expect_identical(rownames(panel$matrix), panel$labels)
  testthat::expect_identical(panel$candidate_ids, c("a", "b"))
  testthat::expect_match(panel$panel_hash, "^[0-9a-f]{64}$")
  testthat::expect_true(all(is.na(panel$sweep_id)))
  testthat::expect_null(panel$input_identity)

  dates <- as.Date("2020-01-01") + 0:3
  dated <- ledgr_return_panel(as.data.frame(returns), ts = dates)
  testthat::expect_identical(
    dated$labels,
    format(as.POSIXct(dates, tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
  testthat::expect_false(identical(panel$panel_hash, dated$panel_hash))

  long <- tibble::tibble(
    candidate_id = rep(c("a", "b"), each = 4L),
    period_label = rep(panel$labels, 2L),
    period_return = c(returns[, "a"], returns[, "b"])
  )
  long_panel <- ledgr_return_panel(long)
  testthat::expect_identical(long_panel$panel_hash, panel$panel_hash)
  testthat::expect_equal(long_panel$matrix, panel$matrix, tolerance = 1e-12)
})

# ledgr-test-profile: heavy_protocol
testthat::test_that("sweep return panels use the same class and hash payload", {
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_retention_test_bars(3L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))
  sweep <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("completed"))
  panel <- ledgr_sweep_returns_panel(sweep)
  direct <- ledgr_return_panel(panel$matrix, ts = panel$ts_utc)

  testthat::expect_s3_class(panel, "ledgr_return_panel")
  testthat::expect_s3_class(panel, "ledgr_sweep_returns_panel")
  testthat::expect_identical(panel$source, "retained_sweep_returns")
  testthat::expect_identical(panel$sweep_id, attr(sweep, "sweep_id"))
  testthat::expect_identical(panel$input_identity$sweep_id, attr(sweep, "sweep_id"))
  testthat::expect_identical(panel$panel_hash, direct$panel_hash)
})

testthat::test_that("ledgr_return_panel fails loudly on malformed input", {
  returns <- matrix(c(0.01, 0.02, 0.03, 0.04), ncol = 2)

  testthat::expect_error(
    ledgr_return_panel(returns),
    class = "ledgr_return_panel_missing_candidate_ids"
  )
  colnames(returns) <- c("a", "a")
  testthat::expect_error(
    ledgr_return_panel(returns),
    class = "ledgr_return_panel_missing_candidate_ids"
  )
  colnames(returns) <- c("a", "b")
  testthat::expect_error(
    ledgr_return_panel(returns, ts = c("x", "y")),
    class = "ledgr_return_panel_invalid_ts"
  )
  testthat::expect_error(
    ledgr_return_panel(data.frame(candidate_id = "a", period_return = 0.01, extra = 1)),
    class = "ledgr_return_panel_ambiguous_shape"
  )
  testthat::expect_error(
    ledgr_return_panel(data.frame(candidate_id = c("a", "a"), period_return = c(0.01, 0.02), period_label = "p1")),
    class = "ledgr_invalid_return_panel"
  )
})

# ledgr-test-profile: heavy_protocol
testthat::test_that("closed-trade retention exposes deterministic minimal trade evidence", {
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_retention_test_bars(5L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    if (identical(ctx$ts_utc, "2020-01-01T00:00:00Z")) {
      targets["AAA"] <- params$qty
    } else if (identical(ctx$ts_utc, "2020-01-02T00:00:00Z")) {
      targets["AAA"] <- 0
    } else if (identical(ctx$ts_utc, "2020-01-03T00:00:00Z")) {
      targets["AAA"] <- params$qty
    } else if (identical(ctx$ts_utc, "2020-01-04T00:00:00Z")) {
      targets["AAA"] <- 0
    }
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))

  none <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("completed"))
  retained <- ledgr_sweep(
    exp,
    grid,
    seed = 123L,
    retain = ledgr_sweep_retention(returns = "completed", trades = "closed")
  )
  trades <- ledgr_sweep_trades(retained)

  testthat::expect_error(
    ledgr_sweep_trades(none),
    class = "ledgr_sweep_trades_unretained"
  )
  testthat::expect_identical(
    names(trades),
    c(
      "sweep_id", "candidate_id", "candidate_row", "trade_seq",
      "close_ts_utc", "realized_pnl", "win_loss"
    )
  )
  testthat::expect_identical(unique(trades$sweep_id), attr(retained, "sweep_id"))
  testthat::expect_identical(unique(trades$candidate_id), c("a", "b"))
  testthat::expect_identical(trades$trade_seq[trades$candidate_id == "a"], c(1L, 2L))
  testthat::expect_identical(trades$trade_seq[trades$candidate_id == "b"], c(1L, 2L))
  testthat::expect_equal(
    trades$realized_pnl[trades$candidate_id == "a"],
    c(1, 1),
    tolerance = 1e-12
  )
  testthat::expect_identical(trades$win_loss[trades$candidate_id == "a"], c("WIN", "WIN"))

  only_b <- ledgr_sweep_trades(retained, candidates = "b")
  testthat::expect_identical(unique(only_b$candidate_id), "b")
  testthat::expect_identical(only_b$trade_seq, c(1L, 2L))

  corrupted <- retained
  retained_trades <- attr(corrupted, "sweep_trades", exact = TRUE)
  retained_trades <- retained_trades[retained_trades$candidate_id != "b", , drop = FALSE]
  attr(corrupted, "sweep_trades") <- retained_trades
  testthat::expect_error(
    ledgr_sweep_trades(corrupted),
    class = "ledgr_sweep_trades_candidate_not_retained"
  )

  testthat::expect_equal(
    ledgr_sweep_retention_comparable_rows(retained),
    ledgr_sweep_retention_comparable_rows(none)
  )
})

# ledgr-test-profile: heavy_protocol
testthat::test_that("retained return accessors fail loudly for unretained, missing, and failed candidates", {
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_retention_test_bars(3L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    if (isTRUE(params$fail)) {
      stop("candidate failed")
    }
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(
    good = list(strategy = list(qty = 1, fail = FALSE)),
    bad = list(strategy = list(qty = 1, fail = TRUE))
  )

  unretained <- ledgr_sweep(exp, grid, seed = 123L)
  retained <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("completed"))

  testthat::expect_error(
    ledgr_sweep_returns(unretained),
    class = "ledgr_sweep_returns_unretained"
  )
  testthat::expect_error(
    ledgr_sweep_returns_panel(unretained),
    class = "ledgr_sweep_returns_unretained"
  )
  testthat::expect_error(
    ledgr_sweep_returns(retained, candidates = "missing"),
    class = "ledgr_sweep_returns_candidate_not_found"
  )
  testthat::expect_error(
    ledgr_sweep_returns(retained, candidates = "bad"),
    class = "ledgr_sweep_returns_candidate_not_completed"
  )
  retained_trades <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention(trades = "closed"))
  testthat::expect_error(
    ledgr_sweep_trades(unretained),
    class = "ledgr_sweep_trades_unretained"
  )
  testthat::expect_error(
    ledgr_sweep_trades(retained_trades, candidates = "missing"),
    class = "ledgr_sweep_trades_candidate_not_found"
  )
  testthat::expect_error(
    ledgr_sweep_trades(retained_trades, candidates = "bad"),
    class = "ledgr_sweep_trades_candidate_not_completed"
  )

  long <- ledgr_sweep_returns(retained)
  testthat::expect_identical(unique(long$candidate_id), "good")
  testthat::expect_false("bad" %in% long$candidate_id)

  panel <- ledgr_sweep_returns_panel(retained)
  testthat::expect_identical(panel$candidate_ids, "good")
  testthat::expect_identical(panel$completed_candidate_ids, "good")
  testthat::expect_identical(panel$excluded_candidate_ids, "bad")
})

# ledgr-test-profile: heavy_protocol
testthat::test_that("retained-return panels fail closed for ragged complete grids", {
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_retention_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))

  out <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("completed"))
  ragged <- out
  retained <- attr(ragged, "sweep_returns", exact = TRUE)
  last_b <- max(retained$ts_utc[retained$candidate_id == "b"])
  retained <- retained[!(retained$candidate_id == "b" & retained$ts_utc == last_b), , drop = FALSE]
  attr(ragged, "sweep_returns") <- retained

  err <- rlang::catch_cnd(ledgr_sweep_returns_panel(ragged, candidates = c("a", "b")))
  testthat::expect_s3_class(err, "ledgr_sweep_returns_incomplete_panel")
  testthat::expect_s3_class(err, "ledgr_validation_pbo_incomplete_panel")
  testthat::expect_true("b" %in% err$candidate_ids)
  testthat::expect_true(length(err$missing_timestamps$b) > 0L)

  permissive <- ledgr_sweep_returns_matrix(ragged, candidates = c("a", "b"), complete = FALSE)
  testthat::expect_identical(colnames(permissive), c("a", "b"))
  testthat::expect_true(is.na(permissive[nrow(permissive), "b"]))
})

# ledgr-test-profile: heavy_protocol
testthat::test_that("xts retained-return projection labels external evidence when available", {
  testthat::skip_if_not_installed("xts")

  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_retention_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))

  out <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("completed"))
  only_b <- ledgr_sweep_returns(out, candidates = "b")
  projected_xts <- ledgr_sweep_returns_xts(out, candidates = c("b", "a"))

  testthat::expect_s3_class(projected_xts, "xts")
  testthat::expect_equal(as.numeric(projected_xts[, "b"]), only_b$period_return[-1L], tolerance = 1e-12)
  testthat::expect_identical(attr(projected_xts, "ledgr_external_evidence")$package, "xts")
  testthat::expect_identical(attr(projected_xts, "ledgr_return_panel")$candidate_ids, c("b", "a"))
})

# ledgr-test-profile: review
testthat::test_that("return projection adapters remain optional and out of imports", {
  root <- testthat::test_path("..", "..")
  description_path <- file.path(root, "DESCRIPTION")
  testthat::skip_if_not(
    file.exists(description_path),
    "source package metadata not available during installed-package tests"
  )
  description <- read.dcf(description_path)
  imports <- trimws(unlist(strsplit(description[, "Imports"], "[,\n]")))
  suggests <- trimws(unlist(strsplit(description[, "Suggests"], "[,\n]")))
  testthat::expect_true("xts" %in% suggests)
  testthat::expect_false("xts" %in% imports)
})

# ledgr-test-profile: heavy_protocol
testthat::test_that("retained returns keep final equity row with final-bar no-fill warning", {
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_retention_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    if (identical(ctx$ts_utc, "2020-01-06T00:00:00Z")) {
      targets["AAA"] <- params$qty
    }
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(candidate = list(strategy = list(qty = 1)))

  out <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("completed"))
  long <- ledgr_sweep_returns(out)

  testthat::expect_identical(nrow(long), 6L)
  testthat::expect_identical(long$ts_utc[[nrow(long)]], as.POSIXct("2020-01-06", tz = "UTC"))
  testthat::expect_equal(long$equity[[nrow(long)]], out$final_equity[[1]], tolerance = 1e-12)
  testthat::expect_true("final_pulse_no_execution" %in%
    out$diagnostics[[1]]$reason_code)
})

testthat::test_that("ledgr_sweep rejects invalid retain arguments before execution", {
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_retention_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) ctx$flat()
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(candidate = list(strategy = list()))

  testthat::expect_error(
    ledgr_sweep(exp, grid, retain = "completed"),
    class = "ledgr_invalid_sweep_retention"
  )
  invalid <- structure(list(retention_schema_version = 1L, returns = "bad"), class = "ledgr_sweep_retention")
  testthat::expect_error(
    ledgr_sweep(exp, grid, retain = invalid),
    class = "ledgr_invalid_sweep_retention"
  )
})

# ledgr-test-profile: heavy_protocol
testthat::test_that("wide return projections reversibly escape reserved candidate ids", {
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_retention_test_bars(3L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets[["AAA"]] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  reserved_prefix_id <- "..ledgr_candidate_6162"
  utf8_reserved_id <- paste0("..ledgr_candidate_", intToUtf8(233L))
  specs <- stats::setNames(
    lapply(1:4, function(qty) list(strategy = list(qty = qty))),
    c("ts_utc", reserved_prefix_id, utf8_reserved_id, "plain")
  )
  grid <- do.call(ledgr_grid_named, specs)
  sweep <- ledgr_sweep(
    exp,
    grid,
    seed = 123L,
    retain = ledgr_sweep_retention("completed")
  )
  long <- ledgr_sweep_returns(sweep)
  wide <- ledgr_sweep_returns_wide(sweep)
  encoded_ts <- ledgr:::ledgr_sweep_wide_candidate_name("ts_utc")
  encoded_prefix <- ledgr:::ledgr_sweep_wide_candidate_name(reserved_prefix_id)
  encoded_utf8 <- ledgr:::ledgr_sweep_wide_candidate_name(utf8_reserved_id)

  testthat::expect_identical(
    names(wide),
    c("ts_utc", encoded_ts, encoded_prefix, encoded_utf8, "plain")
  )
  testthat::expect_identical(wide$ts_utc, unique(as.POSIXct(long$ts_utc, tz = "UTC")))
  for (pair in list(
    c("ts_utc", encoded_ts),
    c(reserved_prefix_id, encoded_prefix),
    c(utf8_reserved_id, encoded_utf8),
    c("plain", "plain")
  )) {
    rows <- long[long$candidate_id == pair[[1]], , drop = FALSE]
    testthat::expect_equal(wide[[pair[[2]]]], rows$period_return, tolerance = 1e-12)
    testthat::expect_identical(ledgr:::ledgr_sweep_wide_candidate_id(pair[[2]]), pair[[1]])
  }
  testthat::expect_identical(
    colnames(ledgr_sweep_returns_matrix(sweep)),
    c("ts_utc", reserved_prefix_id, utf8_reserved_id, "plain")
  )
  testthat::expect_identical(
    unique(long$candidate_id),
    c("ts_utc", reserved_prefix_id, utf8_reserved_id, "plain")
  )
  testthat::expect_identical(ledgr_candidate(sweep, "ts_utc")$candidate_id, "ts_utc")
  ledgr_sweep_save(sweep, snapshot, sweep_id = "reserved-wide-roundtrip")
  reopened <- ledgr_sweep_open(snapshot, "reserved-wide-roundtrip")
  testthat::expect_identical(ledgr_sweep_returns_wide(reopened), wide)
  testthat::expect_identical(
    unique(ledgr_sweep_returns(reopened)$candidate_id),
    c("ts_utc", reserved_prefix_id, utf8_reserved_id, "plain")
  )
  testthat::expect_error(
    ledgr:::ledgr_sweep_wide_candidate_id("..ledgr_candidate_not-hex"),
    class = "ledgr_invalid_sweep_projection"
  )
})
