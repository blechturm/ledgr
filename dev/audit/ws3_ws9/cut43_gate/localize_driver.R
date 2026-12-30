# Runs localize.R over several installed builds, interleaved: one stored run
# per build, then for each repeat every build's history and decision reader,
# then one traced reader of each kind per build. Serial, one R process at a
# time, host plan as found.
#
#   Rscript localize_driver.R <out dir> <registry csv> <protocol folder> <repeats> <label>=<ledgr library> ...
a <- commandArgs(TRUE)
out <- a[[1L]]
registry <- a[[2L]]
protocol <- a[[3L]]
repeats <- as.integer(a[[4L]])
arms <- strsplit(a[-(1:4)], "=", fixed = TRUE)
here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]))
script <- file.path(here, "localize.R")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
rscript <- file.path(R.home("bin"), "Rscript")
call <- function(label, lib, extra) {
  dir <- file.path(out, label)
  args <- c("--vanilla", shQuote(script), shQuote(paste0("--lib=", lib)), shQuote(paste0("--inputs=", registry)),
    shQuote(paste0("--protocol=", protocol)), shQuote(paste0("--store=", file.path(dir, "working.duckdb"))),
    shQuote(paste0("--requests=", file.path(dir, "requests.csv"))), extra)
  status <- system2(rscript, args)
  if (!identical(as.integer(status), 0L)) stop("localize.R failed for ", label, ": ", paste(extra, collapse = " "))
}
for (arm in arms) {
  dir <- file.path(out, arm[[1L]])
  if (!file.exists(file.path(dir, "requests.csv"))) {
    dir.create(dir, showWarnings = FALSE)
    call(arm[[1L]], arm[[2L]], c("--make", "--schedule=none"))
  }
}
stamp <- format(Sys.time(), "%H%M%S")
for (r in seq_len(repeats)) for (arm in arms) for (kind in c("history", "point")) {
  call(arm[[1L]], arm[[2L]], c(paste0("--read=", kind),
    shQuote(paste0("--out=", file.path(out, sprintf("%s_%s_plain_%s_%d", arm[[1L]], kind, stamp, r))))))
}
for (arm in arms) for (kind in c("history", "point")) {
  call(arm[[1L]], arm[[2L]], c(paste0("--read=", kind), "--trace",
    shQuote(paste0("--out=", file.path(out, sprintf("%s_%s_trace_%s", arm[[1L]], kind, stamp))))))
}
cat("LOCALIZE_DONE", stamp, "\n")
