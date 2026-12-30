# What the R view checks of the candidate cost in a later history read: one
# process on the candidate build, the stored run of localize.R, later reads
# of both history requests as built and with parts of the check switched off
# in the loaded namespace. A diagnostic; the switched-off builds prove
# nothing and exist only in this process.
#
#   Rscript localize_switch.R --lib= --inputs= --protocol= --store= --requests= --out=<csv> [--reads=5]
a <- commandArgs(TRUE)
opt <- function(name) sub(paste0("^--", name, "="), "", grep(paste0("^--", name, "="), a, value = TRUE))
Sys.setenv(CUT43_INPUTS = normalizePath(opt("inputs"), winslash = "/", mustWork = TRUE))
suppressPackageStartupMessages(library(ledgr, lib.loc = opt("lib")))
options(ledgr.debug = FALSE)
source(file.path(opt("protocol"), "workloads.R"))
input <- cut43_input("sharadar")
n <- if (length(opt("reads"))) as.integer(opt("reads")) else 5L
requests <- utils::read.csv(opt("requests"), stringsAsFactors = FALSE, colClasses = "character")
requests <- requests[requests$read == "history", , drop = FALSE]
ids <- c(one = requests$instrument_id[[1L]], other = requests$instrument_id[requests$step == "other"][[1L]])
snapshot <- cut43_open(opt("store"), input)
bt <- ledgr::ledgr_run_open(snapshot, "cut43")
ns <- asNamespace("ledgr")
built <- list(require = get("ledgr_availability_require_view", envir = ns), flags = get("ledgr_availability_view_flags", envir = ns))
set <- function(name, value) {
  unlockBinding(name, ns)
  assign(name, value, envir = ns)
  lockBinding(name, ns)
}
# The flags by the same once-per-run indexes, without the position reading
# and the soundness comparison.
plain_flags <- function(view, positions, last) {
  axis <- as.character(view$axis)
  ids <- list(axis, names(view$member), names(view$held))
  if (!identical(ids, last$plain_ids)) {
    last$plain_ids <- ids
    last$member_at <- match(axis, ids[[2L]])
    last$held_at <- match(axis, ids[[3L]])
  }
  list(axis = axis, member = unname(view$member)[last$member_at], held = unname(view$held)[last$held_at], sound = TRUE)
}
arrangements <- list(
  "as built" = function() { set("ledgr_availability_require_view", built$require); set("ledgr_availability_view_flags", built$flags) },
  "header comparison off" = function() { set("ledgr_availability_require_view", function(...) invisible(TRUE)); set("ledgr_availability_view_flags", built$flags) },
  "header comparison and flag soundness off" = function() { set("ledgr_availability_require_view", function(...) invisible(TRUE)); set("ledgr_availability_view_flags", plain_flags) },
  "as built, again" = function() { set("ledgr_availability_require_view", built$require); set("ledgr_availability_view_flags", built$flags) })
for (id in ids) invisible(ledgr::ledgr_run_explain(bt, id))      # first reads are not later reads
rows <- do.call(rbind, lapply(names(arrangements), function(name) {
  arrangements[[name]]()
  do.call(rbind, lapply(names(ids), function(which) {
    s <- vapply(seq_len(n), function(i) {
      t0 <- cut43_clock()
      got <- ledgr::ledgr_run_explain(bt, ids[[which]])
      cut43_clock() - t0
    }, 0)
    data.frame(arrangement = name, request = which, median_s = stats::median(s), min_s = min(s), max_s = max(s), reads = n,
      stringsAsFactors = FALSE)
  }))
}))
arrangements[["as built"]]()
close(bt)
ledgr::ledgr_snapshot_close(snapshot)
print(rows, row.names = FALSE, digits = 4)
utils::write.csv(rows, opt("out"), row.names = FALSE)
