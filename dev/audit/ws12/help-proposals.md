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
| Where is this fold's test? | `wf$test_runs` by a recorded fold name | [Held-out results](walk-forward.qmd). Check the selected row in `wf$candidate_comparison` and open its test by ID. |
| Why did my rerun differ? | `ledgr_run_strategy(snapshot, run_id, trust = FALSE)` and `ledgr_run_preparation(snapshot, run_id)` | [Reproducibility](reproducibility.qmd). Compare inputs and providers before attributing a difference to the rule. |

## Reference index for the lead

Against `c9ee62fb`, keep the five result methods under Backtests.
Neither `LEDGR_LAST_BAR_NO_FILL` nor the bare `ledgr_backtest` is
listed. The three retired readers still have **value** help topics.
Keep them beside `summary.ledgr_backtest`, without call parentheses.
Direct readers to `summary(bt, what = "completion")`, `"valuation"`
and `"actions"`. No missing topic requires a new help page.

Proposed ordering in `_pkgdown.yml`, using the existing selectors.

| Reader task | Current block to keep together |
| --- | --- |
| Define and run an experiment | Experiment Workflow through `ledgr_run` |
| Compare settings and inspect a choice | From `ledgr_feature_grid` through `ledgr_promote`. Put `ledgr_sweep_review` beside `ledgr_candidate`. Move both promotion context readers here. |
| Evaluate on later dates | From `ledgr_fold` through `print.ledgr_candidate_comparison`. Keep grid and session discovery beside reopening. |
| Investigate a run | Under Backtests lead with print, summary, the three value topics, `ledgr_run_explain`, `ledgr_results` and `ledgr_run_fills`. Keep conversion, plotting and closure with the object. |

Leave the other groups in place. Several aliases share a page, including
the grid constructors. Don't remove a public name just because it has
no separate Rd file. The [coverage check](evidence.md#integrated-preparation)
covers installed help. Check rendered grouping during the WS13 site pass.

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

  WS135 already describes the four forms and the offline route.
  Keep that text. Add only the missing field distinctions above and
  the following clarification.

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

## Edits for the owning cut

- **R/sweep.R and R/sweep-review.R.** Keep the integrated explicit
  selector and full ranking rules. In the worked sweep below, compare
  rank with the pre-specified quantity. Don't route selection through
  `top`. Link to [Compare Nearby Settings](sweeps.qmd).
- **Walk-forward help.** Retain the integrated live handle, reopened
  ID, missing slot and fold-gap qualifications. The example below
  checks the fold name and keeps the selected test ID for reopening.
  Retain the same cleanup in causal history.
- **R/indicator.R.** In register, get and list examples keep the existing
  `local()` blocks and distinct indicator IDs. Remove the private
  registry lookup and both direct deletions. Immediately after successful
  registration add `on.exit(ledgr_indicator_remove(ind$id), add = TRUE)`.
  Leave overwrite disabled. A collision must leave the existing entry
  alone. Keep each example's own lookup or listing.
- **Connection help.** Cross-link the supplied-connection form of
  `?ledgr_snapshot_list` to `?ledgr_condition_classes` and the session
  settings below. Retain the path form as the simplest inventory route.
- **Already covered.** Keep Cut 66's invalid-frame guidance in
  `?ledgr_history_frame`, Cut 67's missing-audit distinction in
  `?ledgr_run_promotion_context` and Cut 61's original calendar checks in
  `?ledgr_run_open`.

### Why did ledgr refuse my DuckDB connection?

If you only need an inventory, pass the store path to
`ledgr_snapshot_list()`. If you supply an open connection and see
`ledgr_duckdb_setting_unsupported`, read the named setting and value.
Sort direction, missing-value order and text comparisons can change
which records a query returns. On a connection you control, use
these settings for that session if suitable for its other queries.

```sql
SET SESSION default_order = 'ASC';
SET SESSION default_null_order = 'NULLS_LAST';
SET SESSION default_collation = '';
```

Connections opened internally by ledgr already use these settings.
The connection returned to you by `ledgr_db_init()` follows the
instance settings. Leave shared defaults alone.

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
review <- ledgr_sweep_review(sw, rank_by = desc(total_return), n = 1)
first <- ledgr_candidate(review, 1L)
first
units <- vapply(sw$params, function(p) p$qty, numeric(1))
row <- which(units == 2 & sw$status == "DONE")
stopifnot(length(row) == 1)
choice <- ledgr_candidate(review, sw$candidate_id[row])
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
fold <- as.character(picked$fold_seq)
stopifnot(fold %in% names(wf$test_runs),
          inherits(wf$test_runs[[fold]], "ledgr_backtest"))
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
