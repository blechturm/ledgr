# The work label of every registered Cut 43 cell on one build, as the cells
# return it in an exercise (tools/cut43_exercise.R), against the labels of
# the A/A record. The shared checker wants one label per cell across both
# arms; the gate script wants the A/A record's labels. No time is read.
#
#   Rscript label_check.R <exercise csv> <A/A raw.csv> <out csv>
a <- commandArgs(TRUE)
x <- utils::read.csv(a[[1L]], stringsAsFactors = FALSE)
aa <- unique(utils::read.csv(a[[2L]], stringsAsFactors = FALSE)[c("cell", "work")])
stopifnot(!anyDuplicated(aa$cell), !anyDuplicated(x$cell))
out <- data.frame(cell = aa$cell, exercised = aa$cell %in% x$cell[x$outcome == "ok"],
  label = x$work[match(aa$cell, x$cell)], aa_label = aa$work, stringsAsFactors = FALSE)
out$equal <- out$exercised & !is.na(out$label) & out$label == out$aa_label
print(out, row.names = FALSE)
utils::write.csv(out, a[[3L]], row.names = FALSE)
cat(if (all(out$equal) && setequal(x$cell, aa$cell)) "LABELS_EQUAL" else "LABELS_DIFFER", sum(out$equal), "of", nrow(out), "\n")
