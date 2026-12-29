# Accepted console direction and implementation handoff

**Update 30.** [Registered Cut 72](https://github.com/blechturm/ledgr/blob/9b6cd5c2/inst/design/ledgr_v0_2_3_spec_packet/tickets.yml)
and [the overview amendment](https://github.com/blechturm/ledgr/commit/476d9a22)
govern production. Use the [proposal](https://github.com/blechturm/ledgr/blob/700f15ad/dev/release/v0.3.0/cut72_proposal.md)
with D1(a) and D2(b). The maintainer accepted the [visual direction](gallery.md)
and twelve articles at 1f54caea. The gallery records the original comparison.
Production acceptance awaits installed verification.

Use the [feasibility assessment](https://github.com/blechturm/ledgr/blob/877decd4/dev/release/v0.3.0/presentation_feasibility.md)
for methods, affected witnesses and read boundaries. The maintainer's
decision changes the recommendation there on actions, pulse, overview
and summaries. The lead owns implementation planning and integration.
WS12 owns the subsequent installed comparison and teaching reconciliation.

## Essential

- **One complete row.** Use the accepted vertical [refusal and purchase](gallery.md#quickstart).
  Instrument and outcome first, meaningful reason, ISO decision in UTC,
  UTC attempt when recorded, then holding before, target and holding
  after. The proposal uses exact outcome and reason codes. Its Attempt
  label also applies to a fill, where the gallery used Execution.
  Check that the outcome and fill lookup make this clear. Use plain ASCII.
  Keep the two [risk targets](gallery.md#when-a-decision-has-no-ordinary-fill)
  when different, including 5 reduced to 2.5 and filled. Keep unknowns
  explicit. A final refusal with no opportunity differs from an unchanged
  target. Remove the column count and routine conversion prompt. See
  [proposed help](../help-proposals.md#proposed-reference-wording),
  [Quickstart](../quickstart.qmd#why-didnt-we-buy) and
  [Reading a Run](../metrics-and-accounting.qmd#which-purchase-failed).
- **Histories and selections.** Keep first eight rows. Left-align text,
  right-align quantities and separate columns where space permits.
  Keep a shared reason below a narrow table only when truly common.
  Otherwise identify the row for each reason. Retain the complete-data
  route on histories, exact selected names and order on partial schemas,
  and the empty-result message. Keep all instrument IDs attributable.
- **Snapshot.** Correct the epoch-second range in v0.3.0. Lead with
  `Snapshot | prices`, then UTC dates and grouped counts, then hash
  rule and verification scope, real path and connection state.
- **Backtest.** Keep status, cash count and material warnings prominent.
  Use `Backtest | first_run | DONE`, the UTC period and an aligned
  financial block. Opening cash and final equity are different measures.
  Use thousands separators. Keep the reason code with the first refusal.
  That decision is DEMO_08 on 2020-04-22, distinct from the later DEMO_01
  teaching example. Use **Partial-period results** for the incomplete
  fixture. Keep achieved dates and qualify return and drawdown. Distinguish
  an unavailable statistic, a withheld statistic and a failed score.

## Layout under the registered decisions

- **History tally.** Keep exact codes and grouped counts. The gallery's
  DEMO_02 population has 158
  `filled`, 3 `no_fill` and 1,099 `no_action`. In prose, say *unchanged* only
  where the reasons support `no_target_change`. A `no_fill` can include
  a missing opportunity. Do not equate that count with attempts refused.
  Preserve unfamiliar codes and missing states separately. History
  position means the resulting quantity. The existing field `held`
  carries separate availability evidence.
- **Overview grouping.** Use Execution, Data and assumptions, and
  Inspect. Keep the clock and refusal count early. Place sizing **after**
  economic-event, valuation and point-in-time headlines, even if it
  moves out of Execution. Keep diagnostics, first refusal and summary
  commands executable on one line where they fit. Never repeat the count.
  Keep the completion route immediately after any non-DONE status and
  the stop reason once in the status. Warnings precede metrics.
  Point-in-time detail may continue on indented lines. When facts are
  refused, preserve both corporate-action counts, `sealed_refusal_counts`
  and `refusal_counts`. Neither is an insufficient-cash count.
- **Summary and completion.** Align the opening vocabulary with the
  overview. The full summary keeps its own maximum of eight nonblank
  lines of up to 80 characters, each contracted item once. Keep the
  point lookup, long ID and warning detail outside that lead. Preserve
  the existing detail sections. The full summary's completion block
  and run-info output stay verbatim. Adopt the [focused completion](gallery.md#does-the-result-cover-the-requested-period)
  comparison of requested and achieved dates and separate last fully
  valued and executed times. Retain status, performance basis, refusal
  evidence, affected IDs, exposure and basis even when unknown.
- **Pulse.** Use the accepted UTC headline, universe, Instruments,
  Feature count, State and aligned balances. Remove Daxis and the
  singular/plural problem. Valuation opening changes are outside the cut.

## Deferred or unchanged

Defer sizing and corporate-action redesign, including the suggested
new actions printer. Keep existing target, sweep, review and walk-forward
displays. The tables for sensitivity and training windows are accepted.
Keep execution terms in fills and funding in the underlying records.
Existing workflow friction stays with revision 67.

## What the prototypes spend

No proposal needs new evidence, object fields, dependencies or store
reads. The backtest and snapshot printers already perform reads.
Keep their current validation, connection ownership and close behaviour.
Do not make saved reports, explanations or other value prints require a
live handle. The gallery compares before and after closure for a decision
and the full summary. No claim about reopening an incompatible file.

| Surface and source | Inputs already in use or present | Keep visible and protect |
| --- | --- | --- |
| Single explanation, R/availability-results.R | `instrument_id`, `execution_outcome`, `execution_reason`, `ts_utc`, `execution_ts_utc`, `quantity`, `target_before_risk`, `target_after_risk`, `resulting_position` | Exact full-schema test. Display both targets when different. If either is unknown, show both explicitly. No attempt time does not imply refusal. Never invent price, actual fill size, fee or funding. |
| History and selections, same file | Same times, instrument, outcome, reason, post-risk target and resulting holding. Row count, names and tally from the returned rows. | Preserve multi-ID attribution, eight-row limit, whole-result tally for longer histories, omitted count and access to all data. Selections keep exact names and order. Zero rows give no instrument evidence. Retain discovery in history, help and teaching. |
| Backtest, R/backtest-results.R | `run_id`, config initial cash and clock, current headline start/end, final equity, total return, max drawdown and closed trades. Current completion, calendar, actions, valuation, sizing and schedule reads. | Assumption warnings first. Keep incomplete prefix labels, missing evidence, stop and completion route, count and first refusal lookup, clock, distributions and basis, point-in-time assumptions, history policy, terminal cases, sizing basis and calendar. Never imply success for every order. |
| Full summary, same file | Saved run identity, `metrics$total_return`, `completion`, `withheld`, `withheld_reason` and current evidence sections | Same warnings, requested versus achieved window, unavailable or withheld measures and reasons. In the example only the opening changes. |
| Completion, R/availability-results.R | Completion status, available flag, requested and achieved bounds, last fully valued and executed times, stop, complete performance, affected IDs, exposure and basis, `insufficient_cash_count`, first insufficient-cash instrument and decision time | Unknown differs from zero. Preserve diagnostic and first refusal routes. Incomplete runs may have no last execution. |
| Valuation, R/valuation-summary.R | Frozen instruments, instrument-sessions, longest freeze, peak value and equity weight, end count/value/weight, worthless scenario, existing policy fields | Fixed basket, knowledge assumptions, stale horizon, exhaustion, carries, segment limit and terminal treatment. Retain the explicit inapplicable case. Peak and end exposure answer different questions. |
| Sizing, R/sizing-evidence.R | Clock, currency, aggregation, evidenced, unavailable, no-instruction and rounded-to-zero counts, three coverages, final actual exposure and clock, four value diagnostics | Keep the existing layout. Preserve overlap, clock and cross-decision sum caveats. Never present those sums as portfolio exposure or P&L. |
| Actions, current list | `corporate_action_fidelity`, `facts_supplied`, `price_basis` and entire policy record | Keep the current reader and all warnings, omissions, assumptions and evidence. |
| Snapshot, R/snapshot.R | Metadata bar and instrument counts, typed start/end, `snapshot_id`, `db_path`, existing info/hash and connection checks | Format POSIX times in UTC before display. Keep hash rule and process-local verification, quarantine and fact counts when present, unknowns and on-demand connection status. Mask path only in review captures. |
| Pulse, R/pulse-snapshot.R | `ts_utc`, universe and length, cash, equity, position count, state presence and existing feature count | Keep full precision available, no invented currency or feature usage. Target, sweep, sweep review and walk-forward remain controls. |

## Width and delivery

Use the same ASCII content in plain R, redirected output and Quarto.
At 80 and 120 the proposed single, pulse and ordinary snapshot fit in
48. Keep long IDs intact across wrapped lines. Dates are ISO in UTC.
Retain time down to seconds for intraday values. The test includes a
14:30:05 attempt. Preserve higher precision where the source requires it.
At 48 keep the history table and put a common reason below it. Use
row-specific continuation when reasons differ. For long selections
continue across column groups, without dropping names. Keep the existing
width, clipping and wrapping helpers where they preserve the evidence.

Keep logical groups consistent across widths. Wrap long commands at
argument boundaries only when needed. The summary lead stays within
its line limit. Keep the full details after it.
Keep warning text and detail for all variants, including focused reports.
The gallery shows excerpts for proposed openings, with existing long
tails unchanged. Quarto preformatted blocks can scroll. This remains
visible on existing wide reports and the retained research controls.
The text studies illustrate individual widths. Adaptive behaviour
remains to be verified on the installed candidate.

## Verification after implementation

1. Reconcile M1 Cut 64 Q3/Q5 inspection classifications and withheld
   reasons before refreshing displays. Preserve the [result-read](../../../../inst/design/contracts.md#contract-result-read-surfaces),
   [completion](../../../../inst/design/contracts.md#contract-result-completion-and-valuation),
   [actions](../../../../inst/design/contracts.md#contract-result-corporate-actions)
   and [availability](../../../../inst/design/contracts.md#contract-availability-disclosure)
   rules. The lead should reconcile WS119's old header, count and status
   expectations explicitly and keep its first-screen coverage.
2. On the agreed candidate installation, compare actual output
   with the accepted examples, including 48/80/120, offline, selection,
   intraday, incomplete and frozen cases. Reuse the lead's read-boundary,
   value and offline witnesses. Preserve invisible returns and diagnostics.
3. Render genuine article sources only. No proposal copies, substitution
   hooks or fixture text. Refresh Quickstart, Portfolio Targets, Reading a
   Run, receipt and decision examples in Indicators, Execution Semantics
   and Walk-forward. Check Strategy Basics in sequence and spot-check
   typed snapshot and pulse prints. Verify help and offline discovery
   before the frozen integrated pass, cold read and independent receipt.
