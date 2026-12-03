# Refusal inputs from the independent sweep boundary witnesses.

ledgr_sweep_filter_fixture <- function ()
{
    candidate_ids <- c("c11", "c12", "c21", "c22")
    candidate_rows <- seq_along(candidate_ids)
    params <- list(list(x = 1L, y = 1L), list(x = 1L, y = 2L), list(x = 2L, y = 1L), list(x = 2L, y = 2L))
    sweep <- tibble::tibble(candidate_id = candidate_ids, candidate_row = candidate_rows, status = "DONE",
        max_drawdown = c(-0.1, -0.3, -0.12, -0.08), n_trades = 4L, sharpe_ratio = c(100, 99, 99, 98),
        params = params, feature_params = rep(list(list()), 4L))
    class(sweep) <- c("ledgr_sweep_results", class(sweep))
    returns <- cbind(c11 = c(0.01, 0.012, 0.009, 0.011, 0.01, 0.013, 0.008, 0.012), c12 = c(-0.01, -0.008,
        -0.011, -0.009, -0.012, -0.007, -0.013, -0.009), c21 = c(0.006, 0.009, 0.005, 0.008, 0.007, 0.01,
        0.004, 0.009), c22 = c(0.004, 0.007, 0.003, 0.006, 0.005, 0.008, 0.002, 0.007))
    timestamps <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:8
    return_rows <- lapply(seq_along(candidate_ids), function(i) {
        equity <- c(100, 100 * cumprod(1 + returns[, i]))
        tibble::tibble(sweep_id = "sweep_filter_fixture", candidate_id = candidate_ids[[i]], ts_utc = timestamps,
            equity = equity, period_return = c(NA_real_, returns[, i]))
    })
    trade_rows <- lapply(seq_along(candidate_ids), function(i) {
        pnl <- if (identical(candidate_ids[[i]], "c12"))
            c(10, 1, 1, 1)
        else rep(1, 4)
        outcomes <- if (identical(candidate_ids[[i]], "c12")) {
            rep("WIN", 4)
        }
        else {
            rep(c("WIN", "LOSS"), 2)
        }
        tibble::tibble(sweep_id = "sweep_filter_fixture", candidate_id = candidate_ids[[i]], candidate_row = candidate_rows[[i]],
            trade_seq = 1:4, close_ts_utc = timestamps[c(2, 4, 6, 8)], realized_pnl = pnl, win_loss = outcomes)
    })
    attr(sweep, "sweep_id") <- "sweep_filter_fixture"
    attr(sweep, "snapshot_hash") <- paste(rep("1", 64L), collapse = "")
    attr(sweep, "metric_context_hash") <- paste(rep("2", 64L), collapse = "")
    attr(sweep, "cost_model_hash") <- paste(rep("3", 64L), collapse = "")
    attr(sweep, "risk_chain_hash") <- paste(rep("4", 64L), collapse = "")
    attr(sweep, "scoring_range") <- list(start = timestamps[[1L]], end = timestamps[[9L]])
    attr(sweep, "sweep_retention") <- ledgr_sweep_retention(returns = "completed", trades = "closed")
    attr(sweep, "sweep_returns") <- do.call(rbind, return_rows)
    attr(sweep, "sweep_trades") <- do.call(rbind, trade_rows)
    sweep
}

ledgr_sweep_retention_test_bars <- function (n_pulses = 6L)
{
    offsets <- seq_len(n_pulses) - 1L
    data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * offsets, instrument_id = "AAA",
        open = 100 + offsets, high = 101 + offsets, low = 99 + offsets, close = 100 + offsets, volume = 1000,
        stringsAsFactors = FALSE)
}

ledgr_wfo_candidate_failure_strategy <- function (ctx, params)
{
    if (isTRUE(params$fail)) {
        rlang::abort("candidate failed", class = "ledgr_test_candidate_failure")
    }
    target <- ctx$flat()
    if (ctx$close[["AAA"]] >= params$threshold) {
        target["AAA"] <- params$qty
    }
    target
}

ledgr_wfo_exp <- function (opening = ledgr_opening(cash = 10000), strategy = ledgr_wfo_strategy, cost_model = ledgr_cost_zero(),
    risk_chain = ledgr_risk_none(), n_days = 12L)
{
    snapshot <- ledgr_snapshot_from_df(ledgr_wfo_bars(n_days))
    exp <- ledgr_experiment(snapshot, strategy, opening = opening, cost_model = cost_model, risk_chain = risk_chain)
    list(snapshot = snapshot, exp = exp)
}

ledgr_wfo_bars <- function (n_days = 12L)
{
    dates <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (seq_len(n_days) - 1L)
    data.frame(ts_utc = dates, instrument_id = "AAA", open = 100 + seq_along(dates), high = 101 + seq_along(dates),
        low = 99 + seq_along(dates), close = 100 + seq_along(dates), volume = 1000, stringsAsFactors = FALSE)
}

cases <- list(
  "ltb-1801_1" = function ()
{
    ledgr_business_objective()
},
  "ltb-1801_2" = function ()
{
    ledgr_business_objective(function(x) TRUE)
},
  "ltb-1801_3" = function ()
{
    ledgr_business_objective(list(criterion_id = "max_drawdown"))
},
  "ltb-1801_4" = function ()
{
    ledgr_business_objective(ledgr_objective_max_drawdown(0.2), ledgr_objective_max_drawdown(0.3))
},
  "ltb-1801_5" = function ()
{
    ledgr:::ledgr_objective_criterion_new("max_drawdown", "summary.max_drawdown", list(max_drawdown = new.env(parent = emptyenv())))
},
  "ltb-1801_6" = function ()
{
    ledgr:::ledgr_objective_criterion_new("third_party", "custom", list())
},
  "ltb-1801_7" = function ()
{
    criterion <- ledgr_objective_max_drawdown(0.2)
    criterion$criterion_hash <- paste(rep("0", 64L), collapse = "")
    ledgr_business_objective(criterion)
},
  "ltb-1801_8" = function ()
{
    objective <- ledgr_business_objective(ledgr_objective_min_trades(2))
    objective$business_objective_hash <- paste(rep("0", 64L), collapse = "")
    print(objective)
},
  "ltb-1801_9_1" = function ()
{
    ledgr_objective_even_trades(0)
},
  "ltb-1801_9_2" = function ()
{
    ledgr_objective_even_profit(1.1)
},
  "ltb-1801_9_3" = function ()
{
    ledgr_objective_max_drawdown(-0.1)
},
  "ltb-1801_9_4" = function ()
{
    ledgr_objective_stable_runs(0)
},
  "ltb-1801_9_5" = function ()
{
    ledgr_objective_min_trades(-1)
},
  "ltb-1801_9_6" = function ()
{
    ledgr_objective_positive_trajectory(Inf)
},
  "ltb-1801_9_7" = function ()
{
    ledgr_objective_stable_region(parameter_columns = c("x", "x"))
},
  "ltb-1803_1" = function ()
{
    threshold <- 10L
    ledgr_feature_grid(fast_n = c(5L, 20L), .filter = fast_n > threshold)
},
  "ltb-1803_2" = function ()
{
    ledgr_feature_grid(fast_n = c(5L, 20L), .filter = ledgr_param("x"))
},
  "ltb-1803_3" = function ()
{
    ledgr_feature_grid(fast_n = c(5L, 20L), .filter = c(TRUE, NA))
},
  "ltb-1803_4" = function ()
{
    ledgr_feature_grid()
},
  "ltb-1803_5" = function ()
{
    ledgr_feature_grid(n = list(1L, 2L))
},
  "ltb-1803_6" = function ()
{
    ledgr_strategy_grid(n = c(1L, 1L))
},
  "ltb-1810_1" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    empty <- data.frame(x = integer())
    normalize(empty)
},
  "ltb-1810_2" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    duplicate_zero <- data.frame(row.names = 1:2)
    normalize(duplicate_zero)
},
  "ltb-1810_3" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    duplicate_names <- structure(data.frame(1:2, 3:4), names = c("x", "x"))
    normalize(duplicate_names)
},
  "ltb-1810_4" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    empty_name <- structure(data.frame(1:2), names = "")
    normalize(empty_name)
},
  "ltb-1810_5" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    normalize(data.frame(x = c(1L, 1L)))
},
  "ltb-1810_6" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    normalize(data.frame(x = c(1L, NA_integer_)))
},
  "ltb-1810_7" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    normalize(data.frame(x = c(TRUE, NA)))
},
  "ltb-1810_8" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    normalize(data.frame(x = c(1, NA_real_)))
},
  "ltb-1810_9" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    normalize(data.frame(x = c("a", NA_character_)))
},
  "ltb-1810_10" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    normalize(data.frame(x = c(1, Inf)))
},
  "ltb-1810_11" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    normalize(data.frame(x = c(1, -Inf)))
},
  "ltb-1810_12" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    normalize(data.frame(x = c(1, NaN)))
},
  "ltb-1810_13" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    normalize(data.frame(x = factor("a")))
},
  "ltb-1810_14" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    normalize(data.frame(x = as.Date("2020-01-01")))
},
  "ltb-1810_15" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    normalize(data.frame(x = as.POSIXct("2020-01-01", tz = "UTC")))
},
  "ltb-1810_16" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    normalize(data.frame(x = I(list(1L))))
},
  "ltb-1810_17" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    normalize(data.frame(x = 1 + (0+1i)))
},
  "ltb-1810_18" = function ()
{
    normalize <- ledgr:::ledgr_executable_grid_normalize
    normalize(data.frame(x = I(as.raw(1L))))
},
  "ltb-1822_1" = function ()
{
    sweep <- ledgr_sweep_filter_fixture()
    no_returns <- sweep
    attr(no_returns, "sweep_retention") <- ledgr_sweep_retention(trades = "closed")
    attr(no_returns, "sweep_returns") <- NULL
    ledgr_sweep_filter(no_returns, ledgr_business_objective(ledgr_objective_positive_trajectory()))
},
  "ltb-1822_2" = function ()
{
    sweep <- ledgr_sweep_filter_fixture()
    no_trades <- sweep
    attr(no_trades, "sweep_retention") <- ledgr_sweep_retention("completed")
    attr(no_trades, "sweep_trades") <- NULL
    ledgr_sweep_filter(no_trades, ledgr_business_objective(ledgr_objective_even_profit()))
},
  "ltb-1822_3" = function ()
{
    sweep <- ledgr_sweep_filter_fixture()
    panel <- ledgr_sweep_returns_panel(sweep)
    changed <- ledgr_return_panel(panel$matrix + 1e-04, ts = panel$ts_utc)
    diagnostic <- ledgr_dsr(changed, effective_trials = 2)
    objective <- ledgr_business_objective(ledgr_objective_diagnostic_threshold(diagnostic, "dsr_probability",
        0.5))
    ledgr_sweep_filter(sweep, objective)
},
  "ltb-1822_4" = function ()
{
    sweep <- ledgr_sweep_filter_fixture()
    no_varying_axis <- sweep
    no_varying_axis$params <- rep(list(list(x = 1L, y = 1L)), nrow(no_varying_axis))
    stable_region <- ledgr_business_objective(ledgr_objective_stable_region(min_neighbors = 1, metric = "sharpe_ratio"))
    ledgr_sweep_filter(no_varying_axis, stable_region)
},
  "ltb-1823_1" = function ()
{
    result <- ledgr_sweep_filter(ledgr_sweep_filter_fixture(), ledgr_business_objective(ledgr_objective_max_drawdown(0.2)))
    ledgr_candidate(result)
},
  "ltb-1823_2" = function ()
{
    result <- ledgr_sweep_filter(ledgr_sweep_filter_fixture(), ledgr_business_objective(ledgr_objective_max_drawdown(0.2)))
    ledgr_promote(NULL, result, run_id = "forbidden")
},
  "ltb-1823_3" = function ()
{
    result <- ledgr_sweep_filter(ledgr_sweep_filter_fixture(), ledgr_business_objective(ledgr_objective_max_drawdown(0.2)))
    ledgr:::ledgr_selection_rule_select(ledgr_rule_argmax("sharpe_ratio"), result)
},
  "ltb-1843_1" = function ()
{
    returns <- matrix(c(0.01, 0.02, 0.03, 0.04), ncol = 2)
    ledgr_return_panel(returns)
},
  "ltb-1843_2" = function ()
{
    returns <- matrix(c(0.01, 0.02, 0.03, 0.04), ncol = 2)
    colnames(returns) <- c("a", "a")
    ledgr_return_panel(returns)
},
  "ltb-1843_3" = function ()
{
    returns <- matrix(c(0.01, 0.02, 0.03, 0.04), ncol = 2)
    colnames(returns) <- c("a", "a")
    colnames(returns) <- c("a", "b")
    ledgr_return_panel(returns, ts = c("x", "y"))
},
  "ltb-1843_4" = function ()
{
    ledgr_return_panel(data.frame(candidate_id = "a", period_return = 0.01, extra = 1))
},
  "ltb-1843_5" = function ()
{
    ledgr_return_panel(data.frame(candidate_id = c("a", "a"), period_return = c(0.01, 0.02), period_label = "p1"))
},
  "ltb-1843_6" = function ()
{
    ledgr_return_panel(data.frame(candidate_id = "a", x = 1))
},
  "ltb-1843_7" = function ()
{
    returns <- matrix(c(0.01, 0.02, 0.03, 0.04), ncol = 2)
    colnames(returns) <- c("a", "a")
    colnames(returns) <- c("a", "b")
    ledgr_pbo(returns, S = 4L)
},
  "ltb-1843_8" = function ()
{
    returns <- matrix(c(0.01, 0.02, 0.03, 0.04), ncol = 2)
    colnames(returns) <- c("a", "a")
    colnames(returns) <- c("a", "b")
    panel <- ledgr_return_panel(returns)
    panel$panel_hash <- paste(rep("0", 64), collapse = "")
    ledgr_pbo(panel, S = 4L)
},
  "ltb-1845_1" = function ()
{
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
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, cost_model = ledgr_cost_zero())
    grid <- ledgr_grid_named(good = list(strategy = list(qty = 1, fail = FALSE)), bad = list(strategy = list(qty = 1,
        fail = TRUE)))
    unretained <- ledgr_sweep(exp, grid, seed = 123L)
    ledgr_sweep_returns(unretained)
},
  "ltb-1845_2" = function ()
{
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
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, cost_model = ledgr_cost_zero())
    grid <- ledgr_grid_named(good = list(strategy = list(qty = 1, fail = FALSE)), bad = list(strategy = list(qty = 1,
        fail = TRUE)))
    unretained <- ledgr_sweep(exp, grid, seed = 123L)
    ledgr_sweep_returns_panel(unretained)
},
  "ltb-1845_3" = function ()
{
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
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, cost_model = ledgr_cost_zero())
    grid <- ledgr_grid_named(good = list(strategy = list(qty = 1, fail = FALSE)), bad = list(strategy = list(qty = 1,
        fail = TRUE)))
    retained <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("completed"))
    ledgr_sweep_returns(retained, candidates = "missing")
},
  "ltb-1845_4" = function ()
{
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
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, cost_model = ledgr_cost_zero())
    grid <- ledgr_grid_named(good = list(strategy = list(qty = 1, fail = FALSE)), bad = list(strategy = list(qty = 1,
        fail = TRUE)))
    retained <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("completed"))
    ledgr_sweep_returns(retained, candidates = "bad")
},
  "ltb-1845_5" = function ()
{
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
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, cost_model = ledgr_cost_zero())
    grid <- ledgr_grid_named(good = list(strategy = list(qty = 1, fail = FALSE)), bad = list(strategy = list(qty = 1,
        fail = TRUE)))
    unretained <- ledgr_sweep(exp, grid, seed = 123L)
    ledgr_sweep_trades(unretained)
},
  "ltb-1845_6" = function ()
{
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
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, cost_model = ledgr_cost_zero())
    grid <- ledgr_grid_named(good = list(strategy = list(qty = 1, fail = FALSE)), bad = list(strategy = list(qty = 1,
        fail = TRUE)))
    retained_trades <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention(trades = "closed"))
    ledgr_sweep_trades(retained_trades, candidates = "missing")
},
  "ltb-1845_7" = function ()
{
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
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, cost_model = ledgr_cost_zero())
    grid <- ledgr_grid_named(good = list(strategy = list(qty = 1, fail = FALSE)), bad = list(strategy = list(qty = 1,
        fail = TRUE)))
    retained_trades <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention(trades = "closed"))
    ledgr_sweep_trades(retained_trades, candidates = "bad")
},
  "ltb-1873_1" = function ()
{
    fx <- ledgr_wfo_exp(strategy = ledgr_wfo_candidate_failure_strategy)
    on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)
    ledgr_walk_forward(fx$exp, grid = ledgr_grid_named(broken = list(strategy = list(qty = 1, threshold = 101,
        fail = TRUE))), folds = ledgr:::ledgr_fold_list(list(ledgr_fold("2020-01-01", "2020-01-04", "2020-01-05",
        "2020-01-07", fold_seq = 1L)), constructor = list(type_id = "explicit")), selection_rule = ledgr_rule_argmax("sharpe_ratio"),
        seed = 606L, no_selection = "fail")
},
  "ltb_1846_ragged" = function ()
{
    snapshot <- ledgr_snapshot_from_df(ledgr_sweep_retention_test_bars())
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    strategy <- function(ctx, params) {
        targets <- ctx$flat()
        targets["AAA"] <- params$qty
        targets
    }
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, cost_model = ledgr_cost_zero())
    grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))
    out <- ledgr_sweep(exp, grid, seed = 123L, retain = ledgr_sweep_retention("completed"))
    ragged <- out
    retained <- attr(ragged, "sweep_returns", exact = TRUE)
    last_b <- max(retained$ts_utc[retained$candidate_id == "b"])
    retained <- retained[!(retained$candidate_id == "b" & retained$ts_utc == last_b), , drop = FALSE]
    attr(ragged, "sweep_returns") <- retained
    ledgr_sweep_returns_panel(ragged, candidates = c("a", "b"))
}
)


ledgr_sweep_persistence_api_bars <- function(offset = 0) {
  data.frame(
    instrument_id = rep("AAA", 6L),
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:5,
    open = c(100, 101, 102, 103, 104, 105) + offset,
    high = c(101, 102, 103, 104, 105, 106) + offset,
    low = c(99, 100, 101, 102, 103, 104) + offset,
    close = c(100, 102, 101, 104, 103, 106) + offset,
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

ledgr_sweep_persistence_api_sweep <- function(snapshot) {
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))
  ledgr_sweep(
    exp,
    grid,
    seed = 123L,
    retain = ledgr_sweep_retention("completed")
  )
}

ledgr_sweep_roundtrip_bars <- function() {
  data.frame(
    instrument_id = rep("AAA", 5L),
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:4,
    open = 100:104,
    high = 101:105,
    low = 99:103,
    close = c(100, 102, 101, 104, 103),
    volume = 1000,
    stringsAsFactors = FALSE
  )
}

ledgr_sweep_roundtrip_experiment <- function(snapshot, risk_chain = ledgr_risk_none()) {
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["AAA"] <- params$qty
    targets
  }
  ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    strategy,
    risk_chain = risk_chain,
    cost_model = ledgr_cost_zero()
  )
}

ledgr_sweep_roundtrip_sweep <- function(exp) {
  grid <- ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))
  ledgr_sweep(
    exp,
    grid,
    seed = 123L,
    retain = ledgr_sweep_retention("completed")
  )
}

ledgr_sweep_roundtrip_json <- function(x) {
  vapply(x, function(value) as.character(canonical_json(value)), character(1))
}


sweep_boundary_save <- function(call) {
  snapshot <- ledgr_snapshot_from_df(ledgr_sweep_persistence_api_bars(),
    db_path = tempfile(fileext = ".duckdb"), snapshot_id = "validation_snapshot")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  sweep <- ledgr_sweep_persistence_api_sweep(snapshot)
  eval(substitute(call))
}
cases[["ltb_1832_bad_1"]] <- function() sweep_boundary_save(ledgr_sweep_save(sweep, snapshot, sweep_id = NA_character_))
cases[["ltb_1832_bad_2"]] <- function() sweep_boundary_save(ledgr_sweep_save(sweep, snapshot, sweep_id = ""))
cases[["ltb_1832_bad_3"]] <- function() sweep_boundary_save(ledgr_sweep_save(sweep, snapshot, sweep_id = "   "))
cases[["ltb_1832_bad_4"]] <- function() sweep_boundary_save(ledgr_sweep_save(sweep, snapshot, sweep_id = c("a", "b")))
cases[["ltb_1832_bad_5"]] <- function() sweep_boundary_save(ledgr_sweep_save(sweep, snapshot, sweep_id = paste(rep("x", 257L), collapse = "")))
cases[["ltb_1832_bad_6"]] <- function() sweep_boundary_save(ledgr_sweep_save(sweep, snapshot, sweep_id = paste0("bad", intToUtf8(233L))))
cases$ltb_1832_note <- function() sweep_boundary_save(
  ledgr_sweep_save(sweep, snapshot, sweep_id = "bad-note", note = c("a", "b")))
cases$ltb_1832_duplicate <- function() sweep_boundary_save({
  ledgr_sweep_save(sweep, snapshot, sweep_id = "dup")
  ledgr_sweep_save(sweep, snapshot, sweep_id = "dup")
})
cases$ltb_1832_missing <- function() sweep_boundary_save(ledgr_sweep_open(snapshot, "missing"))
cases$ltb_1836_risk <- function() {
  snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_roundtrip_bars(),
    db_path = tempfile(fileext = ".duckdb"),
    snapshot_id = "schema2_provenance_drift_snapshot"
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_sweep_roundtrip_experiment(snapshot)
  sweep <- ledgr_sweep_roundtrip_sweep(exp)
  ledgr_sweep_save(sweep, snapshot, sweep_id = "schema2_provenance_drift")

  con <- ledgr:::get_connection(snapshot)
  stored <- DBI::dbGetQuery(
    con,
    "
    SELECT provenance_json
    FROM sweep_candidates
    WHERE sweep_id = 'schema2_provenance_drift'
      AND candidate_row = 1
    "
  )
  provenance <- ledgr:::ledgr_json_read_nested(stored$provenance_json[[1]])
  provenance$risk_chain_hash <- ledgr:::ledgr_risk_chain_hash(ledgr_risk_long_only())
  DBI::dbExecute(
    con,
    "
    UPDATE sweep_candidates
    SET provenance_json = ?
    WHERE sweep_id = 'schema2_provenance_drift'
      AND candidate_row = 1
    ",
    params = list(as.character(ledgr:::canonical_json(provenance)))
  )


  ledgr_sweep_open(snapshot, "schema2_provenance_drift")
}

ledgr_wfo_test_failure_strategy <- function(ctx, params) {
  if (as.POSIXct(ctx$ts_utc, tz = "UTC") >= as.POSIXct("2020-01-05", tz = "UTC")) {
    rlang::abort("selected test run failed", class = "ledgr_test_run_failure")
  }
  target <- ctx$flat()
  if (ctx$close[["AAA"]] >= params$threshold) {
    target["AAA"] <- params$qty
  }
  target
}
cases$ltb_1874_failure <- function() {
  fx <- ledgr_wfo_exp(strategy = ledgr_wfo_test_failure_strategy)
  on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)


    ledgr_walk_forward(
      fx$exp,
      grid = ledgr_grid_named(trade = list(strategy = list(qty = 1, threshold = 101))),
      folds = ledgr:::ledgr_fold_list(
        list(ledgr_fold("2020-01-01", "2020-01-04", "2020-01-05", "2020-01-07", fold_seq = 1L)),
        constructor = list(type_id = "explicit")
      ),
      selection_rule = ledgr_rule_argmax("sharpe_ratio"),
      seed = 707L
    )
}

cases$ltb_1833_1 <- function() {
  db_path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_persistence_api_bars(),
    db_path = db_path,
    snapshot_id = "open_snapshot"
  )
  other_snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_persistence_api_bars(offset = 10),
    db_path = db_path,
    snapshot_id = "other_snapshot"
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  on.exit(ledgr_snapshot_close(other_snapshot), add = TRUE)
  sweep <- ledgr_sweep_persistence_api_sweep(snapshot)
  ledgr_sweep_save(sweep, snapshot, sweep_id = "open_me")


  ledgr_sweep_open(other_snapshot, "open_me")
}
cases$ltb_1833_2 <- function() {
  db_path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_persistence_api_bars(),
    db_path = db_path,
    snapshot_id = "open_snapshot"
  )
  other_snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_persistence_api_bars(offset = 10),
    db_path = db_path,
    snapshot_id = "other_snapshot"
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  on.exit(ledgr_snapshot_close(other_snapshot), add = TRUE)
  sweep <- ledgr_sweep_persistence_api_sweep(snapshot)
  ledgr_sweep_save(sweep, snapshot, sweep_id = "open_me")



  con <- ledgr:::get_connection(snapshot)
  DBI::dbExecute(
    con,
    "UPDATE snapshots SET snapshot_hash = 'not-the-saved-hash' WHERE snapshot_id = 'open_snapshot'"
  )

  ledgr_sweep_open(snapshot, "open_me")
}
cases$ltb_1833_3 <- function() {
  db_path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_persistence_api_bars(),
    db_path = db_path,
    snapshot_id = "open_snapshot"
  )
  other_snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_persistence_api_bars(offset = 10),
    db_path = db_path,
    snapshot_id = "other_snapshot"
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  on.exit(ledgr_snapshot_close(other_snapshot), add = TRUE)
  sweep <- ledgr_sweep_persistence_api_sweep(snapshot)
  ledgr_sweep_save(sweep, snapshot, sweep_id = "open_me")



  con <- ledgr:::get_connection(snapshot)
  DBI::dbExecute(
    con,
    "UPDATE snapshots SET snapshot_hash = 'not-the-saved-hash' WHERE snapshot_id = 'open_snapshot'"
  )

  DBI::dbExecute(
    con,
    "UPDATE snapshots SET snapshot_hash = ? WHERE snapshot_id = 'open_snapshot'",
    params = list(attr(sweep, "snapshot_hash"))
  )

  DBI::dbExecute(
    con,
    "UPDATE sweeps SET sweep_schema_version = ? WHERE sweep_id = 'open_me'",
    params = list(ledgr:::ledgr_saved_sweep_schema_version + 1L)
  )

  ledgr_sweep_open(snapshot, "open_me")
}
cases$ltb_1833_4 <- function() {
  db_path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_persistence_api_bars(),
    db_path = db_path,
    snapshot_id = "open_snapshot"
  )
  other_snapshot <- ledgr_snapshot_from_df(
    ledgr_sweep_persistence_api_bars(offset = 10),
    db_path = db_path,
    snapshot_id = "other_snapshot"
  )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  on.exit(ledgr_snapshot_close(other_snapshot), add = TRUE)
  sweep <- ledgr_sweep_persistence_api_sweep(snapshot)
  ledgr_sweep_save(sweep, snapshot, sweep_id = "open_me")



  con <- ledgr:::get_connection(snapshot)
  DBI::dbExecute(
    con,
    "UPDATE snapshots SET snapshot_hash = 'not-the-saved-hash' WHERE snapshot_id = 'open_snapshot'"
  )

  DBI::dbExecute(
    con,
    "UPDATE snapshots SET snapshot_hash = ? WHERE snapshot_id = 'open_snapshot'",
    params = list(attr(sweep, "snapshot_hash"))
  )

  DBI::dbExecute(
    con,
    "UPDATE sweeps SET sweep_schema_version = ? WHERE sweep_id = 'open_me'",
    params = list(ledgr:::ledgr_saved_sweep_schema_version + 1L)
  )


  DBI::dbExecute(con, "UPDATE sweeps SET sweep_schema_version = 1 WHERE sweep_id = 'open_me'")

  ledgr_sweep_open(snapshot, "open_me")
}
