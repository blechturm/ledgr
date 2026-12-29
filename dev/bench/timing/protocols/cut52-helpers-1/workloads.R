# Pinned synthetic inputs from r_floor/fixture.R and cut45-sizing-basis-1.
# Shared fixture and the ledgr oracle run for the R-floor spike.
# The workload is the published peer-benchmark rule: SMA5/SMA10 transition,
# quantities 0 or 1, cash 1e7, zero cost, no risk, fixed basket.

r_floor_fixture <- function(n_inst, n_pulse) {
  bars <- ledgr::ledgr_sim_bars(n_inst, n_pulse, seed = 20260530L,
    start = "2020-01-01", instrument_prefix = "P")
  bars$ts_utc <- bars$ts_utc + 21 * 3600
  for (name in c("open", "high", "low", "close", "volume")) bars[[name]] <- round(bars[[name]], 8L)
  bars <- bars[order(bars$instrument_id, bars$ts_utc, method = "radix"), ]
  rownames(bars) <- NULL
  list(bars = bars, n_inst = n_inst, n_pulse = n_pulse)
}

r_floor_transition <- function(ctx, params) {
  fast <- ctx$fast
  slow <- ctx$slow
  usable <- is.finite(fast) & is.finite(slow)
  above <- usable & fast > slow
  targets <- ctx$hold()
  enter <- ctx$state$usable & usable & above & !ctx$state$above
  exit <- ctx$state$usable & usable & !above & ctx$state$above
  targets[enter] <- 1
  targets[exit] <- 0
  ledgr_strategy_result(targets, above = above, usable = usable)
}



# n instruments over d weekdays from 2020-01-01, prices made by
# multiplication and division only.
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


# Independent author and inline versions from strategy_helpers/research.R.
# A researcher's script. The same file is used in the disposable R package.
limit_step <- function(gap) min(2, max(-2, gap))
move_book <- function(ctx, goal) {
  q <- ctx$hold()
  q[1] <- q[1] + limit_step(goal - q[1])
  q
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

cut52_transition <- function(ctx, params) move_book(ctx, params$goal)
cut52_schur <- function(ctx, params) {
  x <- ledgr_history_matrix(ctx, feature = "return_1", lookback = params$lookback, min_instruments = 4L)
  if (!ledgr_passed_warmup(x)) return(ctx$hold())
  w <- ledgr_align_weights(fit_blocks(x, params$gamma), x)
  ledgr_target_rebalance(ctx, weights = w, invest_fraction = 0.8)
}

cut52_reference <- function(shape) {
  if (shape == "transition") return(function(ctx, params) {
    limit_step <- function(gap) min(2, max(-2, gap))
    move_book <- function(ctx, goal) {
      q <- ctx$hold()
      q[1] <- q[1] + limit_step(goal - q[1])
      q
    }
    (function(ctx, params) move_book(ctx, params$goal))(ctx, params)
  })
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

cut52_plain <- function(ctx, params) {
  x <- ctx$hold()
  x[1] <- params$goal
  x
}

cut52_signal <- function(ctx) stats::setNames(rep("LONG", length(ctx$universe)), ctx$universe)

cut52_make <- function(s, shape, base) {
  common <- list(snapshot = s, opening = ledgr_opening(100000), cost_model = ledgr_cost_zero())
  if (shape %in% c("10x7200", "500x1260")) {
    return(ledgr_experiment(s, r_floor_transition, opening = ledgr_opening(1e7),
      features = ledgr_feature_map(
        fast = ledgr_ind_ttr("SMA", input = "close", id = "fast", n = 5L),
        slow = ledgr_ind_ttr("SMA", input = "close", id = "slow", n = 10L)),
      cost_model = ledgr_cost_zero(), asset_state = list(above = FALSE, usable = FALSE)))
  }
  if (shape == "schur") common$features <- list(ledgr_ind_returns(1L))
  if (shape %in% c("transition", "schur")) {
    if (base) {
      common$strategy <- cut52_reference(shape)
    } else {
      common$strategy <- if (shape == "transition") cut52_transition else cut52_schur
      common$helpers <- if (shape == "transition") list(move_book = move_book, limit_step = limit_step) else
        list(fit_blocks = fit_blocks, conditional = conditional)
    }
  } else common$strategy <- if (shape == "plain") cut52_plain else ledgr_signal_strategy(cut52_signal)
  do.call(ledgr_experiment, common)
}

cut52_hash <- function(x) digest::digest(serialize(x, NULL, version = 2L), algo = "sha256", serialize = FALSE)

cut52_economics <- function(bt) {
  on.exit(close(bt))
  f <- ledgr_results(bt, "fills")
  eq <- ledgr_results(bt, "equity")
  stopifnot(nrow(eq) > 0L)
  list(as.numeric(eq$ts_utc), eq$equity, as.numeric(f$ts_utc), f$instrument_id,
       f$side, f$qty, f$price, f$realized_pnl)
}

cut52 <- function(args, work_dir) {
  shape <- args$shape
  op <- args$op
  n <- as.integer(args$n)
  lib <- dirname(getNamespaceInfo("ledgr", "path"))
  base <- identical(readLines(file.path(lib, "timing_arm.txt"))[1L], "19c05266c99693b8524e58fd34af0d61e86d17bb")
  old <- Sys.getenv("R_LIBS")
  on.exit(Sys.setenv(R_LIBS = old))
  Sys.setenv(R_LIBS = paste(c(lib, .libPaths()), collapse = .Platform$path.sep))
  large <- shape %in% c("10x7200", "500x1260")
  composed <- shape %in% c("transition", "schur")
  bars <- if (large) {
    d <- as.integer(strsplit(shape, "x", fixed = TRUE)[[1]])
    r_floor_fixture(d[1], d[2])$bars
  } else cut45_book(if (shape == "schur") 4L else 10L, 252L)
  s <- ledgr_snapshot_from_df(bars, snapshot_id = "speed", price_basis = "split_adjusted",
                              db_path = file.path(work_dir, "speed.duckdb"))
  on.exit(ledgr_snapshot_close(s), add = TRUE)
  grid <- if (shape == "schur") data.frame(gamma = c(0.25, 0.75), lookback = c(10L, 12L)) else data.frame(goal = 1:8)
  params <- if (large || shape == "signal") list() else as.list(grid[if (shape == "transition") 6L else 1L, , drop = FALSE])
  seed <- if (large) 20260530L else 42L
  ex <- cut52_make(s, shape, base)
  run <- function(id) ledgr_run(ex, params = params, run_id = id, seed = seed)
  if (composed) {
    check <- run("kind")
    close(check)
    rec <- ledgr_run_strategy(s, "kind")
    expected <- paste(deparse(cut52_reference(shape), width.cutoff = 500L), collapse = "\n")
    stopifnot(identical(rec$strategy_source_text, expected), rec$hash_verified)
    if (!base) stopifnot(identical(rec$strategy_source_capture_method, "composed_helpers"),
                         is.character(rec$strategy_identity), nzchar(rec$strategy_identity))
  }
  if (op %in% c("repeat", "repair", "inspect", "trust")) {
    original <- cut52_economics(run("source"))
    con <- ledgr:::get_connection(s)
  }
  if (op %in% c("save", "select", "promote")) {
    sw <- ledgr_sweep(ex, grid, seed = seed, stop_on_error = TRUE)
    if (op == "select") invisible(ledgr_sweep_save(sw, s, sweep_id = "saved"))
    if (op == "promote") chosen <- ledgr_candidate(sw, 1L)
  }
  now <- function() as.numeric(Sys.time())
  if (op == "fold") {
    ns <- asNamespace("ledgr")
    inner <- get("ledgr_fold_envelope", ns)
    replace_fold <- function(fn) {
      unlockBinding("ledgr_fold_envelope", ns)
      assign("ledgr_fold_envelope", fn, ns)
      lockBinding("ledgr_fold_envelope", ns)
    }
    folded <- 0
    calls <- 0L
    replace_fold(function(execution, output_handler) {
      t <- now()
      calls <<- calls + 1L
      on.exit(folded <<- folded + (now() - t))
      inner(execution, output_handler)
    })
    on.exit(replace_fold(inner), add = TRUE)
  }
  results <- vector("list", n)
  elapsed <- 0
  for (i in seq_len(n)) {
    id <- paste0("trial", i)
    if (op == "repair") stopifnot(DBI::dbExecute(con, "DELETE FROM equity_curve WHERE run_id = 'source'") > 0L)
    if (op == "walk") {
      folds <- ledgr_folds_rolling("2020-01-01", "2020-03-30", train_window = "30 days", test_window = "30 days")
      walk_grid <- data.frame(goal = seq_len(3L) + i)
    }
    start <- now()
    x <- switch(op,
      preflight = ledgr_strategy_preflight(cut52_plain),
      construct = ledgr_experiment(s, cut52_plain, opening = ledgr_opening(100000), cost_model = ledgr_cost_zero()),
      run = , fold = run(id),
      "repeat" = run("source"),
      sweep1 = ledgr_sweep(ex, grid, workers = 1L, seed = seed, stop_on_error = TRUE),
      sweep2 = ledgr_sweep(ex, grid, workers = 2L, seed = seed, stop_on_error = TRUE),
      save = ledgr_sweep_save(sw, s, sweep_id = id),
      select = ledgr_candidate(ledgr_sweep_open(s, "saved"), 1L),
      promote = ledgr_promote(ex, chosen, run_id = id),
      inspect = ledgr_run_strategy(s, "source"),
      trust = ledgr_run_strategy(s, "source", trust = TRUE),
      repair = ledgr_state_reconstruct("source", con),
      walk = ledgr_walk_forward(ex, walk_grid, folds, ledgr_rule_argmax("annualized_return")),
      stop("unknown cell"))
    elapsed <- elapsed + (now() - start)
    results[[i]] <- switch(op,
      preflight = {stopifnot(x$allowed); x$tier},
      construct = {stopifnot(inherits(x, "ledgr_experiment")); x$opening$cash},
      run = , fold = , "repeat" = , promote = cut52_economics(x),
      sweep1 = , sweep2 = {stopifnot(all(x$status == "DONE")); list(x$final_equity, x$n_trades, x$execution_seed)},
      save = ledgr_sweep_open(s, id)$final_equity,
      select = list(x$params, x$execution_seed),
      inspect = , trust = {stopifnot(x$hash_verified, identical(is.function(x$strategy_function), op == "trust")); x$strategy_params},
      repair = {stopifnot(identical(x$equity_curve$equity, original[[2L]])); x$equity_curve$equity},
      walk = {
        tests <- Filter(Negate(is.null), x$test_runs)
        stopifnot(length(tests) > 0L)
        lapply(unname(tests), cut52_economics)
      })
  }
  if (op == "fold") {
    stopifnot(calls == n)
    elapsed <- folded
  }
  stopifnot(length(results) == n, !any(vapply(results, is.null, logical(1))))
  list(seconds = stats::setNames(elapsed, op), work = paste(op, shape, n, cut52_hash(results), sep = "|"))
}
