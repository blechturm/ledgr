# Cut 58 WS119 (LDG-3439) acceptance 6: Round 3 gallery replay.
#
#   Rscript gallery_replay.R <base lib> <candidate lib> <out dir> <work dir> [--shim-ldg3436] [--previous=<dir>]
#
# --previous names an earlier candidate capture folder (the dry run's). Each
# display that changed since it gets an owner of its own (LDG-3437 labels or
# the WS119 maintainer fixes of 2026-12-28; ws119_again_owner()), written to
# gallery-changed-since-dryrun.txt and the dispositions' last two columns.
# The comparison alone reruns as `gallery_replay.R compare <work> <out> [<dir>]`.
#
# Runs dev/audit/ws11a/round3/capture.R unchanged, `make` with each library
# (TTR installed) and `read` on the copied store with a library that holds
# ledgr and its imports but not TTR: 80 and 120 columns, live, reopened and
# copied, before (base) and after (candidate). A supplement adds the
# candidate comparison (wf$candidate_comparison, LDG-3430), which capture.R
# predates: live, reopened and copied. Writes, per case and width, whether
# the masked display changed and its proposed owner (gallery-dispositions.csv),
# the changed displays side by side (gallery-changed.txt), and the 20-line
# first-screen gate at 80 columns (gallery-first-screen.csv). The gate
# compares each first screen with the status, outcome and material warnings
# derived from the case's returned value: an expect pass reruns capture.R in
# its own folder with show_case() wrapped to record them (WS119 round 1;
# the supplement records them for the comparison). Round 3's own
# probes/first_screen.R runs on both captures for the record.
helpers <- file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE),
                                                                       value = TRUE)[[1L]]), winslash = "/")), "helpers.R")
source(helpers)
args <- commandArgs(TRUE)
round3 <- file.path(ws119_repo(), "dev", "audit", "ws11a", "round3")

# Run the Cut 72 gate controls with
# gallery_replay.R controls <work> <out> [<historical capture make.rds>].
# Run one capture at a time with the caller's debug and temporary settings.
ws119_vanilla <- function(script, script_args, env = character()) {
  if (length(env)) {
    old <- Sys.getenv(names(env), unset = NA)
    on.exit(for (k in names(old)) if (is.na(old[[k]])) Sys.unsetenv(k) else do.call(Sys.setenv, as.list(old[k])))
    do.call(Sys.setenv, as.list(env))
  }
  system2(ws119_rscript, shQuote(c("--vanilla", script, script_args), type = "cmd"))
}

# First-screen cases by kind (20 lines at 80 columns).
ws119_gate_kinds <- list(
  "print(bt)" = c("refused", "held", "flat", "incomplete", "quick", "run", "original", "reopened"),
  "summary(bt)" = c("refused-summary", "held-summary", "flat-summary", "incomplete-summary", "quick-summary"),
  explanation = c("refused-why", "quick-why-all", "quick-why", "quick-why-mixed", "one-decision", "copied-explanation"),
  sweep = c("sweep", "mixed", "truncated", "many-candidates"),
  review = c("review"),
  "walk-forward" = c("walk", "many-folds", "copied-session"),
  comparison = c("comparison-live", "comparison-reopened", "comparison-copied"))
ws119_gate_kind <- function(id) {
  hit <- names(ws119_gate_kinds)[vapply(ws119_gate_kinds, function(ids) id %in% ids, logical(1))]
  if (length(hit)) hit[[1L]] else NA_character_
}

# What a case's first screen must state, derived from the value the case
# returned (and, where the display is of a run, the run's stored record read
# through public calls of the build under test): `status`, `outcome` and
# every material `warnings` text, each a whitespace-normalised fixed string.
# `frame` is the capture environment the case ran in (it holds `s`, `bt`,
# `sweep`). Valuation-warning wording is written out here, not taken from
# ledgr.
ws119_expect_case <- function(kind, value, frame = NULL) {
  tally <- function(v) {
    v <- v[!is.na(v)]
    if (!length(v)) return("none")
    t <- table(factor(v, levels = sort(unique(v), method = "radix")))
    paste(sprintf("%d %s", as.integer(t), names(t)), collapse = ", ")
  }
  pct <- function(v) sprintf("%.2f%%", 100 * v)
  attempted <- function(status, noun) {
    sprintf("%d %s attempted: %d done, %d incomplete, %d failed.", length(status), noun,
            sum(status %in% "DONE"), sum(status %in% "INCOMPLETE"), sum(status %in% "FAILED"))
  }
  flagged <- function(status, state, assumed, noun, columns = "") {
    done <- status %in% "DONE"
    frozen <- sum(done & state %in% "frozen")
    used <- sum(done & !is.na(assumed) & assumed > 0L)
    if (frozen || used) sprintf(paste("Of the done %s, %d froze a holding and %d used an assumed terminal outcome;",
                                      "see %svaluation_state and %sassumed_terminal_outcomes."),
                                noun, frozen, used, columns, columns)
  }
  run_facts <- function(bt) {
    info <- ledgr_run_info(get("s", envir = frame), bt$run_id)
    diagnostics <- ledgr_results(bt, "diagnostics")
    valuation <- summary(bt, what = "valuation")
    terminal <- summary(bt, what = "actions")$terminal_outcomes
    available <- isTRUE(info$completion_evidence_available)
    prefix <- available && identical(info$complete_performance, FALSE)
    status <- info$status
    if (!available) status <- sprintf("%s (completion evidence unavailable)", status)
    if (available && !is.na(info$stop_reason)) status <- sprintf("%s (%s)", status, info$stop_reason)
    kinds <- c(if (isTRUE(valuation$frozen_instrument_sessions > 0L)) "frozen marks",
               if (any(terminal$assumption != "evidence", na.rm = TRUE)) "assumed terminal outcomes")
    list(id = encodeString(bt$run_id), status = status, prefix = prefix,
         coverage = ws119_coverage(info),
         basis = if (!available) "persisted equity; completion evidence unavailable" else if (prefix)
           "achieved prefix" else "requested window",
         metrics = ledgr_compute_metrics(bt), kinds = kinds,
         refusals = sum(diagnostics$stage %in% "execution" & diagnostics$outcome %in% "no_fill" &
                          diagnostics$reason_code %in% "insufficient_cash"))
  }
  run_expectation <- function(bt, summary_view) {
    f <- run_facts(bt)
    total <- f$metrics$total_return
    withheld <- if (summary_view) attr(f$metrics, "withheld", exact = TRUE)
    list(
      run_id = f$id, status = f$status, summary_view = summary_view,
      outcome = if (summary_view) paste("Total Return:", if (is.finite(total)) pct(total) else "N/A") else
        paste(if (f$prefix) "Total Return (achieved prefix):" else "Total Return:",
              if (is.na(total)) "unavailable" else pct(total)),
      basis = f$basis, coverage = f$coverage,
      refusals = f$refusals,
      warnings = c(
        if (length(f$kinds)) {
          if (summary_view) sprintf("WARNING: assumption-backed: %s; see below.", paste(f$kinds, collapse = ", ")) else
            "WARNING: this result relies on declared valuation or terminal assumptions."
        },
        if (length(withheld)) paste("Withheld:", paste(withheld, collapse = ", "))
      )
    )
  }
  switch(kind,
    "print(bt)" = run_expectation(value, FALSE),
    "summary(bt)" = run_expectation(get("bt", envir = frame), TRUE),
    explanation = {
      n <- nrow(value)
      list(status = sprintf("%d decision%s", n, if (n == 1L) "" else "s"),
           outcome = unique(as.character(value$execution_outcome)), warnings = character(),
           instruments = unique(as.character(value$instrument_id)), decisions = n)
    },
    sweep = {
      status <- as.character(value$status)
      warning_rows <- value[["warnings"]]
      warned <- is.list(warning_rows) && any(lengths(warning_rows) > 0L)
      list(status = attempted(status, "candidates"), outcome = as.character(value$candidate_id[[1L]]),
           warnings = c(if (any(!status %in% "DONE") || warned)
                          "Failures and warnings: ledgr_sweep_review(x, rank_by = ...)$issues.",
                        flagged(status, value[["valuation_state"]], value[["assumed_terminal_outcomes"]], "candidates")))
    },
    review = {
      sweep <- get("sweep", envir = frame)
      status <- as.character(sweep$status)
      list(status = attempted(status, "candidates"), outcome = as.character(value$top$candidate_id[[1L]]),
           warnings = flagged(status, sweep[["valuation_state"]], sweep[["assumed_terminal_outcomes"]],
                              "candidates"))
    },
    "walk-forward" = {
      source <- as.character(value$folds$selection_source)
      scores <- as.data.frame(value$scores)
      rows <- scores[!duplicated(scores[c("fold_seq", "window", "candidate_key")]), ]
      lines <- character()
      for (w in c("train", "test")) {
        r <- rows[rows$window == w, ]
        if (!nrow(r)) next
        noun <- if (w == "train") "train evaluations" else "test runs"
        lines <- c(lines, attempted(as.character(r$status), noun),
                   flagged(as.character(r$status), r$valuation_state, r$assumed_terminal_outcomes, noun))
      }
      flags <- unlist(value$degradation$warning_flags)
      list(status = paste("Status:", value$status),
           outcome = sprintf("Fold selections: %d from training, %d from a previous fold, %d without a candidate.",
                             sum(source %in% "train"), sum(source %in% "previous"), sum(source %in% "none")),
           warnings = c(lines,
             if (any(source %in% "none")) sprintf("Health warning: %d fold(s) had no candidate yet and ran no test window.",
                                                  sum(source %in% "none")),
             if (any(grepl("short_test_window", flags, fixed = TRUE)))
               "Health warning: one or more test windows are shorter than 90 calendar days."))
    },
    comparison = {
      list(status = paste0("Train scores: ", tally(value$train_score_state), "."),
           outcome = paste0("Test scores: ", tally(value$test_score_state), "."),
           warnings = c(flagged(value$train_status, value$train_valuation_state, value$train_assumed_terminal_outcomes,
                                "train evaluations", "train_"),
                        flagged(value$test_status, value$test_valuation_state, value$test_assumed_terminal_outcomes,
                                "test runs", "test_")))
    })
}

# 2026-12-29, Cut 72 LDG-3465: bind explanation evidence to the rendered
# header, outcome cells or tally, with the original base layout retained.
ws119_explanation_screen <- function(text, expected, role) {
  # The WS136 base already contains the WS135 print. The earlier Cut 58
  # base is still checked against its decision-explanation header and tally.
  legacy <- role == "base" && startsWith(text[1L], "Decision explanation | ")
  if (!legacy && expected$decisions == 1L) {
    suffix <- paste("|", expected$outcome)
    header <- paste(expected$instruments, suffix)
    end <- match(TRUE, !nzchar(trimws(text)), nomatch = length(text) + 1L) - 1L
    opening <- text[seq_len(end)]
    for (line in which(opening == suffix | endsWith(opening, paste0(" ", suffix)))) {
      prefix <- substr(opening[line], 1L, nchar(opening[line]) - nchar(suffix))
      instrument <- paste0(c(opening[seq_len(line - 1L)], sub(" $", "", prefix)), collapse = "")
      if (identical(instrument, expected$instruments)) return(list(status = header, st = line, oc = line))
    }
    return(list(status = header, st = NA_integer_, oc = NA_integer_))
  }
  count <- expected$status
  if (!legacy) {
    subject <- if (length(expected$instruments) == 1L) expected$instruments else
      paste(length(expected$instruments), "instruments")
    header <- paste(subject, "|", count, "(UTC)")
    st <- if (identical(text[1L], header)) 1L else NA_integer_
  } else {
    header <- count
    st <- if (startsWith(text[1L], "Decision explanation | ") &&
             grepl(paste("|", count, "|"), text[1L], fixed = TRUE)) 1L else NA_integer_
  }
  codes <- character(length(text))
  column <- NA_integer_
  for (i in seq_along(text)) {
    if (!nzchar(trimws(text[i]))) {
      column <- NA_integer_
    } else if (!is.na(column) && startsWith(text[i], " ")) {
      if (column > 0L) codes[i] <- sub(" .*", "", substring(text[i], column))
    } else if (grepl("^ +(row +|instrument_id +|instrument +|decision )", text[i])) {
      column <- regexpr("\\boutcome\\b", text[i])[[1L]]
    }
  }
  # For truncated histories either role may show an outcome only here.
  tally <- grep("^Outcomes: ", text)
  tally_codes <- character()
  tally_lines <- integer()
  if (length(tally)) {
    last <- which(seq_along(text) >= tally[1L] & endsWith(text, "."))[1L]
    if (!is.na(last)) {
      lines <- trimws(text[seq.int(tally[1L], last)])
      starts <- cumsum(c(1L, nchar(lines[-length(lines)]) + 1L))
      joined <- sub("[.]$", "", paste(lines, collapse = " "))
      # Consume each reason list together so its counts cannot be outcomes.
      entries <- gregexpr("(?:^Outcomes: |, )[0-9]+ ([^ ,()]+)(?: \\([^)]*\\))?", joined, perl = TRUE)[[1L]]
      if (entries[1L] > 0L) {
        start <- attr(entries, "capture.start")[, 1L]
        end <- start + attr(entries, "capture.length")[, 1L] - 1L
        tally_codes <- substring(joined, start, end)
        tally_lines <- tally[1L] + findInterval(end, starts) - 1L
      }
    }
  }
  oc <- vapply(expected$outcome, function(code) {
    hits <- c(which(codes == code), tally_lines[tally_codes == code])
    if (length(hits)) min(hits) else NA_integer_
  }, integer(1))
  list(status = header, st = st, oc = oc)
}

# 2026-12-30, Cut 72 LDG-3467/3468. The base keeps its Status and return
# entries. The candidate binds the status to its run ID and, for every
# summary, the return to its performance block.
ws119_coverage <- function(info) {
  if (!isTRUE(info$completion_evidence_available)) {
    return(list(lines = c("Completion evidence unavailable.",
      "Coverage of the requested period cannot be verified."), prefix = FALSE))
  }
  period <- function(from, through) {
    paste(paste(ledgr:::ledgr_display_time(c(from, through)), collapse = " to "), "UTC")
  }
  requested <- period(info$requested_start_utc, info$requested_end_utc)
  valued <- !anyNA(c(info$achieved_start_utc, info$achieved_end_utc))
  actual <- if (valued) period(info$achieved_start_utc, info$achieved_end_utc)
  lines <- if (identical(requested, actual)) actual else c(paste("Requested", requested),
    if (valued) paste("Valued", actual) else "No portfolio valuation was possible.")
  list(lines = lines, prefix = valued && isFALSE(info$complete_performance))
}

ws119_run_screen <- function(text, expected, role) {
  summary_view <- isTRUE(expected$summary_view)
  status <- expected$status
  run <- expected$run_id
  outcome <- expected$outcome
  if (identical(role, "candidate")) {
    entries <- trimws(text)
    recorded <- sub(" \\(.*\\)$", "", status)
    header <- paste(run, "|", recorded)
    headers <- grep(paste0(" \\| ", recorded, "$"), entries)
    st <- headers[entries[headers] == header]
    reason <- if (recorded != status) sub("^.* \\((.*)\\)$", "\\1", status)
    stop_row <- if (length(reason) && reason != "completion evidence unavailable") {
      grep(paste0("(", reason, ")."), entries, fixed = TRUE)
    }
    if (length(reason) && reason != "completion evidence unavailable" &&
        (length(stop_row) != 1L || grepl(reason, paste(entries[st], collapse = ""), fixed = TRUE))) st <- integer()
    shown <- sub("^Total Return( \\(achieved prefix\\))?: ", "Total Return ", outcome)
    if (identical(shown, "Total Return N/A")) shown <- "Total Return unavailable"
    oc <- which(entries == shown)
    performance <- grep("^Performance($| through last valuation$)", entries)
    boundary <- grep(if (summary_view) "^Risk$" else "^Closed Trades ", entries)
    if (summary_view && (length(performance) != 1L || length(boundary) != 1L ||
        length(oc) != 1L || oc <= performance || oc >= boundary)) oc <- integer()
    if (!summary_view && (length(boundary) != 1L || length(oc) != 1L || oc >= boundary)) oc <- integer()
    if (length(st) != 1L || length(oc) != 1L || st >= oc) oc <- integer()
    if (length(oc)) {
      before_return <- paste(entries[seq.int(st, oc)], collapse = " ")
      covered <- all(vapply(expected$coverage$lines, grepl, logical(1), x = before_return, fixed = TRUE))
      heading <- any(entries[seq.int(st, oc)] == "Performance through last valuation")
      if (!covered || !identical(heading, expected$coverage$prefix)) oc <- integer()
    }
    warnings <- as.character(expected$warnings)
    warnings[startsWith(warnings, "Withheld:")] <- "Annualized metrics withheld because the run is incomplete."
    if (expected$refusals > 0L) warnings <- c(warnings, sprintf("%d cash refusal%s (insufficient_cash)",
      expected$refusals, if (expected$refusals == 1L) "" else "s"))
    wn <- vapply(warnings, function(line) {
      at <- which(entries == line)
      if (length(at) != 1L || length(oc) != 1L) return(NA_integer_)
      if (startsWith(line, "WARNING:")) return(if (at < oc) at else NA_integer_)
      if (grepl("cash refusal", line, fixed = TRUE)) {
        call <- match("First cash refusal:", entries)
        start <- if (summary_view) match("Warnings", entries) else boundary
        if (!isTRUE(at > start && at < call)) return(NA_integer_)
      }
      if (at > oc) at else NA_integer_
    }, integer(1))
    return(list(status = header, outcome = shown, warnings = warnings, st = st, oc = oc, wn = wn))
  }
  status <- paste("Status:", status)
  st <- which(text == status)
  cash <- if (expected$refusals > 0L) sprintf("Cash refusals (insufficient_cash): %d", expected$refusals)
  warnings <- c(expected$warnings, cash)
  lead <- if (summary_view) seq_len(match("", text, nomatch = length(text) + 1L) - 1L) else seq_along(text)
  oc <- if (summary_view) lead[startsWith(text[lead], paste0(outcome, " "))] else lead[text[lead] == outcome]
  wn <- vapply(warnings, function(line) {
    entries <- text[lead]
    if (startsWith(line, "Cash refusals (")) entries <- trimws(entries)
    hits <- lead[entries == line | startsWith(entries, paste0(line, " (")) | startsWith(entries, paste0(line, " See "))]
    if (length(hits)) hits[[1L]] else NA_integer_
  }, integer(1), USE.NAMES = FALSE)
  list(status = status, outcome = outcome, warnings = warnings, st = st, oc = oc, wn = wn)
}

# Where each expected text ends in the printed lines (whitespace-normalised,
# leading comment marks dropped, so a wrapped sentence is found whole). The
# gate checks status and outcome by line 20. The amended run displays also
# check warning placement relative to the return. Other displays keep the
# 20-line warning bound.
ws119_first_screen <- function(text, expected, limit = 20L, role = "base") {
  norm <- gsub("[[:space:]]+", " ", trimws(sub("^#( i| ℹ)?", "", text)))
  joined <- paste(norm, collapse = " ")
  starts <- cumsum(c(1L, nchar(norm[-length(norm)]) + 1L))
  # A whole match: "refusals: 1" is not found inside "refusals: 16".
  end_line <- function(e) {
    if (!length(e)) return(integer())
    vapply(gsub("[[:space:]]+", " ", e), function(s) {
      p <- paste0("(?<![[:alnum:]_])", gsub("([][{}()+*^$|\\\\?.])", "\\\\\\1", s), "(?![[:alnum:]_])")
      at <- regexpr(p, joined, perl = TRUE)
      if (at < 0L) NA_integer_ else findInterval(at + attr(at, "match.length") - 1L, starts)
    }, integer(1), USE.NAMES = FALSE)
  }
  if (!is.null(expected$run_id)) {
    evidence <- ws119_run_screen(gsub("[[:space:]]+", " ", text), expected, role)
    expected[c("status", "outcome", "warnings")] <- evidence[c("status", "outcome", "warnings")]
    st <- evidence$st
    oc <- evidence$oc
    wn <- evidence$wn
  } else if (is.null(expected$decisions)) {
    st <- end_line(expected$status)
    oc <- end_line(expected$outcome)
    wn <- end_line(expected$warnings)
  } else {
    evidence <- ws119_explanation_screen(text, expected, role)
    expected$status <- evidence$status
    st <- evidence$st
    oc <- evidence$oc
    wn <- end_line(expected$warnings)
  }
  shown <- lengths(regmatches(joined, gregexpr("Of the done", joined, fixed = TRUE)))
  wanted <- sum(grepl("^Of the done", expected$warnings))
  amended_run <- identical(role, "candidate") && !is.null(expected$run_id)
  ok <- length(st) && !anyNA(st) && all(st <= limit) && length(oc) && !anyNA(oc) && all(oc <= limit) &&
    !anyNA(wn) && (amended_run || all(wn <= limit)) && shown == wanted
  data.frame(lines = length(text), expected_status = paste(expected$status, collapse = " | "),
             status_line = if (length(st)) max(st) else NA_integer_,
             expected_outcome = paste(expected$outcome, collapse = " | "),
             outcome_line = if (length(oc)) max(oc) else NA_integer_,
             expected_warnings = paste(expected$warnings, collapse = " | "),
             warning_line = if (length(wn)) max(wn) else NA_integer_,
             valuation_warnings_shown = shown, valuation_warnings_expected = wanted,
             gate = if (ok) "PASS" else "FAIL", stringsAsFactors = FALSE)
}

# capture.R with its show_case() wrapped: each first-screen case records the
# expectation derived from the value it returned. Display captures from this
# pass are compared with the plain capture's, so the expectation belongs to
# the display the gate reads. Evaluating a case once more is safe: capture.R
# already evaluates each case at two widths.
ws119_expect_pass <- function(scratch, mode, out_rds) {
  env <- new.env(parent = globalenv())
  env$commandArgs <- function(trailingOnly = FALSE) if (trailingOnly) c(scratch, mode) else base::commandArgs()
  expected <- list()
  wrap <- function(original) {
    force(original)
    function(id, expr, section, expected_error = FALSE) {
      caller <- parent.frame()
      code <- substitute(expr)
      if (missing(section)) section <- get("group", envir = caller)
      eval(as.call(list(original, id, code, section = section, expected_error = expected_error)), caller)
      kind <- ws119_gate_kind(id)
      if (!is.na(kind)) {
        value <- NULL
        utils::capture.output(value <- eval(code, caller))
        expected[[id]] <<- ws119_expect_case(kind, value, caller)
      }
      invisible(NULL)
    }
  }
  for (e in parse(file.path(round3, "capture.R"), keep.source = FALSE)) {
    eval(e, env)
    if (exists("show_case", envir = env, inherits = FALSE) && is.null(attr(env$show_case, "ws119"))) {
      env$show_case <- structure(wrap(env$show_case), ws119 = TRUE)
    }
  }
  saveRDS(expected, out_rds)
}

# Supplement: the candidate comparison in the capture.R format.
ws119_supplement <- function(lib, scratch, mode, out_rds, deps = NULL) {
  if (identical(mode, "copied")) {
    .libPaths(c(lib, deps), include.site = FALSE)
    stopifnot(!length(find.package("TTR", quiet = TRUE)))
    ws119_use_lib(lib, floor = FALSE, extra = deps)
  } else {
    ws119_use_lib(lib)
  }
  captures <- list()
  show <- function(id, value, call) {
    views <- lapply(stats::setNames(nm = c("80", "120")), function(w) {
      old <- options(width = as.integer(w), pillar.width = as.integer(w))
      on.exit(options(old))
      list(text = utils::capture.output(print(value)), notes = character(), class = paste(class(value), collapse = "/"),
           visible = TRUE, print_return = "-")
    })
    captures[[id]] <<- list(group = "Supplement: candidate comparison", call = call, views = views,
                            expected = ws119_expect_case("comparison", value))
  }
  session <- readRDS(file.path(scratch, "session.rds"))
  if (identical(mode, "live")) {
    # capture.R's "walk" inputs, rebuilt in a fresh store.
    bars <- function(day, price) data.frame(ts_utc = as.POSIXct(day, tz = "UTC"), instrument_id = "AAA",
                                            open = price, high = price, low = price, close = price, volume = 1000)
    day <- as.Date("2025-01-06") + c(0:4, 7:11)
    s <- ledgr_snapshot_from_df(bars(day, c(100,100,102,104,106,106,106,104,102,100)),
                                db_path = file.path(scratch, "supplement.duckdb"), snapshot_id = "weeks",
                                price_basis = "split_adjusted")
    ex <- ledgr_experiment(s, function(ctx, params) {
      target <- ctx$flat()
      target[] <- params$qty
      target
    }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
    grid <- ledgr_grid_named(one = list(strategy = list(qty = 1)), two = list(strategy = list(qty = 2)))
    folds <- ledgr_folds_rolling(day[1], day[10] + 1L, train_window = "7 days", test_window = "5 days")
    wf <- ledgr_walk_forward(ex, grid = grid, folds = folds, selection_rule = ledgr_rule_argmax("annualized_return"), seed = 1L)
    stopifnot(identical(wf$session_id, session))
    show("comparison-live", wf$candidate_comparison, "wf$candidate_comparison")
    invisible(lapply(wf$test_runs, close))
    ledgr_snapshot_close(s)
  } else {
    path <- file.path(scratch, if (identical(mode, "copied")) "recipient.duckdb" else "moved.duckdb")
    s <- ledgr_snapshot_open(path, verify = TRUE)
    show(paste0("comparison-", mode), ledgr_walk_forward_open(s, session)$candidate_comparison,
         "ledgr_walk_forward_open(s, session_id)$candidate_comparison")
    ledgr_snapshot_close(s)
  }
  saveRDS(captures, out_rds)
}

ws119_owner <- function(id) {
  rules <- list(
    "LDG-3467 backtest overview" =
      "^(flat|held|refused|quick|incomplete|run|original|reopened)$",
    "LDG-3466 snapshot and pulse context" = "^(snapshot|pulse|snapshot-summary|after-summary)$",
    "LDG-3468 summary opening and focused completion" = "^(flat|held|refused|quick|incomplete)-summary$|completion$",
    "LDG-3429 focused reads through summary(bt, what = )" = "-valuation$|^valuation-summary$|^corporate-actions$",
    "LDG-3465 explanation print" = "-why(-all|-mixed)?$|^one-decision$|^copied-explanation$|-focused$",
    "LDG-3436 run_id first on run result tables" = "fills|trades$|equity$|^returns-run$|availability$",
    "LDG-3434/3435 sweep and review prints" = "^(sweep|mixed|truncated|many-candidates|failed-only|successful-only|subset|filtered|review)$",
    "LDG-3435 renderer and quantity-step wording" = "^(candidate|failure|winner|experiment|plan|saved|sweep-info)$",
    "LDG-3434 promotion print" = "^(promotion|by-id)$",
    "LDG-3434 walk-forward print" = "^(walk|many-folds|copied-session)$",
    "LDG-3434/3435 grid print" = "grid$",
    "LDG-3433 versions groups in run information and strategy" = "^(run-info|metadata|strategy|copied-source|sweep-source)$",
    "LDG-3430 candidate comparison (new)" = "^comparison-(live|reopened|copied)$")
  hit <- names(rules)[vapply(rules, function(p) grepl(p, id), logical(1))]
  if (length(hit)) hit[[1L]] else ""
}

# Owner of a display that changed between an earlier candidate capture (the
# dry run on the provisional tree) and this one. The texts are joined and
# whitespace-collapsed (wrapping and column padding move with label width),
# then normalised in two ways: generated labels masked (old
# feature_<hex>/strategy_<hex> and *_empty forms, new c<hex>), and the three
# maintainer fixes of 2026-12-28 removed (the "Completion Evidence:" route line
# under the status line, the comparison route in the walk-forward footer).
# The owner is whichever normalisation makes the two equal; run_id on
# ledgr_run_fills() is attributed by case and by the run_id column appearing.
ws119_fix_owner <- "WS119 maintainer fix 2026-12-28"
ws119_again_owner <- function(id, prev, cand) {
  norm <- function(x, labels, fixes) {
    if (fixes) x <- x[!grepl("^Completion Evidence:", x)]
    s <- gsub("[[:space:]]+", " ", paste(x, collapse = " "))
    if (labels) {
      s <- gsub("(features?|strategy)_([0-9a-f]+|empty)(…|\\.\\.\\.)?", "<label>", s)
      # Old labels truncated by the column printer: "strateg...c3a1eb7a".
      s <- gsub("\\b(feat|strat)[a-z_/0-9]*(…|\\.\\.\\.)[0-9a-f]+", "<label>", s)
      s <- gsub("\\bc[0-9a-f]{7,}(…|\\.\\.\\.)?", "<label>", s)
      s <- gsub("<label>(/<label>)+", "<label>", s)
      s <- gsub("[─━-]{2,}", "-", s)
      s <- gsub(" ?<label> ?", "<label>", s)
    }
    if (fixes) s <- gsub("; every candidate per fold, including reused selections: x\\$candidate_comparison", "", s)
    s
  }
  if (identical(norm(prev, TRUE, FALSE), norm(cand, TRUE, FALSE))) return("LDG-3437 generated labels")
  if (identical(norm(prev, FALSE, TRUE), norm(cand, FALSE, TRUE))) return(paste(ws119_fix_owner, "(printed route)"))
  if (identical(norm(prev, TRUE, TRUE), norm(cand, TRUE, TRUE)))
    return(paste("LDG-3437 generated labels;", ws119_fix_owner, "(printed route)"))
  if (grepl("fills", id) && any(grepl("\\brun_id\\b", cand)) && !any(grepl("\\brun_id\\b", prev)))
    return(paste(ws119_fix_owner, "(run_id on ledgr_run_fills)"))
  # Column reflow: shorter labels free width, so a column listed in the
  # earlier capture's "more variables" footer is printed in the table. Holds
  # when the earlier capture shows old labels and this one new labels, every
  # footer column is in this capture's header, and the texts agree once the
  # table body (header, type and data rows) and the footer are set aside.
  old_lab <- "(features?|strategy)_[0-9a-f]+|\\b(feat|strat)[a-z_/0-9]*(…|\\.\\.\\.)[0-9a-f]+"
  if (any(grepl(old_lab, prev)) && any(grepl("\\bc[0-9a-f]{7,}\\b", cand))) {
    foot_start <- grep("^# ℹ [0-9]+ more variables?:", prev)
    if (length(foot_start)) {
      foot <- prev[foot_start[[1L]]]
      k <- foot_start[[1L]] + 1L
      while (k <= length(prev) && grepl("^#   ", prev[k])) { foot <- c(foot, prev[k]); k <- k + 1L }
      cols <- regmatches(paste(foot, collapse = " "), gregexpr("[A-Za-z_]+(?= <)", paste(foot, collapse = " "), perl = TRUE))[[1L]]
      head_line <- grep("\\bcandidate_id\\b", cand, value = TRUE)
      body <- function(x) x[!grepl("^ *[0-9]+ |^ *<|^ +[A-Za-z_]+( +[A-Za-z_]+)+ *$|^# ℹ [0-9]+ more variables?:|^#   [a-z_]+ <", x)]
      if (length(cols) && length(head_line) &&
          all(vapply(cols, function(cn) any(grepl(paste0("\\b", cn, "\\b"), head_line)), logical(1))) &&
          identical(norm(body(prev), TRUE, FALSE), norm(body(cand), TRUE, FALSE)))
        return(paste0("LDG-3437 generated labels (column reflow: ", paste(cols, collapse = ", "), " moves from the footer into the table)"))
    }
  }
  ""
}

ws119_gallery_compare <- function(work, out, previous = NULL) {
  read_dir <- function(dir) {
    x <- c(readRDS(file.path(dir, "make.rds")), readRDS(file.path(dir, "read.rds")))
    supp <- list.files(dir, "^supplement-.*\\.rds$", full.names = TRUE)
    for (f in supp) x <- c(x, readRDS(f))
    x
  }
  read_cases <- function(role) read_dir(file.path(work, role, "capture"))
  base <- read_cases("base")
  cand <- read_cases("candidate")
  prev <- if (!is.null(previous)) read_dir(previous)
  if (!is.null(previous)) {
    files <- list.files(previous, "\\.rds$", full.names = TRUE)
    ws119_write_csv(data.frame(file = basename(files), md5 = unname(tools::md5sum(files)),
                               modified = format(file.mtime(files), "%Y-%m-%d %H:%M:%S"), stringsAsFactors = FALSE),
                    file.path(out, "gallery-previous-capture.csv"))
  }
  ids <- union(names(base), names(cand))
  text_of <- function(z) if (is.null(z)) NULL else ws119_mask(c(z$text, z$notes))
  rows <- list()
  changed_text <- character()
  again_text <- character()
  for (id in ids) for (w in c("80", "120")) {
    b <- text_of(base[[id]]$views[[w]])
    c <- text_of(cand[[id]]$views[[w]])
    changed <- !identical(b, c)
    owner <- if (changed) ws119_owner(id) else ""
    again <- NA
    again_owner <- ""
    if (!is.null(prev)) {
      p <- text_of(prev[[id]]$views[[w]])
      # The run's measured elapsed seconds differ between any two runs; they
      # are not a display change.
      no_elapsed <- function(x) sub("^(Elapsed Sec:[[:space:]]+)[0-9.]+$", "\\1<elapsed>", x)
      again <- !identical(no_elapsed(p), no_elapsed(c))
      if (again) {
        again_owner <- ws119_again_owner(id, p, c)
        if (!nzchar(again_owner)) again_owner <- "UNEXPLAINED: review"
        again_text <- c(again_text, sprintf("######## %s @ %s (%s)", id, w, again_owner), "---- dry-run candidate", p,
                        "---- final candidate", c, "")
      }
      # A display the dry run left equal to the base changed only now: its
      # owner is the post-dry-run change alone.
      if (changed) {
        parts <- c(if (!identical(b, p)) owner, if (again) again_owner)
        owner <- paste(parts[nzchar(parts)], collapse = "; ")
      }
    }
    first_diff <- if (changed && !is.null(b) && !is.null(c)) {
      i <- which(vapply(seq_len(max(length(b), length(c))), function(k) !identical(b[k], c[k]), logical(1)))[1L]
      paste0("line ", i, ": '", substr(b[i], 1, 70), "' -> '", substr(c[i], 1, 70), "'")
    } else if (is.null(b)) "candidate only" else if (is.null(c)) "base only" else ""
    rows[[length(rows) + 1L]] <- data.frame(case = id, group = (cand[[id]] %||% base[[id]])$group, width = w,
      base_lines = length(b), cand_lines = length(c),
      base_widest = if (length(b)) max(nchar(b, type = "width")) else NA,
      cand_widest = if (length(c)) max(nchar(c, type = "width")) else NA,
      changed = changed, proposed_owner = owner,
      disposition = if (!changed) "unchanged" else if (nzchar(owner) && !grepl("UNEXPLAINED", owner)) "intended (proposed owner; confirm)" else "UNEXPLAINED: review",
      first_difference = first_diff, changed_since_dryrun = again, owner_since_dryrun = again_owner,
      stringsAsFactors = FALSE)
    if (changed) {
      clip <- function(x) if (length(x) > 60L) c(utils::head(x, 50L), sprintf("[... %d lines omitted ...]", length(x) - 55L),
                                               utils::tail(x, 5L)) else x
      changed_text <- c(changed_text, sprintf("######## %s @ %s (%s)", id, w, owner), "---- base", clip(b),
                        "---- candidate", clip(c), "")
    }
  }
  disp <- do.call(rbind, rows)
  ws119_write_csv(disp, file.path(out, "gallery-dispositions.csv"))
  writeLines(changed_text, file.path(out, "gallery-changed.txt"), useBytes = TRUE)
  if (!is.null(prev)) writeLines(again_text, file.path(out, "gallery-changed-since-dryrun.txt"), useBytes = TRUE)

  # First-screen gate at 80 columns: the status, outcome and every material
  # warning derived from the case's returned value (ws119_expect_case(),
  # recorded by the expect pass or the supplement) must end by line 20, and
  # no valuation warning may be stated that the values do not carry. The
  # expect pass's display must equal the plain capture's.
  gate <- list()
  for (role in c("base", "candidate")) {
    cases <- if (role == "base") base else cand
    dir <- file.path(work, role, "expect")
    expected <- c(readRDS(file.path(dir, "make-expected.rds")), readRDS(file.path(dir, "read-expected.rds")))
    again <- c(readRDS(file.path(dir, "make.rds")), readRDS(file.path(dir, "read.rds")))
    for (k in names(ws119_gate_kinds)) for (id in ws119_gate_kinds[[k]]) {
      z <- cases[[id]]
      row <- data.frame(role = role, kind = k, case = id, stringsAsFactors = FALSE)
      if (is.null(z)) {
        gate[[length(gate) + 1L]] <- cbind(row, same_display = NA, gate = if (role == "base") "absent" else "FAIL: missing")
        next
      }
      e <- z$expected %||% expected[[id]]
      x <- z$views[["80"]]$text
      same <- if (is.null(z$expected)) identical(text_of(again[[id]]$views[["80"]]), text_of(z$views[["80"]])) else NA
      if (is.null(e)) {
        gate[[length(gate) + 1L]] <- cbind(row, same_display = same, gate = "FAIL: no expectation")
        next
      }
      g <- ws119_first_screen(x, e, role = role)
      if (isFALSE(same)) g$gate <- "FAIL: expect pass display differs"
      gate[[length(gate) + 1L]] <- cbind(row, g, same_display = same)
    }
  }
  cols <- unique(unlist(lapply(gate, names)))
  gate <- do.call(rbind, lapply(gate, function(r) { r[setdiff(cols, names(r))] <- NA; r[cols] }))
  ws119_write_csv(gate, file.path(out, "gallery-first-screen.csv"))
  cand_gate <- gate[gate$role == "candidate", ]
  cat(sprintf("gallery: %d case-widths, %d changed, %d unexplained; first screen (candidate): %d of %d PASS\n",
              nrow(disp), sum(disp$changed), sum(grepl("UNEXPLAINED", disp$disposition)),
              sum(cand_gate$gate == "PASS"), nrow(cand_gate)))
  if (!is.null(prev)) {
    again <- disp[disp$changed_since_dryrun %in% TRUE, ]
    print(table(again$owner_since_dryrun))
  }
}
`%||%` <- function(a, b) if (is.null(a)) b else a

ws119_gallery_controls <- function(work, out, historical = NULL) {
  input <- function(role, case) {
    run <- file.path(work, role)
    x <- readRDS(file.path(run, "capture", "make.rds"))[[case]]$views[["80"]]$text
    expected <- readRDS(file.path(run, "expect", "make-expected.rds"))[[case]]
    list(text = x, expected = expected)
  }
  check <- function(role, case, control, expected, clean, planted) {
    first <- ws119_first_screen(clean, expected, role = role)
    second <- ws119_first_screen(planted, expected, role = role)
    stopifnot(first$gate == "PASS", second$gate == "FAIL")
    data.frame(role = role, case = case, control = control, clean = first$gate, planted = second$gate,
               clean_outcome_line = first$outcome_line, planted_outcome_line = second$outcome_line)
  }
  rows <- list()
  for (role in c("base", "candidate")) {
    run <- input(role, "refused")
    outcome <- ws119_first_screen(run$text, run$expected, role = role)$outcome_line
    stopifnot(length(run$text) >= 20L, !is.na(outcome))
    delayed <- append(run$text[-outcome], run$text[outcome], after = 20L)
    rows[[length(rows) + 1L]] <- check(role, "refused", "move return to line 21", run$expected, run$text, delayed)

    run <- input(role, "incomplete-summary")
    outcome <- ws119_first_screen(run$text, run$expected, role = role)$outcome_line
    stopifnot(!is.na(outcome))
    wrong <- run$text
    wrong[outcome] <- sub("Total Return", "Max Drawdown", wrong[outcome], fixed = TRUE)
    wrong <- append(wrong, run$text[outcome], after = match("", wrong))
    rows[[length(rows) + 1L]] <- check(role, "incomplete-summary", "move correct return out of its block",
                                       run$expected, run$text, wrong)
  }
  if (!is.null(historical)) {
    case <- "quick-why-all"
    text <- readRDS(historical)[[case]]$views[["80"]]$text
    expected <- input("base", case)$expected
    tally <- grep("^Outcomes:", text)
    stopifnot(length(tally) == 1L, startsWith(text[[1L]], "Decision explanation | "))
    rows[[length(rows) + 1L]] <- check("base", case, "remove historical tally", expected, text, text[-tally])
  }
  ws119_write_csv(do.call(rbind, rows), file.path(out, "gallery-controls.csv"))
}

# capture.R:258-262 asserts ledgr_run_fills(bt) and ledgr_results(bt, "fills")
# hold the same columns. LDG-3436 put run_id first on the second only, so the
# candidate stops there (see README, Findings). With --shim-ldg3436 the
# candidate's `make` runs capture.R by source() with only that one assertion
# recorded instead of enforced; every other stopifnot() is unchanged. The
# shim and its outcome are written to capture-shim.txt. Drop the flag once
# the finding is disposed.
ws119_capture_shim <- function(scratch, mode) {
  known <- "identical(lapply(direct, identity), lapply(wrapped, identity))"
  log <- character()
  env <- new.env(parent = globalenv())
  env$commandArgs <- function(trailingOnly = FALSE) if (trailingOnly) c(scratch, mode) else base::commandArgs()
  env$stopifnot <- function(...) {
    calls <- as.list(substitute(list(...)))[-1L]
    text <- vapply(calls, function(x) paste(deparse(x, width.cutoff = 500L), collapse = ""), "")
    hit <- text == known
    for (i in which(hit)) log <<- c(log, sprintf("%s -> %s", known, isTRUE(eval(calls[[i]], parent.frame()))))
    if (any(!hit)) eval(as.call(c(quote(base::stopifnot), calls[!hit])), parent.frame())
    invisible(TRUE)
  }
  on.exit(writeLines(c("capture.R run with the LDG-3436 shim (gallery_replay.R --shim-ldg3436).",
                       "Recorded instead of enforced:", if (length(log)) log else "assertion not reached"),
                     file.path(scratch, "capture-shim.txt")), add = TRUE)
  sys.source(file.path(round3, "capture.R"), envir = env, keep.source = FALSE)
}

mode <- args[[1L]]
if (identical(mode, "capture-shim")) {
  ws119_capture_shim(args[[2L]], args[[3L]])
} else if (identical(mode, "expect")) {
  ws119_expect_pass(args[[2L]], args[[3L]], file.path(args[[2L]], paste0(args[[3L]], "-expected.rds")))
} else if (identical(mode, "supplement")) {
  ws119_supplement(args[[2L]], args[[3L]], args[[4L]], args[[5L]], if (length(args) >= 6L) args[[6L]])
} else if (identical(mode, "compare")) {
  ws119_gallery_compare(args[[2L]], args[[3L]], if (length(args) >= 4L) args[[4L]])
} else if (identical(mode, "controls")) {
  ws119_gallery_controls(args[[2L]], args[[3L]], if (length(args) >= 4L) args[[4L]])
} else {
  if (length(args) < 4L) stop("usage: gallery_replay.R <base lib> <candidate lib> <out dir> <work dir> [--shim-ldg3436] [--previous=<capture dir>]")
  previous <- sub("^--previous=", "", grep("^--previous=", args, value = TRUE))
  previous <- if (length(previous)) normalizePath(previous, winslash = "/", mustWork = TRUE)
  libs <- c(base = normalizePath(args[[1L]], winslash = "/", mustWork = TRUE),
            candidate = normalizePath(args[[2L]], winslash = "/", mustWork = TRUE))
  out <- args[[3L]]
  work <- normalizePath(args[[4L]], winslash = "/", mustWork = FALSE)
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  deps <- ws119_nottr_deps(file.path(dirname(work), "nottr-deps"))
  empty <- file.path(work, "no-user-lib")
  dir.create(empty, recursive = TRUE, showWarnings = FALSE)
  for (role in names(libs)) {
    scratch <- file.path(work, role, "capture")
    unlink(scratch, recursive = TRUE)
    dir.create(scratch, recursive = TRUE)
    shim <- role == "candidate" && "--shim-ldg3436" %in% args
    st <- if (shim) {
      ws119_vanilla(ws119_self(), c("capture-shim", scratch, "make"),
                    c(R_LIBS = paste(libs[[role]], ws119_floor_lib, sep = ";")))
    } else {
      ws119_vanilla(file.path(round3, "capture.R"), c(scratch, "make"),
                    c(R_LIBS = paste(libs[[role]], ws119_floor_lib, sep = ";")))
    }
    if (shim) file.copy(file.path(scratch, "capture-shim.txt"), file.path(out, "gallery-capture-shim.txt"), overwrite = TRUE)
    if (st != 0L) stop("capture make failed for ", role)
    st <- ws119_vanilla(file.path(round3, "capture.R"), c(scratch, "read"),
                        c(R_LIBS = paste(libs[[role]], deps, sep = ";"), R_LIBS_USER = empty, R_LIBS_SITE = empty))
    if (st != 0L) stop("capture read failed for ", role)
    # The expect pass: capture.R again in its own folder, recording each
    # first-screen case's expectation from its returned value.
    expect <- file.path(work, role, "expect")
    unlink(expect, recursive = TRUE)
    dir.create(expect, recursive = TRUE)
    st <- ws119_vanilla(ws119_self(), c("expect", expect, "make"),
                        c(R_LIBS = paste(libs[[role]], ws119_floor_lib, sep = ";")))
    if (st != 0L) stop("expect pass make failed for ", role)
    st <- ws119_vanilla(ws119_self(), c("expect", expect, "read"),
                        c(R_LIBS = paste(libs[[role]], deps, sep = ";"), R_LIBS_USER = empty, R_LIBS_SITE = empty))
    if (st != 0L) stop("expect pass read failed for ", role)
    if (role == "candidate") {
      for (m in c("live", "reopened")) {
        st <- ws119_vanilla(ws119_self(),
          c("supplement", libs[[role]], scratch, m, file.path(scratch, paste0("supplement-", m, ".rds"))))
        if (st != 0L) stop("supplement failed: ", m)
      }
      st <- ws119_vanilla(ws119_self(),
        c("supplement", libs[[role]], scratch, "copied", file.path(scratch, "supplement-copied.rds"), deps),
        c(R_LIBS_USER = empty, R_LIBS_SITE = empty))
      if (st != 0L) stop("supplement failed: copied")
    }
    ws119_vanilla(file.path(round3, "probes", "first_screen.R"), c(scratch, file.path(out, paste0("round3-first-screen-", role, ".csv"))),
                  c(R_LIBS = paste(libs[[role]], ws119_floor_lib, sep = ";")))
  }
  ws119_gallery_compare(work, out, previous)
}
