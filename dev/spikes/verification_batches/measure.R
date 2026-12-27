# Fresh scratch only. Component comparison with the installed Cut 57 inputs.
a <- commandArgs(TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
root <- normalizePath(file.path(here, "../../.."))
stopifnot(length(a) == 2L, file.exists(a[1]), !dir.exists(a[2]))
call_script <- function(script, ...) {
  rc <- system2(file.path(R.home("bin"), "Rscript"),
    c("--vanilla", shQuote(file.path(here, script)), shQuote(c(...))))
  stopifnot(rc == 0L)
}
for (fixture in c("sharadar", "large_facts", "sparse-key", "wide-key",
                  "sparse-interleaved", "matched-interleaved", "wide-interleaved", "matched-key")) {
  other <- if (fixture == "sharadar") "fused" else "late"
  for (threads in if (grepl("-", fixture)) "1" else c("default", "1")) {
    for (i in 1:2) {
      arms <- c("current", other)
      for (arm in if (i == 1) arms else rev(arms)) {
        call_script("run.R", a[2], fixture, threads, arm, i, a[1])
      }
    }
  }
}
call_script("compare.R", a[2], a[2], root)
