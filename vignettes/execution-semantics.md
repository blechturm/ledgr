# How Targets Become Fills


<style>
.ledgr-diagram {
  margin: 1.25rem auto 1.5rem auto;
  text-align: center;
}
&#10;.ledgr-diagram .mermaid {
  display: inline-block;
  max-width: 100%;
}
&#10;.ledgr-diagram .mermaid svg {
  display: block;
  height: auto !important;
  margin-left: auto;
  margin-right: auto;
}
&#10;.ledgr-execution-diagram .mermaid svg {
  max-width: 920px !important;
}
</style>

You returned a target of 10 units. When does it trade, and at what
price? A backtest that fills it on the same bar you decided on can
quietly overstate your results.

This article shows how ledgr turns a target into a fill. You emit
holdings, not orders, and they fill at the next bar’s open, not the bar
you decided on. That one-bar rule is the no-lookahead boundary: it keeps
the simulation from trading on information it could not have had at
decision time. Read it when a fill surprises you, or before you trust a
result that trades on every bar.

<div class="ledgr-diagram ledgr-execution-diagram">

```mermaid
%%{init: {"theme": "base", "flowchart": {"nodeSpacing": 22, "rankSpacing": 24, "curve": "linear"}, "themeVariables": {"fontFamily": "system-ui, -apple-system, Segoe UI, sans-serif", "fontSize": "22px", "primaryColor": "#f8fafc", "primaryTextColor": "#1f2937", "primaryBorderColor": "#64748b", "lineColor": "#64748b", "tertiaryColor": "#eef2ff", "tertiaryTextColor": "#1f2937", "tertiaryBorderColor": "#64748b"}}}%%

flowchart LR
  pulse["Pulse t data"]
  target["Strategy target"]
  delta["Target delta"]
  fill["Next-open fill<br/>at t + 1"]
  ledger["Ledger state"]

  pulse --> target --> delta --> fill --> ledger
```

</div>

| Clock | Meaning |
|----|----|
| decision at pulse `t` | the strategy sees pulse-known close and feature values and returns desired holdings |
| execution at pulse `t + 1` | the target delta may fill at the next observed open |

A target produces no fill when there is no position change, when the
next execution bar is absent, when the target is refused by availability
or risk policy, or when the decision occurs on the final pulse and no
next bar exists. The diagnostics surface distinguishes these outcomes.

``` r
library(ledgr)
library(dplyr)

data("ledgr_demo_bars", package = "ledgr")
```

## The Lie A Backtest Can Tell You

Here is a momentum rule: hold one unit whenever a bar closes above its
open. The decision uses bar `t`’s close, which ledgr treats as
pulse-known information. The only open question is *when the resulting
position fills*.

Compare two fill rules on the same signal and the same bars. One fills
at the open of the bar you decided from; the other fills at the next
bar’s open, the way ledgr does.

``` r
window <- ledgr_demo_bars |>
  filter(
    instrument_id == "DEMO_01",
    between(ts_utc, ledgr_utc("2019-01-01"), ledgr_utc("2019-06-30"))
  )

timing <- window |>
  arrange(ts_utc) |>
  mutate(
    closed_up = close > open,
    fill_same_bar = (close - open) / open,
    fill_next_open = (lead(close) - lead(open)) / lead(open)
  ) |>
  filter(closed_up, !is.na(fill_next_open))

tibble::tibble(
  fill_rule = c("same bar you decided on", "next open (what ledgr does)"),
  mean_return = c(mean(timing$fill_same_bar), mean(timing$fill_next_open)),
  win_rate = c(mean(timing$fill_same_bar > 0), mean(timing$fill_next_open > 0))
)
#> # A tibble: 2 x 3
#>   fill_rule                   mean_return win_rate
#>   <chr>                             <dbl>    <dbl>
#> 1 same bar you decided on         0.00997    1
#> 2 next open (what ledgr does)     0.00155    0.559
```

Filling at the bar you decided from wins **100 percent** of the time.
That is not skill – you only ever bought bars you already knew had
closed up, so the profit was decided before the trade. A 100 percent win
rate is the signature of lookahead. The honest rule, next-open, wins
about half the time, because the next bar does not know what the last
one did.

ledgr does not allow this: a target decided on bar `t` always fills at
the open of bar `t + 1`. The rest of this article shows that rule in the
ledger.

## Targets Are Holdings, Not Orders

Returning `10` means “I want to hold 10 units”, not “buy 10 units every
bar”. If the current position already equals the target, there is no new
fill – only *changes* fill.

``` r
bars <- ledgr_demo_bars |>
  filter(
    instrument_id == "DEMO_01",
    between(ts_utc, ledgr_utc("2019-01-07"), ledgr_utc("2019-01-15"))
  )

hold_then_flat <- function(ctx, params) {
  targets <- ctx$flat()
  ts <- ledgr_utc(ctx$ts_utc)
  if (ts >= ledgr_utc("2019-01-08") && ts < ledgr_utc("2019-01-10")) {
    targets["DEMO_01"] <- 10
  }
  targets
}

snapshot <- ledgr_snapshot_from_df(
  bars,
  db_path = tempfile(fileext = ".duckdb"),
  snapshot_id = "execution-semantics"
)

exp <- ledgr_experiment(
  snapshot,
  hold_then_flat,
  opening = ledgr_opening(cash = 10000),
  cost_model = ledgr_cost_zero()
)

bt <- ledgr_run(
  exp,
  run_id = "how_targets_holdings",
  params = list()
)

ledgr_results(bt, what = "fills") |>
  select(ts_utc, side, qty, price)
#> # A tibble: 2 x 4
#>   ts_utc     side    qty price
#>   <date>     <chr> <dbl> <dbl>
#> 1 2019-01-09 BUY      10  88.4
#> 2 2019-01-11 SELL     10  88.8
```

The strategy asked to hold the position across two bars, but you see
only two fills: one to open the position and one to close it. The bars
in between asked for the same target, so nothing executed.

## The Fill Is At The Next Open

Look at the dates. The strategy set the target on January 8, using that
bar’s close. ledgr filled the buy at January 9’s open (88.4) – the next
bar – not at January 8’s close. When the target went flat on January 10,
the sell filled at January 11’s open.

The price you decide on is never the price you get. That is why a
strategy should read `ctx$close` and feature columns as pulse-known
*information*, not as executable prices. Each fill also carries a fee
set by the cost model; this article keeps costs at zero to isolate
timing (see `vignette("risk-and-cost", package = "ledgr")`).

Every run summary names both the decision clock and fill rule.
`Execution Clock: bar_native` means that a fixed basket uses its sealed
bar timestamps as the pulse axis. `Execution Clock: declared` means that
the snapshot supplied an authoritative session calendar. In either case,
a target decided on one pulse fills at the next executable pulse’s open.

## Targets Must Be Affordable

Try the same strategy with only USD 800 in cash. The January 9 purchase
would cost USD 884 for ten shares. The account cannot fund it, so ledgr
refuses the whole purchase. The strategy asks again at the next close.

``` r
small_exp <- ledgr_experiment(
  snapshot,
  hold_then_flat,
  opening = ledgr_opening(cash = 800),
  cost_model = ledgr_cost_zero()
)
small_bt <- ledgr_run(small_exp, run_id = "small_account")
completion <- summary(small_bt, what = "completion")
completion[c("completion_status", "insufficient_cash_count")]
#> $completion_status
#> [1] "DONE"
#>
#> $insufficient_cash_count
#> [1] 2

ledgr_results(small_bt, "diagnostics") |>
  filter(stage == "execution", outcome == "no_fill", reason_code == "insufficient_cash") |>
  select(instrument_id, decision_ts_utc, execution_ts_utc, reason_code)
#> # A tibble: 2 x 4
#>   instrument_id decision_ts_utc     execution_ts_utc    reason_code
#>   <chr>         <dttm>              <dttm>              <chr>
#> 1 DEMO_01       2019-01-08 00:00:00 2019-01-09 00:00:00 insufficient_cash
#> 2 DEMO_01       2019-01-09 00:00:00 2019-01-10 00:00:00 insufficient_cash
close(small_bt)
```

`DONE` means the run covered its window. Both attempts failed for lack
of cash. Each contributes one to the count shown by `print(small_bt)`
and `summary(small_bt)`. Only the primary reason counts. If a trading
halt already prevented execution, a secondary cash shortfall contributes
zero.

Size targets from `ctx$cash` and `ctx$equity`, or use
`ledgr_target_rebalance()` to express a portfolio allocation. A gap at
the next open or a fee can still put a purchase beyond the account’s
reach.

## A Target On The Final Bar Cannot Fill

A target change on the final pulse is valid strategy output, but there
is no later pulse where ledgr can simulate the next-open fill. ledgr
leaves the ledger unchanged and records a structured
`final_pulse_no_execution` diagnostic for each affected instrument. It
does not warn.

``` r
final_bar_strategy <- function(ctx, params) {
  targets <- ctx$flat()
  if (ledgr_utc(ctx$ts_utc) == ledgr_utc("2019-01-15")) {
    targets["DEMO_01"] <- 10
  }
  targets
}

final_exp <- ledgr_experiment(
  snapshot,
  final_bar_strategy,
  opening = ledgr_opening(cash = 10000),
  cost_model = ledgr_cost_zero()
)

final_bt <- ledgr_run(
  final_exp,
  run_id = "how_targets_final_bar",
  params = list()
)

nrow(ledgr_results(final_bt, what = "fills"))
#> [1] 0
```

No fill is recorded. Instead, `ledgr_results(final_bt, "diagnostics")`
records `final_pulse_no_execution` for each target that required a
trade. If that final target matters, extend the snapshot by one
executable bar and run again. Do not treat the diagnostic as a completed
trade. This condition does not warn: it is ordinary structured evidence
that the requested execution opportunity did not exist.

## Zero Fills And Zero Trades Are Different

Zero fills means no execution occurred. Non-empty fills with zero trades
means the run opened or added to a position but no fill closed any
quantity inside the sample.

``` r
open_and_hold <- function(ctx, params) {
  targets <- ctx$flat()
  if (ledgr_utc(ctx$ts_utc) >= ledgr_utc("2019-01-08")) {
    targets["DEMO_01"] <- 10
  }
  targets
}

open_exp <- ledgr_experiment(
  snapshot,
  open_and_hold,
  opening = ledgr_opening(cash = 10000),
  cost_model = ledgr_cost_zero()
)

open_bt <- ledgr_run(
  open_exp,
  run_id = "how_targets_open_position",
  params = list()
)
```

``` r
tibble(
  case = c(
    "opened and closed",
    "opened and still held",
    "final target cannot fill"
  ),
  fills = c(
    nrow(ledgr_results(bt, what = "fills")),
    nrow(ledgr_results(open_bt, what = "fills")),
    nrow(ledgr_results(final_bt, what = "fills"))
  ),
  trades = c(
    nrow(ledgr_results(bt, what = "trades")),
    nrow(ledgr_results(open_bt, what = "trades")),
    nrow(ledgr_results(final_bt, what = "trades"))
  )
)
#> # A tibble: 3 x 3
#>   case                     fills trades
#>   <chr>                    <int>  <int>
#> 1 opened and closed            2      1
#> 2 opened and still held        1      0
#> 3 final target cannot fill     0      0
```

The first run has two fills and one realized trade: one fill opens and
the next closes the position. The open-position run has one fill and
zero trades because the position remains open. The final-target run has
neither. Start with fills when you debug execution. Trades are derived
from fills, not from target changes: a trade row is a fill that closes
quantity, fully or in part, and realizes PnL. A rebalance that trims a
position therefore records a trade. ledgr has no paired entry/exit trade
table.

The distinction is also visible in accounting. A closing fill carries
`realized_pnl`; an open position remains in the equity curve’s
`positions_value` even though it has no closed trade.

``` r
bind_rows(
  `opened and closed` = ledgr_results(bt, what = "fills") |>
    select(action, realized_pnl),
  `opened and still held` = ledgr_results(open_bt, what = "fills") |>
    select(action, realized_pnl),
  .id = "case"
)
#> # A tibble: 3 x 3
#>   case                  action realized_pnl
#>   <chr>                 <chr>         <dbl>
#> 1 opened and closed     OPEN           0
#> 2 opened and closed     CLOSE          4.10
#> 3 opened and still held OPEN           0

bind_rows(
  `opened and closed` = ledgr_results(bt, what = "equity") |>
    slice_tail(n = 1),
  `opened and still held` = ledgr_results(open_bt, what = "equity") |>
    slice_tail(n = 1),
  .id = "case"
) |>
  select(case, positions_value, equity)
#> # A tibble: 2 x 3
#>   case                  positions_value equity
#>   <chr>                           <dbl>  <dbl>
#> 1 opened and closed                  0  10004.
#> 2 opened and still held            870.  9987.
```

The closed position left its profit in cash, so its equity is about
10,004 with nothing held. The held position is valued at its last close,
870 against the 884 it cost, so its equity of about 9,987 carries an
unrealized loss that no trade has booked yet.

## Try It

> [!TIP]
>
> ### Try it
>
> In the momentum comparison above, replace `lead(close)` and `lead(open)`
> with a two-bar lead (`lead(close, 2)`, `lead(open, 2)`). Does the
> next-open win rate stay near a coin flip? Then change the signal to
> `close < open` (hold on down bars). Does the same-bar rule still win 100
> percent of the time, and why?


## Where Next

- For what ledgr ships today and the direction toward paper and live
  trading, read `vignette("research-to-production", package = "ledgr")`.
- For the cost and risk policy applied at the fill, read
  `vignette("risk-and-cost", package = "ledgr")`.
- For ledger, fills, trades, equity, and metrics, read
  `vignette("metrics-and-accounting", package = "ledgr")`.
