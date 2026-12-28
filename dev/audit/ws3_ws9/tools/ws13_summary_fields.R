# WS13 handoff check: do summary(bt, what = "valuation") and
# summary(bt, what = "actions") carry the fields the terminal release fixture
# reads from the two functions Cut 58 removed?
#
# Usage: Rscript --vanilla dev/audit/ws3_ws9/tools/ws13_summary_fields.R <ledgr library>
#
# One small availability run on made-up inputs. Prints, for each field the
# fixture reads, whether the replacement has it, and whether the internal
# warning helper the fixture also calls accepts the two replacement objects.

lib <- normalizePath(commandArgs(trailingOnly = TRUE)[[1L]], winslash = "/")
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
pit <- ledgr_sim_pit_inputs(paste0("EX", 1:4), from = "2020-01-01", to = "2020-03-31", seed = 7L)
facts <- ledgr_facts(
  ledgr_facts_sessions(pit$sessions, venue_id = "DEMO_VENUE", knowledge = "evidenced", timezone = "UTC"),
  ledgr_facts_membership_snapshots(pit$membership, universe_id = "DEMO_UNIVERSE", complete = TRUE, knowledge = "evidenced"),
  ledgr_facts_trading_status(pit$trading_status, knowledge = "evidenced"),
  ledgr_facts_lifetime(pit$lifetime, knowledge = "evidenced"),
  ledgr_facts_equity_corporate_actions(pit$corporate_actions))
snapshot <- ledgr_snapshot_from_df(pit$bars, instruments_df = pit$instruments, facts = facts,
  db_path = tempfile(fileext = ".duckdb"), snapshot_id = "ws13")
experiment <- ledgr_experiment(snapshot, function(ctx, params) {
  target <- ctx$flat()
  target[ctx$buyable] <- 1
  target
}, opening = ledgr_opening(cash = 1e6), cost_model = ledgr_cost_zero(), universe = ledgr_universe_members("DEMO_UNIVERSE"),
  valuation_policy = ledgr_valuation_stale(3))
bt <- ledgr_run(experiment, run_id = "ws13")
valuation <- summary(bt, what = "valuation")
actions <- summary(bt, what = "actions")
need_valuation <- c("valuation_state", "stale_instrument_sessions", "frozen_instrument_sessions", "frozen_instruments",
  "longest_freeze_sessions", "max_frozen_gross_value", "max_frozen_equity_weight", "frozen_at_end_count",
  "frozen_at_end_value", "frozen_at_end_weight", "total_return", "total_return_if_frozen_worthless")
need_outcomes <- c("instrument_id", "source", "terminal_event", "choice", "assumption_label", "price", "quantity", "proceeds")
cat("class of summary(bt, what = 'valuation'):", paste(class(valuation), collapse = " "), "\n")
cat("valuation fields missing:", paste(setdiff(need_valuation, names(unclass(valuation))), collapse = " "), "\n")
cat("class of summary(bt, what = 'actions'):", paste(class(actions), collapse = " "), "\n")
cat("names of the actions summary:", paste(names(unclass(actions)), collapse = " "), "\n")
outcomes <- unclass(actions)$terminal_outcomes
cat("terminal_outcomes present:", !is.null(outcomes), "; columns missing:",
  paste(setdiff(need_outcomes, names(outcomes)), collapse = " "), "; rows:", if (is.null(outcomes)) NA else nrow(outcomes), "\n")
helper <- tryCatch(asNamespace("ledgr")$ledgr_result_assumption_warning(valuation, actions), error = function(e) paste("ERROR:", conditionMessage(e)))
cat("internal warning helper on the two replacements:", if (is.null(helper)) "NULL" else paste(class(helper), collapse = " "),
  if (is.character(helper)) substr(helper[[1L]], 1L, 120L) else "", "\n")
close(bt); ledgr_snapshot_close(snapshot)
