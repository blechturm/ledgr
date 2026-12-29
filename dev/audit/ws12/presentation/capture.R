# Source from a scratch directory with drafts set to the absolute WS12 draft path.
suppressPackageStartupMessages({library(ledgr); library(dplyr)})
options(cli.unicode = FALSE, cli.num_colors = 1, crayon.enabled = FALSE)
print(list(library = find.package("ledgr"), interactive = interactive()))
mode_id <- if (interactive()) "interactive" else "batch"
current <- rows <- list()
record <- function(key, x, mask = NULL) {
  old <- options()
  on.exit(options(old))
  for (w in c(48, 80, 120)) {
    options(width = w, pillar.width = w, tibble.width = w)
    lines <- capture.output(print(x))
    if (length(mask)) lines <- gsub(mask, "<temporary file>", lines, fixed = TRUE)
    current[[as.character(w)]][[key]] <<- trimws(lines, "right")
  }
  if (inherits(x, "ledgr_run_explanation")) rows[[key]] <<- x
  invisible(x)
}
# Execute the actual visible recipes by label. Capture visible results in order.
run <- function(article, labels) {
  src <- readLines(file.path(drafts, paste0(article, ".qmd")), encoding = "UTF-8")
  for (label in labels) {
    start <- match(paste0("#| label: ", label), src)
    end <- min(which(src == "```" & seq_along(src) > start))
    i <- 0L
    for (expr in parse(text = src[(start + 1L):(end - 1L)])) {
      result <- withVisible(eval(expr, parent.frame()))
      if (result$visible) {
        i <- i + 1L
        record(paste0(label, i), result$value)
      }
    }
  }
}
local({
  run("quickstart", c("seal-prices", "above-trend", "first-run",
                      "missing", "bought", "purchase"))
  record("snapshot", snapshot, snapshot$db_path)
  report <- record("full", summary(bt))
  for (view in c("completion","actions","sizing","valuation"))
    record(view, summary(bt, what = view))
  run("metrics-and-accounting", c("find-refusals", "trace-request", "reverse-lookup"))
  record("history", history)
  record("empty", history[0, ])
  record("unchanged", head(filter(history, quantity == 10,
                                  execution_outcome == "no_action"), 1))
  record("chosen", select(miss, execution_reason))
  stopifnot(nrow(refusals) == 2, nrow(buy) == 1, nrow(miss) == 1,
            miss$execution_reason == "insufficient_cash", buy$resulting_position == 10)
  close(bt)
  close(snapshot)
  record("offline", report)
  record("offline-row", buy)
  stopifnot(identical(current[["80"]]$offline, current[["80"]]$full),
            identical(current[["80"]]$"offline-row", current[["80"]]$bought1))
})
local({
  run("strategy-development", c("quarter", "plain-rule", "try-one"))
  record("pulse", pulse)
  run("strategy-development", "pipeline")
  close(pulse)
  close(snapshot)
})
local({
  run("strategy-authoring-tools", c("book", "three-choices", "additional",
                                   "reserved", "denominator", "trade-around",
                                   "contradiction", "close-book"))
})
local({
  run("sweeps", c("grid", "review"))
  record("sweep", sw)
  close(snapshot)
})
local({
  run("walk-forward", c("study", "train-and-test"))
  record("walk", wf)
  for (run_handle in wf$test_runs)
    if (inherits(run_handle, "ledgr_backtest")) close(run_handle)
  close(snapshot)
})
# Small execution controls. Both instruments use the same four sessions.
days <- as.Date("2025-01-06") + 0:3
sessions <- ledgr_facts(ledgr_facts_sessions(
  data.frame(session_date = days, status = "open",
             session_open = "14:30:05", session_close = "21:00:00"),
  venue_id = "DEMO", knowledge = "assume_effective"
))
bars <- function(id, price, dates = days) {
  data.frame(instrument_id = id, open = price, high = price, low = price,
             close = price, volume = 1000,
             ts_utc = as.POSIXct(paste(dates, "21:00:00"), tz = "UTC"))
}
s <- ledgr_snapshot_from_df(rbind(bars("AAA", 10), bars("BBB", 30)),
  snapshot_id = "pair", facts = sessions, price_basis = "split_adjusted")
pair <- function(ctx, params) c(AAA = 5, BBB = 5)
plan <- function(risk) ledgr_experiment(s, pair, opening = ledgr_opening(100),
  risk_chain = risk, cost_model = ledgr_cost_zero())
mixed <- ledgr_run(plan(ledgr_risk_none()), run_id = "mixed")
capped <- ledgr_run(plan(ledgr_risk_max_weight(0.25)), run_id = "cap")
leg <- function(b, id, d = 1L) ledgr_run_explain(b, id, bars(id, 10)$ts_utc[d])

record("paid", leg(mixed,"AAA"))
record("refusal", leg(mixed,"BBB"))
record("last", leg(mixed,"BBB",4))
record("risk", leg(capped,"AAA"))
record("fraction", leg(capped,"BBB",2))
record("intraday", ledgr_run_explain(mixed,"BBB"))
close(mixed)
close(capped)
close(s)
id <- "REGIONAL_INCOME_FUND_INSTITUTIONAL_ACCUMULATION_CLASS_A"
s <- ledgr_snapshot_from_df(bars(id, 10), snapshot_id = "long", facts = sessions)
long <- ledgr_run(ledgr_experiment(s, function(ctx, params) ctx$flat(),
  opening = ledgr_opening(100), cost_model = ledgr_cost_zero()), run_id = "wide")
record("long", leg(long,id))
close(long)
close(s)
# WS11a round 3 missing observation, with two exhaustion policies.
s <- ledgr_snapshot_from_df(bars("AAA", c(10,12,16), days[-3]),
  snapshot_id = "gap", facts = sessions, price_basis = "split_adjusted")
held_run <- function(policy) {
  study <- ledgr_experiment(s, function(ctx, params) ctx$hold(),
    opening = ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr_valuation_stale(0, exhausted = policy),
    cost_model = ledgr_cost_zero())
  ledgr_run(study, run_id = policy)
}
stopped <- held_run("refuse")
frozen <- held_run("freeze")

record("stopped", stopped)
record("prefix", summary(stopped, what = "completion"))
record("frozen", frozen)
record("marks", summary(frozen, what = "valuation"))
close(stopped)
close(frozen)
close(s)
saveRDS(list(current = current, rows = rows), paste0(mode_id, ".rds"))
for (w in names(current)) {
  lines <- unlist(Map(function(k, v) c(paste("==", k), v, ""),
                      names(current[[w]]), current[[w]]))
  writeLines(lines, paste0(mode_id, "-", w, ".txt"))
}
print(names(current[["80"]]))
