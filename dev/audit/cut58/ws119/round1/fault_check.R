# Cut 58 WS119 correction round 1: plants one fault per new or strengthened
# witness and records whether it turns red. Product faults go into a scratch
# copy of the tree and run the topic file (same mechanism as
# ../fixes_fault_check.R); checker faults alter a recorded first screen or
# its expectation and run the gallery gate (gallery_replay.R's
# ws119_first_screen()) on it.
#
#   Rscript fault_check.R <tree> <scratch dir> <report.csv> <gallery work dir> [floor library]
args <- commandArgs(TRUE)
tree <- normalizePath(args[[1]], winslash = "/", mustWork = TRUE)
scratch <- args[[2]]
report <- args[[3]]
work <- normalizePath(args[[4]], winslash = "/", mustWork = TRUE)
floor_lib <- if (length(args) >= 5L) args[[5]] else "C:/Users/maxth/AppData/Local/R/win-library/4.6"
unlink(scratch, recursive = TRUE)
dir.create(scratch, recursive = TRUE)
witness <- "test-walk-forward-fold-lifecycle.R"
cmp <- "R/walk-forward-comparison.R"

fault <- function(id, file, from, to) list(id = id, file = file, from = from, to = to)
faults <- list(
  # F1: a recorded scoring error no longer makes the score failed.
  fault("score-error-not-failed", cmp, "  out[has_row & absent & error] <- \"failed\"\n", ""),
  # F1 overreach: every absent value counts as a scoring error, so genuine
  # withholding is lost.
  fault("every-absence-an-error", cmp,
        "  error <- !is.na(evaluations$error_class) | !is.na(evaluations$error_msg)\n",
        "  error <- rep(TRUE, n_eval)\n"),
  # F2: the comparison print states no valuation warning.
  fault("warning-not-printed", cmp, "  if (length(warnings)) cat(", "  if (FALSE) cat("),
  # F2: the warning counts only the rows a truncated display shows.
  fault("warning-from-visible-rows", cmp, "    pick <- function(name) rows[[paste0(prefix, name)]]\n",
        "    pick <- function(name) utils::head(rows[[paste0(prefix, name)]], 3L)\n"),
  # F2: the warning points to the walk-forward print's unprefixed columns.
  fault("warning-unprefixed-columns", cmp, "ledgr_selection_count_lines(counts, noun = noun, columns = prefix)",
        "ledgr_selection_count_lines(counts, noun = noun)")
)

copy_tree <- function(dest) {
  keep <- c("DESCRIPTION", "NAMESPACE", "R", "src", "inst", "tests", "data", "man")
  files <- list.files(file.path(tree, keep[dir.exists(file.path(tree, keep))]), recursive = TRUE,
                      full.names = TRUE, all.files = TRUE)
  files <- c(file.path(tree, c("DESCRIPTION", "NAMESPACE")), files)
  rel <- substring(files, nchar(tree) + 2L)
  for (d in unique(dirname(rel))) dir.create(file.path(dest, d), recursive = TRUE, showWarnings = FALSE)
  stopifnot(all(file.copy(files, file.path(dest, rel), overwrite = TRUE)))
}

rows <- list()
rs <- file.path(R.home("bin"), "Rscript.exe")
for (f in faults) {
  dest <- file.path(scratch, f$id)
  copy_tree(dest)
  target <- file.path(dest, f$file)
  text <- paste0(paste(readLines(target, warn = FALSE, encoding = "UTF-8"), collapse = "\n"), "\n")
  hits <- lengths(regmatches(text, gregexpr(f$from, text, fixed = TRUE)))
  if (hits != 1L) stop(sprintf("fault %s: %d matches", f$id, hits))
  writeLines(sub(f$from, f$to, text, fixed = TRUE), target, sep = "", useBytes = TRUE)
  out <- file.path(dest, "result.rds")
  tmp <- file.path(dest, "tmp")
  dir.create(tmp)
  child <- file.path(dest, "child.R")
  writeLines(c(
    sprintf(".libPaths(c(%s, .libPaths()))", deparse(floor_lib)),
    sprintf("Sys.setenv(TMPDIR = %s, TZ = 'UTC')", deparse(tmp)),
    sprintf("pkgload::load_all(%s, compile = FALSE, quiet = TRUE)", deparse(dest)),
    sprintf("res <- as.data.frame(testthat::test_file(%s, reporter = 'silent', load_package = 'none', stop_on_failure = FALSE))",
            deparse(file.path(dest, "tests", "testthat", witness))),
    sprintf("saveRDS(c(tests = sum(res$nb), failed = sum(res$failed), errors = sum(res$error)), %s)", deparse(out))
  ), child)
  old <- Sys.getenv("LEDGR_INTERNAL_DEBUG")
  Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
  system2(rs, shQuote(child, type = "cmd"), stdout = file.path(dest, "child.log"),
          stderr = file.path(dest, "child.log"))
  Sys.setenv(LEDGR_INTERNAL_DEBUG = old)
  counts <- if (file.exists(out)) readRDS(out) else c(tests = NA, failed = NA, errors = NA)
  rows[[length(rows) + 1L]] <- data.frame(fault = f$id, witness = witness, file = f$file,
    tests = counts[["tests"]], failed = counts[["failed"]], errors = counts[["errors"]],
    red = isTRUE(counts[["failed"]] + counts[["errors"]] > 0),
    as_intended = isTRUE(counts[["failed"]] + counts[["errors"]] > 0), stringsAsFactors = FALSE)
  cat(f$id, ": failed", counts[["failed"]], "errors", counts[["errors"]], "\n")
}

# Checker faults: the gallery gate on the recorded candidate captures.
replay <- file.path(tree, "dev", "audit", "cut58", "ws119", "gallery_replay.R")
defs <- parse(replay, keep.source = FALSE, encoding = "UTF-8")
gate_env <- new.env()
for (e in defs) {
  if (is.call(e) && identical(e[[1L]], quote(`<-`)) && is.name(e[[2L]]) &&
      as.character(e[[2L]]) %in% c("ws119_first_screen", "ws119_gate_kinds")) eval(e, gate_env)
}
dir <- file.path(work, "candidate", "capture")
captures <- c(readRDS(file.path(dir, "make.rds")), readRDS(file.path(dir, "read.rds")),
              readRDS(file.path(dir, "supplement-live.rds")))
expected <- readRDS(file.path(work, "candidate", "expect", "make-expected.rds"))
gate <- function(text, e) gate_env$ws119_first_screen(text, e)$gate
check <- function(id, case, text, e, want) {
  got <- gate(text, e)
  rows[[length(rows) + 1L]] <<- data.frame(fault = id, witness = paste("gallery gate on", case), file = "gallery_replay.R",
    tests = 1L, failed = as.integer(got != "PASS"), errors = 0L, red = got != "PASS",
    as_intended = identical(got == "PASS", want == "PASS"), stringsAsFactors = FALSE)
  cat(id, ":", got, "(want", want, ")\n")
}
live <- captures[["comparison-live"]]
text <- live$views[["80"]]$text
e <- live$expected
quick <- captures[["quick"]]$views[["80"]]$text
qe <- expected[["quick"]]
check("control-comparison-unchanged", "comparison-live", text, e, "PASS")
check("control-quick-unchanged", "quick", quick, qe, "PASS")
check("expected-warning-not-printed", "comparison-live", text,
      modifyList(e, list(warnings = paste("Of the done train evaluations, 0 froze a holding and 1 used an assumed",
                                          "terminal outcome; see train_valuation_state and train_assumed_terminal_outcomes."))),
      "FAIL")
check("score-state-tally-differs", "comparison-live", sub("Train scores: 2 observed.", "Train scores: 1 observed, 1 withheld.",
                                                          text, fixed = TRUE), e, "FAIL")
check("held-out-tally-differs", "comparison-live", sub("Test scores: 1 no_test, 1 observed.", "Test scores: 2 no_test.",
                                                       text, fixed = TRUE), e, "FAIL")
check("unexpected-valuation-warning", "comparison-live",
      append(text, "# Of the done train evaluations, 1 froze a holding and 0 used an assumed terminal outcome.", 2L), e, "FAIL")
check("warning-below-line-20", "quick", c(rep("", 20L), quick), qe, "FAIL")
check("refusal-count-prefix", "quick", sub("Cash refusals (insufficient_cash): 16", "Cash refusals (insufficient_cash): 1",
                                           quick, fixed = TRUE),
      modifyList(qe, list(warnings = "Cash refusals (insufficient_cash): 16")), "FAIL")
out <- do.call(rbind, rows)
# A fault is as intended when its witness turns red; a control when it passes.
write.csv(out, report, row.names = FALSE)
