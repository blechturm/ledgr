# What happened to my order?

**For visual acceptance.** Start with the two decisions. The proposed displays are text studies, never package results. In the private ZIP compare the Quickstart, Portfolio Targets and Reading a Run proposals with the current versions.

**First priority** Give a complete single row a starting position, a clear outcome and two distinct times when present. Protect reasons at narrow widths. Honour explicit selections. **Next** Make refusals easy to find in a finished run and show readable snapshot dates. **Optional** Align focused reports and pulse labels. Keep sweep and walk-forward semantics and displays.

## Quickstart

### Why did we end with nothing?

At 80 columns both endpoints of the request matter. The current row only shows where we ended. At 48 even the explanation for the refusal is cut off.

**Current at 80 columns**

~~~text
Decision explanation | DEMO_01 | 1 decision | 23 columns
  decision time attempt time outcome reason            target position
  2021-12-14    2021-12-15   no_fill insufficient_cash     10        0
All rows and columns: tibble::as_tibble(x).
~~~

**Proposed**

~~~text
DEMO_01 | No fill
  Reason             Insufficient cash

  Decision (UTC)     2021-12-14
  Attempt (UTC)      2021-12-15

  Position before               0
  Target position              10
  Position after                0
~~~

<details>
<summary>Current at 48 columns</summary>

~~~text
Decision explanation | DEMO_01 | 1 decision |...
  decision time attempt time outcome reason
  2021-12-14    2021-12-15   no_fill insuffic...
  (target, position hidden at this width)
All rows and columns: tibble::as_tibble(x).
~~~

</details>

<details>
<summary>Current at 120 columns</summary>

~~~text
Decision explanation | DEMO_01 | 1 decision | 23 columns
  decision time attempt time outcome reason            target position
  2021-12-14    2021-12-15   no_fill insufficient_cash     10        0
All rows and columns: tibble::as_tibble(x).
~~~

</details>

Use the same compact block at all three widths. ISO dates keep console and history consistent. UTC applies to both times. On daily bars the date identifies a bar, without claiming an exact market opening hour.

### Did the other purchase go through?

**Current at 80 columns**

~~~text
Decision explanation | DEMO_02 | 1 decision | 23 columns
  decision time attempt time outcome reason target position
  2018-01-26    2018-01-29   filled  -          10       10
All rows and columns: tibble::as_tibble(x).
~~~

**Proposed**

~~~text
DEMO_02 | Filled

  Decision (UTC)     2018-01-26
  Execution (UTC)    2018-01-29

  Position before               0
  Target position              10
  Position after               10
~~~

The card establishes the position change. Terms come from the separate fill lookup. Keep its ordinary R output.

~~~text
# A tibble: 1 x 3
  side    qty price
  <chr> <dbl> <chr>
1 BUY      10 65.53
~~~

### Did the run finish despite the refusals?

This is the first print in the lesson. The old label column pushes values far away and the calendar runs past 100 characters. Keep the two warnings and a copyable route to the first refusal. The first refusal in the portfolio concerns a different instrument.

**Current at 80 columns**

~~~text
ledgr Backtest Results
======================

Run ID:                            first_run
Status:                            DONE
Period:                            2018-01-01 to 2022-10-28
Execution Clock:                   bar_native
Opening Cash:                      $10000.00
Final Equity:                      $18764.75
Total Return:                      87.65%
Max Drawdown:                      -7.08%
Closed Trades:                     728
  Cash refusals (insufficient_cash): 16  See ledgr_results(bt, "diagnostics").
    First refusal: ledgr_run_explain(bt, "DEMO_08", "2020-04-22")
Economic events: NOT SUPPLIED - returns may omit distributions
Price basis: UNDECLARED - distribution double counting cannot be ruled out
Sizing coverage (pooled):          N/A
Final actual invested exposure:    98.60%
Sizing intent coverage:            unavailable (raw quantity targets)
Metric Calendar:                   US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)

Use summary(bt) for metrics and evidence
~~~

**Proposed**

~~~text
first_run | DONE   2018-01-01 to 2022-10-28 UTC
16 cash refusals (insufficient_cash)

  Opening cash        $10,000.00
  Final equity        $18,764.75
  Total return            87.65%
  Max drawdown            -7.08%
  Closed trades              728

First refusal
  ledgr_run_explain(bt, "DEMO_08",
                    "2020-04-22")
  Diagnostics    ledgr_results(bt,
                   "diagnostics")

Economic events NOT SUPPLIED
  Returns may omit distributions.
Price basis UNDECLARED
  Distributions could be counted twice.

Execution clock     bar_native
Final invested      98.60% (actual exposure)
Pooled sizing       N/A
Sizing intent unavailable (raw quantities)
Metric calendar     US equity daily (default)
  252 days/year x 1 bar/day = 252 bars/year

Metrics and evidence   summary(bt)
~~~

### Which data did I use?

Typing snapshot is an extra check. Epoch seconds make the date range hard to recognise. Preserve verification scope and connection state.

**Current at 80 columns**

~~~text
ledgr_snapshot
==============
Bars:         12600
Instruments:  10
Date Range:   1514764800 to 1666915200
Database:     <temporary file>
Snapshot ID:  prices
Hash rule:    6 (verified in this process)
Connection:  Closed (opens on-demand)
~~~

**Proposed**

~~~text
prices | Snapshot
  2018-01-01 to 2022-10-28 UTC
  12,600 bars across 10 instruments

  Hash rule 6 verified in this process
  Database     <temporary file>
  Connection   Closed, opens on demand
~~~

## Strategy Basics and Portfolio Targets

### What could the rule see?

Keep named vectors together and the existing target print. The optional pulse print uses Daxis and a plural for one feature. Name the instrument count and align balances without assuming a currency.

~~~text
 DEMO_01  DEMO_02
51.36754 65.21290
 DEMO_01  DEMO_02
52.69903 62.31608
DEMO_01 DEMO_02
      0      10

<ledgr_target> [2 assets]
non-NA: 2/2
DEMO_01 DEMO_02
      0      10
~~~

**Current at 80 columns**

~~~text
ledgr Pulse Snapshot
Timestamp: 2018-01-26T00:00:00Z
Universe:  DEMO_01, DEMO_02
Cash:      10000
Equity:    10000
Positions: 0 nonzero
State:     none
Daxis:     2 instruments
Features:  1 columns
~~~

**Proposed**

~~~text
Pulse | 2018-01-26 00:00:00 UTC
  Universe       DEMO_01, DEMO_02
  Instruments    2
  Feature count  1
  State          None

  Cash             10,000.00
  Equity           10,000.00
  Nonzero holdings         0
~~~

### Did we buy eleven shares?

~~~text
# A tibble: 3 x 4
  Instruction          Held Target Additional
  <chr>               <dbl>  <dbl>      <dbl>
1 Full rebalance          2     15         13
2 Keep DEMO_01            2     11          9
3 Adjust DEMO_02 only     2      8          6
~~~

The earlier table gives desired holdings. The starting two shares explain why the fill is for nine. Keep the fill and account reads separate.

**Current at 80 columns**

~~~text
Decision explanation | DEMO_02 | 1 decision | 23 columns
  decision time attempt time outcome reason target position
  2018-01-26    2018-01-29   filled  -          11       11
All rows and columns: tibble::as_tibble(x).
~~~

**Proposed**

~~~text
DEMO_02 | Filled

  Decision (UTC)     2018-01-26
  Execution (UTC)    2018-01-29

  Position before               2
  Target position              11
  Position after               11
~~~

~~~text
# A tibble: 2 x 4
  instrument_id side    qty price
  <chr>         <chr> <dbl> <dbl>
1 DEMO_02       BUY       9  65.5
2 DEMO_03       SELL      5  64.1
# A tibble: 2 x 3
  ts_utc      cash equity
  <date>     <dbl>  <dbl>
1 2018-01-26 1000   1967.
2 2018-01-29  731.  1970.
~~~

## Reading a Run

### Which decisions failed?

Keep one row per decision. Target is after risk and Held is the resulting position. Keep the route to all fields on histories, once. For a single decision teach the route in help and the article instead of repeating it.

**Current at 80 columns**

~~~text
Decision explanation | DEMO_01 | 2 decisions | 23 columns
  decision time attempt time outcome reason            target position
  2021-12-14    2021-12-15   no_fill insufficient_cash     10        0
  2021-12-15    2021-12-16   no_fill insufficient_cash     10        0
All rows and columns: tibble::as_tibble(x).
~~~

**Proposed**

~~~text
DEMO_01 | 2 decisions (UTC)

   Decision    Attempt Outcome Target Held            Reason
 2021-12-14 2021-12-15 No fill     10    0 Insufficient cash
 2021-12-15 2021-12-16 No fill     10    0 Insufficient cash
All rows and fields   tibble::as_tibble(x)
~~~

**Current at 48 columns**

~~~text
Decision explanation | DEMO_01 | 2 decisions ...
  decision time attempt time outcome reason
  2021-12-14    2021-12-15   no_fill insuffic...
  2021-12-15    2021-12-16   no_fill insuffic...
  (target, position hidden at this width)
All rows and columns: tibble::as_tibble(x).
~~~

**Proposed**

~~~text
DEMO_01 | 2 decisions (UTC)

   Decision    Attempt Outcome Target Held
 2021-12-14 2021-12-15 No fill     10    0
 2021-12-15 2021-12-16 No fill     10    0
Reason Insufficient cash
All rows and fields   tibble::as_tibble(x)
~~~

### What if I asked for just four columns?

Avoid relabelling a selection. Use the actual field names, in order. At narrow widths allow the usual table continuation. Never infer a decision from a partial schema.

**Current at 80 columns**

~~~text
Decision explanation | 1 decision | 4 columns
  quantity target_before_risk target position
         0                 10     10        0
All rows and columns: tibble::as_tibble(x).
~~~

**Proposed**

~~~text
 quantity target_before_risk target_after_risk resulting_position
        0                 10                10                  0
~~~

**Current at 80 columns**

~~~text
Decision explanation | 1 decision | 1 columns
  reason
  insufficient_cash
All rows and columns: tibble::as_tibble(x).
~~~

**Proposed**

~~~text
  execution_reason
 insufficient_cash
~~~

**Current at 80 columns**

~~~text
Decision explanation | 0 decisions | 23 columns
All rows and columns: tibble::as_tibble(x).
~~~

**Proposed**

~~~text
No decisions in this result.
Fields   names(x)
~~~

### How much history am I seeing?

Keep the outcome tally over the entire history, first eight rows and remaining count. A dash means no recorded attempt. Check the first held position separately.

<details>
<summary>Current at 120 columns</summary>

~~~text
Decision explanation | DEMO_02 | 1260 decisions | 23 columns
Outcomes: 1099 no_action, 158 filled, 3 no_fill.
  decision time attempt time outcome   reason           target position
  2018-01-01    -            no_action no_target_change      0        0
  2018-01-02    -            no_action no_target_change      0        0
  2018-01-03    -            no_action no_target_change      0        0
  2018-01-04    -            no_action no_target_change      0        0
  2018-01-05    -            no_action no_target_change      0        0
  2018-01-08    -            no_action no_target_change      0        0
  2018-01-09    -            no_action no_target_change      0        0
  2018-01-10    -            no_action no_target_change      0        0
1252 more decisions. All rows and columns: tibble::as_tibble(x).
~~~

</details>

**Proposed**

~~~text
DEMO_02 | 1260 decisions (UTC)
1099 no action, 158 filled, 3 no fill

   Decision Attempt   Outcome Target Held           Reason
 2018-01-01       - No action      0    0 Target unchanged
 2018-01-02       - No action      0    0 Target unchanged
 2018-01-03       - No action      0    0 Target unchanged
 2018-01-04       - No action      0    0 Target unchanged
 2018-01-05       - No action      0    0 Target unchanged
 2018-01-08       - No action      0    0 Target unchanged
 2018-01-09       - No action      0    0 Target unchanged
 2018-01-10       - No action      0    0 Target unchanged
1252 more decisions
All rows and fields   tibble::as_tibble(x)
~~~

**Current at 80 columns**

~~~text
Decision explanation | DEMO_02 | 1 decision | 23 columns
  decision time attempt time outcome   reason           target position
  2018-01-29    -            no_action no_target_change     10       10
All rows and columns: tibble::as_tibble(x).
~~~

**Proposed**

~~~text
DEMO_02 | No action
  Reason             Target unchanged

  Decision (UTC)     2018-01-29

  Position before              10
  Target position              10
  Position after               10
~~~

### Does the result cover the requested period?

Make the full report opening match the overview. Preserve the performance, trade, exposure, execution, sizing, completion and action detail verbatim below it.

<details>
<summary>Current at 80 columns</summary>

~~~text
ledgr Backtest Summary: first_run
Status: DONE
Window: 2018-01-01 to 2022-10-28 UTC, as requested
Total Return: 87.65% (requested window)
Cash refusals (insufficient_cash): 16  See ledgr_results(bt, "diagnostics").
Economic events: NOT SUPPLIED - returns may omit distributions

First cash refusal: ledgr_run_explain(bt, "DEMO_08", "2020-04-22")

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
  Steps govern the sizing verbs; raw and risk targets stay literal.

Completion Evidence:
  Status:           DONE
  Requested Window: 2018-01-01T00:00:00Z to 2022-10-28T00:00:00Z
  Achieved Window:  2018-01-01T00:00:00Z to 2022-10-28T00:00:00Z
  Last Fully Valued: 2022-10-28T00:00:00Z
  Last Executed:    2022-10-27T00:00:00Z
  Performance:       complete
  Affected IDs:      none recorded

Corporate-Action Evidence:
Price basis: UNDECLARED - distribution double counting cannot be ruled out
  Full policy record: summary(bt, what = "actions")
~~~

</details>

**Proposed opening only**

~~~text
first_run | DONE   2018-01-01 to 2022-10-28 UTC
Return for requested window   87.65%
16 cash refusals (insufficient_cash)
First refusal
  ledgr_run_explain(bt, "DEMO_08",
                    "2020-04-22")
  Diagnostics    ledgr_results(bt,
                   "diagnostics")

Economic events NOT SUPPLIED
  Returns may omit distributions.
~~~

In the focused read, align requested and achieved dates. Keep the last execution separate from the last valuation.

**Current at 80 columns**

~~~text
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
    First refusal: ledgr_run_explain(bt, "DEMO_08", "2020-04-22")
  Affected Exposure: unknown
  Exposure Basis:    unknown
~~~

**Proposed**

~~~text
DONE | Complete performance
16 cash refusals (insufficient_cash)

UTC            From          Through
  Requested    2018-01-01    2022-10-28
  Achieved     2018-01-01    2022-10-28
  Last fully valued          2022-10-28
  Last executed              2022-10-27

Stop reason           None
Affected IDs          None recorded
Affected exposure     Unknown
Exposure basis        Unknown

First refusal
  ledgr_run_explain(bt, "DEMO_08",
                    "2020-04-22")
  Diagnostics    ledgr_results(bt,
                   "diagnostics")
~~~

### What can the figures tell me?

The actions read starts as a list. A short interpretation before the same record would make missing inputs harder to confuse with zero events.

<details>
<summary>Current at 80 columns</summary>

~~~text
$corporate_action_fidelity
[1] "not_supplied"

$facts_supplied
[1] FALSE

$price_basis
[1] "undeclared"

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
# A tibble: 0 x 16
# i 16 variables: ts_utc <dttm>, instrument_id <chr>, source <chr>,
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
~~~

</details>

**Optional introduction before the unchanged list**

~~~text
Economic events NOT SUPPLIED
  Returns may omit distributions.
Price basis UNDECLARED
  Distributions could be counted twice.
~~~

Raw share targets have no sizing intent coverage in this run. Group the unavailable measures together. Keep the actual exposure separate.

<details>
<summary>Current at 80 columns</summary>

~~~text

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
~~~

</details>

**Proposed**

~~~text
Sizing | Intent unavailable on 1,260 decisions
  Final actual invested exposure    98.60%
  At the final valued pulse

Accepted decision mark | USD
  Evidenced decisions (may overlap)  0
  No sizing instruction              0
  Rounded to zero                    0

Coverage weighted by priced sizing exposure
  Pooled, minimum and last          N/A
Cross-decision sums (neither exposure nor P&L)
  Requested, post-guard before floor,
  rounded and rounding difference    NA
~~~

**Current at 80 columns**

~~~text
Valuation: not applicable (dense run without a valuation policy)
~~~

**Keep the explicit reason**

~~~text
Valuation: not applicable (dense run without a valuation policy)
~~~

## When a decision has no ordinary fill

### Did risk prevent this purchase?

The 25% cap reduced the request. The smaller target filled in full. Show both targets only when different. A subsequent unchanged fractional holding still needs that distinction.

**Current at 80 columns**

~~~text
Decision explanation | AAA | 1 decision | 23 columns
  decision time       attempt time        outcome reason target position
  2025-01-06 21:00:00 2025-01-07 14:30:05 filled  -         2.5      2.5
All rows and columns: tibble::as_tibble(x).
~~~

**Proposed**

~~~text
AAA | Filled

  Decision (UTC)     2025-01-06 21:00:00
  Execution (UTC)    2025-01-07 14:30:05

  Position before               0
  Strategy target               5
  After risk checks           2.5
  Position after              2.5
~~~

**Current at 80 columns**

~~~text
Decision explanation | BBB | 1 decision | 23 columns
  decision time    attempt time outcome   reason             target position
  2025-01-07 21:00 -            no_action no_target_change 0.833333 0.833333
All rows and columns: tibble::as_tibble(x).
~~~

**Proposed**

~~~text
BBB | No action
  Reason             Target unchanged

  Decision (UTC)     2025-01-07 21:00:00

  Position before      0.83333333
  Strategy target               5
  After risk checks    0.83333333
  Position after       0.83333333
~~~

### Did both legs execute?

Same decision, two instruments and only one purchase. This is a partially completed rebalance. Neither row supplies evidence of a partial order fill. Keep seconds even when only the attempt needs them.

**Current at 80 columns**

~~~text
Decision explanation | AAA | 1 decision | 23 columns
  decision time       attempt time        outcome reason target position
  2025-01-06 21:00:00 2025-01-07 14:30:05 filled  -           5        5
All rows and columns: tibble::as_tibble(x).
~~~

**Proposed**

~~~text
AAA | Filled

  Decision (UTC)     2025-01-06 21:00:00
  Execution (UTC)    2025-01-07 14:30:05

  Position before               0
  Target position               5
  Position after                5
~~~

**Current at 80 columns**

~~~text
Decision explanation | BBB | 1 decision | 23 columns
  decision time       attempt time        outcome reason            target
  2025-01-06 21:00:00 2025-01-07 14:30:05 no_fill insufficient_cash      5
  (position hidden at this width)
All rows and columns: tibble::as_tibble(x).
~~~

**Proposed**

~~~text
BBB | No fill
  Reason             Insufficient cash

  Decision (UTC)     2025-01-06 21:00:00
  Attempt (UTC)      2025-01-07 14:30:05

  Position before               0
  Target position               5
  Position after                0
~~~

### Was there a next open?

On the last pulse the clock ran out. Distinguish an absent attempt from a cash refusal. A long instrument ID should wrap intact.

**Current at 48 columns**

~~~text
Decision explanation | BBB | 1 decision | 23 ...
  decision time    attempt time outcome reason
  2025-01-09 21:00 -            no_fill final...
  (target, position hidden at this width)
All rows and columns: tibble::as_tibble(x).
~~~

**Proposed**

~~~text
BBB | No fill
  Reason             Final pulse, no execution

  Decision (UTC)     2025-01-09 21:00:00
  Attempt            None recorded

  Position before               0
  Target position               5
  Position after                0
~~~

**Current at 48 columns**

~~~text
Decision explanation | REGIONAL_INCOME_FUND_I...
  decision time    outcome   reason
  2025-01-06 21:00 no_action no_ta...
  (attempt time, target, position hidden at this
  width)
All rows and columns: tibble::as_tibble(x).
~~~

**Proposed**

~~~text
REGIONAL_INCOME_FUND_INSTITUTIONAL
_ACCUMULATION_CLASS_A
No action
  Reason             Target unchanged

  Decision (UTC)     2025-01-06 21:00:00

  Position before               0
  Target position               0
  Position after                0
~~~

**Current at 80 columns**

~~~text
Decision explanation | BBB | 4 decisions | 23 columns
  decision time       attempt time        outcome reason
  2025-01-06 21:00:00 2025-01-07 14:30:05 no_fill insufficient_cash
  2025-01-07 21:00:00 2025-01-08 14:30:05 no_fill insufficient_cash
  2025-01-08 21:00:00 2025-01-09 14:30:05 no_fill insufficient_cash
  2025-01-09 21:00:00 -                   no_fill final_pulse_no_execution
  (target, position hidden at this width)
All rows and columns: tibble::as_tibble(x).
~~~

**Proposed**

~~~text
BBB | 4 decisions (UTC)

            Decision             Attempt Outcome Target Held
 2025-01-06 21:00:00 2025-01-07 14:30:05 No fill      5    0
 2025-01-07 21:00:00 2025-01-08 14:30:05 No fill      5    0
 2025-01-08 21:00:00 2025-01-09 14:30:05 No fill      5    0
 2025-01-09 21:00:00                   - No fill      5    0
Row 1 Insufficient cash
Row 2 Insufficient cash
Row 3 Insufficient cash
Row 4 Final pulse, no execution
All rows and fields   tibble::as_tibble(x)
~~~

## When a result needs a warning

A valuation stop limits what the return measures. A freeze lets the run continue under an assumption. Lead with the distinction before any return, keeping the remaining evidence and existing warnings in full.

<details>
<summary>Current at 80 columns</summary>

~~~text
ledgr Backtest Results
======================

Run ID:                            refuse
Status:                            INCOMPLETE (valuation_horizon_exhausted)
Completion Evidence:               summary(bt, what = "completion")
Period:                            2025-01-06T21:00:00Z to 2025-01-07T21:00:00Z
Execution Clock:                   declared_sessions
Opening Cash:                      $100.00
Final Equity:                      $124.00
Total Return (achieved prefix):    3.33%
Max Drawdown (achieved prefix):    0.00%
Closed Trades:                     0
  Cash refusals (insufficient_cash): 0
Economic events: NOT SUPPLIED - returns may omit distributions
Price basis: split_adjusted (declared)
Valuation: STOPPED - 1 holding without a permissible mark at 2025-01-08T21:00:00Z (AAA)
Point in time: fixed basket; valuation stale-mark horizon 0 sessions (declared); assumption-backed facts: sessions (knowledge assumed effective)
History policy: price carry 5 sessions (default); output carry off (default); segment limit 4 per fact, at least 16 (default)
Sizing coverage (pooled):          N/A
Final actual invested exposure:    19.35%
Sizing intent coverage:            unavailable (raw quantity targets)
Metric Calendar:                   US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)

Use summary(bt) for metrics and evidence
~~~

</details>

**Proposed opening**

~~~text
refuse | INCOMPLETE
  valuation_horizon_exhausted
  AAA has no permissible mark
  2025-01-08 21:00:00 UTC

Achieved prefix only
  2025-01-06 21:00:00 UTC through
  2025-01-07 21:00:00 UTC
  Return 3.33%       Max drawdown 0.00%
  summary(bt, what = "completion")
~~~

<details>
<summary>Current at 80 columns</summary>

~~~text
Completion Evidence:
  Status:           INCOMPLETE
  Requested Window: 2025-01-06T21:00:00Z to 2025-01-09T21:00:00Z
  Achieved Window:  2025-01-06T21:00:00Z to 2025-01-07T21:00:00Z
  Stop Reason:      valuation_horizon_exhausted
  Last Fully Valued: 2025-01-07T21:00:00Z
  Last Executed:    unknown
  Performance:       incomplete
  Affected IDs:      AAA

  Cash refusals (insufficient_cash): 0
  Affected Exposure: 24
  Exposure Basis:    last_accepted_close_gross
~~~

</details>

**Proposed**

~~~text
INCOMPLETE | valuation_horizon_exhausted
UTC | 2025-01-06 21:00:00 start
  Requested end       2025-01-09 21:00:00
  Achieved end        2025-01-07 21:00:00
  Last fully valued   2025-01-07 21:00:00
  Last executed       Unknown

  Affected ID         AAA
  Exposure            24
  Basis               last_accepted_close_gross
  Cash refusals       0 (insufficient_cash)
  Performance         Incomplete
~~~

<details>
<summary>Current at 80 columns</summary>

~~~text
ledgr Backtest Results
======================

WARNING: this result relies on declared valuation or terminal assumptions.
  Frozen valuation: 1 holding carried at the last close beyond max_sessions = 0 for 1 instrument-session (exhausted = "freeze", the default).

Run ID:                            freeze
Status:                            DONE
Period:                            2025-01-06T21:00:00Z to 2025-01-09T21:00:00Z
Execution Clock:                   declared_sessions
Opening Cash:                      $100.00
Final Equity:                      $132.00
Total Return:                      10.00%
Max Drawdown:                      0.00%
Closed Trades:                     0
  Cash refusals (insufficient_cash): 0
Economic events: NOT SUPPLIED - returns may omit distributions
Price basis: split_adjusted (declared)
Valuation: FROZEN - 1 holding frozen (longest 1 session, max 24 or 19.35% of equity)
Point in time: fixed basket; valuation stale-mark horizon 0 sessions (declared); assumption-backed facts: sessions (knowledge assumed effective)
History policy: price carry 5 sessions (default); output carry off (default); segment limit 4 per fact, at least 16 (default)
Sizing coverage (pooled):          N/A
Final actual invested exposure:    24.24%
Sizing intent coverage:            unavailable (raw quantity targets)
Metric Calendar:                   US equity daily (default) (252 days/year * 1 bars/day = 252 bars/year)

Use summary(bt) for metrics and evidence
~~~

</details>

**Proposed opening, retain warning verbatim**

~~~text
WARNING | freeze completed with assumptions
WARNING: this result relies on declared valuation or terminal assumptions.
  Frozen valuation: 1 holding carried at the last close beyond max_sessions = 0 for 1 instrument-session (exhausted = "freeze", the default).
DONE | Check frozen marks before interpreting
  summary(bt, what = "valuation")
~~~

<details>
<summary>Current at 80 columns</summary>

~~~text

Valuation Evidence:
Valuation: FROZEN - 1 holding frozen (longest 1 session, max 24 or 19.35% of equity)
  Universe:                    fixed basket
  Assumption-backed facts:     sessions (knowledge assumed effective)
  Stale-mark horizon:          0 sessions (declared)
  Exhausted marks:             freeze
  Stale instrument-sessions:   0
  Frozen instrument-sessions:  1
  Longest freeze:              1 session
  Max frozen value:            24
  Max frozen weight:           19.35%
  Frozen at end:               0 holdings, 0 (0.00% of equity)
  Return if frozen worthless:  not applicable

History Policy:
  Price carry:                 5 sessions (default)
  Output carry:                off (default)
  Segment limit:               4 per fact, at least 16 (default)
~~~

</details>

**Proposed opening before the same policy detail**

~~~text
FROZEN | 1 holding for 1 session
  Peak frozen value    24 (19.35% of equity)
  At end                0 (0.00% of equity)
~~~

## Research controls

Is this a ranking, or just table order? Keep the sweep ordering warning, attempted population and explicit review criterion. In walk-forward the fold scores already sit together. Keep the failed training count, state policy, short-window warning and evidence routes. The long session ID can wrap in narrow consoles. No substantive redesign proposed.

<details>
<summary>Current sweep</summary>

~~~text
# ledgr sweep -- sweep_17afbb88a10a24a9
# i 3 candidates attempted: 3 done, 0 incomplete, 0 failed.
# i Rows are printed in their current table order; rank or arrange explicitly
#   before selecting candidates.
# A tibble: 3 x 12
  fast_n   qty threshold candidate_id status sharpe_ratio total_return
   <int> <dbl>     <dbl> <chr>        <chr>         <dbl> <chr>
1      4     5         0 ca59cfea     DONE          0.940 +0.4%
2      5     5         0 cb239006     DONE          0.546 +0.2%
3      6     5         0 c22b6283     DONE          0.851 +0.4%
# i 5 more variables: max_drawdown <chr>, n_trades <int>, slow_n <int>,
#   candidate_row <int>, execution_seed <int>

# i Retention returns: none.
# i Retention trades: none.
# i Snapshot hash:
#   1fcf398bd5a3cee997cdf0d00037b4e55bb29997c5b14b5e5d91fc8175ccd99b.
# i Cost model hash:
#   682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681.
# i Metric context hash:
#   1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40.
# i Quantity steps: whole units (default).
# i Steps govern the sizing verbs; raw and risk targets stay literal.
# i Saved artifact: not saved.
# i Review before saving or sharing. Private strategy source, signals, reachable
#   helpers, settings and literals travel with the file.
# i Hidden columns (38): completion_evidence_available, completion_status,
#   requested_start_utc, requested_end_utc, achieved_start_utc,
#   achieved_end_utc, stop_reason, last_fully_valued_ts_utc,
#   last_executed_ts_utc, complete_performance, affected_instrument_ids,
#   affected_exposure, affected_exposure_ts_utc, affected_exposure_basis,
#   assumptions_available, valuation_state, frozen_instrument_sessions,
#   max_frozen_equity_weight, frozen_at_end_value, assumed_terminal_outcomes,
#   final_equity, annualized_return, volatility, win_rate, avg_trade,
#   time_in_market, error_class, error_msg, params, feature_params, warnings,
#   diagnostics, feature_fingerprints, risk_chain_hash, provenance, t_engine,
#   t_results, t_fills_extract
~~~

</details>

<details>
<summary>Proposed | keep</summary>

~~~text
# ledgr sweep -- sweep_17afbb88a10a24a9
# i 3 candidates attempted: 3 done, 0 incomplete, 0 failed.
# i Rows are printed in their current table order; rank or arrange explicitly
#   before selecting candidates.
# A tibble: 3 x 12
  fast_n   qty threshold candidate_id status sharpe_ratio total_return
   <int> <dbl>     <dbl> <chr>        <chr>         <dbl> <chr>
1      4     5         0 ca59cfea     DONE          0.940 +0.4%
2      5     5         0 cb239006     DONE          0.546 +0.2%
3      6     5         0 c22b6283     DONE          0.851 +0.4%
# i 5 more variables: max_drawdown <chr>, n_trades <int>, slow_n <int>,
#   candidate_row <int>, execution_seed <int>

# i Retention returns: none.
# i Retention trades: none.
# i Snapshot hash:
#   1fcf398bd5a3cee997cdf0d00037b4e55bb29997c5b14b5e5d91fc8175ccd99b.
# i Cost model hash:
#   682084b5d87014fd590c8fed8fe1a645706fc353d72369f527756c5642d58681.
# i Metric context hash:
#   1f35c348dec265936ae19ca828de4d9069b4079e3803f6367e9c1dd3d1cfbc40.
# i Quantity steps: whole units (default).
# i Steps govern the sizing verbs; raw and risk targets stay literal.
# i Saved artifact: not saved.
# i Review before saving or sharing. Private strategy source, signals, reachable
#   helpers, settings and literals travel with the file.
# i Hidden columns (38): completion_evidence_available, completion_status,
#   requested_start_utc, requested_end_utc, achieved_start_utc,
#   achieved_end_utc, stop_reason, last_fully_valued_ts_utc,
#   last_executed_ts_utc, complete_performance, affected_instrument_ids,
#   affected_exposure, affected_exposure_ts_utc, affected_exposure_basis,
#   assumptions_available, valuation_state, frozen_instrument_sessions,
#   max_frozen_equity_weight, frozen_at_end_value, assumed_terminal_outcomes,
#   final_equity, annualized_return, volatility, win_rate, avg_trade,
#   time_in_market, error_class, error_msg, params, feature_params, warnings,
#   diagnostics, feature_fingerprints, risk_chain_hash, provenance, t_engine,
#   t_results, t_fills_extract
~~~

</details>

<details>
<summary>Current review1</summary>

~~~text
# ledgr sweep review
# i rank_by: desc(sharpe_ratio)
# i top rows: 1
# i 3 candidates attempted: 3 done, 0 incomplete, 0 failed.

Top candidates:
# A tibble: 1 x 34
   rank   qty threshold fast_n candidate_id status total_return sharpe_ratio
  <int> <dbl>     <dbl>  <int> <chr>        <chr>  <chr>               <dbl>
1     1     5         0      4 ca59cfea     DONE   +0.4%               0.940
# i 26 more variables: max_drawdown <chr>, n_trades <int>, slow_n <int>,
#   candidate_row <int>, final_equity <dbl>,
#   completion_evidence_available <lgl>, completion_status <chr>,
#   requested_start_utc <dttm>, requested_end_utc <dttm>,
#   achieved_start_utc <dttm>, achieved_end_utc <dttm>, stop_reason <chr>,
#   last_fully_valued_ts_utc <dttm>, last_executed_ts_utc <dttm>,
#   complete_performance <lgl>, affected_instrument_ids <list>, ...

Issue rows: none.
~~~

</details>

<details>
<summary>Proposed | keep</summary>

~~~text
# ledgr sweep review
# i rank_by: desc(sharpe_ratio)
# i top rows: 1
# i 3 candidates attempted: 3 done, 0 incomplete, 0 failed.

Top candidates:
# A tibble: 1 x 34
   rank   qty threshold fast_n candidate_id status total_return sharpe_ratio
  <int> <dbl>     <dbl>  <int> <chr>        <chr>  <chr>               <dbl>
1     1     5         0      4 ca59cfea     DONE   +0.4%               0.940
# i 26 more variables: max_drawdown <chr>, n_trades <int>, slow_n <int>,
#   candidate_row <int>, final_equity <dbl>,
#   completion_evidence_available <lgl>, completion_status <chr>,
#   requested_start_utc <dttm>, requested_end_utc <dttm>,
#   achieved_start_utc <dttm>, achieved_end_utc <dttm>, stop_reason <chr>,
#   last_fully_valued_ts_utc <dttm>, last_executed_ts_utc <dttm>,
#   complete_performance <lgl>, affected_instrument_ids <list>, ...

Issue rows: none.
~~~

</details>

<details>
<summary>Current walk</summary>

~~~text
ledgr walk-forward
==================
Session: 5d5dd494c680b8ff3de013fe2590e798d734dbeb993e3bc3814d51fd3b0220d5
Status: DONE
Selection metric: sharpe_ratio, chosen on each fold's training window
Opening state: carry_test_state
Folds: 2
Fold selections: 2 from training, 0 from a previous fold, 0 without a candidate.
8 train evaluations attempted: 4 done, 0 incomplete, 4 failed.
2 test runs attempted: 2 done, 0 incomplete, 0 failed.
Health warning: one or more test windows are shorter than 90 calendar days.

Folds (sharpe_ratio on training and test):
  fold status source   train    test selected
     1 DONE   train   3.7717 -1.1401 c7eec6b1
     2 DONE   train  -0.5556 -0.0312 c5e42348
All folds and full labels: x$degradation; fold records: x$folds; every candidate
per fold, including reused selections: x$candidate_comparison.
~~~

</details>

<details>
<summary>Proposed | keep</summary>

~~~text
ledgr walk-forward
==================
Session: 5d5dd494c680b8ff3de013fe2590e798d734dbeb993e3bc3814d51fd3b0220d5
Status: DONE
Selection metric: sharpe_ratio, chosen on each fold's training window
Opening state: carry_test_state
Folds: 2
Fold selections: 2 from training, 0 from a previous fold, 0 without a candidate.
8 train evaluations attempted: 4 done, 0 incomplete, 4 failed.
2 test runs attempted: 2 done, 0 incomplete, 0 failed.
Health warning: one or more test windows are shorter than 90 calendar days.

Folds (sharpe_ratio on training and test):
  fold status source   train    test selected
     1 DONE   train   3.7717 -1.1401 c7eec6b1
     2 DONE   train  -0.5556 -0.0312 c5e42348
All folds and full labels: x$degradation; fold records: x$folds; every candidate
per fold, including reused selections: x$candidate_comparison.
~~~

</details>

## Evidence and handoff

Private ledgr 0.3.0 at 3c64111e, Windows R 4.6.1. Rterm --ess and Rscript --vanilla, colour off, ASCII, widths 48, 80 and 120. Same prints except the generated sweep ID. Only trailing spaces and the temporary database path normalised. Saved summary and decision print identically after closure. Snapshot and pulse are extra inspections. The gap example follows the round-three inspection gallery. The two-leg case adds seconds and a binding cap.

Use [capture.R](capture.R) in a fresh scratch directory with drafts set to the absolute WS12 draft path in both sessions. Then source [render.R](render.R) there. It writes the comparison and, with a scratch vignettes folder, three labelled copies for targeted pkgdown rendering. The cards and histories use returned rows. The larger headings and reports are fixture-specific copy set against the captured text. The local ZIP includes all six plain transcripts. There is no printer registration or change to a reader.

Release lead | first assess print.ledgr_run_explanation in R/availability-results.R. Keep its exact schema test, selected order, multi-instrument IDs, UTC times, counts and full-data discovery. Map quantity, target_before_risk, target_after_risk and resulting_position separately. Use the existing time, width and wrapping conventions. Keep unknown values explicit. No price, fee, inferred fill quantity or new database read. Check the unconditional conversion route against WS119 and the inspection contract before moving it.

Secondary surfaces are print.ledgr_backtest and its summary in R/backtest-results.R, completion in R/availability-results.R, valuation and sizing in R/valuation-summary.R and R/sizing-evidence.R, actions via list dispatch, snapshot and pulse in R/snapshot.R and R/pulse-snapshot.R. Preserve the full report and all qualifications. Leave target, sweep, review and walk-forward methods alone. Recheck the four opening articles and Experiment Store after any approved implementation. Await visual acceptance before proposing production work.
