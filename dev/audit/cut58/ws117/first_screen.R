# Cut 58 WS117 (LDG-3434): first screens of the changed prints, on the Round 3
# cases (dev/audit/ws11a/round3/capture.R), at 80 and 120 columns.
#
#   Rscript first_screen.R <library> <out-prefix>
#
# Writes <out-prefix>.txt (every print) and <out-prefix>.csv (lines, widest
# line, lines over 80 columns, and the first line naming status, counts,
# failures, a material warning, an outcome or a pointer). Run on the base and
# the candidate library and compare.
args <- commandArgs(TRUE)
.libPaths(c(args[[1]], "C:/Users/maxth/AppData/Local/R/win-library/4.6"))
prefix <- args[[2]]
suppressPackageStartupMessages(library(ledgr))
Sys.setenv(TZ = "UTC")
work <- tempfile("ws117-first-screen-")
dir.create(work)
text_out <- file(paste0(prefix, ".txt"), open = "wt", encoding = "UTF-8")
rows <- list()
signals <- c(status = "Status|DONE|INCOMPLETE|FAILED", counts = "attempted:", failed = "[1-9][0-9]* failed|FAILED",
             warning = "Health warning|warning:", outcome = "no_fill|insufficient_cash|Outcomes:",
             pointer = "\\$issues|as_tibble|unclass\\(x\\)|x\\$degradation")
first <- function(x, pattern) { i <- grep(pattern, x); if (length(i)) i[[1L]] else NA_integer_ }
show <- function(id, value) {
  for (w in c(80L, 120L)) {
    old <- options(width = w)
    lines <- utils::capture.output(print(value))
    options(old)
    # Trailing tibble padding is dropped from the record (git diff --check).
    writeLines(c(if (length(rows)) "", sprintf("==== %s @ %d", id, w), sub(" +$", "", lines)), text_out)
    hits <- vapply(signals, function(p) first(lines, p), 1L)
    rows[[length(rows) + 1L]] <<- data.frame(case = id, width = w, lines = length(lines),
      widest = max(c(0L, nchar(lines, type = "width"))), over_80 = sum(nchar(lines, type = "width") > 80L),
      t(hits), check.names = FALSE)
  }
}
# Quickstart explanation of the first cash refusal (round 3 quick-why-all).
s <- ledgr_snapshot_from_df(ledgr_demo_bars, db_path = file.path(work, "demo.duckdb"), snapshot_id = "demo")
above_trend <- function(ctx, params) {
  trend <- ctx$sma_20
  if (!ledgr_passed_warmup(trend)) return(ctx$flat())
  above <- ctx$close > trend * (1 + params$buffer)
  targets <- ctx$flat()
  targets[above] <- params$qty
  targets
}
quick <- ledgr_experiment(s, above_trend, features = list(ledgr_ind_sma(20)),
                          opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero())
bt <- ledgr_run(quick, params = list(qty = 10, buffer = 0), run_id = "quickstart")
refusals <- ledgr_results(bt, "diagnostics")
refusals <- refusals[refusals$reason_code %in% "insufficient_cash", ]
first_refusal <- refusals[order(refusals$decision_ts_utc), ][1, ]
show("quick-why-all", ledgr_run_explain(bt, first_refusal$instrument_id))
show("quick-why", ledgr_run_explain(bt, first_refusal$instrument_id, first_refusal$decision_ts_utc))
close(bt)
# Sixteen candidates with one failure (round 3 mixed), and its review.
stress <- ledgr_experiment(s, function(ctx, params) {
  if (params$qty == 16) stop("Illustrative candidate failure")
  ctx$hold()
}, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
many_grid <- do.call(ledgr_grid_named, setNames(lapply(1:16, function(i) list(strategy = list(qty = i))),
                                               sprintf("case%02d", 1:16)))
batch <- ledgr_sweep(stress, many_grid, seed = 1L, stop_on_error = FALSE)
show("mixed", batch)
show("mixed-review", ledgr_sweep_review(batch, rank_by = desc(sharpe_ratio), n = 3))
many <- ledgr_sweep(quick, ledgr_strategy_grid(qty = c(5, 10), buffer = seq(0, 0.045, by = 0.005)), seed = 3L)
show("many-candidates", many)
picked <- ledgr_candidate(many, which = 1)
show("candidate", picked)
promoted <- ledgr_promote(quick, picked, run_id = "chosen", note = "Smallest position for the demonstration.")
show("promotion", ledgr_promotion_context(promoted))
close(promoted)
# The many-fold walk-forward case (round 3 many-folds and many-folds-grid).
bars2 <- ledgr_demo_bars[ledgr_demo_bars$instrument_id %in% c("DEMO_01", "DEMO_02") &
                         ledgr_demo_bars$ts_utc < ledgr_utc("2020-01-01"), ]
s2 <- ledgr_snapshot_from_df(bars2, db_path = file.path(work, "two.duckdb"), snapshot_id = "two_years")
crossing <- ledgr_experiment(s2, function(ctx, params) {
  t <- ctx$flat()
  ok <- is.finite(ctx$fast) & is.finite(ctx$slow)
  t[ok & ctx$fast > ctx$slow] <- params$qty
  t
}, features = ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("fast_n")), slow = ledgr_ind_sma(20)),
opening = ledgr_opening(10000), cost_model = ledgr_cost_zero())
crossed <- ledgr_grid_cross(features = ledgr_feature_grid(fast_n = c(5L, 10L)), strategy = data.frame(qty = c(0, 10)))
monthly <- ledgr_folds_rolling("2018-01-01", "2019-12-31", train_window = "6 months",
                               test_window = "2 months", step = "2 months")
long_wf <- ledgr_walk_forward(crossing, crossed, monthly, ledgr_rule_argmax("sharpe_ratio"), seed = 5L)
show("many-folds", long_wf)
show("many-folds-grid", ledgr_walk_forward_grid(s2, long_wf$session_id))
wpick <- ledgr_candidate(long_wf, fold_seq = 3L)
wprom <- ledgr_promote(crossing, wpick, run_id = "wf-chosen", note = "Fold three winner.")
show("wf-promotion", ledgr_promotion_context(wprom))
close(wprom)
invisible(lapply(long_wf$test_runs, close))
ledgr_snapshot_close(s2)
ledgr_snapshot_close(s)
close(text_out)
tab <- do.call(rbind, rows)
write.csv(tab, paste0(prefix, ".csv"), row.names = FALSE)
print(tab, right = FALSE)
cat("ledgr", as.character(utils::packageVersion("ledgr")), "from", find.package("ledgr"), "\n")
