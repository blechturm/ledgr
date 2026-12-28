# Task 6: reopen a colleague's experiment and explain the same decision independently.
# Two processes: mode "make" is the author (writes a store, records the author's
# own explanation, closes everything, copies the file to a handoff folder and moves
# the original away); mode "read" is the colleague (a fresh process with the copy's
# path only). Fixtures: research_ux/handoff.R and the WS11 portability note
# (ws11_research_exercise.md "Facilitator follow-up").
source(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)))), "common.R"))
wf_open_log("task6")

author_dir <- file.path(wf_scratch, "task6_author")
handoff_dir <- file.path(wf_scratch, "task6_handoff")
author_store <- file.path(author_dir, "study.duckdb")
handoff_store <- file.path(handoff_dir, "study.duckdb")
t_dec <- ledgr_utc("2019-01-22")

if (wf_mode == "make") {
  dir.create(author_dir, showWarnings = FALSE); dir.create(handoff_dir, showWarnings = FALSE)
  for (p in c(author_store, handoff_store, paste0(author_store, ".moved"))) if (file.exists(p)) unlink(p)
  bars <- ledgr_demo_bars |>
    filter(instrument_id %in% c("DEMO_01", "DEMO_02"),
           between(ts_utc, ledgr_utc("2019-01-01"), ledgr_utc("2019-06-28")))
  snap <- ledgr_snapshot_from_df(bars, snapshot_id = "study", db_path = author_store)
  features <- ledgr_feature_map(fast = ledgr_ind_sma(3L), slow = ledgr_ind_sma(ledgr_param("slow_n")))
  crossover <- function(ctx, params) {
    target <- ctx$flat()
    ready <- is.finite(ctx$fast) & is.finite(ctx$slow)
    target[ready & ctx$fast > ctx$slow] <- params$qty
    target
  }
  exp <- ledgr_experiment(snap, crossover, features = features,
                          opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero())
  sw <- ledgr_sweep(exp, ledgr_grid_cross(features = ledgr_feature_grid(slow_n = c(8L, 12L)),
                                          strategy = ledgr_strategy_grid(qty = c(5, 10))), seed = 3L)
  ledgr_sweep_save(sw, snap, sweep_id = "slow_qty_sweep", note = "author sweep")
  cand <- ledgr_candidate(sw |> arrange(desc(sharpe_ratio)), 1)
  bt <- ledgr_promote(exp, cand, run_id = "promoted", note = "Best Sharpe in sample.")
  why <- ledgr_run_explain(bt, "DEMO_01", t_dec)
  author <- tibble::as_tibble(why) |> select(run_id, ts_utc, instrument_id, quantity, target_after_risk,
                                             execution_ts_utc, execution_outcome, resulting_position)
  pulse <- ledgr_pulse_snapshot(exp, ts_utc = t_dec, params = cand$params, feature_params = cand$feature_params)
  author$fast <- pulse$fast[["DEMO_01"]]; author$slow <- pulse$slow[["DEMO_01"]]
  close(pulse)
  saveRDS(author, file.path(handoff_dir, "author_account.rds"))
  show("author's account of the DEMO_01 decision", author, width = 140L)
  folds <- ledgr_folds_rolling(start = "2019-01-01", end = "2019-06-28", train_window = "3 months",
                               test_window = "1 month", step = "1 month")
  wf <- ledgr_walk_forward(exp, grid = ledgr_grid_cross(features = ledgr_feature_grid(slow_n = c(8L, 12L)),
                                                       strategy = ledgr_strategy_grid(qty = 5)),
                           folds = folds, selection_rule = ledgr_rule_argmax("sharpe_ratio"), seed = 9L)
  invisible(lapply(wf$test_runs, close))
  close(bt)
  ledgr_snapshot_close(snap)
  ok <- file.copy(author_store, handoff_store)
  check("store copied to the handoff folder", ok)
  check("original moved away so the copy cannot reach it", file.rename(author_store, paste0(author_store, ".moved")))
  note("done")
  close(wf_log)
  quit(save = "no")
}

# ---- mode read: the colleague, in a fresh process, with the path only ----------
author <- readRDS(file.path(handoff_dir, "author_account.rds"))
show("ledgr_snapshot_list(path)", ledgr_snapshot_list(handoff_store), width = 100L)
snap <- ledgr_snapshot_open(handoff_store, "study", verify = TRUE)
show("ledgr_run_list(snapshot) at 80 columns", ledgr_run_list(snap), width = 80L)
show("ledgr_sweep_list(snapshot)", ledgr_sweep_list(snap), width = 100L)
show("ledgr_walk_forward_list(snapshot)", ledgr_walk_forward_list(snap), width = 100L)

bt <- ledgr_run_open(snap, "promoted")
show("print(bt) on the copy at 80 columns", bt, width = 80L)
pc <- ledgr_promotion_context(bt)
show("ledgr_promotion_context(bt) on the copy", pc, width = 80L)
why <- ledgr_run_explain(bt, "DEMO_01", t_dec)
mine <- tibble::as_tibble(why) |> select(run_id, ts_utc, instrument_id, quantity, target_after_risk,
                                         execution_ts_utc, execution_outcome, resulting_position)
check("colleague's recorded decision equals the author's (target, outcome, attempt, position)",
      isTRUE(all.equal(as.data.frame(mine), as.data.frame(author[names(mine)]))))
info <- ledgr_run_info(snap, "promoted")
show("ledgr_run_info: params and feature_params", list(params = info$params, feature_params = info$config$feature_params))
prep <- ledgr_run_preparation(snap, "promoted")
show("ledgr_run_preparation on the copy", prep |> select(feature_id, kind, params, requires_bars), width = 100L)
src <- ledgr_run_strategy(snap, "promoted", trust = FALSE)
show("strategy source text (inspected, not executed)", src$strategy_source_text)

# Indicator values behind the decision, without executing recovered code:
# rebuild the definitions from the preparation record by hand (snapshot form).
n_by_id <- vapply(prep$params, function(p) as.integer(p$n), integer(1))
defs <- lapply(n_by_id, function(n) ledgr_ind_sma(n))
pulse <- ledgr_pulse_snapshot(snap, universe = c("DEMO_01", "DEMO_02"), ts_utc = t_dec, features = defs)
vals <- ledgr_pulse_features(pulse) |> filter(instrument_id == "DEMO_01")
show("colleague's recomputed indicator values at the decision (snapshot form)", vals)
close(pulse)
check("recomputed fast/slow equal the author's values",
      isTRUE(all.equal(sort(vals$feature_value), sort(c(author$fast, author$slow)))))

# The experiment-bound promotion reader needs an experiment the colleague lacks.
stub_exp <- ledgr_experiment(snap, function(ctx, params) ctx$flat(), opening = ledgr_opening(cash = 1),
                             cost_model = ledgr_cost_zero())
rpc <- attempt("ledgr_run_promotion_context(stub experiment, 'promoted')",
               ledgr_run_promotion_context(stub_exp, "promoted"), print_value = FALSE)
if (!inherits(rpc, "error")) check("experiment-bound reader equals the handle reader on the copy",
                                   isTRUE(all.equal(unclass(rpc), unclass(pc))))
sw <- ledgr_sweep_open(snap, "slow_qty_sweep")
show("reopened sweep, first rows at 80 columns", sw, width = 80L)
show("promotion context: source record", pc$source)
note("names(pc$source_sweep): ", paste(names(pc$source_sweep), collapse = ", "))
show("ledgr_sweep_info(saved sweep)", ledgr_sweep_info(sw))
src_id <- pc$source_sweep$sweep_id
note("source sweep id recorded on the promotion: ", paste(src_id, collapse = ", "))
attempt("ledgr_sweep_open(snapshot, <promotion's recorded source sweep id>)",
        ledgr_sweep_open(snap, src_id[[1]]), print_value = FALSE)
note("saved sweep ids in the file: ", paste(ledgr_sweep_list(snap)$sweep_id, collapse = ", "))
cmp_ok <- identical(pc$selected_candidate$candidate_id, ledgr_candidate(sw |> arrange(desc(sharpe_ratio)), 1)$candidate_id)
check("colleague re-derives the promoted candidate from the saved sweep", cmp_ok)
sid <- ledgr_walk_forward_list(snap)$session_id[[1]]
wf <- ledgr_walk_forward_open(snap, sid)
show("reopened walk-forward on the copy at 80 columns", wf, width = 80L)
first_test <- tibble::as_tibble(wf$candidate_comparison) |> filter(selected, !is.na(test_run_id)) |> slice_head(n = 1)
tr <- ledgr_run_open(snap, first_test$test_run_id)
check("held-out run opens on the copy by its documented test_run_id", inherits(tr, "ledgr_backtest"))
attempt("summary(tr, what = 'completion') on the copy", summary(tr, what = "completion"), width = 80L)
close(tr)
close(bt)
ledgr_snapshot_close(snap)
note("done")
close(wf_log)
