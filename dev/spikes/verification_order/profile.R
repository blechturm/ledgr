# Arguments are the retained inputs CSV and a new scratch directory.
a <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
stopifnot(length(a) == 2L, file.exists(a[1]), dir.create(a[2]))
arms <- c("current", "slice", "boundary")
for (threads in c("default", "1")) for (i in 1:2) {
  for (mode in if (i == 1) arms else rev(arms)) {
    rc <- system2(file.path(R.home("bin"), "Rscript"),
      c("--vanilla", shQuote(file.path(here, "measure.R")), shQuote(a), threads, mode, i))
    stopifnot(rc == 0L)
    load_arm <- function(t, m, j) readRDS(file.path(a[2], paste0(t, "_", m, "_", j, ".rds")))
    stopifnot(identical(load_arm(threads, mode, i), load_arm("default", "current", 1)))
  }
}
