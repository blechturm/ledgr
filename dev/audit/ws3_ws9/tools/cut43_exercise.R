# Cut 43 measurement readiness: call the registered Cut 43 cells once each,
# untimed, on preparation inputs, the way the shared runner would launch
# them. It answers one question: do the protocol's own workloads still run on
# this build with rebuilt inputs? Not timing evidence: no host check, no
# pairing, one call, and the inputs are preparation stores.
#
# Usage: Rscript dev/audit/ws3_ws9/tools/cut43_exercise.R <ledgr library> <package root> <registry csv> <observations dir> <out csv> [cell,...]
#
# <registry csv> is a local registry in the protocol's form with one row per
# fixture for the loaded build's store schema. <observations dir> is a local
# folder for the cells' sidecars (created if missing; existing sidecars
# refuse a rerun, as the protocol requires). <out csv> holds no local path.
# Each cell runs in its own fresh process.

a <- commandArgs(trailingOnly = TRUE)
self <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])
protocol_dir <- function(root) file.path(root, "dev", "bench", "timing", "protocols", "cut43-diagnostic-records-1")
if (identical(a[[1L]], "--one")) {
  # --one <lib> <root> <cell>, with --slot= --cell= --arm= --protocol= for the workloads
  lib <- a[[2L]]; root <- a[[3L]]; cell_name <- a[[4L]]
  suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
  source(file.path(root, "dev", "bench", "timing", "protocol.R"))
  spec <- timing_read_protocol(protocol_dir(root))
  cell <- spec$cells[spec$cells$cell == cell_name, , drop = FALSE]
  stopifnot(nrow(cell) == 1L)
  workloads <- new.env()
  sys.source(file.path(spec$dir, "workloads.R"), envir = workloads)
  work <- tempfile("cut43_"); dir.create(work)
  started <- as.double(Sys.time())
  result <- tryCatch(get(cell$workload, envir = workloads, inherits = FALSE)(timing_parse_args(cell$args), work),
    error = function(e) list(error = paste(class(e)[[1L]], conditionMessage(e))))
  ok <- is.null(result$error)
  cat("CUT43", if (ok) "ok" else "error", "|", sprintf("%.1f", as.double(Sys.time()) - started), "|",
    gsub("[\r\n|]+", " ", substr(if (ok) paste(result$work, collapse = " ") else result$error, 1L, 200L)), "|",
    if (ok && cell$clock %in% names(result$seconds)) cell$clock else if (ok) "MISSING" else "", "\n")
  quit(save = "no")
}
stopifnot(length(a) >= 5L)
lib <- normalizePath(a[[1L]], winslash = "/"); root <- normalizePath(a[[2L]], winslash = "/")
observations <- a[[4L]]; out <- a[[5L]]
if (!dir.exists(observations)) dir.create(observations, recursive = TRUE)
Sys.setenv(CUT43_INPUTS = normalizePath(a[[3L]], winslash = "/"),
           CUT43_OBSERVATIONS = normalizePath(observations, winslash = "/"))
source(file.path(root, "dev", "bench", "timing", "protocol.R"))
cells <- timing_read_protocol(protocol_dir(root))$cells$cell
if (length(a) >= 6L) cells <- intersect(cells, strsplit(a[[6L]], ",", fixed = TRUE)[[1L]])
build <- substr(trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]]), 1L, 8L)
rows <- lapply(cells, function(cell) {
  lines <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c(shQuote(self), "--one", shQuote(lib),
    shQuote(root), cell, paste0("--slot=prep-", cell), paste0("--cell=", cell), "--arm=prep",
    shQuote(paste0("--protocol=", protocol_dir(root)))), stdout = TRUE, stderr = TRUE))
  line <- grep("^CUT43 ", lines, value = TRUE)
  f <- if (length(line)) trimws(strsplit(sub("^CUT43 ", "", line[[1L]]), "|", fixed = TRUE)[[1L]]) else
    c("error", "", paste(utils::tail(lines, 2L), collapse = " "), "")
  sidecar <- file.path(observations, paste0("prep-", cell, ".csv"))
  measures <- if (file.exists(sidecar)) {
    s <- utils::read.csv(sidecar, stringsAsFactors = FALSE)
    keep <- s$measure %in% c("validation_s", "validation_peak_out_bytes", "first", "later_s", "rows")
    paste(sprintf("%s=%s", s$measure[keep], substr(s$value[keep], 1L, 24L)), collapse = " ")
  } else ""
  cat(sprintf("%-32s %-5s %6s s  %s\n", cell, f[[1L]], f[[2L]], f[[3L]]))
  data.frame(build = build, cell = cell, outcome = f[[1L]], seconds = f[[2L]], work = f[[3L]],
             clock = f[[4L]], sidecar = measures, stringsAsFactors = FALSE)
})
utils::write.csv(do.call(rbind, rows), out, row.names = FALSE)
