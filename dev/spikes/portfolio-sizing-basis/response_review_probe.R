# Stage 4 spot checks. Run from the checkout root with an installed ledgr
# on the R library path. Synthetic books and temporary stores only.
src <- "dev/spikes/portfolio-sizing-basis/probe.R"
e <- new.env()
forms <- parse(src)
for (i in seq_len(length(forms) - 1L)) eval(forms[[i]], e)

apply_zero_base <- function(ctx, params) {
  ledgr_target_adjust(ctx, weights = c(BBB = 1), add_value = c(DDD = 5600),
                      capital_base = "remaining_equity")
}

run <- function() {
  book <- e$make_book("rotation")
  on.exit(ledgr_snapshot_close(book$snapshot))
  exp <- ledgr_experiment(
    book$snapshot, apply_zero_base, opening = book$opening,
    features = list(ledgr_ind_returns(5L)),
    cost_model = ledgr_cost_zero(), schedule = ledgr_schedule_month_start()
  )
  t <- ledgr_utc("2024-02-01 16:00:00")
  pulse <- ledgr_pulse_snapshot(exp, ts_utc = t)
  second <- ledgr_pulse_snapshot(exp, ts_utc = t)
  lookup <- unclass(pulse)[[".pulse_lookup"]]
  lookup2 <- unclass(second)[[".pulse_lookup"]]
  stopifnot(is.environment(lookup), is.environment(lookup2), !identical(lookup, lookup2))
  cat("Two independent inspection contexts at the same time: distinct lookup environments.\n")

  target <- apply_zero_base(pulse, list())
  sizing <- attr(target, "sizing", exact = TRUE)
  print(sizing)
  print(target)
  stopifnot(sizing$equity == 10000, sizing$preserved_value == 4400,
    sizing$addition_value == 5600, sizing$capital_base_value == 0,
    pulse$position[["BBB"]] == 30, target[["BBB"]] == 0, target[["DDD"]] == 56)
  bt <- ledgr_run(exp)
  on.exit(close(bt), add = TRUE, after = FALSE)
  fills <- ledgr_results(bt, "fills")
  print(fills[, c("instrument_id", "side", "qty")])
  stopifnot(any(fills$instrument_id == "BBB" & fills$side == "SELL" & fills$qty == 30))

  zero_fraction <- ledgr_target_adjust(pulse, weights = c(BBB = 1), invest_fraction = 0)
  explicit_exit <- ledgr_target_adjust(pulse, weights = c(BBB = 0))
  zero_basis_without_additions <- ledgr_target_adjust(
    ledgr_pulse_snapshot(
      book$snapshot, universe = pulse$universe, ts_utc = t,
      cash = 0, positions = c(AAA = 100)
    ),
    weights = c(BBB = 1), capital_base = "remaining_equity"
  )
  stopifnot(zero_fraction[["BBB"]] == 0, explicit_exit[["BBB"]] == 0,
    attr(zero_basis_without_additions, "sizing", exact = TRUE)$capital_base_value == 0,
    zero_basis_without_additions[["AAA"]] == 100, zero_basis_without_additions[["BBB"]] == 0)
  cat("Zero fraction also reaches zero quantities, while no-addition zero base on an all-AAA book keeps AAA and cannot size the unheld BBB.\n")

  returns <- ledgr_history_matrix(pulse, feature = "return_5", lookback = 3L)
  ids <- colnames(returns)
  stopifnot(length(ids) == 5L, inherits(returns, "ledgr_history_matrix"))
  relabeled <- returns
  colnames(relabeled) <- rev(ids)
  err_class <- tryCatch({
    ledgr_align_weights(rep(1 / length(ids), length(ids)), relabeled)
    "accepted"
  }, error = function(err) class(err)[[1L]])
  cat("Relabeled result has native class:", inherits(relabeled, "ledgr_history_matrix"),
    "; alignment result:", err_class, "\n")
  stopifnot(err_class != "accepted")
}

run()
cat("WS10_RESPONSE_PROBE_OK\n")
