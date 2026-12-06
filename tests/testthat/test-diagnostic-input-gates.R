# contracts.md#contract-verification-diagnostic-inputs
# Mixed real execution versus an independently executed completed-only sweep.

test_that("only completed candidates enter return panels trial counts and DSR", {
  fixture <- mixed_result_experiment()
  completed <- ledgr::ledgr_grid_named(clean = list(strategy = list(mode = "clean", qty = 1)),
    frozen = list(strategy = list(mode = "freeze", qty = 2)))
  all <- ledgr::ledgr_grid_named(clean = list(strategy = list(mode = "clean", qty = 1)),
    frozen = list(strategy = list(mode = "freeze", qty = 2)),
    incomplete = list(strategy = list(mode = "refuse", qty = 1)),
    failed = list(strategy = list(mode = "error", qty = 1)))
  retain <- ledgr::ledgr_sweep_retention("completed")
  mixed <- ledgr::ledgr_sweep(fixture$exp, all, retain = retain)
  done <- ledgr::ledgr_sweep(fixture$exp, completed, retain = retain)
  expect_identical(mixed$status, c("DONE", "DONE", "INCOMPLETE", "FAILED"))
  expect_identical(ledgr::ledgr_sweep_returns(mixed, candidates = "clean")$candidate_id, rep("clean", 10))
  panel <- ledgr::ledgr_sweep_returns_panel(mixed)
  reference <- ledgr::ledgr_sweep_returns_panel(done)
  expect_identical(panel$candidate_ids, c("clean", "frozen"))
  expect_identical(panel$excluded_candidate_ids, c("incomplete", "failed"))
  expect_identical(panel$matrix, reference$matrix)
  expect_identical(panel$panel_hash, reference$panel_hash)
  trials <- ledgr::ledgr_effective_trials(mixed)
  only <- ledgr::ledgr_effective_trials(done)
  expect_identical(trials$summary$raw_trials, 2L)
  expect_identical(trials$membership, only$membership)
  expect_identical(trials$distances, only$distances)
  for (key in c("panel_hash", "effective_trials", "raw_trials", "n_observations", "candidate_ids")) {
    expect_identical(trials$summary[[key]], only$summary[[key]])
  }
  dsr <- ledgr::ledgr_dsr(mixed, effective_trials = 2)$summary
  reference_dsr <- ledgr::ledgr_dsr(done, effective_trials = 2)$summary
  dsr$sweep_id <- reference_dsr$sweep_id <- NULL
  expect_identical(dsr, reference_dsr)
  for (id in c("incomplete", "failed")) {
    expect_error(ledgr::ledgr_sweep_returns_panel(mixed, candidates = id),
      class = "ledgr_sweep_returns_candidate_not_completed")
    chosen <- c("clean", "frozen", id)
    expect_error(ledgr::ledgr_sweep_returns_panel(mixed, candidates = chosen),
      class = "ledgr_sweep_returns_candidate_not_completed")
    expect_error(ledgr::ledgr_effective_trials(mixed, candidates = chosen),
      class = "ledgr_sweep_returns_candidate_not_completed")
    expect_error(ledgr::ledgr_dsr(mixed, candidates = chosen, effective_trials = 2),
      class = "ledgr_sweep_returns_candidate_not_completed")
  }
})
