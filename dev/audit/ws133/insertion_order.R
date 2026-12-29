# Same-process witness: worker stage/take consumers use the parent's hydrated
# substrate, not an independent persistent-store SQL reader. No child R.
# T8's explicit no-worker-store-read exception applies; see worker_path.md
# for the public sweep and walk-forward call paths at this checkout.
setwd(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]))), "..", "..", ".."))
source("dev/audit/ws133/runtime.R")
started <- proc.time()[["elapsed"]]
setTimeLimit(elapsed = 165, transient = FALSE)
evidence <- list()
note <- function(stage, n, seconds, value) {
  evidence[[length(evidence) + 1L]] <<- data.frame(duckdb = as.character(utils::packageVersion("duckdb")),
    stage, filler_rows = n, elapsed_s = seconds, observed = value)
  cat(stage, n, seconds, value, "\n")
  utils::write.csv(do.call(rbind, evidence), sprintf("dev/audit/ws133/insertion_order_%s.csv",
    as.character(utils::packageVersion("duckdb"))), row.names = FALSE)
}
run <- function() {
  path <- scratch()
  peer <- ledgr::ledgr_db_init(path)
  on.exit(DBI::dbDisconnect(peer, shutdown = TRUE), add = TRUE)
  DBI::dbExecute(peer, "SET GLOBAL memory_limit = '768MB'")
  DBI::dbExecute(peer, "SET GLOBAL threads = 2")
  DBI::dbExecute(peer, "SET GLOBAL preserve_insertion_order = false")
  ledgr::ledgr_snapshot_create(peer, "large")
  DBI::dbAppendTable(peer, "snapshot_instruments", data.frame(snapshot_id = "large",
    instrument_id = c("A", "F"), symbol = c("A", "F"), currency = "USD",
    asset_class = "equity", multiplier = 1, tick_size = 0.01, source_text = NA_character_))
  previous <- 250000L
  a <- cbind(snapshot_id = "large", bars3())
  DBI::dbAppendTable(peer, "snapshot_bars", a[1L, ])
  for (part in 1:2) {
    DBI::dbExecute(peer, sprintf(paste("INSERT INTO snapshot_bars",
      "SELECT 'large', 'F', TIMESTAMP '2020-01-01' + i * INTERVAL '1 second',",
      "20.0,20.0,20.0,20.0,1000.0 FROM range(%d,%d) t(i)"),
      (part - 1L) * previous / 2L, part * previous / 2L))
    DBI::dbAppendTable(peer, "snapshot_bars", a[part + 1L, ])
  }
  # A's bars now span row groups. Track their insertion order by rowid in
  # the consumer-shaped sensitivity SELECT, which deliberately has no sort.
  scan <- function() DBI::dbGetQuery(peer, paste("SELECT rowid AS insertion_ordinal FROM snapshot_bars",
    "WHERE snapshot_id = 'large' AND instrument_id IN ('A')"))$insertion_ordinal
  t <- proc.time()[["elapsed"]]
  storage <- DBI::dbGetQuery(peer, "PRAGMA storage_info('snapshot_bars')")
  groups <- length(unique(storage$row_group_id))
  out_of_order <- 0L
  for (j in 1:50) {
    ord <- scan()
    stopifnot(length(ord) == 3L)
    out_of_order <- out_of_order + as.integer(is.unsorted(ord, strictly = TRUE))
  }
  note("sensitivity", previous, proc.time()[["elapsed"]] - t,
    paste("row_groups", groups, "rows", length(ord), "out_of_order", out_of_order, "of 50"))
  if (out_of_order == 0L) stop("Sensitivity absent: A-only scan was out of insertion order in 0 of 50; no witness claimed")
  stopifnot(groups > 1L)
  # Cost calibration uses the real bounded rule-6 hash on this smaller
  # fixture first. It is not replaced with a harness-generated root.
  t <- proc.time()[["elapsed"]]
  root <- ledgr::ledgr_snapshot_seal(peer, "large")
  seal_s <- proc.time()[["elapsed"]] - t
  estimate <- (proc.time()[["elapsed"]] - started) + 5 * seal_s + 20
  note("cost_estimate", previous, seal_s, paste("projected_total_s", round(estimate, 2),
    "memory: DuckDB 768MB plus estimated R/driver <1GB; no worker processes"))
  if (estimate > 155) {
    note("booking", previous, 0, "Remaining cold/recovery/worker witness projected beyond 3 minutes; not run")
    return(invisible(NULL))
  }
  consume <- function(preserve, id) {
    DBI::dbExecute(peer, paste("SET GLOBAL preserve_insertion_order =", if (preserve) "true" else "false"))
    stopifnot(DBI::dbGetQuery(peer, "SELECT current_setting('threads')::INTEGER AS n")$n == 2L)
    ledgr:::ledgr_snapshot_verified_remove(ledgr:::ledgr_store_key(path), "large")
    s <- ledgr::ledgr_snapshot_open(path, "large", verify = FALSE)
    on.exit(ledgr::ledgr_snapshot_close(s), add = TRUE)
    exp <- ledgr::ledgr_experiment(s, function(ctx, params) c(A = 1), universe = "A",
      opening = ledgr::ledgr_opening(cash = 100),
      cost_model = ledgr::ledgr_cost_zero())
    bt <- ledgr::ledgr_run(exp, run_id = id)
    on.exit(close(bt), add = TRUE)
    eq <- ledgr::ledgr_results(bt, "equity")[c("ts_utc", "cash", "positions_value", "equity")]
    state <- ledgr::ledgr_state_reconstruct(id, peer)
    substrate <- ledgr:::ledgr_history_substrate_for_experiment(exp)
    substrate$feature_projection <- list(feature_engine_version = "witness", feature_values = list())
    key <- ledgr:::ledgr_history_stage_identity(substrate, "insertion-order")
    invariant <- list(exp = ledgr:::ledgr_sweep_exp_payload(exp), strategy_hash = exp$strategy_admission$identity$digest,
      history_substrate = substrate, pulses_posix = substrate$axis, availability_config = exp$availability,
      snapshot_hash = substrate$snapshot_hash, staged_owner_id = "insertion-order", staged_invariant_identity = key)
    on.exit(ledgr:::ledgr_history_worker_clear(), add = TRUE)
    ledgr:::ledgr_history_worker_stage(invariant, key)
    worker <- ledgr:::ledgr_history_worker_take(key)$history_substrate
    # history_memo is a fresh cache environment, whose address differs even
    # across two default reads. Compare every binding, not its memory address.
    worker$history_memo <- as.list(worker$history_memo, all.names = TRUE)
    list(equity = eq, state = state, axis = worker$axis,
      # Full substrate comparison also covers all hydrated bar planes.
      substrate = worker, root = root)
  }
  t <- proc.time()[["elapsed"]]
  baseline <- consume(TRUE, "baseline")
  note("default", previous, proc.time()[["elapsed"]] - t, "cold/recovery/staged-worker consumers returned")
  t <- proc.time()[["elapsed"]]
  changed <- consume(FALSE, "changed")
  if (!identical(baseline, changed)) note("difference", previous, proc.time()[["elapsed"]] - t,
    paste(all.equal(baseline, changed), collapse = "; "))
  stopifnot(identical(baseline, changed))
  stopifnot(identical(changed$equity$cash, c(100, 89, 89)), identical(changed$equity$equity, c(100, 100, 101)))
  note("witness", previous, proc.time()[["elapsed"]] - t,
    "EXACT cold equity, recovered state, complete staged-worker substrate and root; same store, peer setting false, threads 2")
  for (consumer in c("equity", "state", "axis", "root", "substrate")) {
    note(paste0("comparison_", consumer), previous, 0,
      paste("preserve_insertion_order true versus false identical", identical(baseline[[consumer]], changed[[consumer]])))
  }
  note("hand_values", previous, 0, paste("under true and false: cash", paste(changed$equity$cash, collapse = ", "),
    "equity", paste(changed$equity$equity, collapse = ", ")))
  note("worker_process_scope", previous, 0,
    paste("No worker process started (T8 exception): sweep hydrates in parent R/sweep.R:257,",
      "stages at :374-381, worker takes at :1629 and executes with memory sink at :1668;",
      "walk-forward delegates training to that sweep R/walk-forward.R:703. See worker_path.md"))
}
run()
