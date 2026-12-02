# Availability: provider knowledge and opening timing
# (contracts.md#contract-availability-provider-and-timing), context/state
# (contract-availability-context-and-state), targets
# (contract-availability-targets), valuation (contract-availability-valuation),
# affordability (contract-availability-affordability), and durable prefix
# evidence (contract-persistence-fold-evidence), strategy error context
# (contract-context-inspection), and no lookahead
# (contract-execution-decision-and-fill-contexts). Shared cash and lot rules
# are anchored at contract-execution-accounting-events.
#
# Reference: exact canonical pin records; fixtures/availability/PROVENANCE.md.
# Invariant: the shared cash, fees and lots checker on each pin reference run;
# retained recovery and query-order properties compare their independent arms.
# Negative: literal refusal messages/classes, unwind order and rollback.
#
# Additional independent oracles: contracts.md#contract-availability-affordability,
# contracts.md#contract-availability-context-and-state,
# contracts.md#contract-availability-provider-and-timing,
# contracts.md#contract-availability-targets,
# contracts.md#contract-availability-valuation,
# contracts.md#contract-execution-walk-forward-folds,
# contracts.md#contract-persistence-fold-evidence,
# contracts.md#contract-result-completion-and-valuation,
# contracts.md#contract-snapshot-point-in-time-facts.
# Additional reference oracles: retained literal values, hand arithmetic and
# independently frozen baseline rows. Refusal extensions use the recorded pin
# conditions in this topic's fixtures directory.
#
# Not tested here: target sizing evidence (test-strategy-sizing-evidence.R),
# corporate-action settlements (test-fold-corporate-actions.R, LTB-0815),
# and general completion finalisation (test-fold-finalisation.R, LTB-0808).

availability_expect_record <- function(run, workload) {
  files <- c(fills = "fills", ledger = "ledger_events", equity = "equity_curve",
    diagnostics = "run_diagnostics", completion = "run_completion")
  files <- files[names(files) %in% names(run)]
  for (table in names(files)) {
    # Finalisation owns s3_stop_refuse's ledger, equity and completion (one extraction).
    owned <- c(ledger = "ledger.csv", equity = "equity.csv", completion = "completion.csv")
    frozen <- if (workload == "s3_stop_refuse" && table %in% names(owned)) {
      ledgr_test_frozen_rows("finalisation", owned[[table]], workload, switch(table,
        ledger = c("event_seq", "ts_utc", "event_type", "instrument_id", "side", "qty", "price", "fee", "cash_delta", "position_delta"),
        equity = c("ts_utc", "cash", "positions_value", "equity"), completion = NULL))
    } else {
      ledgr_test_frozen("availability", paste0(workload, "-", files[[table]], ".csv"))
    }
    testthat::expect_identical(ledgr_test_canonical(run[[table]], names(frozen)), frozen, label = paste(workload, table))
  }
}

# Each odd-input pin scenario carries its bars, facts and experiment. These
# closures capture the local input and run uncached, as required by the shared
# scenario API. No additional named fixture or persistent store is introduced.
availability_scenario <- function(workload) {
  if (workload == "s4_state_context") {
    dates <- as.Date("2020-01-01") + 0:9
    at <- as.POSIXct(paste(dates, "16:00:00"), tz = "UTC")
    closes <- list(A = 10 + (1:10) / 10, B = 20 + (1:10) / 5, C = 30 - (1:10) / 10,
      D = 40 + (1:10) / 4, E = 50 - (1:10) / 5)
    bars <- do.call(rbind, lapply(names(closes), function(id) {
      data.frame(ts_utc = at, instrument_id = id,
      open = closes[[id]], high = closes[[id]] + 1, low = closes[[id]] - 1, close = closes[[id]], volume = 1000)
    }))
    effective <- as.POSIXct(dates[c(1L, 3L, 4L, 6L)], tz = "UTC")
    membership <- ledgr_facts_membership_snapshots(data.frame(effective_from = effective,
      knowledge_time = effective - 7 * 3600, set_id = c("S1", "S3", "S4", "S6"),
      members = I(list(c("A", "B"), "B", character(), c("A", "C"))), source = "s4"), "U")
    sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open", session_open = "09:30:00",
      session_close = "16:00:00", knowledge_time = as.POSIXct(dates, tz = "UTC") - 1), "XNYS")
    facts <- ledgr_facts(sessions, membership)
    experiment <- function(snapshot) {
      strategy <- function(ctx, params) {
        cnt <- ctx$state$cnt
        ledgr_strategy_result(ctx$hold(), n = ctx$state$n + 1L, cnt = cnt + 1,
          intent_reason = sprintf("n=%d;%s", ctx$state$n, paste(names(cnt), cnt, sep = "=", collapse = ",")))
      }
      ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 10000),
        cost_model = ledgr_cost_zero(), universe = ledgr_universe_members("U"),
        portfolio_state = list(n = 0L), asset_state = list(cnt = 0))
    }
  } else if (startsWith(workload, "s4_")) {
    dates <- as.Date("2020-01-01") + 0:9
    at <- function(k, time = "16:00:00") as.POSIXct(paste(dates[k], time), format = "%Y-%m-%d %H:%M:%S", tz = "UTC")
    closes <- if (workload == "s4_halt") list(A = 30 + (1:10) / 4, B = 45 - (1:10) / 5, C = 12 + ((1:10) %% 3)) else
      list(A = 10 + (1:10) / 10, B = 20 + (1:10) / 5, C = 30 - (1:10) / 10, D = 40 + (1:10) / 4, E = 50 - (1:10) / 5)
    if (workload == "s4_stale_facts") closes$B[4:5] <- NA
    bars <- do.call(rbind, lapply(names(closes), function(id) {
      k <- which(!is.na(closes[[id]]))
      data.frame(ts_utc = at(k), instrument_id = id, open = closes[[id]][k], high = closes[[id]][k] + 1,
        low = closes[[id]][k] - 1, close = closes[[id]][k], volume = 1000)
    }))
    sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open", session_open = "09:30:00",
      session_close = "16:00:00", knowledge_time = as.POSIXct(dates, tz = "UTC") - 1), "XNYS")
    if (workload == "s4_halt") {
      status <- ledgr_facts_trading_status(data.frame(fact_id = c("a", "b", "c", "b-halt"),
        instrument_id = c("A", "B", "C", "B"), effective_from = c(rep(at(1L, "00:00:00"), 3L), at(4L, "00:00:00")),
        effective_to = c(rep(as.POSIXct(NA, tz = "UTC"), 3L), at(7L, "00:00:00")),
        knowledge_time = c(rep(at(1L, "00:00:00") - 3600, 3L), at(3L) + 3600),
        status = c("active", "active", "active", "halted"), source = "s4", precedence = c(0L, 0L, 0L, 5L)))
      facts <- ledgr_facts(sessions, status)
      plan <- list("2" = c(B = 5), "3" = c(B = 9), "8" = c(B = 0))
    } else if (workload == "s4_membership") {
      effective <- at(c(1L, 4L), "00:00:00")
      membership <- ledgr_facts_membership_snapshots(data.frame(effective_from = effective,
        knowledge_time = effective - 7 * 3600, set_id = c("S1", "S4"),
        members = I(list(c("A", "B", "C"), c("B", "C", "D"))), source = "s4"), "U")
      facts <- ledgr_facts(sessions, membership)
      plan <- list("1" = c(B = 3), "3" = c(A = 4), "5" = c(D = 2), "6" = c(A = 1))
    } else {
      from <- c(1L, 1L, 1L, 6L, 8L)
      to <- c(NA, NA, 6L, 8L, NA)
      status <- ledgr_facts_trading_status(data.frame(fact_id = c("A-active-1-s4", "B-active-1-s4", "C-active-1-s4",
        "C-halted-6-s4", "C-active-8-s4-lift"), instrument_id = c("A", "B", "C", "C", "C"),
        effective_from = at(from, "00:00:00"), effective_to = at(to, "00:00:00"),
        knowledge_time = at(from, "00:00:00") - 7 * 3600, status = c("active", "active", "active", "halted", "active"),
        source = c("s4", "s4", "s4", "s4", "s4-lift"), precedence = 0L))
      facts <- ledgr_facts(sessions, status)
      plan <- list("2" = c(B = 5, C = 2))
    }
    experiment <- function(snapshot) {
      strategy <- local({
        schedule <- plan
        function(ctx, params) {
          target <- ctx$hold()
          day <- as.character(as.integer(as.Date(substr(ctx$ts_utc, 1L, 10L)) - as.Date("2020-01-01")) + 1L)
          step <- schedule[[day]]
          if (!is.null(step)) for (id in intersect(names(step), names(target))) target[[id]] <- step[[id]]
          target
        }
      })
      ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero(),
        universe = if (workload == "s4_membership") ledgr_universe_members("U") else NULL,
        valuation_policy = if (workload == "s4_stale_facts") ledgr_valuation_stale(2L) else NULL)
    }
  } else {
    dates <- as.Date("2020-01-01") + 0:19
    k <- seq_along(dates)
    closes <- list(A = 30 * (1 + 0.02 * sin(k)), B = 45 * (1 + 0.02 * sin(k + 1)), C = 12 * (1 + 0.02 * sin(k + 2)))
    input <- closes
    if (workload == "s3_stop_refuse") input$B[12:20] <- NA
    if (workload == "s3_stale_reduction") input$B[7:8] <- NA
    if (workload == "s3_risk_mark_never") input$C[1:12] <- NA
    bars <- do.call(rbind, lapply(names(input), function(id) {
      keep <- which(!is.na(input[[id]]))
      data.frame(ts_utc = as.POSIXct(paste(dates[keep], "16:00:00"), tz = "UTC"), instrument_id = id,
        open = input[[id]][keep], high = input[[id]][keep] + 1, low = input[[id]][keep] - 1,
        close = input[[id]][keep], volume = 1000)
    }))
    sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open", session_open = "09:30:00",
      session_close = "16:00:00", knowledge_time = as.POSIXct(dates, tz = "UTC") - 1), "XNYS")
    facts <- ledgr_facts(sessions)
    experiment <- function(snapshot) {
      strategy <- function(ctx, params) {
        target <- ctx$hold()
        if (substr(ctx$ts_utc, 1L, 10L) == "2020-01-02") target[c("A", "B")] <- 10
        if (workload == "s3_stale_reduction" && substr(ctx$ts_utc, 1L, 10L) == "2020-01-08") target[["B"]] <- 200
        if (workload == "s3_risk_mark_never" && substr(ctx$ts_utc, 1L, 10L) == "2020-01-03") target[["C"]] <- 5
        target
      }
      ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 10000, date = dates[[1L]]),
        cost_model = ledgr_cost_zero(),
        valuation_policy = if (workload == "s3_stop_refuse") ledgr_valuation_stale(2L, exhausted = "refuse") else
          ledgr_valuation_stale(if (workload == "s3_stale_reduction") 3L else 2L, exhausted = "freeze"),
        risk_chain = if (workload == "s3_stale_reduction") ledgr_risk_max_weight(0.3) else ledgr_risk_none())
    }
  }
  list(bars = function() bars, facts = function() facts, snapshot_id = workload,
    snapshot_args = list(instruments_df = data.frame(instrument_id = names(closes)), price_basis = "split_adjusted"),
    run_id = paste0(if (startsWith(workload, "s4_")) "s4-" else "s3-", workload),
    seed = if (startsWith(workload, "s4_")) 21L else 11L, opening_cash = 10000, experiment = experiment)
}

availability_reference_run <- function(def) {
  # The shared runner returns economic tables. Read completion at its same
  # boundary, after the run closes but before that runner closes its snapshot.
  # This is one uncached run, with no second execution or store to reopen.
  completion <- NULL
  experiment <- def$experiment
  def$experiment <- function(snapshot) {
    withr::defer(completion <<- DBI::dbGetQuery(ledgr:::get_connection(snapshot),
      "SELECT * FROM run_completion WHERE run_id = ?", params = list(def$run_id)),
      envir = parent.frame(), priority = "first")
    experiment(snapshot)
  }
  run <- ledgr_test_scenario_run(def)
  c(run, list(completion = completion))
}

# This fact-specific durable reference measured 2.24 s locally; review
# preserves its full trace without spending the fold layer's fast budget.
# ledgr-test-profile: review
testthat::test_that("empty decision domains retain their portfolio rows and reentry restores asset defaults", {
  ledgr_test_claim("LCL-0750", block = "LTB-0750", rule = "contract-availability-context-and-state",
    kind = "reference", faults = c("empty_domain_row_dropped", "state_not_aligned",
      "decision_order_run_axis", "mark_metadata", "targets_wrong_refusal",
      "batch_fault", "fault_before_append"))
  availability_expect_record(availability_reference_run(availability_scenario("s4_state_context")), "s4_state_context")
})

testthat::test_that("restricted and nonmember targets refuse exposure changes with their domain conditions", {
  ledgr_test_claim("LCL-0752", block = "LTB-0752", rule = "contract-availability-targets", kind = "negative")
  view <- list(member = c(MEMBER = TRUE, A = FALSE, B = TRUE),
    target_restricted = c(MEMBER = FALSE, A = FALSE, B = TRUE))
  current <- c(MEMBER = 0, A = 10, B = 4)
  testthat::expect_invisible(ledgr:::ledgr_availability_validate_strategy_targets(c(MEMBER = 2, A = 5, B = 0), current, view))
  testthat::expect_invisible(ledgr:::ledgr_availability_validate_strategy_targets(c(MEMBER = 2, A = 10, B = 4), current, view))
  bad <- list(c(MEMBER = 2, A = 11, B = 0), c(MEMBER = 2, A = -1, B = 0), c(MEMBER = 2, A = 5, B = 2))
  for (i in seq_along(bad)) {
    error <- tryCatch(ledgr:::ledgr_availability_validate_strategy_targets(bad[[i]], current, view), error = identity)
    frozen <- ledgr_test_frozen("availability", if (i < 3L) "nonmember-condition.csv" else "restricted-condition.csv")
    testthat::expect_identical(paste(class(error), collapse = "/"), frozen$class[[1L]])
    if (!inherits(error, "condition")) next
    got <- data.frame(class = paste(class(error), collapse = "/"), message = conditionMessage(error),
      reason = error$reason, instrument_ids = paste(error$instrument_ids, collapse = ","))
    testthat::expect_identical(got, frozen)
  }
})

testthat::test_that("short holdings can hold or cover while any new short exposure refuses", {
  ledgr_test_claim("LCL-0754", block = "LTB-0754", rule = "contract-availability-targets",
    kind = "negative", faults = "risk_short_check_skipped")
  for (target in c(-2, -1, 0)) {
    testthat::expect_invisible(ledgr:::ledgr_availability_validate_short_exposure(c(CCC = target), c(CCC = -2)))
  }
  for (a in list(c(-3, -2), c(-1e-9, 0))) {
    error <- tryCatch(ledgr:::ledgr_availability_validate_short_exposure(c(CCC = a[[1L]]), c(CCC = a[[2L]])), error = identity)
    frozen <- ledgr_test_frozen("availability", "short-condition.csv")
    testthat::expect_identical(paste(class(error), collapse = "/"), frozen$class[[1L]])
    if (!inherits(error, "condition")) next
    got <- data.frame(class = paste(class(error), collapse = "/"), message = conditionMessage(error),
      reason = error$reason, instrument_ids = paste(error$instrument_ids, collapse = ","))
    testthat::expect_identical(got, frozen)
  }
})

# Several durable, fact-specific runs; each input is the named pin workload.
# ledgr-test-profile: review
testthat::test_that("opening gates membership changes and stale marks preserve the recorded economic prefixes", {
  ledgr_test_claim("LCL-0755", block = "LTB-0755", rule = "contract-availability-provider-and-timing",
    kind = "reference", faults = c("execution_view_fixed", "decision_order_run_axis",
      "outside_context_actionable", "marks_from_close", "mark_metadata", "fill_price_ulp",
      "drop_hold", "cost_columns_short", "targets_wrong_refusal", "sizing_skip_recorded", "context_lost_at_growth",
      "stale_risk_rows_dropped", "reasons_not_defaulted", "worker_capacity_lowered", "batch_fault", "fault_before_append"))
  for (workload in c("s4_halt", "s4_membership", "s4_stale_facts")) {
    availability_expect_record(availability_reference_run(availability_scenario(workload)), workload)
  }
})

# Three twenty-session cases share their input shape in this block; each
# distinct policy/risk strategy executes afresh and checks its own record.
# ledgr-test-profile: review
testthat::test_that("stale risk caps and valuation stops preserve the recorded marks and economic prefixes", {
  ledgr_test_claim("LCL-0756", block = "LTB-0756", rule = "contract-availability-valuation", kind = "reference",
    faults = c("affected_contribution_dropped", "stop_affected_unspecified",
      "risk_not_applied", "stale_risk_rows_dropped", "reasons_not_defaulted",
      "drop_hold", "fill_price_ulp", "targets_wrong_refusal", "cost_columns_short", "sizing_skip_recorded",
      "mark_metadata", "marks_from_close", "worker_capacity_lowered", "batch_fault", "fault_before_append"))
  for (workload in c("s3_stop_refuse", "s3_stale_reduction", "s3_risk_mark_never")) {
    availability_expect_record(availability_reference_run(availability_scenario(workload)), workload)
  }
})

# The recorded error-unwind workload needs a durable run to prove rollback.
# Cleanup order is pin-recorded behavior; wrapping and rollback are contracted.
# This negative run aborts, so it has no lookahead comparison.
# ledgr-test-profile: review
testthat::test_that("strategy errors wrap after cleanup and roll back the complete invocation", {
  ledgr_test_claim("LCL-0757", block = "LTB-0757", rule = "contract-context-inspection",
    kind = "negative", faults = c("early_wrap", "leg_error_replaced"))
  # This single error/unwind input is built here; it is not another fixture.
  snapshot <- ledgr_snapshot_from_df(ledgr_test_wave_bars(c(A = 30, B = 45, C = 12), 14L, drift = 0.05),
    db_path = ledgr_test_fresh_path("cleanup"), snapshot_id = "lw_witness")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  log <- new.env(parent = emptyenv())
  log$events <- character()
  strategy <- function(ctx, params) {
    i <- as.integer(as.Date(substr(ctx$ts_utc, 1L, 10L)) - as.Date("2021-01-04")) + 1L
    target <- ctx$hold()
    target[["A"]] <- (i %% 3L) + 1
    cleanup <- function() {
      log$events <- c(log$events, "cleanup")
      lookup <- .subset2(ctx, paste0(".pulse", "_lookup"))
      prepared <- lookup$feature_lookup
      prepared$available_message <- "after_cleanup"
      lookup$feature_lookup <- prepared
    }
    if (i == 5L) {
      log$events <- c(log$events, sprintf("draw:%.17g", stats::runif(1L)))
      on.exit(cleanup())
      stop("primary failure")
    }
    target
  }
  experiment <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 5000), cost_model = ledgr_cost_zero())
  withr::local_preserve_seed()
  set.seed(4250L)
  error <- tryCatch(withCallingHandlers(ledgr_run(experiment, run_id = "lw-error-cleanup"),
    error = function(e) log$events <- c(log$events, paste0("signal:", paste(class(e), collapse = "/")))), error = identity)
  frozen <- ledgr_test_frozen("availability", "cleanup-condition.csv")
  testthat::expect_identical(paste(class(error), collapse = "/"), frozen$value[frozen$field == "class"])
  got <- data.frame(field = frozen$field, value = c(paste(log$events, collapse = " > "), paste(class(error), collapse = "/"),
    conditionMessage(error), paste(class(error$parent), collapse = "/"),
    if (is.null(error$parent)) "<none>" else conditionMessage(error$parent),
    paste(format(error$parent$data), collapse = ","), as.character(identical(error$original_error, error$parent))))
  testthat::expect_identical(got, frozen)
  con <- ledgr:::get_connection(snapshot)
  testthat::expect_identical(DBI::dbGetQuery(con, "SELECT status FROM runs")$status, "FAILED")
  for (table in c("ledger_events", "equity_curve", "run_completion")) {
    testthat::expect_identical(DBI::dbGetQuery(con, paste0("SELECT COUNT(*) AS n FROM ", table))$n, 0)
  }
})

# Every odd-input reference above runs through all shared invariant rules.
# Seven durable runs keep this block in the review profile.
# ledgr-test-profile: review
testthat::test_that("the availability reference runs conserve cash reconcile fees and keep positions equal to lots", {
  ledgr_test_claim("LCL-0761", block = "LTB-0761", rule = "contract-execution-accounting-events", kind = "invariant")
  for (workload in c("s4_state_context", "s4_halt", "s4_membership", "s4_stale_facts",
                     "s3_stop_refuse", "s3_stale_reduction", "s3_risk_mark_never")) {
    testthat::expect_identical(ledgr_test_invariant_violations(
      ledgr_test_scenario_run(availability_scenario(workload)), 10000), character(), label = workload)
  }
})

# Each comparison executes a second run with later bars halved and unchanged
# facts. These durable run pairs belong in review. The early cutoff precedes
# the risk-mark stop as well as the valuation-horizon stop.
# s4_state_context holds only cash: its equity cannot demonstrate that the
# changed bars reached the run. The checker reports lookahead_reach alone;
# a run without exposure gets no lookahead check (integrator, after round 1).
# ledgr-test-profile: review
testthat::test_that("later prices leave earlier availability decisions fills ledger and equity unchanged", {
  ledgr_test_claim("LCL-0762", block = "LTB-0762", rule = "contract-execution-decision-and-fill-contexts", kind = "invariant")
  for (workload in c("s4_halt", "s4_membership", "s4_stale_facts",
                     "s3_stop_refuse", "s3_stale_reduction", "s3_risk_mark_never")) {
    testthat::expect_identical(ledgr_test_lookahead_violations(workload,
      as.POSIXct("2020-01-02 16:00:00", tz = "UTC"), def = availability_scenario(workload)),
      character(), label = workload)
  }
})

# Independent oracles for inputs and result surfaces without a pin record.

availability_economics_snapshot <- function(ids, days = 4L, bars = NULL, membership = NULL, status = NULL,
                                              lifetime = NULL, session_open = "09:30:00",
                                              session_close = "16:00:00") {
                                                dates <- as.Date("2020-01-01") + seq_len(days) - 1L
                                                sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open", session_open = session_open,
      session_close = session_close, knowledge_time = as.POSIXct(dates, tz = "UTC") - 1), venue_id = "XNYS")
                                                if (is.null(bars)) {
                                                  grid <- expand.grid(instrument_id = ids, day = seq_len(days), KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
                                                  bars <- data.frame(ts_utc = as.POSIXct(paste(dates[grid$day], session_close), tz = "UTC"),
      instrument_id = grid$instrument_id, open = 100, high = 101, low = 99, close = 100, volume = 1000)
                                                }
                                                families <- list(sessions)
                                                if (!is.null(membership)) families <- c(families, list(membership))
                                                if (!is.null(status)) families <- c(families, list(status))
                                                if (!is.null(lifetime)) families <- c(families, list(lifetime))
                                                ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = ids),
    facts = do.call(ledgr_facts, families), price_basis = "split_adjusted")
                                              }
availability_economics_tables <- function(bt) {
  opened <- ledgr_test_open_duckdb(bt$db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  list(run = DBI::dbGetQuery(opened$con, "SELECT status FROM runs WHERE run_id = ?", params = list(bt$run_id)),
    completion = DBI::dbGetQuery(opened$con, "SELECT * FROM run_completion WHERE run_id = ?", params = list(bt$run_id)),
    diagnostics = as.data.frame(ledgr:::ledgr_diagnostic_decode(opened$con, bt$run_id)),
    events = DBI::dbGetQuery(opened$con, "SELECT * FROM ledger_events WHERE run_id = ? ORDER BY event_seq", params = list(bt$run_id)),
    equity = DBI::dbGetQuery(opened$con, "SELECT * FROM equity_curve WHERE run_id = ? ORDER BY ts_utc", params = list(bt$run_id))
  )
}
availability_plan <- function(ids, current, target, price, cash, blocked = character()) {
  n <- length(ids)
  restricted <- ids %in% blocked
  view <- ledgr:::ledgr_carrier_segments(n, which(restricted), rep(5L, sum(restricted)))
  ledgr:::ledgr_plan_pulse(
    context_pos = seq_len(n), target_qty = target, position = current, actionable_k = seq_len(n),
    member = rep(TRUE, n), exec_ts = 1577923200, next_open = price,
    execution_view = list(member = rep(TRUE, n), restricted = restricted, reason_offset = view$offset,
      reason_count = view$count, reason_code = view$code), epoch_valid = TRUE,
    cost_resolver = ledgr:::ledgr_cost_resolver_from_model(ledgr_cost_zero(), price_round_digits = 16L), cash = cash,
    instrument_ids = ids)
}

availability_scenarios <- list(direct = list(), direct_chunk4096 = list(chunk_rows = 4096L),
  interrupt_resume = list(interrupt_day = 6L), exception_rollback = list(fail_day = 7L),
  nonmember_increase_rollback = list(increase_day = 6L),
  resume_exception = list(interrupt_day = 5L, resume_fail_day = 8L), early_exit = list(exit_day = 7L),
  interrupt_resume_early_exit = list(interrupt_day = 6L, exit_day = 7L))
availability_run_scenarios <- function() {
  out <- list()
  for (scenario in names(availability_scenarios)) {
    args <- availability_scenarios[[scenario]]
    chunk_rows <- args$chunk_rows %||% 7L
    args$chunk_rows <- NULL
    out[[scenario]] <- do.call(availability_frozen_run_case,
      c(list(arm = "production", scenario = scenario, chunk_rows = chunk_rows), args))
  }
  out
}

availability_store_contents <- function(path, run_id) {
  opened <- ledgr:::ledgr_run_store_open(path)
  on.exit(ledgr:::ledgr_run_store_close(opened), add = TRUE)
  tables <- c("runs", "ledger_events", "equity_curve", "run_completion",
    "run_diagnostics", "run_diagnostic_implicit", "run_diagnostic_coverage", "run_diagnostic_summary")
  stats::setNames(lapply(tables, function(table) {
    DBI::dbGetQuery(opened$con, sprintf("SELECT * FROM %s WHERE run_id = ? ORDER BY ALL", table),
      params = list(run_id))
  }), tables)
}
availability_incomplete_experiment <- function(path, calls) {
  snapshot <- availability_runtime_fixture(days = 4L, bar_days = c(1L, 2L, 4L))
  source <- snapshot$db_path
  ledgr_snapshot_close(snapshot)
  file.copy(source, path, overwrite = TRUE)
  copied <- ledgr_snapshot_open(path, snapshot$snapshot_id)
  strategy <- function(ctx, params) {
    calls$n <- calls$n + 1L
    target <- ctx$hold()
    target[["AAA"]] <- 1
    target
  }
  list(snapshot = copied, experiment = ledgr_experiment(opening = ledgr_opening(cash = 100000), copied, strategy,
      valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero()))
}

availability_inspection_case <- function(interrupt_day = NULL) {
  fixture <- availability_frozen_fold_fixture()
  db <- tempfile("availability_provider_", fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_df(fixture$bars, instruments_df = fixture$instruments, db_path = db,
    snapshot_id = "provider-consumer", facts = fixture$facts, price_basis = "split_adjusted")
  on.exit({
      ledgr_snapshot_close(snapshot)
      unlink(c(db, paste0(db, ".wal")), force = TRUE) }, add = TRUE)
  interrupt_at <- if (is.null(interrupt_day)) {
    ""
  } else {
    format(availability_frozen_at(interrupt_day, "21:00:00"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  }
  withr::local_options(list(ledgr.witness.interrupt_at = interrupt_at, ledgr.witness.fail_at = "",
    ledgr.witness.increase_nonmember_at = "", ledgr.witness.exit_eee_from = ""))
  experiment <- ledgr_experiment(snapshot, availability_frozen_fold_strategy, universe = ledgr_universe_members("U"),
    valuation_policy = ledgr_valuation_stale(max_sessions = 2L), cost_model = ledgr_cost_zero(),
    opening = ledgr_opening(cash = 1e6))
  run_id <- if (is.null(interrupt_day)) "provider-direct" else "provider-resumed"
  if (!is.null(interrupt_day)) {
    got <- tryCatch(ledgr_run(experiment, run_id = run_id), interrupt = function(e) "interrupted")
    testthat::expect_identical(got, "interrupted")
    options(ledgr.witness.interrupt_at = "")
  }
  direct <- ledgr_run(experiment, run_id = run_id)
  diagnostics <- tibble::as_tibble(direct, what = "diagnostics")
  decision <- diagnostics[diagnostics$stage == "decision", , drop = FALSE][1L, ]
  active_availability <- tibble::as_tibble(direct, what = "availability")
  active_equity <- ledgr_compute_equity_curve(direct)
  active_explain <- ledgr_run_explain(direct, as.character(decision$instrument_id[[1L]]), decision$ts_utc[[1L]])
  close(direct)
  reopened <- tryCatch(ledgr_run_open(snapshot, run_id), error = identity)
  reopen_error <- NULL
  reopened_availability <- NULL
  reopened_explain <- NULL
  reopened_equity <- NULL
  if (inherits(reopened, "error")) {
    reopen_error <- list(class = class(reopened), message = conditionMessage(reopened))
  } else {
    reopened_availability <- tibble::as_tibble(reopened, what = "availability")
    reopened_equity <- ledgr_compute_equity_curve(reopened)
    reopened_explain <- ledgr_run_explain(reopened, as.character(decision$instrument_id[[1L]]), decision$ts_utc[[1L]]
    )
    close(reopened)
  }
  list(store = availability_frozen_read_store(db, run_id), active_availability = active_availability,
    active_equity = active_equity, active_explain = active_explain, reopened_availability = reopened_availability,
    reopened_equity = reopened_equity, reopened_explain = reopened_explain, reopen_error = reopen_error)
}

availability_window_fixture <- function(session_open = "14:30:00", session_close = "21:00:00", dates = as.Date(c(
                                          "2020-01-13", "2020-01-14", "2020-01-15", "2020-01-16", "2020-01-17"
                                        ))) {
                                          ledgr_facts_sessions(data.frame(session_date = dates, status = "open", session_open = session_open,
      session_close = session_close, knowledge_time = as.POSIXct("2020-01-01", tz = "UTC"), stringsAsFactors = FALSE
    ), venue_id = "DEMO", timezone = "UTC")
                                        }

pit_consistency_days <- function() as.Date("2021-01-04") + c(0:4, 7:11, 14:18)

# Identical scenarios share their completed, plain result tables.
availability_retained_scenarios <- local({
  cached <- NULL
  function() {
    if (is.null(cached)) cached <<- availability_run_scenarios()
    cached
  }
})

# Runs delayed-fact and future-fact experiments on separately sealed snapshots.
# ledgr-test-profile: review
testthat::test_that("provider resolves facts only after effective and knowledge time", {
  ledgr_test_claim("LCL-1207", block = "LTB-1206", rule = "contract-availability-provider-and-timing",
    kind = "reference", faults = c("batch_fault", "context_lost_at_growth", "fault_before_append",
      "reused_lookup", "targets_wrong_refusal"))
  status <- ledgr_facts_trading_status(data.frame(instrument_id = "AAA",
    effective_from = as.POSIXct(rep("2020-01-01", 3), tz = "UTC"),
    knowledge_time = as.POSIXct(c("2019-12-31", "2019-12-31", "2020-01-03"), tz = "UTC"),
    status = c("active", "halted", "active"), source = c("low_a", "low_b", "high"), precedence = c(1L, 1L, 5L)))
  snapshot <- availability_runtime_fixture(status = status)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env(parent = emptyenv())
  seen$observed <- logical()
  strategy <- function(ctx, params) {
    seen$observed <- c(seen$observed, unname(ctx$buyable[["AAA"]]))
    ledgr_strategy_result(ctx$hold(), observed = unname(ctx$buyable[["AAA"]]))
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy,
    valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero(), portfolio_state = list(observed = NA)
  )
  bt <- ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  testthat::expect_identical(seen$observed[1:3], c(FALSE, FALSE, TRUE))
  local({
  base_rows <- data.frame(instrument_id = c("AAA", "AAA"),
    effective_from = as.POSIXct(rep("2020-01-01", 2), tz = "UTC"),
    knowledge_time = as.POSIXct(rep("2019-12-31", 2), tz = "UTC"), status = c("active", "halted"),
    source = c("a", "b"), precedence = c(1L, 1L))
  future_rows <- rbind(base_rows, data.frame(instrument_id = "AAA",
      effective_from = as.POSIXct("2020-02-01", tz = "UTC"), knowledge_time = as.POSIXct("2020-02-01", tz = "UTC"),
      status = "active", source = "future", precedence = 5L))
  snapshots <- list(availability_runtime_fixture(status = ledgr_facts_trading_status(base_rows)),
    availability_runtime_fixture(status = ledgr_facts_trading_status(future_rows)))
  on.exit(lapply(snapshots, ledgr_snapshot_close), add = TRUE)
  seen <- lapply(seq_along(snapshots), function(i) {
    out <- new.env(parent = emptyenv())
    out$observed <- logical()
    out$features <- character()
    out })
  strategy_for <- function(index) {
    function(ctx, params) {
      seen[[index]]$observed <- c(seen[[index]]$observed, unname(ctx$buyable[["AAA"]]))
      value <- ctx[["sma_2"]][["AAA"]]
      seen[[index]]$features <- c(seen[[index]]$features, if (is.na(value)) "NA" else format(value, digits = 17))
      ledgr_strategy_result(ctx$hold(), observed = unname(ctx$buyable[["AAA"]]))
    }
  }
  runs <- lapply(seq_along(snapshots), function(index) {
    snapshot <- snapshots[[index]]
    ledgr_run(ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot,
      strategy_for(index), features = list(ledgr_ind_sma(2)), valuation_policy = ledgr_valuation_stale(1),
      cost_model = ledgr_cost_zero(), portfolio_state = list(observed = NA))) })
  on.exit(lapply(runs, close), add = TRUE)
  testthat::expect_identical(seen[[1L]]$observed, seen[[2L]]$observed)
  testthat::expect_false(identical(ledgr_snapshot_info(snapshots[[1L]])$snapshot_hash[[1L]],
    ledgr_snapshot_info(snapshots[[2L]])$snapshot_hash[[1L]]))
  testthat::expect_false(identical(ledgr_run_info(snapshots[[1L]], runs[[1L]]$run_id)$config_hash[[1L]],
    ledgr_run_info(snapshots[[2L]], runs[[2L]]$run_id)$config_hash[[1L]]))
  testthat::expect_identical(seen[[1L]]$features, seen[[2L]]$features, info = "contract-availability-provider-and-timing: future facts leave earlier features unchanged")
  })
})

# Runs opening eligibility across calendars, knowledge cutoffs and membership changes.
# ledgr-test-profile: review
testthat::test_that("execution facts resolve at the declared next opening", {
  ledgr_test_claim("LCL-1209", block = "LTB-1208", rule = "contract-availability-provider-and-timing",
    kind = "reference", faults = c("batch_fault", "cost_columns_short", "drop_hold",
      "execution_view_fixed", "fault_before_append", "fill_price_ulp",
      "targets_wrong_refusal"))
  opening <- as.POSIXct("2020-01-02 14:30:00", tz = "UTC")
  cases <- list(known_at_open = list(from = "2020-01-02 12:00:00", to = "2020-01-02 16:00:00",
      known = "2020-01-01 20:00:00", fills = 0L, reason = "trading_halted"), later_effective = list(
      from = "2020-01-02 18:00:00", to = "2020-01-02 23:00:00", known = "2020-01-01 20:00:00", fills = 1L, reason = ""
    ), ended_before_open = list(from = "2020-01-02 12:00:00", to = "2020-01-02 14:29:00",
      known = "2020-01-01 20:00:00", fills = 1L, reason = ""), later_known = list(from = "2020-01-02 12:00:00",
      to = "2020-01-02 23:00:00", known = "2020-01-02 15:00:00", fills = 1L, reason = ""))
  cases$lifetime <- list(from = "2020-01-02 12:00:00", to = NA_character_,
    known = "2020-01-01 20:00:00", fills = 0L, reason = "lifetime_inactive")
  for (name in names(cases)) {
    case <- cases[[name]]
    lifetime <- NULL
    status <- NULL
    if (name == "lifetime") {
      lifetime <- ledgr_facts_lifetime(data.frame(instrument_id = "AAA",
        effective_from = as.POSIXct(case$from, tz = "UTC"),
        knowledge_time = as.POSIXct(case$known, tz = "UTC"), assertion = "known_inactive"))
    } else {
      status <- ledgr_facts_trading_status(data.frame(instrument_id = c("AAA", "AAA"),
      effective_from = as.POSIXct(c("2020-01-01 00:00:00", case$from), tz = "UTC"),
      effective_to = as.POSIXct(c(NA_character_, case$to), tz = "UTC"),
      knowledge_time = as.POSIXct(c("2019-12-31 00:00:00", case$known), tz = "UTC"), status = c("active", "halted"),
      source = c("baseline", "exchange"), precedence = c(1L, 2L), stringsAsFactors = FALSE))
    }
    dates <- as.Date("2020-01-01") + 0:2
    bars <- data.frame(ts_utc = as.POSIXct(paste(dates, "21:00:00"), tz = "UTC"), instrument_id = "AAA",
      open = c(100, 111, 120), high = c(101, 112, 121), low = c(99, 110, 119), close = c(100, 111, 120),
      volume = 1000, stringsAsFactors = FALSE)
    snapshot <- availability_economics_snapshot("AAA", days = 3L, bars = bars, status = status, lifetime = lifetime,
      session_open = "14:30:00", session_close = "21:00:00")
    strategy <- function(ctx, params) {
      if (identical(ctx$ts_utc, "2020-01-01T21:00:00Z")) c(AAA = 1) else ctx$hold()
    }
    bt <- ledgr_run(ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy,
        valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero()),
      run_id = paste0("opening-cutoff-", name))
    stored <- availability_economics_tables(bt)
    fill_rows <- stored$events[stored$events$event_type == "FILL", , drop = FALSE]
    execution <- stored$diagnostics[
      stored$diagnostics$stage == "execution" & stored$diagnostics$instrument_id == "AAA", , drop = FALSE
    ][1L, ]
    testthat::expect_equal(nrow(fill_rows), case$fills, info = name)
    testthat::expect_identical(execution$reason_code[[1L]], case$reason, info = name)
    testthat::expect_equal(as.POSIXct(execution$execution_ts_utc[[1L]], tz = "UTC"), opening, info = name)
    if (case$fills == 1L) {
      testthat::expect_equal(fill_rows$price[[1L]], 111, info = name)
      testthat::expect_equal(as.POSIXct(fill_rows$ts_utc[[1L]], tz = "UTC"), opening, info = name)
    }
    if (name == "known_at_open") {
      sweep <- ledgr_sweep(ledgr_experiment(snapshot, function(ctx, params) {
        if (identical(ctx$ts_utc, "2020-01-01T21:00:00Z")) c(AAA = params$qty) else ctx$flat()
      }, opening = ledgr_opening(cash = 100000), valuation_policy = ledgr_valuation_stale(1, exhausted = "refuse"),
        cost_model = ledgr_cost_zero()), ledgr_grid_named(one = list(strategy = list(qty = 1))), seed = 99L)
      testthat::expect_identical(sweep$status, "DONE")
      testthat::expect_identical(sweep$n_trades, 0L)
      testthat::expect_equal(sweep$final_equity, utils::tail(ledgr_results(bt, "equity")$equity, 1L))
    }
    close(bt)
    ledgr_snapshot_close(snapshot)
  }
  local({
  open_dates <- as.Date(c("2020-01-13", "2020-01-14", "2020-01-15"))
  sessions <- availability_window_fixture(dates = open_dates)
  bars <- data.frame(ts_utc = open_dates, instrument_id = "BBB", open = c(50, 51, 59), high = c(51, 52, 60),
    low = c(49, 50, 58), close = c(50, 51, 59), volume = 1000, stringsAsFactors = FALSE)
  membership <- ledgr_facts_membership_snapshots(data.frame(effective_from = as.POSIXct("2020-01-13", tz = "UTC"),
      knowledge_time = as.POSIXct("2020-01-01", tz = "UTC"), instrument_id = "BBB", source = "synthetic",
      stringsAsFactors = FALSE), universe_id = "demo", complete = TRUE)
  snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = "BBB"),
    facts = ledgr_facts(sessions, membership), price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    target <- ctx$hold()
    if (substr(ctx$ts_utc, 1, 10) == "2020-01-14") target[["BBB"]] <- 10
    if (substr(ctx$ts_utc, 1, 10) == "2020-01-15") target[["BBB"]] <- 11
    target
  }
  bt <- ledgr_run(ledgr_experiment(snapshot, strategy, universe = ledgr_universe_members("demo"),
      valuation_policy = ledgr_valuation_stale(2), cost_model = ledgr_cost_zero(),
      opening = ledgr_opening(cash = 10000)), run_id = "final-session-fill")
  on.exit(close(bt), add = TRUE)
  equity <- ledgr_results(bt, "equity")
  testthat::expect_equal(nrow(equity), 3L)
  testthat::expect_equal(max(equity$ts_utc), as.POSIXct("2020-01-15 21:00:00", tz = "UTC"))
  fills <- ledgr_results(bt, "fills")
  testthat::expect_equal(nrow(fills), 1L)
  testthat::expect_equal(fills$price[[1L]], 59)
  testthat::expect_equal(fills$ts_utc[[1L]], as.POSIXct("2020-01-15 14:30:00", tz = "UTC"))
  terminal <- ledgr_results(bt, "diagnostics")
  terminal <- terminal[terminal$stage == "execution" & terminal$reason_code == "final_pulse_no_execution", , drop = FALSE]
  testthat::expect_equal(nrow(terminal), 1L)
  testthat::expect_true(is.na(terminal$execution_ts_utc[[1L]])) })
})

testthat::test_that("availability target rules and post-risk closure fail closed", {
  ledgr_test_claim("LCL-1211", block = "LTB-1210", rule = "contract-availability-targets",
    kind = "negative", faults = c("cost_columns_short", "risk_short_check_skipped"))
  view <- list(member = c(MEMBER = TRUE, FORMER = FALSE, HALTED = TRUE),
    target_restricted = c(MEMBER = FALSE, FORMER = FALSE, HALTED = TRUE))
  current <- c(MEMBER = 0, FORMER = 10, HALTED = 4)
  good <- c(MEMBER = 2, FORMER = 5, HALTED = 0)
  testthat::expect_invisible(ledgr:::ledgr_availability_validate_strategy_targets(good, current, view))
  ledgr_test_expect_refusal("availability", "nonmember_increase",
    ledgr:::ledgr_availability_validate_strategy_targets(c(MEMBER = 2, FORMER = 11, HALTED = 0), current, view))
  ledgr_test_expect_refusal("availability", "restricted_target", ledgr:::ledgr_availability_validate_strategy_targets(
      c(MEMBER = 2, FORMER = 5, HALTED = 2), current, view))
  testthat::expect_invisible(ledgr:::ledgr_availability_validate_post_risk(c(A = 0, B = 3), c(A = -2, B = 5)))
  ledgr_test_expect_refusal("availability", "post_risk_increase",
    ledgr:::ledgr_availability_validate_post_risk(c(A = 3), c(A = 2)))
  testthat::expect_invisible(ledgr:::ledgr_availability_validate_short_exposure(c(A = -2, B = 1), c(A = -2, B = 0)))
  ledgr_test_expect_refusal("availability", "short_increase",
    ledgr:::ledgr_availability_validate_short_exposure(c(A = -3), c(A = -2)))
  ledgr_test_expect_refusal("availability", "short_from_flat",
    ledgr:::ledgr_availability_validate_short_exposure(c(A = -1e-9), c(A = 0)))
  testthat::expect_invisible(ledgr:::ledgr_availability_validate_short_exposure(c(AAA = -2), c(AAA = -2)))
  out <- availability_plan("AAA", -2, -1, 100, cash = 100)
  testthat::expect_length(out$fill$k, 1L)
  testthat::expect_equal(out$expected_final_cash, 0)
})

testthat::test_that("affordability credits accepted reductions before purchases", {
  ledgr_test_claim("LCL-1213", block = "LTB-1212", rule = "contract-availability-affordability",
    kind = "reference", faults = c("afford_axis_order", "afford_generators_last", "cost_columns_short",
      "reason_levels_swapped"))
  ids <- c("BUY_EXACT", "SELL", "BUY_EXTRA")
  out <- availability_plan(ids, c(0, 10, 0), c(10, 0, 1), c(10, 10, 10), cash = 0)
  testthat::expect_identical(ids[out$fill$pos], c("BUY_EXACT", "SELL"))
  testthat::expect_identical(ledgr:::.ledgr_plan_reason_levels[out$rejection$primary], "insufficient_cash")
  testthat::expect_equal(out$expected_final_cash, 0, tolerance = 1e-12)
  permuted <- availability_plan(rev(ids), c(0, 10, 0), c(1, 0, 10), c(10, 10, 10), cash = 0)
  testthat::expect_setequal(rev(ids)[permuted$fill$pos], c("BUY_EXACT", "SELL"))
  testthat::expect_equal(permuted$expected_final_cash, out$expected_final_cash, tolerance = 1e-12)
  boundary <- availability_plan("BUY_EXACT", 0, 1, 5e-9, cash = 0)
  testthat::expect_length(boundary$fill$k, 1L)
  testthat::expect_equal(boundary$expected_final_cash, -5e-9, tolerance = 1e-15)
  blocked <- availability_plan("BUY_EXACT", 0, 10, 10, cash = 0, blocked = "BUY_EXACT")
  testthat::expect_identical(
    ledgr:::ledgr_carrier_segment_text(blocked$rejection$reason_offset, blocked$rejection$reason_count,
      blocked$rejection$reason_code, ledgr:::.ledgr_plan_reason_levels)$reasons, "trading_halted|insufficient_cash")
  rejected <- availability_plan(c("SELL", "BUY"), c(10, 0), c(0, 10), c(100, 100), cash = 0, blocked = "SELL")
  testthat::expect_length(rejected$fill$k, 0L)
  testthat::expect_identical(ledgr:::.ledgr_plan_reason_levels[rejected$rejection$primary], c("trading_halted", "insufficient_cash"))
  testthat::expect_identical(rejected$expected_final_cash, 0)
})

# Runs short guards with and without explicit long-only risk.
# ledgr-test-profile: review
testthat::test_that("availability short guard runs after explicit long-only risk", {
  ledgr_test_claim("LCL-1215", block = "LTB-1214", rule = "contract-availability-targets",
    kind = "negative", faults = c("batch_fault", "fault_before_append", "risk_short_check_skipped",
      "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- availability_economics_snapshot(c("AAA", "BBB"), days = 3L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  short_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot,
    function(ctx, params) c(AAA = -1, BBB = 5), valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero())
  ledgr_test_expect_refusal("availability", "fold_short_before_fill",
    ledgr_run(short_exp, run_id = "active-short-rejected"))
  opened <- ledgr_test_open_duckdb(snapshot$db_path)
  failed_events <- DBI::dbGetQuery(opened$con, "SELECT * FROM ledger_events WHERE run_id = 'active-short-rejected'")
  ledgr_test_close_duckdb(opened$con, opened$drv)
  testthat::expect_equal(nrow(failed_events), 0L)
  long_only_exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot,
    function(ctx, params) stats::setNames(rep(-1, length(ctx$universe)), ctx$universe),
    valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero(),
    risk_chain = ledgr_risk_chain(ledgr_risk_long_only()))
  bt <- ledgr_run(long_only_exp, run_id = "active-short-clipped")
  on.exit(close(bt), add = TRUE)
  testthat::expect_identical(availability_economics_tables(bt)$run$status, "DONE")
})

# Runs a stale-mark max-weight experiment and inspects stored diagnostic prices.
# ledgr-test-profile: review
testthat::test_that("stale valuation marks feed max-weight without pricing execution", {
  ledgr_test_claim("LCL-1217", block = "LTB-1216", rule = "contract-availability-valuation",
    kind = "reference", faults = c("batch_fault", "drop_hold", "fault_before_append",
      "implicit_row_old_rule", "mark_metadata", "marks_from_close",
      "risk_not_applied", "stale_risk_rows_dropped", "targets_wrong_refusal"))
  dates <- as.Date("2020-01-01") + 0:3
  bars <- data.frame(ts_utc = as.POSIXct(paste(c(dates[[1L]], dates), "16:00:00"), tz = "UTC"),
    instrument_id = c("AAA", rep("CLOCK", 4L)), open = 100, high = 101, low = 99, close = 100, volume = 1000)
  snapshot <- availability_economics_snapshot(c("AAA", "CLOCK"), bars = bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(snapshot, function(ctx, params) {
      if (identical(ctx$ts_utc, "2020-01-02T16:00:00Z")) {
        c(AAA = 10, CLOCK = 0)
      } else {
        ctx$hold() } }, opening = ledgr_opening(cash = 1000, positions = c(AAA = 5), cost_basis = c(AAA = 100)),
    valuation_policy = ledgr_valuation_stale(3), cost_model = ledgr_cost_zero(),
    risk_chain = ledgr_risk_chain(ledgr_risk_max_weight(0.2)))
  bt <- ledgr_run(exp, run_id = "stale-risk-mark")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  testthat::expect_identical(stored$run$status, "DONE")
  stale <- stored$diagnostics[
    stored$diagnostics$instrument_id == "AAA" &
      !is.na(stored$diagnostics$mark_age) & stored$diagnostics$mark_age > 0, , drop = FALSE]
  testthat::expect_true(nrow(stale) > 0L)
  testthat::expect_true(all(stale$mark_source == "stale_close"))
  testthat::expect_true(all(is.na(stale$price[stale$stage == "execution"])))
  testthat::expect_true(any(stale$reason_code == "stale_mark_reduction"))
  testthat::expect_identical(ledgr_run_info(snapshot, bt$run_id)$risk_chain_hash, exp$risk_chain_hash)
})

# Builds incomplete, feed-outage and complete durable runs and checks their stored completion evidence.
# ledgr-test-profile: review
testthat::test_that("incomplete completion evidence matches persisted record", {
  ledgr_test_claim("LCL-1218", block = "LTB-0064", rule = "contract-result-completion-and-valuation",
    kind = "reference", faults = c("affected_contribution_dropped", "batch_fault", "cost_columns_short", "drop_hold",
      "fault_before_append", "fill_price_ulp", "marks_from_close", "stop_affected_unspecified",
      "targets_wrong_refusal", "worker_capacity_lowered"))
  path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(path), add = TRUE)
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  fixture <- availability_incomplete_experiment(path, calls)
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  first <- ledgr_run(fixture$experiment, run_id = "terminal-incomplete")
  on.exit(close(first), add = TRUE)
  first_info <- ledgr_run_info(fixture$snapshot, first$run_id)
  testthat::expect_identical(first_info$status, "INCOMPLETE")
  testthat::expect_true(first_info$completion_evidence_available)
  testthat::expect_identical(first_info$completion_status, "INCOMPLETE")
  testthat::expect_s3_class(first_info$requested_start_utc, "POSIXct")
  testthat::expect_s3_class(first_info$requested_end_utc, "POSIXct")
  testthat::expect_s3_class(first_info$achieved_start_utc, "POSIXct")
  testthat::expect_s3_class(first_info$achieved_end_utc, "POSIXct")
  testthat::expect_identical(first_info$stop_reason, "valuation_horizon_exhausted")
  testthat::expect_identical(first_info$last_fully_valued_ts_utc, first_info$achieved_end_utc)
  testthat::expect_s3_class(first_info$last_executed_ts_utc, "POSIXct")
  testthat::expect_false(first_info$complete_performance)
  testthat::expect_identical(first_info$affected_instrument_ids, "AAA")
  calls_before_inventory <- calls$n
  store_before_inventory <- availability_store_contents(path, first$run_id)
  completion <- ledgr_run_completion(first)
  persisted_completion <- store_before_inventory$run_completion
  testthat::expect_s3_class(completion, "ledgr_run_completion")
  testthat::expect_true(completion$completion_evidence_available)
  testthat::expect_identical(completion$completion_status, "INCOMPLETE")
  testthat::expect_identical(completion$stop_reason, "valuation_horizon_exhausted")
  testthat::expect_identical(completion$affected_exposure, as.numeric(persisted_completion$affected_exposure[[1L]]))
  testthat::expect_identical(completion$affected_exposure_ts_utc,
    as.POSIXct(persisted_completion$affected_exposure_ts_utc[[1L]], tz = "UTC"))
  testthat::expect_identical(completion$affected_exposure_basis,
    as.character(persisted_completion$affected_exposure_basis[[1L]]))
  testthat::expect_identical(completion$affected_instrument_ids, "AAA")
  inventory <- ledgr_run_list(fixture$snapshot)
  inventory_row <- inventory[inventory$run_id == first$run_id, , drop = FALSE]
  testthat::expect_identical(nrow(inventory_row), 1L)
  testthat::expect_true(inventory_row$completion_evidence_available[[1L]])
  testthat::expect_identical(inventory_row$completion_status[[1L]], "INCOMPLETE")
  for (field in c("requested_start_utc", "requested_end_utc", "achieved_start_utc",
    "achieved_end_utc", "stop_reason", "last_fully_valued_ts_utc", "last_executed_ts_utc", "complete_performance"
  )) {
    testthat::expect_identical(inventory_row[[field]][[1L]], first_info[[field]])
  }
  testthat::expect_identical(inventory_row$affected_instrument_ids[[1L]], "AAA")
  testthat::expect_identical(calls$n, calls_before_inventory)
  testthat::expect_identical(availability_store_contents(path, first$run_id), store_before_inventory)
  inventory_output <- utils::capture.output(print(inventory_row))
  testthat::expect_true(any(grepl("INCOMPLETE", inventory_output, fixed = TRUE)))
  testthat::expect_true(any(grepl("prefix only", inventory_output, fixed = TRUE)))
  testthat::expect_error(ledgr_run_compare(fixture$snapshot, run_ids = first$run_id),
    class = "ledgr_run_not_complete")
  default_comparison <- ledgr_run_compare(fixture$snapshot)
  testthat::expect_false(first$run_id %in% default_comparison$run_id)
  testthat::expect_true(first$run_id %in% inventory$run_id)
  summary_output <- utils::capture.output(summary(first))
  for (label in c("Completion Evidence", "Status:           INCOMPLETE", "Requested Window", "Achieved Window",
    "Stop Reason", "Last Fully Valued", "Last Executed", "Performance:       incomplete", "Affected IDs:      AAA"
  )) {
    testthat::expect_true(any(grepl(label, summary_output, fixed = TRUE)))
  }
  expected_prefix_heading <- sprintf("Achieved-Prefix Metrics (%s to %s):",
    ledgr:::ledgr_completion_time_label(first_info$achieved_start_utc),
    ledgr:::ledgr_completion_time_label(first_info$achieved_end_utc))
  testthat::expect_true(any(grepl(expected_prefix_heading, summary_output, fixed = TRUE)))
  for (line in c("Total Return (prefix):", "Max Drawdown (prefix):",
    "Annualized Return:        withheld (achieved window is shorter than requested)",
    "Volatility (annual): withheld (achieved window is shorter than requested)",
    "Sharpe Ratio:        withheld (achieved window is shorter than requested)"
  )) {
    testthat::expect_true(any(grepl(line, summary_output, fixed = TRUE)))
  }
  testthat::expect_false(any(grepl("Annualized Return:   -", summary_output, fixed = TRUE)))
  testthat::expect_false(any(grepl("Volatility (annual): 9", summary_output, fixed = TRUE)))
  info_output <- utils::capture.output(print(first_info))
  testthat::expect_true(any(grepl("Completion Evidence", info_output, fixed = TRUE)))
  testthat::expect_false(any(grepl("Diagnostics: NA", info_output, fixed = TRUE)))
  completion_line <- grep("Completion Evidence:", info_output, fixed = TRUE)[[1L]]
  snapshot_line <- grep("Snapshot:", info_output, fixed = TRUE)[[1L]]
  testthat::expect_lt(completion_line, snapshot_line)
  for (label in c("Run ID:", "Label:", "Status:", "Archived:", "Tags:", "Snapshot:",
    "Snapshot Hash:", "Feature Set Hash:", "Risk Chain Hash:",
    "Config Hash:", "Strategy Hash:", "Params Hash:", "Reproducibility:",
    "Fill Timing:", "Timing Version:", "Elapsed Sec:"
  )) {
    testthat::expect_true(any(grepl(label, info_output, fixed = TRUE)))
  }
  testthat::expect_false(any(grepl("Execution Mode:", info_output, fixed = TRUE)))
  calls_after_first <- calls$n
  before <- availability_store_contents(path, first$run_id)
  close(first)
  second <- ledgr_run(fixture$experiment, run_id = "terminal-incomplete")
  on.exit(close(second), add = TRUE)
  after <- availability_store_contents(path, second$run_id)
  testthat::expect_identical(calls$n, calls_after_first)
  testthat::expect_identical(after, before)
  close(second)
  reopened <- ledgr_run_open(fixture$snapshot, "terminal-incomplete")
  on.exit(close(reopened), add = TRUE)
  testthat::expect_s3_class(reopened, "ledgr_backtest")
  testthat::expect_identical(ledgr_results(reopened, "equity"), ledgr_results(first, "equity"))
  reopened_info <- ledgr_run_info(fixture$snapshot, reopened$run_id)
  completion_fields <- c("completion_evidence_available", "completion_status",
    "requested_start_utc", "requested_end_utc", "achieved_start_utc", "achieved_end_utc", "stop_reason",
    "last_fully_valued_ts_utc", "last_executed_ts_utc", "complete_performance", "affected_instrument_ids")
  testthat::expect_identical(reopened_info[completion_fields], first_info[completion_fields])
  reopened_inventory <- ledgr_run_list(fixture$snapshot)
  reopened_row <- reopened_inventory[reopened_inventory$run_id == first$run_id, , drop = FALSE]
  testthat::expect_identical(reopened_row$affected_instrument_ids[[1L]], "AAA")
  testthat::expect_identical(reopened_row$achieved_end_utc[[1L]], first_info$achieved_end_utc)
  testthat::expect_identical(calls$n, calls_after_first)
  local({
  dates <- as.POSIXct(paste(as.Date("2020-01-01") + 0:3, "16:00:00"), tz = "UTC")
  bars <- data.frame(ts_utc = dates[c(1L, 4L)], instrument_id = "AAA", open = 100, high = 101, low = 99, close = 100,
    volume = 1000)
  snapshot <- availability_economics_snapshot("AAA", days = 4L, bars = bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr_opening(cash = 1000, positions = c(AAA = 2), cost_basis = c(AAA = 100)),
    valuation_policy = ledgr_valuation_stale(1, exhausted = "refuse"), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(exp, run_id = "whole-feed-outage")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  testthat::expect_identical(stored$run$status, "INCOMPLETE")
  testthat::expect_identical(stored$completion$stop_reason, "valuation_horizon_exhausted")
  testthat::expect_identical(as.POSIXct(stored$completion$achieved_end_utc, tz = "UTC"), dates[[2L]])
  })
  local({
  dates <- as.Date("2020-01-01") + 0:2
  sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open", session_open = "09:30:00",
      session_close = "16:00:00", knowledge_time = as.POSIXct(dates, tz = "UTC") - 1, stringsAsFactors = FALSE),
    venue_id = "XNYS")
  bars <- expand.grid(date_idx = seq_along(dates), instrument_id = c("AAA", "BBB"), KEEP.OUT.ATTRS = FALSE,
    stringsAsFactors = FALSE)
  bars <- bars[!(bars$instrument_id == "AAA" & bars$date_idx == 3L), ]
  close <- 100 + bars$date_idx + ifelse(bars$instrument_id == "BBB", 20, 0)
  bars <- data.frame(ts_utc = as.POSIXct(paste(dates[bars$date_idx], "16:00:00"), tz = "UTC"),
    instrument_id = bars$instrument_id, open = close, high = close + 1, low = close - 1, close = close, volume = 1000,
    stringsAsFactors = FALSE)
  snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = c("AAA", "BBB")),
    facts = ledgr_facts(sessions), price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    target <- ctx$hold()
    target[c("AAA", "BBB")] <- 1
    target
  }
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy,
    universe = c("AAA", "BBB"), valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"),
    cost_model = ledgr_cost_zero())
  bt <- ledgr_run(experiment, run_id = "affected-id-source")
  on.exit(close(bt), add = TRUE)
  diagnostics <- ledgr_results(bt, "diagnostics")
  testthat::expect_true(any(diagnostics$outcome == "filled" & diagnostics$instrument_id == "BBB"))
  testthat::expect_identical(unique(diagnostics$instrument_id[diagnostics$outcome == "stopped"]), "AAA")
  testthat::expect_identical(ledgr_run_info(snapshot, bt$run_id)$affected_instrument_ids, "AAA")
  inventory <- ledgr_run_list(snapshot)
  testthat::expect_identical(inventory$affected_instrument_ids[[match(bt$run_id, inventory$run_id)]], "AAA")
  })
  local({
  dates <- as.Date("2020-01-01") + 0:4
  bars <- data.frame(
    ts_utc = as.POSIXct(paste(c(dates[1:2], dates), "16:00:00"), tz = "UTC"),
    instrument_id = c(rep("AAA", 2L), rep("CLOCK", 5L)),
    open = 100,
    high = 101,
    low = 99,
    close = 100,
    volume = 1000
  )
  snapshot <- availability_economics_snapshot(c("AAA", "CLOCK"), days = 5L, bars = bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(
    snapshot,
    function(ctx, params) {
      if (identical(ctx$ts_utc, "2020-01-01T16:00:00Z")) c(AAA = 2, CLOCK = 0) else ctx$hold()
    },
    opening = ledgr_opening(cash = 1000),
    valuation_policy = ledgr_valuation_stale(1, exhausted = "refuse"),
    cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, run_id = "valuation-exhaustion")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  testthat::expect_identical(stored$run$status, "INCOMPLETE")
  testthat::expect_identical(stored$completion$stop_reason, "valuation_horizon_exhausted")
  testthat::expect_false(stored$completion$complete_performance)
  testthat::expect_equal(stored$completion$affected_exposure, 200)
  testthat::expect_identical(stored$completion$affected_exposure_basis, "last_accepted_close_gross")
  testthat::expect_equal(nrow(ledgr_results(bt, "equity")), 3L)
  testthat::expect_identical(
    as.POSIXct(stored$completion$last_fully_valued_ts_utc, tz = "UTC"),
    as.POSIXct("2020-01-03 16:00:00", tz = "UTC")
  )
  testthat::expect_identical(
    as.POSIXct(stored$completion$last_executed_ts_utc, tz = "UTC"),
    as.POSIXct("2020-01-02 09:30:00", tz = "UTC")
  )
  testthat::expect_true(any(stored$events$event_type == "FILL"))
  stop_row <- stored$diagnostics[stored$diagnostics$outcome == "stopped", , drop = FALSE]
  testthat::expect_identical(stop_row$reason_code, "valuation_horizon_exhausted")
  testthat::expect_equal(stop_row$quantity, 2)
  testthat::expect_equal(stop_row$price, 100)
  })
  local({
  snapshot <- ledgr_snapshot_from_df(utils::head(ledgr_demo_bars, 4L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000),
    snapshot,
    function(ctx, params) ctx$flat(),
    cost_model = ledgr_cost_zero()
  )
  bt <- ledgr_run(exp, run_id = "dense-availability")
  on.exit(close(bt), add = TRUE)

  completion <- ledgr_run_completion(bt)
  testthat::expect_s3_class(completion, "ledgr_run_completion")
  testthat::expect_true(completion$completion_evidence_available)
  testthat::expect_true(completion$complete_performance)
  testthat::expect_identical(completion$affected_exposure, NA_real_)
  testthat::expect_s3_class(completion$affected_exposure_ts_utc, "POSIXct")
  testthat::expect_true(is.na(completion$affected_exposure_ts_utc))
  testthat::expect_identical(completion$affected_exposure_basis, NA_character_)

  testthat::expect_identical(completion$completion_status, "DONE")
  })
})

# Runs a snapshot with missing current marks and compares stop diagnostics.
# ledgr-test-profile: review
testthat::test_that("current-mark-only valuation stops on the first missing session", {
  ledgr_test_claim("LCL-1220", block = "LTB-1219", rule = "contract-availability-valuation",
    kind = "reference", faults = c("batch_fault", "drop_hold", "fault_before_append",
      "targets_wrong_refusal"))
  dates <- as.POSIXct(paste(as.Date("2020-01-01") + 0:2, "16:00:00"), tz = "UTC")
  bars <- data.frame(ts_utc = dates[c(1L, 3L)], instrument_id = "AAA", open = 100, high = 101, low = 99, close = 100,
    volume = 1000)
  snapshot <- availability_economics_snapshot("AAA", days = 3L, bars = bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr_opening(cash = 1000, positions = c(AAA = 1), cost_basis = c(AAA = 100)),
    valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(exp, run_id = "current-mark-only")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  testthat::expect_identical(stored$run$status, "INCOMPLETE")
  testthat::expect_identical(stored$completion$stop_reason, "valuation_horizon_exhausted")
  stop_row <- stored$diagnostics[stored$diagnostics$outcome == "stopped", , drop = FALSE]
  testthat::expect_identical(stop_row$mark_age, 1L)
})

# Runs an unlabeled inactive holding beyond its permitted mark age.
# ledgr-test-profile: review
testthat::test_that("an unlabeled known-inactive holding stops before it can freeze", {
  ledgr_test_claim("LCL-1222", block = "LTB-1221", rule = "contract-availability-valuation",
    kind = "reference", faults = c("batch_fault", "drop_hold", "fault_before_append",
      "targets_wrong_refusal"))
  dates <- as.POSIXct(paste(as.Date("2020-01-01") + 0:3, "16:00:00"), tz = "UTC")
  lifetime <- ledgr_facts_lifetime(data.frame(instrument_id = "AAA", effective_from = dates[[2L]],
    knowledge_time = dates[[2L]] - 1, assertion = "known_inactive"))
  bars <- data.frame(ts_utc = dates[c(1L, 4L)], instrument_id = "AAA", open = 100, high = 101, low = 99, close = 100,
    volume = 1000)
  snapshot <- availability_economics_snapshot("AAA", days = 4L, bars = bars, lifetime = lifetime)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr_opening(cash = 1000, positions = c(AAA = 1), cost_basis = c(AAA = 100)),
    valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(exp, run_id = "inactive-mark-aging")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  stop_row <- stored$diagnostics[stored$diagnostics$outcome == "stopped", , drop = FALSE]
  testthat::expect_identical(stored$run$status, "INCOMPLETE")
  testthat::expect_identical(stored$completion$stop_reason, "terminal_settlement_unsupported")
  testthat::expect_identical(stop_row$mark_age, 1L)
  testthat::expect_false(any(stored$diagnostics$outcome == "frozen"))
  testthat::expect_identical(stop_row$reasons, "terminal_settlement_unsupported|terminal_label_missing")
})

# Runs an eventful fold across capture growth and reopens its ledger.
# ledgr-test-profile: review
testthat::test_that("prepared valuation and linear event growth coexist in one eventful fold", {
  ledgr_test_claim("LCL-1224", block = "LTB-1223", rule = "contract-availability-provider-and-timing",
    kind = "reference", faults = c("batch_fault", "cost_columns_short", "decision_on_run_axis",
      "decision_order_run_axis", "fault_before_append", "marks_from_close",
      "outside_context_actionable", "resolved_fees_ignored", "targets_wrong_refusal",
      "worker_capacity_lowered"))
  dates <- as.Date("2020-01-01") + 0:3
  closes <- as.POSIXct(paste(dates, "16:00:00"), tz = "UTC")
  membership_input <- data.frame(effective_from = as.POSIXct(paste(dates[1:2], "00:00:00"), tz = "UTC"),
    knowledge_time = as.POSIXct(paste(dates[1:2] - 1, "23:00:00"), tz = "UTC"), source = "combined_case",
    stringsAsFactors = FALSE)
  membership_input$members <- list(c("AAA", "BBB"), "BBB")
  membership <- ledgr_facts_membership_snapshots(membership_input, "combined", complete = TRUE)
  lifetime <- ledgr_facts_lifetime(data.frame(instrument_id = "BBB", effective_from = closes[[4L]],
    knowledge_time = closes[[4L]] - 1, assertion = "known_inactive", terminal_event = "delisted",
    source = "combined_case"))
  grid <- expand.grid(instrument_id = c("AAA", "BBB"), day = seq_along(dates), KEEP.OUT.ATTRS = FALSE,
    stringsAsFactors = FALSE)
  grid <- grid[!(grid$instrument_id == "AAA" & grid$day == 3L), , drop = FALSE]
  bars <- data.frame(ts_utc = closes[grid$day], instrument_id = grid$instrument_id, open = 100 + grid$day,
    high = 101 + grid$day, low = 99 + grid$day, close = 100 + grid$day, volume = 1000)
  snapshot <- availability_economics_snapshot(c("AAA", "BBB"), days = 4L, bars = bars, membership = membership,
    lifetime = lifetime)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    target <- ctx$hold()
    if (identical(ctx$ts_utc, "2020-01-01T16:00:00Z")) {
      target[c("AAA", "BBB")] <- c(2, 1)
    } else if (identical(ctx$ts_utc, "2020-01-02T16:00:00Z")) {
      target[["BBB"]] <- 0
    } else if (identical(ctx$ts_utc, "2020-01-03T16:00:00Z")) {
      target[c("AAA", "BBB")] <- c(0, 1)
    }
    target
  }
  experiment <- ledgr_experiment(snapshot, strategy, universe = ledgr_universe_members("combined"),
    valuation_policy = ledgr_valuation_stale(1L),
    corporate_action_policy = ledgr_corporate_actions(held_terminal_position = "refuse"),
    cost_model = ledgr_cost_fixed_fee(0.5), opening = ledgr_opening(cash = 1000))
  growths <- 0L
  rec <- ledgr_test_fold_probe(
    replace = list(list(id = "fcap", where = "<envelope>", old = quote(fcap <- 1024L), new = quote(fcap <- 2L))),
    wrap = list(grow = list(exit = function(ev, value) {
      if ("evseq" %in% names(value)) growths <<- growths + 1L
      value })))
  bt <- ledgr_run(experiment, run_id = "combined-linear-corrections")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  testthat::expect_identical(stored$run$status, "INCOMPLETE")
  testthat::expect_identical(stored$completion$stop_reason, "terminal_settlement_unsupported")
  testthat::expect_gte(growths, 2L)
  ledgr_test_probe_check(rec, fired = c("fcap", "grow"), counts = c(fcap = 1L))
  fills <- stored$events[stored$events$event_type == "FILL", , drop = FALSE]
  testthat::expect_equal(nrow(fills), 5L)
  testthat::expect_true(all(fills$fee == 0.5))
  testthat::expect_true(any(stored$diagnostics$instrument_id == "AAA" &
      stored$diagnostics$mark_source == "stale_close" &
      stored$diagnostics$mark_age == 1L))
  testthat::expect_true(any(stored$diagnostics$instrument_id == "AAA" &
      stored$diagnostics$stage == "decision" &
      stored$diagnostics$quantity != 0))
  testthat::expect_true(any(stored$diagnostics$reason_code == "membership_changed_before_execution"))
  testthat::expect_identical(stored$diagnostics$reason_code[stored$diagnostics$outcome == "stopped"],
    "terminal_settlement_unsupported")
  membership_fill <- stored$diagnostics$stage == "execution" &
    stored$diagnostics$reason_code == "membership_changed_before_execution"
  testthat::expect_true(all(stored$diagnostics$outcome[membership_fill] == "filled"))
  testthat::expect_false(any(stored$events$ts_utc >= as.POSIXct("2020-01-04 16:00:00", tz = "UTC")))
  reopened <- ledgr_run_open(snapshot, "combined-linear-corrections")
  on.exit(close(reopened), add = TRUE)
  testthat::expect_identical(as.data.frame(ledgr_results(reopened, "ledger")),
    as.data.frame(ledgr_results(bt, "ledger")))
})

testthat::test_that("affected exposure is gross and missing references fail closed", {
  ledgr_test_claim("LCL-1226", block = "LTB-1225", rule = "contract-availability-valuation",
    kind = "reference")
  valuation <- list(reference = c(LONG = 100, SHORT = 40, MISSING = NA_real_),
    source_ts = stats::setNames(as.POSIXct(rep("2020-01-01", 3L), tz = "UTC"), c("LONG", "SHORT", "MISSING")),
    age = c(LONG = 0L, SHORT = 2L, MISSING = NA_integer_),
    permissible = c(LONG = TRUE, SHORT = FALSE, MISSING = FALSE))
  gross <- ledgr:::ledgr_availability_affected_exposure(c("LONG", "SHORT", "LONG"), c(LONG = 10, SHORT = -5),
    valuation)
  testthat::expect_equal(gross$value, 1200)
  testthat::expect_equal(length(gross$details), 2L)
  testthat::expect_false(gross$details[[2L]]$mark_permissible)
  testthat::expect_true(is.na(ledgr:::ledgr_availability_affected_exposure(c("LONG", "MISSING"),
    c(LONG = 10, MISSING = 1), valuation
  )$value))
  testthat::expect_equal(ledgr:::ledgr_availability_affected_exposure(character(), c(LONG = 10), valuation
  )$value, 0)
  testthat::expect_true(is.na(ledgr:::ledgr_availability_affected_exposure(NULL, c(LONG = 10), valuation
  )$value))
})

# Runs a blocked-exit strategy through renewed execution eligibility.
# ledgr-test-profile: review
testthat::test_that("a blocked exit executes only after a new zero target", {
  ledgr_test_claim("LCL-1228", block = "LTB-1227", rule = "contract-availability-provider-and-timing",
    kind = "reference", faults = c("batch_fault", "cost_columns_short", "execution_view_fixed",
      "fault_before_append", "reason_levels_swapped", "targets_wrong_refusal"))
  dates <- as.POSIXct(paste(as.Date("2020-01-01") + 0:3, "16:00:00"), tz = "UTC")
  openings <- as.POSIXct(paste(as.Date(dates), "09:30:00"), tz = "UTC")
  status <- ledgr_facts_trading_status(data.frame(instrument_id = rep("AAA", 3L), effective_from = openings[1:3],
    effective_to = c(openings[[2L]], openings[[3L]], as.POSIXct(NA, tz = "UTC")), knowledge_time = openings[1:3] - 1,
    status = c("active", "halted", "active"), source = "exchange", precedence = 1L))
  snapshot <- availability_economics_snapshot("AAA", days = 4L, status = status)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr_opening(cash = 1, positions = c(AAA = 2), cost_basis = c(AAA = 100)),
    valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(exp, run_id = "blocked-exit-retry")
  on.exit(close(bt), add = TRUE)
  stored <- availability_economics_tables(bt)
  execution <- stored$diagnostics[stored$diagnostics$stage == "execution", , drop = FALSE]
  testthat::expect_identical(execution$outcome, c("no_fill", "filled"))
  testthat::expect_identical(execution$reason_code, c("trading_halted", ""))
  fill <- stored$events[stored$events$event_type == "FILL", , drop = FALSE]
  testthat::expect_equal(nrow(fill), 1L)
  testthat::expect_equal(fill$qty, 2)
  testthat::expect_identical(fill$ts_utc, openings[[3L]])
  local({
  dates <- as.POSIXct(paste(as.Date("2020-01-01") + 0:2, "16:00:00"), tz = "UTC")
  openings <- as.POSIXct(paste(as.Date(dates), "09:30:00"), tz = "UTC")
  status <- ledgr_facts_trading_status(data.frame(instrument_id = c("AAA", "AAA"), effective_from = openings[1:2],
    effective_to = c(openings[[2L]], as.POSIXct(NA, tz = "UTC")), knowledge_time = openings[1:2] - 1,
    status = c("active", "halted"), source = "exchange", precedence = 1L))
  bars <- data.frame(ts_utc = dates[c(1L, 3L)], instrument_id = "AAA", open = 100, high = 101, low = 99, close = 100,
    volume = 1000)
  snapshot <- availability_economics_snapshot("AAA", days = 3L, bars = bars, status = status)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, function(ctx, params) {
      if (identical(ctx$ts_utc, "2020-01-01T16:00:00Z")) c(AAA = 1) else ctx$hold() },
    valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(exp, run_id = "ordered-execution-reasons")
  on.exit(close(bt), add = TRUE)
  diagnostics <- availability_economics_tables(bt)$diagnostics
  row <- diagnostics[
    diagnostics$stage == "execution" & diagnostics$instrument_id == "AAA", , drop = FALSE]
  testthat::expect_identical(row$reason_code[[1L]], "trading_halted")
  testthat::expect_identical(row$reasons[[1L]], "trading_halted|execution_bar_missing") })
})

# Interrupts and restarts a durable run to compare replaced decision traces.
# ledgr-test-profile: review
testthat::test_that("decision traces replace a failed attempt on fresh restart", {
  ledgr_test_claim("LCL-1230", block = "LTB-1229", rule = "contract-persistence-fold-evidence",
    kind = "negative", faults = c("batch_fault", "drop_hold", "fault_before_append",
      "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- availability_economics_snapshot("AAA", days = 3L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  prior_interrupt <- getOption("ledgr.test.availability.interrupt", FALSE)
  on.exit(options(ledgr.test.availability.interrupt = prior_interrupt), add = TRUE)
  strategy <- function(ctx, params) {
    if (isTRUE(getOption("ledgr.test.availability.interrupt", FALSE)) &&
        identical(ctx$ts_utc, "2020-01-02T16:00:00Z")) {
          rlang::interrupt()
        }
    ctx$flat()
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy,
    valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero())
  options(ledgr.test.availability.interrupt = TRUE)
  got <- tryCatch(ledgr_run(exp, run_id = "availability-interrupted"), interrupt = function(e) "interrupted")
  testthat::expect_identical(got, "interrupted")
  first_stored <- availability_economics_tables(list(db_path = snapshot$db_path, run_id = "availability-interrupted"
  ))
  first_diagnostics <- first_stored$diagnostics
  testthat::expect_identical(first_stored$run$status, "FAILED")
  testthat::expect_equal(nrow(first_stored$completion), 0L)
  testthat::expect_identical(nrow(first_diagnostics), 0L)
  testthat::expect_equal(nrow(first_stored$equity), 0L)
  options(ledgr.test.availability.interrupt = FALSE)
  restarted <- ledgr_run(exp, run_id = "availability-interrupted")
  on.exit(close(restarted), add = TRUE)
  restarted_stored <- availability_economics_tables(restarted)
  testthat::expect_identical(restarted_stored$run$status, "DONE")
  testthat::expect_equal(nrow(restarted_stored$completion), 1L)
  testthat::expect_equal(nrow(restarted_stored$equity), 3L)
  testthat::expect_identical(as.numeric(as.POSIXct(restarted_stored$equity$ts_utc, tz = "UTC")),
    as.numeric(as.POSIXct(paste(as.Date("2020-01-01") + 0:2, "16:00:00"), tz = "UTC")))
  testthat::expect_false(any(restarted_stored$diagnostics$reason_code == "fold_exception"))
  testthat::expect_identical(restarted_stored$diagnostics$diagnostic_seq, seq_len(nrow(restarted_stored$diagnostics))
  )
  reopened <- ledgr_run_open(snapshot, "availability-interrupted")
  on.exit(close(reopened), add = TRUE)
  testthat::expect_equal(nrow(ledgr_compute_equity_curve(reopened)), 3L)
})

# Injects a fold failure and reads the rolled-back store and retained diagnostics.
# ledgr-test-profile: review
testthat::test_that("unexpected fold errors roll back economics and retain error diagnostics", {
  ledgr_test_claim("LCL-1232", block = "LTB-1231", rule = "contract-persistence-fold-evidence",
    kind = "negative", faults = c("cost_columns_short", "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- availability_economics_snapshot("AAA", days = 3L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, function(ctx, params) {
      if (identical(ctx$ts_utc, "2020-01-02T16:00:00Z")) stop("injected fold failure")
      c(AAA = 1) }, valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero())
  testthat::expect_error(ledgr_run(exp, run_id = "unexpected-fold-error"), "injected fold failure")
  opened <- ledgr_test_open_duckdb(snapshot$db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  run <- DBI::dbGetQuery(opened$con, "SELECT status FROM runs WHERE run_id = 'unexpected-fold-error'")
  events <- DBI::dbGetQuery(opened$con, "SELECT * FROM ledger_events WHERE run_id = 'unexpected-fold-error'")
  diagnostics <- DBI::dbGetQuery(opened$con, "SELECT * FROM run_diagnostics WHERE run_id = 'unexpected-fold-error'")
  completion <- DBI::dbGetQuery(opened$con, "SELECT * FROM run_completion WHERE run_id = 'unexpected-fold-error'")
  testthat::expect_identical(run$status, "FAILED")
  testthat::expect_equal(nrow(events), 0L)
  testthat::expect_equal(nrow(completion), 0L)
  testthat::expect_equal(nrow(diagnostics), 1L)
  testthat::expect_identical(diagnostics$stage, "strategy")
  testthat::expect_identical(diagnostics$outcome, "error")
  testthat::expect_identical(diagnostics$reason_code, "fold_exception")
})

# Injects strategy and state failures in separate durable runs.
# ledgr-test-profile: review
testthat::test_that("availability exception stages retain baseline labels", {
  ledgr_test_claim("LCL-0280", block = "LTB-0282", rule = "contract-persistence-fold-evidence",
    kind = "reference", faults = c("sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- availability_economics_snapshot("AAA", days = 3L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  hold_experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot,
    function(ctx, params) ctx$hold(), valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero())
  original_build <- ledgr:::ledgr_pulse_context_build
  in_p2 <- FALSE
  fold_builds <- 0L
  rec <- ledgr_test_fold_probe(wrap = list(p2_decide = list(enter = function(ev) in_p2 <<- TRUE,
    exit = function(ev, value) {
      in_p2 <<- FALSE
      value })))
  testthat::expect_error(testthat::with_mocked_bindings(ledgr_run(hold_experiment, run_id = "p2-context-stage"),
      ledgr_pulse_context_build = function(...) {
        if (in_p2) {
          fold_builds <<- fold_builds + 1L
          rlang::abort("injected context failure", class = "ledgr_test_context_failure")
        }
        original_build(...) }, .package = "ledgr"), class = "ledgr_test_context_failure")
  ledgr_test_probe_check(rec, fired = "p2_decide", counts = c(p2_decide = 1L))
  testthat::expect_identical(fold_builds, length(ledgr_test_probe_events(rec, "p2_decide", "enter")))
  p2_errors <- ledgr_test_probe_events(rec, "p2_decide", "error")
  testthat::expect_length(p2_errors, 1L)
  testthat::expect_true("ledgr_test_context_failure" %in% p2_errors[[1L]]$error$class)
  state_experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, function(ctx, params) {
      list(targets = ctx$hold(), state_update = list(step = 1L)) }, valuation_policy = ledgr_valuation_stale(1),
    cost_model = ledgr_cost_zero(), portfolio_state = list(step = 0L))
  original_apply <- ledgr:::ledgr_strategy_state_apply_values
  testthat::expect_error(testthat::with_mocked_bindings(ledgr_run(state_experiment, run_id = "p5-state-stage"),
      ledgr_strategy_state_apply_values = function(previous, update, ...) {
        if (identical(update$step, 1L)) {
          rlang::abort("injected state failure", class = "ledgr_test_state_failure")
        }
        original_apply(previous, update, ...) }, .package = "ledgr"), class = "ledgr_test_state_failure")
  opened <- ledgr_test_open_duckdb(snapshot$db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  stages <- DBI::dbGetQuery(opened$con, paste0("SELECT run_id, stage FROM run_diagnostics ",
      "WHERE run_id IN ('p2-context-stage', 'p5-state-stage') ", "ORDER BY run_id"))
  testthat::expect_identical(stages, data.frame(run_id = c("p2-context-stage", "p5-state-stage"),
      stage = c("valuation", "accounting"), stringsAsFactors = FALSE))
})

# Runs eight cached execution, interruption and rollback scenarios against frozen tables.
# ledgr-test-profile: review
testthat::test_that("direct persisted rows match the recorded baseline", {
  ledgr_test_claim("LCL-1234", block = "LTB-1233", rule = "contract-persistence-fold-evidence",
    kind = "reference", faults = c("batch_fault", "fault_before_append", "live_positions",
      "sizing_skip_recorded", "targets_wrong_refusal", "write_in_loop",
      "zv_valued_prefix_reported"))
  local({
  results <- availability_retained_scenarios()
  direct <- results[["direct"]]$final
  direct_large <- results[["direct_chunk4096"]]$final
  testthat::expect_identical(availability_frozen_strip_run_id(direct$diagnostics),
    availability_frozen_strip_run_id(direct_large$diagnostics))
  summaries <- do.call(rbind, lapply(names(results), function(scenario) {
      chunk_rows <- availability_scenarios[[scenario]]$chunk_rows %||%
        7L
      availability_frozen_case_summary(results[[scenario]], scenario, "production", chunk_rows) }))
  rownames(summaries) <- NULL
  sizing_counts <- vapply(results, function(x) {
    sum(x$final$diagnostics$stage == "sizing")
  }, integer(1L))
  testthat::expect_true(all(sizing_counts %in% 0:1))
  testthat::expect_identical(unname(sizing_counts[["direct"]]), 1L)
  # Sizing contributes at most one extra notice per scenario, checked above.
  summaries$diagnostics <- summaries$diagnostics - unname(sizing_counts[match(summaries$scenario, names(results))])
  summaries <- summaries[order(summaries$scenario, summaries$arm), ]
  rownames(summaries) <- NULL
  expected <- utils::read.csv(testthat::test_path("fixtures", "availability-v0-2-0-1", "scenario-summary.csv"),
    stringsAsFactors = FALSE, check.names = FALSE)
  expected <- expected[expected$arm == "block", , drop = FALSE]
  # The recorded block arm and current production arm exercise the same scenarios.
  expected$arm <- "production"
  rownames(expected) <- NULL
  availability_frozen_expect_frozen(summaries, expected)
  perturbed <- expected
  perturbed$diagnostics[[1L]] <- perturbed$diagnostics[[1L]] + 1L
  testthat::expect_error(availability_frozen_assert_frozen(summaries, perturbed), "frozen witness mismatch") })
  local({
  exception <- availability_retained_scenarios()[["exception_rollback"]]
  nonmember <- availability_retained_scenarios()[["nonmember_increase_rollback"]]
  resumed <- availability_retained_scenarios()[["resume_exception"]]
  testthat::expect_s3_class(exception$first_error, "ledgr_strategy_error")
  testthat::expect_s3_class(nonmember$first_error, "ledgr_nonmember_exposure_increase")
  testthat::expect_s3_class(resumed$resume_error, "ledgr_strategy_error")
  expected_reasons <- c("fold_exception", "nonmember_exposure_increase")
  for (i in seq_along(expected_reasons)) {
    result <- list(exception, nonmember)[[i]]
    testthat::expect_identical(result$final$identity$status, "FAILED")
    testthat::expect_equal(nrow(result$final$diagnostics), 1L)
    testthat::expect_identical(result$final$diagnostics$reason_code, expected_reasons[[i]])
    testthat::expect_equal(nrow(result$final$events), 0L)
  }
  testthat::expect_identical(resumed$first$identity$status, "FAILED")
  testthat::expect_identical(resumed$final$identity$status, "FAILED")
  testthat::expect_false(identical(resumed$final$diagnostics, resumed$first$diagnostics))
  testthat::expect_identical(resumed$final$diagnostics$reason_code[[nrow(resumed$final$diagnostics)]],
    "fold_exception")
  testthat::expect_equal(nrow(resumed$first$equity), 0L)
  testthat::expect_equal(nrow(resumed$final$equity), 0L) })
  result <- availability_retained_scenarios()[["direct"]]$final
  fixture_dir <- testthat::test_path("fixtures", "availability-v0-2-0-1")
  surfaces <- c("diagnostics", "events", "equity", "completion", "identity")
  accounting_tolerance <- 1e-10
  for (surface in surfaces) {
    expected <- utils::read.csv(file.path(fixture_dir, paste0(surface, ".csv")), colClasses = "character",
      na.strings = NULL, stringsAsFactors = FALSE, check.names = FALSE)
    actual <- availability_frozen_freeze_frame(result[[surface]])
    if (identical(surface, "diagnostics")) {
      testthat::expect_identical(as.integer(actual$diagnostic_seq), seq_len(nrow(actual)))
      # Sizing notices are additional diagnostics; compare the original decision/execution rows.
      actual <- actual[actual$stage != "sizing", , drop = FALSE]
      rownames(actual) <- NULL
      actual$diagnostic_seq <- expected$diagnostic_seq
    }
    if (identical(surface, "identity")) {
      expected_metric <- ledgr:::ledgr_json_read_nested(expected$metric_context_json[[1L]])
      actual_metric <- ledgr:::ledgr_json_read_nested(actual$metric_context_json[[1L]])
      testthat::expect_identical(expected_metric$calendar$label, "US equity daily")
      testthat::expect_identical(actual_metric$calendar$label, "US equity daily (default)")
      # The default calendar is now labeled explicitly; its numeric identity is unchanged.
      actual_metric$calendar$label <- expected_metric$calendar$label
      testthat::expect_identical(actual_metric, expected_metric)
      actual$metric_context_json <- expected$metric_context_json
      testthat::expect_identical(expected$engine_version, "0.2.0.1")
      # Engine metadata differs from the frozen baseline; compare economics independently.
      actual$engine_version <- NULL
      expected$engine_version <- NULL
      # Stored schema 118 became 126; the surrounding assertions pin each boundary.
      testthat::expect_identical(expected$schema_version, "118")
      testthat::expect_identical(actual$schema_version, "126")
      actual$schema_version <- NULL
      expected$schema_version <- NULL
      # Execution mode is no longer stored because there is one fold path.
      testthat::expect_identical(expected$execution_mode, "audit_log")
      testthat::expect_false("execution_mode" %in% names(actual))
      expected$execution_mode <- NULL
      expected_config <- ledgr:::ledgr_json_read_nested(expected$config_json)
      actual_config <- ledgr:::ledgr_json_read_nested(actual$config_json)
      current_source <- actual_config$strategy$provenance$strategy_source
      testthat::expect_match(current_source, "ctx$member", fixed = TRUE)
      testthat::expect_match(current_source, "ctx$buyable", fixed = TRUE)
      testthat::expect_match(current_source, "ctx$position", fixed = TRUE)
      testthat::expect_no_match(current_source, "ctx$vec", fixed = TRUE)
      # The public context accessors changed the captured source and its derived hash.
      for (derived in c("strategy_source", "strategy_source_hash")) {
        expected_config$strategy$provenance[[derived]] <- NULL
        actual_config$strategy$provenance[[derived]] <- NULL
      }
      # This strategy key selects the fixture arm and contributes no economic input.
      expected_config$strategy$params$strategy_key <- NULL
      actual_config$strategy$params$strategy_key <- NULL
      # Functional strategies now record tier_2; the frozen source recorded tier_1.
      testthat::expect_identical(expected_config$strategy$provenance$reproducibility_level, "tier_1")
      testthat::expect_identical(actual_config$strategy$provenance$reproducibility_level, "tier_2")
      actual_config$strategy$provenance$reproducibility_level <-
        expected_config$strategy$provenance$reproducibility_level
      testthat::expect_identical(actual_config$strategy_state, ledgr:::ledgr_json_read_nested(canonical_json(list(
          rule_version = 1L, fields = list()))))
      # Explicit empty strategy state now has an identity record; this strategy has no state.
      actual_config$strategy_state <- NULL
      # Settlement identities became explicit; both arms use the same refusing policy.
      testthat::expect_identical(expected_config$corporate_actions$policy_schema_version, 1L)
      testthat::expect_identical(actual_config$corporate_actions, ledgr:::ledgr_json_read_nested(canonical_json(
          ledgr:::ledgr_corporate_action_policy_identity(ledgr_corporate_actions(held_terminal_position = "refuse"))
        )))
      # Refused stale valuation now has an explicit terminal policy identity.
      frozen_valuation <- expected_config$availability$valuation_policy
      testthat::expect_identical(frozen_valuation$schema_version, 1L)
      testthat::expect_identical(actual_config$availability$valuation_policy,
        ledgr:::ledgr_json_read_nested(canonical_json(unclass(
          ledgr_valuation_stale(frozen_valuation$max_sessions, exhausted = "refuse")))))
      expected_config$corporate_actions <- actual_config$corporate_actions <- NULL
      expected_config$availability$valuation_policy <- NULL
      actual_config$availability$valuation_policy <- NULL
      # Split-adjusted price basis is now explicit, with unchanged input bars.
      testthat::expect_null(expected_config$data$price_basis)
      testthat::expect_identical(actual_config$data$price_basis, "split_adjusted")
      actual_config$data["price_basis"] <- list(NULL)
      # Identity rule 6 adds history policy and the snapshot content hash.
      testthat::expect_null(expected_config$identity_rule_version)
      testthat::expect_identical(as.integer(actual_config$identity_rule_version), 6L)
      testthat::expect_identical(expected_config$engine$execution_mode, "audit_log")
      # Pulse checkpoints were removed; a nonterminal attempt restarts from pulse one.
      testthat::expect_identical(as.integer(expected_config$engine$checkpoint_every), 10000L)
      testthat::expect_false(any(c("execution_mode", "checkpoint_every") %in% names(actual_config$engine)))
      expected_config$engine$execution_mode <- NULL
      expected_config$engine$checkpoint_every <- NULL
      testthat::expect_null(expected_config$history)
      testthat::expect_identical(actual_config$history, ledgr:::ledgr_json_read_nested(canonical_json(
          ledgr:::ledgr_history_policy_identity(ledgr_history_policy()))))
      testthat::expect_null(expected_config$data$snapshot_hash)
      testthat::expect_true(is.character(actual_config$data$snapshot_hash) && nzchar(actual_config$data$snapshot_hash))
      # Feature persistence is unconditional and its former config switch is absent.
      testthat::expect_true(isTRUE(expected_config$features$persist))
      expected_config$features$persist <- NULL
      actual_config$identity_rule_version <- NULL
      actual_config$history <- NULL
      actual_config$data <- actual_config$data[names(expected_config$data)]
      testthat::expect_identical(actual_config, expected_config)
      actual$config_json <- expected$config_json <- NULL
      # Hashes depend on the identity fields normalized above.
      actual$config_hash <- expected$config_hash <- NULL
    }
    if (identical(surface, "equity")) {
      # Sequential FIFO accounting can change the last bits of unrealized P&L.
      tolerant_column <- "unrealized_pnl"
      testthat::expect_identical(actual[, setdiff(names(actual), tolerant_column), drop = FALSE],
        expected[, setdiff(names(expected), tolerant_column), drop = FALSE], info = surface)
      actual_value <- suppressWarnings(as.numeric(actual[[tolerant_column]]))
      expected_value <- suppressWarnings(as.numeric(expected[[tolerant_column]]))
      actual_value[actual[[tolerant_column]] == "<NA>"] <- NA_real_
      expected_value[expected[[tolerant_column]] == "<NA>"] <- NA_real_
      testthat::expect_equal(actual_value, expected_value, tolerance = accounting_tolerance,
        info = paste(surface, tolerant_column))
    } else {
      testthat::expect_identical(actual, expected, info = surface)
    }
    perturbed <- expected
    perturbed[[1L]][[1L]] <- paste0(perturbed[[1L]][[1L]], "-perturbed")
    testthat::expect_error(availability_frozen_assert_frozen(actual, perturbed), "frozen witness mismatch",
      info = surface)
  }
  token <- with(result$diagnostics, stage == "execution" &
      outcome == "no_fill" &
      reason_code == "execution_bar_missing")
  testthat::expect_true(any(token))
})

# Repairs and reopens durable terminal runs without replaying the strategy.
# ledgr-test-profile: review
testthat::test_that("terminal completion recovers projections without strategy replay", {
  ledgr_test_claim("LCL-1236", block = "LTB-1235", rule = "contract-result-completion-and-valuation",
    kind = "reference", faults = c("batch_fault", "cost_columns_short", "drop_hold",
      "fault_before_append", "fill_price_ulp", "sizing_skip_recorded",
      "targets_wrong_refusal"))
  path <- tempfile(fileext = ".duckdb")
  clean_path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(c(path, clean_path)), add = TRUE)
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  fixture <- availability_incomplete_experiment(path, calls)
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  clean_calls <- new.env(parent = emptyenv())
  clean_calls$n <- 0L
  clean_fixture <- availability_incomplete_experiment(clean_path, clean_calls)
  on.exit(ledgr_snapshot_close(clean_fixture$snapshot), add = TRUE)
  clean <- ledgr_run(clean_fixture$experiment, run_id = "terminal-recovery")
  on.exit(close(clean), add = TRUE)
  clean_rows <- availability_store_contents(clean_path, clean$run_id)
  seam <- new.env(parent = emptyenv())
  seam$fired <- FALSE
  original_transaction <- DBI::dbWithTransaction
  local({
    testthat::local_mocked_bindings(dbWithTransaction = function(conn, code, ...) {
        expression <- paste(deparse(substitute(code)), collapse = "\n")
        if (!seam$fired && grepl("DELETE FROM equity_curve", expression, fixed = TRUE)) {
          seam$fired <- TRUE
          stop("injected incomplete finalization failure", call. = FALSE)
        }
        original_transaction(conn, code, ...) }, .package = "DBI")
    testthat::expect_error(ledgr_run(fixture$experiment, run_id = "terminal-recovery"),
      "injected incomplete finalization failure", fixed = TRUE) })
  testthat::expect_true(seam$fired)
  failed <- availability_store_contents(path, "terminal-recovery")
  testthat::expect_identical(failed$runs$status, "FAILED")
  testthat::expect_identical(nrow(failed$run_completion), 1L)
  testthat::expect_identical(nrow(failed$equity_curve), 0L)
  failed_inventory <- ledgr_run_list(fixture$snapshot)
  failed_row <- failed_inventory[failed_inventory$run_id == "terminal-recovery", , drop = FALSE]
  failed_info <- ledgr_run_info(fixture$snapshot, "terminal-recovery")
  testthat::expect_identical(failed_row$status[[1L]], "FAILED")
  testthat::expect_true(failed_row$completion_evidence_available[[1L]])
  testthat::expect_identical(failed_row$completion_status[[1L]], "INCOMPLETE")
  testthat::expect_identical(failed_row$achieved_end_utc[[1L]], failed_info$achieved_end_utc)
  testthat::expect_identical(failed_row$affected_instrument_ids[[1L]], failed_info$affected_instrument_ids)
  calls_after_failure <- calls$n
  recovered <- ledgr_run(fixture$experiment, run_id = "terminal-recovery")
  on.exit(close(recovered), add = TRUE)
  recovered_rows <- availability_store_contents(path, recovered$run_id)
  testthat::expect_identical(calls$n, calls_after_failure)
  testthat::expect_identical(recovered_rows$runs$status, "INCOMPLETE")
  testthat::expect_true(is.na(recovered_rows$runs$error_msg))
  for (table in c("ledger_events", "equity_curve", "run_completion", "run_diagnostics",
    "run_diagnostic_implicit", "run_diagnostic_coverage", "run_diagnostic_summary"
  )) {
    testthat::expect_identical(recovered_rows[[table]], clean_rows[[table]])
  }
  local({
  snapshot <- availability_runtime_fixture()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, function(ctx, params) {
      calls$n <- calls$n + 1L
      ctx$hold() }, valuation_policy = ledgr_valuation_stale(1, exhausted = "refuse"), cost_model = ledgr_cost_zero()
  )
  seam <- new.env(parent = emptyenv())
  seam$fired <- FALSE
  original_transaction <- DBI::dbWithTransaction
  local({
    testthat::local_mocked_bindings(dbWithTransaction = function(conn, code, ...) {
        expression <- paste(deparse(substitute(code)), collapse = "\n")
        if (!seam$fired && grepl("DELETE FROM equity_curve", expression, fixed = TRUE)) {
          seam$fired <- TRUE
          stop("injected complete finalization failure", call. = FALSE)
        }
        original_transaction(conn, code, ...) }, .package = "DBI")
    testthat::expect_error(ledgr_run(exp, run_id = "complete-terminal-recovery"),
      "injected complete finalization failure", fixed = TRUE) })
  failed <- availability_store_contents(snapshot$db_path, "complete-terminal-recovery")
  testthat::expect_true(seam$fired)
  testthat::expect_identical(failed$runs$status, "FAILED")
  testthat::expect_identical(failed$run_completion$intended_terminal_status, "DONE")
  failed_inventory <- ledgr_run_list(snapshot)
  failed_row <- failed_inventory[
    failed_inventory$run_id == "complete-terminal-recovery", , drop = FALSE]
  testthat::expect_true(failed_row$completion_evidence_available[[1L]])
  testthat::expect_identical(failed_row$completion_status[[1L]], "DONE")
  testthat::expect_identical(failed_row$affected_instrument_ids[[1L]], character())
  calls_after_failure <- calls$n
  recovered <- ledgr_run(exp, run_id = "complete-terminal-recovery")
  on.exit(close(recovered), add = TRUE)
  after <- availability_store_contents(snapshot$db_path, recovered$run_id)
  testthat::expect_identical(calls$n, calls_after_failure)
  testthat::expect_identical(after$runs$status, "DONE")
  testthat::expect_identical(after$ledger_events, failed$ledger_events)
  testthat::expect_true(nrow(after$equity_curve) > 0L)
  })
})

testthat::test_that("terminal completion validation rejects invalid incomplete bounds", {
  ledgr_test_claim("LCL-1238", block = "LTB-1237", rule = "contract-result-completion-and-valuation",
    kind = "negative")
  pulses <- as.POSIXct(c("2020-01-01 16:00:00", "2020-01-02 16:00:00", "2020-01-03 16:00:00"), tz = "UTC")
  calendar <- list(pulses_posix = pulses)
  completion <- data.frame(run_id = "terminal-bounds", intended_start_utc = pulses[[1L]],
    intended_end_utc = pulses[[3L]], achieved_start_utc = pulses[[1L]], achieved_end_utc = pulses[[2L]],
    intended_terminal_status = "INCOMPLETE", stop_reason = "valuation_horizon_exhausted",
    last_fully_valued_ts_utc = pulses[[2L]], last_executed_ts_utc = pulses[[1L]], complete_performance = FALSE,
    stringsAsFactors = FALSE)
  testthat::expect_silent(ledgr:::ledgr_run_completion_validate(completion, "terminal-bounds", calendar))
  complete <- completion
  complete$complete_performance <- TRUE
  ledgr_test_expect_refusal("availability", "bounds_complete",
    ledgr:::ledgr_run_completion_validate(complete, "terminal-bounds", calendar))
  off_calendar <- completion
  off_calendar$intended_end_utc <- pulses[[3L]] + 3600
  ledgr_test_expect_refusal("availability", "bounds_calendar",
    ledgr:::ledgr_run_completion_validate(off_calendar, "terminal-bounds", calendar))
  missing_reason <- completion
  missing_reason$stop_reason <- NA_character_
  ledgr_test_expect_refusal("availability", "bounds_reason",
    ledgr:::ledgr_run_completion_validate(missing_reason, "terminal-bounds", calendar))
})

# Corrupts the stored completion row of a durable run before reopening it.
# ledgr-test-profile: review
testthat::test_that("malformed terminal completion evidence fails closed on reopen", {
  ledgr_test_claim("LCL-1266", block = "LTB-1262", rule = "contract-result-completion-and-valuation",
    kind = "negative", faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "targets_wrong_refusal"))
  path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(path), add = TRUE)
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  fixture <- availability_incomplete_experiment(path, calls)
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  bt <- ledgr_run(fixture$experiment, run_id = "terminal-tamper")
  close(bt)
  opened <- ledgr:::ledgr_run_store_open(path)
  DBI::dbExecute(opened$con, "UPDATE run_completion SET achieved_end_utc = intended_end_utc WHERE run_id = ?",
    params = list("terminal-tamper"))
  ledgr:::ledgr_run_store_close(opened)
  ledgr_test_expect_refusal("availability", "terminal_malformed", ledgr_run_open(fixture$snapshot, "terminal-tamper"))
})

# Deletes a persisted equity prefix and checks both reopen and rerun refusals.
# ledgr-test-profile: review
testthat::test_that("achieved incomplete shortcuts require their finalized prefix", {
  ledgr_test_claim("LCL-1240", block = "LTB-1239", rule = "contract-result-completion-and-valuation",
    kind = "negative", faults = c("batch_fault", "cost_columns_short", "drop_hold",
      "fault_before_append", "targets_wrong_refusal"))
  path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(path), add = TRUE)
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  fixture <- availability_incomplete_experiment(path, calls)
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  bt <- ledgr_run(fixture$experiment, run_id = "terminal-prefix-tamper")
  close(bt)
  calls_after_run <- calls$n
  opened <- ledgr:::ledgr_run_store_open(path)
  DBI::dbExecute(opened$con, paste("DELETE FROM equity_curve WHERE run_id = ? AND ts_utc =",
      "(SELECT MIN(ts_utc) FROM equity_curve WHERE run_id = ?)"),
    params = list("terminal-prefix-tamper", "terminal-prefix-tamper"))
  ledgr:::ledgr_run_store_close(opened)
  ledgr_test_expect_refusal("availability", "terminal_prefix",
    ledgr_run(fixture$experiment, run_id = "terminal-prefix-tamper"))
  ledgr_test_expect_refusal("availability", "terminal_prefix",
    ledgr_run_open(fixture$snapshot, "terminal-prefix-tamper"))
  testthat::expect_identical(calls$n, calls_after_run)
})

# Persists an incomplete sweep and compares metrics from stopped and complete durable runs.
# ledgr-test-profile: review
testthat::test_that("incomplete sweep metrics stay typed missing", {
  ledgr_test_claim("LCL-0541", block = "LTB-0552", rule = "contract-result-completion-and-valuation",
    kind = "reference", faults = c("batch_fault", "context_lost_at_growth", "control_unrelated",
      "cost_columns_short", "drop_hold", "fault_before_append",
      "fill_price_ulp", "marks_from_close", "targets_wrong_refusal",
      "zv_metrics_not_withheld"))
  snapshot <- availability_runtime_fixture(days = 4L, bar_days = c(1L, 2L, 4L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    target <- ctx$hold()
    target[["AAA"]] <- params$qty
    target
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy,
    valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(one = list(strategy = list(qty = 1)))
  sweep <- ledgr_sweep(exp, grid, retain = ledgr_sweep_retention(returns = "completed"))
  testthat::expect_identical(sweep$status, "INCOMPLETE")
  testthat::expect_identical(sweep$annualized_return, NA_real_)
  testthat::expect_match(sweep$completion_json, "valuation_horizon_exhausted")
  testthat::expect_error(ledgr_candidate(sweep, 1L, allow_failed = TRUE), class = "ledgr_incomplete_sweep_candidate"
  )
  saved_id <- ledgr_sweep_save(sweep, snapshot, sweep_id = "incomplete-sweep")
  reopened <- ledgr_sweep_open(snapshot, saved_id)
  testthat::expect_identical(reopened$status, sweep$status)
  testthat::expect_identical(reopened$annualized_return, NA_real_)
  testthat::expect_identical(reopened$completion_json, sweep$completion_json)
  testthat::expect_gt(nrow(ledgr_sweep_returns(reopened, candidates = "one")), 0L)
  testthat::expect_error(ledgr_sweep_returns_panel(reopened), class = "ledgr_sweep_returns_incomplete_panel")
  testthat::expect_error(ledgr_sweep_returns_panel(reopened, candidates = "one"),
    class = "ledgr_sweep_returns_candidate_not_completed")
  local({
  days <- pit_consistency_days()
  snapshot <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  buy_day <- as.character(days[[4]])
  buy_bbb <- function(ctx, params) {
    target <- ctx$hold()
    if (identical(substr(ctx$ts_utc, 1, 10), buy_day)) target[["BBB"]] <- 1
    target
  }
  experiment <- function(policy) {
    ledgr_experiment(snapshot, buy_bbb, universe = ledgr_universe_members("u"), valuation_policy = policy,
      cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000))
  }
  stopped <- ledgr_run(experiment(ledgr_valuation_stale(0, exhausted = "refuse")), run_id = "metrics_incomplete")
  on.exit(close(stopped), add = TRUE)
  done <- ledgr_run(experiment(ledgr_valuation_stale(2)), run_id = "metrics_done")
  on.exit(close(done), add = TRUE)
  testthat::expect_identical(ledgr_run_completion(stopped)$completion_status, "INCOMPLETE")
  incomplete <- ledgr_compute_metrics(stopped)
  testthat::expect_true(all(is.na(c(incomplete$annualized_return, incomplete$volatility, incomplete$sharpe_ratio))))
  testthat::expect_identical(attr(incomplete, "withheld"), c("annualized_return", "volatility", "sharpe_ratio"))
  testthat::expect_true(is.finite(incomplete$total_return))
  printed <- utils::capture.output(print(incomplete))
  testthat::expect_true(any(grepl("Annualized Return: +withheld", printed)))
  complete <- ledgr_compute_metrics(done)
  testthat::expect_null(attr(complete, "withheld"))
  testthat::expect_true(is.finite(complete$annualized_return))
  })
})

# Starts sweep workers and compares their terminal evidence with a direct durable run.
# ledgr-test-profile: review
testthat::test_that("parallel availability sweeps return the same compact terminal evidence", {
  ledgr_test_claim("LCL-1242", block = "LTB-1241", rule = "contract-persistence-fold-evidence",
    kind = "reference", faults = c("affected_contribution_dropped", "batch_fault", "cost_columns_short",
      "drop_hold", "fault_before_append", "stop_affected_unspecified",
      "targets_wrong_refusal"))
  testthat::skip_on_covr()
  testthat::skip_if_not_installed("mirai")
  ledgr_test_skip_workers_in_coverage()
  snapshot <- availability_runtime_fixture(days = 4L, bar_days = c(1L, 2L, 4L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, function(ctx, params) {
      target <- ctx$hold()
      target[["AAA"]] <- params$qty
      target }, valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(one = list(strategy = list(qty = 1)), two = list(strategy = list(qty = 2)))
  sequential <- ledgr_sweep(exp, grid, seed = 31L)
  parallel <- ledgr_sweep(exp, grid, seed = 31L, workers = 2L)
  direct <- ledgr_run(exp, params = list(qty = 1), run_id = "direct-parity")
  on.exit(close(direct), add = TRUE)
  direct_terminal <- ledgr:::ledgr_backtest_terminal_evidence(direct)
  testthat::expect_identical(parallel$status, sequential$status)
  testthat::expect_identical(parallel$completion_json, sequential$completion_json)
  testthat::expect_identical(parallel$candidate_id, sequential$candidate_id)
  testthat::expect_true(all(parallel$status == "INCOMPLETE"))
  testthat::expect_identical(sequential$completion_json[[1L]], direct_terminal$completion_json)
})

# Reads scalar and history explanations from complete and incomplete durable runs.
# ledgr-test-profile: review
testthat::test_that("explanation history is durable read-only evidence", {
  ledgr_test_claim("LCL-0063", block = "LTB-0063", rule = "contract-result-completion-and-valuation",
    kind = "reference", faults = c("batch_fault", "cost_columns_short", "drop_hold",
      "fault_before_append", "fill_price_ulp", "sizing_skip_recorded",
      "targets_wrong_refusal"))
  snapshot <- availability_runtime_fixture()
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  strategy <- function(ctx, params) {
    calls$n <- calls$n + 1L
    target <- ctx$hold()
    target[["AAA"]] <- 1
    target
  }
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, strategy,
    valuation_policy = ledgr_valuation_stale(1, exhausted = "refuse"), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(exp, run_id = "availability-explain")
  on.exit(close(bt), add = TRUE)
  calls_after_run <- calls$n
  completion <- ledgr_run_completion(bt)
  testthat::expect_s3_class(completion, "ledgr_run_completion")
  testthat::expect_true(completion$completion_evidence_available)
  testthat::expect_identical(completion$completion_status, "DONE")
  testthat::expect_true(completion$complete_performance)
  before <- availability_store_contents(snapshot$db_path, bt$run_id)
  diagnostics <- tibble::as_tibble(bt, what = "diagnostics")
  availability <- tibble::as_tibble(bt, what = "availability")
  first_availability <- availability[
    availability$instrument_id == "AAA" &
      availability$ts_utc == min(availability$ts_utc), , drop = FALSE]
  last_availability <- availability[
    availability$instrument_id == "AAA" &
      availability$ts_utc == max(availability$ts_utc), , drop = FALSE]
  testthat::expect_identical(first_availability$member, TRUE)
  testthat::expect_identical(first_availability$held, FALSE)
  testthat::expect_identical(first_availability$priced, TRUE)
  testthat::expect_identical(first_availability$mark_source, "current_close")
  testthat::expect_identical(first_availability$mark_age, 0L)
  testthat::expect_identical(last_availability$member, TRUE)
  testthat::expect_identical(last_availability$held, TRUE)
  decision <- diagnostics[
    diagnostics$stage == "decision" & diagnostics$instrument_id == "AAA", , drop = FALSE
  ][1L, ]
  filtered_counts <- new.env(parent = emptyenv())
  filtered_counts$diagnostic_calls <- 0L
  filtered_counts$diagnostic_rows <- 0L
  filtered_counts$availability_calls <- 0L
  filtered_counts$availability_rows <- 0L
  original_diagnostics_filtered <- ledgr:::ledgr_backtest_diagnostics_filtered
  original_availability_filtered <- ledgr:::ledgr_backtest_availability_filtered
  filtered_probe <- local({
    testthat::local_mocked_bindings(ledgr_backtest_diagnostics = function(...) {
        rlang::abort("full diagnostics materialization is forbidden in an explanation") },
      ledgr_backtest_availability = function(...) {
        rlang::abort("full availability materialization is forbidden in an explanation") },
      ledgr_backtest_diagnostics_filtered = function(...) {
        out <- original_diagnostics_filtered(...)
        filtered_counts$diagnostic_calls <- filtered_counts$diagnostic_calls + 1L
        filtered_counts$diagnostic_rows <- filtered_counts$diagnostic_rows + nrow(out)
        out }, ledgr_backtest_availability_filtered = function(...) {
        out <- original_availability_filtered(...)
        filtered_counts$availability_calls <- filtered_counts$availability_calls + 1L
        filtered_counts$availability_rows <- filtered_counts$availability_rows + nrow(out)
        out }, .package = "ledgr")
    ledgr_run_explain(bt, "AAA", decision$ts_utc) })
  explanation <- ledgr_run_explain(bt, "AAA", decision$ts_utc)
  testthat::expect_identical(filtered_probe, explanation)
  testthat::expect_identical(filtered_counts$diagnostic_calls, 1L)
  testthat::expect_identical(filtered_counts$availability_calls, 1L)
  testthat::expect_lt(filtered_counts$diagnostic_rows, nrow(diagnostics))
  testthat::expect_identical(filtered_counts$availability_rows, 1L)
  testthat::expect_lt(filtered_counts$availability_rows, nrow(availability))
  history <- ledgr_run_explain(bt, "AAA")
  decision_rows <- diagnostics[
    diagnostics$stage == "decision" & diagnostics$instrument_id == "AAA", , drop = FALSE]
  testthat::expect_identical(nrow(history), nrow(decision_rows))
  testthat::expect_true(all(diff(as.numeric(history$ts_utc)) >= 0))
  for (i in seq_len(nrow(history))) {
    testthat::expect_identical(history[i, , drop = FALSE], ledgr_run_explain(bt, "AAA", history$ts_utc[[i]]))
  }
  absent <- ledgr_run_explain(bt, "ABSENT")
  testthat::expect_identical(nrow(absent), 0L)
  testthat::expect_identical(names(absent), names(history))
  local({
    altered <- diagnostics
    altered$position_before <- altered$position_before + 1000
    altered$price <- altered$price + 1000
    altered$mark_source <- "trace_only_value"
    altered$mark_age <- 1000L
    testthat::local_mocked_bindings(ledgr_backtest_diagnostics = function(...) altered, .package = "ledgr")
    testthat::expect_identical(tibble::as_tibble(bt, what = "availability"), availability) })
  testthat::expect_identical(tibble::as_tibble(ledgr_results(bt, "diagnostics")), diagnostics)
  testthat::expect_identical(tibble::as_tibble(ledgr_results(bt, "availability")), availability)
  testthat::expect_identical(explanation$target_before_risk, 1)
  testthat::expect_identical(explanation$target_after_risk, 1)
  testthat::expect_identical(explanation$execution_outcome, "filled")
  testthat::expect_identical(explanation$resulting_position, 1)
  testthat::expect_identical(explanation$completion_status, "DONE")
  testthat::expect_true(explanation$complete_performance)
  testthat::expect_true(nzchar(explanation$feature_identity_json))
  close(bt)
  reopened <- ledgr_run_open(snapshot, bt$run_id)
  on.exit(close(reopened), add = TRUE)
  testthat::expect_identical(tibble::as_tibble(reopened, what = "diagnostics"), diagnostics)
  testthat::expect_identical(tibble::as_tibble(reopened, what = "availability"), availability)
  testthat::expect_identical(ledgr_run_explain(reopened, "AAA", decision$ts_utc), explanation)
  testthat::expect_identical(calls$n, calls_after_run)
  testthat::expect_identical(availability_store_contents(snapshot$db_path, bt$run_id), before)
  local({
  snapshot <- ledgr_snapshot_from_df(utils::head(ledgr_demo_bars, 4L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, function(ctx, params) ctx$flat(),
    cost_model = ledgr_cost_zero())
  bt <- ledgr_run(exp, run_id = "dense-availability")
  on.exit(close(bt), add = TRUE)
  completion <- ledgr_run_completion(bt)
  testthat::expect_s3_class(completion, "ledgr_run_completion")
  testthat::expect_true(completion$completion_evidence_available)
  testthat::expect_true(completion$complete_performance)
  testthat::expect_identical(completion$affected_exposure, NA_real_)
  testthat::expect_s3_class(completion$affected_exposure_ts_utc, "POSIXct")
  testthat::expect_true(is.na(completion$affected_exposure_ts_utc))
  testthat::expect_identical(completion$affected_exposure_basis, NA_character_)
  diagnostics <- tibble::as_tibble(bt, what = "diagnostics")
  availability <- tibble::as_tibble(bt, what = "availability")
  testthat::expect_gt(nrow(diagnostics), 0L)
  testthat::expect_identical(names(diagnostics), names(ledgr:::ledgr_availability_diagnostic_row(
    run_id = "x", diagnostic_seq = 1L, ts_utc = as.POSIXct("2020-01-01", tz = "UTC"),
    stage = "decision", outcome = "recorded")))
  testthat::expect_true(nrow(availability) > 0L)
  testthat::expect_true(all(availability$member))
  testthat::expect_true(all(availability$admissible))
  testthat::expect_true(all(!availability$target_restricted))
  explanation <- ledgr_run_explain(bt, availability$instrument_id[[1L]], availability$ts_utc[[1L]])
  testthat::expect_identical(explanation$completion_status, "DONE")
  testthat::expect_true(explanation$complete_performance)
  })
})

# Runs a carried walk-forward chain until an incomplete test fold stops it.
# ledgr-test-profile: review
testthat::test_that("walk-forward stops a carry-state chain on incomplete test evidence", {
  ledgr_test_claim("LCL-1244", block = "LTB-1243", rule = "contract-execution-walk-forward-folds",
    kind = "reference", faults = c("batch_fault", "drop_hold", "fault_before_append",
      "targets_wrong_refusal", "wrong_origin"))
  snapshot <- availability_runtime_fixture(days = 10L, bar_days = c(1L, 2L, 3L, 4L, 5L, 7L, 8L, 9L, 10L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), opening = ledgr_opening(cash = 10000,
      positions = c(AAA = 1), cost_basis = c(AAA = 101)),
    valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero())
  folds <- ledgr:::ledgr_fold_list(list(ledgr_fold("2020-01-01T16:00:00Z", "2020-01-04T16:00:00Z",
      "2020-01-05T16:00:00Z", "2020-01-07T16:00:00Z", fold_seq = 1L), ledgr_fold(
      "2020-01-04T16:00:00Z", "2020-01-07T16:00:00Z", "2020-01-08T16:00:00Z", "2020-01-10T16:00:00Z", fold_seq = 2L)
  ), constructor = list(type_id = "explicit"))
  wf <- ledgr_walk_forward(exp, grid = ledgr_grid_named(one = list(strategy = list(dummy = 1))), folds = folds,
    selection_rule = ledgr_rule_argmax("sharpe_ratio"), seed = 44L)
  on.exit(lapply(wf$test_runs, close), add = TRUE)
  testthat::expect_identical(wf$status, "PARTIAL")
  testthat::expect_identical(nrow(wf$folds), 1L)
  testthat::expect_identical(wf$folds$status, "PARTIAL")
  testthat::expect_identical(length(wf$test_runs), 1L)
  test_rows <- wf$scores[wf$scores$window == "test", , drop = FALSE]
  testthat::expect_true(nrow(test_rows) > 0L)
  testthat::expect_true(all(test_rows$status == "INCOMPLETE"))
  testthat::expect_true(all(grepl("valuation_horizon_exhausted", test_rows$completion_json)))
  testthat::expect_false(any(wf$folds$fold_seq == 2L))
  reopened <- ledgr_walk_forward_open(snapshot, wf$session_id)
  testthat::expect_identical(reopened$status, "PARTIAL")
  testthat::expect_identical(reopened$folds, wf$folds)
  testthat::expect_identical(reopened$scores, wf$scores)
})

# Runs direct and walk-forward arms on a heterogeneous-gap session calendar.
# ledgr-test-profile: review
testthat::test_that("walk-forward hydrates heterogeneous gaps on the session calendar", {
  ledgr_test_claim("LCL-1245", block = "LTB-0024", rule = "contract-execution-walk-forward-folds",
    kind = "reference", faults = c("batch_fault", "context_lost_at_growth", "cost_columns_short",
      "drop_hold", "fault_before_append", "marks_from_close",
      "targets_wrong_refusal", "wrong_origin"))
  dates <- as.Date("2020-01-01") + 0:9
  sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open", session_open = "09:30:00",
      session_close = "16:00:00", knowledge_time = as.POSIXct(dates, tz = "UTC") - 1, stringsAsFactors = FALSE),
    venue_id = "XNYS")
  make_bars <- function(instrument_id, keep, offset) {
    data.frame(instrument_id = instrument_id, ts_utc = as.POSIXct(paste(dates[keep], "16:00:00"), tz = "UTC"),
      open = 100 + offset + keep, high = 101 + offset + keep, low = 99 + offset + keep, close = 100 + offset + keep,
      volume = 1000, stringsAsFactors = FALSE)
  }
  bars <- rbind(make_bars("AAA", setdiff(seq_along(dates), 5L), 0),
    make_bars("BBB", setdiff(seq_along(dates), 8L), 20))
  snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = c("AAA", "BBB")),
    facts = ledgr_facts(sessions), price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(snapshot, function(ctx, params) {
      target <- ctx$hold()
      target[["BBB"]] <- params$qty
      target }, universe = c("AAA", "BBB"), opening = ledgr_opening(cash = 10000, positions = c(AAA = 1, BBB = 1),
      cost_basis = c(AAA = 101, BBB = 121)), valuation_policy = ledgr_valuation_stale(3, exhausted = "refuse"),
    cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(one = list(strategy = list(qty = 2)))
  folds <- ledgr:::ledgr_fold_list(list(ledgr_fold("2020-01-01T16:00:00Z", "2020-01-03T16:00:00Z",
        "2020-01-04T16:00:00Z", "2020-01-06T16:00:00Z", fold_seq = 1L), ledgr_fold(
        "2020-01-04T16:00:00Z", "2020-01-06T16:00:00Z", "2020-01-07T16:00:00Z", "2020-01-10T16:00:00Z", fold_seq = 2L
      )), constructor = list(type_id = "explicit"))
  direct <- ledgr_run(exp, params = list(qty = 2), run_id = "heterogeneous-gap-direct")
  on.exit(close(direct), add = TRUE)
  sweep <- ledgr_sweep(exp, grid, seed = 77L)
  wf <- ledgr_walk_forward(exp, grid = grid, folds = folds, selection_rule = ledgr_rule_argmax("sharpe_ratio"),
    seed = 77L)
  on.exit(lapply(wf$test_runs, close), add = TRUE)
  testthat::expect_identical(ledgr_run_info(snapshot, direct$run_id)$status, "DONE")
  testthat::expect_identical(sweep$status, "DONE")
  testthat::expect_identical(wf$status, "DONE")
  testthat::expect_identical(wf$folds$status, c("DONE", "DONE"))
  testthat::expect_length(wf$test_runs, 2L)
  first_equity <- ledgr_results(wf$test_runs[[1L]], "equity")
  first_final <- first_equity[nrow(first_equity), , drop = FALSE]
  opened <- ledgr:::ledgr_run_store_open(snapshot$db_path)
  on.exit(ledgr:::ledgr_run_store_close(opened), add = TRUE)
  first_timeline <- ledgr:::ledgr_availability_positions_timeline(opened$con, wf$test_runs[[1L]]$run_id,
    first_final$ts_utc)
  first_positions <- stats::setNames(first_timeline$position[, 1L], first_timeline$ids)
  first_positions <- first_positions[abs(first_positions) > 1e-12]
  first_lots <- ledgr:::ledgr_lot_book_asof(opened$con, wf$test_runs[[1L]]$run_id, exp$universe,
    first_final$ts_utc[[1L]])
  first_basis <- first_lots$cost_basis_by_inst[match(names(first_positions), exp$universe)] /
    first_positions
  second_opening <- wf$test_runs[[2L]]$config$opening
  testthat::expect_false(identical(first_positions, exp$opening$positions))
  testthat::expect_identical(second_opening$cash, first_final$cash[[1L]])
  testthat::expect_identical(second_opening$positions, first_positions)
  testthat::expect_identical(second_opening$cost_basis, first_basis)
})

# Runs walk-forward scoring and injects a short-prefix metric refusal.
# ledgr-test-profile: review
testthat::test_that("walk-forward preserves incomplete status when prefix metrics fail", {
  ledgr_test_claim("LCL-0069", block = "LTB-0069", rule = "contract-execution-walk-forward-folds",
    kind = "reference", faults = c("batch_fault", "cost_columns_short", "drop_hold",
      "fault_before_append", "targets_wrong_refusal"))
  path <- tempfile(fileext = ".duckdb")
  on.exit(unlink(path), add = TRUE)
  calls <- new.env(parent = emptyenv())
  calls$n <- 0L
  fixture <- availability_incomplete_experiment(path, calls)
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  test_run <- ledgr_run(fixture$experiment, run_id = "incomplete-metric-prefix")
  on.exit(close(test_run), add = TRUE)
  terminal <- ledgr:::ledgr_backtest_terminal_evidence(test_run)
  testthat::expect_identical(terminal$status, "INCOMPLETE")
  local({
    testthat::local_mocked_bindings(ledgr_compute_metrics = function(...) {
        rlang::abort("prefix too short", class = "ledgr_metric_prefix_too_short") }, .package = "ledgr")
    score <- ledgr:::ledgr_walk_forward_test_score_wide(test_run)
    testthat::expect_identical(score$status, "INCOMPLETE")
    testthat::expect_identical(score$error_class, "ledgr_metric_prefix_too_short")
    testthat::expect_identical(score$completion_json, terminal$completion_json) })
})

testthat::test_that("prepared provider preserves the frozen provider witnesses", {
  ledgr_test_claim("LCL-1247", block = "LTB-1246", rule = "contract-availability-provider-and-timing",
    kind = "reference")
  fixture <- availability_frozen_provider_data()
  config <- availability_frozen_provider_config(fixture$ids)
  providers <- lapply(c("reference", "production"), availability_frozen_build_provider, data = fixture$data,
    config = config)
  names(providers) <- c("reference", "production")
  cutoffs <- availability_frozen_at(c(8L, 1L, 4L, 3L, 6L, 2L, 8L, 5L))
  positions <- stats::setNames(c(0, 4, 0, 2), fixture$ids)
  execution_ids <- c("AAA", "BBB", "CCC", "DDD")
  signatures <- vector("list", length(cutoffs))
  for (i in seq_along(cutoffs)) {
    cutoff <- cutoffs[[i]]
    reference <- list(decision = providers$reference$decision_view(cutoff, positions),
      execution = providers$reference$execution_view(cutoff, execution_ids), facts = providers$reference$facts(cutoff)
    )
    production <- list(decision = providers$production$decision_view(cutoff, positions),
      execution = providers$production$execution_view(cutoff, execution_ids),
      facts = providers$production$facts(cutoff))
    for (part in names(reference)) {
      testthat::expect_identical(setdiff(names(production[[part]]), names(reference[[part]])), "lifetime_fact_id")
      production[[part]] <- production[[part]][names(reference[[part]])]
    }
    testthat::expect_identical(production, reference)
    signatures[[i]] <- data.frame(cutoff = format(cutoff, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
      members = paste(reference$decision$members, collapse = "|"), status = paste(
        paste(names(reference$facts$status), reference$facts$status, sep = "="), collapse = "|"), lifetime = paste(
        paste(names(reference$facts$lifetime), reference$facts$lifetime, sep = "="), collapse = "|"),
      terminal = paste(paste(names(reference$facts$terminal_event), reference$facts$terminal_event, sep = "="),
        collapse = "|"), stringsAsFactors = FALSE)
  }
  actual <- do.call(rbind, signatures[c(2L, 4L, 3L, 5L, 1L)])
  rownames(actual) <- NULL
  expected <- data.frame(cutoff = c("2021-01-04T00:00:00Z", "2021-01-06T00:00:00Z", "2021-01-07T00:00:00Z",
      "2021-01-09T00:00:00Z", "2021-01-11T00:00:00Z"), members = c("AAA|BBB", "AAA|BBB|CCC|DDD", "AAA|BBB|CCC|DDD",
      "BBB|CCC|DDD", "BBB|CCC"), status = c("AAA=active|BBB=halted|CCC=unknown|DDD=unknown",
      "AAA=halted|BBB=halted|CCC=unknown|DDD=unknown", "AAA=halted|BBB=active|CCC=conflicting|DDD=unknown",
      "AAA=active|BBB=active|CCC=unknown|DDD=unknown", "AAA=active|BBB=active|CCC=unknown|DDD=unknown"),
    lifetime = c("AAA=known_active|BBB=known_active|CCC=known_active|DDD=known_active",
      "AAA=known_active|BBB=known_active|CCC=known_active|DDD=known_active",
      "AAA=known_active|BBB=known_active|CCC=known_active|DDD=known_active",
      "AAA=known_active|BBB=known_active|CCC=known_active|DDD=known_active",
      "AAA=known_active|BBB=known_active|CCC=known_active|DDD=known_inactive"), terminal = c("AAA=|BBB=|CCC=|DDD=",
      "AAA=|BBB=|CCC=|DDD=", "AAA=|BBB=|CCC=|DDD=", "AAA=|BBB=|CCC=|DDD=", "AAA=|BBB=|CCC=|DDD=delisted"),
    stringsAsFactors = FALSE)
  availability_frozen_assert_frozen(actual, expected)
  perturbed <- expected
  perturbed$members[[3L]] <- "AAA"
  testthat::expect_error(availability_frozen_assert_frozen(actual, perturbed), "frozen witness mismatch")
  local({
  fixture <- availability_frozen_provider_data(empty_status = TRUE)
  config <- availability_frozen_provider_config(fixture$ids)
  providers <- lapply(c("reference", "production"), availability_frozen_build_provider, data = fixture$data,
    config = config)
  views <- lapply(providers, function(provider) {
    provider$facts(availability_frozen_at(8L), fixture$ids) })
  testthat::expect_identical(setdiff(names(views[[2L]]), names(views[[1L]])), "lifetime_fact_id")
  views[[2L]] <- views[[2L]][names(views[[1L]])]
  testthat::expect_identical(views[[2L]], views[[1L]])
  testthat::expect_identical(unname(views[[2L]]$status), rep("active", length(fixture$ids)))
  })
})

# Compares live and reopened inspection after direct execution and interruption.
# ledgr-test-profile: review
testthat::test_that("durable provider inspection survives reopen and interrupted restart", {
  ledgr_test_claim("LCL-1264", block = "LTB-1264", rule = "contract-availability-provider-and-timing",
    kind = "reference", faults = c("batch_fault", "captured_row_duplicated", "corporate_rows_after_fills", "cost_columns_short", "decision_on_run_axis", "decision_order_run_axis", "fault_before_append", "fill_price_ulp", "fill_seq_contiguous", "marks_from_close", "outside_context_actionable", "targets_wrong_refusal", "worker_capacity_lowered"))
  local({
  for (interrupt_day in list(NULL, 6L)) {
    production <- availability_inspection_case(interrupt_day)
    testthat::expect_null(production$reopen_error)
    testthat::expect_identical(production$active_availability, production$reopened_availability)
    testthat::expect_identical(production$active_equity, production$reopened_equity)
    testthat::expect_identical(production$active_explain, production$reopened_explain)
  }
  })
})

testthat::test_that("the production provider is query-order independent", {
  ledgr_test_claim("LCL-1249", block = "LTB-1248", rule = "contract-availability-provider-and-timing",
    kind = "invariant")
  fixture <- availability_frozen_provider_data()
  config <- availability_frozen_provider_config(fixture$ids)
  first <- availability_frozen_build_provider("prepared", fixture$data, config)
  second <- ledgr:::ledgr_availability_provider_build(fixture$data, config, "witness-hash")
  testthat::expect_null(attr(second, "spike_arm"))
  positions <- stats::setNames(c(0, 4, 0, 2), fixture$ids)
  cutoffs <- availability_frozen_at(c(8L, 2L, 6L, 1L, 8L, 4L))
  first_views <- lapply(cutoffs, first$decision_view, positions = positions)
  second_views <- lapply(rev(cutoffs), second$decision_view, positions = positions)
  testthat::expect_identical(first_views, rev(second_views))
})

# Runs public membership inspection before and after snapshot reopen.
# ledgr-test-profile: review
testthat::test_that("public membership resolution agrees with prepared views", {
  ledgr_test_claim("LCL-1251", block = "LTB-1250", rule = "contract-availability-provider-and-timing",
    kind = "reference")
  ids <- c("AAA", "BBB", "CCC", "DDD")
  dates <- as.Date("2021-01-04") + 0:8
  sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open", session_open = "14:30:00",
      session_close = "21:00:00", knowledge_time = availability_frozen_at(rep(0L, length(dates))),
      stringsAsFactors = FALSE), venue_id = "SYNTH")
  membership <- data.frame(effective_from = availability_frozen_at(c(1L, 3L, 5L)),
    knowledge_time = availability_frozen_at(c(0L, 2L, 6L)), set_id = c("L1", "P1", "L2"),
    members = I(list(c("AAA", "BBB"), "CCC", c("BBB", "CCC"))), source = "witness", stringsAsFactors = FALSE)
  facts <- ledgr_facts(sessions, ledgr_facts_membership_snapshots(membership, "U", complete = c(TRUE, FALSE, TRUE))
  )
  bars <- do.call(rbind, lapply(ids, function(id) {
    data.frame(ts_utc = as.POSIXct(paste(dates, "21:00:00"), tz = "UTC"), instrument_id = id, open = 100, high = 101,
      low = 99, close = 100, volume = 1000, stringsAsFactors = FALSE) }))
  snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = ids), facts = facts,
    snapshot_id = "witness")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  opened <- ledgr_test_open_duckdb(snapshot$db_path)
  data <- ledgr:::ledgr_availability_provider_data(opened$con, "witness")
  ledgr_test_close_duckdb(opened$con, opened$drv)
  provider <- availability_frozen_build_provider("prepared", data, availability_frozen_provider_config(ids))
  zero <- stats::setNames(numeric(length(ids)), ids)
  cutoffs <- availability_frozen_at(c(6L, 1L, 3L, 6L, 5L, 2L))
  for (i in seq_along(cutoffs)) {
    cutoff <- cutoffs[[i]]
    public <- ledgr_facts_resolve(snapshot, "membership", "U", at = cutoff)
    public_members <- ledgr:::ledgr_availability_stable_ids(
      as.character(public$rows$instrument_id[public$rows$member %in% TRUE]))
    testthat::expect_identical(provider$decision_view(cutoff, zero)$members, public_members)
  }
})

# Seals complete-set and interval membership snapshots to inspect provider ordering.
# ledgr-test-profile: review
testthat::test_that("provider orders members before stable held nonmembers", {
  ledgr_test_claim("LCL-1253", block = "LTB-1252", rule = "contract-availability-context-and-state",
    kind = "reference")
  dates <- as.Date("2020-01-01") + 0:2
  sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open", session_open = "09:30:00",
      session_close = "16:00:00", knowledge_time = as.POSIXct(dates, tz = "UTC") - 1), venue_id = "XNYS")
  member_ids <- c("zeta", "Alpha", "mike", "BRAVO", "alpha2")
  membership_snapshots <- ledgr_facts_membership_snapshots(data.frame(instrument_id = member_ids,
      effective_from = as.POSIXct(dates[[1L]], tz = "UTC"), knowledge_time = as.POSIXct(dates[[1L]], tz = "UTC") - 1,
      set_id = "complete_set"), universe_id = "ordered", complete = TRUE)
  membership_intervals <- ledgr_facts_membership_intervals(data.frame(instrument_id = member_ids,
      effective_from = as.POSIXct(dates[[1L]], tz = "UTC"), knowledge_time = as.POSIXct(dates[[1L]], tz = "UTC") - 1,
      member = TRUE, fact_id = paste0("fact_", c(5L, 3L, 1L, 4L, 2L))), universe_id = "ordered")
  instrument_ids <- c(member_ids, "HOLD_Z", "HOLD_A")
  grid <- expand.grid(instrument_id = instrument_ids, ts_utc = as.POSIXct(paste(dates, "16:00:00"), tz = "UTC"),
    KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
  grid$open <- grid$high <- grid$low <- grid$close <- 100
  grid$volume <- 1000
  views <- lapply(list(membership_snapshots, membership_intervals), function(membership) {
      snapshot <- ledgr_snapshot_from_df(grid, instruments_df = data.frame(instrument_id = instrument_ids),
        facts = ledgr_facts(sessions, membership), price_basis = "split_adjusted")
      on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
      config <- list(data = list(snapshot_id = snapshot$snapshot_id),
        universe = list(instrument_ids = instrument_ids), availability = list(active = TRUE,
          declared_families = c("membership", "sessions"), universe_rule = unclass(ledgr_universe_members("ordered"))
        ))
      provider <- ledgr_availability_provider(get_connection(snapshot), config,
        ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]])
      positions <- stats::setNames(numeric(length(instrument_ids)), instrument_ids)
      positions[c("HOLD_Z", "HOLD_A")] <- 1
      provider$decision_view(as.POSIXct("2020-01-01 16:00:00", tz = "UTC"), positions) })
  expected_members <- c("Alpha", "BRAVO", "alpha2", "mike", "zeta")
  expected_axis <- c(expected_members, "HOLD_A", "HOLD_Z")
  for (view in views) {
    testthat::expect_identical(view$members, expected_members)
    testthat::expect_identical(view$axis, expected_axis)
    testthat::expect_identical(unname(view$member), c(rep(TRUE, length(expected_members)), FALSE, FALSE))
    testthat::expect_identical(unname(view$held), c(rep(FALSE, length(expected_members)), TRUE, TRUE))
  }
})

testthat::test_that("prepared valuation advances finite closes without rescanning prefixes", {
  ledgr_test_claim("LCL-1255", block = "LTB-1254", rule = "contract-availability-valuation",
    kind = "reference")
  pulses <- as.POSIXct(paste(as.Date("2020-01-01") + 0:5, "16:00:00"), tz = "UTC")
  bars_mat <- list(close = rbind(AAA = c(NA, 100, NA, NA, 104, NA), BBB = rep(NA_real_, 6L),
      CCC = c(50, rep(NA_real_, 5L)), DDD = c(NA, NA, 30, NA, NA, 35)))
  state <- ledgr:::ledgr_availability_valuation_state(bars_mat, rownames(bars_mat$close), pulses, 2L)
  first <- state$advance(1L, c("CCC", "AAA", "BBB"))
  testthat::expect_identical(first$reference, c(CCC = 50, AAA = NA_real_, BBB = NA_real_))
  testthat::expect_identical(first$age, c(CCC = 0L, AAA = NA_integer_, BBB = NA_integer_))
  testthat::expect_identical(first$source, c(CCC = "current_close", AAA = "missing", BBB = "missing"))
  testthat::expect_identical(first$source_row, c(CCC = 3L, AAA = 1L, BBB = 2L))
  third <- state$advance(3L, c("AAA", "CCC", "DDD", "BBB"))
  testthat::expect_identical(third$reference, c(AAA = 100, CCC = 50, DDD = 30, BBB = NA_real_))
  testthat::expect_identical(third$age, c(AAA = 1L, CCC = 2L, DDD = 0L, BBB = NA_integer_))
  testthat::expect_identical(third$source,
    c(AAA = "stale_close", CCC = "stale_close", DDD = "current_close", BBB = "missing"))
  fourth <- state$advance(4L, c("AAA", "CCC", "DDD"))
  testthat::expect_identical(fourth$age, c(AAA = 2L, CCC = 3L, DDD = 1L))
  testthat::expect_identical(fourth$permissible, c(AAA = TRUE, CCC = FALSE, DDD = TRUE))
  testthat::expect_identical(fourth$mark, c(AAA = 100, CCC = NA_real_, DDD = 30))
  testthat::expect_identical(fourth$source, c(AAA = "stale_close", CCC = "expired_close", DDD = "stale_close"))
  repeated <- state$advance(4L, "AAA")
  testthat::expect_identical(repeated$age, c(AAA = 2L))
  testthat::expect_identical(as.numeric(repeated$source_ts), as.numeric(pulses[[2L]]))
  ledgr_test_expect_refusal("availability", "valuation_out_of_order", state$advance(3L, "AAA"))
  ledgr_test_expect_refusal("availability", "valuation_duplicate_axis", state$advance(4L, c("AAA", "AAA")))
  ledgr_test_expect_refusal("availability", "valuation_unknown_axis", state$advance(4L, "UNKNOWN"))
  stats <- state$stats()
  testthat::expect_identical(stats$row_index_builds, 1L)
  testthat::expect_identical(stats$row_index_cells, 4L)
  testthat::expect_equal(stats$close_cells_read, 4L * 4L)
  testthat::expect_equal(stats$source_index_lookups, 3L + 4L + 3L + 1L + 2L + 1L)
})

testthat::test_that("seal validates complete sets before bypassing their rows", {
  ledgr_test_claim("LCL-1257", block = "LTB-1256", rule = "contract-snapshot-point-in-time-facts",
    kind = "reference")
  dates <- as.Date("2024-01-02") + 0:1
  ids <- c("AAA", "BBB")
  bars <- expand.grid(instrument_id = ids, ts_utc = dates, KEEP.OUT.ATTRS = FALSE, stringsAsFactors = FALSE)
  bars$open <- bars$high <- bars$low <- bars$close <- 100
  bars$volume <- 1000
  membership <- ledgr_facts_membership_snapshots(data.frame(instrument_id = ids,
      effective_from = as.POSIXct("2024-01-01", tz = "UTC"), knowledge_time = as.POSIXct("2023-12-31", tz = "UTC"),
      source = "vendor"), universe_id = "U", complete = TRUE)
  session_dates <- as.Date("2024-01-01") + 0:3
  weekday <- as.POSIXlt(session_dates)$wday %in% 1:5
  sessions <- ledgr_facts_sessions(data.frame(session_date = session_dates,
      status = ifelse(weekday, "open", "closed"), session_open = ifelse(weekday, "09:30:00", NA_character_),
      session_close = ifelse(weekday, "16:00:00", NA_character_),
      knowledge_time = as.POSIXct("2023-12-01", tz = "UTC")), "XNYS", timezone = "America/New_York")
  snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = ids),
    facts = ledgr_facts(sessions, membership))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  id <- snapshot$snapshot_id
  testthat::expect_true(ledgr:::ledgr_snapshot_validate_availability_for_seal(con, id))
  DBI::dbExecute(con, paste("UPDATE snapshot_membership SET member = FALSE",
      "WHERE snapshot_id = ? AND instrument_id = 'AAA'"), params = list(id))
  ledgr_test_expect_refusal("availability", "seal_set_invalid",
    ledgr:::ledgr_snapshot_validate_availability_for_seal(con, id))
})

# Runs snapshots with normalized and invalid opening timestamps.
# ledgr-test-profile: review
testthat::test_that("opening events preserve normalized timestamp instants", {
  ledgr_test_claim("LCL-1262", block = "LTB-1261", rule = "contract-availability-provider-and-timing",
    kind = "reference")
  instant <- as.POSIXct("2020-01-02 21:34:56", tz = "UTC")
  rows <- ledgr:::ledgr_opening_position_event_rows(run_id = "timestamp-format-oracle", ts_utc = instant,
    positions = c(AAA = 1), cost_basis = c(AAA = 100), event_seq_start = 1L)
  testthat::expect_identical(as.numeric(rows$ts_utc), as.numeric(instant))
  testthat::expect_identical(ledgr:::ledgr_normalize_ts_utc(rows$ts_utc), "2020-01-02T21:34:56Z")
})
