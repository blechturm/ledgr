# Follow tests/testthat/test-event-staging-and-parallel-sweeps.R:51-66
# and test-valuation-and-terminal-outcomes.R:90-128.
fixture <- function(case) {
  if (case %in% c("wide","rollback","sample")) {
    n <- if (case == "sample") 8L else 257L
    return(ledgr_snapshot_from_df(constant_bars(setNames(rep(list(rep(1,257)), n),
      sprintf("I%03d",seq_len(n))))))
  }
  if (case == "action") {
    at <- as.POSIXct("2020-01-01 16:00:00", tz = "UTC") + 86400 * 0:5
    action <- ledgr_facts_equity_corporate_actions(data.frame(fact_id = "dividend",
      subtype = "ordinary_cash_dividend", parent_instrument_id = "AAA", entitlement_time = at[4],
      effective_time = at[4], knowledge_time = at[1] - 86400, complete = TRUE,
      provenance_tier = "snapshot_bound", gross_cash_per_parent_unit = 0.5, gross_cash_validated = TRUE))
    return(availability_snapshot(list(AAA = rep(10,6)), families = list(action)))
  }
  if (case == "p1") return(availability_snapshot(list(AAA = c(10, NA, NA, 12), CLOCK = rep(1,4))))
  if (case == "p2") return(availability_snapshot(list(AAA = rep(NA_real_,4), CLOCK = rep(1,4))))
  if (case == "p3") return(ledgr_snapshot_from_df(constant_bars(list(A = rep(1,3), B = rep(1e16 - 2,3)))))
  ledgr_snapshot_from_df(constant_bars(list(A = c(10,10,12,11,15,14,18,17,20))))
}
setup <- function(s, case) {
  if (case %in% c("wide","rollback","sample"))
    return(ledgr_experiment(s, function(ctx, params) {
      k <- ctx$state$k + 1L
      targets <- ctx$flat()
      targets[] <- k %% 2L
      ledgr::ledgr_strategy_result(targets, k = k)
    }, opening = ledgr_opening(100000), portfolio_state = list(k = 0L),
    cost_model = ledgr_cost_fixed_fee(1)))
  if (case == "action") return(ledgr_experiment(s, function(ctx,params) c(AAA = 1),
    opening = ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 8)),
    cost_model = ledgr_cost_zero()))
  if (case == "p1") return(ledgr_experiment(s, function(ctx,params) ctx$hold(),
    opening = ledgr_opening(cash = 100, positions = c(AAA = 2), cost_basis = c(AAA = 10)),
    valuation_policy = ledgr_valuation_stale(0, exhausted = "refuse"), cost_model = ledgr_cost_zero()))
  if (case == "p2") return(ledgr_experiment(s, function(ctx,params) {
    target <- ctx$hold()
    if (ctx$ts_utc == "2020-01-02T16:00:00Z") target[["AAA"]] <- 2
    target
  }, opening = ledgr_opening(cash = 100), risk_chain = ledgr_risk_max_weight(0.5),
  cost_model = ledgr_cost_zero()))
  if (case == "p3") return(ledgr_experiment(s, function(ctx,params) c(A=0,B=1),
    opening = ledgr_opening(cash=1e16,positions=c(A=1),cost_basis=c(A=1)),cost_model = ledgr_cost_zero()))
  ex <- experiment(s, function(ctx,params) c(A = if (ctx$ts_utc == "2020-01-01T00:00:00Z") 200 else 2))
  if (case == "limit") ex$control$max_pulses <- 3L
  ex
}
grid <- ledgr_grid_named(only = list(strategy = list()))
retention <- ledgr_sweep_retention("completed", trades = "closed")
