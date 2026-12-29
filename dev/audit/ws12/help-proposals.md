# Proposed package help and article index

For the lead and help owners. Retain the current guides until these
tasks work on the installed routes. The examples below use only the
installed package. They can run separately after `library(ledgr)`.

## When results surprise you

Use the first four rows in `?ledgr` and all seven on the article index.
Keep the links to the existing vignette IDs.

| Question | First read | Follow the evidence |
| --- | --- | --- |
| Why didn't I buy? | `summary(bt, what = "completion")`, then `ledgr_run_explain(bt, id)` with the instrument ID | [Reading a Run](metrics-and-accounting.qmd) distinguishes an unchanged target, a refusal and a missing attempt. |
| Is the signal ready? | `ledgr_pulse_snapshot(study, ts_utc = day)` for a declared-session study, then `ledgr_history_frame()` on that pulse | [Indicators](indicators.qmd) and `?ledgr_history_frame`. Check the cutoff and included observations. |
| Why did the run stop early? | `summary(bt, what = "completion")`, then `summary(bt, what = "valuation")` | [Reading a Run](metrics-and-accounting.qmd) and `?ledgr_run_info`. Check achieved dates and the stop reason before comparing returns. |
| Why can't I explain a run in this copy? | `ledgr_run_list(snapshot)` and `ledgr_run_info(snapshot, run_id)` | [Experiment Store](experiment-store.qmd). Check the bound source before trying another snapshot. |
| Why was cash short? | `ledgr_results(bt, "reconciliation")` and the attempts at the same decision | [Why a Target Can Differ from a Fill](execution-semantics.qmd). Look for a failed sale too. |
| Where is this fold's test? | `wf$candidate_comparison` for the session and fold | [Held-out results](walk-forward.qmd). Check score state before opening the returned test ID. |
| Why did my rerun differ? | `ledgr_run_strategy(snapshot, run_id, trust = FALSE)` and `ledgr_run_preparation(snapshot, run_id)` | [Reproducibility](reproducibility.qmd). Compare inputs and providers before attributing a difference to the rule. |

## Proposed reference wording

- **`?ledgr_run_explain`**. “At decision time, `quantity` is the holding
  before trading. The targets are desired holdings before and after risk
  checks. `resulting_position` gives the holding after the outcome. For
  executed units and prices see the fills for this run, instrument and
  attempt time. A refusal has no corresponding fill.

  To see every field of a returned explanation `x`, use
  `tibble::as_tibble(x)`. This works for a single decision too.
  Use `names(x)` for the field names. Converting a filtered result
  keeps only the rows and columns you retained. To start again with
  the instrument's history, omit the decision time when calling
  `ledgr_run_explain()`.”

  LDG-3465 owns the help edit. The candidate already describes the
  four forms and the offline route. For the accepted reason correction,
  retain exact codes and add the following distinction.

  “`execution_reason` gives the primary reason. `execution_reasons`
  keeps the full combination, with codes separated by `|`. A history
  shows the full combination on each row. When the history exceeds
  eight rows, the counts cover the entire result. The tally includes
  the stored combinations beside the outcomes. Plain fills and the
  default `no_action` appear as counts alone. A missing attempt time
  can mean an unchanged target or no opportunity to trade. Read the
  outcome and reason together.”
- **`?ledgr_results`**. “An execution row's `position_before` is a
  holding. A fill's `qty` is a traded amount. An attempted price alone
  doesn't establish a fill. `cash_before` on a reconciliation row is a
  decision balance. Joining several attempts to that row repeats the
  balance. Don't sum it or assume it equals the cash available at every
  step.” Retain the documented marker keys and the recording-pulse rule.
- **`?ledgr_indicator_dev`**. “Use this window to test a calculation on
  observed bars for one instrument. For a strategy's session-aligned view
  at a cutoff, use an experiment pulse and `ledgr_history_frame()`.”
- **`?ledgr_pulse_snapshot`**. “If the question involves missing sessions,
  use the experiment form. A snapshot with an explicit instrument vector
  can show the current feature but doesn't provide experiment-bound
  history.” Keep the synthetic inspection cash warning.

## Worked offline examples

### Which two closes were available? · `?ledgr_history_frame`

A fourth observation is in the snapshot. At the third close the
two-session window must contain 11 and 12.

```r
days <- as.Date("2025-01-06") + 0:3
sessions <- data.frame(
  session_date = days, status = "open",
  session_open = "14:30:00", session_close = "21:00:00"
)
prices <- data.frame(
  instrument_id = "AAA",
  ts_utc = as.POSIXct(paste(days, "21:00:00"), tz = "UTC"),
  open = 10:13, high = 10:13, low = 10:13, close = 10:13
)
s <- ledgr_snapshot_from_df(
  prices, snapshot_id = "cutoff",
  facts = ledgr_facts(ledgr_facts_sessions(
    sessions, venue_id = "XTST", knowledge = "assume_effective"
  )),
  price_basis = "split_adjusted"
)
study <- ledgr_experiment(
  s, function(ctx, params) ctx$hold(),
  opening = ledgr_opening(100), cost_model = ledgr_cost_zero()
)
pulse <- ledgr_pulse_snapshot(study, ts_utc = days[3])
window <- ledgr_history_frame(pulse, bar = "close", lookback = 2)
window
stopifnot(all(window$AAA == c(11, 12)), nrow(window) == 2)
close(pulse)
close(s)
```

### How do I inspect a pre-specified setting? · `?ledgr_sweep`

Locate two shares by value in the full sweep and inspect the resulting
fill. This makes no claim about which setting is best.

```r
prices <- subset(ledgr_demo_bars, instrument_id == "DEMO_02" &
                   ts_utc <= ledgr_utc("2018-03-01"))
s <- ledgr_snapshot_from_df(prices, snapshot_id = "test_period")
rule <- function(ctx, params) c(DEMO_02 = params$qty)
study <- ledgr_experiment(s, rule, opening = ledgr_opening(1000),
                          cost_model = ledgr_cost_zero())
sw <- ledgr_sweep(study, ledgr_strategy_grid(qty = c(1, 2)))
sw
units <- vapply(sw$params, function(p) p$qty, numeric(1))
row <- which(units == 2 & sw$status == "DONE")
stopifnot(length(row) == 1)
choice <- ledgr_candidate(sw, row)
bt <- ledgr_promote(study, choice, run_id = "two_shares",
                    note = "Inspect the pre-specified two-share case.")
fills <- ledgr_run_fills(bt)
fills[c("instrument_id", "ts_utc", "qty")]
stopifnot(nrow(fills) == 1, fills$qty == 2)
close(bt)
close(s)
```

### Which trades belong to the test? · `?ledgr_walk_forward`

Select on January alone. The following test covers February. Read the
chosen quantity from the saved test run. No score for an unselected
alternative should be inferred.

```r
prices <- subset(ledgr_demo_bars, instrument_id == "DEMO_02" &
                   ts_utc <= ledgr_utc("2018-03-01"))
s <- ledgr_snapshot_from_df(prices, snapshot_id = "test_period")
rule <- function(ctx, params) c(DEMO_02 = params$qty)
study <- ledgr_experiment(s, rule, opening = ledgr_opening(1000),
                          cost_model = ledgr_cost_zero())
folds <- ledgr_folds_rolling(
  start = "2018-01-01", end = "2018-03-01",
  train_window = "1 month", test_window = "1 month"
)
wf <- ledgr_walk_forward(
  study, ledgr_strategy_grid(qty = c(1, 2)), folds,
  selection_rule = ledgr_rule_argmax("annualized_return")
)
rows <- wf$candidate_comparison
picked <- rows[rows$fold_seq == 1 & rows$selected, ]
stopifnot(nrow(picked) == 1, !is.na(picked$test_run_id))
test <- ledgr_run_open(s, picked$test_run_id)
summary(test, what = "completion")
ledgr_run_info(s, picked$test_run_id)$params
ledgr_run_fills(test)[c("ts_utc", "qty")]
close(test)
for (run in wf$test_runs) {
  if (inherits(run, "ledgr_backtest")) close(run)
}
close(s)
```

### Can I reproduce the fill? · `?ledgr_run_strategy`

Verify the intended snapshot and restore the original dependencies,
features, opening state, schedule, costs, risk assumptions and seed where
applicable. This tiny rule uses no features or random draws. Only enable
trust for reviewed code and dependencies.

```r
bars <- subset(ledgr_demo_bars, instrument_id == "DEMO_02")
s <- ledgr_snapshot_from_df(head(bars, 4), snapshot_id = "tiny")
rule <- function(ctx, params) c(DEMO_02 = params$qty)
study <- function(f, schedule = NULL) {
  ledgr_experiment(
    s, f, opening = ledgr_opening(1000), cost_model = ledgr_cost_zero(),
    schedule = schedule
  )
}
id <- "one"
a <- ledgr_run(study(rule), list(qty = 2), run_id = id)
print(ledgr_run_strategy(s, id, trust = FALSE))
# Only recover code you trust. Here you wrote the entire example.
saved <- ledgr_run_strategy(s, id, trust = TRUE)
b <- ledgr_run(
  study(saved$strategy_function, saved$strategy_schedule),
  params = saved$strategy_params, run_id = "two"
)
f <- ledgr_run_fills(a)
g <- ledgr_run_fills(b)
stopifnot(nrow(f) == 1, nrow(g) == 1, f$qty == 2, g$qty == 2,
          identical(f$price, g$price), identical(f$ts_utc, g$ts_utc))
close(b)
close(a)
close(s)
```
