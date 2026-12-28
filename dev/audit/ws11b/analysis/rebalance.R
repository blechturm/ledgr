library(dplyr, warn.conflicts = FALSE)

# Extend the existing single-refusal rotation with a retained holding and a gap-up.
day <- as.Date("2025-01-06") + 0:3
decision <- ledgr_utc("2025-01-06 16:00:00")
facts <- ledgr_facts(ledgr_facts_sessions(data.frame(session_date = day, status = "open",
  session_open = "09:00:00", session_close = "16:00:00"),
  venue_id = "DEMO", knowledge = "assume_effective"))
bar <- function(id, o, c) data.frame(instrument_id = id,
  ts_utc = as.POSIXct(day, tz = "UTC") + 16 * 3600,
  open = o, high = pmax(o, c), low = pmin(o, c), close = c, volume = 1000)
bars <- rbind(bar("AAA", 31, 31), bar("BBB", c(24, 40, 24, 24), 24), bar("CCC", 50, 50))
path <- file.path(work, "rebalance.duckdb")
s <- ledgr_snapshot_from_df(bars, facts = facts, price_basis = "split_adjusted",
                            db_path = path, snapshot_id = "rotation")
rotate <- function(ctx, params) {
  ledgr_target_rebalance(ctx, weights = params$weights, capital_base = "total_equity")
}
weights <- c(AAA = 0, BBB = 0.6, CCC = 0.4)
ex <- ledgr_experiment(s, rotate, opening = ledgr_opening(20, positions = c(AAA = 5, CCC = 2),
                        cost_basis = c(AAA = 30, CCC = 50)),
                        schedule = ledgr_schedule_dates(day[1]), cost_model = ledgr_cost_zero(),
                        risk_chain = ledgr_risk_max_weight(0.5))
bt <- ledgr_run(ex, params = list(weights = weights), run_id = "rotation")

inspect <- function(bt, s) {
  # The single-name workflow needs only one explanation call.
  one <- ledgr_run_explain(bt, "BBB", decision)
  why <- bind_rows(lapply(names(weights), function(id) ledgr_run_explain(bt, id, decision)))
  attempt <- one$execution_ts_utc
  cols <- c("instrument_id", "quantity", "target_before_risk", "target_after_risk",
            "execution_ts_utc", "execution_outcome", "execution_reason", "resulting_position")

  # Filter by the named clock for each public result.
  diagnostics <- ledgr_results(bt, "diagnostics")
  d <- filter(diagnostics, decision_ts_utc == decision | ts_utc == decision)
  rc <- ledgr_results(bt, "reconciliation") |> filter(ts_utc %in% c(decision, attempt))
  fills <- ledgr_results(bt, "fills") |> filter(ts_utc == attempt)
  postings <- ledgr_results(bt, "ledger") |> filter(ts_utc == attempt, !is.na(position_delta))
  equity <- ledgr_results(bt, "equity") |> filter(ts_utc %in% c(decision, dplyr::first(ts_utc[ts_utc > attempt])))
  sizing <- summary(bt, what = "sizing")
  completion <- summary(bt, what = "completion")
  settings <- ledgr_run_info(s, bt$run_id)$params
  cat("Weights are recorded strategy settings in this case:\n")
  print(settings$weights)

  cat("Single name:\n")
  print(as.data.frame(one[cols]), row.names = FALSE)
  cat("Portfolio:\n")
  print(as.data.frame(why[cols]), row.names = FALSE)
  cat("Diagnostic fields by stage:\n")
  print(as.data.frame(select(d, diagnostic_seq, instrument_id, stage, reason_code,
          ts_utc, execution_ts_utc, target_before_risk, target_after_risk, target, quantity,
          price, position_before, position_after, event_seq)), row.names = FALSE)
  sizes <- filter(d, stage == "sizing") |>
    transmute(instrument_id, requested = target_before_risk, pre_floor = target,
              rounded = quantity, sizing_close = price)
  tries <- filter(d, stage == "execution") |>
    transmute(instrument_id, execution_ts_utc, reason_code,
              intended_delta = target_after_risk - position_before, price,
              gross_value_at_resolved_price = abs(intended_delta) * price)
  print(as.data.frame(sizes), row.names = FALSE)
  print(as.data.frame(tries), row.names = FALSE)
  cat("Reconciliation, actual fills, ledger cash/position effects and equity:\n")
  print(as.data.frame(rc), row.names = FALSE)
  print(as.data.frame(select(fills, ts_utc, instrument_id, side, qty, price, fee)), row.names = FALSE)
  print(as.data.frame(select(postings, ts_utc, instrument_id, cash_delta, position_delta)), row.names = FALSE)
  print(as.data.frame(equity), row.names = FALSE)
  print(sizing)
  cat("Insufficient cash refusals:", completion$insufficient_cash_count, "\n")

  stopifnot(identical(settings$weights, weights), one$execution_reason == "insufficient_cash",
            completion$insufficient_cash_count == 1,
            isTRUE(all.equal(sizes$requested, c(0, 165 / 24, 110 / 50))),
            identical(sizes$requested, sizes$pre_floor),
            isTRUE(all.equal(sizes$rounded, c(0, 6, 2))),
            isTRUE(all.equal(tries$gross_value_at_resolved_price, c((137.5 / 24) * 40, 155))),
            isTRUE(all.equal(why$quantity, c(5, 0, 2))),
            isTRUE(all.equal(why$target_before_risk, c(0, 6, 2))),
            isTRUE(all.equal(why$target_after_risk, c(0, 137.5 / 24, 2))),
            isTRUE(all.equal(why$resulting_position, c(0, 0, 2))),
            identical(fills$instrument_id, "AAA"), fills$qty == 5,
            isTRUE(all.equal(equity$cash, c(20, 175))),
            isTRUE(all.equal(equity$equity, c(275, 275))))
  list(why = as.data.frame(why), d = as.data.frame(d), rc = as.data.frame(rc),
       fills = as.data.frame(fills), postings = as.data.frame(postings),
       equity = as.data.frame(equity), sizing = sizing, completion = completion, settings = settings)
}

live <- inspect(bt, s)
close(bt)
ledgr_snapshot_close(s)
s <- ledgr_snapshot_open(path, "rotation", verify = TRUE)
bt <- ledgr_run_open(s, "rotation")
reopened <- NULL
invisible(capture.output(reopened <- inspect(bt, s)))
stopifnot(identical(live, reopened))
cat("Public historical tables matched after close and reopening.\n")
close(bt)
ledgr_snapshot_close(s)
