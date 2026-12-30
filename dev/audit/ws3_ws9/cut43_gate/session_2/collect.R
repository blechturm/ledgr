# Collects the record of the second Cut 43 gate session into this folder:
# copies of the harness record files of both stages, the slot sidecars bound
# into one file per stage, the runner logs, what the driver printed and the
# driver. The home directory is written <home>. Copies only; nothing is
# computed.
# Usage: collect.R <records root> <prelim driver output> <window driver output> <driver> <out dir>
a <- commandArgs(TRUE)
stopifnot(length(a) == 5L)
root <- a[[1L]]
out <- a[[5L]]
redact <- function(x) gsub("[A-Za-z]:[/\\\\]+Users[/\\\\]+[^/\\\\ \"']+", "<home>", x)
text_copy <- function(from, to) {
  x <- readLines(from, warn = FALSE)
  x <- x[!grepl("^\\[exited with code", x)]
  while (length(x) && !nzchar(x[[length(x)]])) x <- x[-length(x)]
  writeLines(redact(x), to, useBytes = TRUE)
}
stage <- function(name, record, driver_output) {
  dir <- file.path(out, name)
  dir.create(dir, showWarnings = FALSE, recursive = TRUE)
  attempt <- file.path(root, record, "attempt-1")
  for (f in c("raw.csv", "host.csv", "session.csv", "plan.csv")) {
    stopifnot(file.copy(file.path(attempt, f), file.path(dir, f), overwrite = TRUE))
  }
  stopifnot(file.copy(file.path(root, record, "labels.csv"), file.path(dir, "labels.csv"), overwrite = TRUE))
  slots <- read.csv(file.path(attempt, "raw.csv"), colClasses = "character", stringsAsFactors = FALSE)$slot
  sides <- file.path(root, paste0(record, "-observations"), paste0(slots, ".csv"))
  stopifnot(all(file.exists(sides)))
  obs <- do.call(rbind, lapply(sides, read.csv, colClasses = "character", stringsAsFactors = FALSE))
  write.csv(obs, file.path(dir, "observations.csv"), row.names = FALSE)
  text_copy(file.path(root, paste0(record, "-tmp"), "runner.err"), file.path(dir, "runner_log.txt"))
  text_copy(driver_output, file.path(dir, "driver_output.txt"))
  cat(sprintf("%s: %d slots, %d observation rows\n", name, length(slots), nrow(obs)))
}
stage("prelim", "prelim", a[[2L]])
stage("window", "gate2", a[[3L]])
for (f in c("read_cells_by_part.csv", "slots_with_observations.csv")) {
  stopifnot(file.copy(file.path(root, "gate2-parts", f), file.path(out, "window", f), overwrite = TRUE))
}
text_copy(a[[4L]], file.path(out, "run-gate-2.ps1"))
files <- list.files(out, recursive = TRUE, full.names = TRUE)
named <- vapply(files, function(f) any(grepl("Users[/\\\\]", readLines(f, warn = FALSE))), logical(1))
cat("files:", length(files), " naming a user directory:", sum(named), "\n")
if (any(named)) print(basename(files[named]))
