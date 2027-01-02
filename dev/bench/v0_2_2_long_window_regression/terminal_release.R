# Release-only terminal-outcome and freeze fixture (LDG-2961).
#
# A vendor-neutral two-year availability run crosses a freeze that resumes,
# a labeled terminal reached while frozen (default write-off), a declared
# last_mark terminal, a default last_permissible terminal, a short stale gap
# and a holding still frozen at the end. The same run is executed straight
# and interrupted then restarted, and reopened. Its normalized outputs must
# match each other, independent oracles from the fixture bars and ledger, and
# the checked-in record. Only run_release.R --release reaches this script.
#
# Usage: run_release.R --release terminal <repo> <out_dir> [--accept | --review-pending]

args <- commandArgs(TRUE)
if (!length(args) || !identical(args[[1L]], "--release")) {
  stop("Release-only cases require the explicit --release flag.")
}
args <- args[-1L]
accept <- "--accept" %in% args
review_pending <- "--review-pending" %in% args
args <- args[!args %in% c("--accept", "--review-pending")]
if (length(args) != 2L || (accept && review_pending)) {
  stop("Usage: terminal_release.R --release <repo> <out_dir> [--accept | --review-pending]")
}
repo <- normalizePath(args[[1L]], winslash = "/")
out_dir <- normalizePath(args[[2L]], winslash = "/", mustWork = TRUE)
script <- dirname(normalizePath(sub("^--file=", "", grep(
  "^--file=", commandArgs(FALSE), value = TRUE
)[[1L]]), winslash = "/"))

# Diagnostic report (LDG-3462) --------------------------------------------
# terminal_diagnostic.json in out_dir is rewritten at every stage. Stages
# run in order. A "completed" stage ran to its end without a refusal; its
# assertion or comparison outcomes are in their own fields. When
# `completed` is false, the stage still "entered" is where the run stopped
# and later stages are "unreached". The oracle comparison writes its
# field-level evidence (also terminal_diff.csv) before any equality refusal.
report_path <- file.path(out_dir, "terminal_diagnostic.json")
report_stages <- c(
  "build_provenance", "product_tree", "loaded_build", "snapshot", "straight_run",
  "reopen_parity", "interrupted_attempt", "rollback", "retry_run", "retry_identity",
  "equity_run_ids", "straight_retry_parity", "assertions", "record_written",
  "provenance_recheck", "oracle_comparison"
)
report <- list(
  completed = FALSE, accept = accept, command = commandArgs(FALSE),
  stages = as.list(stats::setNames(rep("unreached", length(report_stages)), report_stages))
)
report_write <- function() {
  jsonlite::write_json(report, report_path, auto_unbox = TRUE, pretty = TRUE,
                       null = "null", digits = NA)
}
report_set <- function(name, value) {
  report[[name]] <<- value
  report_write()
}
report_stage <- function(name) {
  entered <- vapply(report$stages, identical, logical(1L), "entered")
  report$stages[entered] <<- "completed"
  if (!is.null(name)) report$stages[[name]] <<- "entered"
  report_write()
}
report_columns <- function(x) lapply(x, function(v) paste(class(v), collapse = "/"))
report_differs <- function(a, b) as.list(names(a)[!mapply(identical, a, b[names(a)])])
# A JSON-pointer path ("~" and "/" escaped as in rebaseline.csv) per
# difference, with 1-based array positions as in R. Kinds are absent, null,
# object, array or the R type of a leaf. A row at an object's own path gives
# both ordered key lists when the shared keys are reordered. Leaf values are
# prefixed with their kinds when the kinds differ, and fall back to exact
# deparsed values when their text would otherwise read the same.
report_absent <- structure(list(), class = "report_absent")
report_kind <- function(x) {
  if (inherits(x, "report_absent")) return("absent")
  if (is.null(x)) return("null")
  if (is.list(x)) return(if (is.null(names(x))) "array" else "object")
  typeof(x)
}
report_text <- function(x) {
  if (inherits(x, "report_absent")) return("<absent>")
  if (is.null(x)) return("null")
  if (is.list(x)) return(as.character(jsonlite::toJSON(x, auto_unbox = TRUE, null = "null", digits = NA)))
  paste(as.character(x), collapse = ",")
}
report_keys <- function(x) paste("keys:", jsonlite::toJSON(names(x)))
report_diff <- function(pin, observed, path = "") {
  if (identical(pin, observed)) return(NULL)
  kind <- c(report_kind(pin), report_kind(observed))
  if (kind[[1L]] == kind[[2L]] && kind[[1L]] %in% c("object", "array")) {
    rows <- list()
    if (kind[[1L]] == "object") {
      keys <- union(names(pin), names(observed))
      if (!identical(intersect(names(pin), names(observed)), intersect(names(observed), names(pin)))) {
        rows <- list(data.frame(path = path, pin = report_keys(pin), observed = report_keys(observed),
                                stringsAsFactors = FALSE))
      }
    } else {
      keys <- seq_len(max(length(pin), length(observed)))
    }
    pick <- function(x, k) {
      present <- if (is.character(k)) k %in% names(x) else k <= length(x)
      if (present) x[[k]] else report_absent
    }
    children <- lapply(keys, function(k) {
      key <- gsub("/", "~1", gsub("~", "~0", as.character(k), fixed = TRUE), fixed = TRUE)
      report_diff(pick(pin, k), pick(observed, k), paste0(path, "/", key))
    })
    return(do.call(rbind, c(rows, children)))
  }
  old <- report_text(pin)
  new <- report_text(observed)
  if (kind[[1L]] != kind[[2L]]) {
    old <- paste0(kind[[1L]], ": ", old)
    new <- paste0(kind[[2L]], ": ", new)
  } else if (identical(old, new)) {
    old <- paste0(kind[[1L]], ": ", paste(deparse(pin, control = "digits17"), collapse = ""))
    new <- paste0(kind[[2L]], ": ", paste(deparse(observed, control = "digits17"), collapse = ""))
  }
  data.frame(path = path, pin = old, observed = new, stringsAsFactors = FALSE)
}
# Recursive shape: container kind with ordered keys or positions, leaf types.
report_shape <- function(x) {
  kind <- report_kind(x)
  if (kind == "object") return(list(kind = kind, keys = lapply(x, report_shape)))
  if (kind == "array") return(list(kind = kind, items = lapply(x, report_shape)))
  list(kind = kind, length = length(x))
}
# Old and observed values at the identity fields the strategy edit moves.
report_identity <- function(pin, observed) {
  arms <- c("straight", "reopened", "interrupted", "resumed")
  do.call(rbind, lapply(arms, function(arm) do.call(rbind, lapply(
    c("strategy_source_hash", "config_hash"), function(field) {
      old <- report_text(pin[[arm]][[field]])
      new <- report_text(observed[[arm]][[field]])
      data.frame(arm = arm, field = field, pin = old, observed = new, equal = identical(old, new),
                 stringsAsFactors = FALSE)
    }))))
}
source(file.path(script, "terminal_build.R"), local = TRUE)
terminal_outside(repo, out_dir)
report_stage("build_provenance")
report_set("pin_blob_start", terminal_git(repo, "hash-object", file.path(script, terminal_pin)))
build <- terminal_verify_build(repo, script, out_dir)
source(file.path(script, "check_terminal_record.R"), local = TRUE)
source(file.path(script, "helpers.R"), local = TRUE)
if (accept) invisible(terminal_update_target(repo, script))
report_stage("product_tree")
product_tree_status <- lwreg_product_tree_status(repo)
if (nzchar(product_tree_status)) {
  stop("Product tree is dirty:\n", product_tree_status)
}
report_stage("loaded_build")
suppressMessages(pkgload::load_all(repo, quiet = TRUE, compile = FALSE))
dll <- terminal_path(getLoadedDLLs()[["ledgr"]][["path"]])
stopifnot(identical(terminal_sha(dll), terminal_sha(build$library)))
expected_path <- file.path(script, terminal_pin)
report_set("environment", list(
  commit = build$commit, r_version = R.version.string, platform = R.version$platform,
  packages = lapply(stats::setNames(nm = sort(loadedNamespaces())), function(p) as.character(getNamespaceVersion(p)))
))
report_stage("snapshot")

# Fixture -------------------------------------------------------------------

sessions_n <- 504L
ids <- sprintf("T%02d", seq_len(30L))
dates <- lwreg_session_dates(sessions_n)
ts <- as.POSIXct(paste(dates, "21:00:00"), tz = "UTC")
set.seed(20261005L)
steps <- matrix(stats::rnorm(sessions_n * length(ids), 3e-4, 0.015), sessions_n)
close <- round(50 * exp(apply(steps, 2L, cumsum)), 4)
colnames(close) <- ids
# Gaps and ends, by session index. max_sessions = 3, so a holding freezes
# from the fourth missing session.
close[120:160, "T05"] <- NA # freezes on 123, resumes on 161
close[200:202, "T30"] <- NA # stale only
close[251:sessions_n, "T10"] <- NA # frozen from 254; bankruptcy on 280
close[301:sessions_n, "T15"] <- NA # acquisition on 301, declared last_mark
close[331:sessions_n, "T20"] <- NA # merger on 332, default last_permissible
close[481:sessions_n, "T25"] <- NA # frozen from 484 to the end
terminal_at <- c(T10 = 280L, T15 = 301L, T20 = 332L)
terminal_label <- c(T10 = "bankruptcy", T15 = "acquisition", T20 = "merger")

work <- tempfile("ledgr-terminal-release-")
dir.create(work)
db_path <- file.path(work, "terminal.duckdb")
keep <- !is.na(as.vector(close))
bars <- data.frame(
  ts_utc = rep(ts, times = length(ids)),
  instrument_id = rep(ids, each = sessions_n),
  open = as.vector(close),
  high = as.vector(close) * 1.005,
  low = as.vector(close) * 0.995,
  close = as.vector(close),
  volume = 1e5,
  stringsAsFactors = FALSE
)[keep, , drop = FALSE]
civil <- seq(dates[[1L]], dates[[sessions_n]], by = "day")
is_open <- civil %in% dates
sessions <- data.frame(
  session_date = civil,
  status = ifelse(is_open, "open", "closed"),
  session_open = ifelse(is_open, "14:30:00", NA_character_),
  session_close = ifelse(is_open, "21:00:00", NA_character_),
  knowledge_time = as.POSIXct(dates[[1L]], tz = "UTC") - 86400,
  stringsAsFactors = FALSE
)
lifetime <- data.frame(
  instrument_id = names(terminal_at),
  effective_from = ts[terminal_at],
  knowledge_time = ts[terminal_at] - 1,
  assertion = "known_inactive",
  terminal_event = unname(terminal_label[names(terminal_at)]),
  stringsAsFactors = FALSE
)
snapshot <- ledgr_snapshot_from_df(
  bars,
  instruments_df = data.frame(instrument_id = ids),
  facts = ledgr_facts(
    ledgr_facts_sessions(sessions, "SYNTH", timezone = "UTC"),
    ledgr_facts_lifetime(lifetime)
  ),
  db_path = db_path,
  snapshot_id = "terminal-release-v1",
  price_basis = "split_adjusted"
)
on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
report_set("snapshot", lwreg_snapshot_info(snapshot))

rebalance_at <- lwreg_utc_token(ts[seq(1L, sessions_n, by = 21L)])
interrupt_at <- lwreg_utc_token(ts[[140L]]) # T05 is frozen here
strategy <- function(ctx, params) {
  if (isTRUE(params$interrupt) && !is.null(findRestart("ledgr.probe.interrupt")) && identical(ctx$ts_utc, params$interrupt_at)) {
    rlang::interrupt()
  }
  if (!ctx$ts_utc %in% params$rebalance_at) return(ctx$hold())
  # Weight only eligible IDs with a current close; a stale mark may be
  # priced without being a sizing close.
  current <- ctx$buyable & is.finite(ctx$close)
  eligible <- ctx$universe[current]
  if (!length(eligible)) return(ctx$hold())
  weights <- stats::setNames(rep(1 / length(eligible), length(eligible)), eligible)
  ledgr_target_rebalance(ctx, weights = weights, invest_fraction = 0.98, capital_base = "remaining_equity")
}
exp <- ledgr_experiment(
  snapshot,
  strategy,
  opening = ledgr_opening(cash = 1e6),
  valuation_policy = ledgr_valuation_stale(3),
  corporate_action_policy = ledgr_corporate_actions(
    held_terminal_position = c(acquisition = "last_mark", default = "last_permissible")
  ),
  cost_model = ledgr_cost_zero()
)

# Normalized outputs -------------------------------------------------------

num <- function(x) sprintf("%.12g", as.numeric(x))
# Capture the public rows before grouping diagnostics or formatting prices.
capture_result <- function(bt) {
  on.exit(close(bt))
  valuation <- summary(bt, what = "valuation")
  corporate <- summary(bt, what = "actions")
  info <- ledgr_run_info(snapshot, bt$run_id)
  stopifnot(identical(info$status, "DONE"))
  list(
    identity = lwreg_run_native_identity(snapshot, bt),
    events = as.data.frame(ledgr_results(bt, "ledger")),
    equity = as.data.frame(tibble::as_tibble(bt, what = "equity")),
    diagnostics = as.data.frame(tibble::as_tibble(bt, what = "diagnostics")),
    valuation = valuation, outcomes = corporate$terminal_outcomes,
    warning = ledgr:::ledgr_result_assumption_warning(valuation, corporate),
    status = info$status, stop_reason = info$stop_reason
  )
}

params <- list(rebalance_at = rebalance_at, interrupt_at = interrupt_at)
report_stage("straight_run")
raw <- capture_result(ledgr_run(exp, params = c(params, interrupt = FALSE),
                                run_id = "terminal-straight"))
report_set("straight_identity", raw$identity)
report_set("raw_schema", list(
  source = paste("observed at commit", build$commit),
  pin = "unavailable: expected.json records only normalized outputs, and no historical raw schema is recorded",
  ledger = report_columns(raw$events), equity = report_columns(raw$equity),
  diagnostics = report_columns(raw$diagnostics), outcomes = report_columns(raw$outcomes),
  valuation = lapply(unclass(raw$valuation), function(v) sprintf("%s[%d]", typeof(v), length(v)))
))
report_stage("reopen_parity")
again <- capture_result(ledgr_run_open(snapshot, "terminal-straight"))
report_set("reopen_parity", list(identical = identical(raw, again), differing = report_differs(raw, again)))
stopifnot(identical(raw, again))

# Only the fault is invocation-scoped. The retry has the same ID and params.
report_stage("interrupted_attempt")
retry_id <- "terminal-resumed"
retry <- function() ledgr_run(exp, params = c(params, interrupt = TRUE), run_id = retry_id)
first <- withRestarts(tryCatch(retry(), interrupt = identity),
                      ledgr.probe.interrupt = identity)
stopifnot(inherits(first, "interrupt"))
failed <- ledgr_run_info(snapshot, retry_id)
report_set("interrupted_attempt", list(status = failed$status, error_msg = failed$error_msg,
                                     completion_evidence_available = failed$completion_evidence_available))
stopifnot(identical(failed$status, "FAILED"),
          identical(failed$error_msg, "Run interrupted before completion."),
          identical(failed$completion_evidence_available, FALSE))
report_stage("rollback")
interrupted_identity <- lwreg_run_native_identity(snapshot, failed)
report_set("interrupted_identity", interrupted_identity)
con <- ledgr:::ledgr_snapshot_connection(snapshot)$con
# Registration creates a valid empty diagnostic trace even after rollback.
diagnostic_rows <- nrow(ledgr:::ledgr_diagnostic_decode(con, retry_id))
report_set("rollback_rows", list(diagnostics = diagnostic_rows))
stopifnot(diagnostic_rows == 0L)
for (table_name in c("ledger_events", "equity_curve", "run_completion")) {
  count <- DBI::dbGetQuery(con, paste("SELECT COUNT(*) AS n FROM", table_name,
                                      "WHERE run_id = ?"), params = list(retry_id))
  report_set("rollback_rows", c(report$rollback_rows, stats::setNames(list(count$n), table_name)))
  if (count$n != 0) stop("Partial output after interruption in ", table_name)
}
cat("Interrupt at", interrupt_at, failed$status, failed$error_msg, "No partial output.\n")
report_stage("retry_run")
restart <- capture_result(retry())
report_set("resumed_identity", restart$identity)
report_stage("retry_identity")
stopifnot(identical(restart$identity, interrupted_identity),
          identical(restart$identity$run_id, retry_id),
          identical(raw$identity$run_id, "terminal-straight"))
# The equity reader carries run_id (LDG-3436): check it on each arm, then
# drop it for cross-run parity.
report_stage("equity_run_ids")
equity_ids <- list(straight = unique(raw$equity$run_id), reopened = unique(again$equity$run_id),
                   resumed = unique(restart$equity$run_id))
report_set("equity_run_ids", equity_ids)
stopifnot(identical(equity_ids$straight, "terminal-straight"),
          identical(equity_ids$reopened, "terminal-straight"),
          identical(equity_ids$resumed, retry_id))
comparable <- function(x) {
  x$identity <- NULL
  x$events$event_id <- x$events$run_id <- x$diagnostics$run_id <- NULL
  x$equity$run_id <- NULL
  x
}
report_stage("straight_retry_parity")
report_set("straight_retry_parity", list(identical = identical(comparable(raw), comparable(restart)),
                                       differing = report_differs(comparable(raw), comparable(restart))))
stopifnot(identical(comparable(raw), comparable(restart)))
cat("Exact reopen and restart:", nrow(raw$events), "events,", nrow(raw$equity),
    "equity rows,", nrow(raw$diagnostics), "diagnostics.\n")

normalize <- function(info) {
  events <- info$events
  equity <- info$equity
  diagnostics <- info$diagnostics
  valuation <- info$valuation
  outcomes <- info$outcomes
  diag_key <- paste(diagnostics$stage, diagnostics$outcome, diagnostics$reason_code, sep = "/")
  diag_counts <- table(diag_key)
  list(
    status = info$status,
    stop_reason = info$stop_reason %||% NA_character_,
    events = paste(
      events$event_type, events$instrument_id, events$side,
      lwreg_utc_token(events$ts_utc), num(events$qty), num(events$price),
      sep = "|"
    ),
    equity_rows = nrow(equity),
    equity = num(equity$equity),
    diagnostics = stats::setNames(as.list(as.integer(diag_counts)), names(diag_counts)),
    valuation = lapply(unclass(valuation)[c(
      "valuation_state", "stale_instrument_sessions", "frozen_instrument_sessions",
      "frozen_instruments", "longest_freeze_sessions", "max_frozen_gross_value",
      "max_frozen_equity_weight", "frozen_at_end_count", "frozen_at_end_value",
      "frozen_at_end_weight", "total_return", "total_return_if_frozen_worthless"
    )], function(v) if (is.numeric(v)) num(v) else v),
    terminal_outcomes = paste(
      outcomes$instrument_id, outcomes$source, outcomes$terminal_event,
      outcomes$choice, outcomes$assumption_label, num(outcomes$price),
      num(outcomes$quantity), num(outcomes$proceeds), sep = "|"
    ),
    warning = info$warning
  )
}

straight <- normalize(raw)
reopened <- normalize(again)
resumed <- normalize(restart)
straight_identity <- raw$identity
reopened_identity <- again$identity
resumed_identity <- restart$identity

# Checks --------------------------------------------------------------------

report_stage("assertions")
failures <- character()
assertions <- list()
check <- function(ok, label) {
  assertions[[label]] <<- isTRUE(ok)
  if (!isTRUE(ok)) failures <<- c(failures, label)
}
check(identical(reopened, straight), "reopened outputs differ from the straight run")
check(identical(resumed, straight), "resumed outputs differ from the straight run")
check(identical(reopened_identity, straight_identity),
      "reopened native identity differs from the straight run")
check(identical(resumed_identity, interrupted_identity),
      "resumed native identity differs from the interrupted run")

# Independent oracles from the fixture bars and the ledger.
events <- do.call(rbind, strsplit(straight$events, "|", fixed = TRUE))
events <- data.frame(
  type = events[, 1L], id = events[, 2L], side = events[, 3L], ts = events[, 4L],
  qty = as.numeric(events[, 5L]), price = as.numeric(events[, 6L]),
  stringsAsFactors = FALSE
)
position <- function(id) {
  rows <- events[events$id == id & events$type %in% c("FILL", "DISPOSITION"), , drop = FALSE]
  sum(ifelse(rows$side %in% "BUY", 1, -1) * abs(rows$qty))
}
dispositions <- events[events$type == "DISPOSITION", , drop = FALSE]
check(identical(dispositions$id, c("T10", "T15", "T20")), "dispositions are not T10, T15, T20 in order")
check(identical(dispositions$ts, lwreg_utc_token(ts[terminal_at])), "dispositions are not at the terminal pulses")
expected_prices <- c(0, close[300L, "T15"], close[330L, "T20"])
check(isTRUE(all.equal(dispositions$price, unname(expected_prices))),
      sprintf("disposition prices %s differ from write-off, last close and permissible close %s",
              paste(dispositions$price, collapse = ","), paste(expected_prices, collapse = ",")))
check(identical(straight$status, "DONE"), "the run did not finish DONE")
check(identical(straight$valuation$valuation_state, "frozen"), "valuation state is not frozen")
check(identical(straight$valuation$frozen_at_end_count, "1"), "frozen-at-end count is not 1")
check(isTRUE(all.equal(
  as.numeric(straight$valuation$frozen_at_end_value),
  position("T25") * unname(close[480L, "T25"])
)), "frozen-at-end value differs from the T25 position times its last close")
# T05 misses sessions 120-160; ages 1-3 are permissible, so it is frozen
# on sessions 123-160.
check(identical(straight$valuation$longest_freeze_sessions, "38"),
      "longest freeze is not the 38-session T05 freeze")
check(identical(straight$valuation$frozen_instrument_sessions, "85"),
      "frozen instrument-sessions are not T05 38 + T10 26 + T25 21")
check(any(grepl("default: assumed worthless", straight$terminal_outcomes, fixed = TRUE)),
      "the T10 write-off is not labeled as an assumed default")
check(length(straight$warning) > 0L, "the result warning is missing")

# Independent checks on unformatted quantities, cash and decision clocks.
ledger <- raw$events
eq <- raw$equity
diag_rows <- raw$diagnostics
fills <- ledger[ledger$event_type == "FILL", ]
ends <- ledger[ledger$event_type == "DISPOSITION", ]
held <- function(id, before) {
  sum(fills$position_delta[fills$instrument_id == id & fills$ts_utc < ts[[before]]])
}
units <- unname(mapply(held, names(terminal_at), terminal_at))
check(all(units > 0) && identical(ends$qty, units) &&
        identical(ends$position_delta, -units) &&
        identical(ends$price, unname(expected_prices)) &&
        identical(ends$cash_delta, units * unname(expected_prices)) &&
        identical(raw$outcomes$quantity, units) &&
        identical(raw$outcomes$proceeds, ends$cash_delta), "terminal quantities or proceeds differ")
check(nrow(ledger) == 678L && !anyDuplicated(ledger$event_id) &&
        all(ledger$event_seq == seq_len(nrow(ledger))) &&
        !anyDuplicated(ledger[c("instrument_id", "ts_utc")]), "missing or repeated postings")
check(identical(lwreg_utc_token(eq$ts_utc), lwreg_utc_token(ts)), "equity clock differs")
check(identical(raw$valuation$frozen_at_end_value,
                held("T25", sessions_n) * unname(close[480L, "T25"])), "wrong frozen value")
check(any(grepl("T10 .*default: assumed worthless", raw$warning)), "missing T10 warning")
sessions_for <- function(.stage, reason, id) {
  keep <- with(diag_rows, stage == .stage & reason_code %in% reason & instrument_id %in% id)
  match(diag_rows$ts_utc[keep], ts)
}
check(identical(sessions_for("decision", "valuation_frozen", "T05"), 123:160) &&
        identical(sessions_for("valuation", "valuation_freeze_exited", "T05"), 161L) &&
        is.finite(close[161L, "T05"]), "T05 freeze or recovery differs")
check(identical(sessions_for("risk", "stale_mark_pass_through", "T30"), 200:202) &&
        !length(sessions_for("decision", "valuation_frozen", "T30")), "T30 gap differs")
check(identical(sessions_for("decision", "valuation_frozen", "T10"), 254:279) &&
        identical(sessions_for("decision", "valuation_frozen", "T25"), 484:504),
      "wrong frozen sessions at write-off or end")
check(identical(sessions_for("sizing", "sizing_liquidation", "T10"), 253L) &&
        identical(sessions_for("execution", "execution_bar_missing", "T10"), 253L) &&
        sum(diag_rows$reason_code %in% "insufficient_cash") == 6L, "wrong execution refusals")

# On 127 T05 is restricted. On 253 T10 is still buyable but has no sizing close.
for (i in c(1L, 127L)) {
  eligible <- if (i == 1L) ids else setdiff(ids, "T05")
  reserved <- if (i == 1L) 0 else held("T05", i) * close[119L, "T05"]
  budget <- (eq$equity[[i]] - reserved) * 0.98
  targets <- floor(budget / length(eligible) / close[i, eligible])
  sizing <- diag_rows[diag_rows$ts_utc == ts[[i]] & diag_rows$stage == "sizing", ]
  check(setequal(sizing$instrument_id, eligible) && nrow(sizing) == length(eligible) &&
          identical(sizing$quantity, unname(targets[sizing$instrument_id])),
        paste("wrong sizing at session", i))
  cat("Session", i, "eligible", length(eligible), "reserved", num(reserved),
      "budget", num(budget), "T01 units", targets[["T01"]], "\n")
}
open_at <- as.POSIXct(paste(dates, "14:30:00"), tz = "UTC")
check(all(fills$ts_utc %in% open_at[seq(2L, sessions_n, by = 21L)]), "fill outside next open")
report_set("assertions", assertions)

report_stage("record_written")
expected_record <- list(
  snapshot = lwreg_snapshot_info(snapshot),
  native_identities = list(
    straight = straight_identity,
    reopened = reopened_identity,
    interrupted = interrupted_identity,
    resumed = resumed_identity
  ),
  outputs = straight
)
record <- c(list(
  commit = lwreg_git_commit(repo), checkout = repo,
  package_version = as.character(utils::packageVersion("ledgr")),
  loaded_version = as.character(getNamespaceVersion("ledgr")),
  loaded_library = dll, loaded_sha256 = terminal_sha(dll)
), expected_record)
record_path <- file.path(out_dir, "terminal_release.json")
jsonlite::write_json(record, record_path, auto_unbox = TRUE, pretty = TRUE,
                     null = "null", digits = NA)
saved <- jsonlite::read_json(record_path)
report_stage("provenance_recheck")
verified <- terminal_verify_build(repo, script, out_dir)
stopifnot(identical(build, verified))
check_provenance(saved, verified)
if (accept) {
  replace_terminal_pin(saved, verified, terminal_update_target(repo, script),
                       expected_path, failures)
  cat("LEDGR_TERMINAL_PIN_UPDATED (rerun on the committed candidate)\n")
} else {
  report_stage("oracle_comparison")
  pin <- terminal_transition_target(repo, script, review_pending)
  differences <- report_diff(terminal_payload(pin), terminal_payload(saved))
  if (is.null(differences)) differences <- data.frame(path = character(), pin = character(), observed = character())
  utils::write.csv(differences, file.path(out_dir, "terminal_diff.csv"), row.names = FALSE)
  pin_shape <- report_shape(terminal_payload(pin))
  saved_shape <- report_shape(terminal_payload(saved))
  report_set("comparison", list(
    pin = expected_path, pin_commit_blob = terminal_git(repo, "rev-parse", paste0("HEAD:", terminal_dir, "/", terminal_pin)),
    transition_acceptance = if (review_pending) "pending" else "accepted",
    identity_fields = report_identity(pin$native_identities, saved$native_identities),
    snapshot = list(pin = pin$snapshot, observed = saved$snapshot,
                    arm_roots = lapply(saved$native_identities, `[[`, "snapshot_hash")),
    payload_schema = list(identical = identical(pin_shape, saved_shape),
                          differences = report_diff(pin_shape, saved_shape), observed = saved_shape),
    difference_count = nrow(differences), differences = differences
  ))
  failures <- c(failures, check_terminal(saved, pin))
  report_set("final_failures", as.list(failures))
  report_set("pin_blob_end", terminal_git(repo, "hash-object", expected_path))
  report$completed <- TRUE
  report_stage(NULL)
  if (length(failures)) stop(paste(failures, collapse = "\n"))
  if (review_pending) {
    cat("LDG-3463 PENDING: child comparison matches (review only)\n")
    quit(status = 2L)
  }
  cat("LEDGR_TERMINAL_RELEASE_OK events=", length(straight$events),
      " dispositions=", nrow(dispositions), "\n", sep = "")
}
