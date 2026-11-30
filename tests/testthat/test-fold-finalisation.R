# Fold finalisation: terminal outcomes and valuation stops and freezes
# (contracts.md#contract-availability-valuation), early exit, restart and the
# zero-pulse fold (#contract-persistence-fold-evidence), completion evidence
# (#contract-persistence-completion-evidence) and reconstruction
# (#contract-result-reconstruction).
#
# Reference: the pin's recorded outcomes of its terminal, valuation and
# restart workloads (fixtures/finalisation/, PROVENANCE.md there), each
# rebuilt in its block from the workload's definition and compared exactly,
# as canonical text.
# Invariant: the shared checker's rules on every reference run that returns
# a backtest, and the shared lookahead checker on each of those runs
# (#contract-execution-decision-and-fill-contexts).
# Negative: contracted refusals and stops, class and literal message (from
# contracts.md, a pin gate record or the pin's recorded refusal,
# fixtures/finalisation/refusals.csv), and the ownership and atomicity of a
# failed, interrupted or INCOMPLETE attempt.
#
# Not tested here: corporate-action postings and refusals (the
# corporate-action topic), result summaries, warnings and print output (the
# result-reader topics) and walk-forward orchestration.
# Session k of the pin's declared calendar from 2020-01-01
# (dev/lean_core/parity/loop_workloads_slice3.R, _slice4.R), at a time of day.
fin_day <- function(k) as.Date("2020-01-01") + k - 1L
fin_at <- function(k, time = "16:00:00") as.POSIXct(paste(fin_day(k), time), tz = "UTC")
fin_iso <- function(k) format(fin_at(k), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
# The pin's bars: one bar per session at the 16:00 close, open = close, high
# and low one away; NA means no bar.
fin_closes <- function(kind, n = 10L) {
  k <- seq_len(n)
  switch(kind,
    s3 = list(A = 30 * (1 + 0.02 * sin(k)), B = 45 * (1 + 0.02 * sin(k + 1)), C = 12 * (1 + 0.02 * sin(k + 2))),
    s4 = list(A = 30 + k / 4, B = 45 - k / 5, C = 12 + (k %% 3)),
    facts = list(A = 10 + k / 10, B = 20 + k / 5, C = 30 - k / 10, D = 40 + k / 4, E = 50 - k / 5))
}
fin_bars <- function(closes) {
  do.call(rbind, lapply(names(closes), function(id) {
    k <- which(!is.na(closes[[id]]))
    data.frame(ts_utc = fin_at(k), instrument_id = id, open = closes[[id]][k], high = closes[[id]][k] + 1,
               low = closes[[id]][k] - 1, close = closes[[id]][k], volume = 1000)
  }))
}
# A sealed snapshot of those bars and facts on a fresh path, deleted when
# `envir` exits.
fin_snapshot <- function(name, closes, facts = NULL, envir = parent.frame()) {
  path <- ledgr_test_fresh_path(name, envir = envir)
  ledgr_snapshot_close(ledgr_snapshot_from_df(fin_bars(closes), instruments_df = data.frame(instrument_id = names(closes)),
    facts = facts, price_basis = "split_adjusted", db_path = path, snapshot_id = name))
  path
}
# An open declared calendar of n sessions, known the second before each day.
fin_sessions <- function(n) {
  d <- fin_day(seq_len(n))
  ledgr_facts_sessions(data.frame(session_date = d, status = "open", session_open = "09:30:00", session_close = "16:00:00",
    knowledge_time = as.POSIXct(d, tz = "UTC") - 1), venue_id = "XNYS")
}
# Lifetime ends from 00:00 of `day`, known at 17:00 the day before.
fin_life <- function(ids, day, label = "delisted") {
  eff <- fin_at(day, "00:00:00")
  ledgr_facts_lifetime(data.frame(instrument_id = ids, effective_from = eff, knowledge_time = eff - 7 * 3600,
    assertion = "known_inactive", terminal_event = label))
}
# A cash acquisition of `parent` entitled and effective at the close of
# `day`, known before the first session.
fin_acquisition <- function(parent, day, cash) {
  ledgr_facts_equity_corporate_actions(data.frame(fact_id = "a1", subtype = "cash_acquisition",
    parent_instrument_id = parent, entitlement_time = fin_at(day), effective_time = fin_at(day),
    knowledge_time = fin_at(1L) - 3600, complete = TRUE, provenance_tier = "snapshot_bound",
    gross_cash_per_parent_unit = cash, gross_cash_validated = TRUE, recipient_instrument_id = NA_character_,
    recipient_identity_validated = FALSE, recipient_quantity_per_parent_unit = NA_real_,
    recipient_quantity_validated = FALSE, source = "s4"))
}
# Holds, except the named targets on the listed sessions.
fin_strategy <- function(plan = list()) {
  force(plan)
  function(ctx, params) {
    target <- ctx$hold()
    step <- plan[[ctx$ts_utc]]
    if (!is.null(step)) for (id in intersect(names(step), names(target))) target[[id]] <- step[[id]]
    target
  }
}
# The slice-4 experiment: zero costs, an opening of cash and positions.
fin_experiment <- function(strategy, positions = NULL, cost_basis = NULL, cash = 1e4, ...) function(snapshot) {
  ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = cash, positions = positions, cost_basis = cost_basis),
                   cost_model = ledgr_cost_zero(), ...)
}
# The slice-3 experiment (s3_mode_strategy): buys 10 A and 10 B on session 2,
# then by mode: 20 B on session 10 (increase), B to zero from session 10
# (liquidate, a persistent zero), a one-shot exit of B on session 10
# (adjust_exit) or a 30/30/30 rebalance from session 3 (rebalance).
fin_s3_experiment <- function(exhausted, mode = "hold", max_sessions = 2L) function(snapshot) {
  strategy <- function(ctx, params) {
    day <- as.integer(as.Date(substr(ctx$ts_utc, 1L, 10L)) - as.Date("2020-01-01")) + 1L
    target <- ctx$hold()
    if (day == 2L) target[c("A", "B")] <- 10
    if (mode == "increase" && day == 10L) target[["B"]] <- 20
    if (mode == "liquidate" && day >= 10L) target[["B"]] <- 0
    if (mode == "adjust_exit" && day == 10L) return(ledgr_target_adjust(ctx, exit = c(A = FALSE, B = TRUE, C = FALSE)))
    if (mode == "rebalance" && day >= 3L) return(ledgr_target_rebalance(ctx, c(A = 0.3, B = 0.3, C = 0.3)))
    target
  }
  ledgr_experiment(snapshot, strategy, features = list(), opening = ledgr_opening(cash = 1e4, date = fin_day(1L)),
    cost_model = ledgr_cost_zero(), risk_chain = ledgr_risk_none(),
    valuation_policy = ledgr_valuation_stale(max_sessions = max_sessions, exhausted = exhausted))
}
# A slice-3 workload: the 20-session closes with the given sessions of an
# instrument unbarred.
fin_s3 <- function(name, drop, exhausted = "freeze", mode = "hold", max_sessions = 2L) function() {
  closes <- fin_closes("s3", 20L)
  for (id in names(drop)) closes[[id]][drop[[id]]] <- NA
  list(closes = closes, facts = ledgr_facts(fin_sessions(20L)), run_id = paste0("s3-", name), seed = 11L,
       experiment = fin_s3_experiment(exhausted, mode, max_sessions))
}
# The pin's workloads used here: snapshot input, experiment, run ID, seed and
# opening cash, as dev/lean_core/parity/loop_workloads_slice3.R and _slice4.R
# define them.
fin_workloads <- list(
  s4_terminal_choices = function() list(closes = fin_closes("facts"),
    facts = ledgr_facts(fin_sessions(10L), ledgr_facts_lifetime(data.frame(instrument_id = c("A", "B", "C", "D"),
      effective_from = fin_at(c(4L, 5L, 6L, 7L), "00:00:00"), knowledge_time = fin_at(c(3L, 4L, 5L, 8L), "17:00:00"),
      assertion = "known_inactive", terminal_event = c("delisted", "merged", "bankrupt", "other")))),
    experiment = fin_experiment(fin_strategy(), positions = c(A = 10, B = 10, C = 10, D = 10),
      cost_basis = c(A = 10, B = 20, C = 30, D = 40),
      corporate_action_policy = ledgr_corporate_actions(held_terminal_position = c(delisted = "last_mark",
        merged = "write_off", bankrupt = "haircut", default = "last_permissible"), haircut = 0.25))),
  s4_terminal = function() {
    closes <- fin_closes("s4")
    closes$C[7:10] <- NA
    list(closes = closes, facts = ledgr_facts(fin_sessions(10L), ledgr_facts_lifetime(data.frame(instrument_id = "C",
        effective_from = fin_at(7L), knowledge_time = fin_at(7L) - 1, assertion = "known_inactive",
        terminal_event = "delisted"))),
      experiment = fin_experiment(fin_strategy(stats::setNames(list(c(C = 25, A = 5)), fin_iso(2L))),
        valuation_policy = ledgr_valuation_stale(2L)))
  },
  s4_blocked_group = function() list(closes = fin_closes("facts"),
    facts = ledgr_facts(fin_sessions(10L), fin_life(c("A", "B"), 5L, c("delisted", NA))),
    experiment = fin_experiment(fin_strategy(), positions = c(A = 10, B = 10, C = 10), cost_basis = c(A = 10, B = 20, C = 30))),
  s4_terminal_unlabeled = function() list(closes = fin_closes("facts"),
    facts = ledgr_facts(fin_sessions(10L), fin_life("A", 4L, NA_character_)),
    experiment = fin_experiment(fin_strategy(), positions = c(A = 10, B = 10), cost_basis = c(A = 10, B = 20))),
  s4_terminal_no_mark = function() {
    closes <- fin_closes("facts")
    closes$A[4:10] <- NA
    list(closes = closes, facts = ledgr_facts(fin_sessions(10L), fin_life("A", 5L)),
      experiment = fin_experiment(fin_strategy(), positions = c(A = 10, B = 10), cost_basis = c(A = 10, B = 20),
        valuation_policy = ledgr_valuation_stale(1L, exhausted = "refuse")))
  },
  s4_terminal_refuse = function() list(closes = fin_closes("facts"), facts = ledgr_facts(fin_sessions(10L), fin_life("A", 4L)),
    experiment = fin_experiment(fin_strategy(), positions = c(A = 10, B = 10), cost_basis = c(A = 10, B = 20),
      corporate_action_policy = ledgr_corporate_actions(held_terminal_position = "refuse"))),
  s4_cash_acquisition = function() {
    closes <- fin_closes("s4")
    closes$A[6:10] <- NA
    act <- ledgr_facts_equity_corporate_actions(data.frame(fact_id = "acq-1", subtype = "cash_acquisition",
      parent_instrument_id = "A", entitlement_time = fin_at(6L), effective_time = fin_at(6L), knowledge_time = fin_at(1L),
      complete = TRUE, provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 40, gross_cash_validated = TRUE,
      recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE))
    life <- ledgr_facts_lifetime(data.frame(instrument_id = "A", effective_from = fin_at(6L), knowledge_time = fin_at(6L) - 1,
      assertion = "known_inactive", terminal_event = "acquired"))
    list(closes = closes, facts = ledgr_facts(fin_sessions(10L), life, act),
      experiment = fin_experiment(fin_strategy(stats::setNames(list(c(B = 10)), fin_iso(2L))), positions = c(A = 10),
        cost_basis = c(A = 28), valuation_policy = ledgr_valuation_stale(1L)))
  },
  s4_blocked_scheduled = function() list(closes = fin_closes("facts"),
    facts = ledgr_facts(fin_sessions(10L), fin_life("A", 5L, "acquired"), fin_acquisition("A", 5L, 12)),
    experiment = fin_experiment(fin_strategy(), positions = c(A = 10, B = 10), cost_basis = c(A = 10, B = 20),
      corporate_action_policy = ledgr_corporate_actions(held_terminal_position = c(acquired = "last_permissible",
        default = "refuse")))),
  s3_freeze_exit = fin_s3("s3_freeze_exit", list(B = 8:14)),
  s3_frozen_liquidate = fin_s3("s3_frozen_liquidate", list(B = 8:14), mode = "liquidate"),
  s3_sizing_liquidate_frozen = fin_s3("s3_sizing_liquidate_frozen", list(B = 8:14), mode = "adjust_exit"),
  s3_stop_refuse = fin_s3("s3_stop_refuse", list(B = 12:20), exhausted = "refuse"),
  s3_frozen_increase = fin_s3("s3_frozen_increase", list(B = 8:14), mode = "increase"),
  s3_sizing_unpriced = fin_s3("s3_sizing_unpriced", list(C = 5L), mode = "rebalance", max_sessions = 3L),
  # Nine instruments on 28 sessions; I008 has no bars on sessions 5-9 and
  # I009 none on 8-15, so freezes enter and leave in overlapping groups.
  s3_mixed_transition = function() {
    closes <- lapply(1:9, function(j) {
      k <- setdiff(1:28, if (j == 8L) 5:9 else if (j == 9L) 8:15 else integer())
      x <- rep(NA_real_, 28L)
      x[k] <- 20 + j + sin(k + j)
      x
    })
    names(closes) <- sprintf("I%03d", 1:9)
    strategy <- function(ctx, params) {
      target <- ctx$hold()
      if (identical(ctx$ts_utc, "2020-01-01T16:00:00Z")) target[] <- 2
      target
    }
    list(closes = closes, facts = ledgr_facts(fin_sessions(28L)), opening_cash = 1e6, run_id = "s3-s3_mixed_transition",
      seed = 19L, experiment = function(snapshot) ledgr_experiment(snapshot, strategy,
        opening = ledgr_opening(cash = 1e6, date = fin_day(1L)), cost_model = ledgr_cost_zero(),
        valuation_policy = ledgr_valuation_stale(max_sessions = 2L, exhausted = "freeze")))
  }
)
# The frozen-terminal workloads: A has no bars from session 3, freezes once
# its one-session horizon passes and ends on session 6 under the default
# last_permissible choice, so the frozen fallback `choice` applies.
for (choice in c("writeoff", "lastmark", "refuse")) local({
  fallback <- c(writeoff = "write_off", lastmark = "last_mark", refuse = "refuse")[[choice]]
  fin_workloads[[paste0("s4_frozen_", choice)]] <<- function() {
    closes <- fin_closes("facts")
    closes$A[3:10] <- NA
    list(closes = closes, facts = ledgr_facts(fin_sessions(10L), fin_life("A", 6L)),
      experiment = fin_experiment(fin_strategy(), positions = c(A = 10, B = 10), cost_basis = c(A = 10, B = 20),
        valuation_policy = ledgr_valuation_stale(1L, exhausted = "freeze"),
        corporate_action_policy = ledgr_corporate_actions(frozen_terminal_position = fallback)))
  }
})
# A run's store tables, ordered as the pin recorded them, and its fills when
# the run returned a backtest.
fin_tables <- function(snapshot, run_id, bt = NULL) {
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
# One invocation on an open snapshot: its tables and its condition, if any.
fin_invoke <- function(snapshot, experiment, run_id, seed) {
  bt <- NULL
  condition <- tryCatch({
    bt <- ledgr_run(experiment, run_id = run_id, seed = seed)
    NULL
  }, error = identity)
  if (!is.null(bt)) on.exit(close(bt), add = TRUE)
  c(fin_tables(snapshot, run_id, bt), list(condition = condition))
}
# Builds a workload's snapshot and runs it once.
fin_run <- function(name) {
  w <- fin_workloads[[name]]()
  path <- fin_snapshot(name, w$closes, w$facts)
  snapshot <- ledgr_snapshot_open(path, name)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  run <- fin_invoke(snapshot, w$experiment(snapshot), w$run_id %||% paste0("s4-", name), w$seed %||% 21L)
  run$opening_cash <- w$opening_cash %||% 1e4
  run
}
# A0 canonical text: ledgr_test_canonical() with text escaped as the pin's
# records escape it (backslash, newline, carriage return).
fin_canonical <- function(df, columns) {
  out <- ledgr_test_canonical(df, columns)
  text <- vapply(df[columns], is.character, logical(1))
  out[text] <- lapply(out[text], function(x) {
    gsub("\r", "\\r", gsub("\n", "\\n", gsub("\\", "\\\\", x, fixed = TRUE), fixed = TRUE), fixed = TRUE)
  })
  out
}
# A frozen table's rows for one workload path.
fin_frozen <- function(table, workload, path = "run") {
  frozen <- ledgr_test_frozen("finalisation", paste0(table, ".csv"))
  frozen <- frozen[frozen$workload == workload & frozen$path == path, setdiff(names(frozen), c("workload", "path")), drop = FALSE]
  rownames(frozen) <- NULL
  frozen
}
# The routine diagnostic rows the extraction drops: the affordability
# reconciliation and a clean decision (decision_recorded on a current close of
# age 0).
fin_routine <- function(d) d$reason_code %in% "affordability_reconciled" |
  (d$reason_code %in% "decision_recorded" & d$mark_source %in% "current_close" & d$mark_age %in% 0L)
# Compares a run's tables exactly with the pin's. Diagnostics drop the
# routine rows (all rows are kept for the terminal-choices run).
fin_expect_pin <- function(run, workload, path = "run",
                           tables = c("ledger", "equity", "completion", "diagnostics", "runs", "telemetry")) {
  for (table in tables) {
    frozen <- fin_frozen(table, workload, path)
    got <- run[[table]]
    if (identical(table, "diagnostics") && !identical(workload, "s4_terminal_choices")) {
      got <- got[!fin_routine(got), , drop = FALSE]
    }
    testthat::expect_identical(fin_canonical(got, names(frozen)), frozen, label = paste(workload, path, table))
  }
}
# The shared checker's rules.
fin_expect_invariants <- function(run, label) {
  testthat::expect_identical(ledgr_test_invariant_violations(run, run$opening_cash), character(), label = label)
}
# Review profile: a further durable pin run (about 1 s). The fast lane keeps
# one pin run per area (maintainer, 2026-12-01: the fold layer's fast budget).
# ledgr-test-profile: review
testthat::test_that("each modeled terminal choice disposes its holding once, at its declared price, before that pulse's decision", {
  ledgr_test_claim("LCL-0800", block = "LTB-0800", rule = "contract-availability-valuation", kind = "reference",
                   faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated",
                              "context_lost_at_growth", "drop_hold", "fault_before_append", "mark_metadata",
                              "sizing_skip_recorded", "targets_wrong_refusal"))
  run <- fin_run("s4_terminal_choices")
  fin_expect_pin(run, "s4_terminal_choices")
  fin_expect_invariants(run, "s4_terminal_choices")
})
# Four durable runs on four snapshots.
# ledgr-test-profile: review
testthat::test_that("an unlabeled, refused, unpriceable or partly blocked terminal stops typed with its prefix and disposes nothing", {
  ledgr_test_claim("LCL-0801", block = "LTB-0801", rule = "contract-availability-valuation", kind = "reference",
                   faults = c("blocked_group_partial_disposal", "marks_from_close", "terminal_stop_counts_pulse",
                              "valuation_stop_counts_pulse"))
  for (name in c("s4_blocked_group", "s4_terminal_unlabeled", "s4_terminal_no_mark", "s4_terminal_refuse")) {
    run <- fin_run(name)
    fin_expect_pin(run, name)
    fin_expect_invariants(run, name)
  }
})
# Two durable runs on two snapshots.
# ledgr-test-profile: review
testthat::test_that("settlement evidence disposes before a lifetime terminal and a refused scheduled row blocks it", {
  ledgr_test_claim("LCL-0802", block = "LTB-0802", rule = "contract-availability-valuation", kind = "reference",
                   faults = c("control_unrelated", "cost_columns_short", "disposition_skipped", "fill_price_ulp",
                              "lifetime_after_blocked_scheduled"))
  for (name in c("s4_cash_acquisition", "s4_blocked_scheduled")) {
    run <- fin_run(name)
    fin_expect_pin(run, name)
    fin_expect_invariants(run, name)
  }
})
# Three durable runs on three snapshots.
# ledgr-test-profile: review
testthat::test_that("a terminal reached while frozen resolves the declared frozen fallback", {
  ledgr_test_claim("LCL-0803", block = "LTB-0803", rule = "contract-availability-valuation", kind = "reference",
                   faults = "frozen_restriction_dropped")
  for (name in c("s4_frozen_writeoff", "s4_frozen_lastmark", "s4_frozen_refuse")) {
    run <- fin_run(name)
    fin_expect_pin(run, name)
    fin_expect_invariants(run, name)
  }
})
# Four durable runs on 20 sessions.
# ledgr-test-profile: review
testthat::test_that("an exhausted mark freezes and resumes without a transaction, and a refusing horizon stops typed instead", {
  ledgr_test_claim("LCL-0804", block = "LTB-0804", rule = "contract-availability-valuation", kind = "reference",
                   faults = c("reason_levels_swapped", "sizing_rows_after_decisions", "worker_capacity_lowered"))
  for (name in c("s3_freeze_exit", "s3_frozen_liquidate", "s3_sizing_liquidate_frozen", "s3_stop_refuse")) {
    run <- fin_run(name)
    fin_expect_pin(run, name)
    fin_expect_invariants(run, name)
  }
})
# One durable run of nine instruments on 28 sessions.
# ledgr-test-profile: review
testthat::test_that("holdings freeze and resume on their own sessions, in the recorded group order", {
  ledgr_test_claim("LCL-0805", block = "LTB-0805", rule = "contract-availability-valuation", kind = "reference",
                   faults = "transition_groups_interleaved")
  run <- fin_run("s3_mixed_transition")
  fin_expect_pin(run, "s3_mixed_transition")
  fin_expect_invariants(run, "s3_mixed_transition")
})
# One durable run.
# ledgr-test-profile: review
testthat::test_that("a lifetime terminal disposes a position the run bought, after the fills that bought it", {
  ledgr_test_claim("LCL-0806", block = "LTB-0806", rule = "contract-availability-valuation", kind = "reference")
  run <- fin_run("s4_terminal")
  fin_expect_pin(run, "s4_terminal")
  fin_expect_invariants(run, "s4_terminal")
})
# One durable run on 20 sessions.
# ledgr-test-profile: review
testthat::test_that("a target that increases a frozen holding refuses as a restricted target and fails the run", {
  ledgr_test_claim("LCL-0807", block = "LTB-0807", rule = "contract-availability-valuation", kind = "negative")
  run <- fin_run("s3_frozen_increase")
  testthat::expect_s3_class(run$condition, "ledgr_restricted_target")
  testthat::expect_s3_class(run$condition, "ledgr_invalid_strategy_result")
  testthat::expect_identical(conditionMessage(run$condition), fin_frozen("conditions", "s3_frozen_increase")$message)
  fin_expect_pin(run, "s3_frozen_increase")
})
# The pin's restart strategy (dev/lean_core/parity/loop_workloads_slice5.R):
# buys on sessions 2, 4 and 7, draws once on session 3, and ends its session-5
# call by an error or an interrupt when the test option asks for one.
fin_restart_strategy <- function(ctx, params) {
  target <- ctx$hold()
  if (identical(ctx$ts_utc, "2020-01-05T16:00:00Z")) {
    exit <- getOption("ledgr.test.fin_exit", "none")
    if (identical(exit, "error")) stop("s5 probe failure")
    if (identical(exit, "interrupt")) rlang::interrupt()
  }
  if (isTRUE(getOption("ledgr.test.fin_replay"))) stop("the strategy was called on a replay")
  if (identical(ctx$ts_utc, "2020-01-02T16:00:00Z")) target[["A"]] <- 5
  if (identical(ctx$ts_utc, "2020-01-03T16:00:00Z")) target[["C"]] <- if (stats::runif(1L) > 0.5) 3 else 2
  if (identical(ctx$ts_utc, "2020-01-04T16:00:00Z")) target[["B"]] <- 2
  if (identical(ctx$ts_utc, "2020-01-07T16:00:00Z")) target[["A"]] <- 1
  target
}
# The restart workload's snapshot (no facts) and experiment, opened for the
# calling test.
fin_restart_snapshot <- function(envir = parent.frame()) {
  path <- fin_snapshot("s5_restart_opening", fin_closes("s4"), envir = envir)
  snapshot <- ledgr_snapshot_open(path, "s5_restart_opening")
  withr::defer(ledgr_snapshot_close(snapshot), envir = envir)
  list(snapshot = snapshot, experiment = fin_restart_experiment(snapshot))
}
fin_restart_experiment <- fin_experiment(fin_restart_strategy, positions = c(A = 3, B = 1), cost_basis = c(A = 30, B = 44))
# The reopen workload (s5_reopen_incomplete): A has no bars from session 5,
# so its one-session refusing horizon stops the run INCOMPLETE.
fin_reopen_closes <- function() {
  closes <- fin_closes("s4")
  closes$A[5:10] <- NA
  closes
}
fin_reopen_experiment <- function(snapshot) {
  ledgr_experiment(snapshot, fin_restart_strategy,
    opening = ledgr_opening(cash = 5000, positions = c(A = 3), cost_basis = c(A = 28)), cost_model = ledgr_cost_zero(),
    valuation_policy = ledgr_valuation_stale(1L, exhausted = "refuse"))
}
# Two durable invocations.
# ledgr-test-profile: review
testthat::test_that("a failed attempt is recorded FAILED with its condition and the rerun replaces it from pulse one", {
  ledgr_test_claim("LCL-0808", block = "LTB-0808", rule = "contract-persistence-fold-evidence", kind = "reference")
  s <- fin_restart_snapshot()
  first <- withr::with_options(list(ledgr.test.fin_exit = "error"),
    fin_invoke(s$snapshot, s$experiment, "s5-s5_restart_opening", 21L))
  testthat::expect_s3_class(first$condition, "ledgr_strategy_error")
  testthat::expect_identical(fin_canonical(data.frame(message = conditionMessage(first$condition)), "message")$message,
                             fin_frozen("conditions", "s5_restart_opening", "attempt1")$message)
  fin_expect_pin(first, "s5_restart_opening", "attempt1", c("ledger", "equity", "completion", "diagnostics", "runs"))
  second <- fin_invoke(s$snapshot, s$experiment, "s5-s5_restart_opening", 21L)
  second$opening_cash <- 1e4
  fin_expect_pin(second, "s5_restart_opening")
  fin_expect_invariants(second, "s5_restart_opening")
})
# Three durable invocations.
# ledgr-test-profile: review
testthat::test_that("an interrupt inside the fold reaches the caller, records the contracted FAILED message and leaves a clean restart", {
  ledgr_test_claim("LCL-0809", block = "LTB-0809", rule = "contract-persistence-fold-evidence", kind = "negative")
  s <- fin_restart_snapshot()
  # A row already FAILED by an error (the pin's recorded condition message)
  # takes the interrupt's contracted message.
  failed <- withr::with_options(list(ledgr.test.fin_exit = "error"),
    tryCatch(ledgr_run(s$experiment, run_id = "s5-s5_restart_opening", seed = 21L), error = identity))
  testthat::expect_s3_class(failed, "ledgr_strategy_error")
  testthat::expect_identical(fin_canonical(data.frame(message = conditionMessage(failed)), "message")$message,
                             fin_frozen("conditions", "s5_restart_opening", "attempt1")$message)
  got <- withr::with_options(list(ledgr.test.fin_exit = "interrupt"),
    tryCatch(ledgr_run(s$experiment, run_id = "s5-s5_restart_opening", seed = 21L), interrupt = function(e) "interrupted"))
  testthat::expect_identical(got, "interrupted")
  row <- DBI::dbGetQuery(get_connection(s$snapshot), "SELECT status, error_msg FROM runs WHERE run_id = 's5-s5_restart_opening'")
  testthat::expect_identical(row, data.frame(status = "FAILED", error_msg = "Run interrupted before completion."))
  # The rerun must equal the pin's restart of the same workload after a failed attempt.
  second <- fin_invoke(s$snapshot, s$experiment, "s5-s5_restart_opening", 21L)
  second$opening_cash <- 1e4
  fin_expect_pin(second, "s5_restart_opening")
  fin_expect_invariants(second, "s5_restart_opening after an interrupt")
})
# Three durable invocations.
# ledgr-test-profile: review
testthat::test_that("an INCOMPLETE run is returned unchanged without replay, and its evidence is validated before any rewrite", {
  ledgr_test_claim("LCL-0810", block = "LTB-0810", rule = "contract-persistence-completion-evidence", kind = "negative")
  path <- fin_snapshot("s5_reopen_incomplete", fin_reopen_closes(), ledgr_facts(fin_sessions(10L)))
  snapshot <- ledgr_snapshot_open(path, "s5_reopen_incomplete")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- fin_reopen_experiment(snapshot)
  first <-fin_invoke(snapshot, experiment, "s5-reopen", 8L)
  first$opening_cash <- 5000
  fin_expect_pin(first, "s5_reopen_incomplete", "attempt1")
  fin_expect_invariants(first, "s5_reopen_incomplete attempt1")
  # The repeat validates the stored evidence and returns: a strategy call, a
  # restart's replacement, an equity-prefix commit or any store append (the
  # boundaries every projection write passes) fails it.
  no_write <- function(...) stop("a projection write on the repeat of an INCOMPLETE run")
  bt <- testthat::with_mocked_bindings(
    withr::with_options(list(ledgr.test.fin_replay = TRUE),
      tryCatch(ledgr_run(experiment, run_id = "s5-reopen", seed = 8L), error = identity)),
    ledgr_store_append = no_write, ledgr_run_restart_nonterminal = no_write, ledgr_run_equity_prefix_commit = no_write)
  testthat::expect_s3_class(bt, "ledgr_backtest")
  replay <- fin_tables(snapshot, "s5-reopen", bt)
  close(bt)
  replay$opening_cash <- 5000
  fin_expect_pin(replay, "s5_reopen_incomplete")
  fin_expect_invariants(replay, "s5_reopen_incomplete repeat")
  # Without its completion evidence the row refuses (the pin's recorded
  # refusal) before anything is replaced.
  DBI::dbExecute(get_connection(snapshot), "DELETE FROM run_completion WHERE run_id = 's5-reopen'")
  ledgr_test_expect_refusal("finalisation", "reopen_missing_completion", ledgr_run(experiment, run_id = "s5-reopen", seed = 8L))
  fin_expect_pin(fin_tables(snapshot, "s5-reopen"), "s5_reopen_incomplete", "attempt1", c("ledger", "equity", "runs"))
})
# One durable run on the witness fixture and two direct fold calls.
# ledgr-test-profile: review
testthat::test_that("a fold with no pulses returns the recorded empty result and writes no completion evidence", {
  ledgr_test_claim("LCL-0811", block = "LTB-0811", rule = "contract-persistence-fold-evidence", kind = "reference",
                   faults = "zero_pulse_completion")
  snapshot <- ledgr_snapshot_open(ledgr_test_fixture_copy("witness_daily"), "lw_witness")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  # The pin's execution spec: the fold's own input on an ordinary run, captured on its way in.
  inner <- ledgr_fold_envelope
  seen <- new.env(parent = emptyenv())
  testthat::local_mocked_bindings(ledgr_fold_envelope = function(execution, output_handler) {
    seen$execution <- execution
    inner(execution, output_handler)
  })
  hold <- function(ctx, params) ctx$hold()
  close(ledgr_run(ledgr_experiment(snapshot, hold, opening = ledgr_opening(cash = 5000), cost_model = ledgr_cost_zero(),
    asset_state = list(flag = FALSE)), run_id = "lw-zero-source"))
  aligned <- seen$execution
  aligned$pulses_posix <- aligned$pulses_posix[0L]
  aligned$pulses_iso <- character()
  aligned$execution_opportunities_posix <- aligned$execution_opportunities_posix[0L]
  reordered <- aligned
  reordered$strategy_state$axis <- rev(aligned$strategy_state$axis)
  reordered$strategy_state$values$flag <- aligned$strategy_state$values$flag[reordered$strategy_state$axis]
  got <- do.call(rbind, Map(function(case, execution) {
    handler <- ledgr_output_handler(ledgr_output_sink_memory("lw-zero"))
    # A failing fold is recorded as the pin's workload records one, so it fails the comparison.
    res <- tryCatch(inner(ledgr_validate_execution_spec(execution), handler), error = identity)
    if (inherits(res, "error")) return(data.frame(case = case, field = "<error>", value = class(res)[[1L]]))
    fields <- setdiff(names(res), "telemetry")
    data.frame(case = case, field = c(fields, "diagnostics", "completion_null"),
      value = c(vapply(res[fields], rlang::hash, ""), as.character(NROW(handler$diagnostics())),
                as.character(is.null(handler$completion()))))
  }, c("aligned", "reordered"), list(aligned, reordered)))
  rownames(got) <- NULL
  testthat::expect_identical(got, ledgr_test_frozen("finalisation", "zero-pulses.csv"))
})
# Equity rows of run `run_id` on sessions `index`, and the merge of a prior
# and a current prefix on a five-session calendar through session `end`, as
# dev/test_cut/pin_refusals/finalisation.R makes them on the pin.
fin_equity_rows <- function(index, run_id = "prefix-run", offset = 0) {
  v <- index + offset
  data.frame(run_id = run_id, ts_utc = fin_at(index), cash = 1000 + v, positions_value = 10 + v, equity = 1010 + 2 * v,
             realized_pnl = v, unrealized_pnl = 10 + v)
}
fin_prefix_calendar <- list(pulses_posix = fin_at(1:5))
fin_merge <- function(prior, current, end = 5L) {
  ledgr_run_equity_prefix_merge(prior, current, "prefix-run", fin_prefix_calendar, fin_prefix_calendar$pulses_posix[[end]])
}
testthat::test_that("an equity-prefix merge collapses only identical overlap and refuses every malformed prefix", {
  ledgr_test_claim("LCL-0812", block = "LTB-0812", rule = "contract-persistence-completion-evidence", kind = "negative")
  # Identical overlap, also repeated, collapses to the exact five-pulse prefix.
  testthat::expect_identical(fin_merge(fin_equity_rows(1:3), fin_equity_rows(c(3L, 3:5))), fin_equity_rows(1:5))
  # Each malformed prefix refuses as the pin refused it (dev/test_cut/pin_refusals/finalisation.R).
  conflicting <- fin_equity_rows(3:5)
  conflicting$cash[[1L]] <- conflicting$cash[[1L]] + 1
  out_of_calendar <- fin_equity_rows(3:5)
  out_of_calendar$ts_utc[[3L]] <- out_of_calendar$ts_utc[[3L]] + 86400 * 10
  ledgr_test_expect_refusal("finalisation", "merge_conflicting_duplicate", fin_merge(fin_equity_rows(1:3), conflicting))
  ledgr_test_expect_refusal("finalisation", "merge_missing_pulse", fin_merge(fin_equity_rows(1:2), fin_equity_rows(4:5)))
  ledgr_test_expect_refusal("finalisation", "merge_extra_pulse", fin_merge(fin_equity_rows(1:2), fin_equity_rows(3:4), 3L))
  ledgr_test_expect_refusal("finalisation", "merge_not_monotone",
                            fin_merge(fin_equity_rows(1:2), fin_equity_rows(c(4L, 3L, 5L))))
  ledgr_test_expect_refusal("finalisation", "merge_out_of_calendar", fin_merge(fin_equity_rows(1:2), out_of_calendar))
  ledgr_test_expect_refusal("finalisation", "merge_foreign_run",
                            fin_merge(fin_equity_rows(1:2), fin_equity_rows(3:5, run_id = "another-run")))
})
testthat::test_that("a refused equity-prefix commit keeps the stored rows and the run status", {
  ledgr_test_claim("LCL-0813", block = "LTB-0813", rule = "contract-persistence-completion-evidence", kind = "negative")
  con <- DBI::dbConnect(duckdb::duckdb(), ledgr_test_fresh_path("prefix-commit"))
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(con, paste("CREATE TABLE equity_curve (run_id TEXT NOT NULL, ts_utc TIMESTAMP NOT NULL, cash DOUBLE,",
    "positions_value DOUBLE, equity DOUBLE, realized_pnl DOUBLE, unrealized_pnl DOUBLE, PRIMARY KEY (run_id, ts_utc))"))
  DBI::dbExecute(con, "CREATE TABLE runs (run_id TEXT PRIMARY KEY, status TEXT NOT NULL)")
  DBI::dbExecute(con, "INSERT INTO runs VALUES ('prefix-run', 'RUNNING')")
  DBI::dbAppendTable(con, "equity_curve", fin_equity_rows(1:2))
  current <- fin_equity_rows(2:5)
  current$equity[[1L]] <- current$equity[[1L]] + 1
  ledgr_test_expect_refusal("finalisation", "commit_conflicting_duplicate",
    ledgr_run_equity_prefix_commit(con, "prefix-run", current, fin_prefix_calendar, fin_at(5L),
      record_status = function() DBI::dbExecute(con, "UPDATE runs SET status = 'DONE'")))
  stored <- DBI::dbGetQuery(con, "SELECT * FROM equity_curve ORDER BY ts_utc")
  testthat::expect_identical(fin_canonical(stored, names(stored)), fin_canonical(fin_equity_rows(1:2), names(stored)))
  testthat::expect_identical(DBI::dbGetQuery(con, "SELECT status FROM runs")$status, "RUNNING")
})
# Three durable runs on 20 sessions.
# ledgr-test-profile: review
testthat::test_that("reconstruction rebuilds a declared-session run whose members miss bars exactly as the pin recorded it", {
  ledgr_test_claim("LCL-0814", block = "LTB-0814", rule = "contract-result-reconstruction", kind = "reference",
                   faults = "reused_lookup")
  # A gap frozen and resumed; a rebalance with one unpriced member on a stale
  # mark; a stop on a refusing horizon. The stored run must be the pin's, and
  # its rebuild must equal it.
  for (name in c("s3_freeze_exit", "s3_sizing_unpriced", "s3_stop_refuse")) {
    w <- fin_workloads[[name]]()
    snapshot <- ledgr_snapshot_open(fin_snapshot(name, w$closes, w$facts), name)
    run <- fin_invoke(snapshot, w$experiment(snapshot), w$run_id, w$seed)
    run$opening_cash <- 1e4
    fin_expect_pin(run, name)
    # The shared checker runs on s3_freeze_exit and s3_stop_refuse in LTB-0804.
    if (identical(name, "s3_sizing_unpriced")) fin_expect_invariants(run, name)
    rebuilt <-ledgr_state_reconstruct(w$run_id, get_connection(snapshot))$equity_curve
    ledgr_snapshot_close(snapshot)
    frozen <- fin_frozen("equity", name)[-1L]
    testthat::expect_identical(fin_canonical(rebuilt, names(frozen)), frozen, label = name)
  }
})
# The pin's lifetime-only capacity witness (s4_life_capacity_p1_run and its
# control _ok_run, dev/lean_core/parity/loop_workloads_slice4.R): A (10 held)
# ends its lifetime on session 4 with no corporate-action plan, B is bought on
# sessions 1 and 2, and the strategy fails if called on session 4. The pin
# lowered the room to k events; here the capture budget
# (ledgr_facts_run_state()'s max_events) and the handler's room are lowered
# to k. Held fills count against the budget, so the session-4 disposition is
# refused at k = 2 and accepted at k = 3, where the strategy's own error ends
# the candidate. Both candidates fail, so there is no run to check for
# lookahead. Two one-candidate sweeps on one snapshot (0.75 s warm).
# ledgr-test-profile: review
testthat::test_that("a lifetime-only run counts its held fills against the capture budget, so a terminal disposition over it refuses", {
  ledgr_test_claim("LCL-0827", block = "LTB-0827", rule = "contract-execution-event-staging", kind = "negative",
                   faults = "lifetime_capture_population_dropped")
  snapshot <- ledgr_snapshot_open(fin_snapshot("s4_life_capacity_p1_run", fin_closes("facts"),
    ledgr_facts(fin_sessions(10L), fin_life("A", 4L))), "s4_life_capacity_p1_run")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    t <- ctx$hold()
    if (ctx$ts_utc == "2020-01-01T16:00:00Z") t[["B"]] <- 1
    if (ctx$ts_utc == "2020-01-02T16:00:00Z") t[["B"]] <- 2
    if (ctx$ts_utc == "2020-01-04T16:00:00Z") stop("lean witness: terminal pulse strategy reached")
    t
  }
  experiment <- fin_experiment(strategy, positions = c(A = 10), cost_basis = c(A = 10))(snapshot)
  run_state <- ledgr_facts_run_state
  envelope <- ledgr_fold_envelope
  candidate <- function(workload, k) {
    sweep <- testthat::with_mocked_bindings(
      ledgr_sweep(experiment, ledgr_grid_named(a = list(strategy = list(k = 1L))), seed = 17L, workers = 1L,
                  retain = ledgr_sweep_retention(returns = "completed", trades = "closed")),
      ledgr_facts_run_state = function(execution, handler, ids, marked, max_events, ...) {
        run_state(execution, handler, ids, marked, k, ...)
      },
      ledgr_fold_envelope = function(execution, output_handler) {
        init <- output_handler$init_buffers
        output_handler$init_buffers <- function(max_events) init(k)
        envelope(execution, output_handler)
      })
    row <- as.data.frame(sweep)[, c("candidate_id", "status", "error_class", "error_msg")]
    data.frame(workload = workload, fin_canonical(row, names(row)))
  }
  got <- rbind(candidate("s4_life_capacity_p1_run", 2L), candidate("s4_life_capacity_p1_ok_run", 3L))
  testthat::expect_identical(got, ledgr_test_frozen("finalisation", "life-capacity.csv"))
})
# A reference run as a lookahead scenario with its own input: the workload's
# bars, facts and experiment, run ID and seed. The restart workload first
# fails its attempt, so the run checked is the rerun; the reopen workload
# first runs to INCOMPLETE, so the run checked is the repeat.
fin_def <- function(name) {
  w <- switch(name,
    s5_restart_opening = list(closes = fin_closes("s4"), run_id = "s5-s5_restart_opening",
      experiment = function(snapshot) {
        experiment <- fin_restart_experiment(snapshot)
        withr::with_options(list(ledgr.test.fin_exit = "error"),
          tryCatch(ledgr_run(experiment, run_id = "s5-s5_restart_opening", seed = 21L), error = function(e) NULL))
        experiment
      }),
    s5_reopen_incomplete = list(closes = fin_reopen_closes(), facts = ledgr_facts(fin_sessions(10L)), run_id = "s5-reopen",
      seed = 8L, experiment = function(snapshot) {
        experiment <- fin_reopen_experiment(snapshot)
        close(ledgr_run(experiment, run_id = "s5-reopen", seed = 8L))
        experiment
      }),
    fin_workloads[[name]]())
  list(snapshot_id = name, bars = function() fin_bars(w$closes), facts = function() w$facts,
       snapshot_args = list(instruments_df = data.frame(instrument_id = names(w$closes)), price_basis = "split_adjusted"),
       experiment = w$experiment, run_id = w$run_id %||% paste0("s4-", name), seed = w$seed %||% 21L)
}
# Each reference run's cutoff session: the latest whose next session still
# values a holding, so the halved bars reach the run (an INCOMPLETE run's
# cutoff precedes its achieved end). Not here: s3_frozen_increase and the
# restart's first attempt (negative runs, FAILED before any backtest) and the
# zero-pulse fold (no pulse to cut).
fin_cutoffs <- c(s4_terminal_choices = 6L, s4_blocked_group = 3L, s4_terminal_unlabeled = 2L, s4_terminal_no_mark = 3L,
  s4_terminal_refuse = 2L, s4_cash_acquisition = 8L, s4_blocked_scheduled = 3L, s4_frozen_writeoff = 8L,
  s4_frozen_lastmark = 8L, s4_frozen_refuse = 4L, s3_freeze_exit = 15L, s3_frozen_liquidate = 15L,
  s3_sizing_liquidate_frozen = 15L, s3_stop_refuse = 11L, s3_mixed_transition = 20L, s4_terminal = 8L,
  s3_sizing_unpriced = 15L, s5_restart_opening = 8L, s5_reopen_incomplete = 4L)
# Each run twice more (its own input, then halved after the cutoff): 38
# durable runs.
# ledgr-test-profile: review
testthat::test_that("halving every bar after a cutoff changes no decision, fill, ledger row or equity row up to it in any finalisation reference run", {
  ledgr_test_claim("LCL-0824", block = "LTB-0824", rule = "contract-execution-decision-and-fill-contexts", kind = "invariant")
  for (name in names(fin_cutoffs)) {
    testthat::expect_identical(ledgr_test_lookahead_violations(name, fin_at(fin_cutoffs[[name]]), def = fin_def(name)),
                               character(), label = name)
  }
})
