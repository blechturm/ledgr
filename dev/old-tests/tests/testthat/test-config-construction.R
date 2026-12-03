# Config construction: ledgr_opening(), ledgr_experiment() and the internal
# config validator (contracts.md#contract-config-construction), including the
# raw-config refusal before any fold.
#
# Reference: the documented experiment defaults, compared with literals.
# Negative: the contracted refusal classes, and the field each validator
# message names.
#
# Not tested here: the retired run controls (test-fold-entry.R); config and
# risk identity (test-execution-identity.R); corporate-action and valuation
# policy records (contracts.md#contract-config-policies, test-fold-finalisation.R).

testthat::test_that("ledgr_opening normalises its date and names and refuses invalid cash, positions and cost basis", {
  ledgr_test_claim("LCL-1502", block = "LTB-1502", rule = "contract-config-construction", kind = "negative")
  opening <- ledgr_opening(
    cash = 1000,
    date = "2020-01-02",
    positions = c(AAA = 10, BBB = 5),
    cost_basis = c(BBB = 99, AAA = 101)
  )

  testthat::expect_s3_class(opening, "ledgr_opening")
  testthat::expect_identical(opening$date, "2020-01-02T00:00:00Z")
  testthat::expect_identical(names(opening$positions), c("AAA", "BBB"))
  testthat::expect_identical(names(opening$cost_basis), c("AAA", "BBB"))
  testthat::expect_equal(opening$cost_basis, c(AAA = 101, BBB = 99))

  testthat::expect_error(ledgr_opening(cash = 0), class = "ledgr_invalid_opening")
  testthat::expect_error(ledgr_opening(cash = -1), class = "ledgr_invalid_opening")
  testthat::expect_error(ledgr_opening(cash = NA_real_), class = "ledgr_invalid_opening")
  testthat::expect_error(ledgr_opening(cash = 1, positions = c(10)), class = "ledgr_invalid_opening")
  testthat::expect_error(ledgr_opening(cash = 1, positions = c(AAA = -1)), class = "ledgr_invalid_opening")
  testthat::expect_error(
    ledgr_opening(cash = 1, positions = c(AAA = 1), cost_basis = c(BBB = 1)),
    class = "ledgr_invalid_opening"
  )
  testthat::expect_error(
    ledgr_opening(cash = 1, cost_basis = c(AAA = 1)),
    class = "ledgr_invalid_opening"
  )
})

testthat::test_that("ledgr_experiment builds a validated experiment with the documented defaults and writes no run row", {
  ledgr_test_claim("LCL-1503", block = "LTB-1503", rule = "contract-config-construction", kind = "reference")
  bars <- ledgr_test_make_bars(c("AAA", "BBB"), as.Date("2020-01-01") + 0:4)
  db_path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  strategy <- function(ctx, params) {
    stats::setNames(rep(0, length(ctx$universe)), ctx$universe)
  }
  features <- list(ledgr_ind_sma(2))
  con <- get_connection(snapshot)
  runs_before <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM runs")$n[[1]]

  exp <- ledgr_experiment(
    snapshot = snapshot,
    strategy = strategy,
    features = features,
    opening = ledgr_opening(cash = 1000),
    universe = "AAA",
    cost_model = ledgr_cost_zero()
  )

  testthat::expect_s3_class(exp, "ledgr_experiment")
  testthat::expect_identical(exp$snapshot$snapshot_id, snapshot$snapshot_id)
  testthat::expect_identical(exp$universe, "AAA")
  testthat::expect_identical(exp$features_mode, "list")
  testthat::expect_s3_class(exp$opening, "ledgr_opening")
  testthat::expect_identical(exp$timing_model$type_id, "next_open")
  testthat::expect_identical(exp$cost_model_hash, ledgr:::ledgr_cost_model_hash(ledgr_cost_zero()))
  testthat::expect_identical(exp$cost_plan_json, ledgr:::ledgr_cost_plan_json(ledgr_cost_zero()))
  testthat::expect_false("execution_mode" %in% names(exp))
  testthat::expect_s3_class(exp$metric_context, "ledgr_metric_context")
  testthat::expect_equal(exp$metric_context$risk_free_rate$annual_rate, 0)
  # Without a universe the experiment trades every snapshot instrument.
  everything <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot, strategy = strategy,
                                 cost_model = ledgr_cost_zero())
  testthat::expect_identical(everything$universe, c("AAA", "BBB"))
  runs_after <- DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM runs")$n[[1]]
  testthat::expect_identical(runs_after, runs_before)
})

testthat::test_that("ledgr_experiment refuses an unsealed snapshot", {
  ledgr_test_claim("LCL-1504", block = "LTB-1504", rule = "contract-config-construction", kind = "negative")
  db_path <- tempfile(fileext = ".duckdb")
  opened <- ledgr_test_open_duckdb(db_path)
  con <- opened$con
  drv <- opened$drv
  on.exit(ledgr_test_close_duckdb(con, drv), add = TRUE)
  ledgr_create_schema(con)
  snapshot_id <- ledgr_snapshot_create(con, snapshot_id = "snapshot_20200101_000000_abcd")
  snapshot <- ledgr:::new_ledgr_snapshot(db_path = db_path, snapshot_id = snapshot_id)
  strategy <- function(ctx, params) {
    stats::setNames(rep(0, length(ctx$universe)), ctx$universe)
  }

  testthat::expect_error(
    ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot, strategy = strategy, cost_model = ledgr_cost_zero()),
    class = "ledgr_invalid_experiment"
  )
})

# Seven refusals on their own sealed snapshot; heavy protocol, as the disposition kept it.
# ledgr-test-profile: heavy_protocol
testthat::test_that("ledgr_experiment refuses a malformed strategy, universe, feature set or opening", {
  ledgr_test_claim("LCL-1505", block = "LTB-1505", rule = "contract-config-construction", kind = "negative")
  bars <- ledgr_test_make_bars(c("AAA", "BBB"), as.Date("2020-01-01") + 0:2)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    stats::setNames(rep(0, length(ctx$universe)), ctx$universe)
  }

  testthat::expect_error(
    ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot, strategy = function(ctx) ctx, cost_model = ledgr_cost_zero()),
    class = "ledgr_invalid_experiment_strategy"
  )
  testthat::expect_error(
    ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot, strategy = function(ctx, params, extra) ctx, cost_model = ledgr_cost_zero()),
    class = "ledgr_invalid_experiment_strategy"
  )
  testthat::expect_error(
    ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot, strategy = strategy, universe = "CCC", cost_model = ledgr_cost_zero()),
    class = "ledgr_invalid_experiment"
  )
  testthat::expect_error(
    ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot, strategy = strategy, universe = c("AAA", "AAA"), cost_model = ledgr_cost_zero()),
    class = "ledgr_invalid_experiment"
  )
  testthat::expect_error(
    ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot, strategy = strategy, features = list("bad"), cost_model = ledgr_cost_zero()),
    class = "ledgr_invalid_experiment_features"
  )
  testthat::expect_error(
    ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot = snapshot, strategy = strategy, features = function(x) list(), cost_model = ledgr_cost_zero()),
    class = "ledgr_invalid_experiment_features"
  )
  testthat::expect_error(
    ledgr_experiment(
      snapshot = snapshot,
      strategy = strategy,
      universe = "AAA",
      opening = ledgr_opening(cash = 1, positions = c(BBB = 1)),
      cost_model = ledgr_cost_zero()
    ),
    class = "ledgr_invalid_experiment"
  )
})

testthat::test_that("ledgr_opening_from_broker refuses every call as a reserved hook", {
  ledgr_test_claim("LCL-1506", block = "LTB-1506", rule = "contract-config-construction", kind = "negative")
  testthat::expect_error(
    ledgr_opening_from_broker(list()),
    class = "ledgr_broker_adapter_not_supported"
  )
})

testthat::test_that("config validation names each missing or invalid required field, refuses raw data and accepts a current config as a list or JSON", {
  ledgr_test_claim("LCL-1507", block = "LTB-1507", rule = "contract-config-construction", kind = "negative")
  cost_cfg <- ledgr_test_cost_config(ledgr_cost_spread_bps(1))
  base_cfg <- list(
    db_path = "db.duckdb",
    engine = list(seed = 1L, tz = "UTC", pulse_seed_rule = 2L),
    universe = list(instrument_ids = c("A")),
    backtest = list(
      start_ts_utc = "2020-01-01T00:00:00Z",
      end_ts_utc = "2020-01-02T00:00:00Z",
      pulse = "EOD",
      initial_cash = 1000
    ),
    timing_model = ledgr_test_timing_model(),
    cost_model = cost_cfg,
    data = list(source = "snapshot", snapshot_hash = "test-hash"),
    identity_rule_version = 3L,
    strategy = list(id = "x")
  )
  base_cfg <- ledgr_test_current_config(base_cfg)

  cfg_missing_cash <- base_cfg
  cfg_missing_cash$backtest$initial_cash <- NULL
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_missing_cash), "backtest.initial_cash", fixed = TRUE)

  cfg_empty_universe <- base_cfg
  cfg_empty_universe$universe$instrument_ids <- character()
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_empty_universe), "universe.instrument_ids", fixed = TRUE)

  cfg_bad_range <- base_cfg
  cfg_bad_range$backtest$start_ts_utc <- "2020-01-03T00:00:00Z"
  cfg_bad_range$backtest$end_ts_utc <- "2020-01-02T00:00:00Z"
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_bad_range), "start_ts_utc", fixed = TRUE)

  cfg_bad_tz <- base_cfg
  cfg_bad_tz$engine$tz <- "Europe/Vienna"
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_bad_tz), "engine.tz", fixed = TRUE)

  cfg_bad_cost_hash <- base_cfg
  cfg_bad_cost_hash$cost_model$cost_model_hash <- "not-a-hash"
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_bad_cost_hash), "cost_model.cost_model_hash", fixed = TRUE)

  cfg_bad_cost_plan <- base_cfg
  cfg_bad_cost_plan$cost_model$cost_plan_json <- "{}"
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_bad_cost_plan), "cost_model.cost_model_hash", fixed = TRUE)

  cfg_bad_timing <- base_cfg
  cfg_bad_timing$timing_model$type_id <- "market"
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_bad_timing), "timing_model.type_id", fixed = TRUE)

  cfg_bad_pulse <- base_cfg
  cfg_bad_pulse$backtest$pulse <- "INTRADAY"
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_bad_pulse), "backtest.pulse", fixed = TRUE)

  cfg_bad_seed <- base_cfg
  cfg_bad_seed$engine$seed <- 1.2
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_bad_seed), "engine.seed", fixed = TRUE)

  cfg_membership <- base_cfg
  cfg_membership$data$snapshot_id <- "test-snapshot"
  cfg_membership$availability <- list(
    active = TRUE,
    declared_families = "sessions",
    valuation_policy = ledgr_valuation_stale(),
    provider_version = ledgr:::ledgr_availability_provider_version(),
    execution_timing_version = ledgr:::ledgr_availability_execution_timing_rule_version,
    universe_rule = ledgr_universe_members("research_universe")
  )
  testthat::expect_error(ledgr:::ledgr_validate_config(cfg_membership), NA)

  cfg_old_universe_rule <- cfg_membership
  cfg_old_universe_rule$availability$universe_rule$schema_version <- 0L
  testthat::expect_error(
    ledgr:::ledgr_validate_config(cfg_old_universe_rule),
    "availability.universe_rule",
    fixed = TRUE,
    class = "ledgr_invalid_config"
  )

  # The minimal current config passes, as a list and as its canonical JSON.
  valid <- base_cfg
  valid$data$snapshot_id <- "test-snapshot"
  valid$strategy$params <- list()
  testthat::expect_error(ledgr:::ledgr_validate_config(valid), NA)
  testthat::expect_error(ledgr:::ledgr_validate_config(ledgr:::canonical_json(valid)), NA)

  # Execution is sealed-snapshot only: a config without snapshot data fails
  # here, before any fold.
  raw <- valid
  raw$data <- NULL
  testthat::expect_error(ledgr:::ledgr_validate_config(raw), class = "ledgr_snapshot_required")
})
