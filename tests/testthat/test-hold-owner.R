# LTB-0570 (Cut 28, workstream 49 close review round 1, finding C1;
# deletion-readiness addendum 1 rule 3): ctx$hold() has one semantic owner.
# The aligned finite-positions fast path is the first branch of
# ledgr_pulse_context_current_targets(), and both helper constructors (the
# fold's ledgr_pulse_context_helpers() and the context's
# ledgr_pulse_context_helper_bundle()) call that owner. Equal values alone do
# not show this, so the test counts the owner's calls.

# ledgr-test-profile: fast
testthat::test_that("[LTB-0570] ctx$hold() reaches its one owner through both helper constructors", {
  owner <- ledgr:::ledgr_pulse_context_current_targets
  calls <- 0L
  testthat::local_mocked_bindings(
    ledgr_pulse_context_current_targets = function(lookup) {
      calls <<- calls + 1L
      owner(lookup)
    },
    .package = "ledgr"
  )
  aligned <- list(universe = c("AAA", "BBB"), positions = c(AAA = 2, BBB = 0))
  constructors <- list(
    helpers = ledgr:::ledgr_pulse_context_helpers,
    bundle = ledgr:::ledgr_pulse_context_helper_bundle
  )
  for (nm in names(constructors)) {
    before <- calls
    testthat::expect_identical(constructors[[nm]](aligned)$hold(), c(AAA = 2, BBB = 0), info = nm)
    testthat::expect_identical(calls, before + 1L, info = nm)
  }

  # The owner's fast path returns aligned finite positions as they stand;
  # every other input reaches the alignment and the refusals.
  testthat::expect_identical(owner(aligned), c(AAA = 2, BBB = 0))
  testthat::expect_identical(
    owner(list(universe = c("AAA", "BBB"), positions = c(BBB = 1))),
    c(AAA = 0, BBB = 1)
  )
  testthat::expect_identical(owner(list(universe = c("AAA", "BBB"), positions = NULL)), c(AAA = 0, BBB = 0))
  testthat::expect_error(
    owner(list(universe = "AAA", positions = c(AAA = Inf))),
    "Pulse context `positions` must contain only finite numbers.",
    fixed = TRUE, class = "ledgr_invalid_pulse_context"
  )
  testthat::expect_error(
    owner(list(universe = "AAA", positions = c(ZZZ = 1))),
    "Pulse context `positions` contains instrument_ids not in universe: ZZZ",
    fixed = TRUE, class = "ledgr_invalid_pulse_context"
  )
  testthat::expect_error(
    owner(list(universe = "AAA", positions = c(AAA = "1"))),
    "Pulse context `positions` must be numeric.",
    fixed = TRUE, class = "ledgr_invalid_pulse_context"
  )
})
