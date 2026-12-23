# Unscored attribution only. See memory-diagnosis.md. Run from a neutral
# directory with four args: arm library, build state, stage, new private dir.
# Use the matching private WS90 worker without changing it or its stores.
args <- commandArgs(TRUE)
stopifnot(length(args) == 4L, basename(dirname(args[1L])) %in% c("base", "final"),
          !file.exists(args[4L]), capabilities("profmem"))
here <- normalizePath(Sys.getenv("H1_DIAG_WORKER_DIR"), winslash = "/", mustWork = TRUE)
worker <- readLines(file.path(here, "h1_worker.R"), warn = FALSE)
pos <- function(prefix) {
  k <- which(startsWith(worker, prefix))
  stopifnot(length(k) == 1L)
  k
}
worker[pos("here <- ")] <- "" # Use the original common.R, not this script's parent.
# Run this closure in each process. Observation only, no forced collection.
attach_memory <- function(folder, child) {
  ns <- asNamespace("ledgr")
  path <- file.path(folder, paste0(if (child) "child-" else "parent-", Sys.getpid()))
  observe <- function(tag) {
    mem <- ps::ps_memory_info()
    cat(sprintf("%.6f,%s,%.0f,%.0f\n", as.numeric(Sys.time()), tag,
                mem[["pagefile"]], mem[["peak_pagefile"]]),
        file = paste0(path, ".csv"), append = TRUE)
  }
  observe("start")
  targets <- if (child) {
    c("history_worker_stage", "sweep_worker_eval_candidate_task", "fold_envelope")
  } else {
    c("snapshot_open", "experiment", "run", "run_registration", "prepare_bars",
      "hydrate", "fold_envelope", "run_finalize", "results", "sweep",
      "sweep_stage_history_tasks", "parallel_mirai_stage_history",
      "sweep_eval_candidate_tasks_parallel", "parallel_mirai_stop")
  }
  for (target in targets) {
    name <- paste0("ledgr_", target)
    before <- substitute(fn(event), list(fn = observe, event = paste0("+", target)))
    after <- substitute(fn(event), list(fn = observe, event = paste0("-", target)))
    invisible(trace(name, tracer = before, exit = after, print = FALSE, where = ns))
  }
  Rprofmem(paste0(path, ".alloc"), threshold = 4 * 1024^2)
  TRUE
}
start_memory <- function() {
  attach_memory(out_dir, FALSE)
  if (stage == "sweep") {
    # Install observers after normal worker checks and before transmission.
    start_children <- function() {
      check <- mirai::everywhere({
        install_observer(destination, TRUE)
      }, install_observer = attach_memory, destination = out_dir, .min = 2L)
      ok <- check[]
      stopifnot(length(ok) == 2L, all(vapply(ok, identical, TRUE, TRUE)))
    }
    invisible(trace("ledgr_parallel_worker_setup", exit = as.call(list(start_children)),
                    where = asNamespace("ledgr"), print = FALSE))
  }
}
worker <- append(worker, "start_memory()", after = pos("refuse_source_tree_workers()"))
eval(parse(text = worker), envir = globalenv())
Rprofmem(NULL)
# Compare all original summary fields except time and the ambient power plan.
arm <- switch(basename(dirname(args[1L])), base = "base", final = "candidate", stop("Unknown arm"))
ref <- file.path(dirname(here), "records", arm, stage, "r1", "summary.csv")
expected <- read.csv(ref, colClasses = "character")
actual <- read.csv(file.path(out_dir, "summary.csv"), colClasses = "character")
rows <- !expected$key %in% c("elapsed_s", "power_plan")
stopifnot(identical(actual$key, expected$key), identical(actual[rows, ], expected[rows, ]))
cat("Matched reference summary.\n")
