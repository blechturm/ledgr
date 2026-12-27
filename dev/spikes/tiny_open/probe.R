# Rscript --vanilla probe.R LIB INPUTS FIXTURE [skip-repeat]
args <- commandArgs(TRUE)
options(ledgr.debug = FALSE)
library(ledgr, lib.loc = args[1])
ns <- asNamespace("ledgr")
x <- read.csv(args[2])
x <- x[x$fixture == args[3] & x$schema == ns$ledgr_experiment_store_schema_version, ]
stopifnot(nrow(x) == 1L, file.exists(x$path))
calls <- 0L
suppressMessages(trace("ledgr_snapshot_hash", where = ns, print = FALSE,
                       tracer = quote(.GlobalEnv$calls <- .GlobalEnv$calls + 1L)))
for (i in 1:3) {
  obj <- ledgr_snapshot_open(x$path, x$id, verify = i == 1L || length(args) == 3L)
  ledgr_snapshot_close(obj)
  cat(x$schema, x$fixture, i, "full hashes", calls, "\n")
  stopifnot(calls == i)
}
stopifnot(identical(ns$ledgr_snapshot_stored_hash(obj), x$root))
ledgr_snapshot_close(obj)
