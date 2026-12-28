# From the package root, run with Rscript --vanilla, first with the baseline
# library and "create NEW_DIR", then the candidate library and "retry DIR".
# Only synthetic snapshots created here are used. Retry always uses a copy.
source("dev/audit/m1/common.R")
args <- commandArgs(TRUE)
stopifnot(length(args) == 2L, args[1] %in% c("create", "retry"))
create <- args[1] == "create"
if (create) stopifnot(dir.create(args[2]))
cat(find.package("ledgr"), Sys.getenv("LEDGR_INTERNAL_DEBUG"), "\n")

executions <- 0L
trace("ledgr_fold_envelope", tracer = quote(executions <<- executions + 1L),
      where = asNamespace("ledgr"), print = FALSE)

check <- function(seed) {
  path <- file.path(args[2], if (is.null(seed)) "unseeded" else "seeded")
  store <- paste0(path, ".duckdb")
  record <- paste0(path, ".rds")
  if (create) {
    s <- availability_snapshot(list(A = rep(c(100,100,110,97,103,91,104), 2)), db_path = store)
  } else {
    copy <- tempfile(fileext = ".duckdb")
    stopifnot(file.copy(store, copy))
    s <- ledgr_snapshot_open(copy, verify = TRUE)
    before <- readRDS(record)
  }
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s, function(ctx, params) c(A = params$q),
    opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  if (create) {
    folds <- ledgr_folds_rolling("2020-01-01","2020-01-14T23:59:59Z","7 days","7 days")
    study <- ledgr_walk_forward(ex, data.frame(q = 1:2), folds,
                                ledgr_rule_argmax("sharpe_ratio"), seed = seed)
    invisible(lapply(study$test_runs, close))
  } else {
    study <- ledgr_walk_forward_open(s, before$session)
  }
  choice <- ledgr_candidate(study, 1L)
  con <- ledgr:::get_connection(s)
  snapshot <- function() {
    tables <- c("runs", "ledger_events", "run_promotion_context", "run_promotion_members",
                "parameter_owners", "parameter_nodes")
    setNames(lapply(tables, function(tab)
      DBI::dbGetQuery(con, paste("SELECT * FROM", tab, "ORDER BY ALL"))), tables)
  }
  if (!create) stopifnot(identical(snapshot(), before$native))
  initial <- executions
  bt <- ledgr_promote(ex, choice, "choice")
  result <- list(session = study$session_id, key = ledgr_candidate_reproduction_key(choice),
                 context = ledgr_promotion_context(bt), native = snapshot())
  close(bt)
  delta <- executions - initial
  stopifnot(delta == as.integer(create), nrow(result$native$run_promotion_members) == 1L,
            identical(ledgr_run_promotion_context(ex, "choice"), result$context))
  if (create) {
    saveRDS(result, record)
  } else {
    stopifnot(identical(result, before))
    late <- choice
    late$row$last_executed_ts_utc <- late$selection_view$last_executed_ts_utc <-
      late$row$requested_end_utc + 365 * 86400
    refused <- tryCatch(ledgr_promote(ex, late, "choice"), error = identity)
    stopifnot(inherits(refused, "ledgr_invalid_sweep_candidate_input"))
    bad <- tryCatch(ledgr_promote(ex, choice, "choice", note = "changed"), error = identity)
    stopifnot(inherits(bad, "ledgr_selection_conflict"), identical(snapshot(), before$native),
              executions == initial)
  }
  cat(basename(path), "fold executions", delta, "summary binding",
      result$native$run_promotion_members$summary_binding, "\n")
}
check(8L)
check(NULL)
