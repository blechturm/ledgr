# Overview and focused reads: current behaviour, read boundaries and a
# development-only prototype of the accepted summary value (D1, synthesis 3.1).
# Rscript --vanilla overview.R <probe-dir> <empty-output-dir>
# Historical (Cut 58): records the reading summary and calls the focused
# readers Cut 58 retired; run it on a build at or before d22beb29.
args <- commandArgs(TRUE)
source(file.path(args[1], "common.R"))
out <- normalizePath(args[2], mustWork = TRUE)
install_counters()
ns <- asNamespace("ledgr")
`%||%` <- function(a, b) if (is.null(a)) b else a

db <- file.path(out, "author.duckdb")
three <- three_bar_runs(db)
stop_fx <- incomplete_run(file.path(out, "stopped.duckdb"))
quick <- quickstart_run(file.path(out, "quick.duckdb"))
ledgr_snapshot_close(three$snapshot); ledgr_snapshot_close(stop_fx$snapshot)
ledgr_snapshot_close(quick$snapshot)

# ---- Prototype (not package code) -------------------------------------------
focused_producer <- function(bt, what) switch(what,
  completion = ledgr_run_completion(bt),
  valuation = ledgr_valuation_summary(bt),
  actions = ledgr_corporate_action_summary(bt),
  sizing = ns$ledgr_run_sizing_summary(bt))
proto_summary <- function(bt, what = "overview") {
  if (!identical(what, "overview")) return(focused_producer(bt, what))
  release_validation <- ns$ledgr_backtest_diagnostic_validation_scope(bt)
  on.exit(release_validation(), add = TRUE)
  release <- ns$ledgr_backtest_hold(bt)
  on.exit(release(), add = TRUE)
  m <- ledgr_compute_metrics(bt)
  structure(list(
    run_id = bt$run_id,
    metrics = m,
    withheld = attr(m, "withheld", exact = TRUE) %||% character(0),
    withheld_reason = attr(m, "withheld_reason", exact = TRUE) %||% NA_character_,
    completion = focused_producer(bt, "completion"),
    valuation = focused_producer(bt, "valuation"),
    actions = focused_producer(bt, "actions"),
    sizing = focused_producer(bt, "sizing")
  ), class = c("proto_backtest_summary", "list"))
}
# Print from the value only. Layout is a proposal, see the gallery.
print.proto_backtest_summary <- function(x, ...) {
  c0 <- x$completion
  m <- x$metrics
  pct <- function(v) if (is.na(v)) "n/a" else sprintf("%.2f%%", 100 * v)
  status <- if (isTRUE(c0$completion_evidence_available)) c0$completion_status else "no completion evidence"
  window <- sprintf("%s to %s", format(c0$achieved_start_utc, "%Y-%m-%d"), format(c0$achieved_end_utc, "%Y-%m-%d"))
  partial <- isFALSE(c0$complete_performance)
  cat("ledgr backtest summary · ", x$run_id, "\n", sep = "")
  cat(sprintf("%s · %s%s\n", status, window,
      if (partial) sprintf(" of %s requested · stop: %s", format(c0$requested_end_utc, "%Y-%m-%d"), c0$stop_reason) else ""))
  cat(sprintf("Return %s%s · max drawdown %s · %d closed trades\n", pct(m$total_return),
      if (partial) " (achieved prefix)" else "", pct(m$max_drawdown), as.integer(m$n_trades)))
  if (length(x$withheld)) cat("Withheld: ", paste(x$withheld, collapse = ", "), " (", x$withheld_reason, ")\n", sep = "")
  n <- c0$insufficient_cash_count
  cat("Cash refusals: ", if (is.na(n)) "unavailable" else n, "\n", sep = "")
  invisible(x)
}

# ---- Current behaviour of summary(bt) ---------------------------------------
behaviour <- list()
s <- ledgr_snapshot_open(db)
bt <- ledgr_run_open(s, "refused")
lines_assign <- capture.output(v <- withVisible(summary(bt)))
behaviour$assign_prints_lines <- length(lines_assign)
behaviour$visible <- v$visible
behaviour$returns_handle <- identical(v$value, bt)
f <- function(x) { summary(x); invisible(NULL) }
behaviour$inside_function_prints_lines <- length(capture.output(f(bt)))
loop_lines <- capture.output(for (i in 1:2) summary(bt))
behaviour$loop_prints_lines <- length(loop_lines)
behaviour$unused_arg <- tryCatch({ capture.output(summary(bt, wat = "x")); "accepted silently" },
                                 error = function(e) class(e)[1])
behaviour$what_arg_today <- tryCatch({ capture.output(summary(bt, what = "completion")); "accepted silently" },
                                     error = function(e) class(e)[1])
behaviour$bad_metrics <- tryCatch({ capture.output(summary(bt, "bogus")); "accepted" },
                                  error = function(e) class(e)[1])
behaviour$completion_class <- class(ledgr_run_completion(bt))[1]
behaviour$valuation_class <- class(ledgr_valuation_summary(bt))[1]
behaviour$actions_class <- class(ledgr_corporate_action_summary(bt))[1]
behaviour$sizing_class <- paste(class(ns$ledgr_run_sizing_summary(bt)), collapse = "/")
behaviour$metrics_attrs <- paste(setdiff(names(attributes(ledgr_compute_metrics(bt))), "names"), collapse = "/")
m <- ledgr_compute_metrics(bt)
behaviour$metrics_subset_keeps_attrs <- !is.null(attributes(m[1])$withheld) || !is.null(attributes(m[1])$metric_context)
close(bt); ledgr_snapshot_close(s)
writeLines(sprintf("%s: %s", names(behaviour), vapply(behaviour, function(x) paste(x, collapse = " "), "")),
           file.path(out, "behaviour.txt"))

# ---- Read boundaries and cost, live and reopened ---------------------------
fixtures <- list(
  list(name = "refused", path = db, run = "refused"),
  list(name = "flat", path = db, run = "flat"),
  list(name = "incomplete", path = file.path(out, "stopped.duckdb"), run = "interrupted"),
  list(name = "quickstart", path = file.path(out, "quick.duckdb"), run = "quickstart"))
rows <- list()
parity <- list()
for (fx in fixtures) {
  s <- ledgr_snapshot_open(fx$path)
  bt <- ledgr_run_open(s, fx$run)
  # Warm once so the first-open proof is recorded separately.
  rows[[length(rows) + 1]] <- measure("first print(bt)", print(bt), fixture = fx$name)
  rows[[length(rows) + 1]] <- measure("print(bt) again", print(bt), fixture = fx$name)
  rows[[length(rows) + 1]] <- measure("summary(bt) today", summary(bt), fixture = fx$name)
  rows[[length(rows) + 1]] <- measure("ledgr_compute_metrics(bt)", ledgr_compute_metrics(bt), fixture = fx$name)
  for (k in c("completion", "valuation", "actions", "sizing"))
    rows[[length(rows) + 1]] <- measure(sprintf("focused %s", k), focused_producer(bt, k), fixture = fx$name)
  rows[[length(rows) + 1]] <- measure("prototype overview", proto_summary(bt), fixture = fx$name)
  sv <- proto_summary(bt)
  for (k in c("completion", "valuation", "actions", "sizing"))
    parity[[length(parity) + 1]] <- data.frame(fixture = fx$name, component = k,
      identical = identical(sv[[k]], focused_producer(bt, k)))
  rows[[length(rows) + 1]] <- measure("reprint saved value", print(sv), fixture = fx$name)
  saveRDS(sv, file.path(out, paste0(fx$name, "-summary.rds")))
  for (w in c("diagnostics", "reconciliation", "fills", "equity", "trades", "ledger"))
    rows[[length(rows) + 1]] <- measure(sprintf('ledgr_results(bt, "%s")', w), ledgr_results(bt, w), fixture = fx$name)
  close(bt); ledgr_snapshot_close(s)
}
# Reopened in a new snapshot handle: first focused read cold.
s <- ledgr_snapshot_open(file.path(out, "quick.duckdb"))
bt <- ledgr_run_open(s, "quickstart")
rows[[length(rows) + 1]] <- measure("cold focused completion", focused_producer(bt, "completion"), fixture = "quickstart reopened")
rows[[length(rows) + 1]] <- measure("cold focused valuation", focused_producer(bt, "valuation"), fixture = "quickstart reopened")
rows[[length(rows) + 1]] <- measure("cold prototype overview", proto_summary(bt), fixture = "quickstart reopened")
close(bt); ledgr_snapshot_close(s)
measures <- do.call(rbind, rows)
write.csv(measures, file.path(out, "overview_reads.csv"), row.names = FALSE)
write.csv(do.call(rbind, parity), file.path(out, "overview_parity.csv"), row.names = FALSE)

# ---- Offline reprint: store renamed away -------------------------------------
moved <- file.path(out, "quick-moved.duckdb")
stopifnot(file.rename(file.path(out, "quick.duckdb"), moved))
sv <- readRDS(file.path(out, "quickstart-summary.rds"))
offline <- measure("reprint with store absent", print(sv), fixture = "quickstart offline")
write.csv(offline, file.path(out, "overview_offline.csv"), row.names = FALSE)

# ---- Displays at 80 and 120 columns ------------------------------------------
stopifnot(file.rename(moved, file.path(out, "quick.duckdb")))
disp <- character()
for (fx in fixtures) {
  s <- ledgr_snapshot_open(fx$path)
  bt <- ledgr_run_open(s, fx$run)
  for (w in c(80, 120)) {
    options(width = w)
    disp <- c(disp, sprintf("==== %s · width %d · summary(bt) today ====", fx$name, w), capture.output(summary(bt)),
              sprintf("==== %s · width %d · prototype print(summary(bt)) ====", fx$name, w), capture.output(print(proto_summary(bt))))
  }
  close(bt); ledgr_snapshot_close(s)
}
writeLines(disp, file.path(out, "overview_displays.txt"))
cat("done\n")
