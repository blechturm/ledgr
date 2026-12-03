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
  con <- DBI::dbConnect(duckdb::duckdb(), snapshot$db_path, read_only = TRUE)
  runs_before <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM runs")$n
  DBI::dbDisconnect(con, shutdown = TRUE)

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

  con <- DBI::dbConnect(duckdb::duckdb(), snapshot$db_path, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  expect_identical(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM runs")$n, runs_before)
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

test_that("a retired run control refuses by name, also as NULL, and any other unused argument refuses", {
  snapshot <- two_instrument_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  make <- function(...) {
    ledgr::ledgr_experiment(snapshot, flat_strategy, opening = ledgr::ledgr_opening(cash = 1000),
                            cost_model = ledgr::ledgr_cost_zero(), ...)
  }
  for (control in c("execution_mode", "event_mode", "db_live", "checkpoint_every", "telemetry_stride")) {
    refused <- tryCatch(do.call(make, stats::setNames(list(NULL), control)), error = identity)
    expect_s3_class(refused, "ledgr_retired_control")
    expect_s3_class(refused, "ledgr_invalid_args")
  }
  expect_error(make(not_an_argument = 1), class = "ledgr_invalid_args")
})

test_that("ledgr_experiment refuses an unsealed snapshot", {
  db_path <- tempfile(fileext = ".duckdb")
  con <- DBI::dbConnect(duckdb::duckdb(), db_path)
  ledgr:::ledgr_create_schema(con)
  snapshot_id <- ledgr::ledgr_snapshot_create(con, snapshot_id = "snapshot_20200101_000000_abcd")
  DBI::dbDisconnect(con, shutdown = TRUE)
  snapshot <- ledgr:::new_ledgr_snapshot(db_path = db_path, snapshot_id = snapshot_id)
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

  refuses <- function(edit, field) {
    cfg <- base
    cfg <- edit(cfg)
    expect_error(ledgr:::ledgr_validate_config(cfg), field, fixed = TRUE, class = "ledgr_invalid_config",
                 label = field)
  }
  refuses(function(c) { c$backtest$initial_cash <- NULL; c }, "backtest.initial_cash")
  refuses(function(c) { c$universe$instrument_ids <- character(); c }, "universe.instrument_ids")
  refuses(function(c) { c$backtest$start_ts_utc <- "2030-01-01T00:00:00Z"; c }, "start_ts_utc")
  refuses(function(c) { c$engine$tz <- "Europe/Vienna"; c }, "engine.tz")
  refuses(function(c) { c$engine$seed <- 1.2; c }, "engine.seed")
  refuses(function(c) { c$cost_model$cost_model_hash <- "not-a-hash"; c }, "cost_model.cost_model_hash")
  refuses(function(c) { c$cost_model$cost_plan_json <- "{}"; c }, "cost_model.cost_model_hash")
  refuses(function(c) { c$timing_model$type_id <- "market"; c }, "timing_model.type_id")
  refuses(function(c) { c$backtest$pulse <- "INTRADAY"; c }, "backtest.pulse")
  # The causal-history identity is required, never inferred.
  refuses(function(c) { c$history <- NULL; c }, "history")

  # Execution is sealed-snapshot only.
  raw <- base
  raw$data <- NULL
  expect_error(ledgr:::ledgr_validate_config(raw), class = "ledgr_snapshot_required")
})
