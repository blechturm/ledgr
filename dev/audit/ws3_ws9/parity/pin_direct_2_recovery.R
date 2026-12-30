# Usage: Rscript --vanilla pin_direct_2_recovery.R <pin|current> <library> <checkout> <records> <comparison-1-evidence> <fresh-out>
# Pin mode exports recorded endpoints, not newly generated pin values. Current
# mode reuses the recorded fixture and the existing publication fault. Only
# that publication binding is mocked; no fold/private observer is called.
a <- commandArgs(TRUE)
stopifnot(length(a) == 6L, a[[1L]] %in% c("pin", "current"), !dir.exists(a[[6L]]),
  startsWith(a[[6L]], "E:/ledgr-tmp/pin-port-all/prep20/2/"))
arm <- a[[1L]]; lib <- normalizePath(a[[2L]], winslash = "/")
root <- a[[3L]]; records <- a[[4L]]; out <- a[[6L]]
# Argument 5 is reserved for the keyed comparison-1 evidence directory.
stopifnot(dir.exists(a[[5L]]))
.libPaths(c(lib, .libPaths())); suppressPackageStartupMessages(library(ledgr))
stopifnot(identical(normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/"), paste0(lib, "/ledgr")))
if (arm == "current") {
  stopifnot(startsWith(readLines(file.path(lib, "SOURCE_COMMIT.txt"))[[1L]], "40343f75"))
} else stopifnot(startsWith(readLines(file.path(lib, "LEDGR_INSTALLED_FROM_COMMIT"))[[1L]], "7f65733f"))
dir.create(out, recursive = TRUE)
for (e in parse(file.path(root, "dev/bench/v0_2_3_output_freeze/lib.R")))
  if (is.call(e) && identical(e[[1L]], as.name("<-")) && is.symbol(e[[2L]]) &&
      as.character(e[[2L]]) %in% c("a0_fmt_atomic", "a0_str", "a0_flat", "a0_fmt_col",
        "a0_exclusions", "a0_path_tokens", "a0_detokenize", "a0_canon", "a0_run_keys")) eval(e)
keys <- c(a0_run_keys, list(fills = c("run_id", "event_seq", "action"),
  trades = c("run_id", "event_seq", "action"), metrics = c("run_id", "metric")))
fields <- list(runs = "status", run_completion = NULL,
  ledger_events = c("run_id", "event_seq", "ts_utc", "event_type", "instrument_id", "side", "qty", "price", "fee", "cash_delta", "position_delta", "source", "entitled_quantity", "gross_cash_per_parent_unit", "realized_model_pnl"),
  equity_curve = NULL, fills = NULL, trades = NULL, metrics = NULL)
endpoints <- schemas <- list()
export <- function(tabs, path) {
  for (t in names(fields)) {
    d <- tabs[[t]]
    if (!is.data.frame(d)) next
    if (is.null(attr(d, "a0_types"))) d <- a0_canon(d, t, keys[[t]])
    kk <- if (nrow(d)) do.call(paste, c(d[keys[[t]]], list(sep = ";"))) else character()
    stopifnot(!anyDuplicated(kk))
    cols <- if (is.null(fields[[t]])) names(d) else intersect(fields[[t]], names(d))
    for (c in cols) {
      typ <- attr(d, "a0_types")[[match(c, names(d))]]
      schemas[[length(schemas) + 1L]] <<- data.frame(arm, workload = "s5_recover_completion", path, table = t, field = c, type = typ, rows = nrow(d))
      if (nrow(d)) endpoints[[length(endpoints) + 1L]] <<- data.frame(arm, workload = "s5_recover_completion", path, table = t,
        key = kk, field = c, value = d[[c]], missing = is.na(d[[c]]), type = typ)
    }
  }
}
write <- function(d, name) {
  for (n in names(d)) if (is.character(d[[n]])) d[[n]] <- gsub("[A-Za-z]:[/\\\\]+[Uu]sers[/\\\\]+[^/\\\\ ;:\"']+", "<home>", d[[n]], perl = TRUE)
  write.csv(d, file.path(out, name), row.names = FALSE, na = "<missing>")
}
if (arm == "pin") {
  original <- readRDS(file.path(records, "gate/s5_recover_completion.rds"))
  dg <- list()
  for (p in names(original)) for (t in names(original[[p]])) {
    d <- original[[p]][[t]]
    # Original records only: no re-execution and no new pin value released.
    dg[[length(dg) + 1L]] <- data.frame(path = p, table = t, rows = NROW(d), sha256 = digest::digest(d, algo = "sha256"), source = "original recorded outcome")
  }
  write(do.call(rbind, dg), "recorded_digests.csv")
  for (p in c("attempt1", "run")) export(original[[p]], p)
  write(original$route$folds, "recorded_fold_observation.csv")
} else {
  ns <- as.environment("package:ledgr")
  load <- function(file, names) {
    recorded <- parse(file.path(dirname(normalizePath(root)), "pin-src-7f65733f", file))
    for (e in parse(file.path(root, file)))
      if (is.call(e) && identical(e[[1L]], as.name("<-")) && is.symbol(e[[2L]]) && as.character(e[[2L]]) %in% names) {
        stopifnot(any(vapply(recorded, identical, logical(1), e)))
        eval(e, globalenv())
      }
  }
  load("dev/lean_core/parity/loop_workloads_slice3.R", "s3_dates")
  load("dev/lean_core/parity/loop_workloads_slice4.R", c("s4_at", "s4_iso", "s4_bars", "s4_sessions", "s4_closes"))
  load("dev/lean_core/parity/loop_workloads_slice5.R", "s5_strategy")
  strategy <- s5_strategy()
  # Existing caller-scoped restart technique, without option-to-param repair.
  # Neither attempt changes strategy, params, seed or run ID.
  replace <- function(x) {
    if (!is.call(x)) return(x)
    if (identical(x[[1L]], as.name("getOption"))) return(substitute(!is.null(findRestart(KEY)), list(KEY = x[[2L]])))
    for (j in seq_along(x)) if (!identical(x[[j]], quote(expr = ))) x[j] <- list(replace(x[[j]]))
    x
  }
  body(strategy) <- replace(body(strategy))
  body(strategy) <- as.call(c(list(as.name("{"), quote(base::signalCondition(base::simpleCondition("direct_strategy_call")))), as.list(body(strategy))[-1L]))
  closes <- s4_closes(); closes$A[5:10] <- NA
  db <- file.path(out, "s5_recover_completion.duckdb")
  snapshot <- ledgr_snapshot_from_df(s4_bars(closes), instruments_df = data.frame(instrument_id = names(closes)),
    facts = ledgr_facts(s4_sessions(10L)), price_basis = "split_adjusted", db_path = db, snapshot_id = "s5_recover_completion")
  experiment <- ledgr_experiment(snapshot, strategy,
    opening = ledgr_opening(cash = 5000, positions = c(A = 3), cost_basis = c(A = 28)),
    cost_model = ledgr_cost_zero(), valuation_policy = ledgr_valuation_stale(1L, exhausted = "refuse"))
  calls <- 0L; attempts <- list(); before <- NULL
  observe <- function(expr) withCallingHandlers(expr, condition = function(c) {
    if (identical(conditionMessage(c), "direct_strategy_call")) calls <<- calls + 1L
  })
  read_stored <- function() {
    con <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE), dbdir = db, read_only = TRUE)
    on.exit(DBI::dbDisconnect(con, shutdown = TRUE))
    setNames(lapply(c("runs", "run_completion", "ledger_events", "equity_curve"), function(t) DBI::dbReadTable(con, t)),
      c("runs", "run_completion", "ledger_events", "equity_curve"))
  }
  fault_seen <- FALSE
  err <- testthat::with_mocked_bindings(
    tryCatch(observe(ledgr_run(experiment, params = list(), run_id = "s5-recover", seed = 8L)), error = identity),
    ledgr_run_finalize = function(...) { fault_seen <<- TRUE; stop("s5: injected finalization failure") }, .package = "ledgr")
  stopifnot(fault_seen, inherits(err, "error"))
  first_calls <- calls; first <- read_stored(); export(first, "attempt1")
  stopifnot(nrow(first$run_completion) == 1L, nrow(first$equity_curve) == 0L)
  bt <- withRestarts(observe(ledgr_run(experiment, params = list(), run_id = "s5-recover", seed = 8L)), ledgr.s5_replay_forbidden = identity)
  second <- read_stored()
  second$fills <- as.data.frame(ledgr_results(bt, "fills"))
  second$trades <- as.data.frame(ledgr_results(bt, "trades"))
  m <- unclass(ledgr_compute_metrics(bt))
  second$metrics <- data.frame(run_id = "s5-recover", metric = names(m),
    value = vapply(m, function(x) as.numeric(x)[[1L]], numeric(1)), error = NA_character_)
  export(second, "run")
  no_refold <- data.frame(workload = "s5_recover_completion", run_id = "s5-recover", seed = 8L,
    first_strategy_calls = first_calls, total_strategy_calls = calls, second_strategy_calls = calls - first_calls,
    replay_trap_active = TRUE, completion_unchanged = identical(first$run_completion, second$run_completion),
    ledger_unchanged = identical(first$ledger_events, second$ledger_events),
    first_status = first$runs$status, second_status = second$runs$status,
    first_equity_rows = nrow(first$equity_curve), second_equity_rows = nrow(second$equity_curve))
  write(no_refold, "no_refold.csv")
  close(bt); ledgr_snapshot_close(snapshot)
  stopifnot(first_calls > 0L, calls == first_calls, no_refold$completion_unchanged, no_refold$ledger_unchanged)
}
write(do.call(rbind, endpoints), "endpoints.csv")
write(do.call(rbind, schemas), "schema.csv")
cat(arm, "recorded recovery endpoints exported\n")
