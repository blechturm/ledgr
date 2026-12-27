# Fresh process, each installed arm. Fixed dates, independent quantities.
library(ledgr)
args <- commandArgs(TRUE)
source(file.path(args[1], "tests/testthat/helper-data.R"))
exact <- function(x, y) identical(x, y, num.eq = FALSE)
exercise <- function() {
  s <- availability_snapshot(list(AAA = as.numeric(seq(10, 90, 10))),
    venue_id = "V", knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr_snapshot_close(s))
  root <- ledgr_snapshot_info(s)$snapshot_hash
  e <- ledgr_experiment(s, function(ctx, params) {
    c(AAA = if (ctx$ts_utc >= "2020-01-09") 3 else if (ctx$ts_utc >= "2020-01-06") 2 else 1)
  }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  read_run <- function(x) {
    id <- x$run_id
    read <- function(k) {
      y <- ledgr_results(x, k)
      if ("run_id" %in% names(y)) stopifnot(all(y$run_id == id))
      if ("event_id" %in% names(y)) stopifnot(!anyDuplicated(y$event_id))
      as.data.frame(y)[setdiff(names(y), c("run_id", "event_id"))]
    }
    curve <- read("equity")
    reconstructed <- ledgr_state_reconstruct(id, ledgr:::get_connection(s))$equity_curve
    stopifnot(exact(curve$equity, reconstructed$equity), exact(curve$cash, reconstructed$cash))
    list(ledger = read("ledger"), equity = curve, decisions = read("diagnostics"),
         fills = read("fills"), completion = ledgr_run_completion(x))
  }
  grid <- data.frame(row.names = 1)
  sw <- ledgr_sweep(e, grid, seed = 8L, retain = ledgr_sweep_retention("completed", "closed"), stop_on_error = TRUE)
  candidate <- ledgr_candidate(sw, 1L)
  key <- ledgr_candidate_reproduction_key(candidate)
  stopifnot(identical(key$snapshot$snapshot_id, s$snapshot_id), identical(key$snapshot$snapshot_hash, root))
  run <- function() {
    x <- ledgr_promote(e, candidate, run_id = "explicit")
    on.exit(close(x))
    read_run(x)
  }
  promoted <- run()
  stopifnot(exact(run(), promoted), exact(promoted$equity$equity, ledgr_sweep_returns(sw)$equity))
  folds <- ledgr:::ledgr_fold_list(list(
    ledgr_fold("2020-01-01", "2020-01-03", "2020-01-04", "2020-01-06T16:00:00Z", fold_seq = 1L),
    ledgr_fold("2020-01-04", "2020-01-06", "2020-01-07", "2020-01-09T23:59:59Z", fold_seq = 2L)),
    constructor = list(type_id = "explicit"))
  walk <- function() {
    wf <- ledgr_walk_forward(e, grid, folds, ledgr_rule_argmax("annualized_return"), seed = 8L)
    on.exit(lapply(wf$test_runs, close))
    actual <- unname(vapply(wf$test_runs, function(x) x$run_id, ""))
    stopifnot(identical(wf$folds$test_run_id, actual), !anyDuplicated(actual),
      identical(wf$folds$selection_source, c("train", "train")))
    list(session = wf$session_id, ids = actual, tests = unname(lapply(wf$test_runs, read_run)))
  }
  w <- walk()
  stopifnot(exact(w, walk()), identical(root, ledgr_snapshot_info(s)$snapshot_hash))
  ledgr_snapshot_close(s)
  moved <- tempfile(fileext = ".duckdb")
  stopifnot(file.rename(s$db_path, moved), !file.exists(s$db_path))
  s <- ledgr_snapshot_open(moved, verify = TRUE)
  stopifnot(identical(root, ledgr_snapshot_info(s)$snapshot_hash))
  x <- ledgr_run_open(s, "explicit")
  on.exit(close(x), add = TRUE, after = FALSE)
  stopifnot(exact(read_run(x), promoted), nrow(ledgr_run_explain(x, "AAA")) > 0)
  list(root = root, walk = w, promoted = promoted, seed = sw$execution_seed, id = sw$candidate_id)
}
out <- exercise()
file <- file.path(args[2], "workflow-base.rds")
if (ledgr:::ledgr_experiment_store_schema_version == 134L) {
  saveRDS(out, file)
} else {
  base <- readRDS(file)
  stopifnot(base$root != out$root, base$walk$session != out$walk$session,
            all(base$walk$ids != out$walk$ids))
  project <- function(o) list(o$promoted, o$walk$tests, o$seed, o$id)
  if (!exact(project(base), project(out))) {
    print(head(all.equal(project(base), project(out), tolerance = 0), 10))
    stop("workflow differences")
  }
}
message("Promotion, walk, repeat, replay and moved read passed")
