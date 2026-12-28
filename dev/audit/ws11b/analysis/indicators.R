library(dplyr, warn.conflicts = FALSE)

cat("Names in a fresh session's registry:", ledgr_indicator_list(), "\n")
cat("Installed indicator help present:\n")
topics <- c("ledgr_indicator_list", "ledgr_ind_sma", "ledgr_ind_ttr", "ledgr_ind_ttr_outputs",
            "ledgr_ind_ttr_warmup_rules", "ledgr_run_preparation", "ledgr_history_frame")
print(setNames(vapply(topics, function(x) length(help(x, package = "ledgr")) > 0, logical(1)), topics))
print(subset(ledgr_ind_ttr_warmup_rules(), ttr_fn == "BBands"))
bb <- ledgr_ind_ttr_outputs("BBands", input = "close", n = 3L)
ids <- ledgr_feature_id(bb)
print(ids)
native <- ledgr_ind_sma(3L)
features <- ledgr_feature_map(bb, sma = native)

# The late-lifetime fixture in causal-history plus one missing AAA session.
days <- as.Date("2021-01-04") + c(0:4, 7:9)
calendar <- seq(min(days), max(days), by = "day")
is_open <- calendar %in% days
close_at <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
open_at <- function(d) as.POSIXct(paste(d, "14:30:00"), tz = "UTC")
bars <- data.frame(instrument_id = rep(c("AAA", "DDD"), each = 8L),
                   ts_utc = rep(close_at(days), 2L),
                   close = c(11:18, 41, 43, 46, 50, 55, 61, 68, 76))
bars$open <- bars$high <- bars$low <- bars$close
bars$volume <- 100
bars <- bars[-4L, ]
members <- data.frame(effective_from = close_at(days[1] - 1), knowledge_time = close_at(days[1] - 1))
members$members <- I(list(c("AAA", "DDD")))
facts <- ledgr_facts(
  ledgr_facts_sessions(data.frame(session_date = calendar, status = ifelse(is_open, "open", "closed"),
    session_open = ifelse(is_open, "14:30:00", NA), session_close = ifelse(is_open, "21:00:00", NA)),
    venue_id = "DEMO", knowledge = "assume_effective"),
  ledgr_facts_membership_snapshots(members, universe_id = "late", complete = TRUE,
                                   knowledge = "assume_effective"),
  ledgr_facts_lifetime(data.frame(instrument_id = "DDD", effective_from = open_at(days[5]),
    effective_to = open_at(days[7]), knowledge_time = open_at(days[7]),
    assertion = "known_inactive", terminal_event = NA_character_)))
path <- file.path(work, "indicator.duckdb")
s <- ledgr_snapshot_from_df(bars, data.frame(instrument_id = c("AAA", "DDD")),
                            db_path = path, snapshot_id = "late", facts = facts,
                            price_basis = "split_adjusted")
strategy <- function(ctx, params) {
  qty <- ctx$flat()
  if (is.finite(ctx$bbands_mavg[["AAA"]])) qty[["AAA"]] <- 1
  qty
}
experiment <- function(policy) ledgr_experiment(s, strategy, features = features,
  universe = ledgr_universe_members("late"), history_policy = policy,
  opening = ledgr_opening(1000), cost_model = ledgr_cost_zero())
ex <- experiment(ledgr_history_policy())
no_carry <- experiment(ledgr_history_policy(price_carry = NULL))
read_history <- function(pulse, ...) {
  ledgr_history_frame(pulse, ..., lookback = Inf, instruments = c("AAA", "DDD"),
                      min_observations = 0L, layout = "long")
}
at <- ledgr_pulse_snapshot(ex, ts_utc = days[7])
early <- ledgr_pulse_snapshot(ex, ts_utc = days[6])
no <- ledgr_pulse_snapshot(no_carry, ts_utc = days[7])
price <- read_history(at, bar = "close")
prices_early <- read_history(early, bar = "close")
prices_no_carry <- read_history(no, bar = "close")
hist <- setNames(lapply(c(ids, "sma"), function(f) read_history(at, feature = f)), c(ids, "sma"))
history_no_carry <- read_history(no, feature = "sma")
early_mavg <- read_history(early, feature = "bbands_mavg")

key <- c("ts_utc", "instrument_id")
indicator_values <- lapply(names(hist), function(f) {
  select(hist[[f]], all_of(key), !!f := value)
})
combined <- Reduce(function(x, y) left_join(x, y, by = key, relationship = "one-to-one"),
                   indicator_values, init = select(price, all_of(key), close = value, expected, observed))
cat("Aligned prices and feature values at the later cutoff:\n")
print(as.data.frame(combined), row.names = FALSE)
cat("Bar and mavg rows for the two retroactively inactive DDD sessions:\n")
affected <- function(x) filter(x, instrument_id == "DDD", ts_utc %in% close_at(days[5:6])) |>
  select(ts_utc, instrument_id, value, expected, missing_reason) |> as.data.frame()
early_price_rows <- affected(prices_early)
late_price_rows <- affected(price)
early_feature_rows <- affected(early_mavg)
late_feature_rows <- affected(hist$bbands_mavg)
print(rbind(before_price = early_price_rows, after_price = late_price_rows,
            before_feature = early_feature_rows, after_feature = late_feature_rows))
stopifnot(all(early_price_rows$expected), !any(late_price_rows$expected),
          identical(early_feature_rows, late_feature_rows))

cat("AAA gap and warm-up, with and without carry:\n")
brief_history <- function(x) {
  filter(x, instrument_id == "AAA", ts_utc <= close_at(days[6])) |>
    select(ts_utc, value, any_of(c("observed", "carried", "ready", "input_carried",
                                  "output_carried", "calculation_valid", "missing_reason"))) |>
    as.data.frame()
}
print(lapply(list(price = price, no_carry_price = prices_no_carry, mavg = hist$bbands_mavg, up = hist$bbands_up,
                  sma = hist$sma, no_carry_sma = history_no_carry), brief_history))
cat("History cutoff and observation requirement:\n")
h <- ledgr_history_info(hist$bbands_mavg)
print(h[c("cutoff_utc", "available_lookback", "window_start_utc", "used_before_window")])
wide_mavg <- ledgr_history_frame(at, feature = "bbands_mavg", lookback = Inf,
                                instruments = c("AAA", "DDD"), min_observations = 0L)
mavg_matrix <- ledgr_history_matrix(wide_mavg)
stopifnot(isTRUE(all.equal(as.numeric(mavg_matrix[, "AAA"]),
                        hist$bbands_mavg$value[hist$bbands_mavg$instrument_id == "AAA"])))
short_warmup <- ledgr_history_frame(at, feature = "bbands_mavg", lookback = Inf,
                                   instruments = "AAA")
cat("History sample passes all-sessions default:", ledgr_passed_warmup(short_warmup), "\n")
cat("Pulse projections:\n")
long <- ledgr_pulse_features(at, features)
wide <- ledgr_pulse_wide(at, features)
print(long, n = Inf)
cat("Wide columns:", names(wide), "\n")
print(wide[grep("^AAA__(ohlcv_close|feature_bbands)", names(wide))], width = Inf)
stopifnot(wide$AAA__ohlcv_close == 17, wide$AAA__feature_bbands_mavg == 16,
          filter(long, instrument_id == "AAA", alias == "bbands_mavg")$feature_value == 16)

# Independent provider calculation on the first contiguous observed segment.
reference <- TTR::BBands(c(11, 12, 13), n = 3L)
third <- filter(combined, instrument_id == "AAA", ts_utc == close_at(days[3]))
stopifnot(isTRUE(all.equal(unname(unlist(third[ids])), unname(reference[3L, ]))))
cat("Every output matches TTR::BBands on the first complete window.\n")
close(no)
close(early)
close(at)

bt <- ledgr_run(ex, run_id = "bands")
preparation <- ledgr_run_preparation(s, "bands")
print(as.data.frame(select(preparation, feature_id, kind, output, requires_bars, stable_after, history_class, input_carry,
                           provider_version, provider_attested)), row.names = FALSE)
stopifnot(nrow(preparation) == 5L, all(preparation$requires_bars == 3L))
close(bt)
ledgr_snapshot_close(s)
s <- ledgr_snapshot_open(path, "late", verify = TRUE)
stopifnot(identical(preparation, ledgr_run_preparation(s, "bands")))
cat("Same prepared definitions after reopening by run ID. Strategy source above consults only mavg.\n")
ledgr_snapshot_close(s)
