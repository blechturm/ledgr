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
# Invariant: the shared checker's rules on every pin reference run that returns
# a backtest, and the shared lookahead checker on each of those runs
# (#contract-execution-decision-and-fill-contexts).
# Negative: contracted refusals, class and literal message (from contracts.md,
# a pin gate record or the pin's recorded refusal,
# fixtures/corporate-actions/refusals.csv), with nothing posted.
#
# Additional independent oracles: contracts.md#contract-execution-fills-and-lots,
# contracts.md#contract-execution-walk-forward-folds,
# contracts.md#contract-result-corporate-actions,
# contracts.md#contract-result-standard-metrics,
# contracts.md#contract-snapshot-point-in-time-facts.
# Additional reference oracles: retained literal values, hand arithmetic and
# independently frozen baseline rows. Refusal extensions use the recorded pin
# conditions in this topic's fixtures directory.
#
# Not tested here: fact-field sealing (test-snapshot-point-in-time-facts.R,
# "corporate-action facts validate each sealed field"), shared FIFO arithmetic
# (test-fold-accounting.R, LTB-0571), and walk-forward orchestration
# (test-execution-walk-forward-folds.R, LTB-1876).

# The pin uses ten consecutive daily sessions, starting on New Year's Day.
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
# Review profile: a further durable pin run (about 1 s). The fast lane keeps
# one pin run per area (maintainer, 2026-12-01: the fold layer's fast budget).
# ledgr-test-profile: review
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

# Independent oracles for inputs and result surfaces without a pin record.

two_pending_dividends_fixture <- function() {
  days <- as.Date("2021-01-04") + c(0:4, 7:9)
  utc <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  k <- seq_along(days)
  bars <- rbind( data.frame(instrument_id = "AAA", ts_utc = utc(days), close = 10 + k),
    data.frame(instrument_id = "BBB", ts_utc = utc(days), close = 20 + k) )
  bars$open <- bars$high <- bars$low <- bars$close
  bars$volume <- 100
  calendar <- seq(min(days), max(days), by = "day")
  open <- calendar %in% days
  sessions <- data.frame( session_date = calendar, status = ifelse(open, "open", "closed"),
    session_open = ifelse(open, "14:30:00", NA), session_close = ifelse(open, "21:00:00", NA) )
  membership <- data.frame( effective_from = utc(days[[1]] - 1), knowledge_time = utc(days[[1]] - 1), source = "t" )
  membership$members <- I(list(c("AAA", "BBB")))
  actions <- data.frame( fact_id = c("div-aaa", "div-bbb"), subtype = "ordinary_cash_dividend",
    parent_instrument_id = c("AAA", "BBB"), entitlement_time = utc(days[[4]]), effective_time = utc(days[[4]]),
    knowledge_time = utc(days[[7]]) - 6.5 * 3600, complete = TRUE, provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = 0.5, gross_cash_validated = TRUE, source = "pending-dividends", stringsAsFactors = FALSE )
  facts <- ledgr_facts( ledgr_facts_equity_corporate_actions(actions),
    ledgr_facts_sessions(sessions, venue_id = "V", knowledge = "assume_effective"), ledgr_facts_membership_snapshots(
      membership, universe_id = "u", complete = TRUE, knowledge = "assume_effective" ) )
  snapshot <- ledgr_snapshot_from_df( bars, data.frame(instrument_id = c("AAA", "BBB")),
    db_path = tempfile(fileext = ".duckdb"), facts = facts, price_basis = "split_adjusted" )
  exp <- ledgr_experiment( snapshot, function(ctx, params) ctx$hold(), universe = ledgr_universe_members("u"),
    valuation_policy = ledgr_valuation_stale(3), cost_model = ledgr_cost_zero(),
    opening = ledgr_opening(cash = 1000, positions = c(AAA = 2, BBB = 1), cost_basis = c(AAA = 10, BBB = 21)),
    corporate_action_policy = ledgr_corporate_actions_research() )
  list(snapshot = snapshot, exp = exp, days = days) }

assumed_knowledge_rows <- function(knowledge_time) {
  at <- as.POSIXct(c("2021-01-08 21:00:00", "2021-01-12 21:00:00"), tz = "UTC")
  data.frame( fact_id = c("div_filled", "div_supplied"),
    subtype = "ordinary_cash_dividend", parent_instrument_id = c("AAA", "BBB"),
    entitlement_time = at, effective_time = at, knowledge_time = knowledge_time,
    complete = TRUE, provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = 0.5, gross_cash_validated = TRUE,
    source = "assumed_knowledge_test", stringsAsFactors = FALSE ) }

corporate_action_axis_snapshot <- function(closed) {
  dates <- as.Date("2020-01-01") + 0:4
  pulses <- as.POSIXct(paste(dates, "16:00:00"), tz = "UTC")
  parent <- data.frame( instrument_id = "AAA", ts_utc = pulses,
    open = 10:14, high = 10:14, low = 10:14, close = 10:14, volume = 1000 )
  bars <- parent
  instruments <- "AAA"
  if (isTRUE(closed)) {
    bars <- rbind(parent, data.frame( instrument_id = "BBB", ts_utc = pulses,
      open = 20:24, high = 20:24, low = 20:24, close = 20:24, volume = 1000 ))
    instruments <- c("AAA", "BBB") }
  sessions <- ledgr_facts_sessions(data.frame( session_date = dates, status = "open", session_open = "09:30:00",
    session_close = "16:00:00", knowledge_time = as.POSIXct(dates, tz = "UTC") - 1, stringsAsFactors = FALSE
  ), venue_id = "XNYS")
  membership <- ledgr_facts_membership_snapshots(data.frame( instrument_id = "AAA", effective_from = pulses[[1L]],
    knowledge_time = pulses[[1L]] - 1, stringsAsFactors = FALSE
  ), universe_id = "research", complete = TRUE)
  lifetime <- ledgr_facts_lifetime(data.frame( instrument_id = "AAA", effective_from = pulses[[4L]],
    knowledge_time = pulses[[1L]] - 1, assertion = "known_inactive", terminal_event = "acquired",
    stringsAsFactors = FALSE ))
  action <- ledgr_facts_equity_corporate_actions(data.frame( fact_id = "axis-cash", subtype = "cash_acquisition",
    parent_instrument_id = "AAA", entitlement_time = pulses[[4L]], effective_time = pulses[[4L]],
    knowledge_time = pulses[[1L]], complete = TRUE, provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = 14, gross_cash_validated = TRUE, recipient_instrument_id = NA_character_,
    recipient_identity_validated = FALSE, recipient_quantity_per_parent_unit = NA_real_,
    recipient_quantity_validated = FALSE, stringsAsFactors = FALSE ))
  list( snapshot = ledgr_snapshot_from_df( bars, instruments_df = data.frame(instrument_id = instruments),
      facts = ledgr_facts(sessions, membership, lifetime, action), price_basis = "split_adjusted" ), pulses = pulses )
}

corporate_action_cash_rows <- function(entitlement, knowledge = entitlement, effective = entitlement, amount = 1.25) {
  data.frame( fact_id = "dividend-1", subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA",
    entitlement_time = as.POSIXct(entitlement, tz = "UTC"), effective_time = as.POSIXct(effective, tz = "UTC"),
    knowledge_time = as.POSIXct(knowledge, tz = "UTC"), complete = TRUE, provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = amount, gross_cash_validated = TRUE, recipient_identity_validated = FALSE,
    recipient_quantity_validated = FALSE, source = "cash_fixture", stringsAsFactors = FALSE ) }
corporate_action_cash_bars <- function() {
  ts <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:3
  data.frame( instrument_id = "AAA", ts_utc = ts, open = c(100, 90, 45, 46), high = c(100, 90, 45, 46),
    low = c(100, 90, 45, 46), close = c(100, 90, 45, 46), volume = 1000, stringsAsFactors = FALSE ) }
corporate_action_cash_plan_fixture <- function(posting = "effective_close", knowledge_day = 1L) {
  pulses <- corporate_action_cash_bars()$ts_utc
  rows <- corporate_action_cash_rows( entitlement = pulses[[2L]], effective = pulses[[4L]],
    knowledge = pulses[[knowledge_day]] )
  rows$snapshot_id <- "snapshot-test"
  policy <- ledgr_corporate_actions(cash_posting = posting)
  plan <- ledgr:::ledgr_corporate_action_plan( rows = rows,
    policy_identity = ledgr:::ledgr_corporate_action_policy_identity(policy), pulses_posix = pulses,
    instrument_ids = "AAA", start_idx = 1L )
  list(plan = plan, pulses = pulses) }

corporate_action_composition_fixture <- function(subtype, drop_bbb_pulse = NULL) {
  dates <- as.Date("2020-01-01") + 0:2
  pulses <- as.POSIXct(paste(dates, "16:00:00"), tz = "UTC")
  bars <- rbind( data.frame( instrument_id = "AAA", ts_utc = pulses, open = c(100, 90, 91), high = c(100, 90, 91),
      low = c(100, 90, 91), close = c(100, 90, 91), volume = 1000 ), data.frame(
      instrument_id = "BBB", ts_utc = pulses, open = c(49, 50, 51), high = c(49, 50, 51),
      low = c(49, 50, 51), close = c(49, 50, 51), volume = 1000 ) )
  if (!is.null(drop_bbb_pulse)) {
    bars <- bars[!(bars$instrument_id == "BBB" & bars$ts_utc == pulses[[drop_bbb_pulse]]), , drop = FALSE] }
  security <- subtype %in% c("stock_acquisition", "mixed_acquisition", "spin_off")
  cash <- subtype %in% c("cash_acquisition", "mixed_acquisition")
  action <- ledgr_facts_equity_corporate_actions(data.frame( fact_id = paste0("fact-", subtype), subtype = subtype,
    parent_instrument_id = "AAA", entitlement_time = pulses[[2L]], effective_time = pulses[[2L]],
    knowledge_time = pulses[[1L]], complete = TRUE, provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = if (cash) {
      if (identical(subtype, "cash_acquisition")) 120 else 65
    } else {
      NA_real_ }, gross_cash_validated = cash, recipient_instrument_id = if (security) "BBB" else NA_character_,
    recipient_identity_validated = security, recipient_quantity_per_parent_unit = if (security) 0.5 else NA_real_,
    recipient_quantity_validated = security, stringsAsFactors = FALSE ))
  sessions <- ledgr_facts_sessions(data.frame( session_date = dates, status = "open", session_open = "09:30:00",
    session_close = "16:00:00", knowledge_time = as.POSIXct(dates, tz = "UTC") - 1, stringsAsFactors = FALSE
  ), venue_id = "XNYS")
  fact_list <- list(sessions, action)
  if (!identical(subtype, "spin_off")) {
    fact_list <- append(fact_list, list(ledgr_facts_lifetime(data.frame( instrument_id = "AAA",
      effective_from = pulses[[2L]], knowledge_time = pulses[[2L]] - 1, assertion = "known_inactive",
      terminal_event = "acquired", stringsAsFactors = FALSE )))) }
  snapshot <- ledgr_snapshot_from_df( bars, instruments_df = data.frame(instrument_id = c("AAA", "BBB")),
    facts = do.call(ledgr_facts, fact_list), price_basis = "split_adjusted" )
  list(snapshot = snapshot, pulses = pulses) }
corporate_action_composition_run <- function(subtype, policy, run_id, opening_positions = c(AAA = 2),
                                               opening_cost_basis = c(AAA = 100),
                                               valuation_policy = ledgr_valuation_stale(1L), drop_bbb_pulse = NULL) {
  fixture <- corporate_action_composition_fixture(subtype, drop_bbb_pulse)
  strategy <- function(ctx, params) {
    forbidden <- grepl( "contractual|omitted|successor|corporate_action", names(ctx) )
    if (any(forbidden)) stop("A retrospective estimate entered the strategy context.")
    ctx$hold() }
  experiment <- ledgr_experiment( fixture$snapshot, strategy, opening = ledgr_opening( cash = 1000,
      positions = opening_positions, cost_basis = opening_cost_basis ), valuation_policy = valuation_policy,
    cost_model = ledgr_cost_zero(), corporate_action_policy = policy )
  list( snapshot = fixture$snapshot, run = ledgr_run(experiment, run_id = run_id) ) }

corporate_action_disposition_rows <- function(pulses, subtype = "cash_acquisition") {
  data.frame( fact_id = "acquisition-1", subtype = subtype, parent_instrument_id = "AAA",
    entitlement_time = pulses[[2L]], effective_time = pulses[[2L]], knowledge_time = pulses[[1L]], complete = TRUE,
    provenance_tier = "snapshot_bound", gross_cash_validated = FALSE, recipient_identity_validated = FALSE,
    recipient_quantity_validated = FALSE, source = "disposition_fixture", stringsAsFactors = FALSE ) }
corporate_action_disposition_valuation <- function(mark = 90, reference = mark, age = 0L, source = "current_close") {
  list( mark = c(AAA = mark), reference = c(AAA = reference), age = c(AAA = as.integer(age)),
    permissible = c(AAA = is.finite(mark)), frozen = c(AAA = FALSE), source = c(AAA = source),
    source_ts = stats::setNames( as.POSIXct("2020-01-02 16:00:00", tz = "UTC"), "AAA" ) ) }
corporate_action_disposition_plan <- function(policy = ledgr_corporate_actions()) {
  pulses <- as.POSIXct( paste(as.Date("2020-01-01") + 0:2, "16:00:00"), tz = "UTC" )
  plan <- ledgr:::ledgr_corporate_action_plan( rows = corporate_action_disposition_rows(pulses),
    policy_identity = ledgr:::ledgr_corporate_action_policy_identity(policy), pulses_posix = pulses,
    instrument_ids = "AAA" )
  plan$bind_boundary(2L, c(AAA = 2))
  list(plan = plan, pulses = pulses) }
corporate_action_disposition_state <- function() {
  list( cash = 1000, positions = c(AAA = 2), lot_state = ledgr:::ledgr_lot_book_from_opening( "AAA",
      positions = c(AAA = 2), cost_basis = c(AAA = 100) ) ) }
corporate_action_disposition_snapshot <- function() {
  dates <- as.Date("2020-01-01") + 0:2
  pulses <- as.POSIXct(paste(dates, "16:00:00"), tz = "UTC")
  bars <- data.frame( instrument_id = "AAA", ts_utc = pulses, open = c(100, 90, 91), high = c(100, 90, 91),
    low = c(100, 90, 91), close = c(100, 90, 91), volume = 1000, stringsAsFactors = FALSE )
  sessions <- ledgr_facts_sessions( data.frame( session_date = dates, status = "open", session_open = "09:30:00",
      session_close = "16:00:00", knowledge_time = as.POSIXct(dates, tz = "UTC") - 1, stringsAsFactors = FALSE ),
    venue_id = "XNYS" )
  lifetime <- ledgr_facts_lifetime(data.frame( instrument_id = "AAA", effective_from = pulses[[2L]],
    knowledge_time = pulses[[2L]] - 1, assertion = "known_inactive", terminal_event = "acquired",
    stringsAsFactors = FALSE ))
  action <- ledgr_facts_equity_corporate_actions( corporate_action_disposition_rows(pulses) )
  ledgr_snapshot_from_df( bars, instruments_df = data.frame(instrument_id = "AAA"),
    facts = ledgr_facts(sessions, lifetime, action), price_basis = "split_adjusted" ) }

refused_fact_days <- function() as.Date("2021-01-04") + c(0:4, 7:11, 14:18)
refused_fact_at <- function(day) as.POSIXct(paste(day, "21:00:00"), tz = "UTC")
refused_fact_rows <- function(fact_id, parent, day, reason = NA_character_, cash = NA_real_) {
  at <- refused_fact_at(day)
  data.frame( fact_id = fact_id, subtype = "ordinary_cash_dividend", parent_instrument_id = parent,
    entitlement_time = at, effective_time = at, knowledge_time = at - 86400 * 3,
    complete = !is.na(cash), refusal_reason = reason, provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = cash, gross_cash_validated = !is.na(cash),
    source = "refused_fact_test", stringsAsFactors = FALSE ) }
refused_fact_strategy <- function(ctx, params) {
  target <- ctx$hold()
  if (identical(substr(ctx$ts_utc, 1, 10), "2021-01-04")) target[["AAA"]] <- 10
  target }
refused_fact_dense_snapshot <- function(rows) {
  days <- refused_fact_days()[1:10]
  bars <- data.frame( instrument_id = rep(c("AAA", "BBB"), each = length(days)),
    ts_utc = rep(refused_fact_at(days), 2), open = 10, high = 10, low = 10, close = 10, volume = 100 )
  ledgr_snapshot_from_df( bars, db_path = tempfile(fileext = ".duckdb"), price_basis = "split_adjusted",
    facts = ledgr_facts(ledgr_facts_equity_corporate_actions(rows)) ) }
refused_fact_experiment <- function(snapshot, policy, availability) {
  args <- list( snapshot, refused_fact_strategy, cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000),
    corporate_action_policy = policy )
  args <- c(args, if (availability) {
    list(universe = ledgr_universe_members("u"), valuation_policy = ledgr_valuation_stale(2))
  } else {
    list(universe = c("AAA", "BBB")) })
  do.call(ledgr_experiment, args) }

corporate_action_result_fixture <- function(with_facts) {
  dates <- as.Date("2020-01-01") + 0:2
  bars <- ledgr_test_make_bars("AAA", dates)
  facts <- NULL
  if (isTRUE(with_facts)) {
    rows <- data.frame( fact_id = c("cash_fact", "incomplete_fact"),
      subtype = c("ordinary_cash_dividend", "spin_off"), parent_instrument_id = c("AAA", "AAA"),
      entitlement_time = as.POSIXct( c("2020-01-02 00:00:00", "2020-01-03 00:00:00"), tz = "UTC" ),
      effective_time = as.POSIXct( c("2020-01-02 00:00:00", "2020-01-03 00:00:00"), tz = "UTC" ),
      knowledge_time = as.POSIXct( c("2020-01-01 00:00:00", "2020-01-02 00:00:00"), tz = "UTC" ),
      complete = c(TRUE, FALSE), refusal_reason = c(NA, "missing_terms"), provenance_tier = "snapshot_bound",
      gross_cash_per_parent_unit = c(1.25, NA), gross_cash_validated = c(TRUE, FALSE),
      recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE, source = "result_fixture",
      stringsAsFactors = FALSE )
    facts <- ledgr_facts(ledgr_facts_equity_corporate_actions(rows)) }
  snapshot <- ledgr_snapshot_from_df(bars, facts = facts)
  exp <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, function(ctx, params) ctx$flat(),
    cost_model = ledgr_cost_zero() )
  list( snapshot = snapshot, bt = ledgr_run(exp, run_id = if (with_facts) "facts-none" else "bars-only") ) }

fractional_dust_values <- function() {
  buy <- 0.89101464257119367
  sell <- 0.89101464257119356
  list(buy = buy, sell = sell, residue = buy - sell) }
fractional_dust_bars <- function(n = 5L) {
  data.frame( ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (seq_len(n) - 1L), instrument_id = "AAA",
    open = 100, high = 101, low = 99, close = 100, volume = 1000, stringsAsFactors = FALSE ) }
fractional_dust_strategy <- function(ctx, params) {
  c(AAA = if (ctx$position[["AAA"]] > 0) params$residue else 0) }
fractional_dust_experiment <- function(snapshot, values) {
  ledgr_experiment( snapshot, fractional_dust_strategy, opening = ledgr_opening( cash = 1000,
      positions = c(AAA = values$buy), cost_basis = c(AAA = 100) ), cost_model = ledgr_cost_zero() ) }
fractional_multi_lot_strategy <- function(ctx, params) {
  index <- match("AAA", ctx$universe)
  if (!is.na(index) && !isTRUE(ctx$buyable[[index]])) {
    return(c(AAA = 0)) }
  day <- as.Date(substr(ctx$ts_utc, 1L, 10L))
  target <- if (identical(day, as.Date(params$first_date))) {
    params$opening + params$addition
  } else {
    params$target }
  c(AAA = target) }
fractional_multi_lot_cases <- function() {
  list( empty_book = list( opening = 0.4451863695518114, addition = 0.53617929794592789,
      target = 3 * .Machine$double.eps / 2, held = FALSE ), live_book = list( opening = 1.376142555938568,
      addition = 2.4004326858976857, target = 2 * .Machine$double.eps, held = TRUE ) ) }
fractional_multi_lot_experiment <- function(snapshot, case) {
  ledgr_experiment( snapshot, fractional_multi_lot_strategy, opening = ledgr_opening( cash = 1000,
      positions = c(AAA = case$opening), cost_basis = c(AAA = 100) ), cost_model = ledgr_cost_zero() ) }
fractional_partial_close_strategy <- function(ctx, params) {
  pulse <- match(as.Date(substr(ctx$ts_utc, 1L, 10L)), params$dates)
  c(AAA = params$targets[[pulse]]) }

dated_action_sessions <- function(dates = as.Date("2021-01-04") + 0:4) {
  ledgr_facts_sessions( data.frame( session_date = dates, status = "open", session_open = "09:30:00",
      session_close = "16:00:00", knowledge_time = as.POSIXct("2020-12-31", tz = "UTC"), stringsAsFactors = FALSE ),
    venue_id = "XNYS", timezone = "America/New_York" ) }

dated_action_utc <- function(x) as.POSIXct(x, tz = "UTC")

dated_action_action <- function(...) {
  base <- data.frame( fact_id = "ca-1", subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA",
    complete = TRUE, provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 1, gross_cash_validated = TRUE,
    source = "dated-action", stringsAsFactors = FALSE )
  extra <- list(...)
  for (name in names(extra)) base[[name]] <- extra[[name]]
  base }

dated_action_action_row <- function(facts) {
  ledgr:::ledgr_facts_family(facts, "equity_corporate_actions")[[1L]]$rows }

pit_consistency_days <- function() as.Date("2021-01-04") + c(0:4, 7:11, 14:18)

pit_consistency_stored <- function(con, run_id) {
  list( equity = DBI::dbGetQuery( con,
      "SELECT ts_utc, cash, positions_value, equity FROM equity_curve WHERE run_id = ? ORDER BY ts_utc",
      params = list(run_id) ), completion = DBI::dbGetQuery( con, paste(
        "SELECT intended_terminal_status, achieved_start_utc, achieved_end_utc,",
        "last_fully_valued_ts_utc, last_executed_ts_utc, stop_reason FROM run_completion WHERE run_id = ?" ),
      params = list(run_id) ), ledger = DBI::dbGetQuery( con, paste( "SELECT * EXCLUDE (event_id, run_id)",
        "FROM ledger_events WHERE run_id = ? ORDER BY event_seq" ), params = list(run_id) ),
    diagnostics = DBI::dbGetQuery( con, paste(
        "SELECT diagnostic_seq, ts_utc, instrument_id, stage, outcome, reason_code, reasons,",
        "quantity, price, position_before, position_after, detail_json",
        "FROM run_diagnostics WHERE run_id = ? ORDER BY diagnostic_seq" ), params = list(run_id) ) ) }

pit_consistency_ca <- function(subtype, parent, entitlement, effective) {
  ledgr_facts_equity_corporate_actions(data.frame(
    fact_id = paste0(parent, "-", subtype), subtype = subtype, parent_instrument_id = parent,
    entitlement_time = entitlement, effective_time = effective, knowledge_time = entitlement - 86400 * 3,
    payment_time = effective, complete = TRUE, provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = 1, gross_cash_validated = TRUE,
    recipient_instrument_id = NA_character_, recipient_identity_validated = FALSE,
    recipient_quantity_per_parent_unit = NA_real_, recipient_quantity_validated = FALSE,
    source = "t", stringsAsFactors = FALSE )) }

# Runs a multi-fold walk-forward chain carrying two pending dividends.
# ledgr-test-profile: review
testthat::test_that("a walk-forward carries two pending dividend postings across a fold boundary", {
  ledgr_test_claim("LCL-0461", block = "LTB-0471", rule = "contract-execution-walk-forward-folds",
    kind = "reference", faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated",
      "context_lost_at_growth", "drop_hold", "fault_before_append",
      "post_cash_not_installed", "post_omitted", "targets_wrong_refusal",
      "wrong_origin"))
  fixture <- two_pending_dividends_fixture()
  on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
  days <- fixture$days
  folds <- ledgr:::ledgr_fold_list( list( ledgr_fold(days[[1L]], days[[2L]], days[[3L]], days[[5L]], fold_seq = 1L),
      ledgr_fold(days[[1L]], days[[5L]], days[[6L]], days[[8L]], fold_seq = 2L) ),
    constructor = list(type_id = "explicit") )
  chain <- ledgr_walk_forward( fixture$exp, ledgr_grid_named(candidate_1 = list(strategy = list(x = 1))), folds,
    selection_rule = ledgr_rule_argmax("annualized_return"), seed = 1L )
  on.exit(lapply(chain$test_runs, close), add = TRUE)
  testthat::expect_identical(chain$status, "DONE")
  testthat::expect_identical(length(chain$test_runs), 2L)
  pending <- chain$test_runs[[2L]]$config$opening$carried$pending
  sealed <- DBI::dbGetQuery( ledgr:::get_connection(fixture$snapshot),
    "SELECT fact_id, parent_instrument_id FROM snapshot_equity_corporate_actions" )
  parent <- sealed$parent_instrument_id[match(as.character(unlist(pending$fact_id)), sealed$fact_id)]
  testthat::expect_identical(sort(parent), c("AAA", "BBB"))
  testthat::expect_identical( as.numeric(unlist(pending$quantity))[order(parent)], c(2, 1) )
  testthat::expect_identical( as.character(unlist(pending$posting_ts_utc)), rep("2021-01-07T21:00:00Z", 2L) )
  dividends <- function(bt) {
    ledger <- as.data.frame(ledgr_results(bt, "ledger"))
    ledger <- ledger[ledger$event_type == "CASHFLOW" &
      ledger$source == "corporate_action_cash", ]
    ledger <- ledger[order(ledger$instrument_id), ]
    data.frame( instrument_id = ledger$instrument_id, ts_utc = as.numeric(ledger$ts_utc),
      entitled_quantity = ledger$entitled_quantity, stringsAsFactors = FALSE ) }
  cash <- dividends(chain$test_runs[[2L]])
  testthat::expect_identical(nrow(dividends(chain$test_runs[[1L]])), 0L)
  testthat::expect_identical(cash$instrument_id, c("AAA", "BBB"))
  testthat::expect_identical( cash$ts_utc, rep(as.numeric(as.POSIXct("2021-01-12 21:00:00", tz = "UTC")), 2L) )
  testthat::expect_identical(cash$entitled_quantity, c(2, 1))
  single <- ledgr:::ledgr_run_window( fixture$exp, params = list(x = 1),
    window = ledgr:::ledgr_experiment_window(fixture$exp, days[[3L]], days[[8L]]), run_id = "pending-dividends-single" )
  on.exit(close(single), add = TRUE)
  testthat::expect_identical(cash, dividends(single))
  equity <- as.data.frame(ledgr_results(chain$test_runs[[2L]], "equity"))
  testthat::expect_identical(equity$equity[[nrow(equity)]], 1065.5)
  testthat::expect_identical( equity$equity,
    utils::tail(as.data.frame(ledgr_results(single, "equity"))$equity, nrow(equity)) )
})

# Seals and runs assumed, fixed-basket and evidenced knowledge arms for public disclosure.
# ledgr-test-profile: review
testthat::test_that("assumed corporate-action knowledge is disclosed by public results", {
  ledgr_test_claim("LCL-0472", block = "LTB-0482", rule = "contract-snapshot-point-in-time-facts",
    kind = "reference", faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth",
      "drop_hold", "fault_before_append", "targets_wrong_refusal"))
  supplied_at <- as.POSIXct("2021-01-11 21:00:00", tz = "UTC")
  mixed <- ledgr_facts_equity_corporate_actions( assumed_knowledge_rows(as.POSIXct(
      c(NA, supplied_at), origin = "1970-01-01", tz = "UTC" )) )
  evidenced <- ledgr_facts_equity_corporate_actions( assumed_knowledge_rows(rep(supplied_at - 86400 * 7, 2)) )
  disclosed <- function(family, run_id, universe = ledgr_universe_members("u")) {
    snapshot <- scale_test_events_snapshot(corporate_actions = family, knowledge = "evidenced")
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    sealed <- DBI::dbGetQuery( ledgr:::get_connection(snapshot),
      "SELECT parent_instrument_id, provenance_json FROM snapshot_equity_corporate_actions ORDER BY parent_instrument_id"
    )
    bt <- ledgr_run( ledgr_experiment( snapshot, function(ctx, params) ctx$hold(),
        universe = universe, valuation_policy = ledgr_valuation_stale(2),
        cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000) ), run_id = run_id )
    on.exit(close(bt), add = TRUE, after = FALSE)
    list( sealed = vapply(sealed$provenance_json, function(json) {
        ledgr:::ledgr_json_read_nested(json)$knowledge
      }, character(1), USE.NAMES = FALSE), summary = ledgr_valuation_summary(bt), printed = capture.output(print(bt))
    ) }
  assumed_run <- disclosed(mixed, "assumed_knowledge")
  testthat::expect_identical(assumed_run$sealed, c("assumed", "evidenced"))
  testthat::expect_identical(assumed_run$summary$assumption_backed_families, "equity_corporate_actions")
  testthat::expect_identical(assumed_run$summary$assumption_reasons, "knowledge_assume_effective")
  testthat::expect_true(any(grepl( "assumption-backed facts: equity_corporate_actions (knowledge assumed effective)",
    assumed_run$printed, fixed = TRUE )))
  fixed_run <- disclosed(mixed, "assumed_knowledge_fixed", universe = c("AAA", "BBB"))
  testthat::expect_identical(fixed_run$summary$assumption_backed_families, "equity_corporate_actions")
  evidenced_run <- disclosed(evidenced, "evidenced_knowledge")
  testthat::expect_identical(evidenced_run$sealed, c("evidenced", "evidenced"))
  testthat::expect_length(evidenced_run$summary$assumption_backed_families, 0L)
  testthat::expect_false(any(grepl("assumption-backed facts", evidenced_run$printed, fixed = TRUE)))
})

testthat::test_that("filled corporate-action knowledge records assumed provenance", {
  ledgr_test_claim("LCL-0444", block = "LTB-0454", rule = "contract-snapshot-point-in-time-facts",
    kind = "reference")
  supplied_at <- as.POSIXct("2021-01-11 21:00:00", tz = "UTC")
  mixed <- ledgr_facts_equity_corporate_actions(
    assumed_knowledge_rows(as.POSIXct(c(NA, supplied_at), origin = "1970-01-01", tz = "UTC")) )
  provenance <- lapply(mixed$rows$provenance_json, ledgr:::ledgr_json_read_nested)
  filled <- provenance[[match("AAA", mixed$rows$parent_instrument_id)]]
  supplied <- provenance[[match("BBB", mixed$rows$parent_instrument_id)]]
  testthat::expect_identical(filled$knowledge, "assumed")
  testthat::expect_identical(filled$knowledge_reason, "knowledge_assume_effective")
  testthat::expect_identical(supplied$knowledge, "evidenced")
  testthat::expect_null(supplied$knowledge_reason)
  testthat::expect_identical(mixed$metadata$knowledge, "assume_effective")
  testthat::expect_equal( mixed$rows$knowledge_time[mixed$rows$parent_instrument_id == "AAA"],
    as.POSIXct("2021-01-08 21:00:00", tz = "UTC"), ignore_attr = TRUE )
  entitlement_only <- ledgr_facts_equity_corporate_actions(data.frame(
    fact_id = "div_entitlement_only", subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA",
    entitlement_time = as.POSIXct("2021-01-08 21:00:00", tz = "UTC"),
    complete = TRUE, provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = 0.5, gross_cash_validated = TRUE,
    source = "assumed_knowledge_test", stringsAsFactors = FALSE ))
  entitlement_provenance <- ledgr:::ledgr_json_read_nested(entitlement_only$rows$provenance_json[[1L]])
  testthat::expect_identical(entitlement_provenance$knowledge, "assumed")
  testthat::expect_identical(entitlement_provenance$knowledge_reason, "knowledge_assume_effective")
  testthat::expect_identical(entitlement_only$metadata$knowledge, "assume_effective")
  evidenced <- ledgr_facts_equity_corporate_actions( assumed_knowledge_rows(rep(supplied_at - 86400 * 7, 2)) )
  testthat::expect_true(all(vapply(evidenced$rows$provenance_json, function(json) {
    identical(ledgr:::ledgr_json_read_nested(json)$knowledge, "evidenced")
  }, logical(1))))
  testthat::expect_null(evidenced$metadata$knowledge)
})

# Runs the acquisition with and without the physical recipient axis.
# ledgr-test-profile: review
testthat::test_that("physical recipient closure does not leak before settlement", {
  ledgr_test_claim("LCL-0053", block = "LTB-0056", rule = "contract-result-corporate-actions",
    kind = "negative", faults = c("batch_fault", "captured_row_duplicated", "context_lost_at_growth",
      "cost_columns_short", "drop_hold", "fault_before_append",
      "feat_value_perturbed", "fill_price_ulp", "reused_lookup",
      "targets_wrong_refusal"))
  fixtures <- list( unclosed = corporate_action_axis_snapshot(FALSE), closed = corporate_action_axis_snapshot(TRUE) )
  withr::defer(lapply(fixtures, function(value) {
    ledgr_snapshot_close(value$snapshot) }))
  strategy <- function(ctx, params) {
    targets <- ctx$hold()
    if (identical(ctx$ts_utc, params$first_pulse)) targets[["AAA"]] <- 2
    values <- ctx[["sma_2"]]
    cross_mean <- if (all(is.na(values))) {
      "unavailable"
    } else {
      format(mean(values, na.rm = TRUE), scientific = FALSE) }
    axis <- paste(ctx$universe, collapse = "|")
    ledgr_strategy_result( targets, axis = axis, cross_mean = cross_mean,
      intent_reason = paste(axis, cross_mean, sep = "::") ) }
  runs <- lapply(names(fixtures), function(name) {
    value <- fixtures[[name]]
    exp <- ledgr_experiment( value$snapshot, strategy, features = list(ledgr_ind_sma(2)), opening = ledgr_opening(
        cash = 1000, positions = c(AAA = 1), cost_basis = c(AAA = 10) ),
      universe = ledgr_universe_members("research"), valuation_policy = ledgr_valuation_stale(0L),
      cost_model = ledgr_cost_zero(), corporate_action_policy = ledgr_corporate_actions_research(),
      portfolio_state = list(axis = "", cross_mean = "unavailable") )
    ledgr_run( exp, params = list( first_pulse = ledgr:::ledgr_normalize_ts_utc(value$pulses[[1L]]) ),
      run_id = paste0("axis-", name) ) })
  names(runs) <- names(fixtures)
  withr::defer(lapply(runs, close))
  settlement <- fixtures$closed$pulses[[4L]]
  pre_settlement <- fixtures$closed$pulses[[3L]]
  availability <- lapply(runs, function(bt) {
    value <- as.data.frame(ledgr_results(bt, "availability"))
    value <- value[
      as.POSIXct(value$ts_utc, tz = "UTC") <= pre_settlement, , drop = FALSE ]
    value$run_id <- NULL
    value })
  state <- lapply(runs, function(bt) {
    opened <- ledgr:::ledgr_backtest_read_connection(bt)
    on.exit(opened$close(), add = TRUE)
    rows <- ledgr:::ledgr_diagnostic_decode( opened$con, bt$run_id, stage = "decision",
      reason_code = "strategy_intent" )
    parts <- strsplit(rows$reasons, "::", fixed = TRUE)
    value <- data.frame( ts_utc = as.POSIXct(rows$ts_utc, tz = "UTC"), axis = vapply(parts, `[[`, character(1L), 1L),
      cross_mean = vapply(parts, `[[`, character(1L), 2L), stringsAsFactors = FALSE )
    value[value$ts_utc <= pre_settlement, , drop = FALSE] })
  fills <- lapply(runs, function(bt) {
    value <- as.data.frame(ledgr_results(bt, "fills"))
    value <- value[
      as.POSIXct(value$ts_utc, tz = "UTC") <= pre_settlement, , drop = FALSE ]
    value[, setdiff(names(value), c("run_id", "event_id")), drop = FALSE] })
  testthat::expect_identical(availability$closed, availability$unclosed)
  testthat::expect_identical(state$closed, state$unclosed)
  testthat::expect_identical(fills$closed, fills$unclosed)
  testthat::expect_true(nrow(fills$closed) > 0L)
  testthat::expect_true(all(state$closed$axis == "AAA"))
  testthat::expect_identical( state$closed$cross_mean, c("unavailable", "10.5", "11.5") )
  closed_view <- ledgr_results(runs$closed, "availability")
  child_pre <- closed_view[
    closed_view$instrument_id == "BBB" &
      as.POSIXct(closed_view$ts_utc, tz = "UTC") < settlement, , drop = FALSE ]
  testthat::expect_equal(nrow(child_pre), 0L)
})

testthat::test_that("cash plan fixes entitlement and posts before use", {
  ledgr_test_claim("LCL-0030", block = "LTB-0035", rule = "contract-result-corporate-actions",
    kind = "reference")
  fixture <- corporate_action_cash_plan_fixture()
  rows <- list()
  handler <- list(append_event_rows = function(value) rows[[length(rows) + 1L]] <<- value)
  state <- list(cash = 1000, positions = c(AAA = 2))
  fixture$plan$bind_boundary(1L, state$positions)
  fixture$plan$bind_boundary(2L, state$positions)
  state$positions[["AAA"]] <- 0
  result <- fixture$plan$post( 2L, "plan-run", 1L, handler, state, marks = c(AAA = 90) )
  testthat::expect_identical(result$state$cash, 1002.5)
  testthat::expect_identical(result$next_event_seq, 2L)
  testthat::expect_length(rows, 1L)
  event <- rows[[1L]]
  testthat::expect_identical(event$source_fact_id[[1L]], "dividend-1")
  testthat::expect_identical(event$entitled_quantity[[1L]], 2)
  testthat::expect_identical(event$cash_delta[[1L]], 2.5)
  testthat::expect_identical(event$affected_marked_exposure[[1L]], 180)
  testthat::expect_false(event$late_arrival[[1L]])
  testthat::expect_identical( event$amount_policy_id[[1L]], "ledgr.corporate_action.cash_amount.gross.v001" )
  testthat::expect_identical( event$posting_policy_id[[1L]],
    "ledgr.corporate_action.cash_posting.effective_close.v001" )
  again <- fixture$plan$post( 2L, "plan-run", result$next_event_seq, handler, result$state, marks = c(AAA = 90) )
  testthat::expect_identical(again$state$cash, 1002.5)
  testthat::expect_length(rows, 1L)
  delayed <- corporate_action_cash_plan_fixture(knowledge_day = 3L)
  delayed$plan$bind_boundary(2L, c(AAA = 2))
  no_post <- delayed$plan$post(2L, "late-run", 1L, handler, state)
  testthat::expect_identical(no_post$next_event_seq, 1L)
  late <- delayed$plan$post(3L, "late-run", 1L, handler, state)
  testthat::expect_identical(late$state$cash, 1002.5)
  testthat::expect_true(rows[[2L]]$late_arrival[[1L]])
  next_open <- corporate_action_cash_plan_fixture(posting = "next_open")
  next_open$plan$bind_boundary(2L, c(AAA = 2))
  held <- next_open$plan$post(2L, "next-run", 1L, handler, state)
  testthat::expect_identical(held$next_event_seq, 1L)
  posted <- next_open$plan$post(3L, "next-run", 1L, handler, state)
  testthat::expect_identical(posted$state$cash, 1002.5)
  buyer <- corporate_action_cash_plan_fixture()
  buyer$plan$bind_boundary(2L, c(AAA = 0))
  buyer_state <- list(cash = 1000, positions = c(AAA = 2))
  buyer_result <- buyer$plan$post(2L, "buyer-run", 1L, handler, buyer_state)
  testthat::expect_identical(buyer_result$state$cash, 1000)
  strict <- corporate_action_cash_plan_fixture()
  strict$plan$state$settings[["cash_amount"]] <- "refuse"
  strict$plan$bind_boundary(2L, c(AAA = 2))
  refused <- strict$plan$post(2L, "strict-run", 1L, handler, state)
  testthat::expect_identical(refused$stopped$reason_code, "corporate_action_cash_refused")
  testthat::expect_identical(refused$stopped$ids, "AAA")
  testthat::expect_identical(refused$state$cash, state$cash)
  testthat::expect_identical(refused$next_event_seq, 1L)
  duplicate_row <- rows[[1L]]
  duplicate_events <- rbind(duplicate_row, duplicate_row)
  duplicate_events$event_id <- c("duplicate-1", "duplicate-2")
  duplicate_events$event_seq <- 1:2
  ledgr_test_expect_refusal("corporate-actions", "duplicate_cash_fact", ledgr:::ledgr_corporate_action_plan(
      rows = corporate_action_cash_plan_fixture()$plan$state$rows,
      policy_identity = corporate_action_cash_plan_fixture()$plan$state$identity, pulses_posix = fixture$pulses,
      instrument_ids = "AAA", existing_events = duplicate_events, start_idx = 3L ))
  straddling_times <- as.POSIXct( c(999999999, 1000000000, 1000000001), origin = "1970-01-01", tz = "UTC" )
  straddling <- ledgr:::ledgr_accounting_rows( event_id = paste0("s", 1:3), run_id = "s", ts_utc = straddling_times,
    event_type = "FILL", instrument_id = "AAA", side = "BUY", qty = c(1, 2, 4), price = 10, fee = 0, event_seq = 1:3,
    cash_delta = -(c(1, 2, 4) * 10), position_delta = c(1, 2, 4) )
  straddling_replay <- ledgr:::ledgr_replay_accounting_events( ledgr:::ledgr_prepare_accounting_events(straddling) )
  testthat::expect_identical( ledgr:::ledgr_accounting_positions_at_pairs( straddling_replay, rep("AAA", 3L),
      straddling_times ), c(1, 3, 7) )
})

testthat::test_that("a resumed plan binds past entitlements like the fresh fold", {
  ledgr_test_claim("LCL-1263", block = "LTB-0217", rule = "contract-persistence-fold-evidence",
    kind = "reference")
  day <- as.POSIXct("2021-03-01", tz = "UTC") + 86400 * 0:4
  close <- day + 21 * 3600
  open <- day + 14.5 * 3600
  fill <- function(seq, ts, side, qty) {
    sign <- if (identical(side, "BUY")) 1 else -1
    ledgr:::ledgr_accounting_rows( event_id = paste0("r_", seq), run_id = "r", ts_utc = ts, event_type = "FILL",
      instrument_id = "AAA", side = side, qty = qty, price = 50, fee = 0, event_seq = seq,
      cash_delta = if (sign > 0) -(qty * 50) else qty * 50, position_delta = sign * qty ) }
  bound <- function(events, entitlement_pulse) {
    rows <- corporate_action_cash_rows(entitlement = close[[entitlement_pulse]], knowledge = close[[1L]])
    rows$snapshot_id <- "snapshot-test"
    plan <- ledgr:::ledgr_corporate_action_plan( rows = rows,
      policy_identity = ledgr:::ledgr_corporate_action_policy_identity(ledgr_corporate_actions()),
      pulses_posix = close, instrument_ids = "AAA", existing_events = events, start_idx = 4L )
    testthat::expect_true(plan$state$bound[[1L]])
    plan$state$quantity[[1L]] }
  testthat::expect_identical(bound(fill(1L, open[[3L]], "BUY", 10), 3L), 0)
  testthat::expect_identical( bound(rbind(fill(1L, open[[2L]], "BUY", 10), fill(2L, open[[3L]], "SELL", 10)), 3L), 10
  )
  tenths <- do.call(rbind, lapply(1:10, function(k) fill(k, open[[2L]] + k, "BUY", 0.1)))
  testthat::expect_identical(bound(tenths, 3L), Reduce(`+`, rep(0.1, 10)))
  opening <- ledgr:::ledgr_opening_position_event_rows("r", close[[1L]], c(AAA = 5), c(AAA = 40), 1L)
  testthat::expect_identical(bound(rbind(opening, fill(2L, open[[2L]], "BUY", 3)), 1L), 5)
  testthat::expect_identical(bound(fill(1L, close[[3L]], "BUY", 10), 3L), 0)
  testthat::expect_error(
    bound(rbind(fill(1L, open[[3L]], "BUY", 10), fill(2L, open[[2L]], "BUY", 0.1), fill(3L, open[[2L]], "BUY", 0.2)), 3L),
    class = "ledgr_invalid_accounting_event" )
  bought <- fill(1L, open[[2L]], "BUY", 10)
  disposed <- ledgr:::ledgr_accounting_rows( event_id = "r_2", run_id = "r", ts_utc = close[[2L]],
    event_type = "DISPOSITION", instrument_id = "AAA", qty = 10,
    price = 50, fee = 0, event_seq = 2L, cash_delta = 500,
    position_delta = -10, source = "corporate_action_disposition", source_fact_id = "entitlement-disposition",
    disposition_policy_id = "entitlement-policy", disposition_choice = "last_mark", disposition_basis = "evidence",
    mark_source = "current_close", mark_source_ts_utc = close[[2L]],
    mark_age = 0L, position_before = 10, realized_model_pnl = 0, affected_marked_exposure = 500 )
  testthat::expect_identical(bound(bought, 3L), 10)
  testthat::expect_identical(bound(rbind(bought, disposed), 3L), 0)
  for (qty in list(c(3, 2, 1, 4), c(0.3, 0.2, 0.1, 0.7))) {
    mixed <- rbind( fill(1L, open[[2L]], "BUY", qty[[1L]]), fill(2L, open[[2L]] + 1, "BUY", qty[[2L]]),
      fill(3L, open[[3L]], "SELL", qty[[3L]]), fill(4L, open[[3L]] + 1, "BUY", qty[[4L]]) )
    mixed$instrument_id <- c("AAA", "BBB", "AAA", "BBB")
    eligible <- mixed[mixed$ts_utc < open[[3L]], , drop = FALSE]
    prepared <- ledgr:::ledgr_prepare_accounting_events(eligible, c("AAA", "BBB"))
    replay <- ledgr:::ledgr_replay_accounting_events(prepared)
    testthat::expect_identical( bound(mixed, 3L), unname(replay$positions[["AAA"]]) ) }
})

# Builds complete, stopped and first-pulse-stopped runs to check report boundaries.
# ledgr-test-profile: review
testthat::test_that("composition binds past entitlements at the processed fold boundary", {
  ledgr_test_claim("LCL-1258", block = "LTB-1265", rule = "contract-result-corporate-actions",
    kind = "reference", faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated", "disposition_skipped", "drop_hold", "fault_before_append", "targets_wrong_refusal"))
  value <- corporate_action_composition_run( "spin_off", ledgr_corporate_actions_research(), "composition-boundary" )
  withr::defer(close(value$run))
  withr::defer(ledgr_snapshot_close(value$snapshot))
  opened <- ledgr:::ledgr_backtest_read_connection(value$run)
  withr::defer(opened$close())
  snapshot_id <- value$run$config$data$snapshot_id
  base <- ledgr:::ledgr_corporate_action_rows(opened$con, snapshot_id)
  pulses <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:2
  entitlement <- c(pulses, pulses[[1L]] - 86400, pulses[[3L]] + 86400)
  facts <- base[rep(1L, length(entitlement)), , drop = FALSE]
  facts$fact_id <- c("first", "second", "third", "before", "after")
  facts$entitlement_time <- entitlement
  seen <- list()
  original <- ledgr:::ledgr_corporate_action_past_quantities
  testthat::local_mocked_bindings(
    ledgr_corporate_action_past_quantities = function(replay, rows, selected, instrument_ids, cum_boundaries) {
      seen[[length(seen) + 1L]] <<- list(fact_id = rows$fact_id[selected], boundary = cum_boundaries)
      original(replay, rows, selected, instrument_ids, cum_boundaries) }, .package = "ledgr" )
  report <- ledgr:::ledgr_corporate_action_composition_report( opened$con, snapshot_id, value$run$run_id, facts )
  testthat::expect_length(seen, 1L)
  testthat::expect_identical(seen[[1L]]$fact_id, c("first", "second", "third"))
  testthat::expect_identical( as.numeric(seen[[1L]]$boundary),
    c(NA, as.numeric(pulses[[1L]]), as.numeric(pulses[[2L]])) )
  testthat::expect_identical(report$source_fact_id, c("first", "second", "third"))
  testthat::expect_identical(report$entitled_parent_quantity, c(2, 2, 2))
  stopped <- corporate_action_composition_run( "cash_acquisition", ledgr_corporate_actions_research(),
    "composition-stop-pulse", opening_positions = c(AAA = 2, BBB = 1), opening_cost_basis = c(AAA = 100, BBB = 49),
    valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), drop_bbb_pulse = 2L )
  withr::defer(close(stopped$run))
  withr::defer(ledgr_snapshot_close(stopped$snapshot))
  stopped_con <- ledgr:::ledgr_backtest_read_connection(stopped$run)
  withr::defer(stopped_con$close())
  completion <- ledgr:::ledgr_run_completion_read(stopped_con$con, stopped$run$run_id)
  testthat::expect_identical(completion$intended_terminal_status, "INCOMPLETE")
  testthat::expect_identical(
    DBI::dbGetQuery(stopped_con$con, "SELECT COUNT(*) AS n FROM equity_curve WHERE run_id = ?",
                    params = list(stopped$run$run_id))$n, 1 )
  shifted <- function(rows, at) {
    out <- rows[rep(1L, length(at)), , drop = FALSE]
    out$fact_id <- paste0("at-", at)
    out$entitlement_time <- pulses[at]
    rbind(rows, out) }
  stop_facts <- ledgr:::ledgr_corporate_action_rows(stopped_con$con, stopped$run$config$data$snapshot_id)
  stop_report <- ledgr:::ledgr_corporate_action_composition_report( stopped_con$con,
    stopped$run$config$data$snapshot_id, stopped$run$run_id, shifted(stop_facts, 3L) )
  testthat::expect_identical(stop_report$source_fact_id, stop_facts$fact_id)
  testthat::expect_identical(stop_report$entitled_parent_quantity, 2)
  testthat::expect_identical(stop_report$modeled_cash_credited, 180)
  first <- corporate_action_composition_run( "cash_acquisition", ledgr_corporate_actions_research(),
    "composition-first-pulse-stop", opening_positions = c(AAA = 2, BBB = 1),
    opening_cost_basis = c(AAA = 100, BBB = 49), valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"),
    drop_bbb_pulse = 1L )
  withr::defer(close(first$run))
  withr::defer(ledgr_snapshot_close(first$snapshot))
  first_con <- ledgr:::ledgr_backtest_read_connection(first$run)
  withr::defer(first_con$close())
  testthat::expect_identical(
    DBI::dbGetQuery(first_con$con, "SELECT COUNT(*) AS n FROM equity_curve WHERE run_id = ?",
                    params = list(first$run$run_id))$n, 0 )
  first_facts <- ledgr:::ledgr_corporate_action_rows(first_con$con, first$run$config$data$snapshot_id)
  first_report <- ledgr:::ledgr_corporate_action_composition_report( first_con$con, first$run$config$data$snapshot_id,
    first$run$run_id, shifted(first_facts, c(1L, 3L)) )
  testthat::expect_identical(first_report$source_fact_id, "at-1")
  testthat::expect_identical(first_report$entitled_parent_quantity, 2)
})

# Runs dividend posting under effective-close, next-open and boundary policies.
# ledgr-test-profile: review
testthat::test_that("public run posts one gross dividend and reports it", {
  ledgr_test_claim("LCL-0031", block = "LTB-0036", rule = "contract-result-corporate-actions",
    kind = "reference", faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated",
      "compiled_event_kinds_skipped", "cost_columns_short", "drop_hold",
      "entitlement_bound_after_fills", "fault_before_append", "fill_price_ulp",
      "post_cash_not_installed", "post_omitted", "targets_wrong_refusal"))
  bars <- corporate_action_cash_bars()
  fact_rows <- corporate_action_cash_rows( entitlement = bars$ts_utc[[2L]], knowledge = bars$ts_utc[[1L]],
    effective = bars$ts_utc[[4L]] )
  snapshot <- ledgr_snapshot_from_df( bars, facts = ledgr_facts(ledgr_facts_equity_corporate_actions(fact_rows)),
    price_basis = "split_adjusted" )
  withr::defer(ledgr_snapshot_close(snapshot))
  observed <- new.env(parent = emptyenv())
  observed$cash <- numeric()
  strategy <- function(ctx, params) {
    observed$cash <- c(observed$cash, ctx$cash)
    ledgr_strategy_result(ctx$hold(), observed_cash = ctx$cash) }
  experiment <- ledgr_experiment( snapshot, strategy, opening = ledgr_opening( cash = 1000, positions = c(AAA = 2),
      cost_basis = c(AAA = 100) ), cost_model = ledgr_cost_zero(), portfolio_state = list(observed_cash = 0) )
  run <- ledgr_run(experiment, run_id = "corporate-action-cash")
  withr::defer(close(run))
  opened <- ledgr:::ledgr_backtest_read_connection(run)
  withr::defer(opened$close())
  cash_events <- DBI::dbGetQuery( opened$con, paste( "SELECT * FROM ledger_events",
      "WHERE run_id = ? AND event_type = 'CASHFLOW' ORDER BY event_seq" ), params = list(run$run_id) )
  corporate <- which(cash_events$source == "corporate_action_cash")
  testthat::expect_length(corporate, 1L)
  testthat::expect_identical( unname(observed$cash), c(1000, 1002.5, 1002.5, 1002.5) )
  summary <- ledgr:::ledgr_corporate_action_summary(run)
  testthat::expect_identical(summary$corporate_action_fidelity, "modeled")
  testthat::expect_identical(summary$gross_cash_posted, 2.5)
  testthat::expect_identical(summary$late_arrival_count, 0L)
  testthat::expect_identical(summary$choice_counts[["cash_amount.gross"]], 1L)
  testthat::expect_identical( summary$choice_counts[["cash_posting.effective_close"]], 1L )
  next_open_observed <- new.env(parent = emptyenv())
  next_open_observed$cash <- numeric()
  next_open_strategy <- function(ctx, params) {
    next_open_observed$cash <- c(next_open_observed$cash, ctx$cash)
    ledgr_strategy_result(ctx$hold(), observed_cash = ctx$cash) }
  next_open_experiment <- ledgr_experiment( snapshot, next_open_strategy, opening = ledgr_opening( cash = 1000,
      positions = c(AAA = 2), cost_basis = c(AAA = 100) ), cost_model = ledgr_cost_zero(),
    corporate_action_policy = ledgr_corporate_actions( cash_posting = "next_open" ),
    portfolio_state = list(observed_cash = 0) )
  next_open_run <- ledgr_run( next_open_experiment, run_id = "corporate-action-cash-next-open" )
  withr::defer(close(next_open_run))
  next_open_con <- ledgr:::ledgr_backtest_read_connection(next_open_run)
  withr::defer(next_open_con$close())
  next_open_equity <- DBI::dbGetQuery( next_open_con$con, paste( "SELECT cash, equity FROM equity_curve",
      "WHERE run_id = ? ORDER BY ts_utc" ), params = list(next_open_run$run_id) )
  testthat::expect_identical( unname(next_open_equity$cash), c(1000, 1000, 1002.5, 1002.5) )
  testthat::expect_identical( unname(next_open_equity$equity), c(1200, 1180, 1092.5, 1094.5) )
  testthat::expect_identical( unname(next_open_observed$cash), c(1000, 1000, 1002.5, 1002.5) )
  config <- ledgr_config( snapshot = snapshot, universe = "AAA", strategy = strategy,
    backtest = ledgr_backtest_config( start = snapshot$metadata$start_date, end = snapshot$metadata$end_date,
      initial_cash = 1000 ), opening = ledgr_opening( cash = 1000, positions = c(AAA = 2), cost_basis = c(AAA = 100)
    ), cost_model_hash = ledgr:::ledgr_cost_model_hash(ledgr_cost_zero()),
    cost_plan_json = ledgr:::ledgr_cost_plan_json(ledgr_cost_zero()),
    strategy_state = ledgr:::ledgr_strategy_state_normalize( portfolio_state = list(observed_cash = 0) ),
    db_path = snapshot$db_path )
  ledgr:::ledgr_run_fold( config, run_id = "corporate-action-cash-resume", control = list(max_pulses = 1L),
    history_substrate = ledgr_test_config_substrate(config) )
  ledgr_run_config(config, run_id = "corporate-action-cash-resume", history_substrate = ledgr_test_config_substrate(config))
  reopened <- ledgr_run_open(snapshot, "corporate-action-cash-resume")
  withr::defer(close(reopened))
  reopened_summary <- ledgr:::ledgr_corporate_action_summary(reopened)
  testthat::expect_identical(reopened_summary$gross_cash_posted, 2.5)
  reopened_con <- ledgr:::ledgr_backtest_read_connection(reopened)
  withr::defer(reopened_con$close())
  posted_count <- DBI::dbGetQuery( reopened_con$con, paste( "SELECT COUNT(*) AS n FROM ledger_events",
      "WHERE run_id = ? AND event_type = 'CASHFLOW'", "AND source = 'corporate_action_cash'" ),
    params = list(reopened$run_id)
  )$n[[1L]]
  testthat::expect_identical(as.integer(posted_count), 1L)
  boundary_strategy <- function(ctx, params) {
    target <- ctx$hold()
    if (identical(ctx$ts_utc, params$decision_ts)) {
      target[["AAA"]] <- params$target }
    ledgr_strategy_result(target, observed_cash = ctx$cash) }
  boundary_experiment <- function(opening_quantity, snapshot_value = snapshot) {
    opening <- if (opening_quantity == 0) {
      ledgr_opening(cash = 1000)
    } else {
      ledgr_opening( cash = 1000, positions = c(AAA = opening_quantity), cost_basis = c(AAA = 100) ) }
    ledgr_experiment( snapshot_value, boundary_strategy, opening = opening, cost_model = ledgr_cost_zero(),
      portfolio_state = list(observed_cash = 0) ) }
  decision_params <- function(target) {
    list( decision_ts = ledgr:::ledgr_normalize_ts_utc(bars$ts_utc[[1L]]), target = target ) }
  seller <- ledgr_run( boundary_experiment(4), params = decision_params(0), run_id = "corporate-action-ex-date-seller"
  )
  withr::defer(close(seller))
  buyer <- ledgr_run( boundary_experiment(0), params = decision_params(4), run_id = "corporate-action-ex-date-buyer" )
  withr::defer(close(buyer))
  seller_fills <- ledgr_run_fills(seller)
  buyer_fills <- ledgr_run_fills(buyer)
  testthat::expect_identical(seller_fills$side, "SELL")
  testthat::expect_identical(buyer_fills$side, "BUY")
  testthat::expect_identical(seller_fills$ts_utc, bars$ts_utc[[2L]])
  testthat::expect_identical(buyer_fills$ts_utc, bars$ts_utc[[2L]])
  testthat::expect_identical( ledgr:::ledgr_corporate_action_summary(seller)$gross_cash_posted, 5 )
  testthat::expect_identical( ledgr:::ledgr_corporate_action_summary(buyer)$gross_cash_posted, 0 )
  late_rows <- corporate_action_cash_rows( entitlement = bars$ts_utc[[2L]], knowledge = bars$ts_utc[[3L]],
    effective = bars$ts_utc[[4L]] )
  late_snapshot <- ledgr_snapshot_from_df( bars, facts = ledgr_facts(ledgr_facts_equity_corporate_actions(late_rows)),
    price_basis = "split_adjusted" )
  withr::defer(ledgr_snapshot_close(late_snapshot))
  late_config <- ledgr_config( snapshot = late_snapshot, universe = "AAA", strategy = boundary_strategy,
    strategy_params = decision_params(0), backtest = ledgr_backtest_config( start = late_snapshot$metadata$start_date,
      end = late_snapshot$metadata$end_date, initial_cash = 1000 ), opening = ledgr_opening( cash = 1000,
      positions = c(AAA = 4), cost_basis = c(AAA = 100) ),
    cost_model_hash = ledgr:::ledgr_cost_model_hash(ledgr_cost_zero()),
    cost_plan_json = ledgr:::ledgr_cost_plan_json(ledgr_cost_zero()),
    strategy_state = ledgr:::ledgr_strategy_state_normalize( portfolio_state = list(observed_cash = 0) ),
    db_path = late_snapshot$db_path )
  partial <- ledgr:::ledgr_run_fold( late_config, run_id = "corporate-action-ex-date-resume",
    control = list(max_pulses = 2L), history_substrate = ledgr_test_config_substrate(late_config) )
  if (inherits(partial, "ledgr_backtest")) close(partial)
  ledgr_run_config( late_config, run_id = "corporate-action-ex-date-resume",
    history_substrate = ledgr_test_config_substrate(late_config) )
  resumed_boundary <- ledgr_run_open( late_snapshot, "corporate-action-ex-date-resume" )
  withr::defer(close(resumed_boundary))
  testthat::expect_identical( ledgr:::ledgr_corporate_action_summary(resumed_boundary)$gross_cash_posted, 5 )
  testthat::expect_identical( ledgr_run_fills(resumed_boundary)$ts_utc, bars$ts_utc[[2L]] )
  testthat::expect_error( ledgr_sweep( experiment, ledgr_grid_named(candidate = list(strategy = list())),
      stop_on_error = TRUE, compiled_accounting_model = "spot_fifo" ), class = "ledgr_compiled_spot_fifo_unavailable"
  )
})

# Runs four acquisition subtypes and reads their composition reports.
# ledgr-test-profile: review
testthat::test_that("acquisition composition reports four reconciled quantities", {
  ledgr_test_claim("LCL-0041", block = "LTB-0052", rule = "contract-result-corporate-actions",
    kind = "reference", faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated",
      "disposition_skipped", "drop_hold", "fault_before_append",
      "targets_wrong_refusal"))
  cases <- data.frame( subtype = c( "cash_acquisition", "stock_acquisition", "mixed_acquisition", "spin_off" ),
    event_count = c(1L, 1L, 1L, 0L), final_cash = c(1180, 1180, 1180, 1000),
    fidelity = c("modeled", "unsupported", "unsupported", "unsupported"), modeled_cash = c(180, 180, 180, 0),
    contractual = c(240, 50, 180, 50), difference = c(60, -130, 0, 50), successor = c(0, 50, 50, 50),
    stringsAsFactors = FALSE )
  for (i in seq_len(nrow(cases))) {
    value <- corporate_action_composition_run( cases$subtype[[i]], ledgr_corporate_actions_research(),
      paste0("composition-", i) )
    opened <- ledgr:::ledgr_backtest_read_connection(value$run)
    event_count <- DBI::dbGetQuery( opened$con, paste( "SELECT COUNT(*) AS n FROM ledger_events",
        "WHERE run_id = ? AND event_type = 'DISPOSITION'" ), params = list(value$run$run_id)
    )$n[[1L]]
    final_cash <- DBI::dbGetQuery( opened$con, paste( "SELECT cash FROM equity_curve WHERE run_id = ?",
        "ORDER BY ts_utc DESC LIMIT 1" ), params = list(value$run$run_id)
    )$cash[[1L]]
    opened$close()
    summary <- ledgr:::ledgr_corporate_action_summary(value$run)
    report <- summary$omitted_value
    testthat::expect_identical(as.integer(event_count), cases$event_count[[i]])
    testthat::expect_identical(as.numeric(final_cash), cases$final_cash[[i]])
    testthat::expect_identical( summary$corporate_action_fidelity, cases$fidelity[[i]] )
    testthat::expect_equal(report$modeled_cash_credited, cases$modeled_cash[[i]])
    testthat::expect_equal( report$estimated_contractual_consideration, cases$contractual[[i]] )
    testthat::expect_equal(report$difference, cases$difference[[i]])
    testthat::expect_equal( report$successor_exposure_not_represented, cases$successor[[i]] )
    testthat::expect_identical(report$entitled_parent_quantity, 2)
    testthat::expect_identical(report$valuation_ts_utc, as.POSIXct( "2020-01-02 16:00:00", tz = "UTC" ))
    testthat::expect_identical(report$estimate_label, "effective-date estimate")
    testthat::expect_identical(summary$unsupported_facts, as.integer(i > 1L))
    testthat::expect_identical(summary$affected_marked_exposure, 180)
    if (cases$subtype[[i]] == "mixed_acquisition") {
      facts <- ledgr:::ledgr_corporate_action_rows(ledgr:::get_connection(value$snapshot), value$snapshot$snapshot_id)
      empty <- function(rows) ledgr:::ledgr_corporate_action_composition_report(
        ledgr:::get_connection(value$snapshot), value$snapshot$snapshot_id, value$run$run_id, rows)
      dividend <- facts; dividend$subtype <- "ordinary_cash_dividend"
      unheld <- facts; unheld$parent_instrument_id <- "CCC"
      testthat::expect_identical(nrow(empty(data.frame())), 0L)
      testthat::expect_identical(nrow(empty(dividend)), 0L)
      testthat::expect_identical(nrow(empty(unheld)), 0L) }
    close(value$run)
    ledgr_snapshot_close(value$snapshot) }
})

# Runs unsupported quantities and injected identity failures against durable stores.
# ledgr-test-profile: review
testthat::test_that("quantity refusal and transaction identity fail closed", {
  ledgr_test_claim("LCL-0042", block = "LTB-0053", rule = "contract-result-corporate-actions",
    kind = "reference", faults = c("batch_fault", "drop_hold", "fault_before_append",
      "targets_wrong_refusal"))
  reported <- corporate_action_composition_run( "spin_off", ledgr_corporate_actions_research(),
    "composition-report-only" )
  withr::defer(close(reported$run))
  withr::defer(ledgr_snapshot_close(reported$snapshot))
  summary <- ledgr:::ledgr_corporate_action_summary(reported$run)
  testthat::expect_identical(summary$corporate_action_fidelity, "unsupported")
  testthat::expect_identical(summary$gross_cash_posted, 0)
  testthat::expect_identical(summary$modeled_terminal_proceeds, 0)
  strict_fixture <- corporate_action_composition_fixture("spin_off")
  withr::defer(ledgr_snapshot_close(strict_fixture$snapshot))
  strict_experiment <- ledgr_experiment( strict_fixture$snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr_opening( cash = 1000, positions = c(AAA = 2), cost_basis = c(AAA = 100) ),
    valuation_policy = ledgr_valuation_stale(1L), cost_model = ledgr_cost_zero(),
    corporate_action_policy = ledgr_corporate_actions_strict() )
  strict_run <- ledgr_run(strict_experiment, run_id = "composition-strict")
  withr::defer(close(strict_run))
  strict_completion <- ledgr_run_completion(strict_run)
  testthat::expect_identical(strict_completion$completion_status, "INCOMPLETE")
  testthat::expect_identical(strict_completion$stop_reason, "corporate_action_quantity_refused")
  pulses <- strict_fixture$pulses
  rows <- data.frame( fact_id = "acquisition-1", subtype = "mixed_acquisition", parent_instrument_id = "AAA",
    entitlement_time = pulses[[2L]], effective_time = pulses[[2L]], knowledge_time = pulses[[1L]], complete = TRUE,
    gross_cash_per_parent_unit = 65, gross_cash_validated = TRUE, recipient_instrument_id = "BBB",
    recipient_identity_validated = TRUE, recipient_quantity_per_parent_unit = 0.5,
    recipient_quantity_validated = TRUE, stringsAsFactors = FALSE )
  events <- rbind( ledgr:::ledgr_accounting_rows( event_id = "cash", run_id = "r",
      ts_utc = as.POSIXct("2020-01-01 16:00:00", tz = "UTC"),
      event_type = "CASHFLOW", instrument_id = "AAA", side = NA_character_,
      qty = NA_real_, price = NA_real_, fee = 0, event_seq = 1L,
      cash_delta = 1, position_delta = 0, source = "corporate_action_cash",
      source_fact_id = "acquisition-1", entitled_quantity = 1,
      gross_cash_per_parent_unit = 1, amount_policy_id = "gross",
      posting_policy_id = "effective_close", late_arrival = FALSE, affected_marked_exposure = 0 ),
    ledgr:::ledgr_accounting_rows( event_id = "disposition", run_id = "r",
      ts_utc = as.POSIXct("2020-01-02 16:00:00", tz = "UTC"),
      event_type = "DISPOSITION", instrument_id = "AAA", side = NA_character_,
      qty = 1, price = 10, fee = 0, event_seq = 2L, cash_delta = 10, position_delta = -1,
      source = "corporate_action_disposition", source_fact_id = "acquisition-1",
      disposition_policy_id = "p", disposition_choice = "last_mark",
      disposition_basis = "evidence", mark_source = "current_close",
      mark_source_ts_utc = as.POSIXct("2020-01-02 16:00:00", tz = "UTC"),
      mark_age = 0L, affected_marked_exposure = 10, position_before = 1, realized_model_pnl = 0 ) )
  ledgr_test_expect_refusal("corporate-actions", "double_credit", ledgr:::ledgr_corporate_action_plan( rows,
      ledgr:::ledgr_corporate_action_policy_identity( ledgr_corporate_actions_research() ), pulses, c("AAA", "BBB"),
      existing_events = events ))
})

testthat::test_that("DISPOSITION is prepared, constrained and replays through FIFO", {
  ledgr_test_claim("LCL-0039", block = "LTB-0050", rule = "contract-result-corporate-actions",
    kind = "reference")
  fixture <- corporate_action_disposition_plan()
  emitted <- list()
  handler <- list( append_event_rows = function(rows) emitted[[length(emitted) + 1L]] <<- rows )
  result <- fixture$plan$post_disposition( index = 2L, run_id = "disposition-core", event_seq = 1L,
    output_handler = handler, state_value = corporate_action_disposition_state(),
    valuation = corporate_action_disposition_valuation() )
  testthat::expect_identical(result$state$cash, 1180)
  testthat::expect_identical(unname(result$state$positions), 0)
  testthat::expect_identical( ledgr:::ledgr_lot_book_live_count(result$state$lot_state, 1L), 0L )
  testthat::expect_identical(result$state$lot_state$realized_pnl, -20)
  event <- emitted[[1L]]
  testthat::expect_identical(event$event_type, "DISPOSITION")
  testthat::expect_identical(event$source_fact_id, "acquisition-1")
  testthat::expect_identical(event$qty, 2)
  testthat::expect_identical(event$price, 90)
  testthat::expect_identical(event$position_before, 2)
  testthat::expect_identical(event$realized_model_pnl, -20)
  testthat::expect_false(any(c( "subtype", "equity_subtype", "vendor_subtype"
  ) %in% names(event)))
  prepared <- ledgr:::ledgr_prepare_accounting_events(emitted[[1L]], "AAA")
  replay <- ledgr:::ledgr_replay_accounting_events( prepared, initial_cash = 1000, initial_positions = c(AAA = 2),
    lot_state = ledgr:::ledgr_lot_book_from_opening( "AAA", positions = c(AAA = 2), cost_basis = c(AAA = 100) ) )
  testthat::expect_identical(replay$cash, 1180)
  testthat::expect_identical(unname(replay$positions), 0)
  testthat::expect_identical(replay$lot_state$realized_pnl, -20)
  forbidden <- emitted[[1L]]
  forbidden$vendor_subtype <- "MERGER"
  ledgr_test_expect_refusal("corporate-actions", "disposition_vendor_subtype",
    ledgr:::ledgr_prepare_accounting_events(forbidden, "AAA"))
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ":memory:")
  withr::defer(DBI::dbDisconnect(con, shutdown = TRUE))
  ledgr_create_schema(con)
  testthat::expect_no_error(DBI::dbAppendTable(con, "ledger_events", emitted[[1L]]))
  unknown <- emitted[[1L]]
  unknown$event_id <- "unknown-event"
  unknown$event_seq <- 3L
  unknown$event_type <- "UNKNOWN"
  testthat::expect_error(DBI::dbAppendTable(con, "ledger_events", unknown))
})

# Runs terminal disposition policies and checks refused stores for mutation.
# ledgr-test-profile: review
testthat::test_that("terminal mark policy disposes or refuses without mutation", {
  ledgr_test_claim("LCL-0040", block = "LTB-0051", rule = "contract-result-corporate-actions",
    kind = "reference", faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated",
      "drop_hold", "fault_before_append", "targets_wrong_refusal"))
  emitted <- list()
  handler <- list( append_event_rows = function(rows) emitted[[length(emitted) + 1L]] <<- rows )
  expired <- corporate_action_disposition_plan(ledgr_corporate_actions( held_terminal_position = "last_mark" ))
  expired_result <- expired$plan$post_disposition( 2L, "last-mark", 1L, handler, corporate_action_disposition_state(),
    corporate_action_disposition_valuation( mark = NA_real_, reference = 80, age = 3L, source = "expired_close" ) )
  testthat::expect_identical(expired_result$state$cash, 1160)
  testthat::expect_identical(emitted[[1L]]$mark_age, 3L)
  testthat::expect_identical(emitted[[1L]]$mark_source, "expired_close")
  stale <- corporate_action_disposition_plan()
  stale_result <- stale$plan$post_disposition( 2L, "permitted-stale", 1L, handler,
    corporate_action_disposition_state(), corporate_action_disposition_valuation( mark = 85, reference = 85, age = 1L,
      source = "stale_close" ) )
  testthat::expect_identical(stale_result$state$cash, 1170)
  testthat::expect_identical(emitted[[2L]]$mark_age, 1L)
  testthat::expect_identical(emitted[[2L]]$mark_source, "stale_close")
  unavailable <- corporate_action_disposition_plan()
  untouched <- corporate_action_disposition_state()
  before <- unserialize(serialize(untouched, NULL))
  no_mark <- unavailable$plan$post_disposition( 2L, "no-mark", 1L, handler, untouched,
    corporate_action_disposition_valuation( mark = NA_real_, reference = NA_real_, age = NA_integer_,
      source = "missing" ) )
  testthat::expect_identical(no_mark$dispositions, 0L)
  testthat::expect_identical(no_mark$stopped$ids, "AAA")
  testthat::expect_identical(no_mark$stopped$reason_code, "terminal_mark_unavailable")
  testthat::expect_identical(no_mark$state, before)
  testthat::expect_identical(untouched, before)
  testthat::expect_length(emitted, 2L)
  snapshot <- corporate_action_disposition_snapshot()
  withr::defer(ledgr_snapshot_close(snapshot))
  experiment <- function(policy) {
    ledgr_experiment( snapshot, function(ctx, params) ctx$hold(), opening = ledgr_opening( cash = 1000,
        positions = c(AAA = 2), cost_basis = c(AAA = 100) ), valuation_policy = ledgr_valuation_stale(1L),
      cost_model = ledgr_cost_zero(), corporate_action_policy = policy ) }
  modeled <- ledgr_run( experiment(ledgr_corporate_actions_research()), run_id = "disposition-public-modeled" )
  withr::defer(close(modeled))
  opened <- ledgr:::ledgr_backtest_read_connection(modeled)
  withr::defer(opened$close())
  run_row <- DBI::dbGetQuery( opened$con, "SELECT status FROM runs WHERE run_id = ?", params = list(modeled$run_id) )
  disposition <- DBI::dbGetQuery( opened$con, paste( "SELECT * FROM ledger_events WHERE run_id = ?",
      "AND event_type = 'DISPOSITION'" ), params = list(modeled$run_id) )
  testthat::expect_identical(run_row$status, "DONE")
  testthat::expect_equal(nrow(disposition), 1L)
  summary <- ledgr:::ledgr_corporate_action_summary(modeled)
  testthat::expect_identical(summary$modeled_terminal_proceeds, 180)
  testthat::expect_identical(summary$positions_disposed, 1L)
  testthat::expect_identical(summary$realized_model_pnl, -20)
  strict <- ledgr_run( experiment(ledgr_corporate_actions_strict()), run_id = "disposition-public-strict" )
  withr::defer(close(strict))
  strict_opened <- ledgr:::ledgr_backtest_read_connection(strict)
  withr::defer(strict_opened$close())
  strict_run <- DBI::dbGetQuery( strict_opened$con, "SELECT status FROM runs WHERE run_id = ?",
    params = list(strict$run_id) )
  strict_completion <- DBI::dbGetQuery( strict_opened$con, "SELECT stop_reason FROM run_completion WHERE run_id = ?",
    params = list(strict$run_id) )
  strict_dispositions <- DBI::dbGetQuery( strict_opened$con, paste(
      "SELECT COUNT(*) AS n FROM ledger_events WHERE run_id = ?", "AND event_type = 'DISPOSITION'" ),
    params = list(strict$run_id) )
  testthat::expect_identical(strict_run$status, "INCOMPLETE")
  testthat::expect_identical( strict_completion$stop_reason, "terminal_settlement_unsupported" )
  testthat::expect_identical(as.integer(strict_dispositions$n), 0L)
})

# Runs research and strict policies for held, unheld and unsupported facts on both clocks.
# ledgr-test-profile: review
testthat::test_that("a held refused dividend is counted and reads unsupported", {
  ledgr_test_claim("LCL-1259", block = "LTB-0451", rule = "contract-result-corporate-actions",
    kind = "reference", faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated",
      "clean_rule_ignores_marks", "context_lost_at_growth", "cost_columns_short",
      "disposition_skipped", "drop_hold", "fault_before_append",
      "fill_price_ulp", "lifetime_after_blocked_scheduled", "post_omitted",
      "targets_wrong_refusal"),
    defect = "Held refused facts contribute to unsupported fidelity and exercised report-only choice counts.")
  days <- refused_fact_days()
  rows <- rbind( refused_fact_rows("div_paid", "AAA", days[[5]], cash = 0.5),
    refused_fact_rows("div_refused", "AAA", days[[7]], reason = "basis_unverified"),
    refused_fact_rows("div_unheld", "BBB", days[[7]], reason = "basis_unverified"),
    refused_fact_rows("div_other", "BBB", days[[8]], reason = "same_date_unresolved") )
  availability <- scale_test_events_snapshot( corporate_actions = ledgr_facts_equity_corporate_actions(rows) )
  on.exit(ledgr_snapshot_close(availability), add = TRUE)
  dense <- refused_fact_dense_snapshot(rows)
  on.exit(ledgr_snapshot_close(dense), add = TRUE)
  for (mode in c("availability", "dense")) {
    snapshot <- if (mode == "availability") availability else dense
    bt <- ledgr_run( refused_fact_experiment(snapshot, ledgr_corporate_actions_research(), mode == "availability"),
      run_id = paste0("refused_research_", mode) )
    summary <- ledgr_corporate_action_summary(bt)
    printed <- capture.output(summary(bt))
    status <- ledgr_run_info(snapshot, bt$run_id)$status
    testthat::expect_identical(summary$choice_counts[c("unsupported_quantity.report_only", "unsupported_quantity.refuse")],
      c(unsupported_quantity.report_only = 1L, unsupported_quantity.refuse = 0L))
    testthat::expect_identical(summary$choice_counts[["cash_amount.gross"]], 1L)
    testthat::expect_true("    unsupported_quantity.report_only: 1" %in% printed)
    close(bt)
    info <- paste("mode:", mode)
    testthat::expect_identical(status, "DONE", info = info)
    testthat::expect_identical(summary$corporate_action_fidelity, "unsupported", info = info)
    testthat::expect_identical(summary$unsupported_facts, 1L, info = info)
    testthat::expect_identical(summary$gross_cash_posted, 5, info = info)
    testthat::expect_identical( summary$refusal_counts, c(basis_unverified = 1L, same_date_unresolved = 0L),
      info = info )
    testthat::expect_identical( summary$refusal_entitled_quantity, c(basis_unverified = 10, same_date_unresolved = 0),
      info = info )
    testthat::expect_identical( summary$sealed_refusal_counts, c(basis_unverified = 2L, same_date_unresolved = 1L),
      info = info )
    expected_lines <- c( "Economic events: UNSUPPORTED - supplied effects were not represented", "  Refusal reasons:",
      "    basis_unverified: 1 (entitled quantity 10)", "    same_date_unresolved: 0", "  Sealed refusal reasons:",
      "    basis_unverified: 2", "    same_date_unresolved: 1" )
    testthat::expect_true( all(expected_lines %in% printed),
      info = paste(info, "missing:", paste(setdiff(expected_lines, printed), collapse = " | ")) ) }
  local({
  days <- refused_fact_days()
  refused_rows <- rbind( refused_fact_rows("div_paid", "AAA", days[[5]], cash = 0.5),
    refused_fact_rows("div_refused", "AAA", days[[7]], reason = "basis_unverified"),
    refused_fact_rows("div_unheld", "BBB", days[[7]], reason = "basis_unverified"),
    refused_fact_rows("div_other", "BBB", days[[8]], reason = "same_date_unresolved") )
  unmodeled <- refused_fact_rows("div_unknown", "AAA", days[[6]], cash = 0.25)
  unmodeled$subtype <- "cash_dividend"
  pad <- function(x, recipient = NA_character_, per_unit = NA_real_) {
    x$recipient_instrument_id <- recipient
    x$recipient_identity_validated <- !is.na(recipient)
    x$recipient_quantity_per_parent_unit <- per_unit
    x$recipient_quantity_validated <- !is.na(recipient)
    x }
  spin_off <- refused_fact_rows("ca_spin_off", "AAA", days[[6]], cash = 0.25)
  spin_off$subtype <- "spin_off"
  spin_off$gross_cash_per_parent_unit <- NA_real_
  spin_off$gross_cash_validated <- FALSE
  cases <- list( mixed = list(rows = rbind(refused_rows, unmodeled), route = 2L),
    composition = list(rows = rbind(pad(refused_rows), pad(spin_off, "BBB", 0.5)), route = 2L) )
  for (name in names(cases)) {
    rows <- cases[[name]]$rows
    availability <- scale_test_events_snapshot( corporate_actions = ledgr_facts_equity_corporate_actions(rows) )
    dense <- refused_fact_dense_snapshot(rows)
    for (mode in c("availability", "dense")) {
      snapshot <- if (mode == "availability") availability else dense
      bt <- ledgr_run( refused_fact_experiment(snapshot, ledgr_corporate_actions_research(), mode == "availability"),
        run_id = paste0("report_only_", name, "_", mode) )
      summary <- ledgr_corporate_action_summary(bt)
      printed <- capture.output(summary(bt))
      close(bt)
      info <- paste("case:", name, "mode:", mode)
      route <- cases[[name]]$route
      testthat::expect_identical(summary$unsupported_facts, route, info = info)
      testthat::expect_identical(sum(summary$refusal_counts), 1L, info = info)
      testthat::expect_identical(
        summary$choice_counts[c("unsupported_quantity.report_only", "unsupported_quantity.refuse")],
        c(unsupported_quantity.report_only = route, unsupported_quantity.refuse = 0L), info = info )
      testthat::expect_identical(summary$choice_counts[["cash_amount.gross"]], 1L, info = info)
      testthat::expect_true( sprintf("    unsupported_quantity.report_only: %d", route) %in% printed, info = info ) }
    ledgr_snapshot_close(availability)
    ledgr_snapshot_close(dense) } })
  local({
  days <- pit_consistency_days()
  at <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  buy_day <- as.character(days[[1]])
  buy_aaa <- function(ctx, params) {
    target <- ctx$hold()
    if (identical(substr(ctx$ts_utc, 1, 10), buy_day)) target[["AAA"]] <- 1
    target }
  run_summary <- function(snapshot, run_id, policy, ...) {
    exp <- ledgr_experiment(snapshot, buy_aaa, cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000),
      corporate_action_policy = policy, ... )
    bt <- ledgr_run(exp, run_id = run_id)
    on.exit(close(bt))
    ledgr_corporate_action_summary(bt) }
  pit <- list(universe = ledgr_universe_members("u"), valuation_policy = ledgr_valuation_stale(2))
  unknown <- scale_test_events_snapshot(corporate_actions = pit_consistency_ca("cash_dividend", "AAA", at(days[[5]]), at(days[[6]])))
  on.exit(ledgr_snapshot_close(unknown), add = TRUE)
  research <- do.call(run_summary, c(list(unknown, "unknown_research", ledgr_corporate_actions_research()), pit))
  testthat::expect_identical(research$corporate_action_fidelity, "unsupported")
  testthat::expect_identical(research$unsupported_facts, 1L)
  testthat::expect_identical(research$gross_cash_posted, 0)
  do.call(run_summary, c(list(unknown, "unknown_strict", ledgr_corporate_actions_strict()), pit))
  testthat::expect_identical(
    DBI::dbGetQuery(ledgr:::get_connection(unknown), "SELECT stop_reason FROM run_completion WHERE run_id = 'unknown_strict'")$stop_reason,
    "corporate_action_quantity_refused" )
  unheld <- scale_test_events_snapshot(corporate_actions = pit_consistency_ca("cash_dividend", "BBB", at(days[[5]]), at(days[[7]])))
  on.exit(ledgr_snapshot_close(unheld), add = TRUE)
  quiet <- do.call(run_summary, c(list(unheld, "unknown_unheld", ledgr_corporate_actions_research()), pit))
  testthat::expect_identical(quiet$corporate_action_fidelity, "none")
  testthat::expect_identical(quiet$unsupported_facts, 0L)
  dense_bars <- data.frame( instrument_id = rep(c("AAA", "CCC"), each = 5), ts_utc = rep(at(days[1:5]), 2),
    open = 10, high = 10, low = 10, close = 10, volume = 1 )
  dense <- ledgr_snapshot_from_df( dense_bars,
    db_path = tempfile(fileext = ".duckdb"), price_basis = "split_adjusted",
    facts = ledgr_facts(pit_consistency_ca("cash_acquisition", "AAA", at(days[[3]]), at(days[[4]]))) )
  on.exit(ledgr_snapshot_close(dense), add = TRUE)
  dense_research <- run_summary(dense, "dense_research", ledgr_corporate_actions_research(), universe = c("AAA", "CCC"))
  testthat::expect_identical(dense_research$corporate_action_fidelity, "unsupported")
  testthat::expect_identical(dense_research$unsupported_facts, 1L)
  dense_strict <- run_summary( dense, "dense_strict", ledgr_corporate_actions_strict(), universe = c("AAA", "CCC") )
  testthat::expect_identical(dense_strict$corporate_action_fidelity, "unsupported")
  dense_info <- ledgr_run_info(dense, "dense_strict")
  testthat::expect_identical(dense_info$completion_status, "INCOMPLETE")
  testthat::expect_identical(dense_info$stop_reason, "terminal_settlement_unsupported")
  dense_sweep <- ledgr_sweep( ledgr_experiment(dense, buy_aaa,
      universe = c("AAA", "CCC"), cost_model = ledgr_cost_zero(),
      opening = ledgr_opening(cash = 1000), corporate_action_policy = ledgr_corporate_actions_strict() ),
    ledgr_grid_named(a = list(strategy = list())) )
  testthat::expect_identical(dense_sweep$status[[1L]], "INCOMPLETE")
  testthat::expect_true(is.na(dense_sweep$error_class[[1L]]))
  testthat::expect_identical(dense_sweep$stop_reason[[1L]], "terminal_settlement_unsupported") })
})

# Runs and reopens strict refusals on declared-session and bar-native clocks.
# ledgr-test-profile: review
testthat::test_that("the strict preset refuses a held refused fact in each mode's existing form", {
  ledgr_test_claim("LCL-1260", block = "LTB-0452", rule = "contract-result-corporate-actions",
    kind = "negative", faults = c("batch_fault", "clean_rule_ignores_marks", "context_lost_at_growth", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "targets_wrong_refusal"))
  days <- refused_fact_days()
  rows <- rbind( refused_fact_rows("div_refused", "AAA", days[[7]], reason = "basis_unverified"),
    refused_fact_rows("div_unheld", "BBB", days[[7]], reason = "basis_unverified") )
  testthat::expect_identical( ledgr_corporate_actions_research()$identity$unsupported_quantity,
    "ledgr.corporate_action.unsupported_quantity.report_only.v002" )
  testthat::expect_identical( ledgr_corporate_actions_strict()$identity$unsupported_quantity,
    "ledgr.corporate_action.unsupported_quantity.refuse.v002" )
  availability <- scale_test_events_snapshot( corporate_actions = ledgr_facts_equity_corporate_actions(rows) )
  on.exit(ledgr_snapshot_close(availability), add = TRUE)
  bt <- ledgr_run( refused_fact_experiment(availability, ledgr_corporate_actions_strict(), TRUE),
    run_id = "refused_strict_availability" )
  completion <- ledgr_run_completion(bt)
  summary <- ledgr_corporate_action_summary(bt)
  testthat::expect_identical(summary$choice_counts[c("unsupported_quantity.report_only", "unsupported_quantity.refuse")],
    c(unsupported_quantity.report_only = 0L, unsupported_quantity.refuse = 0L))
  close(bt)
  testthat::expect_identical(ledgr_run_info(availability, "refused_strict_availability")$status, "INCOMPLETE")
  testthat::expect_identical(completion$stop_reason, "corporate_action_quantity_refused")
  stopped <- DBI::dbGetQuery( ledgr:::get_connection(availability),
    "SELECT ts_utc, instrument_id, reason_code FROM run_diagnostics WHERE run_id = ? AND outcome = 'stopped'",
    params = list("refused_strict_availability") )
  testthat::expect_identical(stopped$instrument_id, "AAA")
  testthat::expect_identical(stopped$reason_code, "corporate_action_quantity_refused")
  testthat::expect_equal(as.POSIXct(stopped$ts_utc, tz = "UTC"), refused_fact_at(days[[7]]), ignore_attr = TRUE)
  testthat::expect_identical(summary$corporate_action_fidelity, "unsupported")
  testthat::expect_identical(summary$refusal_counts, c(basis_unverified = 1L))
  testthat::expect_identical(summary$sealed_refusal_counts, c(basis_unverified = 2L))
  dense <- refused_fact_dense_snapshot(rows)
  on.exit(ledgr_snapshot_close(dense), add = TRUE)
  dense_bt <- ledgr_run( refused_fact_experiment(dense, ledgr_corporate_actions_strict(), FALSE),
    run_id = "refused_strict_dense" )
  dense_completion <- ledgr_run_completion(dense_bt)
  dense_summary <- ledgr_corporate_action_summary(dense_bt)
  close(dense_bt)
  testthat::expect_identical(ledgr_run_info(dense, "refused_strict_dense")$status, "INCOMPLETE")
  testthat::expect_identical(dense_completion$stop_reason, "corporate_action_quantity_refused")
  dense_stopped <- DBI::dbGetQuery( ledgr:::get_connection(dense),
    "SELECT instrument_id, reason_code FROM run_diagnostics WHERE run_id = ? AND outcome = 'stopped'",
    params = list("refused_strict_dense") )
  testthat::expect_identical(dense_stopped$instrument_id, "AAA")
  testthat::expect_identical(dense_stopped$reason_code, "corporate_action_quantity_refused")
  testthat::expect_identical(dense_summary$corporate_action_fidelity, "unsupported")
})

testthat::test_that("a cash refusal preserves its typed prefix on reopen and rerun", {
  ledgr_test_claim("LCL-1267", block = "LTB-0228", rule = "contract-result-corporate-actions",
    kind = "reference", faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp", "post_omitted", "targets_wrong_refusal"))
  days <- pit_consistency_days()
  at <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  dividend <- pit_consistency_ca("ordinary_cash_dividend", "AAA", at(days[[5]]), at(days[[5]]))
  snapshot <- scale_test_events_snapshot(corporate_actions = dividend)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  con <- ledgr:::get_connection(snapshot)
  buy_day <- as.character(days[[1]])
  buy_aaa <- function(ctx, params) {
    target <- ctx$hold()
    if (identical(substr(ctx$ts_utc, 1, 10), buy_day)) target[["AAA"]] <- 1
    target }
  exp <- ledgr_experiment( snapshot, buy_aaa,
    universe = ledgr_universe_members("u"), valuation_policy = ledgr_valuation_stale(2),
    cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000),
    corporate_action_policy = ledgr_corporate_actions_strict() )
  bt <- ledgr_run(exp, run_id = "strict_cash")
  close(bt)
  stored <- pit_consistency_stored(con, "strict_cash")
  testthat::expect_identical(ledgr_run_info(snapshot, "strict_cash")$status, "INCOMPLETE")
  testthat::expect_identical(stored$completion$intended_terminal_status, "INCOMPLETE")
  testthat::expect_identical(stored$completion$stop_reason, "corporate_action_cash_refused")
  testthat::expect_identical(nrow(stored$equity), 4L)
  testthat::expect_equal(as.POSIXct(stored$completion$achieved_end_utc, tz = "UTC"), at(days[[4]]), ignore_attr = TRUE)
  testthat::expect_identical(stored$ledger$event_type, "FILL")
  stop_row <- stored$diagnostics[stored$diagnostics$outcome == "stopped", , drop = FALSE]
  testthat::expect_identical(stop_row$reason_code, "corporate_action_cash_refused")
  testthat::expect_identical(stop_row$instrument_id, "AAA")
  reopened <- ledgr_run_open(snapshot, "strict_cash")
  testthat::expect_identical(ledgr_run_completion(reopened)$stop_reason, "corporate_action_cash_refused")
  testthat::expect_identical(ledgr_corporate_action_summary(reopened)$corporate_action_fidelity, "unsupported")
  close(reopened)
  close(ledgr_run(exp, run_id = "strict_cash"))
  testthat::expect_identical(pit_consistency_stored(con, "strict_cash"), stored)
})

# Runs absent, unused and modeled facts and checks live and reopened public output.
# ledgr-test-profile: review
testthat::test_that("ordinary results distinguish absent from unused facts", {
  ledgr_test_claim("LCL-0029", block = "LTB-0034", rule = "contract-result-corporate-actions",
    kind = "reference", faults = c("batch_fault", "drop_hold", "fault_before_append",
      "sizing_skip_recorded", "targets_wrong_refusal"))
  bars_only <- corporate_action_result_fixture(FALSE)
  withr::defer({
    close(bars_only$bt)
    ledgr_snapshot_close(bars_only$snapshot) })
  supplied <- corporate_action_result_fixture(TRUE)
  withr::defer({
    close(supplied$bt)
    ledgr_snapshot_close(supplied$snapshot) })
  absent <- ledgr_corporate_action_summary(bars_only$bt)
  none <- ledgr_corporate_action_summary(supplied$bt)
  testthat::expect_identical(absent$corporate_action_fidelity, "not_supplied")
  testthat::expect_identical(none$corporate_action_fidelity, "none")
  testthat::expect_identical(absent$price_basis, "undeclared")
  testthat::expect_identical( absent$selected_settings, c( cash_amount = "gross", cash_posting = "effective_close",
      held_terminal_position = "last_permissible", unsupported_quantity = "report_only",
      frozen_terminal_position = "write_off" ) )
  testthat::expect_identical( absent$selected_identities, c(
      cash_amount = "ledgr.corporate_action.cash_amount.gross.v001",
      cash_posting = "ledgr.corporate_action.cash_posting.effective_close.v001",
      held_terminal_position = "ledgr.corporate_action.held_terminal_position.last_permissible.v002",
      unsupported_quantity = "ledgr.corporate_action.unsupported_quantity.report_only.v002",
      frozen_terminal_position = "ledgr.corporate_action.frozen_terminal_position.write_off.v001" ) )
  testthat::expect_identical( names(absent$selected_settings), names(absent$selected_identities) )
  testthat::expect_identical( none$selected_settings, c( cash_amount = "gross", cash_posting = "effective_close",
      held_terminal_position = "last_permissible", unsupported_quantity = "report_only",
      frozen_terminal_position = "write_off" ) )
  testthat::expect_identical( none$selected_identities, c(
      cash_amount = "ledgr.corporate_action.cash_amount.gross.v001",
      cash_posting = "ledgr.corporate_action.cash_posting.effective_close.v001",
      held_terminal_position = "ledgr.corporate_action.held_terminal_position.last_permissible.v002",
      unsupported_quantity = "ledgr.corporate_action.unsupported_quantity.report_only.v002",
      frozen_terminal_position = "ledgr.corporate_action.frozen_terminal_position.write_off.v001" ) )
  testthat::expect_true(all(none$choice_counts == 0L))
  testthat::expect_identical(none$refusal_counts, c(missing_terms = 0L))
  testthat::expect_identical(none$late_arrival_count, 0L)
  testthat::expect_identical(none$affected_marked_exposure, 0)
  testthat::expect_identical(none$gross_cash_posted, 0)
  testthat::expect_identical(none$modeled_terminal_proceeds, 0)
  testthat::expect_identical(none$positions_disposed, 0L)
  testthat::expect_identical(none$realized_model_pnl, 0)
  testthat::expect_identical(none$unsupported_facts, 0L)
  ordinary <- capture.output(print(bars_only$bt))
  testthat::expect_true(any( ordinary == "Economic events: NOT SUPPLIED - returns may omit distributions" ))
  testthat::expect_true(any( ordinary == "Price basis: UNDECLARED - distribution double counting cannot be ruled out"
  ))
  detailed <- capture.output(summary(supplied$bt))
  expected_lines <- c( "Economic events: NONE - supplied facts did not affect held instruments",
    "  Setting cash_amount:               gross",
    "  Identity cash_amount:              ledgr.corporate_action.cash_amount.gross.v001", "    cash_amount.gross: 0",
    "    missing_terms: 0", "  Late arrivals:               0", "  Affected marked exposure:    0" )
  zero_fields <- c( "Gross cash posted", "Modeled terminal proceeds", "Positions disposed",
    "Realized model P&L", "Unsupported facts" )
  testthat::expect_true(all(vapply(zero_fields, function(label) {
    any(grepl(paste0("^  ", label, ":[ ]+0$"), detailed))
  }, logical(1))))
  testthat::expect_true( all(expected_lines %in% detailed),
    info = paste("missing:", paste(setdiff(expected_lines, detailed), collapse = " | ")) )
  ledgr_test_expect_refusal("corporate-actions", "invalid_fidelity",
    ledgr:::ledgr_corporate_action_fidelity("evidenced"))
  testthat::expect_identical(none$sealed_refusal_counts, c(missing_terms = 1L))
  testthat::expect_identical(none$refusal_counts, c(missing_terms = 0L))
  testthat::expect_identical(none$refusal_entitled_quantity, c(missing_terms = 0))
  testthat::expect_identical(none$corporate_action_fidelity, "none")
  detailed <- capture.output(summary(supplied$bt))
  sealed_at <- match("  Sealed refusal reasons:", detailed)
  testthat::expect_false(is.na(sealed_at))
  testthat::expect_identical(detailed[[sealed_at + 1L]], "    missing_terms: 1")
  strict <- ledgr_run( ledgr_experiment(opening = ledgr_opening(cash = 100000), supplied$snapshot,
      function(ctx, params) ctx$flat(), cost_model = ledgr_cost_zero(),
      corporate_action_policy = ledgr_corporate_actions_strict() ), run_id = "facts-none-strict" )
  withr::defer(close(strict))
  testthat::expect_identical(ledgr_run_info(supplied$snapshot, "facts-none-strict")$status, "DONE")
  strict_summary <- ledgr_corporate_action_summary(strict)
  testthat::expect_identical(strict_summary$corporate_action_fidelity, "none")
  testthat::expect_identical(strict_summary$refusal_counts, c(missing_terms = 0L))
  testthat::expect_identical(strict_summary$sealed_refusal_counts, c(missing_terms = 1L))
  states <- c("not_supplied", "none", "modeled", "unsupported")
  expected <- c( "Economic events: NOT SUPPLIED - returns may omit distributions",
    "Economic events: NONE - supplied facts did not affect held instruments",
    "Economic events: MODELED - configured settlement conventions were exercised",
    "Economic events: UNSUPPORTED - supplied effects were not represented" )
  actual <- vapply(states, function(state) {
    ledgr:::ledgr_corporate_action_headline(list(corporate_action_fidelity = state))
  }, character(1))
  testthat::expect_identical(unname(actual), expected)
  testthat::expect_true(exists("ledgr_corporate_action_summary", asNamespace("ledgr")))
  source <- paste(
    readLines(file.path(ledgr_test_source_root(), "R", "corporate-action-results.R"), warn = FALSE),
    collapse = "\n"
  )
  retired <- paste("Corporate", "actions:")
  testthat::expect_false(grepl(retired, source, fixed = TRUE))
  testthat::expect_match(
    source,
    "ledgr_corporate_action_summary <- function",
    fixed = TRUE
  )

  dates <- as.Date("2020-01-01") + 0:2
  bars <- ledgr_test_make_bars("AAA", dates)
  rows <- data.frame(
    fact_id = "cash_fact",
    subtype = "ordinary_cash_dividend",
    parent_instrument_id = "AAA",
    entitlement_time = as.POSIXct("2020-01-02 00:00:00", tz = "UTC"),
    effective_time = as.POSIXct("2020-01-02 00:00:00", tz = "UTC"),
    knowledge_time = as.POSIXct("2020-01-01 00:00:00", tz = "UTC"),
    complete = TRUE,
    refusal_reason = NA_character_,
    provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = 1.25,
    gross_cash_validated = TRUE,
    recipient_identity_validated = FALSE,
    recipient_quantity_validated = FALSE,
    source = "modeled-headline",
    stringsAsFactors = FALSE
  )
  facts <- ledgr_facts(ledgr_facts_equity_corporate_actions(rows))
  modeled_snapshot <- ledgr_snapshot_from_df(
    bars,
    facts = facts,
    price_basis = "split_adjusted"
  )
  on.exit(ledgr_snapshot_close(modeled_snapshot), add = TRUE)
  modeled_exp <- ledgr_experiment(
    modeled_snapshot,
    function(ctx, params) ctx$hold(),
    opening = ledgr_opening(
      cash = 1000,
      positions = c(AAA = 1),
      cost_basis = c(AAA = 100)
    ),
    cost_model = ledgr_cost_zero()
  )
  modeled_run <- ledgr_run(modeled_exp, run_id = "modeled-headline")
  on.exit(close(modeled_run), add = TRUE)
  modeled_expected <- expected[[3L]]
  testthat::expect_true(modeled_expected %in% capture.output(print(modeled_run)))
  testthat::expect_true(modeled_expected %in% capture.output(summary(modeled_run)))
  modeled_reopened <- ledgr_run_open(modeled_snapshot, modeled_run$run_id)
  on.exit(close(modeled_reopened), add = TRUE)
  testthat::expect_true(
    modeled_expected %in% capture.output(print(modeled_reopened))
  )
  testthat::expect_true(
    modeled_expected %in% capture.output(summary(modeled_reopened))
  )
})

# Runs fractional closes, opposing lots and reductions on two clock types.
# ledgr-test-profile: review
testthat::test_that("fractional lot dust closes one canonical position", {
  ledgr_test_claim("LCL-0488", block = "LTB-0497", rule = "contract-execution-fills-and-lots",
    kind = "reference", faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated",
      "context_lost_at_growth", "cost_columns_short", "drop_hold",
      "fault_before_append", "fill_price_ulp", "reused_lookup",
      "sizing_skip_recorded", "targets_wrong_refusal", "worker_capacity_lowered"))
  values <- fractional_dust_values()
  testthat::expect_identical(values$residue, .Machine$double.eps / 2)
  dense <- ledgr_snapshot_from_df( fractional_dust_bars(), price_basis = "split_adjusted" )
  on.exit(ledgr_snapshot_close(dense), add = TRUE)
  dense_exp <- fractional_dust_experiment(dense, values)
  dense_run <- ledgr_run( dense_exp, params = list(residue = values$residue), run_id = "fractional-dense-dust" )
  on.exit(close(dense_run), add = TRUE)
  opened <- ledgr_test_open_duckdb(dense_run$db_path)
  on.exit(ledgr_test_close_duckdb(opened$con, opened$drv), add = TRUE)
  rebuilt <- ledgr_state_reconstruct(dense_run$run_id, opened$con)
  testthat::expect_identical(rebuilt$positions$qty, 0)
  replay <- ledgr:::ledgr_replay_accounting_events( ledgr:::ledgr_prepare_accounting_events(
      as.data.frame(ledgr_results(dense_run, "ledger")), "AAA" ) )
  testthat::expect_identical(unname(replay$positions), 0)
  testthat::expect_identical(unname(replay$lot_state$net_by_inst), 0)
  testthat::expect_identical( ledgr:::ledgr_accounting_positions_at_pulses( replay,
      ledgr_results(dense_run, "equity")$ts_utc, "AAA"
    )[, nrow(ledgr_results(dense_run, "equity"))], c(AAA = 0) )
  dense_fill <- ledgr_run_fills(dense_run)
  testthat::expect_identical(dense_fill$qty, values$sell)
  lifetime <- terminal_outcome_lifetime("AAA", 4L)
  availability <- terminal_outcome_snapshot( list(AAA = rep(100, 5)), lifetime = lifetime )
  on.exit(ledgr_snapshot_close(availability), add = TRUE)
  availability_exp <- terminal_outcome_experiment( availability, strategy = fractional_dust_strategy,
    positions = c(AAA = values$buy) )
  availability_run <- ledgr_run( availability_exp, params = list(residue = values$residue),
    run_id = "fractional-availability-dust" )
  on.exit(close(availability_run), add = TRUE)
  tables <- terminal_outcome_tables(availability_run)
  testthat::expect_identical(tables$run$status, "DONE")
  testthat::expect_false(any(tables$events$event_type == "DISPOSITION"))
  testthat::expect_identical( tables$events$qty[tables$events$event_type == "FILL"], values$sell )
  availability_opened <- ledgr_test_open_duckdb(availability_run$db_path)
  on.exit( ledgr_test_close_duckdb(availability_opened$con, availability_opened$drv), add = TRUE )
  availability_state <- ledgr_state_reconstruct( availability_run$run_id, availability_opened$con )
  testthat::expect_identical(availability_state$positions$qty, 0)
  reopened <- ledgr_run_open(availability, availability_run$run_id)
  on.exit(close(reopened), add = TRUE)
  testthat::expect_identical( ledgr_results(reopened, "ledger")$qty, ledgr_results(availability_run, "ledger")$qty )
  for (case_name in names(fractional_multi_lot_cases())) {
    case <- fractional_multi_lot_cases()[[case_name]]
    params <- c(case, list(first_date = "2020-01-01"))
    dense_case <- ledgr_snapshot_from_df( fractional_dust_bars(6L), price_basis = "split_adjusted" )
    on.exit(ledgr_snapshot_close(dense_case), add = TRUE)
    dense_case_run <- ledgr_run( fractional_multi_lot_experiment(dense_case, case), params = params,
      run_id = paste0("fractional-dense-", case_name) )
    on.exit(close(dense_case_run), add = TRUE)
    dense_case_opened <- ledgr_test_open_duckdb(dense_case_run$db_path)
    on.exit( ledgr_test_close_duckdb(dense_case_opened$con, dense_case_opened$drv), add = TRUE )
    dense_case_state <- ledgr_state_reconstruct( dense_case_run$run_id, dense_case_opened$con )
    testthat::expect_identical( dense_case_state$positions$qty != 0, case$held, info = case_name )
    dense_case_replay <- ledgr:::ledgr_replay_accounting_events( ledgr:::ledgr_prepare_accounting_events(
        as.data.frame(ledgr_results(dense_case_run, "ledger")), "AAA" ) )
    testthat::expect_identical( ledgr:::ledgr_lot_book_live_count(dense_case_replay$lot_state, 1L) > 0L, case$held,
      info = case_name )
    availability_case <- terminal_outcome_snapshot( list(AAA = rep(100, 6)),
      lifetime = terminal_outcome_lifetime("AAA", 5L) )
    on.exit(ledgr_snapshot_close(availability_case), add = TRUE)
    availability_case_exp <- terminal_outcome_experiment( availability_case, strategy = fractional_multi_lot_strategy,
      positions = c(AAA = case$opening) )
    availability_case_run <- ledgr_run( availability_case_exp, params = params,
      run_id = paste0("fractional-availability-", case_name) )
    on.exit(close(availability_case_run), add = TRUE)
    availability_case_tables <- terminal_outcome_tables(availability_case_run)
    testthat::expect_identical( availability_case_tables$run$status, "DONE", info = case_name )
    testthat::expect_identical( any(availability_case_tables$events$event_type == "DISPOSITION"), case$held,
      info = case_name ) }
  local({
  values <- fractional_dust_values()
  state <- ledgr:::ledgr_lot_book(1L)
  first <- ledgr:::ledgr_lot_fill( state, 1L, 1L, values$buy, 100, 0 )
  second <- ledgr:::ledgr_lot_fill( first$book, 1L, -1L, values$sell, 100, 0 )
  position <- second$book$net_by_inst[[1L]]
  compiled <- ledgr:::ledgr_cpp_spot_fifo_batch( "fractional-compiled-dust", as.integer(c(1, 1)), c("AAA", "AAA"),
    c("BUY", "SELL"), as.double(c(values$buy, values$sell)), as.double(c(100, 100)), as.double(c(0, 0)),
    as.double(c(1, 2)), 1L, as.double(0), as.double(0), as.double(1000), integer(), double(), double(), as.double(0),
    as.double(0), as.double(0), as.double(0) )
  testthat::expect_identical(position, 0)
  testthat::expect_identical(second$book$net_by_inst[[1L]], 0)
  testthat::expect_identical(compiled$positions, 0)
  testthat::expect_length(compiled$lot_qty, 0L)
  testthat::expect_equal(compiled$cash, 1000, tolerance = 0)
  testthat::expect_equal(compiled$realized_pnl, 0, tolerance = 0)
  testthat::expect_identical(compiled$event_qty, c(values$buy, values$sell))
  partial_side <- c("BUY", "BUY", "SELL", "SELL", "SELL")
  partial_qty <- c(0.1, 0.2, 0.05, 0.1, 0.07)
  partial_r <- ledgr:::ledgr_lot_book(1L)
  for (i in seq_along(partial_qty)) {
    partial_r <- ledgr:::ledgr_lot_fill( partial_r, 1L, ledgr:::ledgr_lot_side(partial_side[[i]]), partial_qty[[i]],
      100, 0
    )$book }
  expected_partial <- partial_r$net_by_inst[[1L]]
  partial_all <- ledgr:::ledgr_cpp_spot_fifo_batch( "fractional-compiled-partial-all", rep.int(1L, length(partial_qty)),
    rep("AAA", length(partial_qty)), partial_side, partial_qty, rep(100, length(partial_qty)),
    rep(0, length(partial_qty)), as.double(seq_along(partial_qty)), 1L, as.double(0), as.double(0), as.double(1000),
    integer(), double(), double(), as.double(0), as.double(0), as.double(0), as.double(0) )
  testthat::expect_identical(partial_all$positions[[1L]], expected_partial)
  testthat::expect_identical(partial_all$net_by_inst[[1L]], expected_partial)
  testthat::expect_identical( partial_all$lot_qty, ledgr:::ledgr_lot_book_live(partial_r, 1L)$qty )
  partial_state <- list( positions = stats::setNames(0, "AAA"), cash = 1000, lot_state = ledgr:::ledgr_lot_book(1L) )
  for (i in seq_along(partial_qty)) {
    fill <- ledgr_test_next_open_fill(
      desired_qty_delta = ledgr:::ledgr_lot_side(partial_side[[i]]) * partial_qty[[i]],
      next_bar = list(instrument_id = "AAA", ts_utc = as.POSIXct(i, origin = "1970-01-01", tz = "UTC"), open = 100) )
    partial_batch <- ledgr:::ledgr_run_compiled_spot_fifo_batch( "fractional-compiled-partial-one", fill$fill,
      partial_state, "AAA", i )
    partial_state$positions <- stats::setNames(partial_batch$positions, "AAA")
    partial_state$cash <- partial_batch$cash
    partial_state$lot_state <- partial_batch$lot_state }
  testthat::expect_identical(partial_state$positions[[1L]], expected_partial)
  testthat::expect_identical( partial_state$lot_state$net_by_inst[[1L]], expected_partial )
  testthat::expect_identical( ledgr:::ledgr_lot_book_live(partial_state$lot_state, 1L)$qty,
    ledgr:::ledgr_lot_book_live(partial_r, 1L)$qty )
  for (case_name in names(fractional_multi_lot_cases())) {
    case <- fractional_multi_lot_cases()[[case_name]]
    side <- c("BUY", "BUY", "SELL")
    qty <- c(case$opening, case$addition, case$opening + case$addition - case$target)
    r_state <- ledgr:::ledgr_lot_book(1L)
    for (i in seq_along(qty)) {
      applied <- ledgr:::ledgr_lot_fill( r_state, 1L, ledgr:::ledgr_lot_side(side[[i]]), qty[[i]], 100, 0 )
      r_state <- applied$book
      r_position <- r_state$net_by_inst[[1L]] }
    compiled_case <- ledgr:::ledgr_cpp_spot_fifo_batch( paste0("fractional-compiled-", case_name), rep.int(1L, 3L),
      rep("AAA", 3L), side, qty, rep(100, 3L), rep(0, 3L), as.double(1:3), 1L, as.double(0), as.double(0),
      as.double(1000), integer(), double(), double(), as.double(0), as.double(0), as.double(0), as.double(0) )
    testthat::expect_identical(compiled_case$positions[[1L]], r_position)
    testthat::expect_identical( length(compiled_case$lot_qty) > 0L, case$held, info = case_name )
    testthat::expect_identical( ledgr:::ledgr_lot_book_live_count(r_state, 1L) > 0L, case$held, info = case_name )
    testthat::expect_identical( compiled_case$lot_qty, ledgr:::ledgr_lot_book_live(r_state, 1L)$qty, info = case_name
    )
    public_snapshot <- ledgr_snapshot_from_df( fractional_dust_bars(6L), price_basis = "split_adjusted" )
    on.exit(ledgr_snapshot_close(public_snapshot), add = TRUE)
    public_exp <- fractional_multi_lot_experiment(public_snapshot, case)
    public_grid <- ledgr_grid_named( one = list(strategy = c(case, list(first_date = "2020-01-01"))) )
    canonical_sweep <- ledgr_sweep(public_exp, public_grid, seed = 59L)
    compiled_sweep <- ledgr_sweep( public_exp, public_grid, seed = 59L, compiled_accounting_model = "spot_fifo" )
    stable_columns <- setdiff( names(canonical_sweep), c("t_engine", "t_results", "t_fills_extract") )
    testthat::expect_identical( as.data.frame(compiled_sweep)[stable_columns],
      as.data.frame(canonical_sweep)[stable_columns], info = case_name ) }
  public_partial_snapshot <- ledgr_snapshot_from_df( fractional_dust_bars(7L), price_basis = "split_adjusted" )
  on.exit(ledgr_snapshot_close(public_partial_snapshot), add = TRUE)
  public_partial_exp <- ledgr_experiment( public_partial_snapshot, fractional_partial_close_strategy,
    opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero() )
  public_targets <- c(0.1, 0.3, 0.25, 0.15, 0.08, expected_partial, expected_partial)
  public_grid <- ledgr_grid_named(one = list(strategy = list( dates = as.Date(fractional_dust_bars(7L)$ts_utc),
    targets = public_targets )))
  public_r <- ledgr_sweep(public_partial_exp, public_grid, seed = 5901L)
  public_cpp <- ledgr_sweep( public_partial_exp, public_grid, seed = 5901L, compiled_accounting_model = "spot_fifo" )
  public_stable <- setdiff( names(public_r), c("t_engine", "t_results", "t_fills_extract") )
  testthat::expect_identical( as.data.frame(public_cpp)[public_stable], as.data.frame(public_r)[public_stable] )
  p4_apply <- Filter(function(s) {
    is.call(s) && identical(s[[1L]], as.name("<-")) && identical(s[[2L]], as.name("p4_apply"))
  }, as.list(body(ledgr:::ledgr_fold_envelope_plain))[-1L])
  testthat::expect_length(p4_apply, 1L)
  fold_source <- paste(deparse(p4_apply[[1L]][[3L]]), collapse = "\n")
  replay_source <- paste( deparse(body(ledgr:::ledgr_replay_accounting_events)), collapse = "\n" )
  cpp_source <- paste(readLines("../../src/spot_fifo.cpp", warn = FALSE), collapse = "\n")
  testthat::expect_match(fold_source, "pos[fill$pos] <<- book$net_by_inst[fill$pos]", fixed = TRUE)
  testthat::expect_match(replay_source, "applied$position_after", fixed = TRUE)
  testthat::expect_match( cpp_source, "double new_net = inst_lots.empty() ? 0.0 : net_after", fixed = TRUE )
  testthat::expect_match( cpp_source, "double net_pos = net_by_inst[static_cast<size_t>(inst_idx)]", fixed = TRUE )
  testthat::expect_false(grepl("ledgr_spot_lot_net", cpp_source, fixed = TRUE))
  unpack_source <- paste( deparse(body(ledgr:::ledgr_carrier_compiled_unpack)), collapse = "\n" )
  testthat::expect_match(unpack_source, "batch$net_by_inst", fixed = TRUE)
  testthat::expect_match(unpack_source, "as.numeric(batch$lot_qty)[ord]", fixed = TRUE)
  testthat::expect_false(grepl("sum(state$lot_qty", unpack_source, fixed = TRUE))
  testthat::expect_false(grepl("sum(book$lot_qty", unpack_source, fixed = TRUE))
  })
})

# Runs and reopens a default-calendar backtest and persists a sweep.
# ledgr-test-profile: review
testthat::test_that("omitted metric calendars remain visibly defaulted", {
  ledgr_test_claim("LCL-0490", block = "LTB-0499", rule = "contract-result-standard-metrics",
    kind = "reference", faults = c("batch_fault", "drop_hold", "fault_before_append",
      "sizing_skip_recorded", "targets_wrong_refusal"))
  omitted <- list( ledgr_metric_context_resolve(NULL), ledgr_metric_context_resolve(0.01),
    ledgr_metric_context_resolve(ledgr_risk_free_rate(0.015)), ledgr_metric_context(), ledgr_metric_context(0.01),
    ledgr_metric_context(risk_free_rate = 0.02), ledgr_metric_context(ledgr_risk_free_rate(0.03)) )
  testthat::expect_true(all(vapply( omitted, function(x) identical(x$calendar$label, "US equity daily (default)"),
    logical(1) )))
  explicit <- list( ledgr_metric_us_equity(), ledgr_metric_context(calendar = ledgr_calendar_us_equity()),
    ledgr_metric_crypto() )
  testthat::expect_true(all(!grepl( "(default)", vapply(explicit, function(x) x$calendar$label, character(1)),
    fixed = TRUE )))
  testthat::expect_identical( ledgr_metric_context_hash(omitted[[1L]]), ledgr_metric_context_hash(explicit[[1L]]) )
  testthat::expect_identical( ledgr:::ledgr_metric_context_payload(omitted[[1L]]),
    ledgr:::ledgr_metric_context_payload(explicit[[1L]]) )
  stored <- ledgr:::ledgr_metric_context_from_json( ledgr:::ledgr_metric_context_json(omitted[[1L]]) )
  testthat::expect_identical(stored$calendar$label, "US equity daily (default)")
  snapshot <- terminal_outcome_snapshot(list(AAA = 100:104))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) ctx$hold()
  exp <- ledgr_experiment( snapshot, strategy, opening = ledgr_opening( cash = 1000, positions = c(AAA = 1),
      cost_basis = c(AAA = 100) ), valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero() )
  run <- ledgr_run(exp, run_id = "fractional-default-calendar")
  on.exit(close(run), add = TRUE)
  reopened <- ledgr_run_open(snapshot, run$run_id)
  on.exit(close(reopened), add = TRUE)
  testthat::expect_identical( ledgr_metric_context(reopened)$calendar$label, "US equity daily (default)" )
  explicit_exp <- ledgr_experiment( snapshot, strategy, opening = ledgr_opening( cash = 1000, positions = c(AAA = 1),
      cost_basis = c(AAA = 100) ), valuation_policy = ledgr_valuation_stale(1),
    metric_context = ledgr_metric_us_equity(), cost_model = ledgr_cost_zero() )
  explicit_run <- ledgr_run( explicit_exp, run_id = "fractional-explicit-calendar" )
  on.exit(close(explicit_run), add = TRUE)
  default_metrics <- unclass(ledgr_compute_metrics(run))
  explicit_metrics <- unclass(ledgr_compute_metrics(explicit_run))
  attributes(default_metrics) <- list(names = names(default_metrics))
  attributes(explicit_metrics) <- list(names = names(explicit_metrics))
  testthat::expect_identical(default_metrics, explicit_metrics)
  testthat::expect_gt(default_metrics$total_return, 0)
  run_rows <- DBI::dbGetQuery( ledgr:::get_connection(snapshot), paste(
      "SELECT run_id, config_hash, metric_context_hash FROM runs", "WHERE run_id IN (?, ?) ORDER BY run_id" ),
    params = list(explicit_run$run_id, run$run_id) )
  testthat::expect_identical(length(unique(run_rows$config_hash)), 1L)
  testthat::expect_identical(length(unique(run_rows$metric_context_hash)), 1L)
  grid <- ledgr_grid_named(candidate = list(strategy = list()))
  default_sweep <- ledgr_sweep(exp, grid, seed = 59L)
  explicit_sweep <- ledgr_sweep(explicit_exp, grid, seed = 59L)
  default_candidate <- ledgr_candidate(default_sweep, 1L)
  explicit_candidate <- ledgr_candidate(explicit_sweep, 1L)
  testthat::expect_identical( default_candidate$candidate_id, explicit_candidate$candidate_id )
  testthat::expect_identical( default_candidate$execution_seed, explicit_candidate$execution_seed )
  testthat::expect_identical( ledgr_candidate_reproduction_key(default_candidate)$metric_context,
    ledgr_candidate_reproduction_key(explicit_candidate)$metric_context )
  ledgr_sweep_save(default_sweep, snapshot, sweep_id = "fractional-default-sweep")
  reopened_sweep <- ledgr_sweep_open(snapshot, "fractional-default-sweep")
  testthat::expect_identical( ledgr_metric_context(reopened_sweep)$calendar$label, "US equity daily (default)" )
  candidate <- ledgr_candidate(reopened_sweep, 1L)
  promoted <- ledgr_promote( exp, candidate, run_id = "fractional-default-promotion" )
  on.exit(close(promoted), add = TRUE)
  testthat::expect_identical( ledgr_metric_context(ledgr_promotion_context(promoted))$calendar$label,
    "US equity daily (default)" )
  folds <- ledgr:::ledgr_fold_list( list(ledgr_fold( "2020-01-01", "2020-01-02", "2020-01-03", "2020-01-05",
      fold_seq = 1L )), constructor = list(type_id = "explicit") )
  selection <- ledgr_rule_argmax("total_return")
  default_identity <- ledgr:::ledgr_walk_forward_session_identity(
    exp, grid, folds, selection, 59L, "carry_test_state", "fail" )
  explicit_identity <- ledgr:::ledgr_walk_forward_session_identity(
    explicit_exp, grid, folds, selection, 59L, "carry_test_state", "fail" )
  testthat::expect_identical(default_identity$session_id, explicit_identity$session_id)
})

# Seals dated action clocks and runs the dividend through its effective close.
# ledgr-test-profile: review
testthat::test_that("one known-when-effective rule follows the entitlement and knowledge clocks", {
  ledgr_test_claim("LCL-0346", block = "LTB-0356", rule = "contract-snapshot-point-in-time-facts",
    kind = "reference", faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated",
      "context_lost_at_growth", "drop_hold", "fault_before_append",
      "post_omitted", "targets_wrong_refusal"))
  sessions <- dated_action_sessions()
  resolve <- function(...) {
    dated_action_action_row(ledgr_facts( sessions, ledgr_facts_equity_corporate_actions(dated_action_action(...)) )) }
  dated <- resolve( entitlement_time = as.Date("2021-01-05"), effective_time = as.Date("2021-01-06") )
  testthat::expect_identical( as.numeric(dated$knowledge_time), as.numeric(dated_action_utc("2021-01-06 14:30:00")) )
  testthat::expect_identical( as.numeric(dated$effective_time), as.numeric(dated_action_utc("2021-01-06 21:00:00")) )
  testthat::expect_identical( ledgr:::ledgr_json_read_nested(dated$civil_time_json)$knowledge_time$civil_date,
    "2021-01-06" )
  entitled <- resolve(entitlement_time = as.Date("2021-01-05"))
  testthat::expect_identical( as.numeric(entitled$knowledge_time), as.numeric(dated_action_utc("2021-01-05 14:30:00")) )
  supplied <- resolve( effective_time = as.Date("2021-01-06"), knowledge_time = dated_action_utc("2021-01-07 12:00:00") )
  testthat::expect_identical( as.numeric(supplied$knowledge_time), as.numeric(dated_action_utc("2021-01-07 12:00:00")) )
  testthat::expect_null( ledgr:::ledgr_json_read_nested(supplied$civil_time_json)$knowledge_time )
  exact <- resolve( entitlement_time = as.Date("2021-01-05"), effective_time = dated_action_utc("2021-01-06 21:00:00") )
  testthat::expect_identical( as.numeric(exact$knowledge_time), as.numeric(dated_action_utc("2021-01-06 21:00:00")) )
  pulses <- dated_action_utc(paste(as.Date("2021-01-04") + 0:4, "21:00:00"))
  testthat::expect_identical( ledgr:::ledgr_corporate_action_knowledge_index(dated$knowledge_time, pulses), 3L )
  testthat::expect_true(dated$knowledge_time > pulses[[2L]])
  bars <- data.frame( instrument_id = "AAA", ts_utc = pulses, open = 10, high = 10, low = 10, close = 10, volume = 100
  )
  membership <- data.frame( effective_from = dated_action_utc("2021-01-03"), knowledge_time = dated_action_utc("2021-01-03"),
    source = "dated-action" )
  membership$members <- I(list("AAA"))
  snapshot <- ledgr_snapshot_from_df( bars, data.frame(instrument_id = "AAA"),
    db_path = tempfile(fileext = ".duckdb"), facts = ledgr_facts( sessions,
      ledgr_facts_equity_corporate_actions(dated_action_action( entitlement_time = as.Date("2021-01-06"),
        effective_time = as.Date("2021-01-06") )), ledgr_facts_membership_snapshots(membership, universe_id = "u") ),
    price_basis = "split_adjusted" )
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  stored <- ledgr:::ledgr_corporate_action_rows( ledgr:::get_connection(snapshot), snapshot$snapshot_id )
  testthat::expect_identical( as.numeric(stored$knowledge_time), as.numeric(dated_action_utc("2021-01-06 14:30:00")) )
  run <- ledgr_run( ledgr_experiment( snapshot, function(ctx, params) ctx$hold(),
      universe = ledgr_universe_members("u"),
      opening = ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      cost_model = ledgr_cost_zero() ), run_id = "dated-action-dated-dividend" )
  on.exit(close(run), add = TRUE)
  ledger <- as.data.frame(ledgr_results(run, "ledger"))
  cash <- ledger[ledger$source == "corporate_action_cash", , drop = FALSE]
  testthat::expect_identical(nrow(cash), 1L)
  testthat::expect_identical( as.numeric(cash$ts_utc), as.numeric(dated_action_utc("2021-01-06 21:00:00")) )
  testthat::expect_identical(cash$late_arrival, FALSE)
  testthat::expect_identical(cash$cash_delta, 2)
})
