# Own workload-result summary, beside (and not a replacement for) check.R.
# Rscript --vanilla cut56_summary.R <sidecar-directory> [...]
cut56_summary <- function(rows) {
  stopifnot(all(c("pid", "slot", "kind", "build") %in% names(rows)),
    !anyNA(rows[c("pid", "slot", "kind", "build")]),
    !anyDuplicated(rows[c("slot", "kind", "build")]))
  sentence <- paste("Record explicitly that this fixture primarily qualifies the assembly",
    "workload and provides limited independent economic assurance because none of its candidates closes a trade.")
  stopifnot(nrow(rows) > 0L,
    all(c("verdict", "limitation", "actual_digest", "expected_digest") %in% names(rows)),
    !anyNA(rows[c("verdict", "limitation", "actual_digest", "expected_digest")]),
    all(rows$verdict == "PASS (workload checks only)"), all(rows$limitation == sentence),
    all(rows$actual_digest == rows$expected_digest))
  cat("PASS (workload checks only):", nrow(rows), "slots |", sentence, "\n")
}
if (sys.nframe() == 0L) {
  paths <- unlist(lapply(commandArgs(TRUE), list.files, pattern = "^slot_[0-9]+[.]csv$", full.names = TRUE))
  stopifnot(length(paths) > 0L)
  paths <- normalizePath(paths, winslash = "/", mustWork = TRUE)
  stopifnot(!anyDuplicated(tolower(paths)))
  cut56_summary(do.call(rbind, lapply(paths, utils::read.csv, stringsAsFactors = FALSE)))
}
