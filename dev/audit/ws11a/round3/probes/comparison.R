# Walk-forward candidate comparison, session discovery and grid lookup.
# Builds a development-only projection from public values on the opened
# result (no extra query), exercises the score-state matrix and measures the
# 1,000-candidate Cut 56 workload.
# Rscript --vanilla comparison.R <probe-dir> <empty-output-dir> <repo-root>
args <- commandArgs(TRUE)
source(file.path(args[1], "common.R"))
out <- normalizePath(args[2], mustWork = TRUE)
source(file.path(args[3], "dev/bench/timing/protocols/cut56-assembly/workloads.R"))
suppressPackageStartupMessages(library(dplyr))
options(width = 120)

flags <- c("valuation_state", "frozen_instrument_sessions", "max_frozen_equity_weight",
           "frozen_at_end_value", "assumed_terminal_outcomes")

# ---- Prototype projection (not package code) --------------------------------
score_state <- function(present, value, status, complete, criterion_missing) {
  out <- rep("unknown", length(value))
  out[criterion_missing] <- "missing_criterion"
  ok <- !criterion_missing
  out[ok & !present] <- "no_evaluation"
  p <- ok & present
  out[p & status %in% "FAILED"] <- "failed"
  out[p & status %in% "INCOMPLETE" & is.na(value)] <- "withheld"
  out[p & status %in% "DONE" & is.finite(value)] <- "observed"
  out[p & status %in% "DONE" & !is.finite(value) & complete %in% TRUE] <- "undefined"
  out[p & status %in% "DONE" & !is.finite(value) & complete %in% FALSE] <- "withheld"
  out[p & status %in% "INCOMPLETE" & is.finite(value)] <- "incomplete"
  out
}
proto_comparison <- function(wf) {
  metric <- wf$selection_metric
  missing_metric <- length(metric) != 1L || is.na(metric)
  sc <- wf$scores
  fo <- wf$folds
  evaluation <- function(window) {
    rows <- sc[sc$window == window, , drop = FALSE]
    if (missing_metric) {
      rows <- rows[!duplicated(rows[c("fold_seq", "candidate_key")]), , drop = FALSE]
      rows$metric_value <- NA_real_
    } else rows <- rows[rows$metric_name == metric, , drop = FALSE]
    rows
  }
  tr <- evaluation("train")
  te <- evaluation("test")
  f <- match(tr$fold_seq, fo$fold_seq)
  sel_key <- fo$selected_candidate_key[f]
  selected <- !is.na(sel_key) & tr$candidate_key == sel_key
  source <- fo$selection_source[f]
  # The fold whose training produced a carried selection.
  origin <- vapply(seq_len(nrow(fo)), function(i) {
    j <- i
    while (j >= 1L && fo$selection_source[j] %in% "previous") j <- j - 1L
    if (j >= 1L && fo$selection_source[j] %in% "train") fo$fold_seq[j] else NA_integer_
  }, 1L)
  t <- match(tr$fold_seq, te$fold_seq)
  t[!selected] <- NA_integer_
  test_present <- !is.na(t)
  out <- tibble::tibble(
    session_id = tr$session_id, fold_seq = tr$fold_seq, fold_id = tr$fold_id,
    train_start_utc = fo$train_start_utc[f], train_end_utc = fo$train_end_utc[f],
    test_start_utc = fo$test_start_utc[f], test_end_utc = fo$test_end_utc[f],
    opening_state_policy = fo$opening_state_policy[f],
    selection_source = source, selection_metric = if (missing_metric) NA_character_ else metric,
    candidate_label = tr$candidate_label, params_hash = tr$params_hash,
    feature_params_hash = tr$feature_params_hash,
    selected = selected,
    source_fold_seq = ifelse(selected, origin[f], NA_integer_),
    selection_score = ifelse(selected & source %in% "train", tr$metric_value, NA_real_),
    selection_state = ifelse(!selected, "not_selected", ifelse(source %in% "previous", "previous", "selected")),
    test_run_id = ifelse(selected, fo$test_run_id[f], NA_character_),
    train_candidate_key = tr$candidate_key, train_status = tr$status,
    train_score = tr$metric_value,
    train_score_state = score_state(rep(TRUE, nrow(tr)), tr$metric_value, tr$status,
                                    tr$complete_performance, rep(missing_metric, nrow(tr))),
    test_candidate_key = te$candidate_key[t], test_status = te$status[t],
    test_score = te$metric_value[t],
    test_score_state = ifelse(selected,
      score_state(test_present, te$metric_value[t], te$status[t], te$complete_performance[t],
                  rep(missing_metric, nrow(tr))), "no_test")
  )
  for (fl in flags) {
    out[[paste0("train_", fl)]] <- tr[[fl]]
    out[[paste0("test_", fl)]] <- te[[fl]][t]
  }
  class(out) <- c("proto_candidate_comparison", class(out))
  out
}

# ---- Fixtures ----------------------------------------------------------------
bars <- subset(ledgr_demo_bars, instrument_id %in% c("DEMO_01", "DEMO_02") &
  ts_utc >= ledgr_utc("2019-01-01") & ts_utc <= ledgr_utc("2019-12-31"))
features <- ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("fast_n")), slow = ledgr_ind_sma(20))
# Quiet ranges keep every candidate flat; a fail range raises. Literals are
# written into the body because preflight refuses captured user data.
make_strategy <- function(quiet = list(), fail = NULL) {
  window <- function(r, action) sprintf(
    "  if (ctx$ts_utc >= ledgr::ledgr_utc('%s') && ctx$ts_utc <= ledgr::ledgr_utc('%s')) %s",
    r[1], r[2], action)
  body <- c("function(ctx, params) {", "  t <- ctx$flat()", "  if (params$qty == 0) return(t)",
            vapply(quiet, window, "", action = "return(t)"),
            if (!is.null(fail)) window(fail, "stop('planted test failure')"),
            "  ok <- is.finite(ctx$fast) & is.finite(ctx$slow)",
            "  t[ok & ctx$fast > ctx$slow] <- params$qty", "  t", "}")
  eval(parse(text = paste(body, collapse = "\n")), envir = globalenv())
}
grid <- ledgr_grid_cross(features = ledgr_feature_grid(fast_n = c(5L, 10L)),
                         strategy = data.frame(qty = c(0, 10)))
folds <- ledgr_folds_rolling("2019-01-01", "2019-12-31", train_window = "3 months",
                             test_window = "2 months", step = "2 months")
anchored <- ledgr_folds_anchored("2019-01-01", "2019-12-31", train_window_initial = "3 months",
                                 test_window = "2 months", step = "2 months")
session <- function(name, seed = NULL, quiet = list(), fail = NULL, f = folds) {
  s <- ledgr_snapshot_from_df(bars, db_path = file.path(out, paste0(name, ".duckdb")), snapshot_id = name)
  st <- make_strategy(quiet, fail)
  ex <- ledgr_experiment(s, st, features = features, opening = ledgr_opening(10000), cost_model = ledgr_cost_zero())
  wf <- tryCatch(
    ledgr_walk_forward(ex, grid, f, ledgr_rule_argmax("sharpe_ratio"), seed = seed),
    error = function(e) e)
  list(snapshot = s, wf = wf)
}
sessions <- list(
  seeded = session("seeded", seed = 7L),
  unseeded = session("unseeded"),
  anchored = session("anchored", seed = 7L, f = anchored),
  # No finite training score in fold 1 (none) and fold 3 (previous).
  fallback = session("fallback", seed = 7L,
                     quiet = list(c("2019-01-01", "2019-04-01"), c("2019-05-01", "2019-08-01"))),
  # The test window of fold 2 raises: a failed test invocation.
  failed = session("failed", seed = 7L, fail = c("2019-06-03", "2019-06-30"))
)
state_rows <- list()
for (nm in names(sessions)) {
  x <- sessions[[nm]]
  if (inherits(x$wf, "error")) {
    # The session persists before the error propagates; reopen it by its row.
    id <- DBI::dbGetQuery(ledgr:::get_connection(x$snapshot), "SELECT session_id FROM walk_forward_sessions")$session_id
    cat(nm, "raised", conditionMessage(x$wf), "; reopening", id, "\n")
    x$wf <- ledgr_walk_forward_open(x$snapshot, id)
    sessions[[nm]]$wf <- x$wf
  }
  cmp <- proto_comparison(x$wf)
  reopened <- proto_comparison(ledgr_walk_forward_open(x$snapshot, x$wf$session_id))
  live_vs_reopened <- isTRUE(all.equal(as.data.frame(cmp), as.data.frame(reopened), check.attributes = FALSE))
  st <- cmp |> count(fold_seq, selection_source, selection_state, train_score_state, test_score_state, name = "rows")
  st$session <- nm
  st$live_equals_reopened <- live_vs_reopened
  st$train_rows_in_scores <- sum(x$wf$scores$window == "train")
  state_rows[[nm]] <- st
  saveRDS(cmp, file.path(out, paste0(nm, "-comparison.rds")))
}
states <- bind_rows(state_rows)
write.csv(states, file.path(out, "comparison_states.csv"), row.names = FALSE)

# ---- The plausible wrong recipe: join train and test on candidate_key --------
wf <- sessions$seeded$wf
sc <- wf$scores
naive <- inner_join(
  sc |> filter(window == "train", metric_name == "sharpe_ratio") |> select(fold_seq, candidate_key, candidate_label, train = metric_value),
  sc |> filter(window == "test", metric_name == "sharpe_ratio") |> select(fold_seq, candidate_key, test = metric_value),
  by = c("fold_seq", "candidate_key"))
unseeded <- sessions$unseeded$wf$scores
naive_unseeded <- inner_join(
  unseeded |> filter(window == "train", metric_name == "sharpe_ratio") |> select(fold_seq, candidate_key, candidate_label, train = metric_value),
  unseeded |> filter(window == "test", metric_name == "sharpe_ratio") |> select(fold_seq, candidate_key, test = metric_value),
  by = c("fold_seq", "candidate_key"))
keys_repeat_across_folds <- unseeded |> filter(window == "train") |> distinct(fold_seq, candidate_key) |>
  count(candidate_key) |> summarise(max_folds = max(n))
writeLines(c(
  sprintf("seeded: natural join rows %d of %d folds with a test", nrow(naive), sum(!is.na(wf$folds$test_run_id))),
  sprintf("unseeded: natural join rows %d; a training key recurs in up to %d folds",
          nrow(naive_unseeded), keys_repeat_across_folds$max_folds)),
  file.path(out, "naive_join.txt"))

# ---- From a comparison row to its settings ----------------------------------
cmp <- proto_comparison(wf)
grid_tbl <- ledgr_walk_forward_grid(sessions$seeded$snapshot, wf$session_id)
looked_up <- cmp |>
  filter(selected) |>
  select(fold_seq, candidate_label, params_hash, feature_params_hash, train_score, test_score) |>
  left_join(grid_tbl |> select(-candidate_label), by = c("params_hash", "feature_params_hash")) |>
  tidyr::unnest_wider(params, names_sep = "_") |>
  tidyr::unnest_wider(feature_params, names_sep = "_")
capture <- c(
  "==== grid print (width 120) ====", capture.output(print(grid_tbl)),
  "==== selected rows with settings ====", capture.output(print(as.data.frame(looked_up))),
  "==== degradation print ====", capture.output(print(wf$degradation)),
  "==== prototype comparison, fold 3, width 120 ====",
  capture.output(print(tibble::as_tibble(cmp) |> filter(fold_seq == 3) |>
    select(fold_seq, candidate_label, selected, selection_state, train_score, train_score_state,
           test_score, test_score_state))))
options(width = 80)
capture <- c(capture, "==== degradation print width 80 ====", capture.output(print(wf$degradation)),
             "==== grid print width 80 ====", capture.output(print(grid_tbl)))
writeLines(capture, file.path(out, "comparison_displays.txt"))

# ---- Session discovery on a copy: what the public API offers today ----------
s <- sessions$fallback$snapshot
runs <- ledgr_run_list(s)
discover <- c(
  "==== ledgr_run_list columns ====", paste(names(runs), collapse = ", "),
  "==== run ids ====", paste(runs$run_id, collapse = ", "),
  sprintf("session id length %d; run-id prefix shows %s", nchar(sessions$fallback$wf$session_id),
          sub("^wf_([0-9a-f]+)_.*$", "\\1", runs$run_id[1])),
  "==== does any public run field carry the full session id? ====")
info <- ledgr_run_info(s, runs$run_id[1])
hits <- names(unlist(info))[grepl(sessions$fallback$wf$session_id, as.character(unlist(info)), fixed = TRUE)]
discover <- c(discover, if (length(hits)) hits else "no field of ledgr_run_info() contains it")
writeLines(discover, file.path(out, "discovery.txt"))
for (x in sessions) ledgr_snapshot_close(x$snapshot)

# ---- 1,000 candidates: eager construction cost ---------------------------------
s <- assembly_snapshot("walk", file.path(out, "thousand.duckdb"))
wf <- assembly_run(s, "walk")
assembly_check(wf, "walk")
time_it <- function(expr, n = 5L) {
  e <- substitute(expr); env <- parent.frame()
  vapply(seq_len(n), function(i) { t0 <- proc.time()[["elapsed"]]; eval(e, env); proc.time()[["elapsed"]] - t0 }, 0)
}
build <- time_it(proto_comparison(wf))
open_t <- time_it(ledgr_walk_forward_open(s, wf$session_id), 3L)
grid_t <- time_it(ledgr_walk_forward_grid(s, wf$session_id), 3L)
cmp <- proto_comparison(wf)
reopened <- ledgr_walk_forward_open(s, wf$session_id)
cost <- data.frame(
  quantity = c("comparison rows", "train score rows in memory", "build median s", "build max s",
               "open median s", "grid read median s", "comparison bytes", "scores bytes",
               "opened result bytes", "grid bytes", "live equals reopened"),
  value = c(nrow(cmp), sum(wf$scores$window == "train"), median(build), max(build), median(open_t),
            median(grid_t), as.numeric(object.size(cmp)), as.numeric(object.size(wf$scores)),
            as.numeric(object.size(reopened)), as.numeric(object.size(ledgr_walk_forward_grid(s, wf$session_id))),
            isTRUE(all.equal(as.data.frame(cmp), as.data.frame(proto_comparison(reopened)), check.attributes = FALSE))))
write.csv(cost, file.path(out, "comparison_cost.csv"), row.names = FALSE)
ledgr_snapshot_close(s)
cat("done\n")
