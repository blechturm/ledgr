# Cut 44: two directories hold the same files, byte for byte.
#
#   Rscript dir_equal.R <dir a> <dir b>
#
# Lists every file with its size and whether the two copies are equal;
# exits 1 when a file is missing on one side or differs.
a <- commandArgs(TRUE)
stopifnot(length(a) == 2L)
fa <- sort(list.files(a[[1L]], recursive = TRUE))
fb <- sort(list.files(a[[2L]], recursive = TRUE))
files <- union(fa, fb)
same <- vapply(files, function(f) {
  pa <- file.path(a[[1L]], f)
  pb <- file.path(a[[2L]], f)
  file.exists(pa) && file.exists(pb) &&
    identical(readBin(pa, "raw", file.info(pa)$size), readBin(pb, "raw", file.info(pb)$size))
}, logical(1))
for (f in files) cat(sprintf("%-28s %10.0f bytes  %s\n", f, file.info(file.path(a[[1L]], f))$size, if (same[[f]]) "equal" else "DIFFERS"))
cat("DIRECTORIES", if (all(same)) "EQUAL" else "DIFFER", "\n")
quit(status = if (all(same)) 0L else 1L)
