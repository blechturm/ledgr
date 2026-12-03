# RNG isolation: the package source has no unguarded RNG site, wrapped exports
# keep their shape, and RNG-relevant sites run only under a wrapped export or
# a returned helper; the RNG helpers pin the kind and restore the caller's
# state; store appends leave the caller's seed as it was; unwrapped exports
# leave draws in arguments and user methods to the caller
# (contracts.md#contract-strategy-reproducibility).
#
# Reference: none (no recorded values here).
# Invariant: the caller's kind and .Random.seed (or its absence) before and
# after a helper, an append or an unwrapped export, against an untouched
# session's next draws.
# Negative: the source inventory and wrapper check report every injected
# unguarded site and broken shape; the tracer reports an internal entry
# reached directly.
#
# Not tested here: the drawing witnesses on runs, sweeps, workers,
# walk-forward and every wrapped export's restore on success, error and
# interrupt (test-fold-pulse-seeds.R).

# Review profile: parses the package's R sources (about 6 s) and runs a run,
# a sweep, a promotion, a backtest and a walk-forward session under the tracer.
# ledgr-test-profile: review
testthat::test_that("the package source has no unguarded RNG site or broken wrapper shape, and RNG-relevant sites run only under a wrapped export or returned helper", {
  ledgr_test_claim("LCL-0958", block = "LTB-0958", rule = "contract-strategy-reproducibility", kind = "negative")
  ledgr_rng_test_local_restore()
  # The runtime tracer: at each traced site the outermost ledgr frame is a
  # wrapped export or method, or a returned helper.
  fx <- ledgr_rng_test_experiment(ledgr_rng_test_flat_strategy, ids = c("AAA", "BBB"), n = 10L,
                                  db_path = ledgr_test_fresh_path("rng_trace"), snapshot_id = "rng_trace")
  on.exit(ledgr_snapshot_close(fx$snapshot), add = TRUE)
  ind <- ledgr_indicator(id = "rng_trace_mean", fn = function(window) mean(window$close), requires_bars = 2L)
  feature_exp <- ledgr_experiment(fx$snapshot, ledgr_rng_test_flat_strategy, features = list(ind),
                                  opening = ledgr_opening(cash = 1e5), cost_model = ledgr_cost_zero())
  wf <- ledgr_rng_test_walk_forward(db_path = ledgr_test_fresh_path("rng_trace_wf"))
  on.exit(ledgr_snapshot_close(wf$snapshot), add = TRUE)
  observed <- ledgr_rng_with_tracer({
    close(ledgr_run(feature_exp, params = list(qty = 1), run_id = "trace-run", seed = 3L))
    sw <- ledgr_sweep(feature_exp, ledgr_grid_named(a = list(strategy = list(qty = 1))), seed = 3L,
                      retain = ledgr_sweep_retention(returns = "completed"))
    close(ledgr_promote(feature_exp, ledgr_candidate(sw, 1L), run_id = "trace-promote"))
    close(ledgr_test_run(snapshot = fx$snapshot, strategy = ledgr_rng_test_flat_strategy, features = list(ind),
                         cost_model = ledgr_cost_zero(), run_id = "trace-bt"))
    ledgr_precompute_features(feature_exp, data.frame(qty = 1))
    close(ledgr_pulse_snapshot(fx$snapshot, universe = c("AAA", "BBB"), ts_utc = "2021-01-05T00:00:00Z", features = list(ind)))
    ledgr_sim_bars(n_instruments = 1, n_days = 5, seed = 1L)
    ledgr_sweep_review(sw, rank_by = desc(sharpe_ratio))
    ledgr_pbo(ledgr_rng_test_panel(), S = 4L)
    ledgr_strategy_grid(qty = 1:3, .filter = qty > 1)
    out <- ledgr_walk_forward(wf$exp, wf$grid, wf$folds, ledgr_rule_argmax("sharpe_ratio"), seed = 2L)
    lapply(out$test_runs, close)
    dev <- ledgr_indicator_dev(fx$snapshot, "AAA", "2021-01-08T00:00:00Z", lookback = 3)
    dev$test_dates(function(w) mean(w$close), "2021-01-06T00:00:00Z")
    close(dev)
  })
  testthat::expect_true(all(c("ledgr_fold_envelope", "ledgr_rng_seed_pinned", "ledgr_call_feature_fn",
                              "ledgr_sweep_review_rank", "ledgr_pbo_eval_metric", "ledgr_eval_grid_filter") %in% observed$site))
  testthat::expect_true(all(observed$ok), info = paste(capture.output(print(observed[!observed$ok, ])), collapse = "\n"))
  # Negative control: an internal entry reached directly is reported.
  direct <- ledgr_rng_with_tracer(
    ledgr:::ledgr_sweep_impl(feature_exp, ledgr_grid_named(a = list(strategy = list(qty = 1))), seed = 3L))
  testthat::expect_true(any(!direct$ok), info = "the tracer reports an internal entry reached directly")

  # The source inventory and the wrapper-shape check, on one parse.
  root <- ledgr_test_source_root()
  testthat::skip_if_not(dir.exists(file.path(root, "R")), "package R sources unavailable")
  parsed <- ledgr_rng_src_parse_dir(root)
  clean <- ledgr_rng_source_inventory(parsed)
  testthat::expect_identical(nrow(clean), 0L, info = paste(capture.output(print(clean)), collapse = "\n"))
  owners <- vapply(parsed, function(exprs) paste(vapply(as.list(exprs), ledgr_rng_src_top_name, character(1)), collapse = " "),
                   character(1))
  for (owner in c("ledgr_store_append", "ledgr_rng_seed_pinned", "ledgr_rng_caller_state", "ledgr_rng_restore",
                  "ledgr_parallel_worker_rng_pin")) {
    testthat::expect_true(any(grepl(paste0("\\b", owner, "\\b"), owners)), info = owner)
  }
  injected <- c(
    unguarded_store_write = "ledgr_injected_writer <- function(con, df) DBI::dbAppendTable(con, \"x\", df)",
    unowned_rngkind_mutation = "ledgr_rng_caller_state <- function() { RNGkind(\"L'Ecuyer-CMRG\"); RNGkind() }",
    unowned_rngkind_query = "ledgr_injected_query <- function() RNGkind()",
    unowned_rngkind_mutation = "ledgr_injected_mutation <- function() RNGkind(\"Mersenne-Twister\", \"Inversion\", \"Rejection\")",
    unowned_set_seed = "ledgr_injected_seed <- function() set.seed(1L)",
    unowned_daemons = "ledgr_injected_workers <- function() mirai::daemons(2L)",
    unguarded_store_write = "ledgr_injected_table <- function(con, df) DBI::dbWriteTable(con, \"x\", df)")
  for (k in seq_along(injected)) {
    hit <- ledgr_rng_source_inventory(c(parsed, ledgr_rng_src_parse_text(injected[[k]])))
    testthat::expect_identical(hit$rule, names(injected)[[k]], info = injected[[k]])
  }
  testthat::expect_identical(
    ledgr_rng_source_inventory(c(parsed, ledgr_rng_src_parse_text(injected[[1L]])))$function_name, "ledgr_injected_writer")

  testthat::expect_identical(ledgr_rng_source_check(parsed), character())
  testthat::expect_length(ledgr_rng_wrapper_expected(), 17L)
  # One top-level definition replaced, then the check rerun.
  replaced <- function(name, text) {
    out <- parsed
    for (file in names(out)) {
      exprs <- as.list(out[[file]])
      at <- which(vapply(exprs, ledgr_rng_src_top_name, character(1)) == name)
      if (length(at)) {
        exprs[[at[[1L]]]] <- parse(text = text, keep.source = FALSE)[[1L]]
        out[[file]] <- as.expression(exprs)
      }
    }
    ledgr_rng_source_check(out)
  }
  broken <- list(
    list("ledgr_run", "ledgr_run <- function(exp, params = list(), feature_params = list(), run_id = NULL, seed = NULL, compiled_accounting_model = NULL) { seed_missing <- missing(seed); ledgr_rng_preserve_caller(ledgr_run_impl(exp = exp, params = params, feature_params = feature_params, run_id = run_id, seed = seed, compiled_accounting_model = compiled_accounting_model)) }",
         "ledgr_run: first statement is not ledgr_rng_force_args"),
    list("ledgr_run", "ledgr_run <- function(exp, params = list(), feature_params = list(), run_id = NULL, seed = NULL, compiled_accounting_model = NULL) { ledgr_rng_force_args(); on.exit(NULL); ledgr_rng_preserve_caller(ledgr_run_impl(exp = exp)) }",
         "ledgr_run: on.exit"),
    list("ledgr_sweep_review", "ledgr_sweep_review <- function(sweep, rank_by, n = 5L) { ledgr_rng_force_args(); rank_missing <- missing(rank_by); rank_expr <- substitute(rank_by); rank_env <- parent.frame(); ledgr_rng_preserve_caller(ledgr_sweep_review_impl(sweep = sweep, n = n, rank_expr = rank_expr, rank_env = rank_env, rank_missing = rank_missing)) }",
         "lazy set"),
    list("ledgr_promote", "ledgr_promote <- function(exp, candidate, run_id, note = NULL, require_same_snapshot = TRUE) { ledgr_rng_force_args(); x <- runif(1); ledgr_rng_preserve_caller(ledgr_promote_impl(exp = exp)) }",
         "outside the permitted prologue"),
    list("ledgr_pbo_impl", "ledgr_pbo_impl <- function(x, candidates, S, metric, metric_label, metric_name, threshold) ledgr_pbo_metric(metric, substitute(metric), metric_name)",
         "recaptures forwarded formal"),
    list("ledgr_sweep_review_impl", "ledgr_sweep_review_impl <- function(sweep, n, rank_expr, rank_env, rank_missing) eval(rank_expr, parent.frame())",
         "ledgr_sweep_review_impl: parent.frame"),
    list("ledgr_candidate", "ledgr_candidate <- function(results, ...) { ledgr_rng_force_args(); UseMethod(\"ledgr_candidate\") }",
         "unexpected wrapper-shape body: ledgr_candidate"),
    list("ledgr_utc", "ledgr_utc <- function(x) { ledgr_rng_force_args(); ledgr_rng_preserve_caller(ledgr_utc_impl(x)) }",
         "unexpected wrapper-shape body: ledgr_utc"),
    list("ledgr_sim_bars", "ledgr_sim_bars <- function(n_instruments = 10L) ledgr_sim_bars_impl(n_instruments)",
         "missing wrapper-shape body: ledgr_sim_bars"),
    list("ledgr_walk_forward", "ledgr_walk_forward <- function(exp, ...) { ledgr_rng_force_args(); ledgr_rng_preserve_caller(ledgr_walk_forward_impl(exp = exp)); ledgr_rng_preserve_caller(NULL) }",
         "ledgr_walk_forward: 2 ledgr_rng_preserve_caller"))
  for (b in broken) {
    problems <- replaced(b[[1L]], b[[2L]])
    testthat::expect_true(any(grepl(b[[3L]], problems)), info = paste(c(b[[3L]], problems), collapse = "\n"))
  }
})

testthat::test_that("rng helpers pin the kind and restore present and absent caller state", {
  ledgr_test_claim("LCL-0959", block = "LTB-0959", rule = "contract-strategy-reproducibility", kind = "invariant")
  ledgr_rng_test_local_restore()

  suppressWarnings(RNGkind("L'Ecuyer-CMRG", "Box-Muller", "Rounding"))
  ledgr:::ledgr_rng_seed_pinned(7L)
  testthat::expect_identical(RNGkind(), c("Mersenne-Twister", "Inversion", "Rejection"))
  pinned <- stats::runif(3)
  set.seed(7L, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
  testthat::expect_identical(stats::runif(3), pinned)

  for (state in ledgr_rng_test_states()) {
    ledgr_rng_test_set_state(state)
    kind <- RNGkind()
    seed <- ledgr_rng_test_seed()
    saved <- ledgr:::ledgr_rng_caller_state()
    testthat::expect_identical(ledgr_rng_test_seed(), seed, info = "querying the state creates no seed")
    ledgr:::ledgr_rng_seed_pinned(99L)
    stats::runif(5)
    ledgr:::ledgr_rng_restore(saved)
    testthat::expect_identical(RNGkind(), kind, info = state)
    testthat::expect_identical(ledgr_rng_test_seed(), seed, info = state)
  }

  # preserve_caller restores on success, error and interrupt, and keeps visibility.
  for (state in ledgr_rng_test_states()) {
    ledgr_rng_test_set_state(state)
    kind <- RNGkind()
    seed <- ledgr_rng_test_seed()
    testthat::expect_identical(ledgr:::ledgr_rng_preserve_caller({
      ledgr:::ledgr_rng_seed_pinned(1L)
      stats::runif(1)
      3
    }), 3)
    testthat::expect_identical(withVisible(ledgr:::ledgr_rng_preserve_caller(invisible(4)))$visible, FALSE)
    testthat::expect_error(ledgr:::ledgr_rng_preserve_caller({
      ledgr:::ledgr_rng_seed_pinned(1L)
      stats::runif(1)
      stop("boom")
    }), "boom")
    caught <- tryCatch(ledgr:::ledgr_rng_preserve_caller({
      ledgr:::ledgr_rng_seed_pinned(1L)
      stats::runif(1)
      rlang::interrupt()
    }),
      interrupt = function(e) "interrupted")
    testthat::expect_identical(caught, "interrupted")
    testthat::expect_identical(RNGkind(), kind, info = state)
    testthat::expect_identical(ledgr_rng_test_seed(), seed, info = state)
  }
})

testthat::test_that("ledgr_store_append keeps the caller seed on normal and error exits", {
  ledgr_test_claim("LCL-0960", block = "LTB-0960", rule = "contract-strategy-reproducibility", kind = "invariant")
  ledgr_rng_test_local_restore()
  drv <- duckdb::duckdb()
  con <- DBI::dbConnect(drv, dbdir = ":memory:")
  on.exit({
    DBI::dbDisconnect(con, shutdown = TRUE)
  }, add = TRUE)
  DBI::dbExecute(con, "CREATE TABLE t (x INTEGER)")
  df <- data.frame(x = 1:3)

  # The raw append draws: it moves a present seed (what the helper prevents).
  set.seed(11L)
  raw_before <- ledgr_rng_test_seed()
  DBI::dbAppendTable(con, "t", df)
  testthat::expect_false(identical(ledgr_rng_test_seed(), raw_before))

  set.seed(11L)
  before <- ledgr_rng_test_seed()
  ledgr:::ledgr_store_append(con, "t", df)
  testthat::expect_identical(ledgr_rng_test_seed(), before)

  rm(".Random.seed", envir = globalenv())
  ledgr:::ledgr_store_append(con, "t", df)
  testthat::expect_false(exists(".Random.seed", envir = globalenv(), inherits = FALSE))

  # Raw error controls: conversion fails after DuckDB draws its view name.
  bad <- data.frame(x = "bad")
  set.seed(12L)
  raw_before <- ledgr_rng_test_seed()
  testthat::expect_error(DBI::dbAppendTable(con, "t", bad))
  testthat::expect_false(identical(ledgr_rng_test_seed(), raw_before))
  rm(".Random.seed", envir = globalenv())
  testthat::expect_error(DBI::dbAppendTable(con, "t", bad))
  testthat::expect_true(exists(".Random.seed", envir = globalenv(), inherits = FALSE))
  rm(".Random.seed", envir = globalenv())

  # The helper restores both caller states on that same error path.
  set.seed(12L)
  before <- ledgr_rng_test_seed()
  testthat::expect_error(ledgr:::ledgr_store_append(con, "t", data.frame(x = "bad")))
  testthat::expect_identical(ledgr_rng_test_seed(), before)
  rm(".Random.seed", envir = globalenv())
  testthat::expect_error(ledgr:::ledgr_store_append(con, "t", data.frame(x = "bad")))
  testthat::expect_false(exists(".Random.seed", envir = globalenv(), inherits = FALSE))
  testthat::expect_identical(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM t")$n, 9)
})

testthat::test_that("unwrapped exports evaluate draws in arguments and user methods as the caller's code", {
  ledgr_test_claim("LCL-0961", block = "LTB-0961", rule = "contract-strategy-reproducibility", kind = "invariant")
  ledgr_rng_test_local_restore()
  set.seed(1L)
  invisible(sample.int(100, 1))
  expected <- stats::runif(1)
  set.seed(1L)
  ledgr_utc({
    invisible(sample.int(100, 1))
    "2020-01-01T00:00:00Z"
  })
  testthat::expect_identical(stats::runif(1), expected)

  ledgr_metric_context.review_rng <- function(x, ...) {
    sample.int(100, 1)
    ledgr_metric_us_equity()
  }
  registerS3method("ledgr_metric_context", "review_rng", ledgr_metric_context.review_rng, envir = asNamespace("ledgr"))
  set.seed(1L)
  ledgr_metric_context(structure(list(), class = "review_rng"))
  testthat::expect_identical(stats::runif(1), expected)
})
