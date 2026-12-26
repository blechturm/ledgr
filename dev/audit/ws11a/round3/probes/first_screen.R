# First-screen check on the Round 3 gallery captures: does each principal
# object state its outcome, status and material warnings in its first 20
# lines at 80 columns? Rscript --vanilla first_screen.R <capture-dir> <out.csv>
args <- commandArgs(TRUE)
cases <- c(readRDS(file.path(args[1], "make.rds")), readRDS(file.path(args[1], "read.rds")))
ids <- c("refused", "refused-summary", "incomplete", "incomplete-summary", "quick", "quick-summary",
         "refused-why", "quick-why-all", "books", "incomplete-list", "sweep", "mixed", "truncated",
         "many-candidates", "review", "walk", "many-folds", "degradation", "many-folds-grid",
         "promotion", "quick-diagnostics", "quick-reconciliation", "copied-session")
signals <- c(status = "DONE|INCOMPLETE|FAILED|Status", refusal = "[Rr]efus|insufficient_cash",
             limitation = "INCOMPLETE|prefix|withheld|Withheld|STOPPED|stop",
             events = "NOT SUPPLIED|Economic events", failed = "[0-9]+ failed|FAILED",
             pointer = "ledgr_[a-z_]+\\(|summary\\(|\\$issues|as_tibble")
first <- function(x, pat) { i <- grep(pat, x); if (length(i)) i[1] else NA_integer_ }
rows <- lapply(ids, function(id) {
  z <- cases[[id]]$views[["80"]]
  x <- z$text
  hit <- vapply(signals, function(p) first(x, p), 1L)
  data.frame(case = id, class = sub("/.*$", "", z$class), lines = length(x),
             widest = max(c(0, nchar(x, type = "width"))),
             over_80 = sum(nchar(x, type = "width") > 80), t(hit), check.names = FALSE)
})
tab <- do.call(rbind, rows)
write.csv(tab, args[2], row.names = FALSE)
print(tab, right = FALSE)
