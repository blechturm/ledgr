# Strategy Basics


<style>
.ledgr-diagram {
  margin: 1.25rem auto 1.5rem auto;
  text-align: center;
}
.ledgr-diagram .mermaid {
  display: inline-block;
  max-width: 760px;
  width: 100%;
}
.ledgr-diagram .node text,
.ledgr-diagram .edgeLabel {
  font-size: 18px !important;
}
</style>

This article teaches the strategy contract from the user side: what a
strategy can see, what it must return, and how to run a first backtest
without hidden lookahead. For testing a strategy on one pulse, helper
pipelines, share sizing, and strategy state, read
`vignette("strategy-authoring-tools", package = "ledgr")`.

## Prerequisites

The examples use `dplyr` for demo-data preparation. Strategy functions
use ledgr’s pulse context rather than data-frame operations. The article
assumes basic familiarity with sealed snapshots
(`vignette("data-input-and-snapshots", package = "ledgr")`); it
introduces feature IDs where the first strategy needs one.

``` r
library(ledgr)
library(dplyr)
data("ledgr_demo_bars", package = "ledgr")
```

A backtest in ledgr is a sequence of decision moments. At each pulse,
ledgr shows the strategy only what could have been known at that time.
The strategy answers with desired holdings. ledgr records the decision,
applies the fill model, and moves to the next pulse.

This matters because leakage is easy. If future information enters a
historical decision, the backtest can look profitable for the wrong
reason. ledgr’s strategy interface is built to make one common mistake
harder: your strategy receives one pulse context, not the whole future.
For the broader leakage model, including feature-construction leakage
and remaining user responsibilities, see
`vignette("leakage", package = "ledgr")`.

## The Causal Boundary

Strategy code receives one pulse context rather than a table containing
future bars. That removes one easy route to accidental look-ahead, but
it does not certify snapshot construction, feature logic, event
timestamps, universe history, or parameter selection.
`vignette("leakage", package = "ledgr")` works through the `lead(close)`
example and the broader causal review; this article stays on the
strategy contract.

With that boundary in mind, start with the simplest possible strategy.

## What Is `ctx`?

`ctx` is the **pulse context**: the information packet ledgr gives your
strategy at one decision time. It contains the current timestamp,
current bars, current features, positions, cash, equity, and small
helper functions for accessing those values. It is deliberately not the
full future dataset.

| Expression | Meaning at one pulse |
|----|----|
| `ctx$ts_utc` | current decision timestamp |
| `ctx$universe` | instruments in the run |
| `ctx$open`, `ctx$close` | current bar columns, named and aligned to `ctx$universe` |
| `ctx[[feature_id]]` | current named indicator column by active alias or engine feature ID |
| `ctx$position` | current named simulated positions |
| `ctx$buyable` | current named eligibility mask |
| `ctx$cash`, `ctx$equity` | current simulated portfolio state |
| `ctx$state` | declared typed strategy memory at this pulse |
| `ctx$flat()` | target zero positions unless changed |
| `ctx$hold()` | target current positions unless changed |

For the installed accessor reference, see `?ledgr_strategy_context`.

> [!TIP]
>
> ### One instrument or everyone
>
> Flat context columns return one named vector over the whole universe in
> one read. Index that vector only after you have singled out an
> instrument. `vignette("strategy-authoring-tools", package = "ledgr")`
> shows this pattern.


The pulse loop is the contract in motion:

<div class="ledgr-diagram ledgr-pulse-loop">

```mermaid

flowchart TB
  state_t["pulse t state<br/>bars through t<br/>positions, cash, equity"]
  ctx_node["ctx<br/>pulse-known projection"]
  strategy_node["strategy(ctx, params)"]
  target_node["target vector<br/>desired holdings"]
  fill_node["next-open fill<br/>at t + 1"]
  state_next["pulse t + 1 state<br/>ledger updated"]

  state_t --> ctx_node --> strategy_node --> target_node --> fill_node --> state_next
  state_next -. next pulse .-> state_t
```

</div>

`ctx` is the no-lookahead handoff. It gives the strategy the current
pulse projection, the strategy returns a target vector, and ledgr
handles validation, fill timing, ledger events, and the next pulse.

The two target starters have different economic meanings:

| Helper | Starts from | Economic meaning |
|----|----|----|
| `ctx$flat()` | zero positions | only hold what this pulse explicitly selects |
| `ctx$hold()` | current positions | keep existing positions unless changed |

For example, this policy starts from current holdings and only changes
the book when it sees an exit reason. Economically, it means: “keep what
I already own, unless today’s bar gives me a reason to leave.”

``` r
hold_unless_down <- function(ctx, params) {
  down <- ctx$close < ctx$open
  targets <- ctx$hold()
  targets[down] <- 0
  targets
}
```

`ctx$close < ctx$open` compares every instrument at once, in the order
of `ctx$universe`, and gives the condition a name: `down` holds one
`TRUE` or `FALSE` per instrument. Assigning through it changes exactly
the instruments where it is `TRUE`; every other instrument keeps its
current quantity.

## A Strategy That Does Nothing

The simplest economic policy is: hold cash and own no instruments.

``` r
flat_strategy <- function(ctx, params) {
  ctx$flat()
}
```

`ctx$flat()` creates a full target vector with one entry for every
instrument in the run and every value set to zero. Economically, this
means: after the next fill opportunity, hold no positions.

This is a complete ledgr strategy: useful for understanding the
contract, not for making money.

The return value is a named numeric vector. Names are instrument IDs
from `ctx$universe`, values are desired quantities. `ctx$flat()`
produces the full-universe shape with every entry at zero.

A **target vector** is the strategy’s requested holdings for the full
universe at one pulse. It is named by instrument ID, numeric, and
complete. It is not an order list, a signal table, or a partial update.
The deeper mental model is that a strategy is a **policy**, not a
sequence of orders. At each pulse, it declares a desired state: “I want
to hold this many shares of each instrument.” The engine compares that
against current holdings and fills the gap.

That distinction keeps strategies free from execution-state bookkeeping.
A target is intent: the layers after the strategy decide what is
allowed, when it executes and what it costs, as
`vignette("risk-and-cost", package = "ledgr")` explains.

> [!WARNING]
>
> ### Affordability is not automatic
>
> The target vector is intent, not a promise that every fill can execute.
> ledgr applies risk, execution and affordability after the strategy
> returns; a cash-consuming fill that the account cannot fund is rejected
> with `insufficient_cash`.
> `vignette("execution-semantics", package = "ledgr")` walks through the
> boundary.


## A First Trading Rule

Now add one small economic idea:

> If an instrument closes above its open, own one share. Otherwise own
> nothing.

This is still a teaching strategy, not investment advice. It shows how
observable data becomes a target.

``` r
buy_if_up <- function(ctx, params) {
  up <- ctx$close > ctx$open
  targets <- ctx$flat()
  targets[up] <- 1
  targets
}
```

Read it as one decision for the whole universe: start from zero for
every instrument, then set the instruments whose close is above their
open to one share.

Targets are desired quantities, not orders, signals, or portfolio
weights. A target of `1` means “after the next fill opportunity, hold
one share.” A target of `0` means “hold no shares.”

In these examples, decisions fill at the next open: a decision made at
pulse `t` fills at the next available bar. That keeps the strategy from
deciding and filling on the same close.

A rule like this reads current values directly. When a rule needs to
rank instruments or size positions from the account, the helper pipeline
in `vignette("strategy-authoring-tools", package = "ledgr")` does that
work.

> [!TIP]
>
> ### Try it
>
> Change `buy_if_up()` so it starts from `ctx$hold()` instead of
> `ctx$flat()`. Which positions would persist after a down bar, and why
> does that change the economic meaning of the strategy?


## Why `params` Exists

`params` is the run’s **strategy configuration**. Put research choices
you want to compare, store, or sweep into `params`; do not hide them in
globals or inside feature declarations. Hard-coded constants make
experiments awkward. Parameters let one economic idea run under
different assumptions.

``` r
buy_if_up_qty <- function(ctx, params) {
  up <- ctx$close > ctx$open
  targets <- ctx$flat()
  targets[up] <- params$qty
  targets
}
```

Strategies use `function(ctx, params)`. `ctx` is the pulse. `params` is
the experimenter’s chosen configuration for this run. Keeping them
separate makes the strategy easier to test, compare, and store.
`vignette("sweeps", package = "ledgr")` runs one strategy across many
`params` values.

## Remembering Between Pulses

Most strategies decide from the current pulse alone. If a strategy must
remember something between pulses, declare that memory when constructing
the experiment. A portfolio field is one scalar; an asset field is one
aligned value per instrument. The declared defaults are already present
on the first pulse, so a typo fails instead of quietly returning `NULL`.

Inside the strategy, read declared fields from `ctx$state`. Return
`ledgr_strategy_result()` to patch only the fields named after the
targets; omitted fields keep their values. A bare target changes no
strategy memory. For example, an experiment can declare
`portfolio_state = list(decisions_seen = 0L)`, then its strategy can
return
`ledgr_strategy_result(targets, decisions_seen = ctx$state$decisions_seen + 1L)`.

`vignette("strategy-authoring-tools", package = "ledgr")` builds a
strategy that uses state step by step. `?ledgr_strategy_context` states
the full typed declaration, patch, replacement, reset, axis and
fresh-attempt restart rules.

## Prepare A Small Experiment

Use two instruments from the offline demo data so the first full
backtest can run anywhere.

``` r
bars <- ledgr_demo_bars |>
  filter(
    instrument_id %in% c("DEMO_01", "DEMO_02"),
    between(
      ts_utc,
      ledgr_utc("2019-01-01"),
      ledgr_utc("2019-06-30")
    )
  )

snapshot <- ledgr_snapshot_from_df(
  bars,
  snapshot_id = "strategy_chapter_snapshot"
)

features <- list(ledgr_ind_returns(5))

ledgr_feature_id(features)
#> [1] "return_5"
```

The snapshot seals the market data. `features` declares the pulse-known
return input the strategy will read. Feature IDs are exact: a typo is an
unknown feature, not warmup.

``` r
positive_return <- function(ctx, params) {
  ret <- ctx$return_5
  if (!ledgr_passed_warmup(ret)) return(ctx$flat())
  rising <- ret > params$min_return
  targets <- ctx$flat()
  targets[rising] <- params$qty
  targets
}
```

Economically, this holds `qty` shares of every instrument whose 5-bar
return is above `min_return`, and nothing otherwise. A 5-bar return
needs five earlier closes, so for the first bars it is still `NA`. Both
instruments share one calendar, so the return is missing for all of them
at once, and `ledgr_passed_warmup()` holds nothing until every value
exists. Handle warmup explicitly like this rather than letting a missing
value slip through the assignment unseen.
`vignette("indicators", package = "ledgr")` covers warmup in full.

## The Same Rule With Named Vectors

Every strategy returns the same thing: shares per instrument. Ordinary R
vector operations are often the clearest way to build that complete
target. Here is the same rule with the candidate set named explicitly:

``` r
positive_return_helpers <- function(ctx, params) {
  rising <- ctx$return_5 > params$min_return
  selected <- ctx$universe[ctx$buyable & !is.na(rising) & rising]
  targets <- ctx$flat()
  targets[selected] <- params$qty
  targets
}
```

The flat column reads the registered 5-bar return. `ctx$buyable` limits
the candidate set and `!is.na(rising)` says what a warmup `NA` means:
not selected. The complete target starts flat, then assigns `qty` shares
to the selected IDs.

To see that both forms agree, ask each for its target on one decision
date. `ledgr_pulse_snapshot()` builds the `ctx` a strategy would receive
at one timestamp;
`vignette("strategy-authoring-tools", package = "ledgr")` covers it in
detail.

``` r
pulse <- ledgr_pulse_snapshot(
  snapshot,
  universe = c("DEMO_01", "DEMO_02"),
  ts_utc = ledgr_utc("2019-01-29"),
  features = features
)
params <- list(min_return = 0, qty = 10)

hand_built <- positive_return(pulse, params)
piped <- positive_return_helpers(pulse, params)

hand_built
#> DEMO_01 DEMO_02
#>      10      10
identical(unclass(piped), hand_built)
#> [1] TRUE

close(pulse)
```

Both forms return the same complete named vector. Use named-vector code
when it makes the rule easiest to read; use selection and weighting
helpers when the strategy ranks a cross-section or sizes from account
equity.

The pipeline has four kinds of step. A rule that ranks instruments or
sizes positions from the account swaps in the ranking and weighting
steps:

| Step | Use |
|----|----|
| a flat feature column such as `ctx$return_5` | read one registered feature as comparable scores |
| `ledgr_select_top(..., within = ctx$buyable)` | choose instruments from an explicit candidate pool |
| `ledgr_weight_equal()` | divide the allocation budget |
| `ledgr_target_rebalance(..., keep = )` | convert weights into shares using the current account context |

The weights carry only relative allocations. Rebalancing needs `ctx`
again because current equity, prices, and holdings determine the share
quantities. `vignette("strategy-authoring-tools", package = "ledgr")`
builds a strategy with each step and its missing-input policy.

``` r
exp <- ledgr_experiment(
  snapshot = snapshot,
  strategy = positive_return,
  features = features,
  opening = ledgr_opening(cash = 10000),
  cost_model = ledgr_cost_zero()
)
```

## Run One Backtest

``` r
bt_first <- exp |>
  ledgr_run(
    params = list(min_return = 0, qty = 10),
    run_id = "positive_return_1"
  )

summary(bt_first)
#> ledgr Backtest Summary: positive_return_1
#> Status: DONE
#> Window: 2019-01-01 to 2019-06-28 UTC, as requested
#> Total Return: 1.20% (requested window)
#> Cash refusals (insufficient_cash): 0
#> Economic events: NOT SUPPLIED - returns may omit distributions
#>
#> Performance Metrics:
#>   Total Return:        1.20%
#>   Annualized Return:   2.37%
#>   Max Drawdown:        -0.82%
#>
#> Risk Metrics:
#>   Risk-Free Rate:      0.00% annual
#>   Annualization:       252 periods/year (US equity daily (default))
#>   Volatility (annual): 1.75%
#>   Sharpe Ratio:        1.346
#>
#> Trade Statistics:
#>   Closed Trades:       20
#>   Win Rate:            35.00%
#>   Avg Trade:           $6.62
#>
#> Exposure:
#>   Time in Market:      69.77%
#>
#> Sizing Evidence:
#>   Decision clock:                    accepted decision mark
#>   Currency:                          USD
#>   Aggregation:                       exposure-weighted across priced sizing rows
#>   Evidenced decisions (may overlap): 0
#>   Decisions with unavailable intent: 129
#>   Decisions with no sizing instruction: 0
#>   Rounded-to-zero instructions:      0
#>   Coverage (pooled):                 N/A
#>   Coverage (minimum decision):       N/A
#>   Coverage (last decision):          N/A
#>   Final actual invested exposure:    8.52% (final valued pulse)
#>   Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):
#>     Requested value:                 NA
#>     Post-guard pre-floor value:       NA
#>     Rounded value:                   NA
#>     Rounding difference:             NA
#>
#> Execution Evidence:
#>   Execution Clock:      bar_native
#>   Fill Timing:         dense_bar_timestamp
#>   Quantity steps: whole units (default).
#>   Steps govern the sizing verbs; raw and risk targets stay literal.
#>
#> Completion Evidence:
#>   Status:           DONE
#>   Requested Window: 2019-01-01T00:00:00Z to 2019-06-28T00:00:00Z
#>   Achieved Window:  2019-01-01T00:00:00Z to 2019-06-28T00:00:00Z
#>   Last Fully Valued: 2019-06-28T00:00:00Z
#>   Last Executed:    2019-06-27T00:00:00Z
#>   Performance:       complete
#>   Affected IDs:      none recorded
#>
#> Corporate-Action Evidence:
#> Price basis: UNDECLARED - distribution double counting cannot be ruled out
#>   Full policy record: summary(bt, what = "actions")
```

The run diagnostics retain `final_pulse_no_execution`. The strategy
changed its target on the last bar of the sample, and there is no later
open at which to fill that change, so ledgr records the outcome rather
than dropping it silently. The execution-semantics article explains when
it matters.

The summary is portfolio-level: total return, max drawdown, and trade
count are computed from the completed run. In ledgr, a trade is a fill
that closes quantity, fully or in part; the fills table can contain more
rows because opening fills are recorded too.

The rendered result is a short, tiny-universe teaching run. Its
annualized volatility, drawdown and return describe only that sample;
none is evidence that the rule is attractive or that the annualization
is stable. Read the numbers together: a positive final return can
coexist with an intra-run drawdown, and 20 closed trades from a tiny
synthetic sample are still far too little evidence for a strategy
judgment.

Do not expect a teaching strategy to be good. A weak or unattractive
result is still useful evidence: ledgr records failed ideas with the
same care as successful ones, which is part of not fooling yourself.

Inspecting trades shows the actions produced by the target decisions.

``` r
ledgr_results(bt_first, what = "trades")
#> # A tibble: 20 x 11
#>    run_id      event_seq ts_utc     recording_pulse_ts_utc instrument_id side    qty price
#>    <chr>           <int> <date>     <dttm>                 <chr>         <chr> <dbl> <dbl>
#>  1 positive_r~         2 2019-01-10 2019-01-10 00:00:00    DEMO_02       SELL     10  73.5
#>  2 positive_r~         5 2019-02-01 2019-02-01 00:00:00    DEMO_02       SELL     10  69.3
#>  3 positive_r~         6 2019-02-07 2019-02-07 00:00:00    DEMO_01       SELL     10  93.3
#>  4 positive_r~         9 2019-02-26 2019-02-26 00:00:00    DEMO_02       SELL     10  68.2
#>  5 positive_r~        11 2019-03-05 2019-03-05 00:00:00    DEMO_02       SELL     10  65.3
#>  6 positive_r~        13 2019-03-11 2019-03-11 00:00:00    DEMO_01       SELL     10 106.
#>  7 positive_r~        14 2019-03-11 2019-03-11 00:00:00    DEMO_02       SELL     10  68.0
#>  8 positive_r~        16 2019-03-15 2019-03-15 00:00:00    DEMO_02       SELL     10  67.6
#>  9 positive_r~        18 2019-03-20 2019-03-20 00:00:00    DEMO_02       SELL     10  67.2
#> 10 positive_r~        21 2019-04-05 2019-04-05 00:00:00    DEMO_01       SELL     10 103.
#> 11 positive_r~        23 2019-04-11 2019-04-11 00:00:00    DEMO_02       SELL     10  71.3
#> 12 positive_r~        25 2019-04-16 2019-04-16 00:00:00    DEMO_01       SELL     10 105.
#> 13 positive_r~        26 2019-04-29 2019-04-29 00:00:00    DEMO_02       SELL     10  75.9
#> 14 positive_r~        29 2019-05-16 2019-05-16 00:00:00    DEMO_01       SELL     10 101.
#> 15 positive_r~        30 2019-05-24 2019-05-24 00:00:00    DEMO_02       SELL     10  80.6
#> 16 positive_r~        32 2019-06-03 2019-06-03 00:00:00    DEMO_02       SELL     10  79.8
#> 17 positive_r~        34 2019-06-07 2019-06-07 00:00:00    DEMO_01       SELL     10  94.9
#> 18 positive_r~        37 2019-06-24 2019-06-24 00:00:00    DEMO_02       SELL     10  77.8
#> 19 positive_r~        38 2019-06-25 2019-06-25 00:00:00    DEMO_01       SELL     10  86.7
#> 20 positive_r~        40 2019-06-26 2019-06-26 00:00:00    DEMO_02       SELL     10  76.9
#> # i 3 more variables: fee <dbl>, realized_pnl <dbl>, action <chr>
```

The trade table has one row for each fill that closes quantity, whether
it closes the whole position or only part of it. Here every row closes a
whole 10-share position. `realized_pnl` is the profit or loss booked by
that closing fill.

If a run has zero trades, inspect fills before assuming nothing
happened:

``` r
ledgr_results(bt_first, what = "fills")
#> # A tibble: 41 x 11
#>    run_id      event_seq ts_utc     recording_pulse_ts_utc instrument_id side    qty price
#>    <chr>           <int> <date>     <dttm>                 <chr>         <chr> <dbl> <dbl>
#>  1 positive_r~         1 2019-01-09 2019-01-09 00:00:00    DEMO_02       BUY      10  74.6
#>  2 positive_r~         2 2019-01-10 2019-01-10 00:00:00    DEMO_02       SELL     10  73.5
#>  3 positive_r~         3 2019-01-23 2019-01-23 00:00:00    DEMO_01       BUY      10  88.0
#>  4 positive_r~         4 2019-01-30 2019-01-30 00:00:00    DEMO_02       BUY      10  71.1
#>  5 positive_r~         5 2019-02-01 2019-02-01 00:00:00    DEMO_02       SELL     10  69.3
#>  6 positive_r~         6 2019-02-07 2019-02-07 00:00:00    DEMO_01       SELL     10  93.3
#>  7 positive_r~         7 2019-02-13 2019-02-13 00:00:00    DEMO_01       BUY      10  93.9
#>  8 positive_r~         8 2019-02-19 2019-02-19 00:00:00    DEMO_02       BUY      10  68.7
#>  9 positive_r~         9 2019-02-26 2019-02-26 00:00:00    DEMO_02       SELL     10  68.2
#> 10 positive_r~        10 2019-03-04 2019-03-04 00:00:00    DEMO_02       BUY      10  68.0
#> # i 31 more rows
#> # i 3 more variables: fee <dbl>, realized_pnl <dbl>, action <chr>
```

Zero fills means no execution occurred. Non-empty fills with zero trades
means positions opened but did not close. `n_trades` counts fills that
close quantity, while the fills table shows both opening and closing
execution rows. For the full checklist when a run makes no trades, see
`vignette("indicators", package = "ledgr")`.

If you want to compare variants, keep the strategy authoring question
separate from the research-comparison question. Use
`vignette("experiment-store", package = "ledgr")` for stored-run
comparison and `vignette("sweeps", package = "ledgr")` for promotion and
review.

## When ledgr Complains

ledgr tries to fail loudly when an error would make a backtest
misleading. A strategy that forgets an instrument is the most common
case. ledgr rejects the target instead of silently treating the missing
instrument as zero:

``` r
only_one_name <- function(ctx, params) {
  c(DEMO_01 = 1)
}

tryCatch(
  ledgr_experiment(
    snapshot = snapshot,
    strategy = only_one_name,
    opening = ledgr_opening(cash = 10000),
    cost_model = ledgr_cost_zero()
  ) |>
    ledgr_run(run_id = "incomplete_target"),
  error = conditionMessage
)
#> [1] "`targets` must be a named numeric target vector, or ledgr_target, with names matching ctx$universe; missing instruments: DEMO_02."
```

The message names the instrument that is missing. Starting from
`ctx$flat()` or `ctx$hold()` avoids this mistake, because both already
contain every instrument. The other common failures are just as
specific: a mistyped feature ID is reported together with the IDs that
are registered, and `ledgr_target_rebalance()` refuses negative or
over-allocated weights before turning them into share quantities.

Those errors are part of the design. They are meant to catch research
mistakes while the mistake is still small enough to understand.

## Cleanup

``` r
close(bt_first)
ledgr_snapshot_close(snapshot)
```

## Where Next

- `vignette("indicators", package = "ledgr")` declares the features a
  strategy reads and explains their IDs and warmup.
- `vignette("strategy-authoring-tools", package = "ledgr")` goes deeper
  on testing on one pulse, helper pipelines, share sizing, and strategy
  state.
- `vignette("execution-semantics", package = "ledgr")` explains when and
  at what price a target fills.
