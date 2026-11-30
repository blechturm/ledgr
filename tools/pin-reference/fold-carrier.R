# Pin reference values for test-fold-carrier.R (fixtures/fold-carrier/),
# sourced by tools/extract-pin-reference.R, which provides the verified
# readers, fmt() and write().

# R values as exact text: doubles at 17 significant digits, so every input
# round-trips through str2lang().
exact <- function(x) {
  paste(deparse(x, width.cutoff = 500L, control = c("keepNA", "keepInteger", "niceNames", "showAttributes", "digits17")),
        collapse = "")
}
vec <- function(x) if (length(x)) paste(if (is.double(x)) fmt(x) else as.character(x), collapse = ";") else ""
book_fields <- c("offset", "capacity", "head", "tail", "lot_qty", "lot_price", "net_by_inst", "cost_basis_by_inst",
                 "total_cost_basis", "realized_pnl", "realized_comp")
applied_fields <- c("position_before", "position_after", "close_qty", "open_qty", "realized_close", "realized_delta",
                    "event_realized", "event_cost_basis")
# One outcome row: the refusal's first class and message, or the named fields as text.
outcome_row <- function(o, part, fields) {
  refused <- !is.null(o$class)
  out <- data.frame(refusal_class = if (refused) o$class[[1L]] else NA_character_,
                    refusal_message = if (refused) o$message else NA_character_, stringsAsFactors = FALSE)
  for (k in fields) out[[k]] <- if (refused) NA_character_ else vec(part(o)[[k]])
  out
}
fifo <- pin_fifo()

# 1. Opening import: the opening cases of dev/lean_core/parity/fifo_caller_streams.R
# (ledgr_lot_book_from_opening), all but the three 60-instrument random axes.
cases <- setdiff(names(fifo$opening), c("lots_large_axis_1", "lots_large_axis_2", "lots_large_axis_3"))
write(do.call(rbind, lapply(cases, function(id) {
  rec <- fifo$opening[[id]]
  cbind(data.frame(case = id, args = exact(rec$args), stringsAsFactors = FALSE),
        outcome_row(rec$outcome, identity, book_fields))
})), "opening-import.csv")

# 2. The single-fill cases of fifo_simple_cases.R: a recorded book and one
# fill (ledgr_lot_fill), the resulting book and applied row, or the refusal.
write(do.call(rbind, lapply(names(fifo$simple), function(id) {
  rec <- fifo$simple[[id]]
  cbind(data.frame(case = id, book = exact(rec$book), pos = vec(rec$pos), side = vec(rec$side),
                   qty = vec(rec$qty), price = vec(rec$price), fee = vec(rec$fee), stringsAsFactors = FALSE),
        outcome_row(rec$outcome, function(o) o$book, book_fields),
        outcome_row(rec$outcome, function(o) o$applied, applied_fields)[applied_fields])
})), "single-fill.csv")

# 3. Kernel streams of fifo_streams.R with their recorded starting books:
# every step's resolved arguments and applied rows (or the refusal) and the
# book's totals and nets after it.
streams <- c("kahan_carried_compensation", "repeated_instruments", "dust_snaps", "long_opening_negative_basis",
             "short_opening_zero_basis", "refuse_through", "refuse_overflow", "refuse_two_violations_one_row",
             "refuse_earliest_row", "refuse_dispositions", "refuse_nonfinite_rows")
cols <- c("operation", "pos", "side", "qty", "price", "fee", "realized_model_pnl", "new_run")
rows <- list(); steps <- list()
for (s in streams) {
  st_all <- fifo$streams[[s]]$steps
  for (i in seq_along(st_all)) {
    st <- st_all[[i]]
    n <- length(st$args$pos)
    a <- lapply(stats::setNames(cols, cols), function(k) {
      v <- st$args[[k]]
      if (is.null(v)) return(rep(NA_character_, n))
      if (is.logical(v)) return(rep_len(ifelse(v, "TRUE", "FALSE"), n))
      if (is.integer(v)) return(rep_len(as.character(v), n))
      rep_len(fmt(v), n)
    })
    refused <- !is.null(st$outcome$class)
    ap <- lapply(stats::setNames(applied_fields, applied_fields), function(k) {
      if (refused) rep(NA_character_, n) else fmt(st$outcome$applied[[k]])
    })
    rows[[length(rows) + 1L]] <- data.frame(stream = s, step = i, row = seq_len(n), op = st$op, a, ap,
                                            stringsAsFactors = FALSE)
    b <- st$outcome$book
    steps[[length(steps) + 1L]] <- data.frame(stream = s, start = if (i == 1L) exact(fifo$streams[[s]]$book) else NA_character_,
      step = i, op = st$op,
      net_by_inst = if (refused) NA_character_ else vec(b$net_by_inst),
      total_cost_basis = if (refused) NA_character_ else fmt(b$total_cost_basis),
      realized_pnl = if (refused) NA_character_ else fmt(b$realized_pnl),
      realized_comp = if (refused) NA_character_ else fmt(b$realized_comp),
      refusal_class = if (refused) st$outcome$class[[1L]] else NA_character_,
      refusal_message = if (refused) st$outcome$message else NA_character_, stringsAsFactors = FALSE)
  }
}
write(do.call(rbind, rows), "kernel-stream-rows.csv")
write(do.call(rbind, steps), "kernel-stream-steps.csv")

# 4. The affordability scan: the ten W4 cases of dev/lean_core/parity/cut18_witness.R
# (ledgr_plan_affordability with the run's ID permutation), inputs as that
# script defines them, outputs as recorded.
ax <- c("ZETA", "alpha", "Beta", "B10", "B9", "café", "CAFE", "a")
w4 <- list(
  mixed_generators = list(ax, c(1L, 3L, 5L, 6L), c(500, -300, 200, -900), c(FALSE, FALSE, FALSE, FALSE), c(TRUE, FALSE, TRUE, FALSE), 400),
  insufficient_cash = list(ax, c(2L, 4L, 7L), c(-300, -200, -150), c(FALSE, FALSE, FALSE), c(FALSE, FALSE, FALSE), 400),
  blocked_generator = list(ax, c(8L, 2L, 6L), c(300, -500, -100), c(TRUE, FALSE, FALSE), c(TRUE, FALSE, FALSE), 200),
  all_generators = list(ax, c(6L, 1L, 4L), c(10, 20, 30), c(FALSE, FALSE, FALSE), c(TRUE, TRUE, TRUE), 0),
  no_generators = list(ax, 8:1, c(-10, -20, -30, -40, -50, -60, -70, -80), rep(FALSE, 8), rep(FALSE, 8), 250),
  tolerance_edge = list(ax, c(3L, 5L), c(-100, -1e-9), c(FALSE, FALSE), c(FALSE, FALSE), 100),
  one_candidate = list(ax, 7L, -50, FALSE, FALSE, 10),
  no_candidate = list(ax, integer(), numeric(), logical(), logical(), 10),
  missing_generator_flag = list(ax, c(1L, 2L, 3L), c(10, NA, -5), c(FALSE, FALSE, FALSE), c(TRUE, NA, FALSE), 100),
  large_axis_few_candidates = list(sprintf("I%04d", 1200:1), c(17L, 900L, 3L), c(-5, 7, -2), c(FALSE, FALSE, FALSE),
                                   c(FALSE, TRUE, FALSE), 6))
write(do.call(rbind, lapply(names(w4), function(id) {
  v <- pin_cut18_case(paste0("W4|", id))$value
  a <- stats::setNames(w4[[id]], c("axis", "cand_pos", "cash_delta", "blocked", "generator", "cash"))
  data.frame(case = id, args = exact(a), accepted = vec(v$accepted), insufficient = vec(v$insufficient),
             final_cash = fmt(v$final_cash), stringsAsFactors = FALSE)
})), "affordability.csv")

# 5. Recorded runs (gate workloads, path `run`; dev/lean_core/parity/loop_workloads*.R).
ledger_cols <- c("event_seq", "ts_utc", "event_type", "instrument_id", "side", "qty", "price", "fee", "cash_delta",
                 "position_delta", "source", "source_fact_id", "entitled_quantity", "gross_cash_per_parent_unit")
# tight_cash (loop_workloads.R): the run the bound-one block repeats.
write(pin_gate_table("tight_cash", "run", "ledger_events", ledger_cols[1:10]), "tight-cash-ledger-events.csv")
write(pin_gate_table("tight_cash", "run", "equity_curve", c("ts_utc", "cash", "positions_value", "equity")),
      "tight-cash-equity-curve.csv")
write(pin_gate_table("tight_cash", "run", "run_diagnostics",
                     c("diagnostic_seq", "ts_utc", "instrument_id", "stage", "outcome", "reason_code", "target", "quantity",
                       "price", "event_seq", "detail_json")), "tight-cash-diagnostics.csv")
write(pin_gate_table("tight_cash", "run", "run_diagnostic_implicit",
                     c("decision_seq", "execution_seq", "decision_order", "ts_utc", "instrument_id", "target",
                       "position_before", "decision_price", "fill_quantity", "fill_price", "event_seq", "position_after")),
      "tight-cash-implicit.csv")
# s4_dividend_mixed (loop_workloads_slice4.R): eight dividends on one pulse beside fills.
write(pin_gate_table("s4_dividend_mixed", "run", "ledger_events", ledger_cols), "dividend-mixed-ledger-events.csv")
# The two P1 stops: s3_stop_refuse (loop_workloads_slice3.R) and s4_terminal_refuse.
for (w in c("s3_stop_refuse", "s4_terminal_refuse")) {
  f <- sub("^s[34]_", "", gsub("_", "-", w))
  write(pin_gate_table(w, "run", "run_telemetry", c("status", "pulse_count", "decision_pulse_count")),
        paste0(f, "-telemetry.csv"))
  write(pin_gate_table(w, "run", "run_completion",
                       c("achieved_start_utc", "achieved_end_utc", "stop_reason", "affected_exposure",
                         "affected_exposure_ts_utc", "last_fully_valued_ts_utc", "last_executed_ts_utc")),
        paste0(f, "-completion.csv"))
  write(pin_gate_table(w, "run", "equity_curve", c("ts_utc", "cash", "positions_value", "equity")),
        paste0(f, "-equity-curve.csv"))
}
# Refused runs: the recorded condition and the rows the store kept.
write(do.call(rbind, lapply(c("s4_cash_overflow", "ovf_hold_1.9", "ovf_sell_1.9", "ovf_sell_10"), function(w) {
  cbind(workload = w, pin_gate_table(w, "run", "runs", "status"),
        pin_gate_table(w, "run", "run_conditions", c("kind", "class", "message")),
        kept_events = as.character(nrow(pin_gate_table(w, "run", "ledger_events"))))
})), "refused-runs.csv")
# witness_prefix_reads (loop_workloads.R, lw_prefix_reads on sell_buy_same_pulse):
# the committed event count at each strategy call and each reconciliation.
write(pin_gate_table("witness_prefix_reads", "run", "prefix_reads", c("ts_utc", "events")), "prefix-reads.csv")
# The pin's recorded refusals (dev/test_cut/pin_refusals/fold-carrier.R, recorded by
# dev/test_cut/pin_refusals/capture.R): class chain and message per case.
write(pin_refusals("fold-carrier"), "refusals.csv")
