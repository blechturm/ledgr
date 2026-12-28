args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) %in% c(4L, 5L))
root <- normalizePath(args[1], mustWork = TRUE)
archive <- normalizePath(args[2], mustWork = TRUE)
scratch <- normalizePath(args[3], mustWork = TRUE)
Sys.setenv(TMPDIR = file.path(scratch, "tmp"))
audit <- file.path(root, "dev", "audit", "ws11b", "boundary")
script <- normalizePath(file.path(audit, "indicator.R"))
output <- tempfile("indicator-check-", tmpdir = scratch, fileext = ".csv")
gut <- tempfile("indicator-gut-", tmpdir = scratch, fileext = ".csv")
identity <- tempfile("indicator-identity-", tmpdir = scratch, fileext = ".txt")
rscript <- file.path(R.home("bin"), "Rscript.exe")
run <- function(path, mode = character()) {
  status <- system2(rscript, shQuote(c(script, scratch, path, args[4], mode)))
  stopifnot(status == 0L)
}
run(output)
run(gut, "gut")
expected <- readLines(file.path(audit, "indicator.csv"))
actual <- readLines(output)
if (!identical(actual, expected)) {
  print(utils::Rdiff(output, file.path(audit, "indicator.csv")))
  stop("Indicator evidence differs from the recorded CSV.", call. = FALSE)
}
base <- read.csv(output)
changed <- read.csv(gut)
stopifnot(all(base$equal), identical(!changed$equal, !is.na(base$adapter)),
          identical(base$adapter, changed$adapter))
identity_script <- normalizePath(file.path(audit, "indicator-identity.R"))
status <- system2(rscript, shQuote(c(identity_script, scratch, identity, args[4])))
stopifnot(status == 0L)
stopifnot(identical(readLines(identity), readLines(file.path(audit, "indicator-identity.txt"))))

# Compare archived tracked scope with the worktree, allowing only Git's text
# line-ending conversion. A staged package build lives outside this tree.
scope <- c("R", "src", "tests", "NAMESPACE", "DESCRIPTION", "man", "inst/design", "vignettes", "NEWS.md")
normalize_text <- function(path) readLines(path, warn = FALSE, encoding = "UTF-8")
directory <- dir.exists(file.path(archive, scope))
scope_paths <- function(path) {
  from_dirs <- unlist(lapply(scope[directory], function(subdir) {
    file.path(subdir, list.files(file.path(path, subdir), all.files = TRUE,
                                 recursive = TRUE, no.. = TRUE))
  }), use.names = FALSE)
  sort(c(from_dirs, scope[!directory]), method = "radix")
}
paths <- scope_paths(archive)
actual_paths <- scope_paths(root)
extra <- setdiff(actual_paths, paths)
if (!identical(paths, actual_paths)) {
  stop("Scope file list differs: ", paste(c(setdiff(paths, actual_paths), extra), collapse = ", "), call. = FALSE)
}
left <- file.path(archive, paths)
right <- file.path(root, paths)
changed_files <- which(unname(tools::md5sum(left)) != unname(tools::md5sum(right)))
for (i in changed_files) {
  text_file <- grepl("[.](R|Rd|qmd|md|sql|cpp|h|hpp|yml|yaml|csv|tsv|json|txt|xml|sh|py|svg)$", paths[i], ignore.case = TRUE) ||
    paths[i] %in% c("NAMESPACE", "DESCRIPTION")
  if (!text_file || !identical(normalize_text(left[i]), normalize_text(right[i]))) {
    stop("Scope content differs: ", paths[i], call. = FALSE)
  }
}
report <- c(
  "Public indicator comparison equals the recorded CSV.",
  paste("Gut changes only the finite cells on", paste(changed$date[!changed$equal], collapse = ", ")),
  "Catalogue invalidation probe equals the recorded report.",
  paste("Archived product scope equals the baseline across", length(paths), "files.")
)
if (length(args) == 5L) writeLines(report, args[5])
writeLines(report)
