# Cut 44, LDG-3348: the sizing rule and its planted faults against the full
# case tables and against the frozen table.
#
#   Rscript sizing_demo.R <oracle dir> <frozen table csv> [<out csv>]
#
# Runs sizing_check.R, each in a fresh process: the exact rule must equal
# the oracle on the full tables and on the frozen table; each planted fault
# must differ on the frozen table (and on the full tables). The
# nominal-increment fault concerns add_value only. Exits 1 when a run does
# not end as required.
a <- commandArgs(TRUE)
stopifnot(length(a) %in% 2:3)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])))
rscript <- file.path(R.home("bin"), "Rscript")
run <- function(variant, frozen) {
  log <- tempfile()
  status <- system2(rscript, c("--vanilla", shQuote(file.path(here, "sizing_check.R")), shQuote(a[[1L]]), variant,
    if (frozen) shQuote(a[[2L]])), stdout = log, stderr = log)
  lines <- readLines(log)
  list(equal = identical(as.integer(status), 0L), detail = paste(trimws(grep("cases", lines, value = TRUE)), collapse = " | "))
}
rows <- list()
for (variant in c("exact", "quotient", "one_neighbour", "no_upper_bound", "nominal_increment")) {
  for (frozen in c(FALSE, TRUE)) {
    res <- run(variant, frozen)
    required <- identical(variant, "exact")
    rows[[length(rows) + 1L]] <- data.frame(rule = variant, table = if (frozen) "frozen" else "full",
      required = if (required) "equal" else "differs", got = if (res$equal) "equal" else "differs",
      as_required = res$equal == required, detail = res$detail, stringsAsFactors = FALSE)
  }
}
out <- do.call(rbind, rows)
print(out[, c("rule", "table", "required", "got", "detail")], row.names = FALSE, right = FALSE)
if (length(a) == 3L) utils::write.csv(out, a[[3L]], row.names = FALSE)
cat("SIZING DEMO", if (all(out$as_required)) "OK" else "FAILED", "\n")
quit(status = if (all(out$as_required)) 0L else 1L)
