# WS11a · What the four independent exercises changed

**Round 2 · 2026-12-22 · provisional Type 2 research**

Installed ledgr 0.3.0 at `54fc8c27`, Windows, R 4.6.1.
[Round 1](README.md) · [Gallery](gallery.md) · [Inventory](inventory.md) ·
[Audit remit](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-inspection-reporting)

**Lead with what happened and preserve the route to the evidence.**
The researchers could reconcile individual trades and scores. The hardest
part was working out which observations, choices, dates and account each
number belonged to. A shorter print helps only if those facts stay together.

Four independent agents used synthetic or packaged data and installed help.
Each saved an unaided account before answering a separate question about
changing a selection. The accounts and scripts stay in local research scratch
under `.tmp/ws11a/round2/`, in `strategy`, `portfolio`, `selection` and
`handoff`. Each has `first.md` and `report.md`. Briefs and answers await
maintainer review together. These exercises establish concrete difficulties
and successful recipes. They establish neither human usability nor speed at
scale. The examples below are proposed excerpts, with no change to the API,
execution, records, release scope or [required disclosures](../../../inst/design/contracts.md#contract-result-completion-and-valuation).

## What to keep, repair or investigate

| Current evidence | Proposed first view or next step | Recommendation |
| --- | --- | --- |
| [Three $100 books](gallery.md#books) all have zero closed trades. B distinguished all three blind. | Show closed trades, final exposure and primary cash refusals together. Keep the route to the decision. | Keep these distinctions. A fills table alone cannot explain a missing purchase. |
| [Incomplete run](gallery.md#incomplete) has a positive return before a valuation stop. | “Incomplete · +6.67% through Jan 8 of Jan 15 requested · AAA could not be marked Jan 9.” | Put the limitation beside the number. Preserve the requested and achieved periods, stop evidence and comparison restrictions. |
| [Action detail](gallery.md#corporate-actions) takes 98 lines at width 80 without a supplied event source. | “Economic events NOT SUPPLIED · split-adjusted prices · returns may omit distributions.” Offer the settings and rows separately. | Simplify the display. Keep the four fidelity states, terminal assumptions when relevant, and the complete returned object. This is gallery evidence only. |
| [One decision](gallery.md#one-decision) returns 21 fields. The reason is off-screen. | “AAA · target 2 · no fill · insufficient cash · held 0.” Label the decision time. Show the attempt time when available from linked evidence. | Put the outcome and all recorded blockers first. An execution-time lookup or a changed return shape needs design review. |
| [History](gallery.md#history-info-raw) can admit a window with missing cells. | “3 sessions · 1 carried close · source Jan 3” for A’s Jan 6 input window. | Teach the existing long view, exact cutoff, observation requirement and carry policy. Keep window admission separate from each value’s validity. |
| [Scores](gallery.md#scores) lead with hashes. [The failure footer](gallery.md#truncated) still catches a hidden failure. | “Fold 2 · 5 closes, 2 shares · training $1,008 · selected · flat test $996.” Label the actual ranking metric and both windows. | Keep failure counts and warnings. Review one reusable table per fold and candidate, including explicit test status. Never test extra candidates to populate it. |
| [Promotion](gallery.md#promotion) printed 567 lines for a [one-line reason](gallery.md#note). | “Chosen manually · one · smallest position for the demonstration.” Show source, scope, identity exceptions and the available route back. | Print a concise account. Preserve the full selection view and distinguish the note from evidence about a trade. |
| [Reopened run](gallery.md#reopened) can explain a decision without TTR. | “Prepared SMA(3) on close · use by strategy unknown.” Qualify recorded versions and distinguish claims from verified adapter evidence. | Deliver the already assigned prepared-feature reader. Do not recover code or imply that values were stored. |

## A · A correct signal still needs an explanation

The gallery’s missing session is Jan 9. A used a different calendar with
Jan 4 missing. All 20 median values agreed with the researcher’s calculation.
Under defaults the Jan 6 median of 18 used the Jan 3 close of 14 carried to
Jan 4. The Jan 6 feature cell itself said `input_carried = FALSE`. Inspect
the three **input closes** at that cutoff. That flag cannot describe
an entire window. With carry disabled the first buy moved from Jan 7 at
$17 to Jan 8 at $12. Two shares sold at $9 left $984 and $994 respectively.
Without declared sessions the clock advances over actual bars. A gap may
then be invisible. Matching the earlier trade does not establish carry.

On DEMO_01, the Mar 12 close of 54.90373 exceeded the 20-close upper band
using population SD (54.88214) but fell below the sample-SD band (54.91750).
Name the convention. The six-row zoom preserved values and long-form cell
evidence in this example. Rebuilding on only those six bars yielded no
finite band. Subset for display and retain the intact object for
[history metadata](../../../R/history-frame.R#L1659). A chart can reuse
dated R values. A fresh request at another cutoff can restate bar history
when facts change. Feature values retain their own [decision-time evidence](../../../inst/design/contracts.md#L2839).

**Teach first.** A and C independently contradicted [opening help](../../../R/experiment.R#L9),
[walk-forward help](../../../R/walk-forward.R#L79) and the [article](../../../vignettes/walk-forward.qmd#L131).
The [contract](../../../inst/design/contracts.md#L443) agrees with observed
behaviour. Earlier eligible history can warm features. Scoring bounds
decisions, fills, equity and metrics. Also reconcile [history help](../../../R/history-frame.R#L873),
[experiment pulses](../../../R/pulse-snapshot.R#L7) and the calendar
prerequisite for [explicit valuation](../../../R/experiment.R#L184).
One series per call plus a dated join worked. Defer a multi-series API
until that recipe proves materially inadequate.

## B · Explain the attempt, including the other leg

Starting with ten A and $1, all five rotations requested zero A and nine B.
At common closing marks only P2 reached the target. L4 kept A when its sale
was blocked. D3 lost buying power to fees and J8 to the opening gap. B had
predicted a smaller purchase of eight in those two cases. Both full requests
failed. Explain that behaviour before users mistake sizing for a fill guarantee.

Q7 sold A, leaving $100.95. B was halted. Nine shares at $12 plus five basis
points would have cost $108.054. The $7.104 shortfall is reconstructed
arithmetic. No buy fee posted. The recorded secondary cash reason does not
increment the [primary refusal count](../../../inst/design/contracts.md#L3403).
Filtering to B alone loses the sale proceeds and portfolio reconciliation.

The Jan 2 close decision, Jan 3 open attempt and Jan 3 close recording pulse
serve different purposes. Both B and D needed the association. Today a reader
can match `execution_ts_utc` and instrument on execution diagnostics and
pass the matching `decision_ts_utc` to [the explanation](../../../R/availability-results.R#L660).
Preserve all matches and explicit absence. A lookup at the open can fail
even though there was an attempt. Never silently reinterpret the existing
timestamp. Keep [focused decoding](../../../R/availability-results.R#L707)
and full-trace integrity checks. Separate a recorded reason from a motive.

## C · Put selection and performance in their proper windows

C froze the choice before each test block. All eight training P&Ls agreed.
A five-close average and two shares won both folds. The independent rule
maximised dollars. The package ranked by annualized return. Those rankings
agreed here, with unique winners. They are different rules.

| Question | Fold 1 | Fold 2 | Interpretation |
| --- | ---: | ---: | --- |
| Winning training equity from $1,000 | $1,006 | $1,008 | Selection came from training. |
| Separate flat tests, each from $1,000 | +$10 | −$4 | Sum of two dollar outcomes is +$6. |
| One account carrying positions | $1,000 → $1,010 | $1,010 → $996 | The chain lost $4. |
| Full 40-bar promoted run | — | — | Ended at $994. Includes training data. |

The second carried window’s first close was $1,004. Its [reported return](../../../R/backtest-results.R#L381)
starts there, so it misses the $6 change between closes across the boundary.
Compounding these per-window returns would misstate chain performance.
Show the opening policy, window bounds and return base. A separate
test-only snapshot lost $12 in fold 2 because the SMA had to start afresh.
Keep this experiment separate from changing the opening portfolio.

**Correction 1 · Use the recorded selection.** C joined on fold and
`candidate_key`. That worked without a seed. Repeating the [seeded gallery](capture.R#L334)
gave training key `493f63…` for the winner (+1.2%) and test key `a7e1b5…`
(−1.2%). Joining those keys drops the winner. The test label is a run ID.
Conversely the unseeded study repeated keys across folds. The [contract](../../../inst/design/contracts.md#L804)
and [identity help](../../../R/identity-reference.R#L64) overstate unconditional
fold and window identity. The [key](../../../R/walk-forward-identity.R#L139)
includes the derived execution seed, which [can be absent](../../../R/walk-forward-identity.R#L97).
Resolve the discrepancy explicitly before changing any hashes or teaching a join.

Use the [session and fold record](../../../R/db-schema-current.R#L195).
Identify the training row with the fold’s `selected_candidate_key` and the
test with its `test_run_id`, window and metric. Respect status and
[selection source](../../../inst/design/contracts.md#L468), including reused
and absent choices. For the selected metric start with `wf$degradation`.
For a full comparison keep every training candidate. Distinguish an
unselected candidate, a failed test, an undefined metric and a genuine zero.
Do not present C’s hand-calculated alternatives as package test results.

**Correction 2 · The selection score survived.** The fold and selected
metric pair are in `candidate$provenance$walk_forward`. I reopened the
promoted run and decoded `selected_candidate$provenance_json`. It retained
fold 2, the rationale, annualized training return 7.17% and test return
−10.62%. The two [candidate prints](../../../R/sweep.R#L893) were identical.
The [candidate row](../../../R/walk-forward-inspection.R#L281) uses fold
sequence, not grid position. In the promotion, the visible $996 is test
equity beside a [training range](../../../R/walk-forward-inspection.R#L305).
Expose both roles directly from [existing provenance](../../../R/walk-forward-inspection.R#L250).
Full parameter values for rejected candidates are a different problem.
The [score schema](../../../R/db-schema-current.R#L214) and [session metadata](../../../R/walk-forward.R#L1101)
retain hashes, labels and scores. A standalone recipient cannot generally
recover the grid. Review the minimum extra evidence before promising that.

**Smaller findings.** I reproduced the raw subscript error for
`time_in_market`. The [registry lookup](../../../R/walk-forward-selection.R#L117)
fails before the intended classed refusal. Fix the error path, list eligible
metrics and teach the [tie rule](../../../R/walk-forward-selection.R#L173).
The existing exclusions of cumulative and level metrics are deliberate.
A string end of `2025-02-09` yielded one anchored fold, an explicit
`2025-02-09T23:59:59Z` yielded two. Show the resolved [boundaries](../../../R/walk-forward-folds.R#L204)
and fold count. Defer extending constructors, ranking policy and date semantics.
I also confirmed missing test valuation flags against a current run-list
mark on the bar-native example. [Terminal evidence](../../../R/availability-results.R#L19)
only adds assumptions for active availability. Explain the scope and check
the disclosure against the linked run. Do not silently fill missing values.

## D · What travels with the file

The recipient verified the closed copy without TTR. The checksum stayed
unchanged. Four committed runs, the first purchase and the promotion note
were recoverable. A recipient can use `ledgr_run_info(s, id)$promotion_context`
without recreating the experiment. The SMA was configured but the order
preceded its earliest possible value. The [producer](capture.R#L270) confirms
that quantity alone drove the target. A recipient cannot infer that motive
from feature identity. The [stored preparation rows](../../../inst/design/contracts.md#L1854)
still lack a public reader. Distinguish configured, prepared and actually used.

The [gallery](capture.R#L303) promoted an in-memory candidate and [later saved](capture.R#L325)
the sweep as `pair`. I repeated both routes. Even after saving, the original
candidate’s source ID did not open. A candidate from the reopened `pair`
led back to both rows. [Saving under the original ID](../../../R/sweep-persistence.R#L259)
is another option. Teach this now. Label a source ID as selection provenance
until a saved artifact can be located. Never guess a link from similar rows.

C and D both lacked a way to list walk-forward sessions on a copy.
[The public readers](../../../NAMESPACE#L281) need the full ID. A run-name
prefix did not work. A promoted choice may supply the ID, but sessions
without promotion remain hard to discover. Prioritise a read-only inventory
over folders, arbitrary search or a new storage model.

## Recommended sequence

1. Correct stale guidance and the metric error. Preserve the useful run
   warnings, failed-row counts and links to detailed evidence. Test the
   existing 80-column examples against the proposed excerpts above.
2. Take a [focused Type 2 RFC](../../../inst/design/rfc/README.md#inspection-reporting-api)
   to the maintainer. Specify the minimum evidence for a decision, a fold
   comparison and a portable handoff. Compare current readers plus better
   printing with selectable summaries and a reusable structured result.
   Prefer short default displays and focused public R values. A single
   large summary would still need to serve incompatible scopes. Do not
   remove working readers on the basis of names or overlapping columns.
3. Investigate demonstrated repeat work in WS3 and WS9. On two folds and
   four candidates the score reader returned 90 × 28. [Folds, scores](../../../R/walk-forward-inspection.R#L87)
   and [candidate extraction](../../../R/walk-forward-inspection.R#L155) each
   read [the session, folds and scores](../../../R/walk-forward-inspection.R#L394)
   and check linked runs. Reuse an open result for local changes first.
   Measure initial verification and repeat selections separately before
   proposing filters or caching. Keep verification and read-only access.
   Defer Quarto, Shiny and any general query framework.

**Evidence limits.** Rechecked the assignment tables, the seeded gallery,
the copied promotion, both save routes, the fold cutoff and metric refusal.
No full package suite or timing campaign ran. No external users participated.
The valuation stop, absent action source and truncated failure are gallery
controls, outside the four independently exercised scenarios. This does
not close the wider WS11 audit or decide the RFC.
