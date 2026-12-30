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
    stopifnot(args[[2L]] == "base")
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
  shown <- capture.output(print(summary(bt)))
  start <- which(shown == "Completion Evidence:")
  stopifnot(length(start) == 1L)
  end <- start + match("", shown[seq.int(start + 1L, length(shown))])
  writeLines(shown[start:end], file.path(out, "summary-completion.txt"), useBytes = TRUE)
  writeLines(capture.output(print(ledgr_run_info(snapshot, bt$run_id))),
             file.path(out, "run-info.txt"), useBytes = TRUE)
}

ns <- asNamespace("ledgr")
with_fault <- function(name, from, to, code) {
  source_files <- file.path("R", c("backtest-results.R", "availability-results.R", "valuation-summary.R"))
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
  # This legacy block also pins two superseded spellings for each of two views.
  if (identical(title, unavailable)) {
    stopifnot(length(bad) == 4L, all(grepl("Status:|insufficient_cash", bad)))
  } else {
    stopifnot(length(bad) == 0L)
  }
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

  red("completion route delayed by a line", presentation, overview, "print.ledgr_backtest",
      "cat('summary", "cat('\\nsummary", "Expected ")
  red("cash count duplicated", presentation, overview, "ledgr_cash_refusal_line",
      c('  paste(if (is.na(count))', '"cash refusals (insufficient_cash)")'),
      c('  rep(paste(if (is.na(count))', '"cash refusals (insufficient_cash)"), 2L)'),
      "cash refusals (insufficient_cash)")
  red("quoted instrument broken across lines", presentation, overview, "ledgr_cash_refusal_hint",
      "line <- paste(first, instrument, time)",
      "instrument <- sub('this instrument', 'this\\n  instrument', instrument, fixed = TRUE)\n  line <- paste(first, instrument, time)",
      "No retained decision trace")
  sizing <- paste0('  sizing_lines <- utils::capture.output(ledgr_print_sizing_summary(sizing, compact = TRUE))\n',
                  '  cat(ledgr_wrap_text(sub(": +", ": ", sizing_lines), indent = "  ", width = width), sep = "\\n")\n')
  red("sizing moved before economic events", presentation, overview, "print.ledgr_backtest",
      c(sizing, "  actions <-"), c("", paste0(sizing, "  actions <-")), "diff(positions)")
  headline <- "headline$start_ts_utc, headline$end_ts_utc"
  red("requested bounds substituted", persistence, first_pulse, "ledgr_backtest_overview_header",
      headline, "completion$requested_start_utc, completion$requested_end_utc", "no valued pulse")
  red("achieved bounds substituted", presentation, "status formatting uses the equity bounds",
      "ledgr_backtest_overview_header", headline,
      "completion$achieved_start_utc, completion$achieved_end_utc", "2020-01-03")
  red("diagnostics route emitted for zero", presentation, "a clean overview shows DONE",
      "ledgr_cash_refusal_routes", "if (!isTRUE(completion$insufficient_cash_count > 0L)) return(NULL)",
      "if (is.na(completion$insufficient_cash_count)) return(NULL)", "ledgr_")
  red("blank line inserted in summary lead", presentation, lead, "ledgr_summary_lead_lines",
      "paste0(id, status),", 'paste0(id, status), "",', "all(nzchar(lead))")
  red("refusal call inserted in summary lead", presentation, overview, "print.ledgr_backtest_summary",
      c("  cat(lead, sep", "  routes <- ledgr_cash_refusal_routes(completion, ledgr_display_width())"),
      c("  lead <- append(lead, ledgr_cash_refusal_hint(completion, ledgr_display_width()), after = length(lead) - 1L)\n  cat(lead, sep",
        "  routes <- tail(ledgr_cash_refusal_routes(completion, ledgr_display_width()), 1L)"),
      "end + 2L")
  red("complete status line clipped", presentation, lead, "ledgr_summary_lead_lines",
      c("room <- ledgr_summary_lead_width - max(nchar(status), ledgr_text_width(status))", "paste0(id, status),"),
      c("room <- Inf", 'paste0(strtrim(paste0(id, status), 77L), "..."),'), "valuation_horizon_exhausted")
  window <- 'sprintf("Window: %s; requested window differs", achieved)'
  red("nonempty intraday window clipped", presentation, lead, "ledgr_summary_window_line",
      window, "if (same_start) strtrim(line, 80L) else sprintf('Window: %s; requested window differs', achieved)",
      "requested window differs")
  red("empty intraday window clipped", persistence, first_pulse, "ledgr_summary_window_line",
      window, "if (!same_start) strtrim(line, 80L) else sprintf('Window: %s; requested window differs', achieved)",
      "requested window differs")
  red("expanded withheld line printed in lead", presentation, lead, "ledgr_summary_lead_lines",
      "if (nchar(line) > ledgr_summary_lead_width) line <- paste", "if (FALSE) line <- paste",
      "nchar(lead)")
  red("last valuation printed as last execution", presentation, lead, "print.ledgr_run_completion",
      'entry("Last Executed:", labels[6L])', 'entry("Last Executed:", labels[5L])', "unknown$")
  red("requested and achieved through times swapped", presentation, lead, "print.ledgr_run_completion",
      "  labels[is.na(instants)] <- \"unknown\"",
      "  labels[is.na(instants)] <- \"unknown\"\n  labels[c(2L, 4L)] <- labels[c(4L, 2L)]", "16:00:00")
  red("unavailable performance presented as incomplete", presentation, unavailable, "print.ledgr_run_completion",
      '    "unavailable"', '    "incomplete"', "Performance: unavailable")
  red("warning headline ignores console width", presentation, "the warning names both assumptions",
      "ledgr_print_result_assumption_warning",
      'ledgr_wrap_text(lines[[1L]], indent = "  ", width = width)', "lines[[1L]]", "nchar(headline")
  for (method in c("print.ledgr_backtest_summary", "print.ledgr_run_completion")) {
    red(paste("read attempted by", method), reads, offline, method, "function(x, ...) {",
        "function(x, ...) {\n  tryCatch(ledgr_backtest_read_connection(x), error = function(e) NULL)",
        "calls")
  }
  stopifnot(!any(startsWith(readLines(log), "UNVERIFIED ")))
}
