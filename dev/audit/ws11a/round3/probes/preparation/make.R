# Build the preparation-state probe store with public API only.
# Usage: Rscript --vanilla make.R <db_path>
suppressPackageStartupMessages(library(ledgr))
Sys.setenv(TZ = "UTC")
args <- commandArgs(TRUE)
db <- args[1]
if (file.exists(db)) stop("store exists; use a fresh path")
cat("ledgr", as.character(packageVersion("ledgr")), " TTR",
    as.character(packageVersion("TTR")), "\n")

mk_bars <- function(days, ids = c("AAA", "BBB"), hour = 0) {
  do.call(rbind, lapply(seq_along(ids), function(k) {
    p <- 10 * k + seq_along(days) + sin(seq_along(days))
    data.frame(ts_utc = as.POSIXct(days, tz = "UTC") + hour * 3600,
               instrument_id = ids[k], open = p, high = p + 1, low = p - 1,
               close = p + 0.5, volume = 1000)
  }))
}
days <- as.Date("2020-01-01") + 0:14
s <- ledgr_snapshot_from_df(mk_bars(days), db_path = db, snapshot_id = "main")

log <- list()
try_run <- function(case, expr) {
  res <- tryCatch({ bt <- force(expr); if (inherits(bt, "ledgr_backtest")) close(bt); "returned" },
                  error = function(e) paste0("ERROR [", class(e)[1], "] ", conditionMessage(e)))
  cat(sprintf("%-22s %s\n", case, substr(res, 1, 300)))
  log[[case]] <<- res
}

hold <- function(ctx, params) { t <- ctx$flat(); t[] <- 1; t }
custom <- ledgr_indicator("hl_range_2", fn = function(window) mean(window$high - window$low),
                          requires_bars = 2L, history_class = "bounded",
                          required_fields = c("high", "low"), params = list(note = "user"))
feats <- list(ledgr_ind_sma(3), custom)
exp_of <- function(strategy, features = list(), ...) {
  ledgr_experiment(s, strategy, features = features, opening = ledgr_opening(10000),
                   cost_model = ledgr_cost_zero(), ...)
}

# a. DONE, no features
try_run("a_done_nofeat", ledgr_run(exp_of(hold), run_id = "a_done_nofeat"))
# b. DONE, built-in + custom
try_run("b_done_feat", ledgr_run(exp_of(hold, feats), run_id = "b_done_feat"))
# c. DONE, TTR (vector and multi-output)
ttr <- list(ledgr_ind_ttr("SMA", "close", n = 3),
            ledgr_ind_ttr("BBands", "close", output = "up", n = 5))
try_run("c_done_ttr", ledgr_run(exp_of(hold, ttr), run_id = "c_done_ttr"))
# d. FAILED in the fold (strategy stop at a pulse)
boom <- function(ctx, params) {
  if (ctx$ts_utc >= as.POSIXct("2020-01-08", tz = "UTC")) stop("strategy boom at pulse")
  t <- ctx$flat(); t[] <- 1; t
}
try_run("d_failed_fold_feat", ledgr_run(exp_of(boom, feats), run_id = "d_failed_fold_feat"))
try_run("d_failed_fold_nofeat", ledgr_run(exp_of(boom), run_id = "d_failed_fold_nofeat"))
# f1. FAILED during feature preparation (indicator errors)
bad <- ledgr_indicator("bad_ind", fn = function(window) stop("indicator boom"),
                       requires_bars = 2L, history_class = "bounded", required_fields = "close")
try_run("f1_failed_prep_ind", ledgr_run(exp_of(hold, list(ledgr_ind_sma(3), bad)), run_id = "f1_failed_prep_ind"))
# f2. FAILED after features computed, before the attempt transaction
# (schedule with no decision pulse and no opening position).
try_run("f2_failed_sched_feat", ledgr_run(exp_of(hold, feats,
  schedule = ledgr_schedule_dates(as.Date("2021-06-01"))), run_id = "f2_failed_sched_feat"))
# f3. Same route without features
try_run("f3_failed_sched_nofeat", ledgr_run(exp_of(hold,
  schedule = ledgr_schedule_dates(as.Date("2021-06-01"))), run_id = "f3_failed_sched_nofeat"))
# f4. FAILED in strategy at first pulse, with features (rows expected)
first_boom <- function(ctx, params) stop("boom at first pulse")
try_run("f4_failed_first_feat", ledgr_run(exp_of(first_boom, feats), run_id = "f4_failed_first_feat"))
# f5. Retry of the fold failure: same run id, same experiment (resume route)
try_run("d_failed_fold_feat_retry", ledgr_run(exp_of(boom, feats), run_id = "d_failed_fold_feat"))
# f6. Retry of the preparation failure
try_run("f1_retry", ledgr_run(exp_of(hold, list(ledgr_ind_sma(3), bad)), run_id = "f1_failed_prep_ind"))

# e. INCOMPLETE (valuation stop), with and without features (declared sessions)
sdays <- as.Date("2020-01-01") + 0:9
sessions <- ledgr_facts_sessions(data.frame(session_date = sdays, status = "open",
  session_open = "09:00:00", session_close = "16:00:00"), venue_id = "DEMO",
  knowledge = "assume_effective")
sparse <- mk_bars(sdays[-4], ids = "AAA", hour = 16)
s2 <- ledgr_snapshot_from_df(sparse, db_path = db, snapshot_id = "sess",
                             facts = ledgr_facts(sessions), price_basis = "split_adjusted")
for (wf in c(FALSE, TRUE)) {
  id <- if (wf) "e_incomplete_feat" else "e_incomplete_nofeat"
  ex <- ledgr_experiment(s2, function(ctx, params) ctx$hold(), universe = "AAA",
    features = if (wf) list(ledgr_ind_sma(2)) else list(),
    opening = ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero())
  try_run(id, ledgr_run(ex, run_id = id))
}
# declared-sessions DONE with features (availability-active definitions)
ex <- ledgr_experiment(s2, function(ctx, params) ctx$hold(), universe = "AAA",
  features = list(ledgr_ind_sma(2), ledgr_ind_ttr("SMA", "close", n = 2)),
  opening = ledgr_opening(100), cost_model = ledgr_cost_zero())
try_run("b2_done_sessions_feat", ledgr_run(ex, run_id = "b2_done_sessions_feat"))

# h. sweep + candidate + promote, and walk-forward test runs, with features
qty <- function(ctx, params) { t <- ctx$flat(); t["AAA"] <- params$qty; t }
expq <- exp_of(qty, feats)
sw <- tryCatch(ledgr_sweep(expq, ledgr_strategy_grid(qty = c(1, 2))), error = identity)
if (inherits(sw, "error")) cat("sweep error:", conditionMessage(sw), "\n") else {
  cand <- ledgr_candidate(sw, 1L)
  try_run("h_promoted_feat", ledgr_promote(expq, cand, run_id = "h_promoted_feat"))
}
folds <- ledgr_folds_rolling("2020-01-01", "2020-01-15", train_window = "5 days", test_window = "4 days")
wfr <- tryCatch(ledgr_walk_forward(expq, ledgr_strategy_grid(qty = c(1, 2)), folds,
  ledgr_rule_argmax("total_return")), error = identity)
if (inherits(wfr, "error")) cat("walk-forward error:", conditionMessage(wfr), "\n") else {
  lapply(wfr$test_runs, function(x) try(close(x), silent = TRUE))
  cat("walk-forward test runs:", paste(vapply(wfr$test_runs, function(x) x$run_id, ""), collapse = ", "), "\n")
}

print(ledgr_run_list(s)[, c("run_id", "status")])
print(ledgr_run_list(s2)[, c("run_id", "status")])
ledgr_snapshot_close(s2)
ledgr_snapshot_close(s)
saveRDS(log, sub("\\.duckdb$", "_log.rds", db))
cat("done\n")
