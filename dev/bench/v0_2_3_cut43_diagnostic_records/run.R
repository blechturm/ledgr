# Cut 43 (LDG-3340): runs every proof family on one installed build and writes
# its canonical records (lib.R). The frozen records are this script's output
# on the pinned base build; check.R reruns it on a build and diffs.
#
#   Rscript run.R --lib=<library holding ledgr> --out=<empty dir>
#     [--families=a,b] [--reopen] [--replace] [--base-form] [--rule2] [--stored]
#
# --reopen reads each run from the handle the store gives when the run is
# closed and opened again. --replace first removes this script's earlier
# output from --out. --base-form adds the field map's counts (fieldmap.R),
# which exist only on a store of the base form and are not frozen. --rule2
# adds the counts and anchor checks of the new stored form (storedform.R),
# which exist only on a store of codec rule 2 and are not frozen either.
# Every read goes through an exported reader, except the two that have none:
# the sizing summary (ledgr:::ledgr_run_sizing_summary) and the stored summary
# row (table run_diagnostic_summary, whose columns Cut 43 keeps).
# A family reuses a suite scenario wherever one exists; its comment names it.

args <- commandArgs(trailingOnly = TRUE)
here <- normalizePath(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])),
  winslash = "/")
source(file.path(here, "lib.R"))
source(file.path(here, "boundary.R"))
source(file.path(here, "fieldmap.R"))
source(file.path(here, "storedform.R"))
root <- normalizePath(file.path(here, "..", "..", ".."), winslash = "/")
suppressPackageStartupMessages(library(ledgr, lib.loc = c43_arg("lib")))
out <- c43_arg("out")
reopen <- "--reopen" %in% args
base_form <- "--base-form" %in% args
stored_form <- "--stored" %in% args
rule2 <- "--rule2" %in% args
if (is.null(out)) stop("--out is required")
# --replace removes this script's earlier output from --out, nothing else.
if ("--replace" %in% args) unlink(c(list.files(out, pattern = "[.]tsv$", full.names = TRUE),
  file.path(out, c("manifest.csv", "aggregates.csv"))))
if (length(list.files(out))) stop("--out must name an empty or new directory")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
options(ledgr.debug = FALSE)

# The suite's own scenario inputs (as tools/debug-comparison.R uses them).
env <- new.env()
for (f in c("helper-data.R", "helper-workloads.R")) sys.source(file.path(root, "tests", "testthat", f), envir = env)

# ---- one run's record -------------------------------------------------------

scrub <- function(text) {
  for (t in unique(c(normalizePath(tempdir(), winslash = "/"), normalizePath(tempdir(), winslash = "\\"), tempdir()))) {
    text <- gsub(t, "<tmp>", text, fixed = TRUE)
  }
  text
}
refusal <- function(e) data.frame(refusal = paste(class(e), collapse = "/"), message = scrub(conditionMessage(e)),
  stringsAsFactors = FALSE)
frame <- function(x) {
  x <- as.data.frame(x, stringsAsFactors = FALSE)
  rownames(x) <- NULL
  x
}
# A list-valued read as (field, type, value): each leaf's values joined by "|".
leaves <- function(x, prefix = "") {
  if (is.data.frame(x)) return(data.frame(field = prefix, type = "table", value = c43_sha(c43_lines(x)), stringsAsFactors = FALSE))
  if (is.list(x)) {
    nm <- names(x)
    if (is.null(nm)) nm <- as.character(seq_along(x))
    parts <- lapply(seq_along(x), function(i) leaves(x[[i]], paste0(prefix, if (nzchar(prefix)) "$", nm[[i]])))
    return(if (length(parts)) do.call(rbind, parts) else
      data.frame(field = prefix, type = "empty", value = "", stringsAsFactors = FALSE))
  }
  col <- c43_column(as.vector(x))
  value <- paste(if (is.null(names(x))) col$text else paste(names(x), col$text, sep = "="), collapse = "|")
  data.frame(field = prefix, type = col$type, value = value, stringsAsFactors = FALSE)
}
listed <- function(x) leaves(unclass(x))
read <- function(expr, shape = frame) tryCatch(shape(expr), error = refusal)

# Explanation requests: up to three instruments (first, middle, last by
# name), each at the first, middle and last pulse, asked forward and then
# again backward; and each instrument's whole history.
sample3 <- function(x) unique(x[unique(c(1L, (length(x) + 1L) %/% 2L, length(x)))])
# The record of one run: every read from the handle the run returned, then
# what the store does when the run is closed and opened again (`reopen`: it
# opens, or the refusal). With --reopen the reads are taken from the reopened
# handle instead, where the store opens it.
record <- function(bt) {
  rec <- reads(bt)
  close(bt)
  snapshot <- ledgr::ledgr_snapshot_open(bt$db_path, bt$config$data$snapshot_id)
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  again <- tryCatch(ledgr::ledgr_run_open(snapshot, bt$run_id), error = identity)
  if (inherits(again, "error")) return(c(rec, list(reopen = refusal(again))))
  on.exit(try(close(again), silent = TRUE), add = TRUE, after = FALSE)
  if (reopen) rec <- reads(again)
  c(rec, list(reopen = data.frame(refusal = "none", message = "", stringsAsFactors = FALSE)))
}
reads <- function(bt) {
  rec <- list()
  for (what in c("diagnostics", "availability", "equity", "returns", "fills", "trades", "ledger")) {
    rec[[what]] <- read(ledgr::ledgr_results(bt, what))
  }
  plane <- rec$availability
  ids <- if ("instrument_id" %in% names(plane)) sample3(sort(unique(plane$instrument_id))) else character()
  at <- if ("ts_utc" %in% names(plane)) sample3(sort(unique(plane$ts_utc))) else as.POSIXct(character(), tz = "UTC")
  explain <- function(id, ts = NULL) {
    got <- read(ledgr::ledgr_run_explain(bt, id, ts))
    cbind(asked_instrument = rep(id, nrow(got)), asked_ts = rep(if (is.null(ts)) NA_character_ else
      format(ts, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), nrow(got)), got, stringsAsFactors = FALSE)
  }
  bind <- function(parts) {
    if (!length(parts)) return(data.frame())
    same <- vapply(parts, function(p) identical(names(p), names(parts[[1L]])), logical(1L))
    if (all(same)) return(do.call(rbind, parts))
    # Mixed answers and refusals: one row per request, each row's content digested.
    data.frame(request = seq_along(parts), content = vapply(parts, function(p) c43_sha(c43_lines(p)), ""),
      stringsAsFactors = FALSE)
  }
  grid <- expand.grid(id = ids, k = seq_along(at), stringsAsFactors = FALSE)
  rec$explain_history <- bind(lapply(ids, explain))
  rec$explain_decision <- bind(lapply(seq_len(nrow(grid)), function(i) explain(grid$id[[i]], at[[grid$k[[i]]]])))
  rec$explain_decision_backward <- bind(lapply(rev(seq_len(nrow(grid))), function(i) explain(grid$id[[i]], at[[grid$k[[i]]]])))
  rec$completion <- read(ledgr::ledgr_run_completion(bt), listed)
  rec$valuation_summary <- read(ledgr::ledgr_valuation_summary(bt), listed)
  rec$corporate_action_summary <- read(ledgr::ledgr_corporate_action_summary(bt), listed)
  rec$sizing_summary <- read(ledgr:::ledgr_run_sizing_summary(bt), listed)
  rec$metrics <- read(ledgr::ledgr_compute_metrics(bt), function(m) listed(as.list(unclass(m))))
  rec$summary_row <- read(env$store_rows(bt$db_path, "SELECT * FROM run_diagnostic_summary WHERE run_id = ?", list(bt$run_id)))
  rec$coverage <- read(env$store_rows(bt$db_path, "SELECT run_id, logical_count FROM run_diagnostic_coverage WHERE run_id = ?",
    list(bt$run_id)))
  # The boundary map witnessed on this run (boundary.R).
  witness <- tryCatch(c43_boundaries(bt, rec$ledger, rec$fills, rec$diagnostics),
    error = function(e) list(boundaries = refusal(e), boundary_checks = refusal(e)))
  if (base_form) witness$fieldmap_checks <- tryCatch(c43_fieldmap(bt, env$store_rows), error = refusal)
  if (rule2) witness$stored_form <- tryCatch(c43_stored_form(bt, env$store_rows, witness$boundaries), error = refusal)
  # --stored: the run's stored rows as they are, for comparing two builds of
  # one stored form (compare.R). Not frozen: Cut 43 changes the form.
  if (stored_form) for (table in c("run_diagnostics", "run_diagnostic_implicit", "run_diagnostic_coverage", "run_completion",
    "ledger_events", "equity_curve")) {
    rec[[paste0("stored_", table)]] <- read(env$store_rows(bt$db_path,
      sprintf("SELECT * FROM %s WHERE run_id = ? ORDER BY ALL", table), list(bt$run_id)))
  }
  c(rec, witness)
}
# The suite's workloads return run_tables(bt); here that is the whole record.
env$run_tables <- record

# ---- family building blocks -------------------------------------------------

zero <- ledgr::ledgr_cost_zero()
hold <- function(ctx, params) ctx$hold()
# A strategy may name no symbol of this script (the preflight refuses it), so
# each computes its day number inline.
# Runs an experiment under a fixed run id and records it; a refusal of the
# run is the record.
run <- function(exp, id, seed = NULL, params = list()) {
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  bt <- tryCatch(ledgr::ledgr_run(exp, params = params, run_id = id, seed = seed), error = identity)
  if (inherits(bt, "error")) return(list(refused = refusal(bt)))
  on.exit(try(close(bt), silent = TRUE), add = TRUE, after = FALSE)
  record(bt)
}
bars_snapshot <- function(prices) ledgr::ledgr_snapshot_from_df(env$constant_bars(prices), db_path = tempfile(fileext = ".duckdb"))
workload <- function(expr) {
  got <- expr
  if (inherits(got, "error")) list(refused = refusal(got)) else got
}
at16 <- function(d) as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + (d - 1) * 86400
cash_action <- function(subtype, parent, entitled, effective, known, cash, id = subtype) {
  ledgr::ledgr_facts_equity_corporate_actions(data.frame(fact_id = id, subtype = subtype,
    parent_instrument_id = parent, entitlement_time = entitled, effective_time = effective, knowledge_time = known,
    complete = TRUE, provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = cash, gross_cash_validated = TRUE,
    recipient_instrument_id = NA_character_, recipient_quantity_per_parent_unit = NA_real_,
    recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE, source = "test"))
}
# test-persistence-fold-evidence.R:8, the acquisition and spin-off composition.
composition <- function(subtype, id, fail_once = FALSE) {
  axis <- at16(1:5)
  at <- axis[[1L]] + 86400 * c(0, 2, -1, 4, 5)
  actions <- ledgr::ledgr_facts_equity_corporate_actions(data.frame(
    subtype = subtype, parent_instrument_id = c("AAA", "BBB", "BEFORE", "AFTER", "OUTSIDE"),
    entitlement_time = at, effective_time = at, knowledge_time = axis[[1L]] - 86400 * 2,
    complete = TRUE, provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 30,
    gross_cash_validated = TRUE, recipient_instrument_id = "RECIPIENT",
    recipient_quantity_per_parent_unit = 0.5, recipient_identity_validated = TRUE,
    recipient_quantity_validated = TRUE))
  snapshot <- env$availability_snapshot(list(AAA = rep(10, 5), BBB = rep(10, 5), BEFORE = rep(10, 5),
    AFTER = rep(10, 5), OUTSIDE = rep(10, 5), RECIPIENT = rep(20, 5), STOP = rep(1, 5), CLOCK = rep(1, 5)),
    families = list(actions), venue_id = "V", knowledge_time = NULL)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (isTRUE(getOption("c43.fail")) && ctx$ts_utc == "2020-01-03T16:00:00Z") stop("entitlement restart")
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-02T16:00:00Z") target[["BBB"]] <- 5
    target
  }, opening = ledgr::ledgr_opening(cash = 1000, positions = c(AAA = 2, BBB = 2, BEFORE = 2, AFTER = 2, OUTSIDE = 2, STOP = 1),
    cost_basis = c(AAA = 8, BBB = 8, BEFORE = 8, AFTER = 8, OUTSIDE = 8, STOP = 1)),
    cost_model = zero, valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"),
    corporate_action_policy = ledgr::ledgr_corporate_actions_research())
  if (fail_once) {
    options(c43.fail = TRUE)
    try(ledgr::ledgr_run(exp, run_id = id), silent = TRUE)
    options(c43.fail = NULL)
  }
  run(exp, id)
}
# A run that fails inside the fold cannot be opened as a backtest. Its record
# is the condition raised, the run's public info and what the store then
# holds: the stored diagnostic rows (the exception row), the summary row, the
# logical count and the ledger rows that remain (the opening postings).
failed <- function(exp, id) {
  on.exit(ledgr::ledgr_snapshot_close(exp$snapshot), add = TRUE)
  raised <- tryCatch({ close(ledgr::ledgr_run(exp, run_id = id)); NULL }, error = identity)
  path <- exp$snapshot$db_path
  stored <- function(sql) read(env$store_rows(path, sql, list(id)))
  info <- read(ledgr::ledgr_run_info(exp$snapshot, id), function(x) {
    x <- unclass(x)
    listed(x[intersect(names(x), c("run_id", "status", "pulse_count", "decision_pulse_count", "scheduled_skip_count",
      "stop_reason", "last_executed_ts_utc", "error_msg"))])
  })
  list(raised = if (is.null(raised)) data.frame(refusal = "none", message = "") else refusal(raised), run_info = info,
    diagnostics_stored = stored("SELECT * FROM run_diagnostics WHERE run_id = ? ORDER BY diagnostic_seq"),
    summary_row = stored("SELECT * FROM run_diagnostic_summary WHERE run_id = ?"),
    coverage = stored("SELECT run_id, logical_count FROM run_diagnostic_coverage WHERE run_id = ?"),
    ledger_stored = stored(paste("SELECT event_seq, ts_utc, event_type, instrument_id, qty, price, position_delta, source",
      "FROM ledger_events WHERE run_id = ? ORDER BY event_seq")))
}

# ---- the families -----------------------------------------------------------

families <- list(
  # 1. quiet and fill-heavy
  quiet = function() run(ledgr::ledgr_experiment(bars_snapshot(list(AAA = c(10, 11, 12))), hold,
    opening = ledgr::ledgr_opening(cash = 1000), cost_model = zero), "quiet"),      # test-result-reads-and-explanations.R:43
  fill_heavy = function() workload(env$costed_run()),                               # helper-workloads.R:24
  tight_cash = function() workload(env$tight_cash_run()),                           # helper-workloads.R:108
  turnover = function() {                                                           # every instrument trades on every pulse
    ids <- sprintf("T%02d", 1:20)
    prices <- stats::setNames(lapply(seq_along(ids), function(i) 10 + i + (0:119 %% 7)), ids)
    run(ledgr::ledgr_experiment(bars_snapshot(prices), function(ctx, params) {
      x <- ctx$hold()
      x[] <- (seq_along(x) + as.integer(as.Date(substr(ctx$ts_utc, 1L, 10L)) - as.Date("2020-01-01") + 1L)) %% 5
      x
    }, opening = ledgr::ledgr_opening(cash = 1e6), cost_model = zero), "turnover")
  },
  # 2. sizing
  sizing_mixed = function() workload(env$sizing_notice_run()),                      # helper-workloads.R:131
  sizing_rounding = function() run(ledgr::ledgr_experiment(                         # test-strategy-outputs.R:472
    bars_snapshot(list(AAA = rep(30, 4), BBB = rep(200, 4), CCC = rep(10, 4))), function(ctx, params) {
      ledgr::ledgr_strategy_result(ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 0.5, BBB = 0.1, CCC = 0),
        capital_base = "total_equity"), intent_reason = "rebalanced")
    }, opening = ledgr::ledgr_opening(cash = 100, positions = c(CCC = 1), cost_basis = c(CCC = 10)), cost_model = zero), "sized"),
  sizing_unavailable = function() run(ledgr::ledgr_experiment(                      # test-execution-and-target-semantics.R:85
    env$availability_snapshot(list(AAA = rep(10, 4), BBB = c(NA, 20, 20, NA))), function(ctx, params) {
      c(ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 0.5, BBB = 0.5), invest_fraction = 0.9))
    }, opening = ledgr::ledgr_opening(cash = 1000), cost_model = zero), "sizing-unavailable"),
  # The unchanged-integer instruction (per-pulse records synthesis, Section 3):
  # 50 shares held; one pulse returns an exact 50-share helper instruction,
  # the others the same raw holding.
  sizing_integer_2 = function() sizing_integer(2L),
  sizing_integer_3 = function() sizing_integer(3L),
  # 3. sessions, restrictions, marks, terminals, empty axes
  halted_flat = function() domain(function(ctx, params) ctx$flat(), "flat"),         # test-strategy-decision-axis.R:254
  halted_hold = function() domain(hold, "domain-hold"),
  stale_marks = function() run(ledgr::ledgr_experiment(                             # test-valuation-and-terminal-outcomes.R:56
    env$availability_snapshot(list(AAA = c(10, NA, NA, NA, 12, 12), CLOCK = rep(1, 6))), function(ctx, params) {
      target <- ctx$hold()
      if (ctx$ts_utc == "2020-01-03T16:00:00Z") target[["AAA"]] <- 0
      target
    }, opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(1), cost_model = zero), "stale"),
  lifetime_terminal = function() {                                                  # test-fold-accounting.R:499
    days <- as.Date("2020-01-01") + 0:4
    k <- seq_along(days)
    ts <- as.POSIXct(paste(days, "16:00:00"), tz = "UTC")
    bars <- rbind(data.frame(ts_utc = ts, instrument_id = "AAA", open = 9 + k, high = 10 + k, low = 8 + k, close = 9 + k,
        volume = 1000)[1:3, ],
      data.frame(ts_utc = ts, instrument_id = "BBB", open = 20, high = 21, low = 19, close = 20, volume = 1000))
    ended <- as.POSIXct("2020-01-04", tz = "UTC")
    lifetime <- ledgr::ledgr_facts_lifetime(data.frame(instrument_id = "AAA", effective_from = ended,
      knowledge_time = ended - 7 * 3600, assertion = "known_inactive", terminal_event = "delisted"))
    snapshot <- ledgr::ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = c("AAA", "BBB")),
      facts = ledgr::ledgr_facts(env$session_facts(days), lifetime), price_basis = "split_adjusted",
      db_path = tempfile(fileext = ".duckdb"))
    run(ledgr::ledgr_experiment(snapshot, hold, cost_model = ledgr::ledgr_cost_fixed_fee(2),
      opening = ledgr::ledgr_opening(cash = 1000, positions = c(AAA = 5), cost_basis = c(AAA = 8))), "terminal")
  },
  empty_axis = function() run(ledgr::ledgr_experiment(                              # test-context-planes-and-strategy-state.R:159
    env$availability_snapshot(families = list(env$availability_membership(list("AAA", character(), character(), "AAA")))),
    function(ctx, params) {
      target <- ctx$flat()
      if (length(ctx$universe)) target[] <- ctx$state$count + ctx$state$age
      ledgr::ledgr_strategy_result(target, count = ctx$state$count + 1L, age = ctx$state$age + 1L)
    }, universe = ledgr::ledgr_universe_members("U"), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = zero, portfolio_state = list(count = 0L), asset_state = list(age = 0L)), "empty-axis"),
  # 4. schedules (helper-workloads.R:436) and a weekly schedule (test-fold-core.R:576)
  skip_no_holding = function() workload(env$scheduled_skip_run("no_holding")),
  skip_freeze_exit = function() workload(env$scheduled_skip_run("freeze_exit")),
  skip_sold_frozen = function() workload(env$scheduled_skip_run("sold_frozen")),
  skip_terminal = function() workload(env$scheduled_skip_run("terminal")),
  skip_held_nonmember = function() workload(env$scheduled_skip_run("held_nonmember")),
  skip_reentry_state = function() workload(env$scheduled_skip_run("reentry_state")),
  skip_horizon_stop = function() workload(env$scheduled_skip_run("horizon_stop")),
  skip_refusal_sold = function() workload(env$scheduled_skip_run("refusal_sold")),
  weekly = function() {
    days <- as.Date("2024-01-03") + c(0:2, 5:9, 12:13)
    k <- seq_along(days)
    bars <- function(id, price, keep = k) data.frame(ts_utc = as.POSIXct(paste(days[keep], "16:00:00"), tz = "UTC"),
      instrument_id = id, open = price[keep], high = price[keep] + 1, low = price[keep] - 1, close = price[keep], volume = 1000)
    snapshot <- ledgr::ledgr_snapshot_from_df(rbind(bars("AAA", 10 + k), bars("BBB", 20 + k, setdiff(k, 5:6))),
      instruments_df = data.frame(instrument_id = c("AAA", "BBB")), facts = ledgr::ledgr_facts(env$session_facts(days)),
      price_basis = "split_adjusted", db_path = tempfile(fileext = ".duckdb"))
    run(ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      targets <- ctx$hold()
      targets[] <- targets + 1
      targets
    }, opening = ledgr::ledgr_opening(cash = 1000, positions = c(BBB = 2), cost_basis = c(BBB = 20)), cost_model = zero,
      valuation_policy = ledgr::ledgr_valuation_stale(3), schedule = ledgr::ledgr_schedule_week_start()), "weekly")
  },
  # 5. openings, carried lots, corporate actions, a continued window
  opening_book = function() workload(env$opening_book_run()),                       # helper-workloads.R:180
  opening_sold = function() workload(env$opening_run(function(ctx, params) ctx$flat(), ledgr::ledgr_cost_fixed_fee(5))),
  # Opening positions configured as zero and as negative zero, held.
  opening_zero = function() run(ledgr::ledgr_experiment(bars_snapshot(list(AAA = rep(10, 4), BBB = rep(20, 4), CCC = rep(5, 4))),
    hold, opening = ledgr::ledgr_opening(cash = 1000, positions = c(AAA = 0, BBB = -0, CCC = 2),
      cost_basis = c(AAA = 10, BBB = 20, CCC = 5)), cost_model = zero), "opening-zero"),
  # A carried lot whose handed-over position differs from its lot in the last
  # bits (dev/spikes/diagnostic_records/rounding_bound/carried_run.R), traded
  # and then disposed by an acquisition.
  carried_lot = function() carried(dispose = FALSE),
  carried_lot_disposed = function() carried(dispose = TRUE),
  dividend = function() {                                                           # test-persistence-fold-evidence.R:392
    actions <- cash_action("ordinary_cash_dividend", "AAA", at16(3), at16(4), at16(1) - 3600, 3, "dividend")
    run(ledgr::ledgr_experiment(env$availability_snapshot(list(AAA = rep(10, 4)), families = list(actions)),
      function(ctx, params) c(AAA = if (ctx$ts_utc >= "2020-01-02") 5 else 2),
      opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)), cost_model = zero), "dividend")
  },
  # A fill at the day-3 open and a cash acquisition at the day-3 close: two
  # position changes of one instrument on one day (test-persistence-fold-evidence.R:417).
  fill_then_acquisition = function() {
    acquisition <- cash_action("cash_acquisition", "AAA", at16(3), at16(3), as.POSIXct("2019-12-31", tz = "UTC"), 12, "buyout")
    run(ledgr::ledgr_experiment(env$availability_snapshot(list(AAA = rep(10, 5), BBB = rep(20, 5)), families = list(acquisition)),
      function(ctx, params) {
        target <- ctx$hold()
        if (ctx$ts_utc == "2020-01-02T16:00:00Z") target[["AAA"]] <- 3
        target
      }, opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)), cost_model = zero),
      "fill-then-acquisition")
  },
  acquisition = function() composition("cash_acquisition", "acquisition"),
  spin_off = function() composition("spin_off", "spin-off"),
  # A window whose final decision executes at the next session's open, and
  # the window that carries its lots (test-walk-forward-fold-lifecycle.R:51).
  continued_window_1 = function() continued(1L),
  continued_window_2 = function() continued(2L),
  # 6. stops, a fold that raises, a restart, a recovered publication
  reconcile_stop = function() run(ledgr::ledgr_experiment(                          # test-fold-core.R:398
    bars_snapshot(list(A = rep(1, 3), B = rep(1e16 - 2, 3))), function(ctx, params) c(A = 0, B = 1), cost_model = zero,
    opening = ledgr::ledgr_opening(cash = 1e16, positions = c(A = 1), cost_basis = c(A = 1))), "reconcile"),
  valuation_stop = function() run(ledgr::ledgr_experiment(                          # test-valuation-and-terminal-outcomes.R:90
    env$availability_snapshot(list(AAA = c(10, NA, NA, 12), CLOCK = rep(1, 4))), hold,
    opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr::ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = zero), "valuation-stop"),
  fold_raises = function() {                                                        # test-fold-core.R:225
    k <- 0:5
    ts <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * k
    bars <- rbind(
      data.frame(instrument_id = "AAA", ts_utc = ts, open = 100 + k, high = 102 + k, low = 99 + k, close = 101 + k, volume = 1000),
      data.frame(instrument_id = "BBB", ts_utc = ts, open = 50 + k, high = 52 + k, low = 49 + k, close = 51 + k, volume = 1000))
    snapshot <- ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb"))
    failed(ledgr::ledgr_experiment(snapshot, function(ctx, params) {
      if (substr(ctx$ts_utc, 1L, 10L) == "2020-01-04") stop("strategy failed on day 4")
      targets <- ctx$hold()
      targets[["AAA"]] <- 5
      targets
    }, opening = ledgr::ledgr_opening(cash = 10000, positions = c(BBB = 3), cost_basis = c(BBB = 50)), cost_model = zero),
      "fold-raises")
  },
  restart = function() workload(env$seeded_restart_run()),                          # helper-workloads.R:325
  restart_composition = function() composition("cash_acquisition", "acquisition-restart", fail_once = TRUE),
  # A committed fold whose run row says RUNNING: the next invocation
  # finalizes it without a second fold (test-persistence-completion-evidence.R:110).
  recovered = function() {
    snapshot <- env$availability_snapshot(list(AAA = c(10, NA, NA, NA), CLOCK = rep(1, 4)), venue_id = "V", knowledge_time = NULL)
    exp <- ledgr::ledgr_experiment(snapshot, hold,
      opening = ledgr::ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 8)),
      cost_model = zero, valuation_policy = ledgr::ledgr_valuation_stale(1, exhausted = "refuse"))
    close(ledgr::ledgr_run(exp, run_id = "finalize-only"))
    con <- DBI::dbConnect(duckdb::duckdb(), dbdir = snapshot$db_path)
    DBI::dbExecute(con, "UPDATE runs SET status = 'RUNNING' WHERE run_id = 'finalize-only'")
    DBI::dbDisconnect(con, shutdown = TRUE)
    run(exp, "finalize-only")
  },
  # 7. membership: complete sets with an exit and a re-entry, a held
  # nonmember, partial sets and interval facts
  membership_reentry = function() run(ledgr::ledgr_experiment(
    env$availability_snapshot(list(AAA = rep(10, 6), BBB = rep(10, 6)), families = list(
      env$availability_membership(list(c("AAA", "BBB"), "BBB", c("AAA", "BBB")), days = c(1, 3, 5)))),
    hold, universe = ledgr::ledgr_universe_members("U"),
    opening = ledgr::ledgr_opening(1000, positions = c(AAA = 2), cost_basis = c(AAA = 10)), cost_model = zero), "nonmember", seed = 1L),
  membership_partial = function() membership_general("partial"),
  membership_interval = function() membership_general("interval"),
  # Members rotate every five days; what was bought stays held, so the axis
  # carries a growing tail of held nonmembers.
  held_nonmembers = function() {
    ids <- sprintf("M%02d", 1:30)
    sets <- lapply(0:11, function(j) ids[(j * 2 + 0:5) %% 30 + 1L])
    prices <- stats::setNames(lapply(seq_along(ids), function(i) rep(5 + i, 60)), ids)
    run(ledgr::ledgr_experiment(env$availability_snapshot(prices, families = list(
      env$availability_membership(sets, days = seq(1, 56, by = 5)))), function(ctx, params) {
        x <- ctx$hold()
        x[ctx$members] <- 1 + as.integer(as.Date(substr(ctx$ts_utc, 1L, 10L)) - as.Date("2020-01-01") + 1L) %% 3
        x
      }, universe = ledgr::ledgr_universe_members("U"), opening = ledgr::ledgr_opening(cash = 1e5), cost_model = zero),
      "held-nonmembers")
  },
  # A raw target of negative zero on a stale-mark decision: the stored
  # decision keeps the target's sign while its position is positive zero
  # (close review of workstream 71, finding 1).
  signed_zero_residual = function() run(ledgr::ledgr_experiment(
    env$availability_snapshot(list(AAA = c(10, NA, 10), CLOCK = c(1, 1, 1))),
    function(ctx, params) {
      x <- ctx$hold()
      x[["AAA"]] <- -0
      x
    }, opening = ledgr::ledgr_opening(100), cost_model = zero,
    valuation_policy = ledgr::ledgr_valuation_stale(3)), "signed-zero-residual"),
  # The other stored route: a reconciliation stop keeps the whole decision
  # segment, here a current-close target of negative zero beside a position
  # of positive zero (close review of workstream 71, round 2, finding 2).
  signed_zero_stopped = function() run(ledgr::ledgr_experiment(
    env$availability_snapshot(list(A = rep(1, 3), B = rep(1e16 - 2, 3), ZERO = rep(10, 3))),
    function(ctx, params) c(A = 0, B = 1, ZERO = -0),
    cost_model = zero,
    opening = ledgr::ledgr_opening(cash = 1e16, positions = c(A = 1), cost_basis = c(A = 1))),
    "signed-zero-stopped"),
  # The third and last stored route: a risk-mark stop keeps the decision
  # segment before the risk chain, here a current-close target of negative
  # zero beside a position of positive zero and no post-risk target (close
  # review of workstream 71, round 3, finding 1).
  signed_zero_risk_stop = function() run(ledgr::ledgr_experiment(
    env$availability_snapshot(list(AAA = rep(NA_real_, 4), ZERO = rep(10, 4))),
    function(ctx, params) {
      target <- ctx$hold()
      target[["ZERO"]] <- -0
      if (ctx$ts_utc == "2020-01-02T16:00:00Z") target[["AAA"]] <- 2
      target
    }, opening = ledgr::ledgr_opening(100),
    risk_chain = ledgr::ledgr_risk_max_weight(0.5), cost_model = zero),
    "signed-zero-risk-stop"),
  # 8. fractional quantities, a broad book of holds, a sale to zero
  fractional = function() run(ledgr::ledgr_experiment(bars_snapshot(list(AAA = rep(13.37, 48))), function(ctx, params) {
    i <- as.integer(as.Date(substr(ctx$ts_utc, 1L, 10L)) - as.Date("2020-01-01") + 1L)
    x <- ctx$hold()
    if (i %% 3 == 1) x[["AAA"]] <- c(.1, .3, .4, .2, .7, .6, .9, .5, .11, .31, .41, .21, .71, .61, .91, .51)[(i + 2) %/% 3]
    x
  }, opening = ledgr::ledgr_opening(1000), cost_model = zero), "fractional", seed = 1L),
  fractional_to_zero = function() run(ledgr::ledgr_experiment(bars_snapshot(list(AAA = rep(7.5, 12), BBB = rep(3, 12))),
    function(ctx, params) {
      i <- as.integer(as.Date(substr(ctx$ts_utc, 1L, 10L)) - as.Date("2020-01-01") + 1L)
      c(AAA = c(.1, .3, 0, 0, .7, .2, 0, 0, 0, 1.1, 0, 0)[[i]], BBB = c(0, 0, .6, .6, 0, 0, .3, 0, 0, 0, 0, 0)[[i]])
    }, opening = ledgr::ledgr_opening(1000, positions = c(BBB = 0.1 + 0.2), cost_basis = c(BBB = 3)), cost_model = zero),
    "fractional-to-zero"),
  broad = function() {
    ids <- sprintf("I%03d", 1:100)
    bars <- expand.grid(instrument_id = ids, ts_utc = as.POSIXct("2020-01-01", tz = "UTC") + 86400 * (0:499), stringsAsFactors = FALSE)
    bars$open <- bars$close <- 10
    bars$high <- 11
    bars$low <- 9
    bars$volume <- 1e5
    run(ledgr::ledgr_experiment(ledgr::ledgr_snapshot_from_df(bars, db_path = tempfile(fileext = ".duckdb")),
      function(ctx, params) {
        x <- ctx$hold()
        x[] <- 1
        x
      }, opening = ledgr::ledgr_opening(1e6), cost_model = zero), "broad", seed = 1L)
  }
)

sizing_integer <- function(pulse) {
  run(ledgr::ledgr_experiment(bars_snapshot(list(AAA = rep(10, 6))), function(ctx, params) {
    if (as.integer(as.Date(substr(ctx$ts_utc, 1L, 10L)) - as.Date("2020-01-01") + 1L) == params$pulse) ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 0.5), capital_base = "total_equity") else ctx$hold()
  }, opening = ledgr::ledgr_opening(cash = 500, positions = c(AAA = 50), cost_basis = c(AAA = 10)), cost_model = zero),
    paste0("sizing-integer-", pulse), params = list(pulse = pulse))
}
# test-strategy-decision-axis.R:15: BBB halted, AAA held and not a member.
domain <- function(strategy, id) {
  snapshot <- env$session_snapshot(list(BBB = c(100, 102, 102, 102), CCC = c(100, 99, 99, 99), AAA = c(100, 101, 101, 101)),
    membership = list(c("BBB", "CCC")), halted = "BBB")
  run(ledgr::ledgr_experiment(snapshot, strategy, universe = ledgr::ledgr_universe_members("u"),
    features = list(ledgr::ledgr_ind_returns(1)), valuation_policy = ledgr::ledgr_valuation_stale(3),
    opening = ledgr::ledgr_opening(cash = 1000, positions = c(BBB = 5, AAA = 5), cost_basis = c(BBB = 100, AAA = 100)),
    cost_model = zero), id)
}
carried <- function(dispose) {
  families <- if (dispose) list(cash_action("cash_acquisition", "AAA", at16(5), at16(5), as.POSIXct("2019-12-31", tz = "UTC"), 12, "buyout"))
    else list()
  # Traded: the handed-over position is 164 ulps from the lot. Disposed before
  # any trade: one ulp, inside the lot kernel's tolerance; at 164 ulps the base
  # build refuses that disposition (LDG-3339), which is outside this cut.
  handed <- if (dispose) 0.1 + 2^-56 else (1000 + 0.1) - 1000
  opening <- ledgr::ledgr_opening(cash = 1e6, positions = c(AAA = handed), cost_basis = c(AAA = 10))
  opening$carried <- list(lots = list(instrument_id = "AAA", qty = 0.1, price = 10))
  run(ledgr::ledgr_experiment(env$availability_snapshot(list(AAA = rep(10, 6), BBB = rep(20, 6)), families = families),
    function(ctx, params) {
      target <- ctx$hold()
      if (!params$dispose && ctx$ts_utc >= "2020-01-03") target[["AAA"]] <- 0.3
      target
    }, opening = opening, cost_model = zero),
    if (dispose) "carried-disposed" else "carried", params = list(dispose = dispose))
}
continued <- function(which) {
  snapshot <- env$availability_snapshot(list(AAA = as.numeric(seq(10, 90, 10))), venue_id = "V",
    knowledge_time = as.POSIXct("2019-12-31", tz = "UTC"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    c(AAA = if (ctx$ts_utc >= "2020-01-09") 3 else if (ctx$ts_utc >= "2020-01-06") 2 else 1)
  }, opening = ledgr::ledgr_opening(1000), cost_model = zero)
  folds <- ledgr:::ledgr_fold_list(list(
    ledgr::ledgr_fold("2020-01-01", "2020-01-03", "2020-01-04", "2020-01-06T16:00:00Z", fold_seq = 1L),
    ledgr::ledgr_fold("2020-01-04", "2020-01-06", "2020-01-07", "2020-01-09T23:59:59Z", fold_seq = 2L)),
    constructor = list(type_id = "explicit"))
  wf <- ledgr::ledgr_walk_forward(exp, data.frame(row.names = 1), folds, ledgr::ledgr_rule_argmax("annualized_return"), seed = 8L)
  on.exit(lapply(wf$test_runs, function(bt) try(close(bt), silent = TRUE)), add = TRUE, after = FALSE)
  record(wf$test_runs[[which]])
}
# Partial sets and interval facts in a run. Partial: A and B from a complete
# set, C added by a later partial set, B dropped by a later complete set
# while held. Interval: A and B asserted from the start, I by an interval
# that ends, B asserted a nonmember while held. One universe holds sets or
# intervals: the public constructors refuse both in one scope.
membership_general <- function(kind) {
  t0 <- as.POSIXct("2020-01-01", tz = "UTC")
  facts <- switch(kind,
    partial = env$availability_membership(list(c("A", "B"), "C", "A"), days = c(1, 3, 6), complete = c(TRUE, FALSE, TRUE)),
    interval = ledgr::ledgr_facts_membership_intervals(data.frame(
      instrument_id = c("A", "B", "I", "B"), member = c(TRUE, TRUE, TRUE, FALSE),
      effective_from = t0 + 86400 * c(0, 0, 1, 4), effective_to = t0 + 86400 * c(NA, 4, 5, NA),
      knowledge_time = t0 + 86400 * c(-1, -1, 1, 4)), "U"))
  snapshot <- env$availability_snapshot(list(A = rep(10, 8), B = rep(20, 8), C = rep(5, 8), I = rep(4, 8)),
    families = list(facts))
  run(ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    x <- ctx$hold()
    x[ctx$members] <- 2
    x
  }, universe = ledgr::ledgr_universe_members("U"), opening = ledgr::ledgr_opening(cash = 1000, positions = c(B = 1), cost_basis = c(B = 20)),
    cost_model = zero), paste0("membership-", kind))
}

# ---- run and write ----------------------------------------------------------

# --private=<local input registry> --work=<new dir>: the two private Sharadar
# runs in place of the made-up families, with the experiment of the timing
# protocol's cells: the registered month-start reference and the same run
# without a schedule. Their records hold private values and are written
# outside the repository; only counts and equal or unequal are committed.
private <- c43_arg("private")
if (!is.null(private)) {
  Sys.setenv(CUT43_INPUTS = private)
  cells <- new.env()
  sys.source(file.path(root, "dev", "bench", "timing", "protocols", "cut43-diagnostic-records-1", "workloads.R"), envir = cells)
  work <- c43_arg("work")
  if (is.null(work) || file.exists(work)) stop("--work must name a directory that does not exist yet")
  dir.create(work, recursive = TRUE)
  private_run <- function(schedule) function() {
    input <- cells$cut43_input("sharadar")
    path <- file.path(work, paste0(schedule, ".duckdb"))
    if (!file.copy(input$path, path)) stop("working store not copied")
    exp <- cells$cut43_experiment(cells$cut43_open(path, input), input, TRUE, "long", schedule)
    run(exp, paste0("cut43-", schedule), seed = 420L, params = list(n = 10L))
  }
  families <- list(sharadar_reference = private_run("month"), sharadar_unscheduled = private_run("none"))
}

pick <- c43_arg("families")
names_run <- if (is.null(pick)) names(families) else strsplit(pick, ",", fixed = TRUE)[[1L]]
stopifnot(all(names_run %in% names(families)))
manifest <- NULL
for (name in names_run) {
  rec <- families[[name]]()
  rec <- lapply(rec, function(x) if (is.data.frame(x)) x else leaves(x))
  manifest <- rbind(manifest, c43_write(rec, name, out))
  cat(sprintf("%-24s %s\n", name, paste(sprintf("%s=%d", names(rec), vapply(rec, nrow, 1L)), collapse = " ")))
}
c43_write_manifest(manifest, out)
