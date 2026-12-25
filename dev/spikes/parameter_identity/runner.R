# Rscript --vanilla runner.R <absolute-output-directory> [profile]
args <- commandArgs(TRUE)
stopifnot(length(args) >= 1L)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
out <- args[1L]
if (!dir.exists(out)) dir.create(out, recursive = TRUE)
out <- normalizePath(out)
scratch <- tempfile("identity-")
stopifnot(dir.create(scratch))
versions <- c("4.6.0", "4.6.1")
Sys.setenv(TZ = "UTC", LEDGR_INTERNAL_DEBUG = "1", OPENBLAS_NUM_THREADS = "1", OMP_NUM_THREADS = "1")
for (phase in c("send", "receive")) for (v in versions) {
  exe <- file.path(Sys.getenv("ProgramFiles"), "R", paste0("R-", v), "bin", "x64", "Rscript.exe")
  message(phase, " ", v)
  rc <- system2(exe, c("--vanilla", shQuote(file.path(here, "worker.R")), phase,
                      shQuote(scratch), versions, args[-1L]))
  if (rc != 0L) stop(phase, " ", v, " failed")
}
for (kind in c("exchange", "pairs", "environment")) {
  groups <- if (kind == "environment") c("send", "receive") else kind
  files <- unlist(lapply(groups, function(g) file.path(scratch, paste0(g, "-", versions, ".csv"))))
  rows <- lapply(files, readLines)
  stopifnot(all(vapply(rows, function(x) identical(x[1L], rows[[1L]][1L]), logical(1))))
  writeLines(c(rows[[1L]][1L], unlist(lapply(rows, function(x) x[-1L]))), file.path(out, paste0(kind, ".csv")))
}
