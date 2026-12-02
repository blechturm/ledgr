# One-instrument causal-history substrate built from literal vectors. `close`
# NA marks a missing bar; `fields` overrides individual OHLCV vectors.
indicator_history_axis <- function(n) {
  as.POSIXct("2020-01-01 21:00:00", tz = "UTC") + (seq_len(n) - 1L) * 86400
}

indicator_history_substrate <- function(close,
                                   fields = list(),
                                   lifetime = NULL,
                                   policy = ledgr_history_policy(),
                                   instrument_id = "AAA") {
  n <- length(close)
  axis <- indicator_history_axis(n)
  values <- list(
    open = close,
    high = close + 1,
    low = close - 1,
    close = close,
    volume = rep(1000, n)
  )
  values[names(fields)] <- fields
  observed <- Reduce(`|`, lapply(values[c("open", "high", "low", "close")], is.finite))
  bars <- data.frame(
    instrument_id = instrument_id,
    ts_utc = axis,
    open = values$open,
    high = values$high,
    low = values$low,
    close = values$close,
    volume = values$volume,
    stringsAsFactors = FALSE
  )[observed, , drop = FALSE]
  families <- "sessions"
  if (!is.null(lifetime)) families <- c(families, "lifetime")
  data <- list(
    families = data.frame(family = families, stringsAsFactors = FALSE),
    lifetime = if (is.null(lifetime)) NULL else lifetime$rows,
    sessions = data.frame(
      venue_id = "V",
      session_date = as.Date(axis),
      status = "open",
      session_open = axis - 6 * 3600,
      session_close = axis,
      knowledge_time = axis - 6 * 3600,
      stringsAsFactors = FALSE
    )
  )
  config <- list(
    universe = list(instrument_ids = instrument_id),
    availability = list(
      universe_rule = NULL,
      valuation_policy = unclass(ledgr_valuation_stale())
    ),
    history_policy = policy
  )
  ledgr:::ledgr_history_substrate(
    bars = ledgr_test_hydrated_bars(bars, instrument_id, axis),
    instrument_ids = instrument_id,
    axis = axis,
    availability_data = data,
    availability_config = config,
    snapshot_hash = "ws43"
  )
}

indicator_feature_values <- function(substrate, definition, ...) {
  out <- ledgr:::ledgr_history_compute_feature_series(
    substrate,
    list(definition),
    ...
  )
  as.numeric(out[[1L]][1L, ])
}

# Live-path values of one definition over a bars frame's rows, one session
# per row (Cut 22 decision 4: the replacement for the deleted v0.1.4
# ledgr_compute_feature_series()). `from` and `to` bound the calculation to
# sessions from..to of the frame.
indicator_bars_feature_values <- function(bars, definition, from = NULL, to = NULL) {
  fields <- as.list(bars)[intersect(names(bars), c("open", "high", "low", "volume"))]
  substrate <- indicator_history_substrate(as.numeric(bars$close), fields = fields)
  indicator_feature_values(
    substrate,
    definition,
    calculation_start = if (is.null(from)) NULL else substrate$axis[[from]],
    calculation_end = if (is.null(to)) NULL else substrate$axis[[to]]
  )
}
