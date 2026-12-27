# Research question 4: can I understand the parameter space beyond its best
# candidate? Public API plus dplyr, tidyr and ggplot2 in the research script.
# Rscript --vanilla param_space.R <probe-dir> <empty-output-dir>
args <- commandArgs(TRUE)
source(file.path(args[1], "common.R"))
out <- normalizePath(args[2], mustWork = TRUE)
suppressPackageStartupMessages({ library(dplyr); library(tidyr); library(ggplot2) })

s <- ledgr_snapshot_from_df(ledgr_demo_bars, db_path = file.path(out, "space.duckdb"), snapshot_id = "demo")
features <- ledgr_feature_map(fast = ledgr_ind_sma(ledgr_param("fast_n")), slow = ledgr_ind_sma(ledgr_param("slow_n")))
crossover <- function(ctx, params) {
  if (params$fast_n_guard >= 99) stop("planted candidate failure")
  t <- ctx$flat()
  ok <- is.finite(ctx$fast) & is.finite(ctx$slow)
  t[ok & ctx$fast > ctx$slow * (1 + params$buffer)] <- 10
  t
}
ex <- ledgr_experiment(s, crossover, features = features, opening = ledgr_opening(10000),
                       cost_model = ledgr_cost_zero())
fg <- ledgr_feature_grid(fast_n = c(5L, 10L, 15L, 20L), slow_n = c(30L, 50L, 80L), .filter = fast_n < slow_n)
sg <- tidyr::crossing(buffer = c(0, 0.01, 0.02), fast_n_guard = c(1, 99))
sg <- sg[sg$fast_n_guard == 1 | sg$buffer == 0.02, ]   # three failing rows per feature pair
grid <- ledgr_grid_cross(features = fg, strategy = sg)
t0 <- proc.time()[["elapsed"]]
sweep <- ledgr_sweep(ex, grid, seed = 11L, stop_on_error = FALSE)
elapsed <- proc.time()[["elapsed"]] - t0
lines <- c(sprintf("candidates %d in %.1f s; status: %s", nrow(sweep), elapsed,
                   paste(names(table(sweep$status)), table(sweep$status), collapse = ", ")))

# The working recipe: unnest both parameter records next to the metrics.
tidy <- sweep |>
  tibble::as_tibble() |>
  select(candidate_id, status, params, feature_params, total_return, sharpe_ratio, max_drawdown, n_trades) |>
  unnest_wider(feature_params) |>
  unnest_wider(params)
lines <- c(lines, "== first rows of the tidy recipe ==", capture.output(print(head(tidy, 4))))

# Distribution across candidates, failed rows kept visible.
dist <- tidy |> group_by(status) |>
  summarise(n = n(), median_return = median(total_return, na.rm = TRUE),
            q10 = quantile(total_return, 0.1, na.rm = TRUE), q90 = quantile(total_return, 0.9, na.rm = TRUE))
lines <- c(lines, "== distribution by status ==", capture.output(print(dist)))

# Neighbourhood: is the best candidate isolated? Compare it with the cells one
# grid step away in each feature dimension at the same buffer.
done <- filter(tidy, status == "DONE")
best <- slice_max(done, sharpe_ratio, n = 1, with_ties = FALSE)
steps <- function(v, x) { u <- sort(unique(v)); i <- match(x, u); u[pmax(1, i - 1):pmin(length(u), i + 1)] }
near <- done |> filter(buffer == best$buffer, fast_n %in% steps(done$fast_n, best$fast_n),
                       slow_n %in% steps(done$slow_n, best$slow_n))
lines <- c(lines, "== best and its neighbours ==", capture.output(print(select(near, fast_n, slow_n, buffer, sharpe_ratio, total_return))),
           sprintf("best sharpe %.3f; neighbour median %.3f; share of DONE candidates within 0.1 of best %.2f",
                   best$sharpe_ratio, median(near$sharpe_ratio[near$candidate_id != best$candidate_id]),
                   mean(done$sharpe_ratio >= best$sharpe_ratio - 0.1)))
# Sensitivity: marginal effect of each parameter.
sens <- done |> pivot_longer(c(fast_n, slow_n, buffer), names_to = "parameter", values_to = "value") |>
  group_by(parameter, value) |> summarise(median_sharpe = median(sharpe_ratio), .groups = "drop")
lines <- c(lines, "== marginal medians ==", capture.output(print(sens, n = 20)))

# Heatmap with ordinary ggplot2.
p <- ggplot(filter(done, buffer == 0), aes(factor(fast_n), factor(slow_n), fill = sharpe_ratio)) +
  geom_tile() + geom_text(aes(label = sprintf("%.2f", sharpe_ratio)), size = 3) +
  labs(x = "fast_n", y = "slow_n", fill = "Sharpe", title = "Crossover sweep, buffer 0")
# ggsave() failed on this host's ggplot2 build (S7 property error); use a device.
heat <- tryCatch({ png(file.path(out, "heatmap.png"), 500, 350); print(p); dev.off(); "written" },
                 error = function(e) { try(dev.off(), silent = TRUE); paste("failed:", conditionMessage(e)) })

# Where do failures and warnings surface?
review <- ledgr_sweep_review(sweep, rank_by = desc(sharpe_ratio), n = 3)
options(width = 80)
lines <- c(lines, "== print(sweep) at 80 columns, first 20 lines ==", head(capture.output(print(sweep)), 20),
           "== ledgr_sweep_review() print ==", capture.output(print(review)),
           "== review$issues columns ==", paste(names(review$issues), collapse = ", "))

# Reopened: the same recipe on the saved sweep.
saved <- ledgr_sweep_save(sweep, s, sweep_id = "space")
reopened <- ledgr_sweep_open(s, saved)
tidy2 <- reopened |> tibble::as_tibble() |>
  select(candidate_id, status, params, feature_params, total_return, sharpe_ratio, max_drawdown, n_trades) |>
  unnest_wider(feature_params) |> unnest_wider(params)
lines <- c(lines, sprintf("reopened tidy recipe identical to live: %s", isTRUE(all.equal(tidy, tidy2, check.attributes = FALSE))),
           sprintf("reopened status counts: %s", paste(names(table(reopened$status)), table(reopened$status), collapse = ", ")))
writeLines(c(lines, paste("heatmap:", heat)), file.path(out, "param_space.txt"))
ledgr_snapshot_close(s)
cat("done\n")
