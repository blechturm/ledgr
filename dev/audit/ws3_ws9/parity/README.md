# Parity ports: dense lane, and the pin's crossover workloads

Role: preparation record, 2026-12-28. Two of three parity ports
([readiness](../parity_readiness.md), section 1), both run from the
installed release build `4bbd890d`.

| Anchor | Result |
| --- | --- |
| Dense oracle (`cbf25359`), nine cases | All run with one recipe repair. Eleven kinds of difference, each with a proposed class and owner (sections 1 to 5) |
| Pin outcomes (`7f65733f`), five crossover workloads | **No value differs.** Fills, trades, equity, ledger and the whole diagnostic trace equal the recorded outcomes (section 6). The other 230 recorded workloads are not ported |
| Private reference | Not started. Needs a working private adapter on the current schema |

Sections 1 to 5 are the dense lane. It runs the recorded dense-lane recipes
and lists every difference from the recorded oracle. It is a listing. It
gates nothing and accepts nothing; the attributions below are proposals.
The recorded lane, its oracle and its recipes are untouched.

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

## 5. Reproduce

```
Rscript --vanilla dev/audit/ws3_ws9/parity/dense_port.R <ledgr library> <repository root> <out dir> [recorded]
```

Under a minute, serial, disposable stores. Files, for build `4bbd890d`:
[runs](dense_port_4bbd890d_runs.csv), [every comparison](dense_port_4bbd890d.csv),
[kinds of difference](dense_port_4bbd890d_kinds.csv),
[diagnostic rows by stage](dense_port_4bbd890d_stages.csv),
[warnings](dense_port_4bbd890d_conditions.csv).

## 6. Pin outcomes: the five crossover workloads

The pin is the old fold engine at the switch (`7f65733f`, end of Cut 27).
Its recorded outcomes live outside the repository
(`pin-outcomes-7f65733f/gate/`, 235 workload files).

**The recorded runner no longer starts.** `dev/lean_core/parity/oracle_candidate.R`
sources two test helpers that the test rebuild took out of `tests/testthat`
(`helper-availability-v0-2-0-1-witnesses.R` in LDG-3298, `helper-fold-probe.R`
in LDG-3300). Tried on
the release build with one small workload: it stops there. It is left as
recorded. The port takes the crossover recipe from that file unchanged; the
recipe needs only the shared fixture, whose bars are rounded to eight
decimals, so Cut 44's exact prices change nothing here.

| Workload | Fills, pin | Fills, this build | Final equity, pin | Final equity, this build |
| --- | ---: | ---: | --- | --- |
| 3 × 40 | 7 | 7 | 9999999.0500194207 | 9999999.0500194207 |
| 10 × 300 | 313 | 313 | 10000056.672337258 | 10000056.672337258 |
| 10 × 7,200 | 7,971 | 7,971 | 10012372.434941748 | 10012372.434941748 |
| 20 × 23,400 | 51,242 | 51,242 | 10564607.716622392 | 10564607.716622392 |
| 500 × 1,260 | 67,725 | 67,725 | 10728506.707646202 | 10728506.707646202 |

Across the five: 480 column comparisons, all equal, exactly. That covers
every shared column of fills, trades, equity, the typed ledger and the
diagnostic trace row for row in sequence order, and every instrument
decision by time and instrument. No warning on either side.

What differs is shape only, the same as rows 9 and 11 above: native
diagnostic `detail` and `feature_identity`, and the equity reader's columns.
Ten stored tables of the pin's record have no counterpart read by this port
(`runs`, `run_provenance`, `run_completion`, `run_telemetry`, coverage,
summary, the stored pairs, promotion context, tags, `metrics`).

The same comparison code reports the dense lane's last-digit price
differences, so "all equal" here is not a comparison that cannot fail.

Not covered: the 230 other recorded workloads (constructed cases, witnesses,
slices 2 to 5, overflow, features, the output-freeze families) and the
refusal and FIFO records. They need the two removed helpers replaced or the
workload files ported. That is the larger part of this anchor and is not
done.

```
Rscript --vanilla dev/audit/ws3_ws9/parity/pin_port.R <ledgr library> <repository root> <pin outcomes dir> <out dir> [workload,...]
```

About two minutes for all five, serial. Files: [runs](pin_port_4bbd890d_runs.csv),
[every comparison](pin_port_4bbd890d.csv), [kinds](pin_port_4bbd890d_kinds.csv),
[diagnostic rows by stage](pin_port_4bbd890d_stages.csv).
