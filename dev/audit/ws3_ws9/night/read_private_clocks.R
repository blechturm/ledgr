# Screened read of the per-run clock files of the private reads row.
# Rscript read_private_clocks.R <report>/reads_private
# Prints a file only if its columns are exactly one of the expected sets
# (timings, process peaks, a row count, byte sizes; clock names and seconds).
# Any other file is counted, never printed. Nothing else in the tree is opened.
dir <- commandArgs(TRUE)[[1L]]
expected <- list(
  c("surface", "cold", "repeated", "peak_wset", "peak_pagefile", "rows", "output_bytes", "store_bytes"),
  c("clock", "seconds"))
files <- list.files(dir, pattern = "[.]rds([.]control-clocks)?[.]csv$", recursive = TRUE, full.names = TRUE)
skipped <- 0L
for (f in files) {
  x <- tryCatch(utils::read.csv(f, stringsAsFactors = FALSE), error = function(e) NULL, warning = function(w) NULL)
  ok <- !is.null(x) && any(vapply(expected, function(k) identical(names(x), k), TRUE)) &&
    all(vapply(x[setdiff(names(x), c("surface", "clock"))], is.numeric, TRUE))
  if (!ok) { skipped <- skipped + 1L; next }
  print(cbind(run = sub("[.]rds.*$", "", basename(f)), x), row.names = FALSE)
}
cat("clock files printed:", length(files) - skipped, "; not printed (unexpected columns or unreadable):", skipped, "\n")
