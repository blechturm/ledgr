# Cut 69 (LDG-3456) identity record: for membership data that the tie rule
# admits, the fact rows, the snapshot root, the run configuration and the run
# results on one installed build. Run it on the build before the cut and on
# the build after it and compare the two files; every value must be equal.
#
# Usage: Rscript --vanilla dev/audit/ws3_ws9/tools/cut69_identity.R <ledgr library> <out dir>
#        Rscript --vanilla dev/audit/ws3_ws9/tools/cut69_identity.R --compare <before csv> <after csv>
#
# Writes identity_<build>.csv: fixture, item, value. Disposable stores,
# serial, seconds. The fixtures are the three admitted cases of the
# membership probe and one with four untied lists.

a <- commandArgs(trailingOnly = TRUE)
if (identical(a[[1L]], "--compare")) {
  read <- function(path) utils::read.csv(path, colClasses = "character", na.strings = character(), fileEncoding = "UTF-8")
  before <- read(a[[2L]])
  after <- read(a[[3L]])
  key <- function(x) paste(x$fixture, x$item, sep = " / ")
  cat("before:", unique(before$build), "rows", nrow(before), "\nafter: ", unique(after$build), "rows", nrow(after), "\n")
  same_keys <- identical(key(before), key(after))
  differs <- if (same_keys) which(before$value != after$value) else integer()
  if (!same_keys) cat("DIFFERENT ITEMS:", paste(setdiff(union(key(before), key(after)), intersect(key(before), key(after))), collapse = "; "), "\n")
  for (i in differs) cat("DIFFERS:", key(before)[[i]], "|", before$value[[i]], "|", after$value[[i]], "\n")
  ok <- same_keys && length(differs) == 0L
  cat(if (ok) "IDENTITY_EQUAL" else "IDENTITY_DIFFERS", "\n")
  quit(status = if (ok) 0L else 1L)
}

stopifnot(length(a) == 2L, dir.exists(a[[2L]]))
lib <- normalizePath(a[[1L]], winslash = "/")
suppressPackageStartupMessages(library(ledgr, lib.loc = lib))
build <- trimws(readLines(file.path(lib, "SOURCE_COMMIT.txt"), warn = FALSE)[[1L]])

ids <- c("AAA", "BBB", "CCC", "DDD")
pit <- ledgr_sim_pit_inputs(ids, from = "2024-01-02", to = "2024-01-19", seed = 7L, cases = character())
t0 <- as.POSIXct("2023-12-01", tz = "UTC")
sets <- function(members, set_id, source, known = t0, effective = t0) {
  data.frame(instrument_id = members, effective_from = effective, knowledge_time = known,
             source = source, set_id = set_id, stringsAsFactors = FALSE)
}
fixtures <- list(
  equivalent_sets = list(rows = rbind(sets(c("AAA", "BBB"), "set_a", "one"), sets(c("AAA", "BBB"), "Set_B", "two")), complete = TRUE),
  two_partials = list(rows = rbind(sets("AAA", "set_a", "one"), sets("BBB", "Set_B", "two")), complete = FALSE),
  later_known = list(rows = rbind(sets("AAA", "set_a", "one"), sets("BBB", "Set_B", "two", known = t0 + 14 * 86400)), complete = TRUE),
  four_untied = list(rows = rbind(sets(c("AAA", "BBB"), "w", "one"), sets(c("BBB", "CCC"), "x", "one", t0 + 86400, t0 + 86400),
    sets(c("CCC", "DDD"), "y", "one", t0 + 2 * 86400, t0 + 2 * 86400), sets("AAA", "z", "one", t0 + 3 * 86400, t0 + 3 * 86400)),
    complete = TRUE)
)
trade <- function(ctx, params) {
  target <- ctx$flat()
  target[ctx$buyable] <- 1
  target
}
out <- list()
note <- function(fixture, item, value) {
  out[[length(out) + 1L]] <<- data.frame(fixture = fixture, item = item, value = as.character(value), stringsAsFactors = FALSE)
}
# A digest of a table's content, independent of row names.
digest <- function(x) {
  x <- as.data.frame(x)
  rownames(x) <- NULL
  rlang::hash(lapply(x, function(column) if (inherits(column, "POSIXct")) as.numeric(column) else column))
}
for (name in names(fixtures)) {
  fixture <- fixtures[[name]]
  family <- ledgr_facts_membership_snapshots(fixture$rows, universe_id = "U", complete = fixture$complete)
  note(name, "set headers", digest(family$headers))
  note(name, "member rows", digest(family$rows))
  note(name, "fact IDs", paste(sort(family$rows$fact_id, method = "radix"), collapse = " "))
  facts <- ledgr_facts(ledgr_facts_sessions(pit$sessions, venue_id = "DEMO_VENUE", knowledge = "evidenced", timezone = "UTC"), family)
  snapshot <- ledgr_snapshot_from_df(pit$bars, instruments_df = pit$instruments, db_path = tempfile(fileext = ".duckdb"),
                                     snapshot_id = "identity", facts = facts)
  note(name, "snapshot root", ledgr_snapshot_info(snapshot)$snapshot_hash[[1L]])
  exp <- ledgr_experiment(snapshot, trade, opening = ledgr_opening(cash = 1e6), cost_model = ledgr_cost_zero(),
                          universe = ledgr_universe_members("U"))
  bt <- ledgr_run(exp)
  note(name, "run ID", bt$run_id)
  note(name, "config hash", ledgr:::config_hash(bt$config))
  ledger <- as.data.frame(ledgr_results(bt, "ledger"))
  note(name, "ledger", digest(ledger[setdiff(names(ledger), "run_id")]))
  equity <- as.data.frame(ledgr_results(bt, "equity"))
  note(name, "equity", digest(equity[setdiff(names(equity), "run_id")]))
  decisions <- as.data.frame(ledgr_results(bt, "diagnostics"))
  decisions <- decisions[decisions$stage == "decision", c("diagnostic_seq", "ts_utc", "instrument_id", "target", "price")]
  note(name, "decisions", digest(decisions))
  close(bt)
  ledgr_snapshot_close(snapshot)
}
result <- do.call(rbind, out)
result$build <- substr(build, 1L, 8L)
utils::write.csv(result, file.path(a[[2L]], sprintf("identity_%s.csv", substr(build, 1L, 8L))), row.names = FALSE, fileEncoding = "UTF-8")
cat("wrote", nrow(result), "rows for", substr(build, 1L, 8L), "\n")
