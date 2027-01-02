# LDG-3463: the exact inputs of config_hash on one installed build.
# Rscript --vanilla config_inputs.R <lib> <fixture dir> <out.csv>
# Runs the fixture as probe.R does, takes each run's own configuration, checks
# that config_hash() of it is the recorded value, and lists every leaf of the
# hashed payload with a digest of its value.
a <- commandArgs(TRUE)
.libPaths(c(a[[1L]], .libPaths()))
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
suppressMessages(library(ledgr, lib.loc = a[[1L]]))
stopifnot(startsWith(normalizePath(find.package("ledgr"), "/"), normalizePath(a[[1L]], "/")))
report_set <- function(...) invisible(NULL)
source(file.path(a[[2L]], "helpers.R"), local = TRUE)
e <- parse(file.path(a[[2L]], "terminal_release.R"), keep.source = FALSE)
name <- vapply(e, function(x) if (is.call(x) && identical(x[[1L]], as.name("<-"))) deparse(x[[2L]])[[1L]] else "", "")
for (x in as.list(e[match("sessions_n", name):match("exp", name)])) {
  if (!(is.call(x) && identical(x[[1L]], as.name("on.exit")))) eval(x)
}
leaves <- function(x, path) {
  if (is.list(x) && length(x)) {
    key <- names(x)
    if (is.null(key)) key <- rep("", length(x))
    key[!nzchar(key)] <- seq_along(x)[!nzchar(key)]
    return(do.call(rbind, Map(leaves, unname(unclass(x)), paste0(path, "/", key))))
  }
  text <- if (is.atomic(x) && length(x) == 1L) format(x, digits = 17) else paste0("<", class(x)[[1L]], ":", length(x), ">")
  data.frame(path = path, value = substr(text, 1L, 80L), digest = digest::digest(x, algo = "sha256"))
}
params <- list(rebalance_at = rebalance_at, interrupt_at = interrupt_at)
out <- list()
for (arm in c("straight", "interrupted")) {
  bt <- ledgr_run(exp, params = c(params, interrupt = arm == "interrupted"), run_id = paste0("terminal-", arm))
  recorded <- lwreg_run_native_identity(snapshot, bt)[["config_hash"]]
  config <- bt$config
  computed <- ledgr:::config_hash(config)
  cat(arm, "recorded", recorded, "recomputed", identical(computed, recorded), "\n")
  stopifnot(identical(computed, recorded))
  rows <- leaves(unclass(ledgr:::config_hash_payload(config)), "")
  out[[arm]] <- cbind(arm = arm, config_hash = recorded, rows)
  close(bt)
}
utils::write.csv(do.call(rbind, out), a[[3L]], row.names = FALSE)
ledgr_snapshot_close(snapshot)
