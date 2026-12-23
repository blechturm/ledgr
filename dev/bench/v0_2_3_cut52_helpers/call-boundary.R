# WS90 attribution only. One fresh installed process per arm and shape.
# Mirror measure.R's workload scope. Ignore all elapsed times under trace.
library(ledgr)
compiled <- function(f) {
  tryCatch({invisible(capture.output(compiler::disassemble(f))); TRUE},
           error = function(e) FALSE)
}
observe <- function(f) {
  calls <<- calls + 1L
  if (calls %in% checkpoints) {
    cat("call", calls, "compiled", compiled(f), "global",
        identical(environment(f), globalenv()), "locked",
        environmentIsLocked(environment(f)), "\n")
  }
}
measure_boundary <- function(shape) {
  workloads <- new.env()
  sys.source("dev/bench/timing/protocols/cut52-helpers-1/workloads.R", envir = workloads)
  work <- tempfile()
  stopifnot(dir.create(work))
  ns <- asNamespace("ledgr")
  invisible(trace("ledgr_call_strategy_fn", where = ns, print = FALSE,
                  tracer = quote(observe(fn))))
  on.exit(untrace("ledgr_call_strategy_fn", where = ns))
  get("cut52", envir = workloads, inherits = FALSE)(
    list(shape = shape, op = "run", n = 1L), work)$work
}
shape <- commandArgs(TRUE)[[1L]]
calls <- 0L
n <- switch(shape, "10x7200" = 7200L, "500x1260" = 1260L, 252L)
checkpoints <- c(1L, 25L, n, n + 1L, n + 25L, 2L * n)
cat(readLines(file.path(dirname(getNamespaceInfo("ledgr", "path")), "timing_arm.txt")),
    shape, "\n")
result <- measure_boundary(shape)
cat("calls", calls, "work", result, "\n")
stopifnot(calls == if (shape %in% c("transition", "schur")) 2L * n else n)
