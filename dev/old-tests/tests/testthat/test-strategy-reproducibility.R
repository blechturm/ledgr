# Reproducibility tiers and strategy preflight
# (contracts.md#contract-strategy-reproducibility): Tier 1 self-contained
# logic, Tier 2 package and captured-value dependencies with their worker
# disclosure, Tier 3 environment-dependent logic; and the stop before any
# execution (contracts.md#contract-execution-preflight).
#
# Reference: the preflight tier, dependency sets and notes written from each
# literal strategy.
# Negative: Tier 3 forms are not allowed and name their cause; a run refuses
# them with the pin's recorded class chain and literal message
# (fixtures/strategy-surface/refusals.csv) before writing a run row or calling
# the strategy; no public entry has a force override.
#
# Not tested here: the private-carrier and non-exported-name scans
# (test-strategy-private-context.R), the parallel ambient-RNG refusal in
# sweeps (test-execution-event-staging.R, LTB-1827) and the provenance tier a
# run stores (test-strategy-provenance.R).

testthat::test_that("preflight certifies self-contained strategies using base, recommended and exported ledgr calls as Tier 1, loading nothing", {
  ledgr_test_claim("LCL-0081", block = "LTB-1928", rule = "contract-strategy-reproducibility", kind = "reference")
  # The demo strategy is Tier 1, and classifying it loads no namespace; it
  # runs first so no earlier preflight has loaded one. covr instruments
  # closures, so the tier holds only at normal runtime.
  if (!(requireNamespace("covr", quietly = TRUE) && covr::in_covr())) {
    demo <- ledgr_demo_sma_crossover_strategy()
    namespaces_before <- loadedNamespaces()
    demo_preflight <- ledgr_strategy_preflight(demo)
    namespaces_after <- loadedNamespaces()
    testthat::expect_identical(demo_preflight$tier, "tier_1")
    testthat::expect_true(demo_preflight$allowed)
    testthat::expect_identical(demo_preflight$unresolved_symbols, character())
    testthat::expect_setequal(namespaces_after, namespaces_before)
  }

  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets["TEST_A"] <- params$qty
    targets
  }

  preflight <- ledgr_strategy_preflight(strategy)
  testthat::expect_s3_class(preflight, "ledgr_strategy_preflight")
  testthat::expect_identical(preflight$tier, "tier_1")
  testthat::expect_true(preflight$allowed)
  testthat::expect_identical(preflight$unresolved_symbols, character())
  testthat::expect_identical(preflight$package_dependencies, character())
  testthat::expect_identical(preflight$qualified_package_dependencies, character())
  testthat::expect_identical(preflight$attached_package_dependencies, character())
  testthat::expect_identical(preflight$worker_dependencies$require_namespace, character())
  testthat::expect_identical(preflight$worker_dependencies$attach, character())

  helpers <- function(ctx, params) {
    values <- c(1, 2, 3)
    signal <- ledgr_signal_return(ctx, lookback = params$lookback)
    selected <- ledgr_select_top(signal, n = 1)
    weights <- ledgr_weight_equal(selected)
    if (ledgr_passed_warmup(c(x = stats::sd(values)))) {
      return(ledgr_target_rebalance(ctx, weights = weights, invest_fraction = 0.5))
    }
    ctx$flat()
  }
  helpers_preflight <- ledgr_strategy_preflight(helpers)
  testthat::expect_identical(helpers_preflight$tier, "tier_1")
  testthat::expect_true(helpers_preflight$allowed)
  testthat::expect_identical(helpers_preflight$unresolved_symbols, character())
  testthat::expect_identical(helpers_preflight$package_dependencies, character())

  # Priority-package resolution stops at the first package that has the symbol.
  checked <- character()
  testthat::with_mocked_bindings(
    testthat::expect_true(
      ledgr_strategy_symbol_is_tier1("synthetic_priority_symbol")
    ),
    ledgr_strategy_priority_packages = function() c("first", "second"),
    ledgr_strategy_priority_package_has_symbol = function(package, symbol) {
      checked <<- c(checked, package)
      identical(package, "first")
    },
    .package = "ledgr"
  )
  testthat::expect_identical(checked, "first")

})

testthat::test_that("qualified calls to packages outside the R distribution are Tier 2 namespace dependencies of workers", {
  ledgr_test_claim("LCL-1929", block = "LTB-1929", rule = "contract-strategy-reproducibility", kind = "reference")
  strategy <- function(ctx, params) {
    yyjsonr::write_json_str(
      list(qty = params$qty),
      opts = yyjsonr::opts_write_json(auto_unbox = TRUE)
    )
    ctx$flat()
  }

  preflight <- ledgr_strategy_preflight(strategy)
  testthat::expect_identical(preflight$tier, "tier_2")
  testthat::expect_true(preflight$allowed)
  testthat::expect_identical(preflight$package_dependencies, "yyjsonr")
  testthat::expect_identical(preflight$qualified_package_dependencies, "yyjsonr")
  testthat::expect_identical(preflight$attached_package_dependencies, character())
  testthat::expect_identical(preflight$worker_dependencies$require_namespace, "yyjsonr")
  testthat::expect_identical(preflight$worker_dependencies$attach, character())
  testthat::expect_identical(preflight$unresolved_symbols, character())
})

# Needs the optional TTR package for its captured function; review profile by
# maintainer decision (2026-12-02).
# ledgr-test-profile: review
testthat::test_that("an unqualified captured package function is Tier 2, attached on workers with a note", {
  ledgr_test_claim("LCL-1937", block = "LTB-1937", rule = "contract-strategy-reproducibility", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  unqualified <- local({
    SMA <- getExportedValue("TTR", "SMA")
    function(ctx, params) {
      SMA(c(1, 2, 3), n = 2)
      ctx$flat()
    }
  })
  attached <- ledgr_strategy_preflight(unqualified)
  testthat::expect_identical(attached$tier, "tier_2")
  testthat::expect_true(attached$allowed)
  testthat::expect_identical(attached$unresolved_symbols, character())
  testthat::expect_identical(attached$package_dependencies, "TTR")
  testthat::expect_identical(attached$qualified_package_dependencies, character())
  testthat::expect_identical(attached$attached_package_dependencies, "TTR")
  testthat::expect_identical(attached$worker_dependencies$require_namespace, character())
  testthat::expect_identical(attached$worker_dependencies$attach, "TTR")
  testthat::expect_true(any(grepl("parallel workers must attach", attached$notes, fixed = TRUE)))
})

testthat::test_that("resolved captured values, mutable environments and the signal wrapper are Tier 2 with a note naming them", {
  ledgr_test_claim("LCL-1930", block = "LTB-1930", rule = "contract-strategy-reproducibility", kind = "reference")
  local({
    qty <- 1
    strategy <- function(ctx, params) {
      targets <- ctx$flat()
      targets["TEST_A"] <- qty
      targets
    }

    preflight <- ledgr_strategy_preflight(strategy)
    testthat::expect_identical(preflight$tier, "tier_2")
    testthat::expect_true(preflight$allowed)
    testthat::expect_identical(preflight$unresolved_symbols, character())
    testthat::expect_true(any(grepl("qty", preflight$notes, fixed = TRUE)))
  })

  local({
    threshold <- 100
    strategy <- function(ctx, params) {
      targets <- ctx$flat()
      if (threshold > 0) {
        targets["TEST_A"] <- params$qty
      }
      targets
    }

    preflight <- ledgr_strategy_preflight(strategy)
    testthat::expect_identical(preflight$tier, "tier_2")
    testthat::expect_true(preflight$allowed)
    testthat::expect_true(any(grepl("threshold", preflight$notes, fixed = TRUE)))
  })

  external_env <- new.env(parent = emptyenv())
  external_env$qty <- 1
  mutable <- function(ctx, params) {
    targets <- ctx$flat()
    targets["TEST_A"] <- external_env$qty
    targets
  }
  mutable_preflight <- ledgr_strategy_preflight(mutable)
  testthat::expect_identical(mutable_preflight$tier, "tier_2")
  testthat::expect_true(mutable_preflight$allowed)
  testthat::expect_true(any(grepl("external_env", mutable_preflight$notes, fixed = TRUE)))
  testthat::expect_true(any(grepl("mutated externally", mutable_preflight$notes, fixed = TRUE)))

  wrapper <- ledgr_signal_strategy(function(ctx) c(TEST_A = "LONG"))
  wrapper_preflight <- ledgr_strategy_preflight(wrapper)
  testthat::expect_identical(wrapper_preflight$tier, "tier_2")
  testthat::expect_true(wrapper_preflight$allowed)
  testthat::expect_match(wrapper_preflight$reason, "ledgr_signal_strategy", fixed = TRUE)
  testthat::expect_identical(wrapper_preflight$unresolved_symbols, character())
})

testthat::test_that("unresolved helpers, forbidden nondeterministic calls, RNG mutation, global assignment and context mutation are Tier 3", {
  ledgr_test_claim("LCL-1931", block = "LTB-1931", rule = "contract-strategy-reproducibility", kind = "negative")
  my_helper <- function(ctx) ctx$flat()
  unresolved <- function(ctx, params) {
    my_helper(ctx)
  }
  preflight <- ledgr_strategy_preflight(unresolved)
  testthat::expect_identical(preflight$tier, "tier_3")
  testthat::expect_false(preflight$allowed)
  testthat::expect_identical(preflight$unresolved_symbols, "my_helper")
  testthat::expect_match(preflight$reason, "my_helper", fixed = TRUE)

  local({
    strategies <- list(
      Sys.time = function(ctx, params) {
        Sys.time()
        ctx$flat()
      },
      Sys.Date = function(ctx, params) {
        Sys.Date()
        ctx$flat()
      },
      Sys.getenv = function(ctx, params) {
        Sys.getenv("HOME")
        ctx$flat()
      }
    )

    for (name in names(strategies)) {
      preflight <- ledgr_strategy_preflight(strategies[[name]])
      testthat::expect_identical(preflight$tier, "tier_3", info = name)
      testthat::expect_false(preflight$allowed, info = name)
      testthat::expect_match(preflight$reason, name, fixed = TRUE, info = name)
      testthat::expect_match(preflight$reason, "forbidden nondeterministic", fixed = TRUE, info = name)
    }
  })

  # do.call indirection to a forbidden call.
  local({
    strategies <- list(
      `do.call("Sys.time")` = function(ctx, params) {
        do.call("Sys.time", list())
        ctx$flat()
      },
      `do.call(Sys.time)` = function(ctx, params) {
        do.call(Sys.time, list())
        ctx$flat()
      },
      `do.call("Sys.Date")` = function(ctx, params) {
        do.call("Sys.Date", list())
        ctx$flat()
      },
      `do.call("Sys.getenv")` = function(ctx, params) {
        do.call("Sys.getenv", list("HOME"))
        ctx$flat()
      },
      `do.call("get")` = function(ctx, params) {
        do.call("get", list("HOME"))
        ctx$flat()
      },
      `do.call("eval")` = function(ctx, params) {
        do.call("eval", list(quote(1 + 1)))
        ctx$flat()
      },
      `do.call("assign")` = function(ctx, params) {
        do.call("assign", list("x", 1, envir = .GlobalEnv))
        ctx$flat()
      }
    )

    for (label in names(strategies)) {
      preflight <- ledgr_strategy_preflight(strategies[[label]])
      testthat::expect_identical(preflight$tier, "tier_3", info = label)
      testthat::expect_false(preflight$allowed, info = label)
      testthat::expect_match(preflight$reason, "do.call", fixed = TRUE, info = label)
    }
  })

  # RNG state mutation.
  seeding <- function(ctx, params) {
    set.seed(1)
    ctx$flat()
  }
  seeding_preflight <- ledgr_strategy_preflight(seeding)
  testthat::expect_identical(seeding_preflight$tier, "tier_3")
  testthat::expect_false(seeding_preflight$allowed)
  testthat::expect_match(seeding_preflight$reason, "set.seed", fixed = TRUE)
  strategy_kind <- function(ctx, params) {
    base::RNGkind("Mersenne-Twister")
    ctx$flat()
  }
  preflight_kind <- ledgr_strategy_preflight(strategy_kind)
  testthat::expect_identical(preflight_kind$tier, "tier_3")
  testthat::expect_false(preflight_kind$allowed)
  testthat::expect_match(preflight_kind$reason, "RNGkind", fixed = TRUE)

  # Global assignment.
  local({
    strategy <- function(ctx, params) {
      counter <<- counter + 1
      ctx$flat()
    }

    preflight <- ledgr_strategy_preflight(strategy)
    testthat::expect_identical(preflight$tier, "tier_3")
    testthat::expect_false(preflight$allowed)
    testthat::expect_match(preflight$reason, "<<-", fixed = TRUE)

    lhs_only <- function(ctx, params) {
      global_probe_value <<- 1
      ctx$flat()
    }
    lhs_preflight <- ledgr_strategy_preflight(lhs_only)
    testthat::expect_identical(lhs_preflight$tier, "tier_3")
    testthat::expect_false(lhs_preflight$allowed)
    testthat::expect_match(lhs_preflight$reason, "<<-", fixed = TRUE)
    testthat::expect_false("global_probe_value" %in% lhs_preflight$unresolved_symbols)
  })

  # Context attribute mutation.
  local({
    strategy <- function(ctx, params) {
      attr(ctx, "secret") <- 1
      ctx$flat()
    }

    preflight <- ledgr_strategy_preflight(strategy)
    testthat::expect_identical(preflight$tier, "tier_3")
    testthat::expect_false(preflight$allowed)
    testthat::expect_match(preflight$reason, "attr(ctx", fixed = TRUE)
    testthat::expect_match(preflight$reason, "context mutation", fixed = TRUE)
  })
})

testthat::test_that("ambient RNG draws are Tier 2 with a note, not certified Tier 1", {
  ledgr_test_claim("LCL-1932", block = "LTB-1932", rule = "contract-strategy-reproducibility", kind = "reference")
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    if (stats::runif(1) > 0.5) {
      targets["TEST_A"] <- 1
    }
    targets
  }

  preflight <- ledgr_strategy_preflight(strategy)
  testthat::expect_identical(preflight$tier, "tier_2")
  testthat::expect_true(preflight$allowed)
  testthat::expect_identical(preflight$unresolved_symbols, character())
  testthat::expect_identical(preflight$ambient_rng_symbols, "runif")
  testthat::expect_true(ledgr:::ledgr_strategy_preflight_uses_ambient_rng(preflight))
  testthat::expect_true(any(grepl("Ambient RNG", preflight$notes, fixed = TRUE)))
})

# Five refused runs on one snapshot; kept outside the ordinary lanes by the accepted disposition.
# ledgr-test-profile: heavy_protocol
testthat::test_that("ledgr_run refuses Tier 3 strategies before writing a run row or calling the strategy", {
  ledgr_test_claim("LCL-1933", block = "LTB-1933", rule = "contract-execution-preflight", kind = "negative")
  db_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(db_path), add = TRUE)

  snapshot <- ledgr_snapshot_from_df(test_bars, db_path = db_path)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  # Each refusal is the pin's recorded class chain and literal message, never
  # a config nondeterminism error.
  refused <- function(strategy, run_id, id) {
    exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())
    err <- testthat::capture_error(ledgr_run(exp, params = list(), run_id = run_id))
    testthat::expect_false(inherits(err, "ledgr_config_non_deterministic"), info = run_id)
    ledgr_test_expect_refusal("strategy-surface", id, stop(err))
  }

  my_helper <- function(ctx) ctx$flat()
  refused(function(ctx, params) my_helper(ctx), "tier-3-run", "tier3_user_helper")
  refused(function(ctx, params) {
    Sys.time()
    ctx$flat()
  }, "sys-time-tier-3-run", "tier3_sys_time")
  refused(function(ctx, params) {
    do.call("Sys.time", list())
    ctx$flat()
  }, "do-call-tier-3-run", "tier3_do_call")
  refused(function(ctx, params) {
    attr(ctx, "secret") <- 1
    ctx$flat()
  }, "attr-ctx-tier-3-run", "tier3_context_attribute")
  counter <- 0L
  refused(function(ctx, params) {
    counter <<- counter + 1L
    ctx$flat()
  }, "global-assign-tier-3-run", "tier3_global_assignment")
  testthat::expect_identical(counter, 0L)

  opened <- ledgr_test_open_duckdb(db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  rows <- DBI::dbGetQuery(opened$con, "SELECT run_id FROM runs")
  testthat::expect_equal(nrow(rows), 0L)
})

testthat::test_that("neither ledgr_run nor ledgr_strategy_preflight offers a force override", {
  ledgr_test_claim("LCL-1938", block = "LTB-1938", rule = "contract-strategy-reproducibility", kind = "negative")
  testthat::expect_false("force" %in% names(formals(ledgr_run)))
  testthat::expect_false("force" %in% names(formals(ledgr_strategy_preflight)))
})
