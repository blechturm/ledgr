# Cut 44, LDG-3345: the sha256 and size of every file under the given
# directories, so that records kept outside the repository can be checked.
#
#   Rscript digest_records.R <out csv> <label>=<directory> [...]
a <- commandArgs(TRUE)
stopifnot(length(a) >= 2L)
rows <- lapply(a[-1L], function(arg) {
  p <- regmatches(arg, regexpr("=", arg, fixed = TRUE), invert = TRUE)[[1L]]
  files <- sort(list.files(p[[2L]], recursive = TRUE))
  files <- files[!grepl("[.]log$", files)]
  data.frame(set = p[[1L]], file = files,
    bytes = file.info(file.path(p[[2L]], files))$size,
    sha256 = vapply(file.path(p[[2L]], files), digest::digest, "", algo = "sha256", file = TRUE, USE.NAMES = FALSE),
    stringsAsFactors = FALSE)
})
out <- do.call(rbind, rows)
utils::write.csv(out, a[[1L]], row.names = FALSE)
cat("DIGESTS", nrow(out), "files\n")
