# Cut 44, LDG-3345: combines the failing expectations of the suite under the
# three changed arms into one inventory: which test blocks an arm changes.
#
#   Rscript suite_inventory.R <import csv> <fill csv> <both csv> <out csv>
#
# One row per (file, test): the number of failing expectations under each
# arm and the lines they sit on. The baseline arm must have none.
a <- commandArgs(TRUE)
stopifnot(length(a) == 4L)
read <- function(path, arm) {
  x <- utils::read.csv(path, colClasses = "character", fileEncoding = "UTF-8")
  if (!nrow(x)) return(NULL)
  cbind(arm = arm, x[, c("file", "test", "line")], stringsAsFactors = FALSE)
}
x <- rbind(read(a[[1L]], "import"), read(a[[2L]], "fill"), read(a[[3L]], "both"))
key <- unique(x[, c("file", "test")])
key <- key[order(key$file, key$test), ]
count <- function(arm) vapply(seq_len(nrow(key)), function(i) {
  sum(x$arm == arm & x$file == key$file[[i]] & x$test == key$test[[i]])
}, integer(1))
key$import <- count("import")
key$fill <- count("fill")
key$both <- count("both")
key$lines <- vapply(seq_len(nrow(key)), function(i) {
  paste(sort(unique(as.integer(x$line[x$file == key$file[[i]] & x$test == key$test[[i]]]))), collapse = " ")
}, character(1))
utils::write.csv(key, a[[4L]], row.names = FALSE, fileEncoding = "UTF-8")
print(key, row.names = FALSE, right = FALSE)
cat(sprintf("INVENTORY %d test blocks in %d files; failing expectations: import %d, fill %d, both %d\n",
  nrow(key), length(unique(key$file)), sum(key$import), sum(key$fill), sum(key$both)))
