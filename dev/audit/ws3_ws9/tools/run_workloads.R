# Runner readiness: call existing timing-protocol workloads once, untimed,
# against an installed build, the way measure.R would, and record whether
# each still runs. Not timing evidence: no host check, no pairing, one call.
#
# Usage: Rscript --vanilla dev/audit/ws3_ws9/tools/run_workloads.R <ledgr library> <package root> <out csv> <protocol>:<cell>[,<cell>...] [...] [first=<library>] [sidecar=<dir>] [fault=<i>]
#
# Each cell runs in its own fresh R process (this script calls itself with
# --one). Overlay protocols get the package root as their overlay and the
# arm "candidate". Private-input cells are expected to fail here and say so.
#   first=<library>  puts a library ahead of the host's in every cell's
#                    process (a pinned DuckDB); the DuckDB version is recorded
#   sidecar=<dir>    sets WS3_SIDECAR in every cell's process
#   fault=<i>        adds fault=<i> to every cell's arguments: the positive
#                    control of a workload's own economic check, which must
#                    then stop the cell

a <- commandArgs(trailingOnly = TRUE)
self <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])
options_given <- grep("^(first|sidecar|fault)=", a, value = TRUE)
option <- function(name) sub(paste0("^", name, "="), "", grep(paste0("^", name, "="), options_given, value = TRUE))
a <- setdiff(a, options_given)
if (length(option("first"))) .libPaths(c(normalizePath(option("first")[[1L]], winslash = "/"), .libPaths()))
if (identical(a[[1L]], "--one")) {
  lib <- a[[2L]]; root <- a[[3L]]; protocol <- a[[4L]]; cell_name <- a[[5L]]
  if (length(option("sidecar"))) Sys.setenv(WS3_SIDECAR = normalizePath(option("sidecar")[[1L]], winslash = "/"))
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
  if (length(option("fault"))) args$fault <- option("fault")[[1L]]
  work <- tempfile("readiness_"); dir.create(work)
  started <- as.double(Sys.time())
  result <- tryCatch(get(cell$workload, envir = workloads, inherits = FALSE)(args, work),
    error = function(e) list(error = paste(class(e)[[1L]], conditionMessage(e))))
  clocks <- if (is.null(result$error)) paste(sprintf("%s=%.3f", names(result$seconds), result$seconds), collapse = " ") else ""
  recorded <- if (is.null(result$error) && cell$clock %in% names(result$seconds)) cell$clock else if (is.null(result$error)) "MISSING" else ""
  cat("READINESS", if (is.null(result$error)) "ok" else "error", "|",
    sprintf("%.1f", as.double(Sys.time()) - started), "|",
    gsub("[\r\n|]+", " ", substr(if (is.null(result$error)) paste(result$work, collapse = " ") else result$error, 1L, 220L)), "|",
    recorded, "|", clocks, "\n")
  quit(save = "no")
}
lib <- normalizePath(a[[1L]], winslash = "/"); root <- normalizePath(a[[2L]], winslash = "/"); out <- a[[3L]]
rscript <- file.path(R.home("bin"), "Rscript")
# sidecar=auto: a scratch directory of this run; its rows are collected into
# <out>_sidecar.csv at the end.
sidecar <- option("sidecar")
if (identical(sidecar, "auto")) {
  sidecar <- file.path(tempdir(), "ws3_sidecar"); dir.create(sidecar)
  options_given[startsWith(options_given, "sidecar=")] <- paste0("sidecar=", normalizePath(sidecar, winslash = "/"))
}
rows <- list(); sidecar_rows <- list()
for (group in a[-(1:3)]) {
  protocol <- sub(":.*", "", group)
  for (cell in strsplit(sub("^[^:]*:", "", group), ",", fixed = TRUE)[[1L]]) {
    lines <- suppressWarnings(system2(rscript, c("--vanilla", shQuote(self), "--one", shQuote(lib), shQuote(root), protocol, cell,
      shQuote(options_given)), stdout = TRUE, stderr = TRUE))
    hit <- grep("^READINESS ", lines, value = TRUE)
    part <- if (length(hit)) trimws(strsplit(sub("^READINESS ", "", hit[[1L]]), "|", fixed = TRUE)[[1L]]) else
      c("process failed", "", paste(utils::tail(lines, 2L), collapse = " "))
    part <- c(part, rep("", 5L))[1:5]
    rows[[length(rows) + 1L]] <- data.frame(protocol = protocol, cell = cell, outcome = part[[1L]], seconds = part[[2L]],
      detail = substr(part[[3L]], 1L, 220L), recorded_clock = part[[4L]], clocks = part[[5L]], stringsAsFactors = FALSE)
    # The slot's sidecar row, labelled with its cell.
    if (length(sidecar)) for (file in list.files(sidecar, pattern = "^slot_[0-9]+[.]csv$", full.names = TRUE)) {
      row <- utils::read.csv(file, stringsAsFactors = FALSE); unlink(file)
      sidecar_rows[[length(sidecar_rows) + 1L]] <- cbind(cell = cell, row[setdiff(names(row), "pid")])
    }
    cat(sprintf("%-22s %-22s %s %s  %s\n", basename(protocol), cell, part[[1L]], part[[2L]], part[[5L]]))
  }
}
result <- do.call(rbind, rows)
result$build <- trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]])
result$duckdb <- as.character(utils::packageVersion("duckdb"))
if (length(option("fault"))) result$fault <- option("fault")[[1L]]
utils::write.csv(result, out, row.names = FALSE, fileEncoding = "UTF-8")
if (length(sidecar_rows)) utils::write.csv(do.call(rbind, sidecar_rows), sub("[.]csv$", "_sidecar.csv", out), row.names = FALSE, fileEncoding = "UTF-8")
