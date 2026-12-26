# Reproduce the reviewer's multi-part condition on either installed build.
library(ledgr)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "../timing/protocols/cut56-assembly/workloads.R"))
s <- assembly_snapshot("sweep",tempfile(fileext = ".duckdb"))
ex <- ledgr_experiment(s,function(ctx,params) {
  if (params$n == 2L) stop(structure(list(message = c("first","second"),call = NULL),
                                     class = c("custom_error","error","condition")))
  ctx$flat()
}, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
for (g in list(1:3,2L,2:3)) {
  sw <- ledgr_sweep(ex,ledgr_strategy_grid(n = g),seed = 12L)
  msg <- sw$error_msg[g == 2L]
  stopifnot(all(lengths(sw) == length(g)), nrow(sw) == length(g),
            identical(sw$status, ifelse(g == 2L,"FAILED","DONE")),
            length(msg) == 1L, grepl("first",msg), grepl("second",msg))
  cat(digest::digest(list(sw$status,sw$error_class,sw$error_msg),algo = "sha256"),"\n")
}
ledgr_snapshot_close(s)
