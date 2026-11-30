# Target-risk transformation (contracts.md#contract-execution-target-risk).
# New shorts: contracts.md#contract-availability-targets. Handler ownership:
# contracts.md#contract-execution-event-staging.
# Reference: small recorded R1 outcomes and the costed run's decision column.
# Invariant: the costed run's shared checkers live in fold-accounting.
# Negative: pin refusal classes/messages, step order, and handler ownership.
# Not tested here: promotion/worker identity, durable rollback and the phase
# architecture; their old witnesses remain until their full scopes transfer.

risk_record_cases <- function() {
  ids <- c("CCC", "AAA", "BBB")
  make <- function(weight = 0.05, long_first = FALSE, long_last = FALSE) {
    steps <- list(ledgr_risk_max_weight(weight))
    if (long_first) steps <- c(list(ledgr_risk_long_only()), steps)
    if (long_last) steps <- c(steps, list(ledgr_risk_long_only()))
    ledgr:::ledgr_risk_compile_steps(ledgr:::ledgr_risk_plan_compile(do.call(ledgr_risk_chain, steps), list()))
  }
  one <- function(q, equity = 1e6, close = c(37.13, 101.7, 9.83), steps = make(), held = c(0, 0, 0)) {
    function() {
      out <- ledgr:::ledgr_apply_risk_plan(q, steps, equity, close, ids)
      ledgr:::ledgr_availability_validate_post_risk(stats::setNames(out, ids), stats::setNames(q, ids))
      ledgr:::ledgr_availability_validate_short_exposure(stats::setNames(out, ids), stats::setNames(held, ids))
      out
    }
  }
  list(
    max_weight_binding = one(c(5000, 3000, 80000)),
    max_weight_nonbinding = one(c(50, 30, 800), steps = make(0.5)),
    max_weight_bits = one(c(12345.678, 9876.54321, 31415.9265), 1234567.891,
      c(17.31, 3.0007, 0.3333), make(0.0731)),
    max_weight_negative_reducing_short = one(c(-100, 3000, 0), held = c(-500, 0, 0)),
    max_weight_equity_zero = one(c(5000, 0, 3), 0),
    long_only_clips = one(c(-5, 10, -1), steps = ledgr:::ledgr_risk_compile_steps(
      ledgr:::ledgr_risk_plan_compile(ledgr_risk_long_only(), list()))),
    order_long_only_first_bad_price = one(c(-50, 3000, 80000), close = c(0, 101.7, 9.83), steps = make(long_first = TRUE)),
    order_max_weight_first_bad_price = one(c(-50, 3000, 80000), close = c(0, 101.7, 9.83), steps = make(long_last = TRUE)),
    max_weight_equity_negative = one(c(5000, 0, 3), -10),
    max_weight_equity_na = one(c(5000, 0, 3), NA_real_),
    max_weight_price_zero_on_target = one(c(5000, 10, 3), close = c(37.13, 0, 9.83)),
    max_weight_price_na_on_zero_target = one(c(5000, 0, 3), close = c(37.13, NA, 9.83)),
    short_refused_after_risk = one(c(-10, 30, 800), steps = make(0.5)))
}

testthat::test_that("risk caps and ordered steps preserve the pin's exact quantities", {
  ledgr_test_claim("LCL-0850", block = "LTB-0850", rule = "contract-execution-target-risk",
    kind = "reference", faults = c("risk_cap_order", "risk_steps_reversed", "risk_not_applied"))
  frozen <- ledgr_test_frozen("risk", "risk-cases.csv")
  cases <- risk_record_cases()
  for (i in which(is.na(frozen$class))) {
    actual <- tryCatch(cases[[frozen$case[[i]]]](), error = identity)
    testthat::expect_identical(actual, eval(str2lang(frozen$value[[i]])), info = frozen$case[[i]])
  }
})

testthat::test_that("invalid risk marks, equity and new shorts retain the pin's refusal", {
  ledgr_test_claim("LCL-0851", block = "LTB-0851", rule = "contract-execution-target-risk",
    kind = "negative", faults = c("risk_price_refusal_skipped", "risk_short_check_skipped"))
  frozen <- ledgr_test_frozen("risk", "risk-cases.csv")
  cases <- risk_record_cases()
  for (i in which(!is.na(frozen$class))) {
    refused <- tryCatch(cases[[frozen$case[[i]]]](), error = identity)
    testthat::expect_s3_class(refused, frozen$class[[i]])
    testthat::expect_identical(conditionMessage(refused), frozen$message[[i]], info = frozen$case[[i]])
  }
})

# Reuses accounting's cached durable reference. The full decision column
# tests the fold boundary, including when this file runs alone.
testthat::test_that("the fold records the pin's targets before and after the binding risk cap", {
  ledgr_test_claim("LCL-0852", block = "LTB-0852", rule = "contract-execution-target-risk", kind = "reference")
  run <- ledgr_test_reference("costed_run")
  frozen <- ledgr_test_frozen("risk", "risk-decisions.csv")
  got <- run$diagnostics[run$diagnostics$stage == "decision", ]
  testthat::expect_identical(ledgr_test_canonical(got, names(frozen)), frozen)
})

testthat::test_that("an events-capable handler with opaque closures refuses capture beyond its entry-relative room", {
  ledgr_test_claim("LCL-0853", block = "LTB-0853", rule = "contract-execution-event-staging",
    kind = "negative", faults = c("handler_state_via_init", "retains_via_append_closure"))
  # The recorded lifetime workload enters with one opening event. The wrapped
  # plan workload has three pulses, one instrument, and four incoming rows.
  # This is its capacity boundary without another durable run. Negative
  # module witness: no reference run or lookahead cutoff is involved.
  entry <- ledgr_test_frozen("risk", "retaining-entry.csv")
  frozen <- ledgr_test_frozen("risk", "retaining-refusal.csv")
  prefix <- data.frame(event_seq = as.integer(entry$events), ts_utc = as.POSIXct(entry$ts_utc, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"))
  before <- serialize(prefix, NULL)
  handler <- list(events = function() prefix, init_buffers = function(...) NULL, append_event_rows = function(...) NULL)
  execution <- list(run_id = "opaque", pulses_posix = prefix$ts_utc + 86400 * 0:2, event_seq_start = 2L,
    availability_provider = list(identity = function() list(declared_families = "lifetime")))
  # At the room, the pin captured the three rows and reached the strategy
  # (s4_wrap_plan_p1_eq: not the capacity refusal); the room counts the entry
  # population, so the same three rows are accepted here.
  at_room <- ledgr_test_frozen("risk", "retaining-at-room.csv")
  testthat::expect_false(identical(at_room$error_class, frozen$error_class))
  fresh <- ledgr:::ledgr_facts_run_state(execution, handler, "AAA", FALSE, length(execution$pulses_posix))
  testthat::expect_no_error(ledgr:::ledgr_facts_capacity(fresh, 0L, 3L))
  state <- ledgr:::ledgr_facts_run_state(execution, handler, "AAA", FALSE, length(execution$pulses_posix))
  refused <- tryCatch(ledgr:::ledgr_facts_capacity(state, 0L, 4L), error = identity)
  testthat::expect_s3_class(refused, frozen$error_class)
  testthat::expect_identical(conditionMessage(refused), frozen$error_msg)
  testthat::expect_identical(serialize(handler$events(), NULL), before)
})
