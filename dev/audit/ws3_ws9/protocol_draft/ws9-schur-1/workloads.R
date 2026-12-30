# Frozen Schur subset; source line mapping and clock refusal are in protocol.md.
cut45_book <- function(n, d) {
  ids <- sprintf("I%03d", seq_len(n))
  days <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * (0:(2L * d))
  days <- days[!format(days, "%u", tz = "UTC") %in% c("6", "7")][seq_len(d)]
  step <- seq_len(d)
  do.call(rbind, lapply(seq_len(n), function(j) {
    base <- 3.7 + 997 * ((j * 7919) %% 1000) / 1000
    drift <- cumprod(1 + (((step * 37 + j * 11) %% 23) - 11) / 1000)
    close <- base * drift
    open <- close * (1 + (((step * 13 + j * 5) %% 9) - 4) / 2000)
    data.frame(instrument_id = ids[[j]], ts_utc = days, open = open, high = pmax(open, close) * 1.0013,
      low = pmin(open, close) * 0.9987, close = close, volume = 1000 + step, stringsAsFactors = FALSE)
  }))
}

# A small Schur-complement exercise, not a reference portfolio implementation.
# Fixed two-block partition, damped conditional variances, long-only allocation.
conditional <- function(s, a, b, gamma) {
  cross <- s[a, b]
  s[a, a] - gamma * cross %*% solve(s[b, b], t(cross))
}
fit_blocks <- function(x, gamma) {
  s <- stats::cov(x)
  s <- s + diag(mean(diag(s)) / 10, 4)
  left <- conditional(s, 1:2, 3:4, gamma)
  right <- conditional(s, 3:4, 1:2, gamma)
  score <- 1 / c(diag(left), diag(right))
  score / sum(score)
}
cut52_schur <- function(ctx, params) {
  x <- ledgr_history_matrix(ctx, feature = "return_1", lookback = params$lookback, min_instruments = 4L)
  if (!ledgr_passed_warmup(x)) return(ctx$hold())
  w <- ledgr_align_weights(fit_blocks(x, params$gamma), x)
  ledgr_target_rebalance(ctx, weights = w, invest_fraction = 0.8)
}

cut52_reference <- function(shape) {
  function(ctx, params) {
    conditional <- function(s, a, b, gamma) {
      cross <- s[a, b]
      s[a, a] - gamma * cross %*% solve(s[b, b], t(cross))
    }
    fit_blocks <- function(x, gamma) {
      s <- stats::cov(x)
      s <- s + diag(mean(diag(s)) / 10, 4)
      left <- conditional(s, 1:2, 3:4, gamma)
      right <- conditional(s, 3:4, 1:2, gamma)
      score <- 1 / c(diag(left), diag(right))
      score / sum(score)
    }
    (function(ctx, params) {
      x <- ledgr_history_matrix(ctx, feature = "return_1", lookback = params$lookback, min_instruments = 4L)
      if (!ledgr_passed_warmup(x)) return(ctx$hold())
      w <- ledgr_align_weights(fit_blocks(x, params$gamma), x)
      ledgr_target_rebalance(ctx, weights = w, invest_fraction = 0.8)
    })(ctx, params)
  }
}

cut52_hash <- function(x) digest::digest(serialize(x, NULL, version = 2L), algo = "sha256", serialize = FALSE)

cut52_economics <- function(bt) {
  on.exit(close(bt))
  f <- ledgr_results(bt, "fills")
  eq <- ledgr_results(bt, "equity")
  stopifnot(nrow(eq) > 0L)
  list(as.numeric(eq$ts_utc), eq$equity, as.numeric(f$ts_utc), f$instrument_id,
       f$side, f$qty, f$price, f$realized_pnl, f$fee)
}

schur_make <- function(s, composed = FALSE) {
  common <- list(snapshot = s, opening = ledgr_opening(100000), cost_model = ledgr_cost_zero())
  common$features <- list(ledgr_ind_returns(1L))
  common$strategy <- cut52_reference("schur")
  if (composed) {
    common$strategy <- cut52_schur
    common$helpers <- list(fit_blocks = fit_blocks, conditional = conditional)
  }
  do.call(ledgr_experiment, common)
}

schur_observe <- function(work_dir, composed = FALSE, stamp = "timing_arm.txt", clock = "run") {
  stopifnot(clock %in% c("run", "fold"))
  if (!Sys.getenv("LEDGR_INTERNAL_DEBUG") %in% c("", "0") ||
      isTRUE(get(".ledgr_debug", asNamespace("ledgr")))) stop("Schur requires debug off")
  launch <- paste0(Sys.getpid(), "@", sprintf("%.0f", floor(as.numeric(ps::ps_create_time(ps::ps_handle())) * 1000)))
  s <- ledgr_snapshot_from_df(cut45_book(4L, 252L), snapshot_id = "speed",
    price_basis = "split_adjusted", db_path = file.path(work_dir, "speed.duckdb"))
  on.exit(ledgr_snapshot_close(s))
  grid <- data.frame(gamma = c(0.25, 0.75), lookback = c(10L, 12L))
  params <- as.list(grid[1L, , drop = FALSE])
  ex <- schur_make(s, composed)
  run <- function(id) ledgr_run(ex, params = params, run_id = id, seed = 42L)
  check <- run("kind")
  close(check)
  rec <- ledgr_run_strategy(s, "kind")
  expected <- paste(deparse(cut52_reference("schur"), width.cutoff = 500L), collapse = "\n")
  stopifnot(identical(rec$strategy_source_text, expected), rec$hash_verified)
  if (composed) stopifnot(identical(rec$strategy_source_capture_method, "composed_helpers"),
    is.character(rec$strategy_identity), nzchar(rec$strategy_identity))
  retained <- NULL
  engines <- sweep_ids <- NULL
  if (clock == "fold") {
    results <- retained <- vector("list", 7L); engines <- numeric(7L); sweep_ids <- character(7L)
    for (i in seq_len(7L)) {
      sw <- ledgr_sweep(ex, grid[1L, , drop = FALSE], seed = 42L, workers = 1L,
        stop_on_error = TRUE, retain = ledgr_sweep_retention(returns = "completed"))
      stopifnot(nrow(sw) == 1L, sw$status == "DONE", is.finite(sw$t_engine), sw$t_engine > 0,
        is.finite(sw$t_results), sw$t_results >= 0)
      results[[i]] <- cut52_economics(ledgr_run(ex, params = params, seed = sw$execution_seed, run_id = paste0("sweep_reference", i)))
      eq <- ledgr_sweep_returns(sw)
      retained[[i]] <- list(as.numeric(eq$ts_utc), eq$equity)
      stopifnot(identical(retained[[i]], results[[i]][1:2]))
      engines[i] <- sw$t_engine; sweep_ids[i] <- attr(sw, "sweep_id")
    }
    stopifnot(!anyDuplicated(sweep_ids), all(nzchar(sweep_ids))); elapsed <- sum(engines)
  } else {
    results <- vector("list", 4L)
    elapsed <- 0
    for (i in seq_len(4L)) {
      start <- as.numeric(Sys.time())
      bt <- run(paste0("trial", i))
      elapsed <- elapsed + (as.numeric(Sys.time()) - start)
      results[[i]] <- cut52_economics(bt)
    }
  }
  work <- paste(clock, "schur", length(results), cut52_hash(results), sep = "|")
  out <- Sys.getenv("WS9_SCHUR_OBSERVATIONS")
  if (nzchar(out)) {
    stopifnot(dir.exists(out))
    lib <- dirname(getNamespaceInfo("ledgr", "path"))
    build <- readLines(file.path(lib, stamp), warn = FALSE)[[1L]]
    stopifnot(grepl("^[0-9a-f]{40}$", build))
    saveRDS(list(build = build, rule = if (composed) "composed" else "handwritten",
      cell = paste0(clock, "_schur"), clock = clock, seconds = elapsed, work = work, economics = results, launch = launch,
      retained = retained, engines = engines, sweep_ids = sweep_ids,
      token = if (composed) Sys.getenv("WS9_SCHUR_TOKEN") else ""),
      tempfile("observation_", tmpdir = out, fileext = ".rds"))
  }
  list(seconds = stats::setNames(elapsed, clock), work = work)
}

schur <- function(args, work_dir) schur_observe(work_dir, composed = FALSE,
  stamp = Sys.getenv("WS9_SCHUR_STAMP", "timing_arm.txt"), clock = args$clock)
