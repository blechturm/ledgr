# One untimed call per fresh process and operation on the same closed control.
# Run from the repository root with the selected arm first in R_LIBS.
library(ledgr)
stopifnot(capabilities("profmem"), !ledgr:::.ledgr_debug,
          identical(normalizePath(dirname(find.package("ledgr"))), normalizePath(.libPaths()[1])))
source("dev/bench/timing/protocols/cut65-retained-1/workloads.R")
args <- commandArgs(TRUE)
observe <- function(op) {
  path <- tempfile()
  v <- read65_prepare(tempfile(fileext=".duckdb"))
  on.exit(ledgr_snapshot_close(v$s))
  gc()
  prior <- ps::ps_memory_info()[["peak_wset"]]
  Rprofmem(path, threshold = 0)
  result <- tryCatch(read65_call(op, v, 1L), finally = Rprofmem(NULL))
  peak <- ps::ps_memory_info()[["peak_wset"]]
  value <- read65_comparable(op, v, result)
  raw <- readLines(path, warn = FALSE)
  sizes <- as.double(sub(" .*", "", grep("^[0-9]+ ", raw, value = TRUE)))
  stopifnot(length(sizes) > 0L, all(is.finite(sizes)), is.finite(peak), is.finite(prior))
  data.frame(operation = op, allocations = length(sizes), bytes = sum(sizes),
             prior_peak_wset = prior, peak_wset = peak,
             result = digest::digest(value, algo = "sha256", serializeVersion = 2L))
}
stopifnot(!file.exists(args[2]))
utils::write.csv(observe(args[1]), args[2], row.names = FALSE)
