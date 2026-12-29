# Source: git show b8dcb68e:dev/feature_parity/corpus.R
# Expand the same public bundle through the public feature-map constructor.
fx_e2e_features <- function() {
  ind <- ledgr::ledgr_indicator
  c(list(ledgr::ledgr_ind_sma(3), ledgr::ledgr_ind_ema(3), ledgr::ledgr_ind_returns(2), ledgr::ledgr_ind_returns(1),
         ledgr::ledgr_ind_ttr("SMA", input = "close", n = 3L),
         ledgr::ledgr_ind_ttr("ATR", input = "hlc", output = "atr", n = 3L),
         ledgr::ledgr_ind_ttr("MFI", input = "hlcv", n = 3L),
         ledgr::ledgr_ind_ttr("aroon", input = "hl", output = "oscillator", n = 3L),
         ind("custom_volume", fn = function(bars) as.numeric(utils::tail(bars$close, 1L)), requires_bars = 1L,
             series_fn = function(bars) as.numeric(bars$close) + ifelse(is.finite(bars$volume), bars$volume * 1e-6, 0),
             required_fields = "close"),
         ind("custom_open_fn", fn = function(window) sum(window$open, na.rm = TRUE) + mean(window$close),
             requires_bars = 3L, gap_contract = "strict_window", required_fields = "close")),
    pin_bundle_indicators(
      ledgr::ledgr_ind_ttr_outputs("MACD", input = "close", nFast = 2L, nSlow = 3L, nSig = 2L)))
}
