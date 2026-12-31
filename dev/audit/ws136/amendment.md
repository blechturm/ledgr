# WS136 amendment: Cut 72

Packages A, B and C1 cover the financial overview, financial summary and
focused completion. The current displays include the WS12 text and
both close-review corrections, including the approved bar-native disclosure.

| File | Correction |
| --- | --- |
| `R/backtest-results.R` | Keeps null endpoints and uses ordered metric drawdown. Restores schedule and diagnostic-summary validation, uses known valuation stops when completion is unavailable, formats large finite figures and discloses bar-native action knowledge assumptions. |
| `R/availability-results.R` | Shares the affected-ID quoting rule with the financial displays. |
| `R/corporate-action-results.R` and `NAMESPACE` | The S3 method prints the full focused actions value, including any knowledge-time assumption. |
| `R/sizing-evidence.R` | Restores the raw-quantity-target explanation in the focused sizing print. |
| Contracts, three R documentation sources and their affected help pages, NEWS | Aligns the disclosure routes with the public displays. |
| Topic tests, `helper-data.R`, `fixtures/result-displays/` | Pin moved evidence as exact blocks. [Expectation changes](expectation_changes.md) compares the whole amendment against 76a44fc49. |
| `gallery_replay.R`, `capture.R`, `verify.R` and `output/` | Check coverage and ordering, restore fixture lookup, verify the planted faults and refresh the console captures. |

## Displaced item and printed route

| Displaced item | Printed route |
| --- | --- |
| Requested and valued endpoints, last valued and executed times, reason, IDs and exposure | `summary(bt, what = "completion")` |
| Mark state, universe, assumed families and reasons, stale-mark horizon and history policy | `summary(bt, what = "valuation")` |
| Policy settings and identities, counts and quantities, settlements and terminal outcomes | `summary(bt, what = "actions")` prints the full record. Held and sealed counts remain in the financial views. |
| Sizing coverage, currency, rounding, exposure clock and raw-target explanation | `summary(bt, what = "sizing")` |
| Fill-timing convention and version, outer schedule and decision/skip counts | `ledgr_run_info(snapshot, bt$run_id)` |
| Full calendar specification, such as days/year and bars/day | `print(ledgr_metric_context(bt))` |
| Opening positions and point cash-refusal evidence | `ledgr_results(bt, "ledger")`, `ledgr_results(bt, "diagnostics")` and the executable first-refusal call |
| Quantity-step scope | `ledgr_experiment_plan()` and `print(experiment)` |
| Clock, quantity increments, warm-up, off-session findings and assumption details | Financial summary |

## Verification

- Missing initial and final equity stay missing. A gap before a later loss
  yields the same maximum drawdown as the canonical metrics.
- Damaged outer schedule counts and identity both refuse. A bar-native run
  with missing completion and diagnostic summary also refuses.
- Missing completion retains the valuation stop without withholding metrics.
  A final-pulse risk stop with full valuation coverage uses the incomplete
  notice. An affected ID with a comma is quoted.
- The two-pulse finite return prints `1.37e+309%` at width 48, and large
  currency values stay within the financial block.
- Mixed supported and unsupported effects use the same qualified sentence in all three views.
  The focused actions method returns invisibly, and focused sizing explains
  unavailable raw-target intent.
- The 26 candidate gallery checks pass. Four planted gallery variants fail,
  including removed coverage, late status and displaced cash warnings.
- `verify.R` passes nine clean cases and detects 17 planted faults. All eight
  formerly missed mutations are recorded in [the witness log](output/witnesses.txt).

| Debug-on R 4.6.1 topic | Pass | Fail |
| --- | ---: | ---: |
| completion-and-valuation-disclosure | 645 | 0 |
| corporate-actions-and-valuation | 238 | 0 |
| persistence-completion-evidence | 237 | 0 |
| plan-and-result-disclosure | 112 | 0 |
| result-reads-and-explanations | 890 | 0 |
| snapshot-off-session-bars | 29 | 0 |
| standard-metrics | 86 | 0 |
| units-price-basis-and-universe | 37 | 0 |
| valuation-and-terminal-outcomes | 220 | 0 |
| **Total** | **2494** | **0** |

Round 3 reran the three changed topics with debug on. Completion and valuation
disclosure passed 645, corporate actions and valuation passed 238, and
plan and result disclosure passed 114. All three [round 3 control plants](output/round3-controls.txt) failed.

The precision of balances from $1 trillion is a known limit: they print
rounded in scientific form, and may run a few characters over at width 48.
The stored values are exact.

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

Round 2 adds 25 R lines in total, including roxygen and both workstreams.
Verification used the installed package with debug on. Historical two-library
replay, qualification and the release lead's timing assessment remain outside
this verification.
