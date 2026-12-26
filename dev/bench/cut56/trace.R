# Isolated diagnostic only. Never source this from a measured process.
library(ledgr)
args <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
source(file.path(here, "../timing/protocols/cut56-assembly/workloads.R"))
arm <- args[1]
kind <- args[2]
stopifnot(!ledgr:::.ledgr_debug, arm %in% c("base","candidate"))
phase <- function(label) {
  mem <- ps::ps_memory_info()[c("wset","pagefile","peak_wset","peak_pagefile")]
  cat(arm, kind, label, sprintf("%.0f",mem), "\n")
}
impl <- ledgr:::ledgr_sweep_impl
code <- as.list(body(impl))
at <- which(vapply(code, function(x) is.call(x) && identical(x[[1]], quote(`<-`)) &&
                    identical(x[[2]], quote(out)), logical(1)))
stopifnot(length(at) == 1L)
code <- append(code, list(substitute(W("bound"), list(W = phase))), at)
code <- append(code, list(substitute(W("before_bind"), list(W = phase))), at-1L)
body(impl) <- as.call(code)
assignInNamespace("ledgr_sweep_impl", impl, ns = "ledgr")
s <- assembly_snapshot(kind,tempfile(fileext = ".duckdb"))
v <- assembly_run(s,kind)
cat(assembly_check(v,kind),"\n")
ledgr_snapshot_close(s)
