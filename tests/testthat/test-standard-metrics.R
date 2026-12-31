# contracts.md#contract-result-standard-metrics
# Independent endpoint and adjacent-return arithmetic. No reference engine.

test_that("standard metrics use public first and last equity and adjacent period returns", {
  bt <- result_backtest(list(AAA = c(10, 12, 9, 15)), function(ctx, params) ctx$hold(),
    cash = 10, positions = c(AAA = 1), cost_basis = c(AAA = 10),
    metric_context = ledgr::ledgr_metric_context(calendar = ledgr::ledgr_calendar(3)))
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(20, 22, 19, 25))
  metrics <- ledgr::ledgr_compute_metrics(bt)
  # Three intervals at three bars/year span exactly one year.
  expect_equal(metrics$total_return, 0.25, tolerance = 0)
  expect_equal(metrics$annualized_return, 0.25, tolerance = 0)
  # Division then subtraction can round differently from the reduced -3/22.
  expect_equal(metrics$max_drawdown, -3 / 22, tolerance = 1e-14)
  # Returns: 1/10, -3/22, 6/19. Floating division/SD allow 1e-14.
  mu <- (1 / 10 - 3 / 22 + 6 / 19) / 3
  sigma <- sqrt(((1 / 10 - mu)^2 + (-3 / 22 - mu)^2 + (6 / 19 - mu)^2) / 2)
  expect_equal(metrics$volatility, sigma * sqrt(3), tolerance = 1e-14)
  expect_equal(metrics$sharpe_ratio, mu / sigma * sqrt(3), tolerance = 1e-14)
  rf <- ledgr::ledgr_compute_metrics(bt, metric_context = ledgr::ledgr_metric_context(
    calendar = ledgr::ledgr_calendar(3), risk_free_rate = 0.03))
  expect_equal(rf$sharpe_ratio, (mu - (1.03^(1 / 3) - 1)) / sigma * sqrt(3), tolerance = 1e-14)
  expect_identical(rf$total_return, metrics$total_return)
  expect_identical(ledgr::ledgr_compute_metrics(bt), metrics)
})

test_that("short flat missing constant and invalid Sharpe inputs return typed missing values", {
  for (returns in list(numeric(), 0.1, c(0, 0, 0), rep(0.1, 3), c(NA_real_, NA_real_),
                       c(0.1, NA_real_, 0.2), c(0.1, Inf), c(0, 1e-18, 0))) {
    expect_identical(ledgr:::compute_sharpe_ratio(returns, 252), NA_real_)
  }
  for (rate in c(-1, -2, Inf, NA_real_)) {
    expect_identical(ledgr:::compute_sharpe_ratio(c(0.1, -0.2, 0.3), 252, risk_free_rate = rate), NA_real_)
  }
  for (cadence in c(0, -1, NA_real_, Inf)) {
    expect_identical(ledgr:::compute_sharpe_ratio(c(0.1, -0.2, 0.3), cadence), NA_real_)
  }
  bt <- result_backtest(list(AAA = c(10, 11)), function(ctx, params) ctx$flat())
  metrics <- ledgr::ledgr_compute_metrics(bt)
  expect_identical(metrics$total_return, 0)
  expect_identical(metrics$volatility, NA_real_)
  expect_identical(metrics$sharpe_ratio, NA_real_)
  expect_error(ledgr::ledgr_compute_metrics(bt, metrics = "sortino"), class = "ledgr_invalid_args")
})

test_that("default calendar markers and risk-free labels survive reopen outside execution identity", {
  default <- ledgr::ledgr_metric_context()
  explicit <- ledgr::ledgr_metric_us_equity()
  expect_identical(default$calendar$label, "US equity daily (default)")
  expect_identical(default$calendar$bars_per_year, 252)
  expect_false(grepl("default", explicit$calendar$label))
  expect_identical(ledgr::ledgr_metric_crypto()$calendar$bars_per_year, 365)
  expect_identical(ledgr::ledgr_metric_context_hash(default), ledgr::ledgr_metric_context_hash(explicit))
  labelled <- ledgr::ledgr_metric_context(risk_free_rate = ledgr::ledgr_risk_free_rate(0.04,
    label = "manual policy", source = "manual", as_of = "2026-01-01"))
  bt <- result_backtest(list(AAA = c(10, 11, 12)), function(ctx, params) ctx$flat(), metric_context = labelled)
  expect_false("metric_context" %in% names(bt$config))
  snapshot <- ledgr::ledgr_snapshot_open(bt$db_path, bt$config$data$snapshot_id)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  close(bt)
  reopened <- ledgr::ledgr_run_open(snapshot, bt$run_id)
  on.exit(close(reopened), add = TRUE)
  recovered <- ledgr::ledgr_metric_context(reopened)
  expect_identical(recovered$risk_free_rate$annual_rate, 0.04)
  expect_identical(recovered$risk_free_rate$label, "manual policy")
  expect_identical(recovered$risk_free_rate$as_of, as.Date("2026-01-01"))
  expect_identical(recovered$calendar$label, "US equity daily (default)")
  other <- labelled
  other$risk_free_rate$label <- "a display change"
  expect_identical(ledgr::ledgr_metric_context_hash(other), ledgr::ledgr_metric_context_hash(labelled))
  expect_error(ledgr::ledgr_metric_context(benchmark = "SPY"), class = "ledgr_invalid_args")
  expect_error(ledgr::ledgr_calendar(0), class = "ledgr_invalid_args")
})

test_that("annualized return needs two equity rows, a valid cadence and a nonzero start", {
  expect_identical(ledgr:::compute_annualized_return(data.frame(equity = numeric()), 252), NA_real_)
  expect_identical(ledgr:::compute_annualized_return(data.frame(equity = 100), 252), NA_real_)
  expect_identical(ledgr:::compute_annualized_return(data.frame(equity = c(0, 100)), 252), NA_real_)
  for (cadence in c(0, -1, NA_real_, Inf)) {
    expect_identical(ledgr:::compute_annualized_return(data.frame(equity = c(100, 121)), cadence), NA_real_)
  }
  # Two intervals at one bar per year: 1.21^(1/2) - 1 = 0.1.
  expect_equal(ledgr:::compute_annualized_return(data.frame(equity = c(100, 90, 121)), 1), 0.1, tolerance = 1e-15)
})

test_that("the default calendar marker shows on plan, experiment and summary output through reopen", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  marked <- function(lines, label) grep(label, lines, value = TRUE, fixed = TRUE)
  for (context in list(NULL, ledgr::ledgr_metric_us_equity())) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), opening = ledgr::ledgr_opening(cash = 100),
      cost_model = ledgr::ledgr_cost_zero(), metric_context = context)
    run_id <- if (is.null(context)) "default-calendar" else "explicit-calendar"
    close(ledgr::ledgr_run(exp, run_id = run_id))
    reopened <- ledgr::ledgr_run_open(snapshot, run_id)
    outputs <- list(experiment = utils::capture.output(print(exp)),
      plan = utils::capture.output(print(ledgr::ledgr_experiment_plan(exp))),
      summary = utils::capture.output(summary(reopened)))
    close(reopened)
    lines <- c(experiment = "Metrics:", plan = "Metrics:", summary = "Annualization:")
    for (surface in names(outputs)) {
      line <- marked(outputs[[surface]], lines[[surface]])
      expect_length(line, 1L)
      marker <- if (surface == "summary") "US equity daily, default" else "US equity daily (default)"
      expect_identical(grepl(marker, line, fixed = TRUE), is.null(context), label = surface)
    }
  }
})

test_that("printed metrics show withheld fields as withheld and return the metrics unchanged", {
  snapshot <- availability_snapshot(list(AAA = c(10, 11, NA_real_, 13), CLOCK = rep(1, 4)),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(1000, positions = c(AAA = 1), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero(), valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"))
  bt <- ledgr::ledgr_run(exp, run_id = "withheld")
  on.exit(close(bt), add = TRUE)
  metrics <- ledgr::ledgr_compute_metrics(bt)
  expect_identical(attr(metrics, "withheld"), c("annualized_return", "volatility", "sharpe_ratio"))
  printed <- utils::capture.output(returned <- print(metrics))
  expect_identical(returned, metrics)
  value <- function(label) trimws(sub(paste0("^\\s*", label, ":"), "", grep(paste0("^\\s*", label, ":"), printed, value = TRUE)))
  for (label in c("Annualized Return", "Volatility \\(annual\\)", "Sharpe Ratio")) {
    expect_identical(value(label), "withheld (achieved window is shorter than requested)")
  }
  # The achieved prefix 1010, 1011 keeps its total return.
  expect_identical(value("Total Return"), "0.10%")
})

test_that("sweep and walk-forward metric surfaces warn on subdaily evidence under a daily calendar", {
  bars <- constant_bars(list(AAA = c(10, 12, 9, 15, 11, 13, 12, 14)))
  bars$ts_utc <- as.POSIXct("2020-01-01 09:30:00", tz = "UTC") + 3600 * 0:7
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  grid <- ledgr::ledgr_grid_named(one = list(strategy = list()))
  folds <- ledgr:::ledgr_fold_list(list(ledgr::ledgr_fold(bars$ts_utc[[1L]], bars$ts_utc[[4L]], bars$ts_utc[[5L]],
    bars$ts_utc[[8L]], fold_seq = 1L)), constructor = list(type_id = "explicit"))
  hourly <- function(metric_context) {
    ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      warning("caller warning")
      ctx$hold()
    }, cost_model = ledgr::ledgr_cost_zero(), metric_context = metric_context,
    opening = ledgr::ledgr_opening(cash = 10, positions = c(AAA = 1), cost_basis = c(AAA = 10)))
  }
  collect <- function(expr) {
    seen <- list()
    withCallingHandlers(expr, warning = function(w) {
      seen[[length(seen) + 1L]] <<- w
      invokeRestart("muffleWarning")
    })
    seen
  }
  cadence <- function(seen) sum(vapply(seen, inherits, logical(1), "ledgr_metric_context_cadence_mismatch"))
  daily <- hourly(ledgr::ledgr_metric_context())
  expect_identical(cadence(collect(ledgr::ledgr_sweep(daily, grid))), 1L)
  seen <- collect(wf <- ledgr::ledgr_walk_forward(daily, grid, folds,
    selection_rule = ledgr::ledgr_rule_argmax("sharpe_ratio"), seed = 1L))
  on.exit(close_walk_test_runs(wf$test_runs), add = TRUE)
  # Training scores and the test window's metrics each warn once.
  expect_identical(cadence(seen), 2L)
  # The strategy's own warnings from the test run still reach the caller.
  expect_true("caller warning" %in% vapply(seen, conditionMessage, character(1)))
  intraday <- hourly(ledgr::ledgr_metric_us_equity(bars_per_day = 8))
  expect_identical(cadence(collect(ledgr::ledgr_sweep(intraday, grid))), 0L)
  seen <- collect(quiet <- ledgr::ledgr_walk_forward(intraday, grid, folds,
    selection_rule = ledgr::ledgr_rule_argmax("sharpe_ratio"), seed = 1L))
  on.exit(close_walk_test_runs(quiet$test_runs), add = TRUE)
  expect_identical(cadence(seen), 0L)
})

test_that("daily calendars warn on subdaily evidence while explicit intraday calendars stay quiet", {
  bars <- constant_bars(list(AAA = c(10, 12, 9, 15)))
  bars$ts_utc <- as.POSIXct("2020-01-01 09:00:00", tz = "UTC") + 3600 * 0:3
  snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), cost_model = ledgr::ledgr_cost_zero(),
    opening = ledgr::ledgr_opening(cash = 10, positions = c(AAA = 1), cost_basis = c(AAA = 10)))
  bt <- ledgr::ledgr_run(exp, run_id = "daily")
  on.exit(close(bt), add = TRUE)
  config <- bt$config
  context_hash <- ledgr::ledgr_metric_context_hash(ledgr::ledgr_metric_context(bt))
  equity <- ledgr::ledgr_results(bt, "equity")
  expect_warning(ledgr::ledgr_compute_metrics(bt), class = "ledgr_metric_context_cadence_mismatch")
  intraday <- ledgr::ledgr_metric_us_equity(bars_per_day = 6)
  expect_no_warning(ledgr::ledgr_compute_metrics(bt, metric_context = intraday))
  expect_identical(bt$config, config)
  expect_identical(ledgr::ledgr_metric_context_hash(ledgr::ledgr_metric_context(bt)), context_hash)
  expect_identical(ledgr::ledgr_results(bt, "equity"), equity)
})

test_that("optional PerformanceAnalytics agrees with the owned volatility and Sharpe formulas", {
  skip_if_not_installed("PerformanceAnalytics")
  skip_if_not_installed("xts")
  returns <- c(0.1, -0.2, 0.3, -0.1)
  external <- xts::xts(returns, order.by = as.Date("2020-01-01") + 0:3)
  # SharpeRatio.annualized uses per-period Rf, scale 252 and arithmetic mean.
  reference <- as.numeric(PerformanceAnalytics::SharpeRatio.annualized(external, Rf = 0, scale = 252,
    geometric = FALSE))
  # External PerformanceAnalytics mean/SD arithmetic can round differently.
  expect_equal(ledgr:::compute_sharpe_ratio(returns, 252), reference, tolerance = 1e-12)
})

test_that("comparisons require one observed cadence and promotion separates source and run metric contexts", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(A = c(10, 12, 9, 15))))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) c(A = params$qty)
  source_context <- ledgr::ledgr_metric_us_equity(risk_free_rate = 0.04)
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
    cost_model = ledgr::ledgr_cost_zero(), metric_context = source_context)
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(one = list(strategy = list(qty = 1))))
  destination <- exp
  destination$metric_context <- ledgr::ledgr_metric_us_equity(risk_free_rate = 0.01)
  candidate <- ledgr::ledgr_candidate(sweep, 1L)
  promoted <- ledgr::ledgr_promote(destination, candidate, run_id = "promoted")
  on.exit(close(promoted), add = TRUE)
  direct <- ledgr::ledgr_run(exp, params = list(qty = 2), run_id = "direct")
  on.exit(close(direct), add = TRUE)
  expect_identical(ledgr::ledgr_metric_context(sweep)$risk_free_rate$annual_rate, 0.04)
  expect_identical(ledgr::ledgr_metric_context(promoted)$risk_free_rate$annual_rate, 0.01)
  expect_identical(ledgr::ledgr_metric_context(ledgr::ledgr_promotion_context(promoted))$risk_free_rate$annual_rate, 0.04)
  default <- ledgr::ledgr_run_compare(snapshot)
  explicit <- ledgr::ledgr_run_compare(snapshot, metric_context = source_context)
  expect_identical(ledgr::ledgr_metric_context(default)$risk_free_rate$annual_rate, 0)
  expect_identical(ledgr::ledgr_metric_context(explicit)$risk_free_rate$annual_rate, 0.04)
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = snapshot$db_path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  # Supply recorded evidence with a distinct cadence at the storage boundary.
  DBI::dbExecute(con, paste("UPDATE equity_curve SET ts_utc = TIMESTAMP '2020-01-01' +",
    "date_diff('day', TIMESTAMP '2020-01-01', ts_utc) * INTERVAL 1 HOUR WHERE run_id = 'direct'"))
  expect_warning(ledgr::ledgr_run_compare(snapshot, run_ids = "direct"), class = "ledgr_metric_context_cadence_mismatch")
  expect_error(ledgr::ledgr_run_compare(snapshot), "mixed observed bar cadences", class = "ledgr_mixed_metric_cadence")
})
