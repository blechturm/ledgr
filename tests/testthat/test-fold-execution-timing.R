# Fold execution timing on a declared session calendar: decisions at session
# closes fill at the next session's opening under timing version 2
# (contracts.md#contract-availability-provider-and-timing), and the public
# fills' derived recording pulse (contracts.md#contract-result-completion-and-valuation).
#
# Reference: the pin's recorded declared-session run
# (fixtures/fold-execution-timing/, PROVENANCE.md there) compared exactly, as
# canonical text.
# Invariant: the shared checkers on that run.
# Negative: the pin's recorded refusal of an active configuration without
# timing version 2 (fixtures/fold-execution-timing/refusals.csv).
#
# Not tested here: bar-native timing (every other fold topic's runs), the
# timing version's place in walk-forward and sweep identity (test-
# availability-execution-timing.R, heavy profile), the readers of a stored
# declared-session run (recording_pulse_ts_utc not persisted, event
# reconstruction, reopened fills, timing disclosure: test-availability-
# execution-timing.R, retained) and reading a stored run written under
# another convention.

# The pin's s4_opening_sessions, a scenario with its own input: A, B and C on
# ten 16:00 UTC bars from 2020-01-01 with ten declared open sessions (09:30 to
# 16:00, known a second before their date), 6 A at 29 and 10,000 cash; A to 3
# on day 4, 9 B on day 7.
sessions_def <- list(snapshot_id = "s4_opening_sessions", run_id = "s4-s4_opening_sessions", seed = 21L, opening_cash = 1e4,
  bars = function() {
    at <- as.POSIXct(paste(as.Date("2020-01-01") + 0:9, "16:00:00"), tz = "UTC")
    closes <- list(A = 30 + (1:10) / 4, B = 45 - (1:10) / 5, C = 12 + ((1:10) %% 3))
    do.call(rbind, lapply(names(closes), function(id) data.frame(ts_utc = at, instrument_id = id,
      open = closes[[id]], high = closes[[id]] + 1, low = closes[[id]] - 1, close = closes[[id]], volume = 1000,
      stringsAsFactors = FALSE)))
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

# Review profile: a further durable pin run (about 1 s). The fast lane keeps
# one pin run per area (maintainer, 2026-12-01: the fold layer's fast budget).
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

# Review profile: a further durable pin run (about 1 s). The fast lane keeps
# one pin run per area (maintainer, 2026-12-01: the fold layer's fast budget).
# ledgr-test-profile: review
testthat::test_that("each fill's recording pulse is an equity time while its execution time is not", {
  ledgr_test_claim("LCL-0617", block = "LTB-0617", rule = "contract-result-completion-and-valuation", kind = "invariant")
  run <- sessions_run()
  testthat::expect_true(nrow(run$fills) > 0L)
  testthat::expect_true(all(run$fills$recording_pulse_ts_utc %in% run$equity$ts_utc))
  testthat::expect_false(any(run$fills$ts_utc %in% run$equity$ts_utc))
})

# Review profile: a further durable pin run (about 1 s). The fast lane keeps
# one pin run per area (maintainer, 2026-12-01: the fold layer's fast budget).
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

# Review profile: a further durable pin run (about 1 s). The fast lane keeps
# one pin run per area (maintainer, 2026-12-01: the fold layer's fast budget).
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
