# Cut 58 closeout referral 1: partial-run Sharpe and volatility on INCOMPLETE
# candidates. Public API only. Usage:
#   Rscript repro_partial_sharpe.R <library> <output file>
# <library> is E:/ledgr-tmp/c58/base-lib (ledgr at d22beb29) or a track library.
args <- commandArgs(TRUE)
stopifnot(length(args) == 2L)
dir.create("E:/ledgr-tmp/c58/closeout/tmp", showWarnings = FALSE, recursive = TRUE)
sink(args[2], split = TRUE)
Sys.setenv(TMPDIR = "E:/ledgr-tmp/c58/closeout/tmp", TZ = "UTC")
.libPaths(c(args[1], "C:/Users/maxth/AppData/Local/R/win-library/4.6"))
suppressPackageStartupMessages(library(ledgr))
options(width = 120, pillar.width = 120, crayon.enabled = FALSE, cli.num_colors = 1)
cat("library:", args[1], "\nledgr", as.character(packageVersion("ledgr")), "\n", R.version.string, "\n\n")

# 14 open sessions. AAA rises smoothly but has no bar on session 9; BBB is
# noisy and complete. Holding AAA under ledgr_valuation_stale(0, "refuse")
# stops the run before session 9 (INCOMPLETE, 8 of 14 sessions).
dates <- as.Date("2025-01-06") + 0:13
sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open",
  session_open = "09:00:00", session_close = "16:00:00"), venue_id = "DEMO",
  knowledge = "assume_effective")
bar <- function(id, day, price) data.frame(
  ts_utc = as.POSIXct(day, tz = "UTC") + 16 * 3600, instrument_id = id,
  open = price, high = price, low = price, close = price, volume = 1000)
aaa <- 100 * cumprod(c(1, rep(c(1.010, 1.012), length.out = 13)))
bbb <- c(50, 51, 49.5, 51.5, 50.5, 52, 51, 50, 52.5, 51.5, 53, 52, 53.5, 54)
bars <- rbind(bar("AAA", dates[-9], aaa[-9]), bar("BBB", dates, bbb))
s <- ledgr_snapshot_from_df(bars, facts = ledgr_facts(sessions), price_basis = "split_adjusted")
buy_and_hold <- function(ctx, params) {
  targets <- ctx$flat()
  targets[[params$asset]] <- 10
  targets
}
ex <- ledgr_experiment(s, buy_and_hold, opening = ledgr_opening(10000),
  valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero())
grid <- ledgr_grid_named(complete = list(strategy = list(asset = "BBB")),
                         incomplete = list(strategy = list(asset = "AAA")))

cat("== 1. sweep rows ==\n")
sweep <- ledgr_sweep(ex, grid, seed = 1L)
cols <- c("candidate_id", "status", "completion_status", "complete_performance",
          "requested_end_utc", "achieved_end_utc", "stop_reason",
          "total_return", "annualized_return", "volatility", "sharpe_ratio")
print(as.data.frame(sweep)[, cols])

cat("\n== 2. print(sweep) ==\n")
print(sweep)

cat("\n== 3. ledgr_sweep_review(rank_by = desc(sharpe_ratio)) ==\n")
review <- ledgr_sweep_review(sweep, rank_by = desc(sharpe_ratio), n = 5)
cat("ranked candidate_id:", review$ranked$candidate_id, "\n")
cat("issues candidate_id:", review$issues$candidate_id, "\n")
cat("issues carry sharpe_ratio column:", "sharpe_ratio" %in% names(review$issues), "\n")
print(review)

cat("\n== 4. ledgr_candidate(sweep, 'incomplete') ==\n")
got <- tryCatch(ledgr_candidate(sweep, "incomplete"), error = function(e) e)
cat("refused:", inherits(got, "condition"), "class:", class(got)[1], "\n")
got <- tryCatch(ledgr_candidate(sweep, "incomplete", allow_failed = TRUE), error = function(e) e)
cat("refused with allow_failed = TRUE:", inherits(got, "condition"), "class:", class(got)[1], "\n")

cat("\n== 5. saved and reopened sweep keeps the prefix values ==\n")
ledgr_sweep_save(sweep, s, sweep_id = "partial")
reopened <- ledgr_sweep_open(s, "partial")
print(as.data.frame(reopened)[, c("candidate_id", "status", "volatility", "sharpe_ratio")])

cat("\n== 6. the same candidate as a committed run withholds them ==\n")
bt <- ledgr_run(ex, params = list(asset = "AAA"), run_id = "incomplete-run")
m <- ledgr_compute_metrics(bt)
cat("run status:", ledgr_run_info(s, "incomplete-run")$status,
    "| volatility:", m$volatility, "| sharpe_ratio:", m$sharpe_ratio,
    "| withheld:", paste(attr(m, "withheld"), collapse = ", "), "\n")
close(bt)

cat("\n== 7. walk-forward training (one fold, train sessions 1-10, test 11-14) ==\n")
folds <- ledgr_folds_rolling(dates[1], dates[14] + 1L, train_window = "10 days", test_window = "4 days")
wf <- ledgr_walk_forward(ex, grid = grid, folds = folds,
                         selection_rule = ledgr_rule_argmax("sharpe_ratio"), seed = 1L)
sc <- as.data.frame(wf$scores)
sc <- sc[sc$metric_name %in% c("sharpe_ratio", "volatility"),
         c("fold_seq", "window", "candidate_label", "status", "metric_name", "metric_value")]
print(sc[order(sc$window, sc$candidate_label, sc$metric_name), ], row.names = FALSE)
cat("fold selection:", as.character(wf$folds$selection_source), "| selected params:",
    ledgr_candidate(wf, fold_seq = 1L)$params$asset, "\n")
print(wf)
invisible(lapply(wf$test_runs, close))

done <- sweep$status == "DONE"
cat("\n== expected vs observed ==\n")
cat("expected: an INCOMPLETE candidate's volatility and sharpe_ratio are withheld (NA), as",
    "ledgr_compute_metrics() withholds them for an INCOMPLETE run (section 6).\n")
cat(sprintf("observed: sweep row 'incomplete' (%s) carries volatility %.4f and sharpe_ratio %.3f over its",
            sweep$status[!done], sweep$volatility[!done], sweep$sharpe_ratio[!done]),
    sprintf("prefix, printed beside 'complete' (%s, sharpe_ratio %.3f); only annualized_return is NA.\n",
            sweep$status[done], sweep$sharpe_ratio[done]))
cat("selection: review ranks", paste(review$ranked$candidate_id, collapse = ","),
    "| ledgr_candidate refuses the INCOMPLETE row | walk-forward selects asset",
    ledgr_candidate(wf, fold_seq = 1L)$params$asset, "although the INCOMPLETE prefix Sharpe is higher.\n")
ledgr_snapshot_close(s)
sink()
