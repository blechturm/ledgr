# contracts.md#contract-execution-target-risk
# Independent reference: cap * equity / mark; no product risk oracle.

# Retain both sides of the binding cap in the pin's full decision table.
test_that("a public run records the pin's pre-risk and post-risk decisions", {
  recorded <- fixture_table("risk", "risk-decisions.csv", integer = "diagnostic_seq", time = "ts_utc",
    numeric = c("target_before_risk", "target_after_risk", "position_before"))
  run <- costed_run()
  decisions <- run$diagnostics[run$diagnostics$stage == "decision", ]
  expect_identical(nrow(decisions), nrow(recorded))
  for (column in names(recorded)) {
    expect_identical(decisions[[column]], recorded[[column]], label = column)
  }
})

test_that("risk constructors accept only classed objects and normalize no-op chains", {
  expect_s3_class(ledgr::ledgr_risk_none(), "ledgr_risk_model")
  for (bad in list(0, -0.1, 1.1, NA_real_, Inf, c(0.1, 0.2), "0.2")) {
    expect_error(ledgr::ledgr_risk_max_weight(bad), class = "ledgr_invalid_risk_model")
  }
  expect_error(ledgr::ledgr_risk_chain(function(x) x), class = "ledgr_invalid_risk_model")
  expect_error(ledgr::ledgr_risk_chain(list(type_id = "long_only")), class = "ledgr_invalid_risk_model")
  nested <- ledgr::ledgr_risk_chain(ledgr::ledgr_risk_none(),
    ledgr::ledgr_risk_chain(ledgr::ledgr_risk_long_only()), ledgr::ledgr_risk_max_weight(0.25))
  expect_identical(vapply(ledgr:::ledgr_risk_flat_steps(nested), `[[`, "", "type_id"),
    c("long_only", "max_weight"))
  plan <- ledgr:::ledgr_risk_plan_compile(ledgr::ledgr_risk_max_weight(ledgr::ledgr_param("cap")), list(cap = 0.25))
  expect_identical(plan$steps[[1]]$args$max_weight, 0.25)
  expect_error(ledgr:::ledgr_risk_plan_compile(ledgr::ledgr_risk_max_weight(ledgr::ledgr_param("cap")), list()),
    class = "ledgr_risk_plan_parameter_missing")
  expect_false(identical(ledgr:::ledgr_risk_chain_hash(nested),
    ledgr:::ledgr_risk_chain_hash(ledgr::ledgr_risk_chain(ledgr::ledgr_risk_max_weight(0.25), ledgr::ledgr_risk_long_only()))))
  expect_false(identical(ledgr:::ledgr_risk_chain_hash(ledgr::ledgr_risk_max_weight(0.25)),
    ledgr:::ledgr_risk_chain_hash(ledgr::ledgr_risk_max_weight(0.5))))
})

test_that("risk applies signed exposure caps at decision marks and respects chain order", {
  cap <- ledgr:::ledgr_risk_compile_steps(ledgr:::ledgr_risk_plan_compile(ledgr::ledgr_risk_max_weight(0.25), list()))
  # A quarter of 1000 buys 25 at 10 and 10 at 25; a zero target needs no mark.
  expect_identical(ledgr:::ledgr_apply_risk_plan(c(-100, 8, 0), cap, 1000, c(10, 25, NA_real_),
    c("A", "B", "C")), c(-25, 8, 0))
  expect_identical(ledgr:::ledgr_apply_risk_plan(c(100, 8), cap, 0, c(10, 25), c("A", "B")), c(0, 0))
  for (equity in c(-1, NA_real_, Inf)) {
    expect_error(ledgr:::ledgr_apply_risk_plan(c(1, 0), cap, equity, c(10, 25), c("A", "B")),
      class = "ledgr_invalid_risk_context")
  }
  long_first <- ledgr:::ledgr_risk_compile_steps(ledgr:::ledgr_risk_plan_compile(
    ledgr::ledgr_risk_chain(ledgr::ledgr_risk_long_only(), ledgr::ledgr_risk_max_weight(0.25)), list()))
  expect_identical(ledgr:::ledgr_apply_risk_plan(c(-5, 100), long_first, 1000, c(0, 25), c("A", "B")), c(0, 10))
  cap_first <- ledgr:::ledgr_risk_compile_steps(ledgr:::ledgr_risk_plan_compile(
    ledgr::ledgr_risk_chain(ledgr::ledgr_risk_max_weight(0.25), ledgr::ledgr_risk_long_only()), list()))
  e <- expect_error(ledgr:::ledgr_apply_risk_plan(c(-5, 100), cap_first, 1000, c(0, 25), c("A", "B")),
    class = "ledgr_invalid_risk_context")
  expect_match(conditionMessage(e), "A", fixed = TRUE)
})

test_that("the risk cap preserves the pin's floating-point multiplication and division order", {
  recorded <- fixture_table("risk", "risk-cases.csv", na = c("value", "class", "message"))
  value <- recorded$value[recorded$case == "max_weight_bits"]
  # This fixture cell is a numeric vector literal. Parse its three numeric
  # cells explicitly, without evaluating R expressions from a fixture.
  expected <- scan(text = sub("\\)$", "", sub("^c\\(", "", value)), what = double(), sep = ",", quiet = TRUE)
  steps <- ledgr:::ledgr_risk_compile_steps(ledgr:::ledgr_risk_plan_compile(ledgr::ledgr_risk_max_weight(0.0731), list()))
  actual <- ledgr:::ledgr_apply_risk_plan(c(12345.678, 9876.54321, 31415.9265), steps,
    1234567.891, c(17.31, 3.0007, 0.3333), c("CCC", "AAA", "BBB"))
  expect_identical(actual, expected)
})

test_that("no-op risk forms share identity and unresolved parameters refuse before later invalid steps", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  make <- function(...) {
    ledgr::ledgr_experiment(snapshot, function(ctx, params) ctx$flat(),
      opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(), ...)
  }
  omitted <- make()
  for (exp in list(make(risk_chain = NULL), make(risk_chain = ledgr::ledgr_risk_none()))) {
    expect_identical(exp$risk_chain_hash, omitted$risk_chain_hash)
    expect_identical(exp$risk_plan, omitted$risk_plan)
  }
  chain <- make(risk_chain = ledgr::ledgr_risk_chain(ledgr::ledgr_risk_max_weight(ledgr::ledgr_param("cap")),
    ledgr::ledgr_risk_max_weight(ledgr::ledgr_param("later"))))
  bad <- list(cap = ledgr::ledgr_param("other"), later = 2)
  # The compiler still rejects a nested reference before evaluating later steps.
  expect_error(ledgr:::ledgr_risk_plan_compile(chain$risk_chain, bad),
    "itself an unresolved", fixed = TRUE, class = "ledgr_invalid_risk_plan")
  err <- expect_error(ledgr::ledgr_run(chain, params = bad), class = "ledgr_invalid_parameter_value")
  expect_identical(err$path, 'params[["cap"]]')
  expect_equal(DBI::dbGetQuery(ledgr:::get_connection(snapshot), "SELECT COUNT(*) AS n FROM ledger_events")$n, 0,
    tolerance = 0)
})

test_that("candidate risk parameters resolve independently and promotion preserves the selected plan", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 20))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = 100),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
    risk_chain = ledgr::ledgr_risk_max_weight(ledgr::ledgr_param("cap")))
  sweep <- ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(
    low = list(strategy = list(cap = 0.1)), high = list(strategy = list(cap = 0.2)),
    bad = list(strategy = list(cap = 2))))
  expect_identical(sweep$status, c("DONE", "DONE", "FAILED"))
  expect_identical(sweep$final_equity, c(1100, 1200, NA_real_))
  expect_identical(sweep$error_class[[3]], "ledgr_invalid_risk_model")
  ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = "risk")
  # LDG-3377. The saved parent also carries the strategy evidence.
  expect_identical(DBI::dbGetQuery(ledgr:::get_connection(snapshot),
    "SELECT sweep_schema_version FROM sweeps WHERE sweep_id = 'risk'")$sweep_schema_version, 9L)
  candidate <- ledgr::ledgr_candidate(ledgr::ledgr_sweep_open(snapshot, "risk"), "high")
  run <- ledgr::ledgr_promote(exp, candidate, run_id = "risk-selected")
  on.exit(close(run), add = TRUE)
  expect_identical(ledgr::ledgr_results(run, "fills")$qty, 20)
  expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), 1200)
  expect_identical(run$config$risk_chain$risk_chain_hash, candidate$provenance$risk_chain_hash)
  expect_identical(as.character(ledgr:::canonical_json(run$config$risk_chain$risk_plan)),
                   candidate$provenance$risk_plan_json)
  unresolved <- list(cap = ledgr::ledgr_param("other"))
  # References are declarations, never data. Invalid data fails admission even
  # with stop_on_error off. The valid number 2 above still fails per candidate.
  expect_error(ledgr::ledgr_run(exp, params = unresolved), class = "ledgr_invalid_parameter_value")
  expect_error(ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(bad = list(strategy = unresolved))),
               class = "ledgr_invalid_parameter_value")
  expect_error(ledgr::ledgr_sweep(exp, ledgr::ledgr_grid_named(bad = list(strategy = list(cap = 2))),
    stop_on_error = TRUE), class = "ledgr_invalid_risk_model")
  DBI::dbExecute(ledgr:::get_connection(snapshot), "UPDATE sweeps SET sweep_schema_version = 5 WHERE sweep_id = 'risk'")
  expect_error(ledgr::ledgr_sweep_open(snapshot, "risk"), class = "ledgr_sweep_schema_incompatible")
})

test_that("long-only transforms negative requests before short exposure validation", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  run <- ledgr::ledgr_run(ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = -10),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
    risk_chain = ledgr::ledgr_risk_long_only()))
  on.exit(close(run), add = TRUE)
  expect_identical(nrow(ledgr::ledgr_results(run, "fills")), 0L)
  expect_identical(ledgr::ledgr_results(run, "equity")$equity, c(1000, 1000))
})

# LDG-3310: reversing the chain tries to price a short that long-only removes.
test_that("long-only removes an unpriced short before the later weight cap reads marks", {
  steps <- ledgr:::ledgr_risk_compile_steps(ledgr:::ledgr_risk_plan_compile(
    ledgr::ledgr_risk_chain(ledgr::ledgr_risk_long_only(), ledgr::ledgr_risk_max_weight(0.25)), list()))
  actual <- tryCatch(ledgr:::ledgr_apply_risk_plan(c(-5, 100), steps, 1000, c(0, 25), c("A", "B")),
    error = identity)
  # A is removed; B is capped at 0.25 * 1000 / 25 = 10.
  expect_identical(actual, c(0, 10))
})
