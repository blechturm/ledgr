# Task 5: compare candidates and evaluate the selection out of sample.
# Fixtures: walk-forward.qmd design (SMA crossover on two demo instruments) with a
# larger grid; research_ux/selection.R (two quantity variants, one fold) for the
# "was the alternative ever tested?" question. WS11a questions C and D.
# Q6 (ledgr_candidate on a sweep review) is pending M1; the probe records Cut 58 behaviour.
source(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)))), "common.R"))
wf_open_log("task5")

store <- wf_store("task5")
all_bars <- ledgr_demo_bars |>
  filter(instrument_id %in% c("DEMO_01", "DEMO_02"),
         between(ts_utc, ledgr_utc("2019-01-01"), ledgr_utc("2019-12-31")))
train_bars <- all_bars |> filter(ts_utc <= ledgr_utc("2019-06-30"))
snap_train <- ledgr_snapshot_from_df(train_bars, db_path = store, snapshot_id = "train")
features <- ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("fast_n")),
                              slow = ledgr_ind_sma(ledgr_param("slow_n")))
exp_train <- ledgr_experiment(snap_train, ledgr_demo_sma_crossover_strategy(), features = features,
                              opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero())
grid <- ledgr_grid_cross(features = ledgr_feature_grid(fast_n = c(5L, 10L, 15L), slow_n = c(20L, 30L)),
                         strategy = ledgr_strategy_grid(qty = 5, threshold = c(0, 0.5)))

# ---- Compare candidates in sample -------------------------------------------
sw <- ledgr_sweep(exp_train, grid, seed = 7L)
show("print(sweep) at 80 columns", sw, width = 80L)
review <- ledgr_sweep_review(sw, rank_by = desc(sharpe_ratio))
show("print(review) at 80 columns", review, width = 80L)

# Q6, pending M1: the accepted future call shape.
q6 <- attempt("Q6 shape: ledgr_candidate(review, 1)  [pending-M1]", ledgr_candidate(review, 1))
q6b <- attempt("Q6 shape on review$ranked: ledgr_candidate(review$ranked, 1)", ledgr_candidate(review$ranked, 1))
q6c <- attempt("review$top: ledgr_candidate(review$top, 1)", ledgr_candidate(review$top, 1))
# Cut 58 working route: rank the sweep itself with dplyr, then extract by position.
ranked <- sw |> filter(status == "DONE") |> arrange(desc(sharpe_ratio))
note("class of the arranged sweep: ", paste(class(ranked), collapse = ", "))
cand <- ledgr_candidate(ranked, 1)
show("candidate from the arranged sweep", cand)
check("arranged-sweep candidate equals review's top row",
      identical(cand$candidate_id, review$top$candidate_id[[1]]))
promoted <- ledgr_promote(exp_train, cand, run_id = "promoted_train",
                          note = "Top in-sample Sharpe among completed candidates.")
pc <- ledgr_promotion_context(promoted)
show("print(ledgr_promotion_context(bt)) at 80 columns", pc, width = 80L)
note("names(promotion_context): ", paste(names(pc), collapse = ", "))

# Parameter sensitivity (WS11a D) from returned values, task level only (agent C2 owns detail).
tidy <- tibble::as_tibble(sw) |>
  select(candidate_id, status, sharpe_ratio, total_return, params, feature_params) |>
  unnest_wider(feature_params) |> unnest_wider(params)
show("tidy parameter-by-metric table from the sweep", tidy)

# ---- Out of sample, route 1: promoted settings on the extended snapshot ---------
snap_full <- ledgr_snapshot_from_df(all_bars, db_path = store, snapshot_id = "full")
exp_full <- ledgr_experiment(snap_full, ledgr_demo_sma_crossover_strategy(), features = features,
                             opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero())
held <- attempt("promote the same candidate on the extended snapshot (default require_same_snapshot)",
                ledgr_promote(exp_full, cand, run_id = "promoted_full", note = "held-out check"), print_value = FALSE)
bt_full <- ledgr_promote(exp_full, cand, run_id = "promoted_full",
                         note = "Held-out check on the extended snapshot.", require_same_snapshot = FALSE)
ret <- ledgr_results(bt_full, "returns")
oos <- ret |> filter(ts_utc > ledgr_utc("2019-06-30"))
note("route 1 held-out compound return (author arithmetic over full-run rows after the cutoff): ",
     round(prod(1 + oos$period_return, na.rm = TRUE) - 1, 6))
note("route 1 caveat: the held-out window opens from the in-sample path's state, not a fresh opening")

# ---- Out of sample, route 2: walk-forward -------------------------------------
exp_wf <- exp_full
folds <- ledgr_folds_rolling(start = "2019-01-01", end = "2019-12-31", train_window = "6 months",
                             test_window = "2 months", step = "2 months")
wf <- ledgr_walk_forward(exp_wf, grid = grid, folds = folds,
                         selection_rule = ledgr_rule_argmax("sharpe_ratio"), seed = 2026L)
show("print(wf) at 80 columns", wf, width = 80L)
cmp <- wf$candidate_comparison
show("candidate_comparison print at 80 columns", cmp, width = 80L)
held_out <- tibble::as_tibble(cmp) |>
  group_by(fold_seq) |>
  summarise(candidates = n(), n_selected = sum(selected), tested = sum(!is.na(test_run_id)),
            selected_label = candidate_label[selected][1], source = selection_source[1],
            train = selection_score[selected][1],
            test = test_score[selected][1], test_state = test_score_state[selected][1], .groups = "drop")
show("per fold: how many candidates, which was tested, held-out score", held_out)
check("exactly the selected rows carry a test_run_id",
      all(is.na(cmp$test_run_id[!cmp$selected])) && all(!is.na(cmp$test_run_id[cmp$selected])))
show("not-selected test_score_state values", table(cmp$test_score_state[!cmp$selected]))
# Settings of the selected candidate: the documented grid join.
grid_tbl <- ledgr_walk_forward_grid(snap_full, wf$session_id)
sel_settings <- tibble::as_tibble(cmp) |> filter(selected) |>
  left_join(tibble::as_tibble(grid_tbl), by = c("session_id", "params_hash", "feature_params_hash"))
show("selected rows joined to the session grid (settings)",
     sel_settings |> select(fold_seq, candidate_label.x, test_score, params, feature_params))
# Open one held-out run by its documented ID.
tr <- ledgr_run_open(snap_full, sel_settings$test_run_id[[1]])
show("held-out run opened by test_run_id", tr, width = 80L)
close(tr)
invisible(lapply(wf$test_runs, close))

# ---- Reopen the session -------------------------------------------------------
sessions <- ledgr_walk_forward_list(snap_full)
show("ledgr_walk_forward_list(snapshot)", sessions, width = 80L)
wf2 <- ledgr_walk_forward_open(snap_full, sessions$session_id[[1]])
check("reopened candidate_comparison equals live",
      isTRUE(all.equal(as.data.frame(wf2$candidate_comparison), as.data.frame(cmp))))
note("live wf$test_runs element classes: ", paste(unique(vapply(wf$test_runs, function(x) class(x)[1], "")), collapse = ", "))
note("reopened wf2$test_runs class: ", paste(class(wf2$test_runs), collapse = ", "),
     "; element classes: ", paste(unique(vapply(wf2$test_runs, function(x) class(x)[1], "")), collapse = ", "))
attempt("the vignette's cleanup on the reopened session: invisible(lapply(wf2$test_runs, close))",
        invisible(lapply(wf2$test_runs, close)), print_value = FALSE)

# ---- Selection.R: two quantity variants, one fold ------------------------------
day <- as.Date("2025-01-06") + c(0:4, 7:11)
price <- c(100, 100, 102, 104, 106, 106, 106, 104, 102, 100)
sb <- data.frame(ts_utc = as.POSIXct(day, tz = "UTC"), instrument_id = "AAA",
                 open = price, high = price, low = price, close = price, volume = 1000)
snap_s <- ledgr_snapshot_from_df(sb, price_basis = "split_adjusted", db_path = wf_store("task5s"), snapshot_id = "sel")
hold <- function(ctx, params) { t <- ctx$flat(); t[] <- params$qty; t }
exp_s <- ledgr_experiment(snap_s, hold, opening = ledgr_opening(cash = 1000), cost_model = ledgr_cost_zero())
fold <- ledgr_folds_rolling(day[1], day[10] + 1L, train_window = "7 days", test_window = "5 days")
grid_s <- ledgr_grid_named(one_share = list(strategy = list(qty = 1L)), two_shares = list(strategy = list(qty = 2L)))
wf_s <- ledgr_walk_forward(exp_s, grid = grid_s, folds = fold,
                           selection_rule = ledgr_rule_argmax("annualized_return"), seed = 1L)
show("selection case: candidate_comparison, selected vs alternative",
     tibble::as_tibble(wf_s$candidate_comparison) |>
       select(candidate_label, selected, selection_score, selection_state, test_score, test_score_state, test_run_id),
     width = 140L)
invisible(lapply(wf_s$test_runs, close))
close(promoted); close(bt_full)
ledgr_snapshot_close(snap_s); ledgr_snapshot_close(snap_train); ledgr_snapshot_close(snap_full)
note("done")
close(wf_log)
