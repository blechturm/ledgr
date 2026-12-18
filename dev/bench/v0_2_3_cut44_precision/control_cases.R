# Cut 44, workstream 74: the same-snapshot control. Whole-unit runs through
# both sizing verbs on exact-price snapshots, recorded in full: the config
# hash, the snapshot root, every diagnostic row (targets included), fills,
# ledger and equity. Recorded once from workstream 73's final build before
# any sizing code changes; a later build with no quantity steps, with NULL
# and with a step of one for every instrument must give the same table.
#
#   Rscript control_cases.R <library> <out csv> [omitted|null|ones]
#
# The third argument says how the experiment spells "whole units": without
# the quantity_step argument (the default, and the only spelling a build
# without the argument has), with quantity_step = NULL, or with a step of 1
# for every instrument. The table has the form of run_cases.R's (case,
# lane, table, key, field, value, bits) and is compared with check_cases.R.
a <- commandArgs(TRUE)
stopifnot(length(a) %in% 2:3)
spelling <- if (length(a) == 3L) a[[3L]] else "omitted"
stopifnot(spelling %in% c("omitted", "null", "ones"))
.libPaths(c(a[[1L]], .libPaths()))
suppressPackageStartupMessages(library(ledgr))
stopifnot(identical(
  tolower(normalizePath(dirname(getNamespaceInfo(asNamespace("ledgr"), "path")), winslash = "/")),
  tolower(normalizePath(a[[1L]], winslash = "/"))))

bits <- function(x) {
  if (!length(x)) return(character())
  m <- matrix(sprintf("%02x", as.integer(writeBin(as.numeric(x), raw(), size = 8L, endian = "big"))), nrow = 8L)
  do.call(paste0, lapply(1:8, function(i) m[i, ]))
}
rows <- new.env()
rows$x <- list()
put <- function(case, lane, table, key, field, value, b = "") {
  rows$x[[length(rows$x) + 1L]] <- data.frame(case = case, lane = lane, table = table, key = key, field = field,
    value = value, bits = b, stringsAsFactors = FALSE)
}
put_df <- function(case, lane, table, df, key_cols) {
  df <- as.data.frame(df)
  df <- df[, setdiff(names(df), c("run_id", "recording_pulse_ts_utc")), drop = FALSE]
  if (!nrow(df)) return(put(case, lane, table, "", "rows", "0"))
  as_text <- function(x) {
    if (inherits(x, "POSIXct")) format(x, "%Y-%m-%dT%H:%M:%SZ", tz = "UTC") else as.character(x)
  }
  key <- do.call(paste, c(lapply(df[key_cols], as_text), sep = "|"))
  for (field in setdiff(names(df), key_cols)) {
    x <- df[[field]]
    if (is.list(x)) next
    if (is.double(x) && !inherits(x, "POSIXct")) {
      put(case, lane, table, key, field, sprintf("%.17g", x), bits(x))
    } else {
      put(case, lane, table, key, field, ifelse(is.na(x), "NA", as_text(x)))
    }
  }
}

ids <- c("AAA", "BBB", "CCC", "DDD", "EEE", "FFF")
px <- c(AAA = 30, BBB = 45, CCC = 12, DDD = 151.37, EEE = 7.123, FFF = 0.731)
ts <- as.POSIXct("2024-01-01 16:00:00", tz = "UTC") + 86400 * 0:35
# Prices by multiplication and division only, so every platform builds the
# same doubles; long decimals, so the exact-price rules are in play.
book <- do.call(rbind, lapply(ids, function(id) {
  step <- seq_along(ts)
  j <- match(id, ids)
  close <- px[[id]] * (1 + ((step * 7 + j * 3) %% 11 - 5) / 97)
  open <- px[[id]] * (1 + ((step * 5 + j * 2) %% 13 - 6) / 113)
  data.frame(instrument_id = id, ts_utc = ts, open = open, high = pmax(open, close) * 1.001,
    low = pmin(open, close) * 0.999, close = close, volume = 1000 + step, stringsAsFactors = FALSE)
}))
session_facts <- ledgr_facts(ledgr_facts_sessions(data.frame(session_date = as.Date(ts), status = "open",
  session_open = "09:30:00", session_close = "16:00:00", knowledge_time = ts - 86400),
  venue_id = "TEST", timezone = "UTC"))

rebalance <- function(ctx, params) {
  k <- ctx$state$k + 1L
  targets <- if (k %% 3L == 0L) {
    ledgr_target_rebalance(ctx, weights = c(AAA = 0.2, BBB = 0.2, CCC = 0.15, DDD = 0.15, EEE = 0.1, FFF = 0.1), invest_fraction = 0.9)
  } else {
    ctx$hold()
  }
  ledgr_strategy_result(targets, k = k)
}
adjust <- function(ctx, params) {
  k <- ctx$state$k + 1L
  targets <- switch(as.character(k %% 6L),
    "1" = ledgr_target_adjust(ctx, add_value = c(AAA = 2000, DDD = 3000, FFF = 500)),
    "3" = ledgr_target_adjust(ctx, weights = c(BBB = 0.1, CCC = 0.05)),
    "5" = ledgr_target_adjust(ctx, exit = stats::setNames(ctx$universe == "DDD", ctx$universe)),
    ctx$hold())
  ledgr_strategy_result(targets, k = k)
}
costed <- function() ledgr_cost_chain(ledgr_cost_spread_bps(10), ledgr_cost_fixed_fee(1), ledgr_cost_notional_bps_fee(5))
steps <- switch(spelling, omitted = NULL, null = list(quantity_step = NULL),
  ones = list(quantity_step = stats::setNames(rep(1, length(ids)), ids)))

for (lane in c("df", "facts")) {
  path <- tempfile(fileext = ".duckdb")
  snapshot <- if (identical(lane, "facts")) {
    ledgr_snapshot_from_df(book, facts = session_facts, db_path = path)
  } else {
    ledgr_snapshot_from_df(book, db_path = path)
  }
  put("book", lane, "snapshot", "", "root", ledgr_snapshot_info(snapshot)$snapshot_hash)
  runs <- list(rebalance_zero = list(rebalance, ledgr_cost_zero()), rebalance_costed = list(rebalance, costed()),
    adjust_zero = list(adjust, ledgr_cost_zero()), adjust_costed = list(adjust, costed()))
  for (case in names(runs)) {
    exp <- do.call(ledgr_experiment, c(list(snapshot, runs[[case]][[1L]], opening = ledgr_opening(cash = 100000),
      cost_model = runs[[case]][[2L]], portfolio_state = list(k = 0L)), steps))
    bt <- ledgr_run(exp, run_id = case, seed = 11L)
    put(case, lane, "config", "", "config_hash", ledgr:::config_hash(bt$config))
    put(case, lane, "config", "", "identity_rule_version", as.character(bt$config$identity_rule_version))
    put_df(case, lane, "diagnostics", ledgr_results(bt, "diagnostics"), "diagnostic_seq")
    put_df(case, lane, "fills", ledgr_results(bt, "fills"), c("event_seq", "action"))
    put_df(case, lane, "ledger", ledgr_results(bt, "ledger"), "event_seq")
    put_df(case, lane, "equity", ledgr_results(bt, "equity"), "ts_utc")
    close(bt)
  }
  ledgr_snapshot_close(snapshot)
}
out <- do.call(rbind, rows$x)
dir.create(dirname(a[[2L]]), recursive = TRUE, showWarnings = FALSE)
utils::write.csv(out, a[[2L]], row.names = FALSE, fileEncoding = "UTF-8")
cat("CONTROL spelling", spelling, "rows", nrow(out), "cases", length(unique(out$case)), "\n")
