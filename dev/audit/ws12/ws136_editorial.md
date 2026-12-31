# WS136 · Editorial assessment for A, B and C1

## 1. Why did the run stop?

After any mandatory warning, lead with run ID and status. In completion,
pair **Stopped** with the sentence, exact code, recorded UTC time,
affected IDs, exposure and basis.

| Reason | Suggested sentence |
| --- | --- |
| `valuation_horizon_exhausted` | Valuation stopped because no price met the valuation rules for a holding. |
| `terminal_mark_unavailable` | The price needed to settle an inactive holding was unavailable. |
| `terminal_settlement_unsupported` | The run stopped because no supported settlement applied to an inactive holding. |
| `corporate_action_cash_refused` | The corporate action policy blocked a cash settlement on a holding. |
| `corporate_action_quantity_refused` | The run stopped because the policy blocked a corporate action on a holding. |
| `risk_mark_unavailable` | Risk checks found no permitted price for a new or larger position. |
| `affordability_reconciliation_failed` | The proposed fills implied a cash balance that differed from the expected balance by more than allowed. |
| Other or missing code | The run stopped before completion. |

For reconciliation show **Time not recorded**. Never substitute the last
valuation. The quantity code also covers refused dividends, unmodeled
actions and incomplete facts.

| Evidence | Display |
| --- | --- |
| Stopped before first valuation | “No portfolio valuation was possible.” Keep Requested. Omit Valued and the performance heading. |
| Missing completion record | “Completion evidence unavailable. Coverage of the requested period cannot be verified.” Keep status. Warn before metrics, without changing eligibility. |
| Missing count | “Cash refusal count unavailable.” Only a known zero may be silent. |
| Withheld | “Annualized return, volatility and Sharpe ratio withheld because the valued period was shorter than requested.” Name only measures actually withheld. |
| Cannot calculate | “Win Rate — unavailable (no closed trades).” Keep measured zeros. |
| Unknown | “Last Executed — unknown” when no time is recorded. |
| Not applicable | “Affected Exposure — not applicable” where shown. Omit stop fields on completed runs. |

## 2. Where would I look next?

Use **overview** for `bt`, **financial summary** for `summary(bt)`,
**completion** for coverage, and **focused views** for assumptions.
Use the same labels in the articles.

- **Initial Equity** is portfolio equity at the first recorded valuation,
  the denominator of total return. It can differ from wealth immediately
  before execution. Show **Opening Cash** separately when different.
  The [held-stopped example](https://github.com/blechturm/ledgr/blob/4582198da/dev/audit/ws136/output/80-columns.txt)
  starts with $100 cash and $20 in securities. Ending at $120 gives 0%.
- **Requested** and **Valued** show exact UTC bounds. Separate **Last
  Fully Valued** from **Last Executed**. Use **Performance through last
  valuation** for partial results. A `DONE` run can have **cash refusals**
  (primary reason `insufficient_cash`). Keep the first refusal call and diagnostics route.

**Further details.** The routes fit, but two are easy to miss.
Name history beside valuation and timing beside run info. Show full
calls after the financial summary.

| Reader’s question | Route to show |
| --- | --- |
| What interrupted the run? | `summary(bt, what = "completion")`, then `ledgr_results(bt, "diagnostics")` |
| Which prices and history rules applied? | `summary(bt, what = "valuation")` includes history policy. Distinguish stale-mark limits from price carry. |
| Which corporate actions were refused? | `summary(bt, what = "actions")` shows policy and refusals. Keep counts for held positions and all sealed facts distinct in both financial views. |
| How did rounding affect targets? | `summary(bt, what = "sizing")` shows coverage and rounding. Keep Execution Clock and Quantity Steps under Execution in the financial summary. |
| When could orders fill? | `ledgr_run_info(snapshot, bt$run_id)` prints fill timing, version and any schedule. Actual fills use `ledgr_results(bt, "fills")`. |

Keep stale or frozen prices, assumed knowledge times, economic limits,
calendar conflicts, warm-up and off-session warnings visible when
applicable. Assumption warnings precede returns.

**Drafts.** [Quickstart](quickstart.qmd) prints the overview.
[Reading a Run](metrics-and-accounting.qmd) prints all three blocks.
[Experiment Store](experiment-store.qmd), [Why a Target Can Differ from a Fill](execution-semantics.qmd)
and [Inspect a Held-Out Result](walk-forward.qmd) print focused completion.
See the [existing render](evidence.md#ws136-visual-review). Hold refresh
until visual acceptance.

WS12 · Update 84 · 31 Dec 2026 · Floating slot 13:23–13:26 CET,
released on push.

**Update 85 · retain verbatim**

> Corporate actions: some knowledge times were assumed from event dates.

Update 86 · 31 Dec 2026 · Floating slot 15:42–15:47 CET, released on push.

## Update 87 · Data limitations

Floating slot in use from 2026-12-31 16:20 +01:00 for wording and passage inventory only.
