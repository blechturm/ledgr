# Untimed check only. Trace the worker in a new R process.
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
a <- commandArgs(TRUE)
options(ledgr.debug = FALSE)
library(ledgr, lib.loc = a[1])
ns <- asNamespace("ledgr")
stopifnot(identical(exists("ledgr_snapshot_open_record", ns, inherits = FALSE), a[4] == "fixed"))
calls <- 0L
invisible(suppressMessages(trace("ledgr_snapshot_hash", where = ns, print = FALSE,
                                 tracer = quote(.GlobalEnv$calls <- .GlobalEnv$calls + 1L))))
source(file.path(here, "measure.R"))
stopifnot(calls == 21L)
