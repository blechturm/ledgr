# Rscript --vanilla cost.R EMPTY_DIRECTORY (Windows, 64-bit R)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))))
where <- normalizePath(commandArgs(TRUE)[1L], mustWork = TRUE)
stopifnot(dir.exists(where), !length(list.files(where, all.files = TRUE, no.. = TRUE)))
run <- function(file, ..., log = file) {
  path <- file.path(where, paste0(log, ".log"))
  args <- c(file.path(here, paste0(file, ".R")), where, ...)
  rc <- system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", shQuote(args)), stdout = path, stderr = path)
  if (rc != 0L) stop("See ", path)
}
for (kind in c("two", "one", "trace", "large", "single")) {
  run("build", kind, log = kind)
  run("prepare", kind, log = paste0("prepare-", kind))
}
run("layout")
for (dir in c("bench", "big", "single")) {
  folder <- file.path(where, dir)
  stopifnot(dir.create(folder))
  ops <- c("full", "wide", "split", "point", "history", "nested", "separate")
  if (dir == "single") ops <- c("full", "wide", "split", "cash", "nested", "separate")
  if (dir == "bench") ops <- c(ops, "no_action", "completion", "actions", "valuation", "sizing",
    "overview", "cash", "baseline", "open", "folds", "scores", "both", "grid", "comparison", "metrics")
  for (op in ops) run("measure", folder, op, if (dir == "big") "large" else if (dir == "single") "single", log = paste0(dir, "-", op))
}
run("parts")
run("collate")
