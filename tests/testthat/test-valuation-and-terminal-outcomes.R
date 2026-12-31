# contracts.md#contract-availability-valuation
# contracts.md#contract-execution-fold-core (counted risk and uncounted valuation stops)
# contracts.md#contract-availability-affordability (risk reasons)
# References: hand cash/quantity/mark arithmetic and exact terminal labels.

test_that("the marks producer retains carried frozen IDs and emits their resumption once", {
  snapshot <- availability_snapshot(list(AAA = c(10, 12, 12)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 8)),
    cost_model = ledgr::ledgr_cost_zero())
  spec <- fold_input(exp)
  substrate <- spec$history_substrate
  reader <- ledgr:::ledgr_history_substrate_fold_reader(substrate, spec$pulses_posix)
  marks <- ledgr:::ledgr_marks_run_state(substrate$bars, "AAA", substrate,
    spec$availability_provider, reader, due = NULL, frozen = "AAA")
  expect_identical(marks$frozen, "AAA")
  pulse <- ledgr:::ledgr_marks_pulse(spec$availability_provider, marks$state, 1L,
    spec$pulses_posix[[1L]], c(AAA = 2), "AAA")
  resumed <- ledgr:::ledgr_marks_frozen(pulse, marks$frozen)
  expect_identical(resumed$set, character())
  expect_length(resumed$groups, 1L)
  expect_identical(resumed$groups[[1L]]$reason_code, "valuation_freeze_exited")
  expect_identical(resumed$groups[[1L]]$instrument_id, "AAA")
  expect_identical(resumed$groups[[1L]]$quantity, 2)
  expect_identical(resumed$groups[[1L]]$price, 10)
  expect_length(ledgr:::ledgr_marks_frozen(pulse, resumed$set)$groups, 0L)
})

test_that("one refused member of a terminal group stops the whole group before any disposal", {
  at <- as.POSIXct("2020-01-03 16:00:00", tz = "UTC")
  lifetime <- ledgr::ledgr_facts_lifetime(data.frame(instrument_id = c("A", "B"),
    effective_from = at, knowledge_time = at - 86400, assertion = "known_inactive",
    terminal_event = c("bankrupt", "delisted")))
  snapshot <- availability_snapshot(list(A = rep(10, 4), B = rep(20, 4)), families = list(lifetime))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(A = 2, B = 3), cost_basis = c(A = 8, B = 15)),
    cost_model = ledgr::ledgr_cost_zero(), corporate_action_policy = ledgr::ledgr_corporate_actions(
      held_terminal_position = c(bankrupt = "write_off", delisted = "refuse", default = "last_permissible")))
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  completion <- summary(bt, what = "completion")
  expect_identical(completion$completion_status, "INCOMPLETE")
  expect_identical(completion$stop_reason, "terminal_settlement_unsupported")
  expect_match(paste(trimws(capture.output(print(bt))), collapse = " "),
    "No supported settlement applied to B (terminal_settlement_unsupported).", fixed = TRUE)
  ledger <- ledgr::ledgr_results(bt, "ledger")
  expect_identical(ledger$event_type, c("CASHFLOW", "CASHFLOW"))
  expect_identical(ledger$position_delta, c(2, 3))
  expect_identical(ledger$cash_delta, c(0, 0))
  equity <- ledgr::ledgr_results(bt, "equity")
  expect_identical(equity$cash, c(100, 100))
  expect_identical(equity$positions_value, c(80, 80))
  expect_identical(equity$equity, c(180, 180))
})

test_that("stale marks freeze without transactions, resume on a fresh bar and never queue a one-shot exit", {
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, NA, 12, 12), CLOCK = rep(1, 6)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-03T16:00:00Z") target[["AAA"]] <- 0
    target
  },
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(1), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  equity <- ledgr::ledgr_results(bt, "equity")
  expect_identical(equity$cash, rep(100, 6))
  expect_identical(equity$positions_value, c(20, 20, 20, 20, 24, 24))
  expect_identical(equity$equity, c(120, 120, 120, 120, 124, 124))
  expect_identical(nrow(ledgr::ledgr_results(bt, "fills")), 0L)
  ledger <- ledgr::ledgr_results(bt, "ledger")
  expect_false(any(ledger$event_type %in% c("FILL", "DISPOSITION")))
  d <- ledgr::ledgr_results(bt, "diagnostics")
  frozen <- d[d$reason_code == "valuation_frozen" & d$stage == "valuation", ]
  expect_identical(frozen$instrument_id, "AAA")
  expect_identical(frozen$mark_age, 2L)
  expect_identical(frozen$mark_source, "frozen_close")
  expect_true(any(d$reason_code == "valuation_freeze_exited"))
  availability <- as.data.frame(ledgr::ledgr_results(bt, "availability"))
  aaa <- availability[availability$instrument_id == "AAA", ]
  expect_identical(aaa$mark_source,
    c("current_close", "stale_close", "frozen_close", "frozen_close", "current_close", "current_close"))
  expect_true(any(aaa$mark_source == "frozen_close"))
  expect_identical(tail(aaa$mark_source, 1), "current_close")
  expect_identical(summary(bt, what = "completion")$completion_status, "DONE")
})

test_that("a current-only refusing horizon stops at the first missing close with its valued prefix", {
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, 12), CLOCK = rep(1, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  completion <- summary(bt, what = "completion")
  expect_identical(completion$completion_status, "INCOMPLETE")
  expect_identical(completion$stop_reason, "valuation_horizon_exhausted")
  expect_identical(completion$affected_instrument_ids, "AAA")
  expect_identical(ledgr::ledgr_run_info(snapshot, bt$run_id)$pulse_count, 1L)
  expect_identical(completion$achieved_end_utc, as.POSIXct("2020-01-01 16:00:00", tz = "UTC"))
  d <- ledgr::ledgr_results(bt, "diagnostics")
  stopped <- d[d$outcome == "stopped", ]
  expect_identical(stopped$mark_age, 1L)
  expect_false(any(d$reason_code == "valuation_frozen"))
  expect_equal(ledgr::ledgr_results(bt, "equity")$equity, 120, tolerance = 0)
})

test_that("an increased long target without a permissible risk mark stops a counted pulse before execution", {
  snapshot <- availability_snapshot(list(AAA = rep(NA_real_, 4), CLOCK = rep(1, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == params$at) target[["AAA"]] <- 2
    target
  }, opening = ledgr::ledgr_opening(cash = 100), risk_chain = ledgr::ledgr_risk_max_weight(0.5),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, params = list(at = "2020-01-02T16:00:00Z"))
  on.exit(close(bt), add = TRUE)
  completion <- summary(bt, what = "completion")
  expect_identical(completion$completion_status, "INCOMPLETE")
  expect_identical(completion$stop_reason, "risk_mark_unavailable")
  final <- ledgr::ledgr_run(exp, params = list(at = "2020-01-04T16:00:00Z"))
  on.exit(close(final), add = TRUE)
  at_end <- summary(final, what = "completion")
  expect_identical(at_end$stop_reason, "risk_mark_unavailable")
  expect_identical(at_end$achieved_end_utc, at_end$requested_end_utc)
  for (object in list(final, summary(final))) {
    expect_match(paste(trimws(capture.output(print(object))), collapse = " "),
      "Annualized metrics withheld because the run is incomplete.", fixed = TRUE)
  }
  expect_match(paste(trimws(capture.output(print(bt))), collapse = " "),
    "Risk checks found no permitted price for a new or larger position in AAA (risk_mark_unavailable).", fixed = TRUE)
  expect_identical(completion$affected_instrument_ids, "AAA")
  expect_identical(ledgr::ledgr_run_info(snapshot, bt$run_id)$pulse_count, 2L)
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(100, 100))
  expect_identical(nrow(ledgr::ledgr_results(bt, "ledger")), 0L)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  stopped <- d[d$outcome == "stopped", ]
  expect_identical(stopped$stage, "risk")
  expect_identical(stopped$reason_code, "risk_mark_unavailable")
  reopened <- ledgr::ledgr_run_open(snapshot, bt$run_id)
  on.exit(close(reopened), add = TRUE)
  expect_identical(summary(reopened, what = "completion"), completion)
  expect_identical(ledgr::ledgr_results(reopened, "diagnostics"), d)
  expect_identical(stopped$instrument_id, "AAA")
  decided <- d[d$stage == "decision" & d$instrument_id == "AAA" &
    d$ts_utc == as.POSIXct("2020-01-02 16:00:00", tz = "UTC"), ]
  expect_identical(decided$target_before_risk, 2)
  expect_identical(decided$target_after_risk, NA_real_)
  expect_false(any(d$stage %in% c("execution", "reconciliation") &
    d$ts_utc == as.POSIXct("2020-01-02 16:00:00", tz = "UTC")))
})

test_that("an unchanged holding passes risk on a permissible stale mark", {
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, 10), CLOCK = rep(1, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    risk_chain = ledgr::ledgr_risk_max_weight(1), valuation_policy = ledgr::ledgr_valuation_stale(3),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  risk <- d[d$reason_code == "stale_mark_pass_through", ]
  expect_identical(risk$stage, rep("risk", 2))
  expect_identical(risk$target_after_risk, c(2, 2))
  expect_identical(risk$mark_age, 1:2)
  expect_identical(risk$mark_source, rep("stale_close", 2))
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, rep(120, 4))
})

test_that("an unlabeled terminal reached during a freeze stops without disposing the holding", {
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, NA, NA), CLOCK = rep(1, 5)),
    families = list(availability_terminal(day = 4, label = "")))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(1), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  completion <- summary(bt, what = "completion")
  expect_identical(completion$completion_status, "INCOMPLETE")
  expect_identical(completion$stop_reason, "terminal_settlement_unsupported")
  expect_identical(completion$affected_instrument_ids, "AAA")
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, rep(120, 3))
  expect_identical(ledgr::ledgr_run_info(snapshot, bt$run_id)$pulse_count, 3L)
  expect_false(any(ledgr::ledgr_results(bt, "ledger")$event_type == "DISPOSITION"))
  d <- ledgr::ledgr_results(bt, "diagnostics")
  expect_identical(d$mark_age[d$reason_code == "valuation_frozen" & d$stage == "valuation"], 2L)
})

test_that("closed civil days do not age held marks or bring freezing forward", {
  days <- as.Date(c("2020-01-03", "2020-01-06", "2020-01-07", "2020-01-08"))
  snapshot <- session_snapshot(list(AAA = c(10, NA, NA, 12), CLOCK = rep(1, 4)), days = days)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(1), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  availability <- ledgr::ledgr_results(bt, "availability")
  aaa <- availability[availability$instrument_id == "AAA", ]
  expect_identical(aaa$mark_age, c(0L, 1L, 2L, 0L))
  expect_identical(aaa$mark_source, c("current_close", "stale_close", "frozen_close", "current_close"))
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(120, 120, 120, 124))
})

test_that("known inactivity retains elapsed open-session age on the stopping mark", {
  days <- as.Date(c("2020-01-03", "2020-01-06", "2020-01-07", "2020-01-08"))
  lifetime <- data.frame(instrument_id = "AAA", effective_from = as.POSIXct("2020-01-07 21:00:00", tz = "UTC"),
    knowledge_time = as.POSIXct("2020-01-02", tz = "UTC"), assertion = "known_inactive", terminal_event = "")
  snapshot <- session_snapshot(list(AAA = c(10, NA, NA, NA), CLOCK = rep(1, 4)), days = days, lifetime = lifetime)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(1), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  stopped <- d[d$outcome == "stopped", ]
  expect_identical(stopped$reason_code, "terminal_settlement_unsupported")
  expect_identical(stopped$mark_age, 2L)
  expect_false(any(d$reason_code == "valuation_frozen"))
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(120, 120))
})

test_that("settlement evidence uses the frozen close or an explicit last-mark default without applying modeled fallbacks", {
  cases <- list(list(day = 4L, choice = "write_off", fallback = "refuse", horizon = 1L),
    list(day = 4L, choice = "haircut", fallback = "write_off", horizon = 1L),
    list(day = 2L, choice = "last_mark", fallback = "refuse", horizon = 0L))
  for (case in cases) local({
    at <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + (case$day - 1L) * 86400
    action <- ledgr::ledgr_facts_equity_corporate_actions(data.frame(fact_id = "settled", subtype = "cash_acquisition",
      parent_instrument_id = "AAA", entitlement_time = at, effective_time = at,
      knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"), complete = TRUE, provenance_tier = "snapshot_bound",
      gross_cash_validated = FALSE, recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE))
    snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, NA), CLOCK = rep(1, 4)),
      families = list(availability_terminal(day = case$day), action))
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    policy <- ledgr::ledgr_corporate_actions(held_terminal_position = case$choice,
      frozen_terminal_position = case$fallback, haircut = if (case$choice == "haircut") 0.5 else NULL)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 8)),
      valuation_policy = ledgr::ledgr_valuation_stale(case$horizon,
        exhausted = if (case$choice == "last_mark") "refuse" else "freeze"),
      corporate_action_policy = policy, cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp)
    on.exit(close(bt), add = TRUE)
    ledger <- ledgr::ledgr_results(bt, "ledger")
    disposition <- ledger[ledger$event_type == "DISPOSITION", ]
    expect_identical(disposition$source, "corporate_action_disposition")
    expect_identical(disposition$disposition_basis, "evidence")
    expect_identical(disposition$price, 10)
    expect_identical(disposition$cash_delta, 20)
    expect_identical(disposition$position_delta, -2)
    expect_identical(ledgr::ledgr_results(bt, "equity")$equity, rep(120, 4))
    expect_identical(summary(bt, what = "completion")$completion_status, "DONE")
  })
})

test_that("a holding without any observed mark stops incomplete rather than inventing a frozen price", {
  snapshot <- availability_snapshot(list(AAA = rep(NA_real_, 4), CLOCK = rep(1, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  completion <- summary(bt, what = "completion")
  expect_identical(completion$completion_status, "INCOMPLETE")
  expect_identical(completion$stop_reason, "valuation_horizon_exhausted")
  d <- ledgr::ledgr_results(bt, "diagnostics")
  expect_true(all(is.na(d$mark_age[d$outcome == "stopped"])))
  expect_equal(nrow(ledgr::ledgr_results(bt, "fills")), 0L)
})

# LDG-2955: exact label selection and haircut arithmetic on one pulse.
test_that("terminal labels match exactly and default, haircut, write-off and strict policies change economics and identity", {
  lifetime <- availability_terminal(c("AAA", "BBB"), label = c("bankruptcy", "Bankruptcy"))
  snapshot <- availability_snapshot(list(AAA = c(10, 12, 14, 16), BBB = c(20, 24, 28, 32)), families = list(lifetime))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  policies <- list(
    ledgr::ledgr_corporate_actions(held_terminal_position = c(bankruptcy = "write_off", default = "haircut"), haircut = 0.25),
    ledgr::ledgr_corporate_actions_research(),
    ledgr::ledgr_corporate_actions(held_terminal_position = c(bankruptcy = "write_off", default = "last_mark")),
    ledgr::ledgr_corporate_actions(held_terminal_position = "haircut", haircut = 0.25),
    ledgr::ledgr_corporate_actions(held_terminal_position = "write_off"), ledgr::ledgr_corporate_actions_strict())
  # At the terminal close AAA is 12 and BBB is 24. AAA's exact label may
  # override the default; BBB's differently cased label always takes it.
  prices <- list(c(0, 18), c(12, 24), c(0, 24), c(9, 18), c(0, 0), numeric())
  cash <- list(c(0, 72), c(24, 96), c(0, 96), c(18, 72), c(0, 0), numeric())
  final_equity <- c(172, 220, 196, 190, 100)
  hashes <- vapply(seq_along(policies), function(i) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2, BBB = 4), cost_basis = c(AAA = 10, BBB = 20)),
      corporate_action_policy = policies[[i]], cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp)
    on.exit(close(bt), add = TRUE)
    info <- ledgr::ledgr_run_info(snapshot, bt$run_id)
    ledger <- ledgr::ledgr_results(bt, "ledger")
    dispositions <- ledger[ledger$event_type == "DISPOSITION", ]
    if (i == 6L) {
      expect_identical(info$status, "INCOMPLETE")
      expect_identical(info$stop_reason, "terminal_settlement_unsupported")
      expect_identical(nrow(dispositions), 0L)
    } else {
      expect_identical(info$status, "DONE")
      expect_identical(dispositions$instrument_id, c("AAA", "BBB"))
      expect_identical(dispositions$price, prices[[i]])
      expect_identical(dispositions$position_delta, c(-2, -4))
      expect_identical(dispositions$cash_delta, cash[[i]])
      expect_identical(ledgr::ledgr_results(bt, "equity")$equity, c(200, rep(final_equity[[i]], 3)))
      d <- ledgr::ledgr_results(bt, "diagnostics")
      decision <- d[d$stage == "decision" & d$ts_utc == as.POSIXct("2020-01-02 16:00:00", tz = "UTC"), ]
      expect_equal(decision$position_before, c(0, 0), tolerance = 0)
      expect_identical(summary(bt, what = "completion")$completion_status, "DONE")
    }
    info$config_hash
  }, character(1))
  expect_identical(length(unique(hashes)), 6L)
})

# LDG-3339 (Cut 46): fractional trading leaves the position a few hundred
# units in the last place away from 0.3; a delisting disposes of all of it.
# Before Cut 44 this refused with ledgr_lot_state_invariant.
test_that("a delisting after fractional trading disposes the whole position and leaves the instrument flat", {
  strategy <- function(ctx, params) {
    targets <- c(.1, 1000.1, .1, .3, 10.1, 1000.1, .3)
    z <- ctx$hold()
    k <- as.integer(as.Date(substr(ctx$ts_utc, 1, 10)) - as.Date("2020-01-01")) + 1L
    if (k <= length(targets)) z[["AAA"]] <- targets[[k]]
    z
  }
  for (terminal in c(FALSE, TRUE)) local({
    snapshot <- availability_snapshot(list(AAA = rep(10, 10)),
      families = if (terminal) list(availability_terminal(day = 9L, label = "delisted")) else list())
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    bt <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1e6),
      cost_model = ledgr::ledgr_cost_zero()))
    on.exit(close(bt), add = TRUE)
    expect_identical(summary(bt, what = "completion")$completion_status, "DONE")
    ledger <- ledgr::ledgr_results(bt, "ledger")
    disposed <- ledger[ledger$event_type == "DISPOSITION", ]
    expect_identical(nrow(disposed), as.integer(terminal))
    if (terminal) {
      # Bought and disposed at 10 with zero cost: proceeds are the quantity
      # times 10 and the realized P&L is zero.
      expect_identical(disposed$qty, disposed$position_before)
      expect_identical(disposed$position_delta, -disposed$qty)
      expect_identical(disposed$cash_delta, disposed$qty * 10)
      expect_equal(disposed$qty, 0.3, tolerance = 1e-12)
      expect_identical(summary(bt, what = "actions")$terminal_outcomes$realized_model_pnl, 0)
      expect_identical(tail(ledgr::ledgr_results(bt, "equity")$positions_value, 1L), 0)
      book <- ledgr:::ledgr_lot_book_from_events(ledger, "AAA")
      expect_identical(book$net_by_inst, 0)
      expect_length(ledgr:::ledgr_lot_book_live(book, 1L)$qty, 0L)
    }
  })
})

test_that("unlabeled inactivity and an unavailable terminal mark stop before any terminal transaction", {
  for (case in list("", NA_character_, "bankruptcy", c("bankruptcy", "unheld dividend"))) local({
    label <- case[[1L]]
    supplied <- length(case) > 1L
    families <- list(availability_terminal(label = label))
    if (supplied) {
      at <- as.POSIXct("2020-01-03 16:00:00", tz = "UTC")
      families <- c(families, list(ledgr::ledgr_facts_equity_corporate_actions(data.frame(
        fact_id = "unheld", subtype = "ordinary_cash_dividend", parent_instrument_id = "CLOCK",
        entitlement_time = at, effective_time = at, knowledge_time = at - 86400,
        complete = TRUE, provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 1,
        gross_cash_validated = TRUE, source = "fixture"))))
    }
    snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, 12), CLOCK = rep(1, 4)), families = families)
    on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp)
    on.exit(close(bt), add = TRUE)
    completion <- summary(bt, what = "completion")
    expect_identical(completion$completion_status, "INCOMPLETE")
    expect_identical(completion$stop_reason,
      if (is.na(label) || label == "") "terminal_settlement_unsupported" else "terminal_mark_unavailable")
    financial <- summary(bt)
    expect_identical(financial$actions$corporate_action_fidelity, if (supplied) "none" else "not_supplied")
    recorded_valuation_stop <- if (identical(label, "bankruptcy")) completion$stop_reason else NA_character_
    expect_identical(financial$valuation$valuation_stop_reason, recorded_valuation_stop)
    focused <- capture.output(print(financial$actions))
    expect_length(grep("Check whether your price data", focused, fixed = TRUE), if (supplied) 0L else 1L)
    for (object in list(bt, financial)) {
      shown <- paste(trimws(capture.output(print(object))), collapse = " ")
      if (is.na(recorded_valuation_stop)) {
        expect_match(shown, "No economic events were supplied.", fixed = TRUE)
        expect_false(grepl("No other economic events were supplied.", shown, fixed = TRUE))
      } else {
        key <- if (supplied) "terminal-unheld-economic-disclosure" else "terminal-no-actions-economic-disclosure"
        expect_match(shown, ws136_display(key)[[1L]], fixed = TRUE)
        expect_false(grepl("No economic events were supplied.", shown, fixed = TRUE))
      }
    }
    ledger <- ledgr::ledgr_results(bt, "ledger")
    expect_false(any(ledger$event_type == "DISPOSITION"))
    expect_equal(nrow(ledgr::ledgr_results(bt, "equity")), 1L)
    expect_identical(ledgr::ledgr_results(bt, "equity")$equity, 120)
  })
})

test_that("frozen terminals use fallbacks only for mark-dependent choices and explicit last_mark ignores mark age", {
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, NA), CLOCK = rep(1, 4)),
    families = list(availability_terminal(day = 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  cases <- list(
    list(choice = "last_permissible", fallback = "write_off", price = 0),
    list(choice = "haircut", fallback = "last_mark", price = 10),
    list(choice = "last_mark", fallback = "refuse", price = 10),
    list(choice = "write_off", fallback = "last_mark", price = 0),
    list(choice = "refuse", fallback = "last_mark", price = NA_real_),
    list(choice = c(bankruptcy = "last_mark", default = "last_permissible"), fallback = "write_off", price = 10))
  for (case in cases) local({
    policy <- ledgr::ledgr_corporate_actions(held_terminal_position = case$choice,
      frozen_terminal_position = case$fallback, haircut = if (identical(case$choice, "haircut")) 0.5 else NULL)
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      valuation_policy = ledgr::ledgr_valuation_stale(1), corporate_action_policy = policy,
      cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp)
    on.exit(close(bt), add = TRUE)
    ledger <- ledgr::ledgr_results(bt, "ledger")
    disposition <- ledger[ledger$event_type == "DISPOSITION", ]
    if (is.na(case$price)) {
      expect_equal(nrow(disposition), 0L)
      expect_identical(summary(bt, what = "completion")$stop_reason, "terminal_settlement_unsupported")
    } else {
      expect_identical(disposition$price, case$price)
      expect_equal(disposition$cash_delta, 2 * case$price, tolerance = 0)
      expect_equal(tail(ledgr::ledgr_results(bt, "equity")$equity, 1), 100 + 2 * case$price, tolerance = 0)
      expect_identical(disposition$disposition_basis,
        if (length(case$choice) > 1L) "label" else if (case$choice %in% c("last_permissible", "haircut")) "frozen_fallback" else "default")
    }
  })
})

test_that("scheduled settlement evidence preempts modeled writeoffs and a refused settlement blocks the lifetime path", {
  at <- as.POSIXct("2020-01-02 16:00:00", tz = "UTC")
  acquisition <- ledgr::ledgr_facts_equity_corporate_actions(data.frame(fact_id = "cash-buyout", subtype = "cash_acquisition",
    parent_instrument_id = "AAA", entitlement_time = at, effective_time = at,
    knowledge_time = as.POSIXct("2020-01-01", tz = "UTC"), complete = TRUE, provenance_tier = "snapshot_bound",
    gross_cash_validated = FALSE, recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE, source = "test"))
  snapshot <- availability_snapshot(list(AAA = c(10, 9, 8, 7)), families = list(availability_terminal(), acquisition))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  for (default in c("write_off", "refuse")) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      corporate_action_policy = ledgr::ledgr_corporate_actions(
        held_terminal_position = c(bankruptcy = "write_off", default = default)), cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp)
    on.exit(close(bt), add = TRUE)
    ledger <- ledgr::ledgr_results(bt, "ledger")
    disposition <- ledger[ledger$event_type == "DISPOSITION", ]
    if (default == "write_off") {
      expect_identical(ledgr::ledgr_run_info(snapshot, bt$run_id)$status, "DONE")
      expect_identical(disposition$source, "corporate_action_disposition")
      expect_identical(disposition$disposition_basis, "evidence")
      expect_identical(disposition$price, 9)
      expect_equal(disposition$cash_delta, 18, tolerance = 0)
      expect_identical(tail(ledgr::ledgr_results(bt, "equity")$equity, 1), 118)
    } else {
      expect_identical(ledgr::ledgr_run_info(snapshot, bt$run_id)$status, "INCOMPLETE")
      expect_equal(nrow(disposition), 0L)
      expect_identical(summary(bt, what = "completion")$stop_reason, "terminal_settlement_unsupported")
    }
    close(bt)
  }
})

test_that("permissible stale closes feed risk reductions without becoming observed closes or execution prices", {
  snapshot <- availability_snapshot(list(AAA = c(100, NA, NA, 100), CLOCK = rep(1, 4)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-02T16:00:00Z") target["AAA"] <- 10
    target
  }, opening = ledgr::ledgr_opening(cash = 1000, positions = c(AAA = 5), cost_basis = c(AAA = 100)),
    risk_chain = ledgr::ledgr_risk_max_weight(0.2), valuation_policy = ledgr::ledgr_valuation_stale(3),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  risk <- d[d$reason_code == "stale_mark_reduction", ]
  expect_true(nrow(risk) > 0L)
  expect_true(all(risk$mark_source == "stale_close"))
  expect_true(all(risk$mark_age %in% 1:2))
  # Equity 1500, max weight .2 -> 300/100 = 3 shares.
  expect_equal(risk$target_after_risk, rep(3, nrow(risk)), tolerance = 0)
  missing <- d[d$stage == "execution" & d$reason_code == "execution_bar_missing", ]
  expect_true(nrow(missing) > 0L)
  expect_true(all(is.na(missing$price)))
})

test_that("a pulse records a newly frozen holding before a holding that leaves the frozen set", {
  # One stale session is permitted. AAA freezes on day 3 and resumes on day 4,
  # when BBB freezes; BBB resumes on day 5. The pin recorded the same order
  # (s3_mixed_transition: I009 frozen before I008 exited on one pulse).
  snapshot <- availability_snapshot(list(AAA = c(10, NA, NA, 12, 12), BBB = c(20, 20, NA, NA, 20), CLOCK = rep(1, 5)))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2, BBB = 1), cost_basis = c(AAA = 10, BBB = 20)),
    valuation_policy = ledgr::ledgr_valuation_stale(1), cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  d <- d[order(d$diagnostic_seq), ]
  moved <- d[d$stage == "valuation" & d$reason_code %in% c("valuation_frozen", "valuation_freeze_exited"), ]
  expect_identical(format(moved$ts_utc, "%Y-%m-%d", tz = "UTC"), c("2020-01-03", "2020-01-04", "2020-01-04", "2020-01-05"))
  expect_identical(moved$instrument_id, c("AAA", "BBB", "AAA", "BBB"))
  expect_identical(moved$reason_code, c("valuation_frozen", "valuation_frozen", "valuation_freeze_exited", "valuation_freeze_exited"))
  # Frozen at the last closes 10 and 20; resumed at the fresh closes 12 and 20.
  expect_identical(moved$price, c(10, 20, 12, 20))
})

test_that("every stale-mark pass-through row of a long stale stretch is published", {
  # Ten holdings without a bar on days 2 to 8: seven pulses of ten risk rows,
  # 70 rows, more than the mark record's first allocation.
  ids <- sprintf("S%02d", 1:10)
  prices <- c(stats::setNames(rep(list(c(10, rep(NA, 7))), 10L), ids), list(CLOCK = rep(1, 8)))
  snapshot <- availability_snapshot(prices)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100, positions = stats::setNames(rep(1, 10), ids),
                                   cost_basis = stats::setNames(rep(10, 10), ids)),
    risk_chain = ledgr::ledgr_risk_max_weight(1), valuation_policy = ledgr::ledgr_valuation_stale(7),
    cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp)
  on.exit(close(bt), add = TRUE)
  d <- ledgr::ledgr_results(bt, "diagnostics")
  d <- d[order(d$diagnostic_seq), ]
  risk <- d[d$stage == "risk", ]
  expect_identical(risk$reason_code, rep("stale_mark_pass_through", 70L))
  expect_identical(risk$instrument_id, rep(ids, 7L))
  expect_identical(format(risk$ts_utc, "%Y-%m-%d", tz = "UTC"), rep(sprintf("2020-01-%02d", 2:8), each = 10L))
  expect_identical(risk$mark_age, rep(1:7, each = 10L))
  expect_identical(risk$mark_source, rep("stale_close", 70L))
  expect_identical(risk$target_after_risk, rep(1, 70L))
  # Cash 100 and ten shares carried at 10.
  expect_identical(ledgr::ledgr_results(bt, "equity")$equity, rep(200, 8L))
})
