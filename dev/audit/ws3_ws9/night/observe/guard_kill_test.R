# Shared-mode test: does the night runner's own guard end an observed cell at
# the time limit and leave nothing behind? Uses night.R's tokenizer, process
# start (as its guarded() does) and night_watch(), on the synthetic four-worker
# cell of round 1 with a limit that hits during the sweep. No power plan or
# affinity change. Then starts the next observed cell to show that a command
# still starts and completes afterwards. Prints counts and labels.
#   Rscript --vanilla guard_kill_test.R <checkout root> <sheet.csv> <new report dir> <limit seconds>
#     <candidate library> <duckdb 2.0.0 library>
# Run on 2027-01-02 with a 15-second limit: guard reason "time limit" after
# 15.9 s; 1 python, 7 Rscript and 1 conhost process seen in the runner's
# tree, none running three seconds later; no header in the stopped record;
# the next cell ran to exit 0 and its check passed.
a <- commandArgs(TRUE)
stopifnot(length(a) == 6L, !file.exists(a[[3L]]))
setwd(a[[1L]])
source("dev/audit/ws3_ws9/night/night.R")
plan <- utils::read.csv(a[[2L]], check.names = FALSE, stringsAsFactors = FALSE)
row <- plan[plan$step == "worker_memory_round1", , drop = FALSE]
fill <- c("<report>" = a[[3L]], "<candidate-library>" = a[[5L]], "<duckdb-2.0.0-lib>" = a[[6L]],
          "<candidate>" = "ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6")
cmd <- row$command
for (k in names(fill)) cmd <- gsub(k, fill[[k]], cmd, fixed = TRUE)
chains <- strsplit(cmd, " && ", fixed = TRUE)[[1L]]
dir <- file.path(a[[3L]], "worker_memory_round1"); scratch <- file.path(dir, "temp"); obs <- file.path(dir, "observations")
dir.create(scratch, recursive = TRUE); dir.create(obs, recursive = TRUE)
env <- c("current", TMPDIR = scratch, TMP = scratch, TEMP = scratch, CUT33_OBSERVATIONS = obs, CUT43_OBSERVATIONS = obs, WS3_SIDECAR = obs)
start <- function(chain) {
  tokens <- night_tokens(chain)
  stopifnot(identical(tokens[[1L]], night_rscript), file.exists(tokens[[2L]]))   # the runner's own rule
  processx::process$new(tokens[[1L]], tokens[-1L], env = env, stdout = tempfile(tmpdir = scratch), stderr = "2>&1", cleanup_tree = TRUE)
}
for (i in 1:2) {   # the round's folders and the synthetic input
  p <- start(chains[[i]]); p$wait(); cat(sprintf("setup command %d exit %d\n", i, p$get_exit_status()))
  stopifnot(p$get_exit_status() == 0L)
}
stopifnot(grepl("observe[.]R run .* 4 -- ", chains[[5L]]), grepl("observe[.]R run .* 2 -- ", chains[[4L]]))

seen <- new.env()
recording_tree <- function(child) {
  h <- night_tree(child)
  for (x in h) tryCatch({
    key <- sprintf("%d@%.6f", ps::ps_pid(x), as.numeric(ps::ps_create_time(x)))
    if (is.null(seen[[key]])) seen[[key]] <- list(pid = ps::ps_pid(x), created = as.numeric(ps::ps_create_time(x)), name = tolower(ps::ps_name(x)))
  }, error = function(e) NULL)
  h
}
child <- start(chains[[5L]])
watch <- night_watch(child, limit_gib = 24, limit_min = as.numeric(a[[4L]]) / 60, used_min = 0, mem_floor = 8, tree = recording_tree)
cat(sprintf("GUARD reason [%s] | elapsed %.1f s | peak %.2f GiB | child alive after: %s\n", watch$reason, watch$elapsed * 60, watch$peak, child$is_alive()))
Sys.sleep(3)
procs <- mget(ls(seen), envir = seen)
names_seen <- vapply(procs, function(p) p$name, "")
alive <- vapply(procs, function(p) {
  h <- tryCatch(ps::ps_handle(p$pid), error = function(e) NULL)
  !is.null(h) && isTRUE(tryCatch(abs(as.numeric(ps::ps_create_time(h)) - p$created) < 1e-3 && ps::ps_is_running(h), error = function(e) FALSE))
}, TRUE)
cat("processes seen in the runner's tree, by name:", paste(sprintf("%s %d", names(table(names_seen)), table(names_seen)), collapse = ", "), "\n")
cat("of them still running three seconds after the stop (same pid and creation time):", sum(alive),
    if (any(alive)) paste("|", paste(names_seen[alive], collapse = ",")) else "", "\n")
has_header <- file.exists(file.path(dir, "g1", "raw4", "header.json"))
cat("record of the stopped cell has a header (it must not):", has_header, "\n")

# The next command still starts and completes: the two-worker cell, generous limit.
seen2 <- new.env()
child2 <- start(chains[[4L]])
watch2 <- night_watch(child2, limit_gib = 24, limit_min = 5, used_min = 0, mem_floor = 8)
cat(sprintf("NEXT command: guard reason [%s] | exit %s | elapsed %.1f s\n", watch2$reason, child2$get_exit_status(), watch2$elapsed * 60))
check <- start(chains[[grep("observe[.]R check .*raw2", chains)[[1L]]]]); check$wait()
cat("NEXT command's check exit", check$get_exit_status(), "\n")
ok <- identical(watch$reason, "time limit") && !any(alive) && !has_header && !nzchar(watch2$reason) &&
  identical(child2$get_exit_status(), 0L) && identical(check$get_exit_status(), 0L)
cat(if (ok) "KILL_TEST PASS\n" else "KILL_TEST FAIL\n")
quit(save = "no", status = if (ok) 0L else 1L)
