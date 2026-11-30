# Fold execution timing on a declared session calendar: decisions at session
# closes fill at the next session's opening under timing version 2
# (contracts.md#contract-availability-provider-and-timing), and the public
# fills' derived recording pulse (contracts.md#contract-result-completion-and-valuation).
#
# Reference: the pin's recorded declared-session run
# (fixtures/fold-execution-timing/, PROVENANCE.md there) compared exactly, as
# canonical text.
# Invariant: the shared checker's cash and fee rules on that run (its lot
# rules model fill legs only, and the run opens with a book).
# Negative: the contracted refusal class of an active configuration without
# timing version 2.
#
# Not tested here: bar-native timing (every other fold topic's runs), the
# timing version's place in walk-forward and sweep identity (test-
# availability-execution-timing.R, heavy profile) and reading a stored run
# written under another convention.

# The pin's s4_opening_sessions: A, B and C on ten 16:00 UTC bars from
# 2020-01-01 with ten declared open sessions (09:30 to 16:00, known a second
# before their date), 6 A at 29 and 10,000 cash; A to 3 on day 4, 9 B on day 7.
sessions_execute <- local({
  run <- NULL
  function() {
    if (is.null(run)) {
      days <- as.Date("2020-01-01") + 0:9
      at <- as.POSIXct(paste(days, "16:00:00"), tz = "UTC")
      closes <- list(A = 30 + (1:10) / 4, B = 45 - (1:10) / 5, C = 12 + ((1:10) %% 3))
      bars <- do.call(rbind, lapply(names(closes), function(id) data.frame(ts_utc = at, instrument_id = id,
        open = closes[[id]], high = closes[[id]] + 1, low = closes[[id]] - 1, close = closes[[id]], volume = 1000,
        stringsAsFactors = FALSE)))
      sessions <- ledgr::ledgr_facts_sessions(data.frame(session_date = days, status = "open", session_open = "09:30:00",
        session_close = "16:00:00", knowledge_time = as.POSIXct(days, tz = "UTC") - 1, stringsAsFactors = FALSE),
        venue_id = "XNYS")
      path <- ledgr_test_fresh_path("s4_opening_sessions")
      ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(closes)),
        facts = ledgr::ledgr_facts(sessions), price_basis = "split_adjusted", db_path = path,
        snapshot_id = "s4_opening_sessions"))
      snapshot <- ledgr::ledgr_snapshot_open(path, "s4_opening_sessions")
      on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
      plan <- list("2020-01-04T16:00:00Z" = c(A = 3), "2020-01-07T16:00:00Z" = c(B = 9))
      strategy <- function(ctx, params) {
        target <- ctx$hold()
        step <- plan[[ctx$ts_utc]]
        if (!is.null(step)) for (id in intersect(names(step), names(target))) target[[id]] <- step[[id]]
        target
      }
      experiment <- ledgr::ledgr_experiment(snapshot, strategy, cost_model = ledgr::ledgr_cost_zero(),
        opening = ledgr::ledgr_opening(cash = 1e4, positions = c(A = 6), cost_basis = c(A = 29)))
      bt <- ledgr::ledgr_run(experiment, run_id = "s4-s4_opening_sessions", seed = 21L)
      on.exit(close(bt), add = TRUE, after = FALSE)
      run <<- list(fills = as.data.frame(ledgr::ledgr_results(bt, "fills")),
                   ledger = as.data.frame(ledgr::ledgr_results(bt, "ledger")),
                   equity = as.data.frame(ledgr::ledgr_results(bt, "equity")), config = bt$config)
    }
    run
  }
})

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

testthat::test_that("each fill's recording pulse is an equity time while its execution time is not", {
  ledgr_test_claim("LCL-0617", block = "LTB-0617", rule = "contract-result-completion-and-valuation", kind = "invariant")
  run <- sessions_run()
  testthat::expect_true(nrow(run$fills) > 0L)
  testthat::expect_true(all(run$fills$recording_pulse_ts_utc %in% run$equity$ts_utc))
  testthat::expect_false(any(run$fills$ts_utc %in% run$equity$ts_utc))
})

testthat::test_that("the declared-session run conserves cash and reconciles its fees", {
  ledgr_test_claim("LCL-0618", block = "LTB-0618", rule = "contract-availability-provider-and-timing", kind = "invariant")
  rules <- ledgr_test_invariant_rules[c("fee_cash", "fee_legs", "cash")]
  testthat::expect_identical(ledgr_test_invariant_violations(sessions_run(), 1e4, rules = rules), character())
})

testthat::test_that("a declared-session configuration records execution timing version 2, and one without it is refused", {
  ledgr_test_claim("LCL-0619", block = "LTB-0619", rule = "contract-availability-provider-and-timing", kind = "reference")
  config <- sessions_run()$config
  got <- data.frame(field = "availability.execution_timing_version",
                    value = as.character(config$availability$execution_timing_version), stringsAsFactors = FALSE)
  testthat::expect_identical(got, ledgr_test_frozen("fold-execution-timing", "sessions-config.csv"))
  for (version in list(NULL, 1L)) {
    changed <- config
    changed$availability["execution_timing_version"] <- list(version)
    refused <- tryCatch(ledgr_execution_timing_require_current(changed), error = identity)
    testthat::expect_s3_class(refused, "ledgr_invalid_config")
  }
})
