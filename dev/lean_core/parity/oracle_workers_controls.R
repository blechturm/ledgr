# Controls for the worker-origin check (oracle_workers.R; interface Section
# 19.14 switch obligation 1, LDG-3292 O1): each scenario runs
# oracle_candidate.R in a child process on witness_sweep_workers (a two-worker
# sweep) and requires its exit status and the check's reason.
#
#   LEDGR_INTERNAL_DEBUG=0|1 Rscript oracle_workers_controls.R --lib=<library>
#     --scratch=<empty dir> --out=<csv>
#
# Scenarios: positive (exit 0, OK, the origins are the parent's library);
# origin_value (a recorded origin replaced: caught); debug_value (a recorded
# debug mode flipped: caught); other_lib (workers start with another installed
# ledgr, C:/Users/maxth/ledgr-wt/cut28-lib-o1, first on their library path:
# caught by its origin).
local({
  argv <- commandArgs(TRUE)
  arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
  here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
  assign("wc", list(here = here, lib = arg("lib"), scratch = arg("scratch"), out = arg("out")), globalenv())
})
rscript <- file.path(R.home("bin"), "Rscript.exe")
debug <- Sys.getenv("LEDGR_INTERNAL_DEBUG", "0")
dir.create(wc$scratch, recursive = TRUE, showWarnings = FALSE)
results <- list()
scenario <- function(tag, control, expect_status, expect) {
  out <- file.path(wc$scratch, tag)
  log <- suppressWarnings(system2(rscript, c(file.path(wc$here, "oracle_candidate.R"), paste0("--lib=", wc$lib),
    paste0("--out=", out), "--workloads=witness_sweep_workers", if (nzchar(control)) paste0("--workers-control=", control)),
    stdout = TRUE, stderr = TRUE))
  status <- attr(log, "status"); if (is.null(status)) status <- 0L
  f <- file.path(out, sprintf("workers_debug%s.csv", debug))
  w <- if (file.exists(f)) utils::read.csv(f, stringsAsFactors = FALSE) else NULL
  ok <- identical(as.integer(status), as.integer(expect_status)) && !is.null(w) && nrow(w) == 1L &&
    (if (is.null(expect)) w$verdict == "OK" && grepl(normalizePath(file.path(wc$lib, "ledgr"), winslash = "/"), w$origins, fixed = TRUE)
     else w$verdict == "FAIL" && grepl(expect, w$problems, fixed = TRUE))
  results[[length(results) + 1L]] <<- data.frame(scenario = tag, debug = debug, status = status,
    verdict = if (isTRUE(ok)) "OK" else "CONTROL FAILED", detail = if (is.null(w)) "no worker record" else paste(w$origins, "|", w$problems),
    stringsAsFactors = FALSE)
  cat(sprintf("%-14s %s  %s\n", tag, if (isTRUE(ok)) "OK" else "CONTROL FAILED", results[[length(results)]]$detail))
}
scenario("positive", "", 0L, NULL)
scenario("origin_value", "origin_value", 1L, "a worker's ledgr origin is C:/elsewhere/ledgr")
scenario("debug_value", "debug_value", 1L, "a worker's debug mode is not the parent's")
scenario("other_lib", "other_lib", 1L, "a worker's ledgr origin is C:/Users/maxth/ledgr-wt/cut28-lib-o1/ledgr")
res <- do.call(rbind, results)
utils::write.csv(res, wc$out, row.names = FALSE)
cat(if (all(res$verdict == "OK")) "WORKER CONTROLS PASS\n" else "WORKER CONTROLS FAIL\n")
quit(save = "no", status = if (all(res$verdict == "OK")) 0L else 1L)
