# contracts.md#contract-promotion-candidate-evidence
# Reference: primitive grid cells and one/two-share arithmetic on 10,10,12.

test_that("rectangular grids preserve row order and primitive strategy types", {
  frame <- data.frame(qty = c(2L, 1L), enabled = c(TRUE, FALSE), weight = c(0.5, 0.25),
    method = c("b", "a"), row.names = c("ignored-b", "ignored-a"))
  grid <- ledgr:::ledgr_executable_grid_normalize(frame)
  expect_identical(grid$params[[1]]$strategy_params,
    list(enabled = TRUE, method = "b", qty = 2L, weight = 0.5))
  expect_identical(grid$params[[2]]$strategy_params,
    list(enabled = FALSE, method = "a", qty = 1L, weight = 0.25))
  expect_identical(lapply(grid$params, `[[`, "feature_params"), list(list(), list()))
  rownames(frame) <- c("other", "names")
  expect_identical(ledgr:::ledgr_executable_grid_normalize(frame)$identity_params, grid$identity_params)
  expect_identical(ledgr:::ledgr_executable_grid_normalize(data.frame(row.names = 1))$params[[1]]$strategy_params, list())
})

test_that("invalid grid cells, duplicates and classed columns refuse before evaluation", {
  bad <- list(data.frame(qty = integer()), data.frame(qty = c(1, 1)),
    data.frame(qty = c(1L, NA_integer_)), data.frame(qty = c(TRUE, NA)),
    data.frame(qty = c("x", NA_character_)), data.frame(qty = c(1, Inf)),
    data.frame(qty = NaN), data.frame(qty = factor("x")), data.frame(qty = as.Date("2020-01-01")),
    data.frame(qty = I(list(1))), data.frame(qty = 1i))
  for (frame in bad) expect_error(ledgr:::ledgr_executable_grid_normalize(frame), class = "ledgr_invalid_grid")
})

test_that("candidate extraction retains complete params, typed seeds and compact provenance", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$qty),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  grid <- ledgr::ledgr_grid_named(two = list(strategy = list(qty = 2L)), one = list(strategy = list(qty = 1L)))
  unseeded <- ledgr::ledgr_sweep(exp, grid)
  expect_identical(unseeded$execution_seed, c(NA_integer_, NA_integer_))
  candidate <- ledgr::ledgr_candidate(unseeded, "two")
  expect_identical(candidate$params, list(qty = 2L))
  expect_identical(candidate$execution_seed, NA_integer_)
  expect_identical(candidate$feature_params, list())
  expect_identical(candidate$provenance$provenance_version, "ledgr_provenance_v2")
  expect_identical(candidate$provenance$evaluation_scope, "exploratory")
  expect_identical(unseeded$final_equity, c(1004, 1002))
  run <- ledgr::ledgr_promote(exp, candidate, run_id = "unseeded")
  on.exit(close(run), add = TRUE)
  expect_null(run$config$engine$seed)
  seeded <- ledgr::ledgr_sweep(exp, grid, seed = 31L)
  expect_type(seeded$execution_seed, "integer")
  expect_false(anyNA(seeded$execution_seed))
  expect_identical(ledgr::ledgr_candidate(seeded, 2L)$params, list(qty = 1L))
  for (p in seeded$provenance) {
    expect_identical(p$master_seed, 31L)
    expect_identical(p$seed_contract, "ledgr_seed_v2")
    expect_match(p$snapshot_hash, "^[0-9a-f]{64}$")
    expect_match(p$strategy_hash, "^[0-9a-f]{64}$")
  }
  key <- ledgr::ledgr_candidate_reproduction_key(ledgr::ledgr_candidate(seeded, "two"))
  expect_identical(key$reproduction_key_version, "ledgr_candidate_reproduction_key_v2")
  expect_identical(key$candidate$params, list(qty = 2L))
  expect_identical(key$seed$execution_seed, seeded$execution_seed[[1]])
})

test_that("crossed feature and strategy namespaces survive promotion and parameter summaries lead printing", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12, 14))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) {
    if (is.na(ctx$average[["AAA"]])) ctx$flat() else c(AAA = params$qty)
  }, opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero(),
  features = ledgr::ledgr_feature_map(average = ledgr::ledgr_ind_sma(ledgr::ledgr_param("n"))))
  grid <- ledgr::ledgr_grid_cross(features = ledgr::ledgr_feature_grid(n = 2L),
    strategy = ledgr::ledgr_strategy_grid(qty = 3L))
  sweep <- ledgr::ledgr_sweep(exp, grid)
  ledgr::ledgr_sweep_save(sweep, snapshot, sweep_id = "namespaces")
  reopened <- ledgr::ledgr_sweep_open(snapshot, "namespaces")
  for (surface in list(sweep, reopened)) {
    candidate <- ledgr::ledgr_candidate(surface, 1L)
    expect_identical(candidate$params, list(qty = 3L))
    expect_identical(candidate$feature_params, list(n = 2L))
    expect_length(candidate$feature_fingerprints, 1L)
    text <- paste(capture.output(print(surface)), collapse = "\n")
    expect_lt(regexpr("strategy", text)[[1]], regexpr("candidate_id", text)[[1]])
    expect_match(text, "qty", fixed = TRUE)
    expect_lt(regexpr("feature_params", text)[[1]], regexpr("candidate_id", text)[[1]])
  }
  run <- ledgr::ledgr_promote(exp, ledgr::ledgr_candidate(reopened, 1L), run_id = "namespace-promoted")
  on.exit(close(run), add = TRUE)
  expect_identical(run$config$feature_params, list(n = 2L))
  expect_identical(run$config$strategy_params, list(qty = 3L))
  # SMA(2) is ready on day 2; three shares buy at 12 and mark at 14.
  expect_identical(tail(ledgr::ledgr_results(run, "equity")$equity, 1), 1006)
})

test_that("seeded stochastic promotion uses the selected candidate's actual execution seed", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = c(10, 10, 12))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = stats::runif(1, 1, 5)),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  sweep <- ledgr::ledgr_sweep(exp, data.frame(row.names = 1), seed = 25L)
  candidate <- ledgr::ledgr_candidate(sweep, 1L)
  # Independent R draws from the recorded execution seed, with caller RNG
  # restored by with_seed. The fold has one decision on each of three pulses.
  draws <- withr::with_seed(candidate$execution_seed, stats::runif(3, 1, 5))
  run <- ledgr::ledgr_promote(exp, candidate, run_id = "stochastic")
  on.exit(close(run), add = TRUE)
  diagnostics <- ledgr::ledgr_results(run, "diagnostics")
  expect_identical(diagnostics$target_after_risk[diagnostics$stage == "decision"], draws)
  expect_identical(run$config$engine$seed, candidate$execution_seed)
})

# Routed by LDG-3307 (LTB-0946, contracts.md#contract-strategy-reproducibility):
# a walk-forward candidate copies its results' pulse-seed marker, and
# promotion refuses an old, missing or changed marker before any run.
test_that("walk-forward candidates copy the pulse-seed marker and promotion refuses old, missing or changed markers", {
  snapshot <- ledgr::ledgr_snapshot_from_df(constant_bars(list(AAA = as.numeric(10:18))),
    db_path = tempfile(fileext = ".duckdb"))
  on.exit(ledgr::ledgr_snapshot_close(snapshot), add = TRUE)
  exp <- ledgr::ledgr_experiment(snapshot, function(ctx, params) c(AAA = params$qty),
    opening = ledgr::ledgr_opening(1000), cost_model = ledgr::ledgr_cost_zero())
  folds <- ledgr::ledgr_folds_rolling("2020-01-01", "2020-01-09", train_window = "3 days", test_window = "3 days")
  markers <- list(seed_contract = "ledgr_walk_forward_seed_v1", pulse_seed_contract = "ledgr_seed_v2")
  for (seed in list(7L, NULL)) {
    label <- if (is.null(seed)) "unseeded" else "seeded"
    wf <- ledgr::ledgr_walk_forward(exp, ledgr::ledgr_strategy_grid(qty = c(1, 2)), folds,
      ledgr::ledgr_rule_argmax("annualized_return"), seed = seed)
    lapply(wf$test_runs, close)
    expect_identical(attr(wf, "pulse_seed_contract"), "ledgr_seed_v2")
    current <- ledgr::ledgr_candidate(wf, 1L)
    expect_identical(current$provenance[names(markers)], markers, label = label)
    expect_identical(current$sweep_meta$pulse_seed_contract, "ledgr_seed_v2")
    expect_identical(is.na(current$execution_seed), is.null(seed))
    expect_identical(ledgr::ledgr_candidate_reproduction_key(current)$seed[names(markers)], markers)
    old_wf <- wf
    attr(old_wf, "pulse_seed_contract") <- "ledgr_seed_v1"
    old <- ledgr::ledgr_candidate(old_wf, 1L)
    expect_identical(c(old$provenance$pulse_seed_contract, old$sweep_meta$pulse_seed_contract),
      c("ledgr_seed_v1", "ledgr_seed_v1"))
    missing_wf <- wf
    attr(missing_wf, "pulse_seed_contract") <- NULL
    missing <- ledgr::ledgr_candidate(missing_wf, 1L)
    expect_false("pulse_seed_contract" %in% names(missing$provenance))
    expect_null(missing$sweep_meta$pulse_seed_contract)
    changed <- current
    changed$provenance$seed_contract <- "ledgr_seed_v2"
    before <- ledgr::ledgr_run_list(snapshot)$run_id
    for (refused in list(old, missing, changed)) {
      e <- expect_error(ledgr::ledgr_promote(exp, refused, run_id = paste0("refused-", label)),
        class = "ledgr_seed_rule_mismatch")
      expect_s3_class(e, "ledgr_invalid_args")
    }
    expect_identical(ledgr::ledgr_run_list(snapshot)$run_id, before)
    promoted <- ledgr::ledgr_promote(exp, current, run_id = paste0("promoted-", label))
    on.exit(close(promoted), add = TRUE)
    expect_identical(ledgr::ledgr_promotion_context(promoted)$source_sweep[names(markers)], markers)
    # qty 2 wins on the rising closes; two shares bought at 11 mark at 18.
    expect_identical(tail(ledgr::ledgr_results(promoted, "equity")$equity, 1), 1014)
    close(promoted)
    reopened <- ledgr::ledgr_walk_forward_open(snapshot, wf$session_id)
    expect_identical(attr(reopened, "pulse_seed_contract"), "ledgr_seed_v2")
    expect_identical(ledgr::ledgr_candidate(reopened, 1L)$provenance[names(markers)], markers)
  }
})
