# Cut 67 extension of dev/audit/m1/research/retry136.R.
# From the repo root, use the baseline library for "create NEW_DIR" and
# the candidate library for "retry DIR". Each retry opens a separate copy.
source("dev/audit/m1/common.R")
args <- commandArgs(TRUE)
stopifnot(length(args) == 2L, args[1L] %in% c("create", "retry"),
          Sys.getenv("LEDGR_INTERNAL_DEBUG") == "1")
create <- args[1L] == "create"
if (create) stopifnot(dir.create(args[2L]))
cat("Mode", args[1L], "| R", as.character(getRversion()),
    "| ledgr", as.character(packageVersion("ledgr")), "| debug 1\n")

executions <- 0L
invisible(trace("ledgr_fold_envelope", tracer = quote(executions <<- executions + 1L),
                where = asNamespace("ledgr"), print = FALSE))

check <- function(seed) {
  label <- if (is.null(seed)) "unseeded" else "seeded"
  path <- file.path(args[2L], label)
  store <- paste0(path, ".duckdb")
  record <- paste0(path, ".rds")
  if (create) {
    s <- availability_snapshot(list(A = rep(c(100, 100, 110, 97, 103, 91, 104), 2)),
                               db_path = store)
  } else {
    copy <- tempfile(fileext = ".duckdb")
    stopifnot(!file.exists(paste0(store, ".wal")), file.copy(store, copy))
    s <- ledgr_snapshot_open(copy, verify = TRUE)
    before <- readRDS(record)
  }
  on.exit(ledgr_snapshot_close(s))
  ex <- ledgr_experiment(s, function(ctx, params) c(A = params$q),
    opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  if (create) {
    folds <- ledgr_folds_rolling("2020-01-01", "2020-01-14T23:59:59Z", "7 days", "7 days")
    study <- ledgr_walk_forward(ex, data.frame(q = 1:2), folds,
                                ledgr_rule_argmax("sharpe_ratio"), seed = seed)
    invisible(lapply(study$test_runs, close))
    sweep <- ledgr_sweep(ex, data.frame(q = 1:2), seed = seed)
    ledgr_sweep_save(sweep, s, "ordinary")
  } else {
    study <- ledgr_walk_forward_open(s, before$session)
  }
  choice <- ledgr_candidate(study, 1L)
  ordinary <- ledgr_candidate(ledgr_sweep_open(s, "ordinary"), 1L)
  con <- ledgr:::get_connection(s)
  schema <- DBI::dbGetQuery(con, "SELECT DISTINCT schema_version FROM runs")$schema_version
  stopifnot(identical(schema, 136L))
  snapshot <- function() {
    tables <- c("runs", "ledger_events", "run_promotion_context", "run_promotion_members",
                "parameter_owners", "parameter_nodes")
    setNames(lapply(tables, function(tab)
      DBI::dbGetQuery(con, paste("SELECT * FROM", tab, "ORDER BY ALL"))), tables)
  }
  if (!create) stopifnot(identical(snapshot(), before$native))
  promote <- function(candidate, id) {
    initial <- executions
    bt <- ledgr_promote(ex, candidate, id)
    on.exit(close(bt))
    context <- ledgr_promotion_context(bt)
    stopifnot(inherits(context, "ledgr_promotion_context"),
              identical(ledgr_run_promotion_context(ex, id), context),
              identical(ledgr_run_info(s, id)$promotion_context, context))
    delta <- executions - initial
    stopifnot(delta == as.integer(create))
    cat(label, id, "| fold executions", delta, "| all three readers identical\n")
    context
  }
  contexts <- list(choice = promote(choice, "choice"), sweep = promote(ordinary, "sweep"))
  result <- list(session = study$session_id, key = ledgr_candidate_reproduction_key(choice),
                 contexts = contexts, native = snapshot())
  members <- result$native$run_promotion_members
  stopifnot(sum(members$run_id == "choice") == 1L, sum(members$run_id == "sweep") == 2L)
  if (create) {
    saveRDS(result, record)
  } else {
    # The full decoded contexts include the first timestamps. Native equality
    # also covers the timestamp columns, all members and their bindings.
    stopifnot(identical(result, before))
    initial <- executions
    late <- choice
    late$row$last_executed_ts_utc <- late$selection_view$last_executed_ts_utc <-
      late$row$requested_end_utc + 365 * 86400
    refused <- tryCatch(ledgr_promote(ex, late, "choice"), error = identity)
    stopifnot(inherits(refused, "ledgr_invalid_sweep_candidate_input"))
    for (id in names(contexts)) {
      candidate <- if (id == "choice") choice else ordinary
      changed <- tryCatch(ledgr_promote(ex, candidate, id, note = "changed"), error = identity)
      stopifnot(inherits(changed, "ledgr_selection_conflict"))
    }
    stopifnot(identical(snapshot(), before$native), executions == initial)
    cat(label, "| full audits, first timestamps, native rows, bindings and key identical;",
        "late evidence and changed audits refused\n")
  }
  cat(label, "| schema", schema, "| walk-forward summary binding",
      members$summary_binding[members$run_id == "choice"], "\n")
}
check(8L)
check(NULL)
