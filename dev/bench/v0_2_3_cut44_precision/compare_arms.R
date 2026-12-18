# Cut 44, LDG-3345: the standard comparisons of one directory of arm records
# (baseline.csv, baseline_again.csv, import.csv, fill.csv, both.csv, as
# run_arms.R writes them). Writes <dir>/comparison.txt in full and the
# differing cells of each pair as <dir>/diff_<a>_<b>.csv; prints a summary.
#
#   Rscript compare_arms.R <dir>
#
# Exits 1 when the baseline differs from itself, when a pair with equal
# stored bars (baseline/fill, import/both) breaks the fill-round relation of
# decision (13), or when an arm changes a table it cannot reach (the fill arm
# a stored bar or root; the import arm nothing is excluded).
a <- commandArgs(TRUE)
stopifnot(length(a) == 1L)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])))
source(file.path(here, "compare_lib.R"))
dir <- a[[1L]]
rec <- lapply(c(baseline = "baseline", baseline_again = "baseline_again", import = "import", fill = "fill", both = "both"),
  function(n) read_records(file.path(dir, paste0(n, ".csv"))))
sink_file <- file(file.path(dir, "comparison.txt"), open = "wt")
say <- function(...) {
  line <- paste0(...)
  writeLines(line, sink_file)
}
show <- function(x) writeLines(utils::capture.output(print(x, row.names = FALSE)), sink_file)
status <- 0L
summary_rows <- list()
pair <- function(na, nb, relation) {
  cmp <- compare_records(rec[[na]], rec[[nb]])
  cells <- attr(cmp, "cells")
  changed <- cmp[cmp$differ > 0L | cmp$only_a > 0L | cmp$only_b > 0L, , drop = FALSE]
  say("== ", na, " against ", nb)
  say(sprintf("groups %d, cells %d, differing %d, only in %s %d, only in %s %d", nrow(cmp), sum(cmp$cells),
    sum(cmp$differ), na, sum(cmp$only_a), nb, sum(cmp$only_b)))
  if (nrow(changed)) show(changed)
  oc <- cells[cells$field %in% c("outcome", "root", "quarantined_rows") & (cells$differ | is.na(cells$a) | is.na(cells$b)), ]
  if (nrow(oc)) {
    oc$a <- substr(oc$a, 1L, 36L)
    oc$b <- substr(oc$b, 1L, 36L)
    say("outcomes and roots that differ (roots shortened):")
    show(oc[, c("case", "lane", "table", "field", "a", "b")])
  }
  utils::write.csv(cells[cells$differ | is.na(cells$a) | is.na(cells$b), setdiff(names(cells), "id")],
    file.path(dir, sprintf("diff_%s_%s.csv", na, nb)), row.names = FALSE, fileEncoding = "UTF-8")
  bars_changed <- sum(changed$differ[grepl("/ (bars|import)$", changed$group)]) +
    sum(changed$only_a[grepl("/ (bars|import)$", changed$group)]) + sum(changed$only_b[grepl("/ (bars|import)$", changed$group)])
  row <- data.frame(pair = paste(na, nb, sep = " / "), cells = sum(cmp$cells), differing = sum(cmp$differ),
    one_side_only = sum(cmp$only_a) + sum(cmp$only_b), stored_changed = bars_changed,
    events = NA_integer_, price_changed = NA_integer_, fee_differs = NA_integer_, not_the_round = NA_integer_,
    qty_differs = NA_integer_, stringsAsFactors = FALSE)
  if (relation) {
    rel <- fill_relation(rec[[na]], rec[[nb]])
    say("fill-round relation (ledger events with equal side and quantity):")
    show(rel)
    say(sprintf("events only in %s %d, only in %s %d", na, attr(rel, "events_only_a"), nb, attr(rel, "events_only_b")))
    row$events <- sum(rel$events)
    row$price_changed <- sum(rel$price_changed)
    row$fee_differs <- sum(rel$fee_differs)
    row$not_the_round <- sum(rel$not_the_round)
    row$qty_differs <- sum(rel$qty_differs)
    if (row$fee_differs > 0L || row$not_the_round > 0L || bars_changed > 0L) status <<- 1L
  }
  say("")
  summary_rows[[length(summary_rows) + 1L]] <<- row
  invisible(cmp)
}
same <- pair("baseline", "baseline_again", FALSE)
if (sum(same$differ) + sum(same$only_a) + sum(same$only_b) > 0L) status <- 1L
pair("baseline", "fill", TRUE)
pair("import", "both", TRUE)
pair("baseline", "import", FALSE)
pair("fill", "both", FALSE)
pair("baseline", "both", FALSE)
# What each arm stored against the raw input doubles. An arm with the import
# round (baseline, fill) must store the eight-decimal round on the two import
# lanes; an arm without it (import, both) must store the input itself. Direct
# seal stores the input in every arm, and volume is rounded on the import
# lanes in every arm.
stored_ok <- TRUE
for (arm in c("baseline", "fill", "import", "both")) {
  rel <- stored_relation(rec[[arm]])
  say("== stored bars against the raw input doubles, arm ", arm)
  show(rel)
  say("")
  exact_arm <- arm %in% c("import", "both")
  for (i in seq_len(nrow(rel))) {
    g <- rel$group[[i]]
    want_input <- grepl("^direct", g) || (exact_arm && grepl("ohlc$", g))
    good <- if (want_input) rel$equals_input[[i]] == rel$stored[[i]] else rel$equals_round8[[i]] == rel$stored[[i]]
    if (!good) stored_ok <- FALSE
  }
  if (identical(arm, "baseline") || identical(arm, "both")) {
    cat(sprintf("stored against input, arm %s:\n", arm))
    print(rel, row.names = FALSE)
  }
}
if (!stored_ok) status <- 1L
close(sink_file)
print(do.call(rbind, summary_rows), row.names = FALSE)
cat("COMPARE", if (status == 0L) "OK" else "FAILED", "\n")
quit(status = status)
