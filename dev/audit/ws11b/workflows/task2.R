# Task 2: validate a custom indicator against an independent calculation.
# Fixtures: research_ux/indicator.R (three-session median across a missing session,
# with and without carry) and research_ux/technical.R (two TTR Bollinger outputs).
# Also WS11a question A (aligned indicator histories) and B (actual indicator inputs).
source(file.path(dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)))), "common.R"))
wf_open_log("task2")

# ---- Part A: custom median across a missing session ---------------------------
dates <- as.Date("2024-01-01") + 0:9
sessions <- data.frame(session_date = dates, status = "open",
                       session_open = "09:00:00", session_close = "16:00:00")
calendar <- ledgr_facts_sessions(sessions, venue_id = "DEMO", timezone = "UTC",
                                 knowledge = "assume_effective")
observed <- c(1:3, 5:10)
closes <- c(10, 12, 14, 20, 18, 16, 11, 9, 8)
bars <- data.frame(instrument_id = "ABC",
                   ts_utc = as.POSIXct(paste(dates[observed], "16:00:00"), tz = "UTC"),
                   open = closes + 1, high = closes + 1, low = closes,
                   close = closes, volume = 100)
store <- wf_store("task2")
snapshot <- ledgr_snapshot_from_df(bars, facts = ledgr_facts(calendar), snapshot_id = "median",
                                   db_path = store, price_basis = "split_adjusted")
median_3 <- ledgr_indicator(
  "median_3", fn = function(window) stats::median(window$close),
  requires_bars = 3L, history_class = "bounded", required_fields = "close"
)
strategy <- function(ctx, params) {
  passes <- ctx$median_3 >= 15
  selected <- ledgr_selection(ctx, where = passes, missing = "exclude")
  ledgr_target_quantity(selected, ctx, qty = 2)
}

# Independent calculation: the three most recent sessions on the venue grid.
# Without carry a session without a print is NA and poisons any window that holds it.
grid_close <- rep(NA_real_, length(dates)); grid_close[observed] <- closes
indep_nocarry <- vapply(seq_along(dates), function(i) {
  if (i < 3L) return(NA_real_)
  w <- grid_close[(i - 2L):i]
  if (anyNA(w)) NA_real_ else stats::median(w)
}, numeric(1))
carried <- grid_close; for (i in seq_along(carried)) if (is.na(carried[i]) && i > 1L) carried[i] <- carried[i - 1L]
indep_carry <- vapply(seq_along(dates), function(i) if (i < 3L) NA_real_ else stats::median(carried[(i - 2L):i]), numeric(1))

validate_policy <- function(policy, label, independent) {
  exp <- ledgr_experiment(snapshot, strategy, features = list(median_3), universe = "ABC",
                          opening = ledgr_opening(cash = 1000), timing_model = ledgr_timing_next_open(),
                          history_policy = policy, cost_model = ledgr_cost_zero())
  pulse <- ledgr_pulse_snapshot(exp, ts_utc = dates[10])
  on.exit(close(pulse), add = TRUE)
  med <- ledgr_history_frame(pulse, feature = "median_3", lookback = Inf,
                             min_observations = 0, layout = "long")
  cls <- ledgr_history_frame(pulse, bar = "close", lookback = Inf,
                             min_observations = 0, layout = "long")
  cmp <- tibble::tibble(day = as.Date(med$ts_utc, tz = "UTC"),
                        observed_close = cls$observed, treated_close = cls$value,
                        input_carried = med$input_carried, ledgr = med$value,
                        independent = independent, missing_reason = med$missing_reason)
  show(paste0("policy ", label, ": ledgr vs independent median"), cmp)
  check(paste0(label, ": ledgr median equals independent calculation on all 10 sessions (NA-aware)"),
        isTRUE(all.equal(cmp$ledgr, cmp$independent)))
  run <- ledgr_run(exp, run_id = paste0("median_", label))
  on.exit(close(run), add = TRUE)
  why <- ledgr_run_explain(run, "ABC")
  show(paste0(label, ": decisions (compact print)"), why, width = 80L)
  # Consistency: target 2 exactly where the validated median is >= 15.
  rule <- !is.na(cmp$ledgr) & cmp$ledgr >= 15
  tgt <- why$target_after_risk[match(as.Date(why$ts_utc, tz = "UTC"), cmp$day)]
  dec_days <- as.Date(why$ts_utc, tz = "UTC")
  implied <- ifelse(rule[match(dec_days, cmp$day)], 2, 0)
  check(paste0(label, ": recorded targets agree with the validated median rule"),
        isTRUE(all.equal(why$target_after_risk, implied)))
  prep <- ledgr_run_preparation(snapshot, run$run_id)
  show(paste0(label, ": ledgr_run_preparation"), prep |> select(feature_id, kind, history_class, input_carry, requires_bars, provider_attested))
  invisible(cmp)
}
validate_policy(ledgr_history_policy(price_carry = NULL), "no_carry", indep_nocarry)
validate_policy(ledgr_history_policy(), "default_carry", indep_carry)

# Development tool on the same day (day 5) as the spike.
dev <- ledgr_indicator_dev(snapshot, "ABC", bars$ts_utc[4], lookback = 3L)
note("ledgr_indicator_dev test on day 5: ", dev$test(function(window) stats::median(window$close)),
     " (independent with carry: ", indep_carry[5], "; no carry: ", indep_nocarry[5], ")")
close(dev)
ledgr_snapshot_close(snapshot)

# ---- Part B: two TTR outputs aligned with closes (WS11a question A) ----------
if (requireNamespace("TTR", quietly = TRUE)) {
  demo <- head(subset(ledgr_demo_bars, instrument_id == "DEMO_01"), 65L)
  snap_b <- ledgr_snapshot_from_df(demo, snapshot_id = "bands", db_path = wf_store("task2b"))
  bands <- ledgr_ind_ttr_outputs("BBands", input = "close", outputs = c("dn", "up"), n = 20)
  ids <- ledgr_feature_id(bands)
  show("feature ids of the two-output bundle", ids)
  strat_b <- function(ctx, params) {
    targets <- ctx$flat()
    above <- is.finite(ctx$bbands_up) & ctx$close > ctx$bbands_up
    targets[above] <- 1
    targets
  }
  exp_b <- ledgr_experiment(snap_b, strat_b, features = ledgr_feature_map(bands),
                            opening = ledgr_opening(cash = 10000), cost_model = ledgr_cost_zero())
  ctx <- ledgr_pulse_snapshot(exp_b, ts_utc = max(demo$ts_utc))
  attempt("history_frame with two features in one call",
          ledgr_history_frame(ctx, feature = ids, lookback = Inf, min_observations = 0))
  attempt("history_frame default min_observations for a warm-up feature (lookback = Inf)",
          ncol(ledgr_history_frame(ctx, feature = ids[[2]], lookback = Inf)))
  cl <- ledgr_history_frame(ctx, bar = "close", lookback = Inf, layout = "long", min_observations = 0)
  series <- lapply(ids, function(id) ledgr_history_frame(ctx, feature = id, lookback = Inf,
                                                          layout = "long", min_observations = 0))
  # Ordinary stacking: does bind_rows of two long frames stay usable?
  stacked <- attempt("bind_rows of two long feature frames, then print", {
    x <- dplyr::bind_rows(series); print(head(x, 3)); x })
  note("class after bind_rows: ", paste(class(stacked), collapse = ", "))
  attempt("mutate on a long frame, then print", print(head(dplyr::mutate(cl, z = value * 2), 3)))
  attempt("rename on a long frame, then print", print(head(dplyr::rename(cl, close = value), 3)))
  # The working recipe: tibble first, then join.
  tidy <- tibble::as_tibble(cl) |> select(ts_utc, close = value)
  for (k in seq_along(ids)) {
    tidy <- tidy |> left_join(tibble::as_tibble(series[[k]]) |> select(ts_utc, !!ids[[k]] := value), by = "ts_utc")
  }
  ref <- TTR::BBands(tidy$close, n = 20)
  tidy$ttr_dn <- ref[, "dn"]; tidy$ttr_up <- ref[, "up"]
  show("aligned closes, ledgr bands and TTR bands (head 22)", head(tidy, 22))
  check("ledgr lower band equals TTR across 65 closes incl. 19 warm-up NAs",
        isTRUE(all.equal(tidy$bbands_dn, tidy$ttr_dn, tolerance = 1e-10)))
  check("ledgr upper band equals TTR", isTRUE(all.equal(tidy$bbands_up, tidy$ttr_up, tolerance = 1e-10)))
  check("warm-up rows retained (19 leading NA)", sum(is.na(tidy$bbands_up)) == 19L)
  close(ctx)
  bt <- ledgr_run(exp_b, run_id = "bands")
  prep <- ledgr_run_preparation(snap_b, "bands")
  show("ledgr_run_preparation for the TTR run", prep |> select(feature_id, kind, output, provider_version, provider_attested))
  info <- ledgr_run_info(snap_b, "bands")
  show("ledgr_run_info dependency_versions", info$dependency_versions)
  close(bt)
  ledgr_snapshot_close(snap_b)
}
note("done")
close(wf_log)
