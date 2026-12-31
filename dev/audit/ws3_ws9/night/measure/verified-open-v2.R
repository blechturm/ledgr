# Usage: Rscript --vanilla dev/audit/ws3_ws9/night/measure/verified-open-v2.R parent|check LIB COMMIT DUCKDB E:/SCRATCH
# Internal worker arguments append FIXTURE ORDER REP RESULT; trace is untimed.
a <- commandArgs(TRUE)
self <- sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE)[1L])
source(file.path(dirname(self), "common.R"))
stopifnot(length(a) >= 5L, a[1] %in% c("parent", "worker", "check"))
lib <- a[2]; commit <- a[3]; duckdb <- a[4]; out <- measure_scratch(a[5])
measure_build(lib, commit, duckdb)
jobs <- do.call(rbind, lapply(c(main = 7L, control = 2L, trace = 1L), function(n)
  expand.grid(fixture = c("tiny_bars", "tiny_facts"), repetition = seq_len(n), stringsAsFactors = FALSE)))
jobs$order <- rep(c("main", "control", "trace"), c(14L, 4L, 2L))
jobs$cell <- paste(jobs$fixture, jobs$order, sep = "-")
jobs$file <- paste0(jobs$cell, "-", jobs$repetition, ".rds")
results <- file.path(out, "results")
if (a[1] == "worker") {
  suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
  fixture <- a[6]; order <- a[7]; repetition <- as.integer(a[8]); result <- a[9]
  input <- read.csv(file.path(out, "fixtures", "inputs.csv"), stringsAsFactors = FALSE)
  input <- input[input$fixture == fixture, ]; stopifnot(nrow(input) == 1L)
  path <- paste0(result, ".duckdb"); stopifnot(!file.exists(path), file.copy(input$path, path))
  phase <- ""; sql <- list(); clocks <- list(); roots <- character(); closed <- 0; process <- data.frame(process = Sys.getpid(), process_created = as.numeric(ps::ps_create_time()))
  now <- function() if (order == "trace") 0 else as.numeric(Sys.time())
  close_snapshot <- function(s) {
    force(s); t <- now(); ledgr_snapshot_close(s); closed <<- closed + measure_elapsed(t, now(), order != "trace")
  }
  open_snapshot <- function() {
    s <- ledgr_snapshot_open(path, fixture, verify = TRUE)
    info <- ledgr_snapshot_info(s); stopifnot(isTRUE(info$verified_in_process))
    roots <<- c(roots, info$snapshot_hash); s
  }
  if (order == "trace") invisible(trace("dbGetQuery", where = asNamespace("DBI"), print = FALSE,
    tracer = quote({ .GlobalEnv$sql[[length(.GlobalEnv$sql) + 1L]] <- list(phase = .GlobalEnv$phase, statement = statement) })))
  strategy <- function(ctx, params) { target <- ctx$flat(); target[] <- 1; target }
  started <- now()
  for (phase in if (order == "control") c("forced", "first", "warm") else c("first", "warm", "forced")) {
    before_close <- closed; t <- now()
    if (phase == "first") s <- open_snapshot()
    if (phase == "warm") {
      exp <- ledgr_experiment(s, strategy, features = list(ledgr_ind_returns(2L)),
        opening = ledgr_opening(100000), cost_model = ledgr_cost_zero())
      bt <- ledgr_run(exp, run_id = "v2", seed = 420L)
      book <- lapply(c("fills", "ledger", "equity"), function(what) as.data.frame(ledgr_results(bt, what)))
      names(book) <- c("fills", "ledger", "equity")
      book <- lapply(book, function(x) x[setdiff(names(x), c("run_id", "event_id"))])
      book$cash <- book$equity[c("ts_utc", "cash")]
      book$holdings <- aggregate(position_delta ~ instrument_id, book$ledger, sum)
    }
    if (phase == "forced") for (i in seq_len(20L)) close_snapshot(open_snapshot())
    seconds <- measure_elapsed(t, now(), order != "trace")
    if (phase == "warm") { t <- now(); close(bt); closed <- closed + measure_elapsed(t, now(), order != "trace"); close_snapshot(s) }
    clocks[[phase]] <- data.frame(fixture, process, order, repetition, clock = phase,
      seconds, per_reopen = if (phase == "forced") seconds / 20 else NA_real_,
      close_seconds = if (phase == "first") NA_real_ else closed - before_close, build_commit = commit, duckdb_version = duckdb)
  }
  if (order == "trace") untrace("dbGetQuery", where = asNamespace("DBI"))
  saveRDS(list(fixture = fixture, process = process, order = order, repetition = repetition, roots = roots, book = book,
    rows = if (order != "trace") do.call(rbind, clocks) else NULL, sql = sql, worker_wall = measure_elapsed(started, now(), order != "trace")), result)
  quit()
}
if (a[1] == "parent") {
  stopifnot(!dir.exists(results), dir.create(results))
  built <- measure_worker("dev/bench/cut57/build-public.R", c(lib, file.path(out, "fixtures"), "tiny"),
    lib, commit, duckdb, file.path(out, "temp"), file.path(out, "builder.rds"))
  stopifnot(built$status == 0L)
  dispatch <- vector("list", nrow(jobs))
  for (j in seq_len(nrow(jobs))) {
    job <- jobs[j, ]; result <- file.path(results, job$file)
    run <- measure_worker(self, c("worker", lib, commit, duckdb, out, job$fixture, job$order, job$repetition, result),
      lib, commit, duckdb, file.path(out, "temp"), result)
    stopifnot(run$status == 0L, !is.null(run$result))
    dispatch[[j]] <- data.frame(cell = job$cell, repetition = job$repetition, status = run$status,
      wall_seconds = run$wall_seconds, worker_wall = run$result$worker_wall)
    write.csv(do.call(rbind, dispatch[seq_len(j)]), file.path(out, "dispatch.csv"), row.names = FALSE)
  }
  writeLines(as.character(built$wall_seconds), file.path(out, "builder-wall.txt"))
}
files <- measure_complete(jobs[c("cell", "repetition", "file")], results, verify_digest = FALSE)
observations <- lapply(files, readRDS)
for (z in observations) { stopifnot(identical(dim(z$process), c(1L, 2L)), identical(names(z$process), c("process", "process_created"))); if (z$order != "trace") stopifnot(all(z$rows$process == z$process$process), all(z$rows$process_created == z$process$process_created), identical(z$rows$clock,
  if (z$order == "control") c("forced", "first", "warm") else c("first", "warm", "forced"))) }
inputs <- read.csv(file.path(out, "fixtures", "inputs.csv"), stringsAsFactors = FALSE)
for (j in seq_len(nrow(jobs))) stopifnot(observations[[j]]$order == jobs$order[j],
  observations[[j]]$repetition == jobs$repetition[j], observations[[j]]$fixture == jobs$fixture[j])
for (fixture in unique(jobs$fixture)) {
  x <- observations[vapply(observations, function(z) identical(z$fixture, fixture), logical(1))]
  stopifnot(length(x) == 10L, nrow(inputs) == length(unique(jobs$fixture)), sum(inputs$fixture == fixture) == 1L)
  for (z in x) {
    stopifnot(length(z$roots) == 21L, all(z$roots == inputs$root[inputs$fixture == fixture]),
      identical(z$book, x[[1L]]$book), nrow(z$book$fills) > 0L, nrow(z$book$equity) == 64L)
  }
  audit <- x[[which(vapply(x, function(z) z$order == "trace", logical(1)))]]
  hashed <- vapply(audit$sql, function(q) grepl("BLOCK:snapshot_bars", q$statement, fixed = TRUE), logical(1))
  phases <- vapply(audit$sql, function(q) q$phase, "")
  stopifnot(sum(hashed & phases == "forced") == 20L, sum(hashed & phases == "first") == 1L,
    sum(hashed & phases == "warm") == 0L)
}
rows <- do.call(rbind, lapply(observations, "[[", "rows")); processes <- do.call(rbind, lapply(observations, "[[", "process"))
stopifnot(nrow(rows) == 54L, all(rows$build_commit == commit), all(rows$duckdb_version == duckdb),
  with(rows, all(ifelse(clock == "first", is.na(close_seconds), is.finite(close_seconds) & close_seconds > 0))), all(is.finite(as.matrix(processes))), nrow(unique(processes)) == 20L)
summary <- measure_summary(rows, c("fixture", "order", "clock"))
if (a[1] == "parent") {
  write.csv(transform(rows, process_created = sprintf("%.17g", process_created)), file.path(out, "clocks.csv"), row.names = FALSE)
  write.csv(summary, file.path(out, "summary.csv"), row.names = FALSE)
  writeLines("Clocks share a process and may carry order effects; control runs forced before first/warm. No V2 ratio gate.",
    file.path(out, "summary-note.txt"))
} else { # Hand-edited negative worker_wall passes check mode; the run path refuses backward clocks and cannot write one.
  stopifnot(identical(read.csv(file.path(out, "clocks.csv"), colClasses = c(process_created = "character"))$process_created, sprintf("%.17g", rows$process_created)), isTRUE(all.equal(read.csv(file.path(out, "clocks.csv")), rows, check.attributes = FALSE)),
    isTRUE(all.equal(read.csv(file.path(out, "summary.csv")), summary, check.attributes = FALSE)))
}
cat("V2 complete: 14 main, 4 order controls, 2 untimed traces; identities and books equal.\n")
