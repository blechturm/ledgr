# Reproducibility and preflight: the tiers and the preflight result, the
# best-effort refusal of private context access, the stop before any side
# effect, pulse-seed rule 2 and its markers, the pinned RNG kind, and the
# caller's RNG around ledgr's work and the user code it runs.
# contracts.md#contract-strategy-reproducibility
#
# Independent references: hand-written strategies of known tier; the golden
# pulse-seed table (fixtures/pulse-seed-v2-golden.csv: exact Python
# integers, never generated from ledgr; provenance in LDG-3159's evidence in
# inst/design/ledgr_v0_2_3_spec_packet/tickets.yml); the pin's recorded
# refusals (fixtures/strategy-surface/refusals.csv,
# fixtures/fold-pulse-seeds/refusals.csv) and restart run
# (fixtures/fold-pulse-seeds/restart-*.csv; PROVENANCE.md there); an
# untouched session's next draws.

# AAA and BBB on six daily bars from 2020-01-01 (closes 10 + k and 20 + k).
seed_snapshot <- function() {
  ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = 10 + 1:6, BBB = 20 + 1:6)), db_path = tempfile(fileext = ".duckdb"))
}

seed_experiment <- function(snapshot, strategy, ...) {
  ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1e5),
                          cost_model = ledgr::ledgr_cost_zero(), ...)
}

# The caller's RNG kind, .Random.seed (NULL when absent) and next two draws
# (none when the seed is absent, since R then seeds itself from the clock)
# after `code` runs from the caller state `state` ("mt": seed 123 under
# Mersenne-Twister; "lecuyer": seed 123 under L'Ecuyer-CMRG; "absent": no
# .Random.seed under L'Ecuyer-CMRG). Without `code` it is the untouched
# session's state. The caller's kind and seed are restored afterwards.
caller_rng <- function(state, code = NULL) {
  withr::local_preserve_seed()
  old_kind <- RNGkind()
  on.exit(RNGkind(old_kind[[1L]], old_kind[[2L]], old_kind[[3L]]), add = TRUE)
  if (state == "mt") set.seed(123L, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
  if (state != "mt") set.seed(123L, kind = "L'Ecuyer-CMRG", normal.kind = "Inversion", sample.kind = "Rejection")
  if (state == "absent") rm(".Random.seed", envir = globalenv())
  if (!is.null(code)) code()
  seed <- if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) get(".Random.seed", envir = globalenv())
  list(kind = RNGkind(), seed = seed, draws = if (!is.null(seed)) c(stats::runif(1L), sample(10L, 1L)))
}

test_that("the preflight result has its contracted fields, and ledgr's exported helpers and base calls are Tier 1", {
  pipeline <- function(ctx, params) {
    score <- ledgr::ledgr_signal_return(ctx, 5)
    picked <- ledgr::ledgr_select_top(score, 1, within = ctx$buyable)
    if (!ledgr_passed_warmup(c(x = stats::sd(c(1, 2))))) return(ctx$hold())
    ledgr_target_rebalance(ctx, weights = ledgr_weight_equal(picked), capital_base = "total_equity")
  }
  for (strategy in list(ledgr::ledgr_demo_sma_crossover_strategy(), pipeline)) {
    result <- ledgr::ledgr_strategy_preflight(strategy)
    expect_s3_class(result, "ledgr_strategy_preflight")
    expect_true(all(c("tier", "allowed", "reason", "unresolved_symbols", "package_dependencies", "ambient_rng_symbols",
                      "notes") %in% names(result)))
    expect_identical(result$tier, "tier_1")
    expect_true(result$allowed)
    expect_identical(result$unresolved_symbols, character())
    expect_identical(result$package_dependencies, character())
    expect_identical(result$worker_dependencies$require_namespace, character())
    expect_false("attach" %in% names(result$worker_dependencies))
  }
})

test_that("outside packages require versions, captures refuse and signals inherit the inner tier", {
  qualified <- ledgr::ledgr_strategy_preflight(function(ctx, params) {
    digest::digest(list(a = 1))
    ctx$flat()
  })
  expect_identical(qualified$tier, "tier_2")
  expect_true(qualified$allowed)
  expect_identical(qualified$package_dependencies, "digest")
  expect_identical(qualified$qualified_package_dependencies, "digest")
  expect_identical(qualified$worker_dependencies$require_namespace, "digest")
  expect_false("attached_package_dependencies" %in% names(qualified))
  expect_identical(qualified$requirements$digest, as.character(getNamespaceVersion("digest")))

  threshold <- 100
  captured <- ledgr::ledgr_strategy_preflight(function(ctx, params) ctx$flat() + (threshold > 0))
  expect_identical(captured$tier, "tier_3")
  expect_true(any(grepl("threshold", captured$reason, fixed = TRUE)))
  external_env <- new.env()
  external_env$offset <- 0
  mutable <- ledgr::ledgr_strategy_preflight(function(ctx, params) ctx$flat() + external_env$offset)
  expect_identical(mutable$tier, "tier_3")
  expect_true(any(grepl("external_env", mutable$reason, fixed = TRUE)))
  wrapped <- ledgr::ledgr_strategy_preflight(ledgr::ledgr_signal_strategy(function(ctx, params) c(AAA = "LONG")))
  expect_identical(wrapped$tier, "tier_1")
  expect_match(wrapped$reason, "ledgr_signal_strategy", fixed = TRUE)
})

test_that("an unqualified captured package function refuses and names its explicit remedy", {
  skip_if_not_installed("TTR")
  SMA <- getExportedValue("TTR", "SMA")
  result <- ledgr::ledgr_strategy_preflight(function(ctx, params) {
    SMA(c(1, 2, 3), n = 2)
    ctx$flat()
  })
  expect_identical(result$tier, "tier_3")
  expect_false(result$allowed)
  expect_match(result$reason, "TTR::SMA", fixed = TRUE)
  expect_false("attached_package_dependencies" %in% names(result))
  expect_false("attach" %in% names(result$worker_dependencies))
  fixed <- ledgr::ledgr_strategy_preflight(function(ctx, params) {
    TTR::SMA(c(1, 2, 3), n = 2)
    ctx$flat()
  })
  expect_identical(fixed$tier, "tier_2")
  expect_identical(fixed$worker_dependencies$require_namespace, "TTR")
  expect_identical(result$qualified_package_dependencies, character())
})

test_that("unresolved helpers, forbidden calls, RNG mutation, global assignment and context mutation are Tier 3, naming the cause", {
  my_helper <- function(ctx) ctx$flat()
  cases <- list(
    my_helper = function(ctx, params) my_helper(ctx),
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
    },
    do.call = function(ctx, params) {
      do.call("eval", list(quote(1)))
      ctx$flat()
    },
    set.seed = function(ctx, params) {
      set.seed(1)
      ctx$flat()
    },
    RNGkind = function(ctx, params) {
      base::RNGkind("Mersenne-Twister")
      ctx$flat()
    },
    "<<-" = function(ctx, params) {
      counter <<- 1
      ctx$flat()
    },
    "attr(ctx" = function(ctx, params) {
      attr(ctx, "secret") <- 1
      ctx$flat()
    })
  for (cause in names(cases)) {
    result <- ledgr::ledgr_strategy_preflight(cases[[cause]])
    expect_identical(result$tier, "tier_3", label = cause)
    expect_false(result$allowed, label = cause)
    expect_match(result$reason, cause, fixed = TRUE, label = cause)
  }
  expect_identical(ledgr::ledgr_strategy_preflight(cases$my_helper)$unresolved_symbols, "my_helper")
  # The assigned global is not reported as unresolved.
  expect_identical(ledgr::ledgr_strategy_preflight(cases[["<<-"]])$unresolved_symbols, character())
})

test_that("ambient draws are Tier 2 with their symbols named, not Tier 1", {
  result <- ledgr::ledgr_strategy_preflight(function(ctx, params) {
    if (stats::runif(1) > 0.5) ctx$flat() else ctx$hold()
  })
  expect_identical(result$tier, "tier_2")
  expect_true(result$allowed)
  expect_identical(result$ambient_rng_symbols, "runif")
  expect_identical(result$unresolved_symbols, character())
})

test_that("preflight refuses each route to private context carriers, ledgr internals and environments, and keeps data names Tier 1", {
  # Each refused strategy with a fragment its reason must contain.
  refused <- list(
    "$.history" = function(ctx, params) {
      bars <- ctx$.history
      ctx$hold()
    },
    "[[\".history\"]]" = function(ctx, params) {
      view <- ctx[[".history"]]
      ctx$hold()
    },
    "[\".pulse_lookup\"]" = function(ctx, params) {
      lookup <- ctx[".pulse_lookup"]
      ctx$hold()
    },
    "@.notes" = function(ctx, params) {
      notes <- ctx@.notes
      ctx$hold()
    },
    "$.notes" = function(ctx, params) {
      ctx$.notes <- NULL
      ctx$hold()
    },
    "\".history\"" = function(ctx, params) {
      view <- getElement(ctx, ".history")
      ctx$hold()
    },
    ".feature_vector" = function(ctx, params) {
      field <- quote(.feature_vector)
      ctx$hold()
    },
    "ledgr:::ledgr_history_context_view (not exported)" = function(ctx, params) {
      view <- ledgr:::ledgr_history_context_view(ctx)
      ctx$hold()
    },
    "environment()" = function(ctx, params) {
      env <- environment(ctx$hold)
      ctx$hold()
    },
    "base::environment()" = function(ctx, params) {
      env <- base::environment(ctx$hold)
      ctx$hold()
    },
    "parent.frame()" = function(ctx, params) {
      caller <- parent.frame()
      ctx$hold()
    },
    "sys.function()" = function(ctx, params) {
      self <- sys.function()
      ctx$hold()
    },
    "asNamespace()" = function(ctx, params) {
      ns <- asNamespace("ledgr")
      ctx$hold()
    },
    "utils::getFromNamespace()" = function(ctx, params) {
      f <- utils::getFromNamespace("ledgr_history_context_view", "ledgr")
      ctx$hold()
    },
    "mget()" = function(ctx, params) {
      found <- mget("x", envir = baseenv())
      ctx$hold()
    },
    "rlang::fn_env()" = function(ctx, params) {
      env <- rlang::fn_env(ctx$hold)
      ctx$hold()
    },
    "\"environment\"" = function(ctx, params) {
      envs <- lapply(list(ctx$hold), "environment")
      ctx$hold()
    },
    "$environment" = function(ctx, params) {
      env <- baseenv()$environment(ctx$hold)
      ctx$hold()
    },
    "body<-()" = function(ctx, params) {
      f <- ctx$hold
      body(f) <- quote(1)
      ctx$hold()
    },
    "base::formals<-()" = function(ctx, params) {
      f <- ctx$hold
      base::formals(f) <- alist(x = )
      ctx$hold()
    },
    "as.function()" = function(ctx, params) {
      g <- as.function(alist(x = , x))
      ctx$hold()
    },
    "unserialize()" = function(ctx, params) {
      g <- unserialize(serialize(ctx$hold, NULL))
      ctx$hold()
    },
    "substitute(<expr>, <env>)" = function(ctx, params) {
      v <- substitute(x, list(x = 1))
      ctx$hold()
    },
    "bquote(<expr>, where = <env>)" = function(ctx, params) {
      v <- bquote(.(x), where = list2env(list(x = 1)))
      ctx$hold()
    })
  for (fragment in names(refused)) {
    result <- ledgr::ledgr_strategy_preflight(refused[[fragment]])
    expect_identical(result$tier, "tier_3", label = fragment)
    expect_match(result$reason, "Strategy reaches private context internals:", fixed = TRUE, label = fragment)
    expect_match(result$reason, fragment, fixed = TRUE, label = fragment)
  }

  # SR6. A string supplied as a function refuses, the same string as data passes.
  expect_identical(ledgr::ledgr_strategy_preflight(function(ctx, params) {
    s <- list(list(environment = "x"))
    labels <- sapply(s, "[[", "environment")
    ctx$flat() + 0 * length(labels)
  })$tier, "tier_3")
  # Names that are data keep Tier 1.
  data_names <- list(
    fitted = function(ctx, params) {
      fit <- list(.fitted = c(AAA = 1))
      ctx$flat() + fit$.fitted[["AAA"]] * 0
    },
    column = function(ctx, params) {
      d <- data.frame(environment = c("a", "b"), value = c(1, 2))
      totals <- tapply(d$value, d$environment, sum)
      ctx$flat() + 0 * length(totals)
    },
    labels = function(ctx, params) {
      s <- list(list(environment = "x"))
      labels <- sapply(s, `[[`, "environment")
      ctx$flat() + 0 * length(labels)
    },
    own_name = function(ctx, params) {
      config_hash <- "mine"
      ctx$flat() + 0 * nchar(config_hash)
    },
    history = function(ctx, params) {
      x <- ledgr::ledgr_history_matrix(ctx, bar = "close", lookback = 2)
      ctx$flat() + 0 * length(x)
    })
  for (name in names(data_names)) {
    expect_identical(ledgr::ledgr_strategy_preflight(data_names[[name]])$tier, "tier_1", label = name)
  }
})

test_that("a run, a sweep and a walk-forward refuse a Tier 3 strategy as recorded before any run row or strategy call", {
  snapshot <- seed_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  my_helper <- function(ctx) ctx$flat()
  counter <- 0L
  cases <- list(
    tier3_user_helper = function(ctx, params) my_helper(ctx),
    tier3_sys_time = function(ctx, params) {
      Sys.time()
      ctx$flat()
    },
    tier3_do_call = function(ctx, params) {
      do.call("Sys.time", list())
      ctx$flat()
    },
    tier3_context_attribute = function(ctx, params) {
      attr(ctx, "secret") <- 1
      ctx$flat()
    },
    tier3_global_assignment = function(ctx, params) {
      counter <<- counter + 1L
      ctx$flat()
    })
  for (id in names(cases)) {
    # LDG-3377. Admission moves to construction and names the concrete hazard.
    exp <- function() seed_experiment(snapshot, cases[[id]])
    detail <- c(tier3_user_helper = "my_helper", tier3_sys_time = "Sys.time",
                tier3_do_call = "do.call", tier3_context_attribute = "attr(ctx",
                tier3_global_assignment = "<<-")
    refusal <- refusal_of(ledgr::ledgr_run(exp(), params = list()))
    expect_identical(refusal[[1]], refusal_record("strategy-surface", id)[[1]], label = id)
    expect_match(refusal[[2]], detail[[id]], fixed = TRUE, label = id)
    refused <- tryCatch(ledgr::ledgr_sweep(exp(), ledgr::ledgr_strategy_grid(k = 1:2)), error = identity)
    expect_s3_class(refused, "ledgr_strategy_tier3")
  }
  exp <- function() seed_experiment(snapshot, cases$tier3_global_assignment)
  folds <- ledgr::ledgr_folds_rolling(start = "2020-01-01", end = "2020-01-06", train_window = "3 days",
                                      test_window = "2 days")
  walked <- tryCatch(ledgr::ledgr_walk_forward(exp(), ledgr::ledgr_strategy_grid(k = 1:2), folds,
                                               ledgr::ledgr_rule_argmax("total_return"), seed = 1L), error = identity)
  expect_s3_class(walked, "ledgr_strategy_tier3")
  expect_identical(counter, 0L)
  expect_identical(ledgr::ledgr_run_list(snapshot)$run_id, character())
  # No public entry offers an override.
  expect_error(ledgr::ledgr_run(exp(), force = TRUE))
})

test_that("a sweep with two workers refuses a strategy that draws with runif", {
  snapshot <- seed_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- seed_experiment(snapshot, function(ctx, params) {
    targets <- ctx$flat()
    targets[["AAA"]] <- if (stats::runif(1) > 0.5) 1 else 0
    targets
  })
  expect_error(ledgr::ledgr_sweep(exp, ledgr::ledgr_strategy_grid(k = 1:2), workers = 2L),
               class = "ledgr_strategy_ambient_rng_parallel")
})

test_that("pulse-seed rule 2 reproduces the golden table and refuses malformed seeds and pulse indices", {
  golden <- utils::read.csv(testthat::test_path("fixtures", "pulse-seed-v2-golden.csv"),
                            colClasses = c("numeric", "numeric", "integer"))
  for (s in unique(golden$execution_seed)) {
    rows <- golden[golden$execution_seed == s, ]
    expect_identical(ledgr:::ledgr_pulse_seeds(s, rows$pulse_idx), rows$pulse_seed, label = s)
  }
  expect_identical(ledgr:::ledgr_pulse_seeds(7L, 1:3), c(373418371L, 879019655L, 530954868L))
  expect_null(ledgr:::ledgr_pulse_seeds(NULL, 1:3))
  for (bad in list(-2147483648, NA_integer_, 1.5)) {
    expect_error(ledgr:::ledgr_pulse_seeds(bad, 1L), class = "ledgr_invalid_args")
  }
  for (bad in list(0L, -1L, 1.5, NA, 2147483648, c(1, Inf), "1")) {
    expect_error(ledgr:::ledgr_pulse_seeds(7L, bad), class = "ledgr_invalid_args")
  }
})

test_that("a seeded run hands each pulse its rule-2 seed, an unseeded run NULL, and a window, a sweep and a promotion the same seeds by position", {
  snapshot <- seed_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env()
  withCallingHandlers({
    strategy <- function(ctx, params) {
      signalCondition(structure(list(key = paste(params$tag, ctx$ts_utc), value = if (is.null(ctx$pulse_seed)) NA_integer_ else ctx$pulse_seed),
        class = c("decision_observed", "condition")))
      ctx$flat()
    }
    seeds_of <- function(tag) {
      keys <- sort(grep(paste0("^", tag, " "), ls(seen), value = TRUE))
      unname(unlist(mget(keys, envir = seen)))
    }
    exp <- seed_experiment(snapshot, strategy)
    close(ledgr::ledgr_run(exp, params = list(tag = "straight"), run_id = "straight", seed = 7L))
    close(ledgr::ledgr_run(exp, params = list(tag = "unseeded"), run_id = "unseeded"))
    straight <- seeds_of("straight")
    expect_length(straight, 6L)
    expect_identical(straight[1:3], c(373418371L, 879019655L, 530954868L))
    expect_identical(seeds_of("unseeded"), rep(NA_integer_, 6L))

    # A run whose opening starts on day 3 has four pulses: positions 1 to 4.
    windowed <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1e5, date = "2020-01-03"),
                                        cost_model = ledgr::ledgr_cost_zero())
    close(ledgr::ledgr_run(windowed, params = list(tag = "window"), run_id = "window", seed = 7L))
    expect_identical(seeds_of("window"), straight[1:4])

    sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(only = list(strategy = list(tag = "sweep"))), seed = 7L)
    expect_identical(attr(sweep, "pulse_seed_contract"), "ledgr_seed_v2")
    candidate <- ledgr::ledgr_candidate(sweep, "only")
    expect_identical(candidate$provenance$pulse_seed_contract, "ledgr_seed_v2")
    close(ledgr::ledgr_run(exp, params = list(tag = "same_seed"), run_id = "same-seed", seed = candidate$execution_seed))
    expect_identical(seeds_of("sweep"), seeds_of("same_seed"))
    promoted <- ledgr::ledgr_promote(exp, candidate, run_id = "promoted")
    close(promoted)
    # The promotion runs the candidate's params, so it writes the sweep's keys again.
    expect_identical(seeds_of("sweep"), seeds_of("same_seed"))
    expect_identical(promoted$config$engine$seed, candidate$execution_seed)
    expect_identical(promoted$config$engine$pulse_seed_rule, 2L)
  }, decision_observed = function(event) {
    seen[[event$key]] <- event$value })
})

test_that("a fresh rerun of a failed seeded attempt restarts the seeded stream at pulse one, as the pin recorded", {
  run <- seeded_restart_run()
  expect_identical(run$status, c(first = "FAILED", rerun = "DONE"))
  fills <- run$fills[order(run$fills$event_seq, run$fills$action, method = "radix"), ]
  frozen <- fixture_table("fold-pulse-seeds", "restart-fills.csv", numeric = c("event_seq", "qty", "price", "fee", "realized_pnl"),
                          time = "ts_utc")
  for (k in names(frozen)) {
    have <- fills[[k]]
    if (is.numeric(frozen[[k]])) have <- as.numeric(have)
    if (is.character(frozen[[k]])) have <- as.character(have)
    expect_identical(have, frozen[[k]], label = paste("fills", k))
  }
  equity <- run$equity[order(run$equity$ts_utc), ]
  frozen <- fixture_table("fold-pulse-seeds", "restart-equity-curve.csv", numeric = c("cash", "positions_value", "equity"),
                          time = "ts_utc")
  for (k in names(frozen)) expect_identical(equity[[k]], frozen[[k]], label = paste("equity", k))
})

test_that("a seeded config records pulse-seed rule 2, an unseeded one none, and another rule refuses as recorded", {
  snapshot <- seed_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- seed_experiment(snapshot, function(ctx, params) ctx$flat())
  seeded <- ledgr::ledgr_run(exp, run_id = "seeded", seed = 5L)
  config <- unclass(seeded$config)
  close(seeded)
  expect_identical(config$engine$pulse_seed_rule, 2L)
  expect_identical(config$engine$seed, 5L)
  unseeded <- ledgr::ledgr_run(exp, run_id = "unseeded")
  expect_false("pulse_seed_rule" %in% names(unclass(unseeded$config)$engine))
  close(unseeded)

  expect_error(ledgr:::ledgr_validate_config(config), NA)
  config$engine$pulse_seed_rule <- 1L
  expect_identical(refusal_of(ledgr:::ledgr_validate_config(config)), refusal_record("fold-pulse-seeds", "seed_rule_1"))
  config$engine["pulse_seed_rule"] <- NULL
  expect_identical(refusal_of(ledgr:::ledgr_validate_config(config)), refusal_record("fold-pulse-seeds", "seed_rule_null"))
})

test_that("promotion refuses a sweep candidate with an old or missing seed marker before any run", {
  snapshot <- seed_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- seed_experiment(snapshot, function(ctx, params) ctx$flat())
  candidate <- ledgr::ledgr_candidate(ledgr::ledgr_sweep(exp, ledgr::ledgr_strategy_grid(k = 1L), seed = 7L), 1L)
  for (marker in list("ledgr_seed_v1", NULL)) {
    stale <- candidate
    stale$provenance["pulse_seed_contract"] <- list(marker)
    refused <- tryCatch(ledgr::ledgr_promote(exp, stale, run_id = "stale"), error = identity)
    expect_s3_class(refused, "ledgr_seed_rule_mismatch")
    expect_s3_class(refused, "ledgr_invalid_args")
  }
  expect_identical(ledgr::ledgr_run_list(snapshot)$run_id, character())
})

test_that("ledgr restores the caller's RNG kind, seed and next draws around its exports, seeded or not", {
  snapshot <- seed_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  draws <- function(ctx, params) {
    targets <- ctx$flat()
    targets[["AAA"]] <- if (stats::runif(1) > 0.5) 1 else 0
    targets
  }
  exp <- seed_experiment(snapshot, draws, features = list(ledgr::ledgr_ind_sma(2)))
  n <- 0L
  calls <- list(
    sweep_review = function() {
      sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_strategy_grid(k = 1:2))
      ledgr::ledgr_sweep_review(sweep, rank_by = stats::runif(length(candidate_id)))
    },
    indicator_test = function() {
      dev <- ledgr::ledgr_indicator_dev(snapshot, "AAA", "2020-01-03T00:00:00Z", lookback = 2)
      on.exit(close(dev), add = TRUE)
      invisible(capture.output(dev$test(function(window) stats::runif(1))))
    },
    indicator_dates = function() {
      dev <- ledgr::ledgr_indicator_dev(snapshot, "AAA", "2020-01-03T00:00:00Z", lookback = 2)
      on.exit(close(dev), add = TRUE)
      invisible(capture.output(dev$test_dates(function(window) stats::runif(1),
        c("2020-01-03T00:00:00Z", "2020-01-04T00:00:00Z"))))
    },
    run_unseeded = function() close(ledgr::ledgr_run(exp, run_id = paste0("r", n <<- n + 1L))),
    run_seeded = function() close(ledgr::ledgr_run(exp, run_id = paste0("r", n <<- n + 1L), seed = 3L)),
    sweep_seeded = function() ledgr::ledgr_sweep(exp, ledgr::ledgr_strategy_grid(k = 1:2), seed = 9L),
    sweep_unseeded = function() ledgr::ledgr_sweep(exp, ledgr::ledgr_strategy_grid(k = 1:2)),
    precompute = function() ledgr::ledgr_precompute_features(exp, ledgr::ledgr_strategy_grid(k = 1L)),
    pulse_snapshot = function() ledgr::ledgr_pulse_snapshot(exp, ts_utc = "2020-01-03T00:00:00Z"),
    sim_bars = function() ledgr::ledgr_sim_bars(n_instruments = 2, n_days = 5, seed = 3),
    snapshot_from_df = function() {
      ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(constant_bars(list(X = c(1, 2))), db_path = tempfile(fileext = ".duckdb")))
    },
    # A draw is no valid filter: the refusal still restores the caller.
    grid_filter = function() try(ledgr::ledgr_strategy_grid(k = 1:3, .filter = runif(1) > 0), silent = TRUE),
    failing_run = function() {
      try(ledgr::ledgr_run(seed_experiment(snapshot, function(ctx, params) stop("boom")), run_id = paste0("r", n <<- n + 1L),
                           seed = 3L), silent = TRUE)
    },
    interrupted_run = function() {
      tryCatch(ledgr::ledgr_run(seed_experiment(snapshot, function(ctx, params) rlang::interrupt()),
                                run_id = paste0("r", n <<- n + 1L)), interrupt = function(e) NULL)
    })
  for (state in c("mt", "lecuyer", "absent")) {
    untouched <- caller_rng(state)
    for (call in names(calls)) {
      expect_identical(caller_rng(state, calls[[call]]), untouched, label = paste(state, call))
    }
  }
})

test_that("date and get are forbidden before run or sweep artifacts exist", {
  snapshot <- seed_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  for (strategy in list(function(ctx, params) {
    date()
    ctx$flat()
  }, function(ctx, params) {
    get("pi")
    ctx$flat()
  })) {
    result <- ledgr::ledgr_strategy_preflight(strategy)
    expect_identical(result$tier, "tier_3")
    expect_false(result$allowed)
    exp <- function() seed_experiment(snapshot, strategy)
    expect_error(ledgr::ledgr_run(exp()), class = "ledgr_strategy_tier3")
    expect_error(ledgr::ledgr_sweep(exp(), ledgr::ledgr_strategy_grid(k = 1L)), class = "ledgr_strategy_tier3")
  }
  expect_identical(ledgr::ledgr_run_list(snapshot)$run_id, character())
})

test_that("scheduled decisions retain seeds of their calendar positions across skipped pulses", {
  snapshot <- session_snapshot(list(AAA = c(10, 11, 12, 13)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env()
  withCallingHandlers({
    strategy <- function(ctx, params) {
      signalCondition(structure(list(key = ctx$ts_utc, value = ctx$pulse_seed),
        class = c("decision_observed", "condition")))
      ctx$hold()
    }
    exp <- ledgr::ledgr_experiment(snapshot, strategy,
      schedule = ledgr::ledgr_schedule_dates(as.Date(c("2021-01-04", "2021-01-06"))),
      opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
    close(ledgr::ledgr_run(exp, seed = 7L))
    expect_identical(sort(ls(seen)), c("2021-01-04T21:00:00Z", "2021-01-06T21:00:00Z"))
    expect_identical(unname(unlist(mget(sort(ls(seen)), seen))), c(373418371L, 530954868L))
  }, decision_observed = function(event) {
    seen[[event$key]] <- event$value })
})

test_that("seeded synthetic bars and PIT inputs pin their RNG kind independently of the caller", {
  generate <- function(kind) {
    withr::local_seed(123L, .rng_kind = kind)
    list(bars = ledgr::ledgr_sim_bars(n_instruments = 2, n_days = 4, seed = 7L),
      pit = ledgr::ledgr_sim_pit_inputs(c("AAA", "BBB"), from = "2021-01-04", to = "2021-01-08",
        seed = 7L, cases = character()))
  }
  mt <- generate("Mersenne-Twister")
  expect_identical(generate("L'Ecuyer-CMRG"), mt)
  expect_identical(nrow(mt$bars), 8L)
  expect_identical(sort(unique(mt$pit$bars$instrument_id)), c("AAA", "BBB"))
})

test_that("a seeded fold pins the RNG kind, so its results do not depend on the caller's kind", {
  snapshot <- seed_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- seed_experiment(snapshot, function(ctx, params) {
    targets <- ctx$flat()
    targets[["AAA"]] <- floor(10 * stats::runif(1))
    targets
  })
  fills_under <- function(kind, run_id) {
    withr::local_seed(1L, .rng_kind = kind)
    bt <- ledgr::ledgr_run(exp, run_id = run_id, seed = 7L)
    on.exit(close(bt), add = TRUE)
    fills <- as.data.frame(ledgr::ledgr_results(bt, "fills"))
    fills[setdiff(names(fills), c("run_id", "event_id"))]
  }
  mt <- fills_under("Mersenne-Twister", "kind-mt")
  expect_true(nrow(mt) > 2L)
  expect_identical(fills_under("L'Ecuyer-CMRG", "kind-lecuyer"), mt)
})

test_that("an ambient-RNG strategy gives the same results through ledgr_run and ledgr_sweep from one caller seed", {
  snapshot <- seed_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- seed_experiment(snapshot, function(ctx, params) {
    targets <- ctx$flat()
    targets[["AAA"]] <- floor(10 * stats::runif(1))
    targets
  })
  withr::local_seed(1L, .rng_kind = "Mersenne-Twister")
  bt <- ledgr::ledgr_run(exp, run_id = "ambient")
  equity <- as.data.frame(ledgr::ledgr_results(bt, "equity"))
  close(bt)
  withr::local_seed(1L, .rng_kind = "Mersenne-Twister")
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(only = list(strategy = list())))
  expect_identical(sweep$final_equity, equity$equity[[nrow(equity)]])
})

test_that("draws in ordinary arguments are the caller's own, and an argument error comes before any run row", {
  snapshot <- seed_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- seed_experiment(snapshot, function(ctx, params) ctx$flat())
  withr::local_seed(5L, .rng_kind = "Mersenne-Twister")
  direct <- c(sample.int(1e6, 1L), sample.int(1e6, 1L))
  withr::local_seed(5L, .rng_kind = "Mersenne-Twister")
  first <- ledgr::ledgr_run(exp, run_id = "arg-1", seed = sample.int(1e6, 1L))
  second <- ledgr::ledgr_run(exp, run_id = "arg-2", seed = sample.int(1e6, 1L))
  expect_identical(c(first$config$engine$seed, second$config$engine$seed), direct)
  close(first)
  close(second)
  expect_error(ledgr::ledgr_run(exp, run_id = "never", seed = stop("bad seed")), "bad seed", fixed = TRUE)
  expect_false("never" %in% ledgr::ledgr_run_list(snapshot)$run_id)
})

test_that("a store append leaves the caller's seed as it was on normal and error exits", {
  con <- DBI::dbConnect(duckdb::duckdb())
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(con, "CREATE TABLE t (x DOUBLE)")
  withr::local_seed(11L, .rng_kind = "Mersenne-Twister")
  before <- get(".Random.seed", envir = globalenv())
  # The boundary: a raw nonempty append draws from the caller's stream.
  DBI::dbAppendTable(con, "t", data.frame(x = 1))
  expect_false(identical(get(".Random.seed", envir = globalenv()), before))
  before <- get(".Random.seed", envir = globalenv())
  ledgr:::ledgr_store_append(con, "t", data.frame(x = 2))
  expect_identical(get(".Random.seed", envir = globalenv()), before)
  expect_error(ledgr:::ledgr_store_append(con, "t", data.frame(x = "bad")))
  expect_identical(get(".Random.seed", envir = globalenv()), before)
  expect_identical(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM t")$n, 2)
})

test_that("the pulse-seed recipe gives the same results with one and two workers and in the committed run", {
  skip_if_not_installed("mirai")
  snapshot <- seed_snapshot()
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  recipe <- function(ctx, params) {
    if (is.null(ctx$pulse_seed)) stop("this strategy needs a seeded run")
    draw <- withr::with_seed(ctx$pulse_seed, sample.int(10L, 1L))
    targets <- ctx$flat()
    targets[["AAA"]] <- (draw %% 3) + params$qty
    targets
  }
  exp <- seed_experiment(snapshot, recipe)
  grid <- ledgr::ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))
  one <- ledgr::ledgr_sweep(exp, grid, seed = 7L)
  two <- ledgr::ledgr_sweep(exp, grid, seed = 7L, workers = 2L)
  expect_identical(one$status, c("DONE", "DONE"))
  expect_identical(two$execution_seed, one$execution_seed)
  expect_identical(two$final_equity, one$final_equity)
  expect_identical(two$n_trades, one$n_trades)
  committed <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(one, "b"), run_id = "recipe")
  on.exit(close(committed), add = TRUE)
  equity <- as.data.frame(ledgr::ledgr_results(committed, "equity"))
  expect_identical(equity$equity[[nrow(equity)]], one$final_equity[[2L]])
})

# LDG-3374. An unproved callable formal used to fall through to an
# enclosing function and change the target after recovery.
test_that("uncertain calls require an agreeing fallback or absence on both sides", {
  prepare <- ledgr:::ledgr_strategy_prepare_definition
  pick_qty <- function(...) 2
  trap <- function(ctx, params) {
    g <- function(pick_qty) pick_qty(2, 1)
    c(AAA = tryCatch(g(0), error = function(e) 1))
  }
  expect_identical(trap(NULL, NULL), c(AAA = 2))
  expect_false(prepare(trap)$preflight$allowed)
  expect_match(prepare(trap)$preflight$reason, "pick_qty", fixed = TRUE)
  agreeing <- list(
    function(ctx, params) {
      weights <- weights(params)
      weights },
    function(ctx, params) {
      if (params$v) min <- function(...) 4
      min(2, 1) },
    function(ctx, params) {
      min <- 1
      min(2, 1) },
    function(ctx, params) {
      g <- function(f) f(1)
      g(base::min)
      g(0) },
    function(ctx, params) {
      g <- function(f) f(1)
      f <- g
      g(base::min)
      f(0) },
    function(ctx, params) {
      g <- function(f) f(1)
      g() },
    function(ctx, params) {
      g <- function(f) f(1)
      h <- function(min) g(min)
      h(0) },
    function(ctx, params) {
      g <- function(f = 1) f(1)
      g() },
    function(ctx, params) {
      g <- function(f) {
      f <- 1
      f(1)
    }
    g(base::min)
    }
  )
  params <- list(weights = 2, v = FALSE)
  for (i in seq_along(agreeing)) {
    fn <- agreeing[[i]]
    result <- prepare(fn)
    expect_true(result$preflight$allowed, info = result$preflight$reason)
    if (i == 5L) {
      # Keep the original recursive fixture for admission. Exercise its
      # alias path below with a finite call, independent of stack limits.
      expect_true(is.function(result$fn))
      next
    }
    if (i <= 3L) {
      expect_identical(fn(NULL, params), c(2, 1, 1)[i])
      expect_identical(result$fn(NULL, params), fn(NULL, params))
    } else {
      original <- tryCatch(fn(NULL, params), error = identity)
      built <- tryCatch(result$fn(NULL, params), error = identity)
      expect_s3_class(original, "error")
      expect_identical(class(built), class(original))
      expect_identical(conditionMessage(built), conditionMessage(original))
    }
  }
  expect_identical(prepare(agreeing[[1L]])$providers, list(weights = "stats"))
  alias <- function(ctx, params) {
    g <- function(f) f(1)
    f <- g
    g(base::min)
    f(base::max)
  }
  expect_identical(alias(NULL, params), 1)
  expect_identical(prepare(alias)$fn(NULL, params), 1)
  for (fn in list(
    function(ctx, params) {
      g <- function(x = ctx$.history) x
      g() },
    function(ctx, params) {
      g <- function(x = Sys.time()) x
      g() },
    function(ctx, params) {
      g <- function(x = set.seed(1)) x
      g() },
    function(ctx, params) {
      g <- function(x = {
      attr(ctx, "x") <- 1 }) x
      g() },
    function(ctx, params) {
      g <- function(x = {
      a <<- 1 }) x
      g() },
    function(ctx, params) {
      g <- function() pick_qty
      g() },
    function(ctx, params) {
      fn <- "min"
      lapply(1:2, fn) },
    function(ctx, params) {
      fn <- "min"
      g <- function() sapply(1:2, fn)
      g() },
    function(ctx, params) {
      fn <- 1
      sapply(1:2, fn) },
    function(ctx, params) apply(params$x, 1, "min"),
    function(ctx, params) base::sapply(1:2, FUN = "min"),
    function(ctx, params) match.fun("min"),
    function(ctx, params) Map("min", 1:2),
    function(ctx, params) Filter("is.na", 1:2),
    function(ctx, params) Reduce("min", 1:2)
  )) {
    result <- prepare(fn)
    expect_identical(result$preflight$tier, "tier_3")
    expect_null(result$fn)
  }
  for (fn in list(
    function(ctx, params) {
      g <- function(f) f(2, 1)
      g(function(a, b) a) },
    function(ctx, params) {
      g <- function(f = base::max) f(2, 1)
      g() },
    function(ctx, params) {
      g <- function(f) f(2, 1)
      g(max) },
    function(ctx, params) {
      g <- function(f) f(2, 1)
      h <- function(f) g(f)
      h(max) },
    function(ctx, params) {
      g <- function() 1
      g <- function() 2
      g() },
    function(ctx, params) {
      g <- function(x) x
      g(2) },
    function(ctx, params) {
      if (TRUE) x <- 2 else x <- 1
      x },
    function(ctx, params) {
      x <- 2
      x <- x + 1
      x - 1 },
    function(ctx, params) {
      x <- c(1, 2)
      x[1] <- 2
      x[1]
    }
  )) {
    result <- prepare(fn)
    expect_true(result$preflight$allowed, info = result$preflight$reason)
    expect_identical(result$fn(NULL, NULL), 2)
  }
  rng <- prepare(function(ctx, params) {
    g <- function(x = stats::runif(1)) x
    g() })
  expect_identical(rng$preflight$tier, "tier_2")
  expect_identical(rng$preflight$ambient_rng_symbols, "runif")
})

# LDG-3374. Omitted callbacks and assignments within a forced block used to refuse.
test_that("ordinary function arguments and sequential local bindings survive admission", {
  prepare <- ledgr:::ledgr_strategy_prepare_definition
  ctx <- list(universe = 1:2, close = abs, hold = function() c(2, 0))
  params <- data.frame(y = 1:3, x = 1:3)
  for (fn in list(
    function(ctx, params) outer(1:2, 1:2)[1, 1],
    function(ctx, params) tapply(1:3, 1:3),
    function(ctx, params) vapply(ctx$universe, ctx$close, numeric(1)),
    function(ctx, params) {
      agg <- mean
      sapply(1:2, agg) },
    function(ctx, params) {
      b <- tryCatch({
        fit <- stats::lm(y ~ x, data = params)
        stats::coef(fit)[[2L]] },
                    error = function(e) 0)
      c(AAA = b)
    },
    function(ctx, params) {
      x <- ctx$hold()
      if (length(i <- which(x > 0)) > 0) x[i] <- 0
      x
    }
  )) {
    result <- prepare(fn)
    expect_true(result$preflight$allowed, info = result$preflight$reason)
    expect_identical(result$fn(ctx, params), fn(ctx, params))
  }
  for (fn in list(
    function(ctx, params) {
      g <- function(x) 1
      g({
      v <- 1
      v })
      v },
    function(ctx, params) {
      if (params$v && (i <- TRUE)) 1
      i },
    function(ctx, params) {
      g <- function(x) 1
      if (g(i <- 1)) i
    }
  )) expect_false(prepare(fn)$preflight$allowed)
})

test_that("a private fallback refuses even when visible callers pass a function", {
  prepare <- ledgr:::ledgr_strategy_prepare_definition
  masked <- local({
    min <- function(...) 99
    list(
      function(ctx, params) {
        g <- function(min, n) if (n == 0) min(2, 1) else Recall(0, n - 1)
        c(AAA = g(base::max, 1))
      },
      function(ctx, params) {
        format.lot <- function(x, min, ...) min(2, 1)
        format.lot(1, base::max)
        c(AAA = format(structure(1, class = "lot"), 0))
      },
      function(ctx, params) {
        g <- function(min) min(2, 1)
        g(base::max) },
      function(ctx, params) {
        if (params$v) min <- base::max
        min(2, 1) },
      function(ctx, params) {
        g <- function() min(2, 1)
        min <- 0
        g() },
      function(ctx, params) {
        min <- function(...) 1
        g <- function() min(2, 1)
        min <- 0
        g()
      }
    )
  })
  for (i in seq_along(masked)) {
    fn <- masked[[i]]
    if (i <= 2L) expect_identical(fn(NULL, NULL), c(AAA = 99))
    result <- prepare(fn)
    expect_null(result$fn)
    expect_match(result$preflight$reason, "min masks base::min", fixed = TRUE)
  }
  for (fn in list(
    local({
      min <- base::min
      function(ctx, params) {
      min <- 0
      min(1, 2) } }),
    local({
      min <- function(...) 99
      function(ctx, params) {
      min <- function(...) 1
      g <- function(min) min(2, 1)
      g(0)
    } }),
    function(ctx, params) {
      g <- function(f) Reduce(f, 1:2)
      g(base::min) },
    function(ctx, params) {
      fun <- base::min
      sapply(1:2, fun) },
    function(ctx, params) {
      g <- function(pi) pi(1)
      g(base::min)
    }
  )) expect_identical(prepare(fn)$fn(NULL, NULL), fn(NULL, NULL))
  fn <- function(ctx, params) {
    g <- function(median) median(1:3)
    g(0)
  }
  first <- prepare(fn)
  expect_identical(first$providers, list(median = "stats"))
  again <- prepare(first$fn, recorded = first$providers)
  expect_identical(again$providers, first$providers)
  expect_identical(again$fn(NULL, NULL), fn(NULL, NULL))
})

test_that("model columns are reported without lookup and formula code stays inspected", {
  prepare <- ledgr:::ledgr_strategy_prepare_definition
  d <- data.frame(y = 1:4, x = c(1, 3, 4, 5), z = factor(c("a", "a", "b", "b")))
  for (fn in list(
    function(ctx, params) stats::coef(stats::lm(y ~ x, data = params)),
    function(ctx, params) {
      stats::coef(stats::lm(y ~ x + z, data = params,
                           contrasts = list(z = "contr.sum")))
    }
  )) {
    a <- prepare(fn)
    expect_match(a$preflight$notes, "Model-data names not inspected: y, x", fixed = TRUE)
    expect_identical(a$providers, list())
    expect_identical(a$fn(NULL, d), fn(NULL, d))
  }
  box <- new.env(parent = baseenv())
  reads <- 0L
  makeActiveBinding("column", function() {
    reads <<- reads + 1L
    9 }, box)
  fn <- function(ctx, params) stats::model.frame(~ column, data = params)
  environment(fn) <- box
  built <- prepare(fn)$fn
  expect_identical(built(NULL, data.frame(column = 7))$column, 7)
  expect_error(built(NULL, list()), "column")
  expect_identical(reads, 0L)
  expect_identical(fn(NULL, list())$column, 9)
  expect_identical(reads, 1L)
  collision <- local({
    pi <- 9
    function(ctx, params) stats::model.frame(~ pi, data = params)$pi })
  expect_identical(collision(NULL, list()), 9)
  expect_identical(prepare(collision)$fn(NULL, list()), base::pi)
  shadow <- local({
    pi <- 9
    function(ctx, params) {
    `~` <- function(a, b) b
    c(AAA = 0 ~ pi) } })
  expect_identical(shadow(NULL, NULL), c(AAA = 9))
  expect_match(prepare(shadow)$preflight$reason, "pi resolves to user data", fixed = TRUE)
  fn <- function(ctx, params) stats::model.frame(~ median(x), data = params)[[1]]
  a <- prepare(fn)
  expect_identical(a$providers, list(median = "stats"))
  expect_identical(prepare(a$fn, recorded = a$providers)$fn(NULL, d), stats::median(d$x))
  for (bad in list(
    local({
      median <- function(x) 1
      function(ctx, params) ~ median(x) }),
    function(ctx, params) y ~ no_such_transform(x),
    function(ctx, params) y ~ (function(x = Sys.time()) x)(z),
    function(ctx, params) y ~ (function(x) missing_capture)(z),
    function(ctx, params) y ~ base::Sys.time(),
    function(ctx, params) stats::lm(y ~ x, data = params, weights = missing_weight),
    function(ctx, params) subset(params, missing_column > 1)
  )) expect_false(prepare(bad)$preflight$allowed)
})

test_that("only base quotation exempts literal operands from lookup", {
  prepare <- ledgr:::ledgr_strategy_prepare_definition
  for (fn in list(
    function(ctx, params) quote(unbound_name),
    function(ctx, params) base::quote(getOption("ledgr.qty")),
    function(ctx, params) bquote(unbound_name + .(params$n)),
    function(ctx, params) base::bquote(list(..(params$x)), splice = TRUE),
    function(ctx, params) {
      quote <- function(x) x
      base::quote(unbound_name) },
    function(ctx, params) substitute(params)
  )) {
    params <- list(n = 2, x = list(1, 2))
    expect_identical(prepare(fn)$fn(NULL, params), fn(NULL, params))
  }
  for (fn in list(
    function(ctx, params) {
      quote <- function(x) x
      quote(unbound_name) },
    function(ctx, params) {
      g <- function(bquote) bquote(unbound_name)
      g(identity) },
    function(ctx, params) bquote(.(missing_capture)),
    function(ctx, params) base::bquote(list(..(missing_capture)), splice = TRUE),
    function(ctx, params) bquote(text, splice = missing_capture),
    function(ctx, params) bquote(text, where = NULL),
    function(ctx, params) substitute(unbound_name),
    function(ctx, params) quote(.history),
    function(ctx, params) {
      g <- function(x = quote(.history)) x
      g() },
    function(ctx, params) y ~ .history
  )) expect_false(prepare(fn)$preflight$allowed)
})

test_that("direct ambient access names the reference and the params remedy before execution", {
  prepare <- ledgr:::ledgr_strategy_prepare_definition
  check <- function(fn, name) {
    a <- prepare(fn)
    expect_null(a$fn)
    expect_match(a$preflight$reason, paste("Direct workspace or option access:", name), fixed = TRUE)
    expect_match(a$preflight$reason, "params", fixed = TRUE)
  }
  for (name in c(".GlobalEnv", "globalenv", "pos.to.env", "getOption", "options", ".Options")) {
    for (ref in list(as.name(name), call("::", as.name("base"), as.name(name)))) {
      for (expr in list(ref, as.call(list(ref)))) {
        check(eval(substitute(function(ctx, params) EXPR, list(EXPR = expr))), name)
      }
      op <- as.call(list(ref))
      check(eval(bquote(function(ctx, params) {
        g <- function(x = .(op)) x
        g() })), name)
      check(eval(substitute(function(ctx, params) {
        g <- function() OP
        g() }, list(OP = op))), name)
      check(eval(substitute(function(ctx, params) ~ OP, list(OP = op))), name)
      check(eval(substitute(function(ctx, params) bquote(.(OP)), list(OP = op))), name)
    }
  }
  for (fn in list(
    function(ctx, params) sapply("ledgr.qty", getOption),
    function(ctx, params) sapply("ledgr.qty", base::getOption),
    function(ctx, params) {
      f <- getOption
      f("ledgr.qty") },
    function(ctx, params) {
      g <- function(n = getOption("ledgr.qty")) n
      g() },
    function(ctx, params) ~ base::getOption("ledgr.qty"),
    function(ctx, params) bquote(.(getOption("ledgr.qty"))),
    function(ctx, params) bquote(list(..(getOption("ledgr.qty"))), splice = TRUE),
    function(ctx, params) bquote(text, splice = getOption("ledgr.qty")),
    function(ctx, params) {
      quote <- function(x) x
      quote(getOption("ledgr.qty")) },
    function(ctx, params) {
      g <- function() quote(getOption("ledgr.qty"))
      quote <- identity
      g() },
    function(ctx, params) {
      if (params$v) bquote <- identity
      bquote(getOption("ledgr.qty"))
    }
  )) check(fn, "getOption")
  check(function(ctx, params) quote(.GlobalEnv), ".GlobalEnv")
  check(function(ctx, params) bquote(.Options), ".Options")
  check(function(ctx, params) ~ .GlobalEnv, ".GlobalEnv")
  withr::local_options(list(ledgr.ws85.test = FALSE))
  check(function(ctx, params) options(ledgr.ws85.test = TRUE), "options")
  expect_false(getOption("ledgr.ws85.test"))
  fn <- function(ctx, params) c(AAA = params$qty)
  expect_identical(prepare(fn)$fn(NULL, list(qty = 3)), c(AAA = 3))
})

test_that("user masks and unknown promises refuse without reading their values", {
  prepare <- ledgr:::ledgr_strategy_prepare_definition
  for (kind in c("active", "lazy")) {
    box <- new.env(parent = baseenv())
    reads <- 0L
    hit <- function() {
      reads <<- reads + 1L
      base::min
    }
    if (kind == "active") makeActiveBinding("min", hit, box)
    else delayedAssign("min", hit(), assign.env = box)
    for (fn in list(function(ctx, params) min(1, 2), function(ctx, params) min,
                    function(ctx, params) {
                      g <- function(min) min(2, 1)
                      g(base::max) })) {
      environment(fn) <- box
      report <- prepare(fn)$preflight
      expect_false(report$allowed)
      expect_match(report$reason, "min", fixed = TRUE)
      expect_identical(reads, 0L)
    }
    expect_identical(box$min, base::min)
    expect_identical(reads, 1L)
  }
  for (fn in list(
    local({
      pi <- 1
      function(ctx, params) pi }),
    local({
      `+` <- function(...) 1
      function(ctx, params) 1 + 2 }),
    local({
      `[<-` <- function(...) 1
      function(ctx, params) {
      x <- 1
      x[1] <- 3
      x } }),
    local({
      `if` <- function(...) 1
      function(ctx, params) if (TRUE) 1 else 2 }),
    local({
      threshold <- 2
      function(ctx, params) {
      label <- "threshold"
      threshold } })
  )) expect_false(prepare(fn)$preflight$allowed)
  fn <- local({
    min <- 42
    function(ctx, params) min(1, 2) })
  expect_identical(prepare(fn)$fn(NULL, NULL), 1)
  expect_identical(prepare(function(ctx, params) pi)$fn(NULL, NULL), base::pi)
})

# LDG-3374. A masked control operator can ignore an apparent assignment.
test_that("only guaranteed evaluations establish bindings for later reads", {
  prepare <- ledgr:::ledgr_strategy_prepare_definition
  ctx <- list(hold = function() c(1, NA_real_))
  params <- list(v = 3)
  for (fn in list(
    function(ctx, params) {
      w <- ctx$hold()
      if (any(bad <- !is.finite(w))) w[bad] <- 0
      w },
    function(ctx, params) {
      if (!is.null(v <- params$v) && v > 0) c(AAA = v) else c(AAA = 0) },
    function(ctx, params) {
      if (is.null(v <- params$v) || v < 1) 0 else v },
    function(ctx, params) {
      if (inherits(fit <- try(params$v), "try-error")) 0 else fit },
    function(ctx, params) {
      while ((x <- params$v) < 0) break
      x },
    function(ctx, params) {
      for (i in seq_along(x <- params$v)) break
      x },
    function(ctx, params) {
      base::sum(x <- params$v)
      x },
    function(ctx, params) {
      any <- function(...) FALSE
      base::any(x <- TRUE)
      x
    }
  )) {
    a <- prepare(fn)
    expect_true(a$preflight$allowed, info = a$preflight$reason)
    expect_identical(a$fn(ctx, params), fn(ctx, params))
  }
  masked <- local({
    x <- 9
    list(
      function(ctx, params) {
        `if` <- function(...) 0
        if (x <- 1) 2
        x },
      function(ctx, params) {
        `if` <- function(...) 0
        if (TRUE) x <- 1 else x <- 2
        x },
      function(ctx, params) {
        `while` <- function(...) 0
        while (x <- FALSE) 2
        x },
      function(ctx, params) {
        any <- function(...) FALSE
        any(x <- 1)
        x },
      function(ctx, params) {
        `&&` <- function(...) FALSE
        (x <- 1) && TRUE
        x },
      function(ctx, params) {
        TRUE || (x <- 1)
        x },
      function(ctx, params) {
        FALSE && (x <- 1)
        x },
      function(ctx, params) {
        g <- function(y) TRUE
        g(while (x <- FALSE) 2)
        x
      }
    )
  })
  for (fn in masked) {
    expect_identical(fn(ctx, params), 9)
    result <- prepare(fn)
    expect_null(result$fn)
    expect_match(result$preflight$reason, "Assign it before the condition or call", fixed = TRUE)
  }
  for (fn in local({
    x <- 9
    list(
      function(ctx, params) {
        `<-` <- function(...) 0
        x <- 1
        x },
      function(ctx, params) {
        `=` <- function(...) 0
        x = 1
        x
      }
    )
  })) {
    expect_identical(fn(ctx, params), 9)
    expect_null(prepare(fn)$fn)
  }
})

# LDG-3374, C1. Hidden rebindings gave ordinary calls the privileges of base syntax.
test_that("assignments inside shadowed quotation and replacements cannot hide option reads", {
  prepare <- ledgr:::ledgr_strategy_prepare_definition
  for (fn in list(
    function(ctx, params) {
      quote <- function(e) e
      quote(bquote <- function(e) e)
      bquote(getOption("ledgr.qty"))
    },
    function(ctx, params) {
      `names<-` <- function(x, value) value
      names(quote) <- function(e) e
      quote(getOption("ledgr.qty"))
    },
    function(ctx, params) {
      bquote <- identity
      bquote(quote <- identity)
      quote(getOption("ledgr.qty"))
    },
    function(ctx, params) {
      g <- function() {
        quote(bquote <- identity)
        bquote(getOption("ledgr.qty"))
      }
      quote <- identity
      g()
    },
    function(ctx, params) {
      bquote(function(x) .(quote <- identity))
      quote(getOption("ledgr.qty"))
    },
    function(ctx, params) {
      `base::quote` <- identity
      `base::quote`(getOption("ledgr.qty"))
    },
    function(ctx, params) {
      `::` <- function(...) identity
      base::quote(getOption("ledgr.qty"))
    },
    function(ctx, params) {
      quote <- identity
      quote(bquote <- function(a, b) b)
      bquote(, getOption("ledgr.qty"))
    }
  )) {
    expect_identical(withr::with_options(list(ledgr.qty = 2), fn(NULL, NULL)), 2)
    expect_identical(withr::with_options(list(ledgr.qty = 7), fn(NULL, NULL)), 7)
    a <- prepare(fn)
    expect_null(a$fn)
    expect_match(a$preflight$reason, "Direct workspace or option access: getOption", fixed = TRUE)
  }
  for (fn in list(
    function(ctx, params) {
      quote(bquote <- identity)
      bquote(getOption("ledgr.qty")) },
    function(ctx, params) {
      quote(quote <- identity)
      quote(getOption("ledgr.qty")) },
    function(ctx, params) {
      bquote(quote <- identity)
      quote(getOption("ledgr.qty")) },
    function(ctx, params) {
      quote <- identity
      base::quote(bquote <- identity)
      bquote(getOption("ledgr.qty"))
    }
  )) {
    a <- prepare(fn)
    expect_true(a$preflight$allowed, info = a$preflight$reason)
    expect_identical(a$fn(NULL, NULL), quote(getOption("ledgr.qty")))
  }
})

# LDG-3374, C1. A rebound quote can install a lazy operator or a different tilde.
test_that("operators installed through a local quote lose their base evaluation rules", {
  masked <- local({
    x <- pi <- 9
    list(
      function(ctx, params) {
        quote <- function(e) e
        quote(`if` <- function(...) 0)
        if (x <- 1) 2
        x
      },
      function(ctx, params) {
        quote <- function(e) e
        quote(`~` <- function(a, b) b)
        0 ~ pi
      },
      function(ctx, params) {
        quote <- function(e) e
        quote(any <- function(...) 0)
        any(x <- 1)
        x
      }
    )
  })
  for (fn in masked) {
    expect_identical(fn(NULL, NULL), 9)
    a <- ledgr:::ledgr_strategy_prepare_definition(fn)
    expect_null(a$fn)
    expect_match(a$preflight$reason, "resolves to user data", fixed = TRUE)
  }
})
