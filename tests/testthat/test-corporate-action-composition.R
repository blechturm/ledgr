corporate_action_composition_fixture <- function(subtype, drop_bbb_pulse = NULL) {
  dates <- as.Date("2020-01-01") + 0:2
  pulses <- as.POSIXct(paste(dates, "16:00:00"), tz = "UTC")
  bars <- rbind(
    data.frame(
      instrument_id = "AAA", ts_utc = pulses,
      open = c(100, 90, 91), high = c(100, 90, 91),
      low = c(100, 90, 91), close = c(100, 90, 91), volume = 1000
    ),
    data.frame(
      instrument_id = "BBB", ts_utc = pulses,
      open = c(49, 50, 51), high = c(49, 50, 51),
      low = c(49, 50, 51), close = c(49, 50, 51), volume = 1000
    )
  )
  if (!is.null(drop_bbb_pulse)) {
    bars <- bars[!(bars$instrument_id == "BBB" & bars$ts_utc == pulses[[drop_bbb_pulse]]), , drop = FALSE]
  }
  security <- subtype %in% c("stock_acquisition", "mixed_acquisition", "spin_off")
  cash <- subtype %in% c("cash_acquisition", "mixed_acquisition")
  action <- ledgr_facts_equity_corporate_actions(data.frame(
    fact_id = paste0("fact-", subtype),
    subtype = subtype,
    parent_instrument_id = "AAA",
    entitlement_time = pulses[[2L]],
    effective_time = pulses[[2L]],
    knowledge_time = pulses[[1L]],
    complete = TRUE,
    provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = if (cash) {
      if (identical(subtype, "cash_acquisition")) 120 else 65
    } else {
      NA_real_
    },
    gross_cash_validated = cash,
    recipient_instrument_id = if (security) "BBB" else NA_character_,
    recipient_identity_validated = security,
    recipient_quantity_per_parent_unit = if (security) 0.5 else NA_real_,
    recipient_quantity_validated = security,
    stringsAsFactors = FALSE
  ))
  sessions <- ledgr_facts_sessions(data.frame(
    session_date = dates,
    status = "open",
    session_open = "09:30:00",
    session_close = "16:00:00",
    knowledge_time = as.POSIXct(dates, tz = "UTC") - 1,
    stringsAsFactors = FALSE
  ), venue_id = "XNYS")
  fact_list <- list(sessions, action)
  if (!identical(subtype, "spin_off")) {
    fact_list <- append(fact_list, list(ledgr_facts_lifetime(data.frame(
      instrument_id = "AAA",
      effective_from = pulses[[2L]],
      knowledge_time = pulses[[2L]] - 1,
      assertion = "known_inactive",
      terminal_event = "acquired",
      stringsAsFactors = FALSE
    ))))
  }
  snapshot <- ledgr_snapshot_from_df(
    bars,
    instruments_df = data.frame(instrument_id = c("AAA", "BBB")),
    facts = do.call(ledgr_facts, fact_list),
    price_basis = "split_adjusted"
  )
  list(snapshot = snapshot, pulses = pulses)
}

corporate_action_composition_run <- function(subtype,
                                               policy,
                                               run_id,
                                               opening_positions = c(AAA = 2),
                                               opening_cost_basis = c(AAA = 100),
                                               valuation_policy = ledgr_valuation_stale(1L),
                                               drop_bbb_pulse = NULL) {
  fixture <- corporate_action_composition_fixture(subtype, drop_bbb_pulse)
  strategy <- function(ctx, params) {
    forbidden <- grepl(
      "contractual|omitted|successor|corporate_action",
      names(ctx)
    )
    if (any(forbidden)) stop("A retrospective estimate entered the strategy context.")
    ctx$hold()
  }
  experiment <- ledgr_experiment(
    fixture$snapshot,
    strategy,
    opening = ledgr_opening(
      cash = 1000,
      positions = opening_positions,
      cost_basis = opening_cost_basis
    ),
    valuation_policy = valuation_policy,
    cost_model = ledgr_cost_zero(),
    corporate_action_policy = policy
  )
  list(
    snapshot = fixture$snapshot,
    run = ledgr_run(experiment, run_id = run_id)
  )
}

# ledgr-test-profile: review
testthat::test_that("[LTB-0068] composition evidence is filtered and prepared once", {
  value <- corporate_action_composition_run(
    "mixed_acquisition",
    ledgr_corporate_actions_research(),
    "composition-prepared-once",
    opening_positions = c(AAA = 2, BBB = 1),
    opening_cost_basis = c(AAA = 100, BBB = 49)
  )
  withr::defer(close(value$run))
  withr::defer(ledgr_snapshot_close(value$snapshot))
  opened <- ledgr:::ledgr_backtest_read_connection(value$run)
  withr::defer(opened$close())
  facts <- ledgr:::ledgr_corporate_action_rows(
    opened$con,
    value$run$config$data$snapshot_id
  )
  all_events <- DBI::dbGetQuery(
    opened$con,
    "SELECT instrument_id FROM ledger_events WHERE run_id = ?",
    params = list(value$run$run_id)
  )
  testthat::expect_true("BBB" %in% all_events$instrument_id)

  query_calls <- 0L
  prepare_calls <- 0L
  prepared_events <- list()
  original_query <- ledgr:::ledgr_corporate_action_result_events
  original_prepare <- ledgr:::ledgr_prepare_accounting_events
  testthat::local_mocked_bindings(
    ledgr_corporate_action_result_events = function(...) {
      query_calls <<- query_calls + 1L
      original_query(...)
    },
    ledgr_prepare_accounting_events = function(events, ...) {
      prepare_calls <<- prepare_calls + 1L
      prepared_events[[prepare_calls]] <<- events
      original_prepare(events, ...)
    },
    .package = "ledgr"
  )
  report <- ledgr:::ledgr_corporate_action_composition_report(
    opened$con,
    value$run$config$data$snapshot_id,
    value$run$run_id,
    facts
  )
  testthat::expect_identical(query_calls, 1L)
  testthat::expect_identical(prepare_calls, 1L)
  testthat::expect_true(nrow(prepared_events[[1L]]) > 0L)
  testthat::expect_true(all(prepared_events[[1L]]$instrument_id == "AAA"))
  testthat::expect_identical(report$entitled_parent_quantity, 2)
  testthat::expect_identical(report$modeled_cash_credited, 180)
  testthat::expect_identical(
    report$estimated_contractual_consideration,
    180
  )
  testthat::expect_identical(report$difference, 0)
  testthat::expect_identical(
    report$successor_exposure_not_represented,
    50
  )
  testthat::expect_identical(report$recipient_mark, 50)
  testthat::expect_identical(
    report$valuation_ts_utc,
    as.POSIXct("2020-01-02 16:00:00", tz = "UTC")
  )
  testthat::expect_identical(report$estimate_label, "effective-date estimate")

  plain <- ledgr:::ledgr_corporate_action_composition_report(
    opened$con,
    value$run$config$data$snapshot_id,
    value$run$run_id,
    data.frame()
  )
  dividend <- facts
  dividend$subtype <- "ordinary_cash_dividend"
  dividend <- ledgr:::ledgr_corporate_action_composition_report(
    opened$con,
    value$run$config$data$snapshot_id,
    value$run$run_id,
    dividend
  )
  unheld <- facts
  unheld$parent_instrument_id <- "CCC"
  unheld <- ledgr:::ledgr_corporate_action_composition_report(
    opened$con,
    value$run$config$data$snapshot_id,
    value$run$run_id,
    unheld
  )
  testthat::expect_identical(nrow(plain), 0L)
  testthat::expect_identical(nrow(dividend), 0L)
  testthat::expect_identical(nrow(unheld), 0L)
  testthat::expect_identical(query_calls, 2L)
  testthat::expect_identical(prepare_calls, 1L)

  body_text <- paste(deparse(
    body(ledgr:::ledgr_corporate_action_composition_report)
  ), collapse = "\n")
  testthat::expect_false(grepl("which(source_fact_id ==", body_text, fixed = TRUE))
  testthat::expect_true(grepl("rowsum", body_text, fixed = TRUE))
})
