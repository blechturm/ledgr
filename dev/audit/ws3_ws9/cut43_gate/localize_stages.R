# The traced DBI time of the later reads by the stage of the explanation that
# sent it: median over the later reads of one traced reader per build.
#   Rscript localize_stages.R <out dir of localize_driver.R> <target csv>
a <- commandArgs(TRUE)
files <- list.files(a[[1L]], pattern = "_trace_.*_statements[.]csv$", full.names = TRUE)
key <- sub("_trace_.*$", "", basename(files))
files <- files[!duplicated(key, fromLast = TRUE)]            # the latest traced reader per build and kind
stages <- c(trace = "ledgr_backtest_diagnostics_filtered", provider = "ledgr_availability_provider",
  positions = "ledgr_availability_positions_timeline", headers = "ledgr_availability_headers",
  marks = "ledgr_availability_marks", terminal = "ledgr_backtest_terminal_evidence",
  validation = "ledgr_diagnostic_require_coverage", open = "ledgr_backtest_read_connection")
rows <- do.call(rbind, lapply(files, function(f) {
  p <- strsplit(basename(f), "_", fixed = TRUE)[[1L]]
  x <- utils::read.csv(f, stringsAsFactors = FALSE)
  x <- x[grepl("later$", x$phase), ]
  x$stage <- "other"
  for (s in rev(names(stages))) x$stage[grepl(stages[[s]], x$chain, fixed = TRUE)] <- s
  per <- stats::aggregate(seconds ~ phase + stage, data = x, FUN = sum)
  big <- stats::aggregate(seconds ~ phase + stage, data = x, FUN = max)
  calls <- stats::aggregate(seconds ~ phase + stage, data = x, FUN = length)
  out <- stats::aggregate(seconds ~ stage, data = per, FUN = stats::median)
  out$largest_statement_s <- stats::aggregate(seconds ~ stage, data = big, FUN = stats::median)$seconds
  out$calls <- stats::aggregate(seconds ~ stage, data = calls, FUN = stats::median)$seconds
  data.frame(build = p[[1L]], kind = p[[2L]], later_reads = length(unique(x$phase)), out, stringsAsFactors = FALSE)
}))
names(rows)[names(rows) == "seconds"] <- "dbi_s"
rows <- rows[order(rows$kind, rows$stage, rows$build), ]
rows$dbi_s <- round(rows$dbi_s, 4); rows$largest_statement_s <- round(rows$largest_statement_s, 4)
print(rows, row.names = FALSE)
utils::write.csv(rows, a[[2L]], row.names = FALSE)
