# LDG-3292 (O6 item (2), O8 items (5)-(7); Cut 28 amendment_ws49d): runs one
# suite test file (optionally one test, --desc) against the installed
# candidate, in this process's debug mode, optionally with one registered
# fault bound over the installed function first (o6_mutate.R, --mutation and
# --sites/--commit/--repo). Never loads a source tree. Writes one row (file,
# desc, fault, debug, reached, expectations, failed, errors, messages,
# verdict PASS/FAIL) to
# --out and exits 0 on PASS, 1 on FAIL.
#
#   LEDGR_INTERNAL_DEBUG=0|1 Rscript suite_fault_run.R --lib=<library> --test=<test file>
#     --out=<csv> [--desc=<test description>] [--mutation=<fault> --sites=<csv> --commit=<sha> --repo=<worktree>]
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
arg <- function(name, default = NULL) {
  hit <- grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE)
  if (length(hit)) sub(paste0("^--", name, "="), "", hit[[1L]]) else default
}
lib <- normalizePath(arg("lib"), winslash = "/", mustWork = TRUE)
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")
origin <- normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/")
if (!identical(origin, normalizePath(file.path(lib, "ledgr"), winslash = "/"))) stop("ledgr loaded from ", origin, call. = FALSE)
debug <- isTRUE(get(".ledgr_debug", envir = ns))
source(file.path(here, "o6_mutate.R"))
test <- normalizePath(arg("test"), winslash = "/", mustWork = TRUE)
desc <- arg("desc", NULL)
res <- tryCatch(testthat::test_file(test, desc = desc, package = "ledgr", load_package = "installed", reporter = "silent"),
  error = function(e) e)
r <- if (inherits(res, "error")) data.frame(nb = 0L, failed = NA_integer_, error = TRUE, skipped = 0L) else as.data.frame(res)
# the first message of each failing or erroring expectation, ASCII
msgs <- if (inherits(res, "error")) conditionMessage(res) else unlist(lapply(res, function(t) vapply(Filter(function(x)
  inherits(x, c("expectation_failure", "expectation_error")), t$results), function(x) strsplit(conditionMessage(x), "
")[[1L]][[1L]], "")))
msgs <- iconv(paste(utils::head(msgs, 3L), collapse = " | "), "UTF-8", "ASCII", sub = "?")
row <- data.frame(file = basename(test), desc = desc %||% "", fault = arg("mutation", ""), debug = debug,
  reached = if (nzchar(arg("mutation", ""))) o6_reached() else NA, expectations = sum(r$nb), failed = sum(r$failed),
  errors = sum(r$error), skipped = sum(r$skipped), messages = msgs,
  verdict = if (sum(r$nb) > 0L && isTRUE(sum(r$failed) == 0L) && !any(r$error) && sum(r$skipped) == 0L) "PASS" else "FAIL",
  stringsAsFactors = FALSE)
utils::write.csv(row, arg("out"), row.names = FALSE)
cat(sprintf("%s%s [%s] debug %s: %s (%d expectations, %s failed, %d errors)\n", row$file, if (nzchar(row$desc)) paste0(" / ", row$desc) else "",
  if (nzchar(row$fault)) row$fault else "clean", debug, row$verdict, row$expectations, row$failed, row$errors))
quit(save = "no", status = if (row$verdict == "PASS") 0L else 1L)
