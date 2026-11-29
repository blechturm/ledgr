# LDG-3292 final build probes on the installed candidate (cut28-lib-final2,
# bc3791bd). Loads only the installed library; never a source tree. Run from
# a neutral working directory, once per debug mode:
#   LEDGR_INTERNAL_DEBUG=0|1 Rscript probes_final2.R --lib=<library> --out=<csv> --scratch=<dir>
# Three groups, one row per call:
# - retired: each retired control key (execution_mode, event_mode, db_live,
#   checkpoint_every, telemetry_stride), with a value and with NULL, at
#   ledgr_experiment() (...), ledgr_config() (... and control =), and
#   ledgr_run() / ledgr_sweep() (the experiment control): refused with
#   ledgr_retired_control before fold entry. ledgr_run() and ledgr_sweep()
#   take no `...`; a key passed to them as an argument is R's unused-argument
#   error (rows marked INFO, recorded as seen).
# - stored_config: a stored run whose config_json carries an old identity
#   rule or a mode field: ledgr_run_open() refuses with ledgr_invalid_run,
#   whose parent is ledgr_invalid_config; validate_ledgr_config() on the
#   parsed config refuses with ledgr_invalid_config.
# - store: a store whose format markers are older (schema 125), newer (127),
#   missing, malformed, or whose fingerprint is missing or mismatched: every
#   entry refuses with ledgr_store_rebuild_required (and ledgr_invalid_store)
#   with the matching cause, and the store file is left unmodified (bytes and
#   table contents).
# Fold entries are counted at ledgr_execute_fold and the fold seat
# ledgr_fold_envelope (pass-through wrappers in the loaded namespace).
argv <- commandArgs(TRUE)
arg <- function(n) sub(paste0("^--", n, "="), "", grep(paste0("^--", n, "="), argv, value = TRUE)[[1L]])
lib <- normalizePath(arg("lib"), winslash = "/", mustWork = TRUE)
scratch <- arg("scratch"); dir.create(scratch, recursive = TRUE, showWarnings = FALSE)
scratch <- tempfile("run_", scratch); dir.create(scratch)   # a fresh directory per run
.libPaths(c(lib, .libPaths()))
suppressPackageStartupMessages(library(ledgr))
origin <- normalizePath(getNamespaceInfo("ledgr", "path"), winslash = "/")
if (!identical(origin, normalizePath(file.path(lib, "ledgr"), winslash = "/"))) stop("ledgr loaded from ", origin, call. = FALSE)
if (file.exists(file.path(getwd(), "DESCRIPTION"))) stop("run from a neutral working directory, not ", getwd(), call. = FALSE)
ns <- asNamespace("ledgr")
debug <- isTRUE(get(".ledgr_debug", envir = ns))
cat(sprintf("ledgr from %s, debug %s, wd %s\n", origin, debug, getwd()))

folds <- new.env(); folds$n <- 0L
for (fn in c("ledgr_execute_fold", "ledgr_fold_envelope")) local({
  inner <- get(fn, envir = ns)
  wrapped <- function(...) { folds$n <- folds$n + 1L; inner(...) }
  unlockBinding(fn, ns); assign(fn, wrapped, envir = ns); lockBinding(fn, ns)
})

rows <- list()
record <- function(group, entry, case, expected, expr, cause = NA_character_, check = NULL) {
  before <- folds$n
  pe <- if ("parent" %in% names(expected)) expected[["parent"]] else NULL
  err <-tryCatch({ force(expr); NULL }, error = identity)
  cls <- if (is.null(err)) "<no error>" else paste(class(err), collapse = "/")
  parent <- if (!is.null(err) && inherits(err$parent, "condition")) paste(class(err$parent), collapse = "/") else ""
  got_cause <- if (!is.null(err) && !is.null(err$cause)) as.character(err$cause) else NA_character_
  entered <- folds$n - before
  ok <- !is.null(err) && inherits(err, expected[["class"]]) && entered == 0L &&
    (is.null(pe) || inherits(err$parent, pe)) &&
    (is.na(cause) || identical(got_cause, cause)) && (is.null(check) || isTRUE(check(err)))
  msg <- if (is.null(err)) "" else conditionMessage(err)
  if (nzchar(parent)) msg <- paste0(msg, " <- ", conditionMessage(err$parent))
  rows[[length(rows) + 1L]] <<- data.frame(debug = as.integer(debug), group = group, entry = entry, case = case,
    expected = paste(c(expected[["class"]], if (!is.null(pe)) paste("parent", pe), if (!is.na(cause)) paste("cause", cause)), collapse = "; "),
    got_class = cls, got_parent = parent, got_cause = got_cause, fold_entries = entered,
    message = iconv(substr(gsub("[\r\n]+", " ", msg), 1, 300), "UTF-8", "ASCII", sub = "?"),
    store_bytes_unchanged = NA, store_content_unchanged = NA,
    verdict = if (identical(expected[["class"]], "INFO")) "INFO" else if (ok) "OK" else "FAIL", stringsAsFactors = FALSE)
  invisible(err)
}

# A positive control: the call must succeed; `entered` (TRUE/FALSE/NA) says
# whether it must enter the fold.
record_ok <- function(group, entry, case, expr, entered = NA) {
  before <- folds$n
  err <- tryCatch({ force(expr); NULL }, error = identity)
  n <- folds$n - before
  ok <- is.null(err) && (is.na(entered) || identical(entered, n > 0L))
  rows[[length(rows) + 1L]] <<- data.frame(debug = as.integer(debug), group = group, entry = entry, case = case,
    expected = paste0("success", if (isTRUE(entered)) "; enters the fold" else ""),
    got_class = if (is.null(err)) "<no error>" else paste(class(err), collapse = "/"), got_parent = "", got_cause = NA_character_,
    fold_entries = n, message = if (is.null(err)) "" else iconv(substr(gsub("[\r\n]+", " ", conditionMessage(err)), 1, 300), "UTF-8", "ASCII", sub = "?"),
    store_bytes_unchanged = NA, store_content_unchanged = NA, verdict = if (ok) "OK" else "FAIL", stringsAsFactors = FALSE)
  invisible(NULL)
}

# ---- fixture
bars <- ledgr_sim_bars(2L, 8L, seed = 3L, start = "2021-01-04", instrument_prefix = "P")
ids <- sort(unique(bars$instrument_id))
strategy <- function(ctx, params) { t <- ctx$hold(); t[[1L]] <- 2; t }
base_path <- file.path(scratch, sprintf("base_d%d.duckdb", debug))
snapshot <- ledgr_snapshot_from_df(bars, db_path = base_path, snapshot_id = "probe")
make_exp <- function(snap, ...) ledgr_experiment(snap, strategy, opening = ledgr_opening(cash = 1e4), cost_model = ledgr_cost_zero(), ...)
exp <- make_exp(snapshot)
grid <- ledgr_grid_named(single = list(strategy = list()))

# ---- retired controls
retired <- list(execution_mode = "audit_log", event_mode = "buffered", db_live = TRUE, checkpoint_every = 10000L, telemetry_stride = 1L)
config_args <- list(snapshot = snapshot, universe = ids, strategy = strategy,
  cost_model_hash = exp$cost_model_hash, cost_plan_json = exp$cost_plan_json,
  risk_chain_hash = exp$risk_chain_hash, risk_plan_json = exp$risk_plan_json,
  backtest = ledgr:::ledgr_backtest_config(start = format(min(bars$ts_utc), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    end = format(max(bars$ts_utc), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), initial_cash = 1e4))
rc <- c(class = "ledgr_retired_control")
named_key <- function(err, key) grepl(paste0("`", key, "`"), conditionMessage(err), fixed = TRUE) && inherits(err, "ledgr_invalid_args")
for (key in names(retired)) for (val_kind in c("value", "NULL")) {
  value <- if (val_kind == "NULL") stats::setNames(list(NULL), key) else retired[key]
  case <- sprintf("%s = %s", key, if (val_kind == "NULL") "NULL" else format(retired[[key]]))
  chk <- function(err) named_key(err, key)
  record("retired", "ledgr_experiment(...)", case, rc, do.call(make_exp, c(list(snapshot), value)), check = chk)
  record("retired", "ledgr_config(...)", case, rc, do.call(ledgr:::ledgr_config, c(config_args, value)), check = chk)
  record("retired", "ledgr_config(control =)", case, rc, do.call(ledgr:::ledgr_config, c(config_args, list(control = value))), check = chk)
  controlled <- exp; controlled$control <- value
  stopifnot(key %in% names(controlled$control))
  record("retired", "ledgr_run() experiment control", case, rc, ledgr_run(controlled, run_id = paste0("retired-", key)), check = chk)
  record("retired", "ledgr_sweep() experiment control", case, rc, ledgr_sweep(controlled, grid, workers = 1L), check = chk)
  if (val_kind == "value") {
    record("retired", "ledgr_run() argument", case, c(class = "INFO"), do.call(ledgr_run, c(list(exp, run_id = "arg"), value)))
    record("retired", "ledgr_sweep() argument", case, c(class = "INFO"), do.call(ledgr_sweep, c(list(exp, grid), value)))
  }
}

# ---- a stored run
# controls: the fold counter sees a clean run and a clean sweep
record_ok("control", "ledgr_run() clean", "r1", { bt <- ledgr_run(exp, run_id = "r1"); close(bt) }, entered = TRUE)
record_ok("control", "ledgr_sweep() clean", "one candidate", ledgr_sweep(exp, grid, workers = 1L), entered = TRUE)
ledgr_snapshot_close(snapshot)
store_digest <- function(path) {
  drv <- duckdb::duckdb(dbdir = path, read_only = TRUE)
  con <- DBI::dbConnect(drv)
  on.exit({ DBI::dbDisconnect(con); duckdb::duckdb_shutdown(drv) }, add = TRUE)
  tabs <- sort(DBI::dbGetQuery(con, "SELECT table_name FROM information_schema.tables WHERE table_schema = 'main'")$table_name)
  rlang::hash(lapply(stats::setNames(tabs, tabs), function(t) {
    d <- DBI::dbReadTable(con, t)
    if (nrow(d)) d[do.call(order, unname(lapply(d, function(x) as.character(x)))), , drop = FALSE] else d
  }))
}
with_store <- function(path, f) {
  drv <- duckdb::duckdb(dbdir = path); con <- DBI::dbConnect(drv)
  on.exit({ DBI::dbDisconnect(con); duckdb::duckdb_shutdown(drv) }, add = TRUE)
  f(con)
}

# ---- stored config
# Each edited config must refuse for its own field (message), and the
# unedited config, read back the same way, must pass (control).
for (cs in list(list(case = "unedited (control)", edit = identity, msg = NA_character_),
                list(case = "identity_rule_version 5", edit = function(cfg) { cfg$identity_rule_version <- 5L; cfg },
                     msg = "identity_rule_version must be the integer"),
                list(case = "engine.execution_mode audit_log", edit = function(cfg) { cfg$engine$execution_mode <- "audit_log"; cfg },
                     msg = "engine.execution_mode is retired"),
                list(case = "engine.checkpoint_every 10000", edit = function(cfg) { cfg$engine$checkpoint_every <- 10000L; cfg },
                     msg = "engine.checkpoint_every is retired"))) {
  path <- file.path(scratch, sprintf("config_%s_d%d.duckdb", gsub("[^a-z0-9]+", "_", cs$case), debug))
  file.copy(base_path, path, overwrite = TRUE)
  txt <- with_store(path, function(con) DBI::dbGetQuery(con, "SELECT config_json FROM runs WHERE run_id = 'r1'")$config_json[[1L]])
  cfg <- cs$edit(ledgr:::ledgr_json_read_config(txt))
  stored <- if (is.na(cs$msg)) txt else as.character(ledgr:::canonical_json(cfg))
  with_store(path, function(con) DBI::dbExecute(con, "UPDATE runs SET config_json = ? WHERE run_id = 'r1'", params = list(stored)))
  snap <- ledgr_snapshot_open(path)
  # read back as ledgr_run_open() does before validating
  parsed <- ledgr:::ledgr_json_read_config(stored); class(parsed) <- unique(c("ledgr_config", class(parsed)))
  parsed$db_path <- path
  if (is.list(parsed$alias_map_order) && length(parsed$alias_map_order) == 0L) parsed$alias_map_order <- character()
  if (is.na(cs$msg)) {
    record_ok("stored_config", "ledgr_run_open()", cs$case, { h <- ledgr_run_open(snap, "r1"); close(h) })
    record_ok("stored_config", "validate_ledgr_config(stored)", cs$case, ledgr:::validate_ledgr_config(parsed))
  } else {
    record("stored_config", "ledgr_run_open()", cs$case, c(class = "ledgr_invalid_run", parent = "ledgr_invalid_config"), ledgr_run_open(snap, "r1"),
           check = function(err) grepl(cs$msg, conditionMessage(err$parent), fixed = TRUE))
    record("stored_config", "validate_ledgr_config(stored)", cs$case, c(class = "ledgr_invalid_config"), ledgr:::validate_ledgr_config(parsed),
           check = function(err) grepl(cs$msg, conditionMessage(err), fixed = TRUE))
  }
  ledgr_snapshot_close(snap)
}

# ---- store format markers
old_fp <- function(con) {
  b <- ledgr:::ledgr_store_format_bindings(); b$ledgr_identity_rule_version <- 5L
  DBI::dbExecute(con, "UPDATE ledgr_schema_metadata SET value = ? WHERE key = 'format_fingerprint'", params = list(as.character(ledgr:::ledgr_store_format_json(b))))
}
setv <- function(v) function(con) DBI::dbExecute(con, "UPDATE ledgr_schema_metadata SET value = ? WHERE key = 'experiment_store_schema_version'", params = list(v))
mutations <- list(
  list(case = "schema 125", cause = "older", f = setv("125")),
  list(case = "schema 127", cause = "newer", f = setv("127")),
  list(case = "version marker missing", cause = "missing_marker", f = function(con) DBI::dbExecute(con, "DELETE FROM ledgr_schema_metadata WHERE key = 'experiment_store_schema_version'")),
  list(case = "version marker malformed (126a)", cause = "invalid_marker", f = setv("126a")),
  list(case = "fingerprint missing", cause = "missing_marker", f = function(con) DBI::dbExecute(con, "DELETE FROM ledgr_schema_metadata WHERE key = 'format_fingerprint'")),
  list(case = "fingerprint mismatched (identity rule 5)", cause = "fingerprint_mismatch", f = old_fp))
sr <- c(class = "ledgr_store_rebuild_required")
# control: an unmodified copy opens and reads
cpath <- file.path(scratch, sprintf("store_control_d%d.duckdb", debug)); invisible(file.copy(base_path, cpath))
record_ok("store", "ledgr_snapshot_open()", "unmodified copy (control)", { s <- ledgr_snapshot_open(cpath); ledgr_run_info(s, "r1"); ledgr_snapshot_close(s) })
for (m in mutations) {
  path <- file.path(scratch, sprintf("store_%s_d%d.duckdb", gsub("[^a-z0-9]+", "_", m$case), debug))
  file.copy(base_path, path, overwrite = TRUE)
  snap <- ledgr_snapshot_open(path); e2 <- make_exp(snap); ledgr_snapshot_close(snap)
  content_pre <- store_digest(path)
  with_store(path, m$f)
  # control: the content digest sees the tamper itself
  if (identical(store_digest(path), content_pre)) stop("the store digest does not see the tamper: ", m$case, call. = FALSE)
  bytes0 <- unname(tools::md5sum(path)); content0 <- store_digest(path)
  n0 <- length(rows)
  chk <- function(err) inherits(err, "ledgr_invalid_store")
  record("store", "ledgr_snapshot_open()", m$case, sr, ledgr_snapshot_open(path), m$cause, chk)
  record("store", "ledgr_db_init()", m$case, sr, ledgr_db_init(path), m$cause, chk)
  record("store", "ledgr_run() new run", m$case, sr, ledgr_run(e2, run_id = "r2"), m$cause, chk)
  record("store", "ledgr_run() rerun r1", m$case, sr, ledgr_run(e2, run_id = "r1"), m$cause, chk)
  record("store", "ledgr_sweep()", m$case, sr, ledgr_sweep(e2, grid, workers = 1L), m$cause, chk)
  record("store", "ledgr_run_info()", m$case, sr, ledgr_run_info(e2$snapshot, "r1"), m$cause, chk)
  record("store", "ledgr_run_open()", m$case, sr, ledgr_run_open(e2$snapshot, "r1"), m$cause, chk)
  try(ledgr_snapshot_close(e2$snapshot), silent = TRUE)
  b_ok <- identical(unname(tools::md5sum(path)), bytes0); c_ok <- identical(store_digest(path), content0)
  for (k in (n0 + 1L):length(rows)) {
    rows[[k]]$store_bytes_unchanged <- b_ok; rows[[k]]$store_content_unchanged <- c_ok
    if (!c_ok && rows[[k]]$verdict == "OK") rows[[k]]$verdict <- "FAIL"
  }
}

out <- do.call(rbind, rows)
utils::write.csv(out, arg("out"), row.names = FALSE)
print(table(out$group, out$verdict))
if (any(out$verdict == "FAIL")) print(out[out$verdict == "FAIL", c("group", "entry", "case", "got_class", "got_cause", "fold_entries", "message")])
cat(if (any(out$verdict == "FAIL")) "PROBES DONE WITH FAILURES\n" else "PROBES DONE: all OK\n")
quit(save = "no", status = if (any(out$verdict == "FAIL")) 1L else 0L)
