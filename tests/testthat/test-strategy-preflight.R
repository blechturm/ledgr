# contracts.md#contract-execution-preflight
# Admission through public entry points; the analyzer grammar belongs to
# contracts.md#contract-strategy-reproducibility.

test_that("Tier 1 and explicit Tier 2 replacements execute after a captured value refuses", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  tier1 <- function(ctx, params) c(AAA = 2)
  captured <- local({
    quantity <- 3
    function(ctx, params) c(AAA = quantity)
  })
  # LDG-3377 S4. Keep both quantities and make the former hidden input explicit.
  expect_error(ledgr::ledgr_experiment(snapshot, captured, opening = ledgr::ledgr_opening(1000),
    cost_model = ledgr::ledgr_cost_zero()), "quantity", class = "ledgr_strategy_tier3")
  tier2 <- function(ctx, params) c(AAA = tibble::tibble(q = as.numeric(params$quantity))$q)
  expect_identical(ledgr::ledgr_strategy_preflight(tier2)$tier, "tier_2")
  for (strategy in list(tier1, tier2)) {
    exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(1000),
      cost_model = ledgr::ledgr_cost_zero())
    run <- ledgr::ledgr_run(exp, params = list(quantity = "3"))
    on.exit(close(run), add = TRUE)
    expected <- if (identical(strategy, tier1)) 1004 else 1006
    expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), expected)
    expect_identical(ledgr::ledgr_sweep(exp, data.frame(quantity = "3"))$final_equity, expected)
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
    exp <- function() {
      ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(1000),
        cost_model = ledgr::ledgr_cost_zero())
    }
    expect_error(ledgr::ledgr_run(exp()), class = "ledgr_strategy_preflight_error")
    expect_error(ledgr::ledgr_sweep(exp(), data.frame(row.names = 1)), class = "ledgr_strategy_preflight_error")
  }
  expect_identical(nrow(ledgr::ledgr_run_list(snapshot)), 0L)
})
