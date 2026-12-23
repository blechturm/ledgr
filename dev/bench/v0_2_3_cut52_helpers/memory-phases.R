# Unscored W1 observation. Keep prior allocation profile and official worker intact.
args <- commandArgs(TRUE)
arm <- basename(dirname(args[1L]))
stopifnot(length(args) == 4L, arm %in% c("base","final","current"), !file.exists(args[4L]))
here <- normalizePath(Sys.getenv("H1_DIAG_WORKER_DIR"), winslash = "/", mustWork = TRUE)
worker <- readLines(file.path(here, "h1_worker.R"), warn = FALSE)
pos <- function(prefix) {
  k <- which(startsWith(worker, prefix))
  stopifnot(length(k) == 1L)
  k
}
worker[pos("here <- ")] <- ""
observe <- function(folder, child, sweep, library_path) {
  ns <- asNamespace("ledgr")
  stopifnot(identical(getNamespaceInfo(ns, "path"), library_path), !get(".ledgr_debug",ns))
  path <- file.path(folder, paste0(if (child) "child-" else "parent-", Sys.getpid(), ".events"))
  mark <- function(tag) cat(sprintf("%.6f,%s\n", as.numeric(Sys.time()),tag), file=path, append=TRUE)
  mark("start")
  hook <- function(name, where=ns) {
    before <- substitute(fn(event), list(fn=mark,event=paste0("+",name)))
    after <- substitute(fn(event), list(fn=mark,event=paste0("-",name)))
    if (name == "ledgr_diagnostic_validate_run" && Sys.getenv("LEDGR_MEMORY_DETAIL") == "1") {
      before <- substitute({
        stopifnot(!file.exists(out))
        utils::Rprofmem(out, threshold=0)
        fn(event)
      }, list(fn=mark, event=paste0("+",name), out=file.path(folder, "validation.alloc")))
      after <- substitute({
        fn(event)
        utils::Rprofmem(NULL)
      }, list(fn=mark, event=paste0("-",name)))
    }
    if (name == "ledgr_run" && Sys.getenv("LEDGR_MEMORY_DETAIL") == "heap") {
      before <- substitute({
        utils::Rprof(out, interval=.01, memory.profiling=TRUE, gc.profiling=TRUE)
        fn(event)
      }, list(fn=mark, event=paste0("+",name), out=file.path(folder, "run.prof")))
      after <- substitute({
        fn(event)
        utils::Rprof(NULL)
      }, list(fn=mark, event=paste0("-",name)))
    }
    if (name == "ledgr_diagnostic_db_get_query" && Sys.getenv("LEDGR_MEMORY_DETAIL") == "sql") {
      # Scratch database only. Switch on DuckDB's profiler for the final coverage query.
      before <- substitute({
        profile_axis <- grepl(" AS extent",statement,fixed=TRUE) &&
                        grepl(" AS closes",statement,fixed=TRUE)
        if (profile_axis) {
          stopifnot(!file.exists(out))
          utils::write.csv(DBI::dbGetQuery(con, "SELECT * FROM duckdb_memory()"), pre, row.names=FALSE)
          DBI::dbExecute(con, "PRAGMA enable_profiling='json'")
          DBI::dbExecute(con, paste("SET profiling_output =", DBI::dbQuoteString(con,out)))
        }
        fn(event)
      }, list(fn=mark, event=paste0("+",name), out=file.path(folder, "axis.json"),
              pre=file.path(folder,"before.csv")))
      after <- substitute({
        fn(event)
        if (profile_axis) {
          DBI::dbExecute(con, "PRAGMA disable_profiling")
          utils::write.csv(DBI::dbGetQuery(con, "SELECT * FROM duckdb_memory()"), post, row.names=FALSE)
        }
      }, list(fn=mark, event=paste0("-",name), post=file.path(folder,"after.csv")))
    }
    invisible(trace(name, tracer=before, exit=after, print=FALSE, where=where))
  }
  targets <- if (child) {
    c("history_worker_stage","sweep_worker_eval_candidate_task","fold_envelope")
  } else {
    c("snapshot_open","experiment","hydrate", if (sweep)
      c("sweep","sweep_stage_history_tasks","parallel_mirai_stage_history",
        "sweep_eval_candidate_tasks_parallel","parallel_mirai_stop") else
      c("run","fold_envelope","fold_diagnostic_writer","diagnostic_require_coverage",
        "diagnostic_validate_run","diagnostic_db_get_query","run_finalize","results"))
  }
  for (target in targets) hook(paste0("ledgr_",target))
  if (sweep && !child) hook("do_mirai", asNamespace("mirai"))
  TRUE
}
start_memory <- function() {
  path <- getNamespaceInfo("ledgr","path")
  observe(out_dir, FALSE, stage == "sweep", path)
  if (stage == "sweep") {
    register <- function() {
      check <- mirai::everywhere({
        install(destination, TRUE, TRUE, origin)
      }, install=observe, destination=out_dir, origin=path, .min=2L)[]
      stopifnot(length(check)==2L, all(vapply(check, identical, TRUE, TRUE)))
    }
    invisible(trace("ledgr_parallel_worker_setup", exit=as.call(list(register)),
                    where=asNamespace("ledgr"), print=FALSE))
  }
}
worker <- append(worker, "start_memory()", after=pos("refuse_source_tree_workers()"))
eval(parse(text=worker), envir=globalenv())
ref <- file.path(dirname(here),"records",if (arm=="base") "base" else "candidate",stage,"r1","summary.csv")
expected <- read.csv(ref,colClasses="character")
actual <- read.csv(file.path(out_dir,"summary.csv"),colClasses="character")
exclude <- c("power_plan","elapsed_s")
if (arm=="current") {
  stopifnot(actual$value[actual$key=="ledgr_lib_commit"]=="e4c46f115142052c7a0075b218213e6c25598474")
  exclude <- c(exclude, "ledgr_lib_commit","staged_invariant_bytes")
}
use <- !expected$key %in% exclude
stopifnot(identical(actual$key,expected$key),identical(actual[use,],expected[use,]))
cat("Matched reference summary.\n")
