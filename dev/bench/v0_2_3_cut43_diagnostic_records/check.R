# Cut 43 (LDG-3340): reruns run.R on one installed build and diffs its records
# against the frozen ones in records/. Prints every difference and exits 1
# when there is one.
#
#   Rscript check.R --lib=<library holding ledgr> --scratch=<new dir>
#     [--frozen=<record dir>] [--families=a,b] [--reopen] [--rule2]
#     [--private=<local input registry> --work=<new dir>]
#
# --reopen reads every run after closing and reopening it; the frozen records
# are the same either way. --private compares the two private runs with their
# records under --frozen, which lie outside the repository. --rule2 also
# writes each run's stored-form table (storedform.R) into --scratch for
# storedform_report.R; that table is not frozen and is left out of the diff.

here <- normalizePath(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])),
  winslash = "/")
source(file.path(here, "lib.R"))
scratch <- c43_arg("scratch")
frozen <- c43_arg("frozen", file.path(here, "records"))
if (is.null(scratch) || file.exists(scratch)) stop("--scratch must name a directory that does not exist yet")
picked <- c43_arg("families")
rule2 <- "--rule2" %in% commandArgs(trailingOnly = TRUE)
status <- system2(file.path(R.home("bin"), "Rscript"), c(shQuote(file.path(here, "run.R")),
  paste0("--lib=", shQuote(c43_arg("lib"))), paste0("--out=", shQuote(scratch)),
  if (!is.null(picked)) paste0("--families=", picked),
  if (!is.null(c43_arg("private"))) c(paste0("--private=", shQuote(c43_arg("private"))), paste0("--work=", shQuote(c43_arg("work")))),
  if ("--reopen" %in% commandArgs(trailingOnly = TRUE)) "--reopen", if (rule2) "--rule2"), stdout = FALSE)
if (!identical(status, 0L)) stop("run.R failed with status ", status)
differences <- c43_diff(frozen, scratch, families = if (!is.null(picked)) strsplit(picked, ",", fixed = TRUE)[[1L]])
if (rule2) differences <- differences[!endsWith(differences, "/stored_form: not in the frozen record")]
if (length(differences)) {
  writeLines(differences)
  cat(sprintf("CHECK FAIL: %d difference(s)\n", length(differences)))
  quit(status = 1L)
}
compared <- c43_read_manifest(scratch)
compared <- compared[compared$table != "stored_form", , drop = FALSE]
cat(sprintf("CHECK PASS: %d tables of %d families equal the frozen records\n", nrow(compared),
  length(unique(compared$family))))
