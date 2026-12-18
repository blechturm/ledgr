# Cut 44, decision (13): quantity_trace.R on the four arms of one root, and
# the demonstration that it can fail.
#
#   Rscript quantity_trace_arms.R <root> <new out dir>
#
# <root> holds baseline, import, fill and both as fixture_arms.R wrote them.
# Runs, each in a fresh process:
#   - every arm in its own mode (baseline and import book the fill price
#     rounded to eight decimals, fill and both book it as it is): must pass;
#   - the baseline arm read as unrounded and the both arm read as rounded:
#     must fail, which shows that the mode is something the check tests;
#   - planted faults in copies of the both arm (values, and rows that are
#     missing, added, mistimed or mislabelled): must each fail;
#   - the fields no price can move (which rows exist, their times,
#     instruments, sides, stages and actions) must be equal in the four arms.
# Writes <out dir>/trace_<arm>.csv, the copies with their faults, and
# summary.csv. Exits 1 when a run does not end as required.
a <- commandArgs(TRUE)
stopifnot(length(a) == 2L)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])))
root <- a[[1L]]
out <- a[[2L]]
stopifnot(!file.exists(out))
dir.create(out, recursive = TRUE)
rscript <- file.path(R.home("bin"), "Rscript")
trace <- function(dir, mode, csv = NULL) {
  log <- tempfile()
  status <- system2(rscript, c("--vanilla", shQuote(file.path(here, "quantity_trace.R")), shQuote(dir), mode,
    if (!is.null(csv)) shQuote(csv)), stdout = log, stderr = log)
  list(status = as.integer(status), last = utils::tail(readLines(log), 1L))
}
needed <- c("costed_run_bars.csv", "fold-accounting/costed-run-ledger-events.csv", "fold-accounting/costed-run-fills.csv",
  "fold-accounting/costed-run-equity-curve.csv", "risk/risk-decisions.csv")
plant <- function(name, file, edit) {
  dir <- file.path(out, paste0("plant_", name))
  for (f in needed) {
    dir.create(dirname(file.path(dir, f)), recursive = TRUE, showWarnings = FALSE)
    stopifnot(file.copy(file.path(root, "both", f), file.path(dir, f)))
  }
  path <- file.path(dir, file)
  x <- utils::read.csv(path, colClasses = "character", na.strings = character(), check.names = FALSE)
  x <- edit(x)
  utils::write.csv(x, path, row.names = FALSE, na = "NA")
  dir
}
g17 <- function(v) sprintf("%.17g", v)
runs <- list(
  list("arm baseline, fill price rounded", file.path(root, "baseline"), "8", 0L, "baseline"),
  list("arm import, fill price rounded", file.path(root, "import"), "8", 0L, "import"),
  list("arm fill, fill price as it is", file.path(root, "fill"), "none", 0L, "fill"),
  list("arm both, fill price as it is", file.path(root, "both"), "none", 0L, "both"),
  list("wrong mode: baseline read as unrounded", file.path(root, "baseline"), "none", 1L, NULL),
  list("wrong mode: both read as rounded", file.path(root, "both"), "8", 1L, NULL),
  list("planted: 1000 added to the last ledger quantity",
    plant("quantity", "fold-accounting/costed-run-ledger-events.csv", function(x) {
      x$qty[[nrow(x)]] <- g17(as.numeric(x$qty[[nrow(x)]]) + 1000)
      x
    }), "none", 1L, NULL),
  list("planted: one fee moved by one unit in the last place",
    plant("fee", "fold-accounting/costed-run-ledger-events.csv", function(x) {
      v <- as.numeric(x$fee[[10L]])
      x$fee[[10L]] <- g17(v + 2^(floor(log2(v)) - 52))
      x
    }), "none", 1L, NULL),
  list("planted: one post-risk target moved by one unit in the last place",
    plant("target", "risk/risk-decisions.csv", function(x) {
      i <- which(as.numeric(x$target_after_risk) > 1)[[5L]]
      v <- as.numeric(x$target_after_risk[[i]])
      x$target_after_risk[[i]] <- g17(v + 2^(floor(log2(v)) - 52))
      x
    }), "none", 1L, NULL),
  list("planted: one cash value moved by one unit in the last place",
    plant("cash", "fold-accounting/costed-run-equity-curve.csv", function(x) {
      v <- as.numeric(x$cash[[20L]])
      x$cash[[20L]] <- g17(v + 2^(floor(log2(v)) - 52))
      x
    }), "none", 1L, NULL),
  list("planted: one stored close moved by one unit in the last place",
    plant("close", "costed_run_bars.csv", function(x) {
      v <- as.numeric(x$close[[15L]])
      x$close[[15L]] <- g17(v + 2^(floor(log2(v)) - 52))
      x
    }), "none", 1L, NULL),
  list("planted: 1000 added to the last fill's realized P&L",
    plant("realized", "fold-accounting/costed-run-fills.csv", function(x) {
      x$realized_pnl[[nrow(x)]] <- g17(as.numeric(x$realized_pnl[[nrow(x)]]) + 1000)
      x
    }), "none", 1L, NULL),
  list("planted: one realized P&L moved by one unit in the last place",
    plant("realized_bit", "fold-accounting/costed-run-fills.csv", function(x) {
      i <- which(as.numeric(x$realized_pnl) != 0)[[3L]]
      v <- as.numeric(x$realized_pnl[[i]])
      x$realized_pnl[[i]] <- g17(v + sign(v) * 2^(floor(log2(abs(v))) - 52))
      x
    }), "none", 1L, NULL),
  list("planted: the last fill row removed",
    plant("fill_missing", "fold-accounting/costed-run-fills.csv", function(x) x[-nrow(x), ]), "none", 1L, NULL),
  list("planted: a second last fill row with the same event and quantity 1000",
    plant("fill_extra", "fold-accounting/costed-run-fills.csv", function(x) {
      extra <- x[nrow(x), ]
      extra$qty <- "1000"
      rbind(x, extra)
    }), "none", 1L, NULL),
  list("planted: the last fill's time moved to 2040",
    plant("fill_time", "fold-accounting/costed-run-fills.csv", function(x) {
      x$ts_utc[[nrow(x)]] <- "2040-01-01T00:00:00Z"
      x
    }), "none", 1L, NULL),
  list("planted: the last fill's action turned to OPEN",
    plant("fill_action", "fold-accounting/costed-run-fills.csv", function(x) {
      x$action[[nrow(x)]] <- if (identical(x$action[[nrow(x)]], "OPEN")) "CLOSE" else "OPEN"
      x
    }), "none", 1L, NULL),
  list("planted: a second last decision with post-risk target 1000",
    plant("decision_extra", "risk/risk-decisions.csv", function(x) {
      extra <- x[nrow(x), ]
      extra$target_after_risk <- "1000"
      rbind(x, extra)
    }), "none", 1L, NULL),
  list("planted: the last ledger event's type turned to CASHFLOW",
    plant("event_type", "fold-accounting/costed-run-ledger-events.csv", function(x) {
      x$event_type[[nrow(x)]] <- "CASHFLOW"
      x
    }), "none", 1L, NULL),
  list("planted: the last decision's stage turned to sizing",
    plant("stage", "risk/risk-decisions.csv", function(x) {
      x$stage[[nrow(x)]] <- "sizing"
      x
    }), "none", 1L, NULL),
  list("planted: one equity row removed",
    plant("equity_row", "fold-accounting/costed-run-equity-curve.csv", function(x) x[-12L, ]), "none", 1L, NULL),
  list("planted: one decision's diagnostic sequence repeated",
    plant("sequence", "risk/risk-decisions.csv", function(x) {
      x$diagnostic_seq[[40L]] <- x$diagnostic_seq[[39L]]
      x
    }), "none", 1L, NULL))
rows <- lapply(runs, function(r) {
  res <- trace(r[[2L]], r[[3L]], if (!is.null(r[[5L]])) file.path(out, paste0("trace_", r[[5L]], ".csv")))
  data.frame(run = r[[1L]], required = if (r[[4L]] == 0L) "pass" else "fail",
    got = if (res$status == 0L) "pass" else "fail", as_required = res$status == r[[4L]], last_line = res$last,
    stringsAsFactors = FALSE)
})
# The fields that no price can move are equal in the four arms: which
# decisions, events and legs exist, when, for which instrument and side.
stable <- list(
  list("fold-accounting/costed-run-equity-curve.csv", "ts_utc"),
  list("risk/risk-decisions.csv", c("diagnostic_seq", "ts_utc", "instrument_id", "stage")),
  list("fold-accounting/costed-run-ledger-events.csv", c("event_seq", "ts_utc", "event_type", "instrument_id", "side")),
  list("fold-accounting/costed-run-fills.csv", c("event_seq", "ts_utc", "instrument_id", "side", "action")))
keys <- function(arm, spec) {
  x <- utils::read.csv(file.path(root, arm, spec[[1L]]), colClasses = "character", na.strings = character(), check.names = FALSE)
  x[, spec[[2L]], drop = FALSE]
}
stable_equal <- all(vapply(stable, function(spec) {
  base <- keys("baseline", spec)
  all(vapply(c("import", "fill", "both"), function(arm) identical(keys(arm, spec), base), logical(1)))
}, logical(1)))
rows[[length(rows) + 1L]] <- data.frame(run = "rows, times, instruments, sides, stages and actions equal in the four arms",
  required = "pass", got = if (stable_equal) "pass" else "fail", as_required = stable_equal, last_line = "",
  stringsAsFactors = FALSE)
summary <- do.call(rbind, rows)
utils::write.csv(summary, file.path(out, "summary.csv"), row.names = FALSE)
print(summary[, c("run", "required", "got", "last_line")], row.names = FALSE, right = FALSE)
ok <- all(summary$as_required)
cat("QUANTITY TRACE ARMS", if (ok) "OK" else "FAILED", "\n")
quit(status = if (ok) 0L else 1L)
