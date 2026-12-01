# The strategy-outputs topic's refusals whose literal message contracts.md does
# not carry, made on the pin by capture.R. Each case makes the call that
# tests/testthat/test-fold-strategy-outputs.R makes (LTB-1365, LTB-0492).
ab <- c("A", "B")
cases <- list(
  # Names A and C against the axis A, B: one refusal names both differences.
  targets_missing_and_extra = function() {
    ledgr:::ledgr_validate_strategy_targets(stats::setNames(c(0, 1), c("A", "C")), ab)
  },
  targets_infinite = function() ledgr:::ledgr_validate_strategy_targets(stats::setNames(c(0, Inf), ab), ab),
  targets_selection_returned = function() {
    ledgr:::ledgr_validate_strategy_targets(ledgr::ledgr_selection(c(A = TRUE, B = FALSE), universe = ab), ab)
  },
  intent_two_values = function() ledgr:::ledgr_validate_strategy_intent_reason(character(2L)),
  intent_missing = function() ledgr:::ledgr_validate_strategy_intent_reason(NA_character_),
  intent_empty = function() ledgr:::ledgr_validate_strategy_intent_reason(""),
  intent_numeric = function() ledgr:::ledgr_validate_strategy_intent_reason(1)
)
