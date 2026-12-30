# Sizing of the LDG-3458 history-read correction: where the built per-pulse
# check spends its time. The captured inputs of one later history read
# (request "one") replayed through growing prefixes of the built work, each
# loop timed alone. A diagnostic.
#
#   Rscript sizing_parts.R --lib= --inputs= --protocol= --store= --requests= --out=<folder> [--reps=15]
a <- commandArgs(TRUE)
opt <- function(name) sub(paste0("^--", name, "="), "", grep(paste0("^--", name, "="), a, value = TRUE))
Sys.setenv(CUT43_INPUTS = normalizePath(opt("inputs"), winslash = "/", mustWork = TRUE))
suppressPackageStartupMessages(library(ledgr, lib.loc = opt("lib")))
options(ledgr.debug = FALSE)
source(file.path(opt("protocol"), "workloads.R"))
input <- cut43_input("sharadar")
reps <- if (length(opt("reps"))) as.integer(opt("reps")) else 15L
requests <- utils::read.csv(opt("requests"), stringsAsFactors = FALSE, colClasses = "character")
requests <- requests[requests$read == "history", , drop = FALSE]
id <- requests$instrument_id[[1L]]
snapshot <- cut43_open(opt("store"), input)
bt <- ledgr::ledgr_run_open(snapshot, "cut43")
ns <- asNamespace("ledgr")
built <- list(require = get("ledgr_availability_require_view", envir = ns), flags = get("ledgr_availability_view_flags", envir = ns),
  digest = get("ledgr_member_digest", envir = ns))
set <- function(name, value) {
  unlockBinding(name, ns)
  assign(name, value, envir = ns)
  lockBinding(name, ns)
}
invisible(ledgr::ledgr_run_explain(bt, id))
cap <- new.env()
cap$i <- 0L; cap$view <- list(); cap$positions <- list(); cap$cells <- list(); cap$digest <- list()
set("ledgr_availability_view_flags", function(view, positions, last) {
  cap$i <- cap$i + 1L
  cap$view[[cap$i]] <- view
  cap$positions[[cap$i]] <- positions
  built$flags(view, positions, last)
})
set("ledgr_availability_require_view", function(flags, cells, digest, last, run_id, ts_utc) {
  cap$cells[[cap$i]] <- cells
  cap$digest[[cap$i]] <- digest
  built$require(flags, cells, digest, last, run_id, ts_utc)
})
invisible(ledgr::ledgr_run_explain(bt, id))
set("ledgr_availability_require_view", built$require)
set("ledgr_availability_view_flags", built$flags)
close(bt)
ledgr::ledgr_snapshot_close(snapshot)
view <- cap$view; positions <- cap$positions; cells <- cap$cells; digest <- cap$digest
n <- length(view)
# The digests of the read, looked up instead of computed.
memo <- new.env()
known <- function(ids) {
  key <- paste0(length(ids), ":", ids[[1L]], ":", ids[[length(ids)]])
  memo[[key]]
}
steps <- list(
  "loop and result list only" = function() {
    out <- vector("list", n)
    for (i in seq_len(n)) { v <- view[[i]]; p <- positions[[i]]; out[[i]] <- list(axis = v$axis, member = NULL, held = NULL, sound = TRUE) }
  },
  "plus the names comparison" = function() {
    out <- vector("list", n); last <- new.env(parent = emptyenv())
    for (i in seq_len(n)) {
      v <- view[[i]]; p <- positions[[i]]
      axis <- as.character(v$axis)
      ids <- list(axis, names(v$member), names(v$held), names(p))
      if (!identical(ids, last$ids)) last$ids <- ids
      out[[i]] <- list(axis = axis, member = NULL, held = NULL, sound = TRUE)
    }
  },
  "the built flags function" = function() {
    out <- vector("list", n); last <- new.env(parent = emptyenv())
    for (i in seq_len(n)) out[[i]] <- built$flags(view[[i]], positions[[i]], last)
  },
  "built flags and built header check" = function() {
    out <- vector("list", n); last <- new.env(parent = emptyenv())
    for (i in seq_len(n)) {
      f <- built$flags(view[[i]], positions[[i]], last)
      built$require(f, cells[[i]], digest[[i]], last, "run", NULL)
      out[[i]] <- f
    }
  })
time <- function(f) {
  s <- vapply(seq_len(reps), function(i) { gc(FALSE); t0 <- cut43_clock(); f(); cut43_clock() - t0 }, 0)
  c(median_s = stats::median(s), min_s = min(s))
}
rows <- do.call(rbind, lapply(names(steps), function(name) data.frame(step = name, t(time(steps[[name]])), stringsAsFactors = FALSE)))
# The same whole check with the digests looked up, not computed: fill the
# memo from the read's member lists first.
prev <- NULL
for (v in view) { m <- v$axis[v$member]; if (!identical(m, prev)) { memo[[paste0(length(m), ":", m[[1L]], ":", m[[length(m)]])]] <- built$digest(m); prev <- m } }
ok <- TRUE
prev <- NULL
for (v in view) { m <- v$axis[v$member]; if (!identical(m, prev)) { ok <- ok && identical(known(m), built$digest(m)); prev <- m } }
if (ok) {
  set("ledgr_member_digest", known)
  rows <- rbind(rows, data.frame(step = "built flags and header check, digests looked up", t(time(steps[["built flags and built header check"]])),
    stringsAsFactors = FALSE))
  set("ledgr_member_digest", built$digest)
} else {
  cat("The digest lookup key is not unique in this read; that row is left out.\n")
}
rows$per_pulse_us <- rows$median_s / n * 1e6
rows$pulses <- n
print(rows, row.names = FALSE, digits = 3)
dir.create(opt("out"), recursive = TRUE, showWarnings = FALSE)
utils::write.csv(rows, file.path(opt("out"), "sizing_parts.csv"), row.names = FALSE)
