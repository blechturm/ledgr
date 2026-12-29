# Run in separate Rscript processes with R_LIBS pointing at the arm.
# Arguments: source root, private scratch directory, base|candidate, pair number.
library(ledgr)
arg <- commandArgs(TRUE)
root <- arg[1L]
out <- arg[2L]
arm <- arg[3L]
pair <- arg[4L]
new <- arm == "candidate"
stopifnot(!ledgr:::.ledgr_debug, ledgr:::ledgr_experiment_store_schema_version == if (new) 133L else 132L)
path <- function(x, tag = arm) file.path(out, paste(tag, pair, x, sep = "-"))
fixture <- function(file, lines) eval(parse(text = readLines(file.path(root, "dev/spikes", file))[lines]), parent.frame())
fixture("native_persistence/probe.R", 4:11)
stats <- list()
clock <- function(name, expr) {
  t <- system.time(value <- force(expr))
  stats[[name]] <<- unname(t[["elapsed"]])
  value
}
reason <- function(expr) tryCatch({force(expr); "accepted"}, error = function(e) class(e)[1L])
check <- function(value, id) {
  if (new) stopifnot(identical(value, readRDS(file.path(out, paste("base", "1", id, sep = "-"))), num.eq = FALSE))
  else {
    if (pair != "1") stopifnot(identical(value, readRDS(file.path(out, paste0("base-1-", id))), num.eq = FALSE))
    saveRDS(value, path(id))
  }
}
scalar <- function() {
  s <- make_book(path("scalar.duckdb"))
  on.exit(ledgr_snapshot_close(s))
  ex <- clock("setup", ledgr_experiment(s, function(ctx, params) {
    t <- ctx$flat()
    t[] <- params$qty
    t
  }, features = ledgr_feature_map(avg = ledgr_ind_sma(ledgr_param("n"))),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero()))
  g <- ledgr_grid_named(one = list(strategy = list(qty = 2L), feature = list(n = 2L)),
                        two = list(strategy = list(qty = 3L), feature = list(n = 3L)))
  pre <- clock("precompute", ledgr_precompute_features(ex, g))
  sw <- clock("reuse", ledgr_sweep(ex, g, precomputed_features = pre, seed = 12L))
  stopifnot(all(sw$status == "DONE"))
  check(ledgr_snapshot_info(s)$snapshot_hash[[1L]], "root")
  if (!new) saveRDS(pre, path("cache"))
  run <- function() ledgr_run(ex, params = list(qty = 2L), feature_params = list(n = 2L),
                              run_id = "fixed", seed = 123L)
  bt <- clock("run", run())
  f <- ledgr_results(bt, "fills")
  eq <- ledgr_results(bt, "equity")
  print(list(root = ledgr_snapshot_info(s)$snapshot_hash[[1L]], fills = f$qty, equity = eq$equity))
  stopifnot(identical(f$qty, 2), identical(eq$equity, c(1000, 1000, 1002, 1004, 1006)))
  check(list(fills = f, equity = eq), "economics")
  close(bt)
  close(clock("repeat_run", run()))
  if (new) {
    stale <- reason(ledgr_sweep(ex, g, precomputed_features = readRDS(file.path(out, "base-1-cache")), seed = 12L))
    old <- reason(ledgr_snapshot_open(file.path(out, "base-1-scalar.duckdb"), verify = TRUE))
    print(c(stale = stale, old = old))
    stopifnot(stale == "ledgr_precomputed_engine_mismatch", old == "ledgr_store_rebuild_required")
  }
}
large <- function() {
  db <- path("grid.duckdb")
  s <- make_book(db)
  fixture("native_layout/cost.R", 8:13)
  sw <- clock("sweep", ledgr_sweep(ex, g, seed = 12L))
  stopifnot(all(sw$status == "DONE"), nrow(sw) == 1000L)
  ledgr_snapshot_close(s)
  stats$sealed_bytes <<- file.size(db)
  s <- ledgr_snapshot_open(db, verify = TRUE)
  key <- clock("save", ledgr_sweep_save(sw, s, sweep_id = "scalar"))
  ledgr_snapshot_close(s)
  stats$saved_bytes <<- file.size(db)
  copy <- path("copy.duckdb")
  stopifnot(file.copy(db, copy))
  h <- clock("verify", ledgr_snapshot_open(copy, verify = TRUE))
  on.exit(ledgr_snapshot_close(h))
  saved <- clock("reopen", ledgr_sweep_open(h, key))
  stats$object_bytes <<- as.numeric(object.size(saved))
  stopifnot(identical(saved$candidate_row, sw$candidate_row), identical(saved$params, sw$params),
            identical(saved$execution_seed, sw$execution_seed), identical(saved$final_equity, sw$final_equity))
  check(list(sw$final_equity, sw$n_trades), "grid")
  cat("grid", length(sw$params), sum(sw$n_trades), sum(sw$final_equity), "\n")
  if (new) print(DBI::dbGetQuery(ledgr:::get_connection(h),
    "SELECT (SELECT count(*) FROM parameter_owners) owners, count(*) nodes FROM parameter_nodes"))
}
selection <- function() {
  windows <- 2:3
  fixture("parameter_identity/probe_previous.R", c(4:7, 9:10, 12:20))
  on.exit(ledgr_snapshot_close(s))
  wf <- clock("fallback", ledgr_walk_forward(ex, g, f, ledgr_rule_argmax("sharpe_ratio"), seed = 42L))
  invisible(lapply(wf$test_runs, function(run) if (inherits(run, "ledgr_backtest")) close(run)))
  a <- clock("select", ledgr_candidate(wf, 2L))
  stopifnot(a$feature_params$n == 2, wf$folds$selection_source[2] == "previous")
  b <- clock("promote", ledgr_promote(ex, a, "full"))
  ctx <- ledgr_promotion_context(b)
  stopifnot(is.null(ctx) == !new, tail(ledgr_results(b, "equity")$equity, 1) == 1003.25)
  close(b)
  result <- clock("repeat_promotion", reason(close(ledgr_promote(ex, a, "full"))))
  cat("promotion repeat", result, "\n")
  stopifnot(result == if (new) "accepted" else "ledgr_selection_conflict")
}
scalar()
selection()
large()
print(unlist(stats))
write.csv(data.frame(arm, pair, as.data.frame(stats)), path("timing.csv"), row.names = FALSE)
