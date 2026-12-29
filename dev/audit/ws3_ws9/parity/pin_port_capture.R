# Usage: Rscript --vanilla dev/audit/ws3_ws9/parity/pin_port_capture.R <library> <root> <records> <fresh-out> [affected|workload,...]
# Companion to pin_port_all.R. Only public ledgr functions execute. One process,
# workers=1, no timings. Existing comparison files are never overwritten.
capture_args <- commandArgs(TRUE)
stopifnot(length(capture_args) >= 4L, !dir.exists(capture_args[[4L]]))
capture_root <- normalizePath(capture_args[[2L]], winslash = "/")
capture_runner <- parse(file.path(capture_root, "dev/audit/ws3_ws9/parity/pin_port_all.R"))
capture_entry <- getwd()
capture_worker_rewrite <- function(x) {
  if (!is.call(x)) return(x)
  if (identical(x[[1L]], as.name("ledgr_snapshot_from_df")) ||
      (is.call(x[[1L]]) && identical(x[[1L]][[1L]], as.name("::")) &&
       identical(x[[1L]][[3L]], as.name("ledgr_snapshot_from_df")))) x[[1L]] <- as.name("capture_snapshot")
  for (j in seq_along(x)) if (!identical(x[[j]], quote(expr = ))) x[j] <- list(capture_worker_rewrite(x[[j]]))
  x
}
capture_snapshot <- function(bars, ...) {
  state$bars[[length(state$bars) + 1L]] <- bars
  ledgr_snapshot_from_df(bars, ...)
}
# Evaluate the existing runner's setup, stopping before its workload loop.
# Extend only its recipe AST adapter; no namespace binding is changed.
for (capture_expr in capture_runner) {
  if (is.call(capture_expr) && identical(capture_expr[[1L]], as.name("for")) &&
      identical(capture_expr[[2L]], as.name("id"))) break
  if (is.call(capture_expr) && identical(capture_expr[[1L]], as.name("<-")) &&
      identical(capture_expr[[2L]], as.name("a"))) next
  a <- capture_args
  if (length(a) < 5L || identical(a[[5L]], "affected")) a[5L] <- "step1,step2,step3,step4,step5,step6"
  eval(capture_expr, globalenv())
  if (is.call(capture_expr) && identical(capture_expr[[1L]], as.name("<-")) &&
      identical(capture_expr[[2L]], as.name("rewrite"))) {
    capture_recipe_rewrite <- rewrite
    rewrite <- function(x) capture_worker_rewrite(capture_recipe_rewrite(x))
  }
}
setwd(capture_entry)
if (length(capture_args) < 5L || identical(capture_args[[5L]], "affected")) {
  rec <- read.csv(file.path(here, "pin_port_reconciliation.csv"), stringsAsFactors = FALSE)
  kinds <- read.csv(file.path(here, "pin_port_all_40343f75_kinds.csv"), stringsAsFactors = FALSE)
  ids <- unique(sub("/.*$", "", unlist(strsplit(kinds$which[as.integer(sub("K", "", rec$kind))], "; ", fixed = TRUE))))
  stopifnot(all(ids %in% names(recipes)))
}
# This sourced adapter contains direct constructor calls, rather than loaded
# assignment ASTs. Apply the same public constructor capture to that function.
body(fe_public_routes) <- capture_worker_rewrite(body(fe_public_routes))
capture_public_tables <- public_tables
public_tables <- function(snapshot, run_ids) {
  tabs <- capture_public_tables(snapshot, run_ids)
  tabs$public_completion <- lapply(run_ids, function(rid) tryCatch({
    bt <- ledgr_run_open(snapshot, rid)
    on.exit(close(bt))
    list(run_id = rid, completion = unclass(summary(bt, what = "completion")))
  }, error = function(e) list(run_id = rid, unavailable = conditionMessage(e))))
  tabs
}
capture_sweep <- port_sweep
port_sweep <- function(experiment, grid, ...) {
  dots <- list(...); dots$workers <- 1L
  rng_before <- if (exists(".Random.seed", globalenv())) get(".Random.seed", globalenv()) else NULL
  sw <- do.call(capture_sweep, c(list(experiment = experiment, grid = grid), dots))
  rng_after <- if (exists(".Random.seed", globalenv())) get(".Random.seed", globalenv()) else NULL
  si <- length(state$raw_sweeps) + 1L
  state$raw_sweeps[[si]] <- sw
  probes <- list()
  if (!is.null(rng_before)) assign(".Random.seed", rng_before, globalenv())
  for (ci in seq_len(nrow(sw))) {
    if (sw$status[[ci]] == "FAILED") next
    rid <- paste0("capture_", si, "_", ci)
    seed <- sw$execution_seed[[ci]]
    if (is.na(seed)) seed <- NULL
    probes[[as.character(sw$candidate_id[[ci]])]] <- tryCatch({
      bt <- ledgr_run(experiment, params = sw$params[[ci]], feature_params = sw$feature_params[[ci]], run_id = rid, seed = seed)
      close(bt)
      public_tables(experiment$snapshot, rid)
    }, error = function(e) list(unavailable = conditionMessage(e)))
    # These three recipes draw exactly once per pulse. ledgr_run restores
    # the caller's RNG, whereas successive unseeded sweep candidates share
    # the stream. Advance by the evidenced pulse count between witnesses.
    if (is.null(seed) && id %in% c("witness_backstop_sweep", "witness_caught_backstop_sweep", "witness_caught_rethrow_sweep")) {
      trace <- probes[[as.character(sw$candidate_id[[ci]])]]$equity_curve
      stopifnot(is.data.frame(trace))
      stats::runif(length(unique(trace$ts_utc)))
    }
  }
  if (!is.null(rng_after)) assign(".Random.seed", rng_after, globalenv())
  state$probes[[si]] <- probes
  sw
}
capture_json <- function(x) {
  if (is.data.frame(x)) {
    for (n in names(x)) x[[n]] <- capture_json(x[[n]])
    return(x)
  }
  if (inherits(x, "POSIXt")) return(format(x, "%Y-%m-%dT%H:%M:%OS6Z", tz = "UTC"))
  if (is.numeric(x)) return(vapply(x, function(v) if (is.na(v)) NA_character_ else sprintf("%.17g", v), ""))
  if (is.character(x)) return(safe_text(as.character(x)))
  if (is.logical(x)) return(as.logical(x))
  if (is.list(x)) return(lapply(x, capture_json))
  x
}
capture_numeric_rows <- function(oracle, current) {
  result <- list()
  for (path in intersect(names(oracle), names(current))) {
    for (tab in intersect(names(oracle[[path]]), names(current[[path]]))) {
      x <- oracle[[path]][[tab]]; y <- current[[path]][[tab]]
      if (!is.data.frame(x) || !is.data.frame(y)) next
      keys <- switch(tab, fills = c("run_id", "event_seq", "action"), trades = c("run_id", "event_seq", "action"),
        equity_curve = c("run_id", "ts_utc"), ledger_events = c("run_id", "event_seq"),
        run_diagnostics = c("run_id", "diagnostic_seq"), metrics = c("run_id", "metric"),
        sweep = "candidate_row", sweep_returns = c("candidate_id", "ts_utc"),
        sweep_trades = c("candidate_id", "seq"), NULL)
      keys <- intersect(keys, intersect(names(x), names(y)))
      rowkey <- function(d) {
        if (!length(keys)) return(as.character(seq_len(nrow(d))))
        vals <- lapply(d[keys], function(v) {
          if (inherits(v, "POSIXt")) return(format(v, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"))
          sub("[.]000000Z$", "Z", as.character(v))
        })
        do.call(paste, c(vals, sep = ";"))
      }
      k0 <- rowkey(x); k1 <- rowkey(y); allkeys <- union(k0, k1)
      if (!length(allkeys)) next
      i0 <- match(allkeys, k0); i1 <- match(allkeys, k1)
      for (col in intersect(names(x), names(y))) {
        if (inherits(y[[col]], "POSIXt") || is.list(y[[col]])) next
        o <- suppressWarnings(as.numeric(x[[col]])); n <- suppressWarnings(as.numeric(y[[col]]))
        declared_type <- attr(y, "a0_types")[match(col, names(y))]
        numeric_col <- is.numeric(y[[col]]) || any(declared_type %in% c("numeric", "integer")) ||
          (any(!is.na(n)) && all(is.na(n) == is.na(y[[col]])) && all(is.na(o) == is.na(x[[col]])))
        if (!numeric_col) next
        result[[length(result) + 1L]] <- data.frame(case = paste(id, path, sep = "/"), table = tab, column = col,
          key = allkeys, recorded = sprintf("%.17g", o[i0]), current = sprintf("%.17g", n[i1]),
          difference = sprintf("%.17g", n[i1] - o[i0]), stringsAsFactors = FALSE)
      }
    }
  }
  if (length(result)) do.call(rbind, result) else data.frame(case = character(), table = character(), column = character(),
    key = character(), recorded = character(), current = character(), difference = character())
}
capture_redact <- function(x) {
  if (is.character(x)) return(safe_text(as.character(x)))
  if (is.data.frame(x)) {
    for (n in names(x)) x[[n]] <- capture_redact(x[[n]])
    return(x)
  }
  if (is.list(x)) return(lapply(x, capture_redact))
  x
}
for (id in ids) {
  cat(id, ": starting\n", sep = "")
  state$issues <- list(); state$stage <- "fixture"; state$repair <- "none"; state$snapshot_id <- NULL
  state$bars <- state$probes <- state$raw_sweeps <- list()
  oracle <- readRDS(file.path(records, "gate", paste0(id, ".rds")))
  setwd(work)
  result <- tryCatch({
    if (!is.null(loop_entry_rng[[id]])) loop_entry_rng[[id]]()
    recipes[[id]]()
  }, error = function(e) { issue(state$stage, e); NULL })
  setwd(capture_entry)
  captured <- capture_redact(list(oracle = oracle, now = result, bars = state$bars, probes = state$probes, issues = state$issues))
  saveRDS(captured, file.path(out_dir, paste0(id, "_tables.rds")))
  jsonlite::write_json(capture_json(captured[setdiff(names(captured), "raw_sweeps")]),
    file.path(out_dir, paste0(id, "_tables.json")), dataframe = "rows", auto_unbox = TRUE, na = "null", null = "null", digits = NA)
  write.csv(capture_numeric_rows(oracle, result), file.path(out_dir, paste0(id, "_numeric_rows.csv")), row.names = FALSE, fileEncoding = "UTF-8")
  cat(id, ": captured; ", length(state$issues), " conditions\n", sep = "")
  for (db in list.files(work, full.names = TRUE, pattern = "[.]duckdb([.]wal)?$")) try(unlink(db), silent = TRUE)
  if (!is.null(loop_entry_rng[[id]])) RNGkind("default", "default", "default")
}
on.exit_cleanup()
