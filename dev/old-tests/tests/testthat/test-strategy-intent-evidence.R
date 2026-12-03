# Strategy intent reasons as durable evidence (contracts.md#contract-strategy-outputs):
# one portfolio-level strategy_intent row per invoked pulse with a reason,
# its typed column in the common explanation schema on the bar and the
# session clock, and its neutrality for economics, metrics and identity.
# Reference: literal reasons, rows and explanation columns.
# Not tested here: malformed reasons, restart and walk-forward retention
# (test-fold-strategy-outputs.R); sizing evidence (test-strategy-sizing-evidence.R).

# One instrument AAA on `days` daily bars from 2020-01-01 (at midnight, or at
# the 16:00 session close), closing at 100 + k.
intent_evidence_bars <- function(days, session_close = FALSE) {
  dates <- as.Date("2020-01-01") + seq_len(days) - 1L
  k <- seq_len(days)
  ts <- if (session_close) as.POSIXct(paste(dates, "16:00:00"), tz = "UTC") else as.POSIXct(dates, tz = "UTC")
  data.frame(ts_utc = ts, instrument_id = "AAA", open = 100 + k, high = 101 + k, low = 99 + k, close = 100 + k, volume = 1000)
}

# Buys `quantity` of every member on its first call, then holds; records a
# reason on every call but those in `omit_at` while `record` is TRUE.
intent_evidence_strategy <- function(ctx, params) {
  n <- ctx$state$n + 1L
  targets <- if (n == 1L) stats::setNames(rep(params$quantity, length(ctx$universe)), ctx$universe) else ctx$hold()
  out <- list(targets = targets, state_update = list(n = n))
  if (isTRUE(params$record) && !n %in% params$omit_at) {
    out$intent_reason <- if (n == 1L) "minimum_variance_solution" else "hold_current_portfolio"
  }
  out
}

intent_evidence_rows <- function(bt) {
  diagnostics <- tibble::as_tibble(ledgr_results(bt, "diagnostics"))
  diagnostics[diagnostics$reason_code == "strategy_intent", , drop = FALSE]
}

# Two durable runs and a reopen on the bar clock, one run and a reopen on
# declared sessions.
# ledgr-test-profile: review
testthat::test_that("an intent reason is one durable portfolio row per invoked pulse, joins explanations by decision pulse on either clock, and changes no economics or identity", {
  ledgr_test_claim("LCL-0481", block = "LTB-0490", rule = "contract-strategy-outputs", kind = "reference",
    faults = c("batch_fault", "cost_columns_short", "drop_hold", "fault_before_append", "fill_price_ulp",
    "sizing_skip_recorded", "targets_wrong_refusal"))
  snapshot <- ledgr_snapshot_from_df(intent_evidence_bars(3L))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  # An option, not a parameter, switches the reasons, so both runs have the
  # same configuration.
  old_option <- options(ledgr.test.intent.record = TRUE)
  on.exit(options(old_option), add = TRUE)
  strategy <- function(ctx, params) {
    n <- ctx$state$n + 1L
    targets <- if (n == 1L) stats::setNames(rep(params$quantity, length(ctx$universe)), ctx$universe) else ctx$hold()
    out <- list(targets = targets, state_update = list(n = n))
    if (isTRUE(getOption("ledgr.test.intent.record", FALSE)) && !n %in% params$omit_at) {
      out$intent_reason <- if (n == 1L) "minimum_variance_solution" else "hold_current_portfolio"
    }
    out
  }
  exp <- ledgr_experiment(snapshot, strategy, portfolio_state = list(n = 0L), cost_model = ledgr_cost_zero(),
                          opening = ledgr_opening(cash = 1000))
  with_reason <- ledgr_run(exp, params = list(quantity = 1, omit_at = 2L), run_id = "intent-dense-recorded")
  on.exit(close(with_reason), add = TRUE)
  rows <- intent_evidence_rows(with_reason)
  testthat::expect_identical(nrow(rows), 2L)
  testthat::expect_identical(rows$instrument_id, c("", ""))
  testthat::expect_identical(rows$stage, rep("decision", 2L))
  testthat::expect_identical(rows$outcome, rep("recorded", 2L))
  testthat::expect_identical(rows$reason_code, rep("strategy_intent", 2L))
  testthat::expect_identical(rows$reasons, c("minimum_variance_solution", "hold_current_portfolio"))
  testthat::expect_identical(rows$detail_json, rep("{}", 2L))
  explanation <- ledgr_run_explain(with_reason, "AAA")
  testthat::expect_identical(names(explanation), c(
    "run_id", "ts_utc", "instrument_id", "member", "held", "target_restricted", "target_restriction_reason",
    "target_restriction_reasons", "feature_identity_json", "intent_reason", "quantity", "target_before_risk",
    "target_after_risk", "execution_outcome", "execution_reason", "execution_reasons", "resulting_position",
    "mark_source", "mark_age", "completion_status", "complete_performance"))
  testthat::expect_identical(explanation$intent_reason, c("minimum_variance_solution", NA_character_, "hold_current_portfolio"))
  fills <- ledgr_results(with_reason, "fills")
  equity <- ledgr_results(with_reason, "equity")
  metrics <- ledgr_compute_metrics(with_reason)
  close(with_reason)
  reopened <- ledgr_run_open(snapshot, "intent-dense-recorded")
  on.exit(close(reopened), add = TRUE)
  testthat::expect_identical(intent_evidence_rows(reopened), rows)
  testthat::expect_identical(ledgr_results(reopened, "fills"), fills)
  testthat::expect_identical(ledgr_results(reopened, "equity"), equity)
  # Omitting every reason allocates no intent row and changes no economics,
  # metric or configuration identity.
  options(ledgr.test.intent.record = FALSE)
  omitted <- ledgr_run(exp, params = list(quantity = 1, omit_at = 2L), run_id = "intent-dense-omitted")
  on.exit(close(omitted), add = TRUE)
  testthat::expect_false(any(ledgr_results(omitted, "diagnostics")$reason_code == "strategy_intent"))
  testthat::expect_identical(ledgr_results(omitted, "fills"), fills)
  testthat::expect_identical(ledgr_results(omitted, "equity"), equity)
  testthat::expect_identical(ledgr_compute_metrics(omitted), metrics)
  identity <- DBI::dbGetQuery(get_connection(snapshot), paste("SELECT run_id, config_hash FROM runs",
    "WHERE run_id IN ('intent-dense-recorded', 'intent-dense-omitted') ORDER BY run_id"))
  testthat::expect_identical(length(unique(identity$config_hash)), 1L)
  derived_id <- paste0("run_", substr(digest::digest(paste0(identity$config_hash, ":NULL"), algo = "sha256"), 1L, 16L))
  testthat::expect_identical(length(unique(derived_id)), 1L)

  # On declared sessions the explanation reads the reason straight from the
  # reasons column of the matching decision pulse.
  dates <- as.Date("2020-01-01") + 0:2
  sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open", session_open = "09:30:00",
    session_close = "16:00:00", knowledge_time = as.POSIXct(dates, tz = "UTC") - 1), venue_id = "XNYS")
  membership <- ledgr_facts_membership_snapshots(data.frame(effective_from = as.POSIXct("2020-01-01", tz = "UTC"),
    knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"), set_id = "members", members = I(list("AAA")), source = "test"),
    universe_id = "U", complete = TRUE)
  sessioned <- ledgr_snapshot_from_df(intent_evidence_bars(3L, session_close = TRUE), instruments_df = data.frame(instrument_id = "AAA"),
                                      facts = ledgr_facts(sessions, membership), price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(sessioned), add = TRUE)
  bt <- ledgr_run(ledgr_experiment(sessioned, intent_evidence_strategy, universe = ledgr_universe_members("U"),
    portfolio_state = list(n = 0L), valuation_policy = ledgr_valuation_stale(1L), cost_model = ledgr_cost_zero(),
    opening = ledgr_opening(cash = 1000)), params = list(quantity = 1, record = TRUE, omit_at = 2L), run_id = "intent-availability")
  on.exit(close(bt), add = TRUE)
  session_rows <- intent_evidence_rows(bt)
  session_explanation <- ledgr_run_explain(bt, "AAA")
  testthat::expect_identical(nrow(session_rows), 2L)
  testthat::expect_type(session_explanation$intent_reason, "character")
  testthat::expect_identical(session_explanation$intent_reason, c("minimum_variance_solution", NA_character_, "hold_current_portfolio"))
  testthat::expect_identical(as.numeric(session_rows$ts_utc), as.numeric(session_explanation$ts_utc[c(1L, 3L)]))
  testthat::expect_identical(ledgr_run_explain(bt, "AAA", session_explanation$ts_utc[[1L]])$intent_reason, "minimum_variance_solution")
  close(bt)
  session_reopened <- ledgr_run_open(sessioned, "intent-availability")
  on.exit(close(session_reopened), add = TRUE)
  testthat::expect_identical(intent_evidence_rows(session_reopened), session_rows)
  testthat::expect_identical(ledgr_run_explain(session_reopened, "AAA"), session_explanation)
})
