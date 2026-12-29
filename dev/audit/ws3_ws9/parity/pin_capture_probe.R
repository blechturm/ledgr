# Usage: Rscript --vanilla pin_capture_probe.R <library> <pin-source> <records> <fresh-out> <inspect|feasibility|capture> [workload,...] [feasibility-dir]
# Read-only inputs; no namespace hooks, edited recipes, or fixture regeneration.
a <- commandArgs(TRUE)
stopifnot(length(a) >= 5L, !dir.exists(a[[4L]]))
lib <- normalizePath(a[[1L]], winslash = "/")
repo <- normalizePath(a[[2L]], winslash = "/")
records <- normalizePath(a[[3L]], winslash = "/")
out <- a[[4L]]
stopifnot(startsWith(out, "E:/ledgr-tmp/pin-port-all/"))
dir.create(out, recursive = TRUE)
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
stopifnot(identical(normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/"), paste0(lib, "/ledgr")))
redact <- function(x) {
  for (p in c(lib, repo, records)) x <- gsub(p, "<INPUT>", x, fixed = TRUE)
  gsub("[A-Za-z]:[/\\\\][Uu]sers[/\\\\][^/\\\\ ;:\"']+", "<HOME>", x, perl = TRUE)
}
ids <- if (length(a) >= 6L) strsplit(a[[6L]], ",", fixed = TRUE)[[1L]] else
  c("fe_bar_native", "fe_declared", "s5_workers_sizing")
cat("ledgr", as.character(packageVersion("ledgr")), "duckdb", as.character(packageVersion("duckdb")), "\n")
if (a[[5L]] == "inspect") {
  cat("duckdb formals:", paste(names(formals(duckdb::duckdb)), collapse = ","), "\n")
  for (id in ids) {
    x <- readRDS(file.path(records, "gate", paste0(id, ".rds")))
    cat("WORKLOAD", id, "\n")
    for (p in names(x)) for (t in names(x[[p]])) {
      d <- x[[p]][[t]]
      cat(p, t, NROW(d), paste(names(d), collapse = ","), "\n")
      if (t == "sweep_attrs") cat("attributes:", paste(d$attribute, collapse = ","), "\n")
    }
  }
  quit()
}
stopifnot(a[[5L]] %in% c("feasibility", "capture"))
ns <- asNamespace("ledgr")
here <- file.path(repo, "dev/lean_core/parity")
`%||%` <- function(a, b) if (is.null(a)) b else a
# The recorded runner's definitions and its source calls, without installing
# its lean comparison arm. Bodies are evaluated literally and never rewritten.
runner <- parse(file.path(here, "loop_parity.R"), keep.source = FALSE)
keep <- c("collect_open", "collect", "build", "crossover_exp", "crossover")
for (expr in runner) if (is.call(expr) && identical(expr[[1L]], as.name("<-")) &&
    is.symbol(expr[[2L]]) && as.character(expr[[2L]]) %in% keep) eval(expr, globalenv())
source(file.path(repo, "dev/bench/v0_2_3_ws16_entry/workloads.R"))
source(file.path(repo, "dev/bench/v0_2_3_output_freeze/lib.R"))
source(file.path(repo, "dev/spikes/r_floor/fixture.R"))
source(file.path(here, "prep_fixture.R"))
for (f in c("loop_workloads.R", "loop_workloads_slice2.R", "loop_workloads_slice3.R",
            "loop_workloads_slice4.R", "loop_workloads_slice5.R")) source(file.path(here, f))
recipes <- c(loop_constructed, loop_witnesses, loop_slice2, loop_slice3, loop_slice4, loop_slice5)
work <- file.path(out, "stores")
dir.create(work)
setwd(work)
rows <- list()
digests <- list()
keys <- c(a0_run_keys, list(sweep = "candidate_id", sweep_attrs = "attribute",
  sweep_returns = c("candidate_id", "ts_utc"), sweep_trades = c("candidate_id", "seq"),
  fills = c("run_id", "event_seq", "action"), trades = c("run_id", "event_seq", "action"),
  metrics = c("run_id", "metric"), run_conditions = "seq", memory_state = "run_id",
  memory_events = c("run_id", "event_seq"), memory_diagnostics = c("run_id", "diagnostic_seq"),
  memory_completion = "run_id", memory_equity = c("run_id", "ts_utc"),
  memory_fills = c("run_id", "event_seq", "action"), error = c("class", "message"),
  rng_entry = "kind", rng_after = "kind"))
table_digest <- function(d, tab) {
  if (is.null(d)) return(NA_character_)
  stopifnot(is.data.frame(d))
  k <- keys[[tab]]
  if (is.null(k)) {
    # Canonical runner tables have already been keyed by a0_canon. Refuse an
    # unrecognized nonempty table rather than guessing an outcome key.
    if (nrow(d)) stop("No declared digest key for ", tab)
    k <- character()
  }
  stopifnot(all(k %in% names(d)))
  if (nrow(d) && length(k)) d <- d[do.call(order, c(unname(d[k]), list(method = "radix"))), , drop = FALSE]
  # Include column names, canonical value vectors and their recorded types.
  # Row-name attributes are incidental; no cell or column is dropped.
  digest::digest(list(names = names(d), values = unname(lapply(d, identity)),
    types = attr(d, "a0_types")), algo = "sha256")
}
peak_mib <- function() {
  z <- system2("powershell.exe", c("-NoProfile", "-Command",
    sprintf('"(Get-Process -Id %d).PeakWorkingSet64"', Sys.getpid())), stdout = TRUE)
  as.numeric(z) / 2^20
}
worker_ids <- c("s5_workers_sizing", "s5_workers_missing", "witness_sweep_workers")
if (a[[5L]] == "capture") {
  gate <- read.csv(file.path(a[[7L]], "feasibility.csv"))
  hd <- read.csv(file.path(a[[7L]], "table_digests.csv"))
  checks <- list()
  costs <- list()
  fmt <- function(v) {
    if (is.data.frame(v)) { for (n in names(v)) v[[n]] <- fmt(v[[n]]); return(v) }
    if (inherits(v, "POSIXt")) return(format(v, "%Y-%m-%dT%H:%M:%OS6Z", tz = "UTC"))
    if (is.numeric(v)) return(vapply(v, function(x) if (is.na(x)) NA_character_ else sprintf("%.17g", x), ""))
    if (is.character(v)) return(redact(v))
    if (is.list(v)) return(lapply(v, fmt))
    v
  }
  for (id in ids) {
    stopifnot(!id %in% worker_ids, gate$same_run[match(id, gate$workload)] == "yes",
      any(hd$workload == id), all(hd$equal[hd$workload == id]))
    t0 <- proc.time()
    if (!is.null(loop_entry_rng[[id]])) loop_entry_rng[[id]]()
    env <- new.env(parent = environment(recipes[[id]]))
    sweep_call <- NULL
    # Execute the recorded setup statements literally. Stop before the
    # observed sweep: no binding in the pin library or recipe is changed.
    for (expr in as.list(body(recipes[[id]]))[-1L]) {
      if (is.call(expr) && identical(expr[[1L]], as.name("on.exit"))) next
      if (is.call(expr) && identical(expr[[1L]], as.name("<-")) && identical(expr[[2L]], as.name("obs"))) {
        sweep_call <- expr[[3L]][[2L]]
        break
      }
      eval(expr, env)
    }
    stopifnot(!is.null(sweep_call), identical(sweep_call[[1L]], quote(ledgr::ledgr_sweep)))
    exp <- eval(sweep_call[[2L]], env)
    snapshot <- get("snapshot", env)
    original <- readRDS(file.path(records, "gate", paste0(id, ".rds")))$sweep
    candidates <- original$sweep
    grid <- eval(sweep_call[[3L]], env)
    all_probes <- list()
    all_equal <- TRUE
    for (ci in seq_len(nrow(candidates))) {
      cid <- candidates$candidate_id[[ci]]
      spec <- grid$params[[match(cid, grid$labels)]]
      rid <- paste0("pin-capture-", ci)
      seed <- as.integer(candidates$execution_seed[[ci]])
      if (is.na(seed)) seed <- NULL
      error <- tryCatch({
        bt <- ledgr_run(exp, params = spec$strategy_params, feature_params = spec$feature_params, run_id = rid, seed = seed)
        close(bt); NULL
      }, error = identity)
      tabs <- a0_store_tables(get("db", env), rid)
      readers <- tryCatch(a0_reader_tables(snapshot, rid), error = function(e) list(reader_refusal = conditionMessage(e)))
      tabs <- c(tabs, readers)
      retained <- original$sweep_returns[original$sweep_returns$candidate_id == cid, , drop = FALSE]
      eq <- tabs$equity_curve
      eq <- eq[order(eq$ts_utc), , drop = FALSE]
      retained <- retained[order(retained$ts_utc), , drop = FALSE]
      equity_equal <- identical(eq$ts_utc, retained$ts_utc) && identical(eq$equity, retained$equity)
      tr <- original$sweep_trades[original$sweep_trades$candidate_id == cid, , drop = FALSE]
      closed <- if (is.data.frame(tabs$fills)) tabs$fills[tabs$fills$action == "CLOSE", , drop = FALSE] else NULL
      trade_equal <- !is.null(closed) && nrow(closed) == nrow(tr) &&
        identical(closed$realized_pnl, tr$realized_pnl) && identical(closed$ts_utc, tr$close_ts_utc)
      checks[[paste(id, cid)]] <- data.frame(workload = id, candidate = cid, equity_rows = nrow(retained),
        closed_trade_rows = nrow(tr), equity_equal = equity_equal, closed_trades_equal = trade_equal,
        condition = if (is.null(error)) "" else redact(conditionMessage(error)))
      all_equal <- all_equal && equity_equal && trade_equal
      all_probes[[cid]] <- tabs
      if (is.null(seed)) stats::runif(nrow(eq))
    }
    ledgr_snapshot_close(snapshot)
    dt <- proc.time() - t0
    costs[[id]] <- data.frame(workload = id, elapsed_minutes = dt[["elapsed"]] / 60,
      cpu_minutes = sum(dt[c("user.self", "sys.self")]) / 60, process_peak_working_set_mib = peak_mib())
    cat(id, "equity/trade witness gate:", all_equal, "elapsed minutes", dt[["elapsed"]] / 60, "\n")
    # Capture nothing from a workload unless every candidate's witness agrees.
    if (all_equal) {
      jsonlite::write_json(fmt(list(probes = all_probes)), file.path(out, paste0(id, "_pin_traces.json")),
        dataframe = "rows", auto_unbox = TRUE, na = "null", null = "null", digits = NA)
    }
    write.csv(do.call(rbind, checks), file.path(out, "witness_checks.csv"), row.names = FALSE)
    write.csv(do.call(rbind, costs), file.path(out, "capture_cost.csv"), row.names = FALSE)
  }
  quit()
}
for (id in ids) {
  gc(reset = TRUE)
  t0 <- proc.time()
  if (is.null(recipes[[id]])) {
    rows[[id]] <- data.frame(workload = id, starts = "no", same_run = "not compared", traces = "blocked",
      elapsed_minutes = 0, cpu_minutes = 0, r_heap_peak_mib = NA_real_,
      peak_working_set_mib = peak_mib(), reason = "Workload absent from supplied pin runner and source tree")
  } else if (id %in% worker_ids) {
    rows[[id]] <- data.frame(workload = id, starts = "not rerun", same_run = "not compared", traces = "blocked",
      elapsed_minutes = 0, cpu_minutes = 0, r_heap_peak_mib = NA_real_, peak_working_set_mib = peak_mib(),
      reason = "Recorded recipe explicitly launches workers=2; unchanged rerun conflicts with one-R-process rule")
  } else {
    if (!is.null(loop_entry_rng[[id]])) loop_entry_rng[[id]]()
    result <- tryCatch(recipes[[id]](), error = identity)
    dt <- proc.time() - t0
    mem <- gc()
    msg <- if (inherits(result, "error")) redact(conditionMessage(result)) else ""
    if (inherits(result, "error")) result <- list(escaped = list(error = data.frame(
      class = class(result)[[1L]], message = conditionMessage(result), stringsAsFactors = FALSE)))
    recorded <- readRDS(file.path(records, "gate", paste0(id, ".rds")))
    cmp <- list()
    for (p in union(names(recorded), names(result))) for (tab in union(names(recorded[[p]]), names(result[[p]]))) {
      x <- recorded[[p]][[tab]]; y <- result[[p]][[tab]]
      h0 <- table_digest(x, tab); h1 <- table_digest(y, tab)
      cmp[[length(cmp) + 1L]] <- data.frame(workload = id, path = p, table = tab,
        recorded_rows = if (is.null(x)) NA_integer_ else nrow(x), rerun_rows = if (is.null(y)) NA_integer_ else nrow(y),
        recorded_digest = h0, rerun_digest = h1, equal = !is.na(h0) && !is.na(h1) && identical(h0, h1))
    }
    cmp <- do.call(rbind, cmp)
    digests[[id]] <- cmp
    same <- all(cmp$equal)
    rows[[id]] <- data.frame(workload = id, starts = if (nzchar(msg)) "no" else "yes", same_run = if (same) "yes" else "no", traces = "blocked",
      elapsed_minutes = dt[["elapsed"]] / 60, cpu_minutes = sum(dt[c("user.self", "sys.self")]) / 60,
      r_heap_peak_mib = sum(mem[, 6L]), peak_working_set_mib = peak_mib(),
      reason = if (nzchar(msg)) msg else if (!same) "Outcome-table digests differ; capture prohibited" else
        "Table digests equal; trace-emission feasibility must be established before capture")
  }
  cat(id, rows[[id]]$reason, "\n")
  write.csv(do.call(rbind, rows), file.path(out, "feasibility.csv"), row.names = FALSE)
  if (length(digests)) write.csv(do.call(rbind, digests), file.path(out, "table_digests.csv"), row.names = FALSE)
}
write.csv(do.call(rbind, rows), file.path(out, "feasibility.csv"), row.names = FALSE)
if (length(digests)) write.csv(do.call(rbind, digests), file.path(out, "table_digests.csv"), row.names = FALSE)
