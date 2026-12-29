# Same two public workflows for timing and the separate installed checks.
assembly_snapshot <- function(kind, path) {
  walk <- kind == "walk"
  id <- if (walk) "A001" else "A"
  x <- if (walk) c(10:13, rep(14, 4), 15, 14.75, 16, 17) else c(10,11,12,13,14)
  day <- if (walk) "2020-01-01" else "2025-01-01"
  bars <- data.frame(instrument_id = id, ts_utc = as.POSIXct(day, tz = "UTC") +
    16 * 3600 + 86400 * (seq_along(x) - 1L), open = x, high = x, low = x, close = x, volume = 100)
  s <- ledgr_snapshot_from_df(bars, data.frame(instrument_id = id),
    snapshot_id = if (walk) "case" else "shape", db_path = path, price_basis = "split_adjusted")
  ledgr_snapshot_close(s)
  ledgr_snapshot_open(path, verify = TRUE)
}

assembly_run <- function(s, kind) {
  if (kind == "sweep") {
    ex <- ledgr_experiment(s, function(ctx, params) {
      t <- ctx$flat()
      t[] <- params$n %% 3
      t
    }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
    return(ledgr_sweep(ex, ledgr_strategy_grid(n = seq_len(1000L)), seed = 12L))
  }
  ex <- ledgr_experiment(s, function(ctx, params) {
    t <- ctx$flat()
    if (isTRUE(ctx$close[["A001"]] > ctx$average[["A001"]])) t[] <- 1
    t
  }, features = ledgr_feature_map(average = ledgr_ind_sma(ledgr_param("n"))),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  g <- ledgr_grid_cross(strategy = data.frame(k = seq_len(500L)), features = ledgr_feature_grid(n = 3:2))
  f <- ledgr_folds_rolling("2020-01-01", "2020-01-12T23:59:59Z",
    train_window = "4 days", test_window = "4 days")
  wf <- ledgr_walk_forward(ex, g, f, ledgr_rule_argmax("sharpe_ratio"), seed = 42L)
  invisible(lapply(wf$test_runs, function(run) if (inherits(run, "ledgr_backtest")) close(run)))
  wf
}

assembly_check <- function(v, kind) {
  if (kind == "sweep") {
    stopifnot(nrow(v) == 1000L, ncol(v) == 46L, all(v$status == "DONE"),
      identical(v$candidate_row, 1:1000),
      identical(v$final_equity, 1000 + (1:1000 %% 3) * 3))
    facts <- list(v$candidate_id, v$execution_seed, v$final_equity, v$n_trades)
  } else {
    z <- v$scores
    train <- z$window == "train"
    test <- z$window == "test"
    score <- z[train & z$metric_name == "sharpe_ratio", ]
    first <- score[score$fold_seq == 1L, ]
    top <- first$candidate_key[which(first$metric_value == max(first$metric_value, na.rm = TRUE))]
    keys <- v$folds$selected_candidate_key
    selected <- score[score$candidate_key == keys[score$fold_seq], ]
    stopifnot(sum(train) == 18000L, sum(test) == 18L, all(z$status == "DONE"),
      length(top) == 500L, identical(keys[1], sort(top, method = "radix")[1]),
      identical(v$folds$selection_source, c("train","previous")),
      identical(selected$fold_seq, 1:2), all(is.na(score$metric_value[score$fold_seq == 2L])),
      length(unique(selected$params_hash)) == 1L, length(unique(selected$feature_params_hash)) == 1L,
      all(z$params_hash[test] == selected$params_hash[1]),
      all(z$feature_params_hash[test] == selected$feature_params_hash[1]))
    facts <- list(keys, z$candidate_key, z$metric_name, z$metric_value, z$execution_seed)
  }
  stopifnot(!anyNA(if (kind == "sweep") v$execution_seed else v$scores$execution_seed))
  expected <- c(sweep = "af3bd24887356cae6af8c5e603588c314ab7d560af38f0b1dbce83ad93621db7",
                walk = "4d0359b96a84bce9044081a5068d05c0f31c1168bff196d6819eb1a5b319491f")
  hash <- digest::digest(facts, algo = "sha256", serializeVersion = 2L)
  stopifnot(identical(hash,expected[[kind]]))
  paste(kind, 1000L, hash)
}

assembly <- function(args, work_dir) {
  kind <- args$kind
  stopifnot(kind %in% c("sweep", "walk"), Sys.getenv("LEDGR_INTERNAL_DEBUG") != "1")
  s <- assembly_snapshot(kind, file.path(work_dir, "book.duckdb"))
  on.exit(ledgr_snapshot_close(s))
  start <- as.double(Sys.time())
  v <- assembly_run(s, kind)
  elapsed <- as.double(Sys.time()) - start
  list(seconds = c(warm = elapsed), work = assembly_check(v, kind))
}
