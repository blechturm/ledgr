# Task 3: explain how a rebalance produced the resulting positions.
# Fixture: research_ux/portfolio.R extended per ws11_research_exercise.md (weights,
# invest fraction 0.98, whole shares, 5 bp notional fee, spare cash, an existing
# holding that leaves). Agent C2 owns the multi-instrument detail; this probe
# records the task-level route and where reconstruction is needed.
source(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)))), "common.R"))
wf_open_log("task3")

days <- as.Date("2020-01-06") + c(0:4, 7:9)
px <- list(AAA = c(100, 101, 102, 103, 104, 105, 104, 103),
           BBB = c(50, 50.5, 51, 52, 52.5, 53, 53.5, 54),
           CCC = c(20, 20.2, 20.4, 20.9, 21.1, 21.3, 21.5, 21.7))
bars <- bind_rows(lapply(names(px), function(id) tibble(
  ts_utc = days, instrument_id = id, open = px[[id]] * 1.002, high = px[[id]] * 1.01,
  low = px[[id]] * 0.99, close = px[[id]], volume = 1e5)))
civil <- seq(min(days), max(days), by = "day")
is_open <- civil %in% days
sessions <- ledgr_facts_sessions(
  tibble(session_date = civil, status = ifelse(is_open, "open", "closed"),
         session_open = ifelse(is_open, "09:30:00", NA_character_),
         session_close = ifelse(is_open, "16:00:00", NA_character_),
         knowledge_time = ledgr_utc("2020-01-03")),
  venue_id = "DEMO", timezone = "UTC")
bars$ts_utc <- as.POSIXct(paste(bars$ts_utc, "16:00:00"), tz = "UTC")
store <- wf_store("task3")
snapshot <- ledgr_snapshot_from_df(bars, facts = ledgr_facts(sessions), price_basis = "split_adjusted",
                                   snapshot_id = "rotation", db_path = store)
rotate <- function(ctx, params) {
  w <- if (ledgr_utc(ctx$ts_utc) < ledgr_utc("2020-01-09")) c(AAA = 0.5, BBB = 0.5) else c(BBB = 0.6, CCC = 0.4)
  list(targets = ledgr_target_rebalance(ctx, weights = w, capital_base = "remaining_equity",
                                        invest_fraction = 0.98),
       intent_reason = paste0("rotate:", paste(names(w), w, sep = "=", collapse = ",")))
}
exp <- ledgr_experiment(snapshot, rotate, universe = c("AAA", "BBB", "CCC"),
                        schedule = ledgr_schedule_dates(days[c(1, 4)]),
                        opening = ledgr_opening(cash = 10000),
                        cost_model = ledgr_cost_notional_bps_fee(5))
bt <- ledgr_run(exp, run_id = "rotation")
show("print(bt) at 80 columns", bt, width = 80L)
s <- summary(bt)
show("summary(bt, what = 'sizing')", summary(bt, what = "sizing"))

# The rebalance to explain: the second scheduled decision.
t_dec <- as.POSIXct(paste(days[4], "16:00:00"), tz = "UTC")

# 1. Per-instrument explanation, bound across instruments (ordinary R).
why <- bind_rows(lapply(c("AAA", "BBB", "CCC"), function(id) ledgr_run_explain(bt, id, t_dec)))
note("class after bind_rows of three explanations: ", paste(class(why), collapse = ", "))
show("explanations at the rebalance (selected columns)",
     tibble::as_tibble(why) |> select(instrument_id, quantity, target_before_risk, target_after_risk,
                                      intent_reason, execution_ts_utc, execution_outcome, resulting_position))

# 2. Where are weights, sizing closes and rounding?  Diagnostics hold them.
diag <- ledgr_results(bt, "diagnostics")
show("diagnostics column names", names(diag))
at_dec <- tibble::as_tibble(diag) |> filter(ts_utc == t_dec | decision_ts_utc == t_dec)
show("diagnostic rows at the rebalance (stage, reason, instrument)",
     at_dec |> select(diagnostic_seq, stage, reason_code, instrument_id, any_of(c("price", "qty", "quantity"))), width = 120L)
note("rows at the rebalance with a non-NULL detail record: ", sum(lengths(at_dec$detail) > 0))
show("sizing rows: every scalar column",
     as.data.frame(at_dec |> filter(stage == "sizing") |> select(-detail, -feature_identity, -reasons)), width = 160L)
show("decision and execution rows: every scalar column",
     as.data.frame(at_dec |> filter(stage %in% c("decision", "execution"), instrument_id != "") |>
                     select(-detail, -feature_identity, -reasons, -run_id)), width = 160L)

# 3. Cash and exposure at the decision: reconciliation joined by decision time.
rec <- ledgr_results(bt, "reconciliation")
show("reconciliation column names", names(rec))
show("reconciliation at the decision time", tibble::as_tibble(rec) |> filter(ts_utc == t_dec))

# 4. Fills at the next open, fees and resulting positions / cash.
fills <- ledgr_results(bt, "fills")
show("fills at the attempt time", fills |> filter(ts_utc %in% why$execution_ts_utc))
eq <- ledgr_results(bt, "equity")
show("equity rows around the rebalance", eq |> filter(ts_utc >= t_dec - 86400, ts_utc <= t_dec + 2 * 86400))

# 5. Independent sizing check: floor(w * 0.98 * remaining_equity / close).
pos_before <- setNames(why$quantity, why$instrument_id)
closes_dec <- c(AAA = px$AAA[4], BBB = px$BBB[4], CCC = px$CCC[4])
eq_dec <- eq$equity[eq$ts_utc == t_dec]
w <- c(AAA = 0, BBB = 0.6, CCC = 0.4)
independent <- floor(w * 0.98 * eq_dec / closes_dec)
show("author calculation: floor(w * 0.98 * equity_at_decision / close)",
     tibble(instrument_id = names(w), weight = w, close = closes_dec, held_before = pos_before[names(w)],
            independent_target = independent, recorded_target = why$target_after_risk[match(names(w), why$instrument_id)]))
check("recorded targets equal the independent sizing", isTRUE(all.equal(unname(independent),
  why$target_after_risk[match(names(w), why$instrument_id)])))

# 6. Reopened: same reads on the closed store.
close(bt)
ledgr_snapshot_close(snapshot)
snap2 <- ledgr_snapshot_open(store, "rotation")
bt2 <- ledgr_run_open(snap2, "rotation")
why2 <- bind_rows(lapply(c("AAA", "BBB", "CCC"), function(id) ledgr_run_explain(bt2, id, t_dec)))
check("reopened explanations equal live", identical(why2$target_after_risk, why$target_after_risk) &&
        identical(why2$resulting_position, why$resulting_position))
close(bt2)
ledgr_snapshot_close(snap2)
note("done")
close(wf_log)
