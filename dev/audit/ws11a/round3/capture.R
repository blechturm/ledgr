# Round 3 (WS11a, 2026-12-26): Round 1 capture plus native results, new
# readers, large and many-row cases. Public API only. Rscript --vanilla.
suppressPackageStartupMessages(library(ledgr))
args <- commandArgs(TRUE)
out <- normalizePath(args[1], mustWork = TRUE)
stopifnot(length(args) == 2L)
cat(R.version.string, "\n")
for (pkg in c("ledgr", "duckdb", "tibble", "pillar", "TTR", "xts")) {
  if (length(find.package(pkg, quiet = TRUE))) cat(pkg, as.character(packageVersion(pkg)), "\n")
}
options(crayon.enabled = FALSE, cli.num_colors = 1, pillar.sigfig = 3)
Sys.setenv(TZ = "UTC")
set.seed(11)
captures <- list()
errors <- character()
show_case <- function(id, expr, section = group, expected_error = FALSE) {
  call <- deparse(substitute(expr), width.cutoff = 96L)
  stopifnot(is.null(captures[[id]]))
  code <- substitute(expr)
  env <- parent.frame()
  ans <- list()
  for (w in c(80, 120)) {
    options(width = w, pillar.width = w)
    conditions <- character()
    note <- function(c) {
      conditions <<- c(conditions, paste(class(c)[1], conditionMessage(c)))
      if (inherits(c, "warning")) invokeRestart("muffleWarning") else invokeRestart("muffleMessage")
    }
    value <- NULL
    failed <- FALSE
    printed <- NULL
    lines <- capture.output(tryCatch(withCallingHandlers({
      value <- withVisible(eval(code, env))
      if (value$visible) printed <- withVisible(print(value$value))
    }, warning = note, message = note), error = function(e) {
      failed <<- TRUE
      conditions <<- c(conditions, paste(class(e)[1], conditionMessage(e)))
    }))
    if (failed != expected_error) {
      errors <<- unique(c(errors, id))
      message(id," ",paste(conditions,collapse=" "))
    }
    ans[[as.character(w)]] <- list(text = lines, notes = conditions,
      class = if (failed) "error" else paste(class(value$value), collapse = "/"),
      visible = if (failed) NA else value$visible,
      print_return = if (is.null(printed)) "-" else paste(
        class(printed$value)[1], if (printed$visible) "visible" else "invisible"))
  }
  captures[[id]] <<- list(group = section, call = call, views = ans)
  invisible(NULL)
}
# Cut 58 retired ledgr_run_completion(), ledgr_valuation_summary() and
# ledgr_corporate_action_summary() for summary(bt, what = ). A focused case
# records the public call of the build being captured, so the gallery replays
# on builds before and after the retirement.
summary_what <- "what" %in% names(formals(getS3method("summary", "ledgr_backtest")))
show_focused <- function(id, what) {
  retired <- c(completion = "ledgr_run_completion", valuation = "ledgr_valuation_summary",
               actions = "ledgr_corporate_action_summary")
  call <- if (summary_what) bquote(summary(bt, what = .(what))) else as.call(list(as.name(retired[[what]]), quote(bt)))
  eval(bquote(show_case(.(id), .(call))), parent.frame())
}
db <- file.path(out, "author.duckdb")
copy <- file.path(out, "recipient.duckdb")
stopifnot(args[2] %in% c("read", "make"))
if (args[2] == "read") {
  stopifnot(!length(find.package("TTR", quiet = TRUE)), !file.exists(db))
  checksum <- unname(tools::md5sum(file.path(out, "moved.duckdb")))
  group <- "Copied store without TTR"
  s <- ledgr_snapshot_open(copy, verify = TRUE)
  bt <- ledgr_run_open(s, "ttr-sma")
  stopifnot(identical(readRDS(file.path(out, "control.rds")),
                      list(ledgr_results(bt, "equity"), ledgr_run_explain(bt, "AAA"))))
  show_case("reopened", bt)
  show_case("metadata", ledgr_run_info(s, "ttr-sma"))
  show_focused("copied-completion", "completion")
  show_case("copied-explanation", ledgr_run_explain(bt, "AAA"))
  stopifnot(grepl("order_units", ledgr_run_strategy(s, "ttr-sma")$strategy_source_text, fixed = TRUE))
  show_case("copied-source", ledgr_run_strategy(s, "ttr-sma"))
  show_case("copied-equity", ledgr_results(bt, "equity"))
  show_case("copied-reconciliation", ledgr_results(bt, "reconciliation"))
  show_case("copied-diagnostics", ledgr_results(bt, "diagnostics"))
  show_case("copied-runs", ledgr_run_list(s))
  # No public reader lists sessions; the author supplied the ID out of band.
  session_id <- readRDS(file.path(out, "session.rds"))
  show_case("copied-grid", ledgr_walk_forward_grid(s, session_id))
  show_case("copied-session", ledgr_walk_forward_open(s, session_id))
  close(bt)
  ledgr_snapshot_close(s)
  stopifnot(!"TTR" %in% loadedNamespaces(), identical(unname(tools::md5sum(copy)), checksum))
} else {
  stopifnot(!file.exists(db), !file.exists(copy))
  group <- "Three bars and three outcomes"
  bars <- function(day, price) data.frame(
    ts_utc = as.POSIXct(day, tz = "UTC"), instrument_id = "AAA",
    open = price, high = price, low = price, close = price, volume = 1000)
  first <- as.Date("2025-01-06")
  small <- bars(first + 0:2, c(45, 60, 60))
  s <- ledgr_snapshot_from_df(small, snapshot_id = "three", price_basis = "split_adjusted")
  hold <- function(ctx, params) {
    if (ctx$ts_utc == ledgr_utc("2025-01-06 00:00:00")) {
      target <- ctx$flat()
      target[] <- params$qty
      return(target)
    }
    ctx$hold()
  }
  ex <- ledgr_experiment(s, hold, opening = ledgr_opening(100), cost_model = ledgr_cost_zero())
  show_case("empty", ledgr_run_list(s))
  for (qty in 0:2) {
    id <- c("flat", "held", "refused")[qty + 1L]
    bt <- ledgr_run(ex, params = list(qty = qty), run_id = id)
    show_case(id, bt)
    show_case(paste0(id, "-summary"), summary(bt))
    show_case(paste0(id, "-why"), ledgr_run_explain(bt, "AAA"))
    show_focused(paste0(id, "-completion"), "completion")
    show_case(paste0(id, "-fills"), ledgr_results(bt, "fills"))
    show_case(paste0(id, "-diagnostics"), ledgr_results(bt, "diagnostics"))
    show_case(paste0(id, "-trades"), ledgr_results(bt, "trades"))
    stopifnot(nrow(ledgr_results(bt, "trades")) == 0,
              nrow(ledgr_results(bt, "fills")) == as.integer(qty == 1))
    why <- ledgr_run_explain(bt, "AAA")
    stopifnot(why$target_after_risk[1] == qty, why$resulting_position[1] == as.integer(qty == 1),
              identical(why$execution_reason[1] == "insufficient_cash", qty == 2))
    if (qty == 2) show_case("one-decision", ledgr_run_explain(bt, "AAA", small$ts_utc[1]))
    show_case(paste0(id, "-focused"), why[, c("ts_utc", "target_after_risk", "execution_outcome", "execution_reason", "resulting_position")])
    if (qty == 2) {
      rows <- ledgr_results(bt, "diagnostics")
      show_case("refused-timing", as.data.frame(rows)[rows$stage == "execution",
        c("decision_ts_utc", "execution_ts_utc", "reason_code", "target_after_risk")])
    }
    close(bt)
  }
  show_case("books", ledgr_run_list(s))
  show_case("comparison", ledgr_run_compare(s))
  ledgr_snapshot_close(s)

  group <- "Calendar, history and incomplete valuation"
  dates <- first + 0:9
  sessions <- ledgr_facts_sessions(data.frame(session_date = dates, status = "open",
    session_open = "09:00:00", session_close = "16:00:00"), venue_id = "DEMO",
    knowledge = "assume_effective")
  facts <- ledgr_facts(sessions)
  sparse <- bars(dates[-4], c(10,12,14,20,18,16,11,9,8))
  sparse$ts_utc <- sparse$ts_utc + 16 * 3600
  show_case("sessions", sessions)
  show_case("facts", facts)
  show_case("validation", ledgr_facts_validate(facts, sparse))
  show_case("versions", ledgr_facts_history(facts, "sessions", "DEMO"))
  show_case("resolution", ledgr_facts_resolve(facts, "sessions", "DEMO", sparse$ts_utc[5]))
  s <- ledgr_snapshot_from_df(sparse, facts = facts, price_basis = "split_adjusted")
  median3 <- ledgr_indicator("median_3", fn = function(window) stats::median(window$close),
                             requires_bars = 3L, history_class = "bounded", required_fields = "close")
  dev <- ledgr_indicator_dev(s, "AAA", sparse$ts_utc[4], lookback = 3L)
  show_case("test-median", dev$test(function(window) stats::median(window$close)))
  close(dev)
  for (mode in c("raw", "default")) {
    policy <- if (mode == "raw") ledgr_history_policy(price_carry = NULL, output_carry = NULL) else ledgr_history_policy()
    experiment <- ledgr_experiment(s, function(ctx, params) ctx$hold(), features = list(median3),
        universe = "AAA", opening = ledgr_opening(1000), history_policy = policy, cost_model = ledgr_cost_zero())
    pulse <- ledgr_pulse_snapshot(experiment, ts_utc = dates[10])
    h <- ledgr_history_frame(pulse, feature = "median_3", lookback = Inf, min_observations = 0, layout = "long")
    show_case(paste0("matrix-", mode), ledgr_history_matrix(h))
    show_case(paste0("history-", mode), h)
    show_case(paste0("history-info-", mode), ledgr_history_info(h))
    show_case(paste0("values-", mode), as.data.frame(h)[, c("ts_utc", "value", "missing_reason")])
    close(pulse)
  }
  ex <- ledgr_experiment(s, function(ctx, params) ctx$hold(), universe = "AAA",
      opening = ledgr_opening(100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
      valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(ex, run_id = "interrupted")
  stopifnot(ledgr_run_list(s)$status == "INCOMPLETE")
  show_case("incomplete", bt)
  show_case("incomplete-summary", summary(bt))
  show_focused("incomplete-completion", "completion")
  show_focused("incomplete-valuation", "valuation")
  show_case("incomplete-list", ledgr_run_list(s))
  close(bt)
  ledgr_snapshot_close(s)

  group <- "Validation and scale"
  returns <- as.data.frame(matrix(rnorm(640, 0.0003, 0.01), ncol = 8))
  panel <- ledgr_return_panel(returns)
  show_case("trials", ledgr_effective_trials(panel))
  show_case("dsr", ledgr_dsr(panel))
  show_case("track", ledgr_min_track_record(panel))
  show_case("pbo", ledgr_pbo(panel))
  show_case("k", ledgr_k_ratio(panel, periods_per_year = 252))
  many <- setNames(seq_len(250) / 250, sprintf("ASSET%03d", 1:250))
  show_case("large-target", ledgr_target(many))
  show_case("large-grid", ledgr_strategy_grid(qty = 1:500))

  group <- "Data and strategy"
  day <- first + c(0:4, 7:11)
  b <- bars(day, c(100,100,102,104,106,106,106,104,102,100))
  s <- ledgr_snapshot_from_df(b, db_path = db, snapshot_id = "weeks", price_basis = "split_adjusted")
  position <- function(ctx, params) {
    target <- ctx$flat()
    target[] <- params$qty
    target
  }
  ex <- ledgr_experiment(s, position, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  show_case("snapshot", s)
  show_case("snapshot-summary", summary(s))
  show_case("after-summary", s)
  show_case("experiment", ex)
  show_case("plan", ledgr_experiment_plan(ex))
  show_case("preflight", ledgr_strategy_preflight(position))
  show_case("opening", ledgr_opening(1000))
  show_case("cost", ledgr_cost_zero())
  show_case("cost-description", ledgr_cost_describe(ledgr_cost_zero()))
  show_case("timing", ledgr_timing_next_open())
  show_case("actions-policy", ledgr_corporate_actions_research())
  show_case("retention", ledgr_sweep_retention())
  show_case("steps", ledgr_cost_steps(ledgr_cost_zero()))
  show_case("schedule", ledgr_schedule_month_end())
  show_case("strategy-result", ledgr_strategy_result(c(AAA = 1)))
  show_case("contracts", ledgr_feature_contracts(list(ledgr_ind_sma(3))))
  show_case("risk", ledgr_risk_long_only())
  show_case("calendar", ledgr_calendar_us_equity())
  show_case("metrics-setup", ledgr_metric_us_equity())
  show_case("risk-free", ledgr_risk_free_rate(0.03))
  show_case("valuation", ledgr_valuation_stale(2))
  show_case("carry", ledgr_history_policy())
  show_case("parameter", ledgr_param("qty"))
  show_case("universe", ledgr_universe_members("U"))
  show_case("indicator", ledgr_ind_sma(3))
  show_case("bundle", ledgr_ind_ttr_outputs("BBands", "close", n = 3))
  show_case("map", ledgr_feature_map(short = ledgr_ind_sma(3)))
  tool <- ledgr_indicator_dev(s, "AAA", b$ts_utc[8], lookback = 5)
  show_case("development", tool)
  close(tool)
  pulse <- ledgr_pulse_snapshot(s, "AAA", b$ts_utc[8], features = list(ledgr_ind_sma(3)))
  show_case("pulse", pulse)
  show_case("pulse-str", str(pulse))
  show_case("pulse-features", ledgr_pulse_features(pulse))
  show_case("pulse-wide", ledgr_pulse_wide(pulse))
  show_case("unbound-history", ledgr_history_frame(pulse, bar = "close", lookback = 5), expected_error = TRUE)
  show_case("basis", ledgr_adjust_basis(pulse, "AAA", "total_equity"))
  close(pulse)
  show_case("signal", ledgr_signal(c(AAA = 0.1, BBB = NA_real_)))
  show_case("selection", ledgr_selection(c(AAA = TRUE, BBB = FALSE)))
  show_case("target", ledgr_target(c(AAA = 1, BBB = 0)))
  show_case("weights", ledgr_weights(c(AAA = 0.5, BBB = 0.5)))

  group <- "Runs and readers"
  bt <- ledgr_run(ex, params = list(qty = 1), run_id = "one")
  show_case("run", bt)
  diagnostics <- ledgr_results(bt, "diagnostics")
  show_case("sizing", diagnostics[diagnostics$stage == "sizing", ])
  show_case("config", bt$config)
  show_case("metrics", ledgr_compute_metrics(bt))
  show_case("metric-values", unlist(ledgr_compute_metrics(bt)[c("total_return", "max_drawdown")]))
  show_case("formatted", format(ledgr_compute_metrics(bt)))
  show_focused("valuation-summary", "valuation")
  show_focused("corporate-actions", "actions")
  direct <- ledgr_run_fills(bt)
  wrapped <- ledgr_results(bt, "fills")
  stopifnot(!identical(as.list(direct), as.list(wrapped)),
            identical(lapply(direct, identity), lapply(wrapped, identity)),
            identical(attr(wrapped, "ledgr_result_type"), "fills"))
  show_case("fills", ledgr_run_fills(bt))
  show_case("fills-result", ledgr_results(bt, "fills"))
  show_case("returns-run", ledgr_results(bt, "returns"))
  show_case("ledger", ledgr_results(bt, "ledger"))
  show_case("availability", ledgr_results(bt, "availability"))
  show_case("equity", ledgr_results(bt, "equity"))
  show_case("bad-reader", ledgr_results(bt, "orders"), expected_error = TRUE)
  show_case("reopened-fills", {
    other <- ledgr_run_open(s, "one")
    incoming <- ledgr_run_fills(other)
    close(other)
    stopifnot(identical(direct, incoming))
    incoming
  })
  show_case("run-info", ledgr_run_info(s, "one"))
  show_case("strategy", ledgr_run_strategy(s, "one"))
  close(bt)
  rules <- list(units = function(qty) as.numeric(qty))
  helper_strategy <- function(ctx, params) {
    target <- ctx$flat()
    target[] <- units(params$qty)
    target
  }
  show_case("name-conflict", ledgr_strategy_preflight(helper_strategy, helpers = rules))
  rules <- list(order_units = function(qty) as.numeric(qty))
  helper_strategy <- function(ctx, params) {
    target <- ctx$flat()
    target[] <- order_units(params$qty)
    target
  }
  featured <- ledgr_experiment(s, helper_strategy, helpers = rules, features = list(ledgr_ind_ttr("SMA", "close", n = 3)),
                            opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(featured, params = list(qty = 1), run_id = "ttr-sma")
  show_case("original", bt)
  saveRDS(list(ledgr_results(bt, "equity"), ledgr_run_explain(bt, "AAA")),
          file.path(out, "control.rds"))
  show_case("original-equity", ledgr_results(bt, "equity"))
  close(bt)

  group <- "Sweep and selection"
  grid <- ledgr_grid_named(one = list(strategy = list(qty = 1)), two = list(strategy = list(qty = 2)))
  show_case("grid", grid)
  show_case("strategy-grid", ledgr_strategy_grid(qty = 1:4))
  show_case("precomputed", ledgr_precompute_features(featured, grid))
  sweep <- ledgr_sweep(ex, grid, seed = 1L, retain = ledgr_sweep_retention(returns = "completed"))
  show_case("sweep", sweep)
  show_case("review", ledgr_sweep_review(sweep, rank_by = desc(annualized_return), n = 1))
  show_case("criterion", ledgr_objective_min_trades(1))
  obj <- ledgr_business_objective(ledgr_objective_min_trades(1))
  show_case("objective", obj)
  show_case("filtered", ledgr_sweep_filter(sweep, obj))
  show_case("candidate", ledgr_candidate(sweep, which = 1))
  show_case("subset", sweep[sweep$candidate_id == "two", ])
  show_case("returns", ledgr_sweep_returns(sweep))
  show_case("wide", ledgr_sweep_returns_wide(sweep))
  show_case("panel", ledgr_sweep_returns_panel(sweep))
  show_case("returns-matrix", ledgr_sweep_returns_matrix(sweep))
  show_case("returns-frame", ledgr_sweep_returns_data_frame(sweep))
  show_case("returns-xts", ledgr_sweep_returns_xts(sweep))
  picked <- ledgr_candidate(sweep, which = 1)
  promoted <- ledgr_promote(ex, picked, run_id = "chosen", note = "Smallest position for the demonstration.")
  context <- ledgr_promotion_context(promoted)
  stopifnot(identical(context, ledgr_run_promotion_context(ex, "chosen")))
  show_case("note", context$note)
  show_case("promotion", ledgr_promotion_context(promoted))
  show_case("by-id", ledgr_run_promotion_context(ex, "chosen"))
  close(promoted)
  stress <- ledgr_experiment(s, function(ctx, params) {
    if (params$qty == 16) stop("Illustrative candidate failure")
    ctx$hold()
  }, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
  many_grid <- do.call(ledgr_grid_named, setNames(lapply(1:16, function(i) list(strategy = list(qty = i))),
                                                 sprintf("case%02d", 1:16)))
  batch <- ledgr_sweep(stress, many_grid, seed = 1L, stop_on_error = FALSE)
  stopifnot(sum(batch$status == "FAILED") == 1L)
  show_case("mixed", batch)
  show_case("truncated", print(batch, n = 4))
  show_case("failure-reason", as.data.frame(batch)[batch$status == "FAILED", c("candidate_id", "error_class", "error_msg")])
  show_case("failed-only", batch[batch$status == "FAILED", ])
  show_case("successful-only", batch[batch$status == "DONE", ])
  show_case("failure", ledgr_candidate(batch, which = 16, allow_failed = TRUE))
  saved <- ledgr_sweep_save(sweep, s, sweep_id = "pair")
  show_case("saved", ledgr_sweep_list(s))
  show_case("sweep-source", ledgr_sweep_strategy(s, saved))
  show_case("sweep-info", ledgr_sweep_info(ledgr_sweep_open(s, saved)))
  rule <- ledgr_rule_argmax("annualized_return")
  folds <- ledgr_folds_rolling(day[1], day[10] + 1L, train_window = "7 days", test_window = "5 days")
  show_case("rule", rule)
  show_case("folds", folds)
  show_case("fold", folds[[1]])
  wf <- ledgr_walk_forward(ex, grid = grid, folds = folds, selection_rule = rule, seed = 1L)
  show_case("walk", wf)
  show_case("fold-outcomes", as.data.frame(wf$scores)[wf$scores$metric_name == "total_return",
              c("fold_seq", "window", "candidate_label", "metric_value")])
  show_case("winner", ledgr_candidate(wf, fold_seq = 1L))
  show_case("degradation", wf$degradation)
  show_case("scores", wf$scores)
  show_case("wf-grid", ledgr_walk_forward_grid(s, wf$session_id))
  one <- ledgr_run_open(s, "one")
  show_case("reconciliation", ledgr_results(one, "reconciliation"))
  show_case("diagnostics-small", ledgr_results(one, "diagnostics"))
  close(one)
  saveRDS(wf$session_id, file.path(out, "session.rds"))
  close(wf$test_runs[[1]])
  ledgr_snapshot_close(s)
  stopifnot(file.copy(db, copy), file.rename(db, file.path(out, "moved.duckdb")))

  group <- "Native results at scale"
  s <- ledgr_snapshot_from_df(ledgr_demo_bars, snapshot_id = "demo")
  above_trend <- function(ctx, params) {
    trend <- ctx$sma_20
    if (!ledgr_passed_warmup(trend)) return(ctx$flat())
    above <- ctx$close > trend * (1 + params$buffer)
    targets <- ctx$flat()
    targets[above] <- params$qty
    targets
  }
  quick <- ledgr_experiment(s, above_trend, features = list(ledgr_ind_sma(20)),
                            opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero())
  bt <- ledgr_run(quick, params = list(qty = 10, buffer = 0), run_id = "quickstart")
  show_case("quick", bt)
  show_case("quick-summary", summary(bt))
  show_focused("quick-completion", "completion")
  refusals <- ledgr_results(bt, "diagnostics")
  refusals <- refusals[refusals$reason_code %in% "insufficient_cash", ]
  first <- refusals[order(refusals$decision_ts_utc), ][1, ]
  show_case("quick-why-all", ledgr_run_explain(bt, first$instrument_id))
  show_case("quick-why", ledgr_run_explain(bt, first$instrument_id, first$decision_ts_utc))
  other <- setdiff(c("DEMO_01", "DEMO_02"), first$instrument_id)[1L]
  show_case("quick-why-mixed", rbind(ledgr_run_explain(bt, first$instrument_id, first$decision_ts_utc),
                                   head(ledgr_run_explain(bt, other), 1L)))
  show_case("quick-diagnostics", ledgr_results(bt, "diagnostics"))
  show_case("quick-reconciliation", ledgr_results(bt, "reconciliation"))
  show_case("quick-fills", ledgr_results(bt, "fills"))
  show_case("quick-availability", ledgr_results(bt, "availability"))
  close(bt)
  many <- ledgr_sweep(quick, ledgr_strategy_grid(qty = c(5, 10), buffer = seq(0, 0.045, by = 0.005)), seed = 3L)
  show_case("many-candidates", many)
  bars2 <- ledgr_demo_bars[ledgr_demo_bars$instrument_id %in% c("DEMO_01", "DEMO_02") &
                           ledgr_demo_bars$ts_utc < ledgr_utc("2020-01-01"), ]
  s2 <- ledgr_snapshot_from_df(bars2, snapshot_id = "two_years")
  crossing <- ledgr_experiment(s2, function(ctx, params) {
    t <- ctx$flat()
    ok <- is.finite(ctx$fast) & is.finite(ctx$slow)
    t[ok & ctx$fast > ctx$slow] <- params$qty
    t
  }, features = ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("fast_n")), slow = ledgr_ind_sma(20)),
  opening = ledgr_opening(10000), cost_model = ledgr_cost_zero())
  crossed <- ledgr_grid_cross(features = ledgr_feature_grid(fast_n = c(5L, 10L)), strategy = data.frame(qty = c(0, 10)))
  show_case("crossed-grid", crossed)
  monthly <- ledgr_folds_rolling("2018-01-01", "2019-12-31", train_window = "6 months",
                                 test_window = "2 months", step = "2 months")
  long_wf <- ledgr_walk_forward(crossing, crossed, monthly, ledgr_rule_argmax("sharpe_ratio"), seed = 5L)
  show_case("many-folds", long_wf)
  show_case("many-folds-degradation", long_wf$degradation)
  show_case("many-folds-grid", ledgr_walk_forward_grid(s2, long_wf$session_id))
  show_case("many-folds-selected", long_wf$selected)
  invisible(lapply(long_wf$test_runs, close))
  ledgr_snapshot_close(s2)
  ledgr_snapshot_close(s)
}
saveRDS(captures, file.path(out, paste0(args[2], ".rds")))
if (length(errors)) stop(paste(errors, collapse = ", "))
