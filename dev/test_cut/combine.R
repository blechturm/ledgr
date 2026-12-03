# Cut 29, LDG-3294: joins run 1 and its supplemental run (plan_runs.R --minus) into one runs
# folder for summary.R: per fault and condition, and per clean condition, the block rows of
# both runs; the meta status is "ok" only when both runs' are; the selection is the full one.
# Fails closed: every row of the earlier run's selection needs its record in --a, every row of
# --added needs its record in --b, and every clean condition of either needs its clean record;
# every portion's metadata must carry the fault, debug and bound of the record it is filed as,
# and its raw rows must be that fault's, as many as the metadata reports.
#   Rscript combine.R --a=<run 1 dir> --b=<supplemental dir> --selection=<full selection.csv>
#     --added=<selection_added.csv> --out=<dir>
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
a <- arg("a"); b <- arg("b"); out <- arg("out")
rd <- function(f) utils::read.csv(f, stringsAsFactors = FALSE, na.strings = character())
base_of <- function(s) sprintf("fault_%s_d%d_b%d", s$fault, s$debug, s$bound)
sa <- rd(file.path(a, "selection.csv")); sb <- rd(arg("added"))
# The condition each record must carry: (fault, debug, bound) of its selection row, or (clean, debug, bound).
ident <- function(s) {
  cl <- unique(s[, c("debug", "bound")])
  data.frame(base = c(base_of(s), sprintf("clean_d%d_b%d", cl$debug, cl$bound)),
             fault = c(s$fault, rep("clean", nrow(cl))), debug = c(s$debug, cl$debug), bound = c(s$bound, cl$bound))
}
ia <- ident(sa); ib <- ident(sb)
need <- c(file.path(a, paste0(ia$base, "_meta.csv")), file.path(b, paste0(ib$base, "_meta.csv")))
want <- rbind(ia, ib)
if (any(!file.exists(need))) stop("missing run records: ", paste(need[!file.exists(need)], collapse = ", "), call. = FALSE)
# Each portion's metadata must carry its condition, and its raw block record must exist when the
# metadata reports blocks, with that many rows.
for (k in seq_along(need)) {
  mf <- need[[k]]; m <- rd(mf); raw <- sub("_meta[.]csv$", ".csv", mf)
  bad <- m$fault != want$fault[[k]] | as.integer(m$debug) != want$debug[[k]] | as.integer(m$bound) != want$bound[[k]]
  if (any(bad)) stop(mf, ": metadata condition ", paste(unique(paste(m$fault, m$debug, m$bound)), collapse = ", "), " is not ",
                     want$fault[[k]], " ", want$debug[[k]], " ", want$bound[[k]], call. = FALSE)
  rr <- if (file.exists(raw)) rd(raw) else data.frame(fault = character())
  if (any(rr$fault != want$fault[[k]])) stop(basename(raw), ": block rows of another fault than ", want$fault[[k]], call. = FALSE)
  if (nrow(rr) != m$blocks[[1L]]) stop(basename(raw), ": ", nrow(rr), " block rows but its metadata reports ", m$blocks[[1L]], call. = FALSE)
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
