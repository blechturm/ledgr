# Cut 45, LDG-3355: compares two bare_verbs.R records case by case and
# field by field (identical(), so values, names, attributes, notes and
# condition classes and messages must agree bit for bit).
#
#   Rscript bare_compare.R <base rds> <candidate rds>
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L)
a <- readRDS(args[[1L]])
b <- readRDS(args[[2L]])
stopifnot(identical(names(a), names(b)))
differ <- names(a)[!vapply(names(a), function(k) identical(a[[k]], b[[k]]), NA)]
cat("cases", length(a), "refusals", sum(vapply(a, function(x) x$error, NA)),
  "differing", length(differ), "\n")
for (k in differ) cat("  differs:", k, "\n")
if (length(differ) == 0L) cat("BARE_VERBS_IDENTICAL\n")
