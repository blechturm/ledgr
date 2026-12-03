# Activation of the declared-session clock and its calendar
# (contracts.md#contract-availability-activation-and-calendar): which facts
# activate it, the disclosed default valuation horizon, the construction
# refusals and the run window's session bounds; and the fixed-basket rule
# (contracts.md#contract-availability-units-and-universe).
#
# Reference: literal plan statuses, pulses, execution opportunities, policy
# records and printed horizon lines written from the inputs.
# Invariant: an omitted valuation policy has the config identity of the
# declared default; a dense run's config carries no availability.
# Negative: corporate-action facts activate nothing; the construction refusals
# match the pin's recorded class chain and literal message
# (fixtures/availability-facts/refusals.csv).
#
# Not tested here: fact construction (test-availability-facts.R), fact
# inspection (test-availability-fact-inspection.R), the fold's declared-session
# economics and the final-session fill (test-fold-availability.R) and the
# universe kind and assumption-backed families on results
# (test-snapshot-point-in-time-facts.R, LTB-0234).

# Seven durable runs: three dense, one active and three default-horizon runs.
# ledgr-test-profile: heavy_protocol
testthat::test_that("facts activate the declared-session clock while fact-free runs stay dense, and a default-horizon run has the declared identity", {
  ledgr_test_claim("LCL-1913", block = "LTB-1913", rule = "contract-availability-activation-and-calendar",
                   kind = "reference",
                   faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "drop_hold", "fault_before_append", "sizing_skip_recorded", "targets_wrong_refusal"))
  rule <- ledgr_universe_members("dynamic")
  valuation <- ledgr_valuation_stale(0)
  testthat::expect_s3_class(rule, "ledgr_universe_rule")
  testthat::expect_s3_class(valuation, "ledgr_valuation_policy")
  testthat::expect_output(print(rule), "Universe ID: dynamic", fixed = TRUE)
  testthat::expect_output(print(valuation), "Maximum age: 0 sessions", fixed = TRUE)
  testthat::expect_error(ledgr_universe_members(""), class = "ledgr_fact_invalid_id")
  testthat::expect_error(ledgr_valuation_stale(-1), class = "ledgr_invalid_valuation_policy")

  dense_bars <- data.frame(
    ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2,
    instrument_id = "AAA",
    open = 100:102,
    high = 101:103,
    low = 99:101,
    close = 100:102,
    volume = 1000
  )
  dense_snapshot <- ledgr_snapshot_from_df(dense_bars)
  on.exit(ledgr_snapshot_close(dense_snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$hold()
  dense <- ledgr_experiment(opening = ledgr_opening(cash = 100000), dense_snapshot, strategy, cost_model = ledgr_cost_zero())
  testthat::expect_null(dense$availability)
  # The default never activates availability: no policy on a fact-free snapshot.
  testthat::expect_null(dense$valuation_policy)
  dense_plan <- ledgr_experiment_plan(dense)
  testthat::expect_false(dense_plan$availability_active)
  testthat::expect_true(all(dense_plan$checks$status == "disabled"))
  dense_bt <- ledgr_run(dense)
  on.exit(close(dense_bt), add = TRUE)
  testthat::expect_s3_class(dense_bt, "ledgr_backtest")
  testthat::expect_null(availability_run_config(dense_bt)$availability)
  testthat::expect_null(dense_bt$config$availability)
  testthat::expect_identical(ledgr_valuation_summary(dense_bt)$valuation_state, "not_applicable")

  sma <- ledgr_ind_sma(2)
  sma_without_gap <- sma
  sma_without_gap$gap_contract <- NULL
  dense_feature <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    dense_snapshot,
    strategy,
    features = list(sma),
    cost_model = ledgr_cost_zero()
  )
  dense_feature_without_gap <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    dense_snapshot,
    strategy,
    features = list(sma_without_gap),
    cost_model = ledgr_cost_zero()
  )
  dense_feature_bt <- ledgr_run(dense_feature)
  dense_feature_without_gap_bt <- ledgr_run(dense_feature_without_gap)
  on.exit(close(dense_feature_bt), add = TRUE)
  on.exit(close(dense_feature_without_gap_bt), add = TRUE)
  testthat::expect_null(dense_feature_bt$config$features$defs[[1L]]$gap_contract)
  testthat::expect_identical(
    ledgr:::config_hash(dense_feature_bt$config),
    ledgr:::config_hash(dense_feature_without_gap_bt$config)
  )

  snapshot <- availability_runtime_fixture(days = 3L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  # Facts activate availability; an omitted policy is the disclosed default.
  testthat::expect_identical(
    ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy, cost_model = ledgr_cost_zero())$valuation_policy,
    ledgr_valuation_stale()
  )
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    strategy,
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero()
  )
  plan <- ledgr_experiment_plan(exp)
  testthat::expect_output(print(plan), "Execution clock: declared_sessions", fixed = TRUE)
  testthat::expect_output(print(plan), "Point-in-time facts: active", fixed = TRUE)
  testthat::expect_true(plan$availability_active)
  testthat::expect_identical(plan$universe_type, "fixed")
  testthat::expect_identical(plan$checks$status, c("omitted", "declared", "omitted", "omitted"))
  active_bt <- ledgr_run(exp)
  on.exit(close(active_bt), add = TRUE)
  testthat::expect_s3_class(active_bt, "ledgr_backtest")
  testthat::expect_true(availability_run_config(active_bt)$availability$active)
  testthat::expect_error(
    ledgr_run(exp, compiled_accounting_model = "spot_fifo"),
    class = "ledgr_compiled_availability_unsupported"
  )

  # Sessions with an assumed knowledge clock are disclosed as assumption-backed.
  dates <- as.Date("2020-01-01") + 0:2
  assumed_sessions <- ledgr_facts_sessions(
    data.frame(
      session_date = dates,
      status = "open",
      session_open = "09:30:00",
      session_close = "16:00:00"
    ),
    venue_id = "XNYS",
    knowledge = "assume_effective"
  )
  assumed_snapshot <- ledgr_snapshot_from_df(
    data.frame(ts_utc = as.POSIXct(paste(dates, "16:00:00"), tz = "UTC"), instrument_id = "AAA",
               open = 100:102, high = 101:103, low = 99:101, close = 100:102, volume = 1000),
    facts = ledgr_facts(assumed_sessions), price_basis = "split_adjusted"
  )
  on.exit(ledgr_snapshot_close(assumed_snapshot), add = TRUE)
  assumed_plan <- ledgr_experiment_plan(ledgr_experiment(opening = ledgr_opening(cash = 100000),
    assumed_snapshot,
    function(ctx, params) ctx$hold(),
    valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero()
  ))
  testthat::expect_identical(
    assumed_plan$checks$status,
    c("omitted", "assumption_backed", "omitted", "omitted")
  )

  # Omitting the default horizon is the same config identity as declaring
  # it and the run's summary() and print() mark it as the default; a declared
  # horizon carries no marker.
  hold <- function(ctx, params) ctx$hold()
  events <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(events), add = TRUE)
  events_experiment <- function(...) {
    ledgr_experiment(events, hold,
      universe = ledgr_universe_members("u"), cost_model = ledgr_cost_zero(),
      opening = ledgr_opening(cash = 1000), ...
    )
  }
  bt_omitted <- ledgr_run(events_experiment(), run_id = "horizon_omitted")
  on.exit(close(bt_omitted), add = TRUE)
  bt_five <- ledgr_run(events_experiment(valuation_policy = ledgr_valuation_stale(5)), run_id = "horizon_five")
  on.exit(close(bt_five), add = TRUE)
  testthat::expect_identical(ledgr:::config_hash(bt_omitted$config), ledgr:::config_hash(bt_five$config))
  valuation_default <- ledgr_valuation_summary(bt_omitted)
  testthat::expect_identical(valuation_default$max_sessions, 5L)
  testthat::expect_true(valuation_default$max_sessions_default)
  testthat::expect_true(any(grepl("^  Stale-mark horizon: +5 sessions \\(default\\)$", utils::capture.output(summary(bt_omitted)))))
  testthat::expect_true(any(grepl("valuation stale-mark horizon 5 sessions (default)", utils::capture.output(print(bt_omitted)), fixed = TRUE)))
  bt_two <- ledgr_run(events_experiment(valuation_policy = ledgr_valuation_stale(2)), run_id = "horizon_two")
  on.exit(close(bt_two), add = TRUE)
  testthat::expect_false(ledgr_valuation_summary(bt_two)$max_sessions_default)
  testthat::expect_true(any(grepl("^  Stale-mark horizon: +2 sessions \\(declared\\)$", utils::capture.output(summary(bt_two)))))
})

testthat::test_that("an omitted valuation policy on an availability-aware experiment is the five-session freeze, disclosed as the plan default", {
  ledgr_test_claim("LCL-1935", block = "LTB-1935", rule = "contract-availability-activation-and-calendar",
                   kind = "reference")
  testthat::expect_identical(ledgr_valuation_stale(), ledgr_valuation_stale(5, exhausted = "freeze"))
  events <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(events), add = TRUE)
  omitted <- ledgr_experiment(events, function(ctx, params) ctx$hold(),
    universe = ledgr_universe_members("u"), cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000))
  testthat::expect_identical(omitted$valuation_policy, ledgr_valuation_stale())
  assumptions <- ledgr_experiment_plan(omitted)$assumptions
  testthat::expect_identical(assumptions$value[assumptions$setting == "valuation.max_sessions"], "5")
  testthat::expect_true(assumptions$default[assumptions$setting == "valuation.max_sessions"])
  testthat::expect_true(any(grepl("valuation.max_sessions +5 \\(default\\)$", utils::capture.output(print(ledgr_experiment_plan(omitted))))))
})

testthat::test_that("corporate-action facts alone do not activate the declared-session clock", {
  ledgr_test_claim("LCL-1936", block = "LTB-1936", rule = "contract-availability-activation-and-calendar",
                   kind = "negative")
  dividend <- data.frame(fact_id = "cash-1", subtype = "ordinary_cash_dividend", parent_instrument_id = "PARENT",
    entitlement_time = as.POSIXct("2020-01-02 16:00:00", tz = "UTC"),
    effective_time = as.POSIXct("2020-01-02 16:00:00", tz = "UTC"),
    knowledge_time = as.POSIXct("2020-01-01 12:00:00", tz = "UTC"), complete = TRUE, refusal_reason = NA_character_,
    provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 1.25, gross_cash_validated = TRUE,
    recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE, source = "fictional_adapter",
    stringsAsFactors = FALSE)
  corporate <- ledgr_snapshot_from_df(
    data.frame(instrument_id = "PARENT", ts_utc = as.POSIXct(c("2020-01-02 16:00:00", "2020-01-03 16:00:00"), tz = "UTC"),
               open = c(100, 101), high = c(101, 102), low = c(99, 100), close = c(100, 101), volume = 100),
    facts = ledgr_facts(ledgr_facts_equity_corporate_actions(dividend))
  )
  on.exit(ledgr_snapshot_close(corporate), add = TRUE)
  activation <- ledgr:::ledgr_availability_activation(corporate)
  testthat::expect_false(activation$active)
  testthat::expect_identical(activation$declared_families, character())
  testthat::expect_true("equity_corporate_actions" %in% activation$headers$family)
  validated <- ledgr:::ledgr_availability_validate_experiment(
    corporate,
    universe = NULL,
    valuation_policy = NULL
  )
  testthat::expect_false(validated$active)
})

# A durable run.
# ledgr-test-profile: review
testthat::test_that("a character-vector universe stays a fixed basket when the snapshot declares membership facts", {
  ledgr_test_claim("LCL-1914", block = "LTB-1914", rule = "contract-availability-units-and-universe",
                   kind = "reference",
                   faults = c("batch_fault", "context_lost_at_growth", "drop_hold", "fault_before_append", "targets_wrong_refusal"))
  dates <- as.POSIXct(c("2020-01-01", "2020-01-02"), tz = "UTC")
  membership <- ledgr_facts_membership_snapshots(
    data.frame(
      instrument_id = c(NA_character_, NA_character_),
      effective_from = dates,
      knowledge_time = dates - 1
    ),
    universe_id = "different_rule",
    complete = TRUE
  )
  snapshot <- availability_runtime_fixture(membership = membership)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env(parent = emptyenv())
  seen$members <- character()
  strategy <- function(ctx, params) {
    seen$members <- c(seen$members, paste(ctx$members, collapse = ","))
    ledgr_strategy_result(
      ctx$hold(), members = paste(ctx$members, collapse = ",")
    )
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    strategy,
    universe = "AAA",
    valuation_policy = ledgr_valuation_stale(0),
    cost_model = ledgr_cost_zero(),
    portfolio_state = list(members = "")
  )
  testthat::expect_identical(ledgr_experiment_plan(exp)$universe_type, "fixed")
  bt <- ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  testthat::expect_identical(tail(seen$members, 1L), "AAA")
})

# Two fact snapshots; kept outside the ordinary lanes by the accepted disposition.
# ledgr-test-profile: heavy_protocol
testthat::test_that("active construction refuses without declared sessions or with an undeclared membership universe", {
  ledgr_test_claim("LCL-1915", block = "LTB-1915", rule = "contract-availability-activation-and-calendar",
                   kind = "negative")
  dates <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2
  bars <- data.frame(
    ts_utc = dates,
    instrument_id = "AAA",
    open = 100:102,
    high = 101:103,
    low = 99:101,
    close = 100:102,
    volume = 1000
  )
  status <- ledgr_facts_trading_status(data.frame(
    instrument_id = "AAA",
    effective_from = dates[[1L]],
    knowledge_time = dates[[1L]] - 1,
    status = "active",
    source = "test",
    precedence = 1L
  ))
  no_sessions <- ledgr_snapshot_from_df(bars, facts = ledgr_facts(status), price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(no_sessions), add = TRUE)
  strategy <- function(ctx, params) ctx$hold()
  ledgr_test_expect_refusal("availability-facts", "construction_without_sessions",
    ledgr_experiment(opening = ledgr_opening(cash = 100000),
      no_sessions,
      strategy,
      valuation_policy = ledgr_valuation_stale(1),
      cost_model = ledgr_cost_zero()
    ))

  snapshot <- availability_runtime_fixture(days = 3L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  ledgr_test_expect_refusal("availability-facts", "construction_unknown_universe",
    ledgr_experiment(opening = ledgr_opening(cash = 100000),
      snapshot,
      strategy,
      universe = ledgr_universe_members("missing"),
      valuation_policy = ledgr_valuation_stale(1),
      cost_model = ledgr_cost_zero()
    ))
})

# Five open sessions from 2020-01-13 in UTC, opening and closing at the given
# times.
availability_window_fixture <- function(session_open = "14:30:00",
                                        session_close = "21:00:00",
                                        dates = as.Date(c(
                                          "2020-01-13", "2020-01-14", "2020-01-15",
                                          "2020-01-16", "2020-01-17"
                                        ))) {
  ledgr_facts_sessions(
    data.frame(
      session_date = dates,
      status = "open",
      session_open = session_open,
      session_close = session_close,
      knowledge_time = as.POSIXct("2020-01-01", tz = "UTC"),
      stringsAsFactors = FALSE
    ),
    venue_id = "DEMO",
    timezone = "UTC"
  )
}

testthat::test_that("run window bounds keep their time of day, so the last session close stays a pulse", {
  ledgr_test_claim("LCL-1916", block = "LTB-1916", rule = "contract-availability-activation-and-calendar",
                   kind = "reference",
                   defect = "ISO bounds parsed without a format truncated to midnight and dropped the final session close")
  sessions <- availability_window_fixture()
  provider <- list(sessions = sessions$rows)

  full <- ledgr_availability_calendar(
    provider,
    "2020-01-13T21:00:00Z",
    "2020-01-17T21:00:00Z"
  )
  testthat::expect_length(full$pulses, 5L)
  testthat::expect_equal(
    max(full$pulses),
    as.POSIXct("2020-01-17 21:00:00", tz = "UTC")
  )
  testthat::expect_equal(
    full$execution_opportunities_posix,
    as.POSIXct(
      paste(as.Date("2020-01-14") + 0:3, "14:30:00"),
      tz = "UTC"
    )
  )

  # An intraday start bound after a session's close excludes that session.
  early <- availability_window_fixture(
    session_open = "09:30:00",
    session_close = "14:00:00"
  )
  trimmed <- ledgr_availability_calendar(
    list(sessions = early$rows),
    "2020-01-13T21:00:00Z",
    "2020-01-17T21:00:00Z"
  )
  testthat::expect_length(trimmed$pulses, 4L)
  testthat::expect_equal(
    min(trimmed$pulses),
    as.POSIXct("2020-01-14 14:00:00", tz = "UTC")
  )
  testthat::expect_equal(
    trimmed$execution_opportunities_posix,
    as.POSIXct(
      paste(as.Date("2020-01-15") + 0:2, "09:30:00"),
      tz = "UTC"
    )
  )
})
