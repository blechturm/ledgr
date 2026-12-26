args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) %in% c(1L, 2L))
repo <- normalizePath(args[[1]], winslash = "/", mustWork = TRUE)
folder <- file.path(repo, "dev/spikes/documentation_roles/response")

scratch <- tempfile("r2-response-check-", tmpdir = "E:/ledgr-tmp/r2-docs/codex")
dir.create(scratch, recursive = TRUE)
Sys.setenv(TMPDIR = scratch, TMP = scratch, TEMP = scratch, LC_ALL = "C")
setwd(scratch)

rscript <- file.path(R.home("bin"), "Rscript.exe")
run <- function(mode) {
  log <- file.path(scratch, paste0(mode, ".log"))
  status <- system2(rscript,
    c("--vanilla", shQuote(c(file.path(folder, "probe.R"), mode, repo), type = "cmd")),
    stdout = log, stderr = log)
  lines <- trimws(readLines(log, warn = FALSE))
  if (status != 0L) stop(paste(lines, collapse = "\n"))
  measurements <- startsWith(lines, "closed_store_bytes ")
  if (any(measurements)) message(lines[measurements])
  data.frame(mode = mode, check = sub(" .*", "", lines[!measurements]),
             result = sub("^[^ ]+ ", "", lines[!measurements]))
}
actual <- do.call(rbind, lapply(c("archive", "novig", "readme", "handoff"), run))
evidence <- file.path(folder, "evidence.csv")
if (length(args) == 2L && identical(args[[2]], "record") && !file.exists(evidence)) {
  utils::write.csv(actual, evidence, row.names = FALSE)
} else {
  expected <- utils::read.csv(evidence, colClasses = "character")
  diff <- all.equal(expected, actual)
  if (!isTRUE(diff)) {
    print(merge(expected, actual, by = c("mode", "check"), all = TRUE,
                suffixes = c("_recorded", "_rerun")))
    stop(paste(diff, collapse = "\n"))
  }
  cat("Installed-package evidence matches.\n")
}
