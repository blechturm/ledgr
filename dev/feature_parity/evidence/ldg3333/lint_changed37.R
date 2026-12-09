# Cut 37 scratch: the repository's formatting linters on the three changed
# harness files. The lint tool's roots (R, tests, tools) do not cover dev/,
# and .lintr excludes it, so the linters are named here and run directly.
#   Rscript lint_changed37.R <dir holding corpus.R, runner.R, census.R>
library(lintr)
linters <- list(brace_linter(), commas_linter(), function_left_parentheses_linter(), infix_spaces_linter(),
                paren_body_linter(), semicolon_linter(), spaces_inside_linter(), spaces_left_parentheses_linter(),
                trailing_whitespace_linter())
for (f in c("corpus.R", "runner.R", "census.R")) {
  l <- lint(file.path(commandArgs(TRUE)[[1L]], f), linters = linters, cache = FALSE, parse_settings = FALSE)
  cat(f, "findings", length(l), "\n")
  if (length(l)) print(table(vapply(l, function(x) x$linter, "")))
}
