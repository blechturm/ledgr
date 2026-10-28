# Planning prerequisite only: do existing public APIs cover rank and PIT inputs?
args <- commandArgs(TRUE)
gut <- "--gut" %in% args
args <- setdiff(args, "--gut")
root <- "C:/Users/maxth/ledgr-wt/ws3-peer-oracle"
lib <- "C:/Users/maxth/AppData/Local/Temp/ledgr-ws3-library-891c23c8"
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
out <- if (length(args)) args[1L] else file.path(root, "dev/spikes/peer_suite_cut3/evidence")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
rank_rule <- function(ctx, params) {
  score <- ledgr_signal_feature(ctx, "return_10")
  selected <- ledgr_select_top_n(score, 3L, partial = "allow")
  ledgr_target_quantity(selected, ctx, qty = 1)
}
pit_rule <- function(ctx, params) {
  target <- ctx$hold()
  target[ctx$vec$admissible & ctx$vec$member] <- 1
  target[!ctx$vec$member] <- 0
  target
}
run <- function(label, bars, facts = NULL, instruments = NULL, strategy,
                features = list(), universe = NULL) {
  snapshot <- ledgr_snapshot_from_df(bars, facts = facts, instruments_df = instruments,
    snapshot_id = paste0("cut3_", label), price_basis = "split_adjusted")
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(snapshot, strategy, features = features, universe = universe,
    opening = ledgr_opening(cash = 1e7),
    valuation_policy = if (is.null(facts)) NULL else ledgr_valuation_stale(2),
    cost_model = ledgr_cost_zero())
  bt <- suppressWarnings(ledgr_run(exp, run_id = paste0("cut3_", label), seed = 20260530L))
  on.exit(close(bt), add = TRUE)
  result <- list(fills = as.data.frame(ledgr_results(bt, "fills")),
    equity = as.data.frame(ledgr_results(bt, "equity")),
    diagnostics = as.data.frame(ledgr_results(bt, "diagnostics")))
  saveRDS(result, file.path(out, paste0(label, ".rds")), version = 3L)
  write.csv(result$fills, file.path(out, paste0(label, "_fills.csv")), row.names = FALSE)
  data.frame(case = label, fills = nrow(result$fills), pulses = nrow(result$equity),
    diagnostic_rows = nrow(result$diagnostics), terminal_equity = tail(result$equity$equity, 1L))
}
bars <- ledgr_sim_bars(12L, 90L, seed = 20260530L, start = "2020-01-01")
bars$ts_utc <- bars$ts_utc + 21 * 3600
rank <- run("rank", bars, strategy = if (gut) function(ctx, params) ctx$flat() else rank_rule,
  features = ledgr_feature_map(return_10 = ledgr_ind_returns(10L)))
x <- ledgr_sim_pit_inputs(paste0("PIT", 1:4), "2020-01-01", "2020-01-31", seed = 20260530L)
construct <- function(name, fn, frame) {
  spec <- x$recipe$constructors[[name]]
  do.call(fn, c(list(df = frame), spec[names(spec) != "enabled"]))
}
facts <- ledgr_facts(construct("sessions", ledgr_facts_sessions, x$sessions),
  construct("membership", ledgr_facts_membership_snapshots, x$membership),
  construct("lifetime", ledgr_facts_lifetime, x$lifetime),
  construct("trading_status", ledgr_facts_trading_status, x$trading_status),
  ledgr_facts_equity_corporate_actions(x$corporate_actions))
pit <- run("pit", x$bars, facts, x$instruments, strategy = pit_rule,
  universe = ledgr_universe_members(x$recipe$scopes$universe_id))
observed <- rbind(rank, pit)
stopifnot(all(observed$fills > 0L), all(observed$pulses > 0L))
write.csv(observed, file.path(out, "observations.csv"), row.names = FALSE)
writeLines(c("Installed product source: 891c23c8; planning-only, no peer or timing claim.",
  capture.output(sessionInfo())), file.path(out, "environment.txt"))
print(observed, row.names = FALSE)
