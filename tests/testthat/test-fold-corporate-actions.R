# Fold corporate actions: entitlement binding
# (contracts.md#contract-persistence-fold-evidence), cash posting, scheduled
# dispositions, unsupported quantities and their refusals
# (#contract-result-corporate-actions), the clock refusals
# (#contract-snapshot-point-in-time-facts), the non-finite posting refusal
# (#contract-execution-accounting-events), the pending entitlements of a
# carried opening (#contract-execution-walk-forward-folds), and the compiled
# selector's event-kind refusal (#contract-execution-compiled-accounting).
#
# Reference: the pin's recorded outcomes of its corporate-action workloads
# (fixtures/corporate-actions/, PROVENANCE.md there), each rebuilt in its
# block from the workload's definition and compared exactly, as canonical
# text.
# Invariant: the shared checker's rules on every reference run that returns
# a backtest, and the shared lookahead checker on each of those runs
# (#contract-execution-decision-and-fill-contexts).
# Negative: contracted refusals, class and literal message (from contracts.md,
# a pin gate record or the pin's recorded refusal,
# fixtures/corporate-actions/refusals.csv), with nothing posted.
#
# Not tested here: terminal outcomes and valuation (the finalisation topic),
# the corporate-action summary, composition report, fidelity and print output
# (the result-reader topics), sealing of facts (the snapshot topics),
# walk-forward orchestration, and the lot kernel's DISPOSITION rows (the
# fold-accounting topic).
# Session k of the pin's calendar from 2020-01-01
# (dev/lean_core/parity/loop_workloads_slice4.R) at a time of day.
ca_day <- function(k) as.Date("2020-01-01") + k - 1L
ca_at <- function(k, time = "16:00:00") as.POSIXct(paste(ca_day(k), time), tz = "UTC")
ca_iso <- function(k) format(ca_at(k), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
# The pin's closes on ten sessions; NA means no bar.
ca_closes <- function(kind = "s4") {
  k <- 1:10
  switch(kind,
    s4 = list(A = 30 + k / 4, B = 45 - k / 5, C = 12 + (k %% 3)),
    facts = list(A = 10 + k / 10, B = 20 + k / 5, C = 30 - k / 10, D = 40 + k / 4, E = 50 - k / 5))
}
# A sealed snapshot of those closes (one bar per session at 16:00, open =
# close, high and low one away) and facts, on a fresh path deleted when
# `envir` exits.
ca_bars <- function(closes) {
  do.call(rbind, lapply(names(closes), function(id) {
    k <- which(!is.na(closes[[id]]))
    data.frame(ts_utc = ca_at(k), instrument_id = id, open = closes[[id]][k], high = closes[[id]][k] + 1,
               low = closes[[id]][k] - 1, close = closes[[id]][k], volume = 1000)
  }))
}
ca_snapshot <- function(name, closes, facts = NULL, envir = parent.frame()) {
  path <- ledgr_test_fresh_path(name, envir = envir)
  ledgr_snapshot_close(ledgr_snapshot_from_df(ca_bars(closes), instruments_df = data.frame(instrument_id = names(closes)),
    facts = facts, price_basis = "split_adjusted", db_path = path, snapshot_id = name))
  path
}
# An open declared calendar of ten sessions, known the second before each day.
ca_sessions <- function() {
  d <- ca_day(1:10)
  ledgr_facts_sessions(data.frame(session_date = d, status = "open", session_open = "09:30:00", session_close = "16:00:00",
    knowledge_time = as.POSIXct(d, tz = "UTC") - 1), venue_id = "XNYS")
}
# One corporate-action fact (the pin's s4_action): entitlement, effective and
# knowledge clocks by session (NA: no clock; known = 0: an hour before the
# first session); an incomplete fact carries a refusal reason.
ca_action <- function(id, subtype, parent, entitle = NA, effective = NA, known = 0L, cash = NA_real_, complete = TRUE) {
  at <- function(k) if (is.na(k)) as.POSIXct(NA, tz = "UTC") else if (k == 0L) ca_at(1L) - 3600 else ca_at(k)
  data.frame(fact_id = id, subtype = subtype, parent_instrument_id = parent, entitlement_time = at(entitle),
    effective_time = at(effective), knowledge_time = at(known), complete = complete,
    refusal_reason = if (complete) NA_character_ else "unverified", provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = cash, gross_cash_validated = !is.na(cash), recipient_identity_validated = FALSE,
    recipient_quantity_validated = FALSE, source = "s4")
}
ca_div <- function(id, parent, entitle, effective, cash = 0.5, known = 0L) {
  ca_action(id, "ordinary_cash_dividend", parent, entitle, effective, known, cash)
}
ca_facts <- function(acts, sessions = FALSE) {
  f <- ledgr_facts_equity_corporate_actions(acts)
  if (sessions) ledgr_facts(ca_sessions(), f) else ledgr_facts(f)
}
# A fact with acquisition terms (the pin's s4_acq), entitled and effective at
# the close of `day` (a dividend effective `effective`), known before the
# first session.
ca_acq <- function(id, subtype, parent, day, cash = NA_real_, recipient = NA_character_, ratio = NA_real_, effective = day) {
  data.frame(fact_id = id, subtype = subtype, parent_instrument_id = parent, entitlement_time = ca_at(day),
    effective_time = ca_at(effective), knowledge_time = ca_at(1L) - 3600, complete = TRUE, provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = cash, gross_cash_validated = !is.na(cash), recipient_instrument_id = recipient,
    recipient_identity_validated = !is.na(recipient), recipient_quantity_per_parent_unit = ratio,
    recipient_quantity_validated = !is.na(ratio), source = "s4")
}
ca_acq_facts <- function() {
  ledgr_facts(ca_sessions(), ledgr_facts_equity_corporate_actions(rbind(
    ca_acq("a1", "cash_acquisition", "A", 5L, cash = 12),
    ca_acq("a2", "stock_acquisition", "B", 5L, recipient = "E", ratio = 0.5),
    ca_acq("a3", "mixed_acquisition", "C", 6L, cash = 5, recipient = "E", ratio = 0.2),
    ca_acq("a4", "spin_off", "D", 6L, recipient = "E", ratio = 0.1))))
}
# Holds, except the named targets on the listed sessions: plan(day, targets, ...).
ca_strategy <- function(...) {
  steps <- list(...)
  plan <- list()
  for (i in seq_len(length(steps) / 2L)) plan[[ca_iso(steps[[2L * i - 1L]])]] <- steps[[2L * i]]
  function(ctx, params) {
    target <- ctx$hold()
    step <- plan[[ctx$ts_utc]]
    if (!is.null(step)) for (id in intersect(names(step), names(target))) target[[id]] <- step[[id]]
    target
  }
}
# The slice-4 experiment: zero costs, an opening of cash and positions.
ca_experiment <- function(strategy, positions = NULL, cost_basis = NULL, cash = 1e4, ...) function(snapshot) {
  ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = cash, positions = positions, cost_basis = cost_basis),
                   cost_model = ledgr_cost_zero(), ...)
}
ca_a10 <- function(...) ca_experiment(ca_strategy(...), positions = c(A = 10), cost_basis = c(A = 28))
# The pin's workloads used here (loop_workloads_slice4.R): closes, facts,
# experiment and opening cash; run ID "s4-<name>", seed 21.
ca_mixed_ids <- sprintf("M%d", 1:8)
ca_workloads <- list(
  # Eight holdings with a dividend each on session 3 (one block of eight
  # rows beside that pulse's fills), single dividends on sessions 4, 5, 7
  # and 8 (the capture grows past its four slots), fills decided on sessions
  # 2, 3 and 6, and a dividend on session 9, after the last fill.
  s4_dividend_mixed = function() list(
    closes = stats::setNames(lapply(1:8, function(k) 20 + k + (1:10) / 5), ca_mixed_ids),
    facts = ca_facts(rbind(do.call(rbind, lapply(1:8, function(k) ca_div(paste0("d3-", k), ca_mixed_ids[[k]], 3L, 5L, cash = k / 10))),
      ca_div("d4", "M1", 4L, 6L), ca_div("d5", "M2", 5L, 6L), ca_div("d7", "M3", 7L, 8L), ca_div("d8", "M4", 8L, 9L),
      ca_div("d9", "M5", 9L, 10L))),
    experiment = ca_experiment(ca_strategy(2L, c(M6 = 4), 3L, c(M1 = 14, M7 = 2), 6L, c(M2 = 0, M8 = 15)),
      positions = stats::setNames(rep(10, 8L), ca_mixed_ids), cost_basis = stats::setNames(rep(20, 8L), ca_mixed_ids),
      cash = 1e5), opening_cash = 1e5),
  s4_dividend = function() list(closes = ca_closes(), facts = ca_facts(ca_div("d1", "A", 3L, 6L)),
    experiment = ca_a10(4L, c(A = 15))),
  s4_dividend_bought = function() list(closes = ca_closes(), facts = ca_facts(ca_div("d1", "B", 4L, 7L, 1.25)),
    experiment = ca_experiment(ca_strategy(1L, c(B = 20), 8L, c(B = 0)))),
  s4_dividend_sessions = function() list(closes = ca_closes(),
    facts = ca_facts(rbind(ca_div("d0", "A", 1L, 2L, 0.25), ca_div("d1", "A", 3L, 5L)), sessions = TRUE),
    experiment = ca_a10(2L, c(A = 12))),
  s4_dividend_skip = function() list(closes = ca_closes(), facts = ca_facts(ca_div("d1", "A", 5L, 6L), sessions = TRUE),
    experiment = ca_experiment(ca_strategy(2L, c(B = 4), 8L, c(A = 0)), positions = c(A = 10), cost_basis = c(A = 28),
      schedule = ledgr_schedule_dates(ca_day(c(2L, 8L))))),
  s4_dividend_next_open = function() list(closes = ca_closes(), facts = ca_facts(ca_div("d1", "A", 3L, 6L)),
    experiment = ca_experiment(ca_strategy(), positions = c(A = 10), cost_basis = c(A = 28),
      corporate_action_policy = ledgr_corporate_actions(cash_posting = "next_open"))),
  s4_dividend_late = function() list(closes = ca_closes(), facts = ca_facts(ca_div("d1", "A", 3L, 6L, known = 5L)),
    experiment = ca_a10()),
  s4_dividend_unheld = function() list(closes = ca_closes(),
    facts = ca_facts(rbind(ca_div("d1", "A", 3L, 6L), ca_div("d2", "C", 3L, 6L, 2))), experiment = ca_a10()),
  # B disposed on session 4 and bought back (6) that pulse: its session-5
  # dividend binds 0, not 6; C disposed on session 7, a skipped decision
  # pulse: its session-8 dividend binds 0, not 10.
  s4_bound_dispose = function() list(closes = ca_closes("facts"),
    facts = ledgr_facts(ca_sessions(), ledgr_facts_equity_corporate_actions(rbind(
      ca_acq("a1", "cash_acquisition", "B", 4L, cash = 25),
      ca_acq("d1", "ordinary_cash_dividend", "B", 5L, cash = 1, effective = 6L),
      ca_acq("a2", "cash_acquisition", "C", 7L, cash = 25),
      ca_acq("d2", "ordinary_cash_dividend", "C", 8L, cash = 1, effective = 9L)))),
    experiment = ca_experiment(ca_strategy(4L, c(B = 6)), positions = c(B = 10, C = 10), cost_basis = c(B = 20, C = 30),
      schedule = ledgr_schedule_dates(ca_day(1:10)[-7L]))),
  s4_acq_held = function() list(closes = ca_closes("facts"), facts = ca_acq_facts(),
    experiment = ca_experiment(ca_strategy(7L, c(E = 3)), positions = c(A = 10, B = 10, C = 10, D = 10),
      cost_basis = c(A = 10, B = 20, C = 30, D = 40))),
  s4_acq_unheld = function() list(closes = ca_closes("facts"), facts = ca_acq_facts(),
    experiment = ca_experiment(ca_strategy(2L, c(E = 5)))),
  s4_acq_fills = function() list(closes = ca_closes("facts"),
    facts = ledgr_facts(ca_sessions(), ledgr_facts_equity_corporate_actions(ca_acq("a1", "cash_acquisition", "A", 5L, cash = 12))),
    experiment = ca_experiment(ca_strategy(2L, c(A = 14), 6L, c(B = 5)), positions = c(A = 10), cost_basis = c(A = 10))),
  s4_cash_refused = function() list(closes = ca_closes(), facts = ca_facts(ca_div("d1", "A", 3L, 6L)),
    experiment = ca_experiment(ca_strategy(), positions = c(A = 10), cost_basis = c(A = 28),
      corporate_action_policy = ledgr_corporate_actions(cash_amount = "refuse"))),
  s4_quantity_refused = function() list(closes = ca_closes(), facts = ca_facts(ca_action("q1", "stock_split", "A", 3L, 4L)),
    experiment = ca_experiment(ca_strategy(), positions = c(A = 10), cost_basis = c(A = 28),
      corporate_action_policy = ledgr_corporate_actions(unsupported_quantity = "refuse"))),
  s4_cash_quantity_refused = function() list(closes = ca_closes(),
    facts = ca_facts(rbind(ca_div("d1", "A", 4L, 6L), ca_action("q1", "stock_split", "B", 3L, 4L))),
    experiment = ca_experiment(ca_strategy(), positions = c(A = 10, B = 5), cost_basis = c(A = 28, B = 47),
      corporate_action_policy = ledgr_corporate_actions_strict())),
  s4_quantity_reported = function() list(closes = ca_closes(),
    facts = ca_facts(rbind(ca_action("s1", "spin_off", "A", 3L, 4L),
      ca_action("i1", "ordinary_cash_dividend", "B", 3L, 5L, cash = 1, complete = FALSE),
      ca_action("u1", "rights_issue", "C", 4L, 6L), ca_action("u2", "rights_issue", "A", 5L))),
    experiment = ca_experiment(ca_strategy(5L, c(A = 12)), positions = c(A = 10, B = 5, C = 8),
      cost_basis = c(A = 28, B = 47, C = 12))),
  s4_clock_missing = function() list(closes = ca_closes(),
    facts = ca_facts(ca_action("c1", "ordinary_cash_dividend", "A", known = 4L, cash = 0.5)), experiment = ca_a10()),
  s4_entitlement_missing = function() list(closes = ca_closes(), facts = ca_facts(ca_div("e1", "A", NA, 5L)),
    experiment = ca_a10()),
  s4_cash_overflow = function() list(closes = ca_closes(), facts = ca_facts(ca_div("d1", "A", 3L, 6L, 1e308)),
    experiment = ca_a10()),
  # A carried test window: A has no bars on sessions 2-6; a dividend of 0.5
  # entitled on session 3, paid on 7 and known on 6 is carried as bound for 7
  # units (not the 10 held); the window opens on session 5 holding A in two
  # FIFO lots (4 at 20, 6 at 40), frozen, and sells 5 A on session 8.
  s4_carried = function() {
    closes <- ca_closes()
    closes$A[2:6] <- NA
    act <- data.frame(fact_id = "div-1", subtype = "ordinary_cash_dividend", parent_instrument_id = "A",
      entitlement_time = ca_at(3L), effective_time = ca_at(7L), knowledge_time = ca_at(6L), complete = TRUE,
      provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 0.5, gross_cash_validated = TRUE,
      recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE, source = "s4")
    strategy <- function(ctx, params) {
      target <- ctx$hold()
      if (ctx$ts_utc == "2020-01-08T16:00:00Z") target[["A"]] <- 5
      list(targets = target, intent_reason = paste(ctx$entry_price[["A"]], ctx$bars_since_entry[["A"]], sep = ":"))
    }
    list(closes = closes, facts = ledgr_facts(ca_sessions(), ledgr_facts_equity_corporate_actions(act)),
      experiment = function(snapshot) {
        fact <- DBI::dbGetQuery(get_connection(snapshot), "SELECT fact_id FROM snapshot_equity_corporate_actions")$fact_id[[1L]]
        experiment <- ca_experiment(strategy, positions = c(A = 10), cost_basis = c(A = 32),
          valuation_policy = ledgr_valuation_stale(1L, exhausted = "freeze"))(snapshot)
        opening <- ledgr_opening(1e4, date = ca_at(5L), positions = c(A = 10), cost_basis = c(A = 32))
        opening$carried <- list(lots = list(instrument_id = c("A", "A"), qty = c(4, 6), price = c(20, 40)), frozen = "A",
          position_facts = list(instrument_id = "A", entry_at = ca_iso(1L), exit_at = ""),
          pending = data.frame(fact_id = fact, quantity = 7, posting_ts_utc = ca_iso(3L)))
        ledgr_walk_forward_experiment_with_opening(experiment, opening)
      })
  }
)
# A run's store tables, ordered as the pin recorded them, and its fills when
# the run returned a backtest.
ca_tables <- function(snapshot, run_id, bt = NULL) {
  con <- get_connection(snapshot)
  q <- function(sql) DBI::dbGetQuery(con, sql, params = list(run_id))
  diagnostics <- as.data.frame(ledgr_diagnostic_decode(con, run_id))
  list(
    ledger = q("SELECT * FROM ledger_events WHERE run_id = ? ORDER BY event_seq"),
    equity = q("SELECT * FROM equity_curve WHERE run_id = ? ORDER BY ts_utc"),
    completion = q("SELECT * FROM run_completion WHERE run_id = ?"),
    diagnostics = diagnostics[order(diagnostics$diagnostic_seq), , drop = FALSE],
    runs = q("SELECT run_id, status, error_msg FROM runs WHERE run_id = ?"),
    telemetry = q("SELECT run_id, status, pulse_count, decision_pulse_count, scheduled_skip_count FROM run_telemetry WHERE run_id = ?"),
    fills = if (!is.null(bt)) as.data.frame(ledgr_results(bt, "fills"))
  )
}
# Runs one opened experiment: its tables and its condition, if any.
ca_invoke <- function(snapshot, experiment, run_id) {
  bt <- NULL
  condition <- tryCatch({
    bt <- ledgr_run(experiment, run_id = run_id, seed = 21L)
    NULL
  }, error = identity)
  if (!is.null(bt)) on.exit(close(bt), add = TRUE)
  c(ca_tables(snapshot, run_id, bt), list(condition = condition))
}
# Builds a workload's snapshot and runs it once.
ca_run <- function(name) {
  w <- ca_workloads[[name]]()
  snapshot <- ledgr_snapshot_open(ca_snapshot(name, w$closes, w$facts), name)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  run <- ca_invoke(snapshot, w$experiment(snapshot), paste0("s4-", name))
  run$opening_cash <- w$opening_cash %||% 1e4
  run
}
# A0 canonical text: ledgr_test_canonical() with text escaped as the pin's
# records escape it (backslash, newline, carriage return).
ca_canonical <- function(df, columns) {
  out <- ledgr_test_canonical(df, columns)
  text <- vapply(df[columns], is.character, logical(1))
  out[text] <- lapply(out[text], function(x) {
    gsub("\r", "\\r", gsub("\n", "\\n", gsub("\\", "\\\\", x, fixed = TRUE), fixed = TRUE), fixed = TRUE)
  })
  out
}
# A frozen table's rows for one workload.
ca_frozen <- function(table, workload) {
  frozen <- ledgr_test_frozen("corporate-actions", paste0(table, ".csv"))
  frozen <- frozen[frozen$workload == workload, setdiff(names(frozen), "workload"), drop = FALSE]
  rownames(frozen) <- NULL
  frozen
}
# The routine diagnostic rows the extraction drops: the affordability
# reconciliation and a clean decision (decision_recorded on a current close of
# age 0).
ca_routine <- function(d) d$reason_code %in% "affordability_reconciled" |
  (d$reason_code %in% "decision_recorded" & d$mark_source %in% "current_close" & d$mark_age %in% 0L)
# Compares a run's tables exactly with the pin's; diagnostics drop the
# routine rows. Then the shared checker's rules,
# when the run returned a backtest.
ca_expect_pin <- function(run, workload, tables = c("ledger", "equity", "completion", "diagnostics", "runs", "telemetry")) {
  for (table in tables) {
    frozen <- ca_frozen(table, workload)
    got <- run[[table]]
    if (identical(table, "diagnostics")) got <- got[!ca_routine(got), , drop = FALSE]
    testthat::expect_identical(ca_canonical(got, names(frozen)), frozen, label = paste(workload, table))
  }
  if (!is.null(run$fills)) {
    testthat::expect_identical(ledgr_test_invariant_violations(run, run$opening_cash), character(), label = workload)
  }
}
testthat::test_that("cash dividends bind the holding before entitlement and post their gross cash once, as the capture grows", {
  ledgr_test_claim("LCL-0815", block = "LTB-0815", rule = "contract-persistence-fold-evidence", kind = "reference",
                   faults = c("batch_fault", "capture_lost_at_growth", "captured_row_dropped",
                              "captured_row_duplicated", "context_lost_at_growth", "cost_columns_short", "drop_hold",
                              "entitlement_bound_after_fills", "fault_before_append", "fill_price_ulp",
                              "post_cash_not_installed", "post_omitted", "sizing_skip_recorded",
                              "targets_wrong_refusal", "worker_capacity_lowered"))
  ca_expect_pin(ca_run("s4_dividend_mixed"), "s4_dividend_mixed")
})
# Seven durable runs on seven snapshots.
# ledgr-test-profile: review
testthat::test_that("each posting clock posts at its recorded pulse: effective close, next open, late knowledge, a skipped decision pulse", {
  ledgr_test_claim("LCL-0816", block = "LTB-0816", rule = "contract-result-corporate-actions", kind = "reference")
  for (name in c("s4_dividend", "s4_dividend_bought", "s4_dividend_sessions", "s4_dividend_skip", "s4_dividend_next_open",
                 "s4_dividend_late", "s4_dividend_unheld")) {
    ca_expect_pin(ca_run(name), name)
  }
})
# One durable run.
# ledgr-test-profile: review
testthat::test_that("an entitlement binds after the pulse's dispositions and before its fills", {
  ledgr_test_claim("LCL-0817", block = "LTB-0817", rule = "contract-persistence-fold-evidence", kind = "reference",
                   faults = "disposition_skipped")
  ca_expect_pin(ca_run("s4_bound_dispose"), "s4_bound_dispose")
})
# Three durable runs on three snapshots.
# ledgr-test-profile: review
testthat::test_that("held acquisitions dispose at their marks, security legs and spin-offs stay report-only, and unheld facts post nothing", {
  ledgr_test_claim("LCL-0818", block = "LTB-0818", rule = "contract-result-corporate-actions", kind = "reference")
  for (name in c("s4_acq_held", "s4_acq_unheld", "s4_acq_fills")) ca_expect_pin(ca_run(name), name)
})
# Four durable runs on four snapshots.
# ledgr-test-profile: review
testthat::test_that("a refused cash amount or unsupported quantity stops typed before posting, and report_only leaves the account unchanged", {
  ledgr_test_claim("LCL-0819", block = "LTB-0819", rule = "contract-result-corporate-actions", kind = "reference")
  for (name in c("s4_cash_refused", "s4_quantity_refused", "s4_cash_quantity_refused", "s4_quantity_reported")) {
    ca_expect_pin(ca_run(name), name)
  }
})
# One durable run of a carried test window.
# ledgr-test-profile: review
testthat::test_that("a carried opening keeps its lots and posts its pending entitlement at the recorded quantity and instant", {
  ledgr_test_claim("LCL-0820", block = "LTB-0820", rule = "contract-execution-walk-forward-folds", kind = "reference",
                   faults = c("reused_lookup", "wrong_origin"))
  ca_expect_pin(ca_run("s4_carried"), "s4_carried")
})
# A run that refuses: its recorded condition (class chain and message) and
# its store, with nothing posted.
ca_expect_refused <- function(name) {
  run <- ca_run(name)
  recorded <- ca_frozen("conditions", name)
  testthat::expect_identical(paste(class(run$condition), collapse = "/"), recorded$class, label = name)
  testthat::expect_identical(conditionMessage(run$condition), recorded$message, label = name)
  ca_expect_pin(run, name, c("ledger", "equity", "completion", "runs"))
}
# Two durable runs on two snapshots.
# ledgr-test-profile: review
testthat::test_that("a knowable fact without an event clock, or an effect without an entitlement clock, refuses and posts nothing", {
  ledgr_test_claim("LCL-0821", block = "LTB-0821", rule = "contract-snapshot-point-in-time-facts", kind = "negative")
  ca_expect_refused("s4_clock_missing")
  ca_expect_refused("s4_entitlement_missing")
})
# One durable run.
# ledgr-test-profile: review
testthat::test_that("a dividend whose cash delta overflows refuses as a non-finite accounting event and posts nothing", {
  ledgr_test_claim("LCL-0826", block = "LTB-0826", rule = "contract-execution-accounting-events", kind = "negative")
  ca_expect_refused("s4_cash_overflow")
})
# One one-candidate sweep.
# ledgr-test-profile: review
testthat::test_that("the compiled spot-FIFO selector refuses a plan with a cash posting", {
  ledgr_test_claim("LCL-0822", block = "LTB-0822", rule = "contract-execution-compiled-accounting", kind = "negative",
                   faults = "compiled_event_kinds_skipped")
  snapshot <- ledgr_snapshot_open(ca_snapshot("s5_compiled_event_kinds", ca_closes(), ca_facts(ca_div("s5-div", "A", 3L, 6L))),
                                  "s5_compiled_event_kinds")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  buy <- function(ctx, params) {
    target <- ctx$hold()
    target[["A"]] <- 2
    target
  }
  experiment <- ca_experiment(buy, positions = c(A = 3), cost_basis = c(A = 28))(snapshot)
  refused <- tryCatch(ledgr_sweep(experiment, ledgr_grid_named(a = list(strategy = list(k = 1L))), seed = 5L,
                                  compiled_accounting_model = "spot_fifo", stop_on_error = TRUE), error = identity)
  # The pin's escaped condition, extracted once in fold-entry's fixtures.
  recorded <- ledgr_test_frozen("fold-entry", "compiled-refusals.csv")
  recorded <- recorded[recorded$workload == "s5_compiled_event_kinds" & recorded$form == "stop_on_error", ]
  testthat::expect_s3_class(refused, "ledgr_compiled_spot_fifo_unavailable")
  testthat::expect_identical(paste(setdiff(class(refused), c("rlang_error", "error", "condition")), collapse = "/"), recorded$class)
  testthat::expect_identical(conditionMessage(refused), recorded$message)
})
# A carried opening's pending rows: fact IDs, quantities and posting instants,
# as dev/test_cut/pin_refusals/corporate-actions.R builds them on the pin.
ca_carried <- function(posting) {
  list(pending = list(fact_id = paste0("f", seq_along(posting)), quantity = as.list(seq_along(posting)),
                      posting_ts_utc = as.list(posting)))
}
ca_among_valid <- function(bad) ledgr_opening_carried_normalize(ca_carried(c("2021-01-07T21:00:00Z", bad, "2021-01-11T21:00:00Z")))
testthat::test_that("a carried opening accepts many valid posting instants and refuses one invalid instant among them", {
  ledgr_test_claim("LCL-0823", block = "LTB-0823", rule = "contract-execution-walk-forward-folds", kind = "negative")
  # An empty or NA instant reads as no instant.
  ok <- ledgr_opening_carried_normalize(ca_carried(c("2021-01-07T21:00:00Z", "", "2021-01-08T21:00:00Z", NA,
                                                     "2021-01-11T21:00:00Z")))
  testthat::expect_identical(ok$pending$posting_ts_utc,
                             c("2021-01-07T21:00:00Z", "", "2021-01-08T21:00:00Z", "", "2021-01-11T21:00:00Z"))
  testthat::expect_identical(ok$pending$quantity, as.numeric(1:5))
  # Another form, trailing text, unpadded fields, a date that does not exist,
  # a time out of range, no instant at all; and a single invalid instant: the
  # pin's recorded refusals.
  ledgr_test_expect_refusal("corporate-actions", "carried_other_form", ca_among_valid("2021-01-08 21:00:00"))
  ledgr_test_expect_refusal("corporate-actions", "carried_trailing_text", ca_among_valid("2021-01-08T21:00:00Z+01"))
  ledgr_test_expect_refusal("corporate-actions", "carried_unpadded", ca_among_valid("2021-1-8T21:00:00Z"))
  ledgr_test_expect_refusal("corporate-actions", "carried_nonexistent_date", ca_among_valid("2021-02-30T21:00:00Z"))
  ledgr_test_expect_refusal("corporate-actions", "carried_hour_out_of_range", ca_among_valid("2021-01-08T25:00:00Z"))
  ledgr_test_expect_refusal("corporate-actions", "carried_not_an_instant", ca_among_valid("x"))
  ledgr_test_expect_refusal("corporate-actions", "carried_single_date", ledgr_opening_carried_normalize(ca_carried("2021-01-08")))
})
# A reference run as a lookahead scenario with its own input: the workload's
# bars, facts and experiment, run ID and seed.
ca_def <- function(name) {
  w <- ca_workloads[[name]]()
  list(snapshot_id = name, bars = function() ca_bars(w$closes), facts = function() w$facts,
       snapshot_args = list(instruments_df = data.frame(instrument_id = names(w$closes)), price_basis = "split_adjusted"),
       experiment = w$experiment, run_id = paste0("s4-", name), seed = 21L)
}
# Each reference run's cutoff session: the latest whose next session still
# values a holding, so the halved bars reach the run (an INCOMPLETE run's
# cutoff precedes its achieved end). Not here: the three FAILED refusals and
# the compiled sweep (negative runs, refused before any backtest).
ca_cutoffs <- c(s4_dividend_mixed = 7L, s4_dividend = 7L, s4_dividend_bought = 7L, s4_dividend_sessions = 7L,
  s4_dividend_skip = 7L, s4_dividend_next_open = 7L, s4_dividend_late = 7L, s4_dividend_unheld = 7L, s4_bound_dispose = 7L,
  s4_acq_held = 7L, s4_acq_unheld = 7L, s4_acq_fills = 7L, s4_cash_refused = 1L, s4_quantity_refused = 2L,
  s4_cash_quantity_refused = 2L, s4_quantity_reported = 7L, s4_carried = 7L)
# Each run twice more (its own input, then halved after the cutoff): 34
# durable runs.
# ledgr-test-profile: review
testthat::test_that("halving every bar after a cutoff changes no decision, fill, ledger row or equity row up to it in any corporate-action reference run", {
  ledgr_test_claim("LCL-0825", block = "LTB-0825", rule = "contract-execution-decision-and-fill-contexts", kind = "invariant")
  for (name in names(ca_cutoffs)) {
    testthat::expect_identical(ledgr_test_lookahead_violations(name, ca_at(ca_cutoffs[[name]]), def = ca_def(name)),
                               character(), label = name)
  }
})
