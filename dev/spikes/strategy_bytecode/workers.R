source(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1])), "common.R"))
author()
s <- snapshot(file.path(folder,"parallel.duckdb"))
ex <- do.call(ledgr_experiment, setup(s, "script"))
# Install a self-contained observer in each daemon before it receives the staged input.
install <- function(folder, path, stamp) {
  ns <- asNamespace("ledgr")
  stopifnot(identical(getNamespaceInfo(ns, "path"), path),
            identical(readLines(file.path(dirname(path), "timing_arm.txt"))[1], stamp))
  out <- file.path(folder, paste0("daemon-", Sys.getpid()))
  n <- 0L
  watch <- function(f) {
    n <<- n + 1L
    if (n %% 70L %in% c(1L, 25L, 0L)) {
      state <- tryCatch({invisible(capture.output(compiler::disassemble(f)));TRUE},
                        error = function(e) FALSE)
      cat(n, state, length(serialize(f, NULL)), "\n", file = out, append = TRUE)
    }
  }
  invisible(trace("ledgr_call_strategy_fn", where = ns, print = FALSE,
                  tracer = substitute(observer(fn), list(observer = watch))))
  TRUE
}
start <- function() {
  replies <- mirai::everywhere({
    observer(destination, package_path, arm_stamp)
  }, observer = install, destination = folder, package_path = getNamespaceInfo(ns, "path"),
  arm_stamp = pins[[arm]], .min = 2L)[]
  stopifnot(length(replies) == 2L, all(vapply(replies, identical, TRUE, TRUE)))
}
invisible(trace("ledgr_parallel_mirai_stage_history", where = ns, print = FALSE,
                tracer = quote(start())))
sw <- ledgr_sweep(ex, data.frame(goal = 1:4), workers = 2L, seed = 42L, stop_on_error = TRUE)
paths <- list.files(folder, pattern = "^daemon-", full.names = TRUE)
stopifnot(length(paths)==2L)
observations <- lapply(paths, function(file) {
  x <- read.table(file, col.names = c("call", "compiled", "bytes"))
  stopifnot(identical(x$call, sort(outer(c(1L,25L,70L), seq.int(0L,max(x$call)-70L,70L), "+"))),
            length(unique(x$compiled)) == 1L, length(unique(x$bytes)) == 1L)
  x
})
stopifnot(sum(vapply(observations,nrow,integer(1))) == 12L)
obs <- do.call(rbind,observations)
out <- data.frame(arm, daemons = length(paths), candidates = nrow(sw),
                  first = all(obs$compiled[obs$call == 1L]), compiled_samples = sum(obs$compiled),
                  samples = nrow(obs), closure_bytes = unique(obs$bytes),
                  staged_object_bytes = attr(sw, "staged_invariant_bytes"),
                  identity = attr(sw, "strategy_hash"), work = w$cut52_hash(sweep_work(sw)))
print(out)
write.csv(out, file.path(folder,"workers.csv"),row.names = FALSE)
ledgr_snapshot_close(s)
