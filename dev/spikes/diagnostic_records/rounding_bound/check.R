# Checker (spike protocol section 6): reruns run.R and carried_run.R into a
# scratch directory, diffs their tables against the recorded evidence and
# guards package scope.
#   Rscript dev/spikes/diagnostic_records/rounding_bound/check.R <library> <scratch dir>
args <- commandArgs(TRUE)
stopifnot(length(args) == 2L)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]),
                              winslash = "/"))
repo <- normalizePath(file.path(here, "..", "..", "..", ".."), winslash = "/")
problems <- character()
for (name in c("run", "carried_run")) {
  status <- system2(file.path(R.home("bin"), "Rscript"), c(file.path(here, paste0(name, ".R")), args),
                    stdout = FALSE, stderr = FALSE)
  if (!identical(status, 0L)) stop(name, ".R exited with ", status)
  table <- if (name == "run") "cases.csv" else "carried_run.csv"
  want <- utils::read.csv(file.path(here, "evidence", table), colClasses = "character")
  got <- utils::read.csv(file.path(args[[2L]], table), colClasses = "character")
  if (!identical(got, want)) problems <- c(problems, paste(table, "differs from the recorded evidence"))
}
scope <- suppressWarnings(system2("git", c("-C", repo, "status", "--porcelain", "--", "R", "src", "tests",
                                           "NAMESPACE", "DESCRIPTION", "man", "inst/design"),
                                  stdout = TRUE, stderr = TRUE))
# git itself failing (not a repository, refused ownership) is not a clean scope.
if (!is.null(attr(scope, "status"))) scope <- paste("git status failed:", paste(scope, collapse = " "))
scope <- scope[!grepl("R/cpp11.R|src/cpp11.cpp", scope)]
if (length(scope)) problems <- c(problems, paste("package scope changed:", paste(scope, collapse = "; ")))
if (length(problems)) {
  cat("CHECK FAIL:", paste(problems, collapse = ", "), "\n")
  quit(status = 1L)
}
cat("CHECK PASS\n")
