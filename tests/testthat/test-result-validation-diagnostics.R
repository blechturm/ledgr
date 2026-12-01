# Validation diagnostics and return-panel admission
# contracts.md#contract-result-return-panels
# contracts.md#contract-result-validation-diagnostics
#
# Reference: independent formulas, the recorded PBO case table and optional package comparisons. Negative:
# malformed panels and invalid parameters have the pin-recorded class chains and literal messages
# (fixtures/result-validation-diagnostics/PROVENANCE.md).
#
# Not tested here: standard run metrics (test-result-standard-metrics.R); sweep retention
# (test-result-fills-and-sweep-restoration.R, LTB-1844).

ledgr_dsr_test_sweep <- function(returns, statuses = NULL) {
  returns <- as.matrix(returns)
  if (is.null(colnames(returns))) {
    colnames(returns) <- paste0("c", seq_len(ncol(returns)))
  }
  candidate_ids <- colnames(returns)
  if (is.null(statuses)) {
    statuses <- rep("DONE", length(candidate_ids))
  }
  ts_utc <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * seq_len(nrow(returns) + 1L)
  rows <- lapply(seq_along(candidate_ids), function(j) {
    period_return <- c(NA_real_, as.numeric(returns[, j]))
    tibble::tibble(
      sweep_id = "dsr-test-sweep",
      candidate_id = candidate_ids[[j]],
      ts_utc = ts_utc,
      equity = 100 * cumprod(c(1, 1 + as.numeric(returns[, j]))),
      period_return = period_return
    )
  })
  out <- tibble::tibble(
    candidate_id = candidate_ids,
    candidate_row = seq_along(candidate_ids),
    status = statuses
  )
  class(out) <- c("ledgr_sweep_results", class(out))
  attr(out, "sweep_id") <- "dsr-test-sweep"
  attr(out, "metric_context_hash") <- paste(rep("a", 64), collapse = "")
  attr(out, "cost_model_hash") <- paste(rep("b", 64), collapse = "")
  attr(out, "risk_chain_hash") <- paste(rep("c", 64), collapse = "")
  attr(out, "sweep_retention") <- ledgr_sweep_retention("completed")
  attr(out, "sweep_returns") <- tibble::as_tibble(do.call(rbind, rows))
  out
}

ledgr_dsr_reference_panel <- function() {
  a <- c(-0.020, -0.010, 0.000, 0.010, 0.020, 0.030, 0.010, -0.020, 0.000, 0.020, 0.015, -0.005)
  b <- a + c(0.001, -0.001, 0.001, -0.001, 0.001, -0.001, 0.001, -0.001, 0.001, -0.001, 0.001, -0.001)
  c <- c(0.030, -0.020, 0.025, -0.015, 0.020, -0.010, 0.015, -0.005, 0.010, 0.000, 0.005, -0.005)
  d <- c + c(-0.001, 0.001, -0.001, 0.001, -0.001, 0.001, -0.001, 0.001, -0.001, 0.001, -0.001, 0.001)
  cbind(a = a, b = b, c = c, d = d)
}

ledgr_dsr_manual_row <- function(returns,
                                 candidate_id,
                                 effective_trials,
                                 variance_sharpe,
                                 confidence = 0.95,
                                 risk_free_return = 0) {
  excess <- as.numeric(returns) - risk_free_return
  observed_sharpe <- mean(excess) / stats::sd(excess)
  centered <- excess - mean(excess)
  moment_2 <- mean(centered^2)
  skewness <- mean(centered^3) / moment_2^(3 / 2)
  kurtosis <- mean(centered^4) / moment_2^2
  emc <- 0.5772156649
  expected_max_z <- (1 - emc) * stats::qnorm(1 - 1 / effective_trials) +
    emc * stats::qnorm(1 - 1 / (effective_trials * exp(1)))
  expected_max_sharpe <- sqrt(variance_sharpe) * expected_max_z
  denominator_term <- 1 - skewness * observed_sharpe +
    ((kurtosis - 1) / 4) * observed_sharpe^2
  dsr_z <- (observed_sharpe - expected_max_sharpe) *
    sqrt(length(excess) - 1) / sqrt(denominator_term)
  dsr_probability <- stats::pnorm(dsr_z)
  c(
    observed_sharpe = observed_sharpe,
    skewness = skewness,
    kurtosis = kurtosis,
    expected_max_z = expected_max_z,
    expected_max_sharpe = expected_max_sharpe,
    dsr_z = dsr_z,
    dsr_probability = dsr_probability,
    p_value = 1 - dsr_probability,
    deflated_sharpe = observed_sharpe * dsr_probability,
    significant = as.numeric(dsr_probability >= confidence)
  )
}

ledgr_k_ratio_test_sweep <- function(returns) {
  returns <- as.matrix(returns)
  if (is.null(colnames(returns))) {
    colnames(returns) <- paste0("c", seq_len(ncol(returns)))
  }
  candidate_ids <- colnames(returns)
  ts_utc <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * seq_len(nrow(returns) + 1L)
  rows <- lapply(seq_along(candidate_ids), function(j) {
    tibble::tibble(
      sweep_id = "k-ratio-test-sweep",
      candidate_id = candidate_ids[[j]],
      ts_utc = ts_utc,
      equity = 100 * cumprod(c(1, 1 + as.numeric(returns[, j]))),
      period_return = c(NA_real_, as.numeric(returns[, j]))
    )
  })
  out <- tibble::tibble(
    candidate_id = candidate_ids,
    candidate_row = seq_along(candidate_ids),
    status = rep("DONE", length(candidate_ids))
  )
  class(out) <- c("ledgr_sweep_results", class(out))
  attr(out, "sweep_id") <- "k-ratio-test-sweep"
  attr(out, "sweep_retention") <- ledgr_sweep_retention("completed")
  attr(out, "sweep_returns") <- tibble::as_tibble(do.call(rbind, rows))
  out
}

ledgr_k_ratio_reference_panel <- function() {
  cbind(
    smooth_growth = c(
      0.015, -0.002, 0.012, 0.004, 0.011, 0.003,
      0.013, 0.005, 0.010, 0.004, 0.012, 0.006
    ),
    noisy_flat = c(
      0.080, -0.075, 0.060, -0.065, 0.050, -0.055,
      0.040, -0.045, 0.030, -0.035, 0.020, -0.025
    )
  )
}

ledgr_k_ratio_manual <- function(returns, periods_per_year, risk_free_return = 0) {
  excess <- as.numeric(returns) - risk_free_return
  cumulative_log_wealth <- cumsum(log1p(excess))
  fit <- stats::lm(cumulative_log_wealth ~ seq.int(0, length(excess) - 1L))
  coefficients <- summary(fit)$coefficients
  slope <- unname(coefficients[2L, "Estimate"])
  slope_std_error <- unname(coefficients[2L, "Std. Error"])
  raw_k_ratio <- slope / slope_std_error
  c(
    cumulative_log_return = cumulative_log_wealth[[length(cumulative_log_wealth)]],
    slope = slope,
    slope_std_error = slope_std_error,
    raw_k_ratio = raw_k_ratio,
    k_ratio = raw_k_ratio * sqrt(periods_per_year) / length(excess)
  )
}

ledgr_min_trl_test_sweep <- function(returns, statuses = NULL) {
  returns <- as.matrix(returns)
  if (is.null(colnames(returns))) {
    colnames(returns) <- paste0("c", seq_len(ncol(returns)))
  }
  candidate_ids <- colnames(returns)
  if (is.null(statuses)) {
    statuses <- rep("DONE", length(candidate_ids))
  }
  ts_utc <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * seq_len(nrow(returns) + 1L)
  rows <- lapply(seq_along(candidate_ids), function(j) {
    period_return <- c(NA_real_, as.numeric(returns[, j]))
    tibble::tibble(
      sweep_id = "min-trl-test-sweep",
      candidate_id = candidate_ids[[j]],
      ts_utc = ts_utc,
      equity = 100 * cumprod(c(1, 1 + as.numeric(returns[, j]))),
      period_return = period_return
    )
  })
  out <- tibble::tibble(
    candidate_id = candidate_ids,
    candidate_row = seq_along(candidate_ids),
    status = statuses
  )
  class(out) <- c("ledgr_sweep_results", class(out))
  attr(out, "sweep_id") <- "min-trl-test-sweep"
  attr(out, "sweep_retention") <- ledgr_sweep_retention("completed")
  attr(out, "sweep_returns") <- tibble::as_tibble(do.call(rbind, rows))
  out
}

ledgr_min_trl_reference_panel <- function() {
  cbind(
    strong = c(0.012, 0.016, 0.010, 0.018, 0.013, 0.017, 0.011, 0.015),
    noisy = c(0.040, -0.030, 0.035, -0.025, 0.030, -0.020, 0.025, -0.015),
    weak = c(0.004, -0.002, 0.003, -0.001, 0.002, -0.003, 0.005, -0.004)
  )
}

ledgr_min_trl_manual <- function(x,
                                 reference_sharpe = 0,
                                 confidence = 0.95,
                                 risk_free_return = 0) {
  excess <- as.numeric(x) - risk_free_return
  observed_sharpe <- mean(excess) / stats::sd(excess)
  centered <- excess - mean(excess)
  moment_2 <- mean(centered^2)
  skewness <- mean(centered^3) / moment_2^(3 / 2)
  kurtosis <- mean(centered^4) / moment_2^2
  min_trl <- if (observed_sharpe > reference_sharpe) {
    1 + (1 - skewness * observed_sharpe + ((kurtosis - 1) / 4) * observed_sharpe^2) *
      (stats::qnorm(confidence) / (observed_sharpe - reference_sharpe))^2
  } else {
    Inf
  }
  c(
    observed_sharpe = observed_sharpe,
    skewness = skewness,
    kurtosis = kurtosis,
    min_track_record_length = min_trl
  )
}

ledgr_pbo_test_sweep <- function(returns, statuses = NULL) {
  returns <- as.matrix(returns)
  if (is.null(colnames(returns))) {
    colnames(returns) <- paste0("c", seq_len(ncol(returns)))
  }
  candidate_ids <- colnames(returns)
  if (is.null(statuses)) {
    statuses <- rep("DONE", length(candidate_ids))
  }
  ts_utc <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * seq_len(nrow(returns) + 1L)
  rows <- lapply(seq_along(candidate_ids), function(j) {
    period_return <- c(NA_real_, as.numeric(returns[, j]))
    tibble::tibble(
      sweep_id = "pbo-test-sweep",
      candidate_id = candidate_ids[[j]],
      ts_utc = ts_utc,
      equity = 100 * cumprod(c(1, 1 + as.numeric(returns[, j]))),
      period_return = period_return
    )
  })
  out <- tibble::tibble(
    candidate_id = candidate_ids,
    candidate_row = seq_along(candidate_ids),
    status = statuses
  )
  class(out) <- c("ledgr_sweep_results", class(out))
  attr(out, "sweep_id") <- "pbo-test-sweep"
  attr(out, "sweep_retention") <- ledgr_sweep_retention("completed")
  attr(out, "sweep_returns") <- tibble::as_tibble(do.call(rbind, rows))
  out
}

ledgr_pbo_reference_panel <- function() {
  matrix(
    c(
      0.02, 0.01, -0.01, 0.00, 0.03, 0.01, -0.02, 0.00, 0.01, 0.02, -0.01, 0.00,
      0.00, 0.01, 0.02, 0.01, -0.01, 0.00, 0.03, 0.02, -0.02, -0.01, 0.00, 0.01,
      -0.01, 0.00, 0.01, 0.02, 0.00, -0.01, 0.01, 0.03, 0.02, 0.00, -0.02, -0.01,
      0.01, -0.02, 0.00, 0.01, 0.02, 0.03, 0.00, -0.01, 0.00, 0.01, 0.02, 0.03
    ),
    nrow = 12,
    ncol = 4,
    dimnames = list(NULL, paste0("c", 1:4))
  )
}

testthat::test_that("effective-trial clustering is deterministic and reports membership", {
  ledgr_test_claim("LCL-1628", block = "LTB-1628",
    rule = "contract-result-validation-diagnostics", kind = "reference")
  panel <- ledgr_dsr_reference_panel()
  sweep <- ledgr_dsr_test_sweep(panel)

  cluster_a <- ledgr_effective_trials(sweep)
  cluster_b <- ledgr_effective_trials(sweep)
  summary <- tibble::as_tibble(cluster_a)
  membership <- tibble::as_tibble(cluster_a, what = "membership")
  distances <- tibble::as_tibble(cluster_a, what = "distances")

  testthat::expect_s3_class(cluster_a, "ledgr_effective_trials")
  testthat::expect_identical(cluster_a$summary, cluster_b$summary)
  testthat::expect_identical(cluster_a$membership, cluster_b$membership)
  testthat::expect_identical(
    names(summary),
    c(
      "diagnostic", "schema_version", "source", "panel_hash", "sweep_id",
      "effective_trials", "raw_trials", "method", "distance",
      "distance_threshold", "n_observations", "value", "first_row_dropped",
      "complete_panel", "candidate_ids", "completed_candidate_ids",
      "excluded_candidate_ids", "metric_context_hash", "cost_model_hash",
      "risk_chain_hash"
    )
  )
  testthat::expect_identical(summary$source[[1]], "retained_sweep_returns")
  testthat::expect_match(summary$panel_hash[[1]], "^[0-9a-f]{64}$")
  testthat::expect_identical(summary$effective_trials[[1]], 2L)
  testthat::expect_identical(membership$cluster_index, c(1L, 1L, 2L, 2L))
  testthat::expect_identical(membership$candidate_id, colnames(panel))
  testthat::expect_equal(
    distances$distance[distances$candidate_id_a == "a" & distances$candidate_id_b == "b"],
    1 - stats::cor(panel[, "a"], panel[, "b"]),
    tolerance = 1e-12
  )
  testthat::expect_false("seed" %in% names(formals(ledgr_effective_trials)))
  testthat::expect_false("method" %in% names(formals(ledgr_effective_trials)))
  testthat::expect_identical(cluster_a$metadata$native_version, "ledgr_effective_trial_cluster_v1")

  printed <- utils::capture.output(print(cluster_a, n = 2))
  testthat::expect_true(any(grepl("effective-trial clustering", printed, fixed = TRUE)))
})

testthat::test_that("Deflated Sharpe arithmetic and diagnostic panel resolution preserve their independent evidence", {
  ledgr_test_claim("LCL-1629", block = "LTB-1629",
    rule = "contract-result-validation-diagnostics", kind = "reference")
  panel <- ledgr_dsr_reference_panel()
  sweep <- ledgr_dsr_test_sweep(panel)

  dsr <- ledgr_dsr(sweep)
  summary <- tibble::as_tibble(dsr)
  sharpes <- apply(panel, 2, function(x) mean(x) / stats::sd(x))
  variance_sharpe <- stats::var(sharpes)
  expected_a <- ledgr_dsr_manual_row(
    panel[, "a"],
    candidate_id = "a",
    effective_trials = 2L,
    variance_sharpe = variance_sharpe
  )
  row_a <- summary[summary$candidate_id == "a", , drop = FALSE]

  testthat::expect_s3_class(dsr, "ledgr_dsr")
  testthat::expect_identical(
    names(summary),
    c(
      "diagnostic", "schema_version", "source", "panel_hash", "sweep_id",
      "candidate_id", "observations", "observed_sharpe", "skewness",
      "kurtosis", "variance_sharpe", "expected_max_z",
      "expected_max_sharpe", "effective_trials", "raw_trials",
      "confidence", "risk_free_return", "dsr_z", "dsr_probability",
      "p_value", "deflated_sharpe", "significant", "status",
      "effective_trials_source", "value", "first_row_dropped",
      "complete_panel", "metric_context_hash", "cost_model_hash",
      "risk_chain_hash"
    )
  )
  testthat::expect_identical(summary$source, rep("retained_sweep_returns", 4L))
  testthat::expect_true(all(grepl("^[0-9a-f]{64}$", summary$panel_hash)))
  testthat::expect_identical(summary$effective_trials, rep(2L, 4L))
  testthat::expect_identical(summary$raw_trials, rep(4L, 4L))
  testthat::expect_identical(summary$effective_trials_source, rep("clustered", 4L))
  testthat::expect_true(all(summary$first_row_dropped))
  testthat::expect_true(all(summary$complete_panel))
  testthat::expect_identical(dsr$metadata$native_version, "ledgr_dsr_v1")
  testthat::expect_identical(dsr$metadata$cluster$membership$cluster_index, c(1L, 1L, 2L, 2L))

  for (field in names(expected_a)[names(expected_a) != "significant"]) {
    testthat::expect_equal(row_a[[field]], expected_a[[field]], tolerance = 1e-12)
  }
  testthat::expect_identical(row_a$significant[[1]], as.logical(expected_a[["significant"]]))

  printed <- utils::capture.output(print(dsr, n = 1))
  testthat::expect_true(any(grepl("deflated Sharpe ratio", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("effective trials", printed, fixed = TRUE)))

  dsr_two <- summary
  dsr_four <- tibble::as_tibble(ledgr_dsr(sweep, effective_trials = 4L))

  testthat::expect_true(all(dsr_four$dsr_probability < dsr_two$dsr_probability))
  testthat::expect_true(all(dsr_four$p_value > dsr_two$p_value))

  expected_four <- ledgr_dsr_manual_row(panel[, "a"], candidate_id = "a", effective_trials = 4L,
    variance_sharpe = variance_sharpe)
  row_four <- dsr_four[dsr_four$candidate_id == "a", , drop = FALSE]
  for (field in names(expected_four)[names(expected_four) != "significant"]) {
    testthat::expect_equal(row_four[[field]], expected_four[[field]], tolerance = 1e-12, info = field)
  }
  testthat::expect_identical(row_four$significant[[1L]], as.logical(expected_four[["significant"]]))

  local({
    returns <- panel
    sweep_panel <- ledgr_sweep_returns_panel(sweep)
    panel <- ledgr_return_panel(returns, ts = sweep_panel$ts_utc)

    testthat::expect_identical(panel$panel_hash, sweep_panel$panel_hash)

    sweep_clusters <- ledgr_effective_trials(sweep)
    panel_clusters <- ledgr_effective_trials(panel)
    sweep_cluster_summary <- tibble::as_tibble(sweep_clusters)
    panel_cluster_summary <- tibble::as_tibble(panel_clusters)
    testthat::expect_identical(panel_cluster_summary$source[[1]], "user_return_panel")
    testthat::expect_true(is.na(panel_cluster_summary$sweep_id[[1]]))
    testthat::expect_identical(sweep_cluster_summary$panel_hash[[1]], panel_cluster_summary$panel_hash[[1]])
    comparable_cluster <- setdiff(
      names(sweep_cluster_summary),
      c("source", "sweep_id", "first_row_dropped", "metric_context_hash", "cost_model_hash", "risk_chain_hash")
    )
    testthat::expect_equal(panel_cluster_summary[, comparable_cluster], sweep_cluster_summary[, comparable_cluster], tolerance = 1e-12)
    testthat::expect_equal(
      tibble::as_tibble(panel_clusters, what = "membership"),
      tibble::as_tibble(sweep_clusters, what = "membership"),
      tolerance = 1e-12
    )

    sweep_dsr <- dsr
    panel_dsr <- ledgr_dsr(panel)
    sweep_dsr_summary <- summary
    panel_dsr_summary <- tibble::as_tibble(panel_dsr)
    testthat::expect_identical(panel_dsr_summary$source, rep("user_return_panel", ncol(returns)))
    testthat::expect_true(all(is.na(panel_dsr_summary$sweep_id)))
    testthat::expect_identical(unique(sweep_dsr_summary$panel_hash), unique(panel_dsr_summary$panel_hash))
    comparable_dsr <- setdiff(
      names(sweep_dsr_summary),
      c("source", "sweep_id", "first_row_dropped", "metric_context_hash", "cost_model_hash", "risk_chain_hash")
    )
    testthat::expect_equal(panel_dsr_summary[, comparable_dsr], sweep_dsr_summary[, comparable_dsr], tolerance = 1e-12)
    testthat::expect_null(panel_dsr$metadata$input_identity)
  })

  local({
    returns <- ledgr_k_ratio_reference_panel()
    sweep <- ledgr_k_ratio_test_sweep(returns)
    sweep_panel <- ledgr_sweep_returns_panel(sweep)
    direct_panel <- ledgr_return_panel(returns, ts = sweep_panel$ts_utc)

    testthat::expect_identical(sweep_panel$panel_hash, direct_panel$panel_hash)

    from_sweep <- ledgr_k_ratio(sweep, periods_per_year = 252)
    from_panel <- ledgr_k_ratio(direct_panel, periods_per_year = 252)
    sweep_summary <- tibble::as_tibble(from_sweep)
    panel_summary <- tibble::as_tibble(from_panel)
    comparable <- setdiff(names(sweep_summary), c("source", "sweep_id", "first_row_dropped"))

    testthat::expect_equal(panel_summary[, comparable], sweep_summary[, comparable], tolerance = 1e-12)
    testthat::expect_identical(unique(sweep_summary$panel_hash), unique(panel_summary$panel_hash))
    testthat::expect_identical(unique(sweep_summary$source), "retained_sweep_returns")
    testthat::expect_identical(unique(panel_summary$source), "user_return_panel")
    testthat::expect_true(all(is.na(panel_summary$sweep_id)))
    testthat::expect_null(from_panel$metadata$input_identity)
    testthat::expect_identical(from_sweep$metadata$input_identity$sweep_id, "k-ratio-test-sweep")
  })

  local({
    returns <- ledgr_min_trl_reference_panel()
    sweep <- ledgr_min_trl_test_sweep(returns)
    sweep_panel <- ledgr_sweep_returns_panel(sweep)
    panel <- ledgr_return_panel(returns, ts = sweep_panel$ts_utc)

    testthat::expect_identical(panel$panel_hash, sweep_panel$panel_hash)

    from_sweep <- ledgr_min_track_record(sweep, reference_sharpe = 0, confidence = 0.95)
    from_panel <- ledgr_min_track_record(panel, reference_sharpe = 0, confidence = 0.95)
    sweep_summary <- tibble::as_tibble(from_sweep)
    panel_summary <- tibble::as_tibble(from_panel)

    testthat::expect_identical(panel_summary$source, rep("user_return_panel", ncol(returns)))
    testthat::expect_true(all(is.na(panel_summary$sweep_id)))
    testthat::expect_identical(unique(sweep_summary$panel_hash), unique(panel_summary$panel_hash))
    comparable <- setdiff(names(sweep_summary), c("source", "sweep_id", "first_row_dropped"))
    testthat::expect_equal(panel_summary[, comparable], sweep_summary[, comparable], tolerance = 1e-12)
    testthat::expect_null(from_panel$metadata$input_identity)
  })

  local({
    returns <- ledgr_pbo_reference_panel()
    sweep <- ledgr_pbo_test_sweep(returns)
    sweep_panel <- ledgr_sweep_returns_panel(sweep)
    direct_panel <- ledgr_return_panel(returns, ts = sweep_panel$ts_utc)

    testthat::expect_s3_class(direct_panel, "ledgr_return_panel")
    testthat::expect_identical(direct_panel$source, "user_return_panel")
    testthat::expect_identical(sweep_panel$panel_hash, direct_panel$panel_hash)

    from_sweep <- ledgr_pbo(sweep, S = 4L)
    from_panel <- ledgr_pbo(direct_panel, S = 4L)
    sweep_summary <- tibble::as_tibble(from_sweep)
    panel_summary <- tibble::as_tibble(from_panel)

    testthat::expect_identical(panel_summary$source[[1]], "user_return_panel")
    testthat::expect_true(is.na(panel_summary$sweep_id[[1]]))
    testthat::expect_identical(sweep_summary$panel_hash[[1]], panel_summary$panel_hash[[1]])
    comparable <- setdiff(names(sweep_summary), c("source", "sweep_id", "first_row_dropped", "completed_candidate_ids", "excluded_candidate_ids"))
    testthat::expect_equal(panel_summary[, comparable], sweep_summary[, comparable], tolerance = 1e-12)
    testthat::expect_equal(tibble::as_tibble(from_panel, what = "cases"), tibble::as_tibble(from_sweep, what = "cases"), tolerance = 1e-12)
    testthat::expect_equal(
      tibble::as_tibble(from_panel, what = "degradation"),
      tibble::as_tibble(from_sweep, what = "degradation"),
      tolerance = 1e-12
    )
  })
})

testthat::test_that("DSR and clustering fail closed on invalid evidence and arguments", {
  ledgr_test_claim("LCL-1630", block = "LTB-1630",
    rule = "contract-result-validation-diagnostics", kind = "negative")
  panel <- ledgr_dsr_reference_panel()
  sweep <- ledgr_dsr_test_sweep(panel)

  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1630-01",
      ledgr_effective_trials(sweep, distance_threshold = NA_real_))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1630-02",
      ledgr_effective_trials(ledgr_dsr_test_sweep(panel[, "a", drop = FALSE])))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1630-03",
      ledgr_effective_trials(ledgr_dsr_test_sweep(matrix(0.01, nrow = 4, ncol = 2))))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1630-04",
      ledgr_dsr(sweep, effective_trials = 1L))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1630-05",
      ledgr_dsr(sweep, effective_trials = 5L))
  one_cluster <- cbind(
    a = panel[, "a"],
    b = panel[, "a"] + 0.0001,
    c = panel[, "a"] - 0.0001
  )
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1630-06",
      ledgr_dsr(ledgr_dsr_test_sweep(one_cluster)))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1630-07",
      ledgr_dsr(sweep, confidence = 1))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1630-08",
      ledgr_dsr(sweep, risk_free_return = -1))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1630-09",
      ledgr_dsr(ledgr_dsr_test_sweep(matrix(c(0.01, 0.02, 0.03), ncol = 1))))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1630-10",
      ledgr_dsr(ledgr_dsr_test_sweep(cbind(a = c(0.01, 0.02, 0.03), b = c(0.03, 0.02, 0.01))), effective_trials = 2L))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1630-11",
      ledgr_dsr(ledgr_dsr_test_sweep(matrix(rep(0.01, 8), nrow = 4, ncol = 2)), effective_trials = 2L))

  ragged <- sweep
  retained <- attr(ragged, "sweep_returns", exact = TRUE)
  retained <- retained[!(retained$candidate_id == "a" & retained$ts_utc == max(retained$ts_utc)), , drop = FALSE]
  attr(ragged, "sweep_returns") <- retained
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1630-12",
      ledgr_dsr(ragged))

  unretained <- sweep
  attr(unretained, "sweep_retention") <- ledgr_sweep_retention("none")
  attr(unretained, "sweep_returns") <- NULL
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1630-13",
      ledgr_dsr(unretained))
})

testthat::test_that("K-Ratio matches the pinned Kestner 2013 formula", {
  ledgr_test_claim("LCL-1631", block = "LTB-1631",
    rule = "contract-result-validation-diagnostics", kind = "reference")
  returns <- ledgr_k_ratio_reference_panel()
  panel <- ledgr_return_panel(returns)
  result <- ledgr_k_ratio(panel, periods_per_year = 252)
  summary <- tibble::as_tibble(result)

  testthat::expect_s3_class(result, "ledgr_k_ratio")
  testthat::expect_identical(
    names(summary),
    c(
      "diagnostic", "schema_version", "source", "panel_hash", "sweep_id",
      "candidate_id", "observations", "periods_per_year", "risk_free_return",
      "cumulative_log_return", "slope", "slope_std_error", "raw_k_ratio",
      "k_ratio", "value", "first_row_dropped", "complete_panel"
    )
  )
  testthat::expect_identical(summary$diagnostic, rep("k_ratio", 2L))
  testthat::expect_identical(summary$schema_version, rep(1L, 2L))
  testthat::expect_identical(summary$source, rep("user_return_panel", 2L))
  testthat::expect_identical(summary$panel_hash, rep(panel$panel_hash, 2L))
  testthat::expect_true(all(is.na(summary$sweep_id)))
  testthat::expect_identical(summary$candidate_id, colnames(returns))
  testthat::expect_identical(summary$observations, rep(nrow(returns), 2L))
  testthat::expect_identical(result$metadata$native_version, "ledgr_k_ratio_kestner_2013_v1")
  testthat::expect_identical(result$metadata$variant, "kestner_2013_compounded")
  testthat::expect_null(result$metadata$input_identity)

  expected <- ledgr_k_ratio_manual(returns[, "smooth_growth"], periods_per_year = 252)
  observed <- summary[summary$candidate_id == "smooth_growth", , drop = FALSE]
  for (field in names(expected)) {
    testthat::expect_equal(observed[[field]], expected[[field]], tolerance = 1e-12)
  }

  printed <- utils::capture.output(print(result, n = 1))
  testthat::expect_true(any(grepl("K-Ratio", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("Kestner 2013", printed, fixed = TRUE)))

  smooth <- summary$k_ratio[summary$candidate_id == "smooth_growth"]
  noisy <- summary$k_ratio[summary$candidate_id == "noisy_flat"]
  testthat::expect_gt(smooth, 1)
  testthat::expect_lt(noisy, 0.5)
  testthat::expect_gt(smooth, noisy)
})

testthat::test_that("K-Ratio fails closed on invalid arguments and degenerate evidence", {
  ledgr_test_claim("LCL-1632", block = "LTB-1632",
    rule = "contract-result-validation-diagnostics", kind = "negative")
  panel <- ledgr_return_panel(ledgr_k_ratio_reference_panel())

  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1632-01",
      ledgr_k_ratio(panel))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1632-02",
      ledgr_k_ratio(panel, periods_per_year = 0))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1632-03",
      ledgr_k_ratio(panel, periods_per_year = 252, risk_free_return = NA_real_))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1632-04",
      ledgr_k_ratio(panel, periods_per_year = 252, risk_free_return = -1))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1632-05",
      ledgr_k_ratio(ledgr_return_panel(data.frame(a = c(0.01, 0.02))), periods_per_year = 252))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1632-06",
      ledgr_k_ratio(ledgr_return_panel(data.frame(a = rep(0.01, 6))), periods_per_year = 252))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1632-07",
      ledgr_k_ratio(ledgr_return_panel(data.frame(a = c(0.01, -1, 0.02))), periods_per_year = 252))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1632-08",
      ledgr_k_ratio(ledgr_k_ratio_reference_panel(), periods_per_year = 252))

  sweep <- ledgr_k_ratio_test_sweep(ledgr_k_ratio_reference_panel())

  ragged <- sweep
  retained <- attr(ragged, "sweep_returns", exact = TRUE)
  retained <- retained[!(retained$candidate_id == "smooth_growth" & retained$ts_utc == max(retained$ts_utc)), , drop = FALSE]
  attr(ragged, "sweep_returns") <- retained
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1632-09",
      ledgr_k_ratio(ragged, periods_per_year = 252))

  unretained <- sweep
  attr(unretained, "sweep_retention") <- ledgr_sweep_retention("none")
  attr(unretained, "sweep_returns") <- NULL
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1632-10",
      ledgr_k_ratio(unretained, periods_per_year = 252))
})

testthat::test_that("minimum track record length matches the reference formula", {
  ledgr_test_claim("LCL-1633", block = "LTB-1633",
    rule = "contract-result-validation-diagnostics", kind = "reference")
  panel <- ledgr_min_trl_reference_panel()
  sweep <- ledgr_min_trl_test_sweep(panel)

  min_trl <- ledgr_min_track_record(sweep, reference_sharpe = 0, confidence = 0.95)
  summary <- tibble::as_tibble(min_trl)

  testthat::expect_s3_class(min_trl, "ledgr_min_track_record")
  testthat::expect_identical(
    names(summary),
    c(
      "diagnostic", "schema_version", "source", "panel_hash", "sweep_id",
      "candidate_id", "observations", "observed_sharpe", "reference_sharpe",
      "confidence", "risk_free_return", "skewness", "kurtosis",
      "min_track_record_length", "track_record_significant",
      "extra_observations_needed", "status", "value", "first_row_dropped",
      "complete_panel"
    )
  )
  testthat::expect_identical(summary$diagnostic, rep("minimum_track_record_length", 3L))
  testthat::expect_identical(summary$schema_version, rep(1L, 3L))
  testthat::expect_identical(summary$source, rep("retained_sweep_returns", 3L))
  testthat::expect_true(all(grepl("^[0-9a-f]{64}$", summary$panel_hash)))
  testthat::expect_identical(summary$candidate_id, colnames(panel))
  testthat::expect_identical(summary$observations, rep(nrow(panel), 3L))
  testthat::expect_true(all(summary$first_row_dropped))
  testthat::expect_true(all(summary$complete_panel))
  testthat::expect_identical(min_trl$metadata$native_version, "ledgr_min_track_record_v1")

  expected_strong <- ledgr_min_trl_manual(panel[, "strong"])
  strong <- summary[summary$candidate_id == "strong", , drop = FALSE]
  testthat::expect_equal(strong$observed_sharpe, expected_strong[["observed_sharpe"]], tolerance = 1e-12)
  testthat::expect_equal(strong$skewness, expected_strong[["skewness"]], tolerance = 1e-12)
  testthat::expect_equal(strong$kurtosis, expected_strong[["kurtosis"]], tolerance = 1e-12)
  testthat::expect_equal(
    strong$min_track_record_length,
    expected_strong[["min_track_record_length"]],
    tolerance = 1e-12
  )
  testthat::expect_identical(
    strong$extra_observations_needed,
    ceiling(max(expected_strong[["min_track_record_length"]] - nrow(panel), 0))
  )

  printed <- utils::capture.output(print(min_trl, n = 1))
  testthat::expect_true(any(grepl("minimum track record length", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("reference Sharpe", printed, fixed = TRUE)))

  min_trl <- ledgr_min_track_record(sweep, reference_sharpe = 0.20)
  summary <- tibble::as_tibble(min_trl)

  strong <- summary[summary$candidate_id == "strong", , drop = FALSE]
  weak <- summary[summary$candidate_id == "weak", , drop = FALSE]
  testthat::expect_true(strong$observed_sharpe[[1]] > weak$observed_sharpe[[1]])
  testthat::expect_true(strong$min_track_record_length[[1]] < weak$min_track_record_length[[1]])
  testthat::expect_identical(weak$status[[1]], "observed_not_above_reference")
  testthat::expect_false(weak$track_record_significant[[1]])
  testthat::expect_true(is.infinite(weak$extra_observations_needed[[1]]))
})

# Optional PerformanceAnalytics supplies the minimum-track-record reference in review.
# ledgr-test-profile: review
testthat::test_that("minimum track record length cross-checks against PerformanceAnalytics", {
  ledgr_test_claim("LCL-1634", block = "LTB-1634",
    rule = "contract-result-validation-diagnostics", kind = "reference")
  testthat::skip_if_not_installed("PerformanceAnalytics")
  testthat::skip_if_not_installed("xts")
  suppressWarnings(suppressPackageStartupMessages(library(PerformanceAnalytics)))

  panel <- ledgr_min_trl_reference_panel()
  sweep <- ledgr_min_trl_test_sweep(panel[, "strong", drop = FALSE])
  min_trl <- ledgr_min_track_record(sweep, reference_sharpe = 0, confidence = 0.95)
  summary <- tibble::as_tibble(min_trl)
  xts_returns <- xts::xts(
    panel[, "strong", drop = FALSE],
    order.by = as.Date("2020-01-01") + seq_len(nrow(panel))
  )
  reference <- PerformanceAnalytics::MinTrackRecord(
    xts_returns,
    Rf = 0,
    refSR = 0,
    p = 0.95,
    ignore_kurtosis = FALSE
  )

  testthat::expect_equal(
    summary$min_track_record_length[[1]],
    as.numeric(reference$min_TRL),
    tolerance = 1e-12
  )
  testthat::expect_identical(
    summary$track_record_significant[[1]],
    reference$IS_SR_SIGNIFICANT[[1]]
  )
  testthat::expect_equal(
    summary$extra_observations_needed[[1]],
    as.numeric(reference$num_of_extra_obs_needed),
    tolerance = 1e-12
  )
})

testthat::test_that("minimum track record length fails closed on invalid evidence and arguments", {
  ledgr_test_claim("LCL-1635", block = "LTB-1635",
    rule = "contract-result-validation-diagnostics", kind = "negative")
  panel <- ledgr_min_trl_reference_panel()
  sweep <- ledgr_min_trl_test_sweep(panel)

  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1635-01",
      ledgr_min_track_record(sweep, reference_sharpe = NA_real_))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1635-02",
      ledgr_min_track_record(sweep, confidence = 1))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1635-03",
      ledgr_min_track_record(sweep, risk_free_return = -1))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1635-04",
      ledgr_min_track_record(ledgr_min_trl_test_sweep(matrix(c(0.01, 0.02, 0.03), ncol = 1))))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1635-05",
      ledgr_min_track_record(ledgr_min_trl_test_sweep(matrix(rep(0.01, 6), ncol = 1))))

  ragged <- sweep
  retained <- attr(ragged, "sweep_returns", exact = TRUE)
  retained <- retained[!(retained$candidate_id == "strong" & retained$ts_utc == max(retained$ts_utc)), , drop = FALSE]
  attr(ragged, "sweep_returns") <- retained
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1635-06",
      ledgr_min_track_record(ragged))

  unretained <- sweep
  attr(unretained, "sweep_retention") <- ledgr_sweep_retention("none")
  attr(unretained, "sweep_returns") <- NULL
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1635-07",
      ledgr_min_track_record(unretained))
})

testthat::test_that("native PBO matches the recorded reference fixture", {
  ledgr_test_claim("LCL-1636", block = "LTB-1636",
    rule = "contract-result-validation-diagnostics", kind = "reference")
  sweep <- ledgr_pbo_test_sweep(ledgr_pbo_reference_panel())

  pbo <- ledgr_pbo(sweep, S = 4L)
  summary <- tibble::as_tibble(pbo)
  cases <- tibble::as_tibble(pbo, what = "cases")
  degradation <- tibble::as_tibble(pbo, what = "degradation")

  testthat::expect_s3_class(pbo, "ledgr_pbo")
  testthat::expect_identical(
    names(summary),
    c(
      "diagnostic", "schema_version", "source", "panel_hash", "sweep_id",
      "pbo", "probability_not_overfit", "threshold", "S", "n_cases",
      "n_observations", "n_candidates", "metric_name", "value",
      "first_row_dropped", "complete_panel", "candidate_ids",
      "completed_candidate_ids", "excluded_candidate_ids"
    )
  )
  testthat::expect_identical(summary$source[[1]], "retained_sweep_returns")
  testthat::expect_match(summary$panel_hash[[1]], "^[0-9a-f]{64}$")
  testthat::expect_equal(summary$pbo[[1]], 2 / 3, tolerance = 1e-12)
  testthat::expect_equal(summary$probability_not_overfit[[1]], 1 / 3, tolerance = 1e-12)
  testthat::expect_identical(summary$S[[1]], 4L)
  testthat::expect_identical(summary$n_cases[[1]], 6L)
  testthat::expect_identical(summary$n_observations[[1]], 12L)
  testthat::expect_identical(summary$n_candidates[[1]], 4L)
  testthat::expect_identical(summary$metric_name[[1]], "mean_return")
  testthat::expect_identical(summary$candidate_ids[[1]], paste0("c", 1:4))
  testthat::expect_true(summary$first_row_dropped[[1]])
  testthat::expect_true(summary$complete_panel[[1]])

  testthat::expect_identical(cases$winner_column, c(1L, 2L, 4L, 3L, 4L, 4L))
  testthat::expect_identical(cases$oos_best_column, c(4L, 4L, 3L, 4L, 2L, 1L))
  testthat::expect_equal(cases$oos_rank, c(1, 2, 3, 1, 1, 3), tolerance = 1e-12)
  testthat::expect_equal(cases$omega_bar, c(0.25, 0.50, 0.75, 0.25, 0.25, 0.75), tolerance = 1e-12)
  testthat::expect_equal(
    cases$lambda,
    c(-1.09861228866811, 0, 1.09861228866811, -1.09861228866811, -1.09861228866811, 1.09861228866811),
    tolerance = 1e-12
  )
  testthat::expect_identical(nrow(degradation), nrow(cases))
  testthat::expect_identical(pbo$metadata$native_version, "ledgr_pbo_cscv_v1")
  testthat::expect_identical(pbo$metadata$panel$panel_hash, summary$panel_hash[[1]])

  printed <- utils::capture.output(print(pbo, n = 1))
  testthat::expect_true(any(grepl("ledgr PBO/CSCV", printed, fixed = TRUE)))
  testthat::expect_true(any(grepl("as_tibble(x, what = \"cases\")", printed, fixed = TRUE)))

  overfit <- matrix(-0.01, nrow = 12, ncol = 4, dimnames = list(NULL, paste0("c", 1:4)))
  subset_id <- rep(1:4, each = 3)
  for (j in 1:4) {
    overfit[subset_id == j, j] <- 0.05
  }
  robust <- cbind(
    robust = rep(0.02, 12),
    weaker = rep(0.01, 12),
    flat = rep(0, 12),
    drag = rep(-0.005, 12)
  )

  overfit_pbo <- ledgr_pbo(ledgr_pbo_test_sweep(overfit), S = 4L)
  robust_pbo <- ledgr_pbo(ledgr_pbo_test_sweep(robust), S = 4L)

  testthat::expect_gte(tibble::as_tibble(overfit_pbo)$pbo[[1]], 0.99)
  testthat::expect_lte(tibble::as_tibble(robust_pbo)$pbo[[1]], 0.01)
  testthat::expect_gt(
    tibble::as_tibble(overfit_pbo)$pbo[[1]],
    tibble::as_tibble(robust_pbo)$pbo[[1]]
  )

  panel <- ledgr_rng_test_panel()
  fun <- function(m) colMeans(m)
  pbo <- ledgr_pbo(panel, S = 4L, metric = fun)
  testthat::expect_identical(tibble::as_tibble(pbo)$metric_name, "fun")
  testthat::expect_identical(tibble::as_tibble(ledgr_pbo(panel, S = 4L))$metric_name, "mean_return")
})

# Optional pbo supplies an independent CSCV comparison in review.
# ledgr-test-profile: review
testthat::test_that("native PBO can cross-check against pbo when it is installed", {
  ledgr_test_claim("LCL-1637", block = "LTB-1637",
    rule = "contract-result-validation-diagnostics", kind = "reference")
  testthat::skip_if_not_installed("pbo")

  panel <- ledgr_pbo_reference_panel()
  sweep <- ledgr_pbo_test_sweep(panel)
  pbo <- ledgr_pbo(sweep, S = 4L)
  reference <- pbo::pbo(
    as.data.frame(panel, check.names = FALSE),
    s = 4L,
    f = function(x) colMeans(as.data.frame(x), na.rm = FALSE),
    threshold = 0,
    allow_parallel = FALSE
  )

  testthat::expect_equal(tibble::as_tibble(pbo)$pbo[[1]], reference$phi, tolerance = 1e-12)
})

testthat::test_that("native PBO fails closed on invalid evidence and arguments", {
  ledgr_test_claim("LCL-1638", block = "LTB-1638",
    rule = "contract-result-return-panels", kind = "negative")
  sweep <- ledgr_pbo_test_sweep(ledgr_pbo_reference_panel())

  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1638-01",
      ledgr_pbo(sweep, S = 3L))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1638-02",
      ledgr_pbo(sweep, S = 5L))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1638-03",
      ledgr_pbo(ledgr_pbo_test_sweep(ledgr_pbo_reference_panel()[, 1, drop = FALSE]), S = 4L))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1638-04",
      ledgr_pbo(ledgr_pbo_test_sweep(matrix(0.01, nrow = 2, ncol = 2)), S = 2L))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1638-05",
      ledgr_pbo(sweep, metric = function(x) rep(Inf, ncol(x))))
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1638-06",
      ledgr_pbo(sweep, threshold = NA_real_))

  ragged <- sweep
  retained <- attr(ragged, "sweep_returns", exact = TRUE)
  retained <- retained[!(retained$candidate_id == "c2" & retained$ts_utc == max(retained$ts_utc)), , drop = FALSE]
  attr(ragged, "sweep_returns") <- retained
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1638-07",
      ledgr_pbo(ragged, S = 4L))

  unretained <- sweep
  attr(unretained, "sweep_retention") <- ledgr_sweep_retention("none")
  attr(unretained, "sweep_returns") <- NULL
  ledgr_test_expect_refusal("result-validation-diagnostics", "ltb-1638-08",
      ledgr_pbo(unretained))
})
