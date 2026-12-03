# Cut 29, LDG-3294 (and run 2 of LDG-3298): one fresh R process runs the
# selected test files on an installed build with one fault installed (or
# none, the clean run), and records every block's outcome and whether the
# fault's reach marker ran during the block or during its file's setup.
#
# The fault's edits (sites.csv from faults.R) are applied as text to the R/
# sources of --commit; each top-level definition they change must match the
# installed binding before the edit (the source is the build's) and is bound
# over it in the namespace; edits inside the envelope rebuild its compiled
# body. --bound lowers loop_publish's publication bound. The value fault
# reason_levels_swapped swaps two levels of .ledgr_plan_reason_levels and
# has no marker. Nothing installed on disk is edited; sweep workers are
# separate processes and run the unmutated build.
#
#   LEDGR_INTERNAL_DEBUG=0|1 Rscript fault_run.R --lib=<library> --repo=<worktree> --commit=<sha>
#     --tests=<tests/testthat> --files=<file of test file names> --sites=<sites.csv>
#     --fault=<id or "clean"> --bound=<rows> --out=<csv>
argv <- commandArgs(TRUE)
arg <- function(n, d = NULL) { v <- grep(paste0("^--", n, "="), argv, value = TRUE); if (length(v)) sub(paste0("^--", n, "="), "", v[[1L]]) else d }
.libPaths(c(arg("lib"), .libPaths()))
suppressPackageStartupMessages({ library(testthat); library(ledgr) })
ns <- asNamespace("ledgr")
repo <- arg("repo"); commit <- arg("commit"); fault <- arg("fault"); bound <- as.integer(arg("bound", "65536"))
out <- arg("out")
status <- "ok"; note <- ""

install <- function() {
  if (identical(fault, "reason_levels_swapped")) {
    lv <- get(".ledgr_plan_reason_levels", envir = ns)
    unlockBinding(".ledgr_plan_reason_levels", ns)
    assign(".ledgr_plan_reason_levels", replace(lv, 2:3, lv[3:2]), envir = ns)
    lockBinding(".ledgr_plan_reason_levels", ns)
  }
  edit_env <- new.env()
  sys.source(file.path(repo, "dev", "lean_core", "parity", "loop_edits.R"), envir = edit_env)
  s <- utils::read.csv(arg("sites"), stringsAsFactors = FALSE, colClasses = "character", na.strings = character())
  s <- s[s$fault == fault, ]
  edits <- lapply(seq_len(nrow(s)), function(k) edit_env$lean_edit(s$file[[k]], s$fn[[k]], s$at[[k]],
    strsplit(s$lines[[k]], "\n", fixed = TRUE)[[1L]], s$where[[k]], mark = FALSE))
  if (bound != 65536L) edits[[length(edits) + 1L]] <- edit_env$lean_edit("R/fold-loop.R", "loop_publish", "    bound <- 65536L",
    sprintf("    bound <- %dL", bound), "replace", mark = FALSE)
  if (!length(edits)) return(character())
  defs_of <- function(x) {
    out <- list()
    for (e in parse(text = x, keep.source = FALSE)) if (is.call(e) && is.name(e[[1L]]) && as.character(e[[1L]]) %in% c("<-", "=")) out[[as.character(e[[2L]])]] <- e[[3L]]
    out
  }
  bound_names <- character()
  for (f in unique(vapply(edits, `[[`, "", "file"))) {
    x <- system2("git", c("-C", repo, "show", paste0(commit, ":", f)), stdout = TRUE)
    y <- edit_env$lean_apply_edits(x, Filter(function(e) identical(e$file, f), edits))
    a <- defs_of(x); b <- defs_of(y)
    changed <- names(b)[!vapply(names(b), function(n) identical(a[[n]], b[[n]]), logical(1L))]
    if (!length(changed)) stop("the edits change no definition in ", f, call. = FALSE)
    for (n in changed) {
      inst <- get(n, envir = ns); orig <- eval(a[[n]], envir = ns)
      if (!identical(body(orig), body(inst)) || !identical(formals(orig), formals(inst))) stop(n, " in ", f, " is not the installed binding", call. = FALSE)
      fn <- eval(b[[n]], envir = ns)
      unlockBinding(n, ns); assign(n, fn, envir = ns); lockBinding(n, ns)
      if (identical(n, "ledgr_fold_envelope_plain")) {
        code <- get("ledgr_fold_envelope_compile", envir = ns)(body(fn))
        unlockBinding("ledgr_fold_envelope_code", ns); assign("ledgr_fold_envelope_code", code, envir = ns); lockBinding("ledgr_fold_envelope_code", ns)
      }
      s3 <- get(".__S3MethodsTable__.", envir = ns)
      if (exists(n, envir = s3, inherits = FALSE)) assign(n, fn, envir = s3)
      bound_names <- c(bound_names, n)
    }
  }
  bound_names
}
# The execution condition (a non-default publication bound) is installed for clean and fault runs
# alike; only the fault's own edits depend on the fault (a clean run has none in sites.csv).
installed <- if (identical(fault, "clean") && bound == 65536L) character() else
  tryCatch(install(), error = function(e) { status <<- "install_failed"; note <<- conditionMessage(e); NULL })
reached <- function() exists(".o6_reached", envir = .GlobalEnv, inherits = FALSE)
reset <- function() if (reached()) rm(".o6_reached", envir = .GlobalEnv)

FaultReporter <- R6::R6Class("FaultReporter", inherit = testthat::Reporter, public = list(
  # setup_reach: the marker ran in the file's own code (outside any block) at any point before this
  # block; it is kept for the rest of the file and reset only at the next file.
  file = "", rows = list(), setup_reach = FALSE, st = "", msgs = character(), kinds = character(),
  start_file = function(filename) { self$file <- basename(filename); self$setup_reach <- FALSE; reset() },
  start_test = function(context, test) { self$setup_reach <- self$setup_reach || reached(); reset(); self$st <- "pass"; self$msgs <- character(); self$kinds <- character() },
  add_result = function(context, test, result) {
    if (inherits(result, "expectation_skip")) { if (identical(self$st, "pass")) self$st <- "skip"; return(invisible()) }
    if (inherits(result, "expectation_error")) { self$st <- "fail"; self$kinds <- c(self$kinds, "error"); self$msgs <- c(self$msgs, conditionMessage(result)) }
    else if (inherits(result, "expectation_failure")) { self$st <- "fail"; self$kinds <- c(self$kinds, "assertion"); self$msgs <- c(self$msgs, conditionMessage(result)) }
  },
  end_test = function(context, test) {
    self$rows[[length(self$rows) + 1L]] <- data.frame(file = self$file, title = test, status = self$st, reached = reached(),
      setup_reached = self$setup_reach, kinds = paste(unique(self$kinds), collapse = ";"),
      message = substr(gsub("[\r\n]+", " ", paste(unique(self$msgs), collapse = " | ")), 1L, 400L))
    reset()
  }
))
rows <- data.frame()
if (identical(status, "ok")) {
  files <- readLines(arg("files"))
  rx <- paste0("^(", paste(gsub("[.]", "[.]", sub("^test-?", "", sub("[.][rR]$", "", files))), collapse = "|"), ")$")
  rep <- FaultReporter$new()
  res <- tryCatch(testthat::test_dir(arg("tests"), filter = rx, package = "ledgr", load_package = "installed", reporter = rep,
                                     stop_on_failure = FALSE), error = function(e) { status <<- "run_aborted"; note <<- conditionMessage(e); NULL })
  rows <- if (length(rep$rows)) do.call(rbind, rep$rows) else data.frame()
}
meta <- data.frame(fault = fault, debug = Sys.getenv("LEDGR_INTERNAL_DEBUG"), bound = bound, status = status, note = note,
                   installed = paste(installed, collapse = ";"), blocks = nrow(rows))
utils::write.csv(meta, sub("[.]csv$", "_meta.csv", out), row.names = FALSE)
if (nrow(rows)) utils::write.csv(cbind(fault = fault, rows), out, row.names = FALSE)
cat(sprintf("%s d%s b%d: %s, %d blocks, %d failing\n", fault, meta$debug, bound, status, nrow(rows), sum(rows$status == "fail")))
