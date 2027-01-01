# Usage: Rscript --vanilla <this script> --protocol=<directory> --label=<label> --out=<runner output> <registry.csv> [<new registry.csv>]
# Run in a separate process before EVERY calibration or comparison window.
a <- commandArgs(TRUE)
p <- grep("^--protocol=", a, value = TRUE)
label <- grep("^--label=", a, value = TRUE)
out <- grep("^--out=", a, value = TRUE)
stopifnot(length(p) == 1L, length(label) == 1L, length(out) == 1L)
label <- sub("^--label=", "", label); out <- sub("^--out=", "", out)
protocol <- sub("^--protocol=", "", p)
stopifnot(grepl("^(?:[A-Za-z]:[/\\\\]|/|\\\\\\\\)", protocol, perl = TRUE))
a <- a[!grepl("^--(protocol|label|out)=", a)]; stopifnot(length(a) %in% 1:2)
source(file.path(protocol, "workloads.R"))
protocol <- verified_open_absolute(protocol)
script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
repo <- normalizePath(file.path(dirname(verified_open_absolute(script)), "../../../../.."), winslash = "/", mustWork = TRUE)
if (length(a) == 2L) {
  a[1L] <- verified_open_absolute(a[1L])
  a[2L] <- file.path(verified_open_absolute(dirname(a[2L])), basename(a[2L]))
  stopifnot(!file.exists(a[2L]))
  x <- verified_open_registry(a[1L])$inputs
  paths <- verified_open_store_files(x)$path
  x$content_digest <- vapply(seq_len(nrow(x)), function(i) {
    verified_open_content(paths[i], x$id[i], x$root[i], fixture = x$fixture[i])
  }, "")
  write.csv(x, a[2L], row.names = FALSE)
}
cat(verified_open_issue_receipt(tail(a, 1L), protocol, label, out, repo), "\n", sep = "")
