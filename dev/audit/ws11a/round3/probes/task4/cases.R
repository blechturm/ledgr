# Task 4 probe: explain a missing or rejected trade. Public API only.
# Usage: Rscript --vanilla cases.R [case ...]   (default: all cases)
# Historical (Cut 58): calls the focused readers Cut 58 retired; run it on a
# build at or before d22beb29.
suppressPackageStartupMessages(library(ledgr))
root <- "<scratch>/task4"
out_dir <- file.path(root, "out"); store_dir <- file.path(root, "stores")
dir.create(out_dir, showWarnings = FALSE); dir.create(store_dir, showWarnings = FALSE)
options(width = 200, tibble.width = Inf, pillar.width = Inf)

D <- as.Date("2025-01-06") + 0:3   # Mon..Thu; D1 decision, D2 next open
sessions <- ledgr_facts_sessions(data.frame(session_date = D, status = "open",
  session_open = "14:30:00", session_close = "21:00:00"), venue_id = "XTST", knowledge = "assume_effective")
facts <- ledgr_facts(sessions)
bars <- function(id, day, open, close) data.frame(ts_utc = as.POSIXct(paste(day, "21:00:00"), tz = "UTC"),
  instrument_id = id, open = open, high = pmax(open, close), low = pmin(open, close),
  close = close, volume = 1000)
# Base: AAA 12 and BBB 12 every day. 10 AAA + $1: sale yields $121; 9 BBB cost $108.
base_bars <- function(aaa_days = D, bbb_days = D, bbb_open = rep(12, 4), bbb_close = rep(12, 4)) {
  ib <- match(bbb_days, D)
  rbind(bars("AAA", aaa_days, 12, 12), bars("BBB", bbb_days, bbb_open[ib], bbb_close[ib]))
}

halt <- function(id) {
  t <- function(x) as.POSIXct(x, tz = "UTC")
  other <- setdiff(c("AAA", "BBB"), id)
  st <- data.frame(instrument_id = c(id, id, id, other),
    effective_from = t(c("2025-01-06 14:30:00", "2025-01-07 14:30:00", "2025-01-08 14:30:00", "2025-01-06 14:30:00")),
    effective_to = t(c("2025-01-07 14:30:00", "2025-01-08 14:30:00", NA, NA)),
    status = c("active", "halted", "active", "active"), source = "probe")
  ledgr_facts(sessions, ledgr_facts_trading_status(st, knowledge = "assume_effective"))
}
rotate <- function(ctx, params) {
  if (as.Date(ctx$ts_utc) != as.Date(params$rotate_on)) return(ctx$hold())
  target <- ctx$flat(); target[["BBB"]] <- 9; target
}
hold_all <- function(ctx, params) ctx$hold()
same_target <- function(ctx, params) {
  target <- ctx$flat(); target[["AAA"]] <- 10; target   # equals current position
}
weights_rotate <- function(ctx, params) {
  if (as.Date(ctx$ts_utc) != as.Date(params$rotate_on)) return(ctx$hold())
  ledgr_target_rebalance(ctx, weights = c(AAA = 0, BBB = 0.9), index_leavers = "sell")
}
fail_later <- function(ctx, params) {
  if (as.Date(ctx$ts_utc) == as.Date("2025-01-08")) stop("boom at the Jan 8 decision")
  if (as.Date(ctx$ts_utc) != as.Date(params$rotate_on)) return(ctx$hold())
  target <- ctx$flat(); target[["BBB"]] <- 9; target
}

cases <- list(
  base   = list(),
  c01_hold = list(strategy = hold_all),
  c02_same = list(strategy = same_target),
  c03c_weights_ctrl = list(strategy = weights_rotate),
  c03_sizing_missing = list(strategy = weights_rotate, bars = base_bars(bbb_days = D[2:4])),
  c04_risk = list(risk = ledgr_risk_max_weight(0.5)),
  c05_gap = list(bars = base_bars(bbb_open = c(12, 14, 12, 12))),
  c06_cost = list(cost = ledgr_cost_fixed_fee(7)),
  c07_sale_blocked = list(bars = base_bars(aaa_days = D[c(1, 3, 4)])),
  c08_unaffordable = list(bars = base_bars(bbb_open = rep(14, 4), bbb_close = rep(14, 4))),
  c09_no_exec_bar = list(bars = base_bars(bbb_days = D[c(1, 3, 4)])),
  c10_final = list(rotate_on = "2025-01-09"),
  c11_incomplete = list(bars = base_bars(aaa_days = D[c(1, 3, 4)]),
                        valuation = ledgr_valuation_stale(0, exhausted = "refuse")),
  c11b_stop_before_decision = list(bars = base_bars(aaa_days = D[c(1, 3, 4)]), rotate_on = "2025-01-08",
                        valuation = ledgr_valuation_stale(0, exhausted = "refuse")),
  c11c_ctrl_freeze = list(bars = base_bars(aaa_days = D[c(1, 3, 4)]), rotate_on = "2025-01-08"),
  c12_failed = list(strategy = fail_later),
  c07b_sale_halted = list(facts = halt("AAA")),
  c09b_buy_halted = list(facts = halt("BBB")),
  c09c_buy_halted_short = list(facts = halt("BBB"), cost = ledgr_cost_fixed_fee(7))
)

sel <- commandArgs(trailingOnly = TRUE)
if (length(sel)) cases <- cases[sel]

section <- function(title, expr) {
  cat("\n=====", title, "=====\n")
  tryCatch(print(expr), error = function(e) cat("ERROR <", paste(class(e), collapse = "/"), ">", conditionMessage(e), "\n"))
}
run_case <- function(name, cfg) {
  db <- file.path(store_dir, paste0(name, ".duckdb")); unlink(db)
  b <- if (is.null(cfg$bars)) base_bars() else cfg$bars
  s <- ledgr_snapshot_from_df(b, snapshot_id = name, db_path = db, facts = if (is.null(cfg$facts)) facts else cfg$facts, price_basis = "split_adjusted")
  ex <- ledgr_experiment(s, if (is.null(cfg$strategy)) rotate else cfg$strategy,
    opening = ledgr_opening(cash = 1, positions = c(AAA = 10), cost_basis = c(AAA = 12)),
    cost_model = if (is.null(cfg$cost)) ledgr_cost_zero() else cfg$cost,
    risk_chain = if (is.null(cfg$risk)) ledgr_risk_none() else cfg$risk,
    valuation_policy = if (is.null(cfg$valuation)) ledgr_valuation_stale() else cfg$valuation)
  params <- list(rotate_on = if (is.null(cfg$rotate_on)) "2025-01-06" else cfg$rotate_on)
  bt <- tryCatch(ledgr_run(ex, params = params, run_id = name),
    error = function(e) { cat("RUN ERROR <", paste(class(e), collapse = "/"), ">", conditionMessage(e), "\n"); NULL })
  if (is.null(bt)) {
    section("ledgr_run_list", ledgr_run_list(s))
    section("ledgr_run_info", ledgr_run_info(s, name))
    bt <- tryCatch(ledgr_run_open(s, name), error = function(e) { cat("RUN_OPEN ERROR <",
      paste(class(e), collapse = "/"), ">", conditionMessage(e), "\n"); NULL })
    if (is.null(bt)) { ledgr_snapshot_close(s); return(invisible()) }
  }
  section("print(bt)", bt)
  cat("\n===== summary(bt) =====\n"); sm <- summary(bt); cat("[summary(bt) returned class:", class(sm)[1], "]\n")
  section("ledgr_run_completion", ledgr_run_completion(bt))
  section("ledgr_valuation_summary", ledgr_valuation_summary(bt))
  section("ledgr_run_info status fields", {
    ri <- ledgr_run_info(s, name); ri[intersect(names(ri), c("status", "error_msg", "stop_reason",
      "requested_window", "achieved_window", "complete_performance", "affected_instruments"))] })
  why <- NULL
  section("explain BBB (all decisions)", why <- ledgr_run_explain(bt, "BBB"))
  section("explain BBB as data.frame", as.data.frame(why))
  section("explain AAA as data.frame", as.data.frame(ledgr_run_explain(bt, "AAA")))
  section("explain BBB at D1 decision", as.data.frame(ledgr_run_explain(bt, "BBB", as.POSIXct("2025-01-06 21:00:00", tz = "UTC"))))
  section("reverse: attempts at D2 14:30 via execution_ts_utc", {
    t <- as.POSIXct("2025-01-07 14:30:00", tz = "UTC"); at <- why$execution_ts_utc
    as.data.frame(why[!is.na(at) & at == t, c("ts_utc", "execution_ts_utc", "execution_outcome", "execution_reason")]) })
  section("fills", as.data.frame(ledgr_results(bt, "fills")))
  section("ledger", as.data.frame(ledgr_results(bt, "ledger"))[, 1:12])
  dg <- NULL
  section("diagnostics", { dg <- ledgr_results(bt, "diagnostics"); x <- as.data.frame(dg)
    x$detail <- vapply(dg$detail, function(d) if (is.null(d)) "NULL" else paste(deparse(d, width.cutoff = 500), collapse = ""), "")
    x$feature_identity <- NULL; x })
  rc <- NULL
  section("reconciliation", rc <- as.data.frame(ledgr_results(bt, "reconciliation")))
  section("diagnostics JOIN reconciliation by run_id+diagnostic_seq", {
    x <- merge(as.data.frame(dg)[, setdiff(names(dg), c("detail", "feature_identity"))], rc, by = c("run_id", "diagnostic_seq"))
    x })
  section("equity", as.data.frame(ledgr_results(bt, "equity")))
  close(bt); ledgr_snapshot_close(s)
}

for (nm in names(cases)) {
  sink(file.path(out_dir, paste0(nm, ".txt")))
  cat("CASE", nm, "\n")
  tryCatch(run_case(nm, cases[[nm]]), error = function(e) cat("CASE ERROR <", paste(class(e), collapse = "/"), ">", conditionMessage(e), "\n"))
  sink()
  message("done ", nm)
}
