# Rscript --vanilla paths.R <root> <scratch>
library(ledgr)
args <- commandArgs(TRUE)
src <- parse(file.path(args[1], "tests/testthat/test-context-ttr-adapter.R"))
for (expr in src) if (is.call(expr) && identical(expr[[1]], quote(`<-`))) eval(expr)
legacy <- file.path(args[2], "legacy.duckdb")
before <- digest::digest(legacy, file = TRUE, algo = "sha256")
stopifnot(before == "4db1b2abc772d8445643034e856ae8a485f80c3abdf4736acb0f4761e37a0bc2",
          inherits(tryCatch(ledgr_snapshot_open(legacy, verify = TRUE), error = identity),
                   "ledgr_store_rebuild_required"),
          identical(before, digest::digest(legacy, file = TRUE, algo = "sha256")))
cat("Actual WS91 store refused, unchanged\n")
strategy <- function(ctx, params) {
  target <- ctx$flat()
  z <- ctx$indicator[["AAA"]]
  if (ctx$ts_utc == params$at && isTRUE(switch(params$rule,
    rsi = z > 50, wma = z > 101, macd = z < 5, cmf = z > 0,
    mfi = z < 50, sma = z < 100.10, cross = z < ctx$close[["AAA"]]))) target[] <- 1
  signalCondition(structure(list(value = z, target = target[["AAA"]]),
                            class = c("provider_seen", "condition")))
  target
}
check <- function(clock, id, d, def, direct, i, rule, buy) {
  cat(clock, id, "\n")
  days <- as.Date(d$ts_utc, tz = "UTC")
  d$ts_utc <- as.POSIXct(paste(days, "21:00:00"), tz = "UTC")
  tick <- format(d$ts_utc, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  facts <- if (clock == "sessions") ledgr_facts(ledgr_facts_sessions(
    data.frame(session_date = days, status = "open", session_open = "14:30:00", session_close = "21:00:00"),
    venue_id = "V", knowledge = "assume_effective"))
  path <- tempfile(fileext = ".duckdb")
  snap <- ledgr_snapshot_from_df(d, db_path = path, facts = facts, price_basis = "split_adjusted")
  ledgr_snapshot_close(snap)
  snap <- ledgr_snapshot_open(path, verify = TRUE)
  on.exit(ledgr_snapshot_close(snap))
  ex <- ledgr_experiment(snap, strategy, features = ledgr_feature_map(indicator = def),
    opening = ledgr_opening(10000), cost_model = ledgr_cost_zero(),
    history_policy = ledgr_history_policy(price_carry = NULL, output_carry = NULL))
  params <- list(at = tick[i], rule = rule)
  grid <- ledgr_grid_named(one = list(strategy = params))
  want <- as.numeric(direct)
  ready <- seq_along(want) >= def$stable_after
  want[!ready] <- NA_real_
  target <- numeric(length(want))
  target[i] <- as.numeric(isTRUE(buy))
  sides <- if (target[i]) c("BUY", "SELL") else character()
  capture <- function(expr, done = FALSE) {
    values <- targets <- numeric()
    result <- withCallingHandlers(expr, provider_seen = function(e) {
      values <<- c(values, e$value)
      targets <<- c(targets, e$target)
    })
    if (done) stopifnot(!length(values)) else {
      stopifnot(identical(values, want), identical(targets, target))
    }
    result
  }
  bt <- capture(ledgr_run(ex, params = params, run_id = "witness"))
  fills <- ledgr_run_fills(bt)
  stopifnot(identical(fills$side, sides))
  close(bt)
  close(capture(ledgr_run(ex, params = params, run_id = "witness"), TRUE))
  fresh <- capture(ledgr_sweep(ex, grid))
  payload <- ledgr_precompute_features(ex, grid)
  cached <- payload$payload[[1]]
  stopifnot(identical(cached$values$AAA, want), cached$planes$segment_start == 1L,
            identical(cached$planes$segment_ready, which(ready)[1]), cached$planes$segment_end == length(want),
            !length(cached$planes$output_col), !length(cached$planes$reason_code))
  reuse <- capture(ledgr_sweep(ex, grid, precomputed_features = payload))
  summary_row <- function(z) as.data.frame(z)[, c("status", "candidate_id", "final_equity", "n_trades")]
  stopifnot(identical(summary_row(fresh), summary_row(reuse)), fresh$n_trades == length(sides) / 2L)
  ledgr_sweep_save(reuse, snap, sweep_id = "witness")
  ctx <- ledgr_pulse_snapshot(ex, ts_utc = tail(tick, 1))
  h <- ledgr_history_frame(ctx, feature = "indicator", lookback = Inf, layout = "long",
                           instruments = "decision_axis", min_observations = 0)
  stopifnot(identical(h$value, want), identical(h$ready, ready),
            identical(h$calculation_valid, is.finite(want)))
  ledgr_snapshot_close(snap)
  snap <- ledgr_snapshot_open(path, verify = TRUE)
  saved <- ledgr_run_open(snap, "witness")
  stopifnot(identical(ledgr_run_fills(saved), fills),
            identical(summary_row(ledgr_sweep_open(snap, "witness")), summary_row(fresh)))
  close(saved)
  data.frame(clock, id, i, value = sprintf("%.17g", want[i]), ready = ready[i],
             valid = is.finite(want[i]), target = target[i], fills = length(sides),
             cells = length(want), series = digest::digest(want, algo = "sha256"))
}
prices <- function(x, spread) {
  d <- ttr_bars(length(x))
  d$open <- d$close <- as.numeric(x)
  d$high <- x + spread
  d$low <- x - spread
  d$volume <- 1000
  d
}
rows <- list()
for (clock in c("bars", "sessions")) {
  add <- function(...) rows[[length(rows) + 1L]] <<- check(clock, ...)
  for (start in 1:2) {
    d <- prices(101:110, 1)[start:10, ]
    y <- TTR::WMA(d$close, n = 1)
    add(paste0("wma", start), d, ledgr_ind_ttr("WMA", "close", n = 1), y, 3-start, "wma", y[3-start] > 101)
  }
  for (first in c(56.45, 51.82)) for (spread in 0:1) {
    x <- c(first,51.82,71,78.31,65.61,51.58,66.58,53.87,50.2,56.27,67.63,79.25,51.57,54.98,72.7,51.82,52,53,54,55)
    y <- TTR::RSI(x, n = 14, maType = "SMA")
    add(paste("rsi", first, spread), prices(x, spread), ledgr_ind_ttr("RSI", "close", n = 14, maType = "SMA"),
        y, 16, "rsi", y[16] > 50)
  }
  for (change in c(0, 10)) {
    d <- ttr_bars()
    d[40, 3:6] <- d[40, 3:6] + change
    y <- TTR::MACD(d$close, nFast = 26, nSlow = 12, nSig = 9, maType = "SMA")[, "signal"]
    add(paste0("macd", change), d, ledgr_ind_ttr("MACD", "close", output = "signal",
        nFast = 26, nSlow = 12, nSig = 9, maType = "SMA"), y, 60, "macd", y[60] < 5)
    d <- ttr_bars()
    d[41:60, 3:6] <- d$close[40]
    d$volume[41:60] <- 0
    set.seed(1)
    if (change) d$volume[1:39] <- round(runif(39, 900, 1040), 4)
    y <- TTR::CMF(cbind(d$high, d$low, d$close), d$volume, n = 20)
    add(paste0("cmf", change), d, ledgr_ind_ttr("CMF", "hlcv", n = 20), y, 60, "cmf", y[60] > 0)
  }
  for (seed in c(15, 8)) {
    d <- ttr_bars()
    d$volume <- round(d$volume)
    d[46:60, 3:7] <- list(100, 101, 99, 100, 1000)
    set.seed(seed)
    d$volume[1:45] <- round(runif(45, 900, 1100))
    y <- TTR::MFI(cbind(d$high, d$low, d$close), d$volume, n = 14)
    add(paste0("mfi", seed), d, ledgr_ind_ttr("MFI", "hlcv", n = 14), y, 60, "mfi", y[60] < 50)
  }
  d <- prices(rep(100.10, 80), 0)
  y <- TTR::SMA(d$close, n = 20)
  add("sma", d, ledgr_ind_ttr("SMA", "close", n = 20), y, 60, "sma", y[60] < 100.10)
  add("native", d, ledgr_ind_sma(20), d$close, 60, "sma", FALSE)
  set.seed(1)
  a <- c(round(runif(39, 90, 110), 2), rep(c(100, 100.10), length.out = 21), rep(100, 20))
  set.seed(37)
  ticks <- (10000 + cumsum(sample(-2:2, 7200, replace = TRUE))) / 100
  set.seed(1)
  series <- list(A = replace(a, 39, 100.01), B = replace(a, 39, 100.04),
    Flat = rep(100, 80), Decimal = rep(100.10, 80), Cross = replace(rep(100, 80), 60, 100.00000001),
    Tie = c(round(runif(26, 4.25, 5.75)*20, 4), rep(c(99, 101), 16), rep(100, 22)),
    Boundary = ticks[3257:3336])
  for (id in names(series)) {
    x <- series[[id]]
    f <- switch(id, A = , B = ledgr_ind_rsi(14), Tie = , Boundary = ledgr_ind_sma(20), ledgr_ind_ema(10))
    width <- f$requires_bars
    y <- rep(NA_real_, 80)
    for (j in width:80) y[j] <- f$fn(data.frame(close = x[(j-width+1):j]))
    rsi <- id %in% c("A", "B")
    add(id, prices(x, 1), f, y, 60, if (rsi) "rsi" else "cross", if (rsi) y[60] > 50 else y[60] < x[60])
  }
}
write.csv(do.call(rbind, rows), file.path(args[2], "paths.csv"), row.names = FALSE)
