# LDG-3285 (supplement re-review 2, P6): the frozen baseline's digests. A
# digest is taken over the file with CRLF line ends read as LF, so a Windows
# and a Unix checkout of the same commit agree. switch_check.R verifies with
# the same function this script freezes with.
#   Rscript baseline_digest.R --baseline=<ldg3285 dir>   (re-freezes every file listed in baseline_manifest.csv)
# or source() it for md5_lf().
md5_lf <- function(path) {
  b <- readBin(path, "raw", file.size(path))
  cr <- which(b == as.raw(13L))
  drop <- cr[cr < length(b) & b[cr + 1L] == as.raw(10L)]
  if (length(drop)) b <- b[-drop]
  tf <- tempfile(); on.exit(unlink(tf))
  writeBin(b, tf)
  unname(tools::md5sum(tf))
}

if (sys.nframe() == 0L) {
  base <- sub("^--baseline=", "", grep("^--baseline=", commandArgs(TRUE), value = TRUE)[[1L]])
  m <- utils::read.csv(file.path(base, "baseline_manifest.csv"), stringsAsFactors = FALSE, colClasses = "character")
  m$md5 <- vapply(file.path(base, m$file), md5_lf, "")
  utils::write.csv(m, file.path(base, "baseline_manifest.csv"), row.names = FALSE)
  cat("froze", nrow(m), "files (CRLF read as LF)\n")
}
