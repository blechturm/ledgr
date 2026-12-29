# Rscript --vanilla trace.R in an installed debug-on session.
# Use a fresh process. Namespace hooks live only in this process and its workers.
library(ledgr)
folder <- tempfile("ledgr-carriers-")
dir.create(folder)
payload <- list(structure(1L, class = "Date"), structure(1, class = "Date"),
  structure(1L, class = c("POSIXct", "POSIXt"), tzone = "UTC"),
  structure(1, class = c("POSIXct", "POSIXt"), tzone = "UTC"),
  structure(c(NA_integer_, 2L, 1L), levels = c("b", NA_character_, "unused"), class = "factor"),
  c(a = 0, a = -0), list(x = NULL, x = list(1L, NA_real_)))
params <- list(label_json = list("private_value_0314_s", payload), qty = 1L)
feature <- function(n) list(label_json = list("private_value_0314_f", payload), n = n)
install <- function(folder, expected) {
  ns <- asNamespace("ledgr")
  for (name in c("canonical_json", "ledgr_json_write_canonical_v2",
                 "ledgr_json_write_canonical_v2_verbatim", "ledgr_json_write_canonical_ndjson")) {
    fn <- get(name, ns)
    input <- as.name(names(formals(fn))[1])
    guard <- substitute({
      if (length(grepRaw(paste0("private_value_", "0314"), serialize(INPUT, NULL, version = 2L), fixed = TRUE))) {
        stop("parameter in text writer ", NAME)
      }
    }, list(INPUT = input, NAME = name))
    body(fn) <- as.call(c(list(as.name("{"), guard), as.list(body(fn))[-1L]))
    assignInNamespace(name, fn, ns = "ledgr")
    trap <- tryCatch(get(name, ns)(list(x = "private_value_0314")), error = conditionMessage)
    stopifnot(identical(trap, paste("parameter in text writer", name)))
  }
  call <- get("ledgr_call_strategy_fn", ns)
  body(call) <- substitute({
    stopifnot(identical(params, EXPECTED, num.eq = FALSE))
    if (!file.exists(marker)) file.create(marker)
    ORIGINAL
  }, list(EXPECTED = expected, marker = file.path(folder, as.character(Sys.getpid())),
          ORIGINAL = body(call)))
  assignInNamespace("ledgr_call_strategy_fn", call, ns = "ledgr")
  TRUE
}
stopifnot(isTRUE(ledgr:::.ledgr_debug), install(folder, params))
load_worker <- ledgr:::ledgr_parallel_ledgr_load_expr
assignInNamespace("ledgr_parallel_ledgr_load_expr", function(source_path) {
  substitute({LOAD; INSTALL(FOLDER, EXPECTED)}, list(LOAD = load_worker(source_path),
    INSTALL = install, FOLDER = folder, EXPECTED = params))
}, ns = "ledgr")
prices <- c(10:13, rep(14, 4), 15, 14.75, 16, 17)
bars <- data.frame(instrument_id = "A",
  ts_utc = as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * (seq_along(prices) - 1),
  open = prices, high = prices, low = prices, close = prices, volume = 100)
path <- tempfile(fileext = ".duckdb")
s <- ledgr_snapshot_from_df(bars, data.frame(instrument_id = "A"),
  db_path = path, price_basis = "split_adjusted")
make <- function(s) {
  captured <- "private_value_0314_capture"
  tagged <- ledgr_indicator("tagged", function(window, params) {
    as.numeric(nzchar(captured) && nzchar(params$label))
  }, 1L, params = list(label = "private_value_0314_indicator"),
  series_fn = function(bars, params) {
    rep(as.numeric(nzchar(captured) && nzchar(params$label)), nrow(bars))
  })
  ledgr_experiment(s, function(ctx, params) {
    t <- ctx$flat()
    if (isTRUE(ctx$flag[["A"]] == 1) && isTRUE(ctx$close[["A"]] > ctx$average[["A"]])) t[] <- params$qty
    t
  }, features = ledgr_feature_map(average = ledgr_ind_sma(ledgr_param("n")), flag = tagged),
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
}
ex <- make(s)
spec <- function(n) list(strategy = params, feature = feature(c(days = n)))
g <- ledgr_grid_named(three = spec(3L), two = spec(2L))
pre <- ledgr_precompute_features(ex, g)
sw <- ledgr_sweep(ex, g, precomputed_features = pre, workers = 2L, seed = 42L)
stopifnot(all(sw$status == "DONE"), length(list.files(folder)) == 2L)
ledgr_sweep_save(sw, s, sweep_id = "trace")
folds <- ledgr_folds_rolling("2020-01-01", "2020-01-12T23:59:59Z",
  train_window = "4 days", test_window = "4 days")
wf <- ledgr_walk_forward(ex, g, folds, ledgr_rule_argmax("sharpe_ratio"), seed = 42L)
# Change only the last test window. This must change the outcome there
# without changing its selection, the earlier test or either training window.
changed <- bars
changed[9:12, c("open", "high", "low", "close")] <- 13
future <- ledgr_snapshot_from_df(changed, data.frame(instrument_id = "A"),
  db_path = tempfile(fileext = ".duckdb"), price_basis = "split_adjusted")
other <- ledgr_walk_forward(make(future), g, folds, ledgr_rule_argmax("sharpe_ratio"), seed = 42L)
train <- function(w) {
  scores <- w$scores
  scores[scores$window == "train", c("fold_seq", "candidate_key", "metric_name", "metric_value")]
}
equity <- function(w, i) ledgr_results(w$test_runs[[i]], "equity")$equity
stopifnot(identical(train(wf), train(other)), identical(equity(wf, 1L), equity(other, 1L)),
          !identical(equity(wf, 2L), equity(other, 2L)),
          identical(ledgr_candidate(other, 2L)$feature_params, feature(2L), num.eq = FALSE))
invisible(lapply(other$test_runs, function(run) if (inherits(run, "ledgr_backtest")) close(run)))
ledgr_snapshot_close(future)
invisible(lapply(wf$test_runs, function(run) if (inherits(run, "ledgr_backtest")) close(run)))
verify <- function(s) {
  saved <- ledgr_sweep_open(s, "trace")
  stopifnot(identical(sw$params[[2L]], params, num.eq = FALSE),
            identical(sw$feature_params[[2L]], feature(2L), num.eq = FALSE),
            identical(attr(saved, "candidate_features"), attr(sw, "candidate_features")),
            identical(saved$params, sw$params), identical(saved$feature_params, sw$feature_params))
  session <- ledgr_walk_forward_open(s, wf$session_id)
  for (id in c("sweep", "previous")) {
    x <- ledgr_candidate(if (id == "sweep") saved else session, 2L)
    k <- ledgr_candidate_reproduction_key(x)$candidate
    bt <- ledgr_promote(make(s), x, id)
    stopifnot(identical(ledgr_results(bt, "fills")$price, c(12, 14, 14.75, 16, 17)),
              identical(ledgr_results(bt, "equity")$equity,
                        c(1000, 1000, 1000, 1001, rep(1002, 6), 1003.25, 1003.25)))
    settings <- function(config) {
      defs <- config$features$defs
      by_id <- setNames(lapply(defs, function(d) d$params), vapply(defs, function(d) d$id, ""))
      stopifnot(identical(by_id$sma_2, list(n = 2L)),
                identical(by_id$tagged, list(label = "private_value_0314_indicator")))
    }
    settings(bt$config)
    for (table in c("fills", "equity")) {
      key <- file.path(folder, paste0(".", id, "-", table))
      value <- ledgr_results(bt, table)
      if (file.exists(key)) stopifnot(identical(readRDS(key), value, num.eq = FALSE))
      else saveRDS(value, key)
    }
    ctx <- ledgr_promotion_context(bt)
    stopifnot(identical(ctx, ledgr_run_promotion_context(make(s), id)))
    info <- ledgr_run_info(s, id)
    opened <- ledgr_run_open(s, id)
    settings(opened$config)
    settings(info$config)
    for (row in list(k, x, ctx$selected_candidate, bt$config, opened$config, info$config)) {
      stopifnot(identical(row$params, params, num.eq = FALSE),
                identical(row$feature_params, feature(2L), num.eq = FALSE))
    }
    stopifnot(identical(info$params, params), identical(ledgr_run_strategy(s, id)$strategy_params, params),
              !any(c("params_json", "feature_params_json", "config_json") %in% names(info)))
    close(opened)
    close(bt)
  }
  ledgr_snapshot_close(s)
}
verify(s)
copy <- tempfile(fileext = ".duckdb")
stopifnot(file.copy(path, copy))
verify(ledgr_snapshot_open(copy, verify = TRUE))
stopifnot(length(list.files(folder)) == 3L)
cat("PASS parent + two workers, four traps each, both promotions, closed copy and repeat\n")
