# WS136 amendment: Cut 72

Packages A, B and C1 cover the financial overview, financial summary and
focused completion. The current displays include the WS12 text and
the close-review corrections, maintainer messages 41 and 42, and the final wording disposition.

| File | Correction |
| --- | --- |
| `R/backtest-results.R` | Shows Data limitations after run outcomes and aligns missing labels with percentages. Shares one mapping for stop wording with and without IDs. |
| `R/availability-results.R` | Prints Valued Through, Last Execution, Reason and Reason Code in focused completion and uses singular or plural cash-refusal counts. |
| `R/corporate-action-results.R` | Shares absent-event wording, unknown-adjustments wording and the price-data reminder with the financial prints. |
| `R/sizing-evidence.R` | Restores the raw-quantity-target explanation in the focused sizing print. |
| Contracts, three R documentation sources and their affected help pages, NEWS | Aligns the disclosure routes with the public displays. |
| Topic tests, `helper-data.R`, `fixtures/result-displays/` | Pin moved evidence as exact blocks. [Expectation changes](expectation_changes.md) compares the whole amendment against 76a44fc49. |
| `gallery_replay.R`, `capture.R`, `verify.R` and `output/` | Check coverage and ordering, restore fixture lookup, verify the planted faults and refresh the console captures. |

## Displaced item and printed route

| Displaced item | Printed route |
| --- | --- |
| Requested and valued endpoints, Last Execution, Reason, Reason Code, IDs and exposure | `summary(bt, what = "completion")` |
| Last fully valued timestamp | Valued Through in the print and both `achieved_end_utc` and `last_fully_valued_ts_utc` on the completion value. |
| Mark state, universe, assumed families and reasons, stale-mark horizon and history policy | `summary(bt, what = "valuation")` |
| Policy settings and identities, counts and quantities, settlements and terminal outcomes | `summary(bt, what = "actions")` prints the full record. Held and sealed counts remain in the financial views. |
| Sizing coverage, currency, rounding, exposure clock and raw-target explanation | `summary(bt, what = "sizing")` |
| Fill-timing convention and version, outer schedule and decision/skip counts | `ledgr_run_info(snapshot, bt$run_id)` |
| Full calendar specification, such as days/year and bars/day | `print(ledgr_metric_context(bt))` |
| Opening positions and point cash-refusal evidence | `ledgr_results(bt, "ledger")`, `ledgr_results(bt, "diagnostics")` and the executable first-refusal call |
| Quantity-step scope | `ledgr_experiment_plan()` and `print(experiment)` |
| Clock, quantity increments, warm-up, off-session findings and assumption details | Financial summary |
| Absent events, unknown adjustments, possible double counting and assumptions about fact knowledge | Data limitations in both financial views. Focused actions also shows the applicable action-specific lines. |

## Verification

- Missing capital stays missing, and drawdown across missing marks matches the canonical metric.
- Invalid schedule and missing diagnostic evidence still refuse.
- Missing completion retains the valuation stop without withholding metrics.
  A final-pulse risk stop with full valuation coverage uses the incomplete
  notice. An affected ID with a comma is quoted.
- The two-pulse finite return prints `1.37e+309%` at width 48, and large
  currency values stay within the financial block.
- Both financial views distinguish terminal stops with absent action facts
  from stops with an unheld dividend. Focused actions shares the price-data
  reminder. The assumed-family notice is checked after its heading.
- At 48, 80 and 120 columns, missing labels align with percentages and focused
  completion wraps Reason in its value column and keeps Reason Code unbroken.
  The tests cover seven codes, future and missing codes, first-pulse stops and fills.
- The 32 candidate gallery checks pass. Four planted gallery variants fail.
- `verify.R` passes nine clean cases and detects 21 planted faults. Moving the
  assumed-family notice above its heading failed all six ordering checks.

| Debug-on R 4.6.1 topic | Pass | Fail |
| --- | ---: | ---: |
| completion-and-valuation-disclosure | 858 | 0 |
| corporate-actions-and-valuation | 282 | 0 |
| persistence-completion-evidence | 239 | 0 |
| plan-and-result-disclosure | 120 | 0 |
| result-reads-and-explanations | 890 | 0 |
| snapshot-off-session-bars | 29 | 0 |
| standard-metrics | 86 | 0 |
| units-price-basis-and-universe | 38 | 0 |
| valuation-and-terminal-outcomes | 253 | 0 |
| **Total** | **2795** | **0** |

All three [round 3 control plants](output/round3-controls.txt) failed.
The precision of balances from $1 trillion is a known limit: they print
rounded in scientific form, and may run a few characters over at width 48.
The stored values are exact.
The valuation reader does not project `terminal_settlement_unsupported`. A
completion-only settlement stop therefore keeps the original absence sentence
under the authorized valuation-field condition. Both recorded cases are tested.

## Reads and handoff

The overview keeps one ordered equity query for returns and drawdown. Its
schedule integrity read runs only on scheduled runs. Its diagnostic summary
integrity read runs only when completion and valuation would both skip it.
The overview still avoids the sizing, sizing-currency and final-exposure
queries. The summary keeps its own small equity-endpoint query.

The corporate-action producer now reads the sealed provenance through the
existing fact-header reader when an action family was supplied. The logical
knowledge flag is carried into saved values. Declared-session financial views
continue using their family notice, and focused actions shows the recorded
assumption on either clock. Witnesses cover assumed, evidenced, audit-only
and absent facts, including live, reopened and offline printing.

The wording correction adds 15 lines in R with no change to reads or returned
fields. Verification used the installed package with debug on. Timing remains
with the release lead.
