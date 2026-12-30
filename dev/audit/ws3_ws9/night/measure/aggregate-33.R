source("dev/audit/ws3_ws9/night/measure/common.R")
# Rscript --vanilla aggregate-33.R EXPECTED.csv RECORD_DIRECTORY OUTPUT.csv
# Cell ordinals deliberately exclude operator cell labels and all input metadata.
a <- commandArgs(TRUE)
ok <- tryCatch(suppressWarnings({
  stopifnot(length(a) == 3L)
  e <- read.csv(a[1], stringsAsFactors = FALSE)
  rows <- lapply(seq_len(nrow(e)), function(i) {
    x <- tryCatch(readRDS(file.path(a[2], e$file[i])), error = function(e) NULL)
    launch <- tryCatch(read.csv(file.path(a[2], paste0(e$file[i], ".launch.csv"))), error = function(e) NULL)
    wf <- !is.null(x$rule)
    pass <- !is.null(x) && !is.null(launch) && nrow(launch) == 1L && identical(launch$status, 0L) &&
      if (wf) identical(x$selection_reference, measure_selection_reference()) && x$n == e$n[i] && all(x$folds$status == "DONE") else
        identical(x$workers, e$workers[i]) && nrow(x$grid) == e$n[i] && all(x$result$status == "DONE") && all(x$result$n_trades > 0)
    pass <- pass && identical(as.list(launch[names(e)]), as.list(e[i, , drop = FALSE]))
    if (wf) pass <- pass && identical(launch$selection_reference, measure_selection_reference())
    seconds <- if (pass) unname(x$seconds[if (wf) "rolling" else "sweep"]) else NA_real_
    data.frame(cell = match(e$cell[i], unique(e$cell)), seconds = seconds,
      count = as.integer(is.finite(seconds)), status = if (is.finite(seconds)) "pass" else "refuse")
  })
  rows <- do.call(rbind, rows)
  summary <- do.call(rbind, lapply(split(rows, rows$cell), function(x) data.frame(cell = x$cell[1],
    median = if (any(x$count > 0)) median(x$seconds, na.rm = TRUE) else NA_real_,
    count = sum(x$count), status = if (all(x$status == "pass")) "pass" else "refuse")))
  summary$selection_reference <- measure_selection_reference()
  write.csv(summary, a[3], row.names = FALSE); TRUE
}), error = function(e) { writeLines(conditionMessage(e), paste0(a[3], ".log")); FALSE })
cat(if (ok) "SUMMARY PASS\n" else "REFUSE summary_error\n")
if (!ok) quit(status = 1L)
