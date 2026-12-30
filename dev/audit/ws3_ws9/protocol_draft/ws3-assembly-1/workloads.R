# Frozen reference travels in protocol.md, one of the harness's four files.
assembly_source <- tail(Filter(function(e) exists("file", e, inherits = FALSE) &&
  exists("envir", e, inherits = FALSE), sys.frames()), 1L)[[1L]]$file
assembly_reference <- local({
  lines <- readLines(file.path(dirname(assembly_source), "protocol.md"), warn = FALSE)
  text <- paste(lines[seq.int(match("<!-- base-sweep.csv -->", lines) + 1L,
    match("<!-- /base-sweep.csv -->", lines) - 1L)], collapse = "\n")
  stopifnot(identical(digest::digest(text, algo = "sha256", serialize = FALSE),
    "da03bf6cb3b86a9de1171ccc731859c0651178b1df63298160f7e6ecf4a91b80"))
  ref <- utils::read.csv(text = text, stringsAsFactors = FALSE)
  ref$final_equity <- as.numeric(ref$final_equity)
  ref
})
assembly_build <- function() {
  lib <- dirname(getNamespaceInfo(asNamespace("ledgr"), "path"))
  paths <- file.path(lib, c("timing_arm.txt", "SOURCE_COMMIT.txt"))
  stamps <- unique(vapply(paths[file.exists(paths)], function(p) trimws(readLines(p, warn = FALSE)[[1L]]), ""))
  stopifnot(length(stamps) == 1L)
  stamps[[1L]]
}
assembly_expectation <- function(build) {
  map <- c(ed259ed09d3a11afc1d09ec6399ad7e741a5df32 = "historical",
    "5bec69a3e7e5846789bbb221d46d12dae865450d" = "replacement")
  if (!build %in% names(map)) stop("no expectation for build")
  unname(map[[build]])
}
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
  invisible(lapply(Filter(function(x) inherits(x, "ledgr_backtest"), wf$test_runs), close))
  wf
}

assembly_check <- function(v, kind, build) {
  expectation <- assembly_expectation(build)
  if (kind == "sweep") {
    stopifnot(nrow(v) == 1000L, ncol(v) == 46L, all(v$status == "DONE"),
      identical(v$candidate_row, 1:1000),
      identical(v$final_equity, 1000 + (1:1000 %% 3) * 3))
    facts <- list(v$candidate_id, v$execution_seed, v$final_equity, v$n_trades)
    observed <- data.frame(position = seq_len(nrow(v)), candidate_row = v$candidate_row,
      strategy_n = vapply(v$params, function(p) p$n, integer(1L)), candidate_id = v$candidate_id,
      execution_seed = v$execution_seed, final_equity = v$final_equity, n_trades = v$n_trades)
    fields <- setdiff(names(observed), "candidate_id")
    stopifnot(identical(observed[fields], assembly_reference[fields], num.eq = FALSE))
    if (expectation == "replacement") stopifnot(all(observed$candidate_id != assembly_reference$candidate_id))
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
  if (expectation == "replacement") expected[["sweep"]] <-
    "89d2633de1e196487f10fc82dd6e367e58fc502a4f128307d4dd870e08048927"
  hash <- digest::digest(facts, algo = "sha256", serializeVersion = 2L)
  stopifnot(identical(hash,expected[[kind]]))
  common <- if (kind == "sweep") list(v$execution_seed, v$final_equity, v$n_trades, v$candidate_row) else facts
  work <- paste("ws3-assembly-1", kind, 1000L, digest::digest(common, algo = "sha256", serializeVersion = 2L))
  list(work = work, actual_digest = hash, expected_digest = expected[[kind]], expectation = expectation)
}

assembly <- function(args, work_dir) {
  kind <- args$kind; build <- assembly_build(); assembly_expectation(build)
  stopifnot(kind %in% c("sweep", "walk"), Sys.getenv("LEDGR_INTERNAL_DEBUG") != "1")
  s <- assembly_snapshot(kind, file.path(work_dir, "book.duckdb"))
  on.exit(ledgr_snapshot_close(s))
  start <- as.numeric(Sys.time())
  v <- assembly_run(s, kind)
  elapsed <- as.numeric(Sys.time()) - start
  checked <- assembly_check(v, kind, build)
  sidecar <- Sys.getenv("WS3_SIDECAR")
  if (!nzchar(sidecar) || !dir.exists(sidecar)) stop("WS3_SIDECAR must name an existing evidence directory")
  row <- data.frame(pid = Sys.getpid(), kind = kind, build = build, warm = elapsed,
    actual_digest = checked$actual_digest, expected_digest = checked$expected_digest,
    expectation = checked$expectation, work = checked$work)
  utils::write.csv(row, file.path(sidecar, sprintf("slot_%d.csv", Sys.getpid())), row.names = FALSE)
  list(seconds = c(warm = elapsed), work = checked$work)
}
