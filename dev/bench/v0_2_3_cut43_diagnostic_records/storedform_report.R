# Cut 43 (LDG-3342): sums the stored-form table (storedform.R) of every family
# in a record directory written by `run.R --rule2`, and names each family
# whose check columns are not zero.
#
#   Rscript storedform_report.R --dir=<record dir>

here <- normalizePath(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])),
  winslash = "/")
source(file.path(here, "lib.R"))
dir <- c43_arg("dir")
families <- unique(c43_read_manifest(dir)$family)
rows <- list()
without <- character()
for (family in families) {
  lines <- c43_read_family(dir, family)$stored_form
  if (is.null(lines) || !startsWith(lines[[1L]], "stored_rows:i")) {
    without <- c(without, family)
    next
  }
  x <- c43_parse_lines(lines)
  row <- as.data.frame(stats::setNames(lapply(x$text, as.integer), sub(":.*$", "", x$header)))
  rows[[family]] <- row
}
all <- do.call(rbind, rows)
checks <- c("stored_holds", "unaccounted_rows", "anchor_without_boundary", "boundary_without_anchor",
  "opening_anchor_differs", "later_anchor_differs")
cat(sprintf("STORED FORM: %d families with a table, %d without (%s)\n", length(rows), length(without),
  paste(without, collapse = ", ")))
for (name in names(all)) cat(sprintf("  %-26s %s\n", name, format(sum(all[[name]]), big.mark = ",")))
bad <- rownames(all)[rowSums(all[, checks, drop = FALSE] != 0L) > 0L]
if (length(bad)) {
  cat("STORED FORM FAIL:", paste(bad, collapse = ", "), "\n")
  quit(status = 1L)
}
cat("STORED FORM PASS: no stored hold, no unaccounted row, anchors and boundaries equal in both directions\n")
