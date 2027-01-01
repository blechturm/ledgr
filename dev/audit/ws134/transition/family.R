# LDG-3463: same inputs, old and new hash function. Rscript --vanilla family.R <lib>
# Evaluates the fixture's own definitions, runs nothing.
a <- commandArgs(TRUE)
.libPaths(c(a[[1L]], .libPaths()))
suppressMessages(library(ledgr, lib.loc = a[[1L]]))
stopifnot(startsWith(normalizePath(find.package("ledgr"), "/"), normalizePath(a[[1L]], "/")))
report_set <- function(...) invisible(NULL)
source("E:/ledgr-tmp/ldg3463/fixture-new/helpers.R", local = TRUE)
e <- parse("E:/ledgr-tmp/ldg3463/fixture-new/terminal_release.R", keep.source = FALSE)
name <- vapply(e, function(x) if (is.call(x) && identical(x[[1L]], as.name("<-"))) deparse(x[[2L]])[[1L]] else "", "")
for (x in as.list(e[match("sessions_n", name):match("exp", name)])) {
  if (!(is.call(x) && identical(x[[1L]], as.name("on.exit")))) eval(x)
}
ns <- asNamespace("ledgr")
cat("features declared:", length(exp$features), " risk chain default:",
    identical(ns$ledgr_risk_chain_hash(ledgr_risk_none()), ns$ledgr_risk_chain_hash(exp$risk_chain)), "\n")
cat("feature_set_hash(empty)", ns$ledgr_feature_set_hash(character()), "\n")
cat("risk_chain_hash(none)  ", ns$ledgr_risk_chain_hash(ledgr_risk_none()), "\n")
for (i in c(FALSE, TRUE)) {
  p <- c(list(rebalance_at = rebalance_at, interrupt_at = interrupt_at), interrupt = i)
  if (exists("ledgr_strategy_params_info", ns, inherits = FALSE)) {
    info <- tryCatch(ns$ledgr_strategy_params_info(p), error = function(e) NULL)
    cat("text rule, interrupt", i, if (is.null(info)) "refused" else info$hash, "\n")
  }
  if (exists("ledgr_parameter_hash", ns, inherits = FALSE)) {
    v <- ns$ledgr_parameter_value(p, "strategy") # the run path's admission step
    cat("typed rule, interrupt", i, ns$ledgr_parameter_hash(v, "strategy"), "\n")
  }
}
cat("snapshot_hash", lwreg_snapshot_info(snapshot)$snapshot_hash, "\n")
ledgr_snapshot_close(snapshot)
