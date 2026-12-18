# Cut 44, decision (13): runs fixture_arm.R for several arms, one fresh R
# process each, into <out root>/<label>.
#
#   Rscript fixture_arms.R <source tree> <out root> <label>=<library> [...]
a <- commandArgs(TRUE)
stopifnot(length(a) >= 3L)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])))
stopifnot(!file.exists(a[[2L]]))
dir.create(a[[2L]], recursive = TRUE)
for (arm in a[-(1:2)]) {
  p <- regmatches(arm, regexpr("=", arm, fixed = TRUE), invert = TRUE)[[1L]]
  log <- file.path(a[[2L]], paste0(p[[1L]], ".log"))
  status <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", shQuote(file.path(here, "fixture_arm.R")),
    shQuote(a[[1L]]), shQuote(p[[2L]]), shQuote(file.path(a[[2L]], p[[1L]]))), stdout = log, stderr = log)
  cat("FIXTURES", p[[1L]], "status", status, "\n")
  if (!identical(as.integer(status), 0L)) writeLines(utils::tail(readLines(log), 8L))
}
