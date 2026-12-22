# WS86. One altered direct-version observation at the loaded-version boundary.
# Run in a disposable installed R session. No installed files are modified.
library(ledgr)
source("tests/testthat/helper-data.R")
s <- availability_snapshot(list(AAA = c(10, NA, NA), CLOCK = rep(1, 3)))
ex <- ledgr_experiment(s, function(ctx, params) {
  dplyr::lag(1:2)
  ctx$hold()
}, opening = ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero())
good <- ledgr_experiment(s, function(ctx, params) { dplyr::lag(1:2); ctx$flat() },
  opening = ledgr_opening(100), cost_model = ledgr_cost_zero())
close(ledgr_run(ex, run_id = "partial"))
for (id in c("terminal", "interrupted")) close(ledgr_run(good, run_id = id))
sw <- ledgr_sweep(good, data.frame(row.names = 1))
selected <- ledgr_candidate(sw, 1L)
con <- ledgr:::get_connection(s)
DBI::dbExecute(con, "UPDATE runs SET status = 'FAILED' WHERE run_id = 'interrupted'")
DBI::dbExecute(con, "DELETE FROM run_completion WHERE run_id = 'interrupted'")
status <- function() DBI::dbGetQuery(con, "SELECT run_id, status FROM runs ORDER BY run_id")
before <- status()
stopifnot(identical(before$status, c("FAILED", "INCOMPLETE", "DONE")))
tables <- function() lapply(c("runs","run_provenance","ledger_events","run_completion","equity_curve",
                              "run_promotion_context","walk_forward_sessions"), function(tab)
  DBI::dbGetQuery(con, paste("SELECT * FROM", tab, "ORDER BY ALL")))
original <- tables()
ns <- asNamespace("ledgr")
requirements <- get("ledgr_strategy_requirements", ns)
changed <- function(packages, recorded = NULL) {
  if ("dplyr" %in% packages && !is.null(recorded)) recorded$dplyr <- "0.0.0"
  requirements(packages, recorded)
}
unlockBinding("ledgr_strategy_requirements", ns)
assign("ledgr_strategy_requirements", changed, ns)
lockBinding("ledgr_strategy_requirements", ns)
refuse <- function(expr) {
  err <- tryCatch({force(expr); NULL}, error = identity)
  stopifnot(inherits(err, "ledgr_strategy_version_mismatch"),
            grepl("dplyr 0.0.0", conditionMessage(err), fixed = TRUE),
            grepl(as.character(getNamespaceVersion("dplyr")), conditionMessage(err), fixed = TRUE),
            identical(original, tables()))
}
for (id in c("fresh","terminal","interrupted")) refuse(ledgr_run(good, run_id = id))
refuse(ledgr_run(ex, run_id = "partial"))
refuse(ledgr_sweep(good, data.frame(row.names = 1)))
refuse(ledgr_promote(good, selected, run_id = "refused"))
refuse(ledgr_walk_forward(good, data.frame(row.names = 1), list(), ledgr_rule_argmax("annualized_return")))
stopifnot(ledgr_run_strategy(s, "terminal")$hash_verified)
refuse(ledgr_run_strategy(s, "terminal", trust = TRUE))
ledgr_snapshot_close(s)
cat("EIGHT VERSION REFUSALS PASS\n")
