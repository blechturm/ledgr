# The availability result reader's marks (contracts.md#contract-availability-valuation):
# priced flags, mark sources and ages per pulse, read with one bounded query.
#
# Reference: an inclusive-prefix oracle built from the sealed bars and the
# valuation state, with a strict-cutoff control that must differ.
# Negative: the reader's one marks query, counted.
#
# Not tested here: the fold's own valuation marks and stops (test-fold-availability.R,
# test-fold-finalisation.R) and the valuation summary (test-availability-activation.R).

# Closes observed at or before a cutoff, read straight from the sealed bars.
marks_bar_history <- function(con, snapshot_id) {
  function(instrument_id, cutoff) {
    DBI::dbGetQuery(con, paste("SELECT instrument_id, ts_utc, open, high, low, close, volume FROM snapshot_bars",
      "WHERE snapshot_id = ? AND instrument_id = ? AND ts_utc <= ? ORDER BY ts_utc"),
      params = list(snapshot_id, instrument_id, as.POSIXct(cutoff, tz = "UTC")))
  }
}

# Priced, source and age of each instrument on `axis` at pulse `pulse_idx`,
# from the closes up to its cutoff (one second earlier with strict_cutoff).
marks_oracle <- function(provider, bar_history, axis, calendar, pulse_idx, strict_cutoff = FALSE) {
  close <- matrix(NA_real_, nrow = length(axis), ncol = pulse_idx, dimnames = list(axis, NULL))
  pulses <- as.POSIXct(calendar$pulses_posix, tz = "UTC")
  cutoff <- pulses[[pulse_idx]] - if (isTRUE(strict_cutoff)) 1 else 0
  for (i in seq_along(axis)) {
    history <- bar_history(axis[[i]], cutoff)
    if (nrow(history) == 0L) next
    index <- match(as.numeric(as.POSIXct(history$ts_utc, tz = "UTC")), as.numeric(pulses[seq_len(pulse_idx)]))
    keep <- !is.na(index)
    close[i, index[keep]] <- as.numeric(history$close[keep])
  }
  state <- ledgr:::ledgr_availability_valuation_state(bars_mat = list(close = close), instrument_ids = axis,
    pulses_posix = pulses[seq_len(pulse_idx)], max_sessions = as.integer(provider$valuation_policy$max_sessions))
  state$advance(pulse_idx, axis)
}

# A durable availability run read back with the reader and the oracle: review.
# ledgr-test-profile: review
testthat::test_that("availability results read their marks with one bounded query and match the inclusive-prefix oracle", {
  ledgr_test_claim("LCL-1080", block = "LTB-1080", rule = "contract-availability-valuation", kind = "reference")
  snapshot <- availability_runtime_fixture(days = 5L)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  experiment <- ledgr_experiment(opening = ledgr_opening(cash = 100000), snapshot, function(ctx, params) {
    target <- ctx$hold()
    target[ctx$buyable] <- 1
    target
  }, valuation_policy = ledgr_valuation_stale(2), cost_model = ledgr_cost_zero())
  run <- ledgr_run(experiment, run_id = "availability-marks")
  on.exit(close(run), add = TRUE)
  queries <- 0L
  marks_rows <- ledgr:::ledgr_availability_marks_rows
  availability <- local({
    testthat::local_mocked_bindings(ledgr_availability_marks_rows = function(...) {
      queries <<- queries + 1L
      marks_rows(...)
    }, .package = "ledgr")
    tibble::as_tibble(ledgr_results(run, "availability"))
  })
  testthat::expect_identical(queries, 1L)
  con <- ledgr:::get_connection(snapshot)
  info <- ledgr_snapshot_info(snapshot)
  provider <- ledgr:::ledgr_availability_provider(con, run$config, info$snapshot_hash[[1L]])
  calendar <- ledgr:::ledgr_availability_calendar(provider, run$config$backtest$start_ts_utc, run$config$backtest$end_ts_utc)
  pulses <- as.POSIXct(calendar$pulses_posix, tz = "UTC")
  bar_history <- marks_bar_history(con, as.character(run$config$data$snapshot_id))
  ids <- unique(as.character(availability$instrument_id))
  # The marks query is bounded by its cutoff.
  bounded <- marks_rows(con, info$snapshot_id[[1L]], ids, pulses[[1L]])
  full <- marks_rows(con, info$snapshot_id[[1L]], ids, pulses[[length(pulses)]])
  testthat::expect_gt(nrow(bounded), 0L)
  testthat::expect_lt(nrow(bounded), nrow(full))
  testthat::expect_true(all(bounded$ts_utc <= pulses[[1L]]))
  times <- sort(unique(availability$ts_utc))
  for (time in times) {
    rows <- availability[availability$ts_utc == time, , drop = FALSE]
    axis <- as.character(rows$instrument_id)
    oracle <- marks_oracle(provider, bar_history, axis, calendar, match(as.numeric(time), as.numeric(pulses)))
    testthat::expect_identical(rows$priced, as.logical(oracle$priced[axis]))
    testthat::expect_identical(rows$mark_source, as.character(oracle$source[axis]))
    testthat::expect_identical(rows$mark_age, as.integer(oracle$age[axis]))
  }
  # Control: a strict cutoff (closes before the pulse only) changes the first pulse's priced flags.
  first <- availability[availability$ts_utc == min(times), , drop = FALSE]
  strict <- marks_oracle(provider, bar_history, as.character(first$instrument_id), calendar,
                         match(as.numeric(min(times)), as.numeric(pulses)), strict_cutoff = TRUE)
  testthat::expect_false(identical(first$priced, as.logical(strict$priced[first$instrument_id])))
})
