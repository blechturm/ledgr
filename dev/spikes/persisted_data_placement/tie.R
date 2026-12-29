# C3 probe, part 4: one tie, several orderers.
#
# Two complete membership sets for one universe share their effective time
# and their knowledge time. They differ in source and in members: "set_a"
# lists AAA only, "Set_B" lists BBB, CCC and DDD. Whichever set sorts last
# replaces the other. Byte order puts "Set_B" first and "set_a" last; an
# English collation puts "set_a" first and "Set_B" last.
#
# The probe asks the package, through its public API, which members it
# reports, which instruments a committed run trades and how many trades a
# one-candidate sweep makes, once under LC_COLLATE = C and once under the
# session's own collation. The control repeats it with the set identifiers
# ledgr generates when none are supplied.
#
# Usage: Rscript dev/spikes/persisted_data_placement/tie.R <ledgr library> <out dir>
# Writes tie_<build>.csv. Disposable stores in tempdir(); a few seconds.

a <- commandArgs(trailingOnly = TRUE)
lib <- normalizePath(a[[1L]], winslash = "/"); out_dir <- a[[2L]]
stopifnot(dir.exists(out_dir))
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
session_collation <- Sys.getlocale("LC_COLLATE")

ids <- c("AAA", "BBB", "CCC", "DDD")
pit <- ledgr_sim_pit_inputs(ids, from = "2024-01-02", to = "2024-01-19", seed = 7L, cases = character())
days <- sort(unique(pit$bars$ts_utc))
clock <- as.POSIXct("2023-12-01", tz = "UTC")
supplied <- data.frame(
  instrument_id = ids, effective_from = clock, knowledge_time = clock,
  source = c("vendor one", "vendor two", "vendor two", "vendor two"),
  set_id = c("set_a", "Set_B", "Set_B", "Set_B"), stringsAsFactors = FALSE)
fixtures <- list("supplied ids set_a and Set_B" = supplied, "generated ids" = supplied[setdiff(names(supplied), "set_id")])
strategy <- function(ctx, params) {
  targets <- ctx$flat()
  targets[ctx$buyable] <- 1
  targets
}

observe <- function(fixture, collation) {
  Sys.setlocale("LC_COLLATE", collation)
  on.exit(Sys.setlocale("LC_COLLATE", session_collation), add = TRUE)
  rows <- list()
  record <- function(what, expr) {
    value <- tryCatch(paste(expr, collapse = " "), error = function(e) paste("REFUSED:", class(e)[[1L]]))
    rows[[length(rows) + 1L]] <<- data.frame(fixture = fixture, collation = collation, observation = what, value = value,
      stringsAsFactors = FALSE)
    !startsWith(value, "REFUSED")
  }
  facts <- NULL; snapshot <- NULL; experiment <- NULL
  ok <- record("facts constructor admits both sets", {
    facts <- ledgr_facts(
      ledgr_facts_sessions(pit$sessions, venue_id = "DEMO_VENUE", knowledge = "evidenced", timezone = "UTC"),
      ledgr_facts_membership_snapshots(fixtures[[fixture]], universe_id = "U", complete = TRUE))
    "yes"
  })
  if (!ok) return(do.call(rbind, rows))
  record("ledgr_facts_resolve() members at the first bar", {
    resolved <- ledgr_facts_resolve(facts, "membership", "U", at = days[[1L]])$rows
    sort(as.character(resolved$instrument_id[resolved$member %in% TRUE]), method = "radix")
  })
  ok <- record("snapshot seals; first 16 characters of its hash", {
    snapshot <- ledgr_snapshot_from_df(pit$bars, instruments_df = pit$instruments, db_path = tempfile(fileext = ".duckdb"),
      snapshot_id = "tie", facts = facts)
    substr(ledgr_snapshot_info(snapshot)$snapshot_hash, 1L, 16L)
  })
  if (!ok) return(do.call(rbind, rows))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  record("experiment construction", {
    experiment <- ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 1e6), cost_model = ledgr_cost_zero(),
      universe = ledgr_universe_members("U"))
    "yes"
  })
  record("instruments a committed run trades", {
    bt <- ledgr_run(experiment, run_id = "tie")
    fills <- as.data.frame(ledgr_results(bt, "fills"))
    close(bt)
    sort(unique(fills$instrument_id), method = "radix")
  })
  record("one-candidate sweep: status and final equity", {
    sweep <- as.data.frame(ledgr_sweep(experiment, ledgr_strategy_grid(unused = 1L), seed = 1L))
    paste(sweep$status, format(sweep$final_equity, digits = 12))
  })
  do.call(rbind, rows)
}

result <- do.call(rbind, lapply(names(fixtures), function(fixture) {
  rbind(observe(fixture, "C"), observe(fixture, session_collation))
}))
result$ledgr <- as.character(utils::packageVersion("ledgr"))
result$source_commit <- trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]])
utils::write.csv(result, file.path(out_dir, sprintf("tie_%s.csv", substr(result$source_commit[[1L]], 1L, 8L))),
  row.names = FALSE, fileEncoding = "UTF-8")
options(width = 200)
print(result[c("fixture", "collation", "observation", "value")], row.names = FALSE, right = FALSE)
