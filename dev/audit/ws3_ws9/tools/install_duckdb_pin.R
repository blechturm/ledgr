# Install one pinned duckdb release into a separate library, so that a probe
# or a timing window can put it ahead of the host library for both arms.
#
# Usage: Rscript --vanilla dev/audit/ws3_ws9/tools/install_duckdb_pin.R <new library dir> [<P3M snapshot date>]
#
# Default snapshot 2026-10-24: the date of the minimum-environment record
# (dev/bench/v0_2_3_install_floor/closeout.md), whose duckdb is 2.0.0, the
# DESCRIPTION floor and the version the v0.2.2 reference was recorded on.
# Installs the Windows binary when the snapshot has one at that version, the
# source tarball otherwise. Only duckdb goes into the new library; DBI and
# the rest still come from the host library behind it.
#
# Use it:  R_LIBS=<new library dir>  in the environment of a window, or
#          .libPaths(c("<new library dir>", .libPaths()))  at the top of a probe.
# Nothing here changes the host library or any ledgr source.

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) >= 1L)
lib <- a[[1L]]
snapshot <- if (length(a) >= 2L) a[[2L]] else "2026-10-24"
dir.create(lib, recursive = TRUE, showWarnings = FALSE)
lib <- normalizePath(lib, winslash = "/")
repo <- sprintf("https://packagemanager.posit.co/cran/%s", snapshot)
source_version <- utils::available.packages(contriburl = utils::contrib.url(repo, "source"))["duckdb", "Version"]
type <- if (.Platform$OS.type == "windows") "win.binary" else "source"
if (type == "win.binary") {
  binary <- tryCatch(utils::available.packages(contriburl = utils::contrib.url(repo, type))["duckdb", "Version"],
    error = function(e) NA_character_)
  if (!identical(unname(binary), unname(source_version))) type <- "source"
}
cat(sprintf("Installing duckdb %s (%s) from %s into %s\n", source_version, type, repo, lib))
utils::install.packages("duckdb", lib = lib, contriburl = utils::contrib.url(repo, type), type = type,
  dependencies = FALSE, quiet = TRUE)
got <- as.character(utils::packageVersion("duckdb", lib.loc = lib))
stopifnot(identical(got, unname(source_version)))
writeLines(c(sprintf("duckdb %s", got), sprintf("snapshot %s", repo), sprintf("type %s", type),
  sprintf("R %s", as.character(getRversion()))), file.path(lib, "PIN.txt"))
cat("Installed duckdb", got, "\n")
