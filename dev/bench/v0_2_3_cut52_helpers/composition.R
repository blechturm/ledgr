# WS89. From package root, installed candidate, debug on, two fresh sessions.
# Rscript --vanilla dev/bench/v0_2_3_cut52_helpers/composition.R write|read <scratch>
library(ledgr)
args <- commandArgs(TRUE)
box <- normalizePath(args[2], mustWork = TRUE)
path <- file.path(box, "author.duckdb")
moved <- file.path(box, "copy.duckdb")
script <- file.path(box, "helpers.R")
# Same public projections as economics.R. Verify the run-dependent fields
# before removing them. No hash of a selected subset stands for equality.
project <- function(bt) {
  on.exit(close(bt))
  fields <- c("equity","fills","ledger","diagnostics","trades","returns","availability")
  record <- lapply(fields, function(what) {
    x <- as.list(ledgr_results(bt, what))
    if (what == "ledger") {
      ids <- if (length(x$event_seq)) sprintf("%s_%08d", bt$run_id, x$event_seq) else character()
      stopifnot(identical(x$event_id, ids))
      x$event_id <- NULL
    }
    if (!is.null(x$run_id)) stopifnot(all(x$run_id == bt$run_id))
    x$run_id <- NULL
    x
  })
  names(record) <- fields
  record$completion <- ledgr_run_completion(bt)
  record
}
make <- function(s, fn, h = list()) ledgr_experiment(s, fn, helpers = h,
  opening = ledgr_opening(100000), features = list(ledgr_ind_returns(1L)), cost_model = ledgr_cost_zero())
grid <- data.frame(goal = c(4,6), gamma = c(0.1,0.25), lookback = c(10L,10L))
run <- function(ex, id) project(ledgr_run(ex, params = as.list(grid[2, ]), run_id = id, seed = 42))
if (args[1] == "read") {
  stopifnot(!file.exists(script), !file.exists(path), !exists("move_book"), !exists("fit_blocks"))
  s <- ledgr_snapshot_open(moved, "fixture")
  for (shape in c("transition","schur")) {
    ref <- readRDS(file.path(box, paste0(shape, ".rds")))
    for (reader in c("run", "sweep")) {
      fetch <- if (reader == "run") ledgr_run_strategy else ledgr_sweep_strategy
      plain <- fetch(s, shape)
      stopifnot(is.null(plain$strategy_function), identical(plain$strategy_source_capture_method, "composed_helpers"))
      fn <- fetch(s, shape, trust = TRUE)$strategy_function
      ex <- make(s, fn)
      stopifnot(identical(ex$strategy_admission$identity$digest, plain$strategy_identity),
                identical(run(ex, paste0(reader, shape)), ref))
    }
  }
  ledgr_snapshot_close(s)
  cat("RECOVERY PASS\n")
  quit("no")
}
stopifnot(args[1] == "write", !file.exists(path), !file.exists(moved),
          file.copy("dev/spikes/strategy_helpers/research.R", script))
work <- new.env()
sys.source("dev/bench/timing/protocols/cut52-helpers-1/workloads.R", work)
author <- new.env()
sys.source(script, author, keep.source = TRUE)
stopifnot(file.remove(script))
bars <- work$cut45_book(4L, 70L)
s <- ledgr_snapshot_from_df(bars, snapshot_id = "fixture", db_path = path, price_basis = "split_adjusted")
split <- sort(unique(bars$ts_utc))[35]
later <- bars$ts_utc > split & bars$instrument_id == "I001"
for (key in c("open","high","low","close")) bars[later,key] <- bars[later,key] * 1.5
alt <- ledgr_snapshot_from_df(bars, snapshot_id = "changed", price_basis = "split_adjusted")
folds <- ledgr_folds_rolling("2020-01-01","2020-03-30",train_window = "30 days",test_window = "30 days")
# A second caller for each pair and an independent substitution with no helper calls.
flip <- function(ctx, params) move_book(ctx, if (ctx$hold()[1] >= 4) 0 else params$goal)
inline_flip <- function(ctx, params) {
  q <- ctx$hold()
  goal <- if (q[1] >= 4) 0 else params$goal
  q[1] <- q[1] + min(2, max(-2, goal - q[1]))
  q
}
half <- function(ctx, params) {
  x <- ledgr_history_matrix(ctx, feature = "return_1", lookback = params$lookback, min_instruments = 4L)
  if (!ledgr_passed_warmup(x)) return(ctx$hold())
  ledgr_target_rebalance(ctx, weights = ledgr_align_weights(fit_blocks(x, params$gamma), x), invest_fraction = 0.5)
}
inline_half <- function(ctx, params) {
  x <- ledgr_history_matrix(ctx, feature = "return_1", lookback = params$lookback, min_instruments = 4L)
  if (!ledgr_passed_warmup(x)) return(ctx$hold())
  s <- stats::cov(x)
  s <- s + diag(mean(diag(s)) / 10, 4)
  ab <- s[1:2,3:4]
  ba <- s[3:4,1:2]
  a <- s[1:2,1:2] - params$gamma * ab %*% solve(s[3:4,3:4], t(ab))
  b <- s[3:4,3:4] - params$gamma * ba %*% solve(s[1:2,1:2], t(ba))
  scores <- 1 / c(diag(a),diag(b))
  w <- ledgr_align_weights(scores / sum(scores), x)
  ledgr_target_rebalance(ctx, weights = w, invest_fraction = 0.5)
}
earlier <- function(x) {
  d <- as.data.frame(x$diagnostics)
  z <- d[d$stage == "decision" & d$decision_ts_utc <= split, ]
  stopifnot(nrow(z) == 140L)
  z
}
for (shape in c("transition","schur")) {
  transition <- shape == "transition"
  h <- as.list(author)[if (transition) c("move_book","limit_step") else c("fit_blocks","conditional")]
  root <- if (transition) work$cut52_transition else work$cut52_schur
  ex <- make(s, root, h)
  ordinary <- make(s, work$cut52_reference(shape))
  stopifnot(identical(ex$strategy_admission$source, ordinary$strategy_admission$source))
  ref <- run(ordinary, paste0(shape,"inline"))
  stopifnot(identical(ref, run(ex, shape)), identical(ref, run(ex, shape)),
            identical(ref, run(ex, paste0(shape,"fresh"))))
  con <- ledgr:::get_connection(s)
  for (query in c("UPDATE runs SET status='FAILED'", "UPDATE run_telemetry SET status='FAILED'",
                  "DELETE FROM equity_curve")) {
    DBI::dbExecute(con, paste(query, "WHERE run_id = ?"), params = list(shape))
  }
  stopifnot(identical(ref, run(ex, shape)))
  saveRDS(ref, file.path(box, paste0(shape, ".rds")))
  other <- if (transition) flip else half
  second <- run(make(s, other, h), paste0(shape,"second"))
  stopifnot(identical(second, run(make(s, if (transition) inline_flip else inline_half), paste0(shape,"independent"))),
            any(second$ledger$position_delta > 0), any(second$ledger$position_delta < 0))
  for (i in 1:2) {
    changed <- run(make(alt, if (i == 1) root else other, h), paste0(shape,i))
    before <- if (i == 1) ref else second
    stopifnot(identical(earlier(before), earlier(changed)))
    if (!transition) stopifnot(!identical(before$diagnostics$target, changed$diagnostics$target))
  }
  sweep <- function(ex, n) ledgr_sweep(ex, grid, workers = n, seed = 42, stop_on_error = TRUE)
  scores <- function(sw) as.list(as.data.frame(sw)[c("status","execution_seed","final_equity","n_trades",
                                                     "annualized_return","total_return")])
  baseline <- scores(sweep(ordinary, 1L))
  for (n in 1:2) {
    sw <- sweep(ex, n)
    stopifnot(identical(baseline, scores(sw)))
    for (j in 1:2) {
      id <- paste0(shape,"worker",n,j)
      chosen <- ledgr_candidate(sw, j)
      stopifnot(identical(project(ledgr_promote(ex, chosen, run_id = id)),
                          project(ledgr_run(ordinary, params = chosen$params, run_id = paste0(id,"ref")))))
    }
  }
  ledgr_sweep_save(sw, s, sweep_id = shape)
  chosen <- ledgr_candidate(ledgr_sweep_open(s, shape), 2L)
  stopifnot(identical(project(ledgr_promote(ex, chosen, run_id = paste0(shape,"saved"))), ref))
  walk <- function(ex) {
    wf <- ledgr_walk_forward(ex, grid, folds, ledgr_rule_argmax("annualized_return"))
    tests <- Filter(Negate(is.null), wf$test_runs)
    stopifnot(length(tests) > 0)
    unname(lapply(tests, project))
  }
  stopifnot(identical(walk(ex), walk(ordinary)))
  cat(shape, "PARITY PASS\n")
}
ledgr_snapshot_close(alt)
ledgr_snapshot_close(s)
stopifnot(file.rename(path, moved))
