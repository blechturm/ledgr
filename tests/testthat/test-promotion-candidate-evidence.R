# Promotion candidate evidence.
# contracts.md#contract-promotion-candidate-evidence
# contracts.md#contract-strategy-reproducibility
#
# Reference: literal fields, hand arithmetic and preserved recorded expectations.
# Invariant: identity, round trips and parity with canonical R runs.
# Negative: existing literal refusals and recorded pin conditions
# (fixtures/sweep-boundaries/PROVENANCE.md), plus forbidden writes or partial results.
#
# Not tested here: durable selection audit (test-promotion-commit.R),
# eligibility (test-promotion-selection-status.R), and fold economics
# (test-fold-accounting.R).

ledgr_parity_bars <- function() {
  dates <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:3
  rbind(
    data.frame(
      ts_utc = dates,
      instrument_id = "AAA",
      open = c(100, 101, 103, 102),
      high = c(101, 103, 104, 103),
      low = c(99, 100, 101, 101),
      close = c(100, 102, 103, 102),
      volume = 1000,
      stringsAsFactors = FALSE
    ),
    data.frame(
      ts_utc = dates,
      instrument_id = "BBB",
      open = c(50, 51, 50, 49),
      high = c(51, 52, 51, 50),
      low = c(49, 50, 49, 48),
      close = c(50, 51, 50, 49),
      volume = 2000,
      stringsAsFactors = FALSE
    )
  )
}

ledgr_parity_accounting_tolerance <- function() {
  # 1e-10 as forward protection so later typed-event or single-pass changes may
  # introduce harmless floating-point order noise, but not cent-level accounting
  # drift.
  1e-10
}

ledgr_parity_normalize_table <- function(x, drop = character()) {
  out <- tibble::as_tibble(x)
  for (col in intersect(c("run_id", "event_id", drop), names(out))) {
    out[[col]] <- NULL
  }
  if ("ts_utc" %in% names(out)) {
    out$ts_utc <- vapply(out$ts_utc, ledgr:::ledgr_normalize_ts_utc, character(1))
  }
  out
}

ledgr_parity_persistent_equity_detail <- function(bt) {
  opened <- ledgr:::ledgr_backtest_read_connection(bt)
  on.exit(opened$close(), add = TRUE)
  DBI::dbGetQuery(
    opened$con,
    "
    SELECT ts_utc, cash, positions_value, equity, realized_pnl, unrealized_pnl
    FROM equity_curve
    WHERE run_id = ?
    ORDER BY ts_utc
    ",
    params = list(bt$run_id)
  )
}

ledgr_expect_sweep_row_matches_run <- function(row, bt) {
  metrics <- ledgr_compute_metrics(bt)
  equity <- ledgr_results(bt, "equity")
  final_equity <- equity$equity[[nrow(equity)]]

  testthat::expect_equal(
    row$final_equity[[1]],
    final_equity,
    tolerance = ledgr_parity_accounting_tolerance()
  )
  for (col in ledgr_parity_metric_cols()) {
    if (identical(col, "n_trades")) {
      testthat::expect_identical(row[[col]][[1]], as.integer(metrics[[col]]))
    } else {
      testthat::expect_equal(
        row[[col]][[1]],
        metrics[[col]],
        tolerance = ledgr_parity_metric_tolerance(),
        info = sprintf("%s actual=%s expected=%s", col, deparse(row[[col]][[1]]), deparse(metrics[[col]]))
      )
    }
  }
}

ledgr_expect_run_artifacts_identical <- function(left, right) {
  testthat::expect_equal(
    ledgr_parity_normalize_table(ledgr_results(left, "ledger")),
    ledgr_parity_normalize_table(ledgr_results(right, "ledger")),
    tolerance = ledgr_parity_accounting_tolerance()
  )
  testthat::expect_equal(
    ledgr_parity_normalize_table(ledgr_results(left, "fills")),
    ledgr_parity_normalize_table(ledgr_results(right, "fills")),
    tolerance = ledgr_parity_accounting_tolerance()
  )
  testthat::expect_equal(
    ledgr_parity_normalize_table(ledgr_results(left, "trades")),
    ledgr_parity_normalize_table(ledgr_results(right, "trades")),
    tolerance = ledgr_parity_accounting_tolerance()
  )
  testthat::expect_equal(
    ledgr_parity_normalize_table(ledgr_parity_persistent_equity_detail(left)),
    ledgr_parity_normalize_table(ledgr_parity_persistent_equity_detail(right)),
    tolerance = ledgr_parity_accounting_tolerance()
  )
  testthat::expect_equal(
    ledgr_parity_final_positions(ledgr_results(left, "fills")),
    ledgr_parity_final_positions(ledgr_results(right, "fills")),
    tolerance = ledgr_parity_accounting_tolerance()
  )
}

ledgr_expect_memory_reconstruction_matches_run <- function(bt, bars, initial_cash, universe) {
  pulses <- sort(unique(as.POSIXct(bars$ts_utc, tz = "UTC")))
  close_mat <- ledgr_parity_close_matrix(bars, universe)
  events <- ledgr_results(bt, "ledger")

  memory_equity <- ledgr:::ledgr_equity_from_events(
    events = events,
    pulses_posix = pulses,
    close_mat = close_mat,
    initial_cash = initial_cash,
    instrument_ids = universe,
    run_id = bt$run_id
  )
  testthat::expect_equal(
    ledgr_parity_normalize_table(memory_equity),
    ledgr_parity_normalize_table(ledgr_parity_persistent_equity_detail(bt)),
    tolerance = ledgr_parity_accounting_tolerance()
  )

  memory_fills <- ledgr:::ledgr_fills_from_events(events, pulses)
  persistent_fills <- ledgr_results(bt, "fills")
  testthat::expect_equal(
    ledgr_parity_normalize_table(memory_fills),
    ledgr_parity_normalize_table(persistent_fills),
    tolerance = ledgr_parity_accounting_tolerance()
  )

  kernel <- ledgr:::ledgr_metric_kernel(context = ledgr_metric_context(bt), pulses = pulses)
  memory_metrics <- ledgr:::ledgr_metrics_from_equity_fills(
    equity = memory_equity,
    fills = memory_fills,
    metric_kernel = kernel
  )
  persistent_metrics <- ledgr_compute_metrics(bt)
  for (col in ledgr_parity_metric_cols()) {
    if (identical(col, "n_trades")) {
      testthat::expect_identical(memory_metrics[[col]], as.integer(persistent_metrics[[col]]))
    } else {
      testthat::expect_equal(
        memory_metrics[[col]],
        persistent_metrics[[col]],
        tolerance = ledgr_parity_metric_tolerance(),
        info = sprintf("memory metric %s", col)
      )
    }
  }
}

ledgr_sweep_test_bars <- function(n_pulses = 6L) {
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

# Direct-fold fixtures take their runtime projection from production
# on a sealed snapshot of the same bars, never by a test-only matrix builder.

ledgr_parity_metric_cols <- function() {
  c(
    "total_return", "annualized_return", "volatility", "sharpe_ratio",
    "max_drawdown", "n_trades", "win_rate", "avg_trade", "time_in_market"
  )
}

ledgr_parity_metric_tolerance <- function() {
  # Metrics are downstream of equity/fill tables. Use the same tight tolerance
  # so Sharpe/volatility changes caused by arithmetic order are allowed only at
  # numerical-noise scale.
  1e-10
}

ledgr_parity_close_matrix <- function(bars, universe) {
  pulses <- sort(unique(as.POSIXct(bars$ts_utc, tz = "UTC")))
  out <- matrix(
    NA_real_,
    nrow = length(universe),
    ncol = length(pulses),
    dimnames = list(universe, vapply(pulses, ledgr:::ledgr_normalize_ts_utc, character(1)))
  )
  for (j in seq_along(universe)) {
    rows <- bars[as.character(bars$instrument_id) == universe[[j]], , drop = FALSE]
    rows <- rows[order(rows$ts_utc), , drop = FALSE]
    out[j, ] <- as.numeric(rows$close)
  }
  out
}

ledgr_parity_final_positions <- function(fills) {
  fills <- tibble::as_tibble(fills)
  instruments <- sort(unique(as.character(fills$instrument_id)))
  stats::setNames(vapply(instruments, function(instrument_id) {
    rows <- fills[as.character(fills$instrument_id) == instrument_id, , drop = FALSE]
    side <- toupper(as.character(rows$side))
    direction <- ifelse(side == "BUY", 1, -1)
    sum(direction * as.numeric(rows$qty), na.rm = TRUE)
  }, numeric(1)), instruments)
}

testthat::test_that("feature and strategy grids build deterministic cross products", {
  ledgr_test_claim("LCL-1802", block = "LTB-1802",
    rule = "contract-promotion-candidate-evidence", kind = "reference")
  features <- ledgr_feature_grid(
    fast_n = c(10L, 20L),
    slow_n = c(40L, 80L),
    .filter = fast_n < slow_n
  )
  strategy <- ledgr_strategy_grid(
    threshold = c(0, 0.01),
    qty = 100L
  )

  testthat::expect_s3_class(features, "ledgr_feature_grid")
  testthat::expect_s3_class(strategy, "ledgr_strategy_grid")
  testthat::expect_length(features$params, 4L)
  testthat::expect_length(strategy$params, 2L)
  testthat::expect_identical(features$params[[1]], list(fast_n = 10L, slow_n = 40L))
  testthat::expect_identical(strategy$params[[2]], list(threshold = 0.01, qty = 100L))

  again <- ledgr_feature_grid(
    fast_n = c(10L, 20L),
    slow_n = c(40L, 80L),
    .filter = fast_n < slow_n
  )
  testthat::expect_identical(features$labels, again$labels)

  grid <- ledgr_feature_grid(n = c(10L, NA_integer_, 20L))

  testthat::expect_length(grid$params, 3L)
  testthat::expect_identical(grid$params[[1]]$n, 10L)
  testthat::expect_true(is.na(grid$params[[2]]$n))
  testthat::expect_identical(grid$params[[3]]$n, 20L)
})

testthat::test_that("grid filters are deliberately narrow", {
  ledgr_test_claim("LCL-1803", block = "LTB-1803",
    rule = "contract-promotion-candidate-evidence", kind = "negative")
  threshold <- 10L
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1803_1",
    ledgr_feature_grid(fast_n = c(5L, 20L), .filter = fast_n > threshold))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1803_2",
    ledgr_feature_grid(fast_n = c(5L, 20L), .filter = ledgr_param("x")))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1803_3",
    ledgr_feature_grid(fast_n = c(5L, 20L), .filter = c(TRUE, NA)))
  filtered <- ledgr_feature_grid(fast_n = c(-5L, 20L), .filter = abs(fast_n) > 10L)
  testthat::expect_identical(filtered$params, list(list(fast_n = 20L)))
  in_filter <- ledgr_feature_grid(fast_n = c(5L, 10L, 20L), .filter = fast_n %in% c(10L, 20L))
  testthat::expect_identical(
    vapply(in_filter$params, `[[`, integer(1), "fast_n"),
    c(10L, 20L)
  )
  exp_filter <- ledgr_strategy_grid(threshold = c(0, 1), .filter = exp(threshold) > 1)
  testthat::expect_identical(exp_filter$params, list(list(threshold = 1)))

  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1803_4",
    ledgr_feature_grid())
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1803_5",
    ledgr_feature_grid(n = list(1L, 2L)))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1803_6",
    ledgr_strategy_grid(n = c(1L, 1L)))

  feature_grid <- ledgr_feature_grid(n = 1:3, .filter = n > 1)
  strategy_grid <- ledgr_strategy_grid(qty = 1:3, .filter = qty > 1)
  testthat::expect_identical(vapply(feature_grid$params, `[[`, integer(1), "n"), 2:3)
  testthat::expect_identical(vapply(strategy_grid$params, `[[`, integer(1), "qty"), 2:3)
  testthat::expect_identical(vapply(ledgr_feature_grid(n = 1:3)$params, `[[`, integer(1), "n"), 1:3)
  testthat::expect_identical(vapply(ledgr_strategy_grid(qty = 1:3)$params, `[[`, integer(1), "qty"), 1:3)
})

testthat::test_that("grid_cross composes namespaces and handles omitted sides", {
  ledgr_test_claim("LCL-1804", block = "LTB-1804",
    rule = "contract-promotion-candidate-evidence", kind = "reference")
  features <- ledgr_feature_grid(fast_n = c(10L, 20L))
  strategy <- ledgr_strategy_grid(fast_n = c(1L, 2L), qty = 100L)
  grid <- ledgr_grid_cross(features = features, strategy = strategy)

  testthat::expect_s3_class(grid, "ledgr_executable_grid")
  testthat::expect_length(grid$params, 4L)
  testthat::expect_true(grepl("/", grid$labels[[1]], fixed = TRUE))
  testthat::expect_identical(grid$params[[1]]$feature_params, list(fast_n = 10L))
  testthat::expect_identical(grid$params[[1]]$strategy_params, list(fast_n = 1L, qty = 100L))

  feature_only <- ledgr_grid_cross(features = features)
  strategy_only <- ledgr_grid_cross(strategy = strategy)
  testthat::expect_identical(feature_only$params[[1]]$strategy_params, list())
  testthat::expect_identical(strategy_only$params[[1]]$feature_params, list())
  testthat::expect_true(all(grepl("/strategy_empty$", feature_only$labels)))
  testthat::expect_true(all(grepl("^features_empty/", strategy_only$labels)))
  testthat::expect_error(
    ledgr_grid_cross(),
    class = "ledgr_invalid_executable_grid"
  )

  rectangular <- ledgr_grid_cross(features = features, strategy = data.frame(qty = c(1L, 2L)))
  testthat::expect_s3_class(rectangular, "ledgr_executable_grid")
  testthat::expect_identical(rectangular$params[[1]]$strategy_params, list(qty = 1L))
})

testthat::test_that("named executable grids and baselines preserve explicit labels", {
  ledgr_test_claim("LCL-1805", block = "LTB-1805",
    rule = "contract-promotion-candidate-evidence", kind = "reference")
  grid <- ledgr_grid_named(
    conservative = list(
      feature = list(fast_n = 10L, slow_n = 80L),
      strategy = list(threshold = 0.01, qty = 50L)
    ),
    aggressive = list(
      feature = list(fast_n = 50L, slow_n = 200L),
      strategy = list(threshold = 0, qty = 200L)
    )
  )

  testthat::expect_s3_class(grid, "ledgr_executable_grid")
  testthat::expect_identical(grid$labels, c("conservative", "aggressive"))
  testthat::expect_identical(grid$params[[1]]$feature_params, list(fast_n = 10L, slow_n = 80L))
  testthat::expect_identical(grid$params[[1]]$strategy_params, list(threshold = 0.01, qty = 50L))

  with_baseline <- ledgr_grid_add_baseline(
    grid,
    flat = list(feature = list(fast_n = 10L, slow_n = 40L), strategy = list(threshold = 0, qty = 0L)),
    flat_alt = list(strategy = list(threshold = 1, qty = 0L))
  )
  testthat::expect_identical(with_baseline$labels, c("conservative", "aggressive", "flat", "flat_alt"))
  testthat::expect_identical(with_baseline$params[[4]]$feature_params, list())
  testthat::expect_error(
    ledgr_grid_add_baseline(grid, conservative = list(strategy = list(qty = 0L))),
    class = "ledgr_duplicate_executable_grid_labels"
  )

  duplicate_args <- list(a = list(strategy = list(qty = 1L)), a = list(strategy = list(qty = 2L)))
  testthat::expect_error(
    do.call(ledgr_grid_named, duplicate_args),
    class = "ledgr_duplicate_executable_grid_labels"
  )
})

testthat::test_that("executable grids feed feature params to feature resolution", {
  ledgr_test_claim("LCL-1806", block = "LTB-1806",
    rule = "contract-promotion-candidate-evidence", kind = "reference")
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:4)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$flat()
  features <- ledgr_feature_map(signal = ledgr_ind_sma(ledgr_param("fast_n")))
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot, strategy = strategy, features = features, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_cross(
    features = ledgr_feature_grid(fast_n = c(2L, 3L)),
    strategy = ledgr_strategy_grid(qty = 100L)
  )

  resolved <- ledgr:::ledgr_resolve_feature_candidates(exp, grid, stop_on_error = TRUE)
  testthat::expect_identical(resolved$candidate_features$feature_ids[[1]], "sma_2")
  testthat::expect_identical(resolved$candidate_features$feature_ids[[2]], "sma_3")

  namespaced_grid <- ledgr_grid_cross(
    features = ledgr_feature_grid(fast_n = c(2L, 3L)), strategy = ledgr_strategy_grid(qty = c(1, 2)))
  out <- ledgr_sweep(exp, namespaced_grid)
  candidate_features <- attr(out, "candidate_features")
  testthat::expect_true("feature_params" %in% names(out))
  testthat::expect_identical(out$params[[1]], list(qty = 1))
  testthat::expect_identical(out$feature_params[[1]], list(fast_n = 2L))
  testthat::expect_identical(candidate_features$params[[1]], list(qty = 1))
  testthat::expect_identical(candidate_features$feature_params[[1]], list(fast_n = 2L))
  testthat::expect_identical(candidate_features$alias_map[[1]], c(signal = "sma_2"))
  testthat::expect_identical(out$provenance[[1]]$alias_map_hash, candidate_features$alias_map_hash[[1]])
  testthat::expect_match(out$provenance[[1]]$alias_map_json, "signal", fixed = TRUE)
})

testthat::test_that("rectangular strategy grids preserve row order and primitive types", {
  ledgr_test_claim("LCL-1809", block = "LTB-1809",
    rule = "contract-promotion-candidate-evidence", kind = "reference")
  frame <- data.frame(
    n = c(2L, 3L),
    threshold = c(0.1, 0.2),
    enabled = c(TRUE, FALSE),
    method = c("a", "b"),
    row.names = c("ignored-b", "ignored-a"),
    stringsAsFactors = FALSE
  )
  grid <- ledgr:::ledgr_executable_grid_normalize(frame)
  expected <- ledgr:::ledgr_executable_grid_normalize(
    ledgr_strategy_grid(
      n = c(2L, 3L),
      threshold = c(0.1, 0.2),
      enabled = c(TRUE, FALSE),
      method = c("a", "b"),
      .filter = (n == 2L & threshold == 0.1 & enabled & method == "a") |
        (n == 3L & threshold == 0.2 & !enabled & method == "b")
    )
  )

  testthat::expect_identical(grid$labels, expected$labels)
  testthat::expect_identical(grid$params, expected$params)
  testthat::expect_identical(grid$identity_params, expected$identity_params)
  testthat::expect_identical(
    vapply(grid$params, function(x) typeof(x$strategy_params$n), character(1)),
    c("integer", "integer")
  )
  testthat::expect_identical(
    lapply(grid$params, `[[`, "feature_params"),
    list(list(), list())
  )
})

testthat::test_that("rectangular strategy-grid boundaries fail before execution", {
  ledgr_test_claim("LCL-1810", block = "LTB-1810",
    rule = "contract-promotion-candidate-evidence", kind = "negative")
  normalize <- ledgr:::ledgr_executable_grid_normalize
  empty <- data.frame(x = integer())
  duplicate_zero <- data.frame(row.names = 1:2)
  duplicate_names <- structure(data.frame(1:2, 3:4), names = c("x", "x"))
  empty_name <- structure(data.frame(1:2), names = "")

  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_1",
    normalize(empty))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_2",
    normalize(duplicate_zero))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_3",
    normalize(duplicate_names))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_4",
    normalize(empty_name))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_5",
    normalize(data.frame(x = c(1L, 1L))))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_6",
    normalize(data.frame(x = c(1L, NA_integer_))))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_7",
    normalize(data.frame(x = c(TRUE, NA))))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_8",
    normalize(data.frame(x = c(1, NA_real_))))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_9",
    normalize(data.frame(x = c("a", NA_character_))))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_10",
    normalize(data.frame(x = c(1, Inf))))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_11",
    normalize(data.frame(x = c(1, -Inf))))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_12",
    normalize(data.frame(x = c(1, NaN))))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_13",
    normalize(data.frame(x = factor("a"))))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_14",
    normalize(data.frame(x = as.Date("2020-01-01"))))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_15",
    normalize(data.frame(x = as.POSIXct("2020-01-01", tz = "UTC"))))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_16",
    normalize(data.frame(x = I(list(1L)))))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_17",
    normalize(data.frame(x = 1 + 1i)))
  ledgr_test_expect_refusal("sweep-boundaries", "ltb-1810_18",
    normalize(data.frame(x = I(as.raw(1L)))))

  one_empty <- normalize(data.frame(row.names = 1L))
  testthat::expect_length(one_empty$params, 1L)
  testthat::expect_identical(one_empty$params[[1]]$strategy_params, list())
})

# Several durable runs or worker dispatch require review.
# ledgr-test-profile: review
testthat::test_that("rectangular strategy grids keep identity and namespaces", {
  ledgr_test_claim("LCL-0485", block = "LTB-0494",
    rule = "contract-promotion-candidate-evidence", kind = "reference",
    faults = c("drop_hold", "sizing_skip_recorded", "targets_wrong_refusal"))
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:4)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets[["AAA"]] <- params$n
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  invalid_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    function(ctx, params) {
      ctx$flat()
    },
    cost_model = ledgr_cost_zero()
  )
  invalid <- list(
    data.frame(x = integer()),
    data.frame(row.names = 1:2),
    structure(data.frame(1:2, 3:4), names = c("x", "x")),
    structure(data.frame(1:2), names = ""),
    data.frame(x = c(1L, 1L)),
    data.frame(x = c(1L, NA_integer_)),
    data.frame(x = c(TRUE, NA)),
    data.frame(x = c(1, NA_real_)),
    data.frame(x = c("a", NA_character_)),
    data.frame(x = c(1, Inf)),
    data.frame(x = c(1, -Inf)),
    data.frame(x = c(1, NaN)),
    data.frame(x = factor("a")),
    data.frame(x = as.Date("2020-01-01")),
    data.frame(x = as.POSIXct("2020-01-01", tz = "UTC")),
    data.frame(x = I(list(1L))),
    data.frame(x = 1 + 1i),
    data.frame(x = I(as.raw(1L)))
  )
  for (bad in invalid) {
    testthat::expect_error(ledgr_sweep(invalid_exp, bad), class = "ledgr_invalid_grid")
  }
  empty_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    function(ctx, params) ctx$flat(),
    cost_model = ledgr_cost_zero()
  )
  empty_candidate <- ledgr_sweep(empty_exp, data.frame(row.names = 1L))
  testthat::expect_identical(empty_candidate$status, "DONE")
  testthat::expect_identical(empty_candidate$params, list(list()))
  testthat::expect_error(
    ledgr:::ledgr_grid_candidate_feature_params(list(n = 2L)),
    class = "ledgr_invalid_executable_grid"
  )
  rectangular <- tidyr::crossing(
    n = c(1L, 2L), threshold = c(0.1, 0.2), enabled = TRUE, method = "a"
  )
  constructed <- ledgr_strategy_grid(
    n = c(1L, 2L), threshold = c(0.1, 0.2), enabled = TRUE, method = "a"
  )

  canonical_calls <- 0L
  original_canonical_json <- ledgr:::canonical_json
  normalized <- testthat::with_mocked_bindings(
    ledgr_executable_grid_normalize(rectangular),
    canonical_json = function(x, ...) {
      canonical_calls <<- canonical_calls + 1L
      original_canonical_json(x, ...)
    },
    .package = "ledgr"
  )
  testthat::expect_identical(canonical_calls, nrow(rectangular))
  testthat::expect_identical(
    vapply(normalized$params, function(x) x$strategy_params$n, integer(1)),
    c(1L, 1L, 2L, 2L)
  )
  testthat::expect_identical(
    vapply(normalized$params, function(x) x$strategy_params$threshold, double(1)),
    c(0.1, 0.2, 0.1, 0.2)
  )

  calls <- 0L
  original <- ledgr:::ledgr_strategy_grid_from_frame
  testthat::local_mocked_bindings(
    ledgr_strategy_grid_from_frame = function(x, arg = "param_grid") {
      calls <<- calls + 1L
      original(x, arg = arg)
    },
    .package = "ledgr"
  )
  from_frame <- ledgr_sweep(exp, rectangular, seed = 901L)
  from_constructor <- ledgr_sweep(exp, constructed, seed = 901L)
  testthat::expect_identical(calls, 1L)
  testthat::expect_identical(
    vapply(from_frame$params, function(x) x$n, integer(1)),
    c(1L, 1L, 2L, 2L)
  )
  testthat::expect_identical(
    vapply(from_constructor$params, function(x) x$n, integer(1)),
    c(1L, 2L, 1L, 2L)
  )
  testthat::expect_setequal(from_frame$candidate_id, from_constructor$candidate_id)
  constructor_match <- match(from_frame$candidate_id, from_constructor$candidate_id)
  testthat::expect_false(anyNA(constructor_match))
  aligned_constructor <- from_constructor[constructor_match, , drop = FALSE]
  testthat::expect_identical(from_frame$params, aligned_constructor$params)
  testthat::expect_identical(from_frame$feature_params, rep(list(list()), 4L))
  testthat::expect_identical(from_frame$execution_seed, aligned_constructor$execution_seed)
  testthat::expect_identical(from_frame$final_equity, aligned_constructor$final_equity)
  frame_rows <- ledgr:::ledgr_sweep_storage_candidate_rows(from_frame, sweep_id = "same")
  constructor_rows <- ledgr:::ledgr_sweep_storage_candidate_rows(from_constructor, sweep_id = "same")
  constructor_rows <- constructor_rows[
    match(frame_rows$candidate_id, constructor_rows$candidate_id),
    ,
    drop = FALSE
  ]
  persisted_payload <- setdiff(names(frame_rows), "candidate_row")
  testthat::expect_identical(
    frame_rows[persisted_payload],
    constructor_rows[persisted_payload]
  )
  testthat::expect_identical(frame_rows$candidate_row, seq_len(nrow(frame_rows)))
  testthat::expect_identical(constructor_rows$candidate_row, constructor_match)

  saved_id <- ledgr_sweep_save(from_frame, snapshot, sweep_id = "rectangular")
  reopened <- ledgr_sweep_open(snapshot, saved_id)
  testthat::expect_identical(reopened$params, from_frame$params)
  testthat::expect_identical(reopened$feature_params, from_frame$feature_params)
  testthat::expect_identical(reopened$execution_seed, from_frame$execution_seed)

  promoted_id <- from_frame$candidate_id[[1L]]
  live_run <- ledgr_promote(exp, ledgr_candidate(from_frame, promoted_id), run_id = "rect_live")
  reopened_run <- ledgr_promote(exp, ledgr_candidate(reopened, promoted_id), run_id = "rect_reopened")
  on.exit(close(live_run), add = TRUE)
  on.exit(close(reopened_run), add = TRUE)
  live_context <- ledgr_promotion_context(live_run)
  reopened_context <- ledgr_promotion_context(reopened_run)
  ignored <- c("run_id", "promoted_at_utc", "source_sweep")
  testthat::expect_identical(
    live_context[setdiff(names(live_context), ignored)],
    reopened_context[setdiff(names(reopened_context), ignored)]
  )

  fmap <- ledgr_feature_map(signal = ledgr_ind_sma(ledgr_param("n")))
  feature_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, features = fmap, cost_model = ledgr_cost_zero())
  strategy_only <- ledgr:::ledgr_executable_grid_normalize(data.frame(n = 2L))
  unresolved <- ledgr:::ledgr_resolve_feature_candidates(feature_exp, strategy_only)
  testthat::expect_identical(unresolved$candidate_features$feature_params, list(list()))
  testthat::expect_identical(unresolved$candidate_features$status, "failed")
  testthat::expect_identical(unresolved$candidate_features$error_class, "ledgr_param_missing")
  composed <- ledgr_grid_cross(
    features = ledgr_feature_grid(n = 2L),
    strategy = data.frame(n = 7L)
  )
  resolved <- ledgr:::ledgr_resolve_feature_candidates(feature_exp, composed, stop_on_error = TRUE)
  testthat::expect_identical(resolved$candidate_features$feature_params, list(list(n = 2L)))
  testthat::expect_identical(resolved$candidate_features$params, list(list(n = 7L)))
})

# Durable execution matrix belongs to the heavy protocol.
# ledgr-test-profile: heavy_protocol
testthat::test_that("sweep candidates match persistent run and promoted run artifacts", {
  ledgr_test_claim("LCL-1829", block = "LTB-1829",
    rule = "contract-promotion-candidate-evidence", kind = "invariant",
    faults = c("batch_fault", "control_simple_unrelated_error", "control_unrelated", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "simple_close_sign", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  bars <- ledgr_parity_bars()
  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    day <- substr(ctx$ts_utc, 1L, 10L)
    if (identical(day, "2020-01-01")) {
      targets["AAA"] <- params$aaa_qty
      targets["BBB"] <- params$bbb_qty
    } else if (identical(day, "2020-01-02")) {
      targets["AAA"] <- params$aaa_partial_qty
      targets["BBB"] <- params$bbb_qty
    } else if (identical(day, "2020-01-03") && isTRUE(params$close_day3)) {
      targets["AAA"] <- 0
      targets["BBB"] <- 0
    } else if (identical(day, "2020-01-04")) {
      targets["AAA"] <- params$last_bar_qty
    }
    targets
  }
  exp <- ledgr_experiment(
    snapshot = snapshot,
    strategy = strategy,
    opening = ledgr_opening(cash = 10000),
    cost_model = ledgr_cost_chain(ledgr_cost_spread_bps(5), ledgr_cost_fixed_fee(1)),
    universe = c("AAA", "BBB")
  )
  grid <- ledgr_grid_named(
    zero = list(strategy = list(aaa_qty = 0, aaa_partial_qty = 0, bbb_qty = 0, close_day3 = TRUE, last_bar_qty = 0)),
    partial = list(strategy = list(aaa_qty = 4, aaa_partial_qty = 2, bbb_qty = 2, close_day3 = TRUE, last_bar_qty = 3)),
    open_end = list(strategy = list(aaa_qty = 1, aaa_partial_qty = 1, bbb_qty = 0, close_day3 = FALSE, last_bar_qty = 1))
  )

  results <- ledgr_sweep(exp, grid, seed = 2026L)
  testthat::expect_identical(
    names(results),
    c(
      "candidate_id", "candidate_row", "status", "completion_json",
      "stop_reason", "affected_instrument_ids", "valuation_state",
      "frozen_instrument_sessions", "max_frozen_equity_weight",
      "frozen_at_end_value", "assumed_terminal_outcomes", "final_equity",
      "total_return", "annualized_return", "volatility", "sharpe_ratio",
      "max_drawdown", "n_trades", "win_rate", "avg_trade", "time_in_market",
      "execution_seed", "error_class", "error_msg", "params",
      "feature_params", "warnings", "diagnostics", "feature_fingerprints", "risk_chain_hash",
      "provenance", "t_engine", "t_results", "t_fills_extract"
    )
  )
  testthat::expect_true(all(results$status == "DONE"))

  partial_row <- results[results$candidate_id == "partial", , drop = FALSE]
  testthat::expect_true("final_pulse_no_execution" %in%
    partial_row$diagnostics[[1]]$reason_code)
  testthat::expect_length(results$warnings[[which(results$candidate_id == "zero")]], 0L)
  testthat::expect_false("final_pulse_no_execution" %in%
    results$diagnostics[[which(results$candidate_id == "zero")]]$reason_code)

  for (label in results$candidate_id) {
    candidate <- ledgr_candidate(results, label)
    promoted <- suppressWarnings(ledgr_promote(exp, candidate, run_id = paste0("parity-", label, "-promoted")))
    direct <- suppressWarnings(ledgr_run(
      exp,
      params = candidate$params,
      run_id = paste0("parity-", label, "-direct"),
      seed = candidate$execution_seed
    ))

    row <- results[results$candidate_id == label, , drop = FALSE]
    ledgr_expect_sweep_row_matches_run(row, promoted)
    ledgr_expect_run_artifacts_identical(promoted, direct)
    ledgr_expect_memory_reconstruction_matches_run(direct, bars, initial_cash = 10000, universe = c("AAA", "BBB"))

    testthat::expect_identical(ledgr_run_info(snapshot, paste0("parity-", label, "-promoted"))$status, "DONE")
    testthat::expect_identical(ledgr_run_info(snapshot, paste0("parity-", label, "-direct"))$status, "DONE")
    if (identical(label, "partial")) {
      testthat::expect_gt(nrow(ledgr_results(direct, "ledger")), 0L)
      testthat::expect_gt(nrow(ledgr_results(direct, "equity")), 0L)
      testthat::expect_equal(ledgr_parity_normalize_table(ledgr_results(promoted, "ledger")),
        ledgr_parity_normalize_table(ledgr_results(direct, "ledger")))
      testthat::expect_equal(ledgr_parity_normalize_table(ledgr_results(promoted, "equity")),
        ledgr_parity_normalize_table(ledgr_results(direct, "equity")))
      testthat::expect_true(is.na(ledgr_run_info(snapshot, direct$run_id)$error_msg))
    }
    close(promoted)
    close(direct)
  }

  zero_direct <- ledgr_run(exp, params = grid$params[[1]]$strategy_params, run_id = "parity-zero-check", seed = 1L)
  on.exit(close(zero_direct), add = TRUE)
  testthat::expect_identical(nrow(ledgr_results(zero_direct, "fills")), 0L)
  testthat::expect_identical(ledgr_compute_metrics(zero_direct)$n_trades, 0L)

  open_end_direct <- ledgr_run(exp, params = grid$params[[3]]$strategy_params, run_id = "parity-open-end-check", seed = 1L)
  on.exit(close(open_end_direct), add = TRUE)
  open_end_equity <- ledgr_parity_persistent_equity_detail(open_end_direct)
  testthat::expect_gt(abs(open_end_equity$unrealized_pnl[[nrow(open_end_equity)]]), 0)
  testthat::expect_identical(ledgr_compute_metrics(open_end_direct)$n_trades, 0L)

  local({
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  bars <- ledgr_parity_bars()
  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    day <- substr(ctx$ts_utc, 1L, 10L)
    if (identical(day, "2020-01-01")) {
      targets["AAA"] <- 3
    } else if (identical(day, "2020-01-02")) {
      targets["AAA"] <- 0
    }
    targets
  }
  context <- ledgr_metric_context(
    risk_free_rate = ledgr_risk_free_rate(0.04, label = "parity policy")
  )
  exp <- ledgr_experiment(
    snapshot = snapshot,
    strategy = strategy,
    opening = ledgr_opening(cash = 10000, positions = c(AAA = 5), cost_basis = c(AAA = 99)),
    cost_model = ledgr_cost_zero(),
    universe = c("AAA", "BBB"),
    metric_context = context
  )
  grid <- ledgr_grid_named(opening_partial = list(strategy = list()))

  results <- ledgr_sweep(exp, grid, seed = 90210L)
  testthat::expect_s3_class(results, "ledgr_sweep_results")
  testthat::expect_identical(attr(results, "metric_context_hash"), ledgr_metric_context_hash(context))
  testthat::expect_equal(ledgr_metric_context(results)$risk_free_rate$annual_rate, 0.04)
  testthat::expect_identical(results$status[[1]], "DONE")

  candidate <- ledgr_candidate(results, "opening_partial")
  promoted <- suppressWarnings(ledgr_promote(exp, candidate, run_id = "opening-parity-promoted"))
  direct <- suppressWarnings(ledgr_run(
    exp,
    params = candidate$params,
    run_id = "opening-parity-direct",
    seed = candidate$execution_seed
  ))
  on.exit(close(promoted), add = TRUE)
  on.exit(close(direct), add = TRUE)

  ledgr_expect_sweep_row_matches_run(results[1, , drop = FALSE], promoted)
  ledgr_expect_run_artifacts_identical(promoted, direct)
  ledgr_expect_memory_reconstruction_matches_run(direct, bars, initial_cash = 10000, universe = c("AAA", "BBB"))

  direct_equity <- ledgr_parity_persistent_equity_detail(direct)
  # Opening lot: 5 shares at cost 99. Day 1 closes 2 at 101; day 2 closes
  # 3 at 103, so realized = (101 - 99) * 2 + (103 - 99) * 3 = 16.
  testthat::expect_equal(direct_equity$realized_pnl[[nrow(direct_equity)]], 16, tolerance = ledgr_parity_accounting_tolerance())
  testthat::expect_equal(direct_equity$unrealized_pnl[[nrow(direct_equity)]], 0, tolerance = ledgr_parity_accounting_tolerance())
  testthat::expect_false(isTRUE(all.equal(
    results$sharpe_ratio[[1]],
    ledgr_compute_metrics(direct, risk_free_rate = 0)$sharpe_ratio,
    tolerance = 1e-12
  )))
  })

  local({
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snapshot <- ledgr_snapshot_from_df(ledgr_parity_bars(), db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    if (stats::runif(1) > params$threshold) {
      targets["AAA"] <- params$qty
    }
    targets
  }
  exp <- ledgr_experiment(
    snapshot = snapshot,
    strategy = strategy,
    opening = ledgr_opening(cash = 10000),
    universe = "AAA",
    cost_model = ledgr_cost_zero()
  )
  grid <- ledgr_grid_named(candidate = list(strategy = list(qty = 3, threshold = 0.35)))

  results <- ledgr_sweep(exp, grid, seed = 123L)
  candidate <- ledgr_candidate(results, "candidate")
  promoted <- suppressWarnings(ledgr_promote(exp, candidate, run_id = "seeded-promoted"))
  direct <- suppressWarnings(ledgr_run(
    exp,
    params = candidate$params,
    run_id = "seeded-direct",
    seed = candidate$execution_seed
  ))
  on.exit(close(promoted), add = TRUE)
  on.exit(close(direct), add = TRUE)

  ledgr_expect_sweep_row_matches_run(results[1, , drop = FALSE], promoted)
  ledgr_expect_run_artifacts_identical(promoted, direct)

  context <- ledgr_promotion_context(promoted)
  testthat::expect_identical(context$selected_candidate$candidate_id, "candidate")
  testthat::expect_identical(context$selected_candidate$execution_seed, candidate$execution_seed)
  testthat::expect_identical(context$source_sweep$sweep_id, attr(results, "sweep_id"))
  testthat::expect_identical(context$source_sweep$master_seed, 123L)
  testthat::expect_equal(context$candidate_summary[[1]]$final_equity, results$final_equity[[1]], tolerance = 0)
  })

  local({
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snapshot <- ledgr_snapshot_from_df(ledgr_parity_bars(), db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    if (!is.null(ctx$pulse_seed) && (ctx$pulse_seed %% params$modulus) == 0L) {
      targets["AAA"] <- params$qty
    }
    targets
  }
  exp <- ledgr_experiment(
    snapshot = snapshot,
    strategy = strategy,
    opening = ledgr_opening(cash = 10000),
    universe = "AAA",
    cost_model = ledgr_cost_zero()
  )
  grid <- ledgr_grid_named(candidate = list(strategy = list(qty = 3, modulus = 3L)))

  results <- ledgr_sweep(exp, grid, seed = 123L)
  candidate <- ledgr_candidate(results, "candidate")
  promoted <- suppressWarnings(ledgr_promote(exp, candidate, run_id = "pulse-seed-promoted"))
  direct <- suppressWarnings(ledgr_run(
    exp,
    params = candidate$params,
    run_id = "pulse-seed-direct",
    seed = candidate$execution_seed
  ))
  on.exit(close(promoted), add = TRUE)
  on.exit(close(direct), add = TRUE)

  ledgr_expect_sweep_row_matches_run(results[1, , drop = FALSE], promoted)
  ledgr_expect_run_artifacts_identical(promoted, direct)
  })
})

# Durable execution matrix belongs to the heavy protocol.
# ledgr-test-profile: heavy_protocol
testthat::test_that("feature-factory sweep parity covers candidate-varying feature sets and warmup", {
  ledgr_test_claim("LCL-1830", block = "LTB-1830",
    rule = "contract-promotion-candidate-evidence", kind = "invariant",
    faults = c("batch_fault", "control_unrelated", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "reused_lookup", "sizing_skip_recorded", "targets_wrong_refusal"))
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)
  snapshot <- ledgr_snapshot_from_df(ledgr_parity_bars(), db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  observed <- new.env(parent = emptyenv())
  features <- function(params) {
    list(ledgr_ind_sma(params$n))
  }
  strategy <- function(ctx, params) {
    feature_id <- paste0("sma_", params$n)
    value <- ctx[[feature_id]][["AAA"]]
    observed[[ctx$run_id]] <- c(observed[[ctx$run_id]] %||% numeric(), value)
    targets <- ctx$flat()
    if (!is.na(value) && ctx$close[["AAA"]] > value) {
      targets["AAA"] <- params$qty
    }
    targets
  }
  exp <- ledgr_experiment(
    snapshot = snapshot,
    strategy = strategy,
    features = features,
    opening = ledgr_opening(cash = 10000),
    universe = "AAA",
    cost_model = ledgr_cost_zero()
  )
  grid <- ledgr_grid_named(short = list(strategy = list(n = 2, qty = 1)), longer = list(strategy = list(n = 3, qty = 2)))

  results <- ledgr_sweep(exp, grid, seed = 77L)
  feature_hashes <- vapply(results$provenance, `[[`, character(1), "feature_set_hash")
  testthat::expect_false(identical(feature_hashes[[1]], feature_hashes[[2]]))
  testthat::expect_true(all(results$status == "DONE"))

  for (label in results$candidate_id) {
    candidate <- ledgr_candidate(results, label)
    promoted <- suppressWarnings(ledgr_promote(exp, candidate, run_id = paste0("factory-", label, "-promoted")))
    direct <- suppressWarnings(ledgr_run(
      exp,
      params = candidate$params,
      run_id = paste0("factory-", label, "-direct"),
      seed = candidate$execution_seed
    ))
    on.exit(close(promoted), add = TRUE)
    on.exit(close(direct), add = TRUE)

    ledgr_expect_sweep_row_matches_run(
      results[results$candidate_id == label, , drop = FALSE],
      promoted
    )
    ledgr_expect_run_artifacts_identical(promoted, direct)
    testthat::expect_equal(
      observed[[label]],
      observed[[paste0("factory-", label, "-direct")]],
      tolerance = 0
    )
    close(promoted)
    close(direct)
  }

  testthat::expect_true(is.na(observed$longer[[1]]))
  testthat::expect_true(is.na(observed$longer[[2]]))
  testthat::expect_true(is.finite(observed$longer[[3]]))
})

# Durable execution matrix belongs to the heavy protocol.
# ledgr-test-profile: heavy_protocol
testthat::test_that("ledgr_sweep_results has the declared column and metadata contract", {
  ledgr_test_claim("LCL-1854", block = "LTB-1854",
    rule = "contract-promotion-candidate-evidence", kind = "reference",
    faults = c("batch_fault", "control_unrelated", "cost_columns_short", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))

  unseeded <- ledgr_sweep(exp, grid)
  seeded <- ledgr_sweep(exp, grid, seed = 123L)

  testthat::expect_identical(
    names(seeded),
    c(
      "candidate_id", "candidate_row", "status", "completion_json",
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
  testthat::expect_type(unseeded$execution_seed, "integer")
  testthat::expect_true(all(is.na(unseeded$execution_seed)))
  testthat::expect_type(seeded$execution_seed, "integer")
  testthat::expect_true(all(!is.na(seeded$execution_seed)))
  testthat::expect_true(all(is.finite(seeded$t_engine)))
  testthat::expect_true(all(is.finite(seeded$t_results)))
  testthat::expect_equal(seeded$t_fills_extract, rep(0, 2L))

  versions <- vapply(seeded$provenance, `[[`, character(1), "provenance_version")
  testthat::expect_identical(versions, rep("ledgr_provenance_v2", 2L))
  testthat::expect_true(all(vapply(seeded$provenance, function(row) {
    all(c(
      "snapshot_hash", "strategy_hash", "feature_set_hash", "master_seed",
      "seed_contract", "evaluation_scope"
    ) %in% names(row))
  }, logical(1))))

  testthat::expect_match(attr(seeded, "sweep_id"), "^sweep_[0-9a-f]{16}$")
  testthat::expect_identical(attr(seeded, "master_seed"), 123L)
  testthat::expect_identical(attr(seeded, "seed_contract"), "ledgr_seed_v2")
  testthat::expect_identical(attr(seeded, "evaluation_scope"), "exploratory")
  testthat::expect_identical(attr(seeded, "snapshot_id"), snapshot$snapshot_id)
  testthat::expect_match(attr(seeded, "snapshot_hash"), "^[0-9a-f]{64}$")
  testthat::expect_identical(attr(seeded, "scoring_range")$start, "2020-01-01T00:00:00Z")
  testthat::expect_identical(attr(seeded, "scoring_range")$end, "2020-01-06T00:00:00Z")
  testthat::expect_identical(attr(seeded, "universe"), "AAA")
  testthat::expect_match(attr(seeded, "strategy_hash"), "^[0-9a-f]{64}$")
  testthat::expect_identical(attr(seeded, "strategy_source_capture_method"), "deparse_function")
  testthat::expect_s3_class(attr(seeded, "strategy_preflight"), "ledgr_strategy_preflight")
  testthat::expect_type(attr(seeded, "feature_union"), "character")
  testthat::expect_match(attr(seeded, "feature_union_hash"), "^[0-9a-f]{64}$")
  testthat::expect_identical(
    attr(seeded, "feature_union_hash"),
    ledgr:::ledgr_feature_set_hash(attr(seeded, "feature_union"))
  )
  testthat::expect_s3_class(attr(seeded, "candidate_features"), "tbl_df")
  testthat::expect_true(is.list(attr(seeded, "execution_assumptions")))

  for (row in seeded$provenance) {
    testthat::expect_identical(row$snapshot_hash, attr(seeded, "snapshot_hash"))
    testthat::expect_identical(row$strategy_hash, attr(seeded, "strategy_hash"))
    testthat::expect_match(row$feature_set_hash, "^[0-9a-f]{64}$")
    testthat::expect_identical(row$master_seed, 123L)
    testthat::expect_identical(row$seed_contract, "ledgr_seed_v2")
    testthat::expect_identical(row$evaluation_scope, "exploratory")
  }
})

# Several durable runs or worker dispatch require review.
# ledgr-test-profile: review
testthat::test_that("sweep, reopened and review output preserves parameter namespaces and shows a curated view", {
  ledgr_test_claim("LCL-1855", block = "LTB-1855",
    rule = "contract-promotion-candidate-evidence", kind = "reference",
    faults = c("sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) ctx$flat()
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(candidate = list(strategy = list()))
  out <- ledgr_sweep(exp, grid, seed = 123L)

  printed <- utils::capture.output(print(out))
  testthat::expect_true(any(grepl("ledgr sweep", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("execution_seed", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("current table order", printed, fixed = TRUE)))
  testthat::expect_false(any(grepl("parameter-grid order", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("Hidden columns", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("win_rate", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("params", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("warnings", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("feature_fingerprints", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("provenance", printed, fixed = TRUE)))

  degraded <- out[c("candidate_id", "status")]
  degraded_print <- utils::capture.output(print(degraded))
  testthat::expect_true(any(grepl("candidate_id", degraded_print, fixed = TRUE)))
  testthat::expect_true(any(grepl("status", degraded_print, fixed = TRUE)))

  local({
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) ctx$flat()
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))
  out <- ledgr_sweep(exp, grid, seed = 123L)
  reordered <- out[c(2L, 1L), ]

  printed <- utils::capture.output(print(reordered))
  testthat::expect_true(any(grepl("current table order", printed, fixed = TRUE)))
  testthat::expect_false(any(grepl("parameter-grid order", printed, fixed = TRUE)))
  })

  local({
  bars <- ledgr_test_make_bars("AAA", as.Date("2020-01-01") + 0:3)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$flat()
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(
    empty = list(),
    strategy_only = list(strategy = list(qty = 1L)),
    feature_only = list(feature = list(n = 2L)),
    composed = list(feature = list(n = 3L), strategy = list(qty = 2L))
  )
  sweep <- ledgr_sweep(exp, grid, seed = 71L)
  sweep$status <- c("DONE", "INCOMPLETE", "FAILED", "DONE")
  before <- serialize(sweep, NULL, version = 3L)
  expect_namespace_rows <- function(text) {
    testthat::expect_true(any(grepl(
      '"{\\"qty\\":1}"   "{}"           strategy_only',
      text,
      fixed = TRUE
    )))
    testthat::expect_true(any(grepl(
      '"{}"            "{\\"n\\":2}"    feature_only',
      text,
      fixed = TRUE
    )))
    testthat::expect_true(any(grepl(
      '"{\\"qty\\":2}"   "{\\"n\\":3}"    composed',
      text,
      fixed = TRUE
    )))
  }
  for (width in c(60L, 140L)) {
    printed <- utils::capture.output(print(sweep, width = width))
    testthat::expect_true(any(grepl("strategy_params", printed, fixed = TRUE)))
    testthat::expect_true(any(grepl("feature_params", printed, fixed = TRUE)))
    header <- printed[grepl("candidate_id", printed, fixed = TRUE)][[1L]]
    testthat::expect_lt(regexpr("strategy_params", header, fixed = TRUE)[[1L]], regexpr("candidate_id", header, fixed = TRUE)[[1L]])
    expect_namespace_rows(printed)
  }
  testthat::expect_identical(serialize(sweep, NULL, version = 3L), before)

  sweep_id <- ledgr_sweep_save(sweep, snapshot, sweep_id = "print_namespaces")
  reopened <- ledgr_sweep_open(snapshot, sweep_id)
  testthat::expect_identical(reopened$status, sweep$status)
  for (width in c(60L, 140L)) {
    reopened_text <- utils::capture.output(print(reopened, width = width))
    expect_namespace_rows(reopened_text)
    for (source in list(sweep, reopened)) {
      candidate_text <- utils::capture.output(print(ledgr_candidate(source, 4L), width = width))
      testthat::expect_lt(
        which(grepl("Strategy params", candidate_text, fixed = TRUE))[[1L]],
        which(grepl("Candidate ID", candidate_text, fixed = TRUE))[[1L]]
      )
      testthat::expect_true(any(grepl("Strategy params:  {\"qty\":2}", candidate_text, fixed = TRUE)))
      testthat::expect_true(any(grepl("Feature params:   {\"n\":3}", candidate_text, fixed = TRUE)))
    }
  }
  review <- ledgr_sweep_review(sweep, rank_by = desc(total_return), n = 4L)
  reopened_review <- ledgr_sweep_review(reopened, rank_by = desc(total_return), n = 4L)
  for (name in names(review$top)) {
    testthat::expect_identical(reopened_review$top[[name]], review$top[[name]])
  }
  for (name in names(review$issues)) {
    testthat::expect_identical(reopened_review$issues[[name]], review$issues[[name]])
  }
  for (width in c(60L, 140L)) {
    review_text <- utils::capture.output(print(review, width = width))
    testthat::expect_true(any(grepl("strategy_params", review_text, fixed = TRUE)))
    testthat::expect_true(any(grepl("feature_params", review_text, fixed = TRUE)))
    expect_namespace_rows(review_text)
  }

  long <- ledgr_grid_named(long = list(strategy = list(
    description = paste(rep("long-value", 20L), collapse = "-")
  )))
  long_sweep <- ledgr_sweep(exp, long)
  testthat::expect_true(any(grepl(
    "ledgr_candidate()", utils::capture.output(print(long_sweep, width = 140L)),
    fixed = TRUE
  )))
  })

  local({
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) ctx$flat()
  attr(strategy, "name") <- "named_strategy"
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(candidate = list(strategy = list()))
  candidate <- ledgr_candidate(ledgr_sweep(exp, grid, seed = 123L), "candidate")

  printed <- utils::capture.output(print(candidate))
  testthat::expect_true(any(grepl("named_strategy", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("Execution seed:", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("Feature-set hash:", printed, fixed = TRUE)))
  })
})

# Durable execution matrix belongs to the heavy protocol.
# ledgr-test-profile: heavy_protocol
testthat::test_that("derived execution seeds are stable across sweep invocations", {
  ledgr_test_claim("LCL-1859", block = "LTB-1859",
    rule = "contract-strategy-reproducibility", kind = "invariant")
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_test_bars())
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))

  one <- ledgr_sweep(exp, grid, seed = 123L)
  two <- ledgr_sweep(exp, grid, seed = 123L)

  testthat::expect_identical(one$execution_seed, two$execution_seed)
  testthat::expect_false(identical(one$execution_seed[[1]], one$execution_seed[[2]]))
  testthat::expect_identical(attr(one, "master_seed"), 123L)
  testthat::expect_false(identical(attr(one, "sweep_id"), attr(two, "sweep_id")))

  local({
    set.seed(1)
    first <- ledgr:::ledgr_derive_seed(2026L, list(run_id = "grid_abc", params = list(n = 20L)))
    stats::runif(10)
    second <- ledgr:::ledgr_derive_seed(2026L, list(params = list(n = 20L), run_id = "grid_abc"))

    testthat::expect_identical(first, second)
    testthat::expect_type(first, "integer")
    testthat::expect_true(first >= 1L)
    testthat::expect_true(first <= 2147483647L)
    testthat::expect_identical(first, 350931654L)
  })

  local({
    set.seed(1)
    first <- ledgr:::ledgr_pulse_seeds(350931654L, 3L)
    stats::runif(10)
    second <- ledgr:::ledgr_pulse_seeds(350931654L, 3L)
    adjacent <- ledgr:::ledgr_pulse_seeds(350931654L, 4L)

    testthat::expect_identical(first, second)
    testthat::expect_false(identical(first, adjacent))
    testthat::expect_type(first, "integer")
    testthat::expect_true(first >= 1L)
    testthat::expect_true(first <= 2147483647L)
    testthat::expect_null(ledgr:::ledgr_pulse_seeds(NULL, 1L))
    testthat::expect_error(
      ledgr:::ledgr_pulse_seeds(350931654L, 0L),
      class = "ledgr_invalid_args"
    )
  })
})
