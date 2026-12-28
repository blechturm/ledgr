# Cut 58 WS117 (LDG-3434, LDG-3435): programmatic values are unchanged by the
# display work. Run once per installed library, then compare.
#
#   Rscript values_check.R capture <library> <out.rds>
#   Rscript values_check.R compare <base.rds> <candidate.rds> <report.csv>
#
# The capture builds the same sweep (heterogeneous settings, a failure and a
# warning), its saved and reopened copy, a review and an extracted candidate,
# and stores the values. Timing columns, the generated sweep ID and the save
# time are the only fields left out; they differ between any two processes.
args <- commandArgs(TRUE)
mode <- args[[1]]
if (identical(mode, "capture")) {
  .libPaths(c(args[[2]], "C:/Users/maxth/AppData/Local/R/win-library/4.6"))
  suppressPackageStartupMessages(library(ledgr))
  Sys.setenv(TZ = "UTC")
  bars <- ledgr_demo_bars[ledgr_demo_bars$instrument_id %in% c("DEMO_01", "DEMO_02") &
                          ledgr_demo_bars$ts_utc < ledgr_utc("2019-01-01"), ]
  db <- tempfile(fileext = ".duckdb")
  s <- ledgr_snapshot_from_df(bars, db_path = db, snapshot_id = "values")
  exp <- ledgr_experiment(s, function(ctx, params) {
    if (identical(params$side, "fail")) stop("deliberate candidate failure")
    if (identical(params$side, "warn") && ctx$ts_utc == "2018-03-01T00:00:00Z") warning("deliberate warning")
    t <- ctx$flat()
    ok <- is.finite(ctx$fast)
    t[ok & ctx$close > ctx$fast * (1 + params$buffer)] <- params$qty
    t
  }, features = ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("fast_n"))),
  opening = ledgr_opening(10000), cost_model = ledgr_cost_zero())
  grid <- ledgr_grid_named(
    plain = list(strategy = list(qty = 5, buffer = 0, side = "long"), feature = list(fast_n = 5L)),
    wide = list(strategy = list(qty = 10L, buffer = 0.01, side = "long", start = as.Date("2018-01-01")),
                feature = list(fast_n = 10L)),
    failed = list(strategy = list(qty = 5, buffer = 0, side = "fail"), feature = list(fast_n = 5L)),
    warned = list(strategy = list(qty = 5, buffer = 0.02, side = "warn"), feature = list(fast_n = 5L)))
  sweep <- suppressWarnings(ledgr_sweep(exp, grid, seed = 7L))
  ledgr_sweep_save(sweep, s, sweep_id = "values")
  reopened <- ledgr_sweep_open(s, "values")
  review <- ledgr_sweep_review(sweep, rank_by = desc(sharpe_ratio), n = 2)
  reopened_review <- ledgr_sweep_review(reopened, rank_by = desc(sharpe_ratio), n = 2)
  candidate <- ledgr_candidate(sweep, "wide")
  failed <- ledgr_candidate(sweep, "failed", allow_failed = TRUE)
  rows <- function(x) {
    x <- as.data.frame(x)
    x[setdiff(names(x), c("t_engine", "t_results", "t_fills_extract"))]
  }
  pick <- function(x) x[c("candidate_id", "status", "params", "feature_params", "execution_seed", "provenance",
                          "candidate_row", "selected_position", "selection_view")]
  unnamed <- function(x) {
    attr(x, "sweep_id") <- NULL
    saved <- attr(x, "saved_sweep", exact = TRUE)
    if (is.list(saved)) { saved$created_at_utc <- NULL; attr(x, "saved_sweep") <- saved }
    x
  }
  out <- list(
    sweep_rows = rows(sweep), reopened_rows = rows(reopened),
    review_top = unnamed(review$top), review_issues = unnamed(review$issues), review_counts = review$counts,
    reopened_top = unnamed(reopened_review$top), reopened_issues = unnamed(reopened_review$issues),
    candidate = pick(candidate), failed_candidate = pick(failed),
    plan_quantity_step = ledgr_experiment_plan(exp)$quantity_step)
  out$candidate$selection_view <- rows(out$candidate$selection_view)
  out$failed_candidate$selection_view <- rows(out$failed_candidate$selection_view)
  ledgr_snapshot_close(s)
  saveRDS(out, args[[3]])
  cat("captured", length(out), "values with ledgr", as.character(utils::packageVersion("ledgr")),
      "from", find.package("ledgr"), "\n")
} else if (identical(mode, "compare")) {
  base <- readRDS(args[[2]])
  cand <- readRDS(args[[3]])
  stopifnot(identical(names(base), names(cand)))
  report <- data.frame(value = names(base),
                       identical = vapply(names(base), function(k) identical(base[[k]], cand[[k]]), logical(1)))
  write.csv(report, args[[4]], row.names = FALSE)
  print(report, row.names = FALSE)
  cat(sum(report$identical), "of", nrow(report), "values identical\n")
} else {
  stop("mode must be capture or compare")
}
