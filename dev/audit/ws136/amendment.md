# WS136 amendment: Cut 72

The WS12 follow-up applies the approved stop sentences, economic disclosures,
warnings layout, completion spacing, metric labels and annotated routes to A,
B and C1. The roadmap carries the proposed C2 selector.

| File | Change |
| --- | --- |
| `R/availability-results.R` | Widens the completion table gaps, aligns Affected IDs, and makes unrecorded times and unavailable counts explicit. |
| `R/backtest-results.R` | Applies the stop and economic sentences, omits the empty-prefix heading, and revises summary warnings, trading labels, annualization and routes. |
| `R/valuation-summary.R` | Indents continuations more deeply than the first line of the overview assumption detail. |
| `inst/design/contracts.md` | Updates result reads, completion and valuation disclosure, and point-in-time disclosure. |
| `man/print.ledgr_backtest.Rd`, `man/summary.ledgr_backtest.Rd`, `man/ledgr_run_completion.Rd`, `NEWS.md` | Describes the three displays, initial equity and the returned fields. |
| Topic tests and `tests/testthat/fixtures/result-displays/displays.txt` | Keep exact whole-block comparisons and add witnesses. [Expectation changes](expectation_changes.md) maps the old and new assertions. |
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

Debug-on R 4.6.1 results from the installed follow-up package.

| Topic file (without `test-` and `.R`) | Pass | Fail |
| --- | ---: | ---: |
| completion-and-valuation-disclosure | 595 | 0 |
| corporate-actions-and-valuation | 202 | 0 |
| persistence-completion-evidence | 218 | 0 |
| plan-and-result-disclosure | 96 | 0 |
| result-reads-and-explanations | 890 | 0 |
| snapshot-off-session-bars | 29 | 0 |
| standard-metrics | 86 | 0 |
| units-price-basis-and-universe | 37 | 0 |
| valuation-and-terminal-outcomes | 216 | 0 |
| **Total** | **2369** | **0** |

## Production and handoff

The WS12 follow-up adds 59 lines and removes 31 in `R/` (+28 net), with roxygen.
One ordered equity query replaces the overview's aggregate headline query.
It supplies the default annualized return and Sharpe without a second
equity query or fill extraction. The existing context and ledger queries
serve the new calendar warning and closed-trade count. The overview drops
the sizing diagnostic summary, currency and latest-exposure reads, and the
conditional schedule read. It keeps valuation and action reads for material
disclosures. The full summary adds a single equity-bounds query for capital.

The fold uses the affordability code for a finite cash difference outside the
allowed tolerance and has no recorded stop time. A terminal batch can mix
refused and unpriceable settlements. None applied to the affected IDs. The
quantity-policy code also covers refused dividends and incomplete or unmodeled
facts. Prior stale marks remain visible when a later valuation stops.

Independent review, maintainer disposition of the expectations and visual
acceptance, representative timing by the release lead, and combined
qualification are open. The historical two-library gallery was not rerun.
