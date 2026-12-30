# Where the history and decision reads of the Cut 43 unscheduled run spend
# their time on one installed build. A diagnostic: no gate evidence, no
# registered protocol, shared machine, host plan as found.
#
# One process per call, as the protocol's read cells do it: the run is made
# by one process (--make), each reader process then meets the stored run
# cold, opens it and asks the cell's frozen requests in the cell's order.
#
#   Rscript localize.R --make --lib=<ledgr library> --inputs=<registry csv> --protocol=<Cut 43 protocol folder>
#     --store=<new store file> --requests=<new csv> --schedule=none
#   Rscript localize.R --lib= --inputs= --protocol= --store= --requests= --read=history|point
#     --out=<file stem> [--trace]
#
# --trace logs every DBI call with its time and ledgr call chain, the call
# chain of every validation call, and a profile of extra later reads.
a <- commandArgs(TRUE)
opt <- function(name) sub(paste0("^--", name, "="), "", grep(paste0("^--", name, "="), a, value = TRUE))
Sys.setenv(CUT43_INPUTS = normalizePath(opt("inputs"), winslash = "/", mustWork = TRUE))
suppressPackageStartupMessages(library(ledgr, lib.loc = opt("lib")))
options(ledgr.debug = FALSE)
source(file.path(opt("protocol"), "workloads.R"))
input <- cut43_input("sharadar")

if ("--make" %in% a) {
  stopifnot(!file.exists(opt("store")), file.copy(input$path, opt("store")))
  cut43_child()
  cat("MADE", basename(dirname(opt("store"))), "\n")
  quit(status = 0L)
}

tracing <- "--trace" %in% a
kind <- opt("read")
stopifnot(kind %in% c("history", "point"))
requests <- utils::read.csv(opt("requests"), stringsAsFactors = FALSE, colClasses = "character")
requests <- requests[requests$read == kind, , drop = FALSE]
state <- new.env()
state$phase <- "open"
state$depth <- 0L
state$events <- list()
state$valid <- list()
chain <- function() {
  names <- vapply(sys.calls(), function(k) {
    f <- k[[1L]]
    if (is.name(f)) as.character(f) else paste(deparse(f, nlines = 1L), collapse = "")
  }, "")
  names <- sub("^ledgr:::?", "", names)
  paste(unique(grep("^ledgr_", names, value = TRUE)), collapse = " > ")
}

# Every call of the one validation entry: its time, the read it served and
# the ledgr functions it was reached through.
ns <- asNamespace("ledgr")
original <- get("ledgr_diagnostic_require_coverage", envir = ns, inherits = FALSE)
watched <- function(...) {
  t0 <- cut43_clock()
  from <- chain()
  on.exit({
    n <- length(state$valid) + 1L
    state$valid[[n]] <- data.frame(phase = state$phase, seconds = cut43_clock() - t0, chain = from, stringsAsFactors = FALSE)
  }, add = TRUE)
  original(...)
}
unlockBinding("ledgr_diagnostic_require_coverage", ns)
assign("ledgr_diagnostic_require_coverage", watched, envir = ns)
lockBinding("ledgr_diagnostic_require_coverage", ns)

.probe_enter <- function(fn, statement = "") {
  state$depth <- state$depth + 1L
  if (state$depth == 1L) {
    state$fn <- fn
    state$sql <- if (is.character(statement) && length(statement)) statement[[1L]] else ""
    state$from <- chain()
    state$t0 <- cut43_clock()
  }
  invisible(NULL)
}
.probe_exit <- function() {
  if (state$depth == 1L) {
    n <- length(state$events) + 1L
    state$events[[n]] <- data.frame(phase = state$phase, fn = state$fn, seconds = cut43_clock() - state$t0,
      chain = state$from, sql = state$sql, stringsAsFactors = FALSE)
  }
  state$depth <- state$depth - 1L
  invisible(NULL)
}
if (tracing) {
  with_sql <- c("dbGetQuery", "dbExecute", "dbSendQuery", "dbSendStatement")
  bare <- c("dbFetch", "dbBind", "dbClearResult", "dbBegin", "dbCommit", "dbRollback", "dbWriteTable", "dbAppendTable",
    "dbExistsTable", "dbListTables", "dbReadTable", "dbRemoveTable")
  traced <- character()
  for (fn in c(with_sql, bare)) {
    tracer <- if (fn %in% with_sql) bquote(.probe_enter(.(fn), statement)) else bquote(.probe_enter(.(fn)))
    ok <- try(suppressMessages(trace(fn, tracer = tracer, exit = quote(.probe_exit()), where = asNamespace("DBI"),
      print = FALSE)), silent = TRUE)
    if (!inherits(ok, "try-error")) traced <- c(traced, fn)
  }
  for (fn in c("duckdb_register", "duckdb_unregister")) {
    ok <- try(suppressMessages(trace(fn, tracer = bquote(.probe_enter(.(fn))), exit = quote(.probe_exit()),
      where = asNamespace("duckdb"), print = FALSE)), silent = TRUE)
    if (!inherits(ok, "try-error")) traced <- c(traced, fn)
  }
  cat("traced:", paste(traced, collapse = " "), "\n")
}

t0 <- cut43_clock()
snapshot <- cut43_open(opt("store"), input)
t1 <- cut43_clock()
bt <- ledgr::ledgr_run_open(snapshot, "cut43")
t2 <- cut43_clock()
at <- as.POSIXct(requests$ts_utc, tz = "UTC", format = "%Y-%m-%dT%H:%M:%SZ")
ask <- function(i) {
  if (kind == "history") ledgr::ledgr_run_explain(bt, requests$instrument_id[[i]])
  else ledgr::ledgr_run_explain(bt, requests$instrument_id[[i]], at[[i]])
}
reads <- do.call(rbind, lapply(seq_len(nrow(requests)), function(i) {
  state$phase <- sprintf("%02d %s", i, requests$step[[i]])
  t <- cut43_clock()
  got <- ask(i)
  seconds <- cut43_clock() - t
  kinds <- if ("row_kind" %in% names(got)) paste(names(table(got$row_kind)), as.integer(table(got$row_kind)), collapse = " ") else ""
  data.frame(read = i, step = requests$step[[i]], same_instrument_as_first = requests$instrument_id[[i]] == requests$instrument_id[[1L]],
    seconds, rows = NROW(got), columns = NCOL(got), row_kinds = kinds, stringsAsFactors = FALSE)
}))
reads$snapshot_open_s <- t1 - t0
reads$run_open_s <- t2 - t1
stem <- opt("out")
utils::write.csv(reads, paste0(stem, "_reads.csv"), row.names = FALSE)
utils::write.csv(do.call(rbind, state$valid), paste0(stem, "_validation.csv"), row.names = FALSE)
if (tracing) {
  # A profile of further later reads: three of the first history request, or
  # the six later decision requests once more.
  state$phase <- "profile"
  prof <- paste0(stem, "_rprof.out")
  Rprof(prof, interval = 0.005)
  if (kind == "history") for (i in 1:3) invisible(ask(1L)) else for (i in seq_len(nrow(requests))[-1L]) invisible(ask(i))
  Rprof(NULL)
  top <- summaryRprof(prof)
  total <- top$sampling.time
  by <- top$by.total
  by <- by[order(-by$total.time), c("total.time", "self.time")]
  by$function_name <- rownames(by)
  utils::write.csv(cbind(sampled_s = total, utils::head(by, 80L)), paste0(stem, "_profile.csv"), row.names = FALSE)
  utils::write.csv(do.call(rbind, state$events), paste0(stem, "_statements.csv"), row.names = FALSE)
}
close(bt)
ledgr::ledgr_snapshot_close(snapshot)
cat("READ", kind, sprintf("%.3f", reads$seconds), "\n")
