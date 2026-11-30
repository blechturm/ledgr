# Fold pulse seeds and the caller's RNG: pulse-seed rule v2, the pinned kind,
# the seeded and unseeded strategy streams, caller restore and the rule's
# configuration marker (contracts.md#contract-strategy-reproducibility).
#
# Reference: the pin's recorded surface witnesses (fixtures/fold-pulse-seeds/,
# PROVENANCE.md there) compared exactly, as canonical text. The witness
# strategy writes ctx$pulse_seed and a draw into the intent reasons of pulses
# 2, 3, 8, 9 and 14, and a second draw sets a target on every pulse, so the
# intents carry those pulses' seeds and the fills every pulse's draws.
# Invariant: the shared checkers on the seeded, unseeded and restart runs;
# this file owns the surface_seeded scenario's invariant and lookahead blocks.
# Negative: the pin's recorded refusal of a configuration under another rule
# (fixtures/fold-pulse-seeds/refusals.csv).
#
# Not tested here: the rule's arithmetic on its own (the golden table of
# test-pulse-seed-v2.R), ctx$pulse_seed on the pulses whose intents do not
# record it, a restart's pulse-seed vectors and pulse-seeded sample() results
# (test-experiment-run.R and test-pulse-seed-v2.R, retained), promotion's seed
# markers (test-fold-sweeps-and-walk-forward.R), worker-count independence
# and the RNG restore matrix over every export, error and interrupt (review
# profile, test-rng-isolation.R).

# One run of the surface witness (ledgr_test_references$surface_seeded) as
# the pin ran it: the caller seeds its own stream under the default kinds
# (20261110 before the seeded run, 20261111 before the unseeded one), then
# runs with seed 5 or none. Returns the plain tables, the caller's RNG state
# right after ledgr_run() returned, the run's configuration and its stored
# config_json. Each case runs once per file; the caller's RNG kind and state
# are restored afterwards.
surface_execute <- local({
  done <- list()
  function(case) {
    if (is.null(done[[case]])) {
      seeded <- identical(case, "seeded")
      run_id <- paste0("lw-surface-", case)
      snapshot <- ledgr::ledgr_snapshot_open(ledgr_test_fixture_copy("witness_daily"), "lw_witness")
      on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
      withr::local_seed(if (seeded) 20261110L else 20261111L, .rng_kind = "Mersenne-Twister",
                        .rng_normal_kind = "Inversion", .rng_sample_kind = "Rejection")
      bt <- ledgr::ledgr_run(ledgr_test_references$surface_seeded$experiment(snapshot), run_id = run_id,
                             seed = if (seeded) 5L else NULL)
      rng <- data.frame(kind = paste(RNGkind(), collapse = ","),
                        seed = paste(get(".Random.seed", envir = globalenv()), collapse = ","), stringsAsFactors = FALSE)
      on.exit(close(bt), add = TRUE, after = FALSE)
      done[[case]] <<- list(
        fills = as.data.frame(ledgr::ledgr_results(bt, "fills")),
        ledger = as.data.frame(ledgr::ledgr_results(bt, "ledger")),
        equity = as.data.frame(ledgr::ledgr_results(bt, "equity")),
        diagnostics = as.data.frame(ledgr::ledgr_results(bt, "diagnostics")),
        rng_after = rng, config = bt$config, config_json = ledgr::ledgr_run_info(snapshot, run_id)$config_json)
    }
    done[[case]]
  }
})

# A result, or the failure of an expectation when it did not complete as the
# pin recorded it (the block then stops).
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

testthat::test_that("a seeded run hands its recorded pulses their rule-v2 seeds and draws the recorded seeded stream", {
  ledgr_test_claim("LCL-0600", block = "LTB-0600", rule = "contract-strategy-reproducibility", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  surface_expect_recorded("seeded")
})

# Review profile: a further durable pin run (about 1 s). The fast lane keeps
# one pin run per area (maintainer, 2026-12-01: the fold layer's fast budget).
# ledgr-test-profile: review
testthat::test_that("an unseeded run hands its recorded pulses a NULL seed and draws from the caller's own stream", {
  ledgr_test_claim("LCL-0601", block = "LTB-0601", rule = "contract-strategy-reproducibility", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  surface_expect_recorded("unseeded")
})

# Review profile: a further durable pin run (about 1 s). The fast lane keeps
# one pin run per area (maintainer, 2026-12-01: the fold layer's fast budget).
# ledgr-test-profile: review
testthat::test_that("seeded and unseeded runs leave the caller's RNG kind and seed as the pin recorded them", {
  ledgr_test_claim("LCL-0602", block = "LTB-0602", rule = "contract-strategy-reproducibility", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  for (case in c("seeded", "unseeded")) {
    frozen <- ledgr_test_frozen("fold-pulse-seeds", sprintf("surface-%s-rng-after.csv", case))
    testthat::expect_identical(surface_run(case)$rng_after, frozen, label = case)
  }
})

# Review profile: a further durable pin run (about 1 s). The fast lane keeps
# one pin run per area (maintainer, 2026-12-01: the fold layer's fast budget).
# ledgr-test-profile: review
testthat::test_that("a seeded run's stored configuration records pulse-seed rule 2 and its seed, an unseeded one neither", {
  ledgr_test_claim("LCL-0603", block = "LTB-0603", rule = "contract-strategy-reproducibility", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  # The members of the stored config_json's engine object, read as the
  # extractor read the pin's (`<absent>` when missing).
  member <- function(config, key) {
    engine <- regmatches(config, regexpr("\"engine\":[{][^}]*[}]", config))
    hit <- regmatches(engine, regexpr(sprintf("\"%s\":[^,}]*", key), engine))
    if (length(hit)) sub("^[^:]*:", "", hit) else "<absent>"
  }
  for (case in c("seeded", "unseeded")) {
    config <- surface_run(case)$config_json
    got <- data.frame(field = c("engine.pulse_seed_rule", "engine.seed"),
                      value = c(member(config, "pulse_seed_rule"), member(config, "seed")), stringsAsFactors = FALSE)
    testthat::expect_identical(got, ledgr_test_frozen("fold-pulse-seeds", sprintf("surface-%s-config.csv", case)),
                               label = case)
  }
})

testthat::test_that("a seeded configuration under another pulse-seed rule, or none, is refused with the recorded condition", {
  ledgr_test_claim("LCL-0604", block = "LTB-0604", rule = "contract-strategy-reproducibility", kind = "negative")
  testthat::skip_if_not_installed("TTR")
  config <- surface_run("seeded")$config
  testthat::expect_no_error(validate_ledgr_config(config))
  rules <- list(seed_rule_1 = 1L, seed_rule_null = NULL)
  for (id in c("seed_rule_1", "seed_rule_null")) {
    changed <- config
    changed$engine["pulse_seed_rule"] <- list(rules[[id]])
    ledgr_test_expect_refusal("fold-pulse-seeds", id, validate_ledgr_config(changed))
  }
})

# Review profile: a further durable pin run (about 1 s). The fast lane keeps
# one pin run per area (maintainer, 2026-12-01: the fold layer's fast budget).
# ledgr-test-profile: review
testthat::test_that("the seeded and unseeded runs conserve cash, reconcile their fees and keep positions equal to their lots", {
  ledgr_test_claim("LCL-0605", block = "LTB-0605", rule = "contract-execution-accounting-events", kind = "invariant")
  testthat::skip_if_not_installed("TTR")
  for (case in c("seeded", "unseeded")) {
    testthat::expect_identical(ledgr_test_invariant_violations(surface_run(case), 5000), character(), label = case)
  }
})

# The pin's s5_restart_plain, a scenario with its own input: the slice-4 bars
# (A, B and C on ten daily 16:00 UTC bars from 2020-01-01), seed 21, 10,000
# cash; a draw on day 3 sets C's target, and with the option ledgr.s5_fail set
# the strategy fails on day 5. Its execution is the recorded restart
# sequence, not one ledgr_run(): a first attempt with the failure option set,
# which fails on day 5, then a fresh invocation under the same run ID. It
# returns the completed rerun's tables and both attempts' statuses, so the
# lookahead checker replays the whole sequence on the halved snapshot.
restart_def <- list(snapshot_id = "s5_restart_plain", run_id = "s5-s5_restart_plain", seed = 21L, opening_cash = 1e4,
  snapshot_args = list(instruments_df = data.frame(instrument_id = c("A", "B", "C")), price_basis = "split_adjusted"),
  bars = function() {
    at <- as.POSIXct(paste(as.Date("2020-01-01") + 0:9, "16:00:00"), tz = "UTC")
    closes <- list(A = 30 + (1:10) / 4, B = 45 - (1:10) / 5, C = 12 + ((1:10) %% 3))
    do.call(rbind, lapply(names(closes), function(id) data.frame(ts_utc = at, instrument_id = id,
      open = closes[[id]], high = closes[[id]] + 1, low = closes[[id]] - 1, close = closes[[id]], volume = 1000,
      stringsAsFactors = FALSE)))
  },
  experiment = function(snapshot) {
    strategy <- function(ctx, params) {
      target <- ctx$hold()
      if (isTRUE(getOption("ledgr.s5_fail")) && identical(ctx$ts_utc, "2020-01-05T16:00:00Z")) stop("s5 probe failure")
      if (identical(ctx$ts_utc, "2020-01-02T16:00:00Z")) target[["A"]] <- 5
      if (identical(ctx$ts_utc, "2020-01-03T16:00:00Z")) target[["C"]] <- if (stats::runif(1L) > 0.5) 3 else 2
      if (identical(ctx$ts_utc, "2020-01-04T16:00:00Z")) target[["B"]] <- 2
      if (identical(ctx$ts_utc, "2020-01-07T16:00:00Z")) target[["A"]] <- 1
      target
    }
    ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1e4),
                            cost_model = ledgr::ledgr_cost_zero())
  },
  execute = function(path, snapshot_id) {
    snapshot <- ledgr::ledgr_snapshot_open(path, snapshot_id)
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    experiment <- restart_def$experiment(snapshot)
    withr::with_options(list(ledgr.s5_fail = TRUE),
      try(close(ledgr::ledgr_run(experiment, run_id = restart_def$run_id, seed = restart_def$seed)), silent = TRUE))
    first <- ledgr::ledgr_run_list(snapshot)$status
    bt <- ledgr::ledgr_run(experiment, run_id = restart_def$run_id, seed = restart_def$seed)
    on.exit(close(bt), add = TRUE, after = FALSE)
    list(fills = as.data.frame(ledgr::ledgr_results(bt, "fills")), ledger = as.data.frame(ledgr::ledgr_results(bt, "ledger")),
         equity = as.data.frame(ledgr::ledgr_results(bt, "equity")),
         diagnostics = as.data.frame(ledgr::ledgr_results(bt, "diagnostics")),
         status = data.frame(attempt = c("first", "rerun"), status = c(first, ledgr::ledgr_run_list(snapshot)$status),
                             stringsAsFactors = FALSE))
  })

# The restart sequence on its own snapshot, once per file.
restart_rerun <- local({
  done <- NULL
  function() {
    if (is.null(done)) done <<- tryCatch(ledgr_test_scenario_run(restart_def), error = identity)
    completed(done, "the restart")
  }
})

# Review profile: two durable invocations of one run.
# ledgr-test-profile: review
testthat::test_that("a fresh rerun of a failed seeded attempt restarts the seeded stream at pulse one, as recorded", {
  ledgr_test_claim("LCL-0626", block = "LTB-0626", rule = "contract-strategy-reproducibility", kind = "reference")
  run <- restart_rerun()
  testthat::expect_identical(run$status, ledgr_test_frozen("fold-pulse-seeds", "restart-status.csv"))
  got <- list(fills = run$fills[order(run$fills$event_seq, run$fills$action, method = "radix"), ],
              equity = run$equity[order(run$equity$ts_utc), ])
  files <- c(fills = "restart-fills.csv", equity = "restart-equity-curve.csv")
  for (table in names(files)) {
    frozen <- ledgr_test_frozen("fold-pulse-seeds", files[[table]])
    testthat::expect_identical(ledgr_test_canonical(got[[table]], names(frozen)), frozen, label = table)
  }
})

# Review profile: reads the two-invocation restart above.
# ledgr-test-profile: review
testthat::test_that("the restarted run conserves cash, reconciles its fees and keeps every position equal to its lots", {
  ledgr_test_claim("LCL-0628", block = "LTB-0628", rule = "contract-execution-accounting-events", kind = "invariant")
  testthat::expect_identical(ledgr_test_invariant_violations(restart_rerun(), restart_def$opening_cash), character())
})

# Review profile: each scenario runs again on unchanged and on halved bars.
# The unseeded run draws from the caller's stream, which every unseeded run
# leaves as it found it (LTB-0602), so both runs start from the same state.
# The restart is replayed whole through restart_def$execute: the attempt that
# fails on day 5 and the rerun, on the unchanged and on the halved snapshot;
# the cutoff (day 6) lies after the failure, so the rerun's restarted stream
# up to it is compared.
# ledgr-test-profile: review
testthat::test_that("halving later bars changes nothing up to the cutoff in the seeded, unseeded and restart runs", {
  ledgr_test_claim("LCL-0629", block = "LTB-0629", rule = "contract-execution-decision-and-fill-contexts", kind = "invariant")
  testthat::skip_if_not_installed("TTR")
  cutoff <- as.POSIXct("2021-01-10", tz = "UTC")
  testthat::expect_identical(ledgr_test_lookahead_violations("surface_seeded", cutoff), character(), label = "seeded")
  unseeded <- utils::modifyList(ledgr_test_references$surface_seeded, list(run_id = "lw-surface-unseeded", seed = NULL))
  withr::local_seed(20261111L, .rng_kind = "Mersenne-Twister", .rng_normal_kind = "Inversion", .rng_sample_kind = "Rejection")
  testthat::expect_identical(ledgr_test_lookahead_violations("surface_unseeded", cutoff, def = unseeded), character(),
                             label = "unseeded")
  testthat::expect_identical(ledgr_test_lookahead_violations("s5_restart_plain", as.POSIXct("2020-01-06 16:00:00", tz = "UTC"),
                                                             def = restart_def), character(), label = "restart")
})
