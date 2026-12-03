# The risk topic's refusals whose literal message neither contracts.md nor a
# pin record carries, made on the pin by capture.R. Each case builds its own
# input and makes the call that tests/testthat/test-fold-risk.R makes.
# (The unresolved ledgr_param() setup refusal is newer than the pin: the pin
# compiles the reference and fails later with another class, so it has no
# record here; the test asserts the contracted class and the old literal.)
cases <- list(
  # A strategy return missing an instrument of the axis.
  missing_target = function() ledgr:::ledgr_validate_strategy_targets(c(AAA = 1), c("AAA", "BBB")),
  # A non-finite quantity after the risk steps.
  post_risk_nan = function() ledgr:::ledgr_validate_post_risk_quantities(c(AAA = 1, BBB = NaN), 2L),
  # A candidate cap above one, resolved through ledgr_param().
  cap_above_one = function() ledgr:::ledgr_risk_plan_compile(ledgr::ledgr_risk_max_weight(ledgr::ledgr_param("cap")),
                                                             params = list(cap = 2))
)
