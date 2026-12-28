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
        "        msg <- ledgr_clip_text(msg, r - ledgr_text_width(cls) - 2L)\n", ""),
  fault("sweep-no-issues-pointer", "LDG-3434", "test-selection-status-and-eligibility.R", "R/sweep.R",
        "issue_lines <- if (any(is.na(status) | status != \"DONE\") || warned) {", "issue_lines <- if (FALSE) {"),
  fault("sweep-footer-unwrapped", "LDG-3434", "test-selection-status-and-eligibility.R", "R/sweep.R",
        "    wrap_footer = TRUE,\n", "    wrap_footer = FALSE,\n"),
  fault("walk-forward-status-late", "LDG-3434", "test-walk-forward-fold-lifecycle.R", "R/walk-forward.R",
        "  say(paste0(\"Status: \", x$status %||% \"<unknown>\"))\n", ""),
  fault("walk-forward-no-fold-rows", "LDG-3434", "test-walk-forward-fold-lifecycle.R", "R/walk-forward.R",
        "    ledgr_walk_forward_print_folds(degradation, folds, metric, width)\n", ""),
  fault("grid-labels-unclipped", "LDG-3434", "test-native-selection.R", "R/walk-forward-grid.R",
        "  labels <- ledgr_clip_middle(full, max(14L, room))\n", "  labels <- full\n"),
  # LDG-3435
  fault("projection-no-role-prefix", "LDG-3435", "test-candidate-evidence.R", "R/display-text.R",
        "    prefix <- p$keys %in% overlap | p$keys %in% reserved | unholdable(p$keys)\n",
        "    prefix <- rep(FALSE, length(p$keys))\n"),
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
        "  c(described, .ledgr_quantity_step_scope)\n", "  described\n"),
  fault("reconciliation-time-shifted", "LDG-3435", "test-result-reads-and-explanations.R", "R/backtest-results.R",
        "      tibble::as_tibble(ledgr_diagnostic_require_coverage(con, x$run_id, reconciliation = TRUE))\n",
        "      { out <- tibble::as_tibble(ledgr_diagnostic_require_coverage(con, x$run_id, reconciliation = TRUE)); out$ts_utc <- out$ts_utc + 1; out }\n"),
  # LDG-3436
  fault("run-id-absent-on-equity", "LDG-3436", "test-result-reads-and-explanations.R", "R/backtest-results.R",
        "equity = ledgr_result_with_run_id(ledgr_compute_equity_curve_impl(x, con = con), x$run_id),",
        "equity = ledgr_compute_equity_curve_impl(x, con = con),"),
  fault("run-id-last", "LDG-3436", "test-result-reads-and-explanations.R", "R/backtest-results.R",
        "columns <- c(list(run_id = rep.int(as.character(run_id), nrow(table))), as.list(table))",
        "columns <- c(as.list(table), list(run_id = rep.int(as.character(run_id), nrow(table))))"),
  # Close review round 1 (ws117a_close_review.md F1-F9), including the
  # reviewer's two green mutations (error message and held-out scores).
  fault("F1-review-top-by-id", "LDG-3435", "test-candidate-evidence.R", "R/sweep-review.R",
        "    at <- seq_len(nrow(top))\n",
        "    at <- match(as.character(top$candidate_id), as.character(ranked$candidate_id))\n"),
  fault("F1-unholdable-names-kept", "LDG-3435", "test-candidate-evidence.R", "R/display-text.R",
        "    prefix <- p$keys %in% overlap | p$keys %in% reserved | unholdable(p$keys)\n",
        "    prefix <- p$keys %in% overlap | p$keys %in% reserved\n"),
  fault("F2-clip-counts-characters", "LDG-3434", "test-native-selection.R", "R/display-text.R",
        "    x[long] <- paste0(strtrim(x[long], head), \"...\", ledgr_text_tail(x[long], tail))\n",
        "    x[long] <- paste0(substr(x[long], 1L, head), \"...\", substring(x[long], nchar(x[long]) - tail + 1L))\n"),
  fault("F2-sweep-title-unclipped", "LDG-3434", "test-candidate-evidence.R", "R/sweep.R",
        "  title_id <- ledgr_clip_middle(sweep_id, ledgr_display_width() - 17L)\n", "  title_id <- sweep_id\n"),
  fault("F3-note-lines-unsplit", "LDG-3434", "test-promotion-commit-and-audit.R", "R/promotion-context.R",
        "    pieces <- strsplit(text, \"\\r?\\n\")[[1L]]\n", "    pieces <- text\n"),
  fault("F3-identifiers-unclipped", "LDG-3434", "test-promotion-commit-and-audit.R", "R/promotion-context.R",
        "  ident <- function(value, room) ledgr_clip_middle(scalar(value), max(12L, room))\n",
        "  ident <- function(value, room) scalar(value)\n"),
  fault("F4-class-takes-the-line", "LDG-3434", "test-selection-status-and-eligibility.R", "R/sweep-review.R",
        "        cls <- ledgr_clip_middle(cls, min(ledgr_text_width(cls), max(10L, r %/% 2L)))\n", ""),
  fault("F4-issue-settings-hidden", "LDG-3435", "test-selection-status-and-eligibility.R", "R/sweep-review.R",
        "  cat(as.vector(rbind(paste0(head, lead), settings)), sep = \"\\n\")\n",
        "  cat(paste0(head, lead), sep = \"\\n\")\n"),
  fault("F4-reviewer-error-message-replaced", "LDG-3434", "test-selection-status-and-eligibility.R", "R/sweep-review.R",
        "       message = ifelse(is.na(error_msg), \"no message recorded\", error_msg))",
        "       message = rep(\"x\", n))"),
  fault("F5-lead-dropped", "LDG-3434", "test-selection-status-and-eligibility.R", "R/run-store.R",
        "  if (length(lead)) cat(ledgr_wrap_text(lead, prefix = \"# i \", indent = \"#   \"), sep = \"\\n\")\n", ""),
  fault("F6-fold-units-bare", "LDG-3434", "test-walk-forward-fold-lifecycle.R", "R/walk-forward.R",
        "  if (!is.na(metric) && metric %in% .ledgr_percent_metrics) {", "  if (FALSE) {"),
  fault("F6-reviewer-held-out-scores-replaced", "LDG-3434", "test-walk-forward-fold-lifecycle.R", "R/walk-forward.R",
        "    test = formatted[length(shown) + seq_along(shown)],\n", "    test = rep(\"0\", length(shown)),\n"),
  fault("F6-promotion-units-bare", "LDG-3434", "test-walk-forward-fold-lifecycle.R", "R/promotion-context.R",
        "    ledgr_format_metric(value, metric)\n", "    format(value, digits = 4L)\n"),
  fault("F6-review-units-bare", "LDG-3435", "test-candidate-evidence.R", "R/sweep-review.R",
        "    if (is.numeric(rest[[name]])) {", "    if (FALSE) {"),
  fault("F7-plan-value-scoped", "LDG-3435", "test-plan-and-result-disclosure.R", "R/availability-policy.R",
        "      quantity_step = ledgr_quantity_step_describe(x$quantity_step),",
        "      quantity_step = ledgr_quantity_step_lines(x$quantity_step),"),
  fault("F9-quoted-clip-unbalanced", "LDG-3435", "test-candidate-evidence.R", "R/display-text.R",
        "        return(paste0(head, \"\\\"\", clipped, \"...\\\"}\"))",
        "        return(paste0(head, \"\\\"\", clipped, \"...}\"))"),
  fault("F9-explanation-list-dropped", "LDG-3434", "test-result-reads-and-explanations.R", "R/availability-results.R",
        "else setdiff(names(x), if (length(instruments) == 1L) \"instrument_id\")",
        "else setdiff(names(x)[vapply(names(x), function(k) is.atomic(x[[k]]), logical(1))], if (length(instruments) == 1L) \"instrument_id\")")
  ,
  # Close re-review 1 (ws117a_close_rereview_1.md F2, F4, F5, F8, F11-F13).
  fault("R2-F2-cells-unclipped", "LDG-3434", "test-candidate-evidence.R", "R/display-text.R",
        "    view[[name]][at] <- ledgr_clip_middle(view[[name]][at], cell)\n", ""),
  fault("R2-F2-printer-shortens", "LDG-3434", "test-candidate-evidence.R", "R/display-text.R",
        "  old <- options(pillar.min_chars = Inf)\n", "  old <- options()\n"),
  fault("R2-F2-names-unclipped", "LDG-3434", "test-candidate-evidence.R", "R/display-text.R",
        "  names(view) <- make.unique(ledgr_clip_middle(shown, cell), sep = \"_\")\n", ""),
  fault("R2-F5-no-fit", "LDG-3434", "test-selection-status-and-eligibility.R", "R/display-text.R",
        "  if (rows > 0L && ncol(view) > 0L && !tiers) view <- ledgr_view_fit(view, keep, width, rows, prefer)\n", ""),
  fault("R2-F5-kept-not-shortened", "LDG-3434", "test-candidate-evidence.R", "R/display-text.R",
        "    if (target < widths[[name]]) view[[name]][at] <- ledgr_view_clip(view[[name]][at], target)\n", ""),
  fault("R2-F5-sweep-keeps-nothing", "LDG-3434", "test-selection-status-and-eligibility.R", "R/sweep.R",
        "    keep = .ledgr_sweep_print_keep,\n", "    keep = character(),\n"),
  fault("R2-F4-typed-ignored", "LDG-3435", "test-selection-status-and-eligibility.R", "R/sweep-review.R",
        "  has_typed <- is.list(typed) && length(typed$strategy) == length(shown)\n", "  has_typed <- FALSE\n"),
  fault("R2-F4-records-not-kept", "LDG-3435", "test-selection-status-and-eligibility.R", "R/sweep-review.R",
        "  attr(out, \"ledgr_issue_settings\") <- ledgr_sweep_review_issue_settings(view, issue_mask)\n", ""),
  fault("R2-F4-route-unnamed", "LDG-3435", "test-selection-status-and-eligibility.R", "R/sweep-review.R",
        "  route <- if (has_typed && isTRUE(classed)) {", "  route <- if (FALSE) {"),
  fault("R2-F11-groups-by-name", "LDG-3435", "test-candidate-evidence.R", "R/display-text.R",
        "      at <- p$groups[[j]]\n", "      at <- p$groups[[p$keys[[j]]]]\n"),
  fault("R2-F12-dangling-escape", "LDG-3435", "test-candidate-evidence.R", "R/display-text.R",
        "        clipped <- sub(\"\\\\\\\\+$\", \"\", strtrim(inner, room))\n", "        clipped <- strtrim(inner, room)\n"),
  fault("R2-F13-partial-schema", "LDG-3434", "test-result-reads-and-explanations.R", "R/availability-results.R",
        "  full <- identical(names(x), .ledgr_run_explanation_columns)\n",
        "  full <- all(c(\"member\", \"held\", \"feature_identity\", \"completion_status\") %in% names(x))\n"),
  # Close re-review 2 (ws117a_close_rereview_2.md F14, F16; F17 maintainer order).
  fault("R3-F14-factor-kept", "LDG-3434", "test-candidate-evidence.R", "R/display-text.R",
        "    view[[name]] <- as.character(view[[name]])\n", ""),
  fault("R3-F16-instrument-dropped", "LDG-3434", "test-result-reads-and-explanations.R", "R/availability-results.R",
        "  keys <- if (full) names(spec) else names(x)\n",
        "  keys <- if (full) names(spec) else setdiff(names(x), if (length(instruments) == 1L) \"instrument_id\")\n"),
  fault("R3-F16-last-column-dropped", "LDG-3434", "test-result-reads-and-explanations.R", "R/availability-results.R",
        "        if (total() <= width || (!full && length(keys) == 1L)) break\n",
        "        if (total() <= width) break\n"),
  fault("R3-F17-metrics-first", "LDG-3435", "test-candidate-evidence.R", "R/display-text.R",
        ".ledgr_sweep_print_keep <- c(\"candidate_id\", \"status\", \"sharpe_ratio\", \"total_return\")\n",
        ".ledgr_sweep_print_keep <- c(\"candidate_id\", \"status\", \"sharpe_ratio\", \"total_return\", \"max_drawdown\", \"n_trades\")\n"),
  fault("R3-F17-prefer-ignored", "LDG-3435", "test-selection-status-and-eligibility.R", "R/display-text.R",
        "  others <- c(prefer, setdiff(region, c(keep, prefer)))\n", "  others <- setdiff(region, keep)\n"),
  fault("R3-F17-review-prefer-ignored", "LDG-3435", "test-selection-status-and-eligibility.R", "R/sweep-review.R",
        "prefer = ledgr_sweep_print_prefer(attr(top, \"ledgr_setting_columns\", exact = TRUE)))",
        "prefer = character())")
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
