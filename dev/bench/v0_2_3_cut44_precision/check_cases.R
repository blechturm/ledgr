# Cut 44, LDG-3345: compares two record tables written by run_cases.R.
#
#   Rscript check_cases.R <records a> <records b> <mode> [<out csv>]
#
# Modes:
#   equal   every cell must be equal (the same build twice, or a control that
#           must not change); exits 1 on any difference
#   diff    lists the differences per case, lane and table; exits 0
#   fill    as diff, and checks the fill-round relation of decision (13) on
#           every ledger event with equal side and quantity; exits 1 when a
#           fee differs or an old price is not the round of the new one
# With <out csv> the differing cells are written there.
a <- commandArgs(TRUE)
stopifnot(length(a) %in% 3:4, a[[3L]] %in% c("equal", "diff", "fill"))
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])))
source(file.path(here, "compare_lib.R"))
ra <- read_records(a[[1L]])
rb <- read_records(a[[2L]])
cmp <- compare_records(ra, rb)
cells <- attr(cmp, "cells")
changed <- cmp[cmp$differ > 0L | cmp$only_a > 0L | cmp$only_b > 0L, , drop = FALSE]
cat(sprintf("groups %d, cells %d, differing %d, only in a %d, only in b %d\n", nrow(cmp), sum(cmp$cells),
  sum(cmp$differ), sum(cmp$only_a), sum(cmp$only_b)))
if (nrow(changed)) print(changed, row.names = FALSE)
outcomes <- cells[cells$field %in% c("outcome", "root", "quarantined_rows") & (cells$differ | is.na(cells$a) | is.na(cells$b)), ]
if (nrow(outcomes)) {
  cat("\noutcomes and roots that differ (roots shortened):\n")
  outcomes$a <- substr(outcomes$a, 1L, 36L)
  outcomes$b <- substr(outcomes$b, 1L, 36L)
  print(outcomes[, c("case", "lane", "table", "field", "a", "b")], row.names = FALSE)
}
if (length(a) == 4L) {
  utils::write.csv(cells[cells$differ | is.na(cells$a) | is.na(cells$b), setdiff(names(cells), "id")], a[[4L]],
    row.names = FALSE, fileEncoding = "UTF-8")
}
status <- 0L
if (identical(a[[3L]], "equal") && nrow(changed)) status <- 1L
if (identical(a[[3L]], "fill")) {
  rel <- fill_relation(ra, rb)
  cat("\nfill-round relation (ledger events with equal side and quantity):\n")
  print(rel, row.names = FALSE)
  cat(sprintf("events only in a %d, only in b %d\n", attr(rel, "events_only_a"), attr(rel, "events_only_b")))
  if (sum(rel$fee_differs) > 0L || sum(rel$not_the_round) > 0L) status <- 1L
}
cat("CHECK", a[[3L]], if (status == 0L) "OK" else "FAILED", "\n")
quit(status = status)
