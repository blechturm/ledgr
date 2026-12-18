# Cut 44, LDG-3350: fractional sizing through the lifecycle of one
# experiment, as named checks.
#
#   Rscript lifecycle_probe.R <library> <out csv>
#
# A declared-session book (BTC on 1e-5 steps, ETH on 0.001, AAA in whole
# units) and a bar-native copy of it. Checked: targets on the declared grid;
# inspection equals the run's first pulse; a sweep with one worker and with
# two; save and open; promotion of the reopened candidate, also into
# experiments with another declaration; reopening the run; walk-forward,
# its candidate and a second call on the same session; the compiled
# spot-FIFO sweep path against the R path on the bar-native book, and its
# refusal on declared sessions; a raw off-grid target. Exit status 1 when a
# check fails.
a <- commandArgs(TRUE)
stopifnot(length(a) == 2L)
.libPaths(c(a[[1L]], .libPaths()))
suppressPackageStartupMessages(library(ledgr))
stopifnot(identical(
  tolower(normalizePath(dirname(getNamespaceInfo(asNamespace("ledgr"), "path")), winslash = "/")),
  tolower(normalizePath(a[[1L]], winslash = "/"))))
options(warn = 1)
rows <- new.env()
rows$x <- list()
check <- function(name, ok, detail = "") {
  rows$x[[length(rows$x) + 1L]] <- data.frame(check = name, ok = isTRUE(ok), detail = as.character(detail)[[1L]],
    stringsAsFactors = FALSE)
}
# A weighted target is g(k) = fl(k / n); an add target is fl(H + g(k)) and a
# fill is the difference of two targets, so either can sit a few ulps off
# k / n. On the grid here means within 1e-6 of a step count.
on_grid <- function(x, digits) all(abs(x * 10^digits - round(x * 10^digits)) < 1e-6)
# Stored policies are read back with their members in canonical key order;
# the product compares them through its strict reader, and so does this.
policy <- function(x) ledgr:::ledgr_quantity_step_policy(x)

ids <- c("AAA", "BTC", "ETH")
ts <- as.POSIXct("2024-01-01 16:00:00", tz = "UTC") + 86400 * 0:23
book <- do.call(rbind, lapply(seq_along(ids), function(j) {
  step <- seq_along(ts)
  base <- c(AAA = 151.37, BTC = 42123.17, ETH = 2311.9)[[j]]
  close <- base * (1 + ((step * 7 + j * 3) %% 11 - 5) / 97)
  open <- base * (1 + ((step * 5 + j * 2) %% 13 - 6) / 113)
  data.frame(instrument_id = ids[[j]], ts_utc = ts, open = open, high = pmax(open, close) * 1.001,
    low = pmin(open, close) * 0.999, close = close, volume = 1000, stringsAsFactors = FALSE)
}))
sessions <- ledgr_facts(ledgr_facts_sessions(data.frame(session_date = as.Date(ts), status = "open",
  session_open = "09:30:00", session_close = "16:00:00", knowledge_time = ts - 86400), venue_id = "TEST", timezone = "UTC"))
declared <- ledgr_snapshot_from_df(book, facts = sessions, db_path = tempfile(fileext = ".duckdb"))
bar_native <- ledgr_snapshot_from_df(book, db_path = tempfile(fileext = ".duckdb"))

strategy <- function(ctx, params) {
  k <- ctx$state$k + 1L
  targets <- switch(as.character(k %% 4L),
    "1" = ledgr_target_rebalance(ctx, weights = c(AAA = 0.3, BTC = params$w, ETH = 0.3), invest_fraction = 0.95),
    "3" = ledgr_target_adjust(ctx, add_value = c(BTC = 1500, ETH = 700, AAA = 400)),
    ctx$hold())
  ledgr_strategy_result(targets, k = k)
}
steps <- c(BTC = 1e-5, ETH = 0.001)
make <- function(snapshot, quantity_step = steps) {
  ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = 250000),
    cost_model = ledgr_cost_chain(ledgr_cost_spread_bps(10), ledgr_cost_notional_bps_fee(5)),
    portfolio_state = list(k = 0L), quantity_step = quantity_step)
}
exp <- make(declared)
params <- list(w = 0.3)

# ---- A run, on the grid ------------------------------------------------------
bt <- ledgr_run(exp, params = params, run_id = "life-run", seed = 5L)
diag <- as.data.frame(ledgr_results(bt, "diagnostics"))
sizing <- diag[diag$stage == "sizing", ]
fills <- as.data.frame(ledgr_results(bt, "fills"))
check("the run sizes BTC on 1e-5, ETH on 0.001 and AAA in whole units",
  on_grid(sizing$quantity[sizing$instrument_id == "BTC"], 5) && on_grid(sizing$quantity[sizing$instrument_id == "ETH"], 3) &&
    on_grid(sizing$quantity[sizing$instrument_id == "AAA"], 0),
  paste(utils::head(sizing$quantity[sizing$instrument_id == "BTC"], 3L), collapse = " "))
# The detail is the sha256 of the fills' exact bytes, to compare platforms.
fill_bytes <- digest::digest(writeBin(as.numeric(c(fills$qty, fills$price, fills$fee)), raw(), endian = "big"),
  algo = "sha256", serialize = FALSE)
check("BTC and ETH fill fractional quantities", any(fills$qty[fills$instrument_id == "BTC"] %% 1 != 0) &&
  any(fills$qty[fills$instrument_id == "ETH"] %% 1 != 0), paste(nrow(fills), "fills", fill_bytes))
check("the config records the policy", identical(policy(bt$config$sizing$quantity_step), exp$quantity_step))
shown <- utils::capture.output(summary(bt))
check("the run summary lists the steps", any(shown == "  Quantity steps: BTC 0.00001, ETH 0.001."))
equity <- ledgr_results(bt, "equity")$equity
close(bt)

# ---- Inspection equals the run's first pulse --------------------------------
first <- sizing[sizing$ts_utc == min(sizing$ts_utc), ]
pulse <- ledgr_pulse_snapshot(exp, params = params, ts_utc = ts[[1L]])
inspected <- ledgr_target_rebalance(pulse, weights = c(AAA = 0.3, BTC = params$w, ETH = 0.3), invest_fraction = 0.95)
close(pulse)
check("inspection gives the run's first-pulse targets",
  identical(unname(c(inspected)[first$instrument_id]), first$quantity), paste(c(inspected), collapse = " "))

# ---- Sweeps: workers, save, open --------------------------------------------
grid <- ledgr_grid_named(low = list(strategy = list(w = 0.2)), mid = list(strategy = list(w = 0.3)))
one <- ledgr_sweep(exp, grid, seed = 5L)
metric_cols <- c("final_equity", "total_return", "max_drawdown", "n_trades", "execution_seed")
# Two workers need the optional package mirai; without it the two checks
# are reported as not run, never as passed.
if (requireNamespace("mirai", quietly = TRUE)) {
  two <- ledgr_sweep(exp, grid, seed = 5L, workers = 2L)
    check("a sweep with two workers equals one worker", identical(as.data.frame(one)[metric_cols], as.data.frame(two)[metric_cols]))
  check("two workers retain equal returns and closed trades", {
    keep <- ledgr_sweep_retention(returns = "completed", trades = "closed")
    a1 <- ledgr_sweep(exp, grid, seed = 5L, retain = keep)
    a2 <- ledgr_sweep(exp, grid, seed = 5L, retain = keep, workers = 2L)
    drop_id <- function(x) as.data.frame(x)[setdiff(names(x), "sweep_id")]
    identical(drop_id(ledgr_sweep_returns(a1)), drop_id(ledgr_sweep_returns(a2))) &&
      identical(drop_id(ledgr_sweep_trades(a1)), drop_id(ledgr_sweep_trades(a2)))
  })
  check("the worker candidates record the policy",
    all(vapply(two$provenance, function(p) identical(policy(p$quantity_step), exp$quantity_step), logical(1))))
} else {
  cat("NOT RUN: the two-worker checks (mirai is not installed)\n")
}
check("the sweep's mid candidate equals the committed run",
  identical(one$final_equity[one$candidate_id == "mid"], utils::tail(equity, 1L)))
ledgr_sweep_save(one, declared, sweep_id = "life-sweep")
opened <- ledgr_sweep_open(declared, "life-sweep")
check("a reopened sweep keeps its metrics", identical(as.data.frame(opened)[metric_cols], as.data.frame(one)[metric_cols]))
candidate <- ledgr_candidate(opened, "mid")
key <- ledgr_candidate_reproduction_key(candidate)
check("the reopened candidate's key binds the policy", identical(key$sizing$quantity_step, exp$quantity_step))

# ---- Promotion, also into experiments with another declaration -------------
fills_of <- function(run) {
  out <- as.data.frame(ledgr_results(run, "fills"))
  out[c("instrument_id", "side", "qty", "price", "fee")]
}
r <- ledgr_run_open(declared, "life-run")
run_fills <- fills_of(r)
close(r)
for (target in list(list("the same declaration", exp), list("whole units", make(declared, NULL)),
                    list("another declaration", make(declared, c(BTC = 0.1, AAA = 0.01))))) {
  promoted <- suppressWarnings(ledgr_promote(target[[2L]], candidate, run_id = paste("promoted", target[[1L]])))
  check(paste("promotion into an experiment with", target[[1L]], "replays the candidate's steps"),
    identical(fills_of(promoted), run_fills) && identical(policy(promoted$config$sizing$quantity_step), exp$quantity_step))
  close(promoted)
}

# ---- Reopen ------------------------------------------------------------------
reopened <- ledgr_run_open(declared, "life-run")
check("a reopened run keeps the policy and its fills",
  identical(policy(reopened$config$sizing$quantity_step), exp$quantity_step) && identical(fills_of(reopened), run_fills))
close(reopened)

# ---- Walk-forward -------------------------------------------------------------
folds <- ledgr_folds_rolling("2024-01-01", "2024-01-25", train_window = "8 days", test_window = "6 days")
wf_grid <- ledgr_grid_named(low = list(strategy = list(w = 0.2)), mid = list(strategy = list(w = 0.3)))
wf <- ledgr_walk_forward(exp, wf_grid, folds, ledgr_rule_argmax("annualized_return"), seed = 12L)
test_configs <- lapply(wf$test_runs, function(r) policy(r$config$sizing$quantity_step))
check("every walk-forward test run records the policy",
  length(test_configs) > 0L && all(vapply(test_configs, identical, logical(1), exp$quantity_step)), length(test_configs))
wf_fills <- do.call(rbind, lapply(wf$test_runs, fills_of))
check("walk-forward test runs fill BTC on its grid", nrow(wf_fills) > 0L && on_grid(wf_fills$qty[wf_fills$instrument_id == "BTC"], 5))
wf_key <- ledgr_candidate_reproduction_key(ledgr_candidate(wf, 1L))
check("a walk-forward candidate's key binds the policy", identical(wf_key$sizing$quantity_step, exp$quantity_step))
whole_wf <- ledgr_walk_forward(make(declared, NULL), wf_grid, folds, ledgr_rule_argmax("annualized_return"), seed = 12L)
check("the walk-forward session and candidate keys differ from whole units",
  !identical(wf$session_id, whole_wf$session_id) && !any(wf$scores$candidate_key %in% whole_wf$scores$candidate_key))
again <- ledgr_walk_forward(exp, wf_grid, folds, ledgr_rule_argmax("annualized_return"), seed = 12L)
check("a second call on the same session reproduces its runs",
  identical(again$session_id, wf$session_id) && identical(do.call(rbind, lapply(again$test_runs, fills_of)), wf_fills))
# The extracted walk-forward candidate, promoted into a whole-unit
# experiment, runs on its recorded steps.
wf_promoted <- suppressWarnings(ledgr_promote(make(declared, NULL), ledgr_candidate(wf, 1L), run_id = "wf-promoted"))
wf_promoted_fills <- fills_of(wf_promoted)
check("a promoted walk-forward candidate runs on its recorded steps",
  identical(policy(wf_promoted$config$sizing$quantity_step), exp$quantity_step) && nrow(wf_promoted_fills) > 0L &&
    on_grid(wf_promoted_fills$qty[wf_promoted_fills$instrument_id == "BTC"], 5))
close(wf_promoted)
invisible(lapply(c(wf$test_runs, whole_wf$test_runs, again$test_runs), close))

# ---- Recovery of an interrupted attempt ---------------------------------------
# The same experiment, interrupted at its tenth session and then run again
# under the same run id, against an uninterrupted run.
# Preflight admits only self-contained strategies, so this one repeats the
# strategy's body after its interrupt.
interrupting <- function(ctx, params) {
  if (isTRUE(getOption("cut44.interrupt")) && identical(ctx$ts_utc, params$stop_at)) rlang::interrupt()
  k <- ctx$state$k + 1L
  targets <- switch(as.character(k %% 4L),
    "1" = ledgr::ledgr_target_rebalance(ctx, weights = c(AAA = 0.3, BTC = params$w, ETH = 0.3), invest_fraction = 0.95),
    "3" = ledgr::ledgr_target_adjust(ctx, add_value = c(BTC = 1500, ETH = 700, AAA = 400)),
    ctx$hold())
  ledgr::ledgr_strategy_result(targets, k = k)
}
params_i <- c(params, list(stop_at = format(ts[[10L]], "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")))
exp_i <- ledgr_experiment(declared, interrupting, opening = ledgr_opening(cash = 250000),
  cost_model = ledgr_cost_chain(ledgr_cost_spread_bps(10), ledgr_cost_notional_bps_fee(5)),
  portfolio_state = list(k = 0L), quantity_step = steps)
old <- options(cut44.interrupt = TRUE)
interrupted <- tryCatch(ledgr_run(exp_i, params = params_i, run_id = "life-recovered", seed = 5L),
  interrupt = function(e) "interrupted")
options(old)
recovered <- ledgr_run(exp_i, params = params_i, run_id = "life-recovered", seed = 5L)
fresh <- ledgr_run(exp_i, params = params_i, run_id = "life-fresh", seed = 5L)
check("an interrupted attempt recovered under its run id equals an uninterrupted run",
  identical(interrupted, "interrupted") && identical(fills_of(recovered), fills_of(fresh)) &&
    identical(policy(recovered$config$sizing$quantity_step), exp$quantity_step) &&
    identical(ledgr_results(recovered, "equity")$equity, ledgr_results(fresh, "equity")$equity))
close(recovered)
close(fresh)

# ---- One effective step changed, executed ---------------------------------------
# BTC on 1e-4 instead of 1e-5, everything else fixed; and the three
# whole-unit spellings.
other <- make(declared, c(BTC = 1e-4, ETH = 0.001))
hash_of <- function(e, id) {
  r <- ledgr_run(e, params = params, run_id = id, seed = 5L)
  on.exit(close(r))
  ledgr:::config_hash(r$config)
}
check("one changed step changes the executed run's config_hash",
  !identical(hash_of(exp, "one-step-a"), hash_of(other, "one-step-b")))
whole_hashes <- c(
  omitted = hash_of(ledgr_experiment(declared, strategy, opening = ledgr_opening(cash = 250000),
    cost_model = ledgr_cost_chain(ledgr_cost_spread_bps(10), ledgr_cost_notional_bps_fee(5)),
    portfolio_state = list(k = 0L)), "whole-omitted"),
  null = hash_of(make(declared, NULL), "whole-null"),
  ones = hash_of(make(declared, c(AAA = 1, BTC = 1, ETH = 1)), "whole-ones"))
check("the three whole-unit spellings give one executed config_hash", length(unique(whole_hashes)) == 1L)
saved_key <- function(e, id) {
  s <- ledgr_sweep(e, ledgr_grid_named(mid = list(strategy = list(w = 0.3))), seed = 5L)
  ledgr_sweep_save(s, declared, sweep_id = id)
  cand <- ledgr_candidate(ledgr_sweep_open(declared, id), "mid")
  p <- suppressWarnings(ledgr_promote(make(declared, NULL), cand, run_id = paste0(id, "-promoted")))
  on.exit(close(p))
  list(key = digest::digest(ledgr_candidate_reproduction_key(cand), algo = "sha256"), promoted = ledgr:::config_hash(p$config),
    policy = policy(p$config$sizing$quantity_step))
}
a_saved <- saved_key(exp, "one-step-sweep-a")
b_saved <- saved_key(other, "one-step-sweep-b")
check("one changed step changes the reopened reproduction key and the promoted config_hash",
  !identical(a_saved$key, b_saved$key) && !identical(a_saved$promoted, b_saved$promoted) &&
    identical(a_saved$policy, exp$quantity_step) && identical(b_saved$policy, other$quantity_step))

# ---- Compiled spot-FIFO and raw targets ---------------------------------------
native <- make(bar_native)
retain_all <- ledgr_sweep_retention(returns = "completed", trades = "closed")
r_path <- ledgr_sweep(native, grid, seed = 5L, retain = retain_all)
compiled <- ledgr_sweep(native, grid, seed = 5L, retain = retain_all, compiled_accounting_model = "spot_fifo")
no_id <- function(x) as.data.frame(x)[setdiff(names(x), "sweep_id")]
check("the bar-native compiled spot-FIFO sweep equals the R path in metrics, retained returns and closed trades",
  identical(as.data.frame(r_path)[metric_cols], as.data.frame(compiled)[metric_cols]) &&
    identical(no_id(ledgr_sweep_returns(r_path)), no_id(ledgr_sweep_returns(compiled))) &&
    identical(no_id(ledgr_sweep_trades(r_path)), no_id(ledgr_sweep_trades(compiled))) &&
    nrow(no_id(ledgr_sweep_trades(r_path))) > 0L, nrow(no_id(ledgr_sweep_trades(r_path))))
refused <- tryCatch(ledgr_sweep(exp, grid, compiled_accounting_model = "spot_fifo"), error = function(e) e)
check("declared sessions refuse the compiled path", inherits(refused, "ledgr_compiled_availability_unsupported"))
raw <- ledgr_experiment(declared, function(ctx, params) c(AAA = 0, BTC = 0.1234567891, ETH = 0),
  opening = ledgr_opening(cash = 250000), cost_model = ledgr_cost_zero(), quantity_step = steps)
rb <- ledgr_run(raw, run_id = "raw-off-grid")
check("a raw off-grid target fills as given", identical(as.data.frame(ledgr_results(rb, "fills"))$qty, 0.1234567891))
close(rb)

ledgr_snapshot_close(declared)
ledgr_snapshot_close(bar_native)
out <- do.call(rbind, rows$x)
utils::write.csv(out, a[[2L]], row.names = FALSE, fileEncoding = "UTF-8")
cat("LIFECYCLE checks", nrow(out), "failed", sum(!out$ok), "\n")
if (any(!out$ok)) {
  print(out[!out$ok, ], row.names = FALSE)
  quit(status = 1L)
}
