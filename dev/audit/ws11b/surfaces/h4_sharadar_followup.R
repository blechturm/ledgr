# WS11b surfaces: follow-up on the private Sharadar store written by
# h4_sharadar.R. Reopened saved sweep, external PBO parity with the same
# metric, a strict objective that removes candidates, and what promotion
# records about that filter. Aggregates only.
#
#   Rscript h4_sharadar_followup.R <private build-state.json> <private-out-dir of h4_sharadar.R> <aggregate-notes.csv>
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])))
source(file.path(here, "common.R"))
suppressPackageStartupMessages(library(dplyr))
args <- commandArgs(TRUE)
state <- jsonlite::read_json(args[[1]], simplifyVector = TRUE)
priv <- args[[2]]; notes_csv <- args[[3]]
log <- file.path(priv, "private-conditions-followup.txt")
snapshot <- ledgr_snapshot_open(file.path(priv, "store.duckdb"), state$snapshot_id, verify = TRUE)
sl <- ledgr_sweep_list(snapshot)
note("reopen", "saved sweeps listed", nrow(sl))
sw <- attempt("reopen", "ledgr_sweep_open(snapshot, sweep_id)", ledgr_sweep_open(snapshot, sl$sweep_id[[1]]), log = log)
note("reopen", "reopened class", class(sw)[1])
note("reopen", "reopened retains returns", !is.null(attr(sw, "sweep_returns")))
p <- attempt("H4-1 validation", "ledgr_sweep_returns_panel(reopened)", ledgr_sweep_returns_panel(sw), log = log)
pbo_r <- attempt("H4-1 validation", "ledgr_pbo(reopened, S = 4)", ledgr_pbo(sw, S = 4L), log = log)
mat <- ledgr_sweep_returns_matrix(sw)
if (requireNamespace("pbo", quietly = TRUE) && !is.null(pbo_r)) {
  ext <- suppressWarnings(pbo::pbo(as.data.frame(unclass(mat)), s = 4L, f = function(x) colMeans(as.data.frame(x)),
                                   threshold = 0, allow_parallel = FALSE))
  note("H4-1 validation", "ledgr_pbo default metric name", pbo_r$summary$metric_name[[1]])
  note("H4-1 validation", "ledgr_pbo equals pbo::pbo with the same metric (colMeans)",
       isTRUE(all.equal(pbo_r$summary$pbo[[1]], ext$phi, tolerance = 1e-12)))
  sh <- function(x) apply(as.matrix(x), 2, function(r) mean(r) / stats::sd(r))
  pbo_s <- ledgr_pbo(sw, S = 4L, metric = sh, metric_name = "sharpe")
  ext_s <- suppressWarnings(pbo::pbo(as.data.frame(unclass(mat)), s = 4L, f = sh, threshold = 0, allow_parallel = FALSE))
  note("H4-1 validation", "ledgr_pbo(metric = Sharpe) equals pbo::pbo(f = Sharpe)",
       isTRUE(all.equal(pbo_s$summary$pbo[[1]], ext_s$phi, tolerance = 1e-12)))
}
am <- as.matrix(p)
note("H1-1 returns", "as.matrix(panel) dims vs _matrix() dims", c(paste(dim(am), collapse = "x"), paste(dim(mat), collapse = "x")))
note("H1-1 returns", "as.matrix(panel) is base list coercion (mode list)", is.list(am))
note("H1-1 returns", "S3 methods for class ledgr_return_panel", paste(format(utils::methods(class = "ledgr_return_panel")), collapse = ","))
note("H1-1 returns", "S3 methods for class ledgr_sweep_results (as.*)", paste(grep("^as", format(utils::methods(class = "ledgr_sweep_results")), value = TRUE), collapse = ","))
note("H1-1 returns", "panel$matrix values equal _matrix()", same(unclass(p$matrix), unclass(mat)))

# A strict objective that removes candidates, then the documented route to promotion.
exp <- ledgr_experiment(snapshot, function(ctx, params) {
  score <- ledgr::ledgr_signal_return(ctx, params$lookback)
  selected <- ledgr::ledgr_select_top(score, n = params$n, within = ctx$buyable)
  ledgr::ledgr_target_rebalance(ctx, weights = ledgr::ledgr_weight_equal(selected), invest_fraction = 0.95,
                                index_leavers = "keep", capital_base = "remaining_equity")
}, features = function(params) list(ledgr_ind_returns(params$lookback)), schedule = ledgr_schedule_month_start(),
universe = ledgr_universe_members(state$universe_id), valuation_policy = ledgr_valuation_stale(5L),
cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1e6, date = as.Date("2018-01-02")))
median_trades <- stats::median(sw$n_trades)
objective <- ledgr_business_objective(ledgr_objective_min_trades(as.integer(ceiling(median_trades))))
filt <- ledgr_sweep_filter(sw, objective)
ft <- tibble::as_tibble(filt)
elig <- unique(ft$candidate_id[ft$eligible])
note("H4-2 objective", "strict objective: eligible / evaluated", c(length(elig), length(unique(ft$candidate_id))))
pool <- sw |> filter(candidate_id %in% elig)
rv <- ledgr_sweep_review(pool, rank_by = desc(sharpe_ratio))
cand <- ledgr_candidate(rv$ranked, 1)
bt <- attempt("H4-2 objective", "ledgr_promote(eligible-pool candidate)", ledgr_promote(exp, cand, run_id = "ws11b_promoted_strict",
              note = "WS11b: eligible under a min-trades objective, best Sharpe"), log = log)
if (!is.null(bt)) {
  pc <- ledgr_promotion_context(bt)
  note("H4-2 objective", "promotion candidate_summary rows (population) vs eligible pool", c(NROW(pc$candidate_summary), length(elig)))
  flat <- names(unlist(unclass(pc)))
  note("H4-2 objective", "objective hash recorded anywhere in promotion context",
       any(vapply(unlist(unclass(pc)), function(v) is.character(v) && identical(v, filt$metadata$business_objective_hash %||% ft$business_objective_hash[[1]]), TRUE)))
  note("H4-2 objective", "ranking expression recorded (field names containing rank)", any(grepl("rank", flat)))
  note("H4-2 objective", "note recorded", identical(pc$note, "WS11b: eligible under a min-trades objective, best Sharpe"))
  close(bt)
}
ledgr_snapshot_close(snapshot)
flush_notes(notes_csv)
cat("DONE\n")
