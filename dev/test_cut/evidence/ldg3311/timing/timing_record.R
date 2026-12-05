# LDG-3311 timing record (maintainer request 2026-12-04): on a quiet machine, the
# whole suite with debug off (per-test elapsed times) and then with debug on.
# Each run is a fresh R process (the debug mode is read at load).
#   Rscript timing_record.R            # parent: runs both and writes the record
#   Rscript timing_record.R <0|1> <out.rds>   # child
a <- commandArgs(TRUE)
lib <- "C:/Users/maxth/ledgr-wt/cut30-shared/lib"
tests <- "C:/Users/maxth/ledgr-wt/cut30-rebuild/tests/testthat"
outdir <- "C:/Users/maxth/ledgr-wt/cut30-shared/timing"
if (length(a) == 2L) {
  Sys.setenv(LEDGR_INTERNAL_DEBUG = a[[1L]], NOT_CRAN = "true")
  .libPaths(c(lib, .libPaths()))
  suppressPackageStartupMessages(library(ledgr))
  t0 <- proc.time()[["elapsed"]]
  res <- testthat::test_dir(tests, package = "ledgr", load_package = "installed", reporter = "silent",
                            stop_on_failure = FALSE)
  total <- proc.time()[["elapsed"]] - t0
  df <- as.data.frame(res)
  saveRDS(list(total = total, df = df[, c("file", "test", "nb", "failed", "skipped", "error", "real")]), a[[2L]])
  quit(save = "no")
}
dir.create(outdir, showWarnings = FALSE)
rscript <- "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe"
self <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]))
runs <- list()
for (d in c("0", "1")) {
  out <- file.path(outdir, paste0("suite_d", d, ".rds"))
  stopifnot(identical(system2(rscript, c(shQuote(self), d, shQuote(out))), 0L))
  runs[[d]] <- readRDS(out)
}
d0 <- runs[["0"]]$df
d0$file <- basename(d0$file)
utils::write.csv(d0, file.path(outdir, "per_test_d0.csv"), row.names = FALSE)
total <- sum(d0$real)
top <- d0[order(-d0$real), ][1:20, ]
top$share_pct <- round(100 * top$real / total, 1)
top$suite_without_s <- round(total - top$real, 1)
utils::write.csv(top, file.path(outdir, "slowest20_d0.csv"), row.names = FALSE)
by_file <- aggregate(real ~ file, d0, sum)
by_file <- by_file[order(-by_file$real), ]
utils::write.csv(by_file, file.path(outdir, "per_file_d0.csv"), row.names = FALSE)
lines <- c(
  sprintf("debug 0: %d tests, %d expectations, %d failed, %d errors, %d skipped; wall %.1f s, sum of test times %.1f s",
          nrow(d0), sum(d0$nb), sum(d0$failed > 0), sum(d0$error), sum(d0$skipped), runs[["0"]]$total, total),
  sprintf("debug 1: %d tests; wall %.1f s", nrow(runs[["1"]]$df), runs[["1"]]$total),
  sprintf("slowest 20 tests: %.1f s, %.1f %% of the debug-0 test time", sum(top$real), 100 * sum(top$real) / total),
  sprintf("tests under 1 s: %d of %d; the median test takes %.2f s", sum(d0$real < 1), nrow(d0), stats::median(d0$real)))
writeLines(lines, file.path(outdir, "summary.txt"))
cat(lines, sep = "\n")
cat("\nslowest 20:\n")
print(top[, c("file", "test", "real", "share_pct", "suite_without_s")], row.names = FALSE)
