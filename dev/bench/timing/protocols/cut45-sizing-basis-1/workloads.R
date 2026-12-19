# Cut 45 timing workloads (decision (12)). Each slot seals its own synthetic
# snapshot in its work directory, outside the clock, then times one
# ledgr_run() whose strategy calls a bare target verb on every pulse. Both
# arms run the same program; only the build differs.

cut45_clock <- function() as.numeric(Sys.time())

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

# Weighted rebalance into the n strongest 63-session returns, every pulse.
cut45_rebalance <- function(ctx, params) {
  score <- ledgr::ledgr_signal_return(ctx, 63L)
  selected <- ledgr::ledgr_select_top(score, n = params$n, within = ctx$buyable)
  list(targets = ledgr::ledgr_target_rebalance(ctx, weights = ledgr::ledgr_weight_equal(selected),
    invest_fraction = 0.95, index_leavers = "keep", capital_base = "remaining_equity"))
}

# Weighted adjust: equal weights on the n strongest, held names outside the
# top twenty exited, every other holding kept, on remaining equity.
cut45_adjust <- function(ctx, params) {
  score <- ledgr::ledgr_signal_return(ctx, 63L)
  top <- ledgr::ledgr_select_top(score, n = 20L, within = ctx$buyable)
  selected <- utils::head(top, params$n)
  held <- ctx$universe[ctx$position != 0]
  exit <- stats::setNames(ctx$universe %in% setdiff(held, top), ctx$universe)
  list(targets = ledgr::ledgr_target_adjust(ctx, weights = ledgr::ledgr_weight_equal(selected, each = 0.09),
    exit = exit, capital_base = "remaining_equity", invest_fraction = 0.95))
}

cut45_run <- function(args, work_dir) {
  n <- as.integer(args$instruments)
  d <- as.integer(args$days)
  verb <- args$verb
  if (!isTRUE(verb %in% c("rebalance", "adjust"))) stop("Cut 45 cell arguments not registered")
  options(ledgr.debug = FALSE)
  snapshot <- ledgr::ledgr_snapshot_from_df(cut45_book(n, d), db_path = file.path(work_dir, "cut45.duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, if (identical(verb, "rebalance")) cut45_rebalance else cut45_adjust,
    features = list(ledgr::ledgr_ind_returns(63L)), opening = ledgr::ledgr_opening(1e6),
    cost_model = ledgr::ledgr_cost_zero())
  t0 <- cut45_clock()
  invisible(ledgr::ledgr_run(exp, params = list(n = 10L), seed = 45L))
  list(seconds = c(run = cut45_clock() - t0), work = paste(verb, "run", "bars", n, d, sep = ":"))
}
