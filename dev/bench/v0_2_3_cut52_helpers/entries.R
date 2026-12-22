# WS86. Trace installed entry points outside timing in disposable processes.
library(ledgr)
ns <- asNamespace("ledgr")
px <- as.numeric(10:18)
bars <- data.frame(instrument_id = "AAA", ts_utc = ledgr_utc("2020-01-01 16:00:00") + 86400 * 0:8,
                   open = px, high = px, low = px, close = px, volume = 10000)
s <- ledgr_snapshot_from_df(bars, snapshot_id = "fixture", db_path = tempfile(fileext = ".duckdb"))
names <- c("strategy_prepare_definition", "strategy_parse_definition", "strategy_identity",
           "strategy_check", "strategy_requirements", "sweep_candidate_execution")
counts <- setNames(integer(length(names)), names)
for (name in names) {
  hook <- substitute(counts[label] <<- counts[label] + 1L, list(label = name))
  invisible(trace(paste0("ledgr_", name), hook, where = ns, print = FALSE))
}
ex <- ledgr_experiment(s, function(ctx, params) c(AAA = dplyr::lag(c(1, 2))[2]),
                       opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
check <- function(expected) {
  print(counts)
  stopifnot(all(counts == expected))
  counts[] <<- 0L
}
check(c(1,1,1,0,1,0))
for (n in c(1,8)) {
  z <- ledgr_sweep(ex, data.frame(index = seq_len(n)))
  stopifnot(all(z$final_equity == 1007))
  check(c(0,0,0,1,1,n))
}
for (i in 1:2) {
  close(ledgr_run(ex, run_id = "same"))
  check(c(0,0,0,1,1,0))
}
# Inject a changed version at the dependency boundary on ONE daemon.
# Worker files are proof of entry, even for a failed sweep.
path <- tempfile()
dir.create(path)
watch <- function(invariant, identity, workers) {
  pids <- unlist(mirai::everywhere(Sys.getpid(), .min = workers)[])
  stopifnot(length(unique(pids)) == workers)
  p <- if (changed) pids[[1L]] else 0L
  ready <- mirai::everywhere({
    ns <- asNamespace("ledgr")
    log_event <- function(entry) {
      cat(entry, "\n", sep = "", file = file.path(folder, as.character(Sys.getpid())), append = TRUE)
    }
    for (name in c("strategy_requirements", "strategy_parse_definition", "strategy_identity",
                   "strategy_check", "sweep_candidate_execution")) {
      hook <- substitute({
        LOG(LABEL)
        if (LABEL == "strategy_requirements" && Sys.getpid() == PID) recorded$dplyr <- "0.0.0"
      }, list(LOG = log_event, LABEL = name, PID = fault))
      invisible(trace(paste0("ledgr_", name), hook, where = ns, print = FALSE))
    }
    TRUE
  }, folder = path, fault = p, .min = workers)
  stopifnot(all(unlist(ready[])))
  stage(invariant, identity, workers)
}
stage <- get("ledgr_parallel_mirai_stage_history", ns)
unlockBinding("ledgr_parallel_mirai_stage_history", ns)
assign("ledgr_parallel_mirai_stage_history", watch, ns)
lockBinding("ledgr_parallel_mirai_stage_history", ns)
for (n in c(2,8,0)) {
  changed <- n == 0
  path <- tempfile()
  dir.create(path)
  result <- tryCatch(ledgr_sweep(ex, data.frame(index = seq_len(max(n, 2))), workers = 2L), error = identity)
  if (changed) {
    print(result)
    stopifnot(inherits(result, "ledgr_parallel_worker_failed"),
              grepl("dplyr 0.0.0", conditionMessage(result), fixed = TRUE))
  } else {
    if (inherits(result, "error")) stop(result)
    stopifnot(nrow(result) == n, all(result$final_equity == 1007))
  }
  check(c(0,0,0,1,1,0))
  reports <- lapply(list.files(path, full.names = TRUE), readLines)
  print(reports)
  stopifnot(length(reports) == 2, all(vapply(reports, function(x) {
    identical(x[1:2], c("strategy_check", "strategy_requirements")) &&
      all(x[-(1:2)] == "sweep_candidate_execution")
  }, logical(1))), sum(lengths(reports)) == n + 4)
}
ledgr_snapshot_close(s)
cat("ENTRY COUNTS PASS\n")
