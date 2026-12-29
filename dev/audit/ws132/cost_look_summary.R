# Collect the sidecars of the cost look into one table of aggregates.
# Usage: Rscript dev/audit/ws132/cost_look_summary.R <cost-look folder> <out csv>
# <cost-look folder> holds before/ and after/, one sidecar per slot
# (slot, cell, arm, measure, value). Writes cell, measure, arm, n, median,
# min and max; times in seconds, peaks in MiB. Text measures are left out.
a <- commandArgs(trailingOnly = TRUE)
files <- list.files(file.path(a[[1L]], c("before", "after")), pattern = "[.]csv$", full.names = TRUE)
rows <- do.call(rbind, lapply(files, utils::read.csv, stringsAsFactors = FALSE, colClasses = "character"))
rows$number <- suppressWarnings(as.numeric(rows$value))
rows <- rows[!is.na(rows$number) & !rows$measure %in% c("validation_calls", "later_calls"), ]
bytes <- grepl("_bytes$", rows$measure)
rows$number[bytes] <- rows$number[bytes] / 2^20
rows$measure[bytes] <- sub("_bytes$", "_mib", rows$measure[bytes])
key <- interaction(rows$cell, rows$measure, rows$arm, drop = TRUE, lex.order = TRUE)
out <- do.call(rbind, lapply(split(rows, key), function(x) data.frame(
  cell = x$cell[[1L]], measure = x$measure[[1L]], arm = x$arm[[1L]], n = nrow(x),
  median = stats::median(x$number), min = min(x$number), max = max(x$number))))
out <- out[order(out$cell, out$measure, out$arm, method = "radix"), ]
out[c("median", "min", "max")] <- lapply(out[c("median", "min", "max")], signif, 5)
utils::write.csv(out, a[[2L]], row.names = FALSE)
wide <- merge(out[out$arm == "before", c("cell", "measure", "median")], out[out$arm == "after", c("cell", "measure", "median")],
  by = c("cell", "measure"), suffixes = c("_before", "_after"))
wide$ratio <- signif(wide$median_after / wide$median_before, 4)
wide$n <- out$n[match(paste(wide$cell, wide$measure, "after"), paste(out$cell, out$measure, out$arm))]
# The clocks the Cut 43 gates read, and the validation; the CSV holds every measure.
shown <- c("run", "first", "later_s", "other_s", "validation_s", "peak_mib")
print(wide[wide$measure %in% shown, ], row.names = FALSE)
