# Cut 43: diffs two record directories written by run.R, for comparing two
# builds on records that are not frozen (run.R --stored). Prints every
# difference and exits 1 when there is one.
#
#   Rscript compare.R --a=<record dir> --b=<record dir>

here <- normalizePath(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])),
  winslash = "/")
source(file.path(here, "lib.R"))
differences <- c43_diff(c43_arg("a"), c43_arg("b"))
if (length(differences)) {
  writeLines(differences)
  cat(sprintf("COMPARE FAIL: %d difference(s)\n", length(differences)))
  quit(status = 1L)
}
m <- c43_read_manifest(c43_arg("b"))
cat(sprintf("COMPARE PASS: %d tables of %d families are equal, %d of them stored tables\n", nrow(m), length(unique(m$family)),
  sum(startsWith(m$table, "stored_"))))
