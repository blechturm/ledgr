# Cash-dividend terms on split-adjusted holdings.
# contracts.md#contract-context-pulse-data
# Reference: original literal cash, quantity, posting metadata and fill counts.
# Input: six sessions, a cash dividend and split-adjusted holdings.
# Not tested here: general history treatment (test-fold-preparation.R)
# or fold accounting (test-fold-accounting.R).



# ledgr-test-profile: review
testthat::test_that("a cash dividend is credited per split-adjusted share across a split", {
  ledgr_test_claim("LCL-0401", block = "LTB-0411", rule = "contract-context-pulse-data", kind = "reference", faults = c("batch_fault", "captured_row_dropped", "captured_row_duplicated", "context_lost_at_growth", "drop_hold", "fault_before_append", "post_cash_not_installed", "post_omitted", "targets_wrong_refusal"))
  days <- as.Date("2021-01-04") + c(0:4, 7L)
  utc <- function(d) as.POSIXct(paste(d, "21:00:00"), tz = "UTC")
  calendar <- seq(min(days), max(days), by = "day")
  open <- calendar %in% days
  sessions <- data.frame(session_date = calendar, status = ifelse(open, "open", "closed"), session_open = ifelse(open,
      "14:30:00", NA), session_close = ifelse(open, "21:00:00", NA))
  bars <- data.frame(instrument_id = "AAA", ts_utc = utc(days), close = 50)
  bars$open <- bars$high <- bars$low <- bars$close
  bars$volume <- 100
  run_with <- function(amount, run_id) {
      facts <- ledgr_facts(ledgr_facts_sessions(sessions, venue_id = "V", knowledge = "assume_effective"), ledgr_facts_equity_corporate_actions(data.frame(fact_id = "dividend-units",
          subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA", entitlement_time = utc(days[[2L]]), effective_time = utc(days[[2L]]),
          knowledge_time = utc(days[[1L]]) - 6.5 * 3600, complete = TRUE, provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = amount,
          gross_cash_validated = TRUE, recipient_identity_validated = FALSE, recipient_quantity_validated = FALSE,
          source = "ws44", stringsAsFactors = FALSE)))
      snapshot <- ledgr_snapshot_from_df(bars, data.frame(instrument_id = "AAA"), db_path = tempfile(fileext = ".duckdb"),
          facts = facts, price_basis = "split_adjusted")
      exp <- ledgr_experiment(snapshot, function(ctx, params) ctx$hold(), universe = "AAA", valuation_policy = ledgr_valuation_stale(3),
          cost_model = ledgr_cost_zero(), opening = ledgr_opening(cash = 1000, positions = c(AAA = 10), cost_basis = c(AAA = 50)))
      bt <- ledgr_run(exp, run_id = run_id)
      ledger <- as.data.frame(ledgr_results(bt, "ledger"))
      cash <- ledger[ledger$event_type == "CASHFLOW" & ledger$source == "corporate_action_cash", ]
      out <- list(equity = as.data.frame(ledgr_results(bt, "equity"))[, c("cash", "positions_value", "equity")],
          cash_ts = as.numeric(cash$ts_utc), meta = lapply(seq_len(nrow(cash)), function(i) {
              as.list(cash[i, c("source", "source_fact_id", "cash_delta", "entitled_quantity", "gross_cash_per_parent_unit",
                  "amount_policy_id", "posting_policy_id", "late_arrival", "affected_marked_exposure"), drop = FALSE])
          }), fills = nrow(ledgr_results(bt, "fills")))
      close(bt)
      ledgr_snapshot_close(snapshot)
      out
  }
  adjusted <- run_with(0.5, "dividend-adjusted")
  testthat::expect_identical(adjusted$cash_ts, as.numeric(utc(days[[2L]])))
  testthat::expect_identical(adjusted$meta[[1L]]$entitled_quantity, 10)
  testthat::expect_identical(adjusted$meta[[1L]]$gross_cash_per_parent_unit, 0.5)
  testthat::expect_identical(adjusted$meta[[1L]]$cash_delta, 5)
  testthat::expect_identical(adjusted$equity$cash, c(1000, 1005, 1005, 1005, 1005, 1005))
  testthat::expect_identical(adjusted$equity$positions_value, rep(500, 6L))
  testthat::expect_identical(adjusted$fills, 0L)
  as_traded <- run_with(1, "dividend-as-traded")
  testthat::expect_identical(as_traded$meta[[1L]]$entitled_quantity, 10)
  testthat::expect_identical(as_traded$meta[[1L]]$cash_delta, 10)
  testthat::expect_identical(as_traded$equity$cash, c(1000, 1010, 1010, 1010, 1010, 1010))
})
