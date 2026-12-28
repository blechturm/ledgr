library(dplyr, warn.conflicts = FALSE)
library(tidyr)

# Calendar and stopped valuation adapted from the Cut 58 score-state probe.
days <- as.Date("2025-01-06") + 0:23
sessions <- ledgr_facts_sessions(data.frame(session_date = days, status = "open",
  session_open = "09:00:00", session_close = "16:00:00"),
  venue_id = "DEMO", knowledge = "assume_effective")
bar <- function(id, day, price) data.frame(instrument_id = id,
  ts_utc = as.POSIXct(day, tz = "UTC") + 16 * 3600,
  open = price, high = price, low = price, close = price, volume = 1000)
aaa <- 100 * cumprod(c(1, rep(c(1.010, 1.012), length.out = 23)))
bbb <- 50 + c(0, 1, -0.5, 1.5, 0.5, 2, 1, 0, 2.5, 1.5, 3, 2,
              3.5, 4, 3, 5, 3, 2, 5, 4, 5, 6, 8, 7)
bars <- rbind(bar("AAA", days[-12], aaa[-12]), bar("BBB", days, bbb))
path <- file.path(work, "sweep.duckdb")
s <- ledgr_snapshot_from_df(bars, facts = ledgr_facts(sessions), price_basis = "split_adjusted",
                            db_path = path, snapshot_id = "sensitivity")
features <- ledgr_feature_map(signal = ledgr_ind_sma(ledgr_param("window")))
trend <- function(ctx, params) {
  if (params$rule$buffer < 0) stop("negative trend buffer")
  targets <- ctx$flat()
  id <- params$rule$asset
  if (is.finite(ctx$signal[[id]]) && ctx$close[[id]] >= ctx$signal[[id]] * (1 + params$rule$buffer)) {
    targets[[id]] <- sum(params$tranches[seq_len(params$window)])
  }
  targets
}
experiment <- ledgr_experiment(s, trend, features = features, opening = ledgr_opening(10000),
  valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero())
setting <- function(window, sma, asset = "BBB", buffer = 0, tranches = c(5, 3, 2)) {
  list(strategy = list(window = window, rule = list(asset = asset, buffer = buffer),
                       tranches = tranches), feature = list(window = sma))
}
grid <- ledgr_grid_named(short2 = setting(1L, 2L), short4 = setting(1L, 4L),
                         medium2 = setting(2L, 2L, "AAA"), medium4 = setting(2L, 4L),
                         deep2 = setting(3L, 2L, buffer = -0.01), deep6 = setting(3L, 6L),
                         alternative = setting(2L, 4L, tranches = c(8, 1, 1)))
sw <- ledgr_sweep(experiment, grid, seed = 11L, stop_on_error = FALSE)
invisible(ledgr_sweep_save(sw, s, sweep_id = "sensitivity"))

analyse <- function(sw, draw = FALSE) {
  # A separate analyst table. Keep the intact sweep/review for selection.
  metrics <- tibble::as_tibble(sw) |>
    select(candidate_id, status, complete_performance, total_return, sharpe_ratio,
           error_class, stop_reason, params, feature_params) |>
    unnest_wider(params, names_sep = "_") |>
    unnest_wider(feature_params, names_sep = "_")
  stopifnot(identical(metrics$params_tranches[[1]], c(5, 3, 2)))

  annotation <- tibble::tibble(candidate_id = c("medium4", "alternative"),
                              note = c("default tranches", "larger first tranche"))
  annotated <- left_join(metrics, annotation, by = "candidate_id", relationship = "one-to-one")
  issues <- filter(annotated, status != "DONE") |>
    select(candidate_id, status, complete_performance, total_return, sharpe_ratio, error_class, stop_reason)
  stopifnot(identical(issues$status, c("INCOMPLETE", "FAILED")))
  full_review <- ledgr_sweep_review(sw, rank_by = desc(sharpe_ratio), n = 1L)
  stopifnot(setequal(issues$candidate_id, full_review$issues$candidate_id))

  # Design axes are analyst-supplied. Keep changed tranche vectors out of this slice.
  axes <- expand_grid(params_window = 1:3, feature_params_window = c(2L, 4L, 6L))
  one <- filter(annotated, vapply(params_tranches, identical, logical(1), c(5, 3, 2)))
  context <- unnest_wider(one, params_rule, names_sep = "_")
  # Hold every other strategy setting fixed for sensitivity. A companion table
  # below shows the actual attempted cells, including deliberately different settings.
  slice <- filter(context, params_rule_asset == "BBB", params_rule_buffer == 0)
  design <- left_join(axes, slice, by = c("params_window", "feature_params_window"),
                      relationship = "one-to-one")
  attempted <- left_join(axes, context, by = c("params_window", "feature_params_window"),
                         relationship = "one-to-one")
  attempted <- mutate(attempted, cell = coalesce(status, "untested"))
  if (draw) {
    score <- matrix(ifelse(design$status %in% "DONE", design$total_return, NA_real_),
                    nrow = 3, byrow = TRUE)
    png(file.path(work, "sensitivity.png"), width = 720, height = 480)
    image(1:3, c(2, 4, 6), score, xlab = "Strategy window (tranche count)",
          ylab = "Feature window (SMA lookback)", main = "Return at fixed strategy settings")
    text(design$params_window, design$feature_params_window,
         ifelse(is.na(design$status), "untested in slice", sprintf("%.2f%%", 100 * design$total_return)))
    invisible(dev.off())
  }
  focal <- filter(annotated, candidate_id == "medium4")
  neighbours <- filter(slice, abs(params_window - focal$params_window) +
    abs(match(feature_params_window, c(2, 4, 6)) - match(focal$feature_params_window, c(2, 4, 6))) == 1)
  stopifnot(identical(neighbours$candidate_id, "short4"))

  eligible <- filter(sw, status == "DONE", complete_performance, is.finite(sharpe_ratio))
  review <- ledgr_sweep_review(eligible, rank_by = dplyr::desc(sharpe_ratio), n = 1L)
  pick <- ledgr_candidate(review$ranked, 2L)
  stopifnot(nrow(review$ranked) > nrow(review$top),
            identical(pick$candidate_id, review$ranked$candidate_id[[2L]]),
            identical(pick$selection_view$candidate_id, review$ranked$candidate_id))
  cat("Full ordered population:", review$ranked$candidate_id, "\n")
  cat("Displayed preview:", review$top$candidate_id, "| choice at position 2:", pick$candidate_id, "\n")
  print(sw, n = 7L, width = Inf)
  print(full_review)

  list(settings = select(annotated, candidate_id, params_window, feature_params_window,
                         params_rule, params_tranches, status, total_return, note),
       issues = issues,
       sensitivity = select(design, params_window, feature_params_window, candidate_id, total_return),
       attempts = select(attempted, params_window, feature_params_window, candidate_id, cell),
       neighbours = select(neighbours, candidate_id, params_window, feature_params_window, total_return),
       ranking = pick$selection_view$candidate_id, choice = pick$candidate_id)
}

live <- analyse(sw, draw = TRUE)
ledgr_snapshot_close(s)
reopened_snapshot <- ledgr_snapshot_open(path, "sensitivity", verify = TRUE)
opened <- ledgr_sweep_open(reopened_snapshot, "sensitivity")
cat("Reopened:\n")
reopened <- analyse(opened)
stopifnot(identical(live, reopened), file.info(file.path(work, "sensitivity.png"))$size > 0)
ledgr_snapshot_close(reopened_snapshot)
print(live$settings, width = Inf)
print(as.data.frame(live$issues), row.names = FALSE)
print(live[c("sensitivity", "attempts", "neighbours", "choice")])
cat("Analysis tables, ordered selection population and chosen ID identical after reopening. Heatmap rendered.\n")
