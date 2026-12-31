# contracts.md#contract-availability-units-and-universe
# References: literal basis declarations and field-local causal carry.

test_that("fixed baskets ignore membership and an undeclared basis stays distinct from a declared basis", {
  membership <- availability_membership(list(character()))
  undeclared <- availability_snapshot(families = list(membership), price_basis = NULL)
  declared <- availability_snapshot(families = list(membership))
  on.exit(ledgr::ledgr_snapshot_close(undeclared), add = TRUE)
  on.exit(ledgr::ledgr_snapshot_close(declared), add = TRUE)
  for (snapshot in list(undeclared, declared)) {
    exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(), universe = "AAA",
      opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero())
    plan <- ledgr::ledgr_experiment_plan(exp)
    expect_identical(plan$universe_type, "fixed")
    bt <- ledgr::ledgr_run(exp)
    on.exit(close(bt), add = TRUE)
    valuation <- summary(bt, what = "valuation")
    expect_identical(valuation$universe_kind, "fixed")
    expect_true(valuation$membership_declared)
    expect_false("membership" %in% valuation$assumption_backed_families)
    corporate <- summary(bt, what = "actions")
    expect_identical(corporate$price_basis, "split_adjusted")
    if (identical(snapshot, undeclared)) {
      expect_null(bt$config$data$price_basis)
      expect_true(corporate$price_basis_default)
      expect_output(print(bt), "assumed default", fixed = TRUE)
      expect_false("  Price adjustments are unknown." %in% capture.output(print(summary(bt))))
    } else {
      expect_identical(bt$config$data$price_basis, "split_adjusted")
      expect_false(corporate$price_basis_default)
    }
    close(bt)
  }
  adjusted <- availability_snapshot(price_basis = "distribution_adjusted")
  on.exit(ledgr::ledgr_snapshot_close(adjusted), add = TRUE)
  expect_error(ledgr::ledgr_experiment(adjusted, function(ctx, params) ctx$hold(),
    opening = ledgr::ledgr_opening(cash = 100), cost_model = ledgr::ledgr_cost_zero()),
    class = "ledgr_distribution_adjusted_bars_unsupported")
})

test_that("a bar-native experiment runs with an undeclared basis and shows it as undeclared", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 11, 12))), db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 1), opening = ledgr::ledgr_opening(cash = 100),
    cost_model = ledgr::ledgr_cost_zero())
  expect_true(any(grepl("^Price basis:\\s+<undeclared>$", utils::capture.output(print(exp)))))
  expect_true(any(grepl("^Price basis:\\s+undeclared$", utils::capture.output(print(ledgr::ledgr_experiment_plan(exp))))))
  bt <- ledgr::ledgr_run(exp, run_id = "undeclared")
  on.exit(close(bt), add = TRUE)
  expect_null(bt$config$data$price_basis)
  corporate <- summary(bt, what = "actions")
  # Not the assumed split-adjusted default of an availability-aware run.
  expect_identical(corporate$price_basis, "undeclared")
  expect_false(corporate$price_basis_default)
  expect_true(any(startsWith(utils::capture.output(print(bt)), "  Price adjustments are unknown.")))
  expect_false(any(grepl("assumed default", utils::capture.output(print(bt)), fixed = TRUE)))
})

test_that("price carry has no leading fill, retains the original source and expires after five expected sessions", {
  axis <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:7
  values <- c(NA_real_, 10, rep(NA_real_, 6))
  treated <- ledgr:::ledgr_history_input_carry(values, rep(TRUE, 8), axis, max_sessions = 5L)
  expect_equal(treated$value, c(NA, rep(10, 6), NA), tolerance = 0)
  expect_identical(treated$input_carried, c(FALSE, FALSE, rep(TRUE, 5), FALSE))
  expect_identical(treated$carry_age_sessions, c(NA_integer_, 0:5, NA_integer_))
  expect_identical(treated$source_ts_utc[2:7], rep(axis[2], 6))
  expect_identical(treated$observed, c(FALSE, TRUE, rep(FALSE, 6)))
  expect_identical(treated$missing_reason[8], "carry_expired")
  volume <- ledgr:::ledgr_history_input_carry(values, rep(TRUE, 8), axis, max_sessions = 5L, carry_allowed = FALSE)
  expect_equal(volume$value, values, tolerance = 0)
  expect_false(any(volume$input_carried))
})

test_that("a terminal barrier blocks carry through later relisting and observed prices", {
  axis <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:4
  values <- c(10, NA, NA, 20, NA)
  terminal <- c(FALSE, TRUE, TRUE, TRUE, TRUE)
  treated <- ledgr:::ledgr_history_input_carry_matrix(matrix(values, nrow = 1),
    matrix(TRUE, nrow = 1, ncol = 5), axis, max_sessions = 5L,
    terminal_barrier = matrix(terminal, nrow = 1))
  expect_equal(unname(treated$value[1, ]), values, tolerance = 0)
  expect_false(any(treated$input_carried))
  expect_identical(treated$barrier_reason[1, 2], "terminal")
  # Feature inputs and output carry take the per-series form of the same rule.
  series <- ledgr:::ledgr_history_input_carry(values, rep(TRUE, 5), axis, max_sessions = 5L,
    terminal_barrier = terminal)
  expect_equal(series$value, values, tolerance = 0)
  expect_false(any(series$input_carried))
  expect_identical(series$barrier_reason[2], "terminal")
})
