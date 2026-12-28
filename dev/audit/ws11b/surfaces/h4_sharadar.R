# WS11b surfaces, H4 and H1 on a real private Sharadar sweep, promotion and
# walk-forward study, installed Cut 58 baseline, public calls only.
#
#   Rscript h4_sharadar.R <private build-state.json> <private-out-dir> <aggregate-notes.csv>
#
# The snapshot comes from the private adapter (e3_build.R, migrated copy).
# Private messages and objects stay in <private-out-dir> on E:. The notes CSV
# holds aggregates only: classes, counts, equalities, timings and condition
# classes; never instrument IDs, prices or condition messages.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])))
source(file.path(here, "common.R"))
suppressPackageStartupMessages({ library(dplyr); library(tidyr) })
args <- commandArgs(TRUE)
stopifnot(length(args) == 3L)
state <- jsonlite::read_json(args[[1]], simplifyVector = TRUE)
priv <- args[[2]]; notes_csv <- args[[3]]
dir.create(priv, recursive = TRUE, showWarnings = FALSE)
private_log <- file.path(priv, "private-conditions.txt")
attempt <- function(area, check, expr) {
  t0 <- clock()
  v <- tryCatch(expr, error = function(e) e)
  if (inherits(v, "error")) {
    cat(area, check, conditionMessage(v), "\n", file = private_log, append = TRUE)
    note(area, paste(check, "-> condition"), paste(class(v), collapse = "/"))
    return(NULL)
  }
  note(area, paste(check, "-> seconds"), round(clock() - t0, 2))
  v
}

# ---- Store: a working copy of the adapter-built snapshot --------------------
store <- file.path(priv, "store.duckdb")
if (!file.exists(store)) stopifnot(file.copy(state$snapshot_path, store))
t0 <- clock()
snapshot <- ledgr_snapshot_open(store, state$snapshot_id, verify = TRUE)
note("setup", "open with verify seconds", round(clock() - t0, 1))

momentum <- function(ctx, params) {
  score <- ledgr::ledgr_signal_return(ctx, params$lookback)
  selected <- ledgr::ledgr_select_top(score, n = params$n, within = ctx$buyable)
  weights <- ledgr::ledgr_weight_equal(selected)
  ledgr::ledgr_target_rebalance(ctx, weights = weights, invest_fraction = 0.95,
                                index_leavers = "keep", capital_base = "remaining_equity")
}
exp <-ledgr_experiment(snapshot, momentum, features = function(params) list(ledgr_ind_returns(params$lookback)),
                        schedule = ledgr_schedule_month_start(),
                        universe = ledgr_universe_members(state$universe_id),
                        valuation_policy = ledgr_valuation_stale(5L), cost_model = ledgr_cost_zero(),
                        opening = ledgr_opening(cash = 1e6, date = as.Date("2018-01-02")))
grid <- ledgr_strategy_grid(lookback = c(126L, 252L), n = c(10L, 20L, 40L))
note("setup", "grid candidates", nrow(as.data.frame(grid)))

# ---- H4-3: sweep with retention, review --------------------------------------
sw <- attempt("H4-3 sweep", "ledgr_sweep(retain = completed/closed, workers = 2)",
  ledgr_sweep(exp, grid, seed = 1L, workers = 2L,
              retain = ledgr_sweep_retention(returns = "completed", trades = "closed")))
if (is.null(sw)) { flush_notes(notes_csv); quit(status = 1L) }
note("H4-3 sweep", "status counts", paste(names(table(sw$status)), table(sw$status), sep = "=", collapse = " "))
note("H4-3 sweep", "candidates with trades", sum(sw$n_trades > 0, na.rm = TRUE))
saved <- attempt("H4-3 sweep", "ledgr_sweep_save", ledgr_sweep_save(sw, snapshot))
review <- attempt("H4-3 review", "ledgr_sweep_review(rank_by = desc(sharpe_ratio))",
                  ledgr_sweep_review(sw, rank_by = desc(sharpe_ratio), n = 3))
note("H4-3 review", "components", names(review))
note("H4-3 review", "ranked class", class(review$ranked))
note("H4-3 review", "top class", class(review$top))
note("H4-3 review", "ranked rows / top rows / issues rows", c(nrow(review$ranked), nrow(review$top), nrow(review$issues)))
# plain alternative: dplyr on the sweep
plain <- sw |> filter(status == "DONE") |> arrange(desc(sharpe_ratio))
note("H4-3 review", "plain dplyr ranking has same candidate order as review$ranked",
     identical(plain$candidate_id, review$ranked$candidate_id))
note("H4-3 review", "plain dplyr result keeps ledgr_sweep_results class", inherits(plain, "ledgr_sweep_results"))
c_plain <- attempt("H4-3 review", "ledgr_candidate(plain dplyr ranking, 1)", ledgr_candidate(plain, 1))
c_rev <- attempt("H4-3 review", "ledgr_candidate(review$ranked, 1)", ledgr_candidate(review$ranked, 1))
if (!is.null(c_plain) && !is.null(c_rev)) {
  note("H4-3 review", "same candidate from plain and review route", identical(c_plain$candidate_id, c_rev$candidate_id))
  note("H4-3 review", "selection_view rows plain/review",
       c(NROW(c_plain$selection_view), NROW(c_rev$selection_view)))
}
attempt("H4-3 review", "ledgr_candidate(review, 1) (pending-M1 Q6 shape)", ledgr_candidate(review, 1))

# ---- H1-1: retained-return projections on the real sweep ---------------------
long <- attempt("H1-1 returns", "ledgr_sweep_returns", ledgr_sweep_returns(sw))
wide <- attempt("H1-1 returns", "ledgr_sweep_returns_wide", ledgr_sweep_returns_wide(sw))
panel <- attempt("H1-1 returns", "ledgr_sweep_returns_panel", ledgr_sweep_returns_panel(sw))
mat <- attempt("H1-1 returns", "ledgr_sweep_returns_matrix", ledgr_sweep_returns_matrix(sw))
dfr <- attempt("H1-1 returns", "ledgr_sweep_returns_data_frame", ledgr_sweep_returns_data_frame(sw))
xt <- attempt("H1-1 returns", "ledgr_sweep_returns_xts", ledgr_sweep_returns_xts(sw))
note("H1-1 returns", "classes long|wide|panel|matrix|df|xts",
     c(class(long)[1], class(wide)[1], class(panel)[1], class(mat)[1], class(dfr)[1], class(xt)[1]))
note("H1-1 returns", "dims long|wide|matrix", c(paste(dim(long), collapse = "x"), paste(dim(wide), collapse = "x"), paste(dim(mat), collapse = "x")))
note("H1-1 returns", "panel components", names(panel))
note("H1-1 returns", "matrix values equal panel$matrix", same(unclass(mat), unclass(panel$matrix)))
note("H1-1 returns", "matrix identical to panel$matrix (incl. attributes)", identical(mat, panel$matrix))
note("H1-1 returns", "matrix attributes", names(attributes(mat)))
note("H1-1 returns", "as.matrix(panel) method exists", !inherits(try(as.matrix(panel), silent = TRUE), "try-error"))
if (!inherits(try(as.matrix(panel), silent = TRUE), "try-error"))
  note("H1-1 returns", "as.matrix(panel) values equal _matrix()", same(unclass(as.matrix(panel)), unclass(mat)))
note("H1-1 returns", "data_frame values equal matrix", same(as.matrix(dfr[, setdiff(names(dfr), c("ts_utc", "ts")), drop = FALSE]), mat))
note("H1-1 returns", "xts values equal matrix", same(unclass(zoo::coredata(xt)), unclass(mat)))
# ordinary R from the long form
pw <- long |> filter(status == "DONE") |> select(candidate_id, ts_utc, period_return) |>
  pivot_wider(names_from = candidate_id, values_from = period_return)
note("H1-1 returns", "pivot_wider(long) equals _wide() values", same(as.matrix(pw[, -1]), as.matrix(wide[, names(pw)[-1]])))
pm <- as.matrix(pw[-1, -1]); rownames(pm) <- NULL
note("H1-1 returns", "pivot_wider(long) minus first row equals matrix", same(pm, unname(mat)))
note("H1-1 returns", "first period_return NA in every candidate",
     all(tapply(long$period_return, long$candidate_id, function(x) is.na(x[[1]]))))
# panel built by the public constructor from the matrix or the long table
p2 <- attempt("H1-1 returns", "ledgr_return_panel(matrix, ts)", ledgr_return_panel(mat, ts = panel$ts_utc %||% panel$ts))
p3 <- attempt("H1-1 returns", "ledgr_return_panel(long DONE rows without first)",
              ledgr_return_panel(long |> filter(status == "DONE", !is.na(period_return)) |> select(candidate_id, ts_utc, period_return)))
pbo_a <- attempt("H4-1 validation", "ledgr_pbo(sweep, S = 4)", ledgr_pbo(sw, S = 4L))
pbo_b <- attempt("H4-1 validation", "ledgr_pbo(panel, S = 4)", ledgr_pbo(panel, S = 4L))
pbo_c <- if (!is.null(p2)) attempt("H4-1 validation", "ledgr_pbo(ledgr_return_panel(matrix), S = 4)", ledgr_pbo(p2, S = 4L))
attempt("H4-1 validation", "ledgr_pbo(plain matrix)", ledgr_pbo(mat, S = 4L))
if (!is.null(pbo_a) && !is.null(pbo_b)) {
  note("H4-1 validation", "pbo class", class(pbo_a))
  note("H4-1 validation", "pbo components", names(pbo_a))
  note("H4-1 validation", "pbo summary columns", names(tibble::as_tibble(pbo_a$summary)))
  note("H4-1 validation", "pbo metadata fields", names(pbo_a$metadata))
  num <- function(p) as.numeric(p$summary$pbo %||% p$summary$value %||% NA_real_)[[1]]
  note("H4-1 validation", "pbo sweep vs panel equal", same(num(pbo_a), num(pbo_b)))
  if (!is.null(pbo_c)) note("H4-1 validation", "pbo sweep vs constructor-from-matrix equal", same(num(pbo_a), num(pbo_c)))
  note("H4-1 validation", "pbo estimate (aggregate)", signif(num(pbo_a), 3))
  if (requireNamespace("pbo", quietly = TRUE)) {
    sharpe_cols <- function(x) apply(as.matrix(x), 2, function(r) mean(r) / stats::sd(r))
    ext <- attempt("H4-1 validation", "pbo::pbo(as.data.frame(matrix), s = 4, f = column Sharpe)",
                   pbo::pbo(as.data.frame(unclass(mat)), s = 4, f = sharpe_cols, threshold = 0))
    if (!is.null(ext)) note("H4-1 validation", "external pbo::pbo phi equals ledgr_pbo",
                            same(signif(ext$phi, 8), signif(num(pbo_a), 8)))
    if (!is.null(ext)) note("H4-1 validation", "external pbo::pbo phi (aggregate)", signif(ext$phi, 3))
  }
}
attempt("H4-1 validation", "ledgr_dsr(sweep) with default effective_trials", ledgr_dsr(sw))
et <- attempt("H4-1 validation", "ledgr_effective_trials(sweep)", ledgr_effective_trials(sw))
if (!is.null(et)) note("H4-1 validation", "effective trials (default clustering) / raw trials",
                       c(tibble::as_tibble(et)$effective_trials[[1]], tibble::as_tibble(et)$raw_trials[[1]]))
dsr <- attempt("H4-1 validation", "ledgr_dsr(sweep, effective_trials = completed candidates)",
               ledgr_dsr(sw, effective_trials = sum(sw$status == "DONE")))
mtr <- attempt("H4-1 validation", "ledgr_min_track_record(sweep)", ledgr_min_track_record(sw))
attempt("H4-1 validation", "ledgr_k_ratio(sweep) without periods_per_year", ledgr_k_ratio(sw))
kr <- attempt("H4-1 validation", "ledgr_k_ratio(sweep, periods_per_year = 252)", ledgr_k_ratio(sw, periods_per_year = 252))
for (nm in c("dsr", "et", "mtr", "kr")) {
  v <- get(nm)
  if (!is.null(v)) note("H4-1 validation", paste(nm, "class / tibble columns"),
                        c(class(v)[1], paste(names(tibble::as_tibble(v)), collapse = ",")))
}
if (!is.null(dsr)) note("H4-1 validation", "candidates with dsr_probability >= 0.5",
                        sum(tibble::as_tibble(dsr)$dsr_probability >= 0.5, na.rm = TRUE))

# ---- H4-2: business objective and filter -------------------------------------
objective <- attempt("H4-2 objective", "ledgr_business_objective(5 criteria)", ledgr_business_objective(
  ledgr_objective_diagnostic_threshold(dsr, column = "dsr_probability", threshold = 0.5),
  ledgr_objective_max_drawdown(0.5),
  ledgr_objective_min_trades(5L),
  ledgr_objective_positive_trajectory(0),
  ledgr_objective_stable_region(min_neighbors = 1L, metric = "sharpe_ratio", parameter_columns = c("lookback", "n"))
))
filt <- if (!is.null(objective)) attempt("H4-2 objective", "ledgr_sweep_filter(sweep, objective)", ledgr_sweep_filter(sw, objective))
if (!is.null(filt)) {
  ft <- tibble::as_tibble(filt)
  note("H4-2 objective", "filter tibble rows / columns", c(nrow(ft), ncol(ft)))
  note("H4-2 objective", "filter columns", names(ft))
  elig <- unique(ft$candidate_id[ft$eligible])
  note("H4-2 objective", "eligible candidates", length(elig))
  by_crit <- ft |> group_by(criterion_id) |> summarise(pass = sum(passed, na.rm = TRUE), .groups = "drop")
  note("H4-2 objective", "passes by criterion", paste(by_crit$criterion_id, by_crit$pass, sep = "=", collapse = " "))
  # plain-R equivalents of the two scalar criteria
  dd <- ft |> filter(grepl("drawdown", criterion_id))
  plain_dd <- sw |> filter(status == "DONE") |> transmute(candidate_id, ok = abs(max_drawdown) <= 0.5)
  note("H4-2 objective", "max_drawdown criterion equals dplyr abs(max_drawdown) <= 0.5",
       identical(sort(dd$candidate_id[dd$passed]), sort(plain_dd$candidate_id[plain_dd$ok])))
  mt <- ft |> filter(grepl("trades", criterion_id) & !grepl("even", criterion_id))
  plain_mt <- sw |> filter(status == "DONE") |> transmute(candidate_id, ok = n_trades >= 5)
  note("H4-2 objective", "min_trades criterion equals dplyr n_trades >= 5",
       identical(sort(mt$candidate_id[mt$passed]), sort(plain_mt$candidate_id[plain_mt$ok])))
  attempt("H4-2 objective", "ledgr_candidate(filter result, 1)", ledgr_candidate(filt, 1))
  # the documented route from eligibility to a promoted run
  pool <- sw |> filter(candidate_id %in% elig)
  note("H4-2 objective", "eligible pool keeps sweep class", inherits(pool, "ledgr_sweep_results"))
  if (nrow(pool)) {
    rv2 <- attempt("H4-2 objective", "ledgr_sweep_review(eligible pool)", ledgr_sweep_review(pool, rank_by = desc(sharpe_ratio)))
    cand <- if (!is.null(rv2)) attempt("H4-2 objective", "ledgr_candidate(eligible ranked, 1)", ledgr_candidate(rv2$ranked, 1))
  } else {
    cand <- c_rev
  }
} else {
  cand <- c_rev
}

# ---- Promotion, H1-3 and H1-4 -------------------------------------------------
bt <- attempt("promotion", "ledgr_promote(exp, candidate, run_id, note)",
              ledgr_promote(exp, cand, run_id = "ws11b_promoted", note = "WS11b surfaces probe: eligible by objective, best Sharpe"))
if (!is.null(bt)) {
  pc1 <- attempt("H1-3 promotion", "ledgr_promotion_context(bt)", ledgr_promotion_context(bt))
  pc2 <- attempt("H1-3 promotion", "ledgr_run_promotion_context(exp, run_id)", ledgr_run_promotion_context(exp, "ws11b_promoted"))
  info <- attempt("H1-3 promotion", "ledgr_run_info(snapshot, run_id)", ledgr_run_info(snapshot, "ws11b_promoted"))
  note("H1-3 promotion", "handle and experiment readers identical", identical(pc1, pc2))
  note("H1-3 promotion", "run_info$promotion_context class", class(info$promotion_context))
  note("H1-3 promotion", "run_info$promotion_context identical to handle reader", identical(unclass(info$promotion_context), unclass(pc1)))
  note("H1-3 promotion", "candidate_summary rows (population recorded)", NROW(pc1$candidate_summary))
  note("H1-3 promotion", "population recorded equals the eligible pool", NROW(pc1$candidate_summary) == length(if (exists("elig")) elig else character()))
  rec <- unlist(lapply(unclass(pc1), function(x) if (is.list(x)) names(x) else NULL))
  note("H1-3 promotion", "objective or filter evidence recorded (field name match)",
       any(grepl("objective|filter|eligib", c(names(pc1), rec), ignore.case = TRUE)))
  note("H1-3 promotion", "selection rank_by recorded (field name match)",
       any(grepl("rank", c(names(pc1), rec), ignore.case = TRUE)))
  f1 <- attempt("H1-4 fills", "ledgr_run_fills(bt)", ledgr_run_fills(bt))
  f2 <- attempt("H1-4 fills", "ledgr_results(bt, 'fills')", ledgr_results(bt, "fills"))
  note("H1-4 fills", "identical live", identical(f1, f2))
  note("H1-4 fills", "classes", c(paste(class(f1), collapse = "/"), paste(class(f2), collapse = "/")))
  note("H1-4 fills", "rows", NROW(f1))
  close(bt)
  attempt("H1-4 fills", "ledgr_run_fills(closed bt)", ledgr_run_fills(bt))
  attempt("H1-4 fills", "ledgr_results(closed bt, 'fills')", ledgr_results(bt, "fills"))
  ro <- attempt("H1-3 promotion", "ledgr_run_open(snapshot, run_id)", ledgr_run_open(snapshot, "ws11b_promoted"))
  if (!is.null(ro)) {
    pc3 <- attempt("H1-3 promotion", "ledgr_promotion_context(reopened)", ledgr_promotion_context(ro))
    note("H1-3 promotion", "reopened handle reader identical", identical(pc1, pc3))
    f3 <- attempt("H1-4 fills", "ledgr_run_fills(reopened)", ledgr_run_fills(ro))
    f4 <- attempt("H1-4 fills", "ledgr_results(reopened, 'fills')", ledgr_results(ro, "fills"))
    note("H1-4 fills", "identical reopened, and equal to live", c(identical(f3, f4), identical(f3, f1)))
    close(ro)
  }
}

# ---- H4-7 and H1-6: walk-forward ---------------------------------------------
folds <- ledgr_folds_anchored(start = as.Date("2018-01-02"), end = as.Date("2026-08-31"),
                              train_window_initial = "3 years", test_window = "1 year")
note("H4-7 walk-forward", "folds", NROW(folds))
wf <- attempt("H4-7 walk-forward", "ledgr_walk_forward(argmax sharpe, workers = 2)",
              ledgr_walk_forward(exp, grid = grid, folds = folds, selection_rule = ledgr_rule_argmax("sharpe_ratio"),
                                 seed = 1L, workers = 2L))
if (!is.null(wf)) {
  sid <- wf$session_id
  note("H4-7 walk-forward", "live components", names(wf))
  op <- attempt("H1-6 walk-forward", "ledgr_walk_forward_open(snapshot, id)", ledgr_walk_forward_open(snapshot, sid))
  sc <- attempt("H1-6 walk-forward", "ledgr_walk_forward_scores(snapshot, id)", ledgr_walk_forward_scores(snapshot, sid))
  fo <- attempt("H1-6 walk-forward", "ledgr_walk_forward_folds(snapshot, id)", ledgr_walk_forward_folds(snapshot, sid))
  gr <- attempt("H4-7 walk-forward", "ledgr_walk_forward_grid(snapshot, id)", ledgr_walk_forward_grid(snapshot, sid))
  ls <- attempt("H4-7 walk-forward", "ledgr_walk_forward_list(snapshot)", ledgr_walk_forward_list(snapshot))
  if (!is.null(op)) {
    note("H1-6 walk-forward", "scores by ID identical to open()$scores", identical(sc, op$scores))
    note("H1-6 walk-forward", "folds by ID identical to open()$folds", identical(fo, op$folds))
    note("H1-6 walk-forward", "scores by ID equal to live wf$scores (values)", same(as.data.frame(sc), as.data.frame(wf$scores)))
    note("H1-6 walk-forward", "folds by ID equal to live wf$folds (values)", same(as.data.frame(fo), as.data.frame(wf$folds)))
    note("H1-6 walk-forward", "scores rows / folds rows", c(NROW(sc), NROW(fo)))
    note("H4-7 walk-forward", "candidate_comparison rows / class", c(NROW(op$candidate_comparison), class(op$candidate_comparison)[1]))
    note("H4-7 walk-forward", "degradation rows", NROW(op$degradation))
    note("H4-7 walk-forward", "reopened test_runs element class", class(op$test_runs[[1]]))
  }
  for (k in 1:3) {
    attempt("H1-6 walk-forward", sprintf("timing open() repeat %d", k), ledgr_walk_forward_open(snapshot, sid))
    attempt("H1-6 walk-forward", sprintf("timing scores() repeat %d", k), ledgr_walk_forward_scores(snapshot, sid))
    attempt("H1-6 walk-forward", sprintf("timing folds() repeat %d", k), ledgr_walk_forward_folds(snapshot, sid))
  }
  attempt("H1-6 walk-forward", "open(unknown id)", ledgr_walk_forward_open(snapshot, "no_such_session"))
  attempt("H1-6 walk-forward", "scores(unknown id)", ledgr_walk_forward_scores(snapshot, "no_such_session"))
  attempt("H1-6 walk-forward", "folds(unknown id)", ledgr_walk_forward_folds(snapshot, "no_such_session"))
  for (i in seq_along(wf$test_runs)) if (inherits(wf$test_runs[[i]], "ledgr_backtest")) close(wf$test_runs[[i]])
}

ledgr_snapshot_close(snapshot)
saveRDS(list(sw_ids = sw$candidate_id), file.path(priv, "ids.rds"))
flush_notes(notes_csv)
cat("DONE\n")
