a <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
stopifnot(length(a) == 2L, file.exists(a[1]), dir.create(a[2]))
fixtures <- rep(c("tiny_bars", "tiny_facts", "tiny_facts", "tiny_bars"), 3)
for (i in seq_along(fixtures)) {
  rc <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", shQuote(file.path(here, "components.R")),
    shQuote(a[1]), fixtures[i], i, shQuote(a[2])))
  stopifnot(rc == 0L)
  message(i, " ", fixtures[i])
}
d <- do.call(rbind, lapply(seq_along(fixtures), function(i) read.csv(file.path(a[2], paste0("component-", i, ".csv")))))
write.csv(d, file.path(a[2], "components.csv"), row.names = FALSE)
