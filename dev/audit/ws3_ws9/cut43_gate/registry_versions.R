# The two versions of the local Cut 43 input registry: the one the invalid
# window used and the corrected one (one source text per sealed snapshot).
# Prints each file's SHA-256 and every cell that differs; writes nothing.
#
#   Rscript registry_versions.R <original registry csv> <corrected registry csv>
a <- commandArgs(TRUE)
stopifnot(length(a) == 2L, all(file.exists(a)))
read <- function(path) utils::read.csv(path, stringsAsFactors = FALSE, colClasses = "character", na.strings = character())
old <- read(a[[1L]])
new <- read(a[[2L]])
for (i in 1:2) cat(c("original ", "corrected")[[i]], basename(a[[i]]), digest::digest(a[[i]], algo = "sha256", file = TRUE), "\n")
stopifnot(identical(names(old), names(new)), nrow(old) == nrow(new))
cat("rows", nrow(old), "| columns", paste(names(old), collapse = ", "), "\n")
changed <- 0L
for (col in names(old)) for (r in which(old[[col]] != new[[col]])) {
  changed <- changed + 1L
  key <- paste(vapply(setdiff(names(old), c(col, "path")), function(k) paste0(k, "=", old[[k]][[r]]), ""), collapse = " ")
  cat("row", r, "[", key, "]", col, ":", old[[col]][[r]], "->", new[[col]][[r]], "\n")
}
cat("cells changed:", changed, "\n")
