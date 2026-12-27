# Cut 46 timing workloads (decision (7)). Each slot seals its own synthetic
# snapshot in its work directory and builds the experiment outside the
# clock. The opening carries three FIFO lots of I001, .1, .2 and .3 at 10,
# with the position 0.6000000000000001, their exact FIFO-order net. The
# strategy holds. Both arms run the same program; only the build differs.

cut46_clock <- function() as.numeric(Sys.time())

# n instruments over d weekdays from 2020-01-01, prices made by
# multiplication and division only.
cut46_book <- function(n, d) {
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

cut46_opening <- function() {
  opening <- ledgr::ledgr_opening(1e6, positions = c(I001 = 0.6000000000000001), cost_basis = c(I001 = 10))
  opening$carried <- list(lots = list(instrument_id = rep("I001", 3L), qty = c(.1, .2, .3), price = rep(10, 3L)))
  opening
}

cut46_hold <- function(ctx, params) ctx$hold()

cut46_run <- function(args, work_dir) {
  n <- as.integer(args$instruments)
  d <- as.integer(args$days)
  op <- args$operation
  if (!isTRUE(op %in% c("run", "reopen"))) stop("Cut 46 cell arguments not registered")
  options(ledgr.debug = FALSE)
  snapshot <- ledgr::ledgr_snapshot_from_df(cut46_book(n, d), db_path = file.path(work_dir, "cut46.duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, cut46_hold, opening = cut46_opening(), cost_model = ledgr::ledgr_cost_zero())
  if (identical(op, "run")) {
    t0 <- cut46_clock()
    bt <- ledgr::ledgr_run(exp, run_id = "cut46", seed = 46L)
    seconds <- cut46_clock() - t0
    close(bt)
  } else {
    # The matching DONE run is created and its handle closed before the
    # clock; the clock surrounds reopening it with the same snapshot handle.
    bt <- ledgr::ledgr_run(exp, run_id = "cut46", seed = 46L)
    # Run info reads the same completion row on builds before and after
    # Cut 58 retired ledgr_run_completion().
    stopifnot(identical(ledgr::ledgr_run_info(snapshot, "cut46")$completion_status, "DONE"))
    close(bt)
    t0 <- cut46_clock()
    reopened <- ledgr::ledgr_run_open(snapshot, "cut46")
    seconds <- cut46_clock() - t0
    close(reopened)
  }
  list(seconds = stats::setNames(seconds, op), work = paste("carried", op, n, d, sep = ":"))
}
