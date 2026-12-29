# Usage: Rscript --vanilla pin_capture_priority_probe.R <pin-lib> <recipes> <records> <fresh-out> <feasibility|capture> <workloads> [gate-dir]
# Reuse the prep-7 canonical digest/read machinery, not its superseded guards.
script <- normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]]), winslash = "/")
support <- dirname(script)
for (expr in parse(file.path(support, "pin_capture_probe.R"), keep.source = FALSE)) {
  if (is.call(expr) && identical(expr[[1L]], as.name("<-")) && identical(expr[[2L]], as.name("worker_ids"))) break
  eval(expr, globalenv())
}
source(file.path(here, "loop_workloads_features.R"))
recipes <- c(recipes, loop_features)
fmt <- function(v) {
  if (is.data.frame(v)) { for (n in names(v)) v[[n]] <- fmt(v[[n]]); return(v) }
  if (inherits(v, "POSIXt")) return(format(v, "%Y-%m-%dT%H:%M:%OS6Z", tz = "UTC"))
  if (is.numeric(v)) return(vapply(v, function(x) if (is.na(x)) NA_character_ else sprintf("%.17g", x), ""))
  if (is.character(v)) return(redact(v))
  if (is.list(v)) return(lapply(v, fmt))
  v
}
if (a[[5L]] == "feasibility") {
  for (id in ids) {
    gc(reset = TRUE); t0 <- proc.time()
    result <- tryCatch(recipes[[id]](), error = identity)
    dt <- proc.time() - t0; mem <- gc()
    msg <- if (inherits(result, "error")) redact(conditionMessage(result)) else ""
    if (inherits(result, "error")) result <- list(escaped = list(error = data.frame(
      class = class(result)[[1L]], message = conditionMessage(result))))
    recorded <- readRDS(file.path(records, "gate", paste0(id, ".rds")))
    cmp <- list()
    for (p in union(names(recorded), names(result))) for (tab in union(names(recorded[[p]]), names(result[[p]]))) {
      x <- recorded[[p]][[tab]]; y <- result[[p]][[tab]]
      h0 <- table_digest(x, tab); h1 <- table_digest(y, tab)
      cmp[[length(cmp) + 1L]] <- data.frame(workload = id, path = p, table = tab,
        recorded_rows = NROW(x), rerun_rows = NROW(y), recorded_digest = h0, rerun_digest = h1,
        equal = !is.na(h0) && !is.na(h1) && identical(h0, h1))
    }
    cmp <- do.call(rbind, cmp); digests[[id]] <- cmp
    rows[[id]] <- data.frame(workload = id, starts = !nzchar(msg), same_run = all(cmp$equal),
      elapsed_minutes = dt[["elapsed"]] / 60, cpu_minutes = sum(dt[c("user.self", "sys.self")]) / 60,
      r_heap_peak_mib = sum(mem[, 6L]), cumulative_process_peak_mib = peak_mib(), condition = msg)
    write.csv(do.call(rbind, rows), file.path(out, "feasibility.csv"), row.names = FALSE)
    write.csv(do.call(rbind, digests), file.path(out, "table_digests.csv"), row.names = FALSE)
    cat(id, "tables", nrow(cmp), "equal", sum(cmp$equal), "minutes", dt[["elapsed"]] / 60, "\n")
    if (nzchar(msg)) cat(msg, "\n")
  }
  quit()
}
gate <- read.csv(file.path(a[[7L]], "feasibility.csv"))
hd <- read.csv(file.path(a[[7L]], "table_digests.csv"))
checks <- costs <- list()
# Execute the historical fixture builder's public calls. Supply the fixed
# snapshot_id at that call site, instead of installing its namespace wrapper.
feature_setup <- function(id) {
  builder <- if (id == "fe_bar_native") fx_bar_native else fx_declared
  e <- new.env(parent = environment(builder))
  e$db_path <- file.path(work, paste0(id, "-witness.duckdb"))
  e$strategy <- fe_strategy(); e$features <- fe_features(); e$opening_date <- NULL
  for (x in as.list(body(builder))[-1L]) {
    if (is.call(x) && identical(x[[1L]], as.name("<-")) && identical(x[[2L]], as.name("snapshot"))) {
      x[[3L]]$snapshot_id <- id
    }
    value <- eval(x, e)
  }
  value
}
for (id in ids) {
  if (!isTRUE(gate$same_run[match(id, gate$workload)])) next
  stopifnot(all(hd$equal[hd$workload == id]))
  t0 <- proc.time()
  original <- readRDS(file.path(records, "gate", paste0(id, ".rds")))
  if (id %in% names(loop_features)) {
    fx <- feature_setup(id); snapshot <- fx$snapshot; exp <- fx$exp
    db <- snapshot$db_path; grid <- fe_grid()
  } else {
    e <- new.env(parent = environment(recipes[[id]]))
    for (x in as.list(body(recipes[[id]]))[-1L]) {
      if (is.call(x) && identical(x[[1L]], as.name("<-")) && is.symbol(x[[2L]]) &&
          as.character(x[[2L]]) %in% c("restore", "obs")) break
      if (is.call(x) && identical(x[[1L]], as.name("on.exit"))) next
      eval(x, e)
    }
    db <- e$db
    if (id == "witness_sweep_workers") {
      snapshot <- e$snapshot; exp <- e$exp; grid <- e$grid
    } else {
      snapshot <- ledgr_snapshot_open(db, id, verify = TRUE); exp <- e$exp(snapshot)
      grid <- if (id == "s5_workers_sizing") s5_grid2("fraction", 0.9, 0.5) else s5_grid2("q", 10, 20)
    }
  }
  probes <- list(); all_equal <- TRUE
  candidates <- original[[1L]]$sweep
  for (ci in seq_len(nrow(candidates))) {
    cid <- candidates$candidate_id[[ci]]; spec <- grid$params[[ci]]
    stopifnot(identical(cid, grid$labels[[ci]]))
    rid <- paste0("priority-witness-", ci)
    err <- tryCatch({ close(ledgr_run(exp, params = spec$strategy_params, feature_params = spec$feature_params,
      run_id = rid, seed = as.integer(candidates$execution_seed[[ci]]))); NULL }, error = identity)
    tabs <- a0_store_tables(db, rid)
    readers <- tryCatch(a0_reader_tables(snapshot, rid), error = function(e) list(reader_refusal = redact(conditionMessage(e))))
    # INCOMPLETE reader refusal does not erase the durable fill evidence.
    if (is.null(readers$fills)) {
      bt <- ledgr_run_open(snapshot, rid)
      readers <- c(readers, list(fills = a0_canon(ledgr_fills(bt), "fills", c("run_id", "event_seq", "action"))))
      close(bt)
    }
    tabs <- c(tabs, readers)
    closed <- tabs$fills[tabs$fills$action == "CLOSE", , drop = FALSE]
    for (p in names(original)) {
      retained <- original[[p]]$sweep_returns
      retained <- retained[retained$candidate_id == cid, , drop = FALSE]
      eq <- tabs$equity_curve
      eq <- eq[order(eq$ts_utc), , drop = FALSE]; retained <- retained[order(retained$ts_utc), , drop = FALSE]
      tr <- original[[p]]$sweep_trades
      tr <- tr[tr$candidate_id == cid, , drop = FALSE]
      eqok <- identical(eq$ts_utc, retained$ts_utc) && identical(eq$equity, retained$equity)
      trok <- nrow(closed) == nrow(tr) && identical(closed$realized_pnl, tr$realized_pnl) && identical(closed$ts_utc, tr$close_ts_utc)
      checks[[length(checks) + 1L]] <- data.frame(workload = id, path = p, candidate = cid,
        equity_rows = nrow(eq), trade_rows = nrow(tr), equity_equal = eqok, trades_equal = trok,
        condition = if (is.null(err)) "" else redact(conditionMessage(err)))
      all_equal <- all_equal && eqok && trok
    }
    probes[[cid]] <- tabs
  }
  ledgr_snapshot_close(snapshot)
  if (all_equal) jsonlite::write_json(fmt(list(probes = probes)), file.path(out, paste0(id, "_pin_traces.json")),
    dataframe = "rows", auto_unbox = TRUE, na = "null", null = "null", digits = NA)
  dt <- proc.time() - t0
  costs[[id]] <- data.frame(workload = id, elapsed_minutes = dt[["elapsed"]] / 60,
    cpu_minutes = sum(dt[c("user.self", "sys.self")]) / 60, cumulative_process_peak_mib = peak_mib())
  write.csv(do.call(rbind, checks), file.path(out, "witness_checks.csv"), row.names = FALSE)
  write.csv(do.call(rbind, costs), file.path(out, "capture_cost.csv"), row.names = FALSE)
  cat(id, "committed equity/trade gates", all_equal, "\n")
}
