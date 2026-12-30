# Usage: Rscript --vanilla <this script> <registry.csv> [<new registry with digests.csv>]
# Run in a separate process before EVERY calibration or comparison window.
a <- commandArgs(TRUE); stopifnot(length(a) %in% 1:2)
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L]))
source(file.path(here, "../../protocol_draft/ws9-verified-open-1/workloads.R"))
x <- read.csv(a[1L], colClasses = c(universe = "character"))
if (length(a) == 2L) {
  stopifnot(!file.exists(a[2L]))
  x$content_digest <- vapply(seq_len(nrow(x)), function(i) verified_open_content(x$path[i], x$id[i], x$root[i]), "")
}
verified_open_check_inputs(x, recompute = TRUE)
if (length(a) == 2L) write.csv(x, a[2L], row.names = FALSE)
cat("VERIFIED_OPEN_CONTENT_EQUAL", length(unique(x$fixture)), "fixtures\n")
