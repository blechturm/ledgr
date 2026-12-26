# Combine observations without comparing timing noise as deterministic evidence.
arg <- commandArgs(TRUE)
src <- arg[1]
dst <- arg[2]
if (!dir.exists(dst)) dir.create(dst, recursive = TRUE)
inputs <- list.files(file.path(src, c("timed", "traces", "whatif")), full.names = TRUE)
for (kind in c("sweep", "walk")) {
  runs <- grep(paste0("-", kind, "-1000-.*-facts.csv$"), inputs, value = TRUE)
  stopifnot(length(runs) == if (kind == "walk") 8L else 12L)
  ref <- readLines(runs[1])
  for (run in runs) if (!identical(readLines(run), ref)) stop("Mismatch in ", run)
  message(kind, ": ", length(ref)-1L, " rows match in ", length(runs), " files")
}
for (tag in c("clock", "events", "samples", "bind", "alloc")) {
  files <- grep(paste0(if (!tag %in% c("alloc", "bind")) "-1000-.*" else "", "-", tag, ".csv$"), inputs, value = TRUE)
  tab <- do.call(rbind, lapply(files, read.csv))
  tab[] <- lapply(tab, function(col) if (is.double(col)) round(col, 4L) else col)
  write.csv(tab, file.path(dst, paste0(tag, ".csv")), row.names = FALSE)
}
