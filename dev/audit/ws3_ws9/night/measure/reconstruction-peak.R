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
# Peak subtraction is deliberately absent: a lifetime high water mark cannot
# distinguish retained output from transient native or R workspace allocation.
source("dev/audit/ws3_ws9/night/measure/reads.R")
p28_reconstruction_check <- function(x) {
  p28_peak_check(x$peak)
  stopifnot(x$workflow %in% c("reconstruct", "cold"),
    identical(x$build, "5bec69a3e7e5846789bbb221d46d12dae865450d"), nzchar(x$input_digest),
    is.finite(x$seconds), x$seconds >= 0, all(is.finite(x$peak)), all(x$peak > 0),
    is.finite(x$output_bytes), x$output_bytes > 0, x$output_rows > 0)
  p28_equal(x$answer, x$expected, "reconstruction or cold durable answer")
  p28_equal(x$output_rows, x$expected_rows, "ordered output completeness")
  p28_equal(x$output_bytes, as.numeric(object.size(x$raw_answer)), "retained output bytes")
  if (x$workflow == "reconstruct") {
    raw <- x$raw_answer
    p28_equal(raw$cash, raw$equity_curve[c("ts_utc", "cash")], "complete reconstructed cash axis")
    p28_equal(raw$pnl, raw$equity_curve[c("ts_utc", "realized_pnl", "unrealized_pnl")], "complete reconstructed pnl axis")
    p28_equal(raw$positions, x$expected$positions, "terminal positions from public trace")
    # Different summation order: bound rounding by 64 eps times total fill notional.
    stopifnot(is.data.frame(x$pnl_reference), identical(names(x$pnl_reference), c("realized_pnl", "unrealized_pnl")),
      nrow(x$pnl_reference) == nrow(raw$pnl), all(is.finite(as.matrix(x$pnl_reference))),
      length(x$pnl_roundoff) == 1L, is.finite(x$pnl_roundoff), x$pnl_roundoff >= 0,
      length(raw$pnl$realized_pnl) == nrow(x$pnl_reference),
      all(abs(raw$pnl$realized_pnl - x$pnl_reference$realized_pnl) <= x$pnl_roundoff),
      all(abs(raw$pnl$unrealized_pnl - x$pnl_reference$unrealized_pnl) <= x$pnl_roundoff))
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
  if (file.exists(path) || !file.copy(m$db_path, path)) stop("A new copy is required")
  if (workflow == "reconstruct") {
    con <- ledgr_db_init(path)
    on.exit(if (!is.null(con)) DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
    observed <- p28_clock(function() ledgr_state_reconstruct(m$run_id, con))
    peak <- p28_peak() # in the live worker, before any oracle/result materialisation
    raw <- observed$value
    eq <- p28_expected(m, "equity")
    answer <- list(equity = p28_reconstructed_equity(raw$equity_curve), positions = raw$positions)
    expected <- list(equity = p28_reconstructed_equity(eq), positions = p28_terminal_positions(
      p28_expected(m, "diagnostics"), m$universe, tail(eq$ts_utc, 1L)))
    rows <- nrow(raw$equity_curve)
    expected_rows <- nrow(expected$equity)
    refs <- readRDS(m$answers)
    if (any(refs$tables$ledger$event_type != "FILL")) stop("Non-fill ledger needs a qualified independent P&L reference")
    pnl_reference <- p28_pnl_reference(refs$tables$fills, eq, refs$reference$info$config$opening)
    pnl_roundoff <- 64 * .Machine$double.eps * max(1, sum(abs(refs$tables$fills$qty * refs$tables$fills$price)))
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
    pnl_reference = if (workflow == "reconstruct") pnl_reference else NULL,
    pnl_roundoff = if (workflow == "reconstruct") pnl_roundoff else NULL,
    store_bytes = file.size(path), workspace = "OUTSTANDING: no public workspace/native phase observer")
}
p28_pnl_reference <- function(fills, equity, opening) {
  # Independent arithmetic over public fills and marked position values; no replay call.
  if (length(opening$positions) || any(fills$fee != 0)) stop("Independent P&L input requires flat opening and zero fees")
  n <- nrow(equity); out <- data.frame(realized_pnl = numeric(n), unrealized_pnl = numeric(n))
  if (!nrow(fills)) return(out)
  stopifnot(all(fills$side %in% c("BUY", "SELL")))
  realized <- cumsum(fills$realized_pnl)
  basis <- cumsum(ifelse(fills$side == "BUY", fills$qty * fills$price, -fills$qty * fills$price + fills$realized_pnl))
  i <- findInterval(as.double(equity$ts_utc), as.double(fills$ts_utc))
  out$realized_pnl <- c(0, realized)[i + 1L]
  out$unrealized_pnl <- equity$positions_value - c(0, basis)[i + 1L]
  out
}
p28_reconstruction_main <- function(a) {
  stopifnot(length(a) == 6L); p28_start(a[[2L]], a[[5L]])
  if (a[[1L]] == "check") {
    x <- readRDS(a[[3L]]); p28_reconstruction_check(x)
    rows <- p28_faults(x, p28_reconstruction_check,
      c("answer", "expected", "output_rows", "output_bytes", "peak", "seconds", "build", "input_digest",
        if (x$workflow == "reconstruct") c("cash", "pnl", "positions")),
      file.path(a[[5L]], "planted"))
    write.csv(rows, a[[6L]], row.names = FALSE); return(invisible(NULL))
  }
  stopifnot(a[[1L]] == "run", a[[4L]] %in% c("reconstruct", "cold"), !file.exists(a[[6L]]))
  x <- p28_reconstruction(readRDS(a[[3L]]), a[[4L]], a[[5L]])
  p28_reconstruction_check(x); saveRDS(x, a[[6L]])
  write.csv(data.frame(workflow = x$workflow, seconds = x$seconds,
    peak_wset = x$peak[[1L]], peak_pagefile = x$peak[[2L]], output_rows = x$output_rows,
    output_bytes = x$output_bytes, store_bytes = x$store_bytes), paste0(a[[6L]], ".csv"), row.names = FALSE)
}
if (sys.nframe() == 0L) p28_reconstruction_main(commandArgs(TRUE))
