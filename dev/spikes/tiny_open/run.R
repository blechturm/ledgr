# Rscript --vanilla run.R INPUTS BASE_LIB INITIAL_LIB FIXED_LIB NEW_DIR
a <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
stopifnot(length(a) == 5L, !file.exists(a[5]), dir.create(a[5]))
libs <- setNames(a[2:4], c("base", "initial", "fixed"))
stopifnot(length(unique(normalizePath(libs))) == 3L)
orders <- rbind(c(1,2,3), c(3,2,1), c(2,3,1), c(1,3,2), c(3,1,2), c(2,1,3))
fixtures <- c("tiny_bars", "tiny_facts")
tmp <- tempfile(fileext = ".csv")
out <- file.path(a[5], "opens.csv")
for (b in 1:12) {
  order <- orders[(b - 1L) %% 6L + 1L, ]
  for (f in if ((b %% 2 == 0) != (b > 6)) rev(fixtures) else fixtures) {
    for (pos in 1:3) {
      arm <- names(libs)[order[pos]]
      rc <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla",
        shQuote(c(file.path(here, "measure.R"), libs[[arm]], a[1], f, arm, b, pos, tmp))))
      stopifnot(rc == 0L)
      x <- read.csv(tmp)
      stopifnot(nrow(x) == 21L, all(x$block == b & x$fixture == f & x$build == arm & x$position == pos))
      append <- file.exists(out)
      write.table(x, out, append = append, col.names = !append,
                  row.names = FALSE, sep = ",")
      cat(b, f, arm, "complete\n")
    }
  }
}
