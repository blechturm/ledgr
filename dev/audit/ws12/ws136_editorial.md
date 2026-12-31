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

Use the same sentences in the overview, financial summary and focused
actions report. Show the last sentence once if either of the first two
applies.

| Recorded state | Final wording |
| --- | --- |
| Economic-event fidelity `not_supplied` | No economic events were supplied. |
| Run price basis `undeclared` | Price adjustments are unknown. |
| Undeclared basis and positive corporate-action cash credited | If prices already include the credited cash, returns may count it twice. |
| Either of the first two | Check whether your price data captures all relevant economic events before interpreting returns. |

**For the lead.** I agree with requiring a credit. Use `gross_cash_posted > 0`
in the supported long-only model. A [validated zero](https://github.com/blechturm/ledgr/blob/c038ad440/R/availability-facts.R#L540-L545)
can generate a [posting](https://github.com/blechturm/ledgr/blob/c038ad440/R/corporate-action-settlement.R#L494-L514)
without adding cash. A refusal alone posts nothing, but an
[unsupported effect can coexist with a credit](https://github.com/blechturm/ledgr/blob/c038ad440/tests/testthat/test-corporate-actions-and-valuation.R#L99-L108).
“May” preserves the distinction between an overlapping payment and
a demonstrated effect on the measured return.

Keep the first line tied to [fidelity](https://github.com/blechturm/ledgr/blob/c038ad440/R/corporate-action-results.R#L552-L568).
An absent corporate-action family alone can coexist with a modeled
lifetime disposition. Keep declared and assumed-default basis labels
distinct. Check the run’s basis, since a missing snapshot declaration
can yield an assumed default. Keep the two knowledge-time disclosures
under Data limitations, the prominent assumption warning ahead of
returns, and outcomes separate.

**Passages for the editorial pass** (line numbers at `c038ad440`,
drafts at `bbde589c2`).

- `vignettes/corporate-action-cash.qmd` 43–52 and 124–135. Replace
  the two-line footer claim. Use `summary(research_run, what = "actions")`
  for policy identities, choices and gross cash. Retain the dividend
  explanation for this evidenced case.
- `vignettes/corporate-action-adapter-authoring.qmd` 64–67, 83–86 and
  `vignettes/missing-data-and-sessions.qmd` 317–322. Separate assumed
  knowledge from assumed price basis. Execution refuses a declared
  distribution-adjusted series. An undeclared series can still run.
- `README.Rmd` 169–176, `vignettes/quickstart.qmd` 125–128 and
  [shared copy](shared-copy.md) 48–51. Remove fixed line positions and
  the demo’s double-counting claim. No cash was credited there.
- Draft [Quickstart](quickstart.qmd) 171–175 and [Reading a Run](metrics-and-accounting.qmd)
  62, 351–353. Use Data limitations and the asset-neutral check.
  Point to refusals below Closed Trades and to focused actions for
  evidence of an actual credit.

Update 87 · 31 Dec 2026 · Floating slot 16:20–16:23 CET, released on push.
Source review only. The next scratch render awaits the lead’s commit.

## Update 88 · Completion view

Accept all nine short forms for `summary(bt, what = "completion")`.
Use the existing [mapping](https://github.com/blechturm/ledgr/blob/c038ad440/R/backtest-results.R#L694-L708)
with separate **Reason**, **Reason Code** and **Affected IDs**.
This supersedes the earlier completion labels in sections 1 and 2.

| Recorded code | Reason without IDs |
| --- | --- |
| `valuation_horizon_exhausted` | No permissible price available |
| `terminal_mark_unavailable` | The price needed for settlement was unavailable |
| `terminal_settlement_unsupported` | No supported settlement applied |
| `corporate_action_cash_refused` | The corporate-action policy blocked a cash settlement |
| `corporate_action_quantity_refused` | The corporate-action policy blocked an action |
| `risk_mark_unavailable` | Risk checks found no permitted price for a new or larger position |
| `affordability_reconciliation_failed` | Recorded cash differed from the expected balance by more than allowed |
| Other code | The run stopped before completion |
| Stop with no code | not recorded |

**Interpretation.** A price can exist but fail the valuation rules.
A terminal settlement can require an unavailable price or be refused
or unlabeled. One [mixed stop](https://github.com/blechturm/ledgr/blob/c038ad440/R/fold-facts.R#L290-L298)
can record `terminal_settlement_unsupported` while a different holding
lacked a settlement price. Treat Reason as the run-level explanation.
Use `ledgr_results(bt, "diagnostics")` for individual reasons.

Keep “action” broad. The [quantity code](https://github.com/blechturm/ledgr/blob/c038ad440/R/condition-reference.R#L521-L528)
also covers unmodeled and incomplete facts. The [risk check](https://github.com/blechturm/ledgr/blob/c038ad440/R/fold-marks.R#L405-L415)
concerns a proposed increase. The [cash mismatch](https://github.com/blechturm/ledgr/blob/c038ad440/R/fold-loop.R#L589-L602)
compares the proposed fills with the expected balance before booking.
It differs from an ordinary insufficient-cash refusal.

The **Through** column of **Valued** already gives the [last fully valued time](https://github.com/blechturm/ledgr/blob/c038ad440/R/run-finalize.R#L73-L77).
A first-pulse stop can leave the entire valued period absent.
**Last Execution** gives the [latest fill time](https://github.com/blechturm/ledgr/blob/c038ad440/R/fold-loop.R#L687-L692).
Use `none recorded` only with available completion evidence and no fill
timestamp. Keep the unavailable-evidence disclosure otherwise. Omit stop
fields for a completed run.

**Page inventory** (drafts at `bfe67ef9d`, product at `c038ad440`).

- [Reading a Run](metrics-and-accounting.qmd#L83-L85) is the only draft
  passage to reword. “For an incomplete run, read Reason and check how
  far the Valued row extends. Last Execution shows the most
  recent fill time, if any.” Keep the warning about partial returns. Refresh focused
  output there (79), in Experiment Store (128), Why a Target Can Differ
  from a Fill (207) and Inspect a Held-Out Result (200).
- Keep `vignettes/experiment-store.qmd` 340 and the state reconstruction
  help. They describe the recovery boundary. Keep the public fields in
  `vignettes/survivorship-bias.qmd` 1168 and the run info help.
- Both earlier labels occur in generated `vignettes/*.md` output.
  Regenerate from source in the scheduled pass. The pairs start at
  corporate-action-cash 152, experiment-store 193 and 408,
  metric-contexts-and-conventions 356, missing-data-and-sessions 486,
  reproducibility 164, strategy-authoring-tools 771, strategy-development
  477 and sweeps 959. Preserve historical gallery captures.

Update 88 · 31 Dec 2026 · Floating slot 16:54–16:56 CET, released on push.
Source review only. The consolidated render awaits the lead’s commit.

## Update 89 · Consolidated review

Floating slot 17:58–18:04 CET on 31 December, released on push.
[Consolidated render](evidence.md#ws136-consolidated-scratch-render) ready for review.

Accept the three sentences on `36e892cf4` for their recorded states.
The [financial views](https://github.com/blechturm/ledgr/blob/36e892cf4/R/backtest-results.R#L1076-L1097)
use both the run’s stop and its [event classification](https://github.com/blechturm/ledgr/blob/36e892cf4/R/corporate-action-results.R#L552-L566).

- “No other economic events were supplied.” With `not_supplied` and
  either terminal stop, “other” preserves the held terminal event
  already reported. Read this within the run’s economic-event report.
  It cannot establish the completeness of the vendor’s history.
- “Corporate actions supplied. None affected a held instrument.”
  With `none`, this limits the claim to corporate actions. The
  [unheld dividend](https://github.com/blechturm/ledgr/blob/36e892cf4/tests/testthat/test-valuation-and-terminal-outcomes.R#L366-L406)
  can coexist with a bankruptcy stop on a different instrument.
- “No corporate-action facts were supplied.” With `not_supplied` in
  focused actions, the claim concerns that fact family alone. It
  needs no inference about the cause of the stop.
