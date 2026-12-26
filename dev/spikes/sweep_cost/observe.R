# Process-local diagnostics. Time the unmodified functions with their actual promises.
stopifnot(mode == "trace")
ns <- asNamespace("ledgr")
events <- list()
times <- numeric()
counts <- integer()
watch <- function(label) {
  events[[length(events)+1L]] <<- data.frame(arm, kind, n, rep = argv[5], label,
    elapsed = proc.time()[3], t(mem()), t(times), check.names = FALSE)
}
observe <- function(name, id) {
  f <- get(name, ns)
  times[id] <<- 0
  counts[id] <<- 0L
  fn <- function(...) {
    if (arm == "C" && id == "row" && counts[[id]] < 6L)
      saveRDS(list(...), file.path(out, paste0(kind, "-", counts[[id]], ".rds")))
    t0 <- Sys.time()
    value <- f(...)
    times[id] <<- times[[id]] + (as.double(Sys.time()) - as.double(t0))
    counts[id] <<- counts[[id]] + 1L
    if (id == "row" && counts[[id]] %% n %in% c(1L,n/4L,n/2L,3*n/4L,0L))
      watch(paste("row", counts[[id]]))
    value
  }
  assignInNamespace(name, fn, ns = "ledgr")
}
observe("ledgr_sweep_row", "row")
observe("ledgr_execute_fold", "fold")
observe(if (arm == "B") "ledgr_completion_json" else "ledgr_evaluation_completion", "completion")
impl <- get("ledgr_sweep_impl", ns)
code <- as.list(body(impl))
locate <- function(name) {
  at <- which(vapply(code, function(x) is.call(x) && identical(x[[1]], as.name("<-")) &&
                       identical(x[[2]], as.name(name)), logical(1)))
  stopifnot(length(at) == 1L)
  at
}
at <- locate("out")
code <- append(code, list(substitute(W("bound"), list(W = watch))), at)
code <- append(code, list(substitute(W("before_bind"), list(W = watch))), at-1L)
code <- append(code, list(substitute(W("before_tasks"), list(W = watch))), locate("results")-1L)
body(impl) <- as.call(code)
assignInNamespace("ledgr_sweep_impl", impl, ns = "ledgr")
profile <- tempfile()
finish <- function() {
  Rprof(NULL)
  watch("end")
  write.csv(do.call(rbind, events), dest("events"), row.names = FALSE)
  samples <- readLines(profile)[-1L]
  stage <- rep("other", length(samples))
  for (fn in c("ledgr_sweep_impl","ledgr_sweep_run_candidate","ledgr_execute_fold",
               "ledgr_sweep_row","ledgr_add_completion_columns","ledgr_completion_json",
               "ledgr_evaluation_completion")) {
    stage[grepl(paste0('"',fn,'"'), samples, fixed = TRUE)] <- fn
  }
  write.csv(data.frame(arm, kind, n, rep = argv[5], as.data.frame(table(stage))),
            dest("samples"), row.names = FALSE)
}
Rprof(profile, gc.profiling = TRUE, interval = .01)
