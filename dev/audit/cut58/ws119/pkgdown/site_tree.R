# Build the pkgdown site of a ledgr tree from a staged copy, via the tree's
# dev/build-site.R (which must run from the package root and cleans src/).
# Usage:
#   "C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" E:/ledgr-tmp/c58/tools/site_tree.R <source dir> <out dir>
args <- commandArgs(trailingOnly = TRUE)
src <- normalizePath(args[[1]], winslash = "/", mustWork = TRUE)
out <- args[[2]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
out <- normalizePath(out, winslash = "/")
tmp <- file.path(out, "tmp")
dir.create(tmp, showWarnings = FALSE)
Sys.setenv(TMPDIR = tmp, TMP = tmp, TEMP = tmp)
stage <- file.path(out, "ledgr")
dir.create(stage, recursive = TRUE, showWarnings = FALSE)
files <- list.files(src, recursive = TRUE, all.files = TRUE, no.. = TRUE)
files <- files[!grepl("^(\\.git|docs|revdep)(/|$)|\\.(o|dll|so)$|\\.Rcheck/|\\.tar\\.gz$", files)]
for (d in unique(dirname(files))) dir.create(file.path(stage, d), recursive = TRUE, showWarnings = FALSE)
stopifnot(all(file.copy(file.path(src, files), file.path(stage, files), overwrite = TRUE)))
setwd(stage)
calls <- NULL
status <- tryCatch(withCallingHandlers({
  sys.source(file.path(stage, "dev", "build-site.R"), envir = new.env(parent = globalenv()))
  "ok"
}, error = function(e) calls <<- sys.calls()), error = function(e) paste("error:", conditionMessage(e)))
if (!is.null(calls)) {
  cat("traceback (innermost last):\n")
  for (cl in utils::tail(calls, 25)) cat("  ", utils::head(deparse(cl, width.cutoff = 150L), 1L), "\n")
}
cat(sprintf("site status=%s docs=%s\n", status, file.path(stage, "docs")))
