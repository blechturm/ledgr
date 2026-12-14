# Cut 43 (LDG-3340, LDG-3210): the phase sampler. One fresh-process run of a
# full-history Sharadar cell with a memory mark at the entry and exit of the
# named internal steps and of every query on the diagnostic validation path.
# It answers where the process peak arises and what each phase adds. Not a
# timing record: each mark costs a few milliseconds. Aggregates only: step
# names, statement prefixes, seconds, MiB.
#
#   Rscript marks.R --lib=<library> --inputs=<registry csv> --work=<new dir>
#     --schedule=month|none --steps=<file of function names, one per line>
#
# A step the build does not have is reported as absent and skipped, so one
# list can name the steps of both forms. steps_base.txt holds the base
# build's; LDG-3210 adds the candidate's before its window.
opt <- function(name) sub(paste0("^--", name, "="), "", grep(paste0("^--", name, "="), commandArgs(TRUE), value = TRUE))
here <- normalizePath(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])), winslash = "/")
Sys.setenv(LEDGR_INTERNAL_DEBUG = "0", CUT43_INPUTS = opt("inputs"))
suppressPackageStartupMessages(library(ledgr, lib.loc = opt("lib")))
options(ledgr.debug = FALSE)
ns <- asNamespace("ledgr")
w <- new.env()
sys.source(file.path(here, "..", "..", "timing", "protocols", "cut43-diagnostic-records-1", "workloads.R"), envir = w)
work <- opt("work")
stopifnot(!file.exists(work))
dir.create(work, recursive = TRUE)
input <- w$cut43_input("sharadar")
path <- file.path(work, "working.duckdb")
stopifnot(file.copy(input$path, path))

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
steps <- trimws(readLines(opt("steps"), warn = FALSE))
steps <- steps[nzchar(steps) & !startsWith(steps, "#")]
absent <- steps[!vapply(steps, exists, logical(1L), envir = ns, inherits = FALSE)]
for (f in setdiff(steps, absent)) {
  suppressMessages(trace(f, tracer = bquote(.GlobalEnv$MARK(.(paste0(f, ":in")))),
    exit = bquote(.GlobalEnv$MARK(.(paste0(f, ":out")))), where = ns, print = FALSE))
}
if (exists("ledgr_diagnostic_db_get_query", envir = ns, inherits = FALSE)) {
  invisible(suppressMessages(trace("ledgr_diagnostic_db_get_query",
    tracer = quote(.GlobalEnv$MARK("query:in", substr(gsub("\\s+", " ", statement), 1L, 60L))),
    exit = quote(.GlobalEnv$MARK("query:out")), where = ns, print = FALSE)))
}

MARK("snapshot open and verify:in")
snapshot <- w$cut43_open(path, input)
MARK("snapshot open and verify:out")
exp <- w$cut43_experiment(snapshot, input, TRUE, "long", opt("schedule"))
invisible(gc(reset = TRUE))
MARK("ledgr_run:in")
t0 <- proc.time()[["elapsed"]]
invisible(ledgr_run(exp, params = list(n = 10L), seed = 420L))
secs <- proc.time()[["elapsed"]] - t0
MARK("ledgr_run:out")
g <- gc()
ledgr_snapshot_close(snapshot)

k <- seq_len(min(n, cap))
cat(sprintf("MARKS sharadar schedule %s: run %.1f s with %d marks; peak working set %.0f MiB; R heap max used %.0f MiB\n",
  opt("schedule"), secs, n, max(peak[k]), sum(g[, 6L])))
if (length(absent)) cat(sprintf("MARKS   steps this build does not have: %s\n", paste(absent, collapse = ", ")))
rise <- c(0, diff(peak[k]))
for (j in which(rise >= 20)) {
  cat(sprintf("MARKS   peak +%.0f MiB to %.0f MiB in %.2f s, between %s and %s %s\n",
    rise[[j]], peak[[j]], at[[j]] - at[[j - 1L]], tag[[j - 1L]], tag[[j]],
    if (identical(tag[[j]], "query:out")) paste0("[", extra[[j - 1L]], "]") else extra[[j]]))
}
for (f in setdiff(steps, absent)) {
  v <- which(tag[k] == paste0(f, ":in"))
  x <- which(tag[k] == paste0(f, ":out"))
  if (length(v) && length(v) == length(x)) {
    cat(sprintf("MARKS   %s: %d call(s), %.2f s in all, longest %.2f s; working set before the longest %.0f MiB, peak after it %.0f MiB\n",
      f, length(v), sum(at[x] - at[v]), max(at[x] - at[v]), wset[[v[[which.max(at[x] - at[v])]]]], peak[[x[[which.max(at[x] - at[v])]]]]))
  }
}
