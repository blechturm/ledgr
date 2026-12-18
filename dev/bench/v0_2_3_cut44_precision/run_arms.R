# Cut 44, LDG-3345: runs run_cases.R against several installed arms, one
# fresh R process each, and writes <out dir>/<label>.csv per arm.
#
#   Rscript run_arms.R <out dir> <label>=<library> [<label>=<library> ...]
a <- commandArgs(TRUE)
stopifnot(length(a) >= 2L)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])))
out <- a[[1L]]
stopifnot(!file.exists(out))
dir.create(out, recursive = TRUE)
for (arm in a[-1L]) {
  p <- regmatches(arm, regexpr("=", arm, fixed = TRUE), invert = TRUE)[[1L]]
  status <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", shQuote(file.path(here, "run_cases.R")),
    shQuote(p[[2L]]), shQuote(file.path(out, paste0(p[[1L]], ".csv")))))
  cat("ARM", p[[1L]], "status", status, "\n")
}
info <- sessionInfo()
writeLines(c(R.version.string, paste("platform", info$platform), paste("duckdb", as.character(utils::packageVersion("duckdb")))),
  file.path(out, "platform.txt"))
