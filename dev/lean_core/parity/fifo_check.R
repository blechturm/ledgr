# The FIFO corpus check on the switched package (Cut 28, LDG-3288
# obligation O3, extended to the opening-import and terminal-disposition
# streams per deletion-readiness addendum 1, rule 8; run by LDG-3292).
# It runs, each as a fresh Rscript:
#   - fifo_population.R on the two independent test-suite captures of the
#     pin (Cut 22 decision 8: the same ordered population, key by key);
#   - fifo_parity.R with debug off and on (the captured calls, the kernel
#     streams, the two caller streams, the mutations, the static calls);
#   - fifo_simple_cases.R with debug off and on;
# into --scratch, then requires: every compared call, stream step and
# caller-stream step identical in both modes; every economic input refusal
# identical in both modes and every shape-only one with debug on; every
# simple case on its expected path; every mutation failing parity in both
# modes, the two simple-path ones reached with debug on and the control not;
# the unmutated copy reproducing the package from the installed source;
# every static call allowed; and nothing in R/ referencing dev/lean_core.
# With --evidence=<dir>, the scratch CSVs must also equal that directory's
# (a committed run reproduces).
#
#   Rscript fifo_check.R --lib=<installed switched library>
#     --captures=<recorder lot captures> --tests=<test-suite capture> --tests2=<second capture>
#     --pin=<fifo_pin_capture.R output> --src=<R/lot-accounting.R of the build>
#     --terminal=<R/terminal-outcomes.R of the build> --scratch=<empty dir> [--evidence=<dir>]
#
# The pin's live parts are captured first, on the pin library in their own
# process (fifo_pin_capture.R). Exits with status 1 on any difference or failure.

here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/"))
arg <- function(name, default = NULL) {
  hit <- grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE)
  if (!length(hit)) { if (!is.null(default)) return(default); stop("--", name, "= is required", call. = FALSE) }
  sub(paste0("^--", name, "="), "", hit[[1L]])
}
scratch <- arg("scratch")
dir.create(scratch, recursive = TRUE, showWarnings = FALSE)
if (length(list.files(scratch))) stop("--scratch= must be empty", call. = FALSE)
repo <- normalizePath(file.path(here, "..", "..", ".."), winslash = "/")
rscript <- file.path(R.home("bin"), "Rscript")
problems <- character()
run <- function(script, ...) {
  log <- file.path(scratch, paste0(sub("[.]R$", "", script), "_", length(list.files(scratch, "[.]log$")) + 1L, ".log"))
  status <- system2(rscript, c(file.path(here, script), ...), stdout = log, stderr = log)
  if (!identical(status, 0L)) problems <<- c(problems, sprintf("%s %s exited with status %s", script, paste(c(...)[grepl("^--debug", c(...))], collapse = ""), status))
  invisible(status)
}
run("fifo_population.R", paste0("--a=", arg("tests")), paste0("--b=", arg("tests2")), paste0("--out=", file.path(scratch, "fifo_population.csv")))
for (mode in c("0", "1")) {
  run("fifo_parity.R", paste0("--lib=", arg("lib")), paste0("--debug=", mode), paste0("--captures=", arg("captures")),
      paste0("--tests=", arg("tests")), paste0("--pin=", arg("pin")), paste0("--src=", arg("src")),
      paste0("--terminal=", arg("terminal")), paste0("--out=", scratch))
  run("fifo_simple_cases.R", paste0("--lib=", arg("lib")), paste0("--debug=", mode), paste0("--pin=", arg("pin")),
      paste0("--out=", file.path(scratch, paste0("fifo_simple_cases_debug", mode, ".csv"))))
}

read <- function(f) {
  p <- file.path(scratch, f)
  if (!file.exists(p)) { problems <<- c(problems, paste(f, "missing")); return(NULL) }
  utils::read.csv(p, stringsAsFactors = FALSE)
}
for (mode in c("0", "1")) {
  tag <- paste0("_debug", mode)
  p <- read(paste0("fifo_parity", tag, ".csv"))
  if (!is.null(p)) {
    compared <- p$calls - p$mocked_not_compared
    for (col in c("identical", "inputs_kept", "ownership", "leg_fees")) {
      short <- p$source[p[[col]] != compared]
      if (length(short)) problems <- c(problems, paste(col, "short on", short, "debug", mode))
    }
    short <- p$source[p$refusals_identical != p$refusals_compared]
    if (length(short)) problems <- c(problems, paste("refusals_identical short on", short, "debug", mode))
  }
  cl <- read(paste0("fifo_test_callers", tag, ".csv"))
  if (!is.null(cl) && any(cl$identical != cl$compared)) problems <- c(problems, paste("caller traffic differs, debug", mode))
  i <- read(paste0("fifo_input_refusals", tag, ".csv"))
  if (!is.null(i)) {
    if (i$identical[[1L]] != i$calls[[1L]]) problems <- c(problems, paste("an economic input refusal differs, debug", mode))
    if (mode == "1" && i$identical[[2L]] != i$calls[[2L]]) problems <- c(problems, "a shape-only input refusal differs with debug on")
  }
  s <- read(paste0("fifo_streams", tag, ".csv"))
  if (!is.null(s) && length(short <- s$stream[s$identical != s$steps])) problems <- c(problems, paste("stream", short, "differs, debug", mode))
  cs <- read(paste0("fifo_caller_streams", tag, ".csv"))
  if (!is.null(cs)) {
    if (length(short <- cs$stream[cs$identical != cs$steps])) problems <- c(problems, paste("caller stream", short, "differs, debug", mode))
    if (!all(c("ledgr_lot_book_from_opening", "ledgr_disposition_post") %in% cs$caller)) problems <- c(problems, "a caller stream family is missing")
  }
  sc <- read(paste0("fifo_simple_cases", tag, ".csv"))
  if (!is.null(sc) && !all(sc$ok)) problems <- c(problems, paste("simple case", sc$case[!sc$ok], "fails, debug", mode))
  m <- read(paste0("fifo_mutations", tag, ".csv"))
  if (!is.null(m)) {
    control <- startsWith(m$mutation, "control_")
    simple <- startsWith(m$mutation, "simple_")
    if (nrow(m) != 9L || sum(control) != 1L || sum(simple) != 2L) problems <- c(problems, "expected eight mutations and one control")
    if (!all(m$fails_parity[!control])) problems <- c(problems, paste("mutation passes parity:", m$mutation[!control & !m$fails_parity], "debug", mode))
    if (mode == "1" && !all(m$reached[simple] %in% TRUE)) problems <- c(problems, "a simple-path mutation is not reached")
    if (mode == "1" && !all(m$reached[control] %in% FALSE)) problems <- c(problems, "the unrelated-error control counts as reached")
    if (!all(m$unmutated_copy_identical) || !all(m$source_is_installed)) problems <- c(problems, paste("the mutation source is not the installed kernel, debug", mode))
  }
  k <- read(paste0("fifo_calls", tag, ".csv"))
  if (!is.null(k) && !all(k$allowed)) problems <- c(problems, paste("the kernel calls", k$ledgr_function[!k$allowed]))
}
if (nzchar(ev <- arg("evidence", ""))) {
  for (f in list.files(scratch, pattern = "^fifo_.*[.]csv$")) {
    a <- if (file.exists(file.path(ev, f))) readLines(file.path(ev, f), warn = FALSE) else "<missing>"
    if (!identical(a, readLines(file.path(scratch, f), warn = FALSE))) problems <- c(problems, paste(f, "differs from", ev))
  }
}
git <- function(...) suppressWarnings(system2("git", c("-C", repo, ...), stdout = TRUE, stderr = FALSE))
if (length(git("grep", "-l", "lean_core", "--", "R"))) problems <- c(problems, "R/ references dev/lean_core")

if (length(problems)) {
  cat("CHECK FAILED\n", paste0("- ", problems, "\n"), sep = "")
  quit(status = 1L)
}
cat("CHECK PASSED: the test-suite populations agree; every compared call, kernel stream step and opening-import and",
    "terminal-disposition step is identical to the pin's with debug off and on; every mutation fails parity;",
    "the kernel calls only its own functions and the shared validators\n")
