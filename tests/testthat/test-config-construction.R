# Config construction: ledgr_opening(), ledgr_experiment() and the internal
# config validator.
# contracts.md#contract-config-construction
# contracts.md#contract-execution-decision-and-fill-contexts (explicit opening and cost model)
#
# Independent reference: the documented defaults and refusal classes, as literals.

two_instrument_snapshot <- function() {
  ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12, 13, 14), BBB = c(20, 21, 22, 23, 24))),
                                db_path = tempfile(fileext = ".duckdb"))
}
flat_strategy <- function(ctx, params) ctx$flat()

test_that("ledgr_opening normalises its date and names and refuses invalid cash, positions and cost basis", {
  opening <- ledgr::ledgr_opening(cash = 1000, date = "2020-01-02", positions = c(AAA = 10, BBB = 5),
                                  cost_basis = c(BBB = 99, AAA = 101))
  expect_s3_class(opening, "ledgr_opening")
  expect_identical(opening$date, "2020-01-02T00:00:00Z")
  expect_identical(names(opening$positions), c("AAA", "BBB"))
  expect_identical(opening$cost_basis, c(AAA = 101, BBB = 99))
  # Zero cash is valid with a non-zero holding; omitted capital is not a default.
  expect_s3_class(ledgr::ledgr_opening(cash = 0, positions = c(AAA = 1), cost_basis = c(AAA = 10)), "ledgr_opening")

  expect_error(ledgr::ledgr_opening(cash = 0), class = "ledgr_invalid_opening")
  expect_error(ledgr::ledgr_opening(cash = -1), class = "ledgr_invalid_opening")
  expect_error(ledgr::ledgr_opening(cash = NA_real_), class = "ledgr_invalid_opening")
  expect_error(ledgr::ledgr_opening(cash = 1, positions = c(10)), class = "ledgr_invalid_opening")
  expect_error(ledgr::ledgr_opening(cash = 1, positions = c(AAA = -1)), class = "ledgr_invalid_opening")
  expect_error(ledgr::ledgr_opening(cash = 1, positions = c(AAA = 1), cost_basis = c(BBB = 1)),
               class = "ledgr_invalid_opening")
  expect_error(ledgr::ledgr_opening(cash = 1, cost_basis = c(AAA = 1)), class = "ledgr_invalid_opening")
})

test_that("ledgr_experiment applies the documented defaults and writes no run row", {
  snapshot <- two_instrument_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  count_runs <- function() {
    con <- DBI::dbConnect(duckdb::duckdb(), snapshot$db_path, read_only = TRUE)
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
    DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM runs")$n
  }
  runs_before <- count_runs()

  exp <- ledgr::ledgr_experiment(snapshot, flat_strategy, features = list(ledgr::ledgr_ind_sma(2)),
                                 opening = ledgr::ledgr_opening(cash = 1000), universe = "AAA",
                                 cost_model = ledgr::ledgr_cost_zero())
  expect_s3_class(exp, "ledgr_experiment")
  expect_identical(exp$snapshot$snapshot_id, snapshot$snapshot_id)
  expect_identical(exp$universe, "AAA")
  expect_identical(exp$features_mode, "list")
  expect_identical(exp$timing_model$type_id, "next_open")
  expect_equal(exp$metric_context$risk_free_rate$annual_rate, 0)
  expect_false("execution_mode" %in% names(exp))

  # Without a universe the experiment trades every snapshot instrument.
  everything <- ledgr::ledgr_experiment(snapshot, flat_strategy, opening = ledgr::ledgr_opening(cash = 1000),
                                        cost_model = ledgr::ledgr_cost_zero())
  expect_identical(everything$universe, c("AAA", "BBB"))

  expect_identical(count_runs(), runs_before)
})

test_that("ledgr_experiment requires an explicit opening and cost model", {
  snapshot <- two_instrument_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  expect_error(ledgr::ledgr_experiment(snapshot, flat_strategy, cost_model = ledgr::ledgr_cost_zero()),
               "`opening` is required", class = "ledgr_invalid_experiment")
  expect_error(ledgr::ledgr_experiment(snapshot, flat_strategy, opening = ledgr::ledgr_opening(cash = 1000)),
               class = "ledgr_cost_model_unspecified")
})

test_that("ledgr_experiment refuses a malformed strategy, universe, feature set or opening", {
  snapshot <- two_instrument_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  make <- function(...) {
    args <- utils::modifyList(list(snapshot = snapshot, strategy = flat_strategy,
                                   opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero()),
                              list(...))
    do.call(ledgr::ledgr_experiment, args)
  }
  expect_error(make(strategy = function(ctx) ctx), class = "ledgr_invalid_experiment_strategy")
  expect_error(make(strategy = function(ctx, params, extra) ctx), class = "ledgr_invalid_experiment_strategy")
  expect_error(make(universe = "CCC"), class = "ledgr_invalid_experiment")
  expect_error(make(universe = c("AAA", "AAA")), class = "ledgr_invalid_experiment")
  expect_error(make(features = list("bad")), class = "ledgr_invalid_experiment_features")
  expect_error(make(features = function(x) list()), class = "ledgr_invalid_experiment_features")
  # An opening holding outside the universe.
  expect_error(make(universe = "AAA", opening = ledgr::ledgr_opening(cash = 1, positions = c(BBB = 1))),
               class = "ledgr_invalid_experiment")
})

test_that("quantity_step accepts named admitted steps and refuses every other declaration by entry", {
  snapshot <- two_instrument_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  make <- function(...) {
    ledgr::ledgr_experiment(snapshot, flat_strategy, opening = ledgr::ledgr_opening(cash = 1000),
                            cost_model = ledgr::ledgr_cost_zero(), ...)
  }
  # The stored policy: fractional instruments in ID order with their digit
  # counts; entries of 1 are dropped.
  expect_identical(make(quantity_step = c(BBB = 1e-7, AAA = 0.1))$quantity_step,
                   list(rule_version = 1L, instrument_ids = c("AAA", "BBB"), digits = c(1L, 7L)))
  expect_identical(make(quantity_step = c(AAA = 1, BBB = 0.01))$quantity_step,
                   list(rule_version = 1L, instrument_ids = "BBB", digits = 2L))
  # Whole units carry no field, however spelled; so does a step outside the universe.
  expect_false("quantity_step" %in% names(make()))
  expect_false("quantity_step" %in% names(make(quantity_step = NULL)))
  expect_false("quantity_step" %in% names(make(quantity_step = c(AAA = 1, BBB = 1))))
  expect_false("quantity_step" %in% names(make(universe = "AAA", quantity_step = c(BBB = 0.1))))

  refused <- function(value, detail) {
    cnd <- tryCatch(make(quantity_step = value), error = identity)
    expect_s3_class(cnd, "ledgr_invalid_quantity_step")
    expect_s3_class(cnd, "ledgr_invalid_experiment")
    expect_match(conditionMessage(cnd), detail, fixed = TRUE)
  }
  refused(0.1, "named by instrument ID")
  refused(ledgr::ledgr_param("step"), "ledgr_param()")
  refused(c(AAA = "0.1"), "numeric vector")
  refused(stats::setNames(c(0.1, 0.01), c("AAA", "")), "entry 2")
  refused(c(AAA = 0.1, AAA = 0.01), "`AAA` more than once")
  refused(c(AAA = 0.1, CCC = 0.01), "not in the snapshot: CCC")
  # Exactly the eight doubles: near misses and other powers of ten refuse.
  refused(c(BBB = 0.5), "`BBB`")
  refused(c(AAA = 10), "`AAA`")
  refused(c(AAA = 1e-8), "`AAA`")
  refused(c(AAA = 0.3 - 0.2), "`AAA`")
  refused(c(AAA = NA_real_), "`AAA`")
  expect_identical(nrow(ledgr::ledgr_run_list(snapshot)), 0L)
})

test_that("a retired run control refuses by name, also as NULL, and any other unused argument refuses", {
  snapshot <- two_instrument_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  make <- function(...) {
    ledgr::ledgr_experiment(snapshot, flat_strategy, opening = ledgr::ledgr_opening(cash = 1000),
                            cost_model = ledgr::ledgr_cost_zero(), ...)
  }
  exp <- make()
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-05", train_window = "2 days", test_window = "2 days")
  walk_forward <- function(experiment, ...) {
    ledgr::ledgr_walk_forward(experiment, data.frame(row.names = 1), folds, ledgr::ledgr_rule_argmax("annualized_return"), ...)
  }
  config <- function(...) {
    ledgr:::ledgr_config(snapshot = snapshot, universe = "AAA", strategy = flat_strategy, backtest = list(), ...)
  }
  retired <- function(expr, where) {
    refused <- tryCatch(expr, error = identity)
    expect_s3_class(refused, "ledgr_retired_control")
    expect_s3_class(refused, "ledgr_invalid_args")
    expect_match(conditionMessage(refused), where, fixed = TRUE)
  }
  for (control in c("execution_mode", "event_mode", "db_live", "checkpoint_every", "telemetry_stride")) {
    as_null <- stats::setNames(list(NULL), control)
    retired(do.call(make, as_null), "supplied to ledgr_experiment()")
    retired(do.call(config, as_null), "supplied to ledgr_config()")
    retired(config(control = as_null), "in `control`")
    retired(do.call(walk_forward, c(list(exp), as_null)), "supplied to ledgr_walk_forward()")
    carrying <- exp
    carrying$control <- as_null
    retired(ledgr::ledgr_run(carrying, run_id = control), "in the experiment control")
    retired(ledgr::ledgr_sweep(carrying, data.frame(row.names = 1)), "in the experiment control")
    retired(walk_forward(carrying), "in the experiment control")
  }
  expect_error(make(not_an_argument = 1), class = "ledgr_invalid_args")
  expect_error(config(not_an_argument = 1), class = "ledgr_invalid_args")
  # Nothing reached the store.
  expect_identical(nrow(ledgr::ledgr_run_list(snapshot)), 0L)
  expect_equal(store_rows(snapshot$db_path, "SELECT COUNT(*) AS n FROM walk_forward_sessions")$n, 0, tolerance = 0)
})

test_that("ledgr_experiment refuses an unsealed snapshot", {
  db_path <- tempfile(fileext = ".duckdb")
  create_unsealed <- function() {
    con <- DBI::dbConnect(duckdb::duckdb(), db_path)
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
    ledgr:::ledgr_create_schema(con)
    ledgr::ledgr_snapshot_create(con, snapshot_id = "snapshot_20200101_000000_abcd")
  }
  snapshot <- ledgr:::new_ledgr_snapshot(db_path = db_path, snapshot_id = create_unsealed())
  expect_error(ledgr::ledgr_experiment(snapshot, flat_strategy, opening = ledgr::ledgr_opening(cash = 1000),
                                       cost_model = ledgr::ledgr_cost_zero()),
               class = "ledgr_invalid_experiment")
})

test_that("ledgr_opening_from_broker refuses every call as a reserved hook", {
  expect_error(ledgr::ledgr_opening_from_broker(list()), class = "ledgr_broker_adapter_not_supported")
})

test_that("the config validator names each missing or invalid field and refuses a config without snapshot data", {
  # A current config, as a run stores it.
  snapshot <- two_instrument_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, flat_strategy, opening = ledgr::ledgr_opening(cash = 1000),
                                 cost_model = ledgr::ledgr_cost_spread_bps(1))
  bt <- ledgr::ledgr_run(exp, run_id = "config-base")
  base <- unclass(bt$config)
  close(bt)

  expect_error(ledgr:::ledgr_validate_config(base), NA)

  # Sets one field (a path into the nested config; NULL removes it) and
  # expects the refusal to name `field`.
  refuses <- function(path, value, field) {
    cfg <- base
    cfg[[path]] <- value
    expect_error(ledgr:::ledgr_validate_config(cfg), field, fixed = TRUE, class = "ledgr_invalid_config",
                 label = field)
  }
  refuses(c("backtest", "initial_cash"), NULL, "backtest.initial_cash")
  refuses(c("universe", "instrument_ids"), character(), "universe.instrument_ids")
  refuses(c("backtest", "start_ts_utc"), "2030-01-01T00:00:00Z", "start_ts_utc")
  refuses(c("engine", "tz"), "Europe/Vienna", "engine.tz")
  refuses(c("engine", "seed"), 1.2, "engine.seed")
  refuses(c("cost_model", "cost_model_hash"), "not-a-hash", "cost_model.cost_model_hash")
  refuses(c("cost_model", "cost_plan_json"), "{}", "cost_model.cost_model_hash")
  refuses(c("timing_model", "type_id"), "market", "timing_model.type_id")
  refuses(c("backtest", "pulse"), "INTRADAY", "backtest.pulse")
  # The causal-history identity is required, never inferred.
  refuses("history", NULL, "history")

  # Execution is sealed-snapshot only.
  raw <- base
  raw$data <- NULL
  expect_error(ledgr:::ledgr_validate_config(raw), class = "ledgr_snapshot_required")
})
