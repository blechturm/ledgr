# Fold finalisation: terminal outcomes and valuation stops and freezes
# (contracts.md#contract-availability-valuation), early exit, restart and the
# zero-pulse fold (#contract-persistence-fold-evidence), completion evidence
# (#contract-persistence-completion-evidence) and reconstruction
# (#contract-result-reconstruction). Blocks with their own oracle (the end of
# the file) also cover terminal and valuation reporting
# (#contract-result-corporate-actions, #contract-result-completion-and-valuation,
# #contract-result-read-surfaces), the policy records
# (#contract-config-policies), unpriced rebalance members
# (#contract-availability-targets), window boundaries
# (#contract-execution-window-start) and the walk-forward no-selection, carry
# and restart rules (#contract-execution-walk-forward-folds).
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
# Own oracle: where the pin has no record, literals and hand arithmetic from
# each block's input, as the end of the file states.
#
# Not tested here: corporate-action postings and refusals (the
# corporate-action topic), result summaries other than terminal and
# valuation reporting (the result-reader topics), the walk-forward fold
# selection record (test-run-continuity.R) and walk-forward and sweep
# orchestration (test-fold-sweeps-and-walk-forward.R).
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
fin_experiment <- function(strategy, positions = NULL, cost_basis = NULL, cash = 1e4, ...) {
  function(snapshot) {
  ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = cash, positions = positions, cost_basis = cost_basis),
                   cost_model = ledgr_cost_zero(), ...)
}
}
# The slice-3 experiment (s3_mode_strategy): buys 10 A and 10 B on session 2,
# then by mode: 20 B on session 10 (increase), B to zero from session 10
# (liquidate, a persistent zero), a one-shot exit of B on session 10
# (adjust_exit) or a 30/30/30 rebalance from session 3 (rebalance).
fin_s3_experiment <- function(exhausted, mode = "hold", max_sessions = 2L) {
  function(snapshot) {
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
}
# A slice-3 workload: the 20-session closes with the given sessions of an
# instrument unbarred.
fin_s3 <- function(name, drop, exhausted = "freeze", mode = "hold", max_sessions = 2L) {
  function() {
  closes <- fin_closes("s3", 20L)
  for (id in names(drop)) closes[[id]][drop[[id]]] <- NA
  list(closes = closes, facts = ledgr_facts(fin_sessions(20L)), run_id = paste0("s3-", name), seed = 11L,
       experiment = fin_s3_experiment(exhausted, mode, max_sessions))
}
}
# The pin's workloads used here: snapshot input, experiment, run ID, seed and
# opening cash, as dev/lean_core/parity/loop_workloads_slice3.R and _slice4.R
# define them.
fin_workloads <- list(
  s4_terminal_choices = function() {
    list(closes = fin_closes("facts"),
    facts = ledgr_facts(fin_sessions(10L), ledgr_facts_lifetime(data.frame(instrument_id = c("A", "B", "C", "D"),
      effective_from = fin_at(c(4L, 5L, 6L, 7L), "00:00:00"), knowledge_time = fin_at(c(3L, 4L, 5L, 8L), "17:00:00"),
      assertion = "known_inactive", terminal_event = c("delisted", "merged", "bankrupt", "other")))),
    experiment = fin_experiment(fin_strategy(), positions = c(A = 10, B = 10, C = 10, D = 10),
      cost_basis = c(A = 10, B = 20, C = 30, D = 40),
      corporate_action_policy = ledgr_corporate_actions(held_terminal_position = c(delisted = "last_mark",
        merged = "write_off", bankrupt = "haircut", default = "last_permissible"), haircut = 0.25)))
  },
  s4_terminal = function() {
    closes <- fin_closes("s4")
    closes$C[7:10] <- NA
    list(closes = closes, facts = ledgr_facts(fin_sessions(10L), ledgr_facts_lifetime(data.frame(instrument_id = "C",
        effective_from = fin_at(7L), knowledge_time = fin_at(7L) - 1, assertion = "known_inactive",
        terminal_event = "delisted"))),
      experiment = fin_experiment(fin_strategy(stats::setNames(list(c(C = 25, A = 5)), fin_iso(2L))),
        valuation_policy = ledgr_valuation_stale(2L)))
  },
  s4_blocked_group = function() {
    list(closes = fin_closes("facts"),
    facts = ledgr_facts(fin_sessions(10L), fin_life(c("A", "B"), 5L, c("delisted", NA))),
    experiment = fin_experiment(fin_strategy(), positions = c(A = 10, B = 10, C = 10), cost_basis = c(A = 10, B = 20, C = 30)))
  },
  s4_terminal_unlabeled = function() {
    list(closes = fin_closes("facts"),
    facts = ledgr_facts(fin_sessions(10L), fin_life("A", 4L, NA_character_)),
    experiment = fin_experiment(fin_strategy(), positions = c(A = 10, B = 10), cost_basis = c(A = 10, B = 20)))
  },
  s4_terminal_no_mark = function() {
    closes <- fin_closes("facts")
    closes$A[4:10] <- NA
    list(closes = closes, facts = ledgr_facts(fin_sessions(10L), fin_life("A", 5L)),
      experiment = fin_experiment(fin_strategy(), positions = c(A = 10, B = 10), cost_basis = c(A = 10, B = 20),
        valuation_policy = ledgr_valuation_stale(1L, exhausted = "refuse")))
  },
  s4_terminal_refuse = function() {
    list(closes = fin_closes("facts"), facts = ledgr_facts(fin_sessions(10L), fin_life("A", 4L)),
    experiment = fin_experiment(fin_strategy(), positions = c(A = 10, B = 10), cost_basis = c(A = 10, B = 20),
      corporate_action_policy = ledgr_corporate_actions(held_terminal_position = "refuse")))
  },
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
  s4_blocked_scheduled = function() {
    list(closes = fin_closes("facts"),
    facts = ledgr_facts(fin_sessions(10L), fin_life("A", 5L, "acquired"), fin_acquisition("A", 5L, 12)),
    experiment = fin_experiment(fin_strategy(), positions = c(A = 10, B = 10), cost_basis = c(A = 10, B = 20),
      corporate_action_policy = ledgr_corporate_actions(held_terminal_position = c(acquired = "last_permissible",
        default = "refuse"))))
  },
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
      seed = 19L, experiment = function(snapshot) {
        ledgr_experiment(snapshot, strategy,
        opening = ledgr_opening(cash = 1e6, date = fin_day(1L)), cost_model = ledgr_cost_zero(),
        valuation_policy = ledgr_valuation_stale(max_sessions = 2L, exhausted = "freeze"))
      })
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
fin_routine <- function(d) {
  d$reason_code %in% "affordability_reconciled" |
  (d$reason_code %in% "decision_recorded" & d$mark_source %in% "current_close" & d$mark_age %in% 0L)
}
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
  first <- fin_invoke(snapshot, experiment, "s5-reopen", 8L)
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
    rebuilt <- ledgr_state_reconstruct(w$run_id, get_connection(snapshot))$equity_curve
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

# --- Blocks with their own oracle ----------------------------------------------
# Where the pin has no record of the case, these blocks keep the independent
# oracle of the block they replace (literals, hand arithmetic or contract
# text) on the smallest input that carries the rule.

# Bars at the 21:00 close of each date, one price (or one per date).
fin_flat_bars <- function(id, days, close) {
  utc <- as.POSIXct(paste(days, "21:00:00"), tz = "UTC")
  data.frame(instrument_id = id, ts_utc = utc, open = close, high = close, low = close, close = close, volume = 100)
}
fin_week <- as.Date("2020-01-06") + 0:4
# Weekdays of the first half of 2020; weekends are closed sessions.
fin_half_year <- seq(as.Date("2020-01-01"), as.Date("2020-06-30"), by = "day")
fin_weekdays <- fin_half_year[as.integer(format(fin_half_year, "%u")) <= 5L]
# A declared-session snapshot: open sessions on `days` within `calendar`, one
# complete membership set "u" known from `member_from`, optional lifetime
# facts. Closed when `envir` exits.
fin_member_snapshot <- function(bars, ids, days, calendar = days, lifetime = NULL, member_from = calendar[[1L]] - 1,
                                envir = parent.frame()) {
  utc <- function(x) as.POSIXct(paste(x, "21:00:00"), tz = "UTC")
  open <- calendar %in% days
  membership <- data.frame(effective_from = utc(member_from), knowledge_time = utc(member_from), source = "d")
  membership$members <- I(list(ids))
  families <- list(
    ledgr_facts_sessions(data.frame(session_date = calendar, status = ifelse(open, "open", "closed"),
      session_open = ifelse(open, "14:30:00", NA), session_close = ifelse(open, "21:00:00", NA)),
      venue_id = "V", timezone = "UTC", knowledge = "assume_effective"),
    ledgr_facts_membership_snapshots(membership, universe_id = "u", complete = TRUE, knowledge = "assume_effective"))
  if (!is.null(lifetime)) families <- c(families, list(lifetime))
  snapshot <- ledgr_snapshot_from_df(bars, data.frame(instrument_id = ids), db_path = ledgr_test_fresh_path("fin-member", envir),
                                     facts = do.call(ledgr_facts, families), price_basis = "split_adjusted")
  withr::defer(ledgr_snapshot_close(snapshot), envir = envir)
  snapshot
}
fin_member_experiment <- function(snapshot, strategy, stale = 2L) {
  ledgr_experiment(snapshot, strategy, universe = ledgr_universe_members("u"), valuation_policy = ledgr_valuation_stale(stale),
                   cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000))
}
# The half-year declared-session snapshot of AAA and BBB: flat closes of 10,
# or a seeded random walk.
fin_half_year_snapshot <- function(walk = FALSE, envir = parent.frame()) {
  close <- function() if (walk) round(10 * exp(cumsum(stats::rnorm(length(fin_weekdays), 0, 0.01))), 4) else 10
  bars <- withr::with_seed(11, do.call(rbind, lapply(c("AAA", "BBB"), function(id) fin_flat_bars(id, fin_weekdays, close()))))
  fin_member_snapshot(bars, c("AAA", "BBB"), fin_weekdays, fin_half_year, envir = envir)
}
fin_run_row <- function(snapshot, run_id) {
  DBI::dbGetQuery(get_connection(snapshot), "SELECT status, error_msg FROM runs WHERE run_id = ?", params = list(run_id))
}
# A table without its run and event identities, for comparing two runs.
fin_strip <- function(x) {
  x$run_id <- NULL
  x$event_id <- NULL
  rownames(x) <- NULL
  x
}

# Four invocations on one snapshot.
# ledgr-test-profile: review
testthat::test_that("an error or interrupt before the fold records FAILED with its condition, which still reaches the caller", {
  ledgr_test_claim("LCL-0198", block = "LTB-0198", rule = "contract-persistence-fold-evidence", kind = "negative",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append",
                              "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- ledgr_snapshot_from_df(rbind(fin_flat_bars("AAA", fin_week, 10), fin_flat_bars("BBB", fin_week, 20)),
                                     db_path = ledgr_test_fresh_path("fin-early-exit"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- function(features, strategy = function(ctx, params) ctx$hold()) {
    ledgr_experiment(snapshot, strategy, features = features, opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero())
  }
  # Both features fail during preparation, before the fold. One definition of
  # the halting feature, so its rerun addresses the same row.
  failing <- ledgr_indicator(id = "boom", requires_bars = 1L, fn = function(window) stop("feature exploded"))
  halting <- ledgr_indicator(id = "halt", requires_bars = 1L, fn = function(window) {
    if (identical(getOption("ledgr.test.fin_early_exit"), "error")) stop("second attempt failed")
    rlang::interrupt()
  })
  testthat::expect_error(ledgr_run(experiment(list(failing)), run_id = "early-error"), "feature exploded")
  row <- fin_run_row(snapshot, "early-error")
  testthat::expect_identical(row$status, "FAILED")
  testthat::expect_match(row$error_msg, "feature exploded", fixed = TRUE)
  got <- tryCatch(ledgr_run(experiment(list(halting)), run_id = "early-interrupt"), interrupt = function(e) "interrupted")
  testthat::expect_identical(got, "interrupted", info = "the interrupt reaches the caller")
  row <- fin_run_row(snapshot, "early-interrupt")
  testthat::expect_identical(row$status, "FAILED")
  testthat::expect_identical(row$error_msg, "Run interrupted before completion.")
  # A restarted FAILED row takes the new attempt's message.
  withr::with_options(list(ledgr.test.fin_early_exit = "error"), testthat::expect_error(
    ledgr_run(experiment(list(halting)), run_id = "early-interrupt"), "second attempt failed"))
  row <- fin_run_row(snapshot, "early-interrupt")
  testthat::expect_identical(row$status, "FAILED")
  testthat::expect_match(row$error_msg, "second attempt failed", fixed = TRUE)
  buy <- function(ctx, params) {
    target <- ctx$flat()
    target[["AAA"]] <- 1
    target
  }
  close(ledgr_run(experiment(list(), buy), run_id = "normal-done"))
  row <- fin_run_row(snapshot, "normal-done")
  testthat::expect_identical(row$status, "DONE", info = "a normal ending is left alone")
  testthat::expect_true(is.na(row$error_msg))
})

# A durable run and a sweep on a declared-session snapshot.
# ledgr-test-profile: review
testthat::test_that("a rebalance skips an unpriced eligible member, caps priced members only for held skipped exposure, and records each skip", {
  ledgr_test_claim("LCL-0199", block = "LTB-0199", rule = "contract-availability-targets", kind = "reference",
                   faults = c("batch_fault", "context_lost_at_growth", "cost_columns_short", "fault_before_append",
                              "fill_price_ulp", "marks_from_close", "reused_lookup", "sizing_skip_recorded",
                              "targets_wrong_refusal", "worker_capacity_lowered"))
  ctx_with <- function(close, position, risk_mark) {
    ctx <- list(universe = c("AAA", "BBB"), equity = 1000, availability_active = TRUE, members = c("AAA", "BBB"),
                close = close, position = position, holding_value = position * risk_mark, buyable = c(TRUE, TRUE),
                member = c(TRUE, TRUE), .notes = new.env(parent = emptyenv()))
    ctx$.notes$sizing_skipped <- character()
    ctx
  }
  weights <- c(AAA = 0.5, BBB = 0.5)
  # Unheld skip: AAA keeps its fully priced size, BBB stays flat, its weight unspent.
  ctx <- ctx_with(c(10, NA), c(0, 0), c(10, NA))
  target <- ledgr_target_rebalance(ctx, weights = weights, invest_fraction = 0.9)
  testthat::expect_identical(unclass(target)[c("AAA", "BBB")], c(AAA = 45, BBB = 0))
  testthat::expect_identical(attr(target, "sizing_skipped"), "BBB")
  testthat::expect_identical(ctx$.notes$sizing_skipped, "BBB")
  # Held skip below the cap (E = 440): AAA stays 45, BBB keeps 22.
  target <- ledgr_target_rebalance(ctx_with(c(10, NA), c(45, 22), c(10, 20)), weights = weights, invest_fraction = 0.9)
  testthat::expect_identical(unclass(target)[c("AAA", "BBB")], c(AAA = 45, BBB = 22))
  # The cap binds: E = 900, V = 500, s = 0.2, AAA = floor(0.2 * 500 / 10) = 10.
  target <- ledgr_target_rebalance(ctx_with(c(10, NA), c(10, 45), c(10, 20)), weights = weights, invest_fraction = 1)
  testthat::expect_identical(unclass(target)[c("AAA", "BBB")], c(AAA = 10, BBB = 45))
  # A held skipped member without any mark fails closed.
  testthat::expect_error(ledgr_target_rebalance(ctx_with(c(10, NA), c(10, 45), c(10, NA)), weights = weights, invest_fraction = 1),
                         class = "ledgr_target_sizing_unavailable")

  # End to end, BBB has no bar on days 1 and 4; the strategy returns a plain vector.
  bars <- rbind(fin_flat_bars("AAA", fin_week, 10), fin_flat_bars("BBB", fin_week[-c(1, 4)], 20))
  snapshot <- fin_member_snapshot(bars, c("AAA", "BBB"), fin_week)
  strategy <- function(ctx, params) {
    c(ledgr_target_rebalance(ctx, weights = ledgr_weight_equal(names(ctx$buyable)[ctx$buyable]), invest_fraction = 0.9))
  }
  exp <- fin_member_experiment(snapshot, strategy)
  bt <- ledgr_run(exp, run_id = "skip-and-record")
  on.exit(close(bt), add = TRUE)
  fills <- ledgr_results(bt, "fills")
  testthat::expect_identical(paste(fills$instrument_id, fills$side, fills$qty), c("AAA BUY 45", "BBB BUY 22"))
  diag <- ledgr_results(bt, "diagnostics")
  skips <- diag[diag$stage == "decision" & diag$reason_code == "sizing_unavailable", , drop = FALSE]
  testthat::expect_identical(skips$instrument_id, c("BBB", "BBB"))
  testthat::expect_identical(as.Date(skips$ts_utc), fin_week[c(1, 4)])
  testthat::expect_identical(skips$target, c(0, 22))
  # A memory candidate keeps the live holding-preservation decision, not the
  # opening zero-target note.
  memory <- ledgr_candidate(ledgr_sweep(exp, data.frame(candidate = 1L), seed = 1L), 1L)$diagnostics
  memory <- memory[memory$stage == "decision" & memory$reason_code == "sizing_unavailable", , drop = FALSE]
  testthat::expect_identical(memory$instrument_id, "BBB")
  testthat::expect_identical(as.Date(memory$ts_utc), fin_week[[4]])
  testthat::expect_identical(memory$target, 22)
})

# Three walk-forward sessions over six months.
# ledgr-test-profile: review
testthat::test_that("a walk-forward fold without a selectable candidate reuses the latest training selection or runs no test window, and fail refuses", {
  ledgr_test_claim("LCL-0201", block = "LTB-0201", rule = "contract-execution-walk-forward-folds", kind = "reference",
                   faults = c("batch_fault", "context_lost_at_growth", "control_unrelated", "cost_columns_short",
                              "drop_hold", "fault_before_append", "targets_wrong_refusal"))
  # AAA rises through January and falls through February; BBB does the
  # opposite, so a one-month training window selects AAA in fold 1 and BBB in
  # fold 2: the most recent and the first selection differ.
  month <- format(fin_weekdays, "%m")
  wiggle <- rep(c(0.02, 0.06), length.out = length(fin_weekdays))
  step <- ifelse(month == "01", wiggle, ifelse(month == "02", -wiggle, 0))
  bars <- rbind(fin_flat_bars("AAA", fin_weekdays, 10 + cumsum(step)), fin_flat_bars("BBB", fin_weekdays, 10 + cumsum(-step)))
  snapshot <- fin_member_snapshot(bars, c("AAA", "BBB"), fin_weekdays, fin_half_year, member_from = fin_weekdays[[1L]])
  # Trades through February, then holds cash: training windows from March
  # have constant equity and no finite Sharpe ratio.
  strategy <- function(ctx, params) {
    target <- ctx$flat()
    if (substr(ctx$ts_utc, 1, 10) <= "2020-02-29") target[[params$asset]] <- 50
    target
  }
  folds <- ledgr_folds_rolling("2020-01-02", "2020-06-30", train_window = "1 month", test_window = "1 month", step = "1 month")
  rule <- ledgr_rule_argmax("sharpe_ratio")
  wf <- ledgr_walk_forward(fin_member_experiment(snapshot, strategy), ledgr_strategy_grid(asset = c("AAA", "BBB")), folds, rule, seed = 1L)
  testthat::expect_identical(wf$status, "DONE")
  testthat::expect_identical(wf$no_selection, "previous")
  starts <- as.Date(wf$folds$train_start_utc)
  testthat::expect_identical(wf$folds$selection_source, ifelse(starts >= as.Date("2020-03-01"), "previous", "train"))
  testthat::expect_true(all(wf$folds$status == "DONE") && all(!is.na(wf$folds$test_run_id)))
  reopened <- ledgr_walk_forward_open(snapshot, wf$session_id)
  testthat::expect_identical(reopened$no_selection, "previous")
  testthat::expect_identical(reopened$folds$selection_source, wf$folds$selection_source)
  previous_seq <- wf$folds$fold_seq[wf$folds$selection_source == "previous"][[1]]
  candidate <- ledgr_candidate(wf, previous_seq)
  testthat::expect_identical(candidate$provenance$walk_forward$selection_source, "previous")
  testthat::expect_true(is.na(candidate$provenance$walk_forward$selected_train_metric_value))
  testthat::expect_identical(c(ledgr_candidate(wf, 1L)$params$asset, ledgr_candidate(wf, 2L)$params$asset, candidate$params$asset),
                             c("AAA", "BBB", "BBB"), info = "a previous fold reuses the latest training selection")
  testthat::expect_identical(candidate$provenance$walk_forward$selection_source_fold_seq, 2L)
  previous_rows <- wf$selected$selection_source == "previous"
  testthat::expect_true(any(previous_rows) && all(is.na(wf$selected$sharpe_ratio[previous_rows])))

  cash_exp <- fin_member_experiment(snapshot, function(ctx, params) ctx$flat())
  grid <- ledgr_strategy_grid(f = c(0.5, 0.9))
  none <- ledgr_walk_forward(cash_exp, grid, folds, rule, seed = 1L)
  testthat::expect_identical(none$status, "DONE")
  testthat::expect_true(all(none$folds$selection_source == "none") && all(is.na(none$folds$test_run_id)))
  testthat::expect_match(paste(utils::capture.output(print(none)), collapse = "\n"), "ran no test window", fixed = TRUE)
  testthat::expect_error(ledgr_candidate(none, 1L), class = "ledgr_walk_forward_candidate_not_found")
  testthat::expect_error(ledgr_walk_forward(cash_exp, grid, folds, rule, seed = 1L, no_selection = "fail"),
                         class = "ledgr_walk_forward_no_selection")
})

# Refusals before work on two snapshots, and one flat_test_state session.
# ledgr-test-profile: review
testthat::test_that("carry_test_state refuses gapped, overlapping, reverse and touching test windows before any work, and flat_test_state runs them", {
  ledgr_test_claim("LCL-0471", block = "LTB-0481", rule = "contract-execution-walk-forward-folds", kind = "negative",
                   faults = "drop_hold")
  snapshot <- fin_half_year_snapshot()
  exp <- fin_member_experiment(snapshot, function(ctx, params) ctx$flat())
  grid <- ledgr_strategy_grid(f = 0.5)
  rule <- ledgr_rule_argmax("sharpe_ratio")
  rolling <- function(test, step) {
    ledgr_folds_rolling("2020-01-02", "2020-06-30", train_window = "1 month", test_window = test, step = step)
  }
  explicit <- function(a, b) {
    ledgr:::ledgr_fold_list(list(do.call(ledgr_fold, c(as.list(a), list(fold_seq = 1L))),
                                 do.call(ledgr_fold, c(as.list(b), list(fold_seq = 2L)))), constructor = list(type_id = "explicit"))
  }
  no_session <- function(snapshot) {
    con <- get_connection(snapshot)
    if ("walk_forward_sessions" %in% DBI::dbListTables(con)) {
      testthat::expect_identical(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM walk_forward_sessions")$n, 0,
                                 info = "a refused fold list writes nothing")
    }
  }
  # One-month windows stepped every two months leave March unobserved.
  gapped <- rolling("1 month", "2 months")
  ledgr_test_expect_refusal("finalisation", "carry_gapped", ledgr_walk_forward(exp, grid, gapped, rule, seed = 1L))
  no_session(snapshot)
  # Each of these would open a test window from a later state.
  ledgr_test_expect_refusal("finalisation", "carry_overlapping", ledgr_walk_forward(exp, grid, rolling("2 months", "1 month"), rule, seed = 1L))
  ledgr_test_expect_refusal("finalisation", "carry_reverse", ledgr:::ledgr_walk_forward_refuse_noncontiguous_carry(exp,
    explicit(c("2020-03-02", "2020-03-31", "2020-04-01", "2020-04-30"), c("2020-01-02", "2020-01-31", "2020-02-01", "2020-02-29"))))
  # A window starting at the instant the previous one ends overlaps it.
  ledgr_test_expect_refusal("finalisation", "carry_touching", ledgr:::ledgr_walk_forward_refuse_noncontiguous_carry(exp,
    explicit(c("2020-01-02", "2020-01-31", "2020-02-01", "2020-03-01T00:00:00Z"),
             c("2020-01-02", "2020-02-29", "2020-03-01T00:00:00Z", "2020-03-31"))))
  contiguous <- rolling("1 month", "1 month")
  testthat::expect_true(ledgr:::ledgr_walk_forward_refuse_noncontiguous_carry(exp, contiguous))
  testthat::expect_true(ledgr:::ledgr_walk_forward_refuse_noncontiguous_carry(exp, gapped[1]))

  # A bar-native experiment pulses on its bar timestamps and refuses the same way.
  dense <- ledgr_snapshot_from_df(do.call(rbind, lapply(c("AAA", "BBB"), function(id) {
    fin_flat_bars(id, fin_weekdays, 10 + seq_along(fin_weekdays) / 100)
  })), db_path = ledgr_test_fresh_path("fin-carry-dense"))
  on.exit(ledgr_snapshot_close(dense), add = TRUE)
  dense_exp <- ledgr_experiment(dense, function(ctx, params) ctx$flat(), cost_model = ledgr_cost_zero(),
                                opening = ledgr_opening(cash = 1000))
  ledgr_test_expect_refusal("finalisation", "carry_dense_gapped", ledgr_walk_forward(dense_exp, grid, gapped, rule, seed = 1L))
  no_session(dense)
  testthat::expect_true(ledgr:::ledgr_walk_forward_refuse_noncontiguous_carry(dense_exp, contiguous))
  # flat_test_state still runs the gapped layout.
  buy <- function(ctx, params) {
    target <- ctx$flat()
    target[["AAA"]] <- params$qty
    target
  }
  buy_exp <- ledgr_experiment(dense, buy, cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000))
  wf <- suppressWarnings(ledgr_walk_forward(buy_exp, ledgr_strategy_grid(qty = 1), gapped, rule, seed = 1L,
                                            opening_state_policy = "flat_test_state"))
  lapply(wf$test_runs, close)
  testthat::expect_identical(wf$status, "DONE")
  testthat::expect_true(all(wf$folds$status == "DONE"))
})

# Builds a durable run its merges brought in; review profile by maintainer decision
# (2026-12-02).
# ledgr-test-profile: review
testthat::test_that("a window or precompute boundary on the first or last sealed date resolves to that session, and one outside the range refuses", {
  ledgr_test_claim("LCL-0206", block = "LTB-0206", rule = "contract-execution-window-start", kind = "reference")
  snapshot <- fin_half_year_snapshot()
  exp <- fin_member_experiment(snapshot, function(ctx, params) ctx$flat())
  iso <- ledgr:::ledgr_walk_forward_iso
  # Midnight of the first date starts at the first session; a time after the
  # last close on the last date ends at the last session.
  last_late <- as.POSIXct("2020-06-30 23:59:59", tz = "UTC")
  window <- ledgr:::ledgr_experiment_window(exp, "2020-01-01", last_late)
  testthat::expect_identical(iso(window$scoring_start_utc), "2020-01-01T21:00:00Z")
  testthat::expect_identical(iso(window$execution_start_utc), "2020-01-01T21:00:00Z")
  testthat::expect_identical(iso(window$scoring_end_utc), "2020-06-30T21:00:00Z")
  testthat::expect_false("hydration_start_utc" %in% names(window), info = "a window carries no second history start")
  # Boundaries inside the sealed range are kept as given.
  inside <- ledgr:::ledgr_experiment_window(exp, "2020-01-02", "2020-06-30")
  testthat::expect_identical(c(iso(inside$scoring_start_utc), iso(inside$scoring_end_utc)),
                             c("2020-01-02T00:00:00Z", "2020-06-30T00:00:00Z"))
  before <- testthat::expect_error(ledgr:::ledgr_experiment_window(exp, "2019-12-31", "2020-03-01"),
                                   class = "ledgr_walk_forward_invalid_fold_window")
  testthat::expect_match(conditionMessage(before),
                         "2019-12-31 to 2020-03-01 must lie inside the sealed snapshot range 2020-01-01 to 2020-06-30", fixed = TRUE)
  after <- testthat::expect_error(ledgr:::ledgr_experiment_window(exp, "2020-05-01", "2020-07-01"),
                                  class = "ledgr_walk_forward_invalid_fold_window")
  testthat::expect_match(conditionMessage(after), "sealed snapshot range 2020-01-01 to 2020-06-30", fixed = TRUE)
  # Feature precompute applies the same rule.
  meta <- ledgr:::ledgr_precompute_snapshot_meta(snapshot)
  range <- ledgr:::ledgr_precompute_scoring_range(meta, start = "2020-01-01", end = last_late)
  testthat::expect_identical(c(range$scoring_start, range$scoring_end), c(meta$start, meta$end))
  testthat::expect_error(ledgr:::ledgr_precompute_scoring_range(meta, start = "2019-12-31"), class = "ledgr_invalid_precompute_range")
})

# Six invocations on three snapshots.
# ledgr-test-profile: review
testthat::test_that("a restart replacing an empty CREATED, RUNNING or FAILED row posts its opening positions exactly once", {
  ledgr_test_claim("LCL-0207", block = "LTB-0207", rule = "contract-persistence-fold-evidence", kind = "reference",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "sizing_skip_recorded",
                              "targets_wrong_refusal"))
  days <- fin_week[1:4]
  # One definition, so the rerun matches the first attempt's configuration.
  gate <- ledgr_indicator(id = "gate", requires_bars = 1L, fn = function(window) {
    if (isTRUE(getOption("ledgr.test.fin_fail_early"))) stop("first attempt failed")
    window$close[[nrow(window)]]
  })
  statuses <- c("CREATED", "RUNNING", "FAILED")
  for (k in seq_along(statuses)) {
    # A distinct BBB price per case keeps each case's feature values its own.
    bars <- rbind(fin_flat_bars("AAA", days, c(10, 11, 12, 13)), fin_flat_bars("BBB", days, 20 + k))
    snapshot <- ledgr_snapshot_from_df(bars, db_path = ledgr_test_fresh_path("fin-empty-row"))
    exp <- ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), features = list(gate), cost_model = ledgr_cost_zero(),
                            opening = ledgr_opening(cash = 1000, positions = c(AAA = 5), cost_basis = c(AAA = 50)))
    withr::with_options(list(ledgr.test.fin_fail_early = TRUE),
                        testthat::expect_error(ledgr_run(exp, run_id = "empty-row"), "first attempt failed"))
    # The row as a process that stopped before the opening append leaves it.
    con <- get_connection(snapshot)
    DBI::dbExecute(con, "DELETE FROM ledger_events WHERE run_id = 'empty-row'")
    DBI::dbExecute(con, "UPDATE runs SET status = ? WHERE run_id = 'empty-row'", params = list(statuses[[k]]))
    bt <- ledgr_run(exp, run_id = "empty-row")
    testthat::expect_identical(sum(ledgr_results(bt, "ledger")$event_type == "CASHFLOW"), 1L, info = statuses[[k]])
    testthat::expect_identical(ledgr_results(bt, "equity")$positions_value, 5 * c(10, 11, 12, 13), info = statuses[[k]])
    testthat::expect_identical(ledgr_run_info(snapshot, "empty-row")$status, "DONE", info = statuses[[k]])
    close(bt)
    ledgr_snapshot_close(snapshot)
  }
})

# Four walk-forward sessions over six months.
# ledgr-test-profile: review
testthat::test_that("rerunning an interrupted walk-forward restarts its unfinished test run, and a finished session reruns by reopening", {
  ledgr_test_claim("LCL-0205", block = "LTB-0205", rule = "contract-execution-walk-forward-folds", kind = "reference",
                   faults = c("context_lost_at_growth", "raw_notice_with_evidence", "sizing_rows_after_decisions"))
  strategy <- function(ctx, params) {
    if (identical(getOption("ledgr.test.fin_wf_interrupt"), substr(ctx$ts_utc, 1, 10))) rlang::interrupt()
    ledgr_target_rebalance(ctx, weights = ledgr_weight_equal(ctx$universe[ctx$buyable]), index_leavers = "keep",
                           invest_fraction = params$f, capital_base = "remaining_equity")
  }
  grid <- ledgr_strategy_grid(f = c(0.5, 0.9))
  folds <- ledgr_folds_rolling("2020-01-02", "2020-06-30", train_window = "1 month", test_window = "1 month", step = "1 month")
  run_wf <- function(snapshot) {
    ledgr_walk_forward(fin_member_experiment(snapshot, strategy), grid, folds, ledgr_rule_argmax("sharpe_ratio"), seed = 1L)
  }
  digest <- function(snapshot, wf) {
    stored <- ledgr_walk_forward_folds(snapshot, wf$session_id)
    equity <- vapply(stored$test_run_id, function(id) {
      run <- ledgr_run_open(snapshot, id)
      on.exit(close(run), add = TRUE)
      paste(format(ledgr_results(run, "equity")$equity, digits = 15), collapse = "/")
    }, character(1))
    paste(stored$fold_seq, stored$status, stored$selection_source, stored$selected_candidate_key, equity)
  }
  reference_snapshot <- fin_half_year_snapshot(walk = TRUE)
  reference <- run_wf(reference_snapshot)
  testthat::expect_identical(reference$status, "DONE")
  reference_digest <- digest(reference_snapshot, reference)
  testthat::expect_gt(length(unique(unlist(strsplit(reference_digest, "/", fixed = TRUE)))), 2L)
  # A finished session reruns by opening its DONE test runs: no run is
  # touched, no ledger row added, and the session, fold and score rows are
  # replaced, not duplicated.
  con <- get_connection(reference_snapshot)
  count <- function(sql) DBI::dbGetQuery(con, sql, params = list(reference$session_id))$n
  stamps <- function() DBI::dbGetQuery(con, "SELECT run_id, updated_at_utc FROM run_telemetry ORDER BY run_id")
  before <- list(stamps = stamps(), events = DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM ledger_events")$n)
  again <- run_wf(reference_snapshot)
  testthat::expect_identical(digest(reference_snapshot, again), reference_digest)
  testthat::expect_identical(list(again$session_id, again$folds$test_run_id), list(reference$session_id, reference$folds$test_run_id))
  testthat::expect_identical(stamps(), before$stamps, info = "a finished test run is reopened, not executed")
  testthat::expect_identical(DBI::dbGetQuery(con, "SELECT COUNT(*) AS n FROM ledger_events")$n, before$events)
  testthat::expect_equal(c(count("SELECT COUNT(*) AS n FROM walk_forward_sessions WHERE session_id = ?"),
                           count("SELECT COUNT(*) AS n FROM walk_forward_folds WHERE session_id = ?"),
                           count("SELECT COUNT(*) AS n FROM walk_forward_scores WHERE session_id = ?")),
                         c(1, nrow(again$folds), nrow(again$scores)))

  # Interrupt fold 2's test run (March), then rerun with the same arguments.
  snapshot <- fin_half_year_snapshot(walk = TRUE)
  got <- withr::with_options(list(ledgr.test.fin_wf_interrupt = "2020-03-10"),
                             tryCatch(run_wf(snapshot), interrupt = function(e) "interrupted"))
  testthat::expect_identical(got, "interrupted")
  failed <- DBI::dbGetQuery(get_connection(snapshot), "SELECT run_id FROM runs WHERE status = 'FAILED'")
  testthat::expect_identical(nrow(failed), 1L)
  # A FAILED test run whose configuration no longer matches still refuses.
  exp <- fin_member_experiment(snapshot, strategy)
  testthat::expect_error(ledgr:::ledgr_walk_forward_run_or_open(exp, params = list(f = 0.123), feature_params = list(),
    window = ledgr:::ledgr_experiment_window(exp, "2020-03-02", "2020-04-01"), run_id = failed$run_id[[1]], seed = 1L),
    class = "ledgr_run_hash_mismatch")
  restarted <- run_wf(snapshot)
  testthat::expect_identical(restarted$status, "DONE")
  testthat::expect_identical(digest(snapshot, restarted), reference_digest)
})

# Two durable invocations and the result readers.
# ledgr-test-profile: review
testthat::test_that("a run that stops before any pulse is fully valued finalizes INCOMPLETE with an empty valued prefix, then opens, prints and reruns", {
  ledgr_test_claim("LCL-0550", block = "LTB-0568", rule = "contract-persistence-completion-evidence", kind = "reference",
                   faults = c("batch_fault", "fault_before_append", "wrong_origin"))
  # AAA, held at the opening, has no bar on the first two sessions; a
  # zero-session horizon that refuses exhaustion stops pulse one.
  bars <- rbind(
    data.frame(ts_utc = fin_at(1:4), instrument_id = "CLOCK", open = 100, high = 101, low = 99, close = 100, volume = 1000),
    data.frame(ts_utc = fin_at(3:4), instrument_id = "AAA", open = 50, high = 51, low = 49, close = 50, volume = 1000))
  snapshot <- ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = c("AAA", "CLOCK")),
    facts = ledgr_facts(fin_sessions(4L)), price_basis = "split_adjusted", db_path = ledgr_test_fresh_path("fin-zero-prefix"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr_opening(cash = 1000, positions = c(AAA = 2), cost_basis = c(AAA = 40)),
    valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(exp, run_id = "zero-valued-prefix")
  on.exit(close(bt), add = TRUE, after = FALSE)
  stored <- fin_tables(snapshot, "zero-valued-prefix")
  testthat::expect_identical(stored$runs$status, "INCOMPLETE")
  testthat::expect_true(is.na(stored$runs$error_msg))
  completion <- stored$completion
  testthat::expect_identical(nrow(completion), 1L)
  testthat::expect_identical(c(completion$stop_reason, completion$intended_terminal_status),
                             c("valuation_horizon_exhausted", "INCOMPLETE"))
  testthat::expect_true(all(is.na(c(completion$last_fully_valued_ts_utc, completion$last_executed_ts_utc,
                                    completion$achieved_start_utc, completion$achieved_end_utc))))
  testthat::expect_false(completion$complete_performance)
  # The valued prefix is empty; the opening position is an opening event only.
  testthat::expect_identical(nrow(stored$equity), 0L)
  testthat::expect_false(any(stored$ledger$event_type == "FILL"))
  testthat::expect_identical(nrow(ledgr_results(bt, what = "equity")), 0L)
  # Readers follow the completion evidence: window-dependent metrics are withheld.
  metrics <- ledgr_compute_metrics(bt)
  withheld <- c("annualized_return", "volatility", "sharpe_ratio")
  testthat::expect_setequal(attr(metrics, "withheld"), withheld)
  for (field in withheld) testthat::expect_true(is.na(metrics[[field]]))
  testthat::expect_true(any(grepl("withheld", utils::capture.output(summary(bt)), fixed = TRUE)))
  # An opening dated on a session where its holding (BBB) has no bar, though
  # it had one the session before, stops at its first pulse too: the earlier
  # close does not value it under the zero-session horizon. The run opens,
  # prints that it has no valued pulse, and the same call reruns it.
  dated <- scale_test_events_snapshot()
  on.exit(ledgr_snapshot_close(dated), add = TRUE)
  dated_exp <- ledgr_experiment(dated, function(ctx, params) ctx$hold(), universe = ledgr_universe_members("u"),
    valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero(),
    opening = ledgr_opening(cash = 1000, date = as.Date("2021-01-11"), positions = c(BBB = 1), cost_basis = c(BBB = 20)))
  close(ledgr_run(dated_exp, run_id = "first-pulse-stop"))
  stored <- fin_tables(dated, "first-pulse-stop")
  testthat::expect_identical(nrow(stored$equity), 0L)
  testthat::expect_identical(stored$completion$intended_terminal_status, "INCOMPLETE")
  testthat::expect_true(is.na(stored$completion$achieved_end_utc))
  reopened <- ledgr_run_open(dated, "first-pulse-stop")
  testthat::expect_true(any(grepl("no valued pulse", utils::capture.output(print(reopened)), fixed = TRUE)))
  close(reopened)
  testthat::expect_no_error(close(ledgr_run(dated_exp, run_id = "first-pulse-stop")))
})

# Six durable runs on two snapshots.
# ledgr-test-profile: review
testthat::test_that("every ordinary terminal choice disposes once at its declared price before the decision, and stores the policy it executed", {
  ledgr_test_claim("LCL-0162", block = "LTB-0162", rule = "contract-availability-valuation", kind = "reference",
                   faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated", "drop_hold",
                              "fault_before_append", "targets_wrong_refusal"))
  label_fact <- terminal_outcome_lifetime("AAA", 2L, "bankruptcy")
  current <- terminal_outcome_snapshot(list(AAA = c(100, 102, 103)), lifetime = label_fact)
  on.exit(ledgr_snapshot_close(current), add = TRUE)
  expired <- terminal_outcome_snapshot(list(AAA = c(100, NA, 103)), lifetime = label_fact)
  on.exit(ledgr_snapshot_close(expired), add = TRUE)
  refuse_horizon <- ledgr_valuation_stale(0, exhausted = "refuse")
  held <- function(choice) ledgr_corporate_actions(held_terminal_position = choice)
  cases <- list(
    research = list(policy = ledgr_corporate_actions_research(), price = 102, choice = "last_permissible"),
    last_mark = list(policy = held("last_mark"), price = 102, choice = "last_mark"),
    write_off = list(policy = held("write_off"), price = 0, choice = "write_off"),
    refuse = list(policy = held("refuse"), stop = "terminal_settlement_unsupported"),
    expired_last_mark = list(snapshot = expired, valuation = refuse_horizon, policy = held("last_mark"), price = 100,
                             choice = "last_mark", mark_source = "expired_close", mark_age = 1L),
    expired_last_permissible = list(snapshot = expired, valuation = refuse_horizon, policy = ledgr_corporate_actions_research(),
                                    stop = "terminal_mark_unavailable"))
  for (name in names(cases)) {
    case <- cases[[name]]
    seen <- new.env(parent = emptyenv())
    strategy <- function(ctx, params) {
      seen[[ctx$ts_utc]] <- ctx$position[match("AAA", ctx$universe)]
      ctx$hold()
    }
    bt <- ledgr_run(terminal_outcome_experiment(case$snapshot %||% current, strategy = strategy, policy = case$policy,
                                                valuation = case$valuation %||% ledgr_valuation_stale(1)),
                    run_id = paste0("terminal-", name))
    tables <- terminal_outcome_tables(bt)
    close(bt)
    d <- terminal_outcome_dispositions(tables)
    stored <- ledgr:::ledgr_json_read_config(tables$run$config_json[[1L]])$corporate_actions
    testthat::expect_identical(stored, ledgr:::ledgr_json_read_config(canonical_json(
      ledgr:::ledgr_corporate_action_policy_identity(case$policy))), info = paste(name, "stores the executed policy"))
    testthat::expect_false(any(tables$events$event_type == "FILL"), info = name)
    if (!is.null(case$stop)) {
      testthat::expect_identical(c(tables$run$status, tables$completion$stop_reason), c("INCOMPLETE", case$stop), info = name)
      testthat::expect_length(d, 0L)
      testthat::expect_identical(nrow(tables$equity), 1L, info = name)
      testthat::expect_identical(sort(ls(seen)), "2020-01-01T16:00:00Z", info = name)
      next
    }
    testthat::expect_identical(tables$run$status, "DONE", info = name)
    testthat::expect_length(d, 1L)
    d <- d[[1L]]
    testthat::expect_identical(d$ts_utc, terminal_outcome_day(2L), info = name)
    testthat::expect_identical(unlist(d[c("source", "terminal_event", "matched_label", "disposition_choice", "disposition_basis",
                                          "disposition_policy_id")], use.names = FALSE),
      c("lifetime_terminal_disposition", "bankruptcy", "default", case$choice, "default",
        unname(ledgr:::ledgr_corporate_action_policy_ids()$held_terminal_position[[case$choice]])), info = name)
    testthat::expect_equal(unlist(d[c("price", "qty", "cash_delta", "position_delta", "realized_model_pnl")], use.names = FALSE),
                           c(case$price, 2, 2 * case$price, -2, 2 * (case$price - 100)), info = name)
    if (!is.null(case$mark_source)) {
      testthat::expect_identical(list(d$mark_source, d$mark_age), list(case$mark_source, case$mark_age), info = name)
    }
    testthat::expect_identical(seen[["2020-01-02T16:00:00Z"]], c(AAA = 0), info = paste(name, "disposes before the decision"))
    testthat::expect_equal(tables$equity$equity, c(1200, rep(1000 + 2 * case$price, 2L)), info = name)
  }

})

# One three-session run of two holdings that end on the same pulse.
testthat::test_that("an exact label and the default entry price two terminals on one pulse, with haircut arithmetic", {
  ledgr_test_claim("LCL-0170", block = "LTB-0170", rule = "contract-availability-valuation", kind = "reference",
                   faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated", "drop_hold",
                              "fault_before_append", "targets_wrong_refusal"))
  lifetime <- ledgr_facts_lifetime(data.frame(instrument_id = c("AAA", "BBB"), effective_from = terminal_outcome_day(2L),
    knowledge_time = terminal_outcome_day(2L) - 1, assertion = "known_inactive", terminal_event = c("bankruptcy", "merger")))
  pair <- terminal_outcome_snapshot(list(AAA = c(100, 102, 103), BBB = c(50, 60, 61)), lifetime = lifetime)
  on.exit(ledgr_snapshot_close(pair), add = TRUE)
  policy <- ledgr_corporate_actions(held_terminal_position = c(bankruptcy = "write_off", default = "haircut"), haircut = 0.25)
  bt <- ledgr_run(terminal_outcome_experiment(pair, policy = policy, positions = c(AAA = 2, BBB = 4)), run_id = "terminal-canary")
  tables <- terminal_outcome_tables(bt)
  close(bt)
  d <- terminal_outcome_dispositions(tables)
  testthat::expect_identical(tables$run$status, "DONE")
  field <- function(name, type) vapply(d, `[[`, type, name)
  testthat::expect_identical(field("instrument_id", character(1)), c("AAA", "BBB"))
  testthat::expect_identical(field("matched_label", character(1)), c("bankruptcy", "default"))
  testthat::expect_identical(field("disposition_choice", character(1)), c("write_off", "haircut"))
  # A write-off prices at zero; the haircut at 75 percent of BBB's last close of 60.
  testthat::expect_equal(field("price", numeric(1)), c(0, 0.75 * 60))
  testthat::expect_equal(field("qty", numeric(1)), c(2, 4))
  testthat::expect_equal(field("quantity", numeric(1)), c(2, 4), info = "the persisted quantity is the disposed position")
  testthat::expect_equal(field("realized_model_pnl", numeric(1)), c(-200, 4 * (45 - 100)))
  testthat::expect_equal(d[[2L]]$haircut_fraction, 0.25)
  testthat::expect_null(d[[1L]]$haircut_fraction)
  testthat::expect_equal(tables$equity$equity, c(1400, 1180, 1180))
})

# One durable run whose terminal disposition append fails.
# ledgr-test-profile: review
testthat::test_that("a fault at the terminal append commits nothing and fails the run", {
  ledgr_test_claim("LCL-0171", block = "LTB-0171", rule = "contract-persistence-fold-evidence", kind = "negative",
                   faults = "targets_wrong_refusal")
  # AAA (2 held) ends its labeled lifetime on day 2 of three sessions; the
  # disposition append raises before anything of the pulse is committed.
  labeled <- terminal_outcome_snapshot(list(AAA = c(100, 102, 103)), lifetime = terminal_outcome_lifetime("AAA", 2L, "bankruptcy"))
  on.exit(ledgr_snapshot_close(labeled), add = TRUE)
  testthat::local_mocked_bindings(ledgr_disposition_post = function(...) stop("injected at the terminal append"),
                                  .package = "ledgr")
  testthat::expect_error(ledgr_run(terminal_outcome_experiment(labeled), run_id = "terminal-injected"),
                         "injected at the terminal append", fixed = TRUE)
  con <- get_connection(labeled)
  count <- function(table) DBI::dbGetQuery(con, sprintf("SELECT COUNT(*) AS n FROM %s WHERE run_id = 'terminal-injected'", table))$n[[1L]]
  status <- DBI::dbGetQuery(con, "SELECT status FROM runs WHERE run_id = 'terminal-injected'")$status
  testthat::expect_false(any(status %in% "DONE"), info = "a run whose terminal append failed is not DONE")
  for (table in c("equity_curve", "run_completion")) {
    testthat::expect_identical(as.numeric(count(table)), 0, info = paste("a failed terminal append commits no", table, "row"))
  }
  # The ledger keeps only the opening position: no disposition, lot or cash
  # change of the failed pulse.
  ledger <- DBI::dbGetQuery(con, "SELECT event_type, source FROM ledger_events WHERE run_id = 'terminal-injected'")
  testthat::expect_identical(ledger, data.frame(event_type = "CASHFLOW", source = "opening_position"))
  state <- ledgr:::ledgr_state_asof(con, "terminal-injected", 1000, terminal_outcome_day(3L), instrument_ids = "AAA")
  testthat::expect_equal(unname(state$positions[["AAA"]]), 2)
  testthat::expect_equal(state$cash, 1000)
  testthat::expect_identical(ledgr:::ledgr_lot_book_live_count(state$lot_state, 1L), 1L)
})

# Two durable runs on one snapshot.
# ledgr-test-profile: review
testthat::test_that("settlement evidence pre-empts a modeled lifetime terminal, and a refused scheduled settlement blocks the lifetime label", {
  ledgr_test_claim("LCL-0163", block = "LTB-0163", rule = "contract-availability-valuation", kind = "reference",
                   faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated", "disposition_skipped",
                              "drop_hold", "fault_before_append", "lifetime_after_blocked_scheduled",
                              "targets_wrong_refusal"))
  acquisition <- terminal_outcome_acquisition("AAA", 2L)
  snapshot <- terminal_outcome_snapshot(list(AAA = c(100, 90, 91)),
    lifetime = terminal_outcome_lifetime("AAA", 2L, "acquired"), corporate = acquisition)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  run <- function(default, run_id) {
    policy <- ledgr_corporate_actions(held_terminal_position = c(acquired = "write_off", default = default))
    bt <- ledgr_run(terminal_outcome_experiment(snapshot, policy = policy), run_id = run_id)
    on.exit(close(bt), add = TRUE)
    terminal_outcome_tables(bt)
  }
  # A declared loss default never applies to settlement evidence: the
  # acquisition settles at its evidenced mark; the write-off is never reached.
  tables <- run("write_off", "evidence-first")
  d <- terminal_outcome_dispositions(tables)
  testthat::expect_identical(tables$run$status, "DONE")
  testthat::expect_length(d, 1L)
  testthat::expect_identical(unlist(d[[1L]][c("source", "source_fact_id", "disposition_choice", "disposition_basis")], use.names = FALSE),
                             c("corporate_action_disposition", acquisition$rows$fact_id[[1L]], "last_permissible", "evidence"))
  testthat::expect_equal(d[[1L]]$price, 90)
  testthat::expect_equal(tail(tables$equity$equity, 1L), 1180)
  # A refused scheduled settlement stops the run typed; the label cannot dispose instead.
  tables <- run("refuse", "evidence-refused")
  testthat::expect_identical(c(tables$run$status, tables$completion$stop_reason), c("INCOMPLETE", "terminal_settlement_unsupported"))
  testthat::expect_length(terminal_outcome_dispositions(tables), 0L)
  testthat::expect_identical(nrow(tables$equity), 1L)
})

# Four durable runs on four snapshots.
# ledgr-test-profile: review
testthat::test_that("an unlabeled, unpriceable or never-marked terminal stops typed, and a known-inactive holding never keeps freezing", {
  ledgr_test_claim("LCL-0164", block = "LTB-0164", rule = "contract-availability-valuation", kind = "negative",
                   faults = c("batch_fault", "drop_hold", "fault_before_append", "marks_from_close",
                              "targets_wrong_refusal"))
  run <- function(closes, lifetime = NULL, valuation = ledgr_valuation_stale(1), run_id) {
    snapshot <- terminal_outcome_snapshot(closes, lifetime = lifetime)
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    bt <- ledgr_run(terminal_outcome_experiment(snapshot, valuation = valuation), run_id = run_id)
    on.exit(close(bt), add = TRUE, after = FALSE)
    tables <- terminal_outcome_tables(bt)
    tables$stop <- tables$diagnostics[tables$diagnostics$outcome %in% "stopped", , drop = FALSE]
    tables
  }
  unlabeled <- run(list(AAA = c(100, 102, 103)), terminal_outcome_lifetime("AAA", 2L, NA_character_), run_id = "terminal-unlabeled")
  testthat::expect_identical(c(unlabeled$run$status, unlabeled$completion$stop_reason), c("INCOMPLETE", "terminal_settlement_unsupported"))
  testthat::expect_identical(unlabeled$stop$reasons, "terminal_settlement_unsupported|terminal_label_missing")
  testthat::expect_identical(unlabeled$events$event_type, "CASHFLOW")
  testthat::expect_identical(nrow(unlabeled$equity), 1L)
  # An unlabeled terminal reached while frozen stops instead of freezing on.
  frozen <- run(list(AAA = c(100, NA, NA, NA, NA), CLK = rep(10, 5L)), terminal_outcome_lifetime("AAA", 4L, NA_character_),
                run_id = "terminal-unlabeled-frozen")
  aaa <- frozen$diagnostics[frozen$diagnostics$instrument_id %in% "AAA" & frozen$diagnostics$stage == "valuation", , drop = FALSE]
  testthat::expect_identical(c(frozen$run$status, frozen$completion$stop_reason), c("INCOMPLETE", "terminal_settlement_unsupported"))
  testthat::expect_identical(as.character(aaa$outcome), c("frozen", "stopped"))
  testthat::expect_identical(nrow(frozen$equity), 3L)
  # A choice that needs a qualifying mark stops typed when none exists.
  no_mark <- run(list(AAA = c(100, NA, 103)), terminal_outcome_lifetime("AAA", 2L, "bankruptcy"),
                 ledgr_valuation_stale(0, exhausted = "refuse"), "terminal-no-mark")
  testthat::expect_identical(c(no_mark$run$status, no_mark$completion$stop_reason), c("INCOMPLETE", "terminal_mark_unavailable"))
  testthat::expect_identical(no_mark$stop$reasons, "terminal_mark_unavailable|last_permissible")
  testthat::expect_identical(no_mark$events$event_type, "CASHFLOW")
  testthat::expect_identical(nrow(no_mark$equity), 1L)
  # A holding that never had any mark stops typed instead of failing.
  never <- run(list(AAA = rep(NA_real_, 3L), CLK = rep(10, 3L)), run_id = "never-priced")
  testthat::expect_identical(c(never$run$status, never$completion$stop_reason), c("INCOMPLETE", "valuation_horizon_exhausted"))
  testthat::expect_identical(never$events$event_type, "CASHFLOW")
  testthat::expect_true(all(is.na(never$equity$equity)))
})

# Two durable runs; one is the strategy's context read.
# ledgr-test-profile: review
testthat::test_that("a frozen holding is visible, restricted and carried at its frozen mark, and the helpers reserve it once", {
  ledgr_test_claim("LCL-0167", block = "LTB-0167", rule = "contract-availability-valuation", kind = "reference",
                   faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp",
                              "frozen_restriction_dropped", "marks_from_close", "reused_lookup", "targets_wrong_refusal"))
  snapshot <- terminal_outcome_snapshot(list(AAA = c(100, NA, NA, NA), BBB = c(50, 50, 50, 50)))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  seen <- new.env(parent = emptyenv())
  strategy <- function(ctx, params) {
    if (!identical(ctx$ts_utc, "2020-01-03T16:00:00Z")) return(ctx$hold())
    seen$aaa <- list(ctx$held[["AAA"]], ctx$position[["AAA"]], ctx$holding_value[["AAA"]], ctx$member[["AAA"]], ctx$buyable[["AAA"]])
    seen$tradable <- names(ctx$buyable)[ctx$buyable]
    seen$equity <- ctx$equity
    seen$target <- ledgr_target_rebalance(ctx, weights = c(BBB = 1), capital_base = "remaining_equity")
    seen$target
  }
  bt <- ledgr_run(terminal_outcome_experiment(snapshot, strategy = strategy), run_id = "frozen-context")
  availability <- as.data.frame(ledgr_results(bt, "availability"))
  testthat::expect_identical(terminal_outcome_tables(bt)$run$status, "DONE")
  close(bt)
  testthat::expect_equal(seen$aaa, list(TRUE, 2, 200, TRUE, FALSE), info = "held, position, value, member, buyable")
  testthat::expect_identical(seen$tradable, "BBB")
  frozen <- availability[availability$instrument_id == "AAA" &
    as.POSIXct(availability$ts_utc, tz = "UTC") == terminal_outcome_day(3L), , drop = FALSE]
  testthat::expect_identical(list(frozen$mark_source, frozen$mark_age, frozen$target_restricted, frozen$target_restriction_reason,
                                  frozen$priced), list("frozen_close", 2L, TRUE, "valuation_frozen", TRUE))
  # Equity includes the frozen value; the helper reserves it once.
  testthat::expect_equal(seen$equity, 1200)
  testthat::expect_equal(unclass(seen$target)[c("AAA", "BBB")], c(AAA = 2, BBB = (1200 - 200) / 50))
  increase <- function(ctx, params) {
    target <- ctx$hold()
    if (identical(ctx$ts_utc, "2020-01-03T16:00:00Z")) target[["AAA"]] <- 3
    target
  }
  testthat::expect_error(ledgr_run(terminal_outcome_experiment(snapshot, strategy = increase), run_id = "frozen-increase"),
                         class = "ledgr_restricted_target")
})

# Nine durable runs on two snapshots.
# ledgr-test-profile: review
testthat::test_that("a terminal reached while frozen resolves its exact label or the frozen fallback, with settlement evidence still first", {
  ledgr_test_claim("LCL-0168", block = "LTB-0168", rule = "contract-availability-valuation", kind = "reference",
                   faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated", "context_lost_at_growth",
                              "disposition_skipped", "drop_hold", "fault_before_append", "lifetime_after_blocked_scheduled",
                              "marks_from_close", "targets_wrong_refusal"))
  closes <- list(AAA = c(100, NA, NA, NA, NA), CLK = rep(10, 5L))
  label_fact <- terminal_outcome_lifetime("AAA", 4L, "bankruptcy")
  frozen <- terminal_outcome_snapshot(closes, lifetime = label_fact)
  on.exit(ledgr_snapshot_close(frozen), add = TRUE)
  acquisition <- terminal_outcome_acquisition("AAA", 4L)
  evidence <- terminal_outcome_snapshot(closes, lifetime = label_fact, corporate = acquisition)
  on.exit(ledgr_snapshot_close(evidence), add = TRUE)
  ids <- ledgr:::ledgr_corporate_action_policy_ids()
  fallback <- function(choice) ids$frozen_terminal_position[[choice]]
  heldid <- function(choice) ids$held_terminal_position[[choice]]
  held <- function(..., frozen = NULL, haircut = NULL) {
    do.call(ledgr_corporate_actions, c(list(held_terminal_position = c(...)),
      Filter(Negate(is.null), list(frozen_terminal_position = frozen, haircut = haircut))))
  }
  fact <- acquisition$rows$fact_id[[1L]]
  cases <- list(
    research = list(ledgr_corporate_actions_research(), 0, "write_off", "frozen_fallback", fallback("write_off")),
    frozen_last_mark = list(ledgr_corporate_actions(frozen_terminal_position = "last_mark"), 100, "last_mark", "frozen_fallback",
                            fallback("last_mark")),
    haircut_falls_back = list(held(default = "haircut", haircut = 0.5), 0, "write_off", "frozen_fallback", fallback("write_off")),
    label_last_mark = list(held(bankruptcy = "last_mark", default = "last_permissible"), 100, "last_mark", "label", heldid("last_mark")),
    label_write_off = list(held(bankruptcy = "write_off", default = "last_permissible", frozen = "last_mark"), 0, "write_off",
                           "label", heldid("write_off")),
    frozen_refuse = list(ledgr_corporate_actions(frozen_terminal_position = "refuse"),
                         reasons = "terminal_settlement_unsupported|frozen_terminal_refuse"),
    evidence = list(ledgr_corporate_actions_research(), 100, "last_permissible", "evidence", heldid("last_permissible"), evidence = TRUE),
    evidence_loss_default = list(held(bankruptcy = "write_off", default = "haircut", haircut = 0.5), 100, "last_permissible",
                                 "evidence", heldid("last_permissible"), evidence = TRUE),
    evidence_refused = list(held(bankruptcy = "write_off", default = "refuse"), reasons = "terminal_settlement_unsupported",
                            evidence = TRUE))
  for (name in names(cases)) {
    case <- cases[[name]]
    bt <- ledgr_run(terminal_outcome_experiment(if (isTRUE(case$evidence)) evidence else frozen, policy = case[[1L]]),
                    run_id = paste0("frozen-terminal-", name))
    tables <- terminal_outcome_tables(bt)
    close(bt)
    d <- terminal_outcome_dispositions(tables)
    valuation <- tables$diagnostics[tables$diagnostics$stage == "valuation", , drop = FALSE]
    testthat::expect_identical(valuation$outcome[[1L]], "frozen", info = name)
    testthat::expect_identical(as.POSIXct(valuation$ts_utc[[1L]], tz = "UTC"), terminal_outcome_day(3L), info = name)
    if (!is.null(case$reasons)) {
      stop_row <- tables$diagnostics[tables$diagnostics$outcome == "stopped", , drop = FALSE]
      testthat::expect_identical(c(tables$run$status, stop_row$reasons), c("INCOMPLETE", case$reasons), info = name)
      testthat::expect_length(d, 0L)
      testthat::expect_identical(nrow(tables$equity), 3L, info = name)
      next
    }
    testthat::expect_identical(tables$run$status, "DONE", info = name)
    testthat::expect_length(d, 1L)
    d <- d[[1L]]
    testthat::expect_identical(d$ts_utc, terminal_outcome_day(4L), info = name)
    testthat::expect_identical(d$source, if (isTRUE(case$evidence)) "corporate_action_disposition" else "lifetime_terminal_disposition",
                               info = name)
    if (isTRUE(case$evidence)) testthat::expect_identical(d$source_fact_id, fact, info = name)
    testthat::expect_identical(c(d$disposition_choice, d$disposition_basis, d$disposition_policy_id),
                               c(case[[3L]], case[[4L]], unname(case[[5L]])), info = name)
    testthat::expect_equal(c(d$price, d$realized_model_pnl, d$affected_marked_exposure),
                           c(case[[2L]], 2 * (case[[2L]] - 100), 200), info = name)
    testthat::expect_equal(tables$equity$equity, c(rep(1200, 3L), rep(1000 + 2 * case[[2L]], 2L)), info = name)
  }
})

# An uninterrupted run, an interrupted attempt and its restart, a reopen and a sweep.
# ledgr-test-profile: review
testthat::test_that("memory, durable reopen and an interrupted restart agree across a freeze, a frozen terminal and a resumed exit, in their tables and reports", {
  ledgr_test_claim("LCL-0169", block = "LTB-0169", rule = "contract-availability-valuation", kind = "reference",
                   faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated", "context_lost_at_growth",
                              "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp",
                              "marks_from_close", "targets_wrong_refusal"))
  snapshot <- terminal_outcome_snapshot(list(AAA = c(100, NA, NA, NA, 90, 91), BBB = c(50, NA, NA, NA, NA, NA), CLK = rep(10, 6L)),
                                        lifetime = terminal_outcome_lifetime("BBB", 5L, "bankruptcy"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    if (isTRUE(getOption("ledgr.test.fin_interrupt")) && identical(ctx$ts_utc, "2020-01-03T16:00:00Z")) rlang::interrupt()
    target <- ctx$hold()
    if (ctx$ts_utc >= "2020-01-03T16:00:00Z" && "AAA" %in% names(target)) target[["AAA"]] <- 0
    target
  }
  exp <- terminal_outcome_experiment(snapshot, strategy = strategy, positions = c(AAA = 2, BBB = 4))
  reports <- function(bt) {
    corporate <- ledgr_corporate_action_summary(bt)
    valuation <- ledgr_valuation_summary(bt)
    outcomes <- corporate$terminal_outcomes
    outcomes$source_fact_id <- NULL
    list(valuation = valuation, outcomes = outcomes, warning = ledgr:::ledgr_result_assumption_warning(valuation, corporate))
  }
  straight <- ledgr_run(exp, params = list(interrupt = FALSE), run_id = "parity-straight")
  s <- terminal_outcome_tables(straight)
  straight_equity <- ledgr_results(straight, "equity")
  straight_fills <- ledgr_run_fills(straight)
  memory <- reports(straight)
  close(straight)
  first <- withr::with_options(list(ledgr.test.fin_interrupt = TRUE),
    tryCatch(ledgr_run(exp, params = list(interrupt = TRUE), run_id = "parity-resumed"), interrupt = identity))
  testthat::expect_s3_class(first, "interrupt")
  resumed_bt <- ledgr_run(exp, params = list(interrupt = TRUE), run_id = "parity-resumed")
  r <- terminal_outcome_tables(resumed_bt)
  resumed <- reports(resumed_bt)
  close(resumed_bt)
  # Freeze entry, a frozen terminal write-off of BBB and AAA's persistent exit
  # at its resumption bar.
  d <- terminal_outcome_dispositions(s)
  testthat::expect_length(d, 1L)
  testthat::expect_identical(c(d[[1L]]$instrument_id, d[[1L]]$disposition_basis), c("BBB", "frozen_fallback"))
  testthat::expect_equal(straight_fills$price, 90)
  testthat::expect_equal(tail(s$equity$equity, 1L), 1000 + 2 * 90)
  for (part in c("events", "equity", "diagnostics", "completion")) {
    testthat::expect_identical(fin_strip(r[[part]]), fin_strip(s[[part]]), info = paste("the restart reproduces", part))
  }
  reopened <- ledgr_run_open(snapshot, "parity-straight")
  on.exit(close(reopened), add = TRUE)
  testthat::expect_identical(ledgr_results(reopened, "equity"), straight_equity)
  testthat::expect_identical(ledgr_run_fills(reopened), straight_fills)
  opened <- ledgr_test_open_duckdb(snapshot$db_path)
  end_state <- ledgr:::ledgr_state_asof(opened$con, "parity-straight", 1000, terminal_outcome_day(6L), instrument_ids = c("AAA", "BBB", "CLK"))
  ledgr_test_close_duckdb(opened$con, opened$drv)
  testthat::expect_equal(c(unname(end_state$positions[c("AAA", "BBB")]), end_state$cash), c(0, 0, 1180))
  # The reports agree from memory, the reopened run and the restart.
  testthat::expect_identical(memory$valuation$valuation_state, "frozen")
  testthat::expect_identical(memory$outcomes$assumption_label, "default: assumed worthless")
  testthat::expect_true(length(memory$warning) > 0L)
  testthat::expect_identical(reports(reopened), memory)
  testthat::expect_identical(resumed, memory)
  # The in-memory sweep fold reaches the same final equity and return path.
  sweep <- ledgr_sweep(exp, ledgr_grid_named(one = list(strategy = list(interrupt = FALSE))), retain = ledgr_sweep_retention("completed"))
  testthat::expect_identical(as.character(sweep$status), "DONE")
  testthat::expect_equal(sweep$final_equity, tail(s$equity$equity, 1L))
  returns <- ledgr_sweep_returns(sweep)
  testthat::expect_identical(as.numeric(as.POSIXct(returns$ts_utc, tz = "UTC")), as.numeric(as.POSIXct(s$equity$ts_utc, tz = "UTC")))
  testthat::expect_equal(returns$equity, s$equity$equity)
})

# Two durable runs on two snapshots.
# ledgr-test-profile: review
testthat::test_that("terminal outcomes reconcile to their DISPOSITION events and name their assumption before any metric", {
  ledgr_test_claim("LCL-0172", block = "LTB-0172", rule = "contract-result-corporate-actions", kind = "reference",
                   faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated", "context_lost_at_growth",
                              "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp",
                              "marks_from_close", "reused_lookup", "targets_wrong_refusal"))
  lifetime <- ledgr_facts_lifetime(data.frame(instrument_id = c("AAA", "BBB"), effective_from = terminal_outcome_day(4L),
    knowledge_time = terminal_outcome_day(4L) - 1, assertion = "known_inactive", terminal_event = c("bankruptcy", "merger")))
  snapshot <- terminal_outcome_snapshot(list(AAA = c(100, NA, NA, NA, NA), BBB = rep(50, 5L)), lifetime = lifetime)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  policy <- ledgr_corporate_actions(held_terminal_position = c(merger = "last_mark", default = "last_permissible"))
  bt <- ledgr_run(terminal_outcome_experiment(snapshot, policy = policy, positions = c(AAA = 2, BBB = 4)), run_id = "terminal-reporting")
  on.exit(close(bt), add = TRUE)
  summary <- ledgr_corporate_action_summary(bt)
  outcomes <- summary$terminal_outcomes
  testthat::expect_identical(summary$corporate_action_fidelity, "modeled")
  testthat::expect_identical(as.list(outcomes[c("instrument_id", "source", "terminal_event", "matched_label", "choice", "assumption",
                                                "assumption_label")]),
    list(instrument_id = c("AAA", "BBB"), source = rep("lifetime_terminal", 2L), terminal_event = c("bankruptcy", "merger"),
         matched_label = c("default", "merger"), choice = c("write_off", "last_mark"), assumption = c("default", "declared"),
         assumption_label = c("default: assumed worthless", "declared: last observed mark")))
  testthat::expect_equal(c(outcomes$proceeds, outcomes$realized_model_pnl), c(0, 200, -200, -200))
  testthat::expect_identical(c(summary$choice_counts[["frozen_terminal_position.write_off"]],
                               summary$choice_counts[["held_terminal_position.last_mark"]], summary$positions_disposed), c(1L, 1L, 2L))
  testthat::expect_equal(summary$modeled_terminal_proceeds, 200)
  # The summary reconciles exactly to the persisted DISPOSITION events.
  events <- terminal_outcome_tables(bt)$events
  events <- events[events$event_type == "DISPOSITION", , drop = FALSE]
  testthat::expect_identical(as.character(events$instrument_id), outcomes$instrument_id)
  testthat::expect_equal(c(as.numeric(events$price), as.numeric(events$qty)), c(outcomes$price, outcomes$quantity))
  # One warning, before any metric, names each assumption and its argument.
  warning_line <- "WARNING: this result relies on declared valuation or terminal assumptions."
  printed <- utils::capture.output(print(bt))
  testthat::expect_length(which(printed == warning_line), 1L)
  testthat::expect_lt(which(printed == warning_line), grep("^Final Equity:", printed))
  testthat::expect_true(all(c("  Assumed terminal outcomes: 2.",
    "    AAA 2020-01-04: default: assumed worthless (frozen_terminal_position = \"write_off\", the research default).",
    "    BBB 2020-01-04: declared: last observed mark (held_terminal_position[\"merger\"] = \"last_mark\").") %in% printed))
  detailed <- utils::capture.output(summary(bt))
  testthat::expect_lt(which(detailed == warning_line), which(detailed == "Performance Metrics:"))
  testthat::expect_true("    AAA 2020-01-04: default: assumed worthless, proceeds 0 (label bankruptcy)" %in% detailed)
  # A terminal position bought by an ordinary fill has no opening row and no
  # corporate parent; the summary and print replay still consume its disposition.
  filled_snapshot <- terminal_outcome_snapshot(list(AAA = rep(100, 5L)), lifetime = terminal_outcome_lifetime("AAA", 4L))
  on.exit(ledgr_snapshot_close(filled_snapshot), add = TRUE)
  buy_two <- function(ctx, params) {
    target <- ctx$flat()
    if (isTRUE(ctx$buyable[["AAA"]])) target[["AAA"]] <- 2
    target
  }
  filled <- ledgr_run(terminal_outcome_experiment(filled_snapshot, strategy = buy_two, positions = NULL,
    policy = ledgr_corporate_actions(held_terminal_position = "last_mark")), run_id = "terminal-reporting-fill-acquired")
  on.exit(close(filled), add = TRUE)
  testthat::expect_true(all(c("FILL", "DISPOSITION") %in% terminal_outcome_tables(filled)$events$event_type))
  testthat::expect_identical(ledgr_corporate_action_summary(filled)$positions_disposed, 1L)
  testthat::expect_no_error(utils::capture.output(print(filled)))
})

# Three durable runs on two snapshots and an interrupted attempt.
# ledgr-test-profile: review
testthat::test_that("valuation evidence matches a pulse-level oracle, frozen holdings move independently, and the frozen-worthless bound leaves metrics unchanged", {
  ledgr_test_claim("LCL-0173", block = "LTB-0173", rule = "contract-result-completion-and-valuation", kind = "reference",
                   faults = c("batch_fault", "context_lost_at_growth", "drop_hold", "fault_before_append", "mark_metadata",
                              "marks_from_close", "targets_wrong_refusal"))
  snapshot <- terminal_outcome_snapshot(list(AAA = c(100, NA, NA, NA, 90, 91, 92), BBB = c(50, 51, NA, NA, NA, NA, NA),
                                             CLK = rep(10, 7L)))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr_run(terminal_outcome_experiment(snapshot, positions = c(AAA = 2, BBB = 4)), run_id = "valuation-oracle")
  on.exit(close(bt), add = TRUE)
  # The oracle, from the fixture with max_sessions = 1: AAA is stale on day 2,
  # frozen on days 3-4 and current from day 5; BBB is stale on day 3 and
  # frozen on days 4-7 at its day-2 close of 51.
  equity <- c(1400, 1404, 1404, 1404, 1384, 1386, 1388)
  frozen_gross <- c(0, 0, 200, 404, 204, 204, 204)
  tables <- terminal_outcome_tables(bt)
  testthat::expect_equal(tables$equity$equity, equity)
  valuation <- tables$diagnostics[tables$diagnostics$stage == "valuation", , drop = FALSE]
  testthat::expect_identical(list(valuation$instrument_id, valuation$outcome, as.POSIXct(valuation$ts_utc, tz = "UTC")),
                             list(c("AAA", "BBB", "AAA"), c("frozen", "frozen", "exited"), terminal_outcome_day(3:5)),
                             info = "each holding enters and leaves its freeze on its own sessions")
  observed <- ledgr_valuation_summary(bt)
  testthat::expect_identical(observed$valuation_state, "frozen")
  testthat::expect_identical(unlist(observed[c("stale_instrument_sessions", "stale_instruments", "longest_stale_age",
    "frozen_instrument_sessions", "frozen_instruments", "longest_freeze_sessions", "frozen_at_end_count")], use.names = FALSE),
    c(2L, 2L, 1L, 6L, 2L, 4L, 1L))
  testthat::expect_equal(unlist(observed[c("max_frozen_gross_value", "max_frozen_equity_weight", "frozen_at_end_value",
    "frozen_at_end_weight", "total_return", "total_return_if_frozen_worthless")], use.names = FALSE),
    c(max(frozen_gross), max(frozen_gross / equity), 204, 204 / 1388, 1388 / 1400 - 1, (1388 - 204) / 1400 - 1))
  testthat::expect_equal(ledgr_compute_metrics(bt)$total_return, 1388 / 1400 - 1, info = "the bound never alters the metrics")
  testthat::expect_identical(ledgr:::ledgr_valuation_headline(observed),
    "Valuation: FROZEN - 2 holdings frozen (longest 4 sessions, max 404 or 28.77% of equity); 1 still frozen at end worth 204")
  testthat::expect_identical(ledgr:::ledgr_result_assumption_warning(observed, ledgr_corporate_action_summary(bt)), c(
    "WARNING: this result relies on declared valuation or terminal assumptions.",
    "  Frozen valuation: 2 holdings carried at the last close beyond max_sessions = 1 for 6 instrument-sessions (exhausted = \"freeze\", the default).",
    "  Still frozen at end: 1 holding worth 204 (14.70% of final equity); total return if worthless: -15.43%."))

  # BBB regains a close of 40 on day 7: AAA leaves its freeze on day 5 and BBB
  # on day 7, each on its own session, and an attempt interrupted on day 4
  # restarts to the same events, equity and diagnostics.
  regain <- terminal_outcome_snapshot(list(AAA = c(100, NA, NA, NA, 90, 91, 92), BBB = c(50, 51, NA, NA, NA, NA, 40),
                                           CLK = rep(10, 7L)))
  on.exit(ledgr_snapshot_close(regain), add = TRUE)
  interrupting <- function(ctx, params) {
    if (isTRUE(getOption("ledgr.test.fin_regain_interrupt")) && identical(ctx$ts_utc, "2020-01-04T16:00:00Z")) rlang::interrupt()
    ctx$hold()
  }
  exp <- terminal_outcome_experiment(regain, strategy = interrupting, positions = c(AAA = 2, BBB = 4))
  straight <- ledgr_run(exp, run_id = "freeze-straight")
  s <- terminal_outcome_tables(straight)
  close(straight)
  valuation <- s$diagnostics[s$diagnostics$stage == "valuation", , drop = FALSE]
  testthat::expect_identical(list(valuation$instrument_id, valuation$outcome, as.POSIXct(valuation$ts_utc, tz = "UTC")),
                             list(c("AAA", "BBB", "AAA", "BBB"), c("frozen", "frozen", "exited", "exited"), terminal_outcome_day(c(3L, 4L, 5L, 7L))))
  # Day 7 marks BBB at 40: 1000 cash + 2 * 92 + 4 * 40.
  testthat::expect_equal(s$equity$equity, c(1400, 1404, 1404, 1404, 1384, 1386, 1344))
  first <- withr::with_options(list(ledgr.test.fin_regain_interrupt = TRUE),
                               tryCatch(ledgr_run(exp, run_id = "freeze-resumed"), interrupt = identity))
  testthat::expect_s3_class(first, "interrupt")
  testthat::expect_identical(ledgr_run_info(regain, "freeze-resumed")$status, "FAILED")
  resumed <- ledgr_run(exp, run_id = "freeze-resumed")
  r <- terminal_outcome_tables(resumed)
  close(resumed)
  strip <- function(x) {
    x$run_id <- NULL
    x$event_id <- NULL
    rownames(x) <- NULL
    x
  }
  for (part in c("events", "equity", "diagnostics")) {
    testthat::expect_identical(strip(r[[part]]), strip(s[[part]]), info = paste("a restart reproduces the", part))
  }
  testthat::expect_identical(r$run$status, "DONE")
})

# Six durable runs and a bar-native run.
# ledgr-test-profile: review
testthat::test_that("the assumption warning has no materiality threshold, a stopped run's STOPPED headline replaces every mark headline, and clean runs show neither", {
  ledgr_test_claim("LCL-0174", block = "LTB-0174", rule = "contract-result-completion-and-valuation", kind = "negative",
                   faults = c("batch_fault", "captured_row_duplicated", "cost_columns_short", "drop_hold",
                              "fault_before_append", "fill_price_ulp", "marks_from_close", "sizing_skip_recorded",
                              "targets_wrong_refusal"))
  warning_line <- "WARNING: this result relies on declared valuation or terminal assumptions."
  lines_of <- function(run, method) gsub("[ \t]+$", "", utils::capture.output(method(run)))
  run_lines <- function(experiment, run_id) {
    bt <- ledgr_run(experiment, run_id = run_id)
    on.exit(close(bt), add = TRUE)
    list(print = lines_of(bt, print), summary = lines_of(bt, summary), valuation = ledgr_valuation_summary(bt))
  }
  snapshot <- function(...) {
    s <- terminal_outcome_snapshot(...)
    withr::defer(ledgr_snapshot_close(s), envir = parent.frame())
    s
  }
  expect_stopped <- function(run, reason, day) {
    expected <- sprintf("Valuation: STOPPED - 1 holding without a permissible mark at %sT16:00:00Z (AAA); the run is INCOMPLETE (%s)",
                        day, reason)
    for (output in run[c("print", "summary")]) {
      testthat::expect_true(expected %in% output, info = reason)
      testthat::expect_false(any(grepl("Valuation: (CURRENT|STALE|FROZEN)", output)), info = reason)
    }
    testthat::expect_identical(c(run$valuation$valuation_stop_reason, run$valuation$valuation_stop_instruments), c(reason, "AAA"))
  }
  # A tiny frozen holding still warns.
  tiny <- snapshot(list(AAA = c(100, NA, NA, NA), CLK = rep(10, 4L)))
  tiny_run <- run_lines(ledgr_experiment(tiny, function(ctx, params) ctx$hold(),
    opening = ledgr_opening(cash = 1e7, positions = c(AAA = 1), cost_basis = c(AAA = 100)),
    valuation_policy = ledgr_valuation_stale(1), cost_model = ledgr_cost_zero()), "tiny-freeze")
  testthat::expect_lt(tiny_run$valuation$max_frozen_equity_weight, 1e-4)
  testthat::expect_true(warning_line %in% tiny_run$print)
  # A refusing horizon stops without frozen exposure or the warning, under a STOPPED headline.
  refused <- run_lines(terminal_outcome_experiment(tiny, valuation = ledgr_valuation_stale(1, exhausted = "refuse")), "refused-exhaustion")
  testthat::expect_identical(refused$valuation$frozen_instrument_sessions, 0L)
  testthat::expect_identical(refused$valuation$valuation_state, "stale")
  testthat::expect_false(warning_line %in% refused$print)
  expect_stopped(refused, "valuation_horizon_exhausted", "2020-01-03")
  never <- run_lines(terminal_outcome_experiment(snapshot(list(AAA = rep(NA_real_, 3L), CLK = rep(10, 3L)))), "headline-unpriced")
  expect_stopped(never, "valuation_horizon_exhausted", "2020-01-01")
  no_mark <- snapshot(list(AAA = c(100, NA, 103)), lifetime = terminal_outcome_lifetime("AAA", 2L, "bankruptcy"))
  expect_stopped(run_lines(terminal_outcome_experiment(no_mark, valuation = ledgr_valuation_stale(0L, exhausted = "refuse")),
                           "headline-terminal"), "terminal_mark_unavailable", "2020-01-02")
  # A clean availability run reports current valuation, no warning and no STOPPED headline.
  clean <- run_lines(terminal_outcome_experiment(snapshot(list(AAA = c(100, 101, 102)))), "clean-availability")
  testthat::expect_true("Valuation: CURRENT - every held mark was a current close" %in% clean$print)
  testthat::expect_false(warning_line %in% clean$print)
  testthat::expect_false(any(grepl("STOPPED", clean$print)))
  # Settlement evidence is not an assumption and does not warn.
  evidence <- snapshot(list(AAA = c(100, 90, 91)), corporate = terminal_outcome_acquisition("AAA", 2L))
  testthat::expect_false(warning_line %in% run_lines(terminal_outcome_experiment(evidence), "evidence-only")$print)
  # A bar-native run has no valuation policy, headline or warning.
  bars <- data.frame(ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * 0:2, instrument_id = "AAA", open = 100:102,
                     high = 101:103, low = 99:101, close = 100:102, volume = 1000)
  dense <- ledgr_test_run(data = bars, strategy = function(ctx, params) {
    target <- ctx$flat()
    target["AAA"] <- 1
    target
  }, initial_cash = 1000, cost_model = ledgr_cost_zero())
  on.exit(close(dense), add = TRUE)
  dense_print <- utils::capture.output(print(dense))
  testthat::expect_identical(ledgr_valuation_summary(dense)$valuation_state, "not_applicable")
  testthat::expect_false(any(grepl("^Valuation", dense_print)) || warning_line %in% dense_print)
  testthat::expect_false(any(grepl("^Valuation Evidence", utils::capture.output(summary(dense)))))
})

# One durable run whose store is then edited directly.
# ledgr-test-profile: review
testthat::test_that("run readers retain disposition fields first present after the hundredth event and its non-midnight mark source", {
  ledgr_test_claim("LCL-0542", block = "LTB-0553", rule = "contract-result-read-surfaces", kind = "reference",
                   faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated", "disposition_skipped",
                              "drop_hold", "fault_before_append", "targets_wrong_refusal"),
                   defect = "a JSON schema probe of the first 100 rows dropped fields first present later")
  snapshot <- terminal_outcome_snapshot(list(AAA = c(100, 90, 91)), corporate = terminal_outcome_acquisition("AAA", 2L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  bt <- ledgr_run(terminal_outcome_experiment(snapshot, positions = c(AAA = 2)), run_id = "late-disposition-schema-probe")
  on.exit(close(bt), add = TRUE, after = FALSE)
  con <- ledgr:::ledgr_snapshot_connection(snapshot)$con
  disposition <- DBI::dbGetQuery(con, paste("SELECT event_seq, ts_utc, mark_source_ts_utc FROM ledger_events",
    "WHERE run_id = ? AND event_type = 'DISPOSITION'"), params = list(bt$run_id))
  testthat::expect_identical(nrow(disposition), 1L)
  testthat::expect_identical(format(disposition$mark_source_ts_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), "2020-01-02T16:00:00Z")
  testthat::expect_identical(as.numeric(disposition$mark_source_ts_utc), as.numeric(disposition$ts_utc))
  readers <- function() {
    testthat::expect_no_error(ledgr_run_info(snapshot, bt$run_id))
    testthat::expect_no_error(ledgr_corporate_action_summary(bt))
    testthat::expect_no_error(ledgr_compute_metrics(bt))
  }
  readers()
  # Moves the disposition after a hundred valid zero-effect cash events.
  DBI::dbExecute(con, "UPDATE ledger_events SET event_seq = 102 WHERE run_id = ? AND event_seq = ?",
                 params = list(bt$run_id, disposition$event_seq[[1L]]))
  DBI::dbAppendTable(con, "ledger_events", ledgr:::ledgr_accounting_rows(
    event_id = paste0("late-probe-event-", 2:101), run_id = bt$run_id,
    ts_utc = as.POSIXct(rep("2020-01-01 16:00:00", 100L), tz = "UTC"), event_type = "CASHFLOW", instrument_id = "AAA",
    side = NA_character_, qty = NA_real_, price = NA_real_, fee = 0, cash_delta = 0, position_delta = 0,
    source = "corporate_action_cash", source_fact_id = paste0("late-probe-cash-", 2:101), entitled_quantity = 0,
    gross_cash_per_parent_unit = 1, amount_policy_id = "amount-policy", posting_policy_id = "posting-policy",
    late_arrival = FALSE, affected_marked_exposure = 0, event_seq = 2:101))
  readers()
})

# Terminal and valuation policy identity, as one record hashes them.
fin_policy_hash <- function(policy) {
  ledgr:::config_hash(list(corporate_actions = ledgr:::ledgr_corporate_action_policy_identity(policy),
    data = list(source = "snapshot", snapshot_hash = "test-hash"), identity_rule_version = 6L,
    history = ledgr:::ledgr_history_policy_identity(ledgr_history_policy()), risk_chain = ledgr:::ledgr_config_risk_identity()))
}
# The schema-1 policy blocks of the reviewed run fixture in
# fixtures/availability-v0-2-0-1/identity.csv.
fin_schema1_blocks <- function() {
  identity <- utils::read.csv(testthat::test_path("fixtures", "availability-v0-2-0-1", "identity.csv"), colClasses = "character")
  config <- ledgr:::ledgr_json_read_config(identity$config_json[[1L]])
  list(corporate_actions = config$corporate_actions, valuation_policy = config$availability$valuation_policy)
}

# Review profile by maintainer decision (2026-12-02); the cash-policy and
# valuation-exhaustion records are checked fast below (LTB-0032, LTB-0159).
# ledgr-test-profile: review
testthat::test_that("the corporate-action terminal policy is closed, versioned and identity-complete under schema 2", {
  ledgr_test_claim("LCL-0158", block = "LTB-0158", rule = "contract-config-policies", kind = "reference")
  map <- c(bankruptcy = "write_off", acquired = "haircut", default = "last_permissible")
  policy <- ledgr_corporate_actions(held_terminal_position = map, haircut = 0.25)
  testthat::expect_identical(policy, ledgr_corporate_actions(held_terminal_position = map, haircut = 0.25))
  testthat::expect_identical(list(policy$policy_schema_version, policy$held_terminal_position, policy$haircut), list(2L, map, 0.25))
  identity <- ledgr:::ledgr_corporate_action_policy_identity(policy)
  testthat::expect_identical(identity$held_terminal_position, list(labels = c("bankruptcy", "acquired", "default"),
    policy_ids = sprintf("ledgr.corporate_action.held_terminal_position.%s.v002", c("write_off", "haircut", "last_permissible"))))
  testthat::expect_identical(identity$haircut_fraction, 0.25)
  # One choice is the map with only its default entry.
  testthat::expect_identical(ledgr_corporate_actions(held_terminal_position = "write_off"),
                             ledgr_corporate_actions(held_terminal_position = c(default = "write_off")))
  # Exact sealed labels resolve byte for byte; anything else takes default.
  testthat::expect_identical(unname(ledgr:::ledgr_corporate_action_resolve_terminal(policy$held_terminal_position,
      c("bankruptcy", "Bankruptcy", " bankruptcy", "acquired", "merger", NA, ""))),
    c("write_off", "last_permissible", "last_permissible", "haircut", "last_permissible", "last_permissible", "last_permissible"))
  # Label text, label order, choice, haircut and frozen fallback move
  # identity; haircut identity is numeric.
  research <- ledgr_corporate_actions_research()
  variants <- list(
    ledgr_corporate_actions(held_terminal_position = c(Bankruptcy = "write_off", acquired = "haircut", default = "last_permissible"),
                            haircut = 0.25),
    ledgr_corporate_actions(held_terminal_position = map[c(2L, 1L, 3L)], haircut = 0.25),
    ledgr_corporate_actions(held_terminal_position = map[c(3L, 1L, 2L)], haircut = 0.25),
    ledgr_corporate_actions(held_terminal_position = c(bankruptcy = "last_mark", acquired = "haircut", default = "last_permissible"),
                            haircut = 0.25),
    ledgr_corporate_actions(held_terminal_position = map, haircut = 0.5),
    ledgr_corporate_actions(held_terminal_position = map, haircut = 0.25, frozen_terminal_position = "last_mark"))
  hashes <- vapply(variants, fin_policy_hash, character(1))
  testthat::expect_true(all(hashes != fin_policy_hash(policy)) && !anyDuplicated(hashes))
  testthat::expect_identical(fin_policy_hash(ledgr_corporate_actions(held_terminal_position = "haircut", haircut = 1L)),
                             fin_policy_hash(ledgr_corporate_actions(held_terminal_position = "haircut", haircut = 1)))
  # Stored identity round-trips through canonical JSON as schema 2.
  stored <- ledgr:::ledgr_json_read_config(canonical_json(identity))
  testthat::expect_identical(ledgr:::ledgr_corporate_action_identity_schema(stored), 2L)
  testthat::expect_identical(ledgr:::ledgr_corporate_action_policy_from_identity(stored), policy)
  # Malformed shapes refuse with the policy class.
  invalid <- list(
    list(held_terminal_position = c(a = "write_off", a = "last_mark", default = "refuse")),
    list(held_terminal_position = c(bankruptcy = "write_off")),
    list(held_terminal_position = c(bankruptcy = "write_off", Default = "last_mark")),
    list(held_terminal_position = c(default = "zero")), list(held_terminal_position = "writeoff"),
    list(held_terminal_position = c(default = "write-off")), list(held_terminal_position = "Write_off"),
    list(held_terminal_position = c("write_off", "last_mark")), list(held_terminal_position = c("write_off", default = "last_mark")),
    list(held_terminal_position = stats::setNames(c("write_off", "last_mark"), c(NA, "default"))),
    list(held_terminal_position = list(default = "write_off")), list(held_terminal_position = character()),
    list(held_terminal_position = NA_character_), list(held_terminal_position = "haircut"),
    list(held_terminal_position = "haircut", haircut = NA_real_), list(held_terminal_position = "haircut", haircut = Inf),
    list(held_terminal_position = "haircut", haircut = -0.01), list(held_terminal_position = "haircut", haircut = 1.01),
    list(held_terminal_position = "haircut", haircut = c(0.1, 0.2)), list(held_terminal_position = "haircut", haircut = "0.1"),
    list(held_terminal_position = "write_off", haircut = 0.1), list(frozen_terminal_position = "haircut"),
    list(frozen_terminal_position = "last_permissible"), list(frozen_terminal_position = c(default = "write_off")))
  for (i in seq_along(invalid)) {
    testthat::expect_error(do.call(ledgr_corporate_actions, invalid[[i]]), class = "ledgr_invalid_corporate_action_policy", info = i)
  }
  testthat::expect_identical(c(ledgr_corporate_actions(held_terminal_position = "haircut", haircut = 0)$haircut,
                               ledgr_corporate_actions(held_terminal_position = "haircut", haircut = 1)$haircut), c(0, 1))
  for (tamper in list(function(p) {
    p$haircut <- 0.3
    p
  },
                      function(p) {
                        p$identity$held_terminal_position$labels <- c("acquired", "bankruptcy", "default")
                        p
                      })) {
    testthat::expect_error(ledgr:::ledgr_validate_corporate_action_policy(tamper(policy)), class = "ledgr_invalid_corporate_action_policy")
  }
  ids <- ledgr:::ledgr_corporate_action_policy_ids()$held_terminal_position
  testthat::expect_identical(names(ids), c("last_permissible", "last_mark", "haircut", "write_off", "refuse"))
  testthat::expect_identical(unname(ids), sprintf("ledgr.corporate_action.held_terminal_position.%s.v002", names(ids)))
  testthat::expect_false(exists("ledgr_corporate_action_policy_ids_v1", envir = asNamespace("ledgr"), inherits = FALSE))
  # Only the current corporate-action identity is accepted.
  schema1 <- fin_schema1_blocks()
  testthat::expect_identical(schema1$corporate_actions$policy_schema_version, 1L)
  relabeled <- schema1$corporate_actions
  relabeled$policy_schema_version <- 2L
  mixed <- identity
  mixed$held_terminal_position$policy_ids[[3L]] <- "ledgr.corporate_action.held_terminal_position.last_permissible.v001"
  extra <- identity
  extra$unused <- "x"
  stray <- ledgr:::ledgr_corporate_action_policy_identity(research)
  stray$haircut_fraction <- 0.1
  for (bad in list(schema1$corporate_actions, relabeled, mixed, extra, stray)) {
    testthat::expect_error(ledgr:::ledgr_corporate_action_identity_schema(bad), class = "ledgr_invalid_config")
  }
  old_object <- structure(c(list(policy_schema_version = 1L), research[c("cash_amount", "cash_posting", "unsupported_quantity")]),
                          class = c("ledgr_corporate_action_policy", "list"))
  testthat::expect_error(ledgr:::ledgr_validate_corporate_action_policy(old_object), class = "ledgr_invalid_corporate_action_policy")
  current <- list(corporate_actions = ledgr:::ledgr_corporate_action_policy_identity(research))
  testthat::expect_identical(ledgr:::ledgr_policy_schema_require_current(current), TRUE)

})

testthat::test_that("the cash-policy presets are closed and versioned, and each cash choice moves identity", {
  ledgr_test_claim("LCL-0027", block = "LTB-0032", rule = "contract-config-policies", kind = "reference")
  research <- ledgr_corporate_actions_research()
  # Presets resolve the accepted ordinary and frozen defaults and cash policies.
  strict <- ledgr_corporate_actions_strict()
  testthat::expect_identical(eval(formals(ledgr_experiment)$corporate_action_policy, envir = asNamespace("ledgr")), research)
  testthat::expect_identical(unname(unlist(research[c("cash_amount", "cash_posting", "held_terminal_position", "unsupported_quantity",
    "frozen_terminal_position")], use.names = FALSE)), c("gross", "effective_close", "last_permissible", "report_only", "write_off"))
  testthat::expect_identical(unname(unlist(strict[c("cash_amount", "cash_posting", "held_terminal_position", "unsupported_quantity",
    "frozen_terminal_position")], use.names = FALSE)), rep("refuse", 5L))
  testthat::expect_identical(list(research$held_terminal_position, strict$held_terminal_position),
                             list(c(default = "last_permissible"), c(default = "refuse")))
  testthat::expect_null(research$haircut)
  # Cash and frozen identities are v001; held terminal and unsupported quantity v002.
  testthat::expect_true(all(grepl("[.]v001$", unlist(research$identity[c("cash_amount", "cash_posting", "frozen_terminal_position")]))))
  testthat::expect_true(all(grepl("[.]v002$", c(research$identity$held_terminal_position$policy_ids, research$identity$unsupported_quantity))))
  testthat::expect_false(any(unlist(research$identity) %in% unlist(research[c("cash_amount", "cash_posting", "held_terminal_position",
    "unsupported_quantity", "frozen_terminal_position")], use.names = FALSE)))
  # Each one-axis cash-policy change moves the config hash.
  cash <- list(ledgr_corporate_actions(cash_amount = "refuse"), ledgr_corporate_actions(cash_posting = "next_open"),
               ledgr_corporate_actions(held_terminal_position = "last_mark"), ledgr_corporate_actions(unsupported_quantity = "refuse"))
  testthat::expect_true(all(vapply(cash, fin_policy_hash, character(1)) != fin_policy_hash(research)))
  # Partial spellings, callbacks and a tampered identity refuse.
  testthat::expect_error(ledgr_corporate_actions(cash_amount = "gr"), class = "ledgr_invalid_corporate_action_policy")
  testthat::expect_error(ledgr_corporate_actions(cash_posting = function() NULL), class = "ledgr_invalid_corporate_action_policy")
  tampered <- research
  tampered$identity$cash_amount <- "gross"
  testthat::expect_error(ledgr:::ledgr_validate_corporate_action_policy(tampered), class = "ledgr_invalid_corporate_action_policy")
})

testthat::test_that("valuation exhaustion freezes by default, refuses on request, and is versioned and identity-complete", {
  ledgr_test_claim("LCL-0159", block = "LTB-0159", rule = "contract-config-policies", kind = "reference")
  schema1 <- fin_schema1_blocks()
  current <- list(corporate_actions = ledgr:::ledgr_corporate_action_policy_identity(ledgr_corporate_actions_research()))
  # Valuation exhaustion: freeze by default, refuse on request, both versioned.
  freeze <- ledgr_valuation_stale(2)
  refuse <- ledgr_valuation_stale(2, exhausted = "refuse")
  testthat::expect_identical(list(freeze$schema_version, freeze$exhausted, formals(ledgr_valuation_stale)$exhausted, refuse$exhausted),
                             list(2L, "freeze", "freeze", "refuse"))
  testthat::expect_identical(freeze, ledgr_valuation_stale(2, exhausted = "freeze"))
  testthat::expect_false(identical(freeze, refuse))
  testthat::expect_identical(names(unclass(freeze)), c("schema_version", "type_id", "max_sessions", "exhausted"))
  testthat::expect_output(print(refuse), "Exhausted marks: refuse", fixed = TRUE)
  testthat::expect_identical(c(ledgr_valuation_stale(0)$max_sessions, ledgr_valuation_stale()$max_sessions,
                               ledgr_valuation_stale(exhausted = "refuse")$max_sessions), c(0L, 5L, 5L))
  for (bad in list(-1, 1.5, NA_real_, Inf, "2", c(1, 2), NULL)) {
    testthat::expect_error(ledgr_valuation_stale(bad), class = "ledgr_invalid_valuation_policy")
  }
  for (bad in list("Freeze", "f", "frozen", "stop", NA_character_, NULL, c("freeze", "refuse"), 1, TRUE, c(x = "freeze"))) {
    testthat::expect_error(ledgr_valuation_stale(2, exhausted = bad), class = "ledgr_invalid_valuation_policy")
  }
  # Run and experiment identity both carry the exhaustion choice.
  snapshot <- availability_runtime_fixture(days = 3L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  meta <- ledgr:::ledgr_precompute_snapshot_meta(snapshot)
  experiment <- function(policy) {
    ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), valuation_policy = policy, cost_model = ledgr_cost_zero(),
                     opening = ledgr_opening(cash = 100000))
  }
  configs <- lapply(list(freeze = freeze, refuse = refuse), function(p) ledgr:::ledgr_walk_forward_base_config(experiment(p), meta))
  testthat::expect_identical(configs$freeze$availability$valuation_policy, unclass(freeze))
  testthat::expect_identical(configs$refuse$availability$valuation_policy$exhausted, "refuse")
  testthat::expect_false(identical(ledgr:::config_hash(configs$freeze), ledgr:::config_hash(configs$refuse)))
  testthat::expect_false(identical(ledgr:::ledgr_walk_forward_experiment_hash(configs$freeze),
                                   ledgr:::ledgr_walk_forward_experiment_hash(configs$refuse)))
  # Only the exact current valuation schema is accepted.
  schema1 <- schema1$valuation_policy
  testthat::expect_identical(schema1$schema_version, 1L)
  record_version <- ledgr:::ledgr_valuation_policy_record_version
  without <- unclass(freeze)
  without$exhausted <- NULL
  unknown <- unclass(freeze)
  unknown$exhausted <- "carry"
  for (bad in list(schema1, c(schema1, list(exhausted = "freeze")), without, unknown)) testthat::expect_true(is.na(record_version(bad)))
  old_object <- structure(schema1, class = c("ledgr_valuation_policy", "list"))
  testthat::expect_error(ledgr:::ledgr_validate_valuation_policy(old_object), class = "ledgr_invalid_valuation_policy")
  testthat::expect_error(experiment(old_object), class = "ledgr_invalid_valuation_policy")
  testthat::expect_error(ledgr:::ledgr_policy_schema_require_current(c(current, list(availability = list(valuation_policy = schema1)))),
                         class = "ledgr_policy_schema_mismatch")
  testthat::expect_identical(ledgr:::ledgr_policy_schema_require_current(c(current,
    list(availability = list(valuation_policy = unclass(freeze))))), TRUE)
})
