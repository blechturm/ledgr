# contracts.md#contract-execution-preflight
# Admission through public entry points; the analyzer grammar belongs to
# contracts.md#contract-strategy-reproducibility.

test_that("Tier 1 and deterministic captured-value Tier 2 strategies execute", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  tier1 <- function(ctx, params) c(AAA = 2)
  tier2 <- local({
    quantity <- 3
    function(ctx, params) c(AAA = quantity)
  })
  for (strategy in list(tier1, tier2)) {
    exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(1000),
      cost_model = ledgr::ledgr_cost_zero())
    run <- ledgr::ledgr_run(exp)
    on.exit(close(run), add = TRUE)
    expected <- if (identical(strategy, tier1)) 1004 else 1006
    expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), expected)
    expect_identical(ledgr::ledgr_sweep(exp, data.frame(row.names = 1))$final_equity, expected)
    close(run)
  }
})

test_that("Tier 3 strategies refuse before run or sweep artifacts exist", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  forbidden <- list(
    function(ctx, params) {
      Sys.time()
      ctx$flat()
    },
    function(ctx, params) {
      Sys.getenv("HOME")
      ctx$flat()
    },
    function(ctx, params) {
      do.call("Sys.time", list())
      ctx$flat()
    },
    function(ctx, params) {
      assign("leak", 1, envir = .GlobalEnv)
      ctx$flat()
    },
    function(ctx, params) {
      attr(ctx, "secret") <- 99
      ctx$flat()
    })
  for (strategy in forbidden) {
    exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(1000),
      cost_model = ledgr::ledgr_cost_zero())
    expect_error(ledgr::ledgr_run(exp), class = "ledgr_strategy_preflight_error")
    expect_error(ledgr::ledgr_sweep(exp, data.frame(row.names = 1)), class = "ledgr_strategy_preflight_error")
  }
  expect_identical(nrow(ledgr::ledgr_run_list(snapshot)), 0L)
})
