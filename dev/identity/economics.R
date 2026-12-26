# Rscript --vanilla economics.R OUTPUT base|candidate
# Run with debug on, a fresh process for each installation, base first.
library(ledgr)
library(DBI)
arg <- commandArgs(TRUE)
old <- identical(arg[2], "base")
stopifnot(ledgr:::.ledgr_debug, arg[2] %in% c("base", "candidate"),
          ledgr:::ledgr_experiment_store_schema_version == if (old) 133L else 134L)
root <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(root, "../../tests/testthat/helper-data.R"))
out <- file.path(arg[1], arg[2])
stopifnot(dir.create(out, recursive = TRUE))
s <- ledgr_snapshot_from_df(constant_bars(list(AAA = c(10:13, rep(14, 4), 15, 14.75, 16, 17))),
                            snapshot_id = "fixed", db_path = file.path(out, "source.duckdb"))
make <- function(s) ledgr_experiment(s, function(ctx, params) {
  draw <- withr::with_seed(ctx$pulse_seed, sample.int(3L, 1L))
  c(AAA = if (isTRUE(ctx$average[["AAA"]] > 0)) draw + params$qty else 0)
}, features = ledgr_feature_map(average = ledgr_ind_sma(ledgr_param("n"))),
opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
ex <- make(s)
grid <- ledgr_grid_named(a = list(strategy = list(qty = 2L), feature = list(n = 2L)),
                         b = list(strategy = list(qty = 1L), feature = list(n = 3L)))
pre <- ledgr_precompute_features(ex, grid)
cache <- file.path(arg[1], "prior.rds")
if (old) saveRDS(pre, cache) else {
  err <- tryCatch(ledgr_sweep(ex, grid, seed = 42L, precomputed_features = readRDS(cache)), error = identity)
  stopifnot(inherits(err, "ledgr_precomputed_engine_mismatch"))
}
execute <- function(p, workers) ledgr_sweep(ex, grid, seed = 42L, precomputed_features = p,
  workers = workers, retain = ledgr_sweep_retention("completed"))
plain <- execute(NULL, 1L)
cached <- execute(pre, 1L)
sw <- execute(pre, 2L)
curves <- function(v) {
  rows <- ledgr_sweep_returns(v)
  rows[setdiff(names(rows), "sweep_id")]
}
for (v in list(plain, cached)) {
  stopifnot(identical(v$execution_seed, sw$execution_seed),
            identical(curves(v), curves(sw), num.eq = FALSE))
}
ledgr_sweep_save(sw, s, sweep_id = "draw")
path <- s$db_path
ledgr_snapshot_close(s)
copy <- file.path(out, "copy.duckdb")
stopifnot(file.copy(path, copy))
s <- ledgr_snapshot_open(copy, verify = TRUE)
ex <- make(s)
root_hash <- ledgr_snapshot_info(s)$snapshot_hash
saved <- ledgr_sweep_open(s, "draw")
inspect <- function(bt) {
  ledger <- ledgr_results(bt, "ledger")
  state <- ledgr_state_reconstruct(bt$run_id, ledgr:::get_connection(s))
  list(root = root_hash, seed = bt$config$engine$seed, positions = state$positions, cash = state$cash,
       ledger = ledger[setdiff(names(ledger), c("event_id", "run_id"))],
       fills = ledgr_results(bt, "fills"), equity = ledgr_results(bt, "equity"))
}
pairs <- list()
for (i in 1:2) {
  pick <- ledgr_candidate(saved, i)
  direct <- ledgr_run(ex, params = pick$params, feature_params = pick$feature_params,
                      seed = sw$execution_seed[i], run_id = paste0("direct", i))
  bt <- ledgr_promote(ex, pick, paste0("saved", i))
  pairs[[i]] <- inspect(direct)
  ret <- ledgr_sweep_returns(sw)
  stopifnot(identical(pairs[[i]], inspect(bt), num.eq = FALSE),
            identical(pairs[[i]]$equity$equity, ret$equity[ret$candidate_id == sw$candidate_id[i]]))
  close(bt)
  close(direct)
}
cfg <- direct$config
substrate <- ledgr:::ledgr_history_substrate_for_experiment(ex)
ledgr_snapshot_close(s)
cfg$db_path <- file.path(out, "split.duckdb")
cfg$data$snapshot_db_path <- copy
split <- ledgr:::ledgr_run_config(cfg, run_id = "split", history_substrate = substrate,
                                   snapshot_source = copy)
con <- dbConnect(duckdb::duckdb(), dbdir = split$db_path)
state <- ledgr_state_reconstruct("split", con)
stopifnot(identical(state$positions, pairs[[2]]$positions, num.eq = FALSE),
          identical(state$cash, pairs[[2]]$cash, num.eq = FALSE),
          identical(state$equity_curve$equity, pairs[[2]]$equity$equity, num.eq = FALSE),
          identical(dbGetQuery(con, "SELECT snapshot_hash FROM runs")$snapshot_hash, root_hash))
dbDisconnect(con, shutdown = TRUE)
saveRDS(pairs, file.path(out, "pairs.rds"))
if (!old) stopifnot(identical(pairs, readRDS(file.path(arg[1], "base/pairs.rds")), num.eq = FALSE))
cat("PASS", arg[2], root_hash, "\n")
