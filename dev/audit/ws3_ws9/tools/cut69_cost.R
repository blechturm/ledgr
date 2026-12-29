# Cut 69 (LDG-3456) cost record: time to construct a wide membership family
# and to write and seal a snapshot that holds it, on one installed build.
#
# Usage: Rscript --vanilla dev/audit/ws3_ws9/tools/cut69_cost.R <ledgr library> <sets> <members> <out csv>
#
# <ledgr library> is an installed build with SOURCE_COMMIT.txt beside the
# package folder. The input has <sets> complete lists of <members> members
# each, every list at its own instant, so no two lists tie. One fresh serial
# process per call; one row is appended to <out csv>. The registered size is
# 2,500 sets of 3,000 members (7.5 million member rows); run a small size
# first to see the time and memory it will need.
#
# Recorded, not gated. Compare builds with each other, never with a clock
# from another machine state.

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 4L)
lib <- normalizePath(a[[1L]], winslash = "/")
n_sets <- as.integer(a[[2L]])
n_members <- as.integer(a[[3L]])
out <- a[[4L]]
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
build <- trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]])
elapsed <- function(expr) unname(system.time(expr)[["elapsed"]])
peak_mib <- function() {
  if (!requireNamespace("ps", quietly = TRUE)) return(NA_real_)
  info <- ps::ps_memory_info()
  peak <- info[intersect(c("peak_wset", "hwm"), names(info))]
  if (length(peak)) as.numeric(peak[[1L]]) / 2^20 else NA_real_
}

# Members come from a pool 50 names wider than a list; each list drops a
# rotating block of 50, so consecutive lists differ.
pool <- sprintf("I%05d", seq_len(n_members + 50L))
pit <- ledgr_sim_pit_inputs(pool, from = "2024-01-02", to = "2024-01-04", seed = 7L, cases = character())
at <- as.POSIXct("2010-01-01", tz = "UTC") + 86400 * seq_len(n_sets)
input <- data.frame(effective_from = at, knowledge_time = at, source = "vendor",
                    set_id = sprintf("s%05d", seq_len(n_sets)), stringsAsFactors = FALSE)
input$members <- I(lapply(seq_len(n_sets), function(i) pool[-(((i - 1L) %% n_members) + seq_len(50L))]))

construct_s <- elapsed(family <- ledgr_facts_membership_snapshots(input, universe_id = "U", complete = TRUE))
bundle_s <- elapsed(facts <- ledgr_facts(
  ledgr_facts_sessions(pit$sessions, venue_id = "DEMO_VENUE", knowledge = "evidenced", timezone = "UTC"), family))
path <- tempfile(fileext = ".duckdb")
seal_s <- elapsed(snapshot <- ledgr_snapshot_from_df(pit$bars, instruments_df = pit$instruments, db_path = path,
                                                    snapshot_id = "wide", facts = facts))
info <- ledgr_snapshot_info(snapshot)
ledgr_snapshot_close(snapshot)

row <- data.frame(
  build = substr(build, 1L, 8L), ledgr = as.character(utils::packageVersion("ledgr")),
  duckdb = as.character(utils::packageVersion("duckdb")),
  sets = n_sets, members = n_members, member_rows = nrow(family$rows),
  construct_s = round(construct_s, 2), bundle_s = round(bundle_s, 2), write_and_seal_s = round(seal_s, 2),
  peak_mib = round(peak_mib()), store_mib = round(file.size(path) / 2^20),
  status = info$status[[1L]], snapshot_hash = substr(info$snapshot_hash[[1L]], 1L, 12L),
  stringsAsFactors = FALSE
)
unlink(path)
utils::write.table(row, out, sep = ",", row.names = FALSE, col.names = !file.exists(out), append = file.exists(out),
                   qmethod = "double")
print(row)
