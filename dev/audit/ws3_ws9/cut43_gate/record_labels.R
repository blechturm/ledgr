# The work labels of a runner record against the A/A record's: every cell
# the record measured must carry one label on both arms and in every slot,
# and it must be the A/A record's label for that cell. No time is read.
#
#   Rscript record_labels.R <record raw.csv> <A/A raw.csv> <out csv>
a <- commandArgs(TRUE)
stopifnot(length(a) == 3L)
raw <- utils::read.csv(a[[1L]], stringsAsFactors = FALSE)
aa <- unique(utils::read.csv(a[[2L]], stringsAsFactors = FALSE)[c("cell", "work")])
stopifnot(!anyDuplicated(aa$cell), all(raw$cell %in% aa$cell))
cells <- unique(raw$cell)
out <- do.call(rbind, lapply(cells, function(cell) {
  x <- raw[raw$cell == cell, ]
  labels <- unique(x$work)
  data.frame(cell = cell, slots = nrow(x), base_slots = sum(x$arm == "base"), candidate_slots = sum(x$arm == "candidate"),
    labels_in_record = length(labels), label = labels[[1L]], aa_label = aa$work[match(cell, aa$cell)], stringsAsFactors = FALSE)
}))
out$equal <- out$labels_in_record == 1L & !is.na(out$label) & out$label == out$aa_label
print(out, row.names = FALSE)
utils::write.csv(out, a[[3L]], row.names = FALSE)
cat(if (all(out$equal)) "LABELS_EQUAL" else "LABELS_DIFFER", sum(out$equal), "of", nrow(out), "cells;",
  nrow(aa) - nrow(out), "cells of the A/A record not in this record\n")
