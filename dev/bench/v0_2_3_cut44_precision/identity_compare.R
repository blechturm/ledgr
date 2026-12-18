# Cut 44, LDG-3347: two tables of identity_probe.R side by side.
#
#   Rscript identity_compare.R <a csv> <b csv> [<out csv>]
#
# Prints the identities that differ and writes the whole table.
a <- commandArgs(TRUE)
stopifnot(length(a) %in% 2:3)
x <- utils::read.csv(a[[1L]], colClasses = "character")
y <- utils::read.csv(a[[2L]], colClasses = "character")
stopifnot(identical(x$identity, y$identity))
short <- function(v) ifelse(nchar(v) > 16L, paste0(substr(v, 1L, 12L), "..."), v)
out <- data.frame(identity = x$identity, a = short(x$value), b = short(y$value),
  equal = x$value == y$value, stringsAsFactors = FALSE)
cat("identities that differ:\n")
print(out[!out$equal, ], row.names = FALSE, right = FALSE)
if (length(a) == 3L) utils::write.csv(out, a[[3L]], row.names = FALSE)
cat(sprintf("IDENTITIES %d, equal %d, differing %d\n", nrow(out), sum(out$equal), sum(!out$equal)))
