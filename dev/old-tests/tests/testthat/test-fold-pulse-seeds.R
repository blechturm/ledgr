# Fold pulse seeds and the caller's RNG: pulse-seed rule v2 and its golden
# table, the pinned kind, the seeded and unseeded strategy streams on one
# calendar (straight run, fresh rerun, run window, scheduled skip, sweep with
# one and two workers, promotion), caller restore at every wrapped export,
# the rule's markers in configurations, candidates and stores, and
# configuration identity (contracts.md#contract-strategy-reproducibility);
# the shared checkers' rules on the pin runs
# (contracts.md#contract-execution-accounting-events,
# contracts.md#contract-execution-decision-and-fill-contexts).
#
# Reference: the pin's recorded surface witnesses (fixtures/fold-pulse-seeds/,
# PROVENANCE.md there) compared exactly, as canonical text. The witness
# strategy writes ctx$pulse_seed and a draw into the intent reasons of pulses
# 2, 3, 8, 9 and 14, and a second draw sets a target on every pulse, so the
# intents carry those pulses' seeds and the fills every pulse's draws. Below
# the independent-oracle heading: the golden table
# (fixtures/pulse-seed-v2-golden.csv, exact Python integers, never
# regenerated from ledgr), literal configuration hashes, run IDs and a
# snapshot hash.
# Invariant: the shared checkers on the seeded, unseeded and restart runs
# (this file owns the surface_seeded scenario's invariant and lookahead
# blocks); run-to-run equality of seeds, draws and tables on one calendar;
# the caller's kind, .Random.seed and next draws against an untouched session.
# Negative: the pin's recorded refusal of a configuration under another rule
# (fixtures/fold-pulse-seeds/refusals.csv); the contracted classes of
# old-marker, old-store and malformed-seed refusals, before any run row.
#
# Not tested here: the RNG source inventory, wrapper shapes and runtime
# tracer, and the RNG and store-append helper units (test-rng-isolation.R);
# the recorded promotion refusals on the pin's sweep
# (test-fold-sweeps-and-walk-forward.R); the store gate's other format
# constants (test-persistence-current-format.R); preflight's refusal of ambient
# draws in a parallel sweep (test-execution-event-staging.R).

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

# ledgr-test-profile: review
testthat::test_that("a seeded run hands its recorded pulses their rule-v2 seeds and draws the recorded seeded stream", {
  ledgr_test_claim("LCL-0600", block = "LTB-0600", rule = "contract-strategy-reproducibility", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  surface_expect_recorded("seeded")
})

# Review profile: compares the unseeded surface run, a second pin run.
# The fast lane keeps one pin run per area (maintainer, 2026-12-01).
# ledgr-test-profile: review
testthat::test_that("an unseeded run hands its recorded pulses a NULL seed and draws from the caller's own stream", {
  ledgr_test_claim("LCL-0601", block = "LTB-0601", rule = "contract-strategy-reproducibility", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  surface_expect_recorded("unseeded")
})

# Review profile: reads the caller's RNG after both surface runs.
# The fast lane keeps one pin run per area (maintainer, 2026-12-01).
# ledgr-test-profile: review
testthat::test_that("seeded and unseeded runs leave the caller's RNG kind and seed as the pin recorded them", {
  ledgr_test_claim("LCL-0602", block = "LTB-0602", rule = "contract-strategy-reproducibility", kind = "reference")
  testthat::skip_if_not_installed("TTR")
  for (case in c("seeded", "unseeded")) {
    frozen <- ledgr_test_frozen("fold-pulse-seeds", sprintf("surface-%s-rng-after.csv", case))
    testthat::expect_identical(surface_run(case)$rng_after, frozen, label = case)
  }
})

# Review profile: reads both surface runs' stored configurations.
# The fast lane keeps one pin run per area (maintainer, 2026-12-01).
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

# ledgr-test-profile: review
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

# Review profile: checks both surface runs (the unseeded one a second pin run).
# The fast lane keeps one pin run per area (maintainer, 2026-12-01).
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
    do.call(rbind, lapply(names(closes), function(id) {
      data.frame(ts_utc = at, instrument_id = id,
      open = closes[[id]], high = closes[[id]] + 1, low = closes[[id]] - 1, close = closes[[id]], volume = 1000,
      stringsAsFactors = FALSE)
    }))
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

# Blocks below keep an independent oracle where the pin has no record: the
# expected values are literals, hand arithmetic or a comparison stated in the
# block, on the smallest input that carries the rule.

# AAA on twelve daily bars from 2021-01-01 (ledgr_rng_test_bars("AAA", 12L)),
# sealed once per file as snapshot "id_cfg"; each block opens its own handle.
seed12_path <- local({
  path <- NULL
  function() {
    if (is.null(path)) {
      path <<- ledgr_test_fresh_path("id_cfg", envir = testthat::teardown_env())
      ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(ledgr_rng_test_bars("AAA", 12L), db_path = path,
                                                                 snapshot_id = "id_cfg"))
    }
    path
  }
})
seed12_open <- function(envir = parent.frame()) {
  snapshot <- ledgr::ledgr_snapshot_open(seed12_path(), "id_cfg")
  withr::defer(ledgr::ledgr_snapshot_close(snapshot), envir = envir)
  snapshot
}
seed12_experiment <- function(snapshot, strategy, ...) {
  ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1e5),
                          cost_model = ledgr::ledgr_cost_zero(), ...)
}

testthat::test_that("pulse-seed rule 2 reproduces the independent golden table and refuses malformed seeds and pulse indices", {
  ledgr_test_claim("LCL-0940", block = "LTB-0940", rule = "contract-strategy-reproducibility", kind = "reference")
  golden <- utils::read.csv(testthat::test_path("fixtures", "pulse-seed-v2-golden.csv"),
                            colClasses = c("numeric", "numeric", "integer"))
  testthat::expect_identical(nrow(golden), 63L)
  testthat::expect_setequal(unique(golden$execution_seed),
                            c(-2147483647, -1, 0, 1, 2, 7, 2591, 2147483646, 2147483647))
  testthat::expect_setequal(unique(golden$pulse_idx), c(1, 2, 3, 65535, 65536, 65537, 2147483647))
  for (s in unique(golden$execution_seed)) {
    rows <- golden[golden$execution_seed == s, , drop = FALSE]
    got <- ledgr:::ledgr_pulse_seeds(as.integer(s), rows$pulse_idx)
    testthat::expect_type(got, "integer")
    testthat::expect_identical(got, rows$pulse_seed, info = paste("rule 2 golden row, execution seed", s))
  }
  # The vector equals its elementwise reads, and a double seed the integer one.
  vec <- ledgr:::ledgr_pulse_seeds(7L, 1:3)
  testthat::expect_identical(vec, vapply(1:3, function(p) ledgr:::ledgr_pulse_seeds(7L, p), integer(1)))
  testthat::expect_identical(ledgr:::ledgr_pulse_seeds(7, 1:3), vec)
  testthat::expect_identical(vec, c(373418371L, 879019655L, 530954868L))
  for (s in c(-2147483647L, -1L, 0L, 2147483647L)) {
    v <- ledgr:::ledgr_pulse_seeds(s, c(1, 65535, 65536, 65537, 2147483646, 2147483647))
    testthat::expect_true(!anyNA(v) && all(v >= 1L & v <= 2147483647L), info = paste("rule 2 range, seed", s))
  }
  testthat::expect_null(ledgr:::ledgr_pulse_seeds(NULL, 1:3))
  testthat::expect_identical(ledgr:::ledgr_pulse_seeds(7L, integer()), integer())
  # Seed -2147483648 is NA_integer_; pulse index 0 is not on the axis.
  for (bad in list(-2147483648, NA_integer_, 1.5)) {
    testthat::expect_error(ledgr:::ledgr_pulse_seeds(bad, 1L), class = "ledgr_invalid_args")
  }
  for (bad in list(0L, -1L, 1.5, NA_integer_, 2147483648, c(1, Inf), "1")) {
    testthat::expect_error(ledgr:::ledgr_pulse_seeds(7L, bad), class = "ledgr_invalid_args",
                           info = paste("pulse index", paste(format(bad), collapse = " ")))
  }
})

# The same-calendar witness on seed12, once per file. One recording strategy
# draws withr::with_seed(ctx$pulse_seed, sample.int(10L, 1L)) (1 when
# unseeded) plus an ambient runif(), and with option ledgr.ps_fail set fails
# on 2021-01-04, its fourth pulse. The runs: straight with seed 7; unseeded;
# a failed seeded attempt and its fresh rerun under one run ID; a run window
# 2021-01-05 to 2021-01-10; that window as its own snapshot, seeded and
# unseeded; and, on a calendar with declared sessions, a straight run and a
# run scheduled on its days 3 and 6. Each keeps the seeds its
# strategy saw (ctx$pulse_seed named by pulse, ctx$seed), its fills, ledger
# and equity, and how often the pulse-seed vector, the derived-seed hash and
# canonical JSON were computed during it.
same_calendar_execute <- function() {
  rec <- new.env(parent = emptyenv())
  strategy <- function(ctx, params) {
    rec$ts <- c(rec$ts, ctx$ts_utc)
    rec$pulse_seed <- c(rec$pulse_seed, if (is.null(ctx$pulse_seed)) NA_integer_ else ctx$pulse_seed)
    rec$seed <- c(rec$seed, if (is.null(ctx$seed)) NA_integer_ else ctx$seed)
    if (isTRUE(getOption("ledgr.ps_fail")) && identical(ctx$ts_utc, "2021-01-04T00:00:00Z")) stop("restart probe failure")
    targets <- ctx$flat()
    qty <- if (is.null(ctx$pulse_seed)) 1L else withr::with_seed(ctx$pulse_seed, sample.int(10L, 1L))
    targets[[1L]] <- qty + (stats::runif(1L) > 0.25)
    targets
  }
  counted <- c("ledgr_pulse_seeds", "ledgr_derive_seed", "canonical_json")
  counts <- new.env(parent = emptyenv())
  ns <- asNamespace("ledgr")
  counter <- function(name) {
    original <- get(name, envir = ns)
    function(...) {
      counts[[name]] <- counts[[name]] + 1L
      original(...)
    }
  }
  testthat::local_mocked_bindings(ledgr_pulse_seeds = counter("ledgr_pulse_seeds"),
                                  ledgr_derive_seed = counter("ledgr_derive_seed"),
                                  canonical_json = counter("canonical_json"), .package = "ledgr")
  run <- function(exp, ..., window = NULL) {
    rec$ts <- character()
    rec$pulse_seed <- integer()
    rec$seed <- integer()
    for (name in counted) counts[[name]] <- 0L
    bt <- tryCatch(suppressWarnings(if (is.null(window)) ledgr::ledgr_run(exp, ...) else
      ledgr_run_window(exp, window = window, ...)), error = identity)
    out <- list(pulse_seed = stats::setNames(rec$pulse_seed, rec$ts), seed = rec$seed,
                counts = vapply(counted, function(name) counts[[name]], integer(1)))
    if (inherits(bt, "error")) return(c(out, list(error = bt)))
    on.exit(close(bt))
    c(out, list(fills = ledgr_rng_test_fills(bt), ledger = as.data.frame(ledgr::ledgr_results(bt, "ledger")),
                equity = as.data.frame(ledgr::ledgr_results(bt, "equity"))))
  }
  snapshot <- seed12_open()
  full <- seed12_experiment(snapshot, strategy)
  out <- list()
  out$straight <- run(full, run_id = "ps-straight", seed = 7L)
  out$unseeded <- run(full, run_id = "ps-unseeded")
  out$attempt <- withr::with_options(list(ledgr.ps_fail = TRUE), run(full, run_id = "ps-restart", seed = 7L))
  out$rerun <- run(full, run_id = "ps-restart", seed = 7L)
  out$window <- run(full, run_id = "ps-window", seed = 7L,
                    window = ledgr_experiment_window(full, "2021-01-05", "2021-01-10"))
  bars <- ledgr_rng_test_bars("AAA", 12L)
  path <- ledgr_test_fresh_path("ps_slice")
  ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(
    bars[bars$ts_utc >= as.POSIXct("2021-01-05", tz = "UTC") & bars$ts_utc <= as.POSIXct("2021-01-10", tz = "UTC"), ],
    db_path = path, snapshot_id = "ps_slice"))
  slice <- ledgr::ledgr_snapshot_open(path, "ps_slice")
  on.exit(ledgr::ledgr_snapshot_close(slice), add = TRUE)
  out$slice <- run(seed12_experiment(slice, strategy), run_id = "ps-slice", seed = 7L)
  out$slice_unseeded <- run(seed12_experiment(slice, strategy), run_id = "ps-slice-unseeded")
  # A schedule needs declared sessions: the session fixture of
  # helper-history-fixtures.R, straight and scheduled on its days 3 and 6.
  sessions <- history_fixture(strategy = strategy, features = list())
  on.exit(ledgr::ledgr_snapshot_close(sessions$snapshot), add = TRUE)
  out$sessions <- run(sessions$exp, run_id = "ps-sessions", seed = 7L)
  out$sessions_axis <- format(sessions$axis, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  scheduled <- history_fixture(strategy = strategy, features = list(),
                                    schedule = ledgr::ledgr_schedule_dates(sessions$days[c(3L, 6L)]))
  on.exit(ledgr::ledgr_snapshot_close(scheduled$snapshot), add = TRUE)
  out$scheduled <- run(scheduled$exp, run_id = "ps-scheduled", seed = 7L)
  out
}
same_calendar <- local({
  done <- NULL
  function() {
    if (is.null(done)) done <<- tryCatch(same_calendar_execute(), error = identity)
    completed(done, "the same-calendar runs")
  }
})

# Review profile: ten durable runs on two calendars.
# ledgr-test-profile: review
testthat::test_that("a straight run, a fresh rerun, a run window and a scheduled skip read the rule-2 seeds of their own calendar", {
  ledgr_test_claim("LCL-0941", block = "LTB-0941", rule = "contract-strategy-reproducibility", kind = "invariant",
                   faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "control_unrelated", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "skip_calls_strategy", "targets_wrong_refusal", "worker_capacity_lowered", "write_in_loop", "zv_valued_prefix_reported"))
  out <- same_calendar()
  for (case in setdiff(names(out), c("attempt", "sessions_axis"))) {
    testthat::expect_false(inherits(out[[case]]$error, "error"),
                           info = paste(case, "run completes:", conditionMessage(out[[case]]$error %||% simpleCondition(""))))
  }
  straight <- out$straight$pulse_seed
  testthat::expect_identical(unname(straight), ledgr:::ledgr_pulse_seeds(7L, 1:12),
                             info = "a straight run's ctx$pulse_seed follows rule 2 on every pulse of its calendar")
  golden <- utils::read.csv(testthat::test_path("fixtures", "pulse-seed-v2-golden.csv"),
                            colClasses = c("numeric", "numeric", "integer"))
  testthat::expect_identical(unname(straight[1:3]), golden$pulse_seed[golden$execution_seed == 7 & golden$pulse_idx <= 3])
  testthat::expect_identical(out$straight$seed, rep(7L, 12L), info = "ctx$seed is the run's execution seed on every pulse")
  testthat::expect_true(length(out$unseeded$pulse_seed) == 12L && all(is.na(out$unseeded$pulse_seed)),
                        info = "an unseeded run hands every pulse a NULL pulse seed")
  # A failed attempt and its fresh rerun: the rerun restarts at pulse one.
  testthat::expect_true(inherits(out$attempt$error, "error"))
  testthat::expect_identical(out$attempt$pulse_seed, straight[1:4])
  testthat::expect_identical(out$rerun$pulse_seed, straight, info = "a fresh rerun reads the straight run's seeds")
  testthat::expect_true(length(unique(out$straight$fills$qty)) >= 2L)
  testthat::expect_equal(out$rerun$fills, out$straight$fills, info = "a fresh rerun draws the straight run's stream")
  # A run window reads its own calendar's seeds, as the window's own snapshot does.
  testthat::expect_identical(unname(out$window$pulse_seed), ledgr:::ledgr_pulse_seeds(7L, 1:6))
  testthat::expect_identical(out$window$pulse_seed, out$slice$pulse_seed)
  testthat::expect_true(length(unique(out$window$fills$qty)) >= 2L)
  testthat::expect_equal(out$window$fills, out$slice$fills, info = "a run window draws its own calendar's stream")
  # A scheduled skip computes but does not read its pulse's seed.
  sessions <- out$sessions$pulse_seed
  testthat::expect_identical(names(sessions), out$sessions_axis)
  testthat::expect_identical(unname(sessions), ledgr:::ledgr_pulse_seeds(7L, seq_along(out$sessions_axis)))
  due <- out$sessions_axis[c(3L, 6L)]
  testthat::expect_identical(names(out$scheduled$pulse_seed), due, info = "a skipped pulse calls no strategy")
  testthat::expect_identical(out$scheduled$pulse_seed, sessions[due])
  testthat::expect_identical(unname(out$scheduled$pulse_seed), ledgr:::ledgr_pulse_seeds(7L, c(3L, 6L)))
})

# Review profile: reads the same-calendar runs' pulse-seed call counts.
# ledgr-test-profile: review
testthat::test_that("a seeded fold computes its pulse-seed vector once, with no derived-seed hash and no per-pulse JSON", {
  ledgr_test_claim("LCL-0942", block = "LTB-0942", rule = "contract-strategy-reproducibility", kind = "negative")
  testthat::expect_false(exists("ledgr_derive_pulse_seed", envir = asNamespace("ledgr"), inherits = FALSE))
  out <- same_calendar()
  counted <- c("straight", "unseeded", "slice", "slice_unseeded")
  testthat::expect_false(any(vapply(out[counted], function(x) inherits(x$error, "error"), logical(1))),
                         info = "the counted runs complete")
  for (case in c("straight", "slice")) {
    testthat::expect_identical(unname(out[[case]]$counts[c("ledgr_pulse_seeds", "ledgr_derive_seed")]), c(1L, 0L),
                               info = paste(case, "seeded: one pulse-seed vector, no derived-seed hash"))
  }
  for (case in c("unseeded", "slice_unseeded")) {
    testthat::expect_identical(unname(out[[case]]$counts[c("ledgr_pulse_seeds", "ledgr_derive_seed")]), c(0L, 0L),
                               info = paste(case, "unseeded: no pulse-seed vector"))
  }
  # JSON work added by the seed does not grow with the calendar (12 against 6 pulses).
  json <- vapply(out[c("straight", "unseeded", "slice", "slice_unseeded")], function(x) x$counts[["canonical_json"]], integer(1))
  testthat::expect_identical(json[["straight"]] - json[["unseeded"]], json[["slice"]] - json[["slice_unseeded"]])
})

# Review profile: reads the same-calendar restart's ledger and equity.
# ledgr-test-profile: review
testthat::test_that("a fresh rerun of a failed seeded attempt replays the ambient stream from pulse one, so its ledger and equity equal the straight run's", {
  ledgr_test_claim("LCL-0943", block = "LTB-0943", rule = "contract-strategy-reproducibility", kind = "invariant")
  out <- same_calendar()
  testthat::expect_false(inherits(out$straight$error, "error") || inherits(out$rerun$error, "error"),
                         info = "the straight run and the fresh rerun complete")
  # A fresh attempt has its own run_id and event_id; every other value must agree.
  strip <- function(x) {
    x[c("run_id", "event_id")] <- NULL
    rownames(x) <- NULL
    x
  }
  testthat::expect_identical(strip(out$rerun$ledger), strip(out$straight$ledger))
  testthat::expect_identical(strip(out$rerun$equity), strip(out$straight$equity))
})

# Review profile: a sweep, a straight run and a promotion per candidate, and
# sweeps with one and two workers (workers).
# ledgr-test-profile: review
testthat::test_that("sweep candidates with one and two workers and their promotions read a straight run's pulse seeds", {
  ledgr_test_claim("LCL-0944", block = "LTB-0944", rule = "contract-strategy-reproducibility", kind = "invariant",
                   faults = c("drop_hold", "worker_capacity_lowered"))
  snapshot <- seed12_open()
  rec <- new.env(parent = emptyenv())
  strategy <- function(ctx, params) {
    rec$ts <- c(rec$ts, ctx$ts_utc)
    rec$seed <- c(rec$seed, if (is.null(ctx$pulse_seed)) NA_integer_ else ctx$pulse_seed)
    rec$tag <- c(rec$tag, params$tag)
    targets <- ctx$flat()
    targets[[1L]] <- params$qty
    targets
  }
  seen <- function(tag) stats::setNames(rec$seed[rec$tag == tag], rec$ts[rec$tag == tag])
  clear <- function() rec$ts <- rec$seed <- rec$tag <- NULL
  exp <- seed12_experiment(snapshot, strategy)
  sw <- suppressWarnings(ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(a = list(strategy = list(tag = "a", qty = 1)),
                                                                        b = list(strategy = list(tag = "b", qty = 2))), seed = 7L))
  testthat::expect_identical(attr(sw, "seed_contract"), "ledgr_seed_v2")
  in_sweep <- list(a = seen("a"), b = seen("b"))
  for (label in c("a", "b")) {
    candidate <- ledgr::ledgr_candidate(sw, label)
    testthat::expect_identical(candidate$provenance$seed_contract, "ledgr_seed_v2")
    clear()
    close(suppressWarnings(ledgr::ledgr_run(exp, params = candidate$params, run_id = paste0("ps-sweep-straight-", label),
                                            seed = candidate$execution_seed)))
    straight <- seen(label)
    clear()
    close(suppressWarnings(ledgr::ledgr_promote(exp, candidate, run_id = paste0("ps-sweep-promoted-", label))))
    testthat::expect_length(straight, 12L)
    testthat::expect_identical(in_sweep[[label]], straight, info = paste(label, "sweep candidate reads the straight run's seeds"))
    testthat::expect_identical(seen(label), straight, info = paste(label, "promotion reads the straight run's seeds"))
    testthat::expect_identical(unname(straight), ledgr:::ledgr_pulse_seeds(candidate$execution_seed, 1:12), info = label)
  }
  # Two workers cannot write back to a recorder, so the witness is economic:
  # targets follow the pulse seed, and one worker, two workers and a straight
  # run agree.
  testthat::skip_if_not_installed("mirai")
  seed_targets <- function(ctx, params) {
    targets <- ctx$flat()
    if (!is.null(ctx$pulse_seed)) targets[[1L]] <- (ctx$pulse_seed %% 5L) + params$qty
    targets
  }
  econ <- seed12_experiment(snapshot, seed_targets)
  grid <- ledgr::ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 3)))
  retain <- ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed")
  w1 <- suppressWarnings(ledgr::ledgr_sweep(econ, grid, seed = 7L, retain = retain, workers = 1L))
  w2 <- suppressWarnings(ledgr::ledgr_sweep(econ, grid, seed = 7L, retain = retain, workers = 2L))
  testthat::expect_identical(w2$execution_seed, w1$execution_seed)
  testthat::expect_identical(w2$final_equity, w1$final_equity, info = "two workers give one worker's results")
  testthat::expect_identical(w2$n_trades, w1$n_trades)
  testthat::expect_true(all(w1$n_trades >= 1L))
  for (label in c("a", "b")) {
    candidate <- ledgr::ledgr_candidate(w1, label)
    straight <- suppressWarnings(ledgr::ledgr_run(econ, params = candidate$params, run_id = paste0("ps-econ-", label),
                                                  seed = candidate$execution_seed))
    equity <- ledgr::ledgr_results(straight, "equity")
    close(straight)
    testthat::expect_equal(w1$final_equity[w1$candidate_id == label], equity$equity[[nrow(equity)]], tolerance = 1e-10)
  }
})

# Counts snapshot holds and ledgr_run() calls while a refused promotion runs;
# the refusal must come before either, and leave the run list unchanged.
expect_promote_refused <- function(exp, candidate, run_id) {
  holds <- 0L
  runs <- 0L
  hold <- ledgr_snapshot_hold
  run <- ledgr_run
  testthat::local_mocked_bindings(ledgr_snapshot_hold = function(...) {
    holds <<- holds + 1L
    hold(...)
  }, ledgr_run = function(...) {
    runs <<- runs + 1L
    run(...)
  }, .package = "ledgr")
  before <- ledgr::ledgr_run_list(exp$snapshot)$run_id
  err <- testthat::expect_error(ledgr::ledgr_promote(exp, candidate, run_id = run_id), class = "ledgr_seed_rule_mismatch")
  testthat::expect_s3_class(err, "ledgr_invalid_args")
  testthat::expect_identical(c(holds = holds, runs = runs), c(holds = 0L, runs = 0L),
                             info = paste(run_id, "refused before any snapshot hold or run"))
  testthat::expect_identical(ledgr::ledgr_run_list(exp$snapshot)$run_id, before, info = run_id)
}

testthat::test_that("promotion refuses a sweep candidate with an old or missing seed marker before any hold or run, and a current one promotes with the markers", {
  ledgr_test_claim("LCL-0945", block = "LTB-0945", rule = "contract-strategy-reproducibility", kind = "negative",
                   faults = c("drop_hold", "fill_price_ulp"))
  snapshot <- seed12_open()
  exp <- seed12_experiment(snapshot, ledgr_rng_test_flat_strategy)
  sw <- suppressWarnings(ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(a = list(strategy = list(qty = 1))), seed = 7L))
  candidate <- ledgr::ledgr_candidate(sw, "a")
  testthat::expect_identical(candidate$provenance$seed_contract, "ledgr_seed_v2")
  testthat::expect_null(candidate$provenance$pulse_seed_contract)
  key <- ledgr::ledgr_candidate_reproduction_key(candidate)
  testthat::expect_identical(key$seed$seed_contract, "ledgr_seed_v2")
  testthat::expect_false("pulse_seed_contract" %in% names(key$seed))
  for (marker in c("old", "missing")) {
    changed <- candidate
    changed$provenance["seed_contract"] <- list(if (marker == "old") "ledgr_seed_v1" else NULL)
    expect_promote_refused(exp, changed, paste0("ps-marker-", marker))
  }
  promoted <- suppressWarnings(ledgr::ledgr_promote(exp, candidate, run_id = "ps-marker-current"))
  on.exit(close(promoted), add = TRUE)
  testthat::expect_identical(promoted$config$engine$seed, candidate$execution_seed)
  testthat::expect_identical(promoted$config$engine$pulse_seed_rule, 2L)
  context <- ledgr::ledgr_promotion_context(promoted)
  testthat::expect_identical(context$source_sweep$seed_contract, "ledgr_seed_v2")
  testthat::expect_null(context$source_sweep$pulse_seed_contract)
})

# Review profile: two walk-forward sessions, each with promotions and a reopen.
# ledgr-test-profile: review
testthat::test_that("walk-forward candidates copy the results' pulse-seed marker, and old, missing or changed markers are refused before any run", {
  ledgr_test_claim("LCL-0946", block = "LTB-0946", rule = "contract-strategy-reproducibility", kind = "negative",
                   faults = c("drop_hold"))
  for (seed in list(7L, NULL)) {
    label <- if (is.null(seed)) "unseeded" else "seeded"
    fx <- ledgr_rng_test_walk_forward(db_path = ledgr_test_fresh_path(paste0("ps_wf_", label)))
    on.exit(ledgr::ledgr_snapshot_close(fx$snapshot), add = TRUE)
    wf <- suppressWarnings(ledgr::ledgr_walk_forward(fx$exp, fx$grid, fx$folds, ledgr::ledgr_rule_argmax("sharpe_ratio"),
                                                     seed = seed))
    lapply(wf$test_runs, close)
    testthat::expect_identical(attr(wf, "pulse_seed_contract"), "ledgr_seed_v2")
    current <- ledgr::ledgr_candidate(wf, fold_seq = 1L)
    testthat::expect_identical(current$provenance$seed_contract, "ledgr_walk_forward_seed_v1")
    testthat::expect_identical(current$provenance$pulse_seed_contract, "ledgr_seed_v2")
    testthat::expect_identical(current$sweep_meta$pulse_seed_contract, "ledgr_seed_v2")
    testthat::expect_identical(is.na(current$execution_seed), is.null(seed), info = label)
    key <- ledgr::ledgr_candidate_reproduction_key(current)
    testthat::expect_identical(key$seed[c("seed_contract", "pulse_seed_contract")],
                               list(seed_contract = "ledgr_walk_forward_seed_v1", pulse_seed_contract = "ledgr_seed_v2"))
    # The results attribute changed, then the candidate extracted.
    old_wf <- wf
    attr(old_wf, "pulse_seed_contract") <- "ledgr_seed_v1"
    old <- ledgr::ledgr_candidate(old_wf, fold_seq = 1L)
    testthat::expect_identical(c(old$provenance$pulse_seed_contract, old$sweep_meta$pulse_seed_contract),
                               c("ledgr_seed_v1", "ledgr_seed_v1"))
    expect_promote_refused(fx$exp, old, paste0("ps-wf-old-", label))
    missing_wf <- wf
    attr(missing_wf, "pulse_seed_contract") <- NULL
    missing_marker <- ledgr::ledgr_candidate(missing_wf, fold_seq = 1L)
    testthat::expect_false("pulse_seed_contract" %in% names(missing_marker$provenance))
    testthat::expect_null(missing_marker$sweep_meta$pulse_seed_contract)
    expect_promote_refused(fx$exp, missing_marker, paste0("ps-wf-missing-", label))
    derivation <- current
    derivation$provenance$seed_contract <- "ledgr_seed_v2"
    expect_promote_refused(fx$exp, derivation, paste0("ps-wf-derivation-", label))
    promoted <- suppressWarnings(ledgr::ledgr_promote(fx$exp, current, run_id = paste0("ps-wf-current-", label)))
    context <- ledgr::ledgr_promotion_context(promoted)
    close(promoted)
    testthat::expect_identical(context$source_sweep[c("seed_contract", "pulse_seed_contract")],
                               list(seed_contract = "ledgr_walk_forward_seed_v1", pulse_seed_contract = "ledgr_seed_v2"))
    # Reopening stamps the marker from the constant after the store gate.
    reopened <- ledgr::ledgr_walk_forward_open(fx$snapshot, wf$session_id)
    testthat::expect_identical(attr(reopened, "pulse_seed_contract"), "ledgr_seed_v2")
    testthat::expect_identical(ledgr::ledgr_candidate(reopened, fold_seq = 1L)$provenance$pulse_seed_contract, "ledgr_seed_v2")
  }
})

testthat::test_that("an experiment store whose format fingerprint lacks the pulse-seed rule constant is refused when opened", {
  ledgr_test_claim("LCL-0947", block = "LTB-0947", rule = "contract-strategy-reproducibility", kind = "negative")
  path <- ledgr_test_fixture_copy("witness_daily")
  # The fingerprint is rewritten first, on a never-used copy, through a raw connection.
  prior <- ledgr:::ledgr_store_format_bindings()
  prior[["ledgr_pulse_seed_rule_version"]] <- NULL
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path)
  DBI::dbExecute(con, "UPDATE ledgr_schema_metadata SET value = ? WHERE key = 'format_fingerprint'",
                 params = list(as.character(ledgr:::ledgr_store_format_json(prior))))
  DBI::dbDisconnect(con, shutdown = TRUE)
  err <- testthat::expect_error(ledgr::ledgr_snapshot_open(path, "lw_witness"), class = "ledgr_store_rebuild_required")
  testthat::expect_identical(err$cause, "fingerprint_mismatch")
  testthat::expect_identical(err$differing_constants, "ledgr_pulse_seed_rule_version")
})

testthat::test_that("identical canonical bar input keeps its recorded snapshot hash under the unchanged content hash rule", {
  ledgr_test_claim("LCL-0948", block = "LTB-0948", rule = "contract-strategy-reproducibility", kind = "reference")
  bars <- ledgr_rng_test_bars("AAA", 10L)
  hash <- vapply(c("ps2_hash_a", "ps2_hash_b"), function(id) {
    snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = ledgr_test_fresh_path(id), snapshot_id = id)
    on.exit(ledgr::ledgr_snapshot_close(snapshot))
    ledgr::ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]]
  }, character(1))
  # The same input hashed to this value before the pulse-seed rule changed.
  testthat::expect_identical(unname(hash), rep("b54a78e3c666400c17a9670addcd2b51212ad1adef8519e6e72a045361d515d4", 2L))
  testthat::expect_identical(ledgr:::ledgr_snapshot_content_hash_rule_version, 4L)
})

# Review profile: two durable runs (about 2.5 s), over the fast lane's budget.
# ledgr-test-profile: review
testthat::test_that("a seeded configuration's identity differs from its base form by the pulse-seed rule field only, at the recorded hashes and run IDs", {
  ledgr_test_claim("LCL-0949", block = "LTB-0949", rule = "contract-strategy-reproducibility", kind = "reference",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- seed12_open()
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets[[1L]] <- params$qty
    targets
  }
  exp <- seed12_experiment(snapshot, strategy)
  seeded <- suppressWarnings(ledgr::ledgr_run(exp, params = list(qty = 1), seed = 7L))
  unseeded <- suppressWarnings(ledgr::ledgr_run(exp, params = list(qty = 1)))
  on.exit({
    close(seeded)
    close(unseeded)
  }, add = TRUE)
  # Identity rule 6 values; the base seeded hash is the seeded payload without
  # engine.pulse_seed_rule.
  base_seeded_hash <- "148ceda6e55e53f772b181626fc80dfeb8ff2e7a1d089d662caa3d9be3487bc6"
  testthat::expect_identical(ledgr::ledgr_run_info(snapshot, unseeded$run_id)$config_hash,
                             "7f63d302fc6aee671266d1e7d731541d88ff388156ef0117d7f979fcca6879ca")
  testthat::expect_identical(unseeded$run_id, "run_6ee9bc447ae23ad1")
  testthat::expect_identical(ledgr::ledgr_run_info(snapshot, seeded$run_id)$config_hash,
                             "df3d281f7601d566f20477766fd9d80dab4e6bc00c7550a1d2791f3f0fa3551a")
  testthat::expect_identical(seeded$run_id, "run_ba2d8279bdc8cf77")
  base_form <- seeded$config
  base_form$engine$pulse_seed_rule <- NULL
  testthat::expect_identical(ledgr:::config_hash(base_form), base_seeded_hash,
                             info = "removing the rule field restores the base seeded hash")
})

# Review profile: three seeded runs under three caller kinds, the simulators,
# and two seeded runs of a signal strategy.
# ledgr-test-profile: review
testthat::test_that("seeded folds and simulators do not depend on the caller's kind, and signal strategies and adapter indicators draw like the caller's own code", {
  ledgr_test_claim("LCL-0950", block = "LTB-0950", rule = "contract-strategy-reproducibility", kind = "invariant",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  ledgr_rng_test_local_restore()
  fx <- ledgr_rng_test_experiment(ledgr_rng_test_ambient_strategy, ids = c("AAA", "BBB", "CCC"),
                                  db_path = ledgr_test_fresh_path("rng_kind"), snapshot_id = "rng_kind")
  on.exit(ledgr::ledgr_snapshot_close(fx$snapshot), add = TRUE)
  states <- c("mt", "lecuyer", "absent_lecuyer")
  fills <- sims <- pits <- list()
  for (state in states) {
    ledgr_rng_test_set_state(state)
    bt <- suppressWarnings(ledgr::ledgr_run(fx$exp, params = list(qty = 5), run_id = paste0("kind-", state), seed = 7L))
    fills[[state]] <- ledgr_rng_test_fills(bt)
    close(bt)
    ledgr_rng_test_set_state(state)
    sims[[state]] <- ledgr::ledgr_sim_bars(n_instruments = 2, n_days = 15, seed = 3L)
    pits[[state]] <- ledgr::ledgr_sim_pit_inputs(c("A1", "A2", "A3", "A4"), from = "2020-01-01", to = "2020-01-31", seed = 3L)$bars
  }
  testthat::expect_gt(nrow(fills$mt), 2L)
  for (state in states[-1L]) {
    testthat::expect_identical(fills[[state]], fills$mt, info = paste("seeded fold under caller kind", state))
    testthat::expect_identical(sims[[state]], sims$mt, info = paste("ledgr_sim_bars under caller kind", state))
    testthat::expect_identical(pits[[state]], pits$mt, info = paste("ledgr_sim_pit_inputs under caller kind", state))
  }
  # The strategy from ledgr_signal_strategy() draws inside a run like any
  # strategy (the run restores the caller), and called directly is the caller's code.
  strat <- ledgr::ledgr_signal_strategy(function(ctx) if (stats::runif(1) > 0.5) c(AAA = "LONG") else c(AAA = "FLAT"))
  signal <- ledgr_rng_test_experiment(strat, n = 30L, db_path = ledgr_test_fresh_path("rng_signal"), snapshot_id = "rng_signal")
  on.exit(ledgr::ledgr_snapshot_close(signal$snapshot), add = TRUE)
  set.seed(42L)
  before <- ledgr_rng_test_seed()
  run_1 <- suppressWarnings(ledgr::ledgr_run(signal$exp, run_id = "signal-1", seed = 7L))
  testthat::expect_identical(ledgr_rng_test_seed(), before)
  run_2 <- suppressWarnings(ledgr::ledgr_run(signal$exp, run_id = "signal-2", seed = 7L))
  fills_1 <- ledgr_rng_test_fills(run_1)
  testthat::expect_identical(ledgr_rng_test_fills(run_2), fills_1)
  close(run_1)
  close(run_2)
  testthat::expect_gte(nrow(fills_1), 4L)
  testthat::expect_true(all(c("BUY", "SELL") %in% toupper(fills_1$side)), info = "the signal varies across pulses")
  set.seed(1L)
  invisible(stats::runif(1))
  second <- stats::runif(1)
  set.seed(1L)
  strat(list(universe = "AAA", buyable = stats::setNames(TRUE, "AAA")), list())
  testthat::expect_identical(stats::runif(1), second, info = "a direct signal-strategy call advances the caller's stream")
  ind <- ledgr::ledgr_adapter_r(function(x) x + sample.int(10L, 1L), id = "rng_adapter", requires_bars = 2)
  set.seed(1L)
  invisible(sample.int(10L, 1L))
  after_draw <- stats::runif(1)
  set.seed(1L)
  ind$fn(data.frame(close = c(1, 2, 3)))
  testthat::expect_identical(stats::runif(1), after_draw, info = "a direct adapter call advances the caller's stream")
})

# Review profile: sweeps with one and two workers (workers).
# ledgr-test-profile: review
testthat::test_that("the contract recipe gives identical fills with one and two workers and in the committed run", {
  ledgr_test_claim("LCL-0951", block = "LTB-0951", rule = "contract-strategy-reproducibility", kind = "invariant",
                   faults = c("batch_fault", "control_simple_unrelated_error", "control_unrelated", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "simple_close_sign", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  testthat::skip_if_not_installed("mirai")
  testthat::skip_if_not_installed("withr")
  ledgr_rng_test_local_restore()
  fx <- ledgr_rng_test_experiment(ledgr_rng_test_recipe_strategy, ids = sprintf("S%02d", 1:6),
                                  db_path = ledgr_test_fresh_path("rng_recipe"), snapshot_id = "rng_recipe")
  on.exit(ledgr::ledgr_snapshot_close(fx$snapshot), add = TRUE)
  grid <- ledgr::ledgr_grid_named(a = list(strategy = list(k = 2, qty = 10)), b = list(strategy = list(k = 3, qty = 5)))
  retain <- ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed")
  w1 <- suppressWarnings(ledgr::ledgr_sweep(fx$exp, grid, seed = 7L, retain = retain, workers = 1L))
  w2 <- suppressWarnings(ledgr::ledgr_sweep(fx$exp, grid, seed = 7L, retain = retain, workers = 2L))
  testthat::expect_identical(w1$status, c("DONE", "DONE"))
  testthat::expect_identical(w2$status, w1$status)
  t1 <- as.data.frame(ledgr::ledgr_sweep_trades(w1))
  t2 <- as.data.frame(ledgr::ledgr_sweep_trades(w2))
  testthat::expect_gte(nrow(t1), 10L)
  keep <- c("candidate_id", "trade_seq", "close_ts_utc", "realized_pnl", "win_loss")
  testthat::expect_identical(t2[keep], t1[keep], info = "two workers give one worker's trades")
  testthat::expect_identical(as.data.frame(ledgr::ledgr_sweep_returns(w2))$equity, as.data.frame(ledgr::ledgr_sweep_returns(w1))$equity)
  testthat::expect_identical(w2$final_equity, w1$final_equity)
  bt <- suppressWarnings(ledgr::ledgr_run(fx$exp, params = w1$params[[1L]], run_id = "recipe-run", seed = w1$execution_seed[[1L]]))
  on.exit(close(bt), add = TRUE)
  testthat::expect_identical(as.data.frame(ledgr::ledgr_results(bt, "trades"))$realized_pnl,
                             t1$realized_pnl[t1$candidate_id == w1$candidate_id[[1L]]], info = "the committed run gives the sweep's trades")
})

# Review profile: a backtest, a run and a sweep of an ambient-RNG strategy.
# ledgr-test-profile: review
testthat::test_that("an ambient-RNG strategy gives identical results through ledgr_backtest, ledgr_run and ledgr_sweep from one caller seed", {
  ledgr_test_claim("LCL-0952", block = "LTB-0952", rule = "contract-strategy-reproducibility", kind = "invariant",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  ledgr_rng_test_local_restore()
  fx <- ledgr_rng_test_experiment(ledgr_rng_test_ambient_strategy, ids = sprintf("S%02d", 1:4),
                                  db_path = ledgr_test_fresh_path("rng_store"), snapshot_id = "rng_store")
  on.exit(ledgr::ledgr_snapshot_close(fx$snapshot), add = TRUE)
  mt <- function() set.seed(1L, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
  mt()
  bt <- suppressWarnings(ledgr_test_run(snapshot = fx$snapshot, strategy = ledgr_rng_test_ambient_strategy,
    strategy_params = list(qty = 10), cost_model = ledgr::ledgr_cost_zero(), run_id = "store-backtest"))
  backtest <- ledgr_rng_test_fills(bt)
  close(bt)
  testthat::expect_gt(nrow(backtest), 5L)
  mt()
  run <- suppressWarnings(ledgr::ledgr_run(fx$exp, params = list(qty = 10), run_id = "store-run"))
  run_fills <- ledgr_rng_test_fills(run)
  run_equity <- as.data.frame(ledgr::ledgr_results(run, "equity"))$equity
  close(run)
  testthat::expect_identical(run_fills, backtest, info = "store writes do not move the strategy's stream")
  mt()
  sw <- suppressWarnings(ledgr::ledgr_sweep(fx$exp, ledgr::ledgr_grid_named(a = list(strategy = list(qty = 10))),
                                            retain = ledgr::ledgr_sweep_retention(returns = "completed")))
  testthat::expect_identical(as.data.frame(ledgr::ledgr_sweep_returns(sw))$equity, run_equity)
})

# Review profile: every wrapped export under four caller states, with a
# walk-forward session.
# ledgr-test-profile: review
testthat::test_that("every wrapped export restores the caller's RNG kind, seed and next draws on success", {
  ledgr_test_claim("LCL-0953", block = "LTB-0953", rule = "contract-strategy-reproducibility", kind = "invariant",
                   faults = c("batch_fault", "control_simple_unrelated_error", "control_unrelated", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered", "write_in_loop", "zv_valued_prefix_reported"))
  ledgr_rng_test_local_restore()
  draw_strategy <- function(ctx, params) {
    targets <- ctx$flat()
    targets[[1L]] <- floor(stats::runif(1) * 3)
    targets
  }
  fx <- ledgr_rng_test_experiment(draw_strategy, ids = c("AAA", "BBB"), n = 12L, db_path = ledgr_test_fresh_path("rng_w"),
                                  snapshot_id = "rng_w")
  on.exit(ledgr::ledgr_snapshot_close(fx$snapshot), add = TRUE)
  grid <- ledgr::ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))
  sw <- suppressWarnings(ledgr::ledgr_sweep(fx$exp, grid, seed = 5L, retain = ledgr::ledgr_sweep_retention(returns = "completed")))
  n <- 0L
  next_id <- function(prefix) {
    n <<- n + 1L
    sprintf("%s-%03d", prefix, n)
  }
  unchanged <- ledgr_rng_expect_caller_unchanged
  unchanged(function() close(suppressWarnings(ledgr::ledgr_run(fx$exp, run_id = next_id("w-run")))), "ledgr_run unseeded")
  unchanged(function() close(suppressWarnings(ledgr::ledgr_run(fx$exp, run_id = next_id("w-run"), seed = 3L))), "ledgr_run seeded")
  unchanged(function() suppressWarnings(ledgr::ledgr_sweep(fx$exp, grid)), "ledgr_sweep unseeded")
  unchanged(function() suppressWarnings(ledgr::ledgr_sweep(fx$exp, grid, seed = 9L)), "ledgr_sweep seeded")
  # A user subclass whose S3 methods draw after entry.
  registerS3method("as_tibble", "rng_iso_draw", function(x, ...) {
    stats::runif(1)
    NextMethod()
  }, envir = asNamespace("tibble"))
  registerS3method("$", "rng_iso_draw", function(x, name) {
    stats::runif(1)
    NextMethod()
  })
  drawing <- function(x) structure(x, class = c("rng_iso_draw", class(x)))
  unchanged(function() ledgr::ledgr_candidate(drawing(sw), 1L), "ledgr_candidate.default")
  candidate <- ledgr::ledgr_candidate(sw, 1L)
  unchanged(function() ledgr::ledgr_candidate_reproduction_key(drawing(candidate)), "ledgr_candidate_reproduction_key")
  unchanged(function() close(suppressWarnings(ledgr::ledgr_promote(fx$exp, candidate, run_id = next_id("w-promote")))), "ledgr_promote")
  # sample.int is outside the static indicator purity list.
  draw_indicator <- ledgr::ledgr_indicator(id = "rng_draw_mean", fn = function(window) mean(window$close) + 0 * sample.int(10L, 1L),
                                           requires_bars = 2L)
  feature_exp <- ledgr::ledgr_experiment(fx$snapshot, ledgr_rng_test_flat_strategy, features = list(draw_indicator),
                                         opening = ledgr::ledgr_opening(cash = 1e5), cost_model = ledgr::ledgr_cost_zero())
  unchanged(function() ledgr::ledgr_precompute_features(feature_exp, data.frame(qty = 1)), "ledgr_precompute_features")
  unchanged(function() {
    close(ledgr::ledgr_pulse_snapshot(fx$snapshot, universe = c("AAA", "BBB"), ts_utc = "2021-01-05T00:00:00Z",
                                                         features = list(draw_indicator)))
  }, "ledgr_pulse_snapshot")
  unchanged(function() ledgr::ledgr_sim_bars(n_instruments = 2, n_days = 10, seed = 4L), "ledgr_sim_bars")
  unchanged(function() ledgr::ledgr_sim_pit_inputs(c("A1", "A2", "A3", "A4"), from = "2020-01-01", to = "2020-01-31", seed = 4L),
            "ledgr_sim_pit_inputs")
  unchanged(function() ledgr::ledgr_sweep_review(sw, rank_by = desc(sharpe_ratio) + 0 * stats::runif(length(sharpe_ratio))),
            "ledgr_sweep_review")
  unchanged(function() ledgr::ledgr_pbo(ledgr_rng_test_panel(), S = 4L, metric = function(m) colMeans(m) + 0 * stats::runif(ncol(m))),
            "ledgr_pbo")
  unchanged(function() ledgr::ledgr_strategy_grid(qty = 1:3, .filter = qty > 1), "ledgr_strategy_grid")
  unchanged(function() ledgr::ledgr_feature_grid(n = 1:3, .filter = n > 1), "ledgr_feature_grid")
  wf <- ledgr_rng_test_walk_forward(draw_strategy, db_path = ledgr_test_fresh_path("rng_w_wf"))
  on.exit(ledgr::ledgr_snapshot_close(wf$snapshot), add = TRUE)
  walk <- function() {
    suppressWarnings(ledgr::ledgr_walk_forward(wf$exp, wf$grid, wf$folds, ledgr::ledgr_rule_argmax("sharpe_ratio"),
                                                                seed = 3L))
  }
  unchanged(function() lapply(walk()$test_runs, close), "ledgr_walk_forward")
  wf_results <- walk()
  lapply(wf_results$test_runs, close)
  unchanged(function() ledgr::ledgr_candidate(drawing(wf_results), fold_seq = 1L), "ledgr_candidate.ledgr_walk_forward_results")
})

# Review profile: seeded and unseeded runs and sweeps that fail, are
# interrupted or succeed, each under four caller states.
# ledgr-test-profile: review
testthat::test_that("seeded and unseeded runs and sweeps restore the caller's RNG on success, failure and interrupt, and seeded sweep rows ignore the caller's stream", {
  ledgr_test_claim("LCL-0266", block = "LTB-0268", rule = "contract-strategy-reproducibility", kind = "invariant",
                   faults = c("batch_fault", "control_unrelated", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "lost_parent", "sizing_skip_recorded", "targets_wrong_refusal", "write_in_loop", "zv_valued_prefix_reported"))
  ledgr_rng_test_local_restore()
  failing <- function(ctx, params) {
    stats::runif(1)
    rlang::abort("injected strategy failure", class = "ledgr_test_rng_failure")
  }
  fx <- ledgr_rng_test_experiment(failing, ids = c("AAA", "BBB"), n = 8L, db_path = ledgr_test_fresh_path("rng_fail"),
                                  snapshot_id = "rng_fail")
  on.exit(ledgr::ledgr_snapshot_close(fx$snapshot), add = TRUE)
  make <- function(strategy) {
    ledgr::ledgr_experiment(fx$snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1e5),
                                                     cost_model = ledgr::ledgr_cost_zero())
  }
  interrupting <- make(function(ctx, params) {
    stats::runif(1)
    rlang::interrupt()
  })
  drawing <- make(function(ctx, params) {
    targets <- ctx$hold()
    if (all(targets == 0)) targets[["AAA"]] <- floor(stats::runif(1L) * 100) + 1
    targets
  })
  ids <- character()
  next_id <- function(prefix) {
    ids <<- c(ids, sprintf("%s-%03d", prefix, length(ids) + 1L))
    ids[[length(ids)]]
  }
  unchanged <- ledgr_rng_expect_caller_unchanged
  for (seed in list(NULL, 5L)) {
    label <- if (is.null(seed)) "unseeded" else "seeded"
    unchanged(function() close(suppressWarnings(ledgr::ledgr_run(drawing, run_id = next_id(paste0("ok-", label)), seed = seed))),
              paste("ledgr_run success with a drawing strategy,", label))
    unchanged(function() ledgr::ledgr_run(fx$exp, run_id = next_id("fail"), seed = seed),
              paste("ledgr_run failure,", label), expect_condition = "ledgr_test_rng_failure")
    unchanged(function() ledgr::ledgr_run(interrupting, run_id = next_id(paste0("intr-", label)), seed = seed),
              paste("ledgr_run interrupt,", label), expect_condition = "interrupt")
    unchanged(function() {
      ledgr::ledgr_sweep(fx$exp, ledgr::ledgr_grid_named(a = list(strategy = list())), seed = seed,
                                            stop_on_error = TRUE)
    }, paste("ledgr_sweep failure,", label), expect_condition = "error")
  }
  interrupted <- ids[startsWith(ids, "intr-")]
  testthat::expect_identical(vapply(interrupted, function(id) ledgr::ledgr_run_info(fx$snapshot, id)$status, character(1)),
                             stats::setNames(rep("FAILED", length(interrupted)), interrupted), info = "an interrupted run is FAILED")
  # No-draw guard: this validation error precedes seeding.
  unchanged(function() ledgr::ledgr_sim_bars(n_instruments = 2, n_days = 10, seed = 4L, instrument_prefix = ""),
            "ledgr_sim_bars setup failure", expect_condition = "error")
  # Seeded sweep rows do not depend on the caller's stream and equal the seeded run.
  grid <- ledgr::ledgr_grid_named(candidate = list(strategy = list(unused = 1L)))
  sweeps <- lapply(1:2, function(caller) {
    set.seed(caller)
    before <- ledgr_rng_test_seed()
    sweep <- ledgr::ledgr_sweep(drawing, grid, seed = 2026L)
    testthat::expect_identical(ledgr_rng_test_seed(), before, info = paste("seeded sweep, caller seed", caller))
    sweep
  })
  compared <- c("status", "final_equity", "total_return", "annualized_return", "volatility", "sharpe_ratio", "max_drawdown",
                "n_trades", "win_rate", "avg_trade", "time_in_market")
  for (field in compared) {
    testthat::expect_equal(sweeps[[1L]][[field]], sweeps[[2L]][[field]], tolerance = 0, info = paste("ambient-seed sweep field", field))
  }
  candidate <- ledgr::ledgr_candidate(sweeps[[1L]], "candidate")
  direct <- ledgr::ledgr_run(drawing, params = candidate$params, run_id = "rng-sweep-direct", seed = candidate$execution_seed)
  on.exit(close(direct), add = TRUE)
  metrics <- ledgr::ledgr_compute_metrics(direct)
  equity <- ledgr::ledgr_results(direct, "equity")
  testthat::expect_equal(sweeps[[1L]]$final_equity[[1L]], equity$equity[[nrow(equity)]], tolerance = 1e-10)
  for (field in setdiff(compared, c("status", "final_equity"))) {
    testthat::expect_equal(sweeps[[1L]][[field]][[1L]], metrics[[field]], tolerance = 1e-10, info = paste("sweep equals run:", field))
  }
})

# Review profile: two-worker sweeps (workers).
# ledgr-test-profile: review
testthat::test_that("two-worker sweeps restore the caller's RNG after daemon start and stop, on success and on worker and setup failures", {
  ledgr_test_claim("LCL-0954", block = "LTB-0954", rule = "contract-strategy-reproducibility", kind = "invariant")
  testthat::skip_if_not_installed("mirai")
  testthat::skip_if_not_installed("withr")
  ledgr_rng_test_local_restore()
  fx <- ledgr_rng_test_experiment(ledgr_rng_test_recipe_strategy, ids = sprintf("S%02d", 1:4), n = 10L,
                                  db_path = ledgr_test_fresh_path("rng_workers"), snapshot_id = "rng_workers")
  on.exit(ledgr::ledgr_snapshot_close(fx$snapshot), add = TRUE)
  grid <- ledgr::ledgr_grid_named(a = list(strategy = list(k = 1, qty = 1)), b = list(strategy = list(k = 2, qty = 1)))
  some <- c("mt", "absent_lecuyer")
  ledgr_rng_expect_caller_unchanged(function() suppressWarnings(ledgr::ledgr_sweep(fx$exp, grid, seed = 7L, workers = 2L)),
                                    "ledgr_sweep two workers")
  # A worker-side failure with stop_on_error: worker stop runs, then restore.
  ledgr_rng_expect_caller_unchanged(function() {
    suppressWarnings(ledgr::ledgr_sweep(fx$exp, ledgr::ledgr_grid_named(a = list(strategy = list(k = 99, qty = 1))), seed = 7L,
                                        workers = 2L, stop_on_error = TRUE))
  }, "ledgr_sweep two workers failure", states = some, expect_condition = "error")
  # A setup failure after daemon start: a precomputed payload from another
  # snapshot is refused after the workers are up.
  ind <- ledgr::ledgr_indicator(id = "rng_setup_mean", fn = function(window) mean(window$close), requires_bars = 2L)
  with_ind <- function(snapshot) {
    ledgr::ledgr_experiment(snapshot, ledgr_rng_test_recipe_strategy, features = list(ind),
                                                         opening = ledgr::ledgr_opening(cash = 1e5), cost_model = ledgr::ledgr_cost_zero())
  }
  other <- ledgr_rng_test_experiment(ledgr_rng_test_recipe_strategy, ids = sprintf("S%02d", 1:4), n = 12L,
                                     db_path = ledgr_test_fresh_path("rng_workers_other"), snapshot_id = "rng_workers_other")
  on.exit(ledgr::ledgr_snapshot_close(other$snapshot), add = TRUE)
  foreign <- ledgr::ledgr_precompute_features(with_ind(other$snapshot), grid)
  ledgr_rng_expect_caller_unchanged(function() {
    suppressWarnings(ledgr::ledgr_sweep(with_ind(fx$snapshot), grid, seed = 7L, workers = 2L, precomputed_features = foreign))
  }, "ledgr_sweep two workers setup failure", states = some, expect_condition = "error")
})

# Review profile: snapshot builds with facts, a run, a sweep and saves under
# four caller states.
# ledgr-test-profile: review
testthat::test_that("storage-facing exports, snapshot ingestion and fill reads included, leave the caller's RNG unchanged", {
  ledgr_test_claim("LCL-0009", block = "LTB-0955", rule = "contract-strategy-reproducibility", kind = "invariant",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal"))
  ledgr_rng_test_local_restore()
  db_path <- ledgr_test_fresh_path("rng_h")
  fx <- ledgr_rng_test_experiment(ledgr_rng_test_flat_strategy, ids = c("AAA", "BBB"), n = 10L, db_path = db_path, snapshot_id = "rng_h")
  on.exit(ledgr::ledgr_snapshot_close(fx$snapshot), add = TRUE)
  bt <- ledgr::ledgr_run(fx$exp, params = list(qty = 2), run_id = "h-run")
  on.exit(close(bt), add = TRUE)
  sw <- ledgr::ledgr_sweep(fx$exp, ledgr::ledgr_grid_named(a = list(strategy = list(qty = 1))),
                           retain = ledgr::ledgr_sweep_retention(returns = "completed", trades = "closed"))
  n <- 0L
  # Point-in-time facts make the ingest append nonempty fact frames.
  pit <- ledgr::ledgr_sim_pit_inputs(c("A1", "A2", "A3", "A4"), from = "2020-01-01", to = "2020-01-31", seed = 4L)
  facts <- ledgr::ledgr_facts(ledgr::ledgr_facts_sessions(pit$sessions, venue_id = "DEMO_VENUE", knowledge = "evidenced", timezone = "UTC"))
  unchanged <- ledgr_rng_expect_caller_unchanged
  unchanged(function() {
    n <<- n + 1L
    ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(pit$bars, instruments_df = pit$instruments, facts = facts,
      db_path = ledgr_test_fresh_path(sprintf("rng_h_%d", n)), snapshot_id = sprintf("rng_h_%d", n), price_basis = "split_adjusted"))
  }, "ledgr_snapshot_from_df")
  testthat::expect_gt(nrow(ledgr::ledgr_results(bt, "fills")), 0L)
  unchanged(function() ledgr::ledgr_results(bt, "fills"), "ledgr_results(bt, 'fills')")
  unchanged(function() utils::capture.output(print(bt)), "print(bt)")
  unchanged(function() {
    n <<- n + 1L
    ledgr::ledgr_sweep_save(sw, fx$snapshot, sweep_id = sprintf("rng-h-save-%d", n))
  }, "ledgr_sweep_save")
  unchanged(function() {
    opened <- DBI::dbConnect(duckdb::duckdb(), dbdir = db_path)
    on.exit(DBI::dbDisconnect(opened, shutdown = TRUE))
    ledgr::ledgr_state_reconstruct("h-run", opened)
  }, "ledgr_state_reconstruct")
  unchanged(function() ledgr::ledgr_snapshot_quarantine(fx$snapshot), "ledgr_snapshot_quarantine")
  unchanged(function() close(ledgr::ledgr_indicator_dev(fx$snapshot, "AAA", "2021-01-08T00:00:00Z", lookback = 3)),
            "ledgr_indicator_dev constructor")
})

# Review profile: sweeps with two workers inside rank_by, under four caller states.
# ledgr-test-profile: review
testthat::test_that("captured service expressions and returned helpers restore the caller's RNG", {
  ledgr_test_claim("LCL-0956", block = "LTB-0956", rule = "contract-strategy-reproducibility", kind = "invariant",
                   faults = c("batch_fault", "control_unrelated", "cost_columns_short", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  testthat::skip_if_not_installed("mirai")
  ledgr_rng_test_local_restore()
  fx <- ledgr_rng_test_experiment(ledgr_rng_test_flat_strategy, ids = c("AAA", "BBB"), n = 10L,
                                  db_path = ledgr_test_fresh_path("rng_dyn"), snapshot_id = "rng_dyn")
  on.exit(ledgr::ledgr_snapshot_close(fx$snapshot), add = TRUE)
  grid <- ledgr::ledgr_grid_named(a = list(strategy = list(qty = 1)), b = list(strategy = list(qty = 2)))
  sw <- ledgr::ledgr_sweep(fx$exp, grid, retain = ledgr::ledgr_sweep_retention(returns = "completed"))
  unchanged <- ledgr_rng_expect_caller_unchanged
  unchanged(function() {
    ledgr::ledgr_sweep_review(sw, rank_by = {
    stats::runif(1)
    stop("boom")
  })
  }, "rank_by error after a draw", expect_condition = "ledgr_invalid_sweep_review_rank")
  unchanged(function() {
    ledgr::ledgr_sweep_review(sw, rank_by = {
    stats::runif(1)
    rlang::interrupt()
  })
  }, "rank_by interrupt after a draw", expect_condition = "interrupt")
  # A rank_by that calls a helper doing a real worker operation and store write.
  helper <- ledgr_rng_test_experiment(ledgr_rng_test_flat_strategy, ids = c("AAA", "BBB"), n = 6L,
                                      db_path = ledgr_test_fresh_path("rng_dyn_helper"), snapshot_id = "rng_dyn_helper")
  on.exit(ledgr::ledgr_snapshot_close(helper$snapshot), add = TRUE)
  saves <- 0L
  heavy_rank <- function(x) {
    stats::runif(1)
    inner <- suppressWarnings(ledgr::ledgr_sweep(helper$exp, grid, workers = 2L))
    saves <<- saves + 1L
    ledgr::ledgr_sweep_save(inner, helper$snapshot, sweep_id = sprintf("rng-dyn-%d", saves))
    stats::runif(1)
    -x
  }
  unchanged(function() ledgr::ledgr_sweep_review(sw, rank_by = heavy_rank(sharpe_ratio)),
            "rank_by helper with workers and a store write", states = c("mt", "absent_lecuyer"))
  dev <- ledgr::ledgr_indicator_dev(fx$snapshot, "AAA", "2021-01-08T00:00:00Z", lookback = 3)
  on.exit(close(dev), add = TRUE)
  dates <- c("2021-01-05T00:00:00Z", "2021-01-07T00:00:00Z")
  draw <- function(w) sample.int(100, 1)
  fail <- function(w) {
    sample.int(100, 1)
    stop("boom")
  }
  halt <- function(w) {
    sample.int(100, 1)
    rlang::interrupt()
  }
  unchanged(function() utils::capture.output(dev$test(draw)), "dev$test")
  unchanged(function() dev$test_dates(draw, dates), "dev$test_dates")
  unchanged(function() dev$test(fail), "dev$test error", expect_condition = "error")
  unchanged(function() dev$test_dates(fail, dates), "dev$test_dates error", expect_condition = "error")
  unchanged(function() dev$test(halt), "dev$test interrupt", expect_condition = "interrupt")
  unchanged(function() dev$test_dates(halt, dates), "dev$test_dates interrupt", expect_condition = "interrupt")
  testthat::expect_error(ledgr::ledgr_strategy_grid(qty = 1:3, .filter = runif(1) > 0), class = "ledgr_grid_filter_invalid")
})

testthat::test_that("a user S3 method that the sweep review dispatches after entry restores the caller's RNG", {
  ledgr_test_claim("LCL-2001", block = "LTB-2001", rule = "contract-strategy-reproducibility", kind = "invariant")
  ledgr_rng_test_local_restore()
  sw <- ledgr_rng_test_review_sweep()
  # A user as_tibble method that ledgr_sweep_review dispatches to after entry.
  registerS3method("as_tibble", "review_rng", function(x, ...) {
    stats::runif(1)
    NextMethod()
  }, envir = asNamespace("tibble"))
  ledgr_rng_expect_caller_unchanged(function() {
    ledgr::ledgr_sweep_review(structure(sw, class = c("review_rng", class(sw))), rank_by = desc(sharpe_ratio))
  }, "as_tibble method after entry")
})

# Review profile: four durable runs, a sweep and an indicator-dev handle.
# ledgr-test-profile: review
testthat::test_that("draws in ordinary arguments advance the caller's stream, and an argument error comes before any run row", {
  ledgr_test_claim("LCL-0957", block = "LTB-0957", rule = "contract-strategy-reproducibility", kind = "invariant",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "sizing_skip_recorded", "targets_wrong_refusal"))
  ledgr_rng_test_local_restore()
  snapshot <- seed12_open()
  exp <- seed12_experiment(snapshot, ledgr_rng_test_flat_strategy)
  set.seed(1L)
  first <- sample.int(1e6, 1)
  second <- sample.int(1e6, 1)
  after_two <- stats::runif(1)
  set.seed(1L)
  a <- ledgr::ledgr_run(exp, run_id = "args-a", seed = sample.int(1e6, 1))
  b <- ledgr::ledgr_run(exp, run_id = "args-b", seed = sample.int(1e6, 1))
  testthat::expect_identical(stats::runif(1), after_two, info = "two seed arguments drew twice from the caller's stream")
  testthat::expect_identical(c(a$config$engine$seed, b$config$engine$seed), c(first, second))
  close(a)
  close(b)
  set.seed(1L)
  invisible(stats::runif(1))
  expected <- stats::runif(1)
  set.seed(1L)
  invisible(ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(a = list(strategy = list(qty = 1))), seed = 7L, retain = {
    stats::runif(1)
    ledgr::ledgr_sweep_retention()
  }))
  testthat::expect_identical(stats::runif(1), expected, info = "a draw in the retain argument is the caller's")
  plain <- ledgr::ledgr_run(exp, run_id = "args-defaults")
  testthat::expect_null(plain$config$engine$seed)
  close(plain)
  testthat::expect_error(ledgr::ledgr_run(exp, run_id = "args-never", seed = stop("bad seed")), "bad seed")
  testthat::expect_false("args-never" %in% ledgr::ledgr_run_list(snapshot)$run_id)
  # The indicator-dev helpers force their arguments before saving.
  dev <- ledgr::ledgr_indicator_dev(snapshot, "AAA", "2021-01-08T00:00:00Z", lookback = 3)
  on.exit(close(dev), add = TRUE)
  pool <- format(as.POSIXct("2021-01-02", tz = "UTC") + 86400 * 0:5, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  set.seed(1L)
  want <- list(sample(pool, 3), sample(pool, 3))
  set.seed(1L)
  got <- list(dev$test_dates(function(w) mean(w$close), dates = sample(pool, 3)),
              dev$test_dates(function(w) mean(w$close), dates = sample(pool, 3)))
  testthat::expect_identical(lapply(got, function(x) unname(x$ts_utc)), want)
})
