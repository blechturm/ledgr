# Source only in a disposable WS92 runner, after set_binding and before faults.
# Section 5's 14 ordinary forms, enumerated independently of the new code.
stopifnot(startsWith(ns$ledgr_feature_engine_version(), "e8677360"))
rules <- ns$ledgr_indicator_catalogue_index()
x <- rules$catalogue
move <- with(x, source == "TTR" & (
  (variant == "default" & family %in% c("SMA", "runMean", "BBands", "CCI", "MFI", "CMF")) |
  (variant == "maType=SMA" & (family %in% c("MACD", "RSI") | (family == "ATR" & output == "atr")))))
stopifnot(sum(move) == 14L, all(x$history_class[move] == "bounded"))
rules$catalogue$history_class[move] <- "history_dependent"
assign("index", rules, envir = ns$.ledgr_indicator_catalogue_cache)

# Preserve the prior condition and all its fields. Derive only the new
# message suffix, independently from the failing frame and raw volatility.
wrap("ledgr_history_feature_segment_general", function(orig) function(cert, inputs, fields, rows) {
  tryCatch(orig(cert, inputs, fields, rows), ledgr_invalid_feature_output = function(e) {
    if (cert$def$id == "ttr_vol_gk") {
      raw <- TTR::volatility(cbind(fields$open, fields$high, fields$low, fields$close)[rows, ],
                             n = 3L, calc = "garman.klass")
      bad <- which(is.nan(raw) & seq_along(rows) >= 3L)[1L]
      stopifnot(is.finite(bad), endsWith(e$message, "outside the warmup period."))
      when <- format(inputs$axis[rows[bad]], "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
      e$message <- paste(e$message, "Instrument", inputs$instrument_id, "at", paste0(when, "."))
      cat(e$message, "\n")
    }
    stop(e)
  })
})
