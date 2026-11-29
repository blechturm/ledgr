# Untimed work-string smoke for cut28-switch-1 (no timing is read).
# Usage: Rscript smoke.R <lib> <overlay dir> <arm base|candidate> <out csv> <shapes comma list>
a <- commandArgs(trailingOnly = TRUE)
lib <- a[[1]]; overlay <- a[[2]]; arm <- a[[3]]; out <- a[[4]]; shapes <- strsplit(a[[5]], ",")[[1]]
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
stopifnot(identical(tolower(dirname(normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/"))),
  tolower(normalizePath(lib, winslash = "/"))))
w <- new.env()
sys.source("C:/Users/maxth/ledgr-wt/cut28-switch/dev/bench/timing/protocols/cut28-switch-1/workloads.R", envir = w)
rows <- list()
for (s in shapes) {
  d <- tempfile("smoke_"); dir.create(d)
  r <- tryCatch(w$cut28_switch(list(shape = s, .overlay = overlay, .arm = arm), d),
    error = function(e) list(work = paste("ERROR:", conditionMessage(e)), seconds = c(run = NA, fold = NA)))
  unlink(d, recursive = TRUE)
  rows[[s]] <- data.frame(lib = lib, arm = arm, overlay = overlay, shape = s, work = r$work, stringsAsFactors = FALSE)
  message(s, " ", r$work)
}
utils::write.csv(do.call(rbind, rows), out, row.names = FALSE)
