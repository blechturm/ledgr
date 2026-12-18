# Cut 44 timing workloads (decision (15)). Each slot seals its own synthetic
# snapshot in its work directory, outside the clock, then times one
# ledgr_run() or one ledgr_sweep(). The book is made by multiplication and
# division only, with long decimals, so both arms see the same input doubles
# (the base rounds them to eight decimals on import; the candidate stores
# them as given).

cut44_clock <- function() as.numeric(Sys.time())

# n instruments over d weekdays from 2020-01-01; prices with long decimals.
cut44_book <- function(n, d) {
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

cut44_snapshot <- function(work_dir, n, d, sessions) {
  book <- cut44_book(n, d)
  path <- file.path(work_dir, "cut44.duckdb")
  if (sessions) {
    # Every civil day from the first bar to the last; weekends closed.
    traded <- as.Date(sort(unique(book$ts_utc)), tz = "UTC")
    days <- seq(min(traded), max(traded), by = "day")
    open <- days %in% traded
    facts <- ledgr::ledgr_facts(ledgr::ledgr_facts_sessions(data.frame(session_date = days,
      status = ifelse(open, "open", "closed"), session_open = ifelse(open, "09:30:00", NA),
      session_close = ifelse(open, "16:00:00", NA), knowledge_time = as.POSIXct(days, tz = "UTC") - 86400),
      venue_id = "CUT44", timezone = "UTC"))
    ledgr::ledgr_snapshot_from_df(book, facts = facts, db_path = path)
  } else {
    ledgr::ledgr_snapshot_from_df(book, db_path = path)
  }
}

# Weighted rebalance into the n strongest 63-session returns, every pulse.
cut44_rebalance <- function(ctx, params) {
  score <- ledgr::ledgr_signal_return(ctx, 63L)
  selected <- ledgr::ledgr_select_top(score, n = params$n, within = ctx$buyable)
  weights <- ledgr::ledgr_weight_equal(selected)
  list(targets = ledgr::ledgr_target_rebalance(ctx, weights = weights, invest_fraction = 0.95,
    index_leavers = "keep", capital_base = "remaining_equity"))
}

# add_value into the five strongest, exits of held names outside the top
# twenty, every pulse.
cut44_adjust <- function(ctx, params) {
  score <- ledgr::ledgr_signal_return(ctx, 63L)
  keep <- ledgr::ledgr_select_top(score, n = 20L, within = ctx$buyable)
  buy <- utils::head(keep, 5L)
  held <- ctx$universe[ctx$position != 0]
  exit <- stats::setNames(ctx$universe %in% setdiff(held, keep), ctx$universe)
  add <- if (length(buy)) stats::setNames(rep(150, length(buy)), buy) else NULL
  list(targets = ledgr::ledgr_target_adjust(ctx, add_value = add, exit = exit))
}

# Steps for every other instrument, where the build has the argument (the
# fractional cell). The base build sizes in whole units.
cut44_steps <- function(snapshot_ids) {
  if (!"quantity_step" %in% names(formals(ledgr::ledgr_experiment))) return(list())
  ids <- snapshot_ids[seq(1L, length(snapshot_ids), by = 2L)]
  list(quantity_step = stats::setNames(rep(c(1e-4, 1e-6), length.out = length(ids)), ids))
}

cut44_run <- function(args, work_dir) {
  n <- as.integer(args$instruments)
  d <- as.integer(args$days)
  sessions <- identical(args$clock, "sessions")
  verb <- args$verb
  if (!isTRUE(verb %in% c("rebalance", "adjust")) || !isTRUE(args$cycle %in% c("run", "sweep")) ||
      !isTRUE(args$steps %in% c("none", "half"))) stop("Cut 44 cell arguments not registered")
  options(ledgr.debug = FALSE)
  snapshot <- cut44_snapshot(work_dir, n, d, sessions)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  steps <- if (identical(args$steps, "half")) cut44_steps(sprintf("I%03d", seq_len(n))) else list()
  exp <- do.call(ledgr::ledgr_experiment, c(list(snapshot,
    if (identical(verb, "rebalance")) cut44_rebalance else cut44_adjust,
    features = list(ledgr::ledgr_ind_returns(63L)), opening = ledgr::ledgr_opening(1e6),
    cost_model = ledgr::ledgr_cost_zero()), steps))
  t0 <- cut44_clock()
  if (identical(args$cycle, "run")) {
    invisible(ledgr::ledgr_run(exp, params = list(n = 10L), seed = 44L))
  } else {
    invisible(ledgr::ledgr_sweep(exp, data.frame(n = c(8L, 10L, 12L)), workers = 1L, stop_on_error = TRUE, seed = 44L))
  }
  seconds <- stats::setNames(cut44_clock() - t0, args$cycle)
  list(seconds = seconds, work = paste(c(verb, args$cycle, if (sessions) "sessions" else "bars", n, d,
    if (identical(args$steps, "half")) "steps-where-supported" else "whole"), collapse = ":"))
}
