# Cut 29, LDG-3294 (before) and LDG-3299 (after): local elapsed times of the
# ordinary fast lane and of the complete suite on an installed build, with
# the same method both times (decision 10). Launch from a neutral working
# directory through pcore.ps1 under the High performance plan.
#   --what=fast  the control plane's fast profile (ledgr_test_run_profile on
#                the installed package): <out>/fast_census.csv (per block
#                seconds and assertions) and <out>/fast_summary.csv
#   --what=full  every block of tests/testthat (testthat::test_dir on the
#                installed package): <out>/full_blocks.csv and <out>/full_summary.csv
#   LEDGR_INTERNAL_DEBUG=0 Rscript local_times.R --lib=<installed build> --repo=<worktree> --what=fast|full --out=<dir>
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
.libPaths(c(arg("lib"), .libPaths()))
repo <- arg("repo"); what <- arg("what"); out <- arg("out"); dir.create(out, recursive = TRUE, showWarnings = FALSE)
suppressPackageStartupMessages(library(testthat))
cond <- function(cmd, a) tryCatch(paste(trimws(suppressWarnings(system2(cmd, a, stdout = TRUE, stderr = FALSE))), collapse = " "), error = function(e) NA_character_)
host <- data.frame(power_plan = sub("^.*\\((.*)\\)\\s*$", "\\1", cond("powercfg", "/getactivescheme")),
  process_affinity = cond("powershell", c("-NoProfile", "-Command", shQuote(sprintf("'0x{0:X}' -f [int64](Get-Process -Id %d).ProcessorAffinity", Sys.getpid())))),
  r_version = as.character(getRversion()), ledgr_lib = arg("lib"), debug = Sys.getenv("LEDGR_INTERNAL_DEBUG"))
if (identical(what, "fast")) {
  source(file.path(repo, "tests", "test-control-plane.R"))
  invisible(gc(full = TRUE))
  run <- ledgr_test_run_profile(root = repo, profile = "fast", load_package = "installed",
                                census_path = file.path(out, "fast_census.csv"), stop_on_failure = FALSE)
  s <- cbind(what = "fast", elapsed_seconds = run$elapsed_seconds, blocks = nrow(run$actual),
             failed = sum(run$actual$status %in% c("failed", "error", "warning")), host)
} else {
  t0 <- proc.time()[[3L]]
  res <- testthat::test_dir(file.path(repo, "tests", "testthat"), package = "ledgr", load_package = "installed",
                            reporter = "silent", stop_on_failure = FALSE)
  el <- proc.time()[[3L]] - t0
  df <- as.data.frame(res)[, c("file", "test", "nb", "failed", "skipped", "error", "real")]
  utils::write.csv(df, file.path(out, "full_blocks.csv"), row.names = FALSE)
  s <- cbind(what = "full", elapsed_seconds = el, blocks = nrow(df), failed = sum(df$failed > 0 | df$error), host)
}
utils::write.csv(s, file.path(out, paste0(what, "_summary.csv")), row.names = FALSE)
print(s, row.names = FALSE)
