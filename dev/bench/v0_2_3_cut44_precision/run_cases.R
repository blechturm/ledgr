# Cut 44, LDG-3345: runs the registered price cases against one installed
# build and writes their records as one long table.
#
#   Rscript run_cases.R <library> <out csv>
#
# Every case is built from doubles written in this file, through public
# constructors and readers only (stored bars are read with SQL on a
# connection from ledgr_db_init()). One row per recorded cell:
#   case, lane, table, key, field, value, bits
# `value` is text; a double is written with 17 significant digits and its
# eight bytes, most significant first, in `bits`. A refused step is recorded
# as its condition's first class. Nothing here computes an expected value.
a <- commandArgs(TRUE)
stopifnot(length(a) == 2L)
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
rows$n <- 0L
rows$x <- list()
put <- function(case, lane, table, key, field, value, b = "") {
  rows$n <- rows$n + 1L
  rows$x[[rows$n]] <- data.frame(case = case, lane = lane, table = table, key = key, field = field,
    value = value, bits = b, stringsAsFactors = FALSE)
}
# One row per cell of `df`; `key_cols` name the row. Wall clocks and the run
# label are not economic content and are left out.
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
      put(case, lane, table, key, field, as_text(x))
    }
  }
}
refusal <- function(e) class(e)[[1L]]

days <- function(n, start = "2024-01-01 16:00:00") as.POSIXct(start, tz = "UTC") + 86400 * (seq_len(n) - 1L)
session_facts <- function(ts) {
  ledgr_facts(ledgr_facts_sessions(data.frame(session_date = as.Date(ts), status = "open",
    session_open = "09:30:00", session_close = "16:00:00", knowledge_time = ts - 86400),
    venue_id = "TEST", timezone = "UTC"))
}
instrument_rows <- function(ids) {
  n <- length(ids)
  data.frame(instrument_id = ids, symbol = ids, currency = rep("USD", n), asset_class = rep("equity", n),
    multiplier = rep(1, n), tick_size = rep(0.01, n), meta_json = rep("{}", n), stringsAsFactors = FALSE)
}
stored_bars <- function(path) {
  con <- ledgr_db_init(path)
  on.exit(DBI::dbDisconnect(con, shutdown = TRUE), add = TRUE)
  DBI::dbGetQuery(con, "SELECT instrument_id, ts_utc, open, high, low, close, volume FROM snapshot_bars ORDER BY instrument_id, ts_utc")
}
# Builds a snapshot on one lane and records its outcome, root and stored
# bars. Returns the store path, or NULL when the lane refused.
build <- function(case, lane, bars, invalid = "error") {
  path <- tempfile(fileext = ".duckdb")
  # The raw input doubles, so that what a lane stores can be compared with
  # what it was given.
  put_df(case, lane, "input", bars[order(bars$instrument_id, bars$ts_utc), ], c("instrument_id", "ts_utc"))
  out <- tryCatch({
    if (identical(lane, "direct")) {
      con <- ledgr_db_init(path)
      id <- ledgr_snapshot_create(con, "direct")
      ids <- unique(bars$instrument_id)
      DBI::dbAppendTable(con, "snapshot_instruments", cbind(snapshot_id = id, instrument_rows(ids), stringsAsFactors = FALSE))
      DBI::dbAppendTable(con, "snapshot_bars", cbind(snapshot_id = id, bars, stringsAsFactors = FALSE))
      root <- tryCatch(ledgr_snapshot_seal(con, id), finally = DBI::dbDisconnect(con, shutdown = TRUE))
      list(root = root, quarantine = 0L)
    } else {
      snapshot <- if (identical(lane, "facts")) {
        ledgr_snapshot_from_df(bars, facts = session_facts(sort(unique(bars$ts_utc))), invalid_observations = invalid, db_path = path)
      } else {
        ledgr_snapshot_from_df(bars, db_path = path)
      }
      root <- ledgr_snapshot_info(snapshot)$snapshot_hash
      q <- if (identical(lane, "facts")) nrow(ledgr_snapshot_quarantine(snapshot)) else 0L
      ledgr_snapshot_close(snapshot)
      list(root = root, quarantine = q)
    }
  }, error = function(e) e)
  if (inherits(out, "error")) {
    put(case, lane, "import", "", "outcome", refusal(out))
    return(NULL)
  }
  put(case, lane, "import", "", "outcome", "admitted")
  put(case, lane, "import", "", "root", out$root)
  put(case, lane, "import", "", "quarantined_rows", as.character(out$quarantine))
  put_df(case, lane, "bars", stored_bars(path), c("instrument_id", "ts_utc"))
  path
}
run <- function(case, lane, path, strategy, cost_model, cash = 100000, state = NULL) {
  out <- tryCatch({
    snapshot <- ledgr_snapshot_open(path)
    on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
    exp <- if (is.null(state)) {
      ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = cash), cost_model = cost_model)
    } else {
      ledgr_experiment(snapshot, strategy, opening = ledgr_opening(cash = cash), cost_model = cost_model, portfolio_state = state)
    }
    bt <- ledgr_run(exp, run_id = case, seed = 11L)
    on.exit(close(bt), add = TRUE)
    lapply(c(fills = "fills", ledger = "ledger", equity = "equity", diagnostics = "diagnostics"),
      function(what) as.data.frame(ledgr_results(bt, what)))
  }, error = function(e) e)
  if (inherits(out, "error")) return(put(case, lane, "run", "", "outcome", refusal(out)))
  put(case, lane, "run", "", "outcome", "completed")
  put_df(case, lane, "fills", out$fills, c("event_seq", "action"))
  put_df(case, lane, "ledger", out$ledger, "event_seq")
  put_df(case, lane, "equity", out$equity, "ts_utc")
  d <- out$diagnostics[out$diagnostics$stage == "execution", c("decision_ts_utc", "instrument_id", "outcome", "reason_code", "price"), drop = FALSE]
  put_df(case, lane, "execution", d, c("decision_ts_utc", "instrument_id"))
}

# ---- 1. A synthetic equity book with long decimals -------------------------
ids <- c("AAA", "BBB", "CCC", "DDD", "EEE", "FFF")
px <- c(AAA = 30, BBB = 45, CCC = 12, DDD = 151.37, EEE = 7.123, FFF = 0.731)
ts <- days(36L)
book <- do.call(rbind, lapply(ids, function(id) {
  step <- seq_along(ts)
  close <- px[[id]] * (1 + 0.05 * sin(step + match(id, ids)))
  open <- px[[id]] * (1 + 0.05 * cos(step + match(id, ids)))
  data.frame(instrument_id = id, ts_utc = ts, open = open, high = pmax(open, close) * 1.001,
    low = pmin(open, close) * 0.999, close = close, volume = 1000 + step / 3, stringsAsFactors = FALSE)
}))
rebalance <- function(ctx, params) {
  k <- ctx$state$k + 1L
  targets <- if (k %% 3L == 0L) {
    ledgr_target_rebalance(ctx, weights = c(AAA = 0.2, BBB = 0.2, CCC = 0.15, DDD = 0.15, EEE = 0.1, FFF = 0.1), invest_fraction = 0.9)
  } else {
    ctx$hold()
  }
  ledgr_strategy_result(targets, k = k)
}
costed <- function() ledgr_cost_chain(ledgr_cost_spread_bps(10), ledgr_cost_fixed_fee(1), ledgr_cost_notional_bps_fee(5))
for (lane in c("df", "facts", "direct")) {
  path <- build("book", lane, book)
  if (is.null(path)) next
  run("book_zero_cost", lane, path, rebalance, ledgr_cost_zero(), state = list(k = 0L))
  run("book_costed", lane, path, rebalance, costed(), state = list(k = 0L))
}

# ---- 2. A fixed-quantity spread and fee witness ----------------------------
# Raw targets, so quantities do not depend on cash: buy on the first pulse,
# sell part on the fourth.
fixed <- function(ctx, params) {
  k <- ctx$state$k + 1L
  targets <- ctx$hold()
  if (k == 1L) targets[c("AAA", "DDD", "FFF")] <- c(10, 3, 700)
  if (k == 4L) targets[c("AAA", "FFF")] <- c(4, 0)
  ledgr_strategy_result(targets, k = k)
}
for (lane in c("df", "facts", "direct")) {
  path <- build("fixed_quantity", lane, book[book$ts_utc <= ts[[8L]], ])
  if (!is.null(path)) run("fixed_quantity_costed", lane, path, fixed, costed(), state = list(k = 0L))
}

# ---- 3. Tiny prices: import, next open and mark ----------------------------
tiny_bars <- function(price) {
  t4 <- days(4L)
  rbind(
    data.frame(instrument_id = "MICRO", ts_utc = t4, open = price, high = price, low = price, close = price, volume = 1e12),
    data.frame(instrument_id = "PLAIN", ts_utc = t4, open = 10, high = 10, low = 10, close = 10, volume = 1000))
}
buy_micro <- function(ctx, params) {
  k <- ctx$state$k + 1L
  targets <- ctx$hold()
  if (k == 1L) targets[["MICRO"]] <- 1e6
  ledgr_strategy_result(targets, k = k)
}
for (price in c(4e-9, 1.4e-8)) {
  case <- sprintf("tiny_%s", format(price, scientific = TRUE))
  for (lane in c("df", "facts", "direct")) {
    path <- build(case, lane, tiny_bars(price))
    if (!is.null(path)) run(paste0(case, "_buy"), lane, path, buy_micro, ledgr_cost_zero(), cash = 1000, state = list(k = 0L))
  }
}

# ---- 4. A long valid decimal, a hidden bounds violation, zero volume -------
one_bar <- function(open, high, low, close, volume = 10.000000009) {
  data.frame(instrument_id = "AAA", ts_utc = days(2L), open = open, high = high, low = low, close = close, volume = volume)
}
for (lane in c("df", "facts", "direct")) {
  build("long_decimal", lane, one_bar(1.000000001, 1.000000009, 1.000000001, 1.000000005))
  # high is below close by 3e-9: a bounds violation that the round to eight
  # decimals turns into 1 == 1.
  build("hidden_bounds_violation", lane, one_bar(1, 1.000000001, 1, 1.000000004))
  build("zero_volume", lane, one_bar(2.5, 2.5, 2.5, 2.5, volume = 0))
  build("non_positive", lane, one_bar(1, 1, 0, 1))
}
invisible(build("hidden_bounds_violation_quarantine", "facts", one_bar(1, 1.000000001, 1, 1.000000004), invalid = "quarantine"))
invisible(build("tiny_4e-09_quarantine", "facts", tiny_bars(4e-9), invalid = "quarantine"))

# ---- 5. CSV text, apart from the import rule -------------------------------
csv <- tempfile(fileext = ".csv")
writeLines(c("instrument_id,ts_utc,open,high,low,close,volume",
  "AAA,2024-01-01T16:00:00Z,1.000000001,1.000000009,1.000000001,1.000000005,10.000000009",
  "AAA,2024-01-02T16:00:00Z,0.000000004,0.000000014,0.000000004,0.000000014,5"), csv)
csv_out <- tryCatch({
  path <- tempfile(fileext = ".duckdb")
  snapshot <- ledgr_snapshot_from_csv(csv, db_path = path)
  root <- ledgr_snapshot_info(snapshot)$snapshot_hash
  ledgr_snapshot_close(snapshot)
  list(root = root, path = path)
}, error = function(e) e)
if (inherits(csv_out, "error")) {
  put("csv_text", "csv", "import", "", "outcome", refusal(csv_out))
} else {
  put("csv_text", "csv", "import", "", "outcome", "admitted")
  put("csv_text", "csv", "import", "", "root", csv_out$root)
  put_df("csv_text", "csv", "bars", stored_bars(csv_out$path), c("instrument_id", "ts_utc"))
}
# The parser's doubles for the same text, with no ledgr in between.
parsed <- utils::read.csv(csv, colClasses = c("character", "character", rep("numeric", 5L)))
put_df("csv_text", "parser", "bars", parsed, c("instrument_id", "ts_utc"))

out <- do.call(rbind, rows$x)
utils::write.csv(out, a[[2L]], row.names = FALSE, fileEncoding = "UTF-8")
cat("CASES rows", nrow(out), "cases", length(unique(out$case)), "\n")
