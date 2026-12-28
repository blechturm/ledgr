# Task 4: explain why a requested trade did not execute.
# Fixtures: research_ux/handoff.R (two zero-fill runs) and the rotation miniature of
# dev/audit/ws11a/round3/probes/task4/cases.R (10 AAA + $1 cash, rotate into 9 BBB).
source(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)))), "common.R"))
wf_open_log("task4")

# ---- Part A: single instrument, gap at the open --------------------------------
store_a <- wf_store("task4a")
bars <- data.frame(ts_utc = ledgr_utc("2024-01-08 21:00:00") + (0:3) * 86400,
                   instrument_id = "ABC", open = c(45, 45, 60, 60),
                   high = c(46, 46, 61, 61), low = c(44, 44, 59, 59), close = c(45, 45, 60, 60),
                   volume = 100)
snap <- ledgr_snapshot_from_df(bars, db_path = store_a, snapshot_id = "week")
strategy <- function(ctx, params) {
  targets <- ctx$flat()
  if (ledgr_utc(ctx$ts_utc) == ledgr_utc("2024-01-09 21:00:00")) targets[] <- params$units
  targets
}
exp <- ledgr_experiment(snap, strategy, opening = ledgr_opening(cash = 100), cost_model = ledgr_cost_zero())
bt_f <- ledgr_run(exp, params = list(units = 0), run_id = "run_f"); close(bt_f)
bt_m <- ledgr_run(exp, params = list(units = 2), run_id = "run_m"); close(bt_m)
ledgr_snapshot_close(snap)

# A colleague starts from the path and IDs only.
snap <- ledgr_snapshot_open(store_a, "week")
show("ledgr_run_compare: two runs tie", as.data.frame(ledgr_run_compare(snap, c("run_f", "run_m")))[
  , c("run_id", "final_equity", "total_return", "n_trades")])
bt <- ledgr_run_open(snap, "run_m")
show("print(bt) at 80 columns", bt, width = 80L)
show("print(summary(bt)) at 80 columns (first 14 lines)", utils::head(utils::capture.output(print(summary(bt))), 14), width = 80L)
comp <- summary(bt, what = "completion")
note("summary(bt, what='completion')$insufficient_cash_count: ", comp$insufficient_cash_count)
# The point hint as values (no console parsing).
first_why <- ledgr_run_explain(bt, comp$first_insufficient_cash_instrument_id,
                               comp$first_insufficient_cash_decision_ts_utc)
check("hint fields as values reach the refused decision",
      nrow(first_why) == 1L && identical(first_why$execution_reason, "insufficient_cash"))
why <- ledgr_run_explain(bt, "ABC")
show("ledgr_run_explain(bt, 'ABC') compact print", why, width = 80L)
refused <- tibble::as_tibble(why) |> filter(execution_outcome != "filled", execution_outcome != "no_action")
show("refused decision (fact): target, outcome, reason, attempt time",
     refused |> select(ts_utc, target_after_risk, execution_outcome, execution_reason, execution_ts_utc, resulting_position))
# Price at the attempt: execution diagnostics, joined on documented keys.
diag <- tibble::as_tibble(ledgr_results(bt, "diagnostics"))
exec <- diag |> filter(stage == "execution", instrument_id == "ABC", decision_ts_utc == refused$ts_utc)
show("execution diagnostic for that decision (price at attempt)", exec |> select(decision_ts_utc, execution_ts_utc, outcome, reason_code, price, quantity))
rec <- tibble::as_tibble(ledgr_results(bt, "reconciliation")) |> filter(ts_utc == refused$ts_utc)
show("reconciliation at the decision time (cash)", rec |> select(ts_utc, cash_before, virtual_final_cash, recorded_final_cash))
check("arithmetic: 2 x attempt price exceeds cash_before",
      2 * exec$price > rec$cash_before)
# Discoverability check of the help's join (F11, repaired in Cut 58): by diagnostic_seq.
j <- inner_join(exec, tibble::as_tibble(ledgr_results(bt, "reconciliation")), by = c("run_id", "diagnostic_seq"))
note("join exec <-> reconciliation by run_id + diagnostic_seq: ", nrow(j), " rows (help says this joins the marker only)")
close(bt)
ledgr_snapshot_close(snap)

# ---- Part B: rotation miniature, the other leg --------------------------------
D <- as.Date("2025-01-06") + 0:3
sessions <- ledgr_facts_sessions(data.frame(session_date = D, status = "open",
  session_open = "14:30:00", session_close = "21:00:00"), venue_id = "XTST", knowledge = "assume_effective")
mk <- function(id, days, open, close) data.frame(ts_utc = as.POSIXct(paste(days, "21:00:00"), tz = "UTC"),
  instrument_id = id, open = open, high = pmax(open, close), low = pmin(open, close), close = close, volume = 1000)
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
  if (as.Date(ctx$ts_utc) != as.Date("2025-01-06")) return(ctx$hold())
  target <- ctx$flat(); target[["BBB"]] <- 9; target
}
cases <- list(
  control      = list(bars = rbind(mk("AAA", D, 12, 12), mk("BBB", D, 12, 12)), facts = ledgr_facts(sessions)),
  sale_halted  = list(bars = rbind(mk("AAA", D, 12, 12), mk("BBB", D, 12, 12)), facts = halt("AAA")),
  gap_up       = list(bars = rbind(mk("AAA", D, 12, 12), mk("BBB", D, c(12, 14, 12, 12), 12)), facts = ledgr_facts(sessions)),
  buy_halted   = list(bars = rbind(mk("AAA", D, 12, 12), mk("BBB", D, 12, 12)), facts = halt("BBB"))
)
t_dec <- as.POSIXct("2025-01-06 21:00:00", tz = "UTC")
rows <- list()
for (nm in names(cases)) {
  cfg <- cases[[nm]]
  s <- ledgr_snapshot_from_df(cfg$bars, snapshot_id = nm, db_path = wf_store(paste0("task4_", nm)),
                              facts = cfg$facts, price_basis = "split_adjusted")
  ex <- ledgr_experiment(s, rotate, opening = ledgr_opening(cash = 1, positions = c(AAA = 10), cost_basis = c(AAA = 12)),
                         cost_model = ledgr_cost_zero())
  b <- ledgr_run(ex, run_id = nm)
  if (nm == "sale_halted") {
    show("sale_halted: print(bt) at 80 columns", b, width = 80L)
    show("sale_halted: BBB explanation compact print", ledgr_run_explain(b, "BBB"), width = 80L)
  }
  both <- bind_rows(ledgr_run_explain(b, "AAA", t_dec), ledgr_run_explain(b, "BBB", t_dec))
  rec <- tibble::as_tibble(ledgr_results(b, "reconciliation")) |> filter(ts_utc == t_dec)
  rows[[nm]] <- tibble::as_tibble(both) |>
    transmute(case = nm, instrument_id, target = target_after_risk, outcome = execution_outcome,
              reason = execution_reason, attempt = execution_ts_utc, position = resulting_position,
              cash_before = rec$cash_before, refusals = summary(b, what = "completion")$insufficient_cash_count)
  close(b)
  ledgr_snapshot_close(s)
}
show("rotation cases: both legs at the decision, plus cash at the decision", bind_rows(rows), width = 140L)
note("done")
close(wf_log)
