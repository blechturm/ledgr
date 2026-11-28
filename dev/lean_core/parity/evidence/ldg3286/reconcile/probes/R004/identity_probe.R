# R004-R006 identity probe (LDG-3286 correction round 1, review F10), on the installed pin.
# The literal builder (after_1.R) must return a block identical() to the pin's helper
# (ledgr_fold_diagnostic_rows + ledgr_fold_diagnostic_block) for the file's four fixture
# calls, with the writer's column names. A negative control (one column with the wrong
# storage type) must be detected.
#   Rscript identity_probe.R <repository> <pin library> <out dir>
args <- commandArgs(TRUE)
repo <- args[[1L]]; lib <- args[[2L]]; out <- args[[3L]]
.libPaths(c(lib, .libPaths()))
library(ledgr)
stopifnot(grepl("pin-lib-7f65733f", find.package("ledgr"), fixed = TRUE))
helper_of <- function(file) {
  env <- new.env(parent = globalenv())
  for (e in parse(file, keep.source = FALSE)) {
    if (is.call(e) && identical(e[[1L]], as.name("<-")) && identical(e[[2L]], as.name("diagnostic_production_block"))) eval(e, env)
  }
  stopifnot(is.function(env$diagnostic_production_block))
  env$diagnostic_production_block
}
old <- helper_of(file.path(repo, "tests", "testthat", "test-availability-diagnostic-production.R"))
new <- helper_of(file.path(out, "after_1.R"))
stopifnot(any(grepl("ledgr_fold_diagnostic_block", deparse(body(old)), fixed = TRUE)),
  !any(grepl("ledgr_fold_diagnostic|:::", deparse(body(new)))))
calls <- list(list(2L), list(7L + 3L), list(4096L + 3L), list(1L, first_seq = 3L, id_offset = 2L))
cols <- names(ledgr:::ledgr_availability_diagnostic_columns(0L))
res <- data.frame(call = vapply(calls, function(a) paste(deparse(a), collapse = ""), ""),
  identical = vapply(calls, function(a) identical(do.call(old, a), do.call(new, a)), logical(1)),
  writer_columns = vapply(calls, function(a) identical(names(do.call(new, a)), cols), logical(1)))
# Negative control: mark_age as double instead of integer must not be identical.
bad <- new
body(bad) <- do.call(substitute, list(body(new), list(seq_len = quote(function(k) as.numeric(base::seq_len(k))))))
neg <- !identical(do.call(old, list(2L)), do.call(bad, list(2L)))
dir.create(out, showWarnings = FALSE, recursive = TRUE)
utils::write.csv(res, file.path(out, "identity_probe.csv"), row.names = FALSE)
print(res)
cat("negative control (seq_len made double) detected:", neg, "\n")
stopifnot(nrow(res) == 4L, all(res$identical), all(res$writer_columns), neg)
cat("R004-R006 PASS: the literal builder is identical() to the pin's block on all four fixture calls\n")
