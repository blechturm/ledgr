# Usage: Rscript --vanilla <this script> --protocol=<runner protocol directory> <registry.csv> [<new registry with digests.csv>]
# Run in a separate process before EVERY calibration or comparison window.
a <- commandArgs(TRUE)
p <- grep("^--protocol=", a, value = TRUE)
stopifnot(length(p) == 1L)
protocol <- normalizePath(sub("^--protocol=", "", p), winslash = "/", mustWork = TRUE)
a <- a[!startsWith(a, "--protocol=")]; stopifnot(length(a) %in% 1:2)
source(file.path(protocol, "workloads.R"))
x <- read.csv(a[1L], colClasses = c(universe = "character"))
if (length(a) == 2L) {
  stopifnot(!file.exists(a[2L]))
  x$content_digest <- vapply(seq_len(nrow(x)), function(i) verified_open_content(x$path[i], x$id[i], x$root[i]), "")
}
verified_open_check_inputs(x, recompute = TRUE)
if (length(a) == 2L) write.csv(x, a[2L], row.names = FALSE)
registry <- normalizePath(tail(a, 1L), winslash = "/", mustWork = TRUE)
receipt <- list(version = 1L, registry = registry,
  registry_digest = digest::digest(file = registry, algo = "sha256"), protocol = protocol,
  protocol_digests = verified_open_protocol_digests(protocol), content = verified_open_receipt_content(x))
saveRDS(receipt, paste0(registry, ".verified-open.rds"), version = 3L)
cat("VERIFIED_OPEN_CONTENT_EQUAL", length(unique(x$fixture)), "fixtures\n")
