# Prototype compact print for ledgr_run_explanation (not package code).
# One line per decision; decision and attempt times labelled; reason first.
# Rscript --vanilla explain_print.R <store> <run_id> <instrument>
args <- commandArgs(TRUE)
suppressPackageStartupMessages(library(ledgr))
options(width = 80)
stamp <- function(x) {
  x <- as.POSIXct(x, tz = "UTC")
  ok <- !is.na(x)
  out <- rep("-", length(x))
  midnight <- ok & format(x, "%H:%M:%S") == "00:00:00"
  out[ok] <- format(x[ok], "%Y-%m-%d %H:%M")
  out[midnight] <- format(x[midnight], "%Y-%m-%d")
  out
}
proto_print <- function(x, n = 10L) {
  rows <- seq_len(min(n, nrow(x)))
  cat(sprintf("Decisions for %s · %d of %d shown · decision time -> attempt time\n",
              x$instrument_id[1], length(rows), nrow(x)))
  outcome <- ifelse(is.na(x$execution_reason) | x$execution_reason %in% c("", "no_target_change"),
                    x$execution_outcome, paste0(x$execution_outcome, ": ", x$execution_reason))
  lines <- sprintf("%-10s target %-6s %-28s %-10s now %s",
                   stamp(x$ts_utc), format(x$target_after_risk, digits = 4), outcome,
                   stamp(x$execution_ts_utc), format(x$resulting_position, digits = 4))
  cat(paste0("  ", lines[rows]), sep = "\n")
  if (nrow(x) > length(rows)) cat(sprintf("  ... %d more; filter by outcome or time, e.g. x[x$execution_outcome == \"no_fill\", ]\n", nrow(x) - length(rows)))
  cat("Columns: tibble::as_tibble(x) holds all 23, including intent, marks and features.\n")
  invisible(x)
}
s <- ledgr_snapshot_open(args[1])
bt <- ledgr_run_open(s, args[2])
why <- ledgr_run_explain(bt, args[3])
cat("==== actual print ====\n"); print(why)
cat("==== prototype print ====\n"); proto_print(why)
close(bt); ledgr_snapshot_close(s)
