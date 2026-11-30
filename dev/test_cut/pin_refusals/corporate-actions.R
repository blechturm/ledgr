# The corporate-action topic's refusals whose literal message neither
# contracts.md nor a pin gate record carries, made on the pin by capture.R.
# Each case builds a carried opening's pending rows and normalizes them, as
# tests/testthat/test-fold-corporate-actions.R does (LTB-0823): one invalid
# posting instant between two valid ones, or a single invalid one.
carried <- function(posting) {
  list(pending = list(fact_id = paste0("f", seq_along(posting)), quantity = as.list(seq_along(posting)),
                      posting_ts_utc = as.list(posting)))
}
among_valid <- function(bad) ledgr:::ledgr_opening_carried_normalize(carried(c("2021-01-07T21:00:00Z", bad, "2021-01-11T21:00:00Z")))

cases <- list(
  carried_other_form = function() among_valid("2021-01-08 21:00:00"),
  carried_trailing_text = function() among_valid("2021-01-08T21:00:00Z+01"),
  carried_unpadded = function() among_valid("2021-1-8T21:00:00Z"),
  carried_nonexistent_date = function() among_valid("2021-02-30T21:00:00Z"),
  carried_hour_out_of_range = function() among_valid("2021-01-08T25:00:00Z"),
  carried_not_an_instant = function() among_valid("x"),
  carried_single_date = function() ledgr:::ledgr_opening_carried_normalize(carried("2021-01-08"))
)
