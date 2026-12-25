# Rscript --vanilla runner.R <absolute-output-directory> [profile | gut]
args <- commandArgs(TRUE)
stopifnot(length(args) >= 1L)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
out <- args[1L]
if (!dir.exists(out)) dir.create(out, recursive = TRUE)
scratch <- tempfile("bytes-")
stopifnot(dir.create(scratch))
Sys.setenv(TZ = "UTC", LEDGR_INTERNAL_DEBUG = "1", OPENBLAS_NUM_THREADS = "1", OMP_NUM_THREADS = "1")
versions <- rep(c("4.6.1", "4.6.0"), 2L)
ids <- paste0("p", seq_along(versions))
for (i in seq_along(ids)) {
  exe <- file.path(Sys.getenv("ProgramFiles"), "R", paste0("R-", versions[i]), "bin", "x64", "Rscript.exe")
  message(ids[i], " R ", versions[i])
  rc <- system2(exe, c("--vanilla", shQuote(file.path(here, "worker.R")), shQuote(scratch),
                       ids[i], args[-1L]))
  if (rc != 0L) stop(ids[i], " failed")
}
collect <- function(name, suffix) {
  files <- paste0(rep(ids, each = length(suffix)), suffix, ".csv")
  rows <- lapply(file.path(scratch, files), readLines)
  stopifnot(all(vapply(rows, function(x) identical(x[1L], rows[[1L]][1L]), logical(1))))
  writeLines(c(rows[[1L]][1L], unlist(lapply(rows, function(x) x[-1L]))),
             file.path(out, paste0(name, ".csv")))
}
collect("environment", "-env")
collect("admission", "-admit")
collect("observed", c("json", "native"))
collect("pairs", c("json-pairs", "native-pairs"))
if ("profile" %in% args) source(file.path(here, "profile.R"))
