# LDG-3292 item 5: actual fold entry, per workload, from the positive
# runner's records (oracle_candidate.R: candidate_debug<d>.csv's
# parent_fold_entries; workers_debug<d>.csv's worker_fold_entries and
# verdicts). Fails closed: every surviving workload must have entered the
# fold in the parent or in a worker, except the three whose records hold a
# refusal at entry, before any fold (s3_sched_none: the schedule has no
# decision pulse; s5_compiled_durable: the compiled selector refused for a
# durable run; s5_compiled_availability: refused for an availability-aware
# sweep), which must not have entered it; every workload that ran sweep
# workers must have its worker check OK. Loads no ledgr.
#
#   Rscript i5_fold_entry_check.R --evidence=<dir with candidate_debug<d>.csv and workers_debug<d>.csv> --out=<csv>
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
ev <- arg("evidence")
no_fold <- c("s3_sched_none", "s5_compiled_durable", "s5_compiled_availability")
rows <- list()
for (d in 0:1) {
  x <- utils::read.csv(file.path(ev, sprintf("candidate_debug%d.csv", d)), stringsAsFactors = FALSE)
  w <- utils::read.csv(file.path(ev, sprintf("workers_debug%d.csv", d)), stringsAsFactors = FALSE)
  we <- w$worker_fold_entries[match(x$workload, w$workload)]; we[is.na(we)] <- 0L
  wv <- w$verdict[match(x$workload, w$workload)]
  total <- x$parent_fold_entries + we
  expect_none <- x$workload %in% no_fold
  ok <- ifelse(expect_none, total == 0L, total > 0L) & (is.na(wv) | wv == "OK")
  rows[[d + 1L]] <- data.frame(debug = d, workload = x$workload, parent_fold_entries = x$parent_fold_entries, worker_fold_entries = we,
    workers = !is.na(wv), worker_check = ifelse(is.na(wv), "", wv), expected = ifelse(expect_none, "refused before the fold", "fold entered"),
    verdict = ifelse(ok, "OK", "FAIL"), stringsAsFactors = FALSE)
}
res <- do.call(rbind, rows)
utils::write.csv(res, arg("out"), row.names = FALSE)
for (d in 0:1) { r <- res[res$debug == d, ]; cat(sprintf("debug %d: %d workloads, %d entered in the parent, %d with workers, %d refused before the fold; %d FAIL\n",
  d, nrow(r), sum(r$parent_fold_entries > 0L), sum(r$workers), sum(r$expected != "fold entered"), sum(r$verdict == "FAIL"))) }
quit(save = "no", status = if (any(res$verdict == "FAIL")) 1L else 0L)
