# O7 (LDG-3292, its third acceptance item): the no-lookahead check on the
# installed candidate. Each scenario runs twice on two snapshots that are
# identical up to a cutoff T and differ after it (every bar after T is
# scaled: opens, highs, lows, closes and volumes by 0.5): nothing
# decided or valued at or before T may differ. Compared:
#   run           ledger events and fills with ts_utc <= T (an execution at
#                 an open after T may differ), equity rows with ts_utc <= T,
#                 and decision diagnostics with decision_ts_utc <= T (less their execution fields);
#   sweep         two candidates on two workers: each candidate's retained
#                 per-pulse returns with ts_utc <= T;
#   walk-forward  fold 1 (train and test windows ending before T): its
#                 scores and its selected candidate, and its test run's
#                 events, fills and equity;
# and, as a sanity check, the runs must differ somewhere after T (the
# perturbation reaches the fold). The strategy is an SMA(3)/SMA(5)
# crossover read through the feature map. Control: a strategy that peeks at
# the close two bars ahead through a captured copy of its snapshot's bars must fail.
#
#   LEDGR_INTERNAL_DEBUG=0|1 Rscript o7_lookahead.R --lib=<library> --out=<csv>
argv <- commandArgs(TRUE)
arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), argv, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
.libPaths(c(normalizePath(arg("lib"), winslash = "/"), .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
debug <- isTRUE(get(".ledgr_debug", envir = ns))
repo <- normalizePath(file.path(here, "..", "..", ".."), winslash = "/")
source(file.path(repo, "dev/bench/v0_2_3_output_freeze/lib.R"))
wd <- tempfile("o7_lookahead_"); dir.create(wd); setwd(wd)

bars0 <- ledgr::ledgr_sim_bars(4L, 60L, seed = 7L, start = "2021-01-04", instrument_prefix = "Q")
for (nm in c("open", "high", "low", "close", "volume")) bars0[[nm]] <- round(bars0[[nm]], 8L)
days <- sort(unique(bars0$ts_utc))
cut <- days[[40L]]
cut_iso <- format(cut, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
perturb <- function(b) {
  late <- b$ts_utc > cut
  for (nm in c("open", "high", "low", "close")) b[[nm]][late] <- round(b[[nm]][late] * 0.5, 8L)
  b$volume[late] <- round(b$volume[late] * 0.5, 8L)
  b
}
snap <- function(name, b) {
  db <- file.path(wd, paste0(name, ".duckdb"))
  ledgr::ledgr_snapshot_close(ledgr::ledgr_snapshot_from_df(b, db_path = db, snapshot_id = name))
  db
}
dbs <- list(a = snap("base", bars0), b = snap("perturbed", perturb(bars0)))
features <- ledgr::ledgr_feature_map(
  fast = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "fast", n = 3L),
  slow = ledgr::ledgr_ind_ttr("SMA", input = "close", id = "slow", n = 5L))
crossover <- function(ctx, params) {
  fast <- ctx$fast; slow <- ctx$slow
  targets <- ctx$hold()
  ok <- is.finite(fast) & is.finite(slow)
  targets[ok & fast > slow] <- params$qty
  targets[ok & fast <= slow] <- 0
  targets
}
environment(crossover) <- ns
exp_of <- function(snapshot, strategy) ledgr::ledgr_experiment(snapshot, strategy, features = features,
  opening = ledgr::ledgr_opening(cash = 1e5), cost_model = ledgr::ledgr_cost_zero())
before <- function(t, col = "ts_utc") if (is.null(t) || !col %in% names(t)) t else t[as.character(t[[col]]) <= cut_iso, , drop = FALSE]
# a decision row at or before T, less its execution fields (a decision at T is executed at the next open, after T)
decided_by <- function(t) {
  if (is.null(t) || !"decision_ts_utc" %in% names(t)) return(t)
  t <- t[as.character(t$decision_ts_utc) <= cut_iso, , drop = FALSE]
  t[, setdiff(names(t), c("price", "detail_json", "execution_ts_utc", "event_seq", "position_after")), drop = FALSE]
}
after_differs <- function(a, b) !identical(a, b)

scenario_run <- function(strategy, params, run_id = "o7-run") {
  out <- lapply(dbs, function(db) { strat <- if (is.list(strategy)) strategy[[names(dbs)[vapply(dbs, identical, logical(1L), db)]]] else strategy
    s <- ledgr::ledgr_snapshot_open(db, basename(sub("[.]duckdb$", "", db)), verify = TRUE)
    on.exit(ledgr::ledgr_snapshot_close(s))
    bt <- ledgr::ledgr_run(exp_of(s, strat), params = params, run_id = run_id, seed = 1L)
    close(bt)
    a0_store_tables(db, run_id)
  })
  list(early = lapply(out, function(t) list(events = before(t$ledger_events), fills = before(t$fills), equity = before(t$equity_curve),
    decisions = decided_by(t$run_diagnostics))), full = out)
}
scenario_sweep <- function(strategy) {
  out <- lapply(dbs, function(db) { strat <- if (is.list(strategy)) strategy[[names(dbs)[vapply(dbs, identical, logical(1L), db)]]] else strategy
    s <- ledgr::ledgr_snapshot_open(db, basename(sub("[.]duckdb$", "", db)), verify = TRUE)
    on.exit(ledgr::ledgr_snapshot_close(s))
    grid <- ledgr::ledgr_grid_named(small = list(strategy = list(qty = 5)), large = list(strategy = list(qty = 20)))
    # two workers: the candidates' handlers live in the workers, so the
    # comparison reads the sweep's retained per-pulse returns
    a0_sweep_tables(ledgr::ledgr_sweep(exp_of(s, strat), grid, seed = 3L, workers = 2L, retain = a0_retain()))
  })
  list(early = lapply(out, function(t) list(returns = before(t$sweep_returns))), full = out)
}
scenario_wf <- function(strategy) {
  out <- lapply(dbs, function(db) { strat <- if (is.list(strategy)) strategy[[names(dbs)[vapply(dbs, identical, logical(1L), db)]]] else strategy
    s <- ledgr::ledgr_snapshot_open(db, basename(sub("[.]duckdb$", "", db)), verify = TRUE)
    on.exit(ledgr::ledgr_snapshot_close(s))
    iso <- function(k) format(days[[k]], "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
    folds <- ns$ledgr_fold_list(list(
      ledgr::ledgr_fold(iso(1L), iso(20L), iso(21L), iso(38L), fold_seq = 1L),
      ledgr::ledgr_fold(iso(21L), iso(38L), iso(39L), iso(60L), fold_seq = 2L)), constructor = list(type_id = "explicit"))
    grid <- ledgr::ledgr_grid_named(small = list(strategy = list(qty = 5)), large = list(strategy = list(qty = 20)))
    wf <- ledgr::ledgr_walk_forward(exp_of(s, strat), grid = grid, folds = folds,
      selection_rule = ledgr::ledgr_rule_argmax("sharpe_ratio"), seed = 9L)
    ids <- vapply(unname(Filter(Negate(is.null), wf$test_runs)), function(bt) bt$run_id, character(1L))
    lapply(wf$test_runs, function(run) if (inherits(run, "ledgr_backtest")) close(run))
    sc <- as.data.frame(wf$scores); fo <- as.data.frame(wf$folds)
    st <- a0_store_tables(db, ids[[1L]])
    list(scores1 = sc[sc$fold_seq == 1L, setdiff(names(sc), c("session_id", "candidate_label")), drop = FALSE], selected1 = fo[fo$fold_seq == 1L, setdiff(names(fo), c("selected_at_utc", "session_id", "test_run_id")), drop = FALSE],
         events1 = st$ledger_events[, setdiff(names(st$ledger_events), c("run_id", "event_id")), drop = FALSE],
         fills1 = st$fills[, setdiff(names(st$fills), "run_id"), drop = FALSE],
         equity1 = st$equity_curve[, setdiff(names(st$equity_curve), "run_id"), drop = FALSE],
         scores2 = sc[sc$fold_seq == 2L, , drop = FALSE])
  })
  list(early = lapply(out, function(t) t[c("scores1", "selected1", "events1", "fills1", "equity1")]), full = out)
}
peek_of <- function(b) local({
  nxt <- data.frame(instrument_id = b$instrument_id, ts = format(b$ts_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), close = b$close)
  function(ctx, params) {
    targets <- ctx$hold()
    t <- ctx$ts_utc
    for (id in names(targets)) {
      fut <- nxt$close[nxt$instrument_id == id & nxt$ts > t]
      cur <- nxt$close[nxt$instrument_id == id & nxt$ts == t]
      if (length(fut) && length(cur)) targets[[id]] <- if (length(fut) > 1L && fut[[2L]] > cur) params$qty else 0
    }
    targets
  }
})
peeks <- list(a = peek_of(bars0), b = peek_of(perturb(bars0)))   # each peeks at its own snapshot's future
rows <- list()
judge <- function(name, r, expect_identical) {
  same <- identical(r$early$a, r$early$b)
  if (!same) for (k in names(r$early$a)[!mapply(identical, r$early$a, r$early$b)]) {
    x <- r$early$a[[k]]; y <- r$early$b[[k]]
    cat("  differs before T in:", k, if (is.data.frame(x) && is.data.frame(y) && identical(dim(x), dim(y)))
      names(x)[!mapply(identical, x, y)] else "(shape)", "\n")
  }
  reached <- after_differs(r$full$a, r$full$b)
  ok <- reached && identical(same, expect_identical)
  rows[[length(rows) + 1L]] <<- data.frame(scenario = name, debug = debug, cutoff = cut_iso, early_identical = same,
    perturbation_reached = reached, expected = if (expect_identical) "identical before T" else "differs before T (control)",
    verdict = if (ok) "OK" else "FAIL", stringsAsFactors = FALSE)
  cat(sprintf("%-28s early identical %s, later differs %s: %s\n", name, same, reached, if (ok) "OK" else "FAIL"))
}
judge("run", scenario_run(crossover, list(qty = 10)), TRUE)
judge("sweep_two_workers", scenario_sweep(crossover), TRUE)
judge("walk_forward", scenario_wf(crossover), TRUE)
judge("control_peeking_run", scenario_run(peeks, list(qty = 10), run_id = "o7-peek"), FALSE)
judge("control_peeking_sweep", scenario_sweep(peeks), FALSE)
res <- do.call(rbind, rows)
utils::write.csv(res, arg("out"), row.names = FALSE)
cat(if (all(res$verdict == "OK")) "NO-LOOKAHEAD PASS\n" else "NO-LOOKAHEAD FAIL\n")
quit(save = "no", status = if (all(res$verdict == "OK")) 0L else 1L)
