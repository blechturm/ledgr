# Install one ledgr commit into its own library, from a git archive, so a
# preparation run can name exactly which build it used.
#
# Usage: Rscript dev/audit/ws3_ws9/tools/install_build.R <repository> <commit> <new library dir>
#
# The library directory must not exist. The full commit hash is written to
# SOURCE_COMMIT.txt beside the package folder, as the other preparation
# scripts expect. Dependencies come from the default library. One process;
# it compiles, so it takes a few minutes.

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 3L)
repo <- normalizePath(a[[1L]], winslash = "/", mustWork = TRUE)
lib <- a[[3L]]
if (file.exists(lib)) stop("The library directory already exists.")
git <- function(...) {
  out <- system2("git", c("-C", shQuote(repo), ...), stdout = TRUE)
  if (!is.null(attr(out, "status"))) stop("git failed: ", paste(c(...), collapse = " "))
  out
}
commit <- git("rev-parse", "--verify", shQuote(paste0(a[[2L]], "^{commit}")))
stopifnot(length(commit) == 1L, grepl("^[0-9a-f]{40}$", commit))
work <- tempfile("ledgr-build-")
dir.create(work)
on.exit(unlink(work, recursive = TRUE, force = TRUE), add = TRUE)
tarball <- file.path(work, "src.tar")
git("archive", "--format=tar", "--prefix=ledgr/", "-o", shQuote(tarball), commit)
utils::untar(tarball, exdir = work)
dir.create(lib, recursive = TRUE)
status <- system2(file.path(R.home("bin"), "R"),
  c("CMD", "INSTALL", "--no-docs", "--no-multiarch", "--no-test-load",
    paste0("--library=", shQuote(normalizePath(lib, winslash = "/"))),
    shQuote(file.path(work, "ledgr"))))
if (!identical(as.integer(status), 0L)) stop("R CMD INSTALL failed.")
writeLines(commit, file.path(lib, "SOURCE_COMMIT.txt"))
version <- read.dcf(file.path(lib, "ledgr", "DESCRIPTION"), fields = "Version")[[1L]]
cat("installed ledgr", version, "at", commit, "\n")
