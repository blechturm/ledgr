# WS11a console gallery

[Findings](README.md) · [Method and export inventory](inventory.md) · [Recreate the objects](capture.R)

Choose a chapter, then expand a case. The first code block shows the expression evaluated with the fixture bindings in the script. Its result class and visibility precede the return from automatic printing. A dash means no automatic print. Conditions follow console output. R and pillar set the requested widths. A terminal may wrap longer lines.

Matching displays appear once. More than 125 lines are excerpted with an omission count. Local database paths are masked and trailing spaces trimmed. Generated identifiers and elapsed times can differ on rerun.

- [Data and strategy](#data-and-strategy)
- [Three bars and three outcomes](#three-bars-and-three-outcomes)
- [Calendar, history and incomplete valuation](#calendar-history-and-incomplete-valuation)
- [Runs and readers](#runs-and-readers)
- [Sweep and selection](#sweep-and-selection)
- [Native results at scale](#native-results-at-scale)
- [Validation and scale](#validation-and-scale)
- [Copied store without TTR](#copied-store-without-ttr)

## Start with a question

| Can I tell… | First view | Follow the evidence |
| --- | --- | --- |
| why a purchase is missing? | [Backtest](#refused) | [Explanation](#one-decision) · [Columns](#refused-focused) · [Timing](#refused-timing) |
| which dates contributed? | [Prototype](#test-median) | [Without carry](#values-raw) · [Default](#values-default) |
| why a return stops early? | [Run list](#incomplete-list) | [Completion](#incomplete-completion) · [Valuation](#incomplete-valuation) |
| which candidate failed? | [Four visible rows](#truncated) | [Failed row](#failed-only) · [Cause](#failure-reason) |
| who won the fold? | [Session](#walk) | [Winner](#winner) · [Returns](#fold-outcomes) |
| why a run was promoted? | [Stored context](#promotion) | [Author’s note](#note) |
| what came with a local copy? | [Reopened book](#reopened) | [Metadata](#metadata) · [Source](#copied-source) · [Equity](#copied-equity) |

## Data and strategy

<a id="snapshot"></a>

<details>
<summary><strong>snapshot</strong> · ledgr snapshot · 9 / 9 lines</summary>

```r
s
```

Result `ledgr_snapshot` (visible) · Print return `ledgr_snapshot invisible`

**80 and 120 columns**

```text
ledgr_snapshot
==============
Bars:         10
Instruments:  1
Date Range:   2025-01-06T00:00:00Z to 2025-01-17T00:00:00Z
Database:     <scratch>/author.duckdb
Snapshot ID:  weeks
Hash rule:    5 (verified in this process)
Connection:  Closed (opens on-demand)
```

</details>

<a id="snapshot-summary"></a>

<details>
<summary><strong>snapshot-summary</strong> · ledgr snapshot · 13 / 13 lines</summary>

```r
summary(s)
```

Result `ledgr_snapshot` (invisible) · Print return `-`

**80 and 120 columns**

```text
ledgr_snapshot
==============
Bars:         10
Instruments:  1
Date Range:   2025-01-06T00:00:00Z to 2025-01-17T00:00:00Z
Database:     <scratch>/author.duckdb
Snapshot ID:  weeks
Hash rule:    5 (verified in this process)
Connection:  Open

Per-Instrument Summary:
  instrument_id n_bars start_date   end_date
1           AAA     10 2025-01-06 2025-01-17
```

</details>

<a id="after-summary"></a>

<details>
<summary><strong>after-summary</strong> · ledgr snapshot · 9 / 9 lines</summary>

```r
s
```

Result `ledgr_snapshot` (visible) · Print return `ledgr_snapshot invisible`

**80 and 120 columns**

```text
ledgr_snapshot
==============
Bars:         10
Instruments:  1
Date Range:   2025-01-06T00:00:00Z to 2025-01-17T00:00:00Z
Database:     <scratch>/author.duckdb
Snapshot ID:  weeks
Hash rule:    5 (verified in this process)
Connection:  Closed (opens on-demand)
```

</details>

<a id="experiment"></a>

<details>
<summary><strong>experiment</strong> · ledgr experiment · 13 / 13 lines</summary>

```r
ex
```

Result `ledgr_experiment` (visible) · Print return `ledgr_experiment invisible`

**80 and 120 columns**

```text
ledgr_experiment
================
Snapshot ID: weeks
Database:    <scratch>/author.duckdb
Universe:    1 instrument
Features:    0 fixed
Opening:     cash=1000, positions=0
Costs:       supplied; ledgr cost model: zero cost (hash 682084b5d870)
Quantity steps: whole units (default).
Clock:       bar_native
Price basis: split_adjusted (declared)
Metrics:     US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)
Strategy schedule: every pulse
```

</details>

<a id="plan"></a>

<details>
<summary><strong>plan</strong> · ledgr experiment plan · 11 / 11 lines</summary>

```r
ledgr_experiment_plan(ex)
```

Result `ledgr_experiment_plan/list` (visible) · Print return `ledgr_experiment_plan invisible`

**80 and 120 columns**

```text
ledgr experiment plan
Execution clock: bar_native
Price basis:  split_adjusted (declared)
Metrics:      US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)
Opening:      supplied; cash=1000, positions=0
Costs:        supplied; ledgr cost model: zero cost (hash 682084b5d870)
Quantity steps: whole units (default).
Strategy schedule: every pulse
Declared assumptions:
  held_terminal_position.default  last_permissible (default)
  frozen_terminal_position        write_off (default)
```

</details>

<a id="preflight"></a>

<details>
<summary><strong>preflight</strong> · ledgr strategy preflight · 6 / 6 lines</summary>

```r
ledgr_strategy_preflight(position)
```

Result `ledgr_strategy_preflight` (visible) · Print return `ledgr_strategy_preflight invisible`

**80 and 120 columns**

```text
ledgr Strategy Preflight
=========================

Tier:    tier_1
Allowed: TRUE
Reason:  Static preflight checked source and lexical bindings.
```

</details>

<a id="opening"></a>

<details>
<summary><strong>opening</strong> · ledgr opening · 5 / 5 lines</summary>

```r
ledgr_opening(1000)
```

Result `ledgr_opening` (visible) · Print return `ledgr_opening invisible`

**80 and 120 columns**

```text
ledgr_opening
==============
Cash:       1000
Date:       <auto>
Positions:  0
```

</details>

<a id="cost"></a>

<details>
<summary><strong>cost</strong> · ledgr cost zero · 20 / 20 lines</summary>

```r
ledgr_cost_zero()
```

Result `ledgr_cost_zero/ledgr_cost_model` (visible) · Print return `ledgr_cost_zero invisible`

**80 and 120 columns**

```text
$cost_schema_version
[1] 1

$type_id
[1] "zero"

$version
[1] 1

$stage
[1] "identity"

$args
list()

$children
list()

attr(,"class")
[1] "ledgr_cost_zero"  "ledgr_cost_model"
```

</details>

<a id="cost-description"></a>

<details>
<summary><strong>cost-description</strong> · character · 1 / 1 lines</summary>

```r
ledgr_cost_describe(ledgr_cost_zero())
```

Result `character` (visible) · Print return `character invisible`

**80 and 120 columns**

```text
[1] "ledgr cost model: zero cost (hash 682084b5d870)"
```

</details>

<a id="timing"></a>

<details>
<summary><strong>timing</strong> · ledgr timing next open · 14 / 14 lines</summary>

```r
ledgr_timing_next_open()
```

Result `ledgr_timing_next_open/ledgr_timing_model` (visible) · Print return `ledgr_timing_next_open invisible`

**80 and 120 columns**

```text
$timing_schema_version
[1] 1

$type_id
[1] "next_open"

$version
[1] 1

$args
list()

attr(,"class")
[1] "ledgr_timing_next_open" "ledgr_timing_model"
```

</details>

<a id="actions-policy"></a>

<details>
<summary><strong>actions-policy</strong> · ledgr corporate action policy · 46 / 46 lines</summary>

```r
ledgr_corporate_actions_research()
```

Result `ledgr_corporate_action_policy/list` (visible) · Print return `ledgr_corporate_action_policy invisible`

**80 and 120 columns**

```text
$policy_schema_version
[1] 2

$cash_amount
[1] "gross"

$cash_posting
[1] "effective_close"

$held_terminal_position
           default
"last_permissible"

$unsupported_quantity
[1] "report_only"

$frozen_terminal_position
[1] "write_off"

$haircut
NULL

$identity
$identity$cash_amount
[1] "ledgr.corporate_action.cash_amount.gross.v001"

$identity$cash_posting
[1] "ledgr.corporate_action.cash_posting.effective_close.v001"

$identity$held_terminal_position
$identity$held_terminal_position$labels
[1] "default"

$identity$held_terminal_position$policy_ids
[1] "ledgr.corporate_action.held_terminal_position.last_permissible.v002"


$identity$unsupported_quantity
[1] "ledgr.corporate_action.unsupported_quantity.report_only.v002"

$identity$frozen_terminal_position
[1] "ledgr.corporate_action.frozen_terminal_position.write_off.v001"


attr(,"class")
[1] "ledgr_corporate_action_policy" "list"
```

</details>

<a id="retention"></a>

<details>
<summary><strong>retention</strong> · ledgr sweep retention · 11 / 11 lines</summary>

```r
ledgr_sweep_retention()
```

Result `ledgr_sweep_retention/list` (visible) · Print return `ledgr_sweep_retention invisible`

**80 and 120 columns**

```text
$retention_schema_version
[1] 2

$returns
[1] "none"

$trades
[1] "none"

attr(,"class")
[1] "ledgr_sweep_retention" "list"
```

</details>

<a id="steps"></a>

<details>
<summary><strong>steps</strong> · list · 1 / 1 lines</summary>

```r
ledgr_cost_steps(ledgr_cost_zero())
```

Result `list` (visible) · Print return `list invisible`

**80 and 120 columns**

```text
list()
```

</details>

<a id="schedule"></a>

<details>
<summary><strong>schedule</strong> · ledgr strategy schedule rule · 11 / 11 lines</summary>

```r
ledgr_schedule_month_end()
```

Result `ledgr_strategy_schedule_rule/list` (visible) · Print return `ledgr_strategy_schedule_rule invisible`

**80 and 120 columns**

```text
$type_id
[1] "month_end"

$version
[1] 1

$args
list()

attr(,"class")
[1] "ledgr_strategy_schedule_rule" "list"
```

</details>

<a id="strategy-result"></a>

<details>
<summary><strong>strategy-result</strong> · list · 12 / 12 lines</summary>

```r
ledgr_strategy_result(c(AAA = 1))
```

Result `list` (visible) · Print return `list invisible`

**80 and 120 columns**

```text
$targets
AAA
  1

$state_update
list()
attr(,"class")
[1] "ledgr_strategy_state_patch"

$intent_reason
NULL

```

</details>

<a id="contracts"></a>

<details>
<summary><strong>contracts</strong> · tbl df · 4 / 4 lines</summary>

```r
ledgr_feature_contracts(list(ledgr_ind_sma(3)))
```

Result `tbl_df/tbl/data.frame` (visible) · Print return `tbl_df invisible`

**80 and 120 columns**

```text
# A tibble: 1 × 5
  alias feature_id source requires_bars stable_after
  <chr> <chr>      <chr>          <int>        <int>
1 <NA>  sma_3      ledgr              3            3
```

</details>

<a id="risk"></a>

<details>
<summary><strong>risk</strong> · ledgr risk long only · 5 / 5 lines</summary>

```r
ledgr_risk_long_only()
```

Result `ledgr_risk_long_only/ledgr_risk_model` (visible) · Print return `ledgr_risk_long_only invisible`

**80 and 120 columns**

```text
ledgr risk chain
================
Steps: 1
1. long_only
Hash:  d94bdf234a6a
```

</details>

<a id="calendar"></a>

<details>
<summary><strong>calendar</strong> · ledgr calendar · 7 / 7 lines</summary>

```r
ledgr_calendar_us_equity()
```

Result `ledgr_calendar` (visible) · Print return `ledgr_calendar invisible`

**80 and 120 columns**

```text
ledgr_calendar
==============
Label:          US equity daily
Source:         us_equity
Days/year:      252
Bars/day:       1
Bars/year:      252
```

</details>

<a id="metrics-setup"></a>

<details>
<summary><strong>metrics-setup</strong> · ledgr metric context · 6 / 6 lines</summary>

```r
ledgr_metric_us_equity()
```

Result `ledgr_metric_context` (visible) · Print return `ledgr_metric_context invisible`

**80 and 120 columns**

```text
ledgr_metric_context
====================
Version:        1
Risk-free rate: 0.0000%
Calendar:       US equity daily (252 days/year * 1 bars/day = 252 bars/year)
Hash:           1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40
```

</details>

<a id="risk-free"></a>

<details>
<summary><strong>risk-free</strong> · ledgr risk free rate · 4 / 4 lines</summary>

```r
ledgr_risk_free_rate(0.03)
```

Result `ledgr_risk_free_rate` (visible) · Print return `ledgr_risk_free_rate invisible`

**80 and 120 columns**

```text
ledgr_risk_free_rate
=====================
Source:      manual
Annual rate: 3.0000%
```

</details>

<a id="valuation"></a>

<details>
<summary><strong>valuation</strong> · ledgr valuation policy · 3 / 3 lines</summary>

```r
ledgr_valuation_stale(2)
```

Result `ledgr_valuation_policy/list` (visible) · Print return `ledgr_valuation_policy invisible`

**80 and 120 columns**

```text
ledgr stale-valuation policy
Maximum age: 2 sessions
Exhausted marks: freeze
```

</details>

<a id="carry"></a>

<details>
<summary><strong>carry</strong> · ledgr history policy · 5 / 5 lines</summary>

```r
ledgr_history_policy()
```

Result `ledgr_history_policy` (visible) · Print return `ledgr_history_policy invisible`

**80 and 120 columns**

```text
ledgr_history_policy
====================
Price carry: 5 expected sessions
Output carry: disabled expected sessions
Segment limit: default
```

</details>

<a id="parameter"></a>

<details>
<summary><strong>parameter</strong> · ledgr param ref · 3 / 3 lines</summary>

```r
ledgr_param("qty")
```

Result `ledgr_param_ref` (visible) · Print return `ledgr_param_ref invisible`

**80 and 120 columns**

```text
ledgr_param
===========
Name: qty
```

</details>

<a id="universe"></a>

<details>
<summary><strong>universe</strong> · ledgr universe rule · 2 / 2 lines</summary>

```r
ledgr_universe_members("U")
```

Result `ledgr_universe_rule/list` (visible) · Print return `ledgr_universe_rule invisible`

**80 and 120 columns**

```text
ledgr membership-universe rule
Universe ID: U
```

</details>

<a id="indicator"></a>

<details>
<summary><strong>indicator</strong> · ledgr indicator · 8 / 8 lines</summary>

```r
ledgr_ind_sma(3)
```

Result `ledgr_indicator` (visible) · Print return `ledgr_indicator invisible`

**80 and 120 columns**

```text
ledgr indicator
  ID:            sma_3
  Requires bars: 3
  Stable after:  3
  Series fn:     yes
  History class: bounded (package catalogue)
  Required:      close
  Input carry:   eligible (package catalogue)
```

</details>

<a id="bundle"></a>

<details>
<summary><strong>bundle</strong> · ledgr indicator bundle · 9 / 9 lines</summary>

```r
ledgr_ind_ttr_outputs("BBands", "close", n = 3)
```

Result `ledgr_indicator_bundle` (visible) · Print return `ledgr_indicator_bundle invisible`

**80 and 120 columns**

```text
ledgr_indicator_bundle
======================
Features: 4
Source:   TTR
Family:   BBands
  bbands_dn
  bbands_mavg
  bbands_up
  bbands_pctb
```

</details>

<a id="map"></a>

<details>
<summary><strong>map</strong> · ledgr feature map · 4 / 4 lines</summary>

```r
ledgr_feature_map(short = ledgr_ind_sma(3))
```

Result `ledgr_feature_map` (visible) · Print return `ledgr_feature_map invisible`

**80 and 120 columns**

```text
ledgr_feature_map
=================
Features: 1
  short -> sma_3
```

</details>

<a id="development"></a>

<details>
<summary><strong>development</strong> · ledgr indicator dev · 5 / 5 lines</summary>

```r
tool
```

Result `ledgr_indicator_dev` (visible) · Print return `ledgr_indicator_dev invisible`

**80 and 120 columns**

```text
ledgr Indicator Development Session
Instrument: AAA
Window End: 2025-01-15T00:00:00Z
Lookback:   5
Rows:       5
```

</details>

<a id="pulse"></a>

<details>
<summary><strong>pulse</strong> · ledgr pulse context · 9 / 9 lines</summary>

```r
pulse
```

Result `ledgr_pulse_context` (visible) · Print return `ledgr_pulse_context invisible`

**80 and 120 columns**

```text
ledgr Pulse Snapshot
Timestamp: 2025-01-15T00:00:00Z
Universe:  AAA
Cash:      100000
Equity:    100000
Positions: 0 nonzero
State:     none
Daxis:     1 instruments
Features:  1 columns
```

</details>

<a id="pulse-str"></a>

<details>
<summary><strong>pulse-str</strong> · ledgr pulse context · 28 / 28 lines</summary>

```r
str(pulse)
```

Result `ledgr_pulse_context` (invisible) · Print return `-`

**80 and 120 columns**

```text
List of 27 pulse-frozen fields
 $ run_id
 $ ts_utc
 $ universe
 $ cash
 $ equity
 $ seed
 $ pulse_seed
 $ state
 $ members
 $ flat
 $ hold
 $ open
 $ high
 $ low
 $ close
 $ volume
 $ position
 $ held
 $ member
 $ buyable
 $ holding_value
 $ entry_price
 $ entry_at
 $ exit_at
 $ bars_since_entry
 $ bars_since_exit
 $ sma_3
```

</details>

<a id="pulse-features"></a>

<details>
<summary><strong>pulse-features</strong> · tbl df · 4 / 4 lines</summary>

```r
ledgr_pulse_features(pulse)
```

Result `tbl_df/tbl/data.frame` (visible) · Print return `tbl_df invisible`

**80 and 120 columns**

```text
# A tibble: 1 × 5
  ts_utc              instrument_id feature_id feature_value alias
  <dttm>              <chr>         <chr>              <dbl> <chr>
1 2025-01-15 00:00:00 AAA           sma_3               105. <NA>
```

</details>

<a id="pulse-wide"></a>

<details>
<summary><strong>pulse-wide</strong> · tbl df · 6 / 5 lines</summary>

```r
ledgr_pulse_wide(pulse)
```

Result `tbl_df/tbl/data.frame` (visible) · Print return `tbl_df invisible`

**80 columns**

```text
# A tibble: 1 × 9
  ts_utc                cash equity AAA__ohlcv_open AAA__ohlcv_high
  <dttm>               <dbl>  <dbl>           <dbl>           <dbl>
1 2025-01-15 00:00:00 100000 100000             104             104
# ℹ 4 more variables: AAA__ohlcv_low <dbl>, AAA__ohlcv_close <dbl>,
#   AAA__ohlcv_volume <dbl>, AAA__feature_sma_3 <dbl>
```

**120 columns**

```text
# A tibble: 1 × 9
  ts_utc                cash equity AAA__ohlcv_open AAA__ohlcv_high AAA__ohlcv_low AAA__ohlcv_close AAA__ohlcv_volume
  <dttm>               <dbl>  <dbl>           <dbl>           <dbl>          <dbl>            <dbl>             <dbl>
1 2025-01-15 00:00:00 100000 100000             104             104            104              104              1000
# ℹ 1 more variable: AAA__feature_sma_3 <dbl>
```

</details>

<a id="unbound-history"></a>

<details>
<summary><strong>unbound-history</strong> · error · 1 / 1 lines</summary>

```r
ledgr_history_frame(pulse, bar = "close", lookback = 5)
```

Result `error` (condition) · Print return `-`

**80 and 120 columns**

```text
ledgr_history_unavailable Causal history is available only in a strategy pulse context from a run, sweep or walk-forward, or ledgr_pulse_snapshot() called with a ledgr_experiment. The snapshot-and-universe pulse form has no experiment-bound history.
```

</details>

<a id="basis"></a>

<details>
<summary><strong>basis</strong> · ledgr adjust basis · 8 / 8 lines</summary>

```r
ledgr_adjust_basis(pulse, "AAA", "total_equity")
```

Result `ledgr_adjust_basis` (visible) · Print return `ledgr_adjust_basis invisible`

**80 and 120 columns**

```text
<ledgr_adjust_basis>
Capital base:    total_equity
Invest fraction: 1
Budget:          1e+05
Instruments:     AAA
Current weights:
AAA
  0
```

</details>

<a id="signal"></a>

<details>
<summary><strong>signal</strong> · ledgr signal · 4 / 4 lines</summary>

```r
ledgr_signal(c(AAA = 0.1, BBB = NA_real_))
```

Result `ledgr_signal/numeric` (visible) · Print return `ledgr_signal invisible`

**80 and 120 columns**

```text
<ledgr_signal> [2 assets]
non-NA: 1/2
AAA BBB
0.1  NA
```

</details>

<a id="selection"></a>

<details>
<summary><strong>selection</strong> · ledgr selection · 4 / 4 lines</summary>

```r
ledgr_selection(c(AAA = TRUE, BBB = FALSE))
```

Result `ledgr_selection/logical` (visible) · Print return `ledgr_selection invisible`

**80 and 120 columns**

```text
<ledgr_selection> [2 assets]
1 selected
  AAA   BBB
 TRUE FALSE
```

</details>

<a id="target"></a>

<details>
<summary><strong>target</strong> · ledgr target · 4 / 4 lines</summary>

```r
ledgr_target(c(AAA = 1, BBB = 0))
```

Result `ledgr_target/numeric` (visible) · Print return `ledgr_target invisible`

**80 and 120 columns**

```text
<ledgr_target> [2 assets]
non-NA: 2/2
AAA BBB
  1   0
```

</details>

<a id="weights"></a>

<details>
<summary><strong>weights</strong> · ledgr weights · 4 / 4 lines</summary>

```r
ledgr_weights(c(AAA = 0.5, BBB = 0.5))
```

Result `ledgr_weights/numeric` (visible) · Print return `ledgr_weights invisible`

**80 and 120 columns**

```text
<ledgr_weights> [2 assets]
non-NA: 2/2
AAA BBB
0.5 0.5
```

</details>

## Three bars and three outcomes

<a id="empty"></a>

<details>
<summary><strong>empty</strong> · ledgr run list · 7 / 7 lines</summary>

```r
ledgr_run_list(s)
```

Result `ledgr_run_list/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_run_list invisible`

**80 and 120 columns**

```text
# ledgr run list
# A tibble: 0 × 10
# ℹ 10 variables: run_id <chr>, label <chr>, tags <chr>, status <chr>, final_equity <lgl>, total_return <chr>, complete_performance <lgl>, achieved_end_utc <dttm>, valuation_state <chr>, reproducibility_level <lgl>

# i 0 runs attempted: 0 done, 0 incomplete, 0 failed.
# i Full identity and telemetry columns remain available on this tibble.
# i Inspect one run with ledgr_run_info(snapshot, run_id).
```

</details>

<a id="flat"></a>

<details>
<summary><strong>flat</strong> · ledgr backtest · 21 / 21 lines</summary>

```r
bt
```

Result `ledgr_backtest/ledgr_run` (visible) · Print return `ledgr_backtest invisible`

**80 and 120 columns**

```text
ledgr Backtest Results
======================

Run ID:                            flat
Period:                            2025-01-06 to 2025-01-08
Execution Clock:                   bar_native
Opening Cash:                      $100.00
Final Equity:                      $100.00
Total Return:                      0.00%
Max Drawdown:                      0.00%
Closed Trades:                     0
  Cash refusals (insufficient_cash): 0
Sizing coverage (pooled):          N/A
Final actual invested exposure:    0.00%
Sizing intent coverage:            unavailable (raw quantity targets)
Metric Calendar:                   US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)

Economic events: NOT SUPPLIED - returns may omit distributions
Price basis: split_adjusted (declared)

Use summary(bt) for metrics and evidence
```

</details>

<a id="flat-summary"></a>

<details>
<summary><strong>flat-summary</strong> · ledgr backtest · 60 / 60 lines</summary>

```r
summary(bt)
```

Result `ledgr_backtest/ledgr_run` (invisible) · Print return `-`

**80 and 120 columns**

```text
ledgr Backtest Summary
======================

Performance Metrics:
  Total Return:        0.00%
  Annualized Return:   0.00%
  Max Drawdown:        0.00%

Risk Metrics:
  Risk-Free Rate:      0.00% annual
  Annualization:       252 periods/year (US equity daily (default))
  Volatility (annual): 0.00%
  Sharpe Ratio:        N/A

Trade Statistics:
  Closed Trades:       0
  Win Rate:            N/A (no trades)
  Avg Trade:           N/A (no trades)

Exposure:
  Time in Market:      0.00%
  Cash refusals (insufficient_cash): 0

Sizing Evidence:
  Decision clock:                    accepted decision mark
  Currency:                          USD
  Aggregation:                       exposure-weighted across priced sizing rows
  Evidenced decisions (may overlap): 0
  Decisions with unavailable intent: 3
  Decisions with no sizing instruction: 0
  Rounded-to-zero instructions:      0
  Coverage (pooled):                 N/A
  Coverage (minimum decision):       N/A
  Coverage (last decision):          N/A
  Final actual invested exposure:    0.00% (final valued pulse)
  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):
    Requested value:                 NA
    Post-guard pre-floor value:       NA
    Rounded value:                   NA
    Rounding difference:             NA

Execution Evidence:
  Execution Clock:      bar_native
  Fill Timing:         dense_bar_timestamp
  Quantity steps: whole units (default).

Completion Evidence:
  Status:           DONE
  Requested Window: 2025-01-06T00:00:00Z to 2025-01-08T00:00:00Z
  Achieved Window:  2025-01-06T00:00:00Z to 2025-01-08T00:00:00Z
  Stop Reason:      none
  Last Fully Valued: 2025-01-08T00:00:00Z
  Last Executed:    unknown
  Performance:       complete
  Affected IDs:      none recorded

Corporate-Action Evidence:
Economic events: NOT SUPPLIED - returns may omit distributions
Price basis: split_adjusted (declared)
  Full policy record: ledgr_corporate_action_summary(bt)
```

</details>

<a id="flat-why"></a>

<details>
<summary><strong>flat-why</strong> · ledgr run explanation · 10 / 9 lines</summary>

```r
ledgr_run_explain(bt, "AAA")
```

Result `ledgr_run_explanation/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_run_explanation invisible`

**80 columns**

```text
Decision explanation | 3 rows | 23 columns
# A tibble: 3 × 7
  instrument_id ts_utc              target_after_risk execution_ts_utc
  <chr>         <dttm>                          <dbl> <dttm>
1 AAA           2025-01-06 00:00:00                 0 NA
2 AAA           2025-01-07 00:00:00                 0 NA
3 AAA           2025-01-08 00:00:00                 0 NA
# ℹ 3 more variables: execution_outcome <chr>, execution_reason <chr>,
#   resulting_position <dbl>
Use tibble::as_tibble(x) for all rows, intent and reasons.
```

**120 columns**

```text
Decision explanation | 3 rows | 23 columns
# A tibble: 3 × 7
  instrument_id ts_utc              target_after_risk execution_ts_utc execution_outcome execution_reason
  <chr>         <dttm>                          <dbl> <dttm>           <chr>             <chr>
1 AAA           2025-01-06 00:00:00                 0 NA               no_action         no_target_change
2 AAA           2025-01-07 00:00:00                 0 NA               no_action         no_target_change
3 AAA           2025-01-08 00:00:00                 0 NA               no_action         no_target_change
# ℹ 1 more variable: resulting_position <dbl>
Use tibble::as_tibble(x) for all rows, intent and reasons.
```

</details>

<a id="flat-completion"></a>

<details>
<summary><strong>flat-completion</strong> · ledgr run completion · 13 / 13 lines</summary>

```r
ledgr_run_completion(bt)
```

Result `ledgr_run_completion/list` (visible) · Print return `ledgr_run_completion invisible`

**80 and 120 columns**

```text
Completion Evidence:
  Status:           DONE
  Requested Window: 2025-01-06T00:00:00Z to 2025-01-08T00:00:00Z
  Achieved Window:  2025-01-06T00:00:00Z to 2025-01-08T00:00:00Z
  Stop Reason:      none
  Last Fully Valued: 2025-01-08T00:00:00Z
  Last Executed:    unknown
  Performance:       complete
  Affected IDs:      none recorded

  Cash refusals (insufficient_cash): 0
  Affected Exposure: unknown
  Exposure Basis:    unknown
```

</details>

<a id="flat-fills"></a>

<details>
<summary><strong>flat-fills</strong> · ledgr result fills · 4 / 3 lines</summary>

```r
ledgr_results(bt, "fills")
```

Result `ledgr_result_fills/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_fills invisible`

**80 columns**

```text
# A tibble: 0 × 10
# ℹ 10 variables: event_seq <int>, ts_utc <date>,
#   recording_pulse_ts_utc <dttm>, instrument_id <chr>, side <chr>, qty <dbl>,
#   price <dbl>, fee <dbl>, realized_pnl <dbl>, action <chr>
```

**120 columns**

```text
# A tibble: 0 × 10
# ℹ 10 variables: event_seq <int>, ts_utc <date>, recording_pulse_ts_utc <dttm>, instrument_id <chr>, side <chr>,
#   qty <dbl>, price <dbl>, fee <dbl>, realized_pnl <dbl>, action <chr>
```

</details>

<a id="flat-diagnostics"></a>

<details>
<summary><strong>flat-diagnostics</strong> · ledgr result diagnostics · 15 / 13 lines</summary>

```r
ledgr_results(bt, "diagnostics")
```

Result `ledgr_result_diagnostics/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_diagnostics invisible`

**80 columns**

```text
# A tibble: 7 × 22
  run_id diagnostic_seq ts_utc     instrument_id stage       outcome reason_code
  <chr>           <int> <date>     <chr>         <chr>       <chr>   <chr>
1 flat                1 2025-01-06 ""            sizing      unavai… sizing_int…
2 flat                2 2025-01-06 "AAA"         decision    record… decision_r…
3 flat                3 2025-01-06 ""            reconcilia… reconc… affordabil…
4 flat                4 2025-01-07 "AAA"         decision    record… decision_r…
5 flat                5 2025-01-07 ""            reconcilia… reconc… affordabil…
6 flat                6 2025-01-08 "AAA"         decision    record… decision_r…
7 flat                7 2025-01-08 ""            reconcilia… reconc… affordabil…
# ℹ 15 more variables: reasons <chr>, target <dbl>, quantity <dbl>,
#   price <dbl>, mark_source <chr>, mark_age <int>, decision_ts_utc <dttm>,
#   execution_ts_utc <dttm>, event_seq <int>, target_before_risk <dbl>,
#   target_after_risk <dbl>, position_before <dbl>, position_after <dbl>,
#   feature_identity <list>, detail <list>
```

**120 columns**

```text
# A tibble: 7 × 22
  run_id diagnostic_seq ts_utc     instrument_id stage     outcome reason_code reasons target quantity price mark_source
  <chr>           <int> <date>     <chr>         <chr>     <chr>   <chr>       <chr>    <dbl>    <dbl> <dbl> <chr>
1 flat                1 2025-01-06 ""            sizing    unavai… sizing_int… raw_qu…     NA       NA    NA ""
2 flat                2 2025-01-06 "AAA"         decision  record… decision_r… decisi…      0        0    45 "current_c…
3 flat                3 2025-01-06 ""            reconcil… reconc… affordabil… afford…     NA       NA    NA ""
4 flat                4 2025-01-07 "AAA"         decision  record… decision_r… decisi…      0        0    60 "current_c…
5 flat                5 2025-01-07 ""            reconcil… reconc… affordabil… afford…     NA       NA    NA ""
6 flat                6 2025-01-08 "AAA"         decision  record… decision_r… decisi…      0        0    60 "current_c…
7 flat                7 2025-01-08 ""            reconcil… reconc… affordabil… afford…     NA       NA    NA ""
# ℹ 10 more variables: mark_age <int>, decision_ts_utc <dttm>, execution_ts_utc <dttm>, event_seq <int>,
#   target_before_risk <dbl>, target_after_risk <dbl>, position_before <dbl>, position_after <dbl>,
#   feature_identity <list>, detail <list>
```

</details>

<a id="flat-trades"></a>

<details>
<summary><strong>flat-trades</strong> · ledgr result trades · 4 / 3 lines</summary>

```r
ledgr_results(bt, "trades")
```

Result `ledgr_result_trades/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_trades invisible`

**80 columns**

```text
# A tibble: 0 × 10
# ℹ 10 variables: event_seq <int>, ts_utc <date>,
#   recording_pulse_ts_utc <dttm>, instrument_id <chr>, side <chr>, qty <dbl>,
#   price <dbl>, fee <dbl>, realized_pnl <dbl>, action <chr>
```

**120 columns**

```text
# A tibble: 0 × 10
# ℹ 10 variables: event_seq <int>, ts_utc <date>, recording_pulse_ts_utc <dttm>, instrument_id <chr>, side <chr>,
#   qty <dbl>, price <dbl>, fee <dbl>, realized_pnl <dbl>, action <chr>
```

</details>

<a id="flat-focused"></a>

<details>
<summary><strong>flat-focused</strong> · ledgr run explanation · 8 / 7 lines</summary>

```r
why[, c("ts_utc", "target_after_risk", "execution_outcome", "execution_reason", "resulting_position")]
```

Result `ledgr_run_explanation/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_run_explanation invisible`

**80 columns**

```text
Decision explanation | 3 rows | 5 columns
# A tibble: 3 × 5
  ts_utc              target_after_risk execution_outcome execution_reason
  <dttm>                          <dbl> <chr>             <chr>
1 2025-01-06 00:00:00                 0 no_action         no_target_change
2 2025-01-07 00:00:00                 0 no_action         no_target_change
3 2025-01-08 00:00:00                 0 no_action         no_target_change
# ℹ 1 more variable: resulting_position <dbl>
```

**120 columns**

```text
Decision explanation | 3 rows | 5 columns
# A tibble: 3 × 5
  ts_utc              target_after_risk execution_outcome execution_reason resulting_position
  <dttm>                          <dbl> <chr>             <chr>                         <dbl>
1 2025-01-06 00:00:00                 0 no_action         no_target_change                  0
2 2025-01-07 00:00:00                 0 no_action         no_target_change                  0
3 2025-01-08 00:00:00                 0 no_action         no_target_change                  0
```

</details>

<a id="held"></a>

<details>
<summary><strong>held</strong> · ledgr backtest · 21 / 21 lines</summary>

```r
bt
```

Result `ledgr_backtest/ledgr_run` (visible) · Print return `ledgr_backtest invisible`

**80 and 120 columns**

```text
ledgr Backtest Results
======================

Run ID:                            held
Period:                            2025-01-06 to 2025-01-08
Execution Clock:                   bar_native
Opening Cash:                      $100.00
Final Equity:                      $100.00
Total Return:                      0.00%
Max Drawdown:                      0.00%
Closed Trades:                     0
  Cash refusals (insufficient_cash): 0
Sizing coverage (pooled):          N/A
Final actual invested exposure:    60.00%
Sizing intent coverage:            unavailable (raw quantity targets)
Metric Calendar:                   US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)

Economic events: NOT SUPPLIED - returns may omit distributions
Price basis: split_adjusted (declared)

Use summary(bt) for metrics and evidence
```

</details>

<a id="held-summary"></a>

<details>
<summary><strong>held-summary</strong> · ledgr backtest · 60 / 60 lines</summary>

```r
summary(bt)
```

Result `ledgr_backtest/ledgr_run` (invisible) · Print return `-`

**80 and 120 columns**

```text
ledgr Backtest Summary
======================

Performance Metrics:
  Total Return:        0.00%
  Annualized Return:   0.00%
  Max Drawdown:        0.00%

Risk Metrics:
  Risk-Free Rate:      0.00% annual
  Annualization:       252 periods/year (US equity daily (default))
  Volatility (annual): 0.00%
  Sharpe Ratio:        N/A

Trade Statistics:
  Closed Trades:       0
  Win Rate:            N/A (no trades)
  Avg Trade:           N/A (no trades)

Exposure:
  Time in Market:      66.67%
  Cash refusals (insufficient_cash): 0

Sizing Evidence:
  Decision clock:                    accepted decision mark
  Currency:                          USD
  Aggregation:                       exposure-weighted across priced sizing rows
  Evidenced decisions (may overlap): 0
  Decisions with unavailable intent: 3
  Decisions with no sizing instruction: 0
  Rounded-to-zero instructions:      0
  Coverage (pooled):                 N/A
  Coverage (minimum decision):       N/A
  Coverage (last decision):          N/A
  Final actual invested exposure:    60.00% (final valued pulse)
  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):
    Requested value:                 NA
    Post-guard pre-floor value:       NA
    Rounded value:                   NA
    Rounding difference:             NA

Execution Evidence:
  Execution Clock:      bar_native
  Fill Timing:         dense_bar_timestamp
  Quantity steps: whole units (default).

Completion Evidence:
  Status:           DONE
  Requested Window: 2025-01-06T00:00:00Z to 2025-01-08T00:00:00Z
  Achieved Window:  2025-01-06T00:00:00Z to 2025-01-08T00:00:00Z
  Stop Reason:      none
  Last Fully Valued: 2025-01-08T00:00:00Z
  Last Executed:    2025-01-07T00:00:00Z
  Performance:       complete
  Affected IDs:      none recorded

Corporate-Action Evidence:
Economic events: NOT SUPPLIED - returns may omit distributions
Price basis: split_adjusted (declared)
  Full policy record: ledgr_corporate_action_summary(bt)
```

</details>

<a id="held-why"></a>

<details>
<summary><strong>held-why</strong> · ledgr run explanation · 10 / 9 lines</summary>

```r
ledgr_run_explain(bt, "AAA")
```

Result `ledgr_run_explanation/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_run_explanation invisible`

**80 columns**

```text
Decision explanation | 3 rows | 23 columns
# A tibble: 3 × 7
  instrument_id ts_utc              target_after_risk execution_ts_utc
  <chr>         <dttm>                          <dbl> <dttm>
1 AAA           2025-01-06 00:00:00                 1 2025-01-07 00:00:00
2 AAA           2025-01-07 00:00:00                 1 NA
3 AAA           2025-01-08 00:00:00                 1 NA
# ℹ 3 more variables: execution_outcome <chr>, execution_reason <chr>,
#   resulting_position <dbl>
Use tibble::as_tibble(x) for all rows, intent and reasons.
```

**120 columns**

```text
Decision explanation | 3 rows | 23 columns
# A tibble: 3 × 7
  instrument_id ts_utc              target_after_risk execution_ts_utc    execution_outcome execution_reason
  <chr>         <dttm>                          <dbl> <dttm>              <chr>             <chr>
1 AAA           2025-01-06 00:00:00                 1 2025-01-07 00:00:00 filled            ""
2 AAA           2025-01-07 00:00:00                 1 NA                  no_action         "no_target_change"
3 AAA           2025-01-08 00:00:00                 1 NA                  no_action         "no_target_change"
# ℹ 1 more variable: resulting_position <dbl>
Use tibble::as_tibble(x) for all rows, intent and reasons.
```

</details>

<a id="held-completion"></a>

<details>
<summary><strong>held-completion</strong> · ledgr run completion · 13 / 13 lines</summary>

```r
ledgr_run_completion(bt)
```

Result `ledgr_run_completion/list` (visible) · Print return `ledgr_run_completion invisible`

**80 and 120 columns**

```text
Completion Evidence:
  Status:           DONE
  Requested Window: 2025-01-06T00:00:00Z to 2025-01-08T00:00:00Z
  Achieved Window:  2025-01-06T00:00:00Z to 2025-01-08T00:00:00Z
  Stop Reason:      none
  Last Fully Valued: 2025-01-08T00:00:00Z
  Last Executed:    2025-01-07T00:00:00Z
  Performance:       complete
  Affected IDs:      none recorded

  Cash refusals (insufficient_cash): 0
  Affected Exposure: unknown
  Exposure Basis:    unknown
```

</details>

<a id="held-fills"></a>

<details>
<summary><strong>held-fills</strong> · ledgr result fills · 5 / 4 lines</summary>

```r
ledgr_results(bt, "fills")
```

Result `ledgr_result_fills/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_fills invisible`

**80 columns**

```text
# A tibble: 1 × 10
  event_seq ts_utc     recording_pulse_ts_utc instrument_id side    qty price
      <int> <date>     <dttm>                 <chr>         <chr> <dbl> <dbl>
1         1 2025-01-07 2025-01-07 00:00:00    AAA           BUY       1    60
# ℹ 3 more variables: fee <dbl>, realized_pnl <dbl>, action <chr>
```

**120 columns**

```text
# A tibble: 1 × 10
  event_seq ts_utc     recording_pulse_ts_utc instrument_id side    qty price   fee realized_pnl action
      <int> <date>     <dttm>                 <chr>         <chr> <dbl> <dbl> <dbl>        <dbl> <chr>
1         1 2025-01-07 2025-01-07 00:00:00    AAA           BUY       1    60     0            0 OPEN
```

</details>

<a id="held-diagnostics"></a>

<details>
<summary><strong>held-diagnostics</strong> · ledgr result diagnostics · 16 / 14 lines</summary>

```r
ledgr_results(bt, "diagnostics")
```

Result `ledgr_result_diagnostics/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_diagnostics invisible`

**80 columns**

```text
# A tibble: 8 × 22
  run_id diagnostic_seq ts_utc     instrument_id stage       outcome reason_code
  <chr>           <int> <date>     <chr>         <chr>       <chr>   <chr>
1 held                1 2025-01-06 ""            sizing      unavai… "sizing_in…
2 held                2 2025-01-06 "AAA"         decision    record… "decision_…
3 held                3 2025-01-06 "AAA"         execution   filled  ""
4 held                4 2025-01-06 ""            reconcilia… reconc… "affordabi…
5 held                5 2025-01-07 "AAA"         decision    record… "decision_…
6 held                6 2025-01-07 ""            reconcilia… reconc… "affordabi…
7 held                7 2025-01-08 "AAA"         decision    record… "decision_…
8 held                8 2025-01-08 ""            reconcilia… reconc… "affordabi…
# ℹ 15 more variables: reasons <chr>, target <dbl>, quantity <dbl>,
#   price <dbl>, mark_source <chr>, mark_age <int>, decision_ts_utc <dttm>,
#   execution_ts_utc <dttm>, event_seq <int>, target_before_risk <dbl>,
#   target_after_risk <dbl>, position_before <dbl>, position_after <dbl>,
#   feature_identity <list>, detail <list>
```

**120 columns**

```text
# A tibble: 8 × 22
  run_id diagnostic_seq ts_utc     instrument_id stage     outcome reason_code reasons target quantity price mark_source
  <chr>           <int> <date>     <chr>         <chr>     <chr>   <chr>       <chr>    <dbl>    <dbl> <dbl> <chr>
1 held                1 2025-01-06 ""            sizing    unavai… "sizing_in… "raw_q…     NA       NA    NA ""
2 held                2 2025-01-06 "AAA"         decision  record… "decision_… "decis…      1        0    45 "current_c…
3 held                3 2025-01-06 "AAA"         execution filled  ""          ""           1        1    60 ""
4 held                4 2025-01-06 ""            reconcil… reconc… "affordabi… "affor…     NA       NA    NA ""
5 held                5 2025-01-07 "AAA"         decision  record… "decision_… "decis…      1        1    60 "current_c…
6 held                6 2025-01-07 ""            reconcil… reconc… "affordabi… "affor…     NA       NA    NA ""
7 held                7 2025-01-08 "AAA"         decision  record… "decision_… "decis…      1        1    60 "current_c…
8 held                8 2025-01-08 ""            reconcil… reconc… "affordabi… "affor…     NA       NA    NA ""
# ℹ 10 more variables: mark_age <int>, decision_ts_utc <dttm>, execution_ts_utc <dttm>, event_seq <int>,
#   target_before_risk <dbl>, target_after_risk <dbl>, position_before <dbl>, position_after <dbl>,
#   feature_identity <list>, detail <list>
```

</details>

<a id="held-trades"></a>

<details>
<summary><strong>held-trades</strong> · ledgr result trades · 4 / 3 lines</summary>

```r
ledgr_results(bt, "trades")
```

Result `ledgr_result_trades/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_trades invisible`

**80 columns**

```text
# A tibble: 0 × 10
# ℹ 10 variables: event_seq <int>, ts_utc <date>,
#   recording_pulse_ts_utc <dttm>, instrument_id <chr>, side <chr>, qty <dbl>,
#   price <dbl>, fee <dbl>, realized_pnl <dbl>, action <chr>
```

**120 columns**

```text
# A tibble: 0 × 10
# ℹ 10 variables: event_seq <int>, ts_utc <date>, recording_pulse_ts_utc <dttm>, instrument_id <chr>, side <chr>,
#   qty <dbl>, price <dbl>, fee <dbl>, realized_pnl <dbl>, action <chr>
```

</details>

<a id="held-focused"></a>

<details>
<summary><strong>held-focused</strong> · ledgr run explanation · 8 / 7 lines</summary>

```r
why[, c("ts_utc", "target_after_risk", "execution_outcome", "execution_reason", "resulting_position")]
```

Result `ledgr_run_explanation/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_run_explanation invisible`

**80 columns**

```text
Decision explanation | 3 rows | 5 columns
# A tibble: 3 × 5
  ts_utc              target_after_risk execution_outcome execution_reason
  <dttm>                          <dbl> <chr>             <chr>
1 2025-01-06 00:00:00                 1 filled            ""
2 2025-01-07 00:00:00                 1 no_action         "no_target_change"
3 2025-01-08 00:00:00                 1 no_action         "no_target_change"
# ℹ 1 more variable: resulting_position <dbl>
```

**120 columns**

```text
Decision explanation | 3 rows | 5 columns
# A tibble: 3 × 5
  ts_utc              target_after_risk execution_outcome execution_reason   resulting_position
  <dttm>                          <dbl> <chr>             <chr>                           <dbl>
1 2025-01-06 00:00:00                 1 filled            ""                                  1
2 2025-01-07 00:00:00                 1 no_action         "no_target_change"                  1
3 2025-01-08 00:00:00                 1 no_action         "no_target_change"                  1
```

</details>

<a id="refused"></a>

<details>
<summary><strong>refused</strong> · ledgr backtest · 21 / 21 lines</summary>

```r
bt
```

Result `ledgr_backtest/ledgr_run` (visible) · Print return `ledgr_backtest invisible`

**80 and 120 columns**

```text
ledgr Backtest Results
======================

Run ID:                            refused
Period:                            2025-01-06 to 2025-01-08
Execution Clock:                   bar_native
Opening Cash:                      $100.00
Final Equity:                      $100.00
Total Return:                      0.00%
Max Drawdown:                      0.00%
Closed Trades:                     0
  Cash refusals (insufficient_cash): 1  See ledgr_results(bt, "diagnostics").
Sizing coverage (pooled):          N/A
Final actual invested exposure:    0.00%
Sizing intent coverage:            unavailable (raw quantity targets)
Metric Calendar:                   US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)

Economic events: NOT SUPPLIED - returns may omit distributions
Price basis: split_adjusted (declared)

Use summary(bt) for metrics and evidence
```

</details>

<a id="refused-summary"></a>

<details>
<summary><strong>refused-summary</strong> · ledgr backtest · 60 / 60 lines</summary>

```r
summary(bt)
```

Result `ledgr_backtest/ledgr_run` (invisible) · Print return `-`

**80 and 120 columns**

```text
ledgr Backtest Summary
======================

Performance Metrics:
  Total Return:        0.00%
  Annualized Return:   0.00%
  Max Drawdown:        0.00%

Risk Metrics:
  Risk-Free Rate:      0.00% annual
  Annualization:       252 periods/year (US equity daily (default))
  Volatility (annual): 0.00%
  Sharpe Ratio:        N/A

Trade Statistics:
  Closed Trades:       0
  Win Rate:            N/A (no trades)
  Avg Trade:           N/A (no trades)

Exposure:
  Time in Market:      0.00%
  Cash refusals (insufficient_cash): 1  See ledgr_results(bt, "diagnostics").

Sizing Evidence:
  Decision clock:                    accepted decision mark
  Currency:                          USD
  Aggregation:                       exposure-weighted across priced sizing rows
  Evidenced decisions (may overlap): 0
  Decisions with unavailable intent: 3
  Decisions with no sizing instruction: 0
  Rounded-to-zero instructions:      0
  Coverage (pooled):                 N/A
  Coverage (minimum decision):       N/A
  Coverage (last decision):          N/A
  Final actual invested exposure:    0.00% (final valued pulse)
  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):
    Requested value:                 NA
    Post-guard pre-floor value:       NA
    Rounded value:                   NA
    Rounding difference:             NA

Execution Evidence:
  Execution Clock:      bar_native
  Fill Timing:         dense_bar_timestamp
  Quantity steps: whole units (default).

Completion Evidence:
  Status:           DONE
  Requested Window: 2025-01-06T00:00:00Z to 2025-01-08T00:00:00Z
  Achieved Window:  2025-01-06T00:00:00Z to 2025-01-08T00:00:00Z
  Stop Reason:      none
  Last Fully Valued: 2025-01-08T00:00:00Z
  Last Executed:    unknown
  Performance:       complete
  Affected IDs:      none recorded

Corporate-Action Evidence:
Economic events: NOT SUPPLIED - returns may omit distributions
Price basis: split_adjusted (declared)
  Full policy record: ledgr_corporate_action_summary(bt)
```

</details>

<a id="refused-why"></a>

<details>
<summary><strong>refused-why</strong> · ledgr run explanation · 10 / 9 lines</summary>

```r
ledgr_run_explain(bt, "AAA")
```

Result `ledgr_run_explanation/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_run_explanation invisible`

**80 columns**

```text
Decision explanation | 3 rows | 23 columns
# A tibble: 3 × 7
  instrument_id ts_utc              target_after_risk execution_ts_utc
  <chr>         <dttm>                          <dbl> <dttm>
1 AAA           2025-01-06 00:00:00                 2 2025-01-07 00:00:00
2 AAA           2025-01-07 00:00:00                 0 NA
3 AAA           2025-01-08 00:00:00                 0 NA
# ℹ 3 more variables: execution_outcome <chr>, execution_reason <chr>,
#   resulting_position <dbl>
Use tibble::as_tibble(x) for all rows, intent and reasons.
```

**120 columns**

```text
Decision explanation | 3 rows | 23 columns
# A tibble: 3 × 7
  instrument_id ts_utc              target_after_risk execution_ts_utc    execution_outcome execution_reason
  <chr>         <dttm>                          <dbl> <dttm>              <chr>             <chr>
1 AAA           2025-01-06 00:00:00                 2 2025-01-07 00:00:00 no_fill           insufficient_cash
2 AAA           2025-01-07 00:00:00                 0 NA                  no_action         no_target_change
3 AAA           2025-01-08 00:00:00                 0 NA                  no_action         no_target_change
# ℹ 1 more variable: resulting_position <dbl>
Use tibble::as_tibble(x) for all rows, intent and reasons.
```

</details>

<a id="refused-completion"></a>

<details>
<summary><strong>refused-completion</strong> · ledgr run completion · 13 / 13 lines</summary>

```r
ledgr_run_completion(bt)
```

Result `ledgr_run_completion/list` (visible) · Print return `ledgr_run_completion invisible`

**80 and 120 columns**

```text
Completion Evidence:
  Status:           DONE
  Requested Window: 2025-01-06T00:00:00Z to 2025-01-08T00:00:00Z
  Achieved Window:  2025-01-06T00:00:00Z to 2025-01-08T00:00:00Z
  Stop Reason:      none
  Last Fully Valued: 2025-01-08T00:00:00Z
  Last Executed:    unknown
  Performance:       complete
  Affected IDs:      none recorded

  Cash refusals (insufficient_cash): 1  See ledgr_results(bt, "diagnostics").
  Affected Exposure: unknown
  Exposure Basis:    unknown
```

</details>

<a id="refused-fills"></a>

<details>
<summary><strong>refused-fills</strong> · ledgr result fills · 4 / 3 lines</summary>

```r
ledgr_results(bt, "fills")
```

Result `ledgr_result_fills/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_fills invisible`

**80 columns**

```text
# A tibble: 0 × 10
# ℹ 10 variables: event_seq <int>, ts_utc <date>,
#   recording_pulse_ts_utc <dttm>, instrument_id <chr>, side <chr>, qty <dbl>,
#   price <dbl>, fee <dbl>, realized_pnl <dbl>, action <chr>
```

**120 columns**

```text
# A tibble: 0 × 10
# ℹ 10 variables: event_seq <int>, ts_utc <date>, recording_pulse_ts_utc <dttm>, instrument_id <chr>, side <chr>,
#   qty <dbl>, price <dbl>, fee <dbl>, realized_pnl <dbl>, action <chr>
```

</details>

<a id="refused-diagnostics"></a>

<details>
<summary><strong>refused-diagnostics</strong> · ledgr result diagnostics · 16 / 14 lines</summary>

```r
ledgr_results(bt, "diagnostics")
```

Result `ledgr_result_diagnostics/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_diagnostics invisible`

**80 columns**

```text
# A tibble: 8 × 22
  run_id  diagnostic_seq ts_utc     instrument_id stage      outcome reason_code
  <chr>            <int> <date>     <chr>         <chr>      <chr>   <chr>
1 refused              1 2025-01-06 ""            sizing     unavai… sizing_int…
2 refused              2 2025-01-06 "AAA"         decision   record… decision_r…
3 refused              3 2025-01-06 "AAA"         execution  no_fill insufficie…
4 refused              4 2025-01-06 ""            reconcili… reconc… affordabil…
5 refused              5 2025-01-07 "AAA"         decision   record… decision_r…
6 refused              6 2025-01-07 ""            reconcili… reconc… affordabil…
7 refused              7 2025-01-08 "AAA"         decision   record… decision_r…
8 refused              8 2025-01-08 ""            reconcili… reconc… affordabil…
# ℹ 15 more variables: reasons <chr>, target <dbl>, quantity <dbl>,
#   price <dbl>, mark_source <chr>, mark_age <int>, decision_ts_utc <dttm>,
#   execution_ts_utc <dttm>, event_seq <int>, target_before_risk <dbl>,
#   target_after_risk <dbl>, position_before <dbl>, position_after <dbl>,
#   feature_identity <list>, detail <list>
```

**120 columns**

```text
# A tibble: 8 × 22
  run_id  diagnostic_seq ts_utc     instrument_id stage    outcome reason_code reasons target quantity price mark_source
  <chr>            <int> <date>     <chr>         <chr>    <chr>   <chr>       <chr>    <dbl>    <dbl> <dbl> <chr>
1 refused              1 2025-01-06 ""            sizing   unavai… sizing_int… raw_qu…     NA       NA    NA ""
2 refused              2 2025-01-06 "AAA"         decision record… decision_r… decisi…      2        0    45 "current_c…
3 refused              3 2025-01-06 "AAA"         executi… no_fill insufficie… insuff…      2        0    60 ""
4 refused              4 2025-01-06 ""            reconci… reconc… affordabil… afford…     NA       NA    NA ""
5 refused              5 2025-01-07 "AAA"         decision record… decision_r… decisi…      0        0    60 "current_c…
6 refused              6 2025-01-07 ""            reconci… reconc… affordabil… afford…     NA       NA    NA ""
7 refused              7 2025-01-08 "AAA"         decision record… decision_r… decisi…      0        0    60 "current_c…
8 refused              8 2025-01-08 ""            reconci… reconc… affordabil… afford…     NA       NA    NA ""
# ℹ 10 more variables: mark_age <int>, decision_ts_utc <dttm>, execution_ts_utc <dttm>, event_seq <int>,
#   target_before_risk <dbl>, target_after_risk <dbl>, position_before <dbl>, position_after <dbl>,
#   feature_identity <list>, detail <list>
```

</details>

<a id="refused-trades"></a>

<details>
<summary><strong>refused-trades</strong> · ledgr result trades · 4 / 3 lines</summary>

```r
ledgr_results(bt, "trades")
```

Result `ledgr_result_trades/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_trades invisible`

**80 columns**

```text
# A tibble: 0 × 10
# ℹ 10 variables: event_seq <int>, ts_utc <date>,
#   recording_pulse_ts_utc <dttm>, instrument_id <chr>, side <chr>, qty <dbl>,
#   price <dbl>, fee <dbl>, realized_pnl <dbl>, action <chr>
```

**120 columns**

```text
# A tibble: 0 × 10
# ℹ 10 variables: event_seq <int>, ts_utc <date>, recording_pulse_ts_utc <dttm>, instrument_id <chr>, side <chr>,
#   qty <dbl>, price <dbl>, fee <dbl>, realized_pnl <dbl>, action <chr>
```

</details>

<a id="one-decision"></a>

<details>
<summary><strong>one-decision</strong> · ledgr run explanation · 8 / 7 lines</summary>

```r
ledgr_run_explain(bt, "AAA", small$ts_utc[1])
```

Result `ledgr_run_explanation/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_run_explanation invisible`

**80 columns**

```text
Decision explanation | 1 rows | 23 columns
# A tibble: 1 × 7
  instrument_id ts_utc              target_after_risk execution_ts_utc
  <chr>         <dttm>                          <dbl> <dttm>
1 AAA           2025-01-06 00:00:00                 2 2025-01-07 00:00:00
# ℹ 3 more variables: execution_outcome <chr>, execution_reason <chr>,
#   resulting_position <dbl>
Use tibble::as_tibble(x) for all rows, intent and reasons.
```

**120 columns**

```text
Decision explanation | 1 rows | 23 columns
# A tibble: 1 × 7
  instrument_id ts_utc              target_after_risk execution_ts_utc    execution_outcome execution_reason
  <chr>         <dttm>                          <dbl> <dttm>              <chr>             <chr>
1 AAA           2025-01-06 00:00:00                 2 2025-01-07 00:00:00 no_fill           insufficient_cash
# ℹ 1 more variable: resulting_position <dbl>
Use tibble::as_tibble(x) for all rows, intent and reasons.
```

</details>

<a id="refused-focused"></a>

<details>
<summary><strong>refused-focused</strong> · ledgr run explanation · 8 / 7 lines</summary>

```r
why[, c("ts_utc", "target_after_risk", "execution_outcome", "execution_reason", "resulting_position")]
```

Result `ledgr_run_explanation/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_run_explanation invisible`

**80 columns**

```text
Decision explanation | 3 rows | 5 columns
# A tibble: 3 × 5
  ts_utc              target_after_risk execution_outcome execution_reason
  <dttm>                          <dbl> <chr>             <chr>
1 2025-01-06 00:00:00                 2 no_fill           insufficient_cash
2 2025-01-07 00:00:00                 0 no_action         no_target_change
3 2025-01-08 00:00:00                 0 no_action         no_target_change
# ℹ 1 more variable: resulting_position <dbl>
```

**120 columns**

```text
Decision explanation | 3 rows | 5 columns
# A tibble: 3 × 5
  ts_utc              target_after_risk execution_outcome execution_reason  resulting_position
  <dttm>                          <dbl> <chr>             <chr>                          <dbl>
1 2025-01-06 00:00:00                 2 no_fill           insufficient_cash                  0
2 2025-01-07 00:00:00                 0 no_action         no_target_change                   0
3 2025-01-08 00:00:00                 0 no_action         no_target_change                   0
```

</details>

<a id="refused-timing"></a>

<details>
<summary><strong>refused-timing</strong> · data.frame · 2 / 2 lines</summary>

```r
as.data.frame(rows)[rows$stage == "execution", c("decision_ts_utc", "execution_ts_utc", "reason_code",
    "target_after_risk")]
```

Result `data.frame` (visible) · Print return `data.frame invisible`

**80 and 120 columns**

```text
  decision_ts_utc execution_ts_utc       reason_code target_after_risk
3      2025-01-06       2025-01-07 insufficient_cash                 2
```

</details>

<a id="books"></a>

<details>
<summary><strong>books</strong> · ledgr run list · 16 / 16 lines</summary>

```r
ledgr_run_list(s)
```

Result `ledgr_run_list/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_run_list invisible`

**80 columns**

```text
# ledgr run list
# A tibble: 3 × 10
  run_id  label tags  status final_equity total_return complete_performance
  <chr>   <chr> <chr> <chr>         <dbl> <chr>        <lgl>
1 flat    <NA>  <NA>  DONE            100 +0.0%        TRUE
2 held    <NA>  <NA>  DONE            100 +0.0%        TRUE
3 refused <NA>  <NA>  DONE            100 +0.0%        TRUE
  achieved_end_utc    valuation_state reproducibility_level
  <dttm>              <chr>           <chr>
1 2025-01-08 00:00:00 current         tier_1
2 2025-01-08 00:00:00 current         tier_1
3 2025-01-08 00:00:00 current         tier_1

# i 3 runs attempted: 3 done, 0 incomplete, 0 failed.
# i Full identity and telemetry columns remain available on this tibble.
# i Inspect one run with ledgr_run_info(snapshot, run_id).
```

**120 columns**

```text
# ledgr run list
# A tibble: 3 × 10
  run_id  label tags  status final_equity total_return complete_performance achieved_end_utc    valuation_state
  <chr>   <chr> <chr> <chr>         <dbl> <chr>        <lgl>                <dttm>              <chr>
1 flat    <NA>  <NA>  DONE            100 +0.0%        TRUE                 2025-01-08 00:00:00 current
2 held    <NA>  <NA>  DONE            100 +0.0%        TRUE                 2025-01-08 00:00:00 current
3 refused <NA>  <NA>  DONE            100 +0.0%        TRUE                 2025-01-08 00:00:00 current
  reproducibility_level
  <chr>
1 tier_1
2 tier_1
3 tier_1

# i 3 runs attempted: 3 done, 0 incomplete, 0 failed.
# i Full identity and telemetry columns remain available on this tibble.
# i Inspect one run with ledgr_run_info(snapshot, run_id).
```

</details>

<a id="comparison"></a>

<details>
<summary><strong>comparison</strong> · ledgr comparison · 15 / 14 lines</summary>

```r
ledgr_run_compare(s)
```

Result `ledgr_comparison/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_comparison invisible`

**80 columns**

```text
# ledgr comparison
# A tibble: 3 × 11
  run_id  label final_equity total_return sharpe_ratio max_drawdown n_trades
  <chr>   <chr>        <dbl> <chr>               <dbl> <chr>           <int>
1 flat    <NA>           100 +0.0%                  NA 0.0%                0
2 held    <NA>           100 +0.0%                  NA 0.0%                0
3 refused <NA>           100 +0.0%                  NA 0.0%                0
# ℹ 4 more variables: win_rate <chr>, valuation_state <chr>,
#   assumed_terminal_outcomes <int>, reproducibility_level <chr>

# i 3 runs attempted: 3 done, 0 incomplete, 0 failed.
# i Only DONE runs are compared; incomplete and failed runs stay listed by ledgr_run_list().
# i Fill timing comparable: yes (same_timing_convention).
# i Full identity and telemetry columns remain available on this tibble.
# i Inspect one run with ledgr_run_info(snapshot, run_id).
```

**120 columns**

```text
# ledgr comparison
# A tibble: 3 × 11
  run_id  label final_equity total_return sharpe_ratio max_drawdown n_trades win_rate valuation_state
  <chr>   <chr>        <dbl> <chr>               <dbl> <chr>           <int> <chr>    <chr>
1 flat    <NA>           100 +0.0%                  NA 0.0%                0 <NA>     current
2 held    <NA>           100 +0.0%                  NA 0.0%                0 <NA>     current
3 refused <NA>           100 +0.0%                  NA 0.0%                0 <NA>     current
# ℹ 2 more variables: assumed_terminal_outcomes <int>, reproducibility_level <chr>

# i 3 runs attempted: 3 done, 0 incomplete, 0 failed.
# i Only DONE runs are compared; incomplete and failed runs stay listed by ledgr_run_list().
# i Fill timing comparable: yes (same_timing_convention).
# i Full identity and telemetry columns remain available on this tibble.
# i Inspect one run with ledgr_run_info(snapshot, run_id).
```

</details>

## Calendar, history and incomplete valuation

<a id="sessions"></a>

<details>
<summary><strong>sessions</strong> · ledgr facts sessions · 4 / 4 lines</summary>

```r
sessions
```

Result `ledgr_facts_sessions/ledgr_fact_family/list` (visible) · Print return `ledgr_facts_sessions invisible`

**80 and 120 columns**

```text
ledgr fact family
Family: sessions
Scope:  DEMO
Rows:   10
```

</details>

<a id="facts"></a>

<details>
<summary><strong>facts</strong> · ledgr facts · 3 / 3 lines</summary>

```r
facts
```

Result `ledgr_facts/list` (visible) · Print return `ledgr_facts invisible`

**80 and 120 columns**

```text
ledgr facts
Families: 1
- sessions [DEMO]: 10 row(s)
```

</details>

<a id="validation"></a>

<details>
<summary><strong>validation</strong> · ledgr facts report · 12 / 12 lines</summary>

```r
ledgr_facts_validate(facts, sparse)
```

Result `ledgr_facts_report/list` (visible) · Print return `ledgr_facts_report invisible`

**80 and 120 columns**

```text
ledgr facts validation
Can seal: yes
# A tibble: 7 × 2
  category                              n
  <chr>                             <int>
1 facts_accepted                       10
2 facts_runtime_conflict                0
3 facts_audit_only                      0
4 facts_rejected                        0
5 observations_accepted                 9
6 observations_quarantine_candidate     0
7 observations_rejected                 0
```

</details>

<a id="versions"></a>

<details>
<summary><strong>versions</strong> · ledgr facts history · 30 / 18 lines</summary>

```r
ledgr_facts_history(facts, "sessions", "DEMO")
```

Result `ledgr_facts_history/list` (visible) · Print return `ledgr_facts_history invisible`

**80 columns**

```text
ledgr facts history
Family: sessions [DEMO]
Rows:   10
# A tibble: 10 × 5
   session_date status session_open        session_close
   <date>       <chr>  <dttm>              <dttm>
 1 2025-01-06   open   2025-01-06 09:00:00 2025-01-06 16:00:00
 2 2025-01-07   open   2025-01-07 09:00:00 2025-01-07 16:00:00
 3 2025-01-08   open   2025-01-08 09:00:00 2025-01-08 16:00:00
 4 2025-01-09   open   2025-01-09 09:00:00 2025-01-09 16:00:00
 5 2025-01-10   open   2025-01-10 09:00:00 2025-01-10 16:00:00
 6 2025-01-11   open   2025-01-11 09:00:00 2025-01-11 16:00:00
 7 2025-01-12   open   2025-01-12 09:00:00 2025-01-12 16:00:00
 8 2025-01-13   open   2025-01-13 09:00:00 2025-01-13 16:00:00
 9 2025-01-14   open   2025-01-14 09:00:00 2025-01-14 16:00:00
10 2025-01-15   open   2025-01-15 09:00:00 2025-01-15 16:00:00
   knowledge_time
   <dttm>
 1 2025-01-06 00:00:00
 2 2025-01-07 00:00:00
 3 2025-01-08 00:00:00
 4 2025-01-09 00:00:00
 5 2025-01-10 00:00:00
 6 2025-01-11 00:00:00
 7 2025-01-12 00:00:00
 8 2025-01-13 00:00:00
 9 2025-01-14 00:00:00
10 2025-01-15 00:00:00
# i Omitted stored columns: evidence_type, evidence_id, venue_id, effective_from, effective_to, source.
# i Full rows remain in $rows; supporting evidence remains in $evidence.
```

**120 columns**

```text
ledgr facts history
Family: sessions [DEMO]
Rows:   10
# A tibble: 10 × 5
   session_date status session_open        session_close       knowledge_time
   <date>       <chr>  <dttm>              <dttm>              <dttm>
 1 2025-01-06   open   2025-01-06 09:00:00 2025-01-06 16:00:00 2025-01-06 00:00:00
 2 2025-01-07   open   2025-01-07 09:00:00 2025-01-07 16:00:00 2025-01-07 00:00:00
 3 2025-01-08   open   2025-01-08 09:00:00 2025-01-08 16:00:00 2025-01-08 00:00:00
 4 2025-01-09   open   2025-01-09 09:00:00 2025-01-09 16:00:00 2025-01-09 00:00:00
 5 2025-01-10   open   2025-01-10 09:00:00 2025-01-10 16:00:00 2025-01-10 00:00:00
 6 2025-01-11   open   2025-01-11 09:00:00 2025-01-11 16:00:00 2025-01-11 00:00:00
 7 2025-01-12   open   2025-01-12 09:00:00 2025-01-12 16:00:00 2025-01-12 00:00:00
 8 2025-01-13   open   2025-01-13 09:00:00 2025-01-13 16:00:00 2025-01-13 00:00:00
 9 2025-01-14   open   2025-01-14 09:00:00 2025-01-14 16:00:00 2025-01-14 00:00:00
10 2025-01-15   open   2025-01-15 09:00:00 2025-01-15 16:00:00 2025-01-15 00:00:00
# i Omitted stored columns: evidence_type, evidence_id, venue_id, effective_from, effective_to, source.
# i Full rows remain in $rows; supporting evidence remains in $evidence.
```

</details>

<a id="resolution"></a>

<details>
<summary><strong>resolution</strong> · ledgr facts resolution · 14 / 11 lines</summary>

```r
ledgr_facts_resolve(facts, "sessions", "DEMO", sparse$ts_utc[5])
```

Result `ledgr_facts_resolution/list` (visible) · Print return `ledgr_facts_resolution invisible`

**80 columns**

```text
ledgr facts resolution
Family: sessions [DEMO]
At:     2025-01-11T16:00:00Z
Rows:   1
# A tibble: 1 × 6
  session_date status session_open        session_close       reason
  <date>       <chr>  <dttm>              <dttm>              <chr>
1 2025-01-11   open   2025-01-11 09:00:00 2025-01-11 16:00:00 session_asserted
  knowledge_time
  <dttm>
1 2025-01-11 00:00:00
# i Omitted stored columns: venue_id, evidence_ids.
# i knowledge_time is derived from $evidence; it is not stored in $rows.
# i Full rows remain in $rows; supporting evidence remains in $evidence.
```

**120 columns**

```text
ledgr facts resolution
Family: sessions [DEMO]
At:     2025-01-11T16:00:00Z
Rows:   1
# A tibble: 1 × 6
  session_date status session_open        session_close       reason           knowledge_time
  <date>       <chr>  <dttm>              <dttm>              <chr>            <dttm>
1 2025-01-11   open   2025-01-11 09:00:00 2025-01-11 16:00:00 session_asserted 2025-01-11 00:00:00
# i Omitted stored columns: venue_id, evidence_ids.
# i knowledge_time is derived from $evidence; it is not stored in $rows.
# i Full rows remain in $rows; supporting evidence remains in $evidence.
```

</details>

<a id="test-median"></a>

<details>
<summary><strong>test-median</strong> · numeric · 1 / 1 lines</summary>

```r
dev$test(function(window) stats::median(window$close))
```

Result `numeric` (invisible) · Print return `-`

**80 and 120 columns**

```text
Result: 14
```

</details>

<a id="matrix-raw"></a>

<details>
<summary><strong>matrix-raw</strong> · ledgr history matrix · 111 / 105 lines</summary>

```r
ledgr_history_matrix(h)
```

Result `ledgr_history_matrix/matrix/array` (visible) · Print return `ledgr_history_matrix invisible`

**80 columns**

```text
                     AAA
2025-01-06T16:00:00Z  NA
2025-01-07T16:00:00Z  NA
2025-01-08T16:00:00Z  12
2025-01-09T16:00:00Z  NA
2025-01-10T16:00:00Z  NA
2025-01-11T16:00:00Z  NA
2025-01-12T16:00:00Z  18
2025-01-13T16:00:00Z  16
2025-01-14T16:00:00Z  11
2025-01-15T16:00:00Z   9
attr(,"class")
[1] "ledgr_history_matrix" "matrix"               "array"
attr(,"ledgr_history")
attr(,"ledgr_history")$source
attr(,"ledgr_history")$source$kind
[1] "feature"

attr(,"ledgr_history")$source$name
[1] "median_3"

attr(,"ledgr_history")$source$id
[1] "median_3"

attr(,"ledgr_history")$source$label
[1] "feature:median_3"


attr(,"ledgr_history")$snapshot_hash
[1] "4cb7c7981e3e6125fb395dbc45477cc505e03e53e7bbcc62b8aed889be4720c5"

attr(,"ledgr_history")$policy_identity
attr(,"ledgr_history")$policy_identity$policy_schema_version
[1] 1

attr(,"ledgr_history")$policy_identity$axis_rule_version
[1] 1

attr(,"ledgr_history")$policy_identity$cutoff_rule_version
[1] 1

attr(,"ledgr_history")$policy_identity$treatment_rule_version
[1] 1

attr(,"ledgr_history")$policy_identity$price_carry
NULL

attr(,"ledgr_history")$policy_identity$output_carry
NULL

attr(,"ledgr_history")$policy_identity$segment_limit
NULL


attr(,"ledgr_history")$data_start_utc
[1] "2025-01-06 16:00:00 UTC"

attr(,"ledgr_history")$window_start_utc
[1] "2025-01-06 16:00:00 UTC"

attr(,"ledgr_history")$cutoff_utc
[1] "2025-01-15 16:00:00 UTC"

attr(,"ledgr_history")$requested_lookback
[1] Inf

attr(,"ledgr_history")$available_lookback
[1] 10

attr(,"ledgr_history")$instruments
[1] "admissible"

attr(,"ledgr_history")$min_observations
[1] 0

attr(,"ledgr_history")$min_instruments
[1] 1

attr(,"ledgr_history")$passed_warmup
[1] TRUE

attr(,"ledgr_history")$layout
[1] "matrix"

attr(,"ledgr_history")$axis
 [1] "2025-01-06 16:00:00 UTC" "2025-01-07 16:00:00 UTC"
 [3] "2025-01-08 16:00:00 UTC" "2025-01-09 16:00:00 UTC"
 [5] "2025-01-10 16:00:00 UTC" "2025-01-11 16:00:00 UTC"
 [7] "2025-01-12 16:00:00 UTC" "2025-01-13 16:00:00 UTC"
 [9] "2025-01-14 16:00:00 UTC" "2025-01-15 16:00:00 UTC"

attr(,"ledgr_history")$axis_names
 [1] "2025-01-06T16:00:00Z" "2025-01-07T16:00:00Z" "2025-01-08T16:00:00Z"
 [4] "2025-01-09T16:00:00Z" "2025-01-10T16:00:00Z" "2025-01-11T16:00:00Z"
 [7] "2025-01-12T16:00:00Z" "2025-01-13T16:00:00Z" "2025-01-14T16:00:00Z"
[10] "2025-01-15T16:00:00Z"

attr(,"ledgr_history")$instrument_ids
[1] "AAA"

attr(,"ledgr_history")$selection
  instrument_id requested included exclusion_reason on_decision_axis admissible
1           AAA      TRUE     TRUE                              TRUE       TRUE
  admissibility_reason required_input_count carried_input_count
1                                        10                   0
  carried_input_share finite_observation_count
1                   0                        5

attr(,"ledgr_history")$used_before_window
[1] FALSE

```

**120 columns**

```text
                     AAA
2025-01-06T16:00:00Z  NA
2025-01-07T16:00:00Z  NA
2025-01-08T16:00:00Z  12
2025-01-09T16:00:00Z  NA
2025-01-10T16:00:00Z  NA
2025-01-11T16:00:00Z  NA
2025-01-12T16:00:00Z  18
2025-01-13T16:00:00Z  16
2025-01-14T16:00:00Z  11
2025-01-15T16:00:00Z   9
attr(,"class")
[1] "ledgr_history_matrix" "matrix"               "array"
attr(,"ledgr_history")
attr(,"ledgr_history")$source
attr(,"ledgr_history")$source$kind
[1] "feature"

attr(,"ledgr_history")$source$name
[1] "median_3"

attr(,"ledgr_history")$source$id
[1] "median_3"

attr(,"ledgr_history")$source$label
[1] "feature:median_3"


attr(,"ledgr_history")$snapshot_hash
[1] "4cb7c7981e3e6125fb395dbc45477cc505e03e53e7bbcc62b8aed889be4720c5"

attr(,"ledgr_history")$policy_identity
attr(,"ledgr_history")$policy_identity$policy_schema_version
[1] 1

attr(,"ledgr_history")$policy_identity$axis_rule_version
[1] 1

attr(,"ledgr_history")$policy_identity$cutoff_rule_version
[1] 1

attr(,"ledgr_history")$policy_identity$treatment_rule_version
[1] 1

attr(,"ledgr_history")$policy_identity$price_carry
NULL

attr(,"ledgr_history")$policy_identity$output_carry
NULL

attr(,"ledgr_history")$policy_identity$segment_limit
NULL


attr(,"ledgr_history")$data_start_utc
[1] "2025-01-06 16:00:00 UTC"

attr(,"ledgr_history")$window_start_utc
[1] "2025-01-06 16:00:00 UTC"

attr(,"ledgr_history")$cutoff_utc
[1] "2025-01-15 16:00:00 UTC"

attr(,"ledgr_history")$requested_lookback
[1] Inf

attr(,"ledgr_history")$available_lookback
[1] 10

attr(,"ledgr_history")$instruments
[1] "admissible"

attr(,"ledgr_history")$min_observations
[1] 0

attr(,"ledgr_history")$min_instruments
[1] 1

attr(,"ledgr_history")$passed_warmup
[1] TRUE

attr(,"ledgr_history")$layout
[1] "matrix"

attr(,"ledgr_history")$axis
 [1] "2025-01-06 16:00:00 UTC" "2025-01-07 16:00:00 UTC" "2025-01-08 16:00:00 UTC" "2025-01-09 16:00:00 UTC"
 [5] "2025-01-10 16:00:00 UTC" "2025-01-11 16:00:00 UTC" "2025-01-12 16:00:00 UTC" "2025-01-13 16:00:00 UTC"
 [9] "2025-01-14 16:00:00 UTC" "2025-01-15 16:00:00 UTC"

attr(,"ledgr_history")$axis_names
 [1] "2025-01-06T16:00:00Z" "2025-01-07T16:00:00Z" "2025-01-08T16:00:00Z" "2025-01-09T16:00:00Z" "2025-01-10T16:00:00Z"
 [6] "2025-01-11T16:00:00Z" "2025-01-12T16:00:00Z" "2025-01-13T16:00:00Z" "2025-01-14T16:00:00Z" "2025-01-15T16:00:00Z"

attr(,"ledgr_history")$instrument_ids
[1] "AAA"

attr(,"ledgr_history")$selection
  instrument_id requested included exclusion_reason on_decision_axis admissible admissibility_reason
1           AAA      TRUE     TRUE                              TRUE       TRUE
  required_input_count carried_input_count carried_input_share finite_observation_count
1                   10                   0                   0                        5

attr(,"ledgr_history")$used_before_window
[1] FALSE

```

</details>

<a id="history-raw"></a>

<details>
<summary><strong>history-raw</strong> · ledgr history · 52 / 30 lines</summary>

```r
h
```

Result `ledgr_history/data.frame` (visible) · Print return `ledgr_history invisible`

**80 columns**

```text
ledgr_history
Source:    feature:median_3
Cutoff:    2025-01-15T16:00:00Z
Sessions:  10 of requested Inf
Included:  1 of 1 requested
Ready:     yes
Layout:    long
                ts_utc instrument_id           source value expected observed
1  2025-01-06 16:00:00           AAA feature:median_3    NA     TRUE     TRUE
2  2025-01-07 16:00:00           AAA feature:median_3    NA     TRUE     TRUE
3  2025-01-08 16:00:00           AAA feature:median_3    12     TRUE     TRUE
4  2025-01-09 16:00:00           AAA feature:median_3    NA     TRUE    FALSE
5  2025-01-10 16:00:00           AAA feature:median_3    NA     TRUE     TRUE
6  2025-01-11 16:00:00           AAA feature:median_3    NA     TRUE     TRUE
7  2025-01-12 16:00:00           AAA feature:median_3    18     TRUE     TRUE
8  2025-01-13 16:00:00           AAA feature:median_3    16     TRUE     TRUE
9  2025-01-14 16:00:00           AAA feature:median_3    11     TRUE     TRUE
10 2025-01-15 16:00:00           AAA feature:median_3     9     TRUE     TRUE
   is_missing input_carried calculated output_carried       source_ts_utc
1       FALSE         FALSE       TRUE          FALSE                <NA>
2       FALSE         FALSE       TRUE          FALSE                <NA>
3       FALSE         FALSE       TRUE          FALSE 2025-01-08 16:00:00
4        TRUE         FALSE      FALSE          FALSE                <NA>
5       FALSE         FALSE       TRUE          FALSE                <NA>
6       FALSE         FALSE       TRUE          FALSE                <NA>
7       FALSE         FALSE       TRUE          FALSE 2025-01-12 16:00:00
8       FALSE         FALSE       TRUE          FALSE 2025-01-13 16:00:00
9       FALSE         FALSE       TRUE          FALSE 2025-01-14 16:00:00
10      FALSE         FALSE       TRUE          FALSE 2025-01-15 16:00:00
   carry_age_sessions ready calculation_valid         missing_reason
1                  NA FALSE             FALSE              not_ready
2                  NA FALSE             FALSE              not_ready
3                   0  TRUE              TRUE
4                  NA FALSE             FALSE required_input_missing
5                  NA FALSE             FALSE              not_ready
6                  NA FALSE             FALSE              not_ready
7                   0  TRUE              TRUE
8                   0  TRUE              TRUE
9                   0  TRUE              TRUE
10                  0  TRUE              TRUE
   barrier_reason
1
2
3
4
5
6
7
8
9
10
# i Selection, exclusions and window: ledgr_history_info(x)
```

**120 columns**

```text
ledgr_history
Source:    feature:median_3
Cutoff:    2025-01-15T16:00:00Z
Sessions:  10 of requested Inf
Included:  1 of 1 requested
Ready:     yes
Layout:    long
                ts_utc instrument_id           source value expected observed is_missing input_carried calculated
1  2025-01-06 16:00:00           AAA feature:median_3    NA     TRUE     TRUE      FALSE         FALSE       TRUE
2  2025-01-07 16:00:00           AAA feature:median_3    NA     TRUE     TRUE      FALSE         FALSE       TRUE
3  2025-01-08 16:00:00           AAA feature:median_3    12     TRUE     TRUE      FALSE         FALSE       TRUE
4  2025-01-09 16:00:00           AAA feature:median_3    NA     TRUE    FALSE       TRUE         FALSE      FALSE
5  2025-01-10 16:00:00           AAA feature:median_3    NA     TRUE     TRUE      FALSE         FALSE       TRUE
6  2025-01-11 16:00:00           AAA feature:median_3    NA     TRUE     TRUE      FALSE         FALSE       TRUE
7  2025-01-12 16:00:00           AAA feature:median_3    18     TRUE     TRUE      FALSE         FALSE       TRUE
8  2025-01-13 16:00:00           AAA feature:median_3    16     TRUE     TRUE      FALSE         FALSE       TRUE
9  2025-01-14 16:00:00           AAA feature:median_3    11     TRUE     TRUE      FALSE         FALSE       TRUE
10 2025-01-15 16:00:00           AAA feature:median_3     9     TRUE     TRUE      FALSE         FALSE       TRUE
   output_carried       source_ts_utc carry_age_sessions ready calculation_valid         missing_reason barrier_reason
1           FALSE                <NA>                 NA FALSE             FALSE              not_ready
2           FALSE                <NA>                 NA FALSE             FALSE              not_ready
3           FALSE 2025-01-08 16:00:00                  0  TRUE              TRUE
4           FALSE                <NA>                 NA FALSE             FALSE required_input_missing
5           FALSE                <NA>                 NA FALSE             FALSE              not_ready
6           FALSE                <NA>                 NA FALSE             FALSE              not_ready
7           FALSE 2025-01-12 16:00:00                  0  TRUE              TRUE
8           FALSE 2025-01-13 16:00:00                  0  TRUE              TRUE
9           FALSE 2025-01-14 16:00:00                  0  TRUE              TRUE
10          FALSE 2025-01-15 16:00:00                  0  TRUE              TRUE
# i Selection, exclusions and window: ledgr_history_info(x)
```

</details>

<a id="history-info-raw"></a>

<details>
<summary><strong>history-info-raw</strong> · ledgr history info · 11 / 11 lines</summary>

```r
ledgr_history_info(h)
```

Result `ledgr_history_info/list` (visible) · Print return `ledgr_history_info invisible`

**80 and 120 columns**

```text
ledgr_history_info
Source:       feature:median_3
Cutoff:       2025-01-15T16:00:00Z
Window start: 2025-01-06T16:00:00Z
Sessions:     10 of requested Inf
Selector:     admissible
Requirements: 0 finite observations, 1 instruments
Ready:        yes
Included:     1 of 1 requested
Used before window: no
# i Selection table: info$selection
```

</details>

<a id="values-raw"></a>

<details>
<summary><strong>values-raw</strong> · data.frame · 11 / 11 lines</summary>

```r
as.data.frame(h)[, c("ts_utc", "value", "missing_reason")]
```

Result `data.frame` (visible) · Print return `data.frame invisible`

**80 and 120 columns**

```text
                ts_utc value         missing_reason
1  2025-01-06 16:00:00    NA              not_ready
2  2025-01-07 16:00:00    NA              not_ready
3  2025-01-08 16:00:00    12
4  2025-01-09 16:00:00    NA required_input_missing
5  2025-01-10 16:00:00    NA              not_ready
6  2025-01-11 16:00:00    NA              not_ready
7  2025-01-12 16:00:00    18
8  2025-01-13 16:00:00    16
9  2025-01-14 16:00:00    11
10 2025-01-15 16:00:00     9
```

</details>

<a id="matrix-default"></a>

<details>
<summary><strong>matrix-default</strong> · ledgr history matrix · 111 / 105 lines</summary>

```r
ledgr_history_matrix(h)
```

Result `ledgr_history_matrix/matrix/array` (visible) · Print return `ledgr_history_matrix invisible`

**80 columns**

```text
                     AAA
2025-01-06T16:00:00Z  NA
2025-01-07T16:00:00Z  NA
2025-01-08T16:00:00Z  12
2025-01-09T16:00:00Z  14
2025-01-10T16:00:00Z  14
2025-01-11T16:00:00Z  18
2025-01-12T16:00:00Z  18
2025-01-13T16:00:00Z  16
2025-01-14T16:00:00Z  11
2025-01-15T16:00:00Z   9
attr(,"class")
[1] "ledgr_history_matrix" "matrix"               "array"
attr(,"ledgr_history")
attr(,"ledgr_history")$source
attr(,"ledgr_history")$source$kind
[1] "feature"

attr(,"ledgr_history")$source$name
[1] "median_3"

attr(,"ledgr_history")$source$id
[1] "median_3"

attr(,"ledgr_history")$source$label
[1] "feature:median_3"


attr(,"ledgr_history")$snapshot_hash
[1] "4cb7c7981e3e6125fb395dbc45477cc505e03e53e7bbcc62b8aed889be4720c5"

attr(,"ledgr_history")$policy_identity
attr(,"ledgr_history")$policy_identity$policy_schema_version
[1] 1

attr(,"ledgr_history")$policy_identity$axis_rule_version
[1] 1

attr(,"ledgr_history")$policy_identity$cutoff_rule_version
[1] 1

attr(,"ledgr_history")$policy_identity$treatment_rule_version
[1] 1

attr(,"ledgr_history")$policy_identity$price_carry
[1] 5

attr(,"ledgr_history")$policy_identity$output_carry
NULL

attr(,"ledgr_history")$policy_identity$segment_limit
NULL


attr(,"ledgr_history")$data_start_utc
[1] "2025-01-06 16:00:00 UTC"

attr(,"ledgr_history")$window_start_utc
[1] "2025-01-06 16:00:00 UTC"

attr(,"ledgr_history")$cutoff_utc
[1] "2025-01-15 16:00:00 UTC"

attr(,"ledgr_history")$requested_lookback
[1] Inf

attr(,"ledgr_history")$available_lookback
[1] 10

attr(,"ledgr_history")$instruments
[1] "admissible"

attr(,"ledgr_history")$min_observations
[1] 0

attr(,"ledgr_history")$min_instruments
[1] 1

attr(,"ledgr_history")$passed_warmup
[1] TRUE

attr(,"ledgr_history")$layout
[1] "matrix"

attr(,"ledgr_history")$axis
 [1] "2025-01-06 16:00:00 UTC" "2025-01-07 16:00:00 UTC"
 [3] "2025-01-08 16:00:00 UTC" "2025-01-09 16:00:00 UTC"
 [5] "2025-01-10 16:00:00 UTC" "2025-01-11 16:00:00 UTC"
 [7] "2025-01-12 16:00:00 UTC" "2025-01-13 16:00:00 UTC"
 [9] "2025-01-14 16:00:00 UTC" "2025-01-15 16:00:00 UTC"

attr(,"ledgr_history")$axis_names
 [1] "2025-01-06T16:00:00Z" "2025-01-07T16:00:00Z" "2025-01-08T16:00:00Z"
 [4] "2025-01-09T16:00:00Z" "2025-01-10T16:00:00Z" "2025-01-11T16:00:00Z"
 [7] "2025-01-12T16:00:00Z" "2025-01-13T16:00:00Z" "2025-01-14T16:00:00Z"
[10] "2025-01-15T16:00:00Z"

attr(,"ledgr_history")$instrument_ids
[1] "AAA"

attr(,"ledgr_history")$selection
  instrument_id requested included exclusion_reason on_decision_axis admissible
1           AAA      TRUE     TRUE                              TRUE       TRUE
  admissibility_reason required_input_count carried_input_count
1                                        10                   1
  carried_input_share finite_observation_count
1                 0.1                        8

attr(,"ledgr_history")$used_before_window
[1] FALSE

```

**120 columns**

```text
                     AAA
2025-01-06T16:00:00Z  NA
2025-01-07T16:00:00Z  NA
2025-01-08T16:00:00Z  12
2025-01-09T16:00:00Z  14
2025-01-10T16:00:00Z  14
2025-01-11T16:00:00Z  18
2025-01-12T16:00:00Z  18
2025-01-13T16:00:00Z  16
2025-01-14T16:00:00Z  11
2025-01-15T16:00:00Z   9
attr(,"class")
[1] "ledgr_history_matrix" "matrix"               "array"
attr(,"ledgr_history")
attr(,"ledgr_history")$source
attr(,"ledgr_history")$source$kind
[1] "feature"

attr(,"ledgr_history")$source$name
[1] "median_3"

attr(,"ledgr_history")$source$id
[1] "median_3"

attr(,"ledgr_history")$source$label
[1] "feature:median_3"


attr(,"ledgr_history")$snapshot_hash
[1] "4cb7c7981e3e6125fb395dbc45477cc505e03e53e7bbcc62b8aed889be4720c5"

attr(,"ledgr_history")$policy_identity
attr(,"ledgr_history")$policy_identity$policy_schema_version
[1] 1

attr(,"ledgr_history")$policy_identity$axis_rule_version
[1] 1

attr(,"ledgr_history")$policy_identity$cutoff_rule_version
[1] 1

attr(,"ledgr_history")$policy_identity$treatment_rule_version
[1] 1

attr(,"ledgr_history")$policy_identity$price_carry
[1] 5

attr(,"ledgr_history")$policy_identity$output_carry
NULL

attr(,"ledgr_history")$policy_identity$segment_limit
NULL


attr(,"ledgr_history")$data_start_utc
[1] "2025-01-06 16:00:00 UTC"

attr(,"ledgr_history")$window_start_utc
[1] "2025-01-06 16:00:00 UTC"

attr(,"ledgr_history")$cutoff_utc
[1] "2025-01-15 16:00:00 UTC"

attr(,"ledgr_history")$requested_lookback
[1] Inf

attr(,"ledgr_history")$available_lookback
[1] 10

attr(,"ledgr_history")$instruments
[1] "admissible"

attr(,"ledgr_history")$min_observations
[1] 0

attr(,"ledgr_history")$min_instruments
[1] 1

attr(,"ledgr_history")$passed_warmup
[1] TRUE

attr(,"ledgr_history")$layout
[1] "matrix"

attr(,"ledgr_history")$axis
 [1] "2025-01-06 16:00:00 UTC" "2025-01-07 16:00:00 UTC" "2025-01-08 16:00:00 UTC" "2025-01-09 16:00:00 UTC"
 [5] "2025-01-10 16:00:00 UTC" "2025-01-11 16:00:00 UTC" "2025-01-12 16:00:00 UTC" "2025-01-13 16:00:00 UTC"
 [9] "2025-01-14 16:00:00 UTC" "2025-01-15 16:00:00 UTC"

attr(,"ledgr_history")$axis_names
 [1] "2025-01-06T16:00:00Z" "2025-01-07T16:00:00Z" "2025-01-08T16:00:00Z" "2025-01-09T16:00:00Z" "2025-01-10T16:00:00Z"
 [6] "2025-01-11T16:00:00Z" "2025-01-12T16:00:00Z" "2025-01-13T16:00:00Z" "2025-01-14T16:00:00Z" "2025-01-15T16:00:00Z"

attr(,"ledgr_history")$instrument_ids
[1] "AAA"

attr(,"ledgr_history")$selection
  instrument_id requested included exclusion_reason on_decision_axis admissible admissibility_reason
1           AAA      TRUE     TRUE                              TRUE       TRUE
  required_input_count carried_input_count carried_input_share finite_observation_count
1                   10                   1                 0.1                        8

attr(,"ledgr_history")$used_before_window
[1] FALSE

```

</details>

<a id="history-default"></a>

<details>
<summary><strong>history-default</strong> · ledgr history · 41 / 30 lines</summary>

```r
h
```

Result `ledgr_history/data.frame` (visible) · Print return `ledgr_history invisible`

**80 columns**

```text
ledgr_history
Source:    feature:median_3
Cutoff:    2025-01-15T16:00:00Z
Sessions:  10 of requested Inf
Included:  1 of 1 requested
Ready:     yes
Layout:    long
                ts_utc instrument_id           source value expected observed
1  2025-01-06 16:00:00           AAA feature:median_3    NA     TRUE     TRUE
2  2025-01-07 16:00:00           AAA feature:median_3    NA     TRUE     TRUE
3  2025-01-08 16:00:00           AAA feature:median_3    12     TRUE     TRUE
4  2025-01-09 16:00:00           AAA feature:median_3    14     TRUE    FALSE
5  2025-01-10 16:00:00           AAA feature:median_3    14     TRUE     TRUE
6  2025-01-11 16:00:00           AAA feature:median_3    18     TRUE     TRUE
7  2025-01-12 16:00:00           AAA feature:median_3    18     TRUE     TRUE
8  2025-01-13 16:00:00           AAA feature:median_3    16     TRUE     TRUE
9  2025-01-14 16:00:00           AAA feature:median_3    11     TRUE     TRUE
10 2025-01-15 16:00:00           AAA feature:median_3     9     TRUE     TRUE
   is_missing input_carried calculated output_carried       source_ts_utc
1       FALSE         FALSE       TRUE          FALSE                <NA>
2       FALSE         FALSE       TRUE          FALSE                <NA>
3       FALSE         FALSE       TRUE          FALSE 2025-01-08 16:00:00
4        TRUE          TRUE       TRUE          FALSE 2025-01-09 16:00:00
5       FALSE         FALSE       TRUE          FALSE 2025-01-10 16:00:00
6       FALSE         FALSE       TRUE          FALSE 2025-01-11 16:00:00
7       FALSE         FALSE       TRUE          FALSE 2025-01-12 16:00:00
8       FALSE         FALSE       TRUE          FALSE 2025-01-13 16:00:00
9       FALSE         FALSE       TRUE          FALSE 2025-01-14 16:00:00
10      FALSE         FALSE       TRUE          FALSE 2025-01-15 16:00:00
   carry_age_sessions ready calculation_valid missing_reason barrier_reason
1                  NA FALSE             FALSE      not_ready
2                  NA FALSE             FALSE      not_ready
3                   0  TRUE              TRUE
4                   0  TRUE              TRUE
5                   0  TRUE              TRUE
6                   0  TRUE              TRUE
7                   0  TRUE              TRUE
8                   0  TRUE              TRUE
9                   0  TRUE              TRUE
10                  0  TRUE              TRUE
# i Selection, exclusions and window: ledgr_history_info(x)
```

**120 columns**

```text
ledgr_history
Source:    feature:median_3
Cutoff:    2025-01-15T16:00:00Z
Sessions:  10 of requested Inf
Included:  1 of 1 requested
Ready:     yes
Layout:    long
                ts_utc instrument_id           source value expected observed is_missing input_carried calculated
1  2025-01-06 16:00:00           AAA feature:median_3    NA     TRUE     TRUE      FALSE         FALSE       TRUE
2  2025-01-07 16:00:00           AAA feature:median_3    NA     TRUE     TRUE      FALSE         FALSE       TRUE
3  2025-01-08 16:00:00           AAA feature:median_3    12     TRUE     TRUE      FALSE         FALSE       TRUE
4  2025-01-09 16:00:00           AAA feature:median_3    14     TRUE    FALSE       TRUE          TRUE       TRUE
5  2025-01-10 16:00:00           AAA feature:median_3    14     TRUE     TRUE      FALSE         FALSE       TRUE
6  2025-01-11 16:00:00           AAA feature:median_3    18     TRUE     TRUE      FALSE         FALSE       TRUE
7  2025-01-12 16:00:00           AAA feature:median_3    18     TRUE     TRUE      FALSE         FALSE       TRUE
8  2025-01-13 16:00:00           AAA feature:median_3    16     TRUE     TRUE      FALSE         FALSE       TRUE
9  2025-01-14 16:00:00           AAA feature:median_3    11     TRUE     TRUE      FALSE         FALSE       TRUE
10 2025-01-15 16:00:00           AAA feature:median_3     9     TRUE     TRUE      FALSE         FALSE       TRUE
   output_carried       source_ts_utc carry_age_sessions ready calculation_valid missing_reason barrier_reason
1           FALSE                <NA>                 NA FALSE             FALSE      not_ready
2           FALSE                <NA>                 NA FALSE             FALSE      not_ready
3           FALSE 2025-01-08 16:00:00                  0  TRUE              TRUE
4           FALSE 2025-01-09 16:00:00                  0  TRUE              TRUE
5           FALSE 2025-01-10 16:00:00                  0  TRUE              TRUE
6           FALSE 2025-01-11 16:00:00                  0  TRUE              TRUE
7           FALSE 2025-01-12 16:00:00                  0  TRUE              TRUE
8           FALSE 2025-01-13 16:00:00                  0  TRUE              TRUE
9           FALSE 2025-01-14 16:00:00                  0  TRUE              TRUE
10          FALSE 2025-01-15 16:00:00                  0  TRUE              TRUE
# i Selection, exclusions and window: ledgr_history_info(x)
```

</details>

<a id="history-info-default"></a>

<details>
<summary><strong>history-info-default</strong> · ledgr history info · 11 / 11 lines</summary>

```r
ledgr_history_info(h)
```

Result `ledgr_history_info/list` (visible) · Print return `ledgr_history_info invisible`

**80 and 120 columns**

```text
ledgr_history_info
Source:       feature:median_3
Cutoff:       2025-01-15T16:00:00Z
Window start: 2025-01-06T16:00:00Z
Sessions:     10 of requested Inf
Selector:     admissible
Requirements: 0 finite observations, 1 instruments
Ready:        yes
Included:     1 of 1 requested
Used before window: no
# i Selection table: info$selection
```

</details>

<a id="values-default"></a>

<details>
<summary><strong>values-default</strong> · data.frame · 11 / 11 lines</summary>

```r
as.data.frame(h)[, c("ts_utc", "value", "missing_reason")]
```

Result `data.frame` (visible) · Print return `data.frame invisible`

**80 and 120 columns**

```text
                ts_utc value missing_reason
1  2025-01-06 16:00:00    NA      not_ready
2  2025-01-07 16:00:00    NA      not_ready
3  2025-01-08 16:00:00    12
4  2025-01-09 16:00:00    14
5  2025-01-10 16:00:00    14
6  2025-01-11 16:00:00    18
7  2025-01-12 16:00:00    18
8  2025-01-13 16:00:00    16
9  2025-01-14 16:00:00    11
10 2025-01-15 16:00:00     9
```

</details>

<a id="incomplete"></a>

<details>
<summary><strong>incomplete</strong> · ledgr backtest · 24 / 24 lines</summary>

```r
bt
```

Result `ledgr_backtest/ledgr_run` (visible) · Print return `ledgr_backtest invisible`

**80 and 120 columns**

```text
ledgr Backtest Results
======================

Run ID:                            interrupted
Period:                            2025-01-06T16:00:00Z to 2025-01-08T16:00:00Z
Execution Clock:                   declared_sessions
Opening Cash:                      $100.00
Final Equity:                      $128.00
Total Return (achieved prefix):    6.67%
Max Drawdown (achieved prefix):    0.00%
Closed Trades:                     0
  Cash refusals (insufficient_cash): 0
Sizing coverage (pooled):          N/A
Final actual invested exposure:    21.88%
Sizing intent coverage:            unavailable (raw quantity targets)
Metric Calendar:                   US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)

Economic events: NOT SUPPLIED - returns may omit distributions
Price basis: split_adjusted (declared)
Valuation: STOPPED - 1 holding without a permissible mark at 2025-01-09T16:00:00Z (AAA); the run is INCOMPLETE (valuation_horizon_exhausted)
Point in time: fixed basket; valuation stale-mark horizon 0 sessions (declared); assumption-backed facts: sessions (knowledge assumed effective)
History policy: price carry 5 sessions (default); output carry off (default); segment limit 4 per fact, at least 16 (default)

Use summary(bt) for metrics and evidence
```

</details>

<a id="incomplete-summary"></a>

<details>
<summary><strong>incomplete-summary</strong> · ledgr backtest · 80 / 80 lines</summary>

```r
summary(bt)
```

Result `ledgr_backtest/ledgr_run` (invisible) · Print return `-`

**80 and 120 columns**

```text
ledgr Backtest Summary
======================

Achieved-Prefix Metrics (2025-01-06T16:00:00Z to 2025-01-08T16:00:00Z):
  Total Return (prefix):    6.67%
  Annualized Return:        withheld (achieved window is shorter than requested)
  Max Drawdown (prefix):    0.00%

Risk Metrics:
  Risk-Free Rate:      0.00% annual
  Annualization:       252 periods/year (US equity daily (default))
  Volatility (annual): withheld (achieved window is shorter than requested)
  Sharpe Ratio:        withheld (achieved window is shorter than requested)

Trade Statistics:
  Closed Trades:       0
  Win Rate:            N/A (no trades)
  Avg Trade:           N/A (no trades)

Exposure:
  Time in Market:      100.00%
  Cash refusals (insufficient_cash): 0

Sizing Evidence:
  Decision clock:                    accepted decision mark
  Currency:                          USD
  Aggregation:                       exposure-weighted across priced sizing rows
  Evidenced decisions (may overlap): 0
  Decisions with unavailable intent: 3
  Decisions with no sizing instruction: 0
  Rounded-to-zero instructions:      0
  Coverage (pooled):                 N/A
  Coverage (minimum decision):       N/A
  Coverage (last decision):          N/A
  Final actual invested exposure:    21.88% (final valued pulse)
  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):
    Requested value:                 NA
    Post-guard pre-floor value:       NA
    Rounded value:                   NA
    Rounding difference:             NA

Execution Evidence:
  Execution Clock:      declared_sessions
  Fill Timing:         availability_open_v2
  Timing Version:      2
  Quantity steps: whole units (default).

Valuation Evidence:
Valuation: STOPPED - 1 holding without a permissible mark at 2025-01-09T16:00:00Z (AAA); the run is INCOMPLETE (valuation_horizon_exhausted)
  Universe:                    fixed basket
  Assumption-backed facts:     sessions (knowledge assumed effective)
  Stale-mark horizon:          0 sessions (declared)
  Exhausted marks:             refuse
  Stale instrument-sessions:   0
  Frozen instrument-sessions:  0
  Longest freeze:              0 sessions
  Max frozen value:            0
  Max frozen weight:           0.00%
  Frozen at end:               0 holdings, 0 (0.00% of equity)
  Return if frozen worthless:  not applicable

History Policy:
  Price carry:                 5 sessions (default)
  Output carry:                off (default)
  Segment limit:               4 per fact, at least 16 (default)

Completion Evidence:
  Status:           INCOMPLETE
  Requested Window: 2025-01-06T16:00:00Z to 2025-01-15T16:00:00Z
  Achieved Window:  2025-01-06T16:00:00Z to 2025-01-08T16:00:00Z
  Stop Reason:      valuation_horizon_exhausted
  Last Fully Valued: 2025-01-08T16:00:00Z
  Last Executed:    unknown
  Performance:       incomplete
  Affected IDs:      AAA

Corporate-Action Evidence:
Economic events: NOT SUPPLIED - returns may omit distributions
Price basis: split_adjusted (declared)
  Full policy record: ledgr_corporate_action_summary(bt)
```

</details>

<a id="incomplete-completion"></a>

<details>
<summary><strong>incomplete-completion</strong> · ledgr run completion · 13 / 13 lines</summary>

```r
ledgr_run_completion(bt)
```

Result `ledgr_run_completion/list` (visible) · Print return `ledgr_run_completion invisible`

**80 and 120 columns**

```text
Completion Evidence:
  Status:           INCOMPLETE
  Requested Window: 2025-01-06T16:00:00Z to 2025-01-15T16:00:00Z
  Achieved Window:  2025-01-06T16:00:00Z to 2025-01-08T16:00:00Z
  Stop Reason:      valuation_horizon_exhausted
  Last Fully Valued: 2025-01-08T16:00:00Z
  Last Executed:    unknown
  Performance:       incomplete
  Affected IDs:      AAA

  Cash refusals (insufficient_cash): 0
  Affected Exposure: 28
  Exposure Basis:    last_accepted_close_gross
```

</details>

<a id="incomplete-valuation"></a>

<details>
<summary><strong>incomplete-valuation</strong> · ledgr valuation summary · 19 / 19 lines</summary>

```r
ledgr_valuation_summary(bt)
```

Result `ledgr_valuation_summary/list` (visible) · Print return `ledgr_valuation_summary invisible`

**80 and 120 columns**

```text

Valuation Evidence:
Valuation: STOPPED - 1 holding without a permissible mark at 2025-01-09T16:00:00Z (AAA); the run is INCOMPLETE (valuation_horizon_exhausted)
  Universe:                    fixed basket
  Assumption-backed facts:     sessions (knowledge assumed effective)
  Stale-mark horizon:          0 sessions (declared)
  Exhausted marks:             refuse
  Stale instrument-sessions:   0
  Frozen instrument-sessions:  0
  Longest freeze:              0 sessions
  Max frozen value:            0
  Max frozen weight:           0.00%
  Frozen at end:               0 holdings, 0 (0.00% of equity)
  Return if frozen worthless:  not applicable

History Policy:
  Price carry:                 5 sessions (default)
  Output carry:                off (default)
  Segment limit:               4 per fact, at least 16 (default)
```

</details>

<a id="incomplete-list"></a>

<details>
<summary><strong>incomplete-list</strong> · ledgr run list · 13 / 13 lines</summary>

```r
ledgr_run_list(s)
```

Result `ledgr_run_list/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_run_list invisible`

**80 columns**

```text
# ledgr run list
# A tibble: 1 × 10
  run_id      label tags  status     final_equity total_return
  <chr>       <chr> <chr> <chr>             <dbl> <chr>
1 interrupted <NA>  <NA>  INCOMPLETE          128 +6.7%
  complete_performance achieved_end_utc    valuation_state reproducibility_level
  <lgl>                <dttm>              <chr>           <chr>
1 FALSE                2025-01-08 16:00:00 current         tier_1

# i 1 runs attempted: 0 done, 1 incomplete, 0 failed.
# i INCOMPLETE metrics describe the achieved prefix only.
# i Full identity and telemetry columns remain available on this tibble.
# i Inspect one run with ledgr_run_info(snapshot, run_id).
```

**120 columns**

```text
# ledgr run list
# A tibble: 1 × 10
  run_id      label tags  status     final_equity total_return complete_performance achieved_end_utc    valuation_state
  <chr>       <chr> <chr> <chr>             <dbl> <chr>        <lgl>                <dttm>              <chr>
1 interrupted <NA>  <NA>  INCOMPLETE          128 +6.7%        FALSE                2025-01-08 16:00:00 current
  reproducibility_level
  <chr>
1 tier_1

# i 1 runs attempted: 0 done, 1 incomplete, 0 failed.
# i INCOMPLETE metrics describe the achieved prefix only.
# i Full identity and telemetry columns remain available on this tibble.
# i Inspect one run with ledgr_run_info(snapshot, run_id).
```

</details>

## Runs and readers

<a id="run"></a>

<details>
<summary><strong>run</strong> · ledgr backtest · 21 / 21 lines</summary>

```r
bt
```

Result `ledgr_backtest/ledgr_run` (visible) · Print return `ledgr_backtest invisible`

**80 and 120 columns**

```text
ledgr Backtest Results
======================

Run ID:                            one
Period:                            2025-01-06 to 2025-01-17
Execution Clock:                   bar_native
Opening Cash:                      $1000.00
Final Equity:                      $1000.00
Total Return:                      0.00%
Max Drawdown:                      -0.60%
Closed Trades:                     0
  Cash refusals (insufficient_cash): 0
Sizing coverage (pooled):          N/A
Final actual invested exposure:    10.00%
Sizing intent coverage:            unavailable (raw quantity targets)
Metric Calendar:                   US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)

Economic events: NOT SUPPLIED - returns may omit distributions
Price basis: split_adjusted (declared)

Use summary(bt) for metrics and evidence
```

</details>

<a id="sizing"></a>

<details>
<summary><strong>sizing</strong> · ledgr result diagnostics · 9 / 7 lines</summary>

```r
diagnostics[diagnostics$stage == "sizing", ]
```

Result `ledgr_result_diagnostics/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_diagnostics invisible`

**80 columns**

```text
# A tibble: 1 × 22
  run_id diagnostic_seq ts_utc     instrument_id stage  outcome     reason_code
  <chr>           <int> <date>     <chr>         <chr>  <chr>       <chr>
1 one                 1 2025-01-06 ""            sizing unavailable sizing_inte…
# ℹ 15 more variables: reasons <chr>, target <dbl>, quantity <dbl>,
#   price <dbl>, mark_source <chr>, mark_age <int>, decision_ts_utc <dttm>,
#   execution_ts_utc <dttm>, event_seq <int>, target_before_risk <dbl>,
#   target_after_risk <dbl>, position_before <dbl>, position_after <dbl>,
#   feature_identity <list>, detail <list>
```

**120 columns**

```text
# A tibble: 1 × 22
  run_id diagnostic_seq ts_utc     instrument_id stage  outcome    reason_code reasons target quantity price mark_source
  <chr>           <int> <date>     <chr>         <chr>  <chr>      <chr>       <chr>    <dbl>    <dbl> <dbl> <chr>
1 one                 1 2025-01-06 ""            sizing unavailab… sizing_int… raw_qu…     NA       NA    NA ""
# ℹ 10 more variables: mark_age <int>, decision_ts_utc <dttm>, execution_ts_utc <dttm>, event_seq <int>,
#   target_before_risk <dbl>, target_after_risk <dbl>, position_before <dbl>, position_after <dbl>,
#   feature_identity <list>, detail <list>
```

</details>

<a id="config"></a>

<details>
<summary><strong>config</strong> · ledgr config · 8 / 8 lines</summary>

```r
bt$config
```

Result `ledgr_config/list` (visible) · Print return `ledgr_config invisible`

**80 and 120 columns**

```text
ledgr_config
============
Snapshot ID: weeks
Universe:    AAA
Backtest:    2025-01-06T00:00:00Z to 2025-01-17T00:00:00Z
Initial Cash: 1000
Timing Model: next_open
Strategy:    functional
```

</details>

<a id="metrics"></a>

<details>
<summary><strong>metrics</strong> · ledgr metrics · 13 / 13 lines</summary>

```r
ledgr_compute_metrics(bt)
```

Result `ledgr_metrics/list` (visible) · Print return `ledgr_metrics invisible`

**80 and 120 columns**

```text
ledgr Metrics
=============
  Total Return:          0.00%
  Annualized Return:     0.00%
  Volatility (annual):   2.74%
  Sharpe Ratio:          0.012
  Max Drawdown:          -0.60%
  Closed Trades:         0
  Win Rate:              N/A
  Avg Trade:             N/A
  Time in Market:        90.00%
Context: risk-free 0.00% annual; 252 periods/year (US equity daily (default)); hash 1f35c348dec2
Scope: persisted equity prefix; use summary(bt) for completion-aware reporting
```

</details>

<a id="metric-values"></a>

<details>
<summary><strong>metric-values</strong> · numeric · 2 / 2 lines</summary>

```r
unlist(ledgr_compute_metrics(bt)[c("total_return", "max_drawdown")])
```

Result `numeric` (visible) · Print return `numeric invisible`

**80 and 120 columns**

```text
total_return max_drawdown
 0.000000000 -0.005964215
```

</details>

<a id="formatted"></a>

<details>
<summary><strong>formatted</strong> · character · 11 / 11 lines</summary>

```r
format(ledgr_compute_metrics(bt))
```

Result `character` (visible) · Print return `character invisible`

**80 and 120 columns**

```text
 [1] "  Total Return:          0.00%"
 [2] "  Annualized Return:     0.00%"
 [3] "  Volatility (annual):   2.74%"
 [4] "  Sharpe Ratio:          0.012"
 [5] "  Max Drawdown:          -0.60%"
 [6] "  Closed Trades:         0"
 [7] "  Win Rate:              N/A"
 [8] "  Avg Trade:             N/A"
 [9] "  Time in Market:        90.00%"
[10] "Context: risk-free 0.00% annual; 252 periods/year (US equity daily (default)); hash 1f35c348dec2"
[11] "Scope: persisted equity prefix; use summary(bt) for completion-aware reporting"
```

</details>

<a id="valuation-summary"></a>

<details>
<summary><strong>valuation-summary</strong> · ledgr valuation summary · 1 / 1 lines</summary>

```r
ledgr_valuation_summary(bt)
```

Result `ledgr_valuation_summary/list` (visible) · Print return `ledgr_valuation_summary invisible`

**80 and 120 columns**

```text
Valuation: not applicable (dense run without a valuation policy)
```

</details>

<a id="corporate-actions"></a>

<details>
<summary><strong>corporate-actions</strong> · ledgr corporate action summary · 98 / 89 lines</summary>

```r
ledgr_corporate_action_summary(bt)
```

Result `ledgr_corporate_action_summary/list` (visible) · Print return `ledgr_corporate_action_summary invisible`

**80 columns**

```text
$corporate_action_fidelity
[1] "not_supplied"

$facts_supplied
[1] FALSE

$price_basis
[1] "split_adjusted"

$price_basis_default
[1] FALSE

$selected_settings
             cash_amount             cash_posting   held_terminal_position
                 "gross"        "effective_close"       "last_permissible"
    unsupported_quantity frozen_terminal_position
           "report_only"              "write_off"

$selected_identities
                                                          cash_amount
                      "ledgr.corporate_action.cash_amount.gross.v001"
                                                         cash_posting
           "ledgr.corporate_action.cash_posting.effective_close.v001"
                                               held_terminal_position
"ledgr.corporate_action.held_terminal_position.last_permissible.v002"
                                                 unsupported_quantity
       "ledgr.corporate_action.unsupported_quantity.report_only.v002"
                                             frozen_terminal_position
     "ledgr.corporate_action.frozen_terminal_position.write_off.v001"

$terminal_outcomes
# A tibble: 0 × 16
# ℹ 16 variables: ts_utc <dttm>, instrument_id <chr>, source <chr>,
#   source_fact_id <chr>, terminal_event <chr>, matched_label <chr>,
#   choice <chr>, basis <chr>, assumption <chr>, assumption_label <chr>,
#   disposition_policy_id <chr>, quantity <dbl>, price <dbl>, proceeds <dbl>,
#   realized_model_pnl <dbl>, haircut_fraction <dbl>

$choice_counts
                      cash_amount.gross                      cash_amount.refuse
                                      0                                       0
           cash_posting.effective_close                  cash_posting.next_open
                                      0                                       0
                    cash_posting.refuse held_terminal_position.last_permissible
                                      0                                       0
       held_terminal_position.last_mark          held_terminal_position.haircut
                                      0                                       0
       held_terminal_position.write_off           held_terminal_position.refuse
                                      0                                       0
       unsupported_quantity.report_only             unsupported_quantity.refuse
                                      0                                       0
     frozen_terminal_position.write_off      frozen_terminal_position.last_mark
                                      0                                       0
        frozen_terminal_position.refuse
                                      0

$refusal_counts
named integer(0)

$refusal_entitled_quantity
named numeric(0)

$sealed_refusal_counts
named integer(0)

$late_arrival_count
[1] 0

$affected_marked_exposure
[1] 0

$gross_cash_posted
[1] 0

$modeled_terminal_proceeds
[1] 0

$positions_disposed
[1] 0

$realized_model_pnl
[1] 0

$unsupported_facts
[1] 0

$omitted_value
 [1] source_fact_id                      subtype
 [3] parent_instrument_id                recipient_instrument_id
 [5] entitled_parent_quantity            modeled_cash_credited
 [7] estimated_contractual_consideration difference
 [9] successor_exposure_not_represented  recipient_mark
[11] valuation_ts_utc                    estimate_label
[13] affected_marked_exposure
<0 rows> (or 0-length row.names)

attr(,"class")
[1] "ledgr_corporate_action_summary" "list"
```

**120 columns**

```text
$corporate_action_fidelity
[1] "not_supplied"

$facts_supplied
[1] FALSE

$price_basis
[1] "split_adjusted"

$price_basis_default
[1] FALSE

$selected_settings
             cash_amount             cash_posting   held_terminal_position     unsupported_quantity
                 "gross"        "effective_close"       "last_permissible"            "report_only"
frozen_terminal_position
             "write_off"

$selected_identities
                                                          cash_amount
                      "ledgr.corporate_action.cash_amount.gross.v001"
                                                         cash_posting
           "ledgr.corporate_action.cash_posting.effective_close.v001"
                                               held_terminal_position
"ledgr.corporate_action.held_terminal_position.last_permissible.v002"
                                                 unsupported_quantity
       "ledgr.corporate_action.unsupported_quantity.report_only.v002"
                                             frozen_terminal_position
     "ledgr.corporate_action.frozen_terminal_position.write_off.v001"

$terminal_outcomes
# A tibble: 0 × 16
# ℹ 16 variables: ts_utc <dttm>, instrument_id <chr>, source <chr>, source_fact_id <chr>, terminal_event <chr>,
#   matched_label <chr>, choice <chr>, basis <chr>, assumption <chr>, assumption_label <chr>,
#   disposition_policy_id <chr>, quantity <dbl>, price <dbl>, proceeds <dbl>, realized_model_pnl <dbl>,
#   haircut_fraction <dbl>

$choice_counts
                      cash_amount.gross                      cash_amount.refuse            cash_posting.effective_close
                                      0                                       0                                       0
                 cash_posting.next_open                     cash_posting.refuse held_terminal_position.last_permissible
                                      0                                       0                                       0
       held_terminal_position.last_mark          held_terminal_position.haircut        held_terminal_position.write_off
                                      0                                       0                                       0
          held_terminal_position.refuse        unsupported_quantity.report_only             unsupported_quantity.refuse
                                      0                                       0                                       0
     frozen_terminal_position.write_off      frozen_terminal_position.last_mark         frozen_terminal_position.refuse
                                      0                                       0                                       0

$refusal_counts
named integer(0)

$refusal_entitled_quantity
named numeric(0)

$sealed_refusal_counts
named integer(0)

$late_arrival_count
[1] 0

$affected_marked_exposure
[1] 0

$gross_cash_posted
[1] 0

$modeled_terminal_proceeds
[1] 0

$positions_disposed
[1] 0

$realized_model_pnl
[1] 0

$unsupported_facts
[1] 0

$omitted_value
 [1] source_fact_id                      subtype                             parent_instrument_id
 [4] recipient_instrument_id             entitled_parent_quantity            modeled_cash_credited
 [7] estimated_contractual_consideration difference                          successor_exposure_not_represented
[10] recipient_mark                      valuation_ts_utc                    estimate_label
[13] affected_marked_exposure
<0 rows> (or 0-length row.names)

attr(,"class")
[1] "ledgr_corporate_action_summary" "list"
```

</details>

<a id="fills"></a>

<details>
<summary><strong>fills</strong> · tbl df · 5 / 4 lines</summary>

```r
ledgr_run_fills(bt)
```

Result `tbl_df/tbl/data.frame` (visible) · Print return `tbl_df invisible`

**80 columns**

```text
# A tibble: 1 × 10
  event_seq ts_utc              recording_pulse_ts_utc instrument_id side    qty
      <int> <dttm>              <dttm>                 <chr>         <chr> <dbl>
1         1 2025-01-07 00:00:00 2025-01-07 00:00:00    AAA           BUY       1
# ℹ 4 more variables: price <dbl>, fee <dbl>, realized_pnl <dbl>, action <chr>
```

**120 columns**

```text
# A tibble: 1 × 10
  event_seq ts_utc              recording_pulse_ts_utc instrument_id side    qty price   fee realized_pnl action
      <int> <dttm>              <dttm>                 <chr>         <chr> <dbl> <dbl> <dbl>        <dbl> <chr>
1         1 2025-01-07 00:00:00 2025-01-07 00:00:00    AAA           BUY       1   100     0            0 OPEN
```

</details>

<a id="fills-result"></a>

<details>
<summary><strong>fills-result</strong> · ledgr result fills · 5 / 4 lines</summary>

```r
ledgr_results(bt, "fills")
```

Result `ledgr_result_fills/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_fills invisible`

**80 columns**

```text
# A tibble: 1 × 10
  event_seq ts_utc     recording_pulse_ts_utc instrument_id side    qty price
      <int> <date>     <dttm>                 <chr>         <chr> <dbl> <dbl>
1         1 2025-01-07 2025-01-07 00:00:00    AAA           BUY       1   100
# ℹ 3 more variables: fee <dbl>, realized_pnl <dbl>, action <chr>
```

**120 columns**

```text
# A tibble: 1 × 10
  event_seq ts_utc     recording_pulse_ts_utc instrument_id side    qty price   fee realized_pnl action
      <int> <date>     <dttm>                 <chr>         <chr> <dbl> <dbl> <dbl>        <dbl> <chr>
1         1 2025-01-07 2025-01-07 00:00:00    AAA           BUY       1   100     0            0 OPEN
```

</details>

<a id="returns-run"></a>

<details>
<summary><strong>returns-run</strong> · ledgr result returns · 13 / 13 lines</summary>

```r
ledgr_results(bt, "returns")
```

Result `ledgr_result_returns/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_returns invisible`

**80 and 120 columns**

```text
# A tibble: 10 × 3
   ts_utc     equity period_return
   <date>      <dbl>         <dbl>
 1 2025-01-06   1000      NA
 2 2025-01-07   1000       0
 3 2025-01-08   1002       0.00200
 4 2025-01-09   1004       0.00200
 5 2025-01-10   1006       0.00199
 6 2025-01-13   1006       0
 7 2025-01-14   1006       0
 8 2025-01-15   1004      -0.00199
 9 2025-01-16   1002      -0.00199
10 2025-01-17   1000      -0.00200
```

</details>

<a id="ledger"></a>

<details>
<summary><strong>ledger</strong> · ledgr result ledger · 11 / 9 lines</summary>

```r
ledgr_results(bt, "ledger")
```

Result `ledgr_result_ledger/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_ledger invisible`

**80 columns**

```text
# A tibble: 1 × 31
  event_id    run_id ts_utc     event_type instrument_id side    qty price   fee
  <chr>       <chr>  <date>     <chr>      <chr>         <chr> <dbl> <dbl> <dbl>
1 one_000000… one    2025-01-07 FILL       AAA           BUY       1   100     0
# ℹ 22 more variables: event_seq <int>, cash_delta <dbl>, position_delta <dbl>,
#   source <chr>, source_fact_id <chr>, entitled_quantity <dbl>,
#   gross_cash_per_parent_unit <dbl>, amount_policy_id <chr>,
#   posting_policy_id <chr>, late_arrival <lgl>,
#   affected_marked_exposure <dbl>, terminal_event <chr>, matched_label <chr>,
#   disposition_policy_id <chr>, disposition_choice <chr>,
#   disposition_basis <chr>, mark_source <chr>, mark_source_ts_utc <dttm>, …
```

**120 columns**

```text
# A tibble: 1 × 31
  event_id run_id ts_utc     event_type instrument_id side    qty price   fee event_seq cash_delta position_delta source
  <chr>    <chr>  <date>     <chr>      <chr>         <chr> <dbl> <dbl> <dbl>     <int>      <dbl>          <dbl> <chr>
1 one_000… one    2025-01-07 FILL       AAA           BUY       1   100     0         1       -100              1 <NA>
# ℹ 18 more variables: source_fact_id <chr>, entitled_quantity <dbl>, gross_cash_per_parent_unit <dbl>,
#   amount_policy_id <chr>, posting_policy_id <chr>, late_arrival <lgl>, affected_marked_exposure <dbl>,
#   terminal_event <chr>, matched_label <chr>, disposition_policy_id <chr>, disposition_choice <chr>,
#   disposition_basis <chr>, mark_source <chr>, mark_source_ts_utc <dttm>, mark_age <int>, haircut_fraction <dbl>,
#   position_before <dbl>, realized_model_pnl <dbl>
```

</details>

<a id="availability"></a>

<details>
<summary><strong>availability</strong> · ledgr result availability · 16 / 15 lines</summary>

```r
ledgr_results(bt, "availability")
```

Result `ledgr_result_availability/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_availability invisible`

**80 columns**

```text
# A tibble: 10 × 12
   ts_utc     instrument_id member held  target_restricted admissible
   <date>     <chr>         <lgl>  <lgl> <lgl>             <lgl>
 1 2025-01-06 AAA           TRUE   FALSE FALSE             TRUE
 2 2025-01-07 AAA           TRUE   TRUE  FALSE             TRUE
 3 2025-01-08 AAA           TRUE   TRUE  FALSE             TRUE
 4 2025-01-09 AAA           TRUE   TRUE  FALSE             TRUE
 5 2025-01-10 AAA           TRUE   TRUE  FALSE             TRUE
 6 2025-01-13 AAA           TRUE   TRUE  FALSE             TRUE
 7 2025-01-14 AAA           TRUE   TRUE  FALSE             TRUE
 8 2025-01-15 AAA           TRUE   TRUE  FALSE             TRUE
 9 2025-01-16 AAA           TRUE   TRUE  FALSE             TRUE
10 2025-01-17 AAA           TRUE   TRUE  FALSE             TRUE
# ℹ 6 more variables: target_restriction_reason <chr>,
#   target_restriction_reasons <chr>, priced <lgl>, mark_source <chr>,
#   mark_age <int>, status <chr>
```

**120 columns**

```text
# A tibble: 10 × 12
   ts_utc     instrument_id member held  target_restricted admissible target_restriction_reason target_restriction_rea…¹
   <date>     <chr>         <lgl>  <lgl> <lgl>             <lgl>      <chr>                     <chr>
 1 2025-01-06 AAA           TRUE   FALSE FALSE             TRUE       ""                        ""
 2 2025-01-07 AAA           TRUE   TRUE  FALSE             TRUE       ""                        ""
 3 2025-01-08 AAA           TRUE   TRUE  FALSE             TRUE       ""                        ""
 4 2025-01-09 AAA           TRUE   TRUE  FALSE             TRUE       ""                        ""
 5 2025-01-10 AAA           TRUE   TRUE  FALSE             TRUE       ""                        ""
 6 2025-01-13 AAA           TRUE   TRUE  FALSE             TRUE       ""                        ""
 7 2025-01-14 AAA           TRUE   TRUE  FALSE             TRUE       ""                        ""
 8 2025-01-15 AAA           TRUE   TRUE  FALSE             TRUE       ""                        ""
 9 2025-01-16 AAA           TRUE   TRUE  FALSE             TRUE       ""                        ""
10 2025-01-17 AAA           TRUE   TRUE  FALSE             TRUE       ""                        ""
# ℹ abbreviated name: ¹​target_restriction_reasons
# ℹ 4 more variables: priced <lgl>, mark_source <chr>, mark_age <int>, status <chr>
```

</details>

<a id="equity"></a>

<details>
<summary><strong>equity</strong> · ledgr result equity · 13 / 13 lines</summary>

```r
ledgr_results(bt, "equity")
```

Result `ledgr_result_equity/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_equity invisible`

**80 and 120 columns**

```text
# A tibble: 10 × 6
   ts_utc     equity  cash positions_value running_max drawdown
   <date>      <dbl> <dbl>           <dbl>       <dbl>    <dbl>
 1 2025-01-06   1000  1000               0        1000  0
 2 2025-01-07   1000   900             100        1000  0
 3 2025-01-08   1002   900             102        1002  0
 4 2025-01-09   1004   900             104        1004  0
 5 2025-01-10   1006   900             106        1006  0
 6 2025-01-13   1006   900             106        1006  0
 7 2025-01-14   1006   900             106        1006  0
 8 2025-01-15   1004   900             104        1006 -0.00199
 9 2025-01-16   1002   900             102        1006 -0.00398
10 2025-01-17   1000   900             100        1006 -0.00596
```

</details>

<a id="bad-reader"></a>

<details>
<summary><strong>bad-reader</strong> · error · 1 / 1 lines</summary>

```r
ledgr_results(bt, "orders")
```

Result `error` (condition) · Print return `-`

**80 and 120 columns**

```text
ledgr_invalid_result_table Unknown ledgr result table `orders`. Use one of: equity, returns, fills, trades, ledger, diagnostics, availability, reconciliation.
```

</details>

<a id="reopened-fills"></a>

<details>
<summary><strong>reopened-fills</strong> · tbl df · 5 / 4 lines</summary>

```r
{
    other <- ledgr_run_open(s, "one")
    incoming <- ledgr_run_fills(other)
    close(other)
    stopifnot(identical(direct, incoming))
    incoming
}
```

Result `tbl_df/tbl/data.frame` (visible) · Print return `tbl_df invisible`

**80 columns**

```text
# A tibble: 1 × 10
  event_seq ts_utc              recording_pulse_ts_utc instrument_id side    qty
      <int> <dttm>              <dttm>                 <chr>         <chr> <dbl>
1         1 2025-01-07 00:00:00 2025-01-07 00:00:00    AAA           BUY       1
# ℹ 4 more variables: price <dbl>, fee <dbl>, realized_pnl <dbl>, action <chr>
```

**120 columns**

```text
# A tibble: 1 × 10
  event_seq ts_utc              recording_pulse_ts_utc instrument_id side    qty price   fee realized_pnl action
      <int> <dttm>              <dttm>                 <chr>         <chr> <dbl> <dbl> <dbl>        <dbl> <chr>
1         1 2025-01-07 00:00:00 2025-01-07 00:00:00    AAA           BUY       1   100     0            0 OPEN
```

</details>

<a id="run-info"></a>

<details>
<summary><strong>run-info</strong> · ledgr run info · 32 / 32 lines</summary>

```r
ledgr_run_info(s, "one")
```

Result `ledgr_run_info/list` (visible) · Print return `ledgr_run_info invisible`

**80 and 120 columns**

```text
ledgr Run Info
==============

Run ID:           one
Label:            NA
Status:           DONE
Archived:         FALSE
Tags:             NA

Completion Evidence:
  Status:           DONE
  Requested Window: 2025-01-06T00:00:00Z to 2025-01-17T00:00:00Z
  Achieved Window:  2025-01-06T00:00:00Z to 2025-01-17T00:00:00Z
  Stop Reason:      none
  Last Fully Valued: 2025-01-17T00:00:00Z
  Last Executed:    2025-01-07T00:00:00Z
  Performance:       complete
  Affected IDs:      none recorded

Snapshot:         weeks
Snapshot Hash:    31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea
Snapshot source:  embedded
Snapshot evidence:local match
Feature Set Hash: ce8aa03ebd263289b1a701a00711bbea4f00b27a1ba393e8f0878b83828e3745
Risk Chain Hash:  ce0aa2d6f312a942e4a35c4c5f3244333b5ea9a0723893acaf444cc005cd4675
Config Hash:      2c1d3770ab5559ba1cc34358dd5f4d44d41c41071511553b5bba4b3086c4ff9c
Source Hash:      138c507f5e86a1edd244042e70ff43b253a09fa58bfc6cbec39d56ef26c7950a
Params Hash:      738a85941dcac1a6ebbc8aa27482e6b921054b449ae904108f8fdbf92dd5cb65
Preflight tier:   tier_1
Fill Timing:      dense_bar_timestamp
Timing Version:   N/A
Elapsed Sec:      0.370
```

</details>

<a id="strategy"></a>

<details>
<summary><strong>strategy</strong> · ledgr extracted strategy · 22 / 22 lines</summary>

```r
ledgr_run_strategy(s, "one")
```

Result `ledgr_extracted_strategy/list` (visible) · Print return `ledgr_extracted_strategy invisible`

**80 and 120 columns**

```text
ledgr Extracted Strategy
========================

Run ID:              one
Kind:                function
Preflight tier:      tier_1
Source Hash:         138c507f5e86a1edd244042e70ff43b253a09fa58bfc6cbec39d56ef26c7950a
Strategy identity:   5ce068111dc1529053fd850155f6bf9cb5d761c1d9125629ae7167973ef6c3b3
Providers:           no additional bindings
Direct packages:     none
Params Hash:         738a85941dcac1a6ebbc8aa27482e6b921054b449ae904108f8fdbf92dd5cb65
Hash Verified:       TRUE
Trust:               FALSE
Source Available:    TRUE

Stored source:
function (ctx, params)
{
    target <- ctx$flat()
    target[] <- params$qty
    target
}
```

</details>

<a id="name-conflict"></a>

<details>
<summary><strong>name-conflict</strong> · ledgr strategy preflight · 8 / 8 lines</summary>

```r
ledgr_strategy_preflight(helper_strategy, helpers = rules)
```

Result `ledgr_strategy_preflight` (visible) · Print return `ledgr_strategy_preflight invisible`

**80 and 120 columns**

```text
ledgr Strategy Preflight
=========================

Tier:    tier_3
Allowed: FALSE
Reason:  strategy -> units: different visible definition. Rebuild the list or rename the helper. units -> units: different visible definition. Rebuild the list or rename the helper. helpers = list(units = units)
Included helpers: units
Unused helpers: none
```

</details>

<a id="original"></a>

<details>
<summary><strong>original</strong> · ledgr backtest · 21 / 21 lines</summary>

```r
bt
```

Result `ledgr_backtest/ledgr_run` (visible) · Print return `ledgr_backtest invisible`

**80 and 120 columns**

```text
ledgr Backtest Results
======================

Run ID:                            ttr-sma
Period:                            2025-01-06 to 2025-01-17
Execution Clock:                   bar_native
Opening Cash:                      $1000.00
Final Equity:                      $1000.00
Total Return:                      0.00%
Max Drawdown:                      -0.60%
Closed Trades:                     0
  Cash refusals (insufficient_cash): 0
Sizing coverage (pooled):          N/A
Final actual invested exposure:    10.00%
Sizing intent coverage:            unavailable (raw quantity targets)
Metric Calendar:                   US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)

Economic events: NOT SUPPLIED - returns may omit distributions
Price basis: split_adjusted (declared)

Use summary(bt) for metrics and evidence
```

</details>

<a id="original-equity"></a>

<details>
<summary><strong>original-equity</strong> · ledgr result equity · 13 / 13 lines</summary>

```r
ledgr_results(bt, "equity")
```

Result `ledgr_result_equity/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_equity invisible`

**80 and 120 columns**

```text
# A tibble: 10 × 6
   ts_utc     equity  cash positions_value running_max drawdown
   <date>      <dbl> <dbl>           <dbl>       <dbl>    <dbl>
 1 2025-01-06   1000  1000               0        1000  0
 2 2025-01-07   1000   900             100        1000  0
 3 2025-01-08   1002   900             102        1002  0
 4 2025-01-09   1004   900             104        1004  0
 5 2025-01-10   1006   900             106        1006  0
 6 2025-01-13   1006   900             106        1006  0
 7 2025-01-14   1006   900             106        1006  0
 8 2025-01-15   1004   900             104        1006 -0.00199
 9 2025-01-16   1002   900             102        1006 -0.00398
10 2025-01-17   1000   900             100        1006 -0.00596
```

</details>

## Sweep and selection

<a id="grid"></a>

<details>
<summary><strong>grid</strong> · ledgr executable grid · 4 / 4 lines</summary>

```r
grid
```

Result `ledgr_executable_grid/list` (visible) · Print return `ledgr_executable_grid invisible`

**80 and 120 columns**

```text
ledgr_executable_grid
=====================
Candidates: 2
Labels:     one, two
```

</details>

<a id="strategy-grid"></a>

<details>
<summary><strong>strategy-grid</strong> · ledgr strategy grid · 4 / 4 lines</summary>

```r
ledgr_strategy_grid(qty = 1:4)
```

Result `ledgr_strategy_grid/list` (visible) · Print return `ledgr_strategy_grid invisible`

**80 and 120 columns**

```text
ledgr_strategy_grid
===================
Candidates: 4
Labels:     strategy_7af3cc2fd2e9, strategy_67f608b7ccda, strategy_c14deec279f9, strategy_52926b6a6bf3
```

</details>

<a id="precomputed"></a>

<details>
<summary><strong>precomputed</strong> · ledgr precomputed features · 7 / 7 lines</summary>

```r
ledgr_precompute_features(featured, grid)
```

Result `ledgr_precomputed_features/list` (visible) · Print return `ledgr_precomputed_features invisible`

**80 and 120 columns**

```text
ledgr_precomputed_features
===========================
Snapshot:   weeks
Candidates: 2
Features:   1
Universe:   AAA
Scoring:    2025-01-06T00:00:00Z to 2025-01-17T00:00:00Z
```

</details>

<a id="sweep"></a>

<details>
<summary><strong>sweep</strong> · ledgr sweep results · 20 / 19 lines</summary>

```r
sweep
```

Result `ledgr_sweep_results/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_sweep_results invisible`

**80 columns**

```text
# ledgr sweep -- sweep_f9b73fe73ae81f9d
# A tibble: 2 × 10
  strategy_params feature_params candidate_id candidate_row status sharpe_ratio
  <chr>           <chr>          <chr>                <int> <chr>         <dbl>
1 qty=1           {}             one                      1 DONE         0.0122
2 qty=2           {}             two                      2 DONE         0.0243
# ℹ 4 more variables: total_return <chr>, max_drawdown <chr>, n_trades <int>,
#   execution_seed <int>

# i 2 candidates attempted: 2 done, 0 incomplete, 0 failed.
# i Retention returns: completed.
# i Retention trades: none.
# i Snapshot hash: 31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea.
# i Cost model hash: 682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681.
# i Metric context hash: 1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40.
# i Quantity steps: whole units (default).
# i Saved artifact: not saved.
# i Review before saving or sharing. Private strategy source, signals, reachable helpers, settings and literals travel with the file.
# i Rows are printed in their current table order; rank or arrange explicitly before selecting candidates.
# i Hidden columns (37): completion_evidence_available, completion_status, requested_start_utc, requested_end_utc, achieved_start_utc, achieved_end_utc, stop_reason, last_fully_valued_ts_utc, last_executed_ts_utc, complete_performance, affected_instrument_ids, affected_exposure, affected_exposure_ts_utc, affected_exposure_basis, assumptions_available, valuation_state, frozen_instrument_sessions, max_frozen_equity_weight, frozen_at_end_value, assumed_terminal_outcomes, final_equity, annualized_return, volatility, win_rate, avg_trade, time_in_market, error_class, error_msg, params, warnings, diagnostics, feature_fingerprints, risk_chain_hash, provenance, t_engine, t_results, t_fills_extract
```

**120 columns**

```text
# ledgr sweep -- sweep_f9b73fe73ae81f9d
# A tibble: 2 × 10
  strategy_params feature_params candidate_id candidate_row status sharpe_ratio total_return max_drawdown n_trades
  <chr>           <chr>          <chr>                <int> <chr>         <dbl> <chr>        <chr>           <int>
1 qty=1           {}             one                      1 DONE         0.0122 +0.0%        -0.6%               0
2 qty=2           {}             two                      2 DONE         0.0243 +0.0%        -1.2%               0
# ℹ 1 more variable: execution_seed <int>

# i 2 candidates attempted: 2 done, 0 incomplete, 0 failed.
# i Retention returns: completed.
# i Retention trades: none.
# i Snapshot hash: 31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea.
# i Cost model hash: 682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681.
# i Metric context hash: 1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40.
# i Quantity steps: whole units (default).
# i Saved artifact: not saved.
# i Review before saving or sharing. Private strategy source, signals, reachable helpers, settings and literals travel with the file.
# i Rows are printed in their current table order; rank or arrange explicitly before selecting candidates.
# i Hidden columns (37): completion_evidence_available, completion_status, requested_start_utc, requested_end_utc, achieved_start_utc, achieved_end_utc, stop_reason, last_fully_valued_ts_utc, last_executed_ts_utc, complete_performance, affected_instrument_ids, affected_exposure, affected_exposure_ts_utc, affected_exposure_basis, assumptions_available, valuation_state, frozen_instrument_sessions, max_frozen_equity_weight, frozen_at_end_value, assumed_terminal_outcomes, final_equity, annualized_return, volatility, win_rate, avg_trade, time_in_market, error_class, error_msg, params, warnings, diagnostics, feature_fingerprints, risk_chain_hash, provenance, t_engine, t_results, t_fills_extract
```

</details>

<a id="review"></a>

<details>
<summary><strong>review</strong> · ledgr sweep review · 27 / 27 lines</summary>

```r
ledgr_sweep_review(sweep, rank_by = desc(annualized_return), n = 1)
```

Result `ledgr_sweep_review/list` (visible) · Print return `ledgr_sweep_review invisible`

**80 columns**

```text
# ledgr sweep review
# i rank_by: desc(annualized_return)
# i top rows: 1
# i 2 candidates attempted: 2 done, 0 incomplete, 0 failed.

Top candidates:
# A tibble: 1 × 33
   rank strategy_params feature_params candidate_id candidate_row status
  <int> <chr>           <chr>          <chr>                <int> <chr>
1     1 qty=1           {}             one                      1 DONE
# ℹ 27 more variables: final_equity <dbl>, total_return <dbl>,
#   sharpe_ratio <dbl>, max_drawdown <dbl>, n_trades <int>,
#   completion_evidence_available <lgl>, completion_status <chr>,
#   requested_start_utc <dttm>, requested_end_utc <dttm>,
#   achieved_start_utc <dttm>, achieved_end_utc <dttm>, stop_reason <chr>,
#   last_fully_valued_ts_utc <dttm>, last_executed_ts_utc <dttm>,
#   complete_performance <lgl>, affected_instrument_ids <list>, …

Issue rows:
# A tibble: 0 × 28
# ℹ 28 variables: strategy_params <chr>, feature_params <chr>,
#   candidate_id <chr>, candidate_row <int>, status <chr>,
#   completion_evidence_available <lgl>, completion_status <chr>,
#   requested_start_utc <dttm>, requested_end_utc <dttm>,
#   achieved_start_utc <dttm>, achieved_end_utc <dttm>, stop_reason <chr>,
#   last_fully_valued_ts_utc <dttm>, last_executed_ts_utc <dttm>,
#   complete_performance <lgl>, affected_instrument_ids <list>, …
```

**120 columns**

```text
# ledgr sweep review
# i rank_by: desc(annualized_return)
# i top rows: 1
# i 2 candidates attempted: 2 done, 0 incomplete, 0 failed.

Top candidates:
# A tibble: 1 × 33
   rank strategy_params feature_params candidate_id candidate_row status final_equity total_return sharpe_ratio
  <int> <chr>           <chr>          <chr>                <int> <chr>         <dbl>        <dbl>        <dbl>
1     1 qty=1           {}             one                      1 DONE           1000            0       0.0122
# ℹ 24 more variables: max_drawdown <dbl>, n_trades <int>, completion_evidence_available <lgl>,
#   completion_status <chr>, requested_start_utc <dttm>, requested_end_utc <dttm>, achieved_start_utc <dttm>,
#   achieved_end_utc <dttm>, stop_reason <chr>, last_fully_valued_ts_utc <dttm>, last_executed_ts_utc <dttm>,
#   complete_performance <lgl>, affected_instrument_ids <list>, affected_exposure <dbl>,
#   affected_exposure_ts_utc <dttm>, affected_exposure_basis <chr>, assumptions_available <lgl>, valuation_state <chr>,
#   frozen_instrument_sessions <int>, max_frozen_equity_weight <dbl>, frozen_at_end_value <dbl>,
#   assumed_terminal_outcomes <int>, execution_seed <int>, annualized_return <dbl>

Issue rows:
# A tibble: 0 × 28
# ℹ 28 variables: strategy_params <chr>, feature_params <chr>, candidate_id <chr>, candidate_row <int>, status <chr>,
#   completion_evidence_available <lgl>, completion_status <chr>, requested_start_utc <dttm>, requested_end_utc <dttm>,
#   achieved_start_utc <dttm>, achieved_end_utc <dttm>, stop_reason <chr>, last_fully_valued_ts_utc <dttm>,
#   last_executed_ts_utc <dttm>, complete_performance <lgl>, affected_instrument_ids <list>, affected_exposure <dbl>,
#   affected_exposure_ts_utc <dttm>, affected_exposure_basis <chr>, assumptions_available <lgl>, valuation_state <chr>,
#   frozen_instrument_sessions <int>, max_frozen_equity_weight <dbl>, frozen_at_end_value <dbl>,
#   assumed_terminal_outcomes <int>, error_class <chr>, error_msg <chr>, warnings <list>
```

</details>

<a id="criterion"></a>

<details>
<summary><strong>criterion</strong> · ledgr objective min trades · 4 / 4 lines</summary>

```r
ledgr_objective_min_trades(1)
```

Result `ledgr_objective_min_trades/ledgr_objective_criterion/list` (visible) · Print return `ledgr_objective_min_trades invisible`

**80 and 120 columns**

```text
ledgr objective criterion
Criterion: min_trades
Evidence:  summary.n_trades
Hash:      66f3ab412758
```

</details>

<a id="objective"></a>

<details>
<summary><strong>objective</strong> · ledgr business objective · 6 / 6 lines</summary>

```r
obj
```

Result `ledgr_business_objective/list` (visible) · Print return `ledgr_business_objective invisible`

**80 and 120 columns**

```text
ledgr business objective
========================
Composition: all criteria must pass
Criteria:    1
1. min_trades [summary.n_trades]
Hash:        e55647aee7e1
```

</details>

<a id="filtered"></a>

<details>
<summary><strong>filtered</strong> · ledgr sweep filter result · 15 / 12 lines</summary>

```r
ledgr_sweep_filter(sweep, obj)
```

Result `ledgr_sweep_filter_result/list` (visible) · Print return `ledgr_sweep_filter_result invisible`

**80 columns**

```text
# ledgr sweep eligibility evidence
# i candidates: 2
# i criteria: 1
# i composition: all criteria must pass

# A tibble: 2 × 19
  candidate_id candidate_row criterion_id observed_value threshold passed reason
  <chr>                <int> <chr>                 <dbl> <chr>     <lgl>  <chr>
1 one                      1 min_trades                0 1         FALSE  minim…
2 two                      2 min_trades                0 1         FALSE  minim…
# ℹ 12 more variables: evidence_source <chr>, eligible <lgl>,
#   criterion_hash <chr>, evidence_key <chr>, business_objective_hash <chr>,
#   sweep_id <chr>, snapshot_hash <chr>, metric_context_hash <chr>,
#   cost_model_hash <chr>, risk_chain_hash <chr>, criterion_params <list>,
#   details <list>
```

**120 columns**

```text
# ledgr sweep eligibility evidence
# i candidates: 2
# i criteria: 1
# i composition: all criteria must pass

# A tibble: 2 × 19
  candidate_id candidate_row criterion_id observed_value threshold passed reason evidence_source eligible criterion_hash
  <chr>                <int> <chr>                 <dbl> <chr>     <lgl>  <chr>  <chr>           <lgl>    <chr>
1 one                      1 min_trades                0 1         FALSE  minim… summary.n_trad… FALSE    66f3ab4127584…
2 two                      2 min_trades                0 1         FALSE  minim… summary.n_trad… FALSE    66f3ab4127584…
# ℹ 9 more variables: evidence_key <chr>, business_objective_hash <chr>, sweep_id <chr>, snapshot_hash <chr>,
#   metric_context_hash <chr>, cost_model_hash <chr>, risk_chain_hash <chr>, criterion_params <list>, details <list>
```

</details>

<a id="candidate"></a>

<details>
<summary><strong>candidate</strong> · ledgr sweep candidate · 12 / 12 lines</summary>

```r
ledgr_candidate(sweep, which = 1)
```

Result `ledgr_sweep_candidate/list` (visible) · Print return `ledgr_sweep_candidate invisible`

**80 and 120 columns**

```text
ledgr_sweep_candidate
=====================
Strategy params:  qty=1
Feature params:   {}
Candidate ID:     one
Status:           DONE
Execution seed:   537753169
Strategy:         5ce068111dc1
Snapshot hash:    31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea
Feature-set hash: ce8aa03ebd263289b1a701a00711bbea4f00b27a1ba393e8f0878b83828e3745
Evaluation scope: exploratory
Quantity steps: whole units (default).
```

</details>

<a id="subset"></a>

<details>
<summary><strong>subset</strong> · ledgr sweep results · 19 / 18 lines</summary>

```r
sweep[sweep$candidate_id == "two", ]
```

Result `ledgr_sweep_results/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_sweep_results invisible`

**80 columns**

```text
# ledgr sweep -- sweep_f9b73fe73ae81f9d
# A tibble: 1 × 10
  strategy_params feature_params candidate_id candidate_row status sharpe_ratio
  <chr>           <chr>          <chr>                <int> <chr>         <dbl>
1 qty=2           {}             two                      2 DONE         0.0243
# ℹ 4 more variables: total_return <chr>, max_drawdown <chr>, n_trades <int>,
#   execution_seed <int>

# i 1 candidates attempted: 1 done, 0 incomplete, 0 failed.
# i Retention returns: completed.
# i Retention trades: none.
# i Snapshot hash: 31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea.
# i Cost model hash: 682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681.
# i Metric context hash: 1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40.
# i Quantity steps: whole units (default).
# i Saved artifact: not saved.
# i Review before saving or sharing. Private strategy source, signals, reachable helpers, settings and literals travel with the file.
# i Rows are printed in their current table order; rank or arrange explicitly before selecting candidates.
# i Hidden columns (37): completion_evidence_available, completion_status, requested_start_utc, requested_end_utc, achieved_start_utc, achieved_end_utc, stop_reason, last_fully_valued_ts_utc, last_executed_ts_utc, complete_performance, affected_instrument_ids, affected_exposure, affected_exposure_ts_utc, affected_exposure_basis, assumptions_available, valuation_state, frozen_instrument_sessions, max_frozen_equity_weight, frozen_at_end_value, assumed_terminal_outcomes, final_equity, annualized_return, volatility, win_rate, avg_trade, time_in_market, error_class, error_msg, params, warnings, diagnostics, feature_fingerprints, risk_chain_hash, provenance, t_engine, t_results, t_fills_extract
```

**120 columns**

```text
# ledgr sweep -- sweep_f9b73fe73ae81f9d
# A tibble: 1 × 10
  strategy_params feature_params candidate_id candidate_row status sharpe_ratio total_return max_drawdown n_trades
  <chr>           <chr>          <chr>                <int> <chr>         <dbl> <chr>        <chr>           <int>
1 qty=2           {}             two                      2 DONE         0.0243 +0.0%        -1.2%               0
# ℹ 1 more variable: execution_seed <int>

# i 1 candidates attempted: 1 done, 0 incomplete, 0 failed.
# i Retention returns: completed.
# i Retention trades: none.
# i Snapshot hash: 31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea.
# i Cost model hash: 682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681.
# i Metric context hash: 1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40.
# i Quantity steps: whole units (default).
# i Saved artifact: not saved.
# i Review before saving or sharing. Private strategy source, signals, reachable helpers, settings and literals travel with the file.
# i Rows are printed in their current table order; rank or arrange explicitly before selecting candidates.
# i Hidden columns (37): completion_evidence_available, completion_status, requested_start_utc, requested_end_utc, achieved_start_utc, achieved_end_utc, stop_reason, last_fully_valued_ts_utc, last_executed_ts_utc, complete_performance, affected_instrument_ids, affected_exposure, affected_exposure_ts_utc, affected_exposure_basis, assumptions_available, valuation_state, frozen_instrument_sessions, max_frozen_equity_weight, frozen_at_end_value, assumed_terminal_outcomes, final_equity, annualized_return, volatility, win_rate, avg_trade, time_in_market, error_class, error_msg, params, warnings, diagnostics, feature_fingerprints, risk_chain_hash, provenance, t_engine, t_results, t_fills_extract
```

</details>

<a id="returns"></a>

<details>
<summary><strong>returns</strong> · tbl df · 23 / 23 lines</summary>

```r
ledgr_sweep_returns(sweep)
```

Result `tbl_df/tbl/data.frame` (visible) · Print return `tbl_df invisible`

**80 columns**

```text
# A tibble: 20 × 6
   sweep_id         candidate_id status ts_utc              equity period_return
   <chr>            <chr>        <chr>  <dttm>               <dbl>         <dbl>
 1 sweep_f9b73fe73… one          DONE   2025-01-06 00:00:00   1000      NA
 2 sweep_f9b73fe73… one          DONE   2025-01-07 00:00:00   1000       0
 3 sweep_f9b73fe73… one          DONE   2025-01-08 00:00:00   1002       0.00200
 4 sweep_f9b73fe73… one          DONE   2025-01-09 00:00:00   1004       0.00200
 5 sweep_f9b73fe73… one          DONE   2025-01-10 00:00:00   1006       0.00199
 6 sweep_f9b73fe73… one          DONE   2025-01-13 00:00:00   1006       0
 7 sweep_f9b73fe73… one          DONE   2025-01-14 00:00:00   1006       0
 8 sweep_f9b73fe73… one          DONE   2025-01-15 00:00:00   1004      -0.00199
 9 sweep_f9b73fe73… one          DONE   2025-01-16 00:00:00   1002      -0.00199
10 sweep_f9b73fe73… one          DONE   2025-01-17 00:00:00   1000      -0.00200
11 sweep_f9b73fe73… two          DONE   2025-01-06 00:00:00   1000      NA
12 sweep_f9b73fe73… two          DONE   2025-01-07 00:00:00   1000       0
13 sweep_f9b73fe73… two          DONE   2025-01-08 00:00:00   1004       0.00400
14 sweep_f9b73fe73… two          DONE   2025-01-09 00:00:00   1008       0.00398
15 sweep_f9b73fe73… two          DONE   2025-01-10 00:00:00   1012       0.00397
16 sweep_f9b73fe73… two          DONE   2025-01-13 00:00:00   1012       0
17 sweep_f9b73fe73… two          DONE   2025-01-14 00:00:00   1012       0
18 sweep_f9b73fe73… two          DONE   2025-01-15 00:00:00   1008      -0.00395
19 sweep_f9b73fe73… two          DONE   2025-01-16 00:00:00   1004      -0.00397
20 sweep_f9b73fe73… two          DONE   2025-01-17 00:00:00   1000      -0.00398
```

**120 columns**

```text
# A tibble: 20 × 6
   sweep_id               candidate_id status ts_utc              equity period_return
   <chr>                  <chr>        <chr>  <dttm>               <dbl>         <dbl>
 1 sweep_f9b73fe73ae81f9d one          DONE   2025-01-06 00:00:00   1000      NA
 2 sweep_f9b73fe73ae81f9d one          DONE   2025-01-07 00:00:00   1000       0
 3 sweep_f9b73fe73ae81f9d one          DONE   2025-01-08 00:00:00   1002       0.00200
 4 sweep_f9b73fe73ae81f9d one          DONE   2025-01-09 00:00:00   1004       0.00200
 5 sweep_f9b73fe73ae81f9d one          DONE   2025-01-10 00:00:00   1006       0.00199
 6 sweep_f9b73fe73ae81f9d one          DONE   2025-01-13 00:00:00   1006       0
 7 sweep_f9b73fe73ae81f9d one          DONE   2025-01-14 00:00:00   1006       0
 8 sweep_f9b73fe73ae81f9d one          DONE   2025-01-15 00:00:00   1004      -0.00199
 9 sweep_f9b73fe73ae81f9d one          DONE   2025-01-16 00:00:00   1002      -0.00199
10 sweep_f9b73fe73ae81f9d one          DONE   2025-01-17 00:00:00   1000      -0.00200
11 sweep_f9b73fe73ae81f9d two          DONE   2025-01-06 00:00:00   1000      NA
12 sweep_f9b73fe73ae81f9d two          DONE   2025-01-07 00:00:00   1000       0
13 sweep_f9b73fe73ae81f9d two          DONE   2025-01-08 00:00:00   1004       0.00400
14 sweep_f9b73fe73ae81f9d two          DONE   2025-01-09 00:00:00   1008       0.00398
15 sweep_f9b73fe73ae81f9d two          DONE   2025-01-10 00:00:00   1012       0.00397
16 sweep_f9b73fe73ae81f9d two          DONE   2025-01-13 00:00:00   1012       0
17 sweep_f9b73fe73ae81f9d two          DONE   2025-01-14 00:00:00   1012       0
18 sweep_f9b73fe73ae81f9d two          DONE   2025-01-15 00:00:00   1008      -0.00395
19 sweep_f9b73fe73ae81f9d two          DONE   2025-01-16 00:00:00   1004      -0.00397
20 sweep_f9b73fe73ae81f9d two          DONE   2025-01-17 00:00:00   1000      -0.00398
```

</details>

<a id="wide"></a>

<details>
<summary><strong>wide</strong> · tbl df · 13 / 13 lines</summary>

```r
ledgr_sweep_returns_wide(sweep)
```

Result `tbl_df/tbl/data.frame` (visible) · Print return `tbl_df invisible`

**80 and 120 columns**

```text
# A tibble: 10 × 3
   ts_utc                   one      two
   <dttm>                 <dbl>    <dbl>
 1 2025-01-06 00:00:00 NA       NA
 2 2025-01-07 00:00:00  0        0
 3 2025-01-08 00:00:00  0.00200  0.00400
 4 2025-01-09 00:00:00  0.00200  0.00398
 5 2025-01-10 00:00:00  0.00199  0.00397
 6 2025-01-13 00:00:00  0        0
 7 2025-01-14 00:00:00  0        0
 8 2025-01-15 00:00:00 -0.00199 -0.00395
 9 2025-01-16 00:00:00 -0.00199 -0.00397
10 2025-01-17 00:00:00 -0.00200 -0.00398
```

</details>

<a id="panel"></a>

<details>
<summary><strong>panel</strong> · ledgr return panel · 104 / 101 lines</summary>

```r
ledgr_sweep_returns_panel(sweep)
```

Result `ledgr_return_panel/ledgr_sweep_returns_panel/list` (visible) · Print return `ledgr_return_panel invisible`

**80 columns**

```text
$long
# A tibble: 18 × 6
   sweep_id         candidate_id status ts_utc              equity period_return
   <chr>            <chr>        <chr>  <dttm>               <dbl>         <dbl>
 1 sweep_f9b73fe73… one          DONE   2025-01-07 00:00:00   1000       0
 2 sweep_f9b73fe73… one          DONE   2025-01-08 00:00:00   1002       0.00200
 3 sweep_f9b73fe73… one          DONE   2025-01-09 00:00:00   1004       0.00200
 4 sweep_f9b73fe73… one          DONE   2025-01-10 00:00:00   1006       0.00199
 5 sweep_f9b73fe73… one          DONE   2025-01-13 00:00:00   1006       0
 6 sweep_f9b73fe73… one          DONE   2025-01-14 00:00:00   1006       0
 7 sweep_f9b73fe73… one          DONE   2025-01-15 00:00:00   1004      -0.00199
 8 sweep_f9b73fe73… one          DONE   2025-01-16 00:00:00   1002      -0.00199
 9 sweep_f9b73fe73… one          DONE   2025-01-17 00:00:00   1000      -0.00200
10 sweep_f9b73fe73… two          DONE   2025-01-07 00:00:00   1000       0
11 sweep_f9b73fe73… two          DONE   2025-01-08 00:00:00   1004       0.00400
12 sweep_f9b73fe73… two          DONE   2025-01-09 00:00:00   1008       0.00398
13 sweep_f9b73fe73… two          DONE   2025-01-10 00:00:00   1012       0.00397
14 sweep_f9b73fe73… two          DONE   2025-01-13 00:00:00   1012       0
15 sweep_f9b73fe73… two          DONE   2025-01-14 00:00:00   1012       0
16 sweep_f9b73fe73… two          DONE   2025-01-15 00:00:00   1008      -0.00395
17 sweep_f9b73fe73… two          DONE   2025-01-16 00:00:00   1004      -0.00397
18 sweep_f9b73fe73… two          DONE   2025-01-17 00:00:00   1000      -0.00398

$matrix
                              one          two
2025-01-07T00:00:00Z  0.000000000  0.000000000
2025-01-08T00:00:00Z  0.002000000  0.004000000
2025-01-09T00:00:00Z  0.001996008  0.003984064
2025-01-10T00:00:00Z  0.001992032  0.003968254
2025-01-13T00:00:00Z  0.000000000  0.000000000
2025-01-14T00:00:00Z  0.000000000  0.000000000
2025-01-15T00:00:00Z -0.001988072 -0.003952569
2025-01-16T00:00:00Z -0.001992032 -0.003968254
2025-01-17T00:00:00Z -0.001996008 -0.003984064

$ts_utc
[1] "2025-01-07 UTC" "2025-01-08 UTC" "2025-01-09 UTC" "2025-01-10 UTC"
[5] "2025-01-13 UTC" "2025-01-14 UTC" "2025-01-15 UTC" "2025-01-16 UTC"
[9] "2025-01-17 UTC"

$labels
[1] "2025-01-07T00:00:00Z" "2025-01-08T00:00:00Z" "2025-01-09T00:00:00Z"
[4] "2025-01-10T00:00:00Z" "2025-01-13T00:00:00Z" "2025-01-14T00:00:00Z"
[7] "2025-01-15T00:00:00Z" "2025-01-16T00:00:00Z" "2025-01-17T00:00:00Z"

$candidate_ids
[1] "one" "two"

$completed_candidate_ids
[1] "one" "two"

$excluded_candidate_ids
character(0)

$value
[1] "returns"

$source
[1] "retained_sweep_returns"

$panel_hash
[1] "0cb14d9823ff4075d289848b9e95d6140a6997e8b8218be24948f1f7575f100c"

$first_row_dropped
[1] TRUE

$complete
[1] TRUE

$sweep_id
[1] "sweep_f9b73fe73ae81f9d"

$snapshot_hash
[1] "31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea"

$metric_context_hash
[1] "1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40"

$cost_model_hash
[1] "682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681"

$risk_chain_hash
[1] "ce0aa2d6f312a942e4a35c4c5f3244333b5ea9a0723893acaf444cc005cd4675"

$input_identity
$input_identity$sweep_id
[1] "sweep_f9b73fe73ae81f9d"

$input_identity$snapshot_hash
[1] "31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea"

$input_identity$metric_context_hash
[1] "1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40"

$input_identity$cost_model_hash
[1] "682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681"

$input_identity$risk_chain_hash
[1] "ce0aa2d6f312a942e4a35c4c5f3244333b5ea9a0723893acaf444cc005cd4675"


attr(,"class")
[1] "ledgr_return_panel"        "ledgr_sweep_returns_panel"
[3] "list"
```

**120 columns**

```text
$long
# A tibble: 18 × 6
   sweep_id               candidate_id status ts_utc              equity period_return
   <chr>                  <chr>        <chr>  <dttm>               <dbl>         <dbl>
 1 sweep_f9b73fe73ae81f9d one          DONE   2025-01-07 00:00:00   1000       0
 2 sweep_f9b73fe73ae81f9d one          DONE   2025-01-08 00:00:00   1002       0.00200
 3 sweep_f9b73fe73ae81f9d one          DONE   2025-01-09 00:00:00   1004       0.00200
 4 sweep_f9b73fe73ae81f9d one          DONE   2025-01-10 00:00:00   1006       0.00199
 5 sweep_f9b73fe73ae81f9d one          DONE   2025-01-13 00:00:00   1006       0
 6 sweep_f9b73fe73ae81f9d one          DONE   2025-01-14 00:00:00   1006       0
 7 sweep_f9b73fe73ae81f9d one          DONE   2025-01-15 00:00:00   1004      -0.00199
 8 sweep_f9b73fe73ae81f9d one          DONE   2025-01-16 00:00:00   1002      -0.00199
 9 sweep_f9b73fe73ae81f9d one          DONE   2025-01-17 00:00:00   1000      -0.00200
10 sweep_f9b73fe73ae81f9d two          DONE   2025-01-07 00:00:00   1000       0
11 sweep_f9b73fe73ae81f9d two          DONE   2025-01-08 00:00:00   1004       0.00400
12 sweep_f9b73fe73ae81f9d two          DONE   2025-01-09 00:00:00   1008       0.00398
13 sweep_f9b73fe73ae81f9d two          DONE   2025-01-10 00:00:00   1012       0.00397
14 sweep_f9b73fe73ae81f9d two          DONE   2025-01-13 00:00:00   1012       0
15 sweep_f9b73fe73ae81f9d two          DONE   2025-01-14 00:00:00   1012       0
16 sweep_f9b73fe73ae81f9d two          DONE   2025-01-15 00:00:00   1008      -0.00395
17 sweep_f9b73fe73ae81f9d two          DONE   2025-01-16 00:00:00   1004      -0.00397
18 sweep_f9b73fe73ae81f9d two          DONE   2025-01-17 00:00:00   1000      -0.00398

$matrix
                              one          two
2025-01-07T00:00:00Z  0.000000000  0.000000000
2025-01-08T00:00:00Z  0.002000000  0.004000000
2025-01-09T00:00:00Z  0.001996008  0.003984064
2025-01-10T00:00:00Z  0.001992032  0.003968254
2025-01-13T00:00:00Z  0.000000000  0.000000000
2025-01-14T00:00:00Z  0.000000000  0.000000000
2025-01-15T00:00:00Z -0.001988072 -0.003952569
2025-01-16T00:00:00Z -0.001992032 -0.003968254
2025-01-17T00:00:00Z -0.001996008 -0.003984064

$ts_utc
[1] "2025-01-07 UTC" "2025-01-08 UTC" "2025-01-09 UTC" "2025-01-10 UTC" "2025-01-13 UTC" "2025-01-14 UTC"
[7] "2025-01-15 UTC" "2025-01-16 UTC" "2025-01-17 UTC"

$labels
[1] "2025-01-07T00:00:00Z" "2025-01-08T00:00:00Z" "2025-01-09T00:00:00Z" "2025-01-10T00:00:00Z" "2025-01-13T00:00:00Z"
[6] "2025-01-14T00:00:00Z" "2025-01-15T00:00:00Z" "2025-01-16T00:00:00Z" "2025-01-17T00:00:00Z"

$candidate_ids
[1] "one" "two"

$completed_candidate_ids
[1] "one" "two"

$excluded_candidate_ids
character(0)

$value
[1] "returns"

$source
[1] "retained_sweep_returns"

$panel_hash
[1] "0cb14d9823ff4075d289848b9e95d6140a6997e8b8218be24948f1f7575f100c"

$first_row_dropped
[1] TRUE

$complete
[1] TRUE

$sweep_id
[1] "sweep_f9b73fe73ae81f9d"

$snapshot_hash
[1] "31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea"

$metric_context_hash
[1] "1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40"

$cost_model_hash
[1] "682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681"

$risk_chain_hash
[1] "ce0aa2d6f312a942e4a35c4c5f3244333b5ea9a0723893acaf444cc005cd4675"

$input_identity
$input_identity$sweep_id
[1] "sweep_f9b73fe73ae81f9d"

$input_identity$snapshot_hash
[1] "31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea"

$input_identity$metric_context_hash
[1] "1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40"

$input_identity$cost_model_hash
[1] "682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681"

$input_identity$risk_chain_hash
[1] "ce0aa2d6f312a942e4a35c4c5f3244333b5ea9a0723893acaf444cc005cd4675"


attr(,"class")
[1] "ledgr_return_panel"        "ledgr_sweep_returns_panel" "list"
```

</details>

<a id="returns-matrix"></a>

<details>
<summary><strong>returns-matrix</strong> · matrix · 32 / 32 lines</summary>

```r
ledgr_sweep_returns_matrix(sweep)
```

Result `matrix/array` (visible) · Print return `matrix invisible`

**80 and 120 columns**

```text
                              one          two
2025-01-07T00:00:00Z  0.000000000  0.000000000
2025-01-08T00:00:00Z  0.002000000  0.004000000
2025-01-09T00:00:00Z  0.001996008  0.003984064
2025-01-10T00:00:00Z  0.001992032  0.003968254
2025-01-13T00:00:00Z  0.000000000  0.000000000
2025-01-14T00:00:00Z  0.000000000  0.000000000
2025-01-15T00:00:00Z -0.001988072 -0.003952569
2025-01-16T00:00:00Z -0.001992032 -0.003968254
2025-01-17T00:00:00Z -0.001996008 -0.003984064
attr(,"ledgr_return_panel")
attr(,"ledgr_return_panel")$source
[1] "retained_sweep_returns"

attr(,"ledgr_return_panel")$value
[1] "returns"

attr(,"ledgr_return_panel")$candidate_ids
[1] "one" "two"

attr(,"ledgr_return_panel")$completed_candidate_ids
[1] "one" "two"

attr(,"ledgr_return_panel")$excluded_candidate_ids
character(0)

attr(,"ledgr_return_panel")$first_row_dropped
[1] TRUE

attr(,"ledgr_return_panel")$complete
[1] TRUE

```

</details>

<a id="returns-frame"></a>

<details>
<summary><strong>returns-frame</strong> · data.frame · 10 / 10 lines</summary>

```r
ledgr_sweep_returns_data_frame(sweep)
```

Result `data.frame` (visible) · Print return `data.frame invisible`

**80 and 120 columns**

```text
                              one          two
2025-01-07T00:00:00Z  0.000000000  0.000000000
2025-01-08T00:00:00Z  0.002000000  0.004000000
2025-01-09T00:00:00Z  0.001996008  0.003984064
2025-01-10T00:00:00Z  0.001992032  0.003968254
2025-01-13T00:00:00Z  0.000000000  0.000000000
2025-01-14T00:00:00Z  0.000000000  0.000000000
2025-01-15T00:00:00Z -0.001988072 -0.003952569
2025-01-16T00:00:00Z -0.001992032 -0.003968254
2025-01-17T00:00:00Z -0.001996008 -0.003984064
```

</details>

<a id="returns-xts"></a>

<details>
<summary><strong>returns-xts</strong> · xts · 10 / 10 lines</summary>

```r
ledgr_sweep_returns_xts(sweep)
```

Result `xts/zoo` (visible) · Print return `xts invisible`

**80 and 120 columns**

```text
                    one          two
2025-01-07  0.000000000  0.000000000
2025-01-08  0.002000000  0.004000000
2025-01-09  0.001996008  0.003984064
2025-01-10  0.001992032  0.003968254
2025-01-13  0.000000000  0.000000000
2025-01-14  0.000000000  0.000000000
2025-01-15 -0.001988072 -0.003952569
2025-01-16 -0.001992032 -0.003968254
2025-01-17 -0.001996008 -0.003984064
```

</details>

<a id="note"></a>

<details>
<summary><strong>note</strong> · character · 1 / 1 lines</summary>

```r
context$note
```

Result `character` (visible) · Print return `character invisible`

**80 and 120 columns**

```text
[1] "Smallest position for the demonstration."
```

</details>

<a id="promotion"></a>

<details>
<summary><strong>promotion</strong> · ledgr promotion context · 947 / 947 lines</summary>

```r
ledgr_promotion_context(promoted)
```

Result `ledgr_promotion_context/list` (visible) · Print return `ledgr_promotion_context invisible`

**80 and 120 columns**

```text
$run_id
[1] "chosen"

$promotion_context_version
[1] "ledgr_promotion_v6"

$source
[1] "ledgr_promote"

$promoted_at_utc
[1] "2026-12-26 16:46:43 UTC"

$note
[1] "Smallest position for the demonstration."

$selected_position
[1] 1

$selected_candidate
$selected_candidate$candidate_id
[... 922 lines omitted ...]
character(0)


attr(,"class")
[1] "ledgr_promotion_context" "list"
```

</details>

<a id="by-id"></a>

<details>
<summary><strong>by-id</strong> · ledgr promotion context · 947 / 947 lines</summary>

```r
ledgr_run_promotion_context(ex, "chosen")
```

Result `ledgr_promotion_context/list` (visible) · Print return `ledgr_promotion_context invisible`

**80 and 120 columns**

```text
$run_id
[1] "chosen"

$promotion_context_version
[1] "ledgr_promotion_v6"

$source
[1] "ledgr_promote"

$promoted_at_utc
[1] "2026-12-26 16:46:43 UTC"

$note
[1] "Smallest position for the demonstration."

$selected_position
[1] 1

$selected_candidate
$selected_candidate$candidate_id
[... 922 lines omitted ...]
character(0)


attr(,"class")
[1] "ledgr_promotion_context" "list"
```

</details>

<a id="mixed"></a>

<details>
<summary><strong>mixed</strong> · ledgr sweep results · 35 / 33 lines</summary>

```r
batch
```

Result `ledgr_sweep_results/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_sweep_results invisible`

**80 columns**

```text
# ledgr sweep -- sweep_12dd43156908d355
# A tibble: 16 × 13
   strategy_params feature_params candidate_id candidate_row status sharpe_ratio
   <chr>           <chr>          <chr>                <int> <chr>         <dbl>
 1 qty=1           {}             case01                   1 DONE             NA
 2 qty=2           {}             case02                   2 DONE             NA
 3 qty=3           {}             case03                   3 DONE             NA
 4 qty=4           {}             case04                   4 DONE             NA
 5 qty=5           {}             case05                   5 DONE             NA
 6 qty=6           {}             case06                   6 DONE             NA
 7 qty=7           {}             case07                   7 DONE             NA
 8 qty=8           {}             case08                   8 DONE             NA
 9 qty=9           {}             case09                   9 DONE             NA
10 qty=10          {}             case10                  10 DONE             NA
11 qty=11          {}             case11                  11 DONE             NA
12 qty=12          {}             case12                  12 DONE             NA
13 qty=13          {}             case13                  13 DONE             NA
14 qty=14          {}             case14                  14 DONE             NA
15 qty=15          {}             case15                  15 DONE             NA
16 qty=16          {}             case16                  16 FAILED           NA
# ℹ 7 more variables: total_return <chr>, max_drawdown <chr>, n_trades <int>,
#   execution_seed <int>, stop_reason <chr>, valuation_state <chr>,
#   assumed_terminal_outcomes <int>

# i 16 candidates attempted: 15 done, 0 incomplete, 1 failed.
# i Retention returns: none.
# i Retention trades: none.
# i Snapshot hash: 31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea.
# i Cost model hash: 682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681.
# i Metric context hash: 1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40.
# i Quantity steps: whole units (default).
# i Saved artifact: not saved.
# i Review before saving or sharing. Private strategy source, signals, reachable helpers, settings and literals travel with the file.
# i Rows are printed in their current table order; rank or arrange explicitly before selecting candidates.
# i Hidden columns (34): completion_evidence_available, completion_status, requested_start_utc, requested_end_utc, achieved_start_utc, achieved_end_utc, last_fully_valued_ts_utc, last_executed_ts_utc, complete_performance, affected_instrument_ids, affected_exposure, affected_exposure_ts_utc, affected_exposure_basis, assumptions_available, frozen_instrument_sessions, max_frozen_equity_weight, frozen_at_end_value, final_equity, annualized_return, volatility, win_rate, avg_trade, time_in_market, error_class, error_msg, params, warnings, diagnostics, feature_fingerprints, risk_chain_hash, provenance, t_engine, t_results, t_fills_extract
```

**120 columns**

```text
# ledgr sweep -- sweep_12dd43156908d355
# A tibble: 16 × 13
   strategy_params feature_params candidate_id candidate_row status sharpe_ratio total_return max_drawdown n_trades
   <chr>           <chr>          <chr>                <int> <chr>         <dbl> <chr>        <chr>           <int>
 1 qty=1           {}             case01                   1 DONE             NA +0.0%        0.0%                0
 2 qty=2           {}             case02                   2 DONE             NA +0.0%        0.0%                0
 3 qty=3           {}             case03                   3 DONE             NA +0.0%        0.0%                0
 4 qty=4           {}             case04                   4 DONE             NA +0.0%        0.0%                0
 5 qty=5           {}             case05                   5 DONE             NA +0.0%        0.0%                0
 6 qty=6           {}             case06                   6 DONE             NA +0.0%        0.0%                0
 7 qty=7           {}             case07                   7 DONE             NA +0.0%        0.0%                0
 8 qty=8           {}             case08                   8 DONE             NA +0.0%        0.0%                0
 9 qty=9           {}             case09                   9 DONE             NA +0.0%        0.0%                0
10 qty=10          {}             case10                  10 DONE             NA +0.0%        0.0%                0
11 qty=11          {}             case11                  11 DONE             NA +0.0%        0.0%                0
12 qty=12          {}             case12                  12 DONE             NA +0.0%        0.0%                0
13 qty=13          {}             case13                  13 DONE             NA +0.0%        0.0%                0
14 qty=14          {}             case14                  14 DONE             NA +0.0%        0.0%                0
15 qty=15          {}             case15                  15 DONE             NA +0.0%        0.0%                0
16 qty=16          {}             case16                  16 FAILED           NA <NA>         <NA>               NA
# ℹ 4 more variables: execution_seed <int>, stop_reason <chr>, valuation_state <chr>, assumed_terminal_outcomes <int>

# i 16 candidates attempted: 15 done, 0 incomplete, 1 failed.
# i Retention returns: none.
# i Retention trades: none.
# i Snapshot hash: 31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea.
# i Cost model hash: 682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681.
# i Metric context hash: 1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40.
# i Quantity steps: whole units (default).
# i Saved artifact: not saved.
# i Review before saving or sharing. Private strategy source, signals, reachable helpers, settings and literals travel with the file.
# i Rows are printed in their current table order; rank or arrange explicitly before selecting candidates.
# i Hidden columns (34): completion_evidence_available, completion_status, requested_start_utc, requested_end_utc, achieved_start_utc, achieved_end_utc, last_fully_valued_ts_utc, last_executed_ts_utc, complete_performance, affected_instrument_ids, affected_exposure, affected_exposure_ts_utc, affected_exposure_basis, assumptions_available, frozen_instrument_sessions, max_frozen_equity_weight, frozen_at_end_value, final_equity, annualized_return, volatility, win_rate, avg_trade, time_in_market, error_class, error_msg, params, warnings, diagnostics, feature_fingerprints, risk_chain_hash, provenance, t_engine, t_results, t_fills_extract
```

</details>

<a id="truncated"></a>

<details>
<summary><strong>truncated</strong> · ledgr sweep results · 24 / 22 lines</summary>

```r
print(batch, n = 4)
```

Result `ledgr_sweep_results/tbl_df/tbl/data.frame` (invisible) · Print return `-`

**80 columns**

```text
# ledgr sweep -- sweep_12dd43156908d355
# A tibble: 16 × 13
  strategy_params feature_params candidate_id candidate_row status sharpe_ratio
  <chr>           <chr>          <chr>                <int> <chr>         <dbl>
1 qty=1           {}             case01                   1 DONE             NA
2 qty=2           {}             case02                   2 DONE             NA
3 qty=3           {}             case03                   3 DONE             NA
4 qty=4           {}             case04                   4 DONE             NA
# ℹ 12 more rows
# ℹ 7 more variables: total_return <chr>, max_drawdown <chr>, n_trades <int>,
#   execution_seed <int>, stop_reason <chr>, valuation_state <chr>,
#   assumed_terminal_outcomes <int>

# i 16 candidates attempted: 15 done, 0 incomplete, 1 failed.
# i Retention returns: none.
# i Retention trades: none.
# i Snapshot hash: 31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea.
# i Cost model hash: 682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681.
# i Metric context hash: 1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40.
# i Quantity steps: whole units (default).
# i Saved artifact: not saved.
# i Review before saving or sharing. Private strategy source, signals, reachable helpers, settings and literals travel with the file.
# i Rows are printed in their current table order; rank or arrange explicitly before selecting candidates.
# i Hidden columns (34): completion_evidence_available, completion_status, requested_start_utc, requested_end_utc, achieved_start_utc, achieved_end_utc, last_fully_valued_ts_utc, last_executed_ts_utc, complete_performance, affected_instrument_ids, affected_exposure, affected_exposure_ts_utc, affected_exposure_basis, assumptions_available, frozen_instrument_sessions, max_frozen_equity_weight, frozen_at_end_value, final_equity, annualized_return, volatility, win_rate, avg_trade, time_in_market, error_class, error_msg, params, warnings, diagnostics, feature_fingerprints, risk_chain_hash, provenance, t_engine, t_results, t_fills_extract
```

**120 columns**

```text
# ledgr sweep -- sweep_12dd43156908d355
# A tibble: 16 × 13
  strategy_params feature_params candidate_id candidate_row status sharpe_ratio total_return max_drawdown n_trades
  <chr>           <chr>          <chr>                <int> <chr>         <dbl> <chr>        <chr>           <int>
1 qty=1           {}             case01                   1 DONE             NA +0.0%        0.0%                0
2 qty=2           {}             case02                   2 DONE             NA +0.0%        0.0%                0
3 qty=3           {}             case03                   3 DONE             NA +0.0%        0.0%                0
4 qty=4           {}             case04                   4 DONE             NA +0.0%        0.0%                0
# ℹ 12 more rows
# ℹ 4 more variables: execution_seed <int>, stop_reason <chr>, valuation_state <chr>, assumed_terminal_outcomes <int>

# i 16 candidates attempted: 15 done, 0 incomplete, 1 failed.
# i Retention returns: none.
# i Retention trades: none.
# i Snapshot hash: 31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea.
# i Cost model hash: 682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681.
# i Metric context hash: 1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40.
# i Quantity steps: whole units (default).
# i Saved artifact: not saved.
# i Review before saving or sharing. Private strategy source, signals, reachable helpers, settings and literals travel with the file.
# i Rows are printed in their current table order; rank or arrange explicitly before selecting candidates.
# i Hidden columns (34): completion_evidence_available, completion_status, requested_start_utc, requested_end_utc, achieved_start_utc, achieved_end_utc, last_fully_valued_ts_utc, last_executed_ts_utc, complete_performance, affected_instrument_ids, affected_exposure, affected_exposure_ts_utc, affected_exposure_basis, assumptions_available, frozen_instrument_sessions, max_frozen_equity_weight, frozen_at_end_value, final_equity, annualized_return, volatility, win_rate, avg_trade, time_in_market, error_class, error_msg, params, warnings, diagnostics, feature_fingerprints, risk_chain_hash, provenance, t_engine, t_results, t_fills_extract
```

</details>

<a id="failure-reason"></a>

<details>
<summary><strong>failure-reason</strong> · data.frame · 4 / 4 lines</summary>

```r
as.data.frame(batch)[batch$status == "FAILED", c("candidate_id", "error_class", "error_msg")]
```

Result `data.frame` (visible) · Print return `data.frame invisible`

**80 and 120 columns**

```text
   candidate_id          error_class
16       case16 ledgr_strategy_error
                                                                                                                                                                                                                        error_msg
16 Strategy error at ts_utc=2025-01-06T00:00:00Z for run_id=case16. Instruments: AAA. Available feature IDs: <none>. Original error: Illustrative candidate failure\nCaused by error in `fn()`:\n! Illustrative candidate failure
```

</details>

<a id="failed-only"></a>

<details>
<summary><strong>failed-only</strong> · ledgr sweep results · 20 / 18 lines</summary>

```r
batch[batch$status == "FAILED", ]
```

Result `ledgr_sweep_results/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_sweep_results invisible`

**80 columns**

```text
# ledgr sweep -- sweep_12dd43156908d355
# A tibble: 1 × 13
  strategy_params feature_params candidate_id candidate_row status sharpe_ratio
  <chr>           <chr>          <chr>                <int> <chr>         <dbl>
1 qty=16          {}             case16                  16 FAILED           NA
# ℹ 7 more variables: total_return <chr>, max_drawdown <chr>, n_trades <int>,
#   execution_seed <int>, stop_reason <chr>, valuation_state <chr>,
#   assumed_terminal_outcomes <int>

# i 1 candidates attempted: 0 done, 0 incomplete, 1 failed.
# i Retention returns: none.
# i Retention trades: none.
# i Snapshot hash: 31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea.
# i Cost model hash: 682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681.
# i Metric context hash: 1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40.
# i Quantity steps: whole units (default).
# i Saved artifact: not saved.
# i Review before saving or sharing. Private strategy source, signals, reachable helpers, settings and literals travel with the file.
# i Rows are printed in their current table order; rank or arrange explicitly before selecting candidates.
# i Hidden columns (34): completion_evidence_available, completion_status, requested_start_utc, requested_end_utc, achieved_start_utc, achieved_end_utc, last_fully_valued_ts_utc, last_executed_ts_utc, complete_performance, affected_instrument_ids, affected_exposure, affected_exposure_ts_utc, affected_exposure_basis, assumptions_available, frozen_instrument_sessions, max_frozen_equity_weight, frozen_at_end_value, final_equity, annualized_return, volatility, win_rate, avg_trade, time_in_market, error_class, error_msg, params, warnings, diagnostics, feature_fingerprints, risk_chain_hash, provenance, t_engine, t_results, t_fills_extract
```

**120 columns**

```text
# ledgr sweep -- sweep_12dd43156908d355
# A tibble: 1 × 13
  strategy_params feature_params candidate_id candidate_row status sharpe_ratio total_return max_drawdown n_trades
  <chr>           <chr>          <chr>                <int> <chr>         <dbl> <chr>        <chr>           <int>
1 qty=16          {}             case16                  16 FAILED           NA <NA>         <NA>               NA
# ℹ 4 more variables: execution_seed <int>, stop_reason <chr>, valuation_state <chr>, assumed_terminal_outcomes <int>

# i 1 candidates attempted: 0 done, 0 incomplete, 1 failed.
# i Retention returns: none.
# i Retention trades: none.
# i Snapshot hash: 31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea.
# i Cost model hash: 682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681.
# i Metric context hash: 1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40.
# i Quantity steps: whole units (default).
# i Saved artifact: not saved.
# i Review before saving or sharing. Private strategy source, signals, reachable helpers, settings and literals travel with the file.
# i Rows are printed in their current table order; rank or arrange explicitly before selecting candidates.
# i Hidden columns (34): completion_evidence_available, completion_status, requested_start_utc, requested_end_utc, achieved_start_utc, achieved_end_utc, last_fully_valued_ts_utc, last_executed_ts_utc, complete_performance, affected_instrument_ids, affected_exposure, affected_exposure_ts_utc, affected_exposure_basis, assumptions_available, frozen_instrument_sessions, max_frozen_equity_weight, frozen_at_end_value, final_equity, annualized_return, volatility, win_rate, avg_trade, time_in_market, error_class, error_msg, params, warnings, diagnostics, feature_fingerprints, risk_chain_hash, provenance, t_engine, t_results, t_fills_extract
```

</details>

<a id="successful-only"></a>

<details>
<summary><strong>successful-only</strong> · ledgr sweep results · 33 / 32 lines</summary>

```r
batch[batch$status == "DONE", ]
```

Result `ledgr_sweep_results/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_sweep_results invisible`

**80 columns**

```text
# ledgr sweep -- sweep_12dd43156908d355
# A tibble: 15 × 10
   strategy_params feature_params candidate_id candidate_row status sharpe_ratio
   <chr>           <chr>          <chr>                <int> <chr>         <dbl>
 1 qty=1           {}             case01                   1 DONE             NA
 2 qty=2           {}             case02                   2 DONE             NA
 3 qty=3           {}             case03                   3 DONE             NA
 4 qty=4           {}             case04                   4 DONE             NA
 5 qty=5           {}             case05                   5 DONE             NA
 6 qty=6           {}             case06                   6 DONE             NA
 7 qty=7           {}             case07                   7 DONE             NA
 8 qty=8           {}             case08                   8 DONE             NA
 9 qty=9           {}             case09                   9 DONE             NA
10 qty=10          {}             case10                  10 DONE             NA
11 qty=11          {}             case11                  11 DONE             NA
12 qty=12          {}             case12                  12 DONE             NA
13 qty=13          {}             case13                  13 DONE             NA
14 qty=14          {}             case14                  14 DONE             NA
15 qty=15          {}             case15                  15 DONE             NA
# ℹ 4 more variables: total_return <chr>, max_drawdown <chr>, n_trades <int>,
#   execution_seed <int>

# i 15 candidates attempted: 15 done, 0 incomplete, 0 failed.
# i Retention returns: none.
# i Retention trades: none.
# i Snapshot hash: 31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea.
# i Cost model hash: 682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681.
# i Metric context hash: 1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40.
# i Quantity steps: whole units (default).
# i Saved artifact: not saved.
# i Review before saving or sharing. Private strategy source, signals, reachable helpers, settings and literals travel with the file.
# i Rows are printed in their current table order; rank or arrange explicitly before selecting candidates.
# i Hidden columns (37): completion_evidence_available, completion_status, requested_start_utc, requested_end_utc, achieved_start_utc, achieved_end_utc, stop_reason, last_fully_valued_ts_utc, last_executed_ts_utc, complete_performance, affected_instrument_ids, affected_exposure, affected_exposure_ts_utc, affected_exposure_basis, assumptions_available, valuation_state, frozen_instrument_sessions, max_frozen_equity_weight, frozen_at_end_value, assumed_terminal_outcomes, final_equity, annualized_return, volatility, win_rate, avg_trade, time_in_market, error_class, error_msg, params, warnings, diagnostics, feature_fingerprints, risk_chain_hash, provenance, t_engine, t_results, t_fills_extract
```

**120 columns**

```text
# ledgr sweep -- sweep_12dd43156908d355
# A tibble: 15 × 10
   strategy_params feature_params candidate_id candidate_row status sharpe_ratio total_return max_drawdown n_trades
   <chr>           <chr>          <chr>                <int> <chr>         <dbl> <chr>        <chr>           <int>
 1 qty=1           {}             case01                   1 DONE             NA +0.0%        0.0%                0
 2 qty=2           {}             case02                   2 DONE             NA +0.0%        0.0%                0
 3 qty=3           {}             case03                   3 DONE             NA +0.0%        0.0%                0
 4 qty=4           {}             case04                   4 DONE             NA +0.0%        0.0%                0
 5 qty=5           {}             case05                   5 DONE             NA +0.0%        0.0%                0
 6 qty=6           {}             case06                   6 DONE             NA +0.0%        0.0%                0
 7 qty=7           {}             case07                   7 DONE             NA +0.0%        0.0%                0
 8 qty=8           {}             case08                   8 DONE             NA +0.0%        0.0%                0
 9 qty=9           {}             case09                   9 DONE             NA +0.0%        0.0%                0
10 qty=10          {}             case10                  10 DONE             NA +0.0%        0.0%                0
11 qty=11          {}             case11                  11 DONE             NA +0.0%        0.0%                0
12 qty=12          {}             case12                  12 DONE             NA +0.0%        0.0%                0
13 qty=13          {}             case13                  13 DONE             NA +0.0%        0.0%                0
14 qty=14          {}             case14                  14 DONE             NA +0.0%        0.0%                0
15 qty=15          {}             case15                  15 DONE             NA +0.0%        0.0%                0
# ℹ 1 more variable: execution_seed <int>

# i 15 candidates attempted: 15 done, 0 incomplete, 0 failed.
# i Retention returns: none.
# i Retention trades: none.
# i Snapshot hash: 31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea.
# i Cost model hash: 682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681.
# i Metric context hash: 1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40.
# i Quantity steps: whole units (default).
# i Saved artifact: not saved.
# i Review before saving or sharing. Private strategy source, signals, reachable helpers, settings and literals travel with the file.
# i Rows are printed in their current table order; rank or arrange explicitly before selecting candidates.
# i Hidden columns (37): completion_evidence_available, completion_status, requested_start_utc, requested_end_utc, achieved_start_utc, achieved_end_utc, stop_reason, last_fully_valued_ts_utc, last_executed_ts_utc, complete_performance, affected_instrument_ids, affected_exposure, affected_exposure_ts_utc, affected_exposure_basis, assumptions_available, valuation_state, frozen_instrument_sessions, max_frozen_equity_weight, frozen_at_end_value, assumed_terminal_outcomes, final_equity, annualized_return, volatility, win_rate, avg_trade, time_in_market, error_class, error_msg, params, warnings, diagnostics, feature_fingerprints, risk_chain_hash, provenance, t_engine, t_results, t_fills_extract
```

</details>

<a id="failure"></a>

<details>
<summary><strong>failure</strong> · ledgr sweep candidate · 12 / 12 lines</summary>

```r
ledgr_candidate(batch, which = 16, allow_failed = TRUE)
```

Result `ledgr_sweep_candidate/list` (visible) · Print return `ledgr_sweep_candidate invisible`

**80 and 120 columns**

```text
ledgr_sweep_candidate
=====================
Strategy params:  qty=16
Feature params:   {}
Candidate ID:     case16
Status:           FAILED
Execution seed:   1316110552
Strategy:         26e80220d33e
Snapshot hash:    31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea
Feature-set hash: ce8aa03ebd263289b1a701a00711bbea4f00b27a1ba393e8f0878b83828e3745
Evaluation scope: exploratory
Quantity steps: whole units (default).
```

</details>

<a id="saved"></a>

<details>
<summary><strong>saved</strong> · ledgr sweep list · 9 / 7 lines</summary>

```r
ledgr_sweep_list(s)
```

Result `ledgr_sweep_list/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_sweep_list invisible`

**80 columns**

```text
# ledgr saved sweep list
# A tibble: 1 × 8
  sweep_id created_at_utc      sweep_schema_version n_candidates n_completed
  <chr>    <dttm>                             <int>        <int>       <int>
1 pair     2026-12-26 16:46:44                   10            2           2
# ℹ 3 more variables: retention_returns <chr>, retention_trades <chr>,
#   note <chr>

# i Open one saved sweep with ledgr_sweep_open(snapshot, sweep_id).
```

**120 columns**

```text
# ledgr saved sweep list
# A tibble: 1 × 8
  sweep_id created_at_utc      sweep_schema_version n_candidates n_completed retention_returns retention_trades note
  <chr>    <dttm>                             <int>        <int>       <int> <chr>             <chr>            <chr>
1 pair     2026-12-26 16:46:44                   10            2           2 completed         none             <NA>

# i Open one saved sweep with ledgr_sweep_open(snapshot, sweep_id).
```

</details>

<a id="sweep-source"></a>

<details>
<summary><strong>sweep-source</strong> · ledgr extracted strategy · 21 / 21 lines</summary>

```r
ledgr_sweep_strategy(s, saved)
```

Result `ledgr_extracted_strategy/list` (visible) · Print return `ledgr_extracted_strategy invisible`

**80 and 120 columns**

```text
ledgr Extracted Strategy
========================

Sweep ID:            pair
Kind:                function
Preflight tier:      tier_1
Source Hash:         138c507f5e86a1edd244042e70ff43b253a09fa58bfc6cbec39d56ef26c7950a
Strategy identity:   5ce068111dc1529053fd850155f6bf9cb5d761c1d9125629ae7167973ef6c3b3
Providers:           no additional bindings
Direct packages:     none
Hash Verified:       TRUE
Trust:               FALSE
Source Available:    TRUE

Stored source:
function (ctx, params)
{
    target <- ctx$flat()
    target[] <- params$qty
    target
}
```

</details>

<a id="sweep-info"></a>

<details>
<summary><strong>sweep-info</strong> · ledgr sweep info · 20 / 20 lines</summary>

```r
ledgr_sweep_info(ledgr_sweep_open(s, saved))
```

Result `ledgr_sweep_info/list` (visible) · Print return `ledgr_sweep_info invisible`

**80 and 120 columns**

```text
ledgr Sweep Info
================

Sweep ID:          pair
Snapshot:          weeks
Snapshot Hash:     31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea
Candidates:        2
Completed:         2
Failed:            0
Retention returns: completed
Retention trades:  none
Cost Model Hash:   682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681
Metric Hash:       1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40
Feature Union:     ce8aa03ebd263289b1a701a00711bbea4f00b27a1ba393e8f0878b83828e3745

Saved artifact
Created At:        2026-12-26 16:46:44.684567
Schema Version:    10
Engine Version:    0.3.0
Note:              NA
```

</details>

<a id="rule"></a>

<details>
<summary><strong>rule</strong> · ledgr selection rule · 5 / 5 lines</summary>

```r
rule
```

Result `ledgr_selection_rule/list` (visible) · Print return `ledgr_selection_rule invisible`

**80 and 120 columns**

```text
ledgr selection rule
====================
Type:   argmax
Metric: annualized_return
Hash:   d05c835d9011
```

</details>

<a id="folds"></a>

<details>
<summary><strong>folds</strong> · ledgr fold list · 10 / 10 lines</summary>

```r
folds
```

Result `ledgr_fold_list/list` (visible) · Print return `ledgr_fold_list invisible`

**80 and 120 columns**

```text
ledgr fold list
================
Scheme: rolling
Folds:  1
Hash:   a353fbab558a

# A tibble: 1 × 3
   fold train                    test
  <int> <chr>                    <chr>
1     1 2025-01-06 -> 2025-01-12 2025-01-13 -> 2025-01-17
```

</details>

<a id="fold"></a>

<details>
<summary><strong>fold</strong> · ledgr fold · 7 / 7 lines</summary>

```r
folds[[1]]
```

Result `ledgr_fold/list` (visible) · Print return `ledgr_fold invisible`

**80 and 120 columns**

```text
ledgr fold
==========
ID:     14749dd6835f
Seq:    1
Scheme: rolling
Train:  2025-01-06T00:00:00Z to 2025-01-12T23:59:59Z
Test:   2025-01-13T00:00:00Z to 2025-01-17T23:59:59Z
```

</details>

<a id="walk"></a>

<details>
<summary><strong>walk</strong> · ledgr walk forward results · 18 / 17 lines</summary>

```r
wf
```

Result `ledgr_walk_forward_results/list` (visible) · Print return `ledgr_walk_forward_results invisible`

**80 columns**

```text
ledgr walk-forward
==================
Fold selections: 1 from training, 0 reused from an earlier fold, 0 without a candidate.
Health warning: one or more test windows are shorter than 90 calendar days.

Train/test degradation:
# A tibble: 1 × 7
  fold_seq selection_metric train_metric_value test_metric_value metric_diff_abs
     <int> <chr>                         <dbl>             <dbl>           <dbl>
1        1 annualized_retu…               1.12            -0.533           -1.65
# ℹ 2 more variables: warning_flags <chr>, selected_candidate <chr>

Session: dc226ef021929df9e027c5245658749e8e62b2ff1b653ea0b523793e18e46845
Status: DONE
Opening state: carry_test_state
Folds: 1
2 train evaluations attempted: 2 done, 0 incomplete, 0 failed.
1 test runs attempted: 1 done, 0 incomplete, 0 failed.
```

**120 columns**

```text
ledgr walk-forward
==================
Fold selections: 1 from training, 0 reused from an earlier fold, 0 without a candidate.
Health warning: one or more test windows are shorter than 90 calendar days.

Train/test degradation:
# A tibble: 1 × 7
  fold_seq selection_metric  train_metric_value test_metric_value metric_diff_abs warning_flags     selected_candidate
     <int> <chr>                          <dbl>             <dbl>           <dbl> <chr>             <chr>
1        1 annualized_return               1.12            -0.533           -1.65 short_test_window two

Session: dc226ef021929df9e027c5245658749e8e62b2ff1b653ea0b523793e18e46845
Status: DONE
Opening state: carry_test_state
Folds: 1
2 train evaluations attempted: 2 done, 0 incomplete, 0 failed.
1 test runs attempted: 1 done, 0 incomplete, 0 failed.
```

</details>

<a id="fold-outcomes"></a>

<details>
<summary><strong>fold-outcomes</strong> · data.frame · 4 / 4 lines</summary>

```r
as.data.frame(wf$scores)[wf$scores$metric_name == "total_return", c("fold_seq", "window", "candidate_label",
    "metric_value")]
```

Result `data.frame` (visible) · Print return `data.frame invisible`

**80 and 120 columns**

```text
   fold_seq window                     candidate_label metric_value
7         1   test wf_dc226ef02192_fold_1_5a4eb389b716       -0.012
16        1  train                                 one        0.006
25        1  train                                 two        0.012
```

</details>

<a id="winner"></a>

<details>
<summary><strong>winner</strong> · ledgr sweep candidate · 12 / 12 lines</summary>

```r
ledgr_candidate(wf, fold_seq = 1L)
```

Result `ledgr_sweep_candidate/list` (visible) · Print return `ledgr_sweep_candidate invisible`

**80 and 120 columns**

```text
ledgr_sweep_candidate
=====================
Strategy params:  qty=2
Feature params:   {}
Candidate ID:     two
Status:           DONE
Execution seed:   799346102
Strategy:         5ce068111dc1
Snapshot hash:    31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea
Feature-set hash: ce8aa03ebd263289b1a701a00711bbea4f00b27a1ba393e8f0878b83828e3745
Evaluation scope: walk_forward
Quantity steps: whole units (default).
```

</details>

<a id="degradation"></a>

<details>
<summary><strong>degradation</strong> · ledgr walk forward degradation · 8 / 7 lines</summary>

```r
wf$degradation
```

Result `ledgr_walk_forward_degradation/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_walk_forward_degradation invisible`

**80 columns**

```text
# ledgr walk-forward degradation
# A tibble: 1 × 7
  fold_seq selection_metric train_metric_value test_metric_value metric_diff_abs
     <int> <chr>                         <dbl>             <dbl>           <dbl>
1        1 annualized_retu…               1.12            -0.533           -1.65
# ℹ 2 more variables: warning_flags <chr>, selected_candidate <chr>

# i Hidden columns: train_window, test_window, metric_diff_pct, selection_source. Use as_tibble() for the full table.
```

**120 columns**

```text
# ledgr walk-forward degradation
# A tibble: 1 × 7
  fold_seq selection_metric  train_metric_value test_metric_value metric_diff_abs warning_flags     selected_candidate
     <int> <chr>                          <dbl>             <dbl>           <dbl> <chr>             <chr>
1        1 annualized_return               1.12            -0.533           -1.65 short_test_window two

# i Hidden columns: train_window, test_window, metric_diff_pct, selection_source. Use as_tibble() for the full table.
```

</details>

<a id="scores"></a>

<details>
<summary><strong>scores</strong> · tbl df · 20 / 20 lines</summary>

```r
wf$scores
```

Result `tbl_df/tbl/data.frame` (visible) · Print return `tbl_df invisible`

**80 columns**

```text
# A tibble: 27 × 40
   session_id         fold_id fold_seq candidate_key candidate_label params_hash
   <chr>              <chr>      <int> <chr>         <chr>           <chr>
 1 dc226ef021929df9e… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89…
 2 dc226ef021929df9e… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89…
 3 dc226ef021929df9e… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89…
 4 dc226ef021929df9e… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89…
 5 dc226ef021929df9e… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89…
 6 dc226ef021929df9e… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89…
 7 dc226ef021929df9e… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89…
 8 dc226ef021929df9e… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89…
 9 dc226ef021929df9e… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89…
10 dc226ef021929df9e… 14749d…        1 3f06c4cdad9e… one             738a85941d…
# ℹ 17 more rows
# ℹ 34 more variables: feature_params_hash <chr>, feature_set_hash <chr>,
#   alias_map_hash <chr>, metric_context_hash <chr>, cost_model_hash <chr>,
#   risk_chain_hash <chr>, window <chr>, metric_name <chr>, metric_value <dbl>,
#   n_trades <int>, status <chr>, completion_evidence_available <lgl>,
#   completion_status <chr>, requested_start_utc <dttm>,
#   requested_end_utc <dttm>, achieved_start_utc <dttm>, …
```

**120 columns**

```text
# A tibble: 27 × 40
   session_id            fold_id fold_seq candidate_key candidate_label params_hash feature_params_hash feature_set_hash
   <chr>                 <chr>      <int> <chr>         <chr>           <chr>       <chr>               <chr>
 1 dc226ef021929df9e027… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89… bf35f9e4306931aa85… ce8aa03ebd26328…
 2 dc226ef021929df9e027… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89… bf35f9e4306931aa85… ce8aa03ebd26328…
 3 dc226ef021929df9e027… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89… bf35f9e4306931aa85… ce8aa03ebd26328…
 4 dc226ef021929df9e027… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89… bf35f9e4306931aa85… ce8aa03ebd26328…
 5 dc226ef021929df9e027… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89… bf35f9e4306931aa85… ce8aa03ebd26328…
 6 dc226ef021929df9e027… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89… bf35f9e4306931aa85… ce8aa03ebd26328…
 7 dc226ef021929df9e027… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89… bf35f9e4306931aa85… ce8aa03ebd26328…
 8 dc226ef021929df9e027… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89… bf35f9e4306931aa85… ce8aa03ebd26328…
 9 dc226ef021929df9e027… 14749d…        1 5a4eb389b716… wf_dc226ef0219… d3536f4c89… bf35f9e4306931aa85… ce8aa03ebd26328…
10 dc226ef021929df9e027… 14749d…        1 3f06c4cdad9e… one             738a85941d… bf35f9e4306931aa85… ce8aa03ebd26328…
# ℹ 17 more rows
# ℹ 32 more variables: alias_map_hash <chr>, metric_context_hash <chr>, cost_model_hash <chr>, risk_chain_hash <chr>,
#   window <chr>, metric_name <chr>, metric_value <dbl>, n_trades <int>, status <chr>,
#   completion_evidence_available <lgl>, completion_status <chr>, requested_start_utc <dttm>, requested_end_utc <dttm>,
#   achieved_start_utc <dttm>, achieved_end_utc <dttm>, stop_reason <chr>, last_fully_valued_ts_utc <dttm>,
#   last_executed_ts_utc <dttm>, complete_performance <lgl>, affected_instrument_ids <list>, affected_exposure <dbl>,
#   affected_exposure_ts_utc <dttm>, affected_exposure_basis <chr>, assumptions_available <lgl>, …
```

</details>

<a id="wf-grid"></a>

<details>
<summary><strong>wf-grid</strong> · ledgr walk forward grid · 4 / 4 lines</summary>

```r
ledgr_walk_forward_grid(s, wf$session_id)
```

Result `ledgr_walk_forward_grid/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_walk_forward_grid invisible`

**80 and 120 columns**

```text
Walk-forward session dc226ef021929df9e027c5245658749e8e62b2ff1b653ea0b523793e18e46845
2 admitted candidates
  one  strategy 738a8594 {qty=1}  features bf35f9e4 {}
  two  strategy d3536f4c {qty=2}  features bf35f9e4 {}
```

</details>

<a id="reconciliation"></a>

<details>
<summary><strong>reconciliation</strong> · ledgr result reconciliation · 16 / 14 lines</summary>

```r
ledgr_results(one, "reconciliation")
```

Result `ledgr_result_reconciliation/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_reconciliation invisible`

**80 columns**

```text
# A tibble: 10 × 10
   run_id diagnostic_seq ts_utc     cash_before virtual_final_cash
   <chr>           <int> <date>           <dbl>              <dbl>
 1 one                 4 2025-01-06        1000                900
 2 one                 6 2025-01-07         900                900
 3 one                 8 2025-01-08         900                900
 4 one                10 2025-01-09         900                900
 5 one                12 2025-01-10         900                900
 6 one                14 2025-01-13         900                900
 7 one                16 2025-01-14         900                900
 8 one                18 2025-01-15         900                900
 9 one                20 2025-01-16         900                900
10 one                22 2025-01-17         900                900
# ℹ 5 more variables: recorded_final_cash <dbl>, intended_gross_exposure <dbl>,
#   post_risk_gross_exposure <dbl>, actual_gross_exposure <dbl>,
#   exposure_basis <chr>
```

**120 columns**

```text
# A tibble: 10 × 10
   run_id diagnostic_seq ts_utc     cash_before virtual_final_cash recorded_final_cash intended_gross_exposure
   <chr>           <int> <date>           <dbl>              <dbl>               <dbl>                   <dbl>
 1 one                 4 2025-01-06        1000                900                 900                     100
 2 one                 6 2025-01-07         900                900                 900                     100
 3 one                 8 2025-01-08         900                900                 900                     102
 4 one                10 2025-01-09         900                900                 900                     104
 5 one                12 2025-01-10         900                900                 900                     106
 6 one                14 2025-01-13         900                900                 900                     106
 7 one                16 2025-01-14         900                900                 900                     106
 8 one                18 2025-01-15         900                900                 900                     104
 9 one                20 2025-01-16         900                900                 900                     102
10 one                22 2025-01-17         900                900                 900                     100
# ℹ 3 more variables: post_risk_gross_exposure <dbl>, actual_gross_exposure <dbl>, exposure_basis <chr>
```

</details>

<a id="diagnostics-small"></a>

<details>
<summary><strong>diagnostics-small</strong> · ledgr result diagnostics · 19 / 17 lines</summary>

```r
ledgr_results(one, "diagnostics")
```

Result `ledgr_result_diagnostics/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_diagnostics invisible`

**80 columns**

```text
# A tibble: 22 × 22
   run_id diagnostic_seq ts_utc     instrument_id stage      outcome reason_code
   <chr>           <int> <date>     <chr>         <chr>      <chr>   <chr>
 1 one                 1 2025-01-06 ""            sizing     unavai… "sizing_in…
 2 one                 2 2025-01-06 "AAA"         decision   record… "decision_…
 3 one                 3 2025-01-06 "AAA"         execution  filled  ""
 4 one                 4 2025-01-06 ""            reconcili… reconc… "affordabi…
 5 one                 5 2025-01-07 "AAA"         decision   record… "decision_…
 6 one                 6 2025-01-07 ""            reconcili… reconc… "affordabi…
 7 one                 7 2025-01-08 "AAA"         decision   record… "decision_…
 8 one                 8 2025-01-08 ""            reconcili… reconc… "affordabi…
 9 one                 9 2025-01-09 "AAA"         decision   record… "decision_…
10 one                10 2025-01-09 ""            reconcili… reconc… "affordabi…
# ℹ 12 more rows
# ℹ 15 more variables: reasons <chr>, target <dbl>, quantity <dbl>,
#   price <dbl>, mark_source <chr>, mark_age <int>, decision_ts_utc <dttm>,
#   execution_ts_utc <dttm>, event_seq <int>, target_before_risk <dbl>,
#   target_after_risk <dbl>, position_before <dbl>, position_after <dbl>,
#   feature_identity <list>, detail <list>
```

**120 columns**

```text
# A tibble: 22 × 22
   run_id diagnostic_seq ts_utc     instrument_id stage    outcome reason_code reasons target quantity price mark_source
   <chr>           <int> <date>     <chr>         <chr>    <chr>   <chr>       <chr>    <dbl>    <dbl> <dbl> <chr>
 1 one                 1 2025-01-06 ""            sizing   unavai… "sizing_in… "raw_q…     NA       NA    NA ""
 2 one                 2 2025-01-06 "AAA"         decision record… "decision_… "decis…      1        0   100 "current_c…
 3 one                 3 2025-01-06 "AAA"         executi… filled  ""          ""           1        1   100 ""
 4 one                 4 2025-01-06 ""            reconci… reconc… "affordabi… "affor…     NA       NA    NA ""
 5 one                 5 2025-01-07 "AAA"         decision record… "decision_… "decis…      1        1   100 "current_c…
 6 one                 6 2025-01-07 ""            reconci… reconc… "affordabi… "affor…     NA       NA    NA ""
 7 one                 7 2025-01-08 "AAA"         decision record… "decision_… "decis…      1        1   102 "current_c…
 8 one                 8 2025-01-08 ""            reconci… reconc… "affordabi… "affor…     NA       NA    NA ""
 9 one                 9 2025-01-09 "AAA"         decision record… "decision_… "decis…      1        1   104 "current_c…
10 one                10 2025-01-09 ""            reconci… reconc… "affordabi… "affor…     NA       NA    NA ""
# ℹ 12 more rows
# ℹ 10 more variables: mark_age <int>, decision_ts_utc <dttm>, execution_ts_utc <dttm>, event_seq <int>,
#   target_before_risk <dbl>, target_after_risk <dbl>, position_before <dbl>, position_after <dbl>,
#   feature_identity <list>, detail <list>
```

</details>

## Native results at scale

<a id="quick"></a>

<details>
<summary><strong>quick</strong> · ledgr backtest · 21 / 21 lines</summary>

```r
bt
```

Result `ledgr_backtest/ledgr_run` (visible) · Print return `ledgr_backtest invisible`

**80 and 120 columns**

```text
ledgr Backtest Results
======================

Run ID:                            quickstart
Period:                            2018-01-01 to 2022-10-28
Execution Clock:                   bar_native
Opening Cash:                      $10000.00
Final Equity:                      $18764.75
Total Return:                      87.65%
Max Drawdown:                      -7.08%
Closed Trades:                     728
  Cash refusals (insufficient_cash): 16  See ledgr_results(bt, "diagnostics").
Sizing coverage (pooled):          N/A
Final actual invested exposure:    98.60%
Sizing intent coverage:            unavailable (raw quantity targets)
Metric Calendar:                   US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)

Economic events: NOT SUPPLIED - returns may omit distributions
Price basis: UNDECLARED - distribution double counting cannot be ruled out

Use summary(bt) for metrics and evidence
```

</details>

<a id="quick-summary"></a>

<details>
<summary><strong>quick-summary</strong> · ledgr backtest · 60 / 60 lines</summary>

```r
summary(bt)
```

Result `ledgr_backtest/ledgr_run` (invisible) · Print return `-`

**80 and 120 columns**

```text
ledgr Backtest Summary
======================

Performance Metrics:
  Total Return:        87.65%
  Annualized Return:   13.43%
  Max Drawdown:        -7.08%

Risk Metrics:
  Risk-Free Rate:      0.00% annual
  Annualization:       252 periods/year (US equity daily (default))
  Volatility (annual): 6.67%
  Sharpe Ratio:        1.923

Trade Statistics:
  Closed Trades:       728
  Win Rate:            31.73%
  Avg Trade:           $9.13

Exposure:
  Time in Market:      98.41%
  Cash refusals (insufficient_cash): 16  See ledgr_results(bt, "diagnostics").

Sizing Evidence:
  Decision clock:                    accepted decision mark
  Currency:                          USD
  Aggregation:                       exposure-weighted across priced sizing rows
  Evidenced decisions (may overlap): 0
  Decisions with unavailable intent: 1260
  Decisions with no sizing instruction: 0
  Rounded-to-zero instructions:      0
  Coverage (pooled):                 N/A
  Coverage (minimum decision):       N/A
  Coverage (last decision):          N/A
  Final actual invested exposure:    98.60% (final valued pulse)
  Decision-exposure diagnostics (cross-decision sums; not portfolio exposure or P&L):
    Requested value:                 NA
    Post-guard pre-floor value:       NA
    Rounded value:                   NA
    Rounding difference:             NA

Execution Evidence:
  Execution Clock:      bar_native
  Fill Timing:         dense_bar_timestamp
  Quantity steps: whole units (default).

Completion Evidence:
  Status:           DONE
  Requested Window: 2018-01-01T00:00:00Z to 2022-10-28T00:00:00Z
  Achieved Window:  2018-01-01T00:00:00Z to 2022-10-28T00:00:00Z
  Stop Reason:      none
  Last Fully Valued: 2022-10-28T00:00:00Z
  Last Executed:    2022-10-27T00:00:00Z
  Performance:       complete
  Affected IDs:      none recorded

Corporate-Action Evidence:
Economic events: NOT SUPPLIED - returns may omit distributions
Price basis: UNDECLARED - distribution double counting cannot be ruled out
  Full policy record: ledgr_corporate_action_summary(bt)
```

</details>

<a id="quick-completion"></a>

<details>
<summary><strong>quick-completion</strong> · ledgr run completion · 13 / 13 lines</summary>

```r
ledgr_run_completion(bt)
```

Result `ledgr_run_completion/list` (visible) · Print return `ledgr_run_completion invisible`

**80 and 120 columns**

```text
Completion Evidence:
  Status:           DONE
  Requested Window: 2018-01-01T00:00:00Z to 2022-10-28T00:00:00Z
  Achieved Window:  2018-01-01T00:00:00Z to 2022-10-28T00:00:00Z
  Stop Reason:      none
  Last Fully Valued: 2022-10-28T00:00:00Z
  Last Executed:    2022-10-27T00:00:00Z
  Performance:       complete
  Affected IDs:      none recorded

  Cash refusals (insufficient_cash): 16  See ledgr_results(bt, "diagnostics").
  Affected Exposure: unknown
  Exposure Basis:    unknown
```

</details>

<a id="quick-why-all"></a>

<details>
<summary><strong>quick-why-all</strong> · ledgr run explanation · 15 / 14 lines</summary>

```r
ledgr_run_explain(bt, first$instrument_id)
```

Result `ledgr_run_explanation/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_run_explanation invisible`

**80 columns**

```text
Decision explanation | 1260 rows | 23 columns
# A tibble: 8 × 7
  instrument_id ts_utc              target_after_risk execution_ts_utc
  <chr>         <dttm>                          <dbl> <dttm>
1 DEMO_08       2018-01-01 00:00:00                 0 NA
2 DEMO_08       2018-01-02 00:00:00                 0 NA
3 DEMO_08       2018-01-03 00:00:00                 0 NA
4 DEMO_08       2018-01-04 00:00:00                 0 NA
5 DEMO_08       2018-01-05 00:00:00                 0 NA
6 DEMO_08       2018-01-08 00:00:00                 0 NA
7 DEMO_08       2018-01-09 00:00:00                 0 NA
8 DEMO_08       2018-01-10 00:00:00                 0 NA
# ℹ 3 more variables: execution_outcome <chr>, execution_reason <chr>,
#   resulting_position <dbl>
Use tibble::as_tibble(x) for all rows, intent and reasons.
```

**120 columns**

```text
Decision explanation | 1260 rows | 23 columns
# A tibble: 8 × 7
  instrument_id ts_utc              target_after_risk execution_ts_utc execution_outcome execution_reason
  <chr>         <dttm>                          <dbl> <dttm>           <chr>             <chr>
1 DEMO_08       2018-01-01 00:00:00                 0 NA               no_action         no_target_change
2 DEMO_08       2018-01-02 00:00:00                 0 NA               no_action         no_target_change
3 DEMO_08       2018-01-03 00:00:00                 0 NA               no_action         no_target_change
4 DEMO_08       2018-01-04 00:00:00                 0 NA               no_action         no_target_change
5 DEMO_08       2018-01-05 00:00:00                 0 NA               no_action         no_target_change
6 DEMO_08       2018-01-08 00:00:00                 0 NA               no_action         no_target_change
7 DEMO_08       2018-01-09 00:00:00                 0 NA               no_action         no_target_change
8 DEMO_08       2018-01-10 00:00:00                 0 NA               no_action         no_target_change
# ℹ 1 more variable: resulting_position <dbl>
Use tibble::as_tibble(x) for all rows, intent and reasons.
```

</details>

<a id="quick-why"></a>

<details>
<summary><strong>quick-why</strong> · ledgr run explanation · 8 / 7 lines</summary>

```r
ledgr_run_explain(bt, first$instrument_id, first$decision_ts_utc)
```

Result `ledgr_run_explanation/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_run_explanation invisible`

**80 columns**

```text
Decision explanation | 1 rows | 23 columns
# A tibble: 1 × 7
  instrument_id ts_utc              target_after_risk execution_ts_utc
  <chr>         <dttm>                          <dbl> <dttm>
1 DEMO_08       2020-04-22 00:00:00                10 2020-04-23 00:00:00
# ℹ 3 more variables: execution_outcome <chr>, execution_reason <chr>,
#   resulting_position <dbl>
Use tibble::as_tibble(x) for all rows, intent and reasons.
```

**120 columns**

```text
Decision explanation | 1 rows | 23 columns
# A tibble: 1 × 7
  instrument_id ts_utc              target_after_risk execution_ts_utc    execution_outcome execution_reason
  <chr>         <dttm>                          <dbl> <dttm>              <chr>             <chr>
1 DEMO_08       2020-04-22 00:00:00                10 2020-04-23 00:00:00 no_fill           insufficient_cash
# ℹ 1 more variable: resulting_position <dbl>
Use tibble::as_tibble(x) for all rows, intent and reasons.
```

</details>

<a id="quick-diagnostics"></a>

<details>
<summary><strong>quick-diagnostics</strong> · ledgr result diagnostics · 19 / 17 lines</summary>

```r
ledgr_results(bt, "diagnostics")
```

Result `ledgr_result_diagnostics/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_diagnostics invisible`

**80 columns**

```text
# A tibble: 15,340 × 22
   run_id     diagnostic_seq ts_utc     instrument_id stage  outcome reason_code
   <chr>               <int> <date>     <chr>         <chr>  <chr>   <chr>
 1 quickstart              1 2018-01-01 ""            sizing unavai… sizing_int…
 2 quickstart              2 2018-01-01 "DEMO_01"     decis… record… decision_r…
 3 quickstart              3 2018-01-01 "DEMO_02"     decis… record… decision_r…
 4 quickstart              4 2018-01-01 "DEMO_03"     decis… record… decision_r…
 5 quickstart              5 2018-01-01 "DEMO_04"     decis… record… decision_r…
 6 quickstart              6 2018-01-01 "DEMO_05"     decis… record… decision_r…
 7 quickstart              7 2018-01-01 "DEMO_06"     decis… record… decision_r…
 8 quickstart              8 2018-01-01 "DEMO_07"     decis… record… decision_r…
 9 quickstart              9 2018-01-01 "DEMO_08"     decis… record… decision_r…
10 quickstart             10 2018-01-01 "DEMO_09"     decis… record… decision_r…
# ℹ 15,330 more rows
# ℹ 15 more variables: reasons <chr>, target <dbl>, quantity <dbl>,
#   price <dbl>, mark_source <chr>, mark_age <int>, decision_ts_utc <dttm>,
#   execution_ts_utc <dttm>, event_seq <int>, target_before_risk <dbl>,
#   target_after_risk <dbl>, position_before <dbl>, position_after <dbl>,
#   feature_identity <list>, detail <list>
```

**120 columns**

```text
# A tibble: 15,340 × 22
   run_id    diagnostic_seq ts_utc     instrument_id stage outcome reason_code reasons target quantity price mark_source
   <chr>              <int> <date>     <chr>         <chr> <chr>   <chr>       <chr>    <dbl>    <dbl> <dbl> <chr>
 1 quicksta…              1 2018-01-01 ""            sizi… unavai… sizing_int… raw_qu…     NA       NA  NA   ""
 2 quicksta…              2 2018-01-01 "DEMO_01"     deci… record… decision_r… decisi…      0        0  54.7 "current_c…
 3 quicksta…              3 2018-01-01 "DEMO_02"     deci… record… decision_r… decisi…      0        0  59.9 "current_c…
 4 quicksta…              4 2018-01-01 "DEMO_03"     deci… record… decision_r… decisi…      0        0  63.7 "current_c…
 5 quicksta…              5 2018-01-01 "DEMO_04"     deci… record… decision_r… decisi…      0        0  70.0 "current_c…
 6 quicksta…              6 2018-01-01 "DEMO_05"     deci… record… decision_r… decisi…      0        0  74.4 "current_c…
 7 quicksta…              7 2018-01-01 "DEMO_06"     deci… record… decision_r… decisi…      0        0  79.0 "current_c…
 8 quicksta…              8 2018-01-01 "DEMO_07"     deci… record… decision_r… decisi…      0        0  86.5 "current_c…
 9 quicksta…              9 2018-01-01 "DEMO_08"     deci… record… decision_r… decisi…      0        0  87.4 "current_c…
10 quicksta…             10 2018-01-01 "DEMO_09"     deci… record… decision_r… decisi…      0        0  95.3 "current_c…
# ℹ 15,330 more rows
# ℹ 10 more variables: mark_age <int>, decision_ts_utc <dttm>, execution_ts_utc <dttm>, event_seq <int>,
#   target_before_risk <dbl>, target_after_risk <dbl>, position_before <dbl>, position_after <dbl>,
#   feature_identity <list>, detail <list>
```

</details>

<a id="quick-reconciliation"></a>

<details>
<summary><strong>quick-reconciliation</strong> · ledgr result reconciliation · 17 / 15 lines</summary>

```r
ledgr_results(bt, "reconciliation")
```

Result `ledgr_result_reconciliation/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_reconciliation invisible`

**80 columns**

```text
# A tibble: 1,260 × 10
   run_id     diagnostic_seq ts_utc     cash_before virtual_final_cash
   <chr>               <int> <date>           <dbl>              <dbl>
 1 quickstart             12 2018-01-01       10000              10000
 2 quickstart             23 2018-01-02       10000              10000
 3 quickstart             34 2018-01-03       10000              10000
 4 quickstart             45 2018-01-04       10000              10000
 5 quickstart             56 2018-01-05       10000              10000
 6 quickstart             67 2018-01-08       10000              10000
 7 quickstart             78 2018-01-09       10000              10000
 8 quickstart             89 2018-01-10       10000              10000
 9 quickstart            100 2018-01-11       10000              10000
10 quickstart            111 2018-01-12       10000              10000
# ℹ 1,250 more rows
# ℹ 5 more variables: recorded_final_cash <dbl>, intended_gross_exposure <dbl>,
#   post_risk_gross_exposure <dbl>, actual_gross_exposure <dbl>,
#   exposure_basis <chr>
```

**120 columns**

```text
# A tibble: 1,260 × 10
   run_id     diagnostic_seq ts_utc     cash_before virtual_final_cash recorded_final_cash intended_gross_exposure
   <chr>               <int> <date>           <dbl>              <dbl>               <dbl>                   <dbl>
 1 quickstart             12 2018-01-01       10000              10000               10000                       0
 2 quickstart             23 2018-01-02       10000              10000               10000                       0
 3 quickstart             34 2018-01-03       10000              10000               10000                       0
 4 quickstart             45 2018-01-04       10000              10000               10000                       0
 5 quickstart             56 2018-01-05       10000              10000               10000                       0
 6 quickstart             67 2018-01-08       10000              10000               10000                       0
 7 quickstart             78 2018-01-09       10000              10000               10000                       0
 8 quickstart             89 2018-01-10       10000              10000               10000                       0
 9 quickstart            100 2018-01-11       10000              10000               10000                       0
10 quickstart            111 2018-01-12       10000              10000               10000                       0
# ℹ 1,250 more rows
# ℹ 3 more variables: post_risk_gross_exposure <dbl>, actual_gross_exposure <dbl>, exposure_basis <chr>
```

</details>

<a id="quick-fills"></a>

<details>
<summary><strong>quick-fills</strong> · ledgr result fills · 15 / 14 lines</summary>

```r
ledgr_results(bt, "fills")
```

Result `ledgr_result_fills/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_fills invisible`

**80 columns**

```text
# A tibble: 1,463 × 10
   event_seq ts_utc     recording_pulse_ts_utc instrument_id side    qty price
       <int> <date>     <dttm>                 <chr>         <chr> <dbl> <dbl>
 1         1 2018-01-29 2018-01-29 00:00:00    DEMO_02       BUY      10  65.5
 2         2 2018-01-29 2018-01-29 00:00:00    DEMO_03       BUY      10  64.1
 3         3 2018-01-29 2018-01-29 00:00:00    DEMO_06       BUY      10  82.9
 4         4 2018-01-29 2018-01-29 00:00:00    DEMO_09       BUY      10 110.
 5         5 2018-01-29 2018-01-29 00:00:00    DEMO_10       BUY      10 103.
 6         6 2018-01-30 2018-01-30 00:00:00    DEMO_07       BUY      10  84.1
 7         7 2018-01-30 2018-01-30 00:00:00    DEMO_08       BUY      10  87.6
 8         8 2018-02-01 2018-02-01 00:00:00    DEMO_01       BUY      10  52.5
 9         9 2018-02-01 2018-02-01 00:00:00    DEMO_10       SELL     10 102.
10        10 2018-02-02 2018-02-02 00:00:00    DEMO_06       SELL     10  81.3
# ℹ 1,453 more rows
# ℹ 3 more variables: fee <dbl>, realized_pnl <dbl>, action <chr>
```

**120 columns**

```text
# A tibble: 1,463 × 10
   event_seq ts_utc     recording_pulse_ts_utc instrument_id side    qty price   fee realized_pnl action
       <int> <date>     <dttm>                 <chr>         <chr> <dbl> <dbl> <dbl>        <dbl> <chr>
 1         1 2018-01-29 2018-01-29 00:00:00    DEMO_02       BUY      10  65.5     0          0   OPEN
 2         2 2018-01-29 2018-01-29 00:00:00    DEMO_03       BUY      10  64.1     0          0   OPEN
 3         3 2018-01-29 2018-01-29 00:00:00    DEMO_06       BUY      10  82.9     0          0   OPEN
 4         4 2018-01-29 2018-01-29 00:00:00    DEMO_09       BUY      10 110.      0          0   OPEN
 5         5 2018-01-29 2018-01-29 00:00:00    DEMO_10       BUY      10 103.      0          0   OPEN
 6         6 2018-01-30 2018-01-30 00:00:00    DEMO_07       BUY      10  84.1     0          0   OPEN
 7         7 2018-01-30 2018-01-30 00:00:00    DEMO_08       BUY      10  87.6     0          0   OPEN
 8         8 2018-02-01 2018-02-01 00:00:00    DEMO_01       BUY      10  52.5     0          0   OPEN
 9         9 2018-02-01 2018-02-01 00:00:00    DEMO_10       SELL     10 102.      0        -16.1 CLOSE
10        10 2018-02-02 2018-02-02 00:00:00    DEMO_06       SELL     10  81.3     0        -15.7 CLOSE
# ℹ 1,453 more rows
```

</details>

<a id="quick-availability"></a>

<details>
<summary><strong>quick-availability</strong> · ledgr result availability · 17 / 16 lines</summary>

```r
ledgr_results(bt, "availability")
```

Result `ledgr_result_availability/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_availability invisible`

**80 columns**

```text
# A tibble: 12,600 × 12
   ts_utc     instrument_id member held  target_restricted admissible
   <date>     <chr>         <lgl>  <lgl> <lgl>             <lgl>
 1 2018-01-01 DEMO_01       TRUE   FALSE FALSE             TRUE
 2 2018-01-01 DEMO_02       TRUE   FALSE FALSE             TRUE
 3 2018-01-01 DEMO_03       TRUE   FALSE FALSE             TRUE
 4 2018-01-01 DEMO_04       TRUE   FALSE FALSE             TRUE
 5 2018-01-01 DEMO_05       TRUE   FALSE FALSE             TRUE
 6 2018-01-01 DEMO_06       TRUE   FALSE FALSE             TRUE
 7 2018-01-01 DEMO_07       TRUE   FALSE FALSE             TRUE
 8 2018-01-01 DEMO_08       TRUE   FALSE FALSE             TRUE
 9 2018-01-01 DEMO_09       TRUE   FALSE FALSE             TRUE
10 2018-01-01 DEMO_10       TRUE   FALSE FALSE             TRUE
# ℹ 12,590 more rows
# ℹ 6 more variables: target_restriction_reason <chr>,
#   target_restriction_reasons <chr>, priced <lgl>, mark_source <chr>,
#   mark_age <int>, status <chr>
```

**120 columns**

```text
# A tibble: 12,600 × 12
   ts_utc     instrument_id member held  target_restricted admissible target_restriction_reason target_restriction_rea…¹
   <date>     <chr>         <lgl>  <lgl> <lgl>             <lgl>      <chr>                     <chr>
 1 2018-01-01 DEMO_01       TRUE   FALSE FALSE             TRUE       ""                        ""
 2 2018-01-01 DEMO_02       TRUE   FALSE FALSE             TRUE       ""                        ""
 3 2018-01-01 DEMO_03       TRUE   FALSE FALSE             TRUE       ""                        ""
 4 2018-01-01 DEMO_04       TRUE   FALSE FALSE             TRUE       ""                        ""
 5 2018-01-01 DEMO_05       TRUE   FALSE FALSE             TRUE       ""                        ""
 6 2018-01-01 DEMO_06       TRUE   FALSE FALSE             TRUE       ""                        ""
 7 2018-01-01 DEMO_07       TRUE   FALSE FALSE             TRUE       ""                        ""
 8 2018-01-01 DEMO_08       TRUE   FALSE FALSE             TRUE       ""                        ""
 9 2018-01-01 DEMO_09       TRUE   FALSE FALSE             TRUE       ""                        ""
10 2018-01-01 DEMO_10       TRUE   FALSE FALSE             TRUE       ""                        ""
# ℹ 12,590 more rows
# ℹ abbreviated name: ¹​target_restriction_reasons
# ℹ 4 more variables: priced <lgl>, mark_source <chr>, mark_age <int>, status <chr>
```

</details>

<a id="many-candidates"></a>

<details>
<summary><strong>many-candidates</strong> · ledgr sweep results · 38 / 37 lines</summary>

```r
many
```

Result `ledgr_sweep_results/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_sweep_results invisible`

**80 columns**

```text
# ledgr sweep -- sweep_b8ce6b6b25976442
# A tibble: 20 × 10
   strategy_params feature_params candidate_id candidate_row status sharpe_ratio
   <chr>           <chr>          <chr>                <int> <chr>         <dbl>
 1 buffer=0, qty=5 {}             strategy_6b…             1 DONE          1.86
 2 buffer=0, qty=… {}             strategy_5e…             2 DONE          1.92
 3 buffer=0.005, … {}             strategy_f6…             3 DONE          1.52
 4 buffer=0.005, … {}             strategy_4c…             4 DONE          1.57
 5 buffer=0.01, q… {}             strategy_87…             5 DONE          1.67
 6 buffer=0.01, q… {}             strategy_7e…             6 DONE          1.69
 7 buffer=0.015, … {}             strategy_1c…             7 DONE          1.73
 8 buffer=0.015, … {}             strategy_4a…             8 DONE          1.78
 9 buffer=0.02, q… {}             strategy_fa…             9 DONE          1.61
10 buffer=0.02, q… {}             strategy_73…            10 DONE          1.66
11 buffer=0.025, … {}             strategy_50…            11 DONE          1.57
12 buffer=0.025, … {}             strategy_a3…            12 DONE          1.61
13 buffer=0.03, q… {}             strategy_0c…            13 DONE          1.41
14 buffer=0.03, q… {}             strategy_31…            14 DONE          1.45
15 buffer=0.035, … {}             strategy_63…            15 DONE          1.12
16 buffer=0.035, … {}             strategy_b1…            16 DONE          1.15
17 buffer=0.04, q… {}             strategy_16…            17 DONE          1.02
18 buffer=0.04, q… {}             strategy_bf…            18 DONE          1.03
19 buffer=0.045, … {}             strategy_22…            19 DONE          0.927
20 buffer=0.045, … {}             strategy_75…            20 DONE          0.932
# ℹ 4 more variables: total_return <chr>, max_drawdown <chr>, n_trades <int>,
#   execution_seed <int>

# i 20 candidates attempted: 20 done, 0 incomplete, 0 failed.
# i Retention returns: none.
# i Retention trades: none.
# i Snapshot hash: 75af051664a5f79b473a41f6b8c6743e6a759769e52a71a4592c255425952a73.
# i Cost model hash: 682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681.
# i Metric context hash: 1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40.
# i Quantity steps: whole units (default).
# i Saved artifact: not saved.
# i Review before saving or sharing. Private strategy source, signals, reachable helpers, settings and literals travel with the file.
# i Rows are printed in their current table order; rank or arrange explicitly before selecting candidates.
# i Hidden columns (37): completion_evidence_available, completion_status, requested_start_utc, requested_end_utc, achieved_start_utc, achieved_end_utc, stop_reason, last_fully_valued_ts_utc, last_executed_ts_utc, complete_performance, affected_instrument_ids, affected_exposure, affected_exposure_ts_utc, affected_exposure_basis, assumptions_available, valuation_state, frozen_instrument_sessions, max_frozen_equity_weight, frozen_at_end_value, assumed_terminal_outcomes, final_equity, annualized_return, volatility, win_rate, avg_trade, time_in_market, error_class, error_msg, params, warnings, diagnostics, feature_fingerprints, risk_chain_hash, provenance, t_engine, t_results, t_fills_extract
```

**120 columns**

```text
# ledgr sweep -- sweep_b8ce6b6b25976442
# A tibble: 20 × 10
   strategy_params      feature_params candidate_id candidate_row status sharpe_ratio total_return max_drawdown n_trades
   <chr>                <chr>          <chr>                <int> <chr>         <dbl> <chr>        <chr>           <int>
 1 buffer=0, qty=5      {}             strategy_6b…             1 DONE          1.86  +43.8%       -4.5%             732
 2 buffer=0, qty=10     {}             strategy_5e…             2 DONE          1.92  +87.6%       -7.1%             728
 3 buffer=0.005, qty=5  {}             strategy_f6…             3 DONE          1.52  +33.2%       -8.8%             786
 4 buffer=0.005, qty=10 {}             strategy_4c…             4 DONE          1.57  +65.2%       -13.9%            778
 5 buffer=0.01, qty=5   {}             strategy_87…             5 DONE          1.67  +34.5%       -7.1%             751
 6 buffer=0.01, qty=10  {}             strategy_7e…             6 DONE          1.69  +67.3%       -11.4%            750
 7 buffer=0.015, qty=5  {}             strategy_1c…             7 DONE          1.73  +33.4%       -4.9%             737
 8 buffer=0.015, qty=10 {}             strategy_4a…             8 DONE          1.78  +66.9%       -7.9%             737
 9 buffer=0.02, qty=5   {}             strategy_fa…             9 DONE          1.61  +29.7%       -4.0%             708
10 buffer=0.02, qty=10  {}             strategy_73…            10 DONE          1.66  +60.1%       -7.0%             706
11 buffer=0.025, qty=5  {}             strategy_50…            11 DONE          1.57  +26.8%       -4.7%             640
12 buffer=0.025, qty=10 {}             strategy_a3…            12 DONE          1.61  +54.0%       -7.8%             638
13 buffer=0.03, qty=5   {}             strategy_0c…            13 DONE          1.41  +21.8%       -4.6%             599
14 buffer=0.03, qty=10  {}             strategy_31…            14 DONE          1.45  +43.8%       -7.9%             598
15 buffer=0.035, qty=5  {}             strategy_63…            15 DONE          1.12  +16.3%       -4.4%             523
16 buffer=0.035, qty=10 {}             strategy_b1…            16 DONE          1.15  +32.8%       -7.9%             522
17 buffer=0.04, qty=5   {}             strategy_16…            17 DONE          1.02  +13.6%       -4.1%             475
18 buffer=0.04, qty=10  {}             strategy_bf…            18 DONE          1.03  +27.1%       -7.4%             475
19 buffer=0.045, qty=5  {}             strategy_22…            19 DONE          0.927 +11.4%       -3.0%             422
20 buffer=0.045, qty=10 {}             strategy_75…            20 DONE          0.932 +22.8%       -5.6%             422
# ℹ 1 more variable: execution_seed <int>

# i 20 candidates attempted: 20 done, 0 incomplete, 0 failed.
# i Retention returns: none.
# i Retention trades: none.
# i Snapshot hash: 75af051664a5f79b473a41f6b8c6743e6a759769e52a71a4592c255425952a73.
# i Cost model hash: 682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681.
# i Metric context hash: 1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40.
# i Quantity steps: whole units (default).
# i Saved artifact: not saved.
# i Review before saving or sharing. Private strategy source, signals, reachable helpers, settings and literals travel with the file.
# i Rows are printed in their current table order; rank or arrange explicitly before selecting candidates.
# i Hidden columns (37): completion_evidence_available, completion_status, requested_start_utc, requested_end_utc, achieved_start_utc, achieved_end_utc, stop_reason, last_fully_valued_ts_utc, last_executed_ts_utc, complete_performance, affected_instrument_ids, affected_exposure, affected_exposure_ts_utc, affected_exposure_basis, assumptions_available, valuation_state, frozen_instrument_sessions, max_frozen_equity_weight, frozen_at_end_value, assumed_terminal_outcomes, final_equity, annualized_return, volatility, win_rate, avg_trade, time_in_market, error_class, error_msg, params, warnings, diagnostics, feature_fingerprints, risk_chain_hash, provenance, t_engine, t_results, t_fills_extract
```

</details>

<a id="crossed-grid"></a>

<details>
<summary><strong>crossed-grid</strong> · ledgr executable grid · 4 / 4 lines</summary>

```r
crossed
```

Result `ledgr_executable_grid/list` (visible) · Print return `ledgr_executable_grid invisible`

**80 and 120 columns**

```text
ledgr_executable_grid
=====================
Candidates: 4
Labels:     feature_81865c745d54/strategy_7d497dcbc029, feature_81865c745d54/strategy_2c20acba1fab, feature_7e9e065d1ad8/strategy_7d497dcbc029, feature_7e9e065d1ad8/strategy_2c20acba1fab
```

</details>

<a id="many-folds"></a>

<details>
<summary><strong>many-folds</strong> · ledgr walk forward results · 25 / 24 lines</summary>

```r
long_wf
```

Result `ledgr_walk_forward_results/list` (visible) · Print return `ledgr_walk_forward_results invisible`

**80 columns**

```text
ledgr walk-forward
==================
Fold selections: 8 from training, 0 reused from an earlier fold, 0 without a candidate.
Health warning: one or more test windows are shorter than 90 calendar days.

Train/test degradation:
# A tibble: 8 × 7
  fold_seq selection_metric train_metric_value test_metric_value metric_diff_abs
     <int> <chr>                         <dbl>             <dbl>           <dbl>
1        1 sharpe_ratio                   2.14             2.97            0.832
2        2 sharpe_ratio                   2.86             1.01           -1.85
3        3 sharpe_ratio                   1.24             1.41            0.174
4        4 sharpe_ratio                   1.49             3.22            1.73
5        5 sharpe_ratio                   1.67            -1.40           -3.08
6        6 sharpe_ratio                   1.86            -0.446          -2.31
7        7 sharpe_ratio                   1.32             5.50            4.18
8        8 sharpe_ratio                   2.00            -2.31           -4.31
# ℹ 2 more variables: warning_flags <chr>, selected_candidate <chr>

Session: e8b29718bb7167c62a4803a8e5ceb2997ce32469dae320ae835fa0dbd2efa306
Status: DONE
Opening state: carry_test_state
Folds: 8
32 train evaluations attempted: 32 done, 0 incomplete, 0 failed.
8 test runs attempted: 8 done, 0 incomplete, 0 failed.
```

**120 columns**

```text
ledgr walk-forward
==================
Fold selections: 8 from training, 0 reused from an earlier fold, 0 without a candidate.
Health warning: one or more test windows are shorter than 90 calendar days.

Train/test degradation:
# A tibble: 8 × 7
  fold_seq selection_metric train_metric_value test_metric_value metric_diff_abs warning_flags     selected_candidate
     <int> <chr>                         <dbl>             <dbl>           <dbl> <chr>             <chr>
1        1 sharpe_ratio                   2.14             2.97            0.832 short_test_window feature_81865c745d54…
2        2 sharpe_ratio                   2.86             1.01           -1.85  short_test_window feature_81865c745d54…
3        3 sharpe_ratio                   1.24             1.41            0.174 short_test_window feature_81865c745d54…
4        4 sharpe_ratio                   1.49             3.22            1.73  short_test_window feature_81865c745d54…
5        5 sharpe_ratio                   1.67            -1.40           -3.08  short_test_window feature_81865c745d54…
6        6 sharpe_ratio                   1.86            -0.446          -2.31  short_test_window feature_7e9e065d1ad8…
7        7 sharpe_ratio                   1.32             5.50            4.18  short_test_window feature_7e9e065d1ad8…
8        8 sharpe_ratio                   2.00            -2.31           -4.31  short_test_window feature_7e9e065d1ad8…

Session: e8b29718bb7167c62a4803a8e5ceb2997ce32469dae320ae835fa0dbd2efa306
Status: DONE
Opening state: carry_test_state
Folds: 8
32 train evaluations attempted: 32 done, 0 incomplete, 0 failed.
8 test runs attempted: 8 done, 0 incomplete, 0 failed.
```

</details>

<a id="many-folds-degradation"></a>

<details>
<summary><strong>many-folds-degradation</strong> · ledgr walk forward degradation · 15 / 14 lines</summary>

```r
long_wf$degradation
```

Result `ledgr_walk_forward_degradation/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_walk_forward_degradation invisible`

**80 columns**

```text
# ledgr walk-forward degradation
# A tibble: 8 × 7
  fold_seq selection_metric train_metric_value test_metric_value metric_diff_abs
     <int> <chr>                         <dbl>             <dbl>           <dbl>
1        1 sharpe_ratio                   2.14             2.97            0.832
2        2 sharpe_ratio                   2.86             1.01           -1.85
3        3 sharpe_ratio                   1.24             1.41            0.174
4        4 sharpe_ratio                   1.49             3.22            1.73
5        5 sharpe_ratio                   1.67            -1.40           -3.08
6        6 sharpe_ratio                   1.86            -0.446          -2.31
7        7 sharpe_ratio                   1.32             5.50            4.18
8        8 sharpe_ratio                   2.00            -2.31           -4.31
# ℹ 2 more variables: warning_flags <chr>, selected_candidate <chr>

# i Hidden columns: train_window, test_window, metric_diff_pct, selection_source. Use as_tibble() for the full table.
```

**120 columns**

```text
# ledgr walk-forward degradation
# A tibble: 8 × 7
  fold_seq selection_metric train_metric_value test_metric_value metric_diff_abs warning_flags     selected_candidate
     <int> <chr>                         <dbl>             <dbl>           <dbl> <chr>             <chr>
1        1 sharpe_ratio                   2.14             2.97            0.832 short_test_window feature_81865c745d54…
2        2 sharpe_ratio                   2.86             1.01           -1.85  short_test_window feature_81865c745d54…
3        3 sharpe_ratio                   1.24             1.41            0.174 short_test_window feature_81865c745d54…
4        4 sharpe_ratio                   1.49             3.22            1.73  short_test_window feature_81865c745d54…
5        5 sharpe_ratio                   1.67            -1.40           -3.08  short_test_window feature_81865c745d54…
6        6 sharpe_ratio                   1.86            -0.446          -2.31  short_test_window feature_7e9e065d1ad8…
7        7 sharpe_ratio                   1.32             5.50            4.18  short_test_window feature_7e9e065d1ad8…
8        8 sharpe_ratio                   2.00            -2.31           -4.31  short_test_window feature_7e9e065d1ad8…

# i Hidden columns: train_window, test_window, metric_diff_pct, selection_source. Use as_tibble() for the full table.
```

</details>

<a id="many-folds-grid"></a>

<details>
<summary><strong>many-folds-grid</strong> · ledgr walk forward grid · 6 / 6 lines</summary>

```r
ledgr_walk_forward_grid(s2, long_wf$session_id)
```

Result `ledgr_walk_forward_grid/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_walk_forward_grid invisible`

**80 and 120 columns**

```text
Walk-forward session e8b29718bb7167c62a4803a8e5ceb2997ce32469dae320ae835fa0dbd2efa306
4 admitted candidates
  feature_81865...7d497dcbc029  strategy 3eb1f782 {qty=0}  features 0d48d920 {fast_n=5}
  feature_81865...2c20acba1fab  strategy 965d50ff {qty=10}  features 0d48d920 {fast_n=5}
  feature_7e9e0...7d497dcbc029  strategy 3eb1f782 {qty=0}  features 091c1155 {fast_n=10}
  feature_7e9e0...2c20acba1fab  strategy 965d50ff {qty=10}  features 091c1155 {fast_n=10}
```

</details>

<a id="many-folds-selected"></a>

<details>
<summary><strong>many-folds-selected</strong> · tbl df · 11 / 11 lines</summary>

```r
long_wf$selected
```

Result `tbl_df/tbl/data.frame` (visible) · Print return `tbl_df invisible`

**80 columns**

```text
# A tibble: 8 × 6
  fold_seq candidate_key  candidate_id sharpe_ratio test_run_id selection_source
     <int> <chr>          <chr>               <dbl> <chr>       <chr>
1        1 d61715643a5af… feature_818…         2.14 wf_e8b2971… train
2        2 3310e24e7c0b2… feature_818…         2.86 wf_e8b2971… train
3        3 f20202e715980… feature_818…         1.24 wf_e8b2971… train
4        4 e2ccbf808ba58… feature_818…         1.49 wf_e8b2971… train
5        5 908a9221c3ba9… feature_818…         1.67 wf_e8b2971… train
6        6 904be8b56667f… feature_7e9…         1.86 wf_e8b2971… train
7        7 868339a24a035… feature_7e9…         1.32 wf_e8b2971… train
8        8 21b3aad7a4ee4… feature_7e9…         2.00 wf_e8b2971… train
```

**120 columns**

```text
# A tibble: 8 × 6
  fold_seq candidate_key                                          candidate_id sharpe_ratio test_run_id selection_source
     <int> <chr>                                                  <chr>               <dbl> <chr>       <chr>
1        1 d61715643a5af42daf64178935b940d4bf388fb54a8a310fefc7a… feature_818…         2.14 wf_e8b2971… train
2        2 3310e24e7c0b2163c6bd1c46afc38b9c3fa74e49d1fa077db83df… feature_818…         2.86 wf_e8b2971… train
3        3 f20202e715980c22cf7bd14d8f6769db5fd2431ce222bda273fa2… feature_818…         1.24 wf_e8b2971… train
4        4 e2ccbf808ba587773ad7a020ca4916f777e74ad8c4ac8f65c8879… feature_818…         1.49 wf_e8b2971… train
5        5 908a9221c3ba90c118f46a9f007319d4145e3cdf74833dc020eb7… feature_818…         1.67 wf_e8b2971… train
6        6 904be8b56667fc39a4cb02ec59e5dd71ebd197e34a5066cdc9211… feature_7e9…         1.86 wf_e8b2971… train
7        7 868339a24a035a1b749b4a295620739e4fe8bb33044556001549a… feature_7e9…         1.32 wf_e8b2971… train
8        8 21b3aad7a4ee46015f0f2c812b103c0651f1ff604eafa5cfd213f… feature_7e9…         2.00 wf_e8b2971… train
```

</details>

## Validation and scale

<a id="trials"></a>

<details>
<summary><strong>trials</strong> · ledgr effective trials · 16 / 16 lines</summary>

```r
ledgr_effective_trials(panel)
```

Result `ledgr_effective_trials/list` (visible) · Print return `ledgr_effective_trials invisible`

**80 and 120 columns**

```text
# ledgr effective-trial clustering
# i effective trials: 8
# i raw trials: 8
# i distance threshold: 0.5000

# A tibble: 8 × 3
  candidate_id cluster_index cluster_id
  <chr>                <int> <chr>
1 V1                       1 cluster_001
2 V2                       2 cluster_002
3 V3                       3 cluster_003
4 V4                       4 cluster_004
5 V5                       5 cluster_005
6 V6                       6 cluster_006
7 V7                       7 cluster_007
8 V8                       8 cluster_008
```

</details>

<a id="dsr"></a>

<details>
<summary><strong>dsr</strong> · ledgr dsr · 17 / 16 lines</summary>

```r
ledgr_dsr(panel)
```

Result `ledgr_dsr/list` (visible) · Print return `ledgr_dsr invisible`

**80 columns**

```text
# ledgr deflated Sharpe ratio
# i candidates: 8
# i effective trials: 8
# i confidence: 0.950

# A tibble: 8 × 6
  candidate_id observed_sharpe expected_max_sharpe dsr_probability p_value
  <chr>                  <dbl>               <dbl>           <dbl>   <dbl>
1 V1                  -0.126                 0.132          0.0118   0.988
2 V2                   0.0726                0.132          0.298    0.702
3 V3                   0.0765                0.132          0.309    0.691
4 V4                   0.0367                0.132          0.197    0.803
5 V5                  -0.00666               0.132          0.108    0.892
6 V6                   0.0137                0.132          0.146    0.854
7 V7                   0.192                 0.132          0.705    0.295
8 V8                   0.0778                0.132          0.314    0.686
# ℹ 1 more variable: significant <lgl>
```

**120 columns**

```text
# ledgr deflated Sharpe ratio
# i candidates: 8
# i effective trials: 8
# i confidence: 0.950

# A tibble: 8 × 6
  candidate_id observed_sharpe expected_max_sharpe dsr_probability p_value significant
  <chr>                  <dbl>               <dbl>           <dbl>   <dbl> <lgl>
1 V1                  -0.126                 0.132          0.0118   0.988 FALSE
2 V2                   0.0726                0.132          0.298    0.702 FALSE
3 V3                   0.0765                0.132          0.309    0.691 FALSE
4 V4                   0.0367                0.132          0.197    0.803 FALSE
5 V5                  -0.00666               0.132          0.108    0.892 FALSE
6 V6                   0.0137                0.132          0.146    0.854 FALSE
7 V7                   0.192                 0.132          0.705    0.295 FALSE
8 V8                   0.0778                0.132          0.314    0.686 FALSE
```

</details>

<a id="track"></a>

<details>
<summary><strong>track</strong> · ledgr min track record · 18 / 17 lines</summary>

```r
ledgr_min_track_record(panel)
```

Result `ledgr_min_track_record/list` (visible) · Print return `ledgr_min_track_record invisible`

**80 columns**

```text
# ledgr minimum track record length
# i candidates: 8
# i confidence: 0.950
# i reference Sharpe: 0.0000

# A tibble: 8 × 7
  candidate_id observed_sharpe reference_sharpe min_track_record_length
  <chr>                  <dbl>            <dbl>                   <dbl>
1 V1                  -0.126                  0                   Inf
2 V2                   0.0726                 0                   516.
3 V3                   0.0765                 0                   457.
4 V4                   0.0367                 0                  1993.
5 V5                  -0.00666                0                   Inf
6 V6                   0.0137                 0                 14400.
7 V7                   0.192                  0                    72.4
8 V8                   0.0778                 0                   448.
# ℹ 3 more variables: observations <int>, extra_observations_needed <dbl>,
#   track_record_significant <lgl>
```

**120 columns**

```text
# ledgr minimum track record length
# i candidates: 8
# i confidence: 0.950
# i reference Sharpe: 0.0000

# A tibble: 8 × 7
  candidate_id observed_sharpe reference_sharpe min_track_record_length observations extra_observations_needed
  <chr>                  <dbl>            <dbl>                   <dbl>        <int>                     <dbl>
1 V1                  -0.126                  0                   Inf             80                       Inf
2 V2                   0.0726                 0                   516.            80                       437
3 V3                   0.0765                 0                   457.            80                       378
4 V4                   0.0367                 0                  1993.            80                      1914
5 V5                  -0.00666                0                   Inf             80                       Inf
6 V6                   0.0137                 0                 14400.            80                     14320
7 V7                   0.192                  0                    72.4           80                         0
8 V8                   0.0778                 0                   448.            80                       369
# ℹ 1 more variable: track_record_significant <lgl>
```

</details>

<a id="pbo"></a>

<details>
<summary><strong>pbo</strong> · ledgr pbo · 14 / 12 lines</summary>

```r
ledgr_pbo(panel)
```

Result `ledgr_pbo/list` (visible) · Print return `ledgr_pbo invisible`

**80 columns**

```text
# ledgr PBO/CSCV
# i pbo: 0.3333
# i cases: 6
# i candidates: 8
# i S: 4

# A tibble: 1 × 9
  diagnostic   pbo probability_not_over…¹ threshold     S n_cases n_observations
  <chr>      <dbl>                  <dbl>     <dbl> <int>   <int>          <int>
1 pbo_cscv   0.333                  0.667         0     4       6             80
# ℹ abbreviated name: ¹​probability_not_overfit
# ℹ 2 more variables: n_candidates <int>, metric_name <chr>

Use as_tibble(x, what = "cases") for CSCV case evidence.
```

**120 columns**

```text
# ledgr PBO/CSCV
# i pbo: 0.3333
# i cases: 6
# i candidates: 8
# i S: 4

# A tibble: 1 × 9
  diagnostic   pbo probability_not_overfit threshold     S n_cases n_observations n_candidates metric_name
  <chr>      <dbl>                   <dbl>     <dbl> <int>   <int>          <int>        <int> <chr>
1 pbo_cscv   0.333                   0.667         0     4       6             80            8 mean_return

Use as_tibble(x, what = "cases") for CSCV case evidence.
```

</details>

<a id="k"></a>

<details>
<summary><strong>k</strong> · ledgr k ratio · 16 / 16 lines</summary>

```r
ledgr_k_ratio(panel, periods_per_year = 252)
```

Result `ledgr_k_ratio/list` (visible) · Print return `ledgr_k_ratio invisible`

**80 and 120 columns**

```text
# ledgr K-Ratio
# i variant: Kestner 2013, compounded returns
# i candidates: 8
# i periods per year: 252

# A tibble: 8 × 6
  candidate_id observations      slope slope_std_error raw_k_ratio k_ratio
  <chr>               <int>      <dbl>           <dbl>       <dbl>   <dbl>
1 V1                     80 -0.00104         0.000134       -7.76   -1.54
2 V2                     80  0.000781        0.000110        7.08    1.41
3 V3                     80  0.00138         0.000142        9.72    1.93
4 V4                     80 -0.000441        0.0000954      -4.62   -0.918
5 V5                     80 -0.0000833       0.000165       -0.505  -0.100
6 V6                     80  0.000111        0.000105        1.06    0.211
7 V7                     80  0.00201         0.0000759      26.5     5.27
8 V8                     80  0.000906        0.000107        8.45    1.68
```

</details>

<a id="large-target"></a>

<details>
<summary><strong>large-target</strong> · ledgr target · 4 / 4 lines</summary>

```r
ledgr_target(many)
```

Result `ledgr_target/numeric` (visible) · Print return `ledgr_target invisible`

**80 and 120 columns**

```text
<ledgr_target> [250 assets]
non-NA: 250/250
ASSET001 ASSET002 ASSET003 ASSET004 ASSET005 ASSET006
   0.004    0.008    0.012    0.016    0.020    0.024
```

</details>

<a id="large-grid"></a>

<details>
<summary><strong>large-grid</strong> · ledgr strategy grid · 5 / 5 lines</summary>

```r
ledgr_strategy_grid(qty = 1:500)
```

Result `ledgr_strategy_grid/list` (visible) · Print return `ledgr_strategy_grid invisible`

**80 and 120 columns**

```text
ledgr_strategy_grid
===================
Candidates: 500
Labels:     strategy_7af3cc2fd2e9, strategy_67f608b7ccda, strategy_c14deec279f9, strategy_52926b6a6bf3, strategy_c3d13ad8af42, strategy_32a518931818
            ... 494 more
```

</details>

## Copied store without TTR

<a id="reopened"></a>

<details>
<summary><strong>reopened</strong> · ledgr backtest · 21 / 21 lines</summary>

```r
bt
```

Result `ledgr_backtest/ledgr_run` (visible) · Print return `ledgr_backtest invisible`

**80 and 120 columns**

```text
ledgr Backtest Results
======================

Run ID:                            ttr-sma
Period:                            2025-01-06 to 2025-01-17
Execution Clock:                   bar_native
Opening Cash:                      $1000.00
Final Equity:                      $1000.00
Total Return:                      0.00%
Max Drawdown:                      -0.60%
Closed Trades:                     0
  Cash refusals (insufficient_cash): 0
Sizing coverage (pooled):          N/A
Final actual invested exposure:    10.00%
Sizing intent coverage:            unavailable (raw quantity targets)
Metric Calendar:                   US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)

Economic events: NOT SUPPLIED - returns may omit distributions
Price basis: split_adjusted (declared)

Use summary(bt) for metrics and evidence
```

</details>

<a id="metadata"></a>

<details>
<summary><strong>metadata</strong> · ledgr run info · 32 / 32 lines</summary>

```r
ledgr_run_info(s, "ttr-sma")
```

Result `ledgr_run_info/list` (visible) · Print return `ledgr_run_info invisible`

**80 and 120 columns**

```text
ledgr Run Info
==============

Run ID:           ttr-sma
Label:            NA
Status:           DONE
Archived:         FALSE
Tags:             NA

Completion Evidence:
  Status:           DONE
  Requested Window: 2025-01-06T00:00:00Z to 2025-01-17T00:00:00Z
  Achieved Window:  2025-01-06T00:00:00Z to 2025-01-17T00:00:00Z
  Stop Reason:      none
  Last Fully Valued: 2025-01-17T00:00:00Z
  Last Executed:    2025-01-07T00:00:00Z
  Performance:       complete
  Affected IDs:      none recorded

Snapshot:         weeks
Snapshot Hash:    31345a6726f7b8b9cec6e435a157ef629fbf16dc452c1563bca9776fe5b71bea
Snapshot source:  embedded
Snapshot evidence:local match
Feature Set Hash: aa5cd700ce19a8fc66898163a6ec0cc89ff65df3e32f766246563cff9704d930
Risk Chain Hash:  ce0aa2d6f312a942e4a35c4c5f3244333b5ea9a0723893acaf444cc005cd4675
Config Hash:      fb9b6c160b9f429f94de49e02f0ff37c277d0560cfe527320481f8159cbf88b6
Source Hash:      3bb825f7a87f52a1a7ba45d5d947603c959e467df4b6c4f2e8bc2df90b22d81f
Params Hash:      738a85941dcac1a6ebbc8aa27482e6b921054b449ae904108f8fdbf92dd5cb65
Preflight tier:   tier_1
Fill Timing:      dense_bar_timestamp
Timing Version:   N/A
Elapsed Sec:      0.460
```

</details>

<a id="copied-completion"></a>

<details>
<summary><strong>copied-completion</strong> · ledgr run completion · 13 / 13 lines</summary>

```r
ledgr_run_completion(bt)
```

Result `ledgr_run_completion/list` (visible) · Print return `ledgr_run_completion invisible`

**80 and 120 columns**

```text
Completion Evidence:
  Status:           DONE
  Requested Window: 2025-01-06T00:00:00Z to 2025-01-17T00:00:00Z
  Achieved Window:  2025-01-06T00:00:00Z to 2025-01-17T00:00:00Z
  Stop Reason:      none
  Last Fully Valued: 2025-01-17T00:00:00Z
  Last Executed:    2025-01-07T00:00:00Z
  Performance:       complete
  Affected IDs:      none recorded

  Cash refusals (insufficient_cash): 0
  Affected Exposure: unknown
  Exposure Basis:    unknown
```

</details>

<a id="copied-explanation"></a>

<details>
<summary><strong>copied-explanation</strong> · ledgr run explanation · 15 / 14 lines</summary>

```r
ledgr_run_explain(bt, "AAA")
```

Result `ledgr_run_explanation/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_run_explanation invisible`

**80 columns**

```text
Decision explanation | 10 rows | 23 columns
# A tibble: 8 × 7
  instrument_id ts_utc              target_after_risk execution_ts_utc
  <chr>         <dttm>                          <dbl> <dttm>
1 AAA           2025-01-06 00:00:00                 1 2025-01-07 00:00:00
2 AAA           2025-01-07 00:00:00                 1 NA
3 AAA           2025-01-08 00:00:00                 1 NA
4 AAA           2025-01-09 00:00:00                 1 NA
5 AAA           2025-01-10 00:00:00                 1 NA
6 AAA           2025-01-13 00:00:00                 1 NA
7 AAA           2025-01-14 00:00:00                 1 NA
8 AAA           2025-01-15 00:00:00                 1 NA
# ℹ 3 more variables: execution_outcome <chr>, execution_reason <chr>,
#   resulting_position <dbl>
Use tibble::as_tibble(x) for all rows, intent and reasons.
```

**120 columns**

```text
Decision explanation | 10 rows | 23 columns
# A tibble: 8 × 7
  instrument_id ts_utc              target_after_risk execution_ts_utc    execution_outcome execution_reason
  <chr>         <dttm>                          <dbl> <dttm>              <chr>             <chr>
1 AAA           2025-01-06 00:00:00                 1 2025-01-07 00:00:00 filled            ""
2 AAA           2025-01-07 00:00:00                 1 NA                  no_action         "no_target_change"
3 AAA           2025-01-08 00:00:00                 1 NA                  no_action         "no_target_change"
4 AAA           2025-01-09 00:00:00                 1 NA                  no_action         "no_target_change"
5 AAA           2025-01-10 00:00:00                 1 NA                  no_action         "no_target_change"
6 AAA           2025-01-13 00:00:00                 1 NA                  no_action         "no_target_change"
7 AAA           2025-01-14 00:00:00                 1 NA                  no_action         "no_target_change"
8 AAA           2025-01-15 00:00:00                 1 NA                  no_action         "no_target_change"
# ℹ 1 more variable: resulting_position <dbl>
Use tibble::as_tibble(x) for all rows, intent and reasons.
```

</details>

<a id="copied-source"></a>

<details>
<summary><strong>copied-source</strong> · ledgr extracted strategy · 25 / 25 lines</summary>

```r
ledgr_run_strategy(s, "ttr-sma")
```

Result `ledgr_extracted_strategy/list` (visible) · Print return `ledgr_extracted_strategy invisible`

**80 and 120 columns**

```text
ledgr Extracted Strategy
========================

Run ID:              ttr-sma
Kind:                composed_helpers
Preflight tier:      tier_1
Source Hash:         3bb825f7a87f52a1a7ba45d5d947603c959e467df4b6c4f2e8bc2df90b22d81f
Strategy identity:   2dd2452bb189d37db05426a46872e73eac4031a1a46e06b197ee13a32077a0a5
Providers:           no additional bindings
Direct packages:     none
Params Hash:         738a85941dcac1a6ebbc8aa27482e6b921054b449ae904108f8fdbf92dd5cb65
Hash Verified:       TRUE
Trust:               FALSE
Source Available:    TRUE

Stored source:
function (ctx, params)
{
    order_units <- function(qty) as.numeric(qty)
    (function(ctx, params) {
        target <- ctx$flat()
        target[] <- order_units(params$qty)
        target
    })(ctx, params)
}
```

</details>

<a id="copied-equity"></a>

<details>
<summary><strong>copied-equity</strong> · ledgr result equity · 13 / 13 lines</summary>

```r
ledgr_results(bt, "equity")
```

Result `ledgr_result_equity/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_equity invisible`

**80 and 120 columns**

```text
# A tibble: 10 × 6
   ts_utc     equity  cash positions_value running_max drawdown
   <date>      <dbl> <dbl>           <dbl>       <dbl>    <dbl>
 1 2025-01-06   1000  1000               0        1000  0
 2 2025-01-07   1000   900             100        1000  0
 3 2025-01-08   1002   900             102        1002  0
 4 2025-01-09   1004   900             104        1004  0
 5 2025-01-10   1006   900             106        1006  0
 6 2025-01-13   1006   900             106        1006  0
 7 2025-01-14   1006   900             106        1006  0
 8 2025-01-15   1004   900             104        1006 -0.00199
 9 2025-01-16   1002   900             102        1006 -0.00398
10 2025-01-17   1000   900             100        1006 -0.00596
```

</details>

<a id="copied-reconciliation"></a>

<details>
<summary><strong>copied-reconciliation</strong> · ledgr result reconciliation · 16 / 14 lines</summary>

```r
ledgr_results(bt, "reconciliation")
```

Result `ledgr_result_reconciliation/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_reconciliation invisible`

**80 columns**

```text
# A tibble: 10 × 10
   run_id  diagnostic_seq ts_utc     cash_before virtual_final_cash
   <chr>            <int> <date>           <dbl>              <dbl>
 1 ttr-sma              4 2025-01-06        1000                900
 2 ttr-sma              6 2025-01-07         900                900
 3 ttr-sma              8 2025-01-08         900                900
 4 ttr-sma             10 2025-01-09         900                900
 5 ttr-sma             12 2025-01-10         900                900
 6 ttr-sma             14 2025-01-13         900                900
 7 ttr-sma             16 2025-01-14         900                900
 8 ttr-sma             18 2025-01-15         900                900
 9 ttr-sma             20 2025-01-16         900                900
10 ttr-sma             22 2025-01-17         900                900
# ℹ 5 more variables: recorded_final_cash <dbl>, intended_gross_exposure <dbl>,
#   post_risk_gross_exposure <dbl>, actual_gross_exposure <dbl>,
#   exposure_basis <chr>
```

**120 columns**

```text
# A tibble: 10 × 10
   run_id  diagnostic_seq ts_utc     cash_before virtual_final_cash recorded_final_cash intended_gross_exposure
   <chr>            <int> <date>           <dbl>              <dbl>               <dbl>                   <dbl>
 1 ttr-sma              4 2025-01-06        1000                900                 900                     100
 2 ttr-sma              6 2025-01-07         900                900                 900                     100
 3 ttr-sma              8 2025-01-08         900                900                 900                     102
 4 ttr-sma             10 2025-01-09         900                900                 900                     104
 5 ttr-sma             12 2025-01-10         900                900                 900                     106
 6 ttr-sma             14 2025-01-13         900                900                 900                     106
 7 ttr-sma             16 2025-01-14         900                900                 900                     106
 8 ttr-sma             18 2025-01-15         900                900                 900                     104
 9 ttr-sma             20 2025-01-16         900                900                 900                     102
10 ttr-sma             22 2025-01-17         900                900                 900                     100
# ℹ 3 more variables: post_risk_gross_exposure <dbl>, actual_gross_exposure <dbl>, exposure_basis <chr>
```

</details>

<a id="copied-diagnostics"></a>

<details>
<summary><strong>copied-diagnostics</strong> · ledgr result diagnostics · 19 / 17 lines</summary>

```r
ledgr_results(bt, "diagnostics")
```

Result `ledgr_result_diagnostics/ledgr_result_table/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_result_diagnostics invisible`

**80 columns**

```text
# A tibble: 22 × 22
   run_id  diagnostic_seq ts_utc     instrument_id stage     outcome reason_code
   <chr>            <int> <date>     <chr>         <chr>     <chr>   <chr>
 1 ttr-sma              1 2025-01-06 ""            sizing    unavai… "sizing_in…
 2 ttr-sma              2 2025-01-06 "AAA"         decision  record… "decision_…
 3 ttr-sma              3 2025-01-06 "AAA"         execution filled  ""
 4 ttr-sma              4 2025-01-06 ""            reconcil… reconc… "affordabi…
 5 ttr-sma              5 2025-01-07 "AAA"         decision  record… "decision_…
 6 ttr-sma              6 2025-01-07 ""            reconcil… reconc… "affordabi…
 7 ttr-sma              7 2025-01-08 "AAA"         decision  record… "decision_…
 8 ttr-sma              8 2025-01-08 ""            reconcil… reconc… "affordabi…
 9 ttr-sma              9 2025-01-09 "AAA"         decision  record… "decision_…
10 ttr-sma             10 2025-01-09 ""            reconcil… reconc… "affordabi…
# ℹ 12 more rows
# ℹ 15 more variables: reasons <chr>, target <dbl>, quantity <dbl>,
#   price <dbl>, mark_source <chr>, mark_age <int>, decision_ts_utc <dttm>,
#   execution_ts_utc <dttm>, event_seq <int>, target_before_risk <dbl>,
#   target_after_risk <dbl>, position_before <dbl>, position_after <dbl>,
#   feature_identity <list>, detail <list>
```

**120 columns**

```text
# A tibble: 22 × 22
   run_id  diagnostic_seq ts_utc     instrument_id stage   outcome reason_code reasons target quantity price mark_source
   <chr>            <int> <date>     <chr>         <chr>   <chr>   <chr>       <chr>    <dbl>    <dbl> <dbl> <chr>
 1 ttr-sma              1 2025-01-06 ""            sizing  unavai… "sizing_in… "raw_q…     NA       NA    NA ""
 2 ttr-sma              2 2025-01-06 "AAA"         decisi… record… "decision_… "decis…      1        0   100 "current_c…
 3 ttr-sma              3 2025-01-06 "AAA"         execut… filled  ""          ""           1        1   100 ""
 4 ttr-sma              4 2025-01-06 ""            reconc… reconc… "affordabi… "affor…     NA       NA    NA ""
 5 ttr-sma              5 2025-01-07 "AAA"         decisi… record… "decision_… "decis…      1        1   100 "current_c…
 6 ttr-sma              6 2025-01-07 ""            reconc… reconc… "affordabi… "affor…     NA       NA    NA ""
 7 ttr-sma              7 2025-01-08 "AAA"         decisi… record… "decision_… "decis…      1        1   102 "current_c…
 8 ttr-sma              8 2025-01-08 ""            reconc… reconc… "affordabi… "affor…     NA       NA    NA ""
 9 ttr-sma              9 2025-01-09 "AAA"         decisi… record… "decision_… "decis…      1        1   104 "current_c…
10 ttr-sma             10 2025-01-09 ""            reconc… reconc… "affordabi… "affor…     NA       NA    NA ""
# ℹ 12 more rows
# ℹ 10 more variables: mark_age <int>, decision_ts_utc <dttm>, execution_ts_utc <dttm>, event_seq <int>,
#   target_before_risk <dbl>, target_after_risk <dbl>, position_before <dbl>, position_after <dbl>,
#   feature_identity <list>, detail <list>
```

</details>

<a id="copied-runs"></a>

<details>
<summary><strong>copied-runs</strong> · ledgr run list · 24 / 18 lines</summary>

```r
ledgr_run_list(s)
```

Result `ledgr_run_list/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_run_list invisible`

**80 columns**

```text
# ledgr run list
# A tibble: 4 × 10
  run_id                              label tags  status final_equity
  <chr>                               <chr> <chr> <chr>         <dbl>
1 one                                 <NA>  <NA>  DONE           1000
2 ttr-sma                             <NA>  <NA>  DONE           1000
3 chosen                              <NA>  <NA>  DONE           1000
4 wf_dc226ef02192_fold_1_5a4eb389b716 <NA>  <NA>  DONE            988
  total_return complete_performance achieved_end_utc    valuation_state
  <chr>        <lgl>                <dttm>              <chr>
1 +0.0%        TRUE                 2025-01-17 00:00:00 current
2 +0.0%        TRUE                 2025-01-17 00:00:00 current
3 +0.0%        TRUE                 2025-01-17 00:00:00 current
4 -1.2%        TRUE                 2025-01-17 00:00:00 current
  reproducibility_level
  <chr>
1 tier_1
2 tier_1
3 tier_1
4 tier_1

# i 4 runs attempted: 4 done, 0 incomplete, 0 failed.
# i Full identity and telemetry columns remain available on this tibble.
# i Inspect one run with ledgr_run_info(snapshot, run_id).
```

**120 columns**

```text
# ledgr run list
# A tibble: 4 × 10
  run_id                              label tags  status final_equity total_return complete_performance
  <chr>                               <chr> <chr> <chr>         <dbl> <chr>        <lgl>
1 one                                 <NA>  <NA>  DONE           1000 +0.0%        TRUE
2 ttr-sma                             <NA>  <NA>  DONE           1000 +0.0%        TRUE
3 chosen                              <NA>  <NA>  DONE           1000 +0.0%        TRUE
4 wf_dc226ef02192_fold_1_5a4eb389b716 <NA>  <NA>  DONE            988 -1.2%        TRUE
  achieved_end_utc    valuation_state reproducibility_level
  <dttm>              <chr>           <chr>
1 2025-01-17 00:00:00 current         tier_1
2 2025-01-17 00:00:00 current         tier_1
3 2025-01-17 00:00:00 current         tier_1
4 2025-01-17 00:00:00 current         tier_1

# i 4 runs attempted: 4 done, 0 incomplete, 0 failed.
# i Full identity and telemetry columns remain available on this tibble.
# i Inspect one run with ledgr_run_info(snapshot, run_id).
```

</details>

<a id="copied-grid"></a>

<details>
<summary><strong>copied-grid</strong> · ledgr walk forward grid · 4 / 4 lines</summary>

```r
ledgr_walk_forward_grid(s, session_id)
```

Result `ledgr_walk_forward_grid/tbl_df/tbl/data.frame` (visible) · Print return `ledgr_walk_forward_grid invisible`

**80 and 120 columns**

```text
Walk-forward session dc226ef021929df9e027c5245658749e8e62b2ff1b653ea0b523793e18e46845
2 admitted candidates
  one  strategy 738a8594 {qty=1}  features bf35f9e4 {}
  two  strategy d3536f4c {qty=2}  features bf35f9e4 {}
```

</details>

<a id="copied-session"></a>

<details>
<summary><strong>copied-session</strong> · ledgr walk forward results · 18 / 17 lines</summary>

```r
ledgr_walk_forward_open(s, session_id)
```

Result `ledgr_walk_forward_results/list` (visible) · Print return `ledgr_walk_forward_results invisible`

**80 columns**

```text
ledgr walk-forward
==================
Fold selections: 1 from training, 0 reused from an earlier fold, 0 without a candidate.
Health warning: one or more test windows are shorter than 90 calendar days.

Train/test degradation:
# A tibble: 1 × 7
  fold_seq selection_metric train_metric_value test_metric_value metric_diff_abs
     <int> <chr>                         <dbl>             <dbl>           <dbl>
1        1 annualized_retu…               1.12            -0.533           -1.65
# ℹ 2 more variables: warning_flags <chr>, selected_candidate <chr>

Session: dc226ef021929df9e027c5245658749e8e62b2ff1b653ea0b523793e18e46845
Status: DONE
Opening state: carry_test_state
Folds: 1
2 train evaluations attempted: 2 done, 0 incomplete, 0 failed.
1 test runs attempted: 1 done, 0 incomplete, 0 failed.
```

**120 columns**

```text
ledgr walk-forward
==================
Fold selections: 1 from training, 0 reused from an earlier fold, 0 without a candidate.
Health warning: one or more test windows are shorter than 90 calendar days.

Train/test degradation:
# A tibble: 1 × 7
  fold_seq selection_metric  train_metric_value test_metric_value metric_diff_abs warning_flags     selected_candidate
     <int> <chr>                          <dbl>             <dbl>           <dbl> <chr>             <chr>
1        1 annualized_return               1.12            -0.533           -1.65 short_test_window two

Session: dc226ef021929df9e027c5245658749e8e62b2ff1b653ea0b523793e18e46845
Status: DONE
Opening state: carry_test_state
Folds: 1
2 train evaluations attempted: 2 done, 0 incomplete, 0 failed.
1 test runs attempted: 1 done, 0 incomplete, 0 failed.
```

</details>
