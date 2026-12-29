# Usage: Rscript --vanilla pin_owed_paths.R <current-lib> <records> <fresh-out>
# Only exported constructors/readers; never run substitute walk-forward windows.
a <- commandArgs(TRUE)
stopifnot(length(a) == 3L, !dir.exists(a[[3L]]),
  startsWith(a[[3L]], "E:/ledgr-tmp/pin-port-all/"))
.libPaths(c(normalizePath(a[[1L]], winslash = "/"), .libPaths()))
suppressPackageStartupMessages(library(ledgr))
dir.create(a[[3L]], recursive = TRUE)
out <- a[[3L]]
iso <- function(x) format(x, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
fields <- c("train_start_utc", "train_end_utc", "test_start_utc", "test_end_utc")
record <- readRDS(file.path(a[[2L]], "gate/s5_walk_forward_costs.rds"))
write.csv(record$walk_forward$wf_folds, file.path(out, "recorded_folds.csv"), row.names = FALSE)
explicit <- list(
  ledgr_fold("2021-01-04T00:00:00Z", "2021-01-07T00:00:00Z", "2021-01-08T00:00:00Z", "2021-01-11T00:00:00Z", fold_seq = 1L),
  ledgr_fold("2021-01-08T00:00:00Z", "2021-01-11T00:00:00Z", "2021-01-12T00:00:00Z", "2021-01-17T00:00:00Z", fold_seq = 2L))
rolling <- ledgr_folds_rolling("2021-01-04", "2021-01-18", "4 days", "4 days", "4 days")
anchored <- ledgr_folds_anchored("2021-01-04", "2021-01-18", "4 days", "4 days", "4 days")
rows <- list()
for (maker in c("explicit_single", "rolling", "anchored")) {
  folds <- switch(maker, explicit_single = explicit, rolling = rolling, anchored = anchored)
  for (i in seq_along(folds)) for (field in fields) {
    expected <- if (i <= nrow(record$walk_forward$wf_folds))
      as.character(record$walk_forward$wf_folds[[field]][[i]]) else NA_character_
    rows[[length(rows) + 1L]] <- data.frame(maker = maker, fold_seq = i, field = field,
      recorded = expected, generated = iso(folds[[i]][[field]]),
      equal = identical(expected, iso(folds[[i]][[field]])))
  }
}
write.csv(do.call(rbind, rows), file.path(out, "fold_constructor_checks.csv"), row.names = FALSE)
invariants <- do.call(rbind, lapply(seq_along(explicit), function(i) data.frame(fold_seq = i,
  recorded_gap_seconds = as.numeric(difftime(explicit[[i]]$test_start_utc, explicit[[i]]$train_end_utc, units = "secs")),
  recorded_test_span_seconds = as.numeric(difftime(explicit[[i]]$test_end_utc, explicit[[i]]$test_start_utc, units = "secs")),
  rolling_gap_seconds = as.numeric(difftime(rolling[[i]]$test_start_utc, rolling[[i]]$train_end_utc, units = "secs")),
  anchored_gap_seconds = as.numeric(difftime(anchored[[i]]$test_start_utc, anchored[[i]]$train_end_utc, units = "secs")))))
write.csv(invariants, file.path(out, "fold_invariants.csv"), row.names = FALSE)
exports <- getNamespaceExports("ledgr")
write.csv(data.frame(export = sort(exports[grepl("fold|run$|recover|reconstruct", exports)])),
  file.path(out, "path_exports.csv"), row.names = FALSE)
# The original recovery recipe injects its failure by replacing a private
# finalizer. There is no exported finalization-fault argument or callback.
# Read its recorded statuses without claiming to have reproduced that fault.
r <- readRDS(file.path(a[[2L]], "gate/s5_recover_completion.rds"))
write.csv(data.frame(path = c("attempt1", "run"),
  recorded_status = c(r$attempt1$runs$status, r$run$runs$status), compared = FALSE),
  file.path(out, "recovery_scope.csv"), row.names = FALSE)
print(invariants, row.names = FALSE)
cat("Explicit list constructor exported:", "ledgr_fold_list" %in% exports, "\n")
