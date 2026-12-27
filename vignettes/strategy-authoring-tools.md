# Strategy Authoring Tools


`vignette("strategy-development", package = "ledgr")` showed the
contract: a strategy is a function of `ctx` and `params` that returns
the holdings you want after the next fill. That is enough to run a first
idea. It is not yet enough to trust one. Before you spend a backtest on
a strategy, you want to see what it decides on a single day, know
exactly how a ranking became a number of shares, choose what happens
when an input is missing, and sometimes let today’s decision depend on
yesterday’s.

This article builds one momentum strategy three times. Each version
fixes a problem the previous one showed:

1.  rank the instruments and hold the top two;
2.  hold only the instruments that are actually rising;
3.  rebalance once a week and keep a small piece of decision state.

By the end you will have tested each version on one pulse, checked its
share sizing by hand, run all three, and compared how often they trade.
Read it once your strategy ranks or sizes instruments, or needs to
remember something between decisions.

## Set Up

``` r
library(ledgr)
library(dplyr)
library(tibble)
data("ledgr_demo_bars", package = "ledgr")
```

The examples use four instruments from the offline demo data for the
first half of 2019.

``` r
instruments <- c("DEMO_01", "DEMO_02", "DEMO_03", "DEMO_04")

bars <- ledgr_demo_bars |>
  filter(
    instrument_id %in% instruments,
    between(ts_utc, ledgr_utc("2019-01-01"), ledgr_utc("2019-06-30"))
  ) |>
  mutate(ts_utc = ts_utc + 16 * 60 * 60)
```

The weekly example later in the article needs an authoritative
venue-session axis. The fixture derives and declares that calendar here.
The setup is folded because
`vignette("point-in-time-inputs", package = "ledgr")` owns the topic,
but it remains visible and copyable so the snapshot code below is
complete.

<details class="code-fold">
<summary>Show session-calendar setup</summary>

``` r
bar_times <- sort(unique(bars$ts_utc))
bar_dates <- as.Date(bar_times, tz = "UTC")
session_dates <- seq(min(bar_dates), max(bar_dates), by = "day")
close_seconds <- tapply(as.numeric(bar_times), as.character(bar_dates), max)
session_close <- as.POSIXct(
  unname(close_seconds[match(as.character(session_dates), names(close_seconds))]),
  origin = "1970-01-01",
  tz = "UTC"
)
is_open <- !is.na(session_close)
session_open <- session_close - 6 * 60 * 60
session_rows <- data.frame(
  session_date = session_dates,
  status = ifelse(is_open, "open", "closed"),
  session_open = session_open,
  session_close = session_close
)
demo_session_facts <- ledgr_facts(
  ledgr_facts_sessions(
    session_rows,
    venue_id = "DEMO_VENUE",
    knowledge = "assume_effective",
    timezone = "UTC"
  )
)
```

</details>

``` r
snapshot <- ledgr_snapshot_from_df(
  bars,
  snapshot_id = "strategy_authoring_snapshot",
  facts = demo_session_facts,
  price_basis = "split_adjusted"
)

features <- list(ledgr_ind_returns(5), ledgr_ind_sma(10))
ledgr_feature_id(features)
#> [1] "return_5" "sma_10"
```

The strategies read two registered features: the 5-day return, used as
momentum, and the 10-day simple moving average, used as a trend line.
Features are declared on the experiment, never inside the strategy.
`vignette("indicators", package = "ledgr")` covers feature IDs, warmup,
and readable aliases.

## Test A Strategy On One Pulse

The first version is the plainest momentum rule: every day, hold the two
instruments with the highest 5-day return, using half of the account.

``` r
top_momentum <- function(ctx, params) {
  selection <- ledgr_select_top(
    ctx$return_5,
    n = params$n,
    within = ctx$buyable
  )
  weights <- ledgr_weight_equal(selection)

  weights |>
    ledgr_target_rebalance(ctx, weights = _, invest_fraction = params$invested)
}

params <- list(n = 2, invested = 0.5)
```

The next section takes that pipeline apart. First, check what it
decides. `ledgr_pulse_snapshot()` builds an inspection context for one
timestamp. Its cash, positions, and equity follow the same rules as the
`ctx` passed to the strategy; equity is cash plus the current value of
the supplied positions. You can therefore call the strategy yourself.
Start by looking at the inputs:

``` r
pulse <- ledgr_pulse_snapshot(
  snapshot,
  universe = instruments,
  ts_utc = ledgr_utc("2019-03-12 16:00:00"),
  features = features,
  portfolio_state = list(decisions_seen = 0L)
)

tibble(
  instrument_id = pulse$universe,
  close = pulse$close,
  momentum = pulse$return_5,
  trend = pulse$sma_10
)
#> # A tibble: 4 x 4
#>   instrument_id close momentum trend
#>   <chr>         <dbl>    <dbl> <dbl>
#> 1 DEMO_01       106.   -0.0123 106.
#> 2 DEMO_02        67.7   0.0359  67.0
#> 3 DEMO_03        81.8  -0.0114  83.1
#> 4 DEMO_04       107.   -0.0238 109.
```

Each flat context column is a named vector in the order of
`ctx$universe`, which is why the four columns line up. Now ask the
strategy for its decision:

``` r
top_momentum(pulse, params)
#> <ledgr_target> [4 assets]
#> origin: helper=ledgr_target_rebalance; capital_base=total_equity; capital_base_origin=default; invest_fraction=0.5
#> non-NA: 4/4
#> DEMO_01 DEMO_02 DEMO_03 DEMO_04
#>       0     369     305       0
```

On 12 March the strategy wants `DEMO_02` and `DEMO_03`, the two highest
5-day returns, and nothing else. The pulse computes every declared
feature through the same feature path used by this fixture’s
availability-aware run, so the backtest sees these same values at this
timestamp. The share counts depend on the account, which here is the
pulse’s default of 100,000 in cash. Calling a strategy on a pulse is the
fastest way to catch a wrong feature ID, a reversed comparison, or an
unexpected position size before you run months of bars.

> [!TIP]
>
> ### Read whole vectors, not one instrument at a time
>
> Each flat named feature column, such as `ctx$return_5`, returns one
> value per instrument in a single read. Bar, position, eligibility and
> position-fact columns work the same way. Index a returned vector only
> after you have singled out an instrument; do not rebuild the column in
> an instrument loop. Active aliases are the primary names, and a
> registered engine ID is also readable with `ctx[[feature_id]]`.


## From Scores To Shares

`top_momentum()` is a chain of small objects. Build it on the pulse one
step at a time:

``` r
score <- pulse[["return_5"]]
score
#>     DEMO_01     DEMO_02     DEMO_03     DEMO_04
#> -0.01229707  0.03585798 -0.01136937 -0.02381160

selection <- ledgr_select_top(score, n = 2, within = pulse$buyable)
selection
#> [1] "DEMO_02" "DEMO_03"

weights <- ledgr_weight_equal(selection)
weights
#> DEMO_02 DEMO_03
#>     0.5     0.5
```

The flat column reads the already registered `return_5` feature; it
never registers a feature for you. `within = pulse$buyable` states which
instruments the ranking may select.

| Object | What it holds | Made by |
|----|----|----|
| score | one score per instrument | a flat context feature column |
| selection | the chosen instrument IDs | `ledgr_select_top()` |
| weights | each chosen instrument’s share of the budget | `ledgr_weight_equal()` |
| target | whole-share quantities for every instrument | `ledgr_target_rebalance()` |

Only the target is something ledgr executes. The other three are working
objects: returning a signal, selection, or weights from a strategy is an
error.

A ranking can come up short. When fewer than `n` scores are usable,
`ledgr_select_top()` returns the usable IDs it can select. The result’s
length makes that outcome explicit:

``` r
short_signal <- c(
  DEMO_01 = 0.02,
  DEMO_02 = NA_real_,
  DEMO_03 = NA_real_,
  DEMO_04 = NA_real_
)

short_selection <- ledgr_select_top(short_signal, n = 2)
short_selection
#> [1] "DEMO_01"
length(short_selection)
#> [1] 1
```

The one usable score selects `DEMO_01`; no missing score is converted
into a decision.

Weights are relative. `0.5` means “half of the budget”, not a number of
shares. The weights say how to divide a budget. They do not contain the
budget, current prices, or current holdings. Turning them into shares
therefore needs the current `ctx` again:

``` r
target <- weights |>
  ledgr_target_rebalance(pulse, weights = _, invest_fraction = 0.5)
target
#> <ledgr_target> [4 assets]
#> origin: helper=ledgr_target_rebalance; capital_base=total_equity; capital_base_origin=default; invest_fraction=0.5
#> non-NA: 4/4
#> DEMO_01 DEMO_02 DEMO_03 DEMO_04
#>       0     369     305       0
```

You can reproduce that sizing yourself. Each chosen instrument receives
`weight * invest_fraction * equity` in cash, divided by its current
close and rounded down to whole shares, the default. An experiment that
declares `quantity_step` for an instrument sizes it on that finer step
instead (see `?ledgr_target_rebalance`):

``` r
chosen <- names(weights)
chosen_close <- pulse$close[match(chosen, pulse$universe)]

tibble(
  instrument_id = chosen,
  budget = as.numeric(weights) * 0.5 * pulse$equity,
  close = chosen_close,
  shares = floor(budget / chosen_close),
  target = as.numeric(target[chosen])
)
#> # A tibble: 2 x 5
#>   instrument_id budget close shares target
#>   <chr>          <dbl> <dbl>  <dbl>  <dbl>
#> 1 DEMO_02        25000  67.7    369    369
#> 2 DEMO_03        25000  81.8    305    305
```

The remainder left by rounding stays in cash. Every instrument that was
not chosen gets a target of zero, so a rebalance sells anything it no
longer wants.

### Keep A Position While Rebalancing The Rest

Sometimes you want to rebalance around a position you already own. Name
it in `keep`: ledgr keeps its current quantity, reserves its value once,
and sizes the new weights from the capital that remains. This pulse
holds four shares of `DEMO_04` and has 600 in cash. Keeping `DEMO_04`
leaves that 600 for the new position. This is a concise hold-then-edit
pattern: retain the named holding, then size the rest of the portfolio
around it.

``` r
keep_pulse <- ledgr_pulse_snapshot(
  snapshot,
  universe = instruments,
  ts_utc = ledgr_utc("2019-03-12 16:00:00"),
  features = features,
  cash = 600,
  positions = c(DEMO_04 = 4)
)
keep_weights <- c(DEMO_02 = 1)
ledgr_target_rebalance(
  keep_pulse,
  weights = keep_weights,
  keep = "DEMO_04",
  capital_base = "remaining_equity"
)
#> <ledgr_target> [4 assets]
#> origin: helper=ledgr_target_rebalance; capital_base=remaining_equity; capital_base_origin=supplied; invest_fraction=1
#> non-NA: 4/4
#> DEMO_01 DEMO_02 DEMO_03 DEMO_04
#>       0       8       0       4
```

`DEMO_04` keeps its four shares. `DEMO_02` gets eight shares at about
67.7, which uses about 542 of the 600; the rest stays in cash.

`invest_fraction` applies to that remaining capital. Do not shrink it by
hand to make room for the kept position; doing both would shrink the
remaining budget a second time and underinvest the account.

## Run The First Version

``` r
top_momentum_run <- ledgr_experiment(
  snapshot = snapshot,
  strategy = top_momentum,
  features = features,
  opening = ledgr_opening(cash = 10000),
  cost_model = ledgr_cost_zero()
) |>
  ledgr_run(params = params, run_id = "v1_ranking")

top_momentum_fills <- ledgr_results(top_momentum_run, what = "fills")
nrow(top_momentum_fills)
#> [1] 136

top_momentum_fills |>
  select(ts_utc, instrument_id, side, qty) |>
  slice_head(n = 6)
#> # A tibble: 6 x 4
#>   ts_utc              instrument_id side    qty
#>   <dttm>              <chr>         <chr> <dbl>
#> 1 2019-01-09 10:00:00 DEMO_02       BUY      33
#> 2 2019-01-09 10:00:00 DEMO_03       BUY      30
#> 3 2019-01-10 10:00:00 DEMO_02       SELL     33
#> 4 2019-01-10 10:00:00 DEMO_04       BUY      25
#> 5 2019-01-11 10:00:00 DEMO_02       BUY      33
#> 6 2019-01-11 10:00:00 DEMO_03       SELL     30
```

Nothing trades during the first week. Until five prior bars exist, every
5-day return is `NA`; ranking skips missing scores, finds nothing to
choose, and returns an empty selection without a warning, so the target
is all zeros. After warmup, the strategy trades almost every day because
the two highest returns keep changing. Each decision fills at the next
open, so a fill’s date is the pulse after the decision.

If a whole run finishes with no fills, test the strategy on a late
pulse. A feature that never warms up looks exactly like this first week,
only it never ends.

The run diagnostics also retain `final_pulse_no_execution` for each
instrument whose target changed on the final bar: there is no later open
at which to fill those changes. The execution-semantics article explains
when that evidence matters.

## Choose Members With A Rule Instead Of A Rank

The pulse test already showed a weakness. On 12 March the first version
bought `DEMO_03` even though its 5-day return was negative and its price
was below its 10-day average. A ranking always picks two names, even
when both are falling.

A better rule: hold every instrument that is rising, meaning positive
momentum and a close above its trend, and split the budget equally among
however many qualify. That is a yes-or-no decision per instrument.
Written without an explicit missing-value rule, it is incomplete at the
start of the sample:

``` r
first_pulse <- ledgr_pulse_snapshot(
  snapshot,
  universe = instruments,
  ts_utc = min(bars$ts_utc),
  features = features
)

rising <- first_pulse$return_5 > 0 &
  first_pulse$close > first_pulse$sma_10
rising
#> DEMO_01 DEMO_02 DEMO_03 DEMO_04
#>      NA      NA      NA      NA

anyNA(rising)
#> [1] TRUE
```

At the first pulse neither feature has enough history, so every
comparison is `NA`. ledgr refuses a missing decision instead of quietly
treating it as `FALSE`, because “not chosen” and “could not tell” are
different statements.

Ranking treated missing values differently. In `top_momentum()` a
missing score was simply left out of the ranking. A missing number means
“no score”; a missing `TRUE`/`FALSE` means “no decision”, and the
strategy has to resolve it. Here, “not rising” is the right answer when
any input is missing, including the close:

``` r
trend_momentum <- function(ctx, params) {
  momentum <- ctx$return_5
  trend <- ctx$sma_10
  close <- ctx$close
  rising <- momentum > 0 & close > trend

  selection <- ctx$universe[ctx$buyable & !is.na(rising) & rising]
  weights <- ledgr_weight_equal(selection)

  weights |>
    ledgr_target_rebalance(ctx, weights = _, invest_fraction = params$invested)
}

trend_momentum(first_pulse, params)
#> <ledgr_target> [4 assets]
#> origin: helper=ledgr_target_rebalance; capital_base=not_required; capital_base_origin=not_required; invest_fraction=0.5
#> non-NA: 4/4
#> DEMO_01 DEMO_02 DEMO_03 DEMO_04
#>       0       0       0       0
trend_momentum(pulse, params)
#> <ledgr_target> [4 assets]
#> origin: helper=ledgr_target_rebalance; capital_base=total_equity; capital_base_origin=default; invest_fraction=0.5
#> non-NA: 4/4
#> DEMO_01 DEMO_02 DEMO_03 DEMO_04
#>       0     739       0       0
```

The first pulse now selects nothing. `!is.na(rising)` is the deliberate
policy: an unknown decision counts as not selected. On 12 March the rule
keeps only `DEMO_02` and gives it the whole invested half of the
account.

``` r
trend_momentum_run <- ledgr_experiment(
  snapshot = snapshot,
  strategy = trend_momentum,
  features = features,
  opening = ledgr_opening(cash = 10000),
  cost_model = ledgr_cost_zero()
) |>
  ledgr_run(params = params, run_id = "v2_rule")

nrow(ledgr_results(trend_momentum_run, what = "fills"))
#> [1] 177
```

The rule trades even more than the ranking did. It stopped buying
falling instruments, but every time an instrument starts or stops
rising, the equal split changes, and the rebalance resizes every
position to its new share, often by a share or two. The third version
deals with that churn.

## Decide What A Missing Input Should Do

Both versions go flat while their inputs warm up. That was harmless
above because the account started in cash. It is not harmless when you
start with existing holdings:

``` r
holding_pulse <- ledgr_pulse_snapshot(
  snapshot,
  universe = instruments,
  ts_utc = min(bars$ts_utc),
  features = features,
  positions = c(DEMO_01 = 0, DEMO_02 = 40, DEMO_03 = 0, DEMO_04 = 0)
)

trend_momentum(holding_pulse, params)
#> <ledgr_target> [4 assets]
#> origin: helper=ledgr_target_rebalance; capital_base=not_required; capital_base_origin=not_required; invest_fraction=0.5
#> non-NA: 4/4
#> DEMO_01 DEMO_02 DEMO_03 DEMO_04
#>       0       0       0       0
holding_pulse$hold()
#> DEMO_01 DEMO_02 DEMO_03 DEMO_04
#>       0      40       0       0
```

`trend_momentum()` returns zero for `DEMO_02`, which would sell all 40
shares on the first day only because the features have not warmed up.
`ctx$hold()` returns the current quantities, which means “change
nothing”. What a strategy returns for an instrument is always a quantity
to hold after the next fill:

| The strategy returns | Meaning |
|----|----|
| the current quantity, as `ctx$hold()` does | keep the position |
| zero, including an instrument left out of the selection | sell down to zero |
| a positive number | hold that many shares |

These are requests. If the experiment has a `risk_chain`, it still
applies, so returning `ctx$hold()` does not guarantee that no fill
occurs.

If missing input should pause the strategy rather than empty it, say so
explicitly. `ledgr_passed_warmup()` is `TRUE` only when every value it
is given is present, so the guard is one line at the top of the
strategy:

``` r
if (!ledgr_passed_warmup(ctx$sma_10)) return(ctx$hold())
```

The third version uses it.

## Schedule Decisions And Keep Strategy Memory

`trend_momentum()` still decides every day. Suppose you want to
reconsider the portfolio only once a week. Keep that timing rule outside
the strategy: ledgr can resolve it once against the snapshot’s
open-session calendar and call the strategy only when a decision is due.

Scheduling and strategy memory solve different problems. The schedule
decides *when* the strategy runs. State carries information the strategy
itself needs from one decision to the next. This final version counts
its decisions so the difference stays visible.

Declare the memory once on the experiment, then read its typed default
or current value from `ctx$state`. `ledgr_strategy_result()` patches the
named field; returning a bare target keeps the previous state unchanged.
State records decisions, not fills: a target returned at one pulse still
fills at the next open.

``` r
weekly_trend_momentum <- function(ctx, params) {
  decisions_seen <- ctx$state$decisions_seen

  momentum <- ctx$return_5
  trend <- ctx$sma_10
  close <- ctx$close

  if (!ledgr_passed_warmup(trend)) {
    targets <- ctx$hold()
  } else {
    rising <- momentum > 0 & close > trend
    selection <- ctx$universe[ctx$buyable & !is.na(rising) & rising]
    weights <- ledgr_weight_equal(selection)
    targets <- weights |>
      ledgr_target_rebalance(ctx, weights = _, invest_fraction = params$invested)
  }

  ledgr_strategy_result(
    targets,
    decisions_seen = decisions_seen + 1L
  )
}

weekly_params <- list(invested = 0.5)
```

You may also return one short `intent_reason` with the targets, such as
`"rebalanced"`. ledgr stores it as a decision note, not as a general
store for predictions, ranks, selections or weights.

To reuse a function from your workspace, declare it in `helpers` as
shown below. An undeclared workspace function fails preflight.

Calling the strategy function directly still tests one decision in
isolation. There is no previous state here, so `decisions_seen` starts
at zero:

``` r
weekly_trend_momentum(pulse, weekly_params)
#> $targets
#> <ledgr_target> [4 assets]
#> origin: helper=ledgr_target_rebalance; capital_base=total_equity; capital_base_origin=default; invest_fraction=0.5
#> non-NA: 4/4
#> DEMO_01 DEMO_02 DEMO_03 DEMO_04
#>       0     739       0       0
#>
#> $state_update
#> $decisions_seen
#> [1] 1
#>
#> attr(,"class")
#> [1] "ledgr_strategy_state_patch"
#>
#> $intent_reason
#> NULL
```

The experiment supplies the strategy’s outer decision schedule:

``` r
weekly_run <- ledgr_experiment(
  snapshot = snapshot,
  strategy = weekly_trend_momentum,
  schedule = ledgr_schedule_week_start(),
  features = features,
  portfolio_state = list(decisions_seen = 0L),
  opening = ledgr_opening(cash = 10000),
  cost_model = ledgr_cost_zero()
) |>
  ledgr_run(params = weekly_params, run_id = "v3_weekly")

ledgr_run_compare(snapshot)
#> # ledgr comparison
#> # A tibble: 3 x 11
#>   run_id     label final_equity total_return sharpe_ratio max_drawdown n_trades win_rate
#>   <chr>      <chr>        <dbl> <chr>               <dbl> <chr>           <int> <chr>
#> 1 v1_ranking <NA>        11372. +13.7%              2.63  -4.2%              76 69.7%
#> 2 v2_rule    <NA>        10874. +8.7%               1.88  -3.7%              93 63.4%
#> 3 v3_weekly  <NA>         9913. -0.9%              -0.173 -7.0%              26 69.2%
#> # i 3 more variables: valuation_state <chr>, assumed_terminal_outcomes <int>,
#> #   reproducibility_level <chr>
#>
#> # i 3 runs attempted: 3 done, 0 incomplete, 0 failed.
#> # i Only DONE runs are compared; incomplete and failed runs stay listed by ledgr_run_list().
#> # i Fill timing comparable: yes (same_timing_convention).
#> # i Full identity and telemetry columns remain available on this tibble.
#> # i Inspect one run with ledgr_run_info(snapshot, run_id).
```

`decisions_seen` now counts scheduled callback invocations, not market
sessions. During warmup the invoked strategy explicitly returns
`ctx$hold()`. On other non-decision sessions the callback is not invoked
at all: ledgr records a scheduled skip, carries state forward, and still
processes economic events, accounting and in-memory strategy state. A
scheduled skip and `ctx$hold()` therefore mean different things.

`ledgr_run_compare()` summarizes every run stored with the snapshot.
`n_trades` counts sales that close earlier purchases, fully or in part;
purchases alone are not counted, so it is smaller than the number of
fills.

Each change did what it was designed to do: the rule stopped buying
falling instruments, and the weekly schedule reduced how often it
reconsidered the portfolio. That is not evidence that the weekly version
is better. Three variants on four instruments over six months say
nothing reliable about performance.
`vignette("selection-integrity", package = "ledgr")` covers how to
compare candidates without fooling yourself.

> [!TIP]
>
> ### Try it
>
> Run the same strategy with `schedule = ledgr_schedule_month_start()`
> under a new `run_id`, since a store keeps one run per ID. Compare the
> decision and skip counts with the weekly run. Checks like this are a
> cheap way to confirm that a new cadence changed only what you meant to
> change.


The fills show the trades caused by weekly decisions:

``` r
ledgr_results(weekly_run, what = "fills") |>
  select(ts_utc, instrument_id, side, qty) |>
  slice_head(n = 8)
#> # A tibble: 8 x 4
#>   ts_utc              instrument_id side    qty
#>   <dttm>              <chr>         <chr> <dbl>
#> 1 2019-01-29 10:00:00 DEMO_01       BUY      27
#> 2 2019-01-29 10:00:00 DEMO_04       BUY      24
#> 3 2019-02-05 10:00:00 DEMO_01       SELL      1
#> 4 2019-02-05 10:00:00 DEMO_03       BUY      31
#> 5 2019-02-05 10:00:00 DEMO_04       SELL     24
#> 6 2019-02-12 10:00:00 DEMO_01       SELL     26
#> 7 2019-02-12 10:00:00 DEMO_03       SELL     31
#> 8 2019-02-19 10:00:00 DEMO_01       BUY      12
```

The run summary also tells you how much of the helper’s requested
exposure survived whole-share sizing. This is decision evidence: it
explains sizing at the pulses where the helper was called. It is
deliberately distinct from the portfolio’s actual exposure at the end of
the run, which the same summary labels separately.

``` r
summary(weekly_run)
#> ledgr Backtest Summary: v3_weekly
#> Status: DONE
#> Window: 2019-01-01 16:00 to 2019-06-28 16:00 UTC, as requested
#> Total Return: -0.87% (requested window)
#> Cash refusals (insufficient_cash): 0
#> Economic events: NOT SUPPLIED - returns may omit distributions
#>
#> Strategy schedule: week start
#> Decision pulses: 25; scheduled skips: 104
#> Performance Metrics:
#>   Total Return:        -0.87%
#>   Annualized Return:   -1.70%
#>   Max Drawdown:        -7.00%
#>
#> Risk Metrics:
#>   Risk-Free Rate:      0.00% annual
#>   Annualization:       252 periods/year (US equity daily (default))
#>   Volatility (annual): 8.05%
#>   Sharpe Ratio:        -0.173
#>
#> Trade Statistics:
#>   Closed Trades:       26
#>   Win Rate:            69.23%
#>   Avg Trade:           $2.97
#>
#> Exposure:
#>   Time in Market:      68.99%
#>
#> Sizing Evidence:
#>   Decision clock:                    accepted decision mark
#>   Currency:                          USD
#>   Aggregation:                       exposure-weighted across priced sizing rows
#>   Evidenced decisions (may overlap): 21
#>   Decisions with unavailable intent: 4
#>   Decisions with no sizing instruction: 0
#>   Rounded-to-zero instructions:      0
#>   Coverage (pooled):                 97.96%
#>   Coverage (minimum decision):       95.86%
#>   Coverage (last decision):          99.15%
#>   Final actual invested exposure:    48.68% (final valued pulse)
#>   Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):
#>     Requested value:                 91888.11
#>     Post-guard pre-floor value:       91888.11
#>     Rounded value:                   90011.28
#>     Rounding difference:             1876.824
#>
#> Execution Evidence:
#>   Execution Clock:      declared_sessions
#>   Fill Timing:         availability_open_v2
#>   Timing Version:      2
#>   Quantity steps: whole units (default).
#>   Steps govern the sizing verbs; raw and risk targets stay literal.
#>
#> Valuation Evidence:
#> Valuation: CURRENT - every held mark was a current close
#>   Universe:                    fixed basket
#>   Assumption-backed facts:     sessions (knowledge assumed effective)
#>   Stale-mark horizon:          5 sessions (default)
#>   Exhausted marks:             freeze
#>   Stale instrument-sessions:   0
#>   Frozen instrument-sessions:  0
#>   Longest freeze:              0 sessions
#>   Max frozen value:            0
#>   Max frozen weight:           0.00%
#>   Frozen at end:               0 holdings, 0 (0.00% of equity)
#>   Return if frozen worthless:  not applicable
#>
#> History Policy:
#>   Price carry:                 5 sessions (default)
#>   Output carry:                off (default)
#>   Segment limit:               4 per fact, at least 16 (default)
#>
#> Completion Evidence:
#>   Status:           DONE
#>   Requested Window: 2019-01-01T16:00:00Z to 2019-06-28T16:00:00Z
#>   Achieved Window:  2019-01-01T16:00:00Z to 2019-06-28T16:00:00Z
#>   Last Fully Valued: 2019-06-28T16:00:00Z
#>   Last Executed:    2019-06-18T10:00:00Z
#>   Performance:       complete
#>   Affected IDs:      none recorded
#>
#> Corporate-Action Evidence:
#> Price basis: split_adjusted (declared)
#>   Full policy record: summary(bt, what = "actions")
```

Raw named-quantity strategies have no helper sizing evidence, so their
sizing coverage is reported as unavailable rather than guessed. ledgr
persists these typed facts for committed runs; it does not retain every
intermediate signal, selection, or weight vector.

Purchases happen only after scheduled decision pulses. Between them the
strategy is not called, but ledgr continues the economic and accounting
work of the run. The schedule is part of run identity and provenance, so
changing the cadence creates a distinct experiment rather than an
invisible callback rule.

### Choose Another Calendar Cadence

The same experiment argument accepts other calendar declarations:

| Desired decision | Declaration | Plan label |
|----|----|----|
| First open session of each week | `ledgr_schedule_week_start()` | `week start` |
| Every Wednesday | `ledgr_schedule_weekday("wednesday")` | `wednesday` |
| First open session of each month | `ledgr_schedule_month_start()` | `month start` |
| The 15th, or the next open session that month | `ledgr_schedule_month_day(15)` | `month day 15` |

``` r
wednesday_schedule <- ledgr_schedule_weekday("wednesday")
month_day_15_schedule <- ledgr_schedule_month_day(15)
```

Calendar schedules move forward only inside the period they name. A
closed Friday does not turn into a Monday decision. `"saturday"` and
`"sunday"` decide only on venues that actually open then. A closed 15th
may move to a later open session in that month, never into the next one.
`ledgr_schedule_month_day(1L)` can decide on an open first session;
`ledgr_schedule_month_start()` requires a provable boundary from the
preceding month.

In the current release, these declarations require an availability-aware
axis with exactly one pulse per expected venue session. Dense runs and
multi-pulse intraday runs refuse them rather than silently choosing
which pulse represents the session.

The following executable check uses a calendar with Thursday and Monday
open, but Friday and the weekend closed. Its complete decision table is
empty:

    #> # A tibble: 0 x 1
    #> # i 1 variable: decision_date <date>

## Reuse a rule from your own script

Suppose you use the same return threshold in several strategies. Keep
the comparison in one small function. Pass it the return known at the
decision and the threshold you want to test. Save this definition in
`rules.R` in your project.

``` r
above_cutoff <- function(x, cutoff) !is.na(x) & x > cutoff
```

Set the path to your copy of the script.

``` r
rules_path <- "rules.R"
```

Source only a file you wrote or reviewed. Sourcing executes all its
top-level code immediately. Give ledgr the functions by name, including
any helpers they call. The same list can serve several experiments.

``` r
source(rules_path, local = TRUE)
rules <- list(above_cutoff = above_cutoff)

buy_risers <- function(ctx, params) {
  take <- ctx$buyable & above_cutoff(ctx$return_5, params$cutoff)
  targets <- ctx$flat()
  targets[take] <- params$qty
  targets
}

ledgr_strategy_preflight(buy_risers, helpers = rules)
#> ledgr Strategy Preflight
#> =========================
#>
#> Tier:    tier_1
#> Allowed: TRUE
#> Reason:  Static preflight checked source and lexical bindings.
#> Included helpers: above_cutoff
#> Unused helpers: none
```

Check one decision in the experiment you intend to run. This example
buys ten shares of each buyable riser on Tuesdays and requests zero for
the rest. A missing return fails the comparison.

``` r
ex <- ledgr_experiment(
  snapshot, buy_risers, helpers = rules, features = features,
  schedule = ledgr_schedule_weekday("tuesday"),
  opening = ledgr_opening(10000), cost_model = ledgr_cost_zero()
)
settings <- list(cutoff = 0, qty = 10)
decision <- ledgr_pulse_snapshot(
  ex, ts_utc = ledgr_utc("2019-03-12 16:00:00"), params = settings
)
ex$schedule
#> $type_id
#> [1] "weekday"
#>
#> $version
#> [1] 1
#>
#> $args
#> $args$day
#> [1] "tuesday"
#>
#>
#> attr(,"class")
#> [1] "ledgr_strategy_schedule_rule" "list"
ex$strategy(decision, settings)
#> DEMO_01 DEMO_02 DEMO_03 DEMO_04
#>       0      10       0       0
close(decision)
```

This checks the admitted function with the opening book. Calling it
directly skips the scheduler, portfolio history, risk checks and fills.
A console call to `buy_risers()` can see later edits or a package that
masks a name. The experiment keeps the definition it admitted.

After editing, source your script again, rebuild `rules`, rerun
preflight and construct a new experiment. A visibly different function
conflicts even for an unused entry. Remove that entry or rename the
function if it clashes with a package. A wrapper whose text stayed the
same can hide a changed dependency. Include that dependency explicitly.
Pass data and settings as arguments. A list of functions cannot make
tomorrow’s data safe to use today.

For code shared across projects, put the function in `R/above_cutoff.R`
in a local R package, export it, test it and install a versioned build.
Use `myrules::above_cutoff(ctx$return_5, params$cutoff)` inside the
strategy and omit that entry from the list. Keep the package source and
the dependency lockfile with your project. A colleague needs that
package version to recover the strategy. A snapshot stores reachable
script definitions, including literals, but does not bundle installed
packages.

## Patterns You Can Reuse

The momentum example combined several ideas. The following catalogue
separates nine recurring portfolio patterns. Every function returns a
complete target; none introduces a second strategy language.

### 1. Fixed Mix

A fixed mix starts from ordinary named weights. It does not need a
signal or a rank.

``` r
fixed_mix <- function(ctx, params) {
  mix <- c(DEMO_01 = 0.60, DEMO_02 = 0.40)
  weights <- mix[names(mix) %in% ctx$universe[ctx$buyable]]
  ledgr_target_rebalance(
    ctx,
    weights = weights,
    invest_fraction = params$invested,
    capital_base = "total_equity"
  )
}

fixed_mix(pulse, list(invested = 0.8))
#> <ledgr_target> [4 assets]
#> origin: helper=ledgr_target_rebalance; capital_base=total_equity; capital_base_origin=supplied; invest_fraction=0.8
#> non-NA: 4/4
#> DEMO_01 DEMO_02 DEMO_03 DEMO_04
#>     454     472       0       0
```

The named mix is intersected with the current buyable pool before
sizing. A temporarily unavailable constituent is therefore not
requested, while an existing unavailable holding remains visible and
preserved by the target helper. Naming the capital base makes that
reservation rule explicit.

### 2. Filter

`trend_momentum()` is the filter pattern: a plain logical expression
decides which instruments qualify, missing decisions are resolved
explicitly, and `ledgr_weight_equal()` converts the chosen IDs to
weights. Use a filter when there is no meaningful ordering among the
instruments that pass.

### 3. Rank And Rotate

`top_momentum()` is the rank-and-rotate pattern. The first stock rank
should always name its candidate pool with `within = ctx$buyable`. That
keeps a held but ineligible instrument visible to the strategy without
allowing the rank to buy it again.

### 4. Fill A Fixed Number Of Slots

A slot strategy preserves existing holdings and opens only enough new
names to reach a limit. Clamp the number of open slots at zero: without
`max(0L, ...)`, a fully invested book would pass a negative count into
the ranking helper.

``` r
fill_slots <- function(ctx, params) {
  retained <- ctx$universe[ctx$held]
  candidates <- ctx$universe[ctx$buyable & !ctx$held]
  open_slots <- max(0L, params$slots - length(retained))
  selected <- ledgr_select_top(
    ctx$return_5,
    n = open_slots,
    within = candidates
  )

  ledgr_target_adjust(
    ctx,
    weights = ledgr_weight_equal(selected, each = params$slot_weight),
    capital_base = "total_equity"
  )
}

fill_slots(pulse, list(slots = 2L, slot_weight = 0.25))
#> <ledgr_target> [4 assets]
#> origin: helper=ledgr_target_adjust; capital_base=total_equity; capital_base_origin=supplied; invest_fraction=1
#> non-NA: 4/4
#> DEMO_01 DEMO_02 DEMO_03 DEMO_04
#>       0     369     305       0
```

`length(selected)` is the number of new choices. `length(retained)` is
the number of positions carried into the decision. They answer different
questions and should not be reported as one count.

### 5. Preserve Holdings And Decide Index Leavers

Estimation and execution are separate. A rank may exclude a holding, but
that does not decide whether to keep or sell it. This version retains
named nonmembers only when the strategy parameter says so and explicitly
sells every other index leaver:

``` r
rotation_with_leavers <- function(ctx, params) {
  selected <- ledgr_select_top(
    ctx$return_5,
    n = params$n,
    within = ctx$buyable
  )
  weights <- ledgr_weight_equal(selected)
  nonmembers <- ctx$universe[ctx$held & !ctx$member]
  preserved <- if (isTRUE(params$keep_leavers)) nonmembers else character()

  ledgr_target_rebalance(
    ctx,
    weights = weights,
    keep = preserved,
    index_leavers = "sell",
    capital_base = "remaining_equity"
  )
}

rotation_with_leavers(pulse, list(n = 2L, keep_leavers = FALSE))
#> <ledgr_target> [4 assets]
#> origin: helper=ledgr_target_rebalance; capital_base=remaining_equity; capital_base_origin=supplied; invest_fraction=1
#> non-NA: 4/4
#> DEMO_01 DEMO_02 DEMO_03 DEMO_04
#>       0     739     611       0
```

Named `keep` decisions have precedence. `index_leavers = "sell"` then
closes any other held nonmember. `remaining_equity` sizes the selected
names only after preserved exposure has been reserved.

### 6. Use Position Facts And Declared Memory

Position facts describe the accounted book; declared state stores a
strategy’s own memory. This one-asset example exits either 5% below the
remaining FIFO basis or 5% below the highest decision close seen while
held. After an exit it waits five bars before re-entering.

``` r
trailing_stop <- function(ctx, params) {
  peak <- pmax(ctx$state$peak, ctx$close, na.rm = TRUE)
  basis_stop <- ctx$held & is.finite(ctx$entry_price) &
    ctx$close < (1 - params$stop) * ctx$entry_price
  trailing_exit <- ctx$held & ctx$close < (1 - params$stop) * peak
  exit <- basis_stop | trailing_exit
  enter <- !ctx$held &
    (is.na(ctx$bars_since_exit) | ctx$bars_since_exit >= params$wait)

  target <- ledgr_target_adjust(
    ctx,
    weights = ledgr_weight_equal(ctx$universe[enter], each = 0.2),
    exit = exit,
    capital_base = "total_equity"
  )
  peak[exit | !(ctx$held | enter)] <- NA_real_

  if (!any(ctx$held | enter)) {
    return(ledgr_strategy_result(
      target,
      reset_state = TRUE,
      intent_reason = "state_reset"
    ))
  }
  ledgr_strategy_result(target, peak = peak, intent_reason = "risk_checked")
}

trailing_experiment <- ledgr_experiment(
  snapshot,
  trailing_stop,
  universe = "DEMO_01",
  asset_state = list(peak = NA_real_),
  opening = ledgr_opening(
    cash = 9000,
    positions = c(DEMO_01 = 10),
    cost_basis = c(DEMO_01 = 100)
  ),
  cost_model = ledgr_cost_zero()
)

trailing_run <- ledgr_run(
  trailing_experiment,
  params = list(stop = 0.05, wait = 5L),
  run_id = "pattern_trailing"
)

ledgr_results(trailing_run, what = "fills") |>
  select(ts_utc, instrument_id, side, qty, price) |>
  slice_head(n = 6)
#> # A tibble: 6 x 5
#>   ts_utc              instrument_id side    qty price
#>   <dttm>              <chr>         <chr> <dbl> <dbl>
#> 1 2019-01-02 10:00:00 DEMO_01       SELL     10  91.5
#> 2 2019-01-10 10:00:00 DEMO_01       BUY      22  88.3
#> 3 2019-03-20 10:00:00 DEMO_01       SELL     22 101.
#> 4 2019-03-28 10:00:00 DEMO_01       BUY      19 103.
#> 5 2019-04-25 10:00:00 DEMO_01       SELL     19 101.
#> 6 2019-05-03 10:00:00 DEMO_01       BUY      20  99.9
```

`ctx$entry_price` is remaining FIFO cost basis divided by held quantity;
it is not simply the latest fill price. `bars_since_exit` counts
positions on the shared bar axis, not civil days. Additions and partial
exits keep the original entry anchor. A typed missing value resets one
declared field; the `reset_state = TRUE` branch above restores every
declared field to its default. The optional `intent_reason` is a short
decision note, not a store for signals, ranks or model predictions.

The last three patterns adjust a book that is already invested. This
pulse holds three of the four instruments:

``` r
book_pulse <- ledgr_pulse_snapshot(
  snapshot,
  universe = instruments,
  ts_utc = ledgr_utc("2019-03-12 16:00:00"),
  features = features,
  cash = 2000,
  positions = c(DEMO_01 = 30, DEMO_02 = 40, DEMO_04 = 20)
)

tibble(
  instrument_id = book_pulse$universe,
  held = book_pulse$position,
  weight = book_pulse$holding_value / book_pulse$equity
)
#> # A tibble: 4 x 3
#>   instrument_id  held weight
#>   <chr>         <dbl>  <dbl>
#> 1 DEMO_01          30  0.316
#> 2 DEMO_02          40  0.270
#> 3 DEMO_03           0  0
#> 4 DEMO_04          20  0.214
```

### 7. Trade Only Outside A Band

A no-trade band compares each holding’s share of the whole account with
a reference mix and resizes only the names that drifted beyond the band.
Names inside the band keep their exact quantities.

``` r
banded_mix <- function(ctx, params) {
  reference <- params$reference
  current <- ctx$holding_value[names(reference)] / ctx$equity
  drifted <- abs(reference - current) > params$band
  ledgr_target_adjust(
    ctx,
    weights = reference[drifted],
    capital_base = "total_equity"
  )
}

reference <- c(DEMO_01 = 0.30, DEMO_02 = 0.30, DEMO_03 = 0.30)
banded_mix(book_pulse, list(reference = reference, band = 0.05))
#> <ledgr_target> [4 assets]
#> origin: helper=ledgr_target_adjust; capital_base=total_equity; capital_base_origin=supplied; invest_fraction=1
#> non-NA: 4/4
#> DEMO_01 DEMO_02 DEMO_03 DEMO_04
#>      30      40      36      20
```

The reference weights are shares of total equity, so the drifted names
are sized on `"total_equity"` with their reference weights unchanged.
Dividing them by their own sum would size them on a different budget
than the band was measured on.

### 8. Move Part Of The Way

A partial move closes a fraction `alpha` of the gap between the current
weights and a reference at each decision; `alpha = 1` is a full
rebalance toward the reference and `alpha = 0` holds. The fraction can
come from causal state in ordinary R, here a slower move when equity is
below a floor:

``` r
partial_move <- function(ctx, params) {
  alpha <- if (ctx$equity < params$equity_floor) params$slow else params$fast
  if (alpha == 0) return(ctx$hold())
  reference <- params$reference
  current <- ctx$holding_value[names(reference)] / ctx$equity
  ledgr_target_adjust(
    ctx,
    weights = (1 - alpha) * current + alpha * reference,
    capital_base = "total_equity"
  )
}

partial_move(book_pulse, list(
  reference = c(DEMO_01 = 0.25, DEMO_02 = 0.25, DEMO_03 = 0.25, DEMO_04 = 0.20),
  equity_floor = 5000, slow = 0.25, fast = 0.5
))
#> <ledgr_target> [4 assets]
#> origin: helper=ledgr_target_adjust; capital_base=total_equity; capital_base_origin=supplied; invest_fraction=1
#> non-NA: 4/4
#> DEMO_01 DEMO_02 DEMO_03 DEMO_04
#>      26      38      15      19
```

The schedule decides when the strategy is called; the strategy decides
how far to move at that call. No controller or follow-up order is
involved.

### 9. Size Against A Budget You Read First

Some weights depend on the budget they will be sized against. A rotation
that caps a new entrant at a fixed amount of cash needs the budget to
turn that amount into a weight, and the budget depends on which holdings
are kept and which are sold. `ledgr_adjust_basis()` resolves that once
and returns the budget and the current weights of the names to resize;
`ledgr_target_adjust()` then sizes against exactly that resolution.

``` r
capped_rotation <- function(ctx, params) {
  candidates <- base::setdiff(ctx$universe[ctx$buyable], params$core)
  picks <- ledgr_select_top(ctx$return_5, n = params$n, within = candidates)
  exit <- ctx$held & !(ctx$universe %in% c(picks, params$core))
  if (!length(picks)) return(ledgr_target_adjust(ctx, exit = exit))
  basis <- ledgr_adjust_basis(
    ctx,
    picks,
    capital_base = "remaining_equity",
    invest_fraction = params$invested,
    exit = exit
  )
  if (basis$budget == 0) return(ctx$hold())
  weights <- ledgr_weight_equal(picks)
  entrant <- !ctx$held[picks]
  weights[entrant] <- pmin(weights[entrant], params$entrant_cap / basis$budget)
  ledgr_target_adjust(ctx, weights = weights, basis = basis)
}

rotation_params <- list(core = "DEMO_01", n = 2, invested = 0.9, entrant_cap = 1000)
picks <- ledgr_select_top(
  book_pulse$return_5,
  n = 2,
  within = base::setdiff(book_pulse$universe[book_pulse$buyable], "DEMO_01")
)
ledgr_adjust_basis(
  book_pulse,
  picks,
  capital_base = "remaining_equity",
  invest_fraction = 0.9,
  exit = book_pulse$held & !(book_pulse$universe %in% c(picks, "DEMO_01"))
)
#> <ledgr_adjust_basis>
#> Capital base:    remaining_equity
#> Invest fraction: 0.9
#> Budget:          6169.776
#> Instruments:     DEMO_02, DEMO_03
#> Current weights:
#>   DEMO_02   DEMO_03
#> 0.4386232 0.0000000
capped_rotation(book_pulse, rotation_params)
#> <ledgr_target> [4 assets]
#> origin: helper=ledgr_target_adjust; capital_base=remaining_equity; capital_base_origin=supplied; invest_fraction=0.9
#> non-NA: 4/4
#> DEMO_01 DEMO_02 DEMO_03 DEMO_04
#>      30      45      12       0
```

`DEMO_01` is the core holding: it is neither resized nor sold, so its
value is reserved and the budget is 90% of what remains. `DEMO_04` is
held but not picked, so it is sold and reserves nothing. `DEMO_03` is
the entrant: its equal share of the budget would exceed 1,000, so its
weight is cut to 1,000 over the budget, while the held `DEMO_02` keeps
its equal share. The same target can be written with the bare verb by
restating the exits, the capital base and the fraction; the basis makes
it impossible for those to differ from the ones the cap was computed
against. A basis belongs to the pulse context it was prepared from and
is used within the same call. Strategies that need neither reading do
not need a basis.

## With A Changing Investment Universe

The examples above are already availability-aware because the snapshot
declares its expected session calendar. Their four-instrument universe
is constant, however. When membership changes over time, the set of
instruments you may invest in changes too;
`vignette("survivorship-bias", package = "ledgr")` shows one such run
end to end. Four things then work differently:

- `ctx$universe` can include an instrument you still hold but may no
  longer select, a *held nonmember*. `ctx$members` lists the instruments
  that are currently eligible.
- `ledgr_select_top(score, ..., within = ctx$buyable)` chooses only from
  the explicit buyable pool. Scores for held nonmembers remain ordinary
  values but are not ranked.
- A rebalance must say what happens to held index leavers. Use a
  specific character `keep`, or set `index_leavers = "keep"` or
  `"sell"`. When kept exposure makes total and remaining capital differ,
  choose the intended `capital_base` explicitly.
- A declared `asset_state` field appears in `ctx$state` as one typed
  vector aligned to `ctx$universe`. A departed instrument loses its
  value; a newly visible or re-entering instrument starts from the
  declared default.

Neither membership nor the `ctx$buyable` mask guarantees that an order
fills at the next open.

## Cleanup

``` r
close(top_momentum_run)
close(trend_momentum_run)
close(weekly_run)
close(trailing_run)
close(pulse)
close(first_pulse)
close(holding_pulse)
close(keep_pulse)
close(book_pulse)
ledgr_snapshot_close(snapshot)
```

## Where Next

- `vignette("minimum-variance", package = "ledgr")` builds a complete
  long-only minimum-variance strategy from causal history reads.
- `vignette("ttr-indicators", package = "ledgr")` declares TTR
  indicators such as RSI, Bollinger bands, and MACD.
- `vignette("strategy-development", package = "ledgr")` covers the
  strategy contract, `ctx$flat()` and `ctx$hold()`, and a first run.
- `vignette("sweeps", package = "ledgr")` compares parameter values such
  as `invested` and parameterized schedules systematically.
- `vignette("reproducibility", package = "ledgr")` explains preflight
  tiers and how to make strategy inputs explicit.
