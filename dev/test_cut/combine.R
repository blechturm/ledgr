# Cut 29, LDG-3294: joins run 1 and its supplemental run (plan_runs.R --minus) into one runs
# folder for summary.R: per fault and condition, and per clean condition, the block rows of
# both runs; the meta status is "ok" only when both runs' are; the selection is the full one.
#   Rscript combine.R --a=<run 1 dir> --b=<supplemental dir> --selection=<full selection.csv> --out=<dir>
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
a <- arg("a"); b <- arg("b"); out <- arg("out"); dir.create(out, recursive = TRUE, showWarnings = FALSE)
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, na.strings = character())
file.copy(arg("selection"), file.path(out, "selection.csv"), overwrite = TRUE)
bases <- unique(sub("_meta[.]csv$", "", c(list.files(a, "_meta[.]csv$"), list.files(b, "_meta[.]csv$"))))
for (x in bases) {
  metas <- Filter(file.exists, file.path(c(a, b), paste0(x, "_meta.csv")))
  m <- do.call(rbind, lapply(metas, rd))
  m1 <- m[1L, ]; m1$status <- if (all(m$status == "ok")) "ok" else m$status[m$status != "ok"][[1L]]
  m1$note <- paste(unique(m$note[!is.na(m$note) & nzchar(m$note)]), collapse = " | "); m1$blocks <- sum(m$blocks)
  utils::write.csv(m1, file.path(out, paste0(x, "_meta.csv")), row.names = FALSE)
  rows <- Filter(file.exists, file.path(c(a, b), paste0(x, ".csv")))
  if (length(rows)) utils::write.csv(do.call(rbind, lapply(rows, rd)), file.path(out, paste0(x, ".csv")), row.names = FALSE)
}
cat(length(bases), "run records combined\n")
