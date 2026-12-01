# The same supported reads as the topic's refusal block; no source messages.
cases <- list(
  unknown_field = function() {
    ts <- as.POSIXct("2020-01-02", tz = "UTC")
    bars <- data.frame(ts_utc = ts, instrument_id = "AAA", open = 10, high = 11, low = 9, close = 10, volume = 100)
    ctx <- ledgr:::ledgr_pulse_context("field-refusal", ts, "AAA", bars, cash = 1000, equity = 1000)
    ctx$returns_20
  },
  retired_feature = function() {
    ts <- as.POSIXct("2020-01-02", tz = "UTC")
    bars <- data.frame(ts_utc = ts, instrument_id = "AAA", open = 10, high = 11, low = 9, close = 10, volume = 100)
    ctx <- ledgr:::ledgr_pulse_context("field-refusal", ts, "AAA", bars, cash = 1000, equity = 1000)
    ctx$feature
  },
  retired_features = function() {
    ts <- as.POSIXct("2020-01-02", tz = "UTC")
    bars <- data.frame(ts_utc = ts, instrument_id = "AAA", open = 10, high = 11, low = 9, close = 10, volume = 100)
    ctx <- ledgr:::ledgr_pulse_context("field-refusal", ts, "AAA", bars, cash = 1000, equity = 1000)
    ctx$features
  }
)

# Primitive contexts exercise the same field refusals as execution contexts.
field_context <- function() {
  ts <- as.POSIXct("2020-01-02", tz = "UTC")
  bars <- data.frame(ts_utc = ts, instrument_id = "AAA", open = 10, high = 11, low = 9, close = 10, volume = 100)
  ledgr:::ledgr_pulse_context("field-refusal", ts, "AAA", bars, cash = 1000, equity = 1000)
}
cases$field__feature_ids <- function() field_context()[[".feature_ids"]]
cases$field__feature_projection <- function() field_context()[[".feature_projection"]]
cases$field__feature_pulse_idx <- function() field_context()[[".feature_pulse_idx"]]
cases$field__feature_table_current <- function() field_context()[[".feature_table_current"]]
cases$field_bar <- function() field_context()[["bar"]]
cases$field_bars <- function() field_context()[["bars"]]
cases$field_current_targets <- function() field_context()[["current_targets"]]
cases$field_feature_table <- function() field_context()[["feature_table"]]
cases$field_features <- function() field_context()[["features"]]
cases$field_features_wide <- function() field_context()[["features_wide"]]
cases$field_idx <- function() field_context()[["idx"]]
cases$field_missing_column <- function() field_context()[["missing_column"]]
cases$field_positions <- function() field_context()[["positions"]]
cases$field_safety_state <- function() field_context()[["safety_state"]]
cases$field_targets <- function() field_context()[["targets"]]
cases$field_tradable <- function() field_context()[["tradable"]]
cases$field_vec <- function() field_context()[["vec"]]
