# How tight the sweep bounds are: the distribution of difference over bound,
# and how far a defect of the size of the cell itself would lie outside.
# Reads the numeric sweep rows written by the pin capture (columns workload,
# table, column, recorded, current, bound); judges nothing.
#
# Usage: Rscript dev/audit/ws3_ws9/parity/bound_distribution.R <all_sweep_numeric_rows.csv> <out.txt>
a <- commandArgs(trailingOnly = TRUE)
x <- utils::read.csv(a[[1L]], stringsAsFactors = FALSE)
out <- character()
say <- function(...) out <<- c(out, paste0(...))
show <- function(v) say("  ", paste(names(v), format(v, digits = 4), sep = " = ", collapse = "; "))
probs <- c(min = 0, p01 = 0.01, p05 = 0.05, p25 = 0.25, median = 0.5, p75 = 0.75, p95 = 0.95, p99 = 0.99, max = 1)
q <- function(v) stats::setNames(stats::quantile(v, probs, names = FALSE), names(probs))

d <- abs(x$recorded - x$current)
paired_missing <- is.na(x$recorded) & is.na(x$current)
say("cells: ", nrow(x), "; equal: ", sum(d == 0, na.rm = TRUE), "; differing: ", sum(d > 0, na.rm = TRUE),
    "; both missing: ", sum(paired_missing), "; one side missing: ", sum(is.na(d)) - sum(paired_missing))
say("cells without a bound: ", sum(is.na(x$bound)), "; differing cells outside their bound: ", sum(d > x$bound, na.rm = TRUE))
say("zero-bound cells: ", sum(x$bound == 0, na.rm = TRUE), ", of which differing: ", sum(x$bound == 0 & d > 0, na.rm = TRUE))
k <- which(d > 0)
say("absolute difference, differing cells:"); show(q(d[k]))
say("bound, differing cells:"); show(q(x$bound[k]))
say("difference / bound, differing cells:"); show(q(d[k] / x$bound[k]))
say("differing cells above 0.9 of their bound: ", sum(d[k] / x$bound[k] > 0.9), "; by column: ",
    paste(names(table(x$column[k][d[k] / x$bound[k] > 0.9])), table(x$column[k][d[k] / x$bound[k] > 0.9]), sep = " ", collapse = ", "))
v <- pmax(abs(x$recorded), abs(x$current))
p <- which(is.finite(v) & v > 0 & x$bound > 0)
say("value / bound, cells with a positive value and bound (", length(p), "): a defect as large as the cell lies this many bounds outside")
show(q(v[p] / x$bound[p]))
say("such cells whose value does not exceed their bound: ", sum(v[p] <= x$bound[p]))
writeLines(out, a[[2L]])
cat(out, sep = "\n")
