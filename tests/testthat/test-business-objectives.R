# contracts.md#contract-result-business-objectives
# Hand thresholds, lattice neighbours and retained evidence. No selector oracle.

test_that("owned ordered all-pass plans round-trip and reject forged authority", {
  dd <- ledgr::ledgr_objective_max_drawdown(0.2)
  count <- ledgr::ledgr_objective_min_trades(2)
  objective <- ledgr::ledgr_business_objective(dd, count)
  expect_identical(objective$composition, "all_pass")
  expect_identical(vapply(objective$criteria, `[[`, character(1), "criterion_id"), c("max_drawdown", "min_trades"))
  rebuilt <- ledgr:::ledgr_business_objective_from_plan(objective$plan)
  expect_identical(rebuilt$business_objective_hash, objective$business_objective_hash)
  expect_false(identical(ledgr::ledgr_business_objective(count, dd)$business_objective_hash, objective$business_objective_hash))
  expect_false(identical(ledgr::ledgr_business_objective(ledgr::ledgr_objective_max_drawdown(0.21), count)$business_objective_hash,
    objective$business_objective_hash))
  expect_error(ledgr::ledgr_business_objective(), class = "ledgr_invalid_business_objective")
  expect_error(ledgr::ledgr_business_objective(function(x) TRUE), class = "ledgr_invalid_objective_criterion")
  expect_error(ledgr::ledgr_business_objective(list(criterion_id = "max_drawdown")), class = "ledgr_invalid_objective_criterion")
  expect_error(ledgr::ledgr_business_objective(dd, dd), class = "ledgr_duplicate_objective_criterion")
  expect_error(ledgr:::ledgr_objective_criterion_new("unknown", "custom", list()), class = "ledgr_unknown_objective_criterion")
  expect_error(ledgr:::ledgr_objective_criterion_new("max_drawdown", "summary.max_drawdown",
    list(max_drawdown = new.env())), class = "ledgr_invalid_objective_criterion")
  dd$evaluate <- function(...) stop("untrusted evaluator was executed")
  rebuilt <- ledgr::ledgr_business_objective(dd)
  expect_false(ledgr:::ledgr_objective_step_evaluate(rebuilt$criteria[[1L]], -0.3)$passed)
})

test_that("summary thresholds use signed drawdown and trajectory uses log units per observation", {
  dd <- ledgr::ledgr_objective_max_drawdown(0.2)
  pass <- ledgr:::ledgr_objective_step_evaluate(dd, -0.2)
  expect_identical(pass$value, 0.2)
  expect_true(pass$passed)
  expect_false(ledgr:::ledgr_objective_step_evaluate(dd, -0.21)$passed)
  trades <- ledgr::ledgr_objective_min_trades(2)
  expect_true(ledgr:::ledgr_objective_step_evaluate(trades, 2)$passed)
  expect_false(ledgr:::ledgr_objective_step_evaluate(trades, 1)$passed)
  trend <- ledgr::ledgr_objective_positive_trajectory(0.01)
  rising <- ledgr:::ledgr_objective_step_evaluate(trend, exp(c(0, 0.02, 0.04, 0.06)))
  # exp/log round trips and the fitted floating slope allow 1e-12.
  expect_equal(rising$value, 0.02, tolerance = 1e-12)
  expect_true(rising$passed)
  expect_false(ledgr:::ledgr_objective_step_evaluate(trend, exp(c(0, -0.02, -0.04)))$passed)
  expect_error(ledgr:::ledgr_objective_step_evaluate(dd, NULL), class = "ledgr_objective_missing_evidence")
  expect_error(ledgr:::ledgr_objective_step_evaluate(dd, NA_real_), class = "ledgr_objective_non_finite_evidence")
  expect_error(ledgr:::ledgr_objective_step_evaluate(trend, c(100, 0, 101)), class = "ledgr_objective_non_finite_evidence")
})

test_that("trade criteria use duration bins absolute P&L and ordered streaks with breakeven resets", {
  start <- as.POSIXct("2020-01-01", tz = "UTC")
  trades <- data.frame(candidate_id = "a", trade_seq = c(4L, 1L, 3L, 2L),
    close_ts_utc = start + c(7, 1, 5, 3) * 86400, realized_pnl = c(-4, 1, 2, 1),
    win_loss = c("LOSS", "WIN", "BREAKEVEN", "WIN"))
  evidence <- list(trades = trades, scoring_range = list(start = start, end = start + 8 * 86400))
  bins <- ledgr:::ledgr_objective_step_evaluate(ledgr::ledgr_objective_even_trades(0.3), evidence)
  expect_identical(bins$value, 0.25)
  expect_true(bins$passed)
  profit <- ledgr:::ledgr_objective_step_evaluate(ledgr::ledgr_objective_even_profit(0.4), evidence)
  expect_identical(profit$value, 0.5)
  expect_false(profit$passed)
  streak <- ledgr:::ledgr_objective_step_evaluate(ledgr::ledgr_objective_stable_runs(2), evidence)
  expect_identical(streak$value, 2)
  expect_true(streak$passed)
  evidence$trades$win_loss[] <- "BREAKEVEN"
  expect_identical(ledgr:::ledgr_objective_step_evaluate(ledgr::ledgr_objective_stable_runs(1), evidence)$value, 0)
  evidence$trades$realized_pnl[] <- 0
  expect_error(ledgr:::ledgr_objective_step_evaluate(ledgr::ledgr_objective_even_profit(), evidence),
    class = "ledgr_objective_non_finite_evidence")
  evidence$trades$win_loss[[1L]] <- "UNKNOWN"
  expect_error(ledgr:::ledgr_objective_step_evaluate(ledgr::ledgr_objective_stable_runs(), evidence),
    class = "ledgr_objective_invalid_evidence")
})

test_that("strict lattice evidence exposes boundary availability and distinguishes a plateau from a spike", {
  grid <- data.frame(candidate_id = paste0("p", 1:9), x = rep(1:3, 3), y = rep(1:3, each = 3))
  # All twelve adjacent edge differences are 1, so their median is 1.
  plateau <- ledgr:::ledgr_stable_region_detect(grid, c(8, 9, 8, 9, 10, 9, 8, 9, 8), c("x", "y"), min_neighbors = 4)
  expect_identical(plateau$summary$good_neighbors[[5L]], 4L)
  expect_identical(plateau$summary$available_neighbors[[1L]], 2L)
  expect_identical(plateau$summary$tau[[5L]], 1)
  expect_true(plateau$summary$eligible[[5L]])
  expect_false(plateau$summary$eligible[[1L]])
  spike <- ledgr:::ledgr_stable_region_detect(grid, c(0, 0, 0, 0, 10, 0, 0, 0, 0), c("x", "y"), min_neighbors = 1)
  expect_identical(spike$summary$tau[[5L]], 0)
  expect_identical(spike$summary$good_neighbors[[5L]], 0L)
  expect_false(spike$summary$eligible[[5L]])
  expect_error(ledgr:::ledgr_stable_region_detect(grid[-1L, ], 1:8, c("x", "y")),
    class = "ledgr_stable_region_incomplete_grid")
  repeated <- rbind(grid, transform(grid[1L, ], candidate_id = "duplicate"))
  expect_error(ledgr:::ledgr_stable_region_detect(repeated, 1:10, c("x", "y")),
    class = "ledgr_stable_region_duplicate_tuple")
  unordered <- grid
  unordered$x <- factor(unordered$x)
  expect_error(ledgr:::ledgr_stable_region_detect(unordered, 1:9, c("x", "y")), class = "ledgr_stable_region_unordered_axis")
  unordered$x <- as.character(unordered$x)
  expect_error(ledgr:::ledgr_stable_region_detect(unordered, 1:9, c("x", "y")), class = "ledgr_stable_region_unsupported_axis")
  grid$x <- 1
  expect_error(ledgr:::ledgr_stable_region_detect(grid, 1:9, c("x", "y")), class = "ledgr_stable_region_collapsed_axis")
})

test_that("ordered logical and date lattice axes retain adjacency rather than numeric distance", {
  for (axis in list(c(FALSE, TRUE), as.Date(c("2020-01-01", "2020-02-01")),
                    as.POSIXct(c("2020-01-01", "2020-02-01"), tz = "UTC"), ordered(c("low", "high")))) {
    grid <- data.frame(candidate_id = paste0("p", 1:4), x = rep(axis, each = 2), y = rep(c(10, 100), 2))
    result <- ledgr:::ledgr_stable_region_detect(grid, c(1, 1, 1, 1), c("x", "y"), min_neighbors = 2)
    expect_identical(result$summary$available_neighbors, rep(2L, 4))
    expect_identical(result$summary$eligible, rep(TRUE, 4))
  }
})

test_that("diagnostic thresholds snapshot admissible values preserve infinity and refuse tampering", {
  panel <- ledgr::ledgr_return_panel(cbind(gain = rep(c(0.01, 0.02, 0.03, 0.04), 2),
    loss = rep(c(-0.02, -0.01, -0.04, -0.03), 2)))
  diagnostic <- ledgr::ledgr_min_track_record(panel)
  step <- ledgr::ledgr_objective_diagnostic_threshold(diagnostic, "min_track_record_length", 20)
  value <- ledgr:::ledgr_objective_step_evaluate(step, candidate_id = "loss")
  expect_identical(value$value, Inf)
  expect_false(value$passed)
  expect_identical(step$params$comparison, "at_most")
  expect_identical(step$evidence_snapshot$source_metadata$panel_hash, panel$panel_hash)
  hash <- step$params$source_hash
  diagnostic$summary$min_track_record_length[] <- 0
  expect_identical(ledgr:::ledgr_objective_step_evaluate(step, candidate_id = "loss")$value, Inf)
  expect_identical(step$params$source_hash, hash)
  changed <- ledgr::ledgr_objective_diagnostic_threshold(ledgr::ledgr_min_track_record(panel), "min_track_record_length", 21)
  expect_false(identical(step$criterion_hash, changed$criterion_hash))
  for (missing in c(NA_real_, NaN)) {
    diagnostic$summary$min_track_record_length[[2L]] <- missing
    invalid <- ledgr::ledgr_objective_diagnostic_threshold(diagnostic, "min_track_record_length", 20)
    expect_error(ledgr:::ledgr_objective_step_evaluate(invalid, candidate_id = "loss"),
      class = "ledgr_objective_non_finite_evidence")
  }
  expect_error(ledgr::ledgr_objective_diagnostic_threshold(diagnostic, "unknown", 20), class = "ledgr_invalid_diagnostic_threshold")
  expect_error(ledgr::ledgr_objective_diagnostic_threshold(ledgr::ledgr_pbo(panel, S = 4), "pbo", 0.5),
    class = "ledgr_invalid_diagnostic_threshold")
  status <- ledgr::ledgr_objective_diagnostic_threshold(ledgr::ledgr_min_track_record(panel),
    "status", "observed_not_above_reference")
  expect_true(ledgr:::ledgr_objective_step_evaluate(status, candidate_id = "loss")$passed)
  expect_false(ledgr:::ledgr_objective_step_evaluate(status, candidate_id = "gain")$passed)
  dsr <- ledgr::ledgr_dsr(panel, effective_trials = 2)
  probability <- ledgr::ledgr_objective_diagnostic_threshold(dsr, "dsr_probability", 0)
  expect_identical(probability$params$comparison, "at_least")
  expect_true(ledgr:::ledgr_objective_step_evaluate(probability, candidate_id = "gain")$passed)
  expect_error(ledgr::ledgr_objective_diagnostic_threshold(dsr, "p_value", 0.05), class = "ledgr_invalid_diagnostic_threshold")
  changed_panel <- ledgr::ledgr_return_panel(panel$matrix + 0.0001)
  other <- ledgr::ledgr_objective_diagnostic_threshold(ledgr::ledgr_dsr(changed_panel, effective_trials = 2),
    "dsr_probability", 0)
  expect_false(identical(probability$params$source_hash, other$params$source_hash))
  expect_false(identical(probability$criterion_hash, other$criterion_hash))
  step$evidence_snapshot$records[[1L]]$value$value <- 0
  expect_error(ledgr:::ledgr_objective_step_evaluate(step, candidate_id = "gain"), class = "ledgr_diagnostic_source_hash_mismatch")
})

# LDG-3441. The first row used to supply provenance for unrelated candidate evidence.
test_that("a diagnostic threshold cannot mix panel sources across candidates", {
  panel <- ledgr::ledgr_return_panel(cbind(light = c(0, .002, -.001, .004, -.001, .003, -.001, .003),
    heavy = c(0, .08, -.04, .16, -.04, .12, -.04, .12)))
  other <- ledgr::ledgr_return_panel(-panel$matrix)
  for (diagnostic in list(ledgr::ledgr_dsr(panel, effective_trials = 2), ledgr::ledgr_min_track_record(panel))) {
    dsr <- inherits(diagnostic, "ledgr_dsr")
    field <- if (dsr) "dsr_probability" else "min_track_record_length"
    limit <- if (dsr) 0.5 else 10
    valid <- ledgr::ledgr_objective_diagnostic_threshold(diagnostic, field, limit)
    expect_identical(valid$evidence_snapshot$source_metadata$panel_hash, panel$panel_hash)
    diagnostic$summary$panel_hash[2] <- other$panel_hash
    expect_error(ledgr::ledgr_objective_diagnostic_threshold(diagnostic, field, limit),
      class = "ledgr_invalid_diagnostic_threshold")
    diagnostic$summary$panel_hash[2] <- NA_character_
    expect_error(ledgr::ledgr_objective_diagnostic_threshold(diagnostic, "status", diagnostic$summary$status[1]),
      class = "ledgr_invalid_diagnostic_threshold")
  }
})

# LDG-3442. Uniformly relabeled rows used to override conflicting native panel evidence.
test_that("thresholds require the direct diagnostic panel even when clustered evidence agrees", {
  x <- c(0, .02, -.01, .04, -.01, .03, -.01, .03)
  panel <- ledgr::ledgr_return_panel(cbind(long = x, opposite = -x))
  foreign <- ledgr::ledgr_return_panel(-panel$matrix)
  dsr <- ledgr::ledgr_dsr(panel)
  criterion <- ledgr::ledgr_objective_diagnostic_threshold(dsr, "dsr_probability", 0.5)
  nested <- dsr
  nested$metadata$cluster$summary$panel_hash[] <- foreign$panel_hash
  expect_identical(ledgr::ledgr_objective_diagnostic_threshold(nested, "dsr_probability", 0.5)$criterion_hash,
    criterion$criterion_hash)
  dsr$metadata$panel$panel_hash <- foreign$panel_hash
  expect_error(ledgr::ledgr_objective_diagnostic_threshold(dsr, "dsr_probability", 0.5),
    class = "ledgr_invalid_diagnostic_threshold")
  dsr$metadata$panel <- NULL
  expect_error(ledgr::ledgr_objective_diagnostic_threshold(dsr, "status", dsr$summary$status[1]),
    class = "ledgr_invalid_diagnostic_threshold")

  length_result <- ledgr::ledgr_min_track_record(foreign)
  length_result$summary$panel_hash[] <- panel$panel_hash
  expect_error(ledgr::ledgr_objective_diagnostic_threshold(length_result, "min_track_record_length", 10),
    class = "ledgr_invalid_diagnostic_threshold")
})

test_that("business filters expose every criterion failure and are refused as selection inputs", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(A = c(10, 10, 12, 12, 11))))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  strategy <- function(ctx, params) {
    if (ctx$ts_utc == "2020-01-01T00:00:00Z") c(A = params$qty) else c(A = 0)
  }
  exp <- ledgr::ledgr_experiment(snapshot, strategy, opening = ledgr::ledgr_opening(cash = 1000),
    cost_model = ledgr::ledgr_cost_zero())
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(flat = list(strategy = list(qty = 0)),
    traded = list(strategy = list(qty = 1))), retain = ledgr::ledgr_sweep_retention("completed", trades = "closed"))
  before <- sweep
  objective <- ledgr::ledgr_business_objective(ledgr::ledgr_objective_min_trades(1), ledgr::ledgr_objective_max_drawdown(0.2))
  filter <- ledgr::ledgr_sweep_filter(sweep, objective)
  table <- tibble::as_tibble(filter)
  expect_identical(table$candidate_id, c("flat", "flat", "traded", "traded"))
  expect_identical(table$criterion_id, rep(c("min_trades", "max_drawdown"), 2))
  expect_identical(table$eligible, c(FALSE, FALSE, TRUE, TRUE))
  expect_identical(table$observed_value, c(0, 0, 1, 0))
  expect_true(all(c("criterion_params", "details", "evidence_source", "reason") %in% names(table)))
  expect_false(any(c("rank", "selected_candidate", "chosen_candidate") %in% names(table)))
  expect_identical(sweep, before)
  expect_identical(filter$metadata$business_objective_hash, objective$business_objective_hash)
  expect_error(ledgr::ledgr_candidate(filter), class = "ledgr_sweep_filter_not_candidate")
  expect_error(ledgr::ledgr_promote(exp, filter), class = "ledgr_sweep_filter_promotion_forbidden")
  expect_error(ledgr:::ledgr_selection_rule_select(ledgr::ledgr_rule_argmax("total_return"), filter),
    class = "ledgr_sweep_filter_walk_forward_forbidden")
  missing <- ledgr::ledgr_business_objective(ledgr::ledgr_objective_even_profit())
  unretained <- sweep
  attr(unretained, "sweep_retention") <- ledgr::ledgr_sweep_retention("completed")
  attr(unretained, "sweep_trades") <- NULL
  expect_error(ledgr::ledgr_sweep_filter(unretained, missing), class = "ledgr_sweep_trades_unretained")
  returns <- ledgr::ledgr_sweep_returns_panel(sweep)
  altered <- ledgr::ledgr_return_panel(cbind(flat = c(0.01, -0.02, 0.03, -0.01),
    traded = c(-0.01, 0.02, -0.01, 0.03)), ts = returns$ts_utc)
  diagnostic <- ledgr::ledgr_min_track_record(altered)
  mismatch <- ledgr::ledgr_business_objective(ledgr::ledgr_objective_diagnostic_threshold(
    diagnostic, "min_track_record_length", 20))
  expect_error(ledgr::ledgr_sweep_filter(sweep, mismatch), class = "ledgr_sweep_filter_diagnostic_source_mismatch")
})

# LDG-3446: dropping the interior level made 1 and 10 look adjacent.
test_that("stable regions retain supplied level distances across exclusions", {
  s <- availability_snapshot(list(A = c(100, 100, 110, 97, 103),
    B = c(100, 100, 101, NA, NA)), families = list(availability_terminal("B", 4L, "delisted")))
  on.exit(ledgr::ledgr_snapshot_close(s))
  ex <- ledgr::ledgr_experiment(s, function(ctx, params) {
    if (params$x == 3 && params$fail) stop("failure at level two")
    if (params$x == 3) c(A = 0, B = 1) else c(A = 1, B = 0)
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  corporate_action_policy = ledgr::ledgr_corporate_actions(
    held_terminal_position = c(delisted = "refuse", default = "last_permissible")))
  stable <- ledgr::ledgr_business_objective(ledgr::ledgr_objective_stable_region(
    min_neighbors = 2L, metric = "total_return", parameter_columns = "x"))
  ordinary <- ledgr::ledgr_business_objective(ledgr::ledgr_objective_max_drawdown(1))
  for (fail in c(FALSE, TRUE)) {
    sw <- ledgr::ledgr_sweep(ex, data.frame(x = c(1, 3, 10, 30, 110), fail = fail))
    expect_identical(sw$status[2], if (fail) "FAILED" else "INCOMPLETE")
    expect_error(ledgr::ledgr_sweep_filter(sw, stable), "exclusions", class = "ledgr_stable_region_invalid_grid")
    expect_equal(nrow(ledgr::ledgr_sweep_filter(sw, ordinary)$tear_down), 4L)
    # The supplied view starts at 3. Excluding that edge leaves 10, 30, 110.
    edge <- ledgr::ledgr_sweep_filter(sw[c(5, 2, 4, 3), ], stable)$tear_down
    expect_identical(edge$candidate_row, c(5L, 4L, 3L))
    expect_equal(edge$observed_value, c(1, 2, 1))
    expect_identical(edge$eligible, c(FALSE, TRUE, FALSE))
    expect_equal(edge$details[[2]]$tau, 0)
    expect_equal(edge$details[[2]]$available_neighbors, 2)
    expect_equal(edge$details[[2]]$support_ratio, 1)
    expect_equal(edge$details[[2]]$local_smoothness_range, 0)
  }
})

test_that("a retained rectangle can trim an ordered edge but cannot lose a cell or axis", {
  levels <- c("cold", "warm", "hot", "boiling")
  grid <- expand.grid(x = ordered(levels, levels), y = c(1, 20, 200))
  grid$candidate_id <- paste0("p", seq_len(nrow(grid)))
  region <- function(keep) {
    ledgr:::ledgr_stable_region_detect(
      grid, rep(1, 12), c("x", "y"), admitted = keep)
  }
  expect_error(region(grid$x != "warm"), class = "ledgr_stable_region_invalid_grid")
  expect_error(region(grid$x != "hot" | grid$y != 20), class = "ledgr_stable_region_invalid_grid")
  expect_error(region(grid$y == 1), class = "ledgr_stable_region_collapsed_axis")
  kept <- region(grid$x != "cold" & grid$y != 200)
  expect_identical(kept$metadata$level_sets$x, levels[2:4])
  expect_equal(kept$summary$good_neighbors, c(2, 3, 2, 2, 3, 2))
})
