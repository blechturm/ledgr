# Fold pulse seeds and the caller's RNG: pulse-seed rule v2, the pinned kind,
# the seeded and unseeded strategy streams, caller restore and the rule's
# configuration marker (contracts.md#contract-strategy-reproducibility).
#
# Reference: the pin's recorded surface witnesses (fixtures/fold-pulse-seeds/,
# PROVENANCE.md there) compared exactly, as canonical text. The witness
# strategy writes ctx$pulse_seed and a draw into its intent reason, and a
# second draw sets a target, so the intents carry the seeds and the fills
# every pulse's draws.
# Invariant: the shared checker (helper-shared-fixtures.R) on both runs.
# Negative: the contracted refusal classes of a configuration under another
# rule.
#
# Not tested here: the rule's arithmetic on its own (the golden table of
# test-pulse-seed-v2.R), promotion's seed markers (test-fold-sweeps-and-
# walk-forward.R), worker-count independence and the RNG restore matrix over
# every export, error and interrupt (review profile, test-rng-isolation.R).

# One run of the surface witness (ledgr_test_references$surface_seeded) as
# the pin ran it: the caller seeds its own stream (20261110 before the seeded
# run, 20261111 before the unseeded one), then runs with seed 5 or none.
# Returns the plain tables, the caller's RNG state right after ledgr_run()
# returned, and the run's configuration. Each case runs once per file; the
# caller's RNG is restored afterwards.
surface_execute <- local({
  done <- list()
  function(case) {
    if (is.null(done[[case]])) {
      withr::local_preserve_seed()
      seeded <- identical(case, "seeded")
      snapshot <- ledgr::ledgr_snapshot_open(ledgr_test_fixture_copy("witness_daily"), "lw_witness")
      on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
      set.seed(if (seeded) 20261110L else 20261111L)
      bt <- ledgr::ledgr_run(ledgr_test_references$surface_seeded$experiment(snapshot), run_id = paste0("lw-surface-", case),
                             seed = if (seeded) 5L else NULL)
      rng <- data.frame(kind = paste(RNGkind(), collapse = ","),
                        seed = paste(get(".Random.seed", envir = globalenv()), collapse = ","), stringsAsFactors = FALSE)
      on.exit(close(bt), add = TRUE, after = FALSE)
      done[[case]] <<- list(
        fills = as.data.frame(ledgr::ledgr_results(bt, "fills")),
        ledger = as.data.frame(ledgr::ledgr_results(bt, "ledger")),
        equity = as.data.frame(ledgr::ledgr_results(bt, "equity")),
        diagnostics = as.data.frame(ledgr::ledgr_results(bt, "diagnostics")),
        rng_after = rng, config = bt$config)
    }
    done[[case]]
  }
})

# The run's tables, or the failure of an expectation when the run did not
# complete as the pin recorded it (the block then stops).
completed <- function(run, what) {
  if (inherits(run, "error")) {
    testthat::fail(sprintf("%s did not complete as recorded: %s", what, conditionMessage(run)))
    testthat::skip("the run did not complete")
  }
  run
}
surface_run <- local({
  out <- list()
  function(case) {
    if (is.null(out[[case]])) out[[case]] <<- tryCatch(surface_execute(case), error = identity)
    completed(out[[case]], paste("the", case, "surface run"))
  }
})

# The run's intents, fills and equity next to the frozen tables.
surface_expect_recorded <- function(case) {
  run <- surface_run(case)
  intents <- run$diagnostics[run$diagnostics$reason_code == "strategy_intent", ]
  got <- list(
    intents = intents[order(intents$diagnostic_seq), ],
    fills = run$fills[order(run$fills$event_seq, run$fills$action, method = "radix"), ],
    equity = run$equity[order(run$equity$ts_utc), ])
  for (table in names(got)) {
    frozen <- ledgr_test_frozen("fold-pulse-seeds", sprintf("surface-%s-%s.csv", case, table))
    testthat::expect_identical(ledgr_test_canonical(got[[table]], names(frozen)), frozen, label = paste(case, table))
  }
}

testthat::test_that("a seeded run hands every pulse its recorded rule-v2 seed and draws the recorded seeded stream", {
  ledgr_test_claim("LCL-0600", block = "LTB-0600", rule = "contract-strategy-reproducibility", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  surface_expect_recorded("seeded")
})

testthat::test_that("an unseeded run hands every pulse a NULL seed and draws from the caller's own stream", {
  ledgr_test_claim("LCL-0601", block = "LTB-0601", rule = "contract-strategy-reproducibility", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  surface_expect_recorded("unseeded")
})

testthat::test_that("seeded and unseeded runs leave the caller's RNG kind and seed as the pin recorded them", {
  ledgr_test_claim("LCL-0602", block = "LTB-0602", rule = "contract-strategy-reproducibility", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  for (case in c("seeded", "unseeded")) {
    frozen <- ledgr_test_frozen("fold-pulse-seeds", sprintf("surface-%s-rng-after.csv", case))
    testthat::expect_identical(surface_run(case)$rng_after, frozen, label = case)
  }
})

testthat::test_that("a seeded run configuration records pulse-seed rule 2 and its seed, an unseeded one neither", {
  ledgr_test_claim("LCL-0603", block = "LTB-0603", rule = "contract-strategy-reproducibility", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  member <- function(engine, key) {
    if (!key %in% names(engine)) return("<absent>")
    if (is.null(engine[[key]])) "null" else as.character(engine[[key]])
  }
  for (case in c("seeded", "unseeded")) {
    engine <- surface_run(case)$config$engine
    got <- data.frame(field = c("engine.pulse_seed_rule", "engine.seed"),
                      value = c(member(engine, "pulse_seed_rule"), member(engine, "seed")), stringsAsFactors = FALSE)
    testthat::expect_identical(got, ledgr_test_frozen("fold-pulse-seeds", sprintf("surface-%s-config.csv", case)),
                               label = case)
  }
})

testthat::test_that("a seeded configuration under another pulse-seed rule, or none, is refused", {
  ledgr_test_claim("LCL-0604", block = "LTB-0604", rule = "contract-strategy-reproducibility", kind = "negative")
  testthat::skip_if_not_installed("TTR")
  config <- surface_run("seeded")$config
  testthat::expect_no_error(validate_ledgr_config(config))
  for (rule in list(1L, NULL)) {
    changed <- config
    changed$engine["pulse_seed_rule"] <- list(rule)
    refused <- tryCatch(validate_ledgr_config(changed), error = identity)
    testthat::expect_s3_class(refused, "ledgr_seed_rule_mismatch")
    testthat::expect_s3_class(refused, "ledgr_invalid_config")
  }
})

testthat::test_that("the seeded and unseeded runs conserve cash, reconcile their fees and keep positions equal to their lots", {
  ledgr_test_claim("LCL-0605", block = "LTB-0605", rule = "contract-strategy-reproducibility", kind = "invariant")
  testthat::skip_if_not_installed("TTR")
  for (case in c("seeded", "unseeded")) {
    testthat::expect_identical(ledgr_test_invariant_violations(surface_run(case), 5000), character(), label = case)
  }
})

# ledgr-test-profile: review
testthat::test_that("a fresh rerun of a failed seeded attempt restarts the seeded stream at pulse one, as recorded", {
  ledgr_test_claim("LCL-0626", block = "LTB-0626", rule = "contract-strategy-reproducibility", kind = "reference")
  # Review profile: two durable invocations of one run. The pin's
  # s5_restart_plain: the slice-4 bars (A, B and C on ten daily 16:00 UTC bars
  # from 2020-01-01), seed 21, 10,000 cash; a draw on day 3 sets C's target and
  # the first attempt fails on day 5.
  at <- as.POSIXct(paste(as.Date("2020-01-01") + 0:9, "16:00:00"), tz = "UTC")
  closes <- list(A = 30 + (1:10) / 4, B = 45 - (1:10) / 5, C = 12 + ((1:10) %% 3))
  bars <- do.call(rbind, lapply(names(closes), function(id) data.frame(ts_utc = at, instrument_id = id,
    open = closes[[id]], high = closes[[id]] + 1, low = closes[[id]] - 1, close = closes[[id]], volume = 1000,
    stringsAsFactors = FALSE)))
  path <- ledgr_test_fresh_path("s5_restart_plain")
  ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(closes)),
    price_basis = "split_adjusted", db_path = path, snapshot_id = "s5_restart_plain"))
  snapshot <- ledgr::ledgr_snapshot_open(path, "s5_restart_plain")
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    target <- ctx$hold()
    if (isTRUE(getOption("ledgr.s5_fail")) && identical(ctx$ts_utc, "2020-01-05T16:00:00Z")) stop("s5 probe failure")
    if (identical(ctx$ts_utc, "2020-01-02T16:00:00Z")) target[["A"]] <- 5
    if (identical(ctx$ts_utc, "2020-01-03T16:00:00Z")) target[["C"]] <- if (stats::runif(1L) > 0.5) 3 else 2
    if (identical(ctx$ts_utc, "2020-01-04T16:00:00Z")) target[["B"]] <- 2
    if (identical(ctx$ts_utc, "2020-01-07T16:00:00Z")) target[["A"]] <- 1
    target
  }
  experiment <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1e4),
                                        cost_model = ledgr::ledgr_cost_zero())
  run_id <- "s5-s5_restart_plain"
  withr::with_options(list(ledgr.s5_fail = TRUE),
                      try(close(ledgr::ledgr_run(experiment, run_id = run_id, seed = 21L)), silent = TRUE))
  first <- ledgr::ledgr_run_list(snapshot)$status
  bt <- completed(tryCatch(ledgr::ledgr_run(experiment, run_id = run_id, seed = 21L), error = identity), "the rerun")
  on.exit(close(bt), add = TRUE, after = FALSE)
  status <- data.frame(attempt = c("first", "rerun"), status = c(first, ledgr::ledgr_run_list(snapshot)$status),
                       stringsAsFactors = FALSE)
  testthat::expect_identical(status, ledgr_test_frozen("fold-pulse-seeds", "restart-status.csv"))
  fills <- as.data.frame(ledgr::ledgr_results(bt, "fills"))
  equity <- as.data.frame(ledgr::ledgr_results(bt, "equity"))
  got <- list(fills = fills[order(fills$event_seq, fills$action, method = "radix"), ], equity = equity[order(equity$ts_utc), ])
  files <- c(fills = "restart-fills.csv", equity = "restart-equity-curve.csv")
  for (table in names(files)) {
    frozen <- ledgr_test_frozen("fold-pulse-seeds", files[[table]])
    testthat::expect_identical(ledgr_test_canonical(got[[table]], names(frozen)), frozen, label = table)
  }
})
