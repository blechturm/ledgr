# WS11b surfaces, E3: replay the private crypto adapter script unchanged, with
# the two readers retired in Cut 58 mapped to their public replacements.
#
#   Rscript e3_crypto_shim.R <lib> <new-out-dir> <private crypto replay script>
#
# The private script stays unmodified; it prints counts and a verdict only.
# The shims are the documented Cut 58 replacements (NEWS 0.3.0 and the
# inspection RFC Section 11): summary(bt, what = "completion" / "actions").
args <- commandArgs(TRUE)
stopifnot(length(args) == 3L)
lib <- args[[1]]; out <- args[[2]]; script <- args[[3]]
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ledgr_run_completion <- function(bt) summary(bt, what = "completion")
ledgr_corporate_action_summary <- function(bt) summary(bt, what = "actions")
commandArgs <- function(trailingOnly = FALSE) c(lib, out)
source(script, local = FALSE, echo = FALSE)
