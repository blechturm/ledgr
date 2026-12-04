# contracts.md#contract-result-validation-diagnostics
# Independent moments, CSCV ranks and OLS arithmetic; no copied oracle helper.

test_that("complete-linkage clusters duplicates and separates anti-correlated candidates without RNG", {
  panel <- ledgr::ledgr_return_panel(cbind(a = c(-0.02, 0, 0.01, 0.03),
    b = c(-0.02, 0, 0.01, 0.03), c = c(0.02, 0, -0.01, -0.03)))
  withr::local_seed(173L)
  before <- .Random.seed
  result <- ledgr::ledgr_effective_trials(panel)
  expect_identical(.Random.seed, before)
  expect_identical(result$summary$raw_trials, 3L)
  expect_identical(result$summary$effective_trials, 2L)
  expect_identical(result$membership$candidate_id, c("a", "b", "c"))
  expect_identical(result$membership$cluster_index, c(1L, 1L, 2L))
  # Correlation normalization and subtraction can round at floating precision.
  expect_equal(result$distances$distance, c(0, 2, 2), tolerance = 1e-14)
  expect_identical(result$summary$panel_hash, panel$panel_hash)
  expect_identical(result$summary$sweep_id, NA_character_)
  expect_identical(result$metadata$native_version, "ledgr_effective_trial_cluster_v1")
  expect_false(any(c("seed", "method") %in% names(formals(ledgr::ledgr_effective_trials))))
  # Adjacent correlations are 1/sqrt(2), endpoints are uncorrelated.
  # Complete linkage keeps two clusters; single linkage chains all three.
  chain <- ledgr::ledgr_return_panel(cbind(a = c(-1, 0, 1, 0), b = c(-1, -1, 1, 1), c = c(0, -1, 0, 1)))
  expect_identical(ledgr::ledgr_effective_trials(chain)$summary$effective_trials, 2L)
})

test_that("minimum track record length uses per-period Sharpe and population higher moments", {
  x <- rep(c(0.01, 0.02, 0.03, 0.04), 2)
  panel <- ledgr::ledgr_return_panel(cbind(gain = x, loss = -x))
  result <- ledgr::ledgr_min_track_record(panel)
  rows <- tibble::as_tibble(result)
  # Mean .025, sum squared deviations .001, sample variance .001/7.
  # Population fourth moment / variance^2 = 1.64, symmetry gives skew 0.
  sharpe <- 0.025 / sqrt(0.001 / 7)
  required <- 1 + (1 + 0.16 * sharpe^2) * (stats::qnorm(0.95) / sharpe)^2
  # Floating division, population moments and normal quantiles allow 1e-12.
  expect_equal(rows$observed_sharpe, c(sharpe, -sharpe), tolerance = 1e-12)
  expect_equal(rows$skewness, c(0, 0), tolerance = 1e-12)
  expect_equal(rows$kurtosis, c(1.64, 1.64), tolerance = 1e-12)
  expect_equal(rows$min_track_record_length, c(required, Inf), tolerance = 1e-12)
  expect_identical(rows$extra_observations_needed, c(0, Inf))
  expect_identical(rows$track_record_significant, c(TRUE, FALSE))
  expect_identical(rows$status[[2L]], "observed_not_above_reference")
  expect_identical(rows$panel_hash, rep(panel$panel_hash, 2))
  expect_identical(result$metadata$native_version, "ledgr_min_track_record_v1")
})

test_that("DSR deflates observed Sharpe with candidate variance and an explicit or clustered trial count", {
  panel <- ledgr::ledgr_return_panel(cbind(a = rep(c(0.01, 0.02, 0.03, 0.04), 2),
    b = rep(c(0.01, -0.02, 0.02, -0.01), 2)))
  before <- panel
  result <- ledgr::ledgr_dsr(panel, effective_trials = 2)
  row <- result$summary[1L, ]
  sr <- 0.025 / sqrt(0.001 / 7)
  variance <- sr^2 / 2
  gamma <- 0.5772156649
  expected_max_z <- (1 - gamma) * stats::qnorm(0.5) + gamma * stats::qnorm(1 - 1 / (2 * exp(1)))
  max_sharpe <- sqrt(variance) * expected_max_z
  z <- (sr - max_sharpe) * sqrt(7) / sqrt(1 + 0.16 * sr^2)
  # Floating moments and normal quantiles allow 1e-12.
  expect_equal(row$observed_sharpe, sr, tolerance = 1e-12)
  expect_equal(row$variance_sharpe, variance, tolerance = 1e-12)
  expect_equal(row$expected_max_sharpe, max_sharpe, tolerance = 1e-12)
  expect_equal(row$dsr_z, z, tolerance = 1e-12)
  expect_equal(row$dsr_probability, stats::pnorm(z), tolerance = 1e-12)
  expect_equal(row$p_value, 1 - stats::pnorm(z), tolerance = 1e-12)
  expect_equal(row$deflated_sharpe, sr * stats::pnorm(z), tolerance = 1e-12)
  expect_identical(row$raw_trials, 2L)
  expect_identical(row$effective_trials, 2L)
  expect_identical(result$metadata$native_version, "ledgr_dsr_v1")
  expect_identical(panel, before)
  automatic <- ledgr::ledgr_dsr(panel)
  expect_identical(automatic$summary$effective_trials, c(2L, 2L))
  expect_identical(automatic$summary$dsr_probability, result$summary$dsr_probability)
  # A scaled twin of `a` clusters with it: three candidates, two trials.
  twins <- ledgr::ledgr_return_panel(cbind(panel$matrix, a2 = panel$matrix[, "a"] * 1.5))
  expect_identical(ledgr::ledgr_dsr(twins)$summary$effective_trials, rep(2L, 3))
  expect_identical(ledgr::ledgr_dsr(twins)$summary$raw_trials, rep(3L, 3))
})

test_that("Kestner 2013 K-Ratio uses the cumulative log trend and explicit periodicity", {
  panel <- ledgr::ledgr_return_panel(cbind(a = exp(c(0.01, 0.03, 0.02, 0.04)) - 1))
  result <- ledgr::ledgr_k_ratio(panel, periods_per_year = 4)
  row <- result$summary
  # Log wealth .01,.04,.06,.10 at x=0,1,2,3: slope .029,
  # residuals .001,.002,-.007,.004, SSE .00007, Sxx 5, df 2.
  # exp/log round trips and OLS floating arithmetic allow 1e-12.
  expect_equal(row$slope, 0.029, tolerance = 1e-12)
  expect_equal(row$slope_std_error, sqrt(0.000007), tolerance = 1e-12)
  expect_equal(row$raw_k_ratio, 0.029 / sqrt(0.000007), tolerance = 1e-12)
  # Kestner 2013 adjustment: raw * sqrt(periods_per_year) / n = raw * 2 / 4.
  expect_equal(row$k_ratio, 0.029 / sqrt(0.000007) / 2, tolerance = 1e-12)
  expect_equal(row$cumulative_log_return, 0.1, tolerance = 1e-12)
  expect_identical(row$panel_hash, panel$panel_hash)
  expect_identical(result$metadata$native_version, "ledgr_k_ratio_kestner_2013_v1")
  expect_null(result$metadata$input_identity)
  expect_error(ledgr::ledgr_k_ratio(panel), "periods_per_year", class = "ledgr_validation_k_ratio_invalid_periods_per_year")
})

test_that("CSCV ranks an always-best candidate above the median in every held-out partition", {
  panel <- ledgr::ledgr_return_panel(cbind(best = rep(0.03, 8), middle = rep(0.01, 8), worst = rep(-0.02, 8)))
  result <- ledgr::ledgr_pbo(panel, S = 4L)
  expect_identical(result$summary$n_cases, 6L)
  expect_identical(result$summary$pbo, 0)
  expect_identical(result$summary$probability_not_overfit, 1)
  expect_identical(result$cases$winner_column, rep(1L, 6))
  expect_identical(result$cases$oos_rank, rep(3, 6))
  expect_identical(result$cases$omega_bar, rep(1, 6))
  expect_identical(result$summary$panel_hash, panel$panel_hash)
  expect_identical(result$metadata$native_version, "ledgr_pbo_cscv_v1")
  # Four specialists each win one two-row partition (+.05) and lose the
  # other three (-.01). Every in-sample winner loses out of sample.
  overfit <- matrix(-0.01, 8, 4, dimnames = list(NULL, c("a", "b", "c", "d")))
  overfit[1:2, 1] <- overfit[3:4, 2] <- overfit[5:6, 3] <- overfit[7:8, 4] <- 0.05
  specialist <- ledgr::ledgr_pbo(ledgr::ledgr_return_panel(overfit), S = 4L)
  expect_identical(specialist$summary$pbo, 1)
})

test_that("optional pbo provides independent CSCV evidence", {
  skip_if_not_installed("pbo")
  returns <- cbind(a = c(0.01, 0.03, -0.02, 0, 0.04, 0.02, -0.01, 0.01),
    b = c(0.03, 0.01, 0.02, 0, -0.01, 0.04, 0.01, -0.02))
  result <- ledgr::ledgr_pbo(ledgr::ledgr_return_panel(returns), S = 4L)
  # With two candidates the external degradation regression fits perfectly;
  # its warning does not affect the CSCV overfit probability asserted here.
  reference <- suppressWarnings(pbo::pbo(as.data.frame(returns), s = 4L, f = function(x) colMeans(as.data.frame(x)),
    threshold = 0, allow_parallel = FALSE))
  # External pbo arithmetic can round differently from the native calculation.
  expect_equal(result$summary$pbo, reference$phi, tolerance = 1e-12)
})

test_that("optional MinTrackRecord agrees at zero per-period risk-free return and 95 percent confidence", {
  skip_if_not_installed("PerformanceAnalytics")
  skip_if_not_installed("xts")
  # MinTrackRecord resolves StdDev on the search path in this optional package.
  # Installed optional dependencies may carry a newer-R build warning.
  suppressWarnings(suppressPackageStartupMessages(withr::local_package("PerformanceAnalytics")))
  returns <- rep(c(0.01, 0.02, 0.03, 0.04), 2)
  result <- ledgr::ledgr_min_track_record(ledgr::ledgr_return_panel(cbind(a = returns)))
  external <- xts::xts(returns, order.by = as.Date("2020-01-01") + 0:7)
  reference <- PerformanceAnalytics::MinTrackRecord(external, Rf = 0, refSR = 0, p = 0.95, ignore_kurtosis = FALSE)
  # External PerformanceAnalytics moments and normal quantiles can round differently.
  expect_equal(result$summary$min_track_record_length, as.numeric(reference$min_TRL), tolerance = 1e-12)
})

test_that("invalid arguments and degenerate diagnostic evidence fail closed", {
  panel <- ledgr::ledgr_return_panel(cbind(a = c(0.01, 0.02, -0.03, 0.04), b = c(-0.02, 0.03, 0.04, -0.01)))
  expect_error(ledgr::ledgr_effective_trials(panel, distance_threshold = NA_real_), class = "ledgr_validation_cluster_invalid_threshold")
  expect_error(ledgr::ledgr_dsr(panel, effective_trials = 1), class = "ledgr_validation_dsr_invalid_effective_trials")
  expect_error(ledgr::ledgr_dsr(panel, effective_trials = 3), class = "ledgr_validation_dsr_invalid_effective_trials")
  expect_error(ledgr::ledgr_dsr(panel, confidence = 1), class = "ledgr_validation_dsr_invalid_confidence")
  expect_error(ledgr::ledgr_dsr(panel, risk_free_return = -1), class = "ledgr_validation_dsr_invalid_risk_free")
  expect_error(ledgr::ledgr_min_track_record(panel, reference_sharpe = NA_real_), class = "ledgr_validation_min_trl_invalid_reference")
  expect_error(ledgr::ledgr_min_track_record(panel, confidence = 1), class = "ledgr_validation_min_trl_invalid_confidence")
  expect_error(ledgr::ledgr_k_ratio(panel, periods_per_year = 0), class = "ledgr_validation_k_ratio_invalid_periods_per_year")
  expect_error(ledgr::ledgr_pbo(panel, S = 3L), class = "ledgr_validation_pbo_invalid_s")
  expect_error(ledgr::ledgr_pbo(panel, S = 6L), class = "ledgr_validation_pbo_too_few_observations")
  flat <- ledgr::ledgr_return_panel(cbind(a = rep(0.01, 4), b = rep(0.02, 4)))
  expect_error(ledgr::ledgr_effective_trials(flat), class = "ledgr_validation_cluster_invalid_returns")
  expect_error(ledgr::ledgr_dsr(flat, effective_trials = 2), class = "ledgr_validation_dsr_invalid_returns")
  expect_error(ledgr::ledgr_min_track_record(flat), class = "ledgr_validation_min_trl_invalid_returns")
  expect_error(ledgr::ledgr_k_ratio(flat, periods_per_year = 252), class = "ledgr_validation_k_ratio_invalid_returns")
})
