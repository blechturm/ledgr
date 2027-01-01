# Entry points: ledgr_run() over a ledgr_experiment and its admission
# refusals, the params a strategy receives, and the executable start.
# contracts.md#contract-execution-entry-points
#
# Independent references: the pin's recorded refusals
# (fixtures/fold-entry/refusals.csv; PROVENANCE.md there) and literals.

test_that("ledgr_run refuses an empty run_id and non-list params before any run row", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(A = c(10, 11, 12))), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  called <- new.env()
  called$n <- 0L
  withCallingHandlers({
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      signalCondition(structure(list(),
        class = c("strategy_called", "condition")))
      ctx$hold()
    }, opening = ledgr::ledgr_opening(cash = 5000), cost_model = ledgr::ledgr_cost_zero())
    pin <- fixture_table("fold-entry", "refusals.csv")
    expect_recorded <- function(expr, id) {
      refused <- tryCatch(expr, error = identity)
      expect_identical(c(paste(class(refused), collapse = "/"), conditionMessage(refused)),
                       unlist(pin[pin$id == id, c("class", "message")], use.names = FALSE), label = id)
    }
    expect_recorded(ledgr::ledgr_run(exp, run_id = ""), "run_id_empty")
    # Native admission retains the argument error and identifies the role and path.
    err <- expect_error(ledgr::ledgr_run(exp, params = "bad", run_id = "bad-params"),
                        "Use a plain named list, or list() for no settings.", fixed = TRUE,
                        class = "ledgr_invalid_parameter_value")
    expect_s3_class(err, "ledgr_invalid_strategy_params")
    expect_s3_class(err, "ledgr_invalid_args")
    expect_identical(err$path, "params")
    expect_identical(called$n, 0L)
    expect_identical(nrow(ledgr::ledgr_run_list(snapshot)), 0L)
  }, strategy_called = function(event) {
    called$n <- called$n + 1L })
})

test_that("a run without params hands the strategy an empty list on every pulse", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(A = c(10, 11, 12))), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env()
  seen$params <- list()
  withCallingHandlers({
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      signalCondition(structure(list(value = params),
        class = c("decision_observed", "condition")))
      ctx$flat()
    }, opening = ledgr::ledgr_opening(cash = 1000), cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, run_id = "no-params")
    on.exit(close(bt), add = TRUE)
    expect_identical(seen$params, rep(list(list()), 3L))
  }, decision_observed = function(event) {
    seen$params[[length(seen$params) + 1L]] <- event$value })
})

test_that("a run on a subset universe of a sealed snapshot completes and stores its snapshot ID", {
  # BBB is a snapshot instrument without bars, outside the universe.
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12), CCC = c(30, 31, 32))),
    instruments_df = data.frame(instrument_id = c("AAA", "BBB", "CCC")), db_path = tempfile(fileext = ".duckdb"),
    snapshot_id = "subset_universe")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets[["AAA"]] <- 1
    targets
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, features = list(ledgr::ledgr_ind_sma(2)),
                                 universe = c("AAA", "CCC"), opening = ledgr::ledgr_opening(cash = 1000),
                                 cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "subset-run")
  on.exit(close(bt), add = TRUE)
  # One AAA bought on day 1 fills at day 2's open of 11.
  fills <- as.data.frame(ledgr::ledgr_results(bt, "fills"))
  expect_identical(list(fills$instrument_id, fills$price), list("AAA", 11))
  stored <- store_rows(snapshot$db_path, "SELECT status, snapshot_id FROM runs WHERE run_id = 'subset-run'")
  expect_identical(as.list(stored), list(status = "DONE", snapshot_id = "subset_universe"))
})

test_that("bar coverage is required from the executable start: an earlier gap runs, a later gap is refused", {
  # AAA and BBB on five days from 2020-01-01; BBB misses one day; the opening
  # date 2020-01-04 starts execution.
  coverage <- function(gap_day) {
    bars <- constant_bars(list(AAA = 101:105, BBB = 101:105))
    bars <- bars[!(bars$instrument_id == "BBB" & bars$ts_utc == as.POSIXct(gap_day, tz = "UTC")), ]
    snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
    withr::defer(ledgr::ledgr_snapshot_close(snapshot), envir = parent.frame())
    ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), universe = c("AAA", "BBB"),
                            opening = ledgr::ledgr_opening(cash = 1000, date = as.Date("2020-01-04")),
                            cost_model = ledgr::ledgr_cost_zero())
  }
  bt <- ledgr::ledgr_run(coverage("2020-01-02"), run_id = "gap-before-start")
  on.exit(close(bt), add = TRUE)
  equity <- as.data.frame(ledgr::ledgr_results(bt, "equity"))
  expect_identical(format(equity$ts_utc, "%Y-%m-%d", tz = "UTC"), c("2020-01-04", "2020-01-05"))
  expect_error(ledgr::ledgr_run(coverage("2020-01-05"), run_id = "gap-inside"), class = "LEDGR_SNAPSHOT_COVERAGE_ERROR")
})
