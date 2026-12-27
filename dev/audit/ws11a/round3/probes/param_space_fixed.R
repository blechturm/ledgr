# Research question 4, remaining check (macro plan revision 60): vary one
# parameter at a time with the others fixed, and tell untested combinations,
# failed trials and observed zeroes apart. Same sweep as param_space.R.
# Rscript --vanilla param_space_fixed.R <probe-dir> <empty-output-dir>
args <- commandArgs(TRUE)
source(file.path(args[1], "common.R"))
out <- normalizePath(args[2], mustWork = TRUE)
suppressPackageStartupMessages({ library(dplyr); library(tidyr) })

s <- ledgr_snapshot_from_df(ledgr_demo_bars, db_path = file.path(out, "fixed.duckdb"), snapshot_id = "demo")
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
sg <- sg[sg$fast_n_guard == 1 | sg$buffer == 0.02, ]
sweep <- ledgr_sweep(ex, ledgr_grid_cross(features = fg, strategy = sg), seed = 11L, stop_on_error = FALSE)

tidy <- tibble::as_tibble(sweep) |>
  select(candidate_id, status, params, feature_params, sharpe_ratio, total_return, n_trades) |>
  unnest_wider(feature_params) |> unnest_wider(params)
ok <- filter(tidy, fast_n_guard == 1)
best <- slice_max(filter(ok, status == "DONE"), sharpe_ratio, n = 1, with_ties = FALSE)
lines <- sprintf("best: fast_n %d, slow_n %d, buffer %.2f, Sharpe %.3f",
                 best$fast_n, best$slow_n, best$buffer, best$sharpe_ratio)

# One parameter at a time, the other two held at the best candidate's values.
for (p in c("fast_n", "slow_n", "buffer")) {
  fixed <- setdiff(c("fast_n", "slow_n", "buffer"), p)
  slice <- ok
  for (f in fixed) slice <- slice[slice[[f]] == best[[f]], ]
  slice <- arrange(slice, .data[[p]]) |> select(all_of(p), status, sharpe_ratio, total_return, n_trades)
  lines <- c(lines, sprintf("== vary %s; %s fixed at the best ==", p, paste(fixed, collapse = " and ")),
             capture.output(print(slice)))
}

# The full design over the two ordered parameters at buffer 0.02: each
# cell is untested (fast_n 40 was never swept), failed or incomplete, an
# unavailable score, an observed zero, or a value. Classify by the displayed
# score only: a held position can earn returns without a closed trade.
classify <- function(status, score) {
  case_when(is.na(status) ~ "untested",
            status != "DONE" ~ paste("not done:", status),
            is.na(score) ~ "score unavailable",
            score == 0 ~ "observed zero",
            TRUE ~ sprintf("%.2f", score))
}
check <- tibble::tibble(status = c(NA, "FAILED", "INCOMPLETE", "DONE", "DONE", "DONE"),
                        score = c(NA, NA, 0.5, NA, 0, 0.4), n_trades = c(NA, NA, 3L, 2L, 5L, 0L))
check$cell <- classify(check$status, check$score)
stopifnot(identical(check$cell, c("untested", "not done: FAILED", "not done: INCOMPLETE",
                                  "score unavailable", "observed zero", "0.40")))
design <- tidyr::expand_grid(fast_n = c(5L, 10L, 15L, 20L, 40L), slow_n = c(30L, 50L, 80L))
cells <- design |>
  left_join(filter(tidy, buffer == 0.02), by = c("fast_n", "slow_n"), relationship = "one-to-many") |>
  mutate(cell = classify(status, sharpe_ratio)) |>
  group_by(fast_n, slow_n) |> summarise(cells = paste(sort(unique(cell)), collapse = " | "), .groups = "drop")
lines <- c(lines, "== classifier check (synthetic rows, including a 0-trade nonzero score) ==",
           capture.output(print(check)),
           "== buffer 0.02 cells (guard 1 and planted failure 99 share a pair) ==",
           capture.output(print(tidyr::pivot_wider(cells, names_from = slow_n, values_from = cells), width = 120)))
writeLines(lines, file.path(out, "param_space_fixed.txt"))
cat(lines, sep = "\n")
