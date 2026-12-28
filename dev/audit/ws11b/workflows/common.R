# Shared setup for the WS11b workflow probes.
# Usage: Rscript taskN.R <lib> <scratch> <evidence_dir> [mode]
# <lib> is the audit library holding the installed baseline ledgr; it goes first
# on the library path. Stores live under <scratch>; the probe log goes to
# <evidence_dir>/<task>.txt with the scratch path masked.

wf_args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(wf_args) >= 3L)
wf_lib <- wf_args[[1L]]
wf_scratch <- normalizePath(wf_args[[2L]], winslash = "/", mustWork = FALSE)
wf_evidence <- normalizePath(wf_args[[3L]], winslash = "/", mustWork = FALSE)
wf_mode <- if (length(wf_args) >= 4L) wf_args[[4L]] else "main"
.libPaths(c(wf_lib, .libPaths()))
dir.create(file.path(wf_scratch, "tmp"), recursive = TRUE, showWarnings = FALSE)
dir.create(wf_evidence, recursive = TRUE, showWarnings = FALSE)
Sys.setenv(TMPDIR = file.path(wf_scratch, "tmp"))

suppressPackageStartupMessages({
  library(ledgr)
  library(dplyr)
  library(tidyr)
})

wf_open_log <- function(task) {
  path <- file.path(wf_evidence, paste0(task, if (wf_mode == "main") "" else paste0("_", wf_mode), ".txt"))
  con <- file(path, open = "wt", encoding = "UTF-8")
  assign("wf_log", con, envir = globalenv())
  writeLines(c(
    paste0("# ", task, " (", wf_mode, ")"),
    paste0("ledgr ", as.character(utils::packageVersion("ledgr")),
           " from ", if (identical(dirname(find.package("ledgr")), normalizePath(wf_lib, winslash = "/"))) "<audit-lib>" else "<other-lib>"),
    paste0("R ", getRversion(), "; dplyr ", utils::packageVersion("dplyr")),
    ""
  ), con)
  invisible(con)
}

wf_mask <- function(x) {
  x <- gsub(wf_scratch, "<scratch>", x, fixed = TRUE)
  x <- gsub(gsub("/", "\\\\", wf_scratch, fixed = TRUE), "<scratch>", x, fixed = TRUE)
  x <- gsub(normalizePath(tempdir(), winslash = "/"), "<tempdir>", x, fixed = TRUE)
  x
}

note <- function(...) writeLines(wf_mask(paste0(...)), wf_log)

show <- function(label, x, width = 100L) {
  old <- options(width = width)
  on.exit(options(old))
  out <- utils::capture.output(print(x))
  writeLines(c(paste0("## ", label), wf_mask(out), ""), wf_log)
  invisible(x)
}

# Evaluate expr; on error record the class chain and message, return the condition.
attempt <- function(label, expr, width = 100L, print_value = TRUE) {
  value <- tryCatch(expr, error = function(e) e)
  if (inherits(value, "error")) {
    writeLines(c(paste0("## ", label, " -> ERROR"),
                 paste0("class: ", paste(class(value), collapse = ", ")),
                 wf_mask(paste0("message: ", conditionMessage(value))), ""), wf_log)
  } else if (print_value) {
    show(label, value, width = width)
  }
  invisible(value)
}

check <- function(label, ok) {
  ok <- isTRUE(ok)
  writeLines(paste0(if (ok) "CHECK PASS: " else "CHECK FAIL: ", label), wf_log)
  invisible(ok)
}

wf_store <- function(name) {
  path <- file.path(wf_scratch, paste0(name, ".duckdb"))
  if (file.exists(path)) unlink(path)
  if (file.exists(paste0(path, ".wal"))) unlink(paste0(path, ".wal"))
  path
}
