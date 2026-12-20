# At reconstitution, keep the old shares or sell and reallocate to members?
library(ledgr)
library(dplyr)

rebalance_members <- function(ctx, params) {
  weights <- ledgr_weight_equal(ctx$universe[ctx$buyable])
  ledgr_target_rebalance(
    ctx, weights = weights, index_leavers = params$leavers,
    capital_base = "remaining_equity", invest_fraction = 0.8
  )
}

# AAA leaves on Wednesday but keeps trading. On Friday its price halves.
days <- as.Date("2020-01-06") + 0:4
bars <- tibble(
  ts_utc = rep(days, 2), instrument_id = rep(c("AAA", "BBB"), each = 5),
  open = c(100, 100, 100, 100, 50, rep(100, 5)),
  high = open, low = open, close = open, volume = 10000
)
membership <- ledgr_facts_membership_snapshots(
  tibble(
    effective_from = ledgr_utc(c("2020-01-06", "2020-01-08")),
    knowledge_time = ledgr_utc(c("2020-01-03", "2020-01-07")),
    members = list(c("AAA", "BBB"), "BBB")
  ),
  universe_id = "index", complete = TRUE
)
sessions <- ledgr_facts_sessions(
  tibble(
    session_date = days, status = "open", session_open = "09:30:00",
    session_close = "16:00:00", knowledge_time = ledgr_utc("2020-01-03")
  ),
  venue_id = "DEMO", timezone = "UTC"
)
store <- ledgr_temp_store()
snapshot <- ledgr_snapshot_from_df(
  bars, facts = ledgr_facts(sessions, membership), price_basis = "split_adjusted",
  snapshot_id = "index-week", db_path = store
)
experiment <- ledgr_experiment(
  snapshot, rebalance_members, universe = ledgr_universe_members("index"),
  schedule = ledgr_schedule_dates(days[c(1, 3)]),
  opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero()
)
for (policy in c("keep", "sell")) {
  run <- ledgr_run(experiment, params = list(leavers = policy), run_id = policy)
  close(run)
}
ledgr_snapshot_close(snapshot)

# Reopen both runs and compare their Wednesday decisions and Thursday fills.
snapshot <- ledgr_snapshot_open(store, "index-week", verify = TRUE)
review <- function(policy) {
  run <- ledgr_run_open(snapshot, policy)
  on.exit(close(run))
  availability <- ledgr_results(run, "availability")
  before <- filter(availability, as.Date(ts_utc, tz = "UTC") == days[2])
  fills <- ledgr_results(run, "fills") |>
    filter(as.Date(ts_utc, tz = "UTC") == days[4]) |>
    select(instrument_id, side, qty, price)
  decisions <- bind_rows(lapply(c("AAA", "BBB"), function(asset) {
    ledgr_run_explain(run, asset, ledgr_utc("2020-01-08 16:00:00"))
  }))
  decisions |>
    select(instrument_id, wed_member = member, wed_shares = quantity,
           target = target_after_risk, execution_outcome, resulting_position) |>
    left_join(select(before, instrument_id, tue_member = member), by = "instrument_id") |>
    left_join(fills, by = "instrument_id") |>
    mutate(policy = policy, friday_equity = tail(ledgr_results(run, "equity")$equity, 1)) |>
    select(policy, instrument_id, tue_member, wed_member, wed_shares, target,
           execution_outcome, side, qty, price, resulting_position, friday_equity)
}
evidence <- bind_rows(review("keep"), review("sell"))
ledgr_snapshot_close(snapshot)
write.csv(evidence, file.path(output_dir, "portfolio.csv"), row.names = FALSE)
