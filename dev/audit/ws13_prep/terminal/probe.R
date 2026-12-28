# WS13 readiness probe: are summary(bt, what = "valuation") and
# summary(bt, what = "actions") field-equivalent to the two exports that
# Cut 58 (LDG-3429, 29152b8c) retired, for exactly what the terminal release
# fixture consumes? Also checks every other name the fixture reaches.
#
# A scaled-down copy of dev/bench/v0_2_2_long_window_regression/terminal_release.R
# (8 instruments, 60 sessions, same gap/terminal/freeze pattern, same strategy
# and policies). The old functions are read from git at 29152b8c^ and evaluated
# inside the installed ledgr namespace, so old and new run on the same product
# and the same handle. Nothing is written outside a temporary directory and
# this folder. The 504-session fixture, its expected.json and README are not
# touched.
#
# Usage: Rscript probe.R <ledgr git checkout> <output dir> <library holding the
#   installed release build>
# Recorded run: the WS11b installed library (ledgr 0.3.0, product equal to
# release/v0.3.0 at 4168ab82), R 4.6.1 on Windows, 2026-12-28; output in
# probe_output.md.

args <- commandArgs(TRUE)
stopifnot(length(args) == 3L)
repo <- args[[1L]]
out_dir <- args[[2L]]
.libPaths(c(args[[3L]], .libPaths()))
suppressPackageStartupMessages(library(ledgr))
ns <- asNamespace("ledgr")

lines <- character()
say <- function(...) {
  x <- paste0(...)
  lines <<- c(lines, x)
  cat(x, "\n", sep = "")
}
git <- function(...) system2("git", c("-C", repo, ...), stdout = TRUE)

say("# Terminal-fixture migration probe")
say("ledgr ", as.character(utils::packageVersion("ledgr")), "; R ", R.version$major, ".", R.version$minor)
say("release tip: ", git("rev-parse", "--short", "origin/release/v0.3.0"))
say("")

# 1. Names the fixture reaches -----------------------------------------------
say("## 1. Names the fixture and its helpers call")
exports <- getNamespaceExports("ledgr")
public <- c("ledgr_snapshot_from_df", "ledgr_facts", "ledgr_facts_sessions", "ledgr_facts_lifetime",
            "ledgr_snapshot_close", "ledgr_target_rebalance", "ledgr_experiment", "ledgr_opening",
            "ledgr_valuation_stale", "ledgr_corporate_actions", "ledgr_cost_zero", "ledgr_run_info",
            "ledgr_results", "ledgr_run", "ledgr_run_open", "ledgr_snapshot_info",
            "ledgr_valuation_summary", "ledgr_corporate_action_summary")
internal <- c("ledgr_result_assumption_warning", "ledgr_snapshot_connection", "ledgr_diagnostic_decode",
              "ledgr_backtest_valuation", "ledgr_backtest_corporate_actions")
for (n in public) say("- ", n, ": exported=", n %in% exports, " defined=", exists(n, envir = ns, inherits = FALSE))
for (n in internal) say("- ", n, " (internal): defined=", exists(n, envir = ns, inherits = FALSE))
say("- ledgr_target_rebalance formals: ", paste(names(formals(ledgr::ledgr_target_rebalance)), collapse = ", "))
say("")

# 2. Old producers from git, evaluated in the installed namespace -----------
old_def <- function(spec, name) {
  exprs <- parse(text = git("show", spec), keep.source = FALSE)
  hit <- Filter(function(e) is.call(e) && identical(e[[1L]], as.name("<-")) &&
                  identical(e[[2L]], as.name(name)), as.list(exprs))
  stopifnot(length(hit) == 1L)
  env <- new.env(parent = ns)
  eval(hit[[1L]], env)
  get(name, envir = env)
}
base <- "29152b8c^"
old_val <- old_def(paste0(base, ":R/valuation-summary.R"), "ledgr_valuation_summary")
old_ca <- old_def(paste0(base, ":R/corporate-action-results.R"), "ledgr_corporate_action_summary")
new_val <- get("ledgr_backtest_valuation", envir = ns)
new_ca <- get("ledgr_backtest_corporate_actions", envir = ns)
same_fun <- function(a, b) identical(deparse(formals(a)), deparse(formals(b))) &&
  identical(deparse(body(a)), deparse(body(b)))
say("## 2. Producer source")
say("- ledgr_valuation_summary at ", base, " vs installed ledgr_backtest_valuation: formals and body identical = ",
    same_fun(old_val, new_val))
say("- ledgr_corporate_action_summary at ", base, " vs installed ledgr_backtest_corporate_actions: formals and body identical = ",
    same_fun(old_ca, new_ca))
say("")

# 3. Scaled fixture -----------------------------------------------------------
lwreg_utc_token <- function(x) format(as.POSIXct(x, tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
session_dates <- function(n) {
  first <- as.Date("1998-01-05")
  civil <- seq(first, by = "day", length.out = ceiling(n * 7 / 5) + 14L)
  civil[as.POSIXlt(civil)$wday %in% 1:5][seq_len(n)]
}
sessions_n <- 60L
ids <- c("T01", "T02", "T05", "T10", "T15", "T20", "T25", "T30")
dates <- session_dates(sessions_n)
ts <- as.POSIXct(paste(dates, "21:00:00"), tz = "UTC")
set.seed(20261005L)
steps <- matrix(stats::rnorm(sessions_n * length(ids), 3e-4, 0.015), sessions_n)
close <- round(50 * exp(apply(steps, 2L, cumsum)), 4)
colnames(close) <- ids
close[20:30, "T05"] <- NA          # freezes on 23, resumes on 31
close[35:37, "T30"] <- NA          # stale only
close[40:sessions_n, "T10"] <- NA  # frozen from 43; bankruptcy on 46
close[48:sessions_n, "T15"] <- NA  # acquisition on 48, declared last_mark
close[51:sessions_n, "T20"] <- NA  # merger on 52, default last_permissible
close[55:sessions_n, "T25"] <- NA  # frozen from 58 to the end
terminal_at <- c(T10 = 46L, T15 = 48L, T20 = 52L)
terminal_label <- c(T10 = "bankruptcy", T15 = "acquisition", T20 = "merger")

work <- tempfile("ledgr-terminal-probe-")
dir.create(work)
keep <- !is.na(as.vector(close))
bars <- data.frame(ts_utc = rep(ts, times = length(ids)), instrument_id = rep(ids, each = sessions_n),
                   open = as.vector(close), high = as.vector(close) * 1.005, low = as.vector(close) * 0.995,
                   close = as.vector(close), volume = 1e5, stringsAsFactors = FALSE)[keep, , drop = FALSE]
civil <- seq(dates[[1L]], dates[[sessions_n]], by = "day")
is_open <- civil %in% dates
sessions <- data.frame(session_date = civil, status = ifelse(is_open, "open", "closed"),
                       session_open = ifelse(is_open, "14:30:00", NA_character_),
                       session_close = ifelse(is_open, "21:00:00", NA_character_),
                       knowledge_time = as.POSIXct(dates[[1L]], tz = "UTC") - 86400,
                       stringsAsFactors = FALSE)
lifetime <- data.frame(instrument_id = names(terminal_at), effective_from = ts[terminal_at],
                       knowledge_time = ts[terminal_at] - 1, assertion = "known_inactive",
                       terminal_event = unname(terminal_label[names(terminal_at)]), stringsAsFactors = FALSE)
snapshot <- ledgr_snapshot_from_df(
  bars, instruments_df = data.frame(instrument_id = ids),
  facts = ledgr_facts(ledgr_facts_sessions(sessions, "SYNTH", timezone = "UTC"), ledgr_facts_lifetime(lifetime)),
  db_path = file.path(work, "terminal.duckdb"), snapshot_id = "terminal-probe-v1", price_basis = "split_adjusted")
on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

rebalance_at <- lwreg_utc_token(ts[seq(1L, sessions_n, by = 7L)])
interrupt_at <- lwreg_utc_token(ts[[25L]])
# The fixture's strategy as written (terminal_release.R:110-122).
strategy_as_written <- function(ctx, params) {
  if (isTRUE(params$interrupt) && isTRUE(getOption("ledgr.probe.interrupt")) && identical(ctx$ts_utc, params$interrupt_at)) {
    rlang::interrupt()
  }
  if (!ctx$ts_utc %in% params$rebalance_at) return(ctx$hold())
  current <- ctx$buyable & is.finite(ctx$close)
  eligible <- ctx$universe[current]
  if (!length(eligible)) return(ctx$hold())
  weights <- stats::setNames(rep(1 / length(eligible), length(eligible)), eligible)
  ledgr_target_rebalance(ctx, weights = weights, invest_fraction = 0.98, capital_base = "remaining_equity")
}
# Proposed migration: the invocation-scoped fault is a restart, as the suite's
# own interruption tests do (test-persistence-completion-evidence.R:102).
strategy <- function(ctx, params) {
  if (isTRUE(params$interrupt) && !is.null(findRestart("ledgr.probe.interrupt")) && identical(ctx$ts_utc, params$interrupt_at)) {
    rlang::interrupt()
  }
  if (!ctx$ts_utc %in% params$rebalance_at) return(ctx$hold())
  current <- ctx$buyable & is.finite(ctx$close)
  eligible <- ctx$universe[current]
  if (!length(eligible)) return(ctx$hold())
  weights <- stats::setNames(rep(1 / length(eligible), length(eligible)), eligible)
  ledgr_target_rebalance(ctx, weights = weights, invest_fraction = 0.98, capital_base = "remaining_equity")
}
make_exp <- function(fn) ledgr_experiment(snapshot, fn, opening = ledgr_opening(cash = 1e6),
                        valuation_policy = ledgr_valuation_stale(3),
                        corporate_action_policy = ledgr_corporate_actions(
                          held_terminal_position = c(acquisition = "last_mark", default = "last_permissible")),
                        cost_model = ledgr_cost_zero())
refused <- tryCatch(make_exp(strategy_as_written), error = identity)
say("## 3. Fixture flow on the installed release")
say("- strategy as written admitted: ", !inherits(refused, "error"),
    if (inherits(refused, "error")) paste0("; refused with class ", class(refused)[[1L]], ": ",
                                            sub("\n.*", "", conditionMessage(refused))) else "")
exp <- make_exp(strategy)

# 4. Capture old and new on the same handle -----------------------------------
num <- function(x) sprintf("%.12g", as.numeric(x))
val_fields <- c("valuation_state", "stale_instrument_sessions", "frozen_instrument_sessions",
                "frozen_instruments", "longest_freeze_sessions", "max_frozen_gross_value",
                "max_frozen_equity_weight", "frozen_at_end_count", "frozen_at_end_value",
                "frozen_at_end_weight", "total_return", "total_return_if_frozen_worthless")
outcome_cols <- c("instrument_id", "source", "terminal_event", "choice", "assumption_label",
                  "price", "quantity", "proceeds")
normalized <- function(valuation, outcomes, warning) list(
  valuation = lapply(unclass(valuation)[val_fields], function(v) if (is.numeric(v)) num(v) else v),
  terminal_outcomes = paste(outcomes$instrument_id, outcomes$source, outcomes$terminal_event, outcomes$choice,
                            outcomes$assumption_label, num(outcomes$price), num(outcomes$quantity),
                            num(outcomes$proceeds), sep = "|"),
  warning = warning)
compare <- list()
capture_result <- function(bt, label) {
  on.exit(close(bt))
  valuation <- summary(bt, what = "valuation")
  corporate <- summary(bt, what = "actions")
  old_v <- old_val(bt)
  old_c <- old_ca(bt)
  info <- ledgr_run_info(snapshot, bt$run_id)
  stopifnot(identical(info$status, "DONE"))
  warning <- ledgr:::ledgr_result_assumption_warning(valuation, corporate)
  compare[[label]] <<- list(
    valuation_identical = identical(old_v, valuation),
    actions_identical = identical(old_c, corporate),
    warning_identical = identical(ledgr:::ledgr_result_assumption_warning(old_v, old_c), warning),
    normalized_identical = identical(normalized(old_v, old_c$terminal_outcomes, ledgr:::ledgr_result_assumption_warning(old_v, old_c)),
                                     normalized(valuation, corporate$terminal_outcomes, warning)),
    valuation = valuation, corporate = corporate)
  list(
    events = as.data.frame(ledgr_results(bt, "ledger")),
    equity = as.data.frame(tibble::as_tibble(bt, what = "equity")),
    diagnostics = as.data.frame(tibble::as_tibble(bt, what = "diagnostics")),
    valuation = valuation, outcomes = corporate$terminal_outcomes, warning = warning,
    status = info$status, stop_reason = info$stop_reason)
}

params <- list(rebalance_at = rebalance_at, interrupt_at = interrupt_at)
raw <- capture_result(ledgr_run(exp, params = c(params, interrupt = FALSE), run_id = "terminal-straight"), "straight")
again <- capture_result(ledgr_run_open(snapshot, "terminal-straight"), "reopened")
say("- straight and reopened captures identical (fixture line 159): ", identical(raw, again))

retry_id <- "terminal-resumed"
retry <- function() ledgr_run(exp, params = c(params, interrupt = TRUE), run_id = retry_id)
first <- withRestarts(tryCatch(retry(), interrupt = identity), ledgr.probe.interrupt = identity)
failed <- ledgr_run_info(snapshot, retry_id)
say("- interrupt caught: ", inherits(first, "interrupt"), "; status ", failed$status,
    "; error_msg \"", failed$error_msg, "\"; completion_evidence_available ", failed$completion_evidence_available)
con <- ledgr:::ledgr_snapshot_connection(snapshot)$con
say("- diagnostic trace rows after rollback: ", nrow(ledgr:::ledgr_diagnostic_decode(con, retry_id)))
for (table_name in c("ledger_events", "equity_curve", "run_completion")) {
  n <- tryCatch(DBI::dbGetQuery(con, paste("SELECT COUNT(*) AS n FROM", table_name, "WHERE run_id = ?"),
                                params = list(retry_id))$n, error = function(e) paste("ERROR:", conditionMessage(e)))
  say("- partial rows in ", table_name, ": ", n)
}
restart <- capture_result(retry(), "resumed")
comparable_as_written <- function(x) {
  x$identity <- NULL
  x$events$event_id <- x$events$run_id <- x$diagnostics$run_id <- NULL
  x
}
comparable_patched <- function(x) {
  x <- comparable_as_written(x)
  x$equity$run_id <- NULL
  x
}
say("- equity columns: ", paste(names(raw$equity), collapse = ", "))
say("- straight vs resumed, fixture comparable() as written (line 190): ",
    identical(comparable_as_written(raw), comparable_as_written(restart)))
say("- straight vs resumed, comparable() also dropping equity$run_id: ",
    identical(comparable_patched(raw), comparable_patched(restart)))
say("- columns the fixture reads: ledger has ",
    paste(intersect(c("event_type", "instrument_id", "side", "ts_utc", "qty", "price", "position_delta",
                      "cash_delta", "event_id", "event_seq", "run_id"), names(raw$events)), collapse = ", "),
    "; diagnostics has ",
    paste(intersect(c("stage", "outcome", "reason_code", "instrument_id", "ts_utc", "quantity", "run_id"),
                    names(raw$diagnostics)), collapse = ", "))
say("")

# 5. Field-by-field equivalence ---------------------------------------------
say("## 4. Old export against summary(bt, what = ) on the same handle")
for (label in names(compare)) {
  x <- compare[[label]]
  say("- ", label, ": valuation identical ", x$valuation_identical, "; actions identical ", x$actions_identical,
      "; warning identical ", x$warning_identical, "; fixture-normalized fields identical ", x$normalized_identical)
}
v <- compare$straight$valuation
say("")
say("Valuation value: class ", paste(class(v), collapse = "/"), "; ", length(unclass(v)), " fields.")
say("| field the fixture reads | type | length | value |")
say("| --- | --- | --- | --- |")
for (f in val_fields) {
  val <- unclass(v)[[f]]
  say("| ", f, " | ", typeof(val), " | ", length(val), " | ", if (is.numeric(val)) num(val) else paste(val, collapse = ","), " |")
}
o <- compare$straight$corporate$terminal_outcomes
say("")
say("Actions value: class ", paste(class(compare$straight$corporate), collapse = "/"),
    "; terminal_outcomes class ", paste(class(o), collapse = "/"), ", ", nrow(o), " rows.")
say("| column the fixture reads | type |")
say("| --- | --- |")
for (col in outcome_cols) say("| ", col, " | ", if (col %in% names(o)) typeof(o[[col]]) else "MISSING", " |")
say("")
say("Normalized terminal outcomes (straight):")
for (s in normalized(v, o, character())$terminal_outcomes) say("    ", s)
say("Warning lines: ", length(raw$warning))

writeLines(lines, file.path(out_dir, "probe_output.md"), useBytes = TRUE)
