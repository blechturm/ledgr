# Task 1: implement an indicator strategy and explain its first trade.
# Fixture: research_ux/analyst.R (SMA crossover on packaged demo bars), widened to
# two instruments so the reader has to find which instrument traded first.
source(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)))), "common.R"))
wf_open_log("task1")

store <- wf_store("task1")
bars <- ledgr_demo_bars |>
  filter(instrument_id %in% c("DEMO_01", "DEMO_02"),
         between(ts_utc, ledgr_utc("2019-01-01"), ledgr_utc("2019-03-29")))
snapshot <- ledgr_snapshot_from_df(bars, snapshot_id = "analyst", db_path = store)

crossover <- function(ctx, params) {
  target <- ctx$flat()
  ready <- is.finite(ctx$fast) & is.finite(ctx$slow)
  target[ready & ctx$fast > ctx$slow] <- params$qty
  target
}
features <- ledgr_feature_map(fast = ledgr_ind_sma(3L),
                              slow = ledgr_ind_sma(ledgr_param("slow_n")))
exp <- ledgr_experiment(snapshot, crossover, features = features,
                        opening = ledgr_opening(cash = 10000),
                        cost_model = ledgr_cost_zero())

# ---- Shortest public route ------------------------------------------------
bt <- ledgr_run(exp, params = list(qty = 5), feature_params = list(slow_n = 8L), run_id = "crossover")
show("print(bt) at 80 columns", bt, width = 80L)
s <- summary(bt)
check("summary(bt) assigned returns a value with metrics", is.list(s) && !is.null(s$metrics))

fills <- ledgr_results(bt, "fills")
show("fills (first rows)", head(fills, 4))
first <- fills |> arrange(ts_utc, event_seq) |> slice_head(n = 1)

why <- ledgr_run_explain(bt, first$instrument_id)
show("ledgr_run_explain(bt, instrument) compact print, 80 columns", why, width = 80L)
# The help's reverse lookup: attempts at the fill time.
at <- why$execution_ts_utc
decision <- why[!is.na(at) & at == first$ts_utc, ]
show("reverse lookup row: decision behind the first fill",
     decision |> select(ts_utc, instrument_id, quantity, target_before_risk, target_after_risk,
                        execution_ts_utc, execution_outcome, resulting_position))
check("exactly one decision row links to the first fill", nrow(decision) == 1L)
check("that decision was filled", identical(decision$execution_outcome, "filled"))
show("feature_identity on that decision (record, not values)", decision$feature_identity[[1]])
note("feature_identity_source: ", decision$feature_identity_source)

# Which indicator values triggered it?  The explanation does not carry values.
# Public route: the experiment-form pulse snapshot at the decision time.
attempt("pulse snapshot WITHOUT repeating feature_params",
        { p <- ledgr_pulse_snapshot(exp, ts_utc = decision$ts_utc); on.exit(close(p)); p$fast })
# Take the run's own settings from its documented record rather than retyping them.
run_rec <- ledgr_run_info(snapshot, bt$run_id)
pulse <- ledgr_pulse_snapshot(exp, ts_utc = decision$ts_utc, params = run_rec$params,
                              feature_params = run_rec$config$feature_params)
signal <- ledgr_pulse_features(pulse)
show("ledgr_pulse_features(pulse) at the decision", signal)
wide <- ledgr_pulse_wide(pulse)
show("ledgr_pulse_wide(pulse) column names", names(wide))
check("fast > slow for the traded instrument at the decision",
      pulse$fast[[first$instrument_id]] > pulse$slow[[first$instrument_id]])
close(pulse)

# The decision one pulse earlier: was this a crossing?
prior <- why |> filter(ts_utc < decision$ts_utc) |> slice_tail(n = 1)
if (nrow(prior) == 1L) {
  prev_pulse <- ledgr_pulse_snapshot(exp, ts_utc = prior$ts_utc, params = list(qty = 5),
                                     feature_params = list(slow_n = 8L))
  note("previous decision ", format(prior$ts_utc), ": fast=", prev_pulse$fast[[first$instrument_id]],
       " slow=", prev_pulse$slow[[first$instrument_id]], " target=", prior$target_after_risk)
  close(prev_pulse)
}

# History view: price and both averages aligned, warm-up retained.
hist_pulse <- ledgr_pulse_snapshot(exp, ts_utc = decision$ts_utc, params = list(qty = 5),
                                   feature_params = list(slow_n = 8L))
closes <- ledgr_history_frame(hist_pulse, bar = "close", lookback = 12L, layout = "long",
                              min_observations = 0)
fast_h <- ledgr_history_frame(hist_pulse, feature = "fast", lookback = 12L, layout = "long",
                              min_observations = 0)
slow_h <- ledgr_history_frame(hist_pulse, feature = "slow", lookback = 12L, layout = "long",
                              min_observations = 0)
show("history_frame long layout columns", names(closes))
aligned <- closes |> select(ts_utc, instrument_id, close = value) |>
  left_join(fast_h |> select(ts_utc, instrument_id, fast = value), by = c("ts_utc", "instrument_id")) |>
  left_join(slow_h |> select(ts_utc, instrument_id, slow = value), by = c("ts_utc", "instrument_id")) |>
  filter(instrument_id == first$instrument_id)
note("class(aligned) after select/left_join/filter: ", paste(class(aligned), collapse = ", "))
attempt("print(aligned) after ordinary dplyr select/join/filter", print(aligned))
attempt("print(select(closes, ts_utc, value)) alone", print(select(closes, ts_utc, value)))
attempt("print(filter(closes, instrument_id == 'DEMO_01')) alone", print(filter(closes, instrument_id == "DEMO_01")))
attempt("print(tibble::as_tibble(select(closes, ts_utc, value)))", print(tibble::as_tibble(select(closes, ts_utc, value))))
show("aligned via as.data.frame", as.data.frame(aligned))
close(hist_pulse)

# Alternative route the earlier spike used: diagnostics by event_seq.
diag <- ledgr_results(bt, "diagnostics")
exec_row <- diag |> filter(stage == "execution", event_seq == first$event_seq)
check("diagnostics route (stage == execution, event_seq) finds the same decision time",
      nrow(exec_row) == 1L && exec_row$decision_ts_utc == decision$ts_utc)
fills2 <- ledgr_run_fills(bt)
show("ledgr_run_fills(bt) extra columns vs ledgr_results(bt, 'fills')", setdiff(names(fills2), names(fills)))

# ---- Reopen in the same process ------------------------------------------
close(bt)
ledgr_snapshot_close(snapshot)
snap2 <- ledgr_snapshot_open(store, "analyst")
bt2 <- ledgr_run_open(snap2, "crossover")
why2 <- ledgr_run_explain(bt2, first$instrument_id)
at2 <- why2$execution_ts_utc
decision2 <- why2[!is.na(at2) & at2 == first$ts_utc, ]
check("reopened explanation gives the same decision row",
      identical(decision2$ts_utc, decision$ts_utc) &&
        identical(decision2$target_after_risk, decision$target_after_risk))
info <- ledgr_run_info(snap2, "crossover")
show("ledgr_run_info()$config$feature_params on the reopened run", info$config$feature_params)
show("ledgr_run_info()$params", info$params)
prep <- ledgr_run_preparation(snap2, "crossover")
show("ledgr_run_preparation() on the reopened run", prep |> select(feature_id, kind, params, requires_bars, stable_after))
# Without the author's experiment object, can the reader rebuild the pulse?
strat <- ledgr_run_strategy(snap2, "crossover", trust = FALSE)
show("ledgr_run_strategy(trust = FALSE) class and names", list(class = class(strat), names = names(strat)))
close(bt2)
ledgr_snapshot_close(snap2)
note("done")
close(wf_log)
