# Cut 43, LDG-3343: the explanation's position timeline on one build, for a
# plain opening and for the carried opening of the family carried_lot, whose
# configured position is 164 ulps from its lot. Prints, per run, the position
# at the first pulse as the ledger replay gives it and as the explanation's
# read gives it, and whether that read replayed the ledger. On the candidate
# the two are equal on both runs and only the carried run replays. On a build
# without the eligibility test (ldg3343_gut.R) the carried run does not replay
# and its position is the configured one.
#
#   Rscript ldg3343_witness.R --lib=<library holding ledgr>

here <- normalizePath(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])), winslash = "/")
source(file.path(here, "lib.R"))
suppressPackageStartupMessages(library(ledgr, lib.loc = c43_arg("lib")))
options(ledgr.debug = FALSE)
ns <- asNamespace("ledgr")
env <- new.env()
sys.source(file.path(here, "..", "..", "..", "tests", "testthat", "helper-data.R"), envir = env)

replays <- 0L
local({
  replay <- get("ledgr_replay_accounting_events", envir = ns)
  unlockBinding("ledgr_replay_accounting_events", ns)
  assign("ledgr_replay_accounting_events", function(...) {
    replays <<- replays + 1L
    replay(...)
  }, envir = ns)
  lockBinding("ledgr_replay_accounting_events", ns)
})
show <- function(label, opening, configured) {
  snapshot <- env$availability_snapshot(list(AAA = rep(10, 6), BBB = rep(20, 6)))
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    target <- ctx$hold()
    if (ctx$ts_utc >= "2020-01-03") target[["AAA"]] <- 0.3
    target
  }, opening = opening, cost_model = ledgr::ledgr_cost_zero())
  bt <- ledgr::ledgr_run(exp, run_id = "run")
  times <- ledgr::ledgr_results(bt, "equity")$ts_utc
  close(bt)
  ledgr::ledgr_snapshot_close(snapshot)
  con <- DBI::dbConnect(duckdb::duckdb(), snapshot$db_path, read_only = TRUE)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  first <- function(anchors) ns$ledgr_availability_positions_timeline(con, "run", times, anchors = anchors)$position["AAA", 1L]
  replayed <- first(FALSE)
  before <- replays
  read <- first(TRUE)
  cat(sprintf("%-16s configured %s, replay %s, explanation's read %s (%s the replay); the read %s\n", label,
    c43_bits(configured), c43_bits(replayed), c43_bits(read), if (identical(c43_bits(read), c43_bits(replayed))) "equals" else "DIFFERS FROM",
    if (replays > before) "replayed the ledger" else "used the anchors"))
}
show("plain opening", ledgr::ledgr_opening(cash = 1e6, positions = c(AAA = 0.1), cost_basis = c(AAA = 10)), 0.1)
handed <- (1000 + 0.1) - 1000
carried <- ledgr::ledgr_opening(cash = 1e6, positions = c(AAA = handed), cost_basis = c(AAA = 10))
carried$carried <- list(lots = list(instrument_id = "AAA", qty = 0.1, price = 10))
show("carried opening", carried, handed)
