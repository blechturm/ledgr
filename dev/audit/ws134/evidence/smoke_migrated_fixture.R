# LDG-3462 smoke test: the migrated terminal fixture flow reaches its oracle
# comparison on a small configuration. terminal_release.R hard-codes the
# 504-session, 30-instrument scenario and verifies a committed clean build,
# so it has no small mode; this harness, like the WS13 readiness probe
# (e82fd43e:dev/audit/ws13_prep/terminal/probe.R), builds a scaled copy of
# the fixture data (8 instruments, 60 sessions, same gap/terminal/freeze
# pattern) and then evaluates the fixture's own code, taken verbatim from
# terminal_release.R:
#   - the report block and the definitions strategy, exp, num, capture_result,
#     expected_record (by name);
#   - every statement from `params <- list(...)` to
#     `resumed_identity <- restart$identity` (the migrated interruption,
#     summary() readers, rollback checks, equity run_id checks, comparable()
#     and both parity checks);
#   - the else branch of the final `if (accept)`: the oracle comparison with
#     its field-level report, ending in the expected oracle refusal.
# The 504-session economic assertions are not evaluated (their session
# indices do not exist at 60 sessions). Installed ledgr, never load_all.
#
# Usage: Rscript smoke_migrated_fixture.R <worktree> <fresh output dir>

args <- commandArgs(TRUE)
repo <- normalizePath(args[[1L]], winslash = "/")
out_dir <- args[[2L]]
if (file.exists(out_dir)) stop("Use a fresh output directory")
dir.create(out_dir, recursive = TRUE)
out_dir <- normalizePath(out_dir, winslash = "/")
.libPaths(c("E:/ledgr-tmp/ws134/lib", .libPaths()))
suppressPackageStartupMessages(library(ledgr))
cat("ledgr", as.character(utils::packageVersion("ledgr")), "from", getNamespaceInfo("ledgr", "path"),
    "; LEDGR_INTERNAL_DEBUG =", Sys.getenv("LEDGR_INTERNAL_DEBUG"), "\n")
script <- file.path(repo, "dev/bench/v0_2_2_long_window_regression")
fixture <- file.path(script, "terminal_release.R")
lines <- readLines(fixture, warn = FALSE)
exprs <- parse(fixture, keep.source = FALSE)

fx <- new.env(parent = globalenv())
fx$repo <- repo
fx$script <- script
fx$out_dir <- out_dir
fx$accept <- FALSE
# Stand-in for the verified build record: the smoke runs an uncommitted tree.
fx$build <- list(commit = paste(system2("git", c("-C", repo, "rev-parse", "HEAD"), stdout = TRUE),
                                "plus uncommitted WS134 edits (smoke)"))
source(file.path(script, "terminal_build.R"), local = fx)
source(file.path(script, "check_terminal_record.R"), local = fx)
source(file.path(script, "helpers.R"), local = fx)
assigned <- function(e) {
  if (is.call(e) && identical(e[[1L]], as.name("<-")) && is.name(e[[2L]])) as.character(e[[2L]]) else ""
}
eval_named <- function(names) {
  for (e in exprs) if (assigned(e) %in% names) eval(e, fx)
  missing <- setdiff(names, ls(fx))
  if (length(missing)) stop("Not found in terminal_release.R: ", paste(missing, collapse = ", "))
}
eval_named(c("report_path", "report_stages", "report", "report_write", "report_set", "report_stage",
             "report_columns", "report_differs", "report_absent", "report_kind", "report_text",
             "report_keys", "report_diff",
             "report_shape", "report_identity"))
fx$report_set("smoke", "LDG-3462 smoke: scaled data, fixture code from terminal_release.R")

# Scaled fixture data (the readiness probe's configuration) ------------------
local(envir = fx, {
  report_stage("snapshot")
  sessions_n <- 60L
  ids <- c("T01", "T02", "T05", "T10", "T15", "T20", "T25", "T30")
  dates <- lwreg_session_dates(sessions_n)
  ts <- as.POSIXct(paste(dates, "21:00:00"), tz = "UTC")
  set.seed(20261005L)
  steps <- matrix(stats::rnorm(sessions_n * length(ids), 3e-4, 0.015), sessions_n)
  close <- round(50 * exp(apply(steps, 2L, cumsum)), 4)
  colnames(close) <- ids
  close[20:30, "T05"] <- NA
  close[35:37, "T30"] <- NA
  close[40:sessions_n, "T10"] <- NA
  close[48:sessions_n, "T15"] <- NA
  close[51:sessions_n, "T20"] <- NA
  close[55:sessions_n, "T25"] <- NA
  terminal_at <- c(T10 = 46L, T15 = 48L, T20 = 52L)
  terminal_label <- c(T10 = "bankruptcy", T15 = "acquisition", T20 = "merger")
  keep <- !is.na(as.vector(close))
  bars <- data.frame(ts_utc = rep(ts, times = length(ids)), instrument_id = rep(ids, each = sessions_n),
                     open = as.vector(close), high = as.vector(close) * 1.005, low = as.vector(close) * 0.995,
                     close = as.vector(close), volume = 1e5, stringsAsFactors = FALSE)[keep, , drop = FALSE]
  civil <- seq(dates[[1L]], dates[[sessions_n]], by = "day")
  is_open <- civil %in% dates
  sessions <- data.frame(session_date = civil, status = ifelse(is_open, "open", "closed"),
                         session_open = ifelse(is_open, "14:30:00", NA_character_),
                         session_close = ifelse(is_open, "21:00:00", NA_character_),
                         knowledge_time = as.POSIXct(dates[[1L]], tz = "UTC") - 86400, stringsAsFactors = FALSE)
  lifetime <- data.frame(instrument_id = names(terminal_at), effective_from = ts[terminal_at],
                         knowledge_time = ts[terminal_at] - 1, assertion = "known_inactive",
                         terminal_event = unname(terminal_label[names(terminal_at)]), stringsAsFactors = FALSE)
  snapshot <- ledgr_snapshot_from_df(
    bars, instruments_df = data.frame(instrument_id = ids),
    facts = ledgr_facts(ledgr_facts_sessions(sessions, "SYNTH", timezone = "UTC"), ledgr_facts_lifetime(lifetime)),
    db_path = file.path(out_dir, "terminal.duckdb"), snapshot_id = "terminal-release-v1",
    price_basis = "split_adjusted")
  report_set("snapshot", lwreg_snapshot_info(snapshot))
  rebalance_at <- lwreg_utc_token(ts[seq(1L, sessions_n, by = 7L)])
  interrupt_at <- lwreg_utc_token(ts[[25L]]) # T05 is frozen here
})

# The fixture's own code -----------------------------------------------------
eval_named(c("strategy", "exp", "num", "capture_result"))
cat("migrated strategy admitted: experiment class", class(fx$exp)[[1L]], "\n")
from <- grep("^params <- list\\(rebalance_at = rebalance_at, interrupt_at = interrupt_at\\)$", lines)
to <- grep("^resumed_identity <- restart\\$identity$", lines)
stopifnot(length(from) == 1L, length(to) == 1L, from < to)
cat("evaluating terminal_release.R lines", from, "to", to, "verbatim\n")
for (e in parse(text = lines[from:to], keep.source = FALSE)) eval(e, fx)
local(envir = fx, {
  report_stage("assertions")
  report_set("assertions", list(smoke = "504-session economic assertions not evaluated at 60 sessions"))
  failures <- character()
  report_stage("record_written")
})
eval_named("expected_record")
local(envir = fx, {
  record_path <- file.path(out_dir, "terminal_release.json")
  jsonlite::write_json(expected_record, record_path, auto_unbox = TRUE, pretty = TRUE, null = "null", digits = NA)
  saved <- jsonlite::read_json(record_path)
  report_stage("provenance_recheck")
  expected_path <- file.path(script, terminal_pin)
})
final <- Filter(function(e) is.call(e) && identical(e[[1L]], as.name("if")) && identical(e[[2L]], as.name("accept")),
                as.list(exprs))
final <- final[[length(final)]]
cat("evaluating the else branch of the final `if (accept)` (oracle comparison)\n")
outcome <- tryCatch({
  eval(final[[4L]], fx)
  "no refusal"
}, error = function(e) paste("refused:", conditionMessage(e)))
cat("oracle comparison outcome:", outcome, "\n")
ledgr_snapshot_close(fx$snapshot)

report <- jsonlite::read_json(file.path(out_dir, "terminal_diagnostic.json"))
cat("\nterminal_diagnostic.json\n")
cat("completed:", report$completed, "\n")
cat("stages:", paste(names(report$stages), unlist(report$stages), sep = "=", collapse = ", "), "\n")
cat("interrupted_attempt:", jsonlite::toJSON(report$interrupted_attempt, auto_unbox = TRUE), "\n")
cat("rollback_rows:", jsonlite::toJSON(report$rollback_rows, auto_unbox = TRUE), "\n")
cat("equity_run_ids:", jsonlite::toJSON(report$equity_run_ids, auto_unbox = TRUE), "\n")
cat("reopen_parity:", jsonlite::toJSON(report$reopen_parity, auto_unbox = TRUE), "\n")
cat("straight_retry_parity:", jsonlite::toJSON(report$straight_retry_parity, auto_unbox = TRUE), "\n")
cat("raw_schema$equity:", jsonlite::toJSON(report$raw_schema$equity, auto_unbox = TRUE), "\n")
cat("raw_schema$pin:", report$raw_schema$pin, "\n")
cat("comparison$difference_count:", report$comparison$difference_count, "\n")
cat("comparison$payload_schema$identical:", report$comparison$payload_schema$identical, "\n")
cat("rollback_rows$diagnostics:", report$rollback_rows$diagnostics, "\n")
cat("comparison$identity_fields:\n")
idt <- do.call(rbind, lapply(report$comparison$identity_fields, as.data.frame))
idt$pin <- substr(idt$pin, 1L, 12L)
idt$observed <- substr(idt$observed, 1L, 12L)
print(idt, right = FALSE)
cat("comparison$snapshot$arm_roots equal to observed root:",
    all(unlist(report$comparison$snapshot$arm_roots) == report$comparison$snapshot$observed$snapshot_hash), "\n")
cat("final_failures:", unlist(report$final_failures), "\n")
diff_csv <- utils::read.csv(file.path(out_dir, "terminal_diff.csv"), colClasses = "character")
cat("terminal_diff.csv rows:", nrow(diff_csv), "; first paths:", paste(utils::head(diff_csv$path, 5L), collapse = ", "), "\n")
ok <- identical(outcome, "refused: Terminal record differs from its oracle") && isTRUE(report$completed) &&
  # The build, product-tree and loaded-build stages need a committed build
  # and are not run here; every stage from the snapshot on must complete.
  all(unlist(report$stages)[-(1:3)] == "completed") && isTRUE(report$reopen_parity$identical) &&
  isTRUE(report$straight_retry_parity$identical) && nrow(diff_csv) == report$comparison$difference_count
cat(if (ok) "SMOKE_REACHED_ORACLE_COMPARISON" else "SMOKE_FAIL", "\n")
quit(save = "no", status = if (ok) 0L else 1L)
