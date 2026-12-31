# Run from the package root with an installed base or candidate library.
# Usage: Rscript verify.R <library> <base|candidate> <output folder>
args <- commandArgs(TRUE)
stopifnot(length(args) == 3L, args[[2L]] %in% c("base", "candidate"),
          Sys.getenv("LEDGR_INTERNAL_DEBUG") == "1")
.libPaths(c(args[[1L]], .libPaths()))
library(ledgr, lib.loc = args[[1L]])
stopifnot(isTRUE(ledgr:::.ledgr_debug))
options(width = 80L)
out <- args[[3L]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)

stopped <- function() {
  db <- file.path(dirname(out), "comparison.duckdb")
  if (!file.exists(db)) {
    source("tests/testthat/helper-data.R", local = TRUE)
    snapshot <- availability_snapshot(list(AAA = c(10, 10, NA, 10), CLOCK = rep(1, 4)), db_path = db)
    on.exit(ledgr_snapshot_close(snapshot))
    exp <- ledgr_experiment(snapshot, function(ctx, params) ctx$hold(),
      opening = ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      cost_model = ledgr_cost_zero(), valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"))
    bt <- ledgr_run(exp, run_id = "held-stopped")
  } else {
    snapshot <- ledgr_snapshot_open(db, verify = TRUE)
    on.exit(ledgr_snapshot_close(snapshot))
    bt <- ledgr_run_open(snapshot, "held-stopped")
  }
  on.exit(close(bt), add = TRUE, after = FALSE)
  writeLines(capture.output(print(summary(bt, what = "completion"))),
             file.path(out, "focused-completion.txt"), useBytes = TRUE)
  writeLines(capture.output(print(ledgr_run_info(snapshot, bt$run_id))),
             file.path(out, "run-info.txt"), useBytes = TRUE)
}

ns <- asNamespace("ledgr")
with_fault <- function(name, from, to, code) {
  source_files <- file.path("R", c("backtest-results.R", "availability-results.R", "valuation-summary.R", "corporate-action-results.R"))
  renderers <- new.env(parent = ns)
  for (file in source_files) {
    entries <- parse(file, keep.source = TRUE)
    hit <- vapply(entries, function(expr) is.call(expr) && identical(expr[[1L]], as.name("<-")) &&
                    identical(expr[[2L]], as.name(name)), logical(1))
    for (ref in attr(entries, "srcref")[hit]) {
      definition <- paste(readLines(file)[ref[1L]:ref[3L]], collapse = "\n")
    }
  }
  for (i in seq_along(from)) {
    stopifnot(length(gregexpr(from[[i]], definition, fixed = TRUE)[[1L]]) == 1L,
              grepl(from[[i]], definition, fixed = TRUE))
    definition <- sub(from[[i]], to[[i]], definition, fixed = TRUE)
  }
  eval(parse(text = definition), renderers)
  original <- get(name, envir = ns, inherits = FALSE)
  replace <- function(fn) {
    unlockBinding(name, ns)
    assign(name, fn, envir = ns)
    lockBinding(name, ns)
    if (startsWith(name, "print.")) registerS3method("print", substring(name, 7L), fn, envir = ns)
  }
  on.exit(replace(original))
  replace(renderers[[name]])
  force(code)
}

test_dir <- file.path("tests", "testthat")
scratch <- tempfile("ws136-cases-")
dir.create(scratch)
stopifnot(all(file.copy(list.files(test_dir, "^helper.*\\.R$", full.names = TRUE), scratch)))
fixtures <- file.path("fixtures", "result-displays")
dir.create(file.path(scratch, fixtures), recursive = TRUE)
stopifnot(file.copy(file.path(test_dir, fixtures, "displays.txt"), file.path(scratch, fixtures)))
presentation <- "completion-and-valuation-disclosure"
persistence <- "persistence-completion-evidence"
actions <- "corporate-actions-and-valuation"
reads <- "result-reads-and-explanations"
overview <- "the overview keeps the valued period"
lead <- "a summary lead keeps the stop"
first_pulse <- "a stop on the first pulse"
unavailable <- "without completion evidence both prints"
held_counts <- "held refused facts count as unsupported"
offline <- "a saved summary prints offline"
case_results <- function(topic, title) {
  original <- parse(file.path(test_dir, paste0("test-", topic, ".R")))
  tests <- vapply(original, function(expr) is.call(expr) && identical(expr[[1L]], quote(test_that)), logical(1))
  selected <- tests & vapply(original, function(expr) is.call(expr) && length(expr) > 2L &&
    is.character(expr[[2L]]) && startsWith(expr[[2L]], title), logical(1))
  stopifnot(sum(selected) == 1L)
  writeLines(unlist(lapply(original[!tests | selected], deparse)), file.path(scratch, "test-witness.R"))
  result <- testthat::test_dir(scratch, package = "ledgr", load_package = "installed",
    reporter = "silent", stop_on_failure = FALSE)[[1L]]
  stopifnot(!is.null(result), identical(result$test, original[[which(selected)]][[2L]]))
  result$results
}

failures <- function(results) {
  bad <- vapply(results, inherits, logical(1), c("expectation_failure", "expectation_error"))
  vapply(results[bad], conditionMessage, "")
}

log <- file.path(out, "witnesses.txt")
writeLines(character(), log)
record <- function(...) cat(..., "\n", sep = "", file = log, append = TRUE)
green <- function(topic, title) {
  results <- case_results(topic, title)
  bad <- failures(results)
  stopifnot(length(bad) == 0L)
  stopifnot(!any(vapply(results, inherits, logical(1), c("expectation_warning", "expectation_skip"))))
  record("PASS ", title, " (", length(results) - length(bad), " expectations)")
  bad
}

red <- function(label, topic, title, name, from, to, evidence) {
  results <- tryCatch(with_fault(name, from, to, case_results(topic, title)), error = identity)
  bad <- if (inherits(results, "error")) conditionMessage(results) else failures(results)
  hit <- grepl(evidence, bad, fixed = TRUE)
  if (inherits(results, "error") || !any(hit)) {
    record("UNVERIFIED ", label, "\n", paste(bad, collapse = "\n"))
    return(invisible(NULL))
  }
  record("FAIL ", label, " (", length(bad), " failures/errors)")
  for (message in unique(bad[hit])) {
    record(paste0("  ", strsplit(message, "\n", fixed = TRUE)[[1L]], collapse = "\n"))
  }
}

testthat::set_max_fails(Inf)
stopped()
if (args[[2L]] == "base") {
  bad <- failures(case_results(actions, held_counts))
  stopifnot(sum(grepl("basis_unverified: 1", bad, fixed = TRUE)) == 6L,
            sum(grepl("basis_unverified: 2", bad, fixed = TRUE)) == 6L)
  record("FAIL original overview omits the held and sealed refusal counts (six checks for each)")
} else {
  green(presentation, overview)
  green(presentation, "status formatting uses the equity bounds")
  green(presentation, "a clean overview shows DONE")
  green(presentation, lead)
  green(presentation, "the warning names both assumptions")
  green(presentation, unavailable)
  green(persistence, first_pulse)
  green(actions, held_counts)
  green(reads, offline)

  red("cash count duplicated", presentation, overview, "ledgr_cash_refusal_line",
      c('  paste0(ledgr_display_quantity(count),', '" (insufficient_cash)")'),
      c('  rep(paste0(ledgr_display_quantity(count),', '" (insufficient_cash)"), 2L)'),
      "cash refusals (insufficient_cash)")
  red("quoted instrument broken across lines", presentation, overview, "ledgr_cash_refusal_hint",
      "line <- paste(first, instrument, time)",
      "instrument <- sub('this instrument', 'this\\n  instrument', instrument, fixed = TRUE)\n  line <- paste(first, instrument, time)",
      "instrument")
  red("requested bounds substituted for valued bounds", presentation, "status formatting uses the equity bounds",
      "ledgr_result_window", "valued <- ledgr_result_period_label(start, end)",
      "valued <- ledgr_result_period_label(completion$requested_start_utc, completion$requested_end_utc)", "2020-01-02")
  red("zero counted as a warning", presentation, "a clean overview shows DONE",
      "ledgr_cash_refusal_line", "  if (isTRUE(count == 0L)) return(NULL)", "", "cash refusals")
  red("last valuation printed as last execution", presentation, lead, "print.ledgr_run_completion",
      'entry("Last Execution", execution)', 'entry("Last Execution", labels[4L])', "none recorded")
  red("wrong plain stop reason", presentation, lead, "print.ledgr_run_completion",
      'stop$sentence %||% "not recorded"', '"Wrong stop reason"', "No permissible price available")
  red("missing Reason Code entry", presentation, lead, "print.ledgr_run_completion",
      'entry("Reason Code", if (is.null(stop)) "not recorded" else x$stop_reason, "  "),',
      "", "Reason Code")
  red("none recorded when completion evidence is unavailable", presentation, unavailable, "print.ledgr_run_completion",
      'ledgr_result_window(x, NULL, NULL, width), ledgr_cash_refusal_line(x)',
      'ledgr_result_window(x, NULL, NULL, width), ledgr_cash_refusal_line(x), "Last Execution     none recorded"',
      "none recorded")
  red("requested and valued through times swapped", presentation, lead, "print.ledgr_run_completion",
      'labels[is.na(instants)] <- "unknown"',
      'labels[is.na(instants)] <- "unknown"\n  labels[c(2L, 4L)] <- labels[c(4L, 2L)]', "16:00:00")
  for (method in c("print.ledgr_backtest_summary", "print.ledgr_run_completion")) {
    red(paste("read attempted by", method), reads, offline, method, "function(x, ...) {",
        "function(x, ...) {\n  tryCatch(ledgr_backtest_read_connection(x), error = function(e) NULL)",
        "calls")
  }
  plan <- "plan-and-result-disclosure"
  assumed <- "results disclose assumed session"
  membership <- "results name a membership universe"
  settlement <- "clean and settlement-only results"
  refused <- "held refused facts count as unsupported"
  red("assumed-family notice before Data limitations", plan, assumed, "ledgr_result_data_limitations",
      c('c("", "Data limitations", ledgr_wrap_text(', 'indent = "  ", width = width))'),
      c('c("", ledgr_wrap_text(', 'indent = "  ", width = width), "", "Data limitations")'),
      "Data limitations")
  red("nine-session price carry", plan, assumed, "ledgr_print_valuation_summary",
      "      rows$value,", '      sub("^5 sessions$", "9 sessions", rows$value),', "9 sessions")
  red("FROZEN instead of CURRENT", plan, membership, "ledgr_valuation_headline",
      "Valuation: CURRENT - every held mark was a current close",
      "Valuation: FROZEN - every held mark was a current close", "FROZEN")
  red("missing price-carry label", plan, assumed, "ledgr_print_valuation_summary",
      "  if (!is.null(rows)) {", '  if (!is.null(rows)) {\n    rows$label[rows$setting == "history.price_carry"] <- ""',
      "Price carry")
  red("invented assumed-worthless warning", actions, settlement, "print.ledgr_backtest_summary",
      '    if (length(warnings) || nrow(x$warmup) || x$off_session_bars > 0L) c("", "Warnings", warnings)',
      '    c("", "Warnings", "  assumed worthless.", warnings)', "assumed worthless")
  red("Valued instead of Requested at width 48", persistence, first_pulse, "print.ledgr_run_completion",
      'ledgr_pad_text(c("Requested", labels[1L], labels[2L])',
      'ledgr_pad_text(c("Valued", labels[1L], labels[2L])', "Valued")
  red("Observed instead of Requested in summary", persistence, first_pulse, "print.ledgr_backtest_summary",
      "ledgr_result_window(completion, completion$achieved_start_utc, completion$achieved_end_utc, width)",
      'sub("^Requested ", "Observed  ", ledgr_result_window(completion, completion$achieved_start_utc, completion$achieved_end_utc, width))',
      "Observed")
  red("held heading instead of sealed heading in focused actions", actions, refused,
      "ledgr_print_corporate_action_summary", "  Sealed refusal reasons:", "  Refusal reasons:",
      "Sealed refusal reasons")
  red("held heading instead of sealed heading in financial summary", actions, refused, "print.ledgr_backtest_summary",
      "  annualization <-",
      '  warnings <- sub("Sealed refusal reasons:", "Refusal reasons:", warnings, fixed = TRUE)\n  annualization <-',
      "Sealed refusal reasons")
  red("incorrect exposure-basis suffix at width 120", presentation, lead, "print.ledgr_run_completion",
      '"Last accepted close (gross)"',
      'if (width == 120L) "Last accepted close (net)" else "Last accepted close (gross)"',
      "Last accepted close (net)")
  stopifnot(!any(startsWith(readLines(log), "UNVERIFIED ")))
}
