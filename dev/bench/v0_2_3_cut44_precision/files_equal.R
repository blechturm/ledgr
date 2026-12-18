# Cut 44: files equal a reference file, byte for byte.
#
#   Rscript files_equal.R <reference> <file> [<file> ...]
#
# Prints each file's size and sha256; exits 1 when one differs from the
# reference or is missing.
a <- commandArgs(TRUE)
stopifnot(length(a) >= 2L)
bytes <- function(path) if (file.exists(path)) readBin(path, "raw", file.info(path)$size) else NULL
reference <- bytes(a[[1L]])
stopifnot(!is.null(reference))
cat(sprintf("%-9s %10.0f bytes  %s  %s\n", "reference", length(reference),
  digest::digest(reference, algo = "sha256", serialize = FALSE), basename(a[[1L]])))
same <- vapply(a[-1L], function(path) {
  x <- bytes(path)
  ok <- identical(x, reference)
  cat(sprintf("%-9s %10.0f bytes  %s  %s\n", if (ok) "equal" else "DIFFERS", length(x),
    if (is.null(x)) "missing" else digest::digest(x, algo = "sha256", serialize = FALSE), basename(path)))
  ok
}, logical(1))
cat("FILES", if (all(same)) "EQUAL" else "DIFFER", "\n")
quit(status = if (all(same)) 0L else 1L)
