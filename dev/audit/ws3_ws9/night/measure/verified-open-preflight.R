# Usage: Rscript --vanilla <this script> --protocol=<directory> --label=<label> --out=<runner output> <registry.csv> [<new registry.csv>]
# Run in a separate process before EVERY calibration or comparison window.
a <- commandArgs(TRUE)
p <- grep("^--protocol=", a, value = TRUE)
label <- grep("^--label=", a, value = TRUE)
out <- grep("^--out=", a, value = TRUE)
stopifnot(length(p) == 1L, length(label) == 1L, length(out) == 1L)
label <- sub("^--label=", "", label); out <- sub("^--out=", "", out)
protocol <- normalizePath(sub("^--protocol=", "", p), winslash = "/", mustWork = TRUE)
a <- a[!grepl("^--(protocol|label|out)=", a)]; stopifnot(length(a) %in% 1:2)
source(file.path(protocol, "workloads.R"))
x <- read.csv(a[1L], colClasses = c(universe = "character"))
if (length(a) == 2L) {
  stopifnot(!file.exists(a[2L]))
  x$content_digest <- vapply(seq_len(nrow(x)), function(i) verified_open_content(x$path[i], x$id[i], x$root[i]), "")
}
verified_open_check_inputs(x, recompute = TRUE)
if (length(a) == 2L) write.csv(x, a[2L], row.names = FALSE)
registry <- normalizePath(tail(a, 1L), winslash = "/", mustWork = TRUE)
verified_open_issue_receipt(registry, x, protocol, label, out)
cat("VERIFIED_OPEN_CONTENT_EQUAL", length(unique(x$fixture)), "fixtures\n")
