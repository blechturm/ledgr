args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L, Sys.getenv("LEDGR_INTERNAL_DEBUG") == "1")
.libPaths(c(args[[1L]], .libPaths()))
library(ledgr)
stopifnot(identical(normalizePath(dirname(find.package("ledgr"))), normalizePath(args[[1L]])))

sample_ms <- function(operation, iterations, case, rows, cols) {
  invisible(operation())
  elapsed <- replicate(7L, {
    gc()
    system.time(for (i in seq_len(iterations)) invisible(operation()), gcFirst = FALSE)[["elapsed"]]
  }) * 1000 / iterations
  data.frame(build = args[[2L]], case, rows, cols, iterations, median_ms = median(elapsed),
    min_ms = min(elapsed), max_ms = max(elapsed))
}

run <- function() {
  sessions <- ledgr_utc("2000-01-01") + (0:1999) * 86400
  ids <- sprintf("S%03d", 1:250)
  bars <- data.frame(instrument_id = rep(ids, each = length(sessions)),
    ts_utc = rep(sessions, length(ids)), open = 10, high = 10, low = 10, close = 10, volume = 100)
  snapshot <- ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
    opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  pulse <- ledgr_pulse_snapshot(exp, ts_utc = tail(sessions, 1L))
  on.exit(close(pulse), add = TRUE, after = FALSE)
  wide <- ledgr_history_frame(pulse, bar = "close", lookback = Inf)
  long <- ledgr_history_frame(pulse, bar = "close", lookback = Inf, layout = "long")
  stopifnot(identical(dim(wide), c(2000L, 251L)), nrow(long) == 500000L)

  small <- ledgr_snapshot_from_df(bars[1:4, ], db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr_snapshot_close(small), add = TRUE)
  sweep_exp <- ledgr_experiment(small, function(ctx, params) c(S001 = params$z_qty),
    opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  sweep <- ledgr_sweep(sweep_exp, data.frame(a_constant = "a", b_constant = TRUE,
    c_constant = 3L, z_mode = c("fast", "slow"), z_qty = 1:4))
  stopifnot(all(sweep$status == "DONE"))
  # Scale the already executed rows to isolate print cost from execution.
  sweep <- sweep[rep(1:4, length.out = 5000L), ]
  sweep$candidate_id <- sprintf("candidate_%05d", seq_len(nrow(sweep)))
  review <- ledgr_sweep_review(sweep, rank_by = n_trades, n = 50L)
  options(width = 80L)

  compare <- function(x, label, check_reps, print_reps) {
    rbind(sample_ms(function() ledgr:::ledgr_history_require_consistent(x), check_reps,
      paste(label, "check"), nrow(x), ncol(x)),
      sample_ms(function() capture.output(print(x)), print_reps,
        paste(label, "print"), nrow(x), ncol(x)))
  }
  rbind(compare(wide, "wide", 200L, 20L),
    compare(long, "long", 10L, 10L),
    sample_ms(function() capture.output(print(sweep)), 10L, "sweep print", nrow(sweep), ncol(sweep)),
    sample_ms(function() capture.output(print(review)), 20L, "review print", nrow(review$top), ncol(review$top)))
}

write.csv(run(), stdout(), row.names = FALSE)
