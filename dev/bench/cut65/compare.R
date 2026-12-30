library(ledgr)
source(commandArgs(TRUE)[1])
main <- function(dir, mode) {
  v <- read65_prepare(tempfile(fileext=".duckdb"))
  on.exit(ledgr_snapshot_close(v$s))
  for (op in c("reopen","long","trades","panel","filter","save")) {
    path <- file.path(dir, paste0(op, ".rds"))
    result <- read65_call(op, v, 1L)
    if (op == "trades") stopifnot(("status" %in% names(result)) == (mode == "compare"))
    value <- read65_comparable(op, v, result)
    if (mode == "record") {
      stopifnot(!file.exists(path))
      saveRDS(value, path, compress = FALSE)
    } else {
      old <- readRDS(path)
      if (!identical(old, value)) print(head(all.equal(old, value)))
      stopifnot(identical(old, value))
    }
    cat(op, mode, NROW(value), digest::digest(value, algo="sha256", serializeVersion=2L), "\n")
  }
}
main(commandArgs(TRUE)[2],commandArgs(TRUE)[3])
