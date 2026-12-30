# Rscript --vanilla cut56_preflight.R <library> <protocol-folder>
a <- commandArgs(TRUE)
stopifnot(length(a) == 2L)
suppressPackageStartupMessages(library(ledgr, lib.loc = a[[1L]]))
e <- new.env()
sys.source(file.path(a[[2L]], "workloads.R"), e)
root <- e$assembly_preflight(e$assembly_build())
cat("PASS installed-package preflight", e$assembly_build(), root, "\n")
