# Cut 58 WS117 part 1 (LDG-3434 to LDG-3436): plants one fault per new or
# strengthened witness in a scratch copy of the tree and records whether its
# topic test turns red.
#
#   Rscript fault_check.R <tree> <scratch dir> <report.csv> [floor library] [k/n|all] [ids]
#
# With k/n, only faults k, k + n, k + 2n, ... run, so n processes with their
# own scratch directories and reports can share the list; ids (comma
# separated) restricts the run to those faults.
#
# Each fault is one literal replacement in one R file of a fresh copy; the
# copy's topic file runs in its own process with debug on. The tree itself is
# never edited.
args <- commandArgs(TRUE)
tree <- normalizePath(args[[1]], winslash = "/", mustWork = TRUE)
scratch <- args[[2]]
report <- args[[3]]
floor_lib <- if (length(args) >= 4L) args[[4]] else "C:/Users/maxth/AppData/Local/R/win-library/4.6"
unlink(scratch, recursive = TRUE)
dir.create(scratch, recursive = TRUE)

fault <- function(id, ticket, witness, file, from, to) {
  list(id = id, ticket = ticket, witness = witness, file = file, from = from, to = to)
}
faults <- list(
  # LDG-3434
  fault("explain-no-tally", "LDG-3434", "test-result-reads-and-explanations.R", "R/availability-results.R",
        "if (nrow(x) > length(shown) && \"execution_outcome\" %in% names(x)) {", "if (FALSE) {"),
  fault("explain-unlabelled-times", "LDG-3434", "test-result-reads-and-explanations.R", "R/availability-results.R",
        "spec <- c(ts_utc = \"decision time\", execution_ts_utc = \"attempt time\",",
        "spec <- c(ts_utc = \"ts_utc\", execution_ts_utc = \"execution_ts_utc\","),
  # Round 1 planted "explain-reason-hidden" against the first ordering; it
  # stayed green, so the narrow-width witness was added (commit d84098b0).
  fault("explain-reason-dropped-first", "LDG-3434", "test-result-reads-and-explanations.R", "R/availability-results.R",
        "    drop(c(\"target_after_risk\", \"resulting_position\"))\n",
        "    drop(c(\"execution_reason\", \"target_after_risk\", \"resulting_position\"))\n"),
  fault("promotion-no-identity", "LDG-3434", "test-promotion-commit-and-audit.R", "R/promotion-context.R",
        "  emit(\"Identity\", identity, max_lines = 2L)\n", ""),
  fault("promotion-no-rationale", "LDG-3434", "test-native-selection.R", "R/promotion-context.R",
        "emit(\"Rationale\", if (nzchar(rationale)) paste0(source_text, \": \", rationale) else source_text, max_lines = 2L)",
        "emit(\"Rationale\", source_text, max_lines = 2L)"),
  fault("review-no-stop-cause", "LDG-3434", "test-selection-status-and-eligibility.R", "R/sweep-review.R",
        "  cause[stopped] <- paste0(\"stop: \", stop_reason[stopped])\n", ""),
  fault("review-no-warning-cause", "LDG-3434", "test-selection-status-and-eligibility.R", "R/sweep-review.R",
        "warned <- !failed & !stopped & !is.na(first_warning)", "warned <- rep(FALSE, n)"),
  fault("review-cause-unclipped", "LDG-3434", "test-selection-status-and-eligibility.R", "R/sweep-review.R",
        "cat(paste0(head, ledgr_clip_text(cause, room)), sep = \"\\n\")", "cat(paste0(head, cause), sep = \"\\n\")"),
  fault("sweep-no-issues-pointer", "LDG-3434", "test-selection-status-and-eligibility.R", "R/sweep.R",
        "issue_lines <- if (any(is.na(status) | status != \"DONE\") || warned) {", "issue_lines <- if (FALSE) {"),
  fault("sweep-footer-unwrapped", "LDG-3434", "test-selection-status-and-eligibility.R", "R/sweep.R",
        "    wrap_footer = TRUE\n", "    wrap_footer = FALSE\n"),
  fault("walk-forward-status-late", "LDG-3434", "test-walk-forward-fold-lifecycle.R", "R/walk-forward.R",
        "  say(paste0(\"Status: \", x$status %||% \"<unknown>\"))\n", ""),
  fault("walk-forward-no-fold-rows", "LDG-3434", "test-walk-forward-fold-lifecycle.R", "R/walk-forward.R",
        "    ledgr_walk_forward_print_folds(degradation, folds, metric, width)\n", ""),
  fault("grid-labels-unclipped", "LDG-3434", "test-native-selection.R", "R/walk-forward-grid.R",
        "labels <- ledgr_clip_middle(encodeString(x$candidate_label[i]), max(14L, room))",
        "labels <- encodeString(x$candidate_label[i])"),
  # LDG-3435
  fault("projection-no-role-prefix", "LDG-3435", "test-candidate-evidence.R", "R/display-text.R",
        "labels <- c(labels, if (key %in% overlap || key %in% reserved) paste0(role, \"_\", key) else key)",
        "labels <- c(labels, key)"),
  fault("projection-absent-not-missing", "LDG-3435", "test-candidate-evidence.R", "R/display-text.R",
        "    out <- rep(values[NA_integer_], n)\n", "    out <- rep(values[[1L]], n)\n"),
  fault("projection-no-fallback", "LDG-3435", "test-candidate-evidence.R", "R/display-text.R",
        "    values <- ledgr_settings_value_text(cells)\n",
        "    values <- vapply(cells, function(v) paste(format(v), collapse = \",\"), \"\")\n"),
  fault("renderer-date-as-class", "LDG-3435", "test-candidate-evidence.R", "R/display-text.R",
        "if (length(value) == 1L && inherits(value, c(\"Date\", \"POSIXct\"))) {", "if (FALSE) {"),
  fault("renderer-quotes-twice", "LDG-3435", "test-candidate-evidence.R", "R/display-text.R",
        "if (is.character(value)) return(encodeString(value, quote = \"\\\"\"))",
        "if (is.character(value)) return(encodeString(encodeString(value, quote = \"\\\"\"), quote = \"\\\"\"))"),
  fault("review-values-from-renderer", "LDG-3435", "test-candidate-evidence.R", "R/sweep-review.R",
        "strategy <- vapply(x$params, ledgr_sweep_review_settings_value, character(1))",
        "strategy <- vapply(x$params, ledgr_settings_text, character(1))"),
  fault("quantity-step-no-scope", "LDG-3435", "test-plan-and-result-disclosure.R", "R/quantity-step.R",
        "if (is.null(policy)) return(c(\"Quantity steps: whole units (default).\", scope))",
        "if (is.null(policy)) return(\"Quantity steps: whole units (default).\")"),
  fault("reconciliation-time-shifted", "LDG-3435", "test-result-reads-and-explanations.R", "R/backtest-results.R",
        "      tibble::as_tibble(ledgr_diagnostic_require_coverage(con, x$run_id, reconciliation = TRUE))\n",
        "      { out <- tibble::as_tibble(ledgr_diagnostic_require_coverage(con, x$run_id, reconciliation = TRUE)); out$ts_utc <- out$ts_utc + 1; out }\n"),
  # LDG-3436
  fault("run-id-absent-on-equity", "LDG-3436", "test-result-reads-and-explanations.R", "R/backtest-results.R",
        "equity = ledgr_result_with_run_id(ledgr_compute_equity_curve_impl(x, con = con), x$run_id),",
        "equity = ledgr_compute_equity_curve_impl(x, con = con),"),
  fault("run-id-last", "LDG-3436", "test-result-reads-and-explanations.R", "R/backtest-results.R",
        "columns <- c(list(run_id = rep.int(as.character(run_id), nrow(table))), as.list(table))",
        "columns <- c(as.list(table), list(run_id = rep.int(as.character(run_id), nrow(table))))")
)

if (length(args) >= 5L && !identical(args[[5]], "all")) {
  part <- as.integer(strsplit(args[[5]], "/", fixed = TRUE)[[1]])
  faults <- faults[seq_along(faults) %% part[[2]] == part[[1]] %% part[[2]]]
}
if (length(args) >= 6L) {
  faults <- Filter(function(f) f$id %in% strsplit(args[[6]], ",", fixed = TRUE)[[1]], faults)
}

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
  text <- paste0(paste(readLines(target, warn = FALSE), collapse = "\n"), "\n")
  hits <- lengths(regmatches(text, gregexpr(f$from, text, fixed = TRUE)))
  if (hits != 1L) stop(sprintf("fault %s: %d matches", f$id, hits))
  writeLines(sub(f$from, f$to, text, fixed = TRUE), target, sep = "")
  out <- file.path(dest, "result.rds")
  tmp <- file.path(dest, "tmp")
  dir.create(tmp)
  child <- file.path(dest, "child.R")
  writeLines(c(
    sprintf(".libPaths(c(%s, .libPaths()))", deparse(floor_lib)),
    sprintf("Sys.setenv(TMPDIR = %s, TZ = 'UTC')", deparse(tmp)),
    sprintf("pkgload::load_all(%s, compile = FALSE, quiet = TRUE)", deparse(dest)),
    sprintf("res <- as.data.frame(testthat::test_file(%s, reporter = 'silent', load_package = 'none', stop_on_failure = FALSE))",
            deparse(file.path(dest, "tests", "testthat", f$witness))),
    sprintf("saveRDS(c(tests = sum(res$nb), failed = sum(res$failed), errors = sum(res$error)), %s)", deparse(out))
  ), child)
  old <- Sys.getenv("LEDGR_INTERNAL_DEBUG")
  Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
  system2(rs, shQuote(child, type = "cmd"), stdout = file.path(dest, "child.log"),
          stderr = file.path(dest, "child.log"))
  Sys.setenv(LEDGR_INTERNAL_DEBUG = old)
  counts <- if (file.exists(out)) readRDS(out) else c(tests = NA, failed = NA, errors = NA)
  rows[[length(rows) + 1L]] <- data.frame(fault = f$id, ticket = f$ticket, witness = f$witness, file = f$file,
    tests = counts[["tests"]], failed = counts[["failed"]], errors = counts[["errors"]],
    red = isTRUE(counts[["failed"]] + counts[["errors"]] > 0), stringsAsFactors = FALSE)
  cat(f$id, ": failed", counts[["failed"]], "errors", counts[["errors"]], "\n")
}
write.csv(do.call(rbind, rows), report, row.names = FALSE)
