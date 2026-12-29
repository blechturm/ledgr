# Checker for the commitment prototype: diffs two observation files.
#
# Usage: Rscript --vanilla dev/spikes/membership_axis/check.R <recorded csv> <other csv>
#
# Compares commitment_*.csv files row for row on case, collation, setting,
# layout, measure and value (the build and DuckDB version columns are the
# files' own). The session collation's name is replaced by "session", so a
# file recorded under another English locale name still compares. Exits 1 on
# any difference. Use it on a fresh run against observations/, and on the two
# DuckDB versions against each other.

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 2L, all(file.exists(a)))
load <- function(path) {
  x <- utils::read.csv(path, stringsAsFactors = FALSE, encoding = "UTF-8", colClasses = "character")
  x$collation[!x$collation %in% c("", "C")] <- "session"
  x[c("case", "collation", "setting", "layout", "measure", "value")]
}
key <- function(x) do.call(paste, c(x[1:5], sep = " | "))
one <- load(a[[1L]]); two <- load(a[[2L]])
stopifnot(!anyDuplicated(key(one)), !anyDuplicated(key(two)))
missing <- setdiff(key(one), key(two)); added <- setdiff(key(two), key(one))
both <- intersect(key(one), key(two))
changed <- both[one$value[match(both, key(one))] != two$value[match(both, key(two))]]
for (k in missing) cat("only in the first: ", k, "\n")
for (k in added) cat("only in the second:", k, "\n")
for (k in changed) cat("differs:", k, "\n   first: ", one$value[match(k, key(one))], "\n   second:", two$value[match(k, key(two))], "\n")
n <- length(missing) + length(added) + length(changed)
cat(sprintf("%d rows compared, %d differences\n", length(both), n))
if (n > 0L) quit(status = 1L, save = "no")
