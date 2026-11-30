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
