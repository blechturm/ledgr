# Cut 43 (LDG-3340): reruns run.R on one installed build and diffs its records
# against the frozen ones in records/. Prints every difference and exits 1
# when there is one.
#
#   Rscript check.R --lib=<library holding ledgr> --scratch=<new dir>
#     [--frozen=<record dir>] [--families=a,b] [--reopen]
#
# --reopen reads every run after closing and reopening it; the frozen records
# are the same either way.

here <- normalizePath(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])),
  winslash = "/")
source(file.path(here, "lib.R"))
scratch <- c43_arg("scratch")
frozen <- c43_arg("frozen", file.path(here, "records"))
if (is.null(scratch) || file.exists(scratch)) stop("--scratch must name a directory that does not exist yet")
picked <- c43_arg("families")
status <- system2(file.path(R.home("bin"), "Rscript"), c(shQuote(file.path(here, "run.R")),
  paste0("--lib=", shQuote(c43_arg("lib"))), paste0("--out=", shQuote(scratch)),
  if (!is.null(picked)) paste0("--families=", picked),
  if ("--reopen" %in% commandArgs(trailingOnly = TRUE)) "--reopen"), stdout = FALSE)
if (!identical(status, 0L)) stop("run.R failed with status ", status)
differences <- c43_diff(frozen, scratch, families = if (!is.null(picked)) strsplit(picked, ",", fixed = TRUE)[[1L]])
if (length(differences)) {
  writeLines(differences)
  cat(sprintf("CHECK FAIL: %d difference(s)\n", length(differences)))
  quit(status = 1L)
}
cat(sprintf("CHECK PASS: %d tables of %d families equal the frozen records\n", nrow(c43_read_manifest(scratch)),
  length(unique(c43_read_manifest(scratch)$family))))
