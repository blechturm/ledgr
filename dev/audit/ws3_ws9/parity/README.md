# Parity port, dense lane

Role: preparation record, 2026-12-28. The first of three parity ports
([readiness](../parity_readiness.md), section 1). It runs the recorded
dense-lane recipes on the installed release build `4bbd890d` and lists every
difference from the recorded oracle (`cbf25359`). It is a listing. It gates
nothing and accepts nothing; the attributions below are proposals. The
recorded lane, its oracle and its recipes are untouched.

Follows the maintainer's rule for the historical anchors: keep the record,
repair the recipe enough to run, compare what still applies, list every
difference, attribute each to its owner, refuse what is unexplained. Dense
execution mode is not restored.

## 1. What ran

All nine cases run, with one repair to one recipe.

| Case | Fills, oracle | Fills, this build | Final equity, oracle | Final equity, this build |
| --- | ---: | ---: | --- | --- |
| Historical start, dense | 121 | 121 | 10000030.20245792 | 10000030.202457909 |
| Historical start, facts | 121 | 121 | 10000030.20245792 | 10000030.202457909 |
| Transition | 109 | 109 | 10000016.978217633 | 10000016.978217619 |
| Positive return | 155 | 155 | 10000032.806075281 | 10000032.806075213 |
| Mean reversion | 119 | 119 | 10000033.650462724 | 10000033.650462802 |
| Recursive EMA | 288 | 288 | 10000025.325960129 | 10000025.325960059 |
| Historical late, dense | 87 | **89** | 10000000.350560447 | 10000018.824913966 |
| Historical late, facts | 89 | 89 | 10000018.824913951 | 10000018.824913966 |
| Cost and final pulse | 1 | 1 | 10005.974749999999 | 10005.974749999999 |

**The repair.** The recorded historical strategy is built by a factory and
reads its two feature names from the factory's frame. Strategy admission
refuses that (`ledgr_strategy_tier3`, captured user data), so the four
historical cases stop before running. The port uses the same body with the
two names written out. Run with `recorded` as a fourth argument to see the
refusal.

## 2. Every kind of difference

| # | Observed | Cases | Proposed class | Proposed owner | Evidence here |
| --- | --- | --- | --- | --- | --- |
| 1 | Prices of fills, trades, ledger rows and decisions differ in the last digits | All nine | Accepted numerical change | Exact prices, Cut 44 | Shown: every price column in a row-aligned comparison (33) is equal once this build's prices are rounded to eight decimals |
| 2 | Cash, positions value, equity, realized and unrealized P&L differ, by at most 9e-8 on an equity of 1e7 | Eight (cost case: unrealized P&L only) | Accepted numerical change, following from 1 | Cut 44 | Supported, **not proven**: realized P&L per one-unit trade differs by at most 9.8e-9, inside the 1e-8 that two rounded prices allow |
| 3 | The final-bar warning is gone; a `final_pulse_no_execution` row stands in its place | Positive return (2 and 2), mean reversion (2 and 2), cost (1 and 1) | Changed execution rule | Cut 6, decision 4 | Shown: counts match warning for row |
| 4 | Seven arms had no diagnostic rows and now have them | The seven arms without facts | Changed execution rule: one path, one context | Cut 6, decisions 1 to 3 | Shown |
| 5 | The late-start dense arm makes 89 fills, not 87 | Historical late, dense | Changed execution rule | Cut 6, decision 2 (one prepared substrate), my reading | Shown: against the facts arm's oracle its fills are equal in instrument, side, quantity, action and recording pulse. The oracle itself recorded the two arms diverging there (first fill 25 February against 12 February) |
| 6 | One `sizing` row, `sizing_intent_unavailable`, per run | All nine | Intended representation change | Sizing evidence; **cut to confirm** | Listed only |
| 7 | Ledger rows are typed columns, no `meta_json` | All | Intended representation change | Cut 11, schema 125 | Listed |
| 8 | `run_id` is the first column of fills and trades | All | Intended representation change | Cut 58 | Listed |
| 9 | Diagnostics carry native `detail` and `feature_identity`, no JSON text | Facts arms | Intended representation change | Diagnostic codec 3 | Listed |
| 10 | No `strategy_state` table | All | Intended representation change | Resume retired; the table was removed | Listed |
| 11 | Equity has `running_max` and `drawdown`, and no P&L columns | All | The port's own choice | The port reads the public equity reader; the oracle read the stored table | - |

What agrees: in the two facts arms every instrument decision matches the
oracle by time and instrument, none only on one side, and every shared
column is equal except the price of row 1. The two historical dense arms
now match the facts arms' oracle decisions the same way. In the eight cases
with equal fill counts, instrument, side, quantity and action are equal fill
for fill.

## 3. Unexplained

Nothing found contradicts an accepted change. Two rows are not yet proven
rather than explained:

- **Row 2.** The derived values are attributed to exact prices by their size
  and by the per-trade bound. Other accepted last-digit changes could also
  contribute (fee split, Cut 28; these recipes charge no fee except the cost
  case). A replay of the oracle's cash from this build's prices would settle it.
- **Row 6.** The owning cut of the sizing row was not looked up.

Not compared: `runs`, `run_provenance` and `run_completion`. They are
identity and representation, and the port reads public readers only.

## 4. What this is not

- Not on the retained product. Repeat after integration; the list above is
  the starting accepted-differences list for this anchor, not the final one.
- Not the oracle's own check. Its six corruption detectors are not ported.
- Not timing evidence.
- The pin-outcomes runner and the private worker are still to port.

## 5. Reproduce

```
Rscript --vanilla dev/audit/ws3_ws9/parity/dense_port.R <ledgr library> <repository root> <out dir> [recorded]
```

Under a minute, serial, disposable stores. Files, for build `4bbd890d`:
[runs](dense_port_4bbd890d_runs.csv), [every comparison](dense_port_4bbd890d.csv),
[kinds of difference](dense_port_4bbd890d_kinds.csv),
[diagnostic rows by stage](dense_port_4bbd890d_stages.csv),
[warnings](dense_port_4bbd890d_conditions.csv).
