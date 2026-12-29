# Rscript --vanilla selection-keys.R output-directory old|new
# Run in two fresh installations with debug off. No mocked key or score.
library(ledgr)
arg <- commandArgs(TRUE)
old <- identical(arg[2L], "old")
stopifnot(!ledgr:::.ledgr_debug,
  identical(ledgr:::ledgr_walk_forward_candidate_schema_version, if (old) "v4" else "v5"))
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
eval(parse(text = readLines(file.path(here, "../spikes/inspection_cost/fixtures.R"))[3:12]))
f <- ledgr_folds_rolling("2020-01-01", "2020-01-12T23:59:59Z",
  train_window = "4 days", test_window = "4 days")
observe <- function(grid, metric) {
  s <- book(tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s, function(ctx, params) {
    t <- ctx$flat()
    if (ctx$close[["A001"]] >= 14 || isTRUE(ctx$close[["A001"]] > ctx$average[["A001"]])) {
      t[] <- if (ctx$close[["A001"]] < 14) params$early else params$k
    }
    t
  }, features = ledgr_feature_map(average = ledgr_ind_sma(2L)),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  if (metric != "sharpe_ratio") f <- ledgr_folds_rolling("2020-01-01", "2020-01-08T23:59:59Z",
    train_window = "4 days", test_window = "4 days")
  wf <- ledgr_walk_forward(ex, grid, f, ledgr_rule_argmax(metric), seed = 42L,
                           no_selection = "previous")
  on.exit(invisible(lapply(wf$test_runs, function(run) if (inherits(run, "ledgr_backtest")) close(run))), add = TRUE, after = FALSE)
  z <- wf$scores
  score <- z[z$window == "train" & z$metric_name == metric, ]
  first <- score[score$fold_seq == 1L, ]
  best <- first$candidate_key[first$metric_value == max(first$metric_value)]
  stopifnot(length(best) > 0L, identical(sort(best, method = "radix")[1L], wf$folds$selected_candidate_key[1L]))
  if (metric == "sharpe_ratio") stopifnot(length(best) == nrow(grid),
    identical(wf$folds$selection_source, c("train","previous")), all(is.na(score$metric_value[score$fold_seq == 2])))
  inspect <- function(bt) {
    state <- ledgr_state_reconstruct(bt$run_id, ledgr:::get_connection(s))
    d <- ledgr_results(bt, "diagnostics")
    ledger <- ledgr_results(bt, "ledger")
    stopifnot(all(ledger$run_id == bt$run_id), !anyDuplicated(ledger$event_id))
    list(params = bt$config$params, features = bt$config$feature_params, seed = bt$config$engine$seed,
      positions = state$positions, cash = state$cash,
      opening = bt$config$opening, ledger = ledger[setdiff(names(ledger), c("event_id", "run_id"))], fills = ledgr_results(bt, "fills"),
      equity = ledgr_results(bt, "equity"), decisions = d[setdiff(names(d),
        c("feature_identity_json", "detail_json", "feature_identity", "detail", "run_id"))])
  }
  runs <- lapply(unname(Filter(Negate(is.null), wf$test_runs)), inspect)
  if (metric == "sharpe_ratio" && nrow(grid) == 8L) {
    check <- function() {
      got <- ledgr_walk_forward_open(s, wf$session_id)
      # Fallback reuses the pair. Fold-specific keys include the new calendar.
      keys <- got$folds$selected_candidate_key
      selected <- score[score$candidate_key == keys[score$fold_seq], ]
      stopifnot(identical(keys, wf$folds$selected_candidate_key),
                identical(keys[1L], sort(best, method = "radix")[1L]),
                identical(selected$fold_seq, 1:2),
                length(unique(selected$params_hash)) == 1L,
                length(unique(selected$feature_params_hash)) == 1L,
                identical(got$folds$selection_source, c("train", "previous")),
                identical(got$scores, wf$scores))
      reread <- lapply(got$folds$test_run_id, function(id) {
        bt <- ledgr_run_open(s, id)
        on.exit(close(bt))
        inspect(bt)
      })
      # The old JSON read sorted opening names and lost vector types.
      # Require exact opening on live runs across versions, on both physical
      # copies within each version, and between live and read on native.
      if (old) for (j in 1:2) {
        stopifnot(identical(reread[[j]]$opening$cash, runs[[j]]$opening$cash),
                  identical(as.numeric(unlist(reread[[j]]$opening$positions)),
                            as.numeric(runs[[j]]$opening$positions)))
        stopifnot(identical(reread[[j]][-match("opening", names(reread[[j]]))],
                            runs[[j]][-match("opening", names(runs[[j]]))], num.eq = FALSE))
      } else stopifnot(identical(reread, unname(runs), num.eq = FALSE))
      reread
    }
    invisible(lapply(wf$test_runs, function(run) if (inherits(run, "ledgr_backtest")) close(run)))
    persisted <- check()
    path <- s$db_path
    ledgr_snapshot_close(s)
    copy <- tempfile(fileext = ".duckdb")
    stopifnot(file.copy(path, copy))
    s <- ledgr_snapshot_open(copy, verify = TRUE)
    stopifnot(identical(check(), persisted, num.eq = FALSE))
  }
  stopifnot(metric != "sharpe_ratio" || identical(runs[[1]]$params, runs[[2]]$params))
  list(id = wf$session_id, scores = score[order(score$fold_seq, score$params_hash),
    c("fold_seq","params_hash","feature_params_hash","metric_value","status","execution_seed")],
    keys = first[,c("candidate_key","params_hash","metric_value")], runs = unname(runs))
}
study <- function(early, metric) {
  grid <- data.frame(k = seq_along(early), early = early)
  a <- observe(grid, metric)
  b <- observe(grid[nrow(grid):1L, , drop = FALSE], metric)
  stopifnot(identical(a$id,b$id),identical(a$runs,b$runs),identical(a$scores,b$scores))
  if (metric != "sharpe_ratio") stopifnot(diff(range(a$keys$metric_value)) > 0)
  print(a$keys, width = Inf)
  print(vapply(a$runs, function(x) x$params$k, 0))
  a
}
result <- list(tied = study(rep(1,8), "sharpe_ratio"),
  strict = study(c(1,2), "annualized_return"), near = study(c(1,1+1e-8), "annualized_return"))

# Re-evaluate each pair separately with its original fold seeds. The
# linked run and event labels depend on session ID and are checked above.
fixed <- lapply(1:8, function(k) observe(data.frame(k = k, early = 1), "sharpe_ratio")$runs)
winner <- result$tied$runs[[1]]$params$k
stopifnot(identical(result$tied$runs, fixed[[winner]], num.eq = FALSE),
          all(vapply(fixed,function(pair) length(pair[[2]]$opening$positions)>0L, TRUE)))
result$fixed <- fixed
saveRDS(result,file.path(arg[1],paste0(arg[2],".rds")))
if (!old) {
  before <- readRDS(file.path(arg[1],"old.rds"))
  for (case in c("strict","near","tied")) {
    stopifnot(identical(before[[case]]$scores, result[[case]]$scores, num.eq = FALSE))
    if (case != "tied") stopifnot(identical(before[[case]]$runs, result[[case]]$runs, num.eq = FALSE))
  }
  stopifnot(identical(before$fixed, fixed, num.eq = FALSE))
  print(diff(range(result$near$keys$metric_value)), digits=16)
  for (arm in list(before, result)) {
    print(arm$tied$keys[1, ], width=Inf)
    print(lapply(arm$tied$runs,function(run) c(k=run$params$k,opening=run$opening$positions,
      fills=run$fills$qty, final=tail(run$equity$equity,1))))
  }
  cat("PASS\n")
}
