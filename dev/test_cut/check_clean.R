# Cut 29: the gate between the clean phase and the fault phase of a run. Exits nonzero unless every
# clean run of jobs_clean.txt ran "ok" at its condition (installed bound recorded) with no failing
# block. Run drivers call it after the clean jobs and before any fault job.
# A clean failure passes only when clean_exclusions.csv lists the block for that condition (debug
# "*" for either mode; the bound always named, and never the default 65536) with its reason: such
# a block cannot pass at that condition, so it is
# out of that condition's qualified selection and summary.R classes its fault-run failures
# unrelated.
#   Rscript check_clean.R --runs=<runs dir>
argv <- commandArgs(TRUE)
runs <- sub("^--runs=", "", grep("^--runs=", argv, value = TRUE)[[1L]])
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, na.strings = character())
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
excl <- rd(file.path(here, "clean_exclusions.csv"))
if (any(excl$bound %in% c("*", "65536"))) stop("clean_exclusions.csv may not excuse a default-bound failure", call. = FALSE)
excused <- function(r, d, b) vapply(seq_len(nrow(r)), function(i) any(excl$file == r$file[[i]] & excl$title == r$title[[i]] &
  excl$debug %in% c("*", d) & excl$bound == b), logical(1L))
outs <- regmatches(readLines(file.path(runs, "jobs_clean.txt")), regexpr("--out=[^ ]+", readLines(file.path(runs, "jobs_clean.txt"))))
bad <- character()
for (o in sub("^--out=", "", outs)) {
  mf <- sub("[.]csv$", "_meta.csv", o)
  if (!file.exists(mf) || !file.exists(o)) { bad <- c(bad, paste(basename(o), "missing")); next }
  m <- rd(mf); r <- rd(o)
  if (m$status != "ok") bad <- c(bad, paste(basename(o), m$status))
  # The bound lives in loop_publish, a closure of the envelope: installing it rebinds the envelope.
  if (m$bound != 65536L && !grepl("ledgr_fold_envelope_plain", m$installed)) bad <- c(bad, paste(basename(o), "bound not installed"))
  f <- r[r$status == "fail", ]
  if (nrow(f)) {
    ok <- excused(f, as.character(m$debug), as.character(m$bound))
    if (any(!ok)) bad <- c(bad, paste(basename(o), "unlisted failing blocks:", paste(f$file[!ok], f$title[!ok], collapse = "; ")))
    if (any(ok)) cat(basename(o), ":", sum(ok), "listed clean exclusion(s)\n")
  }
}
if (length(bad)) { cat("CLEAN_FAILED\n", paste(bad, collapse = "\n"), "\n"); quit(status = 1L) }
cat("CLEAN_OK", length(outs), "clean runs\n")
