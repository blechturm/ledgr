# Aggregates of one private gate detail folder. Prints per differing column
# the cell count and the largest relative and absolute difference; for the
# walk-forward metric values also counts by window and metric name and the
# number of folds touched. Never a value of either arm, an identifier or a
# date: only counts, column and metric names and sizes of differences.
#   Rscript --vanilla detail_sizes.R <detail dir>
a <- commandArgs(TRUE)
stopifnot(length(a) == 1L, dir.exists(a[[1L]]))
for (f in sort(list.files(a[[1L]], pattern = "\\.csv$"))) {
  d <- utils::read.csv(file.path(a[[1L]], f), colClasses = "character", na.strings = character(), check.names = FALSE)
  x <- suppressWarnings(as.numeric(d$reference)); y <- suppressWarnings(as.numeric(d$candidate))
  num <- is.finite(x) & is.finite(y)
  label <- sub("\\.csv$", "", f)
  if (!any(num)) { cat(sprintf("%-52s cells %5d | not numeric\n", label, nrow(d))); next }
  # Ledger cells compare different postings standing in the same place, and
  # seeds are not quantities: a size would say nothing, so none is printed.
  if (grepl("__ledger__|__execution_seed$", label)) { cat(sprintf("%-52s cells %5d | no size (not a like-for-like quantity)\n", label, nrow(d))); next }
  abs_d <- abs(x[num] - y[num]); rel <- abs_d / pmax(abs(x[num]), abs(y[num]))
  cat(sprintf("%-52s cells %5d | numeric %5d | largest relative %.3g | largest absolute %.3g\n",
              label, nrow(d), sum(num), max(rel, na.rm = TRUE), max(abs_d)))
  if (identical(label, "w4_wf__wf_scores__metric_value")) {
    for (k in intersect(c("window", "metric_name"), names(d))) {
      t <- table(d[[k]])
      cat(sprintf("    by %s: %s\n", k, paste(sprintf("%s %d", names(t), as.integer(t)), collapse = ", ")))
    }
    if ("fold_seq" %in% names(d)) cat(sprintf("    folds touched: %d\n", length(unique(d$fold_seq))))
    cat(sprintf("    key columns in the detail: %s\n", paste(setdiff(names(d), c("workload", "table", "column", "ordered_row", "reference", "candidate")), collapse = ", ")))
  }
}
