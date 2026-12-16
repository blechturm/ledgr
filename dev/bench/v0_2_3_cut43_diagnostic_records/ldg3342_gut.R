# Cut 43, LDG-3342: removes the anchor refusal from a copy of the source tree,
# for the scratch demonstration that the planted anchor faults then pass: the
# anchor cases of test-persistence-fold-evidence.R fail and ldg3342_witness.R
# reports a lost anchor as a returned run. Never applied to the repository.
#
#   Rscript ldg3342_gut.R <copy of the source tree>
tree <- commandArgs(TRUE)[[1L]]
stopifnot(!file.exists(file.path(tree, ".git")))
path <- file.path(tree, "R", "diagnostic-decoder.R")
text <- readLines(path, warn = FALSE)
line <- "if (anchors$keys[[1L]] != 0 || anchors$opening[[1L]] != 0 || anchors$chain[[1L]] != 0) {"
hit <- which(trimws(text) == line)
if (length(hit) != 1L) stop(sprintf("expected one line `%s`, found %d", line, length(hit)))
text[[hit]] <- "  if (FALSE) {"
writeLines(text, path)
cat("GUT: the anchor refusal of the diagnostic validation is removed\n")
