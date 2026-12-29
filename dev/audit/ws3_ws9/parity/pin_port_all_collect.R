# Combine serial step folders. Later folders replace earlier attempts of a
# workload, including all its comparisons; do not blend stale failed attempts.
# Rscript --vanilla pin_port_all_collect.R <parity dir> <fresh out> <step dir> ...
a <- commandArgs(TRUE)
Sys.setenv(TMPDIR = "E:/ledgr-tmp/pin-port-all", TMP = "E:/ledgr-tmp/pin-port-all", TEMP = "E:/ledgr-tmp/pin-port-all")
source(file.path(a[[1L]], "compare.R"))
out <- a[[2L]]; dir.create(out, recursive = TRUE, showWarnings = FALSE)
all <- list(); suffixes <- c("_runs", "", "_stages", "_not_compared")
build <- NULL
for (folder in a[-c(1L, 2L)]) {
  run_file <- list.files(folder, pattern = "^pin_port_all_.*_runs[.]csv$", full.names = TRUE)
  stopifnot(length(run_file) == 1L)
  b <- sub("^pin_port_all_(.*)_runs[.]csv$", "\\1", basename(run_file))
  if (is.null(build)) build <- b else stopifnot(identical(build, b))
  ids <- read.csv(run_file, stringsAsFactors = FALSE)$case
  for (s in suffixes) {
    slot <- if (nzchar(s)) s else "differences"
    d <- read.csv(file.path(folder, paste0("pin_port_all_", b, s, ".csv")), stringsAsFactors = FALSE)
    old <- all[[slot]]
    if (!is.null(old)) {
      key <- if (s == "_runs") old$case else if (s == "_not_compared") old$workload else sub("/.*$", "", old$case)
      old <- old[!key %in% ids, , drop = FALSE]
    }
    all[[slot]] <- rbind(old, d)
  }
}
for (s in suffixes) write.csv(all[[if (nzchar(s)) s else "differences"]], file.path(out, paste0("pin_port_all_", build, s, ".csv")), row.names = FALSE, fileEncoding = "UTF-8")
k <- difference_kinds(all[["differences"]])
if (is.null(k)) k <- data.frame(table = character(), column = character(), status = character(), comparisons = integer(), which = character(), max_abs = numeric(), example_oracle = character(), example_now = character())
k$build <- rep(build, nrow(k))
write.csv(k, file.path(out, paste0("pin_port_all_", build, "_kinds.csv")), row.names = FALSE, fileEncoding = "UTF-8")
print(table(all[["_runs"]]$outcome))
