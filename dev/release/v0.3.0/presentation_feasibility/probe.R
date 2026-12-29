# Console presentation feasibility probe (release lead, 2026-12-29).
#
# Renders the introductory print surfaces of the installed q1 build at
# widths 60, 80 and 120 on small synthetic runs, through public calls only.
# Read-only against the package; every store is a disposable file under the
# work folder. Writes one text file per surface group plus stats.csv.
#
# Usage: Rscript probe.R <out_dir> <work_dir> <lib>
# The script re-launches itself once with TMPDIR set to <work_dir>.

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 3L)
out_dir <- normalizePath(args[[1L]], winslash = "/", mustWork = FALSE)
work <- normalizePath(args[[2L]], winslash = "/", mustWork = FALSE)
lib <- args[[3L]]
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(work, recursive = TRUE, showWarnings = FALSE)

if (!nzchar(Sys.getenv("LEDGR_PF_CHILD"))) {
  script <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[[1L]])
  Sys.setenv(TMPDIR = work, TMP = work, TEMP = work, LEDGR_PF_CHILD = "1")
  status <- system2(file.path(R.home("bin"), "Rscript.exe"),
                    c(shQuote(script), shQuote(out_dir), shQuote(work), shQuote(lib)))
  quit(save = "no", status = status)
}

.libPaths(c(lib, .libPaths()))
Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
suppressPackageStartupMessages(library(ledgr))
store <- function(name) file.path(work, paste0(name, "-", Sys.getpid(), ".duckdb"))

widths <- c(60L, 80L, 120L)
stats <- list()
files <- list()

# Render one surface at each width into the named group file.
render <- function(group, case, fn, at = widths) {
  for (w in at) {
    old <- options(width = w)
    txt <- tryCatch(utils::capture.output(fn()),
                    error = function(e) paste0("ERROR <", class(e)[[1L]], ">: ", conditionMessage(e)))
    options(old)
    txt <- sub(" +$", "", gsub(work, "<work>", txt, fixed = TRUE))
    dw <- nchar(txt, type = "width")
    stats[[length(stats) + 1L]] <<- data.frame(group = group, case = case, width = w,
      lines = length(txt), widest = if (length(dw)) max(dw) else 0L, over = sum(dw > w),
      blank = sum(!nzchar(txt)), stringsAsFactors = FALSE)
    files[[group]] <<- c(files[[group]], sprintf("### %s | width %d | %d lines, widest %d",
      case, w, length(txt), if (length(dw)) max(dw) else 0L), txt, "")
  }
}

# Declared-session snapshot (helper-data.R availability_snapshot, inlined):
# daily sessions 09:30-16:00 UTC, closes at 16:00, NA = no print.
session_snapshot <- function(prices, families = list(), name) {
  days <- length(prices[[1L]])
  rows <- data.frame(session_date = as.Date("2020-01-01") + seq_len(days) - 1L,
    status = "open", session_open = "09:30:00", session_close = "16:00:00")
  rows$knowledge_time <- as.POSIXct("2019-12-01", tz = "UTC")
  sessions <- ledgr_facts_sessions(rows, "TEST", timezone = "UTC", knowledge = "evidenced")
  ts <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * (seq_len(days) - 1L)
  bars <- do.call(rbind, lapply(names(prices), function(id) {
    data.frame(instrument_id = id, ts_utc = ts, open = prices[[id]], high = prices[[id]],
               low = prices[[id]], close = prices[[id]], volume = 1000, stringsAsFactors = FALSE)
  }))
  bars <- bars[!is.na(bars$close), ]
  ledgr_snapshot_from_df(bars, instruments_df = data.frame(instrument_id = names(prices)),
    facts = do.call(ledgr_facts, c(list(sessions), families)),
    price_basis = "split_adjusted", db_path = store(name))
}

# ---------------------------------------------------------------------------
# A. Quickstart journey (WS12 accepted sample dd246512 quickstart.qmd).
data("ledgr_demo_bars", package = "ledgr")
t0 <- Sys.time()
snapshot <- ledgr_snapshot_from_df(ledgr_demo_bars, snapshot_id = "prices", db_path = store("quickstart"))
render("snapshot-pulse", "quickstart snapshot print", function() print(snapshot))
above_trend <- function(ctx, params) {
  trend <- ctx$sma_20
  targets <- ctx$flat()
  if (!ledgr_passed_warmup(trend)) return(targets)
  above <- ctx$close > trend
  targets[above] <- params$qty
  targets
}
study <- ledgr_experiment(snapshot, above_trend, features = list(ledgr_ind_sma(20)),
  opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero())
bt <- ledgr_run(study, params = list(qty = 10), run_id = "first_run")
render("backtest", "quickstart print(bt)", function() print(bt))
buy <- ledgr_run_explain(bt, "DEMO_02", ledgr_utc("2018-01-26"))
miss <- ledgr_run_explain(bt, "DEMO_01", ledgr_utc("2021-12-14"))
render("explain", "quickstart single: filled buy (DEMO_02 2018-01-26)", function() print(buy))
render("explain", "quickstart single: cash refusal (DEMO_01 2021-12-14)", function() print(miss))
hist <- ledgr_run_explain(bt, "DEMO_01")
render("explain", "quickstart history (DEMO_01, all decisions)", function() print(hist))
render("explain", "quickstart history, user filter to non-no_action rows",
       function() print(hist[hist$execution_outcome != "no_action", ]))
render("explain", "quickstart single, full row as tibble (reference: what the object holds)",
       function() print(tibble::as_tibble(miss), width = Inf), at = 120L)
render("summary", "quickstart summary(bt)", function() print(summary(bt)))
for (what in c("completion", "valuation", "actions", "sizing")) {
  local({
    w <- what
    render("summary", sprintf("quickstart summary(bt, what = \"%s\")", w), function() print(summary(bt, what = w)))
  })
}
pulse <- ledgr_pulse_snapshot(snapshot, universe = c("DEMO_01", "DEMO_02"), ts_utc = "2018-01-26T00:00:00Z",
                              features = list(ledgr_ind_sma(20)), cash = 10000)
render("snapshot-pulse", "quickstart pulse snapshot print", function() print(pulse))
close(pulse)

# Sweep, review, candidate (quickstart tiny grid style, on the same study).
grid <- ledgr_strategy_grid(qty = c(5, 10, 20))
sweep <- ledgr_sweep(study, grid, seed = 2026L)
render("sweep-wf", "sweep print (3 candidates)", function() print(sweep))
review <- ledgr_sweep_review(sweep, rank_by = sharpe_ratio, n = 3L)
render("sweep-wf", "sweep review print", function() print(review))
render("sweep-wf", "candidate print", function() print(ledgr_candidate(sweep, 1L)))
close(bt)
ledgr_snapshot_close(snapshot)
timing_a <- as.numeric(difftime(Sys.time(), t0, units = "secs"))

# ---------------------------------------------------------------------------
# B. Intraday bar-native run: hourly bars, one closed trade.
ts <- as.POSIXct("2020-01-02 09:30:00", tz = "UTC") + 3600 * 0:5
intraday_bars <- data.frame(instrument_id = "AAA", ts_utc = ts, open = c(10, 11, 12, 13, 12, 11),
  high = c(10, 11, 12, 13, 12, 11) + 0.5, low = c(10, 11, 12, 13, 12, 11) - 0.5,
  close = c(10, 11, 12, 13, 12, 11), volume = 1000)
isnap <- ledgr_snapshot_from_df(intraday_bars, db_path = store("intraday"))
render("snapshot-pulse", "intraday snapshot print", function() print(isnap))
ibt <- ledgr_run(ledgr_experiment(isnap, function(ctx, params) {
  c(AAA = if (ctx$ts_utc %in% c("2020-01-02T09:30:00Z", "2020-01-02T10:30:00Z")) 5 else 0)
}, opening = ledgr_opening(cash = 100), cost_model = ledgr_cost_zero()), run_id = "intraday")
render("backtest", "intraday print(bt)", function() print(ibt))
render("explain", "intraday single: filled (2020-01-02 09:30)",
       function() print(ledgr_run_explain(ibt, "AAA", as.POSIXct("2020-01-02 09:30:00", tz = "UTC"))))
render("explain", "intraday history", function() print(ledgr_run_explain(ibt, "AAA")))
render("summary", "intraday summary(bt)", function() print(summary(ibt)))
render("snapshot-pulse", "intraday pulse snapshot print",
       function() { p <- ledgr_pulse_snapshot(isnap, "AAA", "2020-01-02T11:30:00Z"); on.exit(close(p)); print(p) })
close(ibt)
ledgr_snapshot_close(isnap)

# ---------------------------------------------------------------------------
# C. Incomplete run with cash refusals (test-completion-and-valuation-disclosure.R
# "both first screens" fixture): AAA has no mark on day 3 under a zero-session
# horizon, so the run stops INCOMPLETE; BBB's six shares never fit the cash.
csnap <- session_snapshot(list(AAA = c(10, 10, NA, 10), BBB = rep(10, 4)), name = "stopped")
cbt <- ledgr_run(ledgr_experiment(csnap, function(ctx, params) c(AAA = 2, BBB = 6),
  opening = ledgr_opening(50, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
  cost_model = ledgr_cost_zero(), valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse")),
  run_id = "first-screen")
render("snapshot-pulse", "declared-session snapshot print", function() print(csnap))
render("backtest", "incomplete + refusals print(bt)", function() print(cbt))
render("summary", "incomplete + refusals summary(bt)", function() print(summary(cbt)))
render("summary", "incomplete summary(bt, what = \"completion\")", function() print(summary(cbt, what = "completion")))
render("summary", "incomplete summary(bt, what = \"valuation\")", function() print(summary(cbt, what = "valuation")))
render("explain", "incomplete single: BBB cash refusal (day 1)",
       function() print(ledgr_run_explain(cbt, "BBB", as.POSIXct("2020-01-01 16:00:00", tz = "UTC"))))
render("explain", "incomplete history: BBB", function() print(ledgr_run_explain(cbt, "BBB")))
render("explain", "incomplete history: AAA (held, then stop)", function() print(ledgr_run_explain(cbt, "AAA")))
close(cbt)
ledgr_snapshot_close(csnap)

# ---------------------------------------------------------------------------
# D. Frozen valuation written off by assumption.
at <- as.POSIXct("2020-01-04 16:00:00", tz = "UTC")
terminal <- ledgr_facts_lifetime(data.frame(instrument_id = "AAA", effective_from = at,
  knowledge_time = at - 1, assertion = "known_inactive", terminal_event = "bankruptcy"))
fsnap <- session_snapshot(list(AAA = c(10, NA, NA, NA, NA), CLOCK = rep(1, 5)), families = list(terminal), name = "frozen")
fbt <- ledgr_run(ledgr_experiment(fsnap, function(ctx, params) ctx$hold(),
  opening = ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
  valuation_policy = ledgr_valuation_stale(0, exhausted = "freeze"), cost_model = ledgr_cost_zero()),
  run_id = "frozen")
render("backtest", "frozen print(bt)", function() print(fbt))
render("summary", "frozen summary(bt)", function() print(summary(fbt)))
render("explain", "frozen history: AAA", function() print(ledgr_run_explain(fbt, "AAA")))
render("explain", "frozen history as tibble: mark and holding columns the print omits",
       function() print(tibble::as_tibble(ledgr_run_explain(fbt, "AAA"))[c("ts_utc", "held", "quantity",
         "target_after_risk", "resulting_position", "mark_source", "mark_age", "completion_status")]), at = 120L)
close(fbt)
ledgr_snapshot_close(fsnap)

# ---------------------------------------------------------------------------
# E. Requested versus achieved: a risk cap changes the target (before risk
# 100 shares), and a halted instrument refuses its fill.
rsnap <- session_snapshot(list(AAA = rep(10, 4), BBB = rep(10, 4)), name = "risk")
rbt <- ledgr_run(ledgr_experiment(rsnap, function(ctx, params) c(AAA = 100, BBB = 0),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero(), risk_chain = ledgr_risk_max_weight(0.3)),
  run_id = "risk-capped")
render("explain", "risk-capped single: target 100 before risk (day 1)",
       function() print(ledgr_run_explain(rbt, "AAA", as.POSIXct("2020-01-01 16:00:00", tz = "UTC"))))
render("explain", "risk-capped history", function() print(ledgr_run_explain(rbt, "AAA")))
render("explain", "risk-capped single as tibble: requested vs achieved columns",
       function() print(tibble::as_tibble(ledgr_run_explain(rbt, "AAA",
         as.POSIXct("2020-01-01 16:00:00", tz = "UTC")))[c("quantity", "target_before_risk",
         "target_after_risk", "execution_outcome", "execution_reason", "resulting_position")]), at = 120L)
close(rbt)
ledgr_snapshot_close(rsnap)

status <- ledgr_facts_trading_status(data.frame(instrument_id = c("AAA", "BBB"),
  effective_from = as.POSIXct("2019-12-31", tz = "UTC"), status = c("active", "halted"), source = "t"),
  knowledge = "assume_effective")
hsnap <- session_snapshot(list(AAA = rep(10, 4), BBB = rep(10, 4)), families = list(status), name = "halted")
# A target of 1 on the halted BBB refuses the run (restricted targets must hold
# the current quantity), so the strategy holds BBB and buys AAA; the
# explanation then carries the restriction in columns the print does not show.
hbt <- tryCatch(ledgr_run(ledgr_experiment(hsnap, function(ctx, params) {
  t <- ctx$hold()
  t[["AAA"]] <- 1
  t
}, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero()), run_id = "halted"), error = function(e) e)
if (inherits(hbt, "ledgr_backtest")) {
  render("explain", "halted single: BBB restricted (day 1)",
         function() print(ledgr_run_explain(hbt, "BBB", as.POSIXct("2020-01-01 16:00:00", tz = "UTC"))))
  render("explain", "halted single as tibble: restriction columns",
         function() print(tibble::as_tibble(ledgr_run_explain(hbt, "BBB", as.POSIXct("2020-01-01 16:00:00",
           tz = "UTC")))[c("member", "held", "target_restricted", "target_restriction_reason",
           "execution_outcome", "execution_reason", "mark_source", "completion_status")]), at = 120L)
  render("backtest", "halted print(bt)", function() print(hbt))
  close(hbt)
} else {
  files[["explain"]] <- c(files[["explain"]], paste("### halted case not reachable:", conditionMessage(hbt)), "")
}
ledgr_snapshot_close(hsnap)

# ---------------------------------------------------------------------------
# F. Walk-forward (walk-forward vignette shape, two demo instruments, 2019).
wbars <- ledgr_demo_bars[ledgr_demo_bars$instrument_id %in% c("DEMO_01", "DEMO_02") &
  ledgr_demo_bars$ts_utc >= ledgr_utc("2019-01-01") & ledgr_demo_bars$ts_utc <= ledgr_utc("2019-12-31"), ]
wsnap <- ledgr_snapshot_from_df(wbars, db_path = store("walk"), snapshot_id = "walk_forward_demo")
wexp <- ledgr_experiment(wsnap, ledgr_demo_sma_crossover_strategy(),
  features = ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("fast_n")), slow = ledgr_ind_sma(ledgr_param("slow_n"))),
  opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero())
folds <- ledgr_folds_rolling(start = "2019-01-01", end = "2019-07-31", train_window = "3 months",
  test_window = "1 month", step = "1 month")
wgrid <- ledgr_grid_cross(features = ledgr_feature_grid(fast_n = c(5L, 10L), slow_n = 20L, .filter = fast_n < slow_n),
  strategy = ledgr_strategy_grid(qty = 5, threshold = 0))
wf <- ledgr_walk_forward(wexp, grid = wgrid, folds = folds, selection_rule = ledgr_rule_argmax("sharpe_ratio"), seed = 2026L)
render("sweep-wf", "walk-forward print", function() print(wf))
ledgr_snapshot_close(wsnap)

# ---------------------------------------------------------------------------
# G. ANSI: the cat()-based prints never emit escapes; tibble-backed prints
# may when colour is forced (an interactive console with colour support).
ansi <- function(fn) {
  old <- options(cli.num_colors = 256L, crayon.enabled = TRUE, width = 80L)
  on.exit(options(old))
  txt <- utils::capture.output(fn())
  sum(grepl("\033[", txt, fixed = TRUE))
}
asnap <- ledgr_snapshot_from_df(ledgr_demo_bars[ledgr_demo_bars$instrument_id %in% c("DEMO_01", "DEMO_02") &
  ledgr_demo_bars$ts_utc <= ledgr_utc("2018-12-31"), ], db_path = store("ansi"))
aexp <- ledgr_experiment(asnap, above_trend, features = list(ledgr_ind_sma(20)),
  opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero())
abt <- ledgr_run(aexp, params = list(qty = 10), run_id = "ansi")
asweep <- ledgr_sweep(aexp, ledgr_strategy_grid(qty = c(5, 10)), seed = 1L)
ansi_rows <- data.frame(surface = c("print(bt)", "summary(bt)", "explain single", "explain history",
  "sweep", "snapshot"), lines_with_escape_when_colour_forced = c(
  ansi(function() print(abt)), ansi(function() print(summary(abt))),
  ansi(function() print(ledgr_run_explain(abt, "DEMO_01", ledgr_utc("2018-03-01")))),
  ansi(function() print(ledgr_run_explain(abt, "DEMO_01"))), ansi(function() print(asweep)),
  ansi(function() print(asnap))))
close(abt)
ledgr_snapshot_close(asnap)

# ---------------------------------------------------------------------------
for (group in names(files)) writeLines(files[[group]], file.path(out_dir, paste0(group, ".txt")), useBytes = TRUE)
utils::write.csv(do.call(rbind, stats), file.path(out_dir, "stats.csv"), row.names = FALSE)
utils::write.csv(ansi_rows, file.path(out_dir, "ansi.csv"), row.names = FALSE)
writeLines(c(sprintf("ledgr %s from the q1 library", as.character(utils::packageVersion("ledgr"))),
  sprintf("R %s; interactive() = %s; quickstart block %.1f s", getRversion(), interactive(), timing_a)),
  file.path(out_dir, "meta.txt"))
cat("PROBE_DONE\n")
