# Supply output_dir before sourcing. The chart object remains available as price_plot.
library(ledgr)
library(dplyr)

bars <- ledgr_demo_bars |>
  filter(instrument_id == "DEMO_01",
         between(ts_utc, ledgr_utc("2019-01-01"), ledgr_utc("2019-02-28")))
snapshot <- ledgr_snapshot_from_df(bars, snapshot_id = "analyst",
                                   db_path = ledgr_temp_store())

# Hold one share while the three-bar average exceeds the slow average.
crossover <- function(ctx, params) {
  target <- ctx$flat()
  ready <- is.finite(ctx$fast) & is.finite(ctx$slow)
  target[ready & ctx$fast > ctx$slow] <- 1
  target
}
features <- ledgr_feature_map(fast = ledgr_ind_sma(3L),
                              slow = ledgr_ind_sma(ledgr_param("slow_n")))
experiment <- ledgr_experiment(snapshot, crossover, features = features,
                               opening = ledgr_opening(cash = 10000),
                               cost_model = ledgr_cost_zero())

# Read ten bars through January 30, keeping the earlier history for the average.
cutoff <- ledgr_pulse_snapshot(experiment, ts_utc = ledgr_utc("2019-01-30"),
                               feature_params = list(slow_n = 8L))
prices <- ledgr_history_frame(cutoff, bar = "close", lookback = 10L)
average <- ledgr_history_frame(cutoff, feature = "slow", lookback = 10L)
stopifnot(ledgr_history_info(average)$used_before_window,
          identical(prices$ts_utc, average$ts_utc))
chart_data <- tibble(date = as.Date(prices$ts_utc), close = prices$DEMO_01,
                     sma_8 = average$DEMO_01)
close(cutoff)
price_plot <- ggplot2::ggplot(chart_data, ggplot2::aes(x = date)) +
  ggplot2::geom_line(ggplot2::aes(y = close, colour = "Close")) +
  ggplot2::geom_line(ggplot2::aes(y = sma_8, colour = "8-bar SMA")) +
  ggplot2::labs(title = "DEMO_01", x = NULL, y = "Price", colour = NULL) +
  ggplot2::theme_minimal()
plot_file <- file.path(output_dir, "analyst-price.png")
ggplot2::ggsave(plot_file, price_plot, width = 6, height = 3, dpi = 110)

trace_first_fill <- function(slow_n) {
  lookback <- list(slow_n = slow_n)
  bt <- ledgr_run(experiment, feature_params = lookback)
  on.exit(close(bt))
  fill <- ledgr_results(bt, "fills") |> slice_head(n = 1)
  execution <- ledgr_results(bt, "diagnostics") |>
    filter(stage == "execution", event_seq == fill$event_seq)
  decision <- ledgr_run_explain(bt, fill$instrument_id, execution$decision_ts_utc)
  signal <- ledgr_pulse_snapshot(experiment, ts_utc = decision$ts_utc,
                                 feature_params = lookback)
  on.exit(close(signal), add = TRUE)
  stopifnot(nrow(execution) == 1L, decision$execution_outcome == "filled",
            execution$execution_ts_utc == fill$ts_utc, signal$fast > signal$slow)
  tibble(instrument = fill$instrument_id, slow_bars = slow_n,
         decision_date = as.Date(decision$ts_utc), sma_fast = unname(signal$fast),
         sma_slow = unname(signal$slow), target_shares = decision$target_after_risk,
         fill_date = as.Date(fill$ts_utc), side = fill$side,
         filled_shares = fill$qty, fill_price = fill$price,
         final_equity = tail(ledgr_results(bt, "equity")$equity, 1))
}
first_fills <- bind_rows(trace_first_fill(8L), trace_first_fill(15L))
write.csv(first_fills, file.path(output_dir, "analyst.csv"), row.names = FALSE)
ledgr_snapshot_close(snapshot)
