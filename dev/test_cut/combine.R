# Cut 29, LDG-3294: joins run 1 and its supplemental run (plan_runs.R --minus) into one runs
# folder for summary.R: per fault and condition, and per clean condition, the block rows of
# both runs; the meta status is "ok" only when both runs' are; the selection is the full one.
# Fails closed: every row of the earlier run's selection needs its record in --a, every row of
# --added needs its record in --b, and every clean condition of either needs its clean record.
#   Rscript combine.R --a=<run 1 dir> --b=<supplemental dir> --selection=<full selection.csv>
#     --added=<selection_added.csv> --out=<dir>
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
a <- arg("a"); b <- arg("b"); out <- arg("out")
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, na.strings = character())
base_of <- function(s) sprintf("fault_%s_d%d_b%d", s$fault, s$debug, s$bound)
clean_of <- function(s) unique(sprintf("clean_d%d_b%d", s$debug, s$bound))
sa <- rd(file.path(a, "selection.csv")); sb <- rd(arg("added"))
need <- c(file.path(a, paste0(c(base_of(sa), clean_of(sa)), "_meta.csv")), file.path(b, paste0(c(base_of(sb), clean_of(sb)), "_meta.csv")))
if (any(!file.exists(need))) stop("missing run records: ", paste(need[!file.exists(need)], collapse = ", "), call. = FALSE)
# Each portion's raw block record must exist when its metadata reports blocks, with that many rows.
for (mf in need) {
  m <- rd(mf); raw <- sub("_meta[.]csv$", ".csv", mf)
  n_raw <- if (file.exists(raw)) nrow(rd(raw)) else 0L
  if (n_raw != m$blocks[[1L]]) stop(basename(raw), ": ", n_raw, " block rows but its metadata reports ", m$blocks[[1L]], call. = FALSE)
}
dir.create(out, recursive = TRUE, showWarnings = FALSE)
file.copy(arg("selection"), file.path(out, "selection.csv"), overwrite = TRUE)
bases <- unique(sub("_meta[.]csv$", "", basename(need)))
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
