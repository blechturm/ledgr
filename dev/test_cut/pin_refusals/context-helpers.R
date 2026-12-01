# Invalid helper payloads use a two-ID decision axis with only AAA eligible.
payload_context <- function() {
  ts <- as.POSIXct("2026-01-02 21:00:00", tz = "UTC")
  bars <- data.frame(instrument_id = c("AAA", "OLD"), ts_utc = ts,
    open = c(10, 20), high = c(10, 20), low = c(10, 20), close = c(10, 20), volume = 100)
  features <- data.frame(instrument_id = c("AAA", "OLD"), ts_utc = ts,
    feature_name = "return_5", feature_value = c(0.2, 0.9))
  ctx <- ledgr:::ledgr_pulse_context("entrance", ts, c("AAA", "OLD"), bars, features,
    positions = c(OLD = 2), cash = 100, equity = 100)
  ctx$.pulse_lookup$cache$buyable <- c(AAA = TRUE, OLD = FALSE)
  ctx$members <- "AAA"
  ctx
}
cases <- list()
cases$payload_01 <- function() {
  ctx <- payload_context()
  ledgr_signal(ctx)
}
cases$payload_02 <- function() {
  ctx <- payload_context()
  ledgr_selection(ctx, ids = "AAA", where = c(TRUE, FALSE))
}
cases$payload_03 <- function() {
  ctx <- payload_context()
  ledgr_signal(ctx, values = NULL)
}
cases$payload_04 <- function() {
  ctx <- payload_context()
  ledgr_signal(c(AAA = 1), values = c(AAA = 1))
}
cases$payload_05 <- function() {
  ctx <- payload_context()
  ledgr_signal(ctx, universe = NULL, values = c(1, 2))
}
cases$payload_06 <- function() {
  ctx <- payload_context()
  ledgr_selection(ctx, values = c(TRUE, FALSE))
}
cases$payload_07 <- function() {
  ctx <- payload_context()
  ledgr_signal(ctx, values = c(AAA = 1, ZZZ = 2))
}
cases$payload_08 <- function() {
  ctx <- payload_context()
  ledgr_signal(ctx, values = c(AAA = 1, AAA = 2))
}
cases$payload_09 <- function() {
  ctx <- payload_context()
  ledgr_signal(ctx, values = c(OLD = 2))
}
cases$payload_10 <- function() {
  ctx <- payload_context()
  ledgr_signal(ctx, values = c(AAA = 1, OLD = Inf))
}
cases$payload_11 <- function() {
  ctx <- payload_context()
  ledgr_signal(ctx, values = matrix(c(1, 2), ncol = 1))
}
cases$payload_12 <- function() {
  ctx <- payload_context()
  ledgr_signal(ctx, values = list(1, 2))
}
cases$payload_13 <- function() {
  ctx <- payload_context()
  ledgr_signal(ctx, values = factor(c("1", "2")))
}
cases$payload_14 <- function() {
  ctx <- payload_context()
  ledgr_selection(ctx, where = c(TRUE))
}
cases$payload_15 <- function() {
  ctx <- payload_context()
  ledgr_selection(ctx, ids = "ZZZ")
}
cases$payload_16 <- function() {
  ctx <- payload_context()
  malformed <- structure(list(universe = c("AAA", "OLD")), class = "ledgr_pulse_context")
  ledgr_selection(malformed)
}
