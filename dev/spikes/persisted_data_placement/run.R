# C3 probe runner: every lifecycle observation probe_findings.md cites, one
# fresh R process each, serially, then the collation.
#
# Usage:
#   Rscript dev/spikes/persisted_data_placement/run.R <out dir> <ledgr library> [<ledgr library> ...]
#
# Each library is an installed ledgr build with a SOURCE_COMMIT.txt beside the
# package folder naming the commit it was installed from. The out dir is
# created if missing; existing observations of the same build and shape are
# overwritten. About four minutes for two builds; under 1 GB.
# semantics.R and append.R have no ledgr arm and are run on their own.

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) >= 2L)
here <- normalizePath(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])), winslash = "/")
out_dir <- a[[1L]]
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
libs <- normalizePath(a[-1L], winslash = "/")
rscript <- file.path(R.home("bin"), "Rscript")
log_dir <- file.path(tempdir(), "placement_logs")
dir.create(log_dir, showWarnings = FALSE)
launch <- function(script, args, tag) {
  log <- file.path(log_dir, paste0(tag, ".log"))
  status <- system2(rscript, c("--no-init-file", shQuote(file.path(here, script)), shQuote(args)), stdout = log, stderr = log)
  cat(sprintf("%-46s exit %s\n", tag, status))
  if (!identical(as.integer(status), 0L)) cat(utils::tail(readLines(log, warn = FALSE), 8L), sep = "\n")
  invisible(status)
}
for (shape in list(c("12", "90"), c("100", "756"))) for (lib in libs) for (mode in c("plain", "ledger")) {
  launch("probe.R", c(lib, out_dir, shape, mode), paste(basename(lib), mode, paste(shape, collapse = "x"), sep = "_"))
}
for (lib in libs) launch("tie.R", c(lib, out_dir), paste(basename(lib), "tie", sep = "_"))
launch("collate.R", out_dir, "collate")
