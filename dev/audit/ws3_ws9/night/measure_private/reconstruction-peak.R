# Part 28. Build inputs with reads.R build LIB SHAPE trading SCRATCH MANIFEST.
# Rscript reconstruction-peak.R run LIB MANIFEST WORKFLOW SCRATCH OUTPUT
# WORKFLOW reconstruct or cold; use two fresh invocations each at each size.
# Rscript reconstruction-peak.R check LIB OUTPUT UNUSED SCRATCH REPORT
# Private manifest follows reads.R, with a durable public equity/ledger/fills
# answer sidecar; snapshot source bindings remain accessible and unchanged.
# Native lifetime peaks include startup and opening; they do not locate a
# phase or establish a chunk/workspace bound. Output bytes are R object.size.
# The reconstruction clock includes forced source verification, ledger replay,
# comparison and any permitted publication. Its connection is opened first.
# The cold clock covers the first complete public ledger materialisation after
# verified snapshot/run opening. Neither clock includes the answer-sidecar read.
# Run this companion separately from read-counts.R; never trace a peak worker.
# Two sizes use the same generator, strategy and package default chunk setting.
source("dev/audit/ws3_ws9/night/measure_private/reads.R")
p28_reconstruction_check <- function(x) {
  p28_peak_check(x$peak)
  stopifnot(x$workflow %in% c("reconstruct", "cold"),
    identical(x$build, "5bec69a3e7e5846789bbb221d46d12dae865450d"), nzchar(x$input_digest),
    is.finite(x$seconds), x$seconds >= 0,
    is.finite(x$output_bytes), x$output_bytes > 0, x$output_rows > 0)
  p28_equal(x$answer, x$expected, "reconstruction or cold durable answer")
  p28_equal(x$output_rows, x$expected_rows, "ordered output completeness")
  p28_equal(x$output_bytes, as.numeric(object.size(x$raw_answer)), "retained output bytes")
  if (x$workflow == "reconstruct") {
    raw <- x$raw_answer
    p28_equal(raw$cash, raw$equity_curve[c("ts_utc", "cash")], "complete reconstructed cash axis")
    p28_equal(raw$pnl, raw$equity_curve[c("ts_utc", "realized_pnl", "unrealized_pnl")], "complete reconstructed pnl axis")
    p28_equal(raw$positions, x$expected$positions, "terminal positions from public trace")
    expected <- p28_pnl_reference(x$reference_fills, x$expected$equity)
    p28_equal(raw$pnl$realized_pnl, expected$realized_pnl, "exact realized P&L")
    p28_equal(raw$pnl$unrealized_pnl, expected$unrealized_pnl, "exact marked P&L")
  }
}
p28_reconstructed_equity <- function(x) {
  # Reconstruction publishes timestamp text; the public reader exposes UTC
  # instants. Compare the shared economic columns, preserving all row order.
  ts <- if (inherits(x$ts_utc, "POSIXct")) x$ts_utc else
    as.POSIXct(x$ts_utc, format = "%Y-%m-%dT%H:%M:%OSZ", tz = "UTC")
  data.frame(ts_utc = as.double(ts),
    equity = as.double(x$equity), cash = as.double(x$cash), positions_value = as.double(x$positions_value))
}
p28_terminal_positions <- function(diagnostics, ids, cutoff) {
  stopifnot(length(ids) > 0L)
  d <- diagnostics[diagnostics$instrument_id %in% ids & diagnostics$ts_utc <= cutoff &
    is.finite(diagnostics$position_after), ]
  d <- d[!duplicated(d$instrument_id, fromLast = TRUE), ]
  index <- match(ids, d$instrument_id)
  if (anyNA(index)) stop("Public trace lacks a terminal position witness; no inferred fallback")
  data.frame(instrument_id = ids, qty = as.double(d$position_after[index]))
}
p28_reconstruction <- function(m, workflow, scratch) {
  p28_manifest_check(m)
  path <- file.path(scratch, "peak.duckdb")
  s <- measure_copy(m, path)
  tryCatch({
    p28_run_universe(ledgr_run_info(s, m$run_id)$config, m$universe)
    p28_payload(p28_experiment(m, s), m, read.csv(m$grid))
  }, finally = ledgr_snapshot_close(s))
  if (workflow == "reconstruct") {
    refs <- measure_read_rds(m$answers)
    if (length(refs$reference$info$config$opening$positions)) stop("reference_flat_opening_required")
    if (any(refs$tables$ledger$event_type != "FILL")) stop("reference_fill_only_required")
    con <- ledgr_db_init(path)
    on.exit(if (!is.null(con)) DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
    observed <- p28_clock(function() ledgr_state_reconstruct(m$run_id, con))
    peak <- p28_peak() # in the live worker, before any oracle/result materialisation
    raw <- observed$value
    m <- c(m[setdiff(names(m), "answers")], measure_read_rds(m$answers)[c("overview", "metrics", "tables", "history", "reference")])
    eq <- p28_expected(m, "equity")
    answer <- list(equity = p28_reconstructed_equity(raw$equity_curve), positions = raw$positions)
    expected <- list(equity = p28_reconstructed_equity(eq), positions = p28_terminal_positions(
      p28_expected(m, "diagnostics"), m$universe, tail(eq$ts_utc, 1L)))
    rows <- nrow(raw$equity_curve)
    expected_rows <- nrow(expected$equity)
    refs <- m
    if (any(refs$tables$ledger$event_type != "FILL")) stop("reference_fill_only_required")
    if (length(refs$reference$info$config$opening$positions)) stop("reference_flat_opening_required")
    reference_fills <- refs$tables$ledger
    # Also compare the durable reader after reconstruction, on its own store.
    DBI::dbDisconnect(con, shutdown = TRUE)
    con <- NULL
    s <- ledgr_snapshot_open(path, m$snapshot_id, verify = TRUE)
    on.exit(ledgr_snapshot_close(s), add = TRUE)
    bt <- ledgr_run_open(s, m$run_id); on.exit(close(bt), add = TRUE)
    p28_equal(p28_reconstructed_equity(ledgr_results(bt, "equity")), expected$equity, "durable post-reconstruction equity")
  } else {
    s <- ledgr_snapshot_open(path, m$snapshot_id, verify = TRUE)
    on.exit(ledgr_snapshot_close(s), add = TRUE)
    bt <- ledgr_run_open(s, m$run_id); on.exit(close(bt), add = TRUE)
    observed <- p28_clock(function() ledgr_results(bt, "ledger"))
    peak <- p28_peak()
    raw <- answer <- observed$value; expected <- p28_expected(m, "ledger")
    rows <- nrow(raw); expected_rows <- nrow(expected)
  }
  list(workflow = workflow, build = m$build, input_digest = m$input_digest,
    seconds = observed$seconds, peak = peak, raw_answer = raw, answer = answer, expected = expected,
    output_rows = rows, expected_rows = expected_rows, output_bytes = as.numeric(object.size(raw)),
    reference_fills = if (workflow == "reconstruct") reference_fills else NULL,
    store_bytes = file.size(path), workspace = "OUTSTANDING: no public workspace/native phase observer")
}
p28_fill_reference <- function(e, opening = list(positions = numeric(), cost_basis = numeric())) {
  # Independent complete-lot arithmetic; ordered scalar scan preserves binary operation order.
  stopifnot(all(is.finite(e$fee)), all(e$fee >= 0), all(e$side %in% c("BUY", "SELL")), !anyDuplicated(opening$carried$lots$instrument_id))
  ids <- union(names(opening$positions), unique(e$instrument_id)); q <- p <- cost <- numeric(length(ids)); total <- r <- comp <- 0
  if (length(opening$positions)) { k <- match(names(opening$positions), ids); q[k] <- opening$positions; p[k] <- opening$cost_basis; cost[k] <- q[k] * p[k]; for (v in cost) total <- total + v }
  delta <- basis <- realized <- numeric(nrow(e))
  for (j in seq_len(nrow(e))) {
    k <- match(e$instrument_id[j], ids); old <- cost[k]
    if (e$side[j] == "BUY") {
      if (q[k] != 0) stop("Reference requires one complete lot per instrument")
      q[k] <- e$qty[j]; p[k] <- e$price[j]; cost[k] <- q[k] * p[k]
    } else {
      if (q[k] <= 0 || q[k] < e$qty[j]) stop("Reference requires a covered long close")
      delta[j] <- 0 + ((e$price[j] - p[k]) * 1) * e$qty[j]; q[k] <- q[k] - e$qty[j]
      cost[k] <- old + (0 + -1 * (e$qty[j] * p[k])); if (q[k] == 0) cost[k] <- 0
    }
    total <- total - old + cost[k]; y <- (delta[j] - e$fee[j]) - comp; t <- r + y; comp <- (t - r) - y; r <- t
    basis[j] <- total; realized[j] <- r
  }
  e$realized_pnl <- delta
  list(fills = e, basis = basis, realized = realized)
}
p28_pnl_reference <- function(e, equity) {
  a <- p28_fill_reference(e); ts <- if (inherits(e$ts_utc, "POSIXct")) as.double(e$ts_utc) else e$ts_utc
  i <- findInterval(equity$ts_utc, ts)
  data.frame(realized_pnl = c(0, a$realized)[i + 1L], unrealized_pnl = equity$positions_value - c(0, a$basis)[i + 1L])
}
p28_reconstruction_main <- function(a) {
  stopifnot(length(a) == 6L); p28_start(a[[2L]], a[[5L]])
  if (a[[1L]] == "check") {
    x <- measure_read_rds(a[[3L]], verify_digest = TRUE)
    measure_binding(x$input_files$input, x$input_files$grid, x$input_files); p28_reconstruction_check(x)
    rows <- p28_faults(x, p28_reconstruction_check,
      c("answer", "expected", "output_rows", "output_bytes", "peak", "seconds", "build", "input_digest",
        if (x$workflow == "reconstruct") c("cash", "pnl", "positions")),
      file.path(a[[5L]], "planted"))
    write.csv(rows, a[[6L]], row.names = FALSE); return(invisible(NULL))
  }
  stopifnot(a[[1L]] == "run", a[[4L]] %in% c("reconstruct", "cold"), !file.exists(a[[6L]]))
  binding <- measure_binding(a[[3L]])
  m <- measure_input(a[[3L]]); m$build <- p28_commit()
  x <- p28_reconstruction(m, a[[4L]], a[[5L]])
  p28_reconstruction_check(x)
  p28_csv(data.frame(workflow = x$workflow, seconds = x$seconds,
    peak_wset = x$peak[[1L]], peak_pagefile = x$peak[[2L]], output_rows = x$output_rows,
    output_bytes = x$output_bytes, store_bytes = x$store_bytes), paste0(a[[6L]], ".csv"))
  x$input_files <- measure_binding(a[[3L]], expected = binding)
  measure_publish(x, a[[6L]])
}
if (sys.nframe() == 0L) measure_launch(function() p28_reconstruction_main(commandArgs(TRUE)), commandArgs(TRUE), "dev/audit/ws3_ws9/night/measure_private/reconstruction-peak.R", if (commandArgs(TRUE)[1] %in% c("schedule", "schedule-check")) 7L else 6L)
