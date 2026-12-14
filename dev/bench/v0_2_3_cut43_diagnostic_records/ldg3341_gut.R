# Cut 43, LDG-3341: removes the two explicit validation calls from a copy of
# the source tree, for the scratch demonstration that a planted fault then
# commits (ldg3341_witness.R). Never applied to the repository.
#
#   Rscript ldg3341_gut.R <copy of the source tree>
tree <- commandArgs(TRUE)[[1L]]
stopifnot(!file.exists(file.path(tree, ".git")))
gut <- function(file, line) {
  path <- file.path(tree, "R", file)
  text <- readLines(path, warn = FALSE)
  hit <- which(trimws(text) == line)
  if (length(hit) != 1L) stop(sprintf("%s: expected one line `%s`, found %d", file, line, length(hit)))
  writeLines(text[-hit], path)
}
gut("fold-loop.R", "if (is.function(output_handler$validate_diagnostics)) output_handler$validate_diagnostics()")
gut("output-handler.R", "if (is.function(sink$validate_diagnostics)) sink$validate_diagnostics()")
cat("GUT: the validation before commit and the validation of the exception evidence are removed\n")
