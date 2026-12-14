# Cut 43 (LDG-3340, LDG-3210): the phase sampler. One fresh-process run of a
# full-history Sharadar cell, or one cold full-table read of the run it
# stored, with a time and memory mark at the entry and exit of named internal
# steps and of every query on the diagnostic validation path. It answers
# where the process peak arises and gives the clocks the gates do not carry:
# the summary, the terminal build and write, and the decode, each exclusive
# of the validation nested in it. Not a timing record: each mark costs a few
# milliseconds. Aggregates only: step names, statement prefixes, seconds, MiB.
#
#   Rscript marks.R --lib=<library> --inputs=<registry csv> --work=<new dir>
#     --schedule=month|none --steps=<steps file>
#   Rscript marks.R --lib=<library> --inputs=<registry csv> --work=<that dir>
#     --steps=<steps file> --read
#   Rscript marks.R --probe      (the clock arithmetic on made-up marks)
#
# A steps file names one function per line, optionally as role=function.
# Roles: `validation` (the one validation entry), `summary` (the function
# that produces the summary row), `layout` (the first function the fold's
# publication calls, in its row layout, and nowhere else), `fold` (the fold)
# and `decode` (the decoder entry). A step the build does not have is
# reported as absent and skipped. The transaction's commit is marked on
# DBI::dbCommit. steps_base.txt holds the base build's steps and
# steps_ldg3341.txt the build's after LDG-3341; LDG-3210 adds the final
# candidate's before its window.
#
# Clocks, from the marks (inclusive intervals are printed beside them):
#   validation              every call of the validation entry
#   summary, exclusive      the summary calls less the validation nested in
#                           them
#   publication, exclusive  the terminal build and write: from the layout's
#                           entry inside the fold to the return of the fold's
#                           commit, less the summary calls and the validation
#                           calls inside that interval, each once
#   after the commit        from the commit's return to the fold's return
#                           (equity and returned state), reported apart
#   decode, exclusive       the decoder calls less the validation nested in
#                           them
# Without a layout mark or a commit inside the fold (a fold without a pulse,
# a rolled-back fold) there is no publication clock, and none is estimated.

# The intervals of one step: its entries and exits paired in order.
c43_intervals <- function(tag, at, name) {
  i <- which(tag == paste0(name, ":in"))
  o <- which(tag == paste0(name, ":out"))
  if (length(i) != length(o) || any(o < i)) stop(sprintf("marks of %s do not pair", name))
  data.frame(from = at[i], to = at[o])
}
# Seconds of the intervals `inner` that lie inside any interval of `outer`.
c43_inside <- function(inner, outer) {
  if (!nrow(inner) || !nrow(outer)) return(0)
  hit <- vapply(seq_len(nrow(inner)), function(k) any(inner$from[[k]] >= outer$from & inner$to[[k]] <= outer$to), logical(1L))
  sum(inner$to[hit] - inner$from[hit])
}
# The clocks of the header from marks (`tag`, `at`) and the roles' functions.
c43_phase_clocks <- function(tag, at, roles) {
  empty <- data.frame(from = numeric(), to = numeric())
  of <- function(role) if (is.na(roles[role])) empty else c43_intervals(tag, at, roles[[role]])
  span <- function(x) sum(x$to - x$from)
  validation <- of("validation")
  summary <- of("summary")
  decode <- of("decode")
  fold <- of("fold")
  layout <- of("layout")
  commit <- c43_intervals(tag, at, "commit")
  out <- c(validation = span(validation), validation_calls = nrow(validation), summary_inclusive = span(summary),
    summary_exclusive = span(summary) - c43_inside(validation, summary),
    decode_inclusive = span(decode), decode_exclusive = span(decode) - c43_inside(validation, decode),
    publication_inclusive = NA_real_, publication_exclusive = NA_real_, after_commit = NA_real_)
  if (nrow(fold) == 1L) {
    start <- layout$from[layout$from >= fold$from & layout$from <= fold$to]
    end <- commit$to[commit$to >= fold$from & commit$to <= fold$to]
    if (length(start) && length(end) && max(end) >= start[[1L]]) {
      publication <- data.frame(from = start[[1L]], to = max(end))
      # Validation nested in a summary call is removed with that call.
      alone <- validation
      if (nrow(alone) && nrow(summary)) {
        nested <- vapply(seq_len(nrow(alone)), function(k) any(alone$from[[k]] >= summary$from & alone$to[[k]] <= summary$to), logical(1L))
        alone <- alone[!nested, , drop = FALSE]
      }
      out[["publication_inclusive"]] <- span(publication)
      out[["publication_exclusive"]] <- span(publication) - c43_inside(summary, publication) - c43_inside(alone, publication)
      out[["after_commit"]] <- fold$to - publication$to
    }
  }
  if (any(out[!is.na(out)] < 0)) stop("a phase clock is negative: the marks are not nested as the roles say")
  out
}

args <- commandArgs(TRUE)
if (identical(args, "--probe")) {
  # Made-up marks, seconds. The base form: the summary encloses its
  # validation. The later form: the validation follows the summary.
  marks <- function(...) {
    x <- list(...)
    list(tag = vapply(x, `[[`, "", 1L), at = vapply(x, function(m) m[[2L]], 0))
  }
  roles <- c(validation = "v", summary = "s", layout = "l", fold = "f", decode = "d")
  ok <- TRUE
  say <- function(name, got, want) {
    same <- isTRUE(all.equal(unname(got), want))
    cat(sprintf("%-62s %-12s %s\n", name, paste(format(unname(got)), collapse = " "), if (same) "as required" else "WRONG"))
    ok <<- ok && same
  }
  # The layout at 8 to 10, the summary at 14 to 18 around its validation, the
  # commit returning at 19 and a second of work after it.
  base <- marks(list("f:in", 0), list("l:in", 8), list("l:out", 10), list("s:in", 14), list("v:in", 14.5), list("v:out", 17.5),
    list("s:out", 18), list("commit:in", 18.5), list("commit:out", 19), list("f:out", 20))
  k <- do.call(c43_phase_clocks, c(base, list(roles = roles)))
  say("summary encloses validation: validation 3", k[["validation"]], 3)
  say("  summary inclusive 4, exclusive 1", k[c("summary_inclusive", "summary_exclusive")], c(4, 1))
  say("  publication from the layout to the commit: 11, exclusive 7", k[c("publication_inclusive", "publication_exclusive")], c(11, 7))
  say("  after the commit 1", k[["after_commit"]], 1)
  later <- marks(list("f:in", 0), list("l:in", 8), list("l:out", 10), list("s:in", 14), list("s:out", 14.5), list("v:in", 15),
    list("v:out", 18), list("commit:in", 18.5), list("commit:out", 19), list("f:out", 20), list("d:in", 30), list("v:in", 30.5),
    list("v:out", 30.6), list("d:out", 33))
  k <- do.call(c43_phase_clocks, c(later, list(roles = roles)))
  say("validation after the summary: validation 3.1 in 2 calls", k[c("validation", "validation_calls")], c(3.1, 2))
  say("  summary inclusive 0.5, exclusive 0.5", k[c("summary_inclusive", "summary_exclusive")], c(0.5, 0.5))
  say("  publication 11, exclusive 7.5", k[c("publication_inclusive", "publication_exclusive")], c(11, 7.5))
  say("  decode inclusive 3, exclusive 2.9", k[c("decode_inclusive", "decode_exclusive")], c(3, 2.9))
  early <- marks(list("commit:in", 1), list("commit:out", 2), list("f:in", 3), list("l:in", 8), list("l:out", 10),
    list("commit:in", 18), list("commit:out", 19), list("f:out", 20), list("commit:in", 21), list("commit:out", 22))
  say("commits outside the fold are not its commit: publication 11", do.call(c43_phase_clocks, c(early, list(roles = roles)))[["publication_inclusive"]], 11)
  none <- do.call(c43_phase_clocks, c(marks(list("f:in", 0), list("commit:in", 0.5), list("commit:out", 0.6), list("f:out", 1)), list(roles = roles)))
  say("a fold without a layout mark: no publication clock", is.na(none[["publication_inclusive"]]), TRUE)
  rolled <- do.call(c43_phase_clocks, c(marks(list("f:in", 0), list("l:in", 0.2), list("l:out", 0.3), list("f:out", 1)), list(roles = roles)))
  say("a fold without a commit: no publication clock", is.na(rolled[["publication_inclusive"]]), TRUE)
  broken <- inherits(try(do.call(c43_phase_clocks, c(marks(list("v:in", 1), list("f:in", 2)), list(roles = roles))), silent = TRUE), "try-error")
  say("an entry without its exit is refused", broken, TRUE)
  absent <- do.call(c43_phase_clocks, c(base, list(roles = c(validation = "v", summary = NA, layout = "l", fold = "f", decode = NA))))
  say("a role the build lacks: publication less validation alone, 8", absent[["publication_exclusive"]], 8)
  if (!ok) quit(status = 1L)
  cat("MARKS_PROBES_PASS\n")
  quit(status = 0L)
}

opt <- function(name) sub(paste0("^--", name, "="), "", grep(paste0("^--", name, "="), args, value = TRUE))
here <- normalizePath(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])), winslash = "/")
Sys.setenv(LEDGR_INTERNAL_DEBUG = "0", CUT43_INPUTS = opt("inputs"))
suppressPackageStartupMessages(library(ledgr, lib.loc = opt("lib")))
options(ledgr.debug = FALSE)
ns <- asNamespace("ledgr")
w <- new.env()
sys.source(file.path(here, "..", "..", "timing", "protocols", "cut43-diagnostic-records-1", "workloads.R"), envir = w)
read <- "--read" %in% args
work <- opt("work")
path <- file.path(work, "working.duckdb")
input <- w$cut43_input("sharadar")
if (read) {
  stopifnot(file.exists(path))
} else {
  stopifnot(!file.exists(work))
  dir.create(work, recursive = TRUE)
  stopifnot(file.copy(input$path, path))
}

handle <- ps::ps_handle()
cap <- 20000L
tag <- extra <- character(cap); at <- wset <- peak <- numeric(cap)
n <- 0L; origin <- as.numeric(Sys.time())
MARK <- function(what, more = "") {
  m <- ps::ps_memory_info(handle)
  n <<- n + 1L
  if (n > cap) return(invisible(NULL))
  tag[[n]] <<- what; extra[[n]] <<- as.character(more)[[1L]]
  at[[n]] <<- as.numeric(Sys.time()) - origin
  wset[[n]] <<- m[["wset"]] / 2^20; peak[[n]] <<- m[["peak_wset"]] / 2^20
  invisible(NULL)
}
assign("MARK", MARK, envir = globalenv())
lines <- trimws(readLines(opt("steps"), warn = FALSE))
lines <- lines[nzchar(lines) & !startsWith(lines, "#")]
steps <- sub("^[a-z]+=", "", lines)
role_of <- ifelse(grepl("=", lines, fixed = TRUE), sub("=.*$", "", lines), NA_character_)
absent <- steps[!vapply(steps, exists, logical(1L), envir = ns, inherits = FALSE)]
roles <- c(validation = NA_character_, summary = NA_character_, layout = NA_character_, fold = NA_character_, decode = NA_character_)
known <- !is.na(role_of) & !steps %in% absent
stopifnot(all(role_of[known] %in% names(roles)), !anyDuplicated(role_of[known]))
roles[role_of[known]] <- steps[known]
for (f in setdiff(steps, absent)) {
  invisible(suppressMessages(trace(f, tracer = bquote(.GlobalEnv$MARK(.(paste0(f, ":in")))),
    exit = bquote(.GlobalEnv$MARK(.(paste0(f, ":out")))), where = ns, print = FALSE)))
}
# The transaction's commit, on the generic every commit goes through.
invisible(suppressMessages(trace("dbCommit", tracer = quote(.GlobalEnv$MARK("commit:in")), exit = quote(.GlobalEnv$MARK("commit:out")),
  where = asNamespace("DBI"), print = FALSE)))
if (exists("ledgr_diagnostic_db_get_query", envir = ns, inherits = FALSE)) {
  invisible(suppressMessages(trace("ledgr_diagnostic_db_get_query",
    tracer = quote(.GlobalEnv$MARK("query:in", substr(gsub("\\s+", " ", statement), 1L, 60L))),
    exit = quote(.GlobalEnv$MARK("query:out")), where = ns, print = FALSE)))
}

MARK("snapshot open and verify:in")
snapshot <- w$cut43_open(path, input)
MARK("snapshot open and verify:out")
if (read) {
  bt <- ledgr_run_open(snapshot, "marks")
  MARK("first full read:in")
  t0 <- proc.time()[["elapsed"]]
  rows <- nrow(ledgr_results(bt, "diagnostics"))
  secs <- proc.time()[["elapsed"]] - t0
  MARK("first full read:out")
  close(bt)
  what <- sprintf("first full read of %d rows", rows)
} else {
  exp <- w$cut43_experiment(snapshot, input, TRUE, "long", opt("schedule"))
  invisible(gc(reset = TRUE))
  MARK("ledgr_run:in")
  t0 <- proc.time()[["elapsed"]]
  close(ledgr_run(exp, params = list(n = 10L), seed = 420L, run_id = "marks"))
  secs <- proc.time()[["elapsed"]] - t0
  MARK("ledgr_run:out")
  what <- sprintf("run, schedule %s", opt("schedule"))
}
g <- gc()
ledgr_snapshot_close(snapshot)

k <- seq_len(min(n, cap))
cat(sprintf("MARKS sharadar %s: %.1f s with %d marks; peak working set %.0f MiB; R heap max used %.0f MiB\n",
  what, secs, n, max(peak[k]), sum(g[, 6L])))
if (length(absent)) cat(sprintf("MARKS   steps this build does not have: %s\n", paste(absent, collapse = ", ")))
rise <- c(0, diff(peak[k]))
for (j in which(rise >= 20)) {
  cat(sprintf("MARKS   peak +%.0f MiB to %.0f MiB in %.2f s, between %s and %s %s\n",
    rise[[j]], peak[[j]], at[[j]] - at[[j - 1L]], tag[[j - 1L]], tag[[j]],
    if (identical(tag[[j]], "query:out")) paste0("[", extra[[j - 1L]], "]") else extra[[j]]))
}
for (f in setdiff(steps, absent)) {
  x <- c43_intervals(tag[k], at[k], f)
  if (nrow(x)) cat(sprintf("MARKS   %s: %d call(s), %.2f s in all, longest %.2f s\n", f, nrow(x), sum(x$to - x$from), max(x$to - x$from)))
}
clocks <- c43_phase_clocks(tag[k], at[k], roles)
cat(sprintf("MARKS   clocks, seconds: validation %.2f in %d call(s); summary %.2f, exclusive of validation %.2f; %s\n",
  clocks[["validation"]], as.integer(clocks[["validation_calls"]]), clocks[["summary_inclusive"]], clocks[["summary_exclusive"]],
  if (read) sprintf("decode %.2f, exclusive of validation %.2f", clocks[["decode_inclusive"]], clocks[["decode_exclusive"]]) else
    if (is.na(clocks[["publication_inclusive"]])) "no publication clock: the fold has no layout mark or no commit" else
      sprintf("terminal build and write, layout to commit, %.2f, exclusive of summary and validation %.2f; after the commit %.2f",
        clocks[["publication_inclusive"]], clocks[["publication_exclusive"]], clocks[["after_commit"]])))
