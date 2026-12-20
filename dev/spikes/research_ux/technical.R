# Breakout above a 20-close Bollinger band on the packaged daily fixture.
library(ledgr)

technical_study <- function(output_dir) {
  data("ledgr_demo_bars", package = "ledgr", envir = environment())
  bars <- head(subset(ledgr_demo_bars, instrument_id == "DEMO_01"), 65L)
  snapshot <- ledgr_snapshot_from_df(bars)
  on.exit(ledgr_snapshot_close(snapshot), add = TRUE)

  bands <- ledgr_ind_ttr_outputs("BBands", input = "close",
                                outputs = c("dn", "up"), n = 20)
  ids <- ledgr_feature_id(bands)
  strategy <- function(ctx, params) {
    targets <- ctx$flat()
    above <- is.finite(ctx$bbands_up) & ctx$close > ctx$bbands_up
    targets[above] <- 1
    targets
  }
  exp <- ledgr_experiment(snapshot, strategy, features = ledgr_feature_map(bands),
                          opening = ledgr_opening(cash = 10000),
                          cost_model = ledgr_cost_zero())

  # Read the complete series once per output, keeping the initial warmup NAs.
  ctx <- ledgr_pulse_snapshot(exp, ts_utc = max(bars$ts_utc))
  on.exit(close(ctx), add = TRUE, after = FALSE)
  closes <- ledgr_history_frame(ctx, bar = "close", lookback = Inf)
  reference <- TTR::BBands(closes$DEMO_01, n = 20)
  values <- data.frame(date = as.Date(closes$ts_utc, tz = "UTC"), close = closes$DEMO_01,
                       ttr_dn = reference[, "dn"], ttr_up = reference[, "up"])
  for (id in ids) {
    series <- ledgr_history_frame(ctx, feature = id, lookback = Inf,
                                  min_observations = 1L)
    stopifnot(identical(series$ts_utc, closes$ts_utc))
    values[[id]] <- series$DEMO_01
  }
  stopifnot(isTRUE(all.equal(values$bbands_dn, values$ttr_dn, tolerance = 1e-10)),
            isTRUE(all.equal(values$bbands_up, values$ttr_up, tolerance = 1e-10)))

  bt <- ledgr_run(exp, run_id = "technical-bands")
  on.exit(close(bt), add = TRUE, after = FALSE)
  fills <- ledgr_run_fills(bt)
  day <- match(values$date, as.Date(fills$recording_pulse_ts_utc, tz = "UTC"))
  values$breakout <- is.finite(values$bbands_up) & values$close > values$bbands_up
  values$fill_side <- fills$side[day]
  values$fill_price <- fills$price[day]
  values$display <- values$date >= as.Date("2018-02-05") &
    values$date <= as.Date("2018-02-20")
  write.csv(values, file.path(output_dir, "technical.csv"), row.names = FALSE, na = "")

  view <- values[values$display, ]
  png(file.path(output_dir, "technical.png"), width = 900, height = 480)
  on.exit(dev.off(), add = TRUE, after = FALSE)
  matplot(view$date, view[c("close", "bbands_dn", "bbands_up")], type = "l",
          lty = c(1, 2, 2), lwd = 2, col = c("black", "#297C8A", "#297C8A"),
          xaxt = "n", xlab = "Session date (2018)", ylab = "Price",
          main = "DEMO_01 daily close and 20-session Bollinger bands")
  ticks <- view$date[seq(1, nrow(view), 2)]
  axis(1, at = ticks, labels = format(ticks, "%b %d"))
  points(view$date[view$breakout], view$close[view$breakout], pch = 19,
         col = "#AD452C", cex = 1.4)
  legend("bottomleft", c("Close", "Lower / upper band", "Close above upper band"),
         col = c("black", "#297C8A", "#AD452C"), lty = c(1, 2, NA),
         pch = c(NA, NA, 19), bty = "n", horiz = TRUE)
}

technical_study(output_dir)
