# Cut 43, LDG-3343: removes the eligibility test of the explanation's anchor
# read from a copy of the source tree, for the scratch demonstration that the
# carried opening's configured net then replaces its replayed net (check.R on
# the family carried_lot fails). Never applied to the repository.
#
#   Rscript ldg3343_gut.R <copy of the source tree>
tree <- commandArgs(TRUE)[[1L]]
stopifnot(!file.exists(file.path(tree, ".git")))
path <- file.path(tree, "R", "availability-results.R")
text <- readLines(path, warn = FALSE)
hit <- which(trimws(text) == "if (unproved == 0) {")
if (length(hit) != 1L) stop(sprintf("expected one eligibility test, found %d", length(hit)))
text[[hit]] <- "    if (TRUE) {"
writeLines(text, path)
cat("GUT: the explanation reads every opening anchor without its eligibility test\n")
