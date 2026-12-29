# WS86. One grid row removes selection ambiguity. Compare public draws
# across code, simulated direct versions and three independent settings.
library(ledgr)
px <- as.numeric(10:18)
bars <- data.frame(instrument_id = "AAA", ts_utc = ledgr_utc("2020-01-01 16:00:00") + 86400 * 0:8,
                   open = px, high = px, low = px, close = px, volume = 10000)
s <- ledgr_snapshot_from_df(bars, snapshot_id = "fixture", db_path = tempfile(fileext = ".duckdb"))
folds <- ledgr_folds_rolling("2020-01-01", "2020-01-09", train_window = "3 days", test_window = "3 days")
grid <- ledgr_strategy_grid(qty = 1L)
run <- function(ex) ledgr_walk_forward(ex, grid, folds, ledgr_rule_argmax("annualized_return"), seed = 31L)
check <- function(fn) {
  ex <- ledgr_experiment(s, fn, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  wf <- run(ex)
  lapply(wf$test_runs, function(run) if (inherits(run, "ledgr_backtest")) close(run))
  x <- ledgr_candidate(wf, 1L)
  y <- ledgr_candidate(ledgr_walk_forward_open(s, wf$session_id), 1L)
  stopifnot(identical(x$execution_seed, y$execution_seed), !is.na(x$execution_seed),
            identical(x$provenance$strategy_hash, ex$strategy_admission$identity$digest),
            identical(x$provenance$strategy_identity, y$provenance$strategy_identity))
  list(exp = ex, wf = wf, run = x$provenance$walk_forward$test_run_id,
       draw = x$execution_seed, key = x$provenance$strategy_hash)
}
inner <- function(ctx) "LONG"
pkg <- function(ctx, params) c(AAA = dplyr::lag(c(1, 2))[2])
cases <- lapply(list(function(ctx, params) c(AAA = 1), function(ctx, params) c(AAA = params$qty),
                     ledgr_signal_strategy(inner), ledgr_signal_strategy(inner, long_qty = 2),
                     ledgr_signal_strategy(inner, flat_qty = 0.125),
                     ledgr_signal_strategy(inner, short_qty = -2), pkg), check)
ns <- asNamespace("ledgr")
install <- function(name, fn) {
  unlockBinding(name, ns)
  assign(name, fn, ns)
  lockBinding(name, ns)
}
original <- ns$ledgr_strategy_requirements
install("ledgr_strategy_requirements", function(packages, recorded = NULL) {
  versions <- original(packages)
  if ("dplyr" %in% packages) versions$dplyr <- "0.0.0"
  if (!is.null(recorded)) stopifnot(identical(recorded, versions))
  versions
})
cases[[8]] <- check(pkg)
install("ledgr_strategy_requirements", original)
stopifnot(length(unique(vapply(cases, function(x) x$wf$session_id, ""))) == 8,
          length(unique(vapply(cases, function(x) x$key, ""))) == 8,
          length(unique(vapply(cases, function(x) x$draw, 0))) == 1)
print(vapply(cases, function(x) x$draw, 0))
con <- ledgr:::get_connection(s)
wf <- cases[[1]]$wf
refuse <- function(expr) {
  e <- tryCatch(force(expr), error = identity)
  if (!inherits(e, "ledgr_walk_forward_invalid_session")) {print(e); stop("expected session refusal")}
}
link <- function(id) DBI::dbExecute(con,
  "UPDATE walk_forward_folds SET test_run_id = ? WHERE session_id = ? AND fold_seq = 1",
  params = list(id, wf$session_id))
stopifnot(link(cases[[2]]$run) == 1)
refuse(ledgr_walk_forward_open(s, wf$session_id))
refuse(ledgr_candidate(wf, 1L))
stopifnot(link(cases[[1]]$run) == 1)
n <- 0L
invisible(trace("ledgr_walk_forward_eval_fold", quote(n <<- n + 1L), where = ns, print = FALSE))
for (bt in run(cases[[1]]$exp)$test_runs) if (inherits(bt, "ledgr_backtest")) close(bt)
stopifnot(n > 0L)
n <- 0L
meta <- DBI::dbGetQuery(con, "SELECT meta_json FROM walk_forward_sessions WHERE session_id = ?",
                        params = list(wf$session_id))$meta_json
for (replacement in c("missing", "ledgr_walk_forward_seed_v1")) {
  text <- if (replacement == "missing") sub("candidate_seed_contract", "absent", meta, fixed = TRUE) else
    sub("ledgr_walk_forward_seed_v2", replacement, meta, fixed = TRUE)
  stopifnot(!identical(text, meta), DBI::dbExecute(con,
    "UPDATE walk_forward_sessions SET meta_json = ? WHERE session_id = ?",
    params = list(text, wf$session_id)) == 1)
  refuse(run(cases[[1]]$exp))
  stopifnot(n == 0L)
}
ledgr_snapshot_close(s)
cat("DRAW AND PRIOR SESSION CHECKS PASS\n")
