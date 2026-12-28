# Cut 58 LDG-3437: on fixed pairs and a strategy that does not read
# ctx$run_id, execution keys, seeds, selections, run IDs, session IDs and
# economics equal the installed base; only generated labels differ.
#
#   Rscript identity_compare.R capture <library> <work dir> <out.rds>
#   Rscript identity_compare.R compare <base.rds> <candidate.rds> <out.csv>
#
# capture runs in its own process against one installed library (base:
# E:/ledgr-tmp/c58/base-lib at d22beb29; candidate: the track library).
args <- commandArgs(TRUE)
mode <- args[[1]]

if (identical(mode, "capture")) {
  .libPaths(c(args[[2]], "C:/Users/maxth/AppData/Local/R/win-library/4.6", .libPaths()))
  suppressPackageStartupMessages(library(ledgr))
  work <- args[[3]]
  unlink(work, recursive = TRUE)
  dir.create(work, recursive = TRUE)
  day <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (0:13)
  px <- list(AAA = c(10, 11, 10, 12, 13, 12, 14, 15, 14, 16, 17, 16, 18, 19),
             BBB = c(20, 19, 21, 20, 22, 23, 21, 24, 25, 23, 26, 27, 25, 28))
  bars <- do.call(rbind, lapply(names(px), function(id) data.frame(instrument_id = id, ts_utc = day,
    open = px[[id]], high = px[[id]], low = px[[id]], close = px[[id]], volume = 1000)))
  s <- ledgr_snapshot_from_df(bars, db_path = file.path(work, "identity.duckdb"))
  exp <- ledgr_experiment(s, function(ctx, params) {
    avg <- ctx$avg
    out <- ctx$flat()
    if (!is.na(avg[["AAA"]]) && ctx$close[["AAA"]] > avg[["AAA"]]) out[["AAA"]] <- params$qty
    if (!is.na(avg[["BBB"]]) && ctx$close[["BBB"]] > avg[["BBB"]]) out[["BBB"]] <- params$qty
    out
  }, features = ledgr_feature_map(avg = ledgr_ind_sma(ledgr_param("n"))),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  grids <- list(
    crossed = ledgr_grid_cross(features = ledgr_feature_grid(n = 2:3), strategy = data.frame(qty = 1:2)),
    rectangular = ledgr_grid_cross(features = ledgr_feature_grid(n = 2L), strategy = ledgr_strategy_grid(qty = c(1L, 3L))),
    mixed = ledgr_grid_add_baseline(ledgr_grid_cross(features = ledgr_feature_grid(n = 2:3),
                                                     strategy = ledgr_strategy_grid(qty = 2L)),
                                    flat = list(feature = list(n = 2L), strategy = list(qty = 0L))))
  out <- list(labels = lapply(grids, `[[`, "labels"))
  sweep_fields <- function(sw) {
    data.frame(candidate_row = sw$candidate_row, execution_seed = sw$execution_seed,
      params_hash = vapply(sw$provenance, `[[`, "", "params_hash"),
      feature_params_hash = vapply(sw$provenance, `[[`, "", "feature_params_hash"),
      feature_set_hash = vapply(sw$provenance, function(p) as.character(p$feature_set_hash), ""),
      status = sw$status, final_equity = sw$final_equity, n_trades = sw$n_trades,
      sharpe_ratio = sw$sharpe_ratio, stringsAsFactors = FALSE)
  }
  out$sweeps <- lapply(grids, function(g) sweep_fields(ledgr_sweep(exp, g, seed = 11L)))
  folds <- ledgr_folds_rolling("2020-01-01", "2020-01-14", train_window = "5 days", test_window = "3 days")
  wf <- ledgr_walk_forward(exp, grids$crossed, folds, ledgr_rule_argmax("sharpe_ratio"), seed = 11L)
  wf_unseeded <- ledgr_walk_forward(exp, grids$mixed, folds, ledgr_rule_argmax("annualized_return"))
  walk <- function(w) {
    sc <- as.data.frame(w$scores)
    keep <- intersect(c("fold_seq", "window", "candidate_key", "execution_seed", "params_hash",
                        "feature_params_hash", "status", "sharpe_ratio", "total_return"), names(sc))
    sc <- sc[order(sc$fold_seq, sc$window, sc$candidate_key), keep]
    rownames(sc) <- NULL
    sel <- as.data.frame(w$selected)[, c("fold_seq", "candidate_key", "test_run_id", "selection_source")]
    list(session_id = w$session_id, test_run_id = w$folds$test_run_id, scores = sc, selected = sel,
         selected_label = w$selected$candidate_id)
  }
  out$walk_forward <- list(seeded = walk(wf), unseeded = walk(wf_unseeded))
  lapply(c(wf$test_runs, wf_unseeded$test_runs), close)
  generated <- ledgr_run(exp, params = list(qty = 2L), feature_params = list(n = 3L), seed = 5L)
  close(generated)
  promoted <- ledgr_promote(exp, ledgr_candidate(ledgr_sweep(exp, grids$crossed, seed = 11L), 4L),
                            run_id = "identity-promoted")
  out$promoted_equity <- ledgr_results(promoted, "equity")$equity
  close(promoted)
  ledgr_snapshot_close(s)
  con <- DBI::dbConnect(duckdb::duckdb(), file.path(work, "identity.duckdb"), read_only = TRUE)
  out$runs <- DBI::dbGetQuery(con, "SELECT run_id, config_hash, snapshot_hash FROM runs ORDER BY run_id")
  out$sessions <- DBI::dbGetQuery(con, "SELECT session_id, param_grid_hash FROM walk_forward_sessions ORDER BY session_id")
  DBI::dbDisconnect(con, shutdown = TRUE)
  out$generated_run_id <- generated$run_id
  out$version <- as.character(utils::packageVersion("ledgr"))
  out$library <- dirname(find.package("ledgr"))
  saveRDS(out, args[[4]])
  cat("captured", args[[4]], "from", out$library, "\n")
} else if (identical(mode, "compare")) {
  base <- readRDS(args[[2]])
  cand <- readRDS(args[[3]])
  rows <- list()
  add <- function(field, a, b, expect_equal = TRUE) {
    same <- identical(a, b)
    rows[[length(rows) + 1L]] <<- data.frame(field = field, intended = if (expect_equal) "equal" else "differ",
      equal = same, ok = same == expect_equal, stringsAsFactors = FALSE)
  }
  for (g in names(base$sweeps)) add(paste0("sweep.", g), base$sweeps[[g]], cand$sweeps[[g]])
  for (w in names(base$walk_forward)) {
    for (f in c("session_id", "test_run_id", "scores", "selected")) {
      add(paste0("walk_forward.", w, ".", f), base$walk_forward[[w]][[f]], cand$walk_forward[[w]][[f]])
    }
  }
  add("runs.run_id_config_hash_snapshot_hash", base$runs, cand$runs)
  add("sessions.session_id_param_grid_hash", base$sessions, cand$sessions)
  add("generated_run_id", base$generated_run_id, cand$generated_run_id)
  add("promoted_equity", base$promoted_equity, cand$promoted_equity)
  for (g in names(base$labels)) {
    add(paste0("labels.", g), base$labels[[g]], cand$labels[[g]], expect_equal = FALSE)
  }
  add("labels.mixed.authored", tail(base$labels$mixed, 1L), tail(cand$labels$mixed, 1L))
  for (w in names(base$walk_forward)) {
    add(paste0("walk_forward.", w, ".selected_label"), base$walk_forward[[w]]$selected_label,
        cand$walk_forward[[w]]$selected_label, expect_equal = FALSE)
  }
  table <- do.call(rbind, rows)
  write.csv(table, args[[4]], row.names = FALSE)
  print(table, row.names = FALSE)
  cat("\nbase labels:\n"); str(base$labels)
  cat("candidate labels:\n"); str(cand$labels)
  cat(sprintf("\n%d of %d rows as intended\n", sum(table$ok), nrow(table)))
} else stop("mode")
