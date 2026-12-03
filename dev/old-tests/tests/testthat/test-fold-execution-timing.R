# Fold execution timing on a declared session calendar: decisions at session
# closes fill at the next session's opening under timing version 2, the
# version's place in run, sweep and walk-forward identity, and unknown timing
# evidence (contracts.md#contract-availability-provider-and-timing); the
# public fills' derived recording pulse and its stored-run readers
# (contracts.md#contract-result-completion-and-valuation).
#
# Reference: the pin's recorded declared-session run
# (fixtures/fold-execution-timing/, PROVENANCE.md there) compared exactly, as
# canonical text; below them, literal session times and an independent
# per-fill loop for the recording-pulse resolver.
# Invariant: the shared checkers on the pin run; the stored run's readers
# equal its live fills and equity.
# Negative: the pin's recorded refusal of an active configuration without
# timing version 2 (fixtures/fold-execution-timing/refusals.csv), and the
# provenance reader's refusal to promote unknown evidence to version 2.
#
# Not tested here: bar-native timing (every other fold topic's runs) and
# reading a stored run written under another convention (refused: no
# compatibility path).

# The pin's s4_opening_sessions, a scenario with its own input: A, B and C on
# ten 16:00 UTC bars from 2020-01-01 with ten declared open sessions (09:30 to
# 16:00, known a second before their date), 6 A at 29 and 10,000 cash; A to 3
# on day 4, 9 B on day 7.
sessions_def <- list(snapshot_id = "s4_opening_sessions", run_id = "s4-s4_opening_sessions", seed = 21L, opening_cash = 1e4,
  bars = function() {
    at <- as.POSIXct(paste(as.Date("2020-01-01") + 0:9, "16:00:00"), tz = "UTC")
    closes <- list(A = 30 + (1:10) / 4, B = 45 - (1:10) / 5, C = 12 + ((1:10) %% 3))
    do.call(rbind, lapply(names(closes), function(id) {
      data.frame(ts_utc = at, instrument_id = id,
      open = closes[[id]], high = closes[[id]] + 1, low = closes[[id]] - 1, close = closes[[id]], volume = 1000,
      stringsAsFactors = FALSE)
    }))
  },
  facts = function() {
    days <- as.Date("2020-01-01") + 0:9
    ledgr::ledgr_facts(ledgr::ledgr_facts_sessions(data.frame(session_date = days, status = "open",
      session_open = "09:30:00", session_close = "16:00:00", knowledge_time = as.POSIXct(days, tz = "UTC") - 1,
      stringsAsFactors = FALSE), venue_id = "XNYS"))
  },
  snapshot_args = list(instruments_df = data.frame(instrument_id = c("A", "B", "C")), price_basis = "split_adjusted"),
  experiment = function(snapshot) {
    plan <- list("2020-01-04T16:00:00Z" = c(A = 3), "2020-01-07T16:00:00Z" = c(B = 9))
    strategy <- function(ctx, params) {
      target <- ctx$hold()
      step <- plan[[ctx$ts_utc]]
      if (!is.null(step)) for (id in intersect(names(step), names(target))) target[[id]] <- step[[id]]
      target
    }
    ledgr::ledgr_experiment(snapshot, strategy, cost_model = ledgr::ledgr_cost_zero(),
      opening = ledgr::ledgr_opening(cash = 1e4, positions = c(A = 6), cost_basis = c(A = 29)))
  })

# The run once per file: its tables, its configuration and its stored
# config_json.
sessions_execute <- function() {
  path <- ledgr_test_fresh_path(sessions_def$snapshot_id)
  ledgr::ledgr_snapshot_close(do.call(ledgr::ledgr_snapshot_from_df, c(list(sessions_def$bars(), facts = sessions_def$facts(),
    db_path = path, snapshot_id = sessions_def$snapshot_id), sessions_def$snapshot_args)))
  snapshot <- ledgr::ledgr_snapshot_open(path, sessions_def$snapshot_id)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr::ledgr_run(sessions_def$experiment(snapshot), run_id = sessions_def$run_id, seed = sessions_def$seed)
  on.exit(close(bt), add = TRUE, after = FALSE)
  list(fills = as.data.frame(ledgr::ledgr_results(bt, "fills")), ledger = as.data.frame(ledgr::ledgr_results(bt, "ledger")),
       equity = as.data.frame(ledgr::ledgr_results(bt, "equity")), config = bt$config,
       config_json = ledgr::ledgr_run_info(snapshot, sessions_def$run_id)$config_json)
}

# The run's tables, or the failure of an expectation when the run did not
# complete as the pin recorded it (the block then stops).
sessions_run <- local({
  out <- NULL
  function() {
    if (is.null(out)) out <<- tryCatch(sessions_execute(), error = identity)
    if (inherits(out, "error")) {
      testthat::fail(sprintf("the declared-session run did not complete as recorded: %s", conditionMessage(out)))
      testthat::skip("the run did not complete")
    }
    out
  }
})

# Review profile: compares the declared-session run, a durable pin run.
# The fast lane keeps one pin run per area (maintainer, 2026-12-01).
# ledgr-test-profile: review
testthat::test_that("a declared-session run fills at the next session opening and records each fill at that session's close", {
  ledgr_test_claim("LCL-0616", block = "LTB-0616", rule = "contract-availability-provider-and-timing", kind = "reference")
  run <- sessions_run()
  got <- list(fills = run$fills[order(run$fills$event_seq, run$fills$action, method = "radix"), ],
              ledger = run$ledger[order(run$ledger$event_seq), ], equity = run$equity[order(run$equity$ts_utc), ])
  files <- c(fills = "sessions-fills.csv", ledger = "sessions-ledger-events.csv", equity = "sessions-equity-curve.csv")
  for (table in names(files)) {
    frozen <- ledgr_test_frozen("fold-execution-timing", files[[table]])
    testthat::expect_identical(ledgr_test_canonical(got[[table]], names(frozen)), frozen, label = table)
  }
})

# Review profile: reads the declared-session run, a durable pin run.
# The fast lane keeps one pin run per area (maintainer, 2026-12-01).
# ledgr-test-profile: review
testthat::test_that("each fill's recording pulse is an equity time while its execution time is not", {
  ledgr_test_claim("LCL-0617", block = "LTB-0617", rule = "contract-result-completion-and-valuation", kind = "invariant")
  run <- sessions_run()
  testthat::expect_true(nrow(run$fills) > 0L)
  testthat::expect_true(all(run$fills$recording_pulse_ts_utc %in% run$equity$ts_utc))
  testthat::expect_false(any(run$fills$ts_utc %in% run$equity$ts_utc))
})

# Review profile: checks the declared-session run, a durable pin run.
# The fast lane keeps one pin run per area (maintainer, 2026-12-01).
# ledgr-test-profile: review
testthat::test_that("the declared-session run conserves cash, reconciles its fees and keeps every position equal to its lots", {
  ledgr_test_claim("LCL-0618", block = "LTB-0618", rule = "contract-execution-accounting-events", kind = "invariant")
  testthat::expect_identical(ledgr_test_invariant_violations(sessions_run(), sessions_def$opening_cash), character())
})

# A second and a third durable execution of the scenario (the unchanged and
# the halved bars), so review. The cutoff is a bar time: a fill at a session
# opening prices at that session's bar, so a cutoff between an opening and
# its bar would halve a fill's own price.
# ledgr-test-profile: review
testthat::test_that("halving the declared-session run's bars after day 6 changes no decision, fill, ledger row or equity row up to it", {
  ledgr_test_claim("LCL-0630", block = "LTB-0630", rule = "contract-execution-decision-and-fill-contexts", kind = "invariant")
  testthat::expect_identical(ledgr_test_lookahead_violations("s4_opening_sessions", as.POSIXct("2020-01-06 16:00:00", tz = "UTC"),
                                                             def = sessions_def), character())
})

# Review profile: reads the declared-session run's stored configuration.
# The fast lane keeps one pin run per area (maintainer, 2026-12-01).
# ledgr-test-profile: review
testthat::test_that("a declared-session run's stored configuration records execution timing version 2, and one without it is refused", {
  ledgr_test_claim("LCL-0619", block = "LTB-0619", rule = "contract-availability-provider-and-timing", kind = "reference")
  run <- sessions_run()
  # The member of the stored config_json, read as the extractor read the pin's.
  version <- regmatches(run$config_json, regexpr("\"execution_timing_version\":[^,}]*", run$config_json))
  got <- data.frame(field = "availability.execution_timing_version", value = sub("^[^:]*:", "", version),
                    stringsAsFactors = FALSE)
  testthat::expect_identical(got, ledgr_test_frozen("fold-execution-timing", "sessions-config.csv"))
  versions <- list(timing_version_null = NULL, timing_version_1 = 1L)
  for (id in names(versions)) {
    changed <- run$config
    changed$availability["execution_timing_version"] <- list(versions[[id]])
    ledgr_test_expect_refusal("fold-execution-timing", id, ledgr_execution_timing_require_current(changed))
  }
})

# Blocks below keep an independent oracle where the pin has no record: the
# expected values are literals, hand arithmetic or a comparison stated in the
# block, on the smallest input that carries the rule.

testthat::test_that("unknown or older timing evidence reads as version unknown and is refused, never promoted to version 2", {
  ledgr_test_claim("LCL-0977", block = "LTB-0977", rule = "contract-availability-provider-and-timing", kind = "negative")
  cases <- list(
    other_provider = list(availability = list(active = TRUE, provider_version = "other")),
    version_1 = list(availability = list(active = TRUE, provider_version = ledgr_availability_provider_version(),
                                         execution_timing_version = 1L)),
    no_provider = list(availability = list(active = TRUE, execution_timing_version = 2L)),
    empty = list())
  for (case in names(cases)) {
    observed <- ledgr_execution_timing_provenance(cases[[case]])
    testthat::expect_true(is.na(observed$execution_timing_version), label = case)
    testthat::expect_identical(observed$execution_timing_convention, "unknown", label = case)
  }
  testthat::expect_error(ledgr_execution_timing_require_current(cases$other_provider), class = "ledgr_invalid_config")
})

testthat::test_that("fill recording pulses resolved from the session axis alone equal an independent per-fill rule on random fills", {
  ledgr_test_claim("LCL-0210", block = "LTB-0210", rule = "contract-result-completion-and-valuation", kind = "invariant")
  at <- function(x) as.POSIXct(x, tz = "UTC")
  # 400 random fills on 60 sessions, two sharing an opening, against the
  # per-fill rule: a unique opening of session k >= 2 records at its close.
  set.seed(210)
  day <- at("2021-01-04") + 86400 * (0:59)
  axis <- data.frame(status = "open", session_open = day + 14.5 * 3600, session_close = day + 21 * 3600)
  axis$session_open[[31]] <- axis$session_open[[30]]
  fills <- data.frame(event_seq = 1:400, ts_utc = axis$session_open[sample.int(59L, 400L, TRUE) + 1L],
                      instrument_id = sample(c("A", "B", NA), 400L, TRUE))
  got <- ledgr_fill_recording_pulses_from_sessions(fills, axis,
    list(execution_timing_convention = "availability_open_v2", execution_timing_version = 2L))
  expected <- rep(as.POSIXct(NA_real_, origin = "1970-01-01", tz = "UTC"), 400L)
  for (i in 1:400) {
    hit <- which(as.numeric(axis$session_open) == as.numeric(fills$ts_utc[[i]]))
    if (length(hit) == 1L && hit[[1L]] >= 2L) expected[[i]] <- axis$session_close[[hit[[1L]]]]
  }
  testthat::expect_identical(got, expected)
  testthat::expect_gt(sum(!is.na(got)), 100L)
  testthat::expect_gt(sum(is.na(got)), 0L)
  source <- paste(readLines(testthat::test_path("..", "..", "R", "execution-timing.R"), warn = FALSE), collapse = "\n")
  testthat::expect_false(grepl("run_diagnostics", source, fixed = TRUE), info = "the resolver reads no execution diagnostics")
})

# availability_runtime_fixture() (helper-availability-runtime.R): AAA on
# `days` declared sessions from 2020-01-01, 09:30 to 16:00, close 100 + day.
# The strategy holds 1 AAA from the first pulse and counts its calls.
timing_experiment <- function(snapshot, calls = NULL) {
  strategy <- function(ctx, params) {
    if (!is.null(calls)) calls$n <- calls$n + 1L
    targets <- ctx$hold()
    targets[["AAA"]] <- 1
    targets
  }
  ledgr_experiment(snapshot, strategy, valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero(),
                   opening = ledgr_opening(cash = 10000))
}

# Review profile: a durable run, its store reread and the snapshot reopened.
# ledgr-test-profile: review
testthat::test_that("a fill's recording pulse comes from the session axis alone, and a stored run's readers return the live fills and equity", {
  ledgr_test_claim("LCL-0975", block = "LTB-0975", rule = "contract-result-completion-and-valuation", kind = "reference",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp",
                              "sizing_skip_recorded", "targets_wrong_refusal"))
  at <- function(x) as.POSIXct(x, tz = "UTC")
  # The resolver on two literal sessions: a fill at the second opening
  # records at that session's close; no session or a duplicated one leaves it
  # missing; the opportunity form agrees.
  fill <- tibble::tibble(event_seq = 1L, ts_utc = at("2020-01-02 09:30:00"), instrument_id = "AAA")
  sessions <- data.frame(status = "open", session_open = at(c("2020-01-01 09:30:00", "2020-01-02 09:30:00")),
                         session_close = at(c("2020-01-01 16:00:00", "2020-01-02 16:00:00")))
  timing <- ledgr_execution_timing_provenance(list(availability = list(active = TRUE,
    provider_version = ledgr_availability_provider_version(), execution_timing_version = 2L)))
  testthat::expect_identical(ledgr_fill_recording_pulses_from_sessions(fill, sessions, timing), at("2020-01-02 16:00:00"))
  testthat::expect_true(is.na(ledgr_fill_recording_pulses_from_sessions(fill, sessions[FALSE, ], timing)), info = "no session")
  testthat::expect_true(is.na(ledgr_fill_recording_pulses_from_sessions(fill, rbind(sessions, sessions[2L, ]), timing)),
                        info = "an ambiguous session stays missing")
  testthat::expect_identical(ledgr_fill_recording_pulses_from_opportunities(fill, sessions$session_close,
                                                                            sessions$session_open[-1L]), at("2020-01-02 16:00:00"))
  # One match on the session openings, no per-fill loop.
  resolver <- paste(deparse(body(ledgr_fill_recording_pulses_from_sessions)), collapse = "\n")
  testthat::expect_match(resolver, "match(fill_time, session_open", fixed = TRUE)
  testthat::expect_false(grepl("for (", resolver, fixed = TRUE))
  testthat::expect_false(grepl("which(session_open", resolver, fixed = TRUE))
  # A four-session run: the one fill executes at the second opening and
  # records at its close.
  snapshot <- availability_runtime_fixture(days = 4L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  bt <- ledgr_run(timing_experiment(snapshot, calls), run_id = "timing-alignment")
  live <- ledgr_run_fills(bt)
  equity <- ledgr_results(bt, "equity")
  testthat::expect_identical(nrow(live), 1L)
  testthat::expect_identical(live$ts_utc, at("2020-01-02 09:30:00"))
  testthat::expect_identical(live$recording_pulse_ts_utc, at("2020-01-02 16:00:00"))
  testthat::expect_true(live$recording_pulse_ts_utc %in% equity$ts_utc)
  testthat::expect_false(live$ts_utc %in% equity$ts_utc)
  calls_after_run <- calls$n
  close(bt)
  # The store: no recording-pulse column; the stored ledger rebuilds the live
  # fills and equity on the session axis.
  opened <- ledgr_test_open_duckdb(snapshot$db_path)
  events <- DBI::dbGetQuery(opened$con, "SELECT * FROM ledger_events WHERE run_id = 'timing-alignment' ORDER BY event_seq")
  stored_columns <- DBI::dbGetQuery(opened$con, "SELECT column_name FROM information_schema.columns WHERE table_schema = 'main'")
  stored <- DBI::dbGetQuery(opened$con, paste("SELECT session_open, session_close FROM snapshot_sessions",
    "WHERE snapshot_id = ? AND status = 'open' ORDER BY session_close"), params = list(snapshot$snapshot_id))
  ledgr_test_close_duckdb(opened$con, opened$drv)
  testthat::expect_false("recording_pulse_ts_utc" %in% stored_columns$column_name, info = "the recording pulse is not persisted")
  pulses <- at(stored$session_close)
  openings <- at(stored$session_open[-1L])
  rebuilt <- ledgr_sweep_summary_from_ordered_events(events = events, pulses_posix = pulses,
    close_mat = matrix(101:104, nrow = 1L, dimnames = list("AAA", NULL)), initial_cash = 10000, instrument_ids = "AAA",
    run_id = "timing-alignment", metric_kernel = ledgr_metric_kernel(context = ledgr_metric_context(), pulses = pulses),
    execution_opportunities_posix = openings)
  testthat::expect_identical(rebuilt$fills, live)
  testthat::expect_identical(ledgr_fills_from_events(events, pulses, openings), live)
  columns <- c("ts_utc", "cash", "positions_value", "equity")
  testthat::expect_equal(rebuilt$equity[, columns], as.data.frame(equity)[, columns])
  # Reopened: the same fills without calling the strategy, and the timing
  # convention disclosed.
  reopened_snapshot <- ledgr_snapshot_open(snapshot$db_path, snapshot$snapshot_id, verify = TRUE)
  on.exit(ledgr_snapshot_close(reopened_snapshot), add = TRUE)
  reopened <- ledgr_run_open(reopened_snapshot, "timing-alignment")
  on.exit(close(reopened), add = TRUE)
  testthat::expect_identical(ledgr_run_fills(reopened), live)
  testthat::expect_identical(calls$n, calls_after_run)
  testthat::expect_output(summary(reopened), "Fill Timing:         availability_open_v2", fixed = TRUE)
})

# Heavy protocol: a run, a sweep with its save and reopen, a walk-forward
# base configuration and a dense run.
# ledgr-test-profile: heavy_protocol
testthat::test_that("timing version 2 enters run, walk-forward and sweep identity and a sweep's retained fills, and a dense run records none", {
  ledgr_test_claim("LCL-0976", block = "LTB-0976", rule = "contract-availability-provider-and-timing", kind = "reference",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp",
                              "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- availability_runtime_fixture(days = 3L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- timing_experiment(snapshot)
  bt <- ledgr_run(exp, run_id = "timing-identity")
  on.exit(close(bt), add = TRUE)
  config <- availability_run_config(bt)
  testthat::expect_identical(config$availability$execution_timing_version, 2L)
  testthat::expect_identical(ledgr_run_info(snapshot, bt$run_id)$execution_timing_convention, "availability_open_v2")
  without <- config
  without$availability$execution_timing_version <- NULL
  testthat::expect_false(identical(config_hash(config), config_hash(without)), info = "the run's configuration hash")
  testthat::expect_error(ledgr_execution_timing_require_current(without), class = "ledgr_invalid_config")
  base <- ledgr_walk_forward_base_config(exp, ledgr_precompute_snapshot_meta(snapshot))
  base_without <- base
  base_without$availability$execution_timing_version <- NULL
  class(base_without) <- class(base)
  testthat::expect_identical(base$availability$execution_timing_version, 2L)
  testthat::expect_false(identical(ledgr_walk_forward_experiment_hash(base), ledgr_walk_forward_experiment_hash(base_without)),
                         info = "the walk-forward experiment hash")
  # The sweep's retained trades are built from fills carrying the run's
  # recording pulses.
  captured <- new.env(parent = emptyenv())
  from_fills <- ledgr_sweep_retained_trades_from_fills
  sweep <- local({
    testthat::local_mocked_bindings(ledgr_sweep_retained_trades_from_fills = function(fills, ...) {
      captured$fills <- fills
      from_fills(fills, ...)
    }, .package = "ledgr")
    ledgr_sweep(exp, ledgr_grid_named(one = list(strategy = list(qty = 1))), seed = 71L,
                retain = ledgr_sweep_retention(trades = "closed"))
  })
  testthat::expect_identical(captured$fills$recording_pulse_ts_utc, ledgr_run_fills(bt)$recording_pulse_ts_utc)
  testthat::expect_identical(attr(sweep, "execution_assumptions")$execution_timing_version, 2L)
  key <- ledgr_candidate_reproduction_key(ledgr_candidate(sweep, "one"))
  testthat::expect_identical(key$execution_assumptions$execution_timing_version, 2L)
  reopened <- ledgr_sweep_open(snapshot, ledgr_sweep_save(sweep, snapshot, sweep_id = "timing-sweep"))
  testthat::expect_identical(attr(reopened, "execution_assumptions")$execution_timing_version, 2L)
  compared <- ledgr_run_compare(snapshot, run_ids = bt$run_id)
  testthat::expect_true(attr(compared, "fill_timing_comparable", exact = TRUE))
  testthat::expect_identical(attr(compared, "fill_timing_comparability_reason", exact = TRUE), "same_timing_convention")
  # A dense run: no availability configuration, no version, the bar-timestamp
  # convention.
  dense_snapshot <- ledgr_snapshot_from_df(data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2,
    instrument_id = "AAA", open = 100:102, high = 101:103, low = 99:101, close = 100:102, volume = 1000))
  on.exit(ledgr_snapshot_close(dense_snapshot), add = TRUE)
  dense <- ledgr_run(ledgr_experiment(dense_snapshot, function(ctx, params) ctx$flat(), cost_model = ledgr_cost_zero(),
                                      opening = ledgr_opening(cash = 100000)), run_id = "dense-timing-identity")
  on.exit(close(dense), add = TRUE)
  testthat::expect_null(dense$config$availability)
  dense_info <- ledgr_run_info(dense_snapshot, dense$run_id)
  testthat::expect_true(is.na(dense_info$execution_timing_version))
  testthat::expect_identical(dense_info$execution_timing_convention, "dense_bar_timestamp")
})
