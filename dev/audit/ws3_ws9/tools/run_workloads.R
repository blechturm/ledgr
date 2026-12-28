# Runner readiness: call existing timing-protocol workloads once, untimed,
# against an installed build, the way measure.R would, and record whether
# each still runs. Not timing evidence: no host check, no pairing, one call.
#
# Usage: Rscript --vanilla dev/audit/ws3_ws9/tools/run_workloads.R <ledgr library> <package root> <out csv> <protocol>:<cell>[,<cell>...] [...] [first=<library>]
#
# Each cell runs in its own fresh R process (this script calls itself with
# --one). Overlay protocols get the package root as their overlay and the
# arm "candidate". Private-input cells are expected to fail here and say so.
# `first=<library>` puts a library ahead of the host's in every cell's
# process (a pinned DuckDB); the result then records the DuckDB version used.

a <- commandArgs(trailingOnly = TRUE)
self <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])
first <- sub("^first=", "", grep("^first=", a, value = TRUE))
a <- a[!startsWith(a, "first=")]
if (length(first)) .libPaths(c(normalizePath(first[[1L]], winslash = "/"), .libPaths()))
if (identical(a[[1L]], "--one")) {
  lib <- a[[2L]]; root <- a[[3L]]; protocol <- a[[4L]]; cell_name <- a[[5L]]
  suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
  source(file.path(root, "dev/bench/timing/protocol.R"))
  # A protocol is named by its folder under dev/bench/timing/protocols, or by
  # a path relative to the package root (a draft that is not registered yet).
  spec <- timing_read_protocol(if (dir.exists(file.path(root, protocol))) file.path(root, protocol) else
    file.path(root, "dev/bench/timing/protocols", protocol))
  cell <- spec$cells[spec$cells$cell == cell_name, , drop = FALSE]
  stopifnot(nrow(cell) == 1L)
  workloads <- new.env()
  sys.source(file.path(spec$dir, "workloads.R"), envir = workloads)
  args <- timing_parse_args(cell$args)
  args[c(".overlay", ".arm")] <- list(root, "candidate")
  work <- tempfile("readiness_"); dir.create(work)
  started <- as.double(Sys.time())
  result <- tryCatch(get(cell$workload, envir = workloads, inherits = FALSE)(args, work),
    error = function(e) list(error = paste(class(e)[[1L]], conditionMessage(e))))
  cat("READINESS", if (is.null(result$error)) "ok" else "error", "|",
    sprintf("%.1f", as.double(Sys.time()) - started), "|",
    gsub("[\r\n|]+", " ", substr(if (is.null(result$error)) paste(result$work, collapse = " ") else result$error, 1L, 220L)), "\n")
  quit(save = "no")
}
lib <- normalizePath(a[[1L]], winslash = "/"); root <- normalizePath(a[[2L]], winslash = "/"); out <- a[[3L]]
rscript <- file.path(R.home("bin"), "Rscript")
rows <- list()
for (group in a[-(1:3)]) {
  protocol <- sub(":.*", "", group)
  for (cell in strsplit(sub("^[^:]*:", "", group), ",", fixed = TRUE)[[1L]]) {
    lines <- suppressWarnings(system2(rscript, c("--vanilla", shQuote(self), "--one", shQuote(lib), shQuote(root), protocol, cell,
      if (length(first)) shQuote(paste0("first=", first[[1L]]))), stdout = TRUE, stderr = TRUE))
    hit <- grep("^READINESS ", lines, value = TRUE)
    part <- if (length(hit)) trimws(strsplit(sub("^READINESS ", "", hit[[1L]]), "|", fixed = TRUE)[[1L]]) else
      c("process failed", "", paste(utils::tail(lines, 2L), collapse = " "))
    rows[[length(rows) + 1L]] <- data.frame(protocol = protocol, cell = cell, outcome = part[[1L]], seconds = part[[2L]],
      detail = substr(part[[3L]], 1L, 220L), stringsAsFactors = FALSE)
    cat(sprintf("%-22s %-22s %s %s\n", protocol, cell, part[[1L]], part[[2L]]))
  }
}
result <- do.call(rbind, rows)
result$build <- trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]])
result$duckdb <- as.character(utils::packageVersion("duckdb"))
utils::write.csv(result, out, row.names = FALSE, fileEncoding = "UTF-8")
