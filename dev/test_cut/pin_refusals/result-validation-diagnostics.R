# Invalid diagnostic inputs use the same literal panels and mutations as their contract tests.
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
        tibble::tibble(sweep_id = "dsr-test-sweep", candidate_id = candidate_ids[[j]], ts_utc = ts_utc,
            equity = 100 * cumprod(c(1, 1 + as.numeric(returns[, j]))), period_return = period_return)
    })
    out <- tibble::tibble(candidate_id = candidate_ids, candidate_row = seq_along(candidate_ids), status = statuses)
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
    a <- c(-0.02, -0.01, 0, 0.01, 0.02, 0.03, 0.01, -0.02, 0, 0.02, 0.015, -0.005)
    b <- a + c(0.001, -0.001, 0.001, -0.001, 0.001, -0.001, 0.001, -0.001, 0.001, -0.001, 0.001, -0.001)
    c <- c(0.03, -0.02, 0.025, -0.015, 0.02, -0.01, 0.015, -0.005, 0.01, 0, 0.005, -0.005)
    d <- c + c(-0.001, 0.001, -0.001, 0.001, -0.001, 0.001, -0.001, 0.001, -0.001, 0.001, -0.001, 0.001)
    cbind(a = a, b = b, c = c, d = d)
}

ledgr_k_ratio_test_sweep <- function(returns) {
    returns <- as.matrix(returns)
    if (is.null(colnames(returns))) {
        colnames(returns) <- paste0("c", seq_len(ncol(returns)))
    }
    candidate_ids <- colnames(returns)
    ts_utc <- as.POSIXct("2020-01-01", tz = "UTC") + 86400 * seq_len(nrow(returns) + 1L)
    rows <- lapply(seq_along(candidate_ids), function(j) {
        tibble::tibble(sweep_id = "k-ratio-test-sweep", candidate_id = candidate_ids[[j]], ts_utc = ts_utc,
            equity = 100 * cumprod(c(1, 1 + as.numeric(returns[, j]))), period_return = c(NA_real_, as.numeric(returns[,
                j])))
    })
    out <- tibble::tibble(candidate_id = candidate_ids, candidate_row = seq_along(candidate_ids), status = rep("DONE",
        length(candidate_ids)))
    class(out) <- c("ledgr_sweep_results", class(out))
    attr(out, "sweep_id") <- "k-ratio-test-sweep"
    attr(out, "sweep_retention") <- ledgr_sweep_retention("completed")
    attr(out, "sweep_returns") <- tibble::as_tibble(do.call(rbind, rows))
    out
}

ledgr_k_ratio_reference_panel <- function() {
    cbind(smooth_growth = c(0.015, -0.002, 0.012, 0.004, 0.011, 0.003, 0.013, 0.005, 0.01, 0.004, 0.012,
        0.006), noisy_flat = c(0.08, -0.075, 0.06, -0.065, 0.05, -0.055, 0.04, -0.045, 0.03, -0.035,
        0.02, -0.025))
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
        tibble::tibble(sweep_id = "min-trl-test-sweep", candidate_id = candidate_ids[[j]], ts_utc = ts_utc,
            equity = 100 * cumprod(c(1, 1 + as.numeric(returns[, j]))), period_return = period_return)
    })
    out <- tibble::tibble(candidate_id = candidate_ids, candidate_row = seq_along(candidate_ids), status = statuses)
    class(out) <- c("ledgr_sweep_results", class(out))
    attr(out, "sweep_id") <- "min-trl-test-sweep"
    attr(out, "sweep_retention") <- ledgr_sweep_retention("completed")
    attr(out, "sweep_returns") <- tibble::as_tibble(do.call(rbind, rows))
    out
}

ledgr_min_trl_reference_panel <- function() {
    cbind(strong = c(0.012, 0.016, 0.01, 0.018, 0.013, 0.017, 0.011, 0.015), noisy = c(0.04, -0.03, 0.035,
        -0.025, 0.03, -0.02, 0.025, -0.015), weak = c(0.004, -0.002, 0.003, -0.001, 0.002, -0.003, 0.005,
        -0.004))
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
        tibble::tibble(sweep_id = "pbo-test-sweep", candidate_id = candidate_ids[[j]], ts_utc = ts_utc,
            equity = 100 * cumprod(c(1, 1 + as.numeric(returns[, j]))), period_return = period_return)
    })
    out <- tibble::tibble(candidate_id = candidate_ids, candidate_row = seq_along(candidate_ids), status = statuses)
    class(out) <- c("ledgr_sweep_results", class(out))
    attr(out, "sweep_id") <- "pbo-test-sweep"
    attr(out, "sweep_retention") <- ledgr_sweep_retention("completed")
    attr(out, "sweep_returns") <- tibble::as_tibble(do.call(rbind, rows))
    out
}

ledgr_pbo_reference_panel <- function() {
    matrix(c(0.02, 0.01, -0.01, 0, 0.03, 0.01, -0.02, 0, 0.01, 0.02, -0.01, 0, 0, 0.01, 0.02, 0.01, -0.01,
        0, 0.03, 0.02, -0.02, -0.01, 0, 0.01, -0.01, 0, 0.01, 0.02, 0, -0.01, 0.01, 0.03, 0.02, 0, -0.02,
        -0.01, 0.01, -0.02, 0, 0.01, 0.02, 0.03, 0, -0.01, 0, 0.01, 0.02, 0.03), nrow = 12, ncol = 4,
        dimnames = list(NULL, paste0("c", 1:4)))
}

cases <- list(
  `ltb-1630-01` = function() {
    panel <- ledgr_dsr_reference_panel()
    sweep <- ledgr_dsr_test_sweep(panel)
    ledgr_effective_trials(sweep, distance_threshold = NA_real_)
},
  `ltb-1630-02` = function() {
    panel <- ledgr_dsr_reference_panel()
    sweep <- ledgr_dsr_test_sweep(panel)
    ledgr_effective_trials(ledgr_dsr_test_sweep(panel[, "a", drop = FALSE]))
},
  `ltb-1630-03` = function() {
    panel <- ledgr_dsr_reference_panel()
    sweep <- ledgr_dsr_test_sweep(panel)
    ledgr_effective_trials(ledgr_dsr_test_sweep(matrix(0.01, nrow = 4, ncol = 2)))
},
  `ltb-1630-04` = function() {
    panel <- ledgr_dsr_reference_panel()
    sweep <- ledgr_dsr_test_sweep(panel)
    ledgr_dsr(sweep, effective_trials = 1L)
},
  `ltb-1630-05` = function() {
    panel <- ledgr_dsr_reference_panel()
    sweep <- ledgr_dsr_test_sweep(panel)
    ledgr_dsr(sweep, effective_trials = 5L)
},
  `ltb-1630-06` = function() {
    panel <- ledgr_dsr_reference_panel()
    sweep <- ledgr_dsr_test_sweep(panel)
    one_cluster <- cbind(a = panel[, "a"], b = panel[, "a"] + 1e-04, c = panel[, "a"] - 1e-04)
    ledgr_dsr(ledgr_dsr_test_sweep(one_cluster))
},
  `ltb-1630-07` = function() {
    panel <- ledgr_dsr_reference_panel()
    sweep <- ledgr_dsr_test_sweep(panel)
    one_cluster <- cbind(a = panel[, "a"], b = panel[, "a"] + 1e-04, c = panel[, "a"] - 1e-04)
    ledgr_dsr(sweep, confidence = 1)
},
  `ltb-1630-08` = function() {
    panel <- ledgr_dsr_reference_panel()
    sweep <- ledgr_dsr_test_sweep(panel)
    one_cluster <- cbind(a = panel[, "a"], b = panel[, "a"] + 1e-04, c = panel[, "a"] - 1e-04)
    ledgr_dsr(sweep, risk_free_return = -1)
},
  `ltb-1630-09` = function() {
    panel <- ledgr_dsr_reference_panel()
    sweep <- ledgr_dsr_test_sweep(panel)
    one_cluster <- cbind(a = panel[, "a"], b = panel[, "a"] + 1e-04, c = panel[, "a"] - 1e-04)
    ledgr_dsr(ledgr_dsr_test_sweep(matrix(c(0.01, 0.02, 0.03), ncol = 1)))
},
  `ltb-1630-10` = function() {
    panel <- ledgr_dsr_reference_panel()
    sweep <- ledgr_dsr_test_sweep(panel)
    one_cluster <- cbind(a = panel[, "a"], b = panel[, "a"] + 1e-04, c = panel[, "a"] - 1e-04)
    ledgr_dsr(ledgr_dsr_test_sweep(cbind(a = c(0.01, 0.02, 0.03), b = c(0.03, 0.02, 0.01))), effective_trials = 2L)
},
  `ltb-1630-11` = function() {
    panel <- ledgr_dsr_reference_panel()
    sweep <- ledgr_dsr_test_sweep(panel)
    one_cluster <- cbind(a = panel[, "a"], b = panel[, "a"] + 1e-04, c = panel[, "a"] - 1e-04)
    ledgr_dsr(ledgr_dsr_test_sweep(matrix(rep(0.01, 8), nrow = 4, ncol = 2)), effective_trials = 2L)
},
  `ltb-1630-12` = function() {
    panel <- ledgr_dsr_reference_panel()
    sweep <- ledgr_dsr_test_sweep(panel)
    one_cluster <- cbind(a = panel[, "a"], b = panel[, "a"] + 1e-04, c = panel[, "a"] - 1e-04)
    ragged <- sweep
    retained <- attr(ragged, "sweep_returns", exact = TRUE)
    retained <- retained[!(retained$candidate_id == "a" & retained$ts_utc == max(retained$ts_utc)), ,
        drop = FALSE]
    attr(ragged, "sweep_returns") <- retained
    ledgr_dsr(ragged)
},
  `ltb-1630-13` = function() {
    panel <- ledgr_dsr_reference_panel()
    sweep <- ledgr_dsr_test_sweep(panel)
    one_cluster <- cbind(a = panel[, "a"], b = panel[, "a"] + 1e-04, c = panel[, "a"] - 1e-04)
    ragged <- sweep
    retained <- attr(ragged, "sweep_returns", exact = TRUE)
    retained <- retained[!(retained$candidate_id == "a" & retained$ts_utc == max(retained$ts_utc)), ,
        drop = FALSE]
    attr(ragged, "sweep_returns") <- retained
    unretained <- sweep
    attr(unretained, "sweep_retention") <- ledgr_sweep_retention("none")
    attr(unretained, "sweep_returns") <- NULL
    ledgr_dsr(unretained)
},
  `ltb-1632-01` = function() {
    panel <- ledgr_return_panel(ledgr_k_ratio_reference_panel())
    ledgr_k_ratio(panel)
},
  `ltb-1632-02` = function() {
    panel <- ledgr_return_panel(ledgr_k_ratio_reference_panel())
    ledgr_k_ratio(panel, periods_per_year = 0)
},
  `ltb-1632-03` = function() {
    panel <- ledgr_return_panel(ledgr_k_ratio_reference_panel())
    ledgr_k_ratio(panel, periods_per_year = 252, risk_free_return = NA_real_)
},
  `ltb-1632-04` = function() {
    panel <- ledgr_return_panel(ledgr_k_ratio_reference_panel())
    ledgr_k_ratio(panel, periods_per_year = 252, risk_free_return = -1)
},
  `ltb-1632-05` = function() {
    panel <- ledgr_return_panel(ledgr_k_ratio_reference_panel())
    ledgr_k_ratio(ledgr_return_panel(data.frame(a = c(0.01, 0.02))), periods_per_year = 252)
},
  `ltb-1632-06` = function() {
    panel <- ledgr_return_panel(ledgr_k_ratio_reference_panel())
    ledgr_k_ratio(ledgr_return_panel(data.frame(a = rep(0.01, 6))), periods_per_year = 252)
},
  `ltb-1632-07` = function() {
    panel <- ledgr_return_panel(ledgr_k_ratio_reference_panel())
    ledgr_k_ratio(ledgr_return_panel(data.frame(a = c(0.01, -1, 0.02))), periods_per_year = 252)
},
  `ltb-1632-08` = function() {
    panel <- ledgr_return_panel(ledgr_k_ratio_reference_panel())
    ledgr_k_ratio(ledgr_k_ratio_reference_panel(), periods_per_year = 252)
},
  `ltb-1632-09` = function() {
    panel <- ledgr_return_panel(ledgr_k_ratio_reference_panel())
    sweep <- ledgr_k_ratio_test_sweep(ledgr_k_ratio_reference_panel())
    ragged <- sweep
    retained <- attr(ragged, "sweep_returns", exact = TRUE)
    retained <- retained[!(retained$candidate_id == "smooth_growth" & retained$ts_utc == max(retained$ts_utc)),
        , drop = FALSE]
    attr(ragged, "sweep_returns") <- retained
    ledgr_k_ratio(ragged, periods_per_year = 252)
},
  `ltb-1632-10` = function() {
    panel <- ledgr_return_panel(ledgr_k_ratio_reference_panel())
    sweep <- ledgr_k_ratio_test_sweep(ledgr_k_ratio_reference_panel())
    ragged <- sweep
    retained <- attr(ragged, "sweep_returns", exact = TRUE)
    retained <- retained[!(retained$candidate_id == "smooth_growth" & retained$ts_utc == max(retained$ts_utc)),
        , drop = FALSE]
    attr(ragged, "sweep_returns") <- retained
    unretained <- sweep
    attr(unretained, "sweep_retention") <- ledgr_sweep_retention("none")
    attr(unretained, "sweep_returns") <- NULL
    ledgr_k_ratio(unretained, periods_per_year = 252)
},
  `ltb-1635-01` = function() {
    panel <- ledgr_min_trl_reference_panel()
    sweep <- ledgr_min_trl_test_sweep(panel)
    ledgr_min_track_record(sweep, reference_sharpe = NA_real_)
},
  `ltb-1635-02` = function() {
    panel <- ledgr_min_trl_reference_panel()
    sweep <- ledgr_min_trl_test_sweep(panel)
    ledgr_min_track_record(sweep, confidence = 1)
},
  `ltb-1635-03` = function() {
    panel <- ledgr_min_trl_reference_panel()
    sweep <- ledgr_min_trl_test_sweep(panel)
    ledgr_min_track_record(sweep, risk_free_return = -1)
},
  `ltb-1635-04` = function() {
    panel <- ledgr_min_trl_reference_panel()
    sweep <- ledgr_min_trl_test_sweep(panel)
    ledgr_min_track_record(ledgr_min_trl_test_sweep(matrix(c(0.01, 0.02, 0.03), ncol = 1)))
},
  `ltb-1635-05` = function() {
    panel <- ledgr_min_trl_reference_panel()
    sweep <- ledgr_min_trl_test_sweep(panel)
    ledgr_min_track_record(ledgr_min_trl_test_sweep(matrix(rep(0.01, 6), ncol = 1)))
},
  `ltb-1635-06` = function() {
    panel <- ledgr_min_trl_reference_panel()
    sweep <- ledgr_min_trl_test_sweep(panel)
    ragged <- sweep
    retained <- attr(ragged, "sweep_returns", exact = TRUE)
    retained <- retained[!(retained$candidate_id == "strong" & retained$ts_utc == max(retained$ts_utc)),
        , drop = FALSE]
    attr(ragged, "sweep_returns") <- retained
    ledgr_min_track_record(ragged)
},
  `ltb-1635-07` = function() {
    panel <- ledgr_min_trl_reference_panel()
    sweep <- ledgr_min_trl_test_sweep(panel)
    ragged <- sweep
    retained <- attr(ragged, "sweep_returns", exact = TRUE)
    retained <- retained[!(retained$candidate_id == "strong" & retained$ts_utc == max(retained$ts_utc)),
        , drop = FALSE]
    attr(ragged, "sweep_returns") <- retained
    unretained <- sweep
    attr(unretained, "sweep_retention") <- ledgr_sweep_retention("none")
    attr(unretained, "sweep_returns") <- NULL
    ledgr_min_track_record(unretained)
},
  `ltb-1638-01` = function() {
    sweep <- ledgr_pbo_test_sweep(ledgr_pbo_reference_panel())
    ledgr_pbo(sweep, S = 3L)
},
  `ltb-1638-02` = function() {
    sweep <- ledgr_pbo_test_sweep(ledgr_pbo_reference_panel())
    ledgr_pbo(sweep, S = 5L)
},
  `ltb-1638-03` = function() {
    sweep <- ledgr_pbo_test_sweep(ledgr_pbo_reference_panel())
    ledgr_pbo(ledgr_pbo_test_sweep(ledgr_pbo_reference_panel()[, 1, drop = FALSE]), S = 4L)
},
  `ltb-1638-04` = function() {
    sweep <- ledgr_pbo_test_sweep(ledgr_pbo_reference_panel())
    ledgr_pbo(ledgr_pbo_test_sweep(matrix(0.01, nrow = 2, ncol = 2)), S = 2L)
},
  `ltb-1638-05` = function() {
    sweep <- ledgr_pbo_test_sweep(ledgr_pbo_reference_panel())
    ledgr_pbo(sweep, metric = function(x) rep(Inf, ncol(x)))
},
  `ltb-1638-06` = function() {
    sweep <- ledgr_pbo_test_sweep(ledgr_pbo_reference_panel())
    ledgr_pbo(sweep, threshold = NA_real_)
},
  `ltb-1638-07` = function() {
    sweep <- ledgr_pbo_test_sweep(ledgr_pbo_reference_panel())
    ragged <- sweep
    retained <- attr(ragged, "sweep_returns", exact = TRUE)
    retained <- retained[!(retained$candidate_id == "c2" & retained$ts_utc == max(retained$ts_utc)),
        , drop = FALSE]
    attr(ragged, "sweep_returns") <- retained
    ledgr_pbo(ragged, S = 4L)
},
  `ltb-1638-08` = function() {
    sweep <- ledgr_pbo_test_sweep(ledgr_pbo_reference_panel())
    ragged <- sweep
    retained <- attr(ragged, "sweep_returns", exact = TRUE)
    retained <- retained[!(retained$candidate_id == "c2" & retained$ts_utc == max(retained$ts_utc)),
        , drop = FALSE]
    attr(ragged, "sweep_returns") <- retained
    unretained <- sweep
    attr(unretained, "sweep_retention") <- ledgr_sweep_retention("none")
    attr(unretained, "sweep_returns") <- NULL
    ledgr_pbo(unretained)
}
)
