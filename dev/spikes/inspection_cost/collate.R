where <- commandArgs(TRUE)[1L]
out <- file.path(where, "observations")
stopifnot(dir.exists(out) || dir.create(out))
join <- function(files) do.call(rbind, lapply(files, read.csv))
emit <- function(x, name) {
  x[] <- lapply(x, function(col) if (is.double(col)) round(col, 7) else col)
  write.csv(x, file.path(out, paste0(name, ".csv")), row.names = FALSE)
}
readings <- function(folder) {
  x <- join(list.files(file.path(where, folder), pattern = "[.]csv$", full.names = TRUE))
  x$fixture <- if (folder == "single") "single" else if (folder == "big") "large" else ifelse(x$op %in%
    c("baseline", "open", "folds", "scores", "both", "grid", "comparison", "metrics"), "two", "trace")
  x
}
emit(rbind(readings("bench"), readings("big"), readings("single")), "reads")
emit(join(file.path(where, c("one-grid.csv", "two-grid.csv"))), "grid")
for (name in c("layout", "parts")) emit(read.csv(file.path(where, paste0(name, ".csv"))), name)
build <- function(kind) {
  lines <- readLines(file.path(where, paste0(kind, ".log")))
  seconds <- function(label) scan(text = lines[match(label, lines) + 2L], quiet = TRUE)[3L]
  saved <- strsplit(grep("^saved ", lines, value = TRUE), " +")[[1L]]
  data.frame(kind, prepare_s = seconds("prepare"), sealed = as.numeric(sub("sealed ", "", grep("^sealed ", lines, value = TRUE))),
             run_s = seconds("warm"), closed = as.numeric(saved[2L]), total_s = as.numeric(saved[4L]))
}
emit(do.call(rbind, lapply(c("one", "two", "trace", "large", "single"), build)), "build")
