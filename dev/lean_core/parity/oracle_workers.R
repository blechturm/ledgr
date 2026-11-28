# The worker-origin check of the candidate runner (interface Section 19.14,
# switch obligation 1; LDG-3292 O1): every sweep candidate a mirai worker
# evaluates reports the worker's ledgr origin and debug mode with its result,
# and each must equal the parent's installed library and debug mode.
#
# oracle_candidate.R sources this file after the workload definitions. It
# replaces, for the whole run, the parent's
# ledgr_sweep_eval_candidate_tasks_parallel (R/sweep.R, the one call site of
# parallel candidate evaluation) with a wrapper that passes the original its
# own `submit` and `value`: submit sends each task to a worker as the default
# does and returns, beside the task's result, the worker's
# getNamespaceInfo("ledgr", "path"), .ledgr_debug and process id; value
# records that origin and hands the original the unchanged result. The
# candidate tables are therefore unaffected.
#
# Per workload (o1w_begin(), o1w_end()) the runner records the parallel calls,
# submitted and valued tasks, distinct worker processes, and a verdict: FAIL
# when a valued task lacks an origin, a worker's origin is not the parent's
# library or its debug mode not the parent's, or a parallel call valued no
# task. Workloads without workers record nothing and are not listed.
#
# --workers-control=<name> (oracle_workers_controls only): origin_value (the
# first recorded origin is replaced by another path), debug_value (the first
# recorded debug mode is flipped), other_lib (workers are started with
# C:/Users/maxth/ledgr-wt/cut28-lib-o1 first on their library path, so they
# load another installed ledgr).

o1w_control <- arg("workers-control", "")
if (!o1w_control %in% c("", "origin_value", "debug_value", "other_lib", "record_dropped", "record_duplicated", "fold_unobserved")) stop("unknown --workers-control: ", o1w_control, call. = FALSE)
o1w <- new.env(parent = emptyenv())
o1w_reset <- function() {
  o1w$calls <- 0L; o1w$submitted <- 0L; o1w$valued <- 0L; o1w$origins <- list(); o1w$problems <- character()
  o1w$reached <- FALSE; o1w$dropped <- FALSE
  o1w$parent_entries <- 0L
}
o1w_reset()
o1w_parent <- list(path = origin, debug = debug)
# Parent fold entries (item 5): the installed seat, counted. An observed
# workload's probe seat replaces it for that workload and counts its own
# entries (points_debug<d>.csv); the runner adds the two.
local({
  seat <- get("ledgr_fold_envelope", envir = ns)
  counted <- function(execution, output_handler) { o1w$parent_entries <- o1w$parent_entries + 1L; seat(execution, output_handler) }
  unlockBinding("ledgr_fold_envelope", ns); assign("ledgr_fold_envelope", counted, envir = ns); lockBinding("ledgr_fold_envelope", ns)
})

local({
  inner <- get("ledgr_sweep_eval_candidate_tasks_parallel", envir = ns)
  mirai_fn <- getExportedValue("mirai", "mirai")
  wrapper <- function(tasks, workers, submit = NULL, value = NULL, ...) {
    if (!is.null(submit) || !is.null(value)) stop("o1w: a caller passed its own submit or value", call. = FALSE)
    o1w$calls <- o1w$calls + 1L
    submit <- function(task) {
      o1w$submitted <- o1w$submitted + 1L
      # O6: an installed mutation is bound in the worker too, before its task,
      # and the worker reports whether its marker ran (o6_mutate.R).
      mut <- if (exists("o6_installed", envir = globalenv())) get("o6_installed", envir = globalenv()) else list()
      mirai_fn({
        wns <- asNamespace("ledgr")
        if (length(mut)) {
          if (exists(".o6_reached", envir = .GlobalEnv, inherits = FALSE)) rm(".o6_reached", envir = .GlobalEnv)
          bind(mut, wns)
        }
        entered <- 0L
        seat <- get("ledgr_fold_envelope", envir = wns)
        counted <- function(execution, output_handler) { entered <<- entered + 1L; seat(execution, output_handler) }
        unlockBinding("ledgr_fold_envelope", wns); assign("ledgr_fold_envelope", counted, envir = wns); lockBinding("ledgr_fold_envelope", wns)
        # Persistent writes (item 5): every DuckDB backend bridge (rapi_*,
        # through which every DBI statement, registration and relation
        # passes) and the package writer are counted while the task runs.
        dns <- asNamespace("duckdb"); store <- character(); olds <- list()
        watch <- function(home, nm, label) {
          f <- get(nm, envir = home); olds[[label]] <<- list(home = home, nm = nm, f = f)
          g <- function(...) { store <<- c(store, label); f(...) }
          unlockBinding(nm, home); assign(nm, g, envir = home); lockBinding(nm, home)
        }
        for (nm in grep("^rapi_", ls(dns), value = TRUE)) watch(dns, nm, paste0("duckdb:::", nm))
        watch(wns, "ledgr_store_append", "ledgr:::ledgr_store_append")
        result <- tryCatch(get("ledgr_sweep_worker_eval_candidate_task", envir = wns)(task),
          finally = {
            unlockBinding("ledgr_fold_envelope", wns); assign("ledgr_fold_envelope", seat, envir = wns); lockBinding("ledgr_fold_envelope", wns)
            for (o in olds) { unlockBinding(o$nm, o$home); assign(o$nm, o$f, envir = o$home); lockBinding(o$nm, o$home) }
          })
        list(o1w_result = result, o1w_origin = list(path = normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/"),
          debug = isTRUE(get(".ledgr_debug", envir = wns)), pid = Sys.getpid(), fold_entries = entered,
          store_calls = unique(store), reached = exists(".o6_reached", envir = .GlobalEnv, inherits = FALSE)))
      }, task = task, mut = mut, bind = o6_bind)
    }
    value <- function(promise) {
      r <- promise[]
      o1w$valued <- o1w$valued + 1L
      if (inherits(r, "errorValue") || !is.list(r) || is.null(r$o1w_origin)) {
        o1w$problems <- c(o1w$problems, "a valued task returned no worker origin")
        return(r)
      }
      o <- r$o1w_origin
      if (length(o1w$origins) == 0L && identical(o1w_control, "origin_value")) o$path <- "C:/elsewhere/ledgr"
      if (length(o1w$origins) == 0L && identical(o1w_control, "debug_value")) o$debug <- !o$debug
      if (length(o1w$origins) == 0L && identical(o1w_control, "fold_unobserved")) o$fold_entries <- NULL
      if (isTRUE(o$reached)) o1w$reached <- TRUE
      if (identical(o1w_control, "record_dropped") && length(o1w$origins) == 0L && !isTRUE(o1w$dropped)) { o1w$dropped <- TRUE; return(r$o1w_result) }
      o1w$origins[[length(o1w$origins) + 1L]] <- o
      if (identical(o1w_control, "record_duplicated") && length(o1w$origins) == 1L) o1w$origins[[2L]] <- o
      r$o1w_result
    }
    before <- o1w$valued
    out <- inner(tasks, workers, submit, value, ...)
    if (length(tasks) > 0L && o1w$valued == before) o1w$problems <- c(o1w$problems, "a parallel call valued no task")
    out
  }
  unlockBinding("ledgr_sweep_eval_candidate_tasks_parallel", ns)
  assign("ledgr_sweep_eval_candidate_tasks_parallel", wrapper, envir = ns)
  lockBinding("ledgr_sweep_eval_candidate_tasks_parallel", ns)
  if (identical(o1w_control, "other_lib")) {
    load_inner <- get("ledgr_parallel_ledgr_load_expr", envir = ns)
    unlockBinding("ledgr_parallel_ledgr_load_expr", ns)
    assign("ledgr_parallel_ledgr_load_expr", function(source_path) {
      e <- load_inner(source_path)
      e[[2L]][[3L]] <- c("C:/Users/maxth/ledgr-wt/cut28-lib-o1", e[[2L]][[3L]])
      e
    }, envir = ns)
    lockBinding("ledgr_parallel_ledgr_load_expr", ns)
  }
})

o1w_begin <- function() o1w_reset()
o1w_end <- function(id) {
  if (o1w$calls == 0L) return(NULL)
  p <- o1w$problems
  paths <- vapply(o1w$origins, function(o) o$path, "")
  dbg <- vapply(o1w$origins, function(o) isTRUE(o$debug), logical(1L))
  pids <- vapply(o1w$origins, function(o) as.integer(o$pid), integer(1L))
  if (length(o1w$origins) != o1w$valued) p <- c(p, "valued tasks and worker origins differ in number")
  if (any(paths != o1w_parent$path)) p <- c(p, sprintf("a worker's ledgr origin is %s, not the parent's %s",
                                                     paste(unique(paths[paths != o1w_parent$path]), collapse = ", "), o1w_parent$path))
  if (any(dbg != o1w_parent$debug)) p <- c(p, sprintf("a worker's debug mode is not the parent's (%s)", o1w_parent$debug))
  if (any(pids == Sys.getpid())) p <- c(p, "a task ran in the parent process")
  entries <- vapply(o1w$origins, function(o) as.integer(o$fold_entries %||% NA_integer_), integer(1L))
  if (anyNA(entries)) p <- c(p, "a worker task reported no fold-entry count")
  if (length(entries) && sum(entries, na.rm = TRUE) == 0L) p <- c(p, "no worker task entered the fold")
  store <- unique(unlist(lapply(o1w$origins, function(o) o$store_calls)))
  if (length(store)) p <- c(p, sprintf("a worker made store calls while its task ran: %s", paste(store, collapse = ", ")))
  data.frame(workload = id, debug = o1w_parent$debug, parallel_calls = o1w$calls, submitted = o1w$submitted,
    valued = o1w$valued, workers_seen = length(unique(pids)), worker_fold_entries = sum(entries, na.rm = TRUE),
    tasks_without_fold = sum(entries == 0L, na.rm = TRUE), worker_store_calls = paste(store, collapse = "; "), origins = paste(unique(paths), collapse = "; "),
    verdict = if (length(p)) "FAIL" else "OK", problems = paste(unique(p), collapse = "; "), stringsAsFactors = FALSE)
}
