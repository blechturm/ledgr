# Binds the observer's aggregate files of one worker-memory window into one table.
#   Rscript --vanilla combine_aggregates.R <window report folder> <out.csv>
# Reads <report>/worker_memory_round{1,2,3}/{g1,g3}/aggregate{1,2,4}.csv and nothing else.
# Process ids, creation stamps and the per-worker list are left out; the largest
# single worker's peaks stand in for the list. Values are unrounded.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L, dir.exists(args[[1L]]), !file.exists(args[[2L]]))
cells <- expand.grid(workers = c(1L, 2L, 4L), grid = c("g1", "g3"), round = 1:3, stringsAsFactors = FALSE)
rows <- lapply(seq_len(nrow(cells)), function(i) {
  f <- file.path(args[[1L]], paste0("worker_memory_round", cells$round[i]), cells$grid[i],
                 paste0("aggregate", cells$workers[i], ".csv"))
  d <- utils::read.csv(f, stringsAsFactors = FALSE)
  stopifnot(nrow(d) == 1L, identical(as.integer(d$workers), cells$workers[i]))
  peaks <- jsonlite::fromJSON(d$worker_peaks, simplifyVector = FALSE)
  d$worker_count_in_list <- length(peaks)
  d$worker_peak_ws_max_gib <- max(vapply(peaks, function(x) x[[3L]], 0))
  d$worker_peak_commit_max_gib <- max(vapply(peaks, function(x) x[[4L]], 0))
  d[c("pid", "created", "worker_peaks")] <- NULL
  cbind(round = cells$round[i], grid = cells$grid[i], d)
})
out <- do.call(rbind, rows)
utils::write.csv(out, args[[2L]], row.names = FALSE, quote = TRUE)
cat("ROWS", nrow(out), "| COLUMNS", ncol(out), "\n")
