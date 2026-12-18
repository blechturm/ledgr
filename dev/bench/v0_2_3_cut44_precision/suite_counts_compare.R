# Cut 44: the number of expectations per test block in two suite runs
# (the <out>_counts.csv files of run_suite.R), so that a check that silently
# stopped running shows.
#
#   Rscript suite_counts_compare.R <a counts csv> <b counts csv>
#
# Prints every block whose count differs or that exists on one side only.
a <- commandArgs(TRUE)
stopifnot(length(a) == 2L)
x <- utils::read.csv(a[[1L]], stringsAsFactors = FALSE, fileEncoding = "UTF-8")
y <- utils::read.csv(a[[2L]], stringsAsFactors = FALSE, fileEncoding = "UTF-8")
kx <- paste(x$file, x$test, sep = " :: ")
ky <- paste(y$file, y$test, sep = " :: ")
keys <- union(kx, ky)
out <- data.frame(block = keys, a = x$expectations[match(keys, kx)], b = y$expectations[match(keys, ky)],
  stringsAsFactors = FALSE)
changed <- out[is.na(out$a) | is.na(out$b) | out$a != out$b, ]
print(changed, row.names = FALSE, right = FALSE)
cat(sprintf("BLOCKS a %d, b %d; expectations a %d, b %d; blocks that differ %d\n", length(kx), length(ky),
  sum(x$expectations), sum(y$expectations), nrow(changed)))
