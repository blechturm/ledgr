# R2 candidate B: compact settings in the sweep print versus the grid print.
# Compares the two existing private renderers on the same records.
# Rscript --vanilla settings.R <empty-output-dir>
suppressPackageStartupMessages(library(ledgr))
out <- normalizePath(commandArgs(TRUE)[1], mustWork = TRUE)
ns <- asNamespace("ledgr")
records <- list(
  empty = list(),
  scalar = list(qty = 10),
  two = list(fast_n = 5L, qty = 10),
  three = list(fast_n = 5L, slow_n = 20L, qty = 10),
  six = list(a = 1, b = 2, c = 3, d = 4, e = 5, f = 6),
  character = list(side = "long", universe = "large caps"),
  logical_na = list(rebalance = TRUE, cap = NA_real_),
  long_name = list(lookback_window_for_trend_estimation = 20L),
  long_value = list(label = "a fairly long descriptive string value for a parameter"),
  vector = list(weights = c(0.5, 0.3, 0.2)),
  nested = list(risk = list(max_weight = 0.2, floor = 0)),
  date = list(start = as.Date("2020-01-01")),
  null = list(x = NULL))
rows <- lapply(names(records), function(k) data.frame(
  record = k,
  sweep_print = ns$ledgr_sweep_params_summary(records[[k]]),
  grid_print = ns$ledgr_walk_forward_preview(records[[k]])))
tab <- do.call(rbind, rows)
write.csv(tab, file.path(out, "settings_renderers.csv"), row.names = FALSE)
print(tab, right = FALSE)
