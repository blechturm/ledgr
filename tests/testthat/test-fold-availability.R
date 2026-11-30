# Availability: provider knowledge and opening timing
# (contracts.md#contract-availability-provider-and-timing), context/state
# (contract-availability-context-and-state), targets
# (contract-availability-targets), valuation (contract-availability-valuation),
# affordability (contract-availability-affordability), and durable prefix
# evidence (contract-persistence-fold-evidence).
#
# Reference: exact canonical pin records; fixtures/availability/PROVENANCE.md.
# Invariant: the shared cash, fees and lots checker on every reference run.
# Negative: literal refusal messages/classes, unwind order and rollback.
#
# Not tested here: worker transport, walk-forward orchestration, terminal
# recovery, public explanation readers, seal validation, or the full provider
# signature matrix. Their smallest old carriers remain in the retirement map.

# Reads and closes one already-built odd-input snapshot's reference run.
# No fixture or expected values are constructed here. Each caller below
# builds its own fact-specific input inside its block.
availability_recorded_tables <- function(snapshot, experiment, run_id, seed) {
  bt <- ledgr_run(experiment, run_id = run_id, seed = seed)
  on.exit(close(bt), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  list(fills = as.data.frame(ledgr_results(bt, "fills")),
    ledger = as.data.frame(ledgr_results(bt, "ledger")),
    equity = as.data.frame(ledgr_results(bt, "equity")),
    diagnostics = as.data.frame(ledgr_results(bt, "diagnostics")),
    completion = DBI::dbGetQuery(con, "SELECT * FROM run_completion WHERE run_id = ?", params = list(run_id)))
}

availability_expect_record <- function(run, workload, opening_cash = 10000) {
  files <- c(fills = "fills", ledger = "ledger_events", equity = "equity_curve",
    diagnostics = "run_diagnostics", completion = "run_completion")
  files <- files[names(files) %in% names(run)]
  for (table in names(files)) {
    frozen <- ledgr_test_frozen("availability", paste0(workload, "-", files[[table]], ".csv"))
    testthat::expect_identical(ledgr_test_canonical(run[[table]], names(frozen)), frozen, label = paste(workload, table))
  }
  testthat::expect_identical(ledgr_test_invariant_violations(run, opening_cash), character())
}

# This fact-specific durable reference measured 2.24 s locally; review
# preserves its full trace without spending the fold layer's fast budget.
# ledgr-test-profile: review
testthat::test_that("empty decision domains retain their portfolio rows and reentry restores asset defaults", {
  ledgr_test_claim("LCL-0750", block = "LTB-0750", rule = "contract-availability-context-and-state",
    kind = "reference", faults = c("empty_domain_row_dropped", "state_not_aligned", "context_lost_at_growth",
      "decision_order_run_axis", "mark_metadata", "cost_columns_short", "targets_wrong_refusal",
      "sizing_skip_recorded", "batch_fault", "fault_before_append"))
  # s4_state_context's one odd membership sequence, built here rather than
  # made a suite fixture: A/B -> B -> empty -> A/C, ten declared sessions.
  dates <- as.Date("2020-01-01") + 0:9
  at <- as.POSIXct(paste(dates, "16:00:00"), tz = "UTC")
  closes <- list(A = 10 + (1:10) / 10, B = 20 + (1:10) / 5, C = 30 - (1:10) / 10,
    D = 40 + (1:10) / 4, E = 50 - (1:10) / 5)
  bars <- do.call(rbind, lapply(names(closes), function(id) data.frame(ts_utc = at, instrument_id = id,
    open = closes[[id]], high = closes[[id]] + 1, low = closes[[id]] - 1, close = closes[[id]], volume = 1000)))
  effective <- as.POSIXct(dates[c(1L, 3L, 4L, 6L)], tz = "UTC")
  membership <- ledgr_facts_membership_snapshots(data.frame(effective_from = effective,
    knowledge_time = effective - 7 * 3600, set_id = c("S1", "S3", "S4", "S6"),
    members = I(list(c("A", "B"), "B", character(), c("A", "C"))), source = "s4"), "U")
  sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open", session_open = "09:30:00",
    session_close = "16:00:00", knowledge_time = as.POSIXct(dates, tz = "UTC") - 1), "XNYS")
  snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(closes)),
    facts = ledgr_facts(sessions, membership), price_basis = "split_adjusted", snapshot_id = "s4_state_context",
    db_path = ledgr_test_fresh_path("state-context"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    cnt <- ctx$state$cnt
    ledgr_strategy_result(ctx$hold(), n = ctx$state$n + 1L, cnt = cnt + 1,
      intent_reason = sprintf("n=%d;%s", ctx$state$n, paste(names(cnt), cnt, sep = "=", collapse = ",")))
  }
  experiment <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 10000),
    cost_model = ledgr_cost_zero(), universe = ledgr_universe_members("U"),
    portfolio_state = list(n = 0L), asset_state = list(cnt = 0))
  run <- availability_recorded_tables(snapshot, experiment, "s4-s4_state_context", 21L)
  availability_expect_record(run, "s4_state_context")
})

testthat::test_that("affordability accepts generators before stable identifier ordered purchases", {
  ledgr_test_claim("LCL-0751", block = "LTB-0751", rule = "contract-availability-affordability",
    kind = "reference", faults = "afford_axis_order")
  frozen <- ledgr_test_frozen("availability", "affordability.csv")
  got <- frozen
  axis <- c("ZETA", "alpha", "Beta", "B10", "B9", "caf\u00e9", "CAFE", "a")
  for (case in unique(frozen$case)) {
    r <- which(frozen$case == case)
    a <- frozen[r, ]
    out <- ledgr:::ledgr_plan_affordability(as.numeric(a$cash_delta), as.logical(a$blocked), as.logical(a$generator),
      a$instrument_id, as.numeric(a$cash[[1L]]), ledgr:::ledgr_plan_id_perm(axis), as.integer(a$pos))
    got$accepted[r] <- as.character(out$accepted)
    got$insufficient[r] <- as.character(out$insufficient)
    got$final_cash[r] <- sprintf("%.17g", out$final_cash)
  }
  testthat::expect_identical(got, frozen)
})

testthat::test_that("restricted and nonmember targets refuse exposure changes with their domain conditions", {
  ledgr_test_claim("LCL-0752", block = "LTB-0752", rule = "contract-availability-targets", kind = "negative")
  view <- list(member = c(MEMBER = TRUE, A = FALSE, B = TRUE),
    target_restricted = c(MEMBER = FALSE, A = FALSE, B = TRUE))
  current <- c(MEMBER = 0, A = 10, B = 4)
  testthat::expect_invisible(ledgr:::ledgr_availability_validate_strategy_targets(c(MEMBER = 2, A = 5, B = 0), current, view))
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
    kind = "reference", faults = c("execution_view_fixed", "decision_on_run_axis", "decision_order_run_axis",
      "outside_context_actionable", "reused_lookup", "marks_from_close", "mark_metadata", "fill_price_ulp",
      "drop_hold", "cost_columns_short", "targets_wrong_refusal", "sizing_skip_recorded", "context_lost_at_growth",
      "stale_risk_rows_dropped", "reasons_not_defaulted", "worker_capacity_lowered", "batch_fault", "fault_before_append"))
  dates <- as.Date("2020-01-01") + 0:9
  at <- function(k, time = "16:00:00") as.POSIXct(paste(dates[k], time), format = "%Y-%m-%d %H:%M:%S", tz = "UTC")
  for (workload in c("s4_halt", "s4_membership", "s4_stale_facts")) {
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
    snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(closes)), facts = facts,
      price_basis = "split_adjusted", db_path = ledgr_test_fresh_path(workload), snapshot_id = workload)
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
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
    experiment <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero(),
      universe = if (workload == "s4_membership") ledgr_universe_members("U") else NULL,
      valuation_policy = if (workload == "s4_stale_facts") ledgr_valuation_stale(2L) else NULL)
    run <- availability_recorded_tables(snapshot, experiment, paste0("s4-", workload), 21L)
    availability_expect_record(run, workload)
    ledgr_snapshot_close(snapshot)
  }
})

# Three twenty-session cases share their input shape in this block; each
# distinct policy/risk strategy executes afresh and checks its own record.
# ledgr-test-profile: review
testthat::test_that("stale risk caps and valuation stops preserve the recorded marks and economic prefixes", {
  ledgr_test_claim("LCL-0756", block = "LTB-0756", rule = "contract-availability-valuation", kind = "reference",
    faults = c("affected_contribution_dropped", "stop_affected_unspecified", "zv_valued_prefix_reported",
      "risk_not_applied", "implicit_row_old_rule", "stale_risk_rows_dropped", "reasons_not_defaulted",
      "drop_hold", "fill_price_ulp", "targets_wrong_refusal", "cost_columns_short", "sizing_skip_recorded",
      "mark_metadata", "marks_from_close", "worker_capacity_lowered", "batch_fault", "fault_before_append"))
  dates <- as.Date("2020-01-01") + 0:19
  k <- seq_along(dates)
  closes <- list(A = 30 * (1 + 0.02 * sin(k)), B = 45 * (1 + 0.02 * sin(k + 1)), C = 12 * (1 + 0.02 * sin(k + 2)))
  for (workload in c("s3_stop_refuse", "s3_stale_reduction", "s3_risk_mark_never")) {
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
    snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(closes)),
      facts = ledgr_facts(sessions), price_basis = "split_adjusted", snapshot_id = workload,
      db_path = ledgr_test_fresh_path("valuation-stop"))
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    strategy <- function(ctx, params) {
      target <- ctx$hold()
      if (substr(ctx$ts_utc, 1L, 10L) == "2020-01-02") target[c("A", "B")] <- 10
      if (workload == "s3_stale_reduction" && substr(ctx$ts_utc, 1L, 10L) == "2020-01-08") target[["B"]] <- 200
      if (workload == "s3_risk_mark_never" && substr(ctx$ts_utc, 1L, 10L) == "2020-01-03") target[["C"]] <- 5
      target
    }
    experiment <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 10000, date = dates[[1L]]),
      cost_model = ledgr_cost_zero(),
      valuation_policy = if (workload == "s3_stop_refuse") ledgr_valuation_stale(2L, exhausted = "refuse") else
        ledgr_valuation_stale(if (workload == "s3_stale_reduction") 3L else 2L, exhausted = "freeze"),
      risk_chain = if (workload == "s3_stale_reduction") ledgr_risk_max_weight(0.3) else ledgr_risk_none())
    run <- availability_recorded_tables(snapshot, experiment, paste0("s3-", workload), 11L)
    availability_expect_record(run, workload)
    ledgr_snapshot_close(snapshot)
  }
})

# The recorded error-unwind workload needs a durable run to prove rollback.
# ledgr-test-profile: review
testthat::test_that("strategy errors wrap after cleanup and roll back the complete invocation", {
  ledgr_test_claim("LCL-0757", block = "LTB-0757", rule = "contract-persistence-fold-evidence",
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

# This reference is shared by the invariant and changed-data pair below;
# the scenario needs several durable runs and its cold reference is 1.77 s.
# ledgr-test-profile: review
testthat::test_that("cash generating reductions fund only the purchases accepted in the recorded run", {
  ledgr_test_claim("LCL-0758", block = "LTB-0758", rule = "contract-availability-affordability",
    kind = "reference", faults = "afford_generators_last")
  availability_expect_record(ledgr_test_reference("availability_cash"), "tight_cash", 100)
})

# Shares the durable scenario in the review lane, including when run alone.
# ledgr-test-profile: review
testthat::test_that("a cash constrained run conserves cash reconciles fees and keeps positions equal to lots", {
  ledgr_test_claim("LCL-0759", block = "LTB-0759", rule = "contract-availability-affordability", kind = "invariant")
  testthat::expect_identical(ledgr_test_invariant_violations(ledgr_test_reference("availability_cash"), 100), character())
})

# The perturbed-data run is separate from the cached reference run.
# ledgr-test-profile: review
testthat::test_that("later price changes leave earlier cash constrained decisions and economics unchanged", {
  ledgr_test_claim("LCL-0760", block = "LTB-0760", rule = "contract-availability-provider-and-timing", kind = "invariant")
  testthat::expect_identical(ledgr_test_lookahead_violations("availability_cash",
    as.POSIXct("2021-01-08", tz = "UTC")), character())
})
