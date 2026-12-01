# Exact input fixtures for causal-identity refusal records.
fixture_file <- file.path(repo, "tests/testthat/helper-history-fixtures.R")
fixture_text <- paste(sub("\r$", "", readLines(fixture_file, encoding = "UTF-8")), collapse = "\n")
stopifnot(identical(digest::digest(fixture_text, algo = "sha256", serialize = FALSE), "6b5d84fc4f64d392b6aab97b3a36af2228211eb5d06e38572e0339f9870ce203"))
eval(parse(fixture_file)[[1L]])

cases <- list(
  staged_empty = function() {
    ledgr:::ledgr_history_worker_clear()
    on.exit(ledgr:::ledgr_history_worker_clear(), add = TRUE)
    ledgr:::ledgr_history_worker_take("missing")
  },
  precompute_range = function() {
    fixture <- ws42_history_fixture()
    on.exit(ledgr_snapshot_close(fixture$snapshot), add = TRUE)
    grid <- ledgr_grid_named(candidate_1 = list(strategy = list(tag = "a")), candidate_2 = list(strategy = list(tag = "b")))
    early <- ledgr_precompute_features(fixture$exp, grid, end = fixture$axis[[6L]])
    ledgr_sweep(fixture$exp, grid, precomputed_features = early)
  },
  captured_scale = function() {
  make_indicator <- function(scale) {
      ledgr_indicator(id = "captured_scale", fn = function(window) tail(window$close, 1L) * scale, series_fn = function(bars,
          params) bars$close * scale, requires_bars = 1L)
  }
  bars <- data.frame(instrument_id = "AAA", ts_utc = as.POSIXct(as.Date("2020-01-01") + 0:5, tz = "UTC"), open = 111:116, high = 111:116, low = 111:116, close = 111:116, volume = 1)
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
      target <- ctx$flat()
      value <- ctx[["captured_scale"]][["AAA"]]
      if (is.finite(value) && value > params$threshold)
          target[["AAA"]] <- 1
      target
  }
  experiment <- function(scale) {
      ledgr_experiment(opening = ledgr_opening(cash = 1e+05), snapshot, strategy, features = list(make_indicator(scale)),
          cost_model = ledgr_cost_zero())
  }
  grid <- ledgr_grid_named(one = list(strategy = list(threshold = 0)))
  original <- experiment(1)
  changed <- experiment(2)
  precomputed <- ledgr_precompute_features(original, grid)
    ledgr_sweep(changed, grid, precomputed_features = precomputed)
  }
)

missing_knowledge <- function(family) {
  days <- as.Date("2021-01-04") + c(0:4, 7:9)
  utc <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  axis <- utc(days)
  bars <- rbind(data.frame(instrument_id = "AAA", ts_utc = axis, close = 10 + seq_along(axis)), data.frame(instrument_id = "BBB",
      ts_utc = axis, close = 20 + seq_along(axis)))
  bars$open <- bars$high <- bars$low <- bars$close
  bars$volume <- 100
  calendar <- seq(min(days), max(days), by = "day")
  open <- calendar %in% days
  sessions <- ledgr_facts_sessions(data.frame(session_date = calendar, status = ifelse(open, "open", "closed"), session_open = ifelse(open,
      "14:30:00", NA), session_close = ifelse(open, "21:00:00", NA)), venue_id = "V", knowledge = "assume_effective")
  members <- data.frame(effective_from = utc(days[[1L]] - 1), source = "t")
  members$knowledge_time <- members$effective_from
  members$members <- I(list(c("AAA", "BBB")))
  known_members <- ledgr_facts_membership_snapshots(members, universe_id = "u", complete = TRUE)
  unknown <- list(trading_status = ledgr_facts_trading_status(data.frame(instrument_id = "BBB", effective_from = axis[[3L]],
      status = "halted", source = "t")), lifetime = ledgr_facts_lifetime(data.frame(instrument_id = "BBB", effective_from = axis[[4L]],
      assertion = "known_inactive", source = "t")), membership = ledgr_facts_membership_intervals(data.frame(instrument_id = c("AAA",
      "BBB"), effective_from = axis[[1L]] - 86400, knowledge_time = c(axis[[1L]] - 86400, NA), member = TRUE, source = "t"),
      universe_id = "u"))
      facts <- if (identical(family, "membership")) {
          ledgr_facts(sessions, unknown[[family]])
      }
      else {
          ledgr_facts(sessions, known_members, unknown[[family]])
      }
      snapshot <- ledgr_snapshot_from_df(bars, data.frame(instrument_id = c("AAA", "BBB")), db_path = tempfile(fileext = ".duckdb"),
          facts = facts, price_basis = "split_adjusted")
      exp <- ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = ledgr_universe_members("u"),
          features = ledgr_feature_map(fast = ledgr_ind_sma(2)), valuation_policy = ledgr_valuation_stale(3), cost_model = ledgr_cost_zero(),
          opening = ledgr_opening(cash = 1000))
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)
  ledgr_run(exp, run_id = paste0("na-", family))
}
cases$knowledge_trading_status <- function() missing_knowledge("trading_status")
cases$knowledge_lifetime <- function() missing_knowledge("lifetime")
cases$knowledge_membership <- function() missing_knowledge("membership")
