# Release lead handoff for the first-use gallery

Update 25 acknowledged. [Visual checkpoint](gallery.md) on the same
product as [the drafts](../evidence.md). The maintainer accepts the
editorial direction. **Console approval remains open.** Please hold the
implementation proposal until that visual decision. Coordinate Q3/Q5 and
withheld metrics with M1 before changing layout or recording new examples.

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
| History and selections, same file | Same times, instrument, outcome, reason, post-risk target and resulting holding. Row count, names and tally from the returned rows. | Preserve multi-ID attribution, eight-row limit, whole-result tally for longer histories, omitted count and access to all data. Selections keep exact names and order. Zero rows give no instrument evidence. Check the existing mandatory discovery route before relocating any hint. |
| Backtest, R/backtest-results.R | `run_id`, config initial cash and clock, current headline start/end, final equity, total return, max drawdown and closed trades. Current completion, calendar, actions, valuation, sizing and schedule reads. | Assumption warnings first. Keep incomplete prefix labels, missing evidence, stop and completion route, count and first refusal lookup, clock, distributions and basis, point-in-time assumptions, history policy, terminal cases, sizing basis and calendar. Never imply success for every order. |
| Full summary, same file | Saved run identity, `metrics$total_return`, `completion`, `withheld`, `withheld_reason` and current evidence sections | Same warnings, requested versus achieved window, unavailable or withheld measures and reasons. In the example only the opening changes. |
| Completion, R/availability-results.R | Completion status, available flag, requested and achieved bounds, last fully valued and executed times, stop, complete performance, affected IDs, exposure and basis, `insufficient_cash_count`, first insufficient-cash instrument and decision time | Unknown differs from zero. Preserve diagnostic and first refusal routes. Incomplete runs may have no last execution. |
| Valuation, R/valuation-summary.R | Frozen instruments, instrument-sessions, longest freeze, peak value and equity weight, end count/value/weight, worthless scenario, existing policy fields | Fixed basket, knowledge assumptions, stale horizon, exhaustion, carries, segment limit and terminal treatment. Retain the explicit inapplicable case. Peak and end exposure answer different questions. |
| Sizing, R/sizing-evidence.R | Clock, currency, aggregation, evidenced, unavailable, no-instruction and rounded-to-zero counts, three coverages, final actual exposure and clock, four value diagnostics | Group only equal missing states. Keep overlap, clock and cross-decision sum caveats. Never present those sums as portfolio exposure or P&L. |
| Actions, current list | `corporate_action_fidelity`, `facts_supplied`, `price_basis` and entire policy record | Optional introductory lines only. Retain warnings, omissions, assumptions and all evidence. No additional method requested if scope excludes this. |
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

At 80 and 120 the overview, completion and summary opening use the
same grouping as at 48. Wrap long commands at argument boundaries.
Keep warning text and detail for all variants, including focused reports.
The gallery shows excerpts for proposed openings, with existing long
tails unchanged. Quarto preformatted blocks can scroll. This remains
visible on existing wide reports and the retained research controls.
The standalone text studies cover these layouts, not an installed
width-adaptive implementation.

Revisit WS119 and the Cut 58 inspection examples, print contracts and
affected tests during feasibility. Keep the ordinary S3 return and
invisible print behaviour. The first-use route is Quickstart, Strategy
Basics, Portfolio Targets and Reading a Run. Also refresh receipt and
decision examples in Indicators, Execution Semantics and Walk-forward.
No changes to shipping sources or tests in this handoff.
