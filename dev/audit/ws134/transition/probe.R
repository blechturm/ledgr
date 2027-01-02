# LDG-3463 attribution probe: native identities of the terminal fixture on one
# installed build. Rscript --vanilla probe.R <lib> <fixture dir> <out.csv>
# Only the fixture part of terminal_release.R is evaluated, unchanged. The
# interrupted arm's parameters run without the restart that would interrupt
# them, so the run completes with the identities of that arm.
a <- commandArgs(TRUE)
.libPaths(c(a[[1L]], .libPaths()))
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
suppressMessages(library(ledgr, lib.loc = a[[1L]]))
stopifnot(startsWith(normalizePath(find.package("ledgr"), "/"), normalizePath(a[[1L]], "/")))
report_set <- function(...) invisible(NULL)
source(file.path(a[[2L]], "helpers.R"), local = TRUE)
e <- parse(file.path(a[[2L]], "terminal_release.R"), keep.source = FALSE)
name <- vapply(e, function(x) if (is.call(x) && identical(x[[1L]], as.name("<-"))) deparse(x[[2L]])[[1L]] else "", "")
from <- match("sessions_n", name)
to <- match("exp", name)
stopifnot(!is.na(from), !is.na(to), from < to)
for (x in as.list(e[from:to])) if (!(is.call(x) && identical(x[[1L]], as.name("on.exit")))) eval(x)
params <- list(rebalance_at = rebalance_at, interrupt_at = interrupt_at)
rows <- list(data.frame(arm = "snapshot", field = "snapshot_hash",
                        value = lwreg_snapshot_info(snapshot)$snapshot_hash))
for (arm in c("straight", "interrupted")) {
  bt <- ledgr_run(exp, params = c(params, interrupt = arm == "interrupted"), run_id = paste0("terminal-", arm))
  id <- lwreg_run_native_identity(snapshot, bt)
  id <- id[setdiff(names(id), c("kind", "run_id", "snapshot_id"))]
  rows[[arm]] <- data.frame(arm = arm, field = names(id), value = unlist(id, use.names = FALSE))
  close(bt)
}
utils::write.csv(do.call(rbind, rows), a[[3L]], row.names = FALSE)
ledgr_snapshot_close(snapshot)
