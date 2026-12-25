# Rscript --vanilla runner.R <absolute-output-directory> [gut]
args <- commandArgs(TRUE)
stopifnot(length(args) >= 1L)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
out <- args[1L]
if (!dir.exists(out)) dir.create(out, recursive = TRUE)
scratch <- tempfile("reuse-")
stopifnot(dir.create(scratch))
Sys.setenv(TZ = "UTC", LEDGR_INTERNAL_DEBUG = "1", OPENBLAS_NUM_THREADS = "1", OMP_NUM_THREADS = "1")
versions <- c("4.6.0", "4.6.1")
for (phase in c("send", "receive")) for (v in versions) {
  path <- file.path(scratch, v)
  message(phase, " ", v)
  exe <- file.path(Sys.getenv("ProgramFiles"), "R", paste0("R-", v), "bin", "x64", "Rscript.exe")
  rc <- system2(exe, c("--vanilla", shQuote(file.path(here, "worker.R")), phase,
                      shQuote(if (phase == "send") path else scratch), shQuote(path), versions, args[-1L]))
  if (rc != 0L) stop(phase, " ", v, " failed")
  if (phase == "send") stopifnot(file.copy(path, paste0(path, ".copy")))
}
for (kind in c("environment", "pairs", "exchange")) {
  rows <- lapply(file.path(scratch, paste0(versions, "-", kind, ".csv")), readLines)
  stopifnot(identical(rows[[1]][1], rows[[2]][1]))
  writeLines(c(rows[[1]], rows[[2]][-1]), file.path(out, paste0(kind, ".csv")))
}
