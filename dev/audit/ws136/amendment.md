# WS136 amendment: Cut 72

Packages A, B and C1 implement the maintainer's messages 35 and 36 and the
release lead's follow-up. Execution, records, metric kernels and admissibility
rules are unchanged.

| File | Change |
| --- | --- |
| `R/availability-results.R` | Focused completion adds `run_id`, shows requested and valued coverage, and reports the stop, exposure and cash refusals from its own value. |
| `R/backtest-results.R` | Overview adds initial equity, annualized return and Sharpe. Summary adds `capital` and groups metrics, execution and warnings. Both use the shared stop wording and financial rows. |
| `R/valuation-summary.R` | Wraps declaring arguments and the warning to console width. |
| `inst/design/contracts.md` | Updates result reads, completion and valuation disclosure, and point-in-time disclosure. |
| `man/print.ledgr_backtest.Rd`, `man/summary.ledgr_backtest.Rd`, `man/ledgr_run_completion.Rd`, `NEWS.md` | Describes the three displays, initial equity and the returned fields. |
| `inst/design/horizon.md` | Records the proposed C2 execution selector for v0.3.1. |
| Topic tests and `tests/testthat/fixtures/ws136-displays.txt` | Keep exact whole-block comparisons and add witnesses. [Expectation changes](expectation_changes.md) maps the old and new assertions. |
| `gallery_replay.R`, `capture.R`, `verify.R`, `output/` | Update candidate replay for the amended groups, refresh captures and run controls. |

## Displaced item, where it is printed now

| Displaced item | Printed route |
| --- | --- |
| Requested and valued endpoints, stop, last valued and executed times, affected IDs and exposure | `summary(bt, what = "completion")` |
| Mark state and history policy, universe, horizon and assumption-backed facts | `summary(bt, what = "valuation")` on declared sessions |
| Corporate-action policy, counts, entitled quantities, settlements and terminal outcomes | `summary(bt, what = "actions")`. Both main displays keep held and sealed refusal counts when facts were refused. |
| Sizing coverage and detailed sizing evidence | `summary(bt, what = "sizing")` |
| Fill timing and version, outer schedule label and decision/skip counts | `ledgr_run_info(snapshot, run_id)`. Outer fixture prints 2 decisions and 2 skips. |
| Full calendar specification, including days/year and bars/day | `print(ledgr_metric_context(bt))`. The financial summary prints periods/year and the calendar label. |
| Cash refusal details | `ledgr_results(bt, "diagnostics")` and the executable first-refusal call. |
| Opening positions | `ledgr_results(bt, "ledger")` retains opening entries. |
| Quantity-step scope sentence | Printed by `ledgr_experiment_plan()` and `print(experiment)`. The summary keeps the run's policy in its two execution rows. |
| Clock, quantity steps, warm-up, off-session findings, declaring arguments and frozen-at-end return bound | Retained in the summary. |

## Verification

| Witness | Result |
| --- | --- |
| Opening position | Capital and exact display distinguish $50 opening cash from $70 first recorded equity. |
| Valuation exhaustion and no valuation | Exact stopped displays preserve the recorded time and ID. First-pulse stop states that no valuation was possible, with no Valued row. |
| Terminal mark unavailable and settlement unsupported | Both fixtures use the recorded codes and reach their corresponding stop text. |
| Corporate-action cash and quantity refusals | Both fixtures reach their stop text. Quantity wording covers unsupported or refused facts, including dividends. |
| Risk mark and affordability reconciliation | Risk identifies the unavailable price. Reconciliation prints the code without inventing a time. |
| Unknown reason | No valid persisted fixture. The wording function's direct test verifies the neutral fallback. |
| Cash refusal zero and unavailable | Zero is silent, unavailable is explicit, and the positive path executes the printed explanation call. |
| Overview annualized return and Sharpe | Intraday outputs agree with the default metric producer, and both issue the classed cadence warning. |
| Stale, frozen and assumed knowledge | Positive lines tested, including stale and frozen marks in one run. |
| Exact endpoints, 48/80/120 columns, live/reopened and saved values | Topic tests compare exact text and verify offline printing with a forbidden connection opener. |
| Gallery | 24 candidate view checks passed. Moving the return out of its performance block failed as intended. The quoted refusal argument is the only capture line exceeding the 48-column width. |
| Fault controls | 9 clean witnesses passed. All 8 planted faults were detected. |

Debug-on R 4.6.1 topic results (one installation with the final R source
loaded over the installed namespace for the last verification pass).

| Topic file (without `test-` and `.R`) | Pass | Fail |
| --- | ---: | ---: |
| completion-and-valuation-disclosure | 593 | 0 |
| corporate-actions-and-valuation | 198 | 0 |
| persistence-completion-evidence | 208 | 0 |
| plan-and-result-disclosure | 96 | 0 |
| result-reads-and-explanations | 890 | 0 |
| snapshot-off-session-bars | 29 | 0 |
| standard-metrics | 86 | 0 |
| valuation-and-terminal-outcomes | 216 | 0 |
| **Total** | **2316** | **0** |

## Production and handoff

The `R/` diff adds 253 lines and removes 345 lines (-92 net), with roxygen.
One ordered equity query replaces the overview's aggregate headline query.
It supplies the default annualized return and Sharpe without a second
equity query or fill extraction. The existing context and ledger queries
serve the new calendar warning and closed-trade count. The overview drops
the sizing diagnostic summary, currency and latest-exposure reads, and the
conditional schedule read. It keeps valuation and action reads for material
disclosures. The full summary adds a single equity-bounds query for capital.

The mixed terminal-stop group can include a missing mark alongside a refused
settlement, so its wording states that settlement could not proceed. Prior
stale marks remain visible when a later valuation stops. The focused run-info
route retains the exact schedule counts and fill-timing evidence.

Independent review, maintainer disposition of the expectations and visual
acceptance, representative timing by the release lead, and combined
qualification are open. The historical two-library gallery was not rerun.
