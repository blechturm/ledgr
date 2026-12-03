# LDG-3298: three-way merge of a keyed CSV (the retirement mapping), row by row.
# A row changed on one side only takes that side; a row changed on both sides
# identically is fine; differently is a conflict (nothing written). Rows are
# keyed by old_file and old_line; columns are the union, in base order.
#   Rscript merge_rows.R --base=<csv> --ours=<csv> --theirs=<csv> --out=<csv>
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
rd <- function(p) utils::read.csv(p, colClasses = "character", na.strings = character(), encoding = "UTF-8", check.names = FALSE)
b <- rd(arg("base")); o <- rd(arg("ours")); t <- rd(arg("theirs"))
cols <- union(names(b), union(names(o), names(t)))
fill <- function(x) { for (cc in setdiff(cols, names(x))) x[[cc]] <- ""; x[, cols, drop = FALSE] }
b <- fill(b); o <- fill(o); t <- fill(t)
key <- function(x) paste(x$old_file, x$old_line, sep = "\r")
kb <- key(b); ko <- key(o); kt <- key(t)
if (anyDuplicated(kb) || anyDuplicated(ko) || anyDuplicated(kt)) stop("duplicate keys", call. = FALSE)
row_txt <- function(x, i) paste(unlist(x[i, ]), collapse = "\t")
out <- b; bad <- character()
for (i in seq_len(nrow(b))) {
  j <- match(kb[[i]], ko); k <- match(kb[[i]], kt)
  if (is.na(j) || is.na(k)) { bad <- c(bad, paste("row removed:", kb[[i]])); next }
  so <- row_txt(o, j); st <- row_txt(t, k); sb <- row_txt(b, i)
  if (so == sb) out[i, ] <- t[k, ] else if (st == sb || st == so) out[i, ] <- o[j, ] else bad <- c(bad, paste("both changed:", gsub("\r", ":", kb[[i]])))
}
extra <- unique(c(setdiff(ko, kb), setdiff(kt, kb)))
if (length(extra)) bad <- c(bad, paste("rows added:", paste(gsub("\r", ":", extra), collapse = ", ")))
if (length(bad)) { writeLines(bad); quit(status = 1L) }
utils::write.csv(out, arg("out"), row.names = FALSE, fileEncoding = "UTF-8")
cat(nrow(out), "rows merged\n")
