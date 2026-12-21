# WS11 research exercise for v0.3.0

Role: living, facilitator's notes for the [public surface audit](ws11_surface_audit.md).
Status: draft, 2026-12-21, based on release/v0.3.0 at `b9fa01ad` (Cut 50).
Authority: non-binding input to [WS11](macro_plan.md#ws11-surface-and-cran-preparation-h4-h1-c10-c9-u3).
Mode: Type 2 research. No assignment has run on this draft. No cut or API decision.

**Can a colleague explain and reproduce a portfolio decision using public ledgr alone?**
First ask whether a fresh reader can tell two apparently
identical outcomes apart using only the stored runs. If the supplied build
cannot reopen a verified control, isolate the setup or product failure before
drawing conclusions about usability. Never substitute the author's answer.

## Prepare the handoff

- Reuse the [six earlier exercises](../../../dev/spikes/research_ux/design_inputs.md)
  as leads. Recheck the small cases on the same installed release build as
  the participants. Keep prior results, prototypes, scripts and this page private
  from them. The earlier [paired trial](../../../dev/spikes/research_ux/paired/README.md)
  left human readability open. An agent finding a route cannot settle that question.
- Use three fresh sessions without shared history or repository access. Supply only
  the individual assignment, local R, installed exports, matching public help and
  articles, scratch space and the inputs below. No internal calls, SQL, development
  checkout, internet or coaching. Preserve the first answer before offering help.
  The maintainer owns each [brief](../rfc_cycle.md#briefs) and considers any
  agent-drafted framing together with its response. These are research participants,
  not independent sign-offs on their own work.
- Prepare verified scratch copies and give neutral labels. Close writers before
  transfer. Keep private data, paths, scripts containing vendor values and raw
  output local to the authorised environment. Use a fresh compatible Sharadar
  slice. Leave the production lake untouched. If the slice is unavailable,
  continue the public cases and leave the real-data question explicitly open.

## Three assignments covering the [six tasks](../ledgr_roadmap.md#research-ux-completion)

**A. Strategy author (1, 2).** Supply calendar, venue, price basis and bars from the
[missing-session case](../../../dev/spikes/research_ux/indicator.R), stripped of
code and answers. Ask for the three-session median strategy and the first trade.
Start with USD 1,000, no positions or costs. Target two shares at a median
of at least 15 and zero otherwise, including an unavailable median. Decide
at the close for the next open. Ask for a prediction before the run. Compare an
independent R calculation with the full dated series, including initial warm-up
and the gap, first without carry and then under defaults. Check whether a
different input policy, a different clock or a numerical error explains any
disagreement. Keep the [two-output example](../../../dev/spikes/research_ux/technical.R)
for follow-up if aligning several series is the actual obstacle.

**B. Portfolio researcher (3, 5, producer for 4 and 6).** Supply the mandate
below, a small public case and a local point-in-time Sharadar universe with
dated membership, sessions and explicit price basis. Lock the universe rule,
seed, periods and selection criterion before seeing returns. Give exact venue
session bounds and IDs. Include at least 127 earlier sessions, then twelve
complete training months and three later test months. Provide a training-only
snapshot first. Release the extended snapshot after selection, with the same
training inputs and knowledge cutoffs. Check the common prefix independently.

- At the first session close each month rank buyable members by trailing
  63- or 126-session price return (close ratio minus one). Require complete
  positive closes without carry. Break ties by ascending ID in C order.
  Normalise inverse volatility weights over up to five leaders. Use the
  positive sample standard deviation of the last 20 simple daily returns.
  Exclude invalid estimates before ranking. Hold if none qualify.
- Start flat with USD 100,000. Replace eligible holdings, request exit of
  leavers, reserve positions that must be kept and invest 98% of remaining
  equity in whole shares. Attempt execution next open with a 5 bp notional
  fee per fill. Use the promoted run's first scheduled change of holdings
  after initial investment for both B and C. If absent, document that and
  use the public rotation. Separate reference weights, intended dollars,
  sizing closes, rounded targets, risk changes, fills, fees and residual cash.
  Compare target and actual positions at the same closing marks before
  attributing the difference to later price moves. Label author calculations.
- Retain both candidates' training returns. Maximise annualized return among
  finite completed rows. For a tie promote the shorter lookback and disclose
  any difference from the [fold's candidate-key ordering](../../../R/walk-forward-selection.R#L175-L181).
  Save and reopen the sweep. If neither qualifies, report no selection and
  skip promotion and testing. Otherwise promote the selected candidate on
  training data with a reason and reconcile returns.
  Check the training criterion in one [walk-forward fold](../contracts.md#contract-execution-walk-forward-folds)
  with a fresh flat test opening. Compare actual scoring bounds, inputs and
  parameters across the two studies. Investigate disagreement before claiming
  replication. Promotion is in-sample. Report which candidates actually ran
  out of sample. Use the [small selection case](../../../dev/spikes/research_ux/selection.R)
  to isolate ambiguity in a reader's interpretation.

**C. Independent reader (4, 6, check on 3 and 5).** Give store locations and
snapshot, run, sweep and session IDs only. Start with the [two zero-fill runs](../../../dev/spikes/research_ux/handoff.R).
Then hand over B's closed stores and the controlled variations below without
revealing which is which. Ask for an explanation of the same rotation, the
selection and the surprising outcomes. Record where the reader started and
what the summary alone settled. Separate recorded facts, arithmetic, stored
source and unknown motives. Inspect source as text only after saving the first
account. Never execute recovered code during inspection.

After collecting C's independent account, release B's R and mandate. Ask what
changed. Have C reproduce the selected result in fresh scratch from reviewed,
trusted inputs, checking parameters, schedule, dependencies, trades, cash,
equity and returns. A reopened result or an existing run ID alone cannot prove
a fresh computation. Keep any difference, missing prerequisite or refusal.

## Control the cause of a missing purchase

Use one public miniature of B's rotation for tasks 3, 4 and 6. Start at the
sizing decision with ten shares of A marked at USD 10, USD 1 cash and B at
USD 10.90. Supply B as the sole selected name with weight one. Use the same
allocation rule and fees. First try unchanged opens, then vary only B's open
to USD 12, only the fee to 200 bp, or only A's ability to sell at the open.
Keep the decision inputs fixed and any new halt unknowable at the close.
For a final contrast, add a halt on B at execution to the gap case.
Give the portfolio researcher the public inputs and fee for each case.
Confirm the intended contrasts by execution before using them. These are
proposed inputs. No outcomes have been measured.

Compare the reader's account with independent sizing and cash arithmetic,
the [affordability rules](../contracts.md#contract-availability-affordability)
and the [existing explanation example](../../../vignettes/survivorship-bias.qmd).
Follow proceeds actually received, cash when B was considered, primary versus
secondary reasons and the completion count. Distinguish no request, refusal,
hold and later request. Check joins across instruments and decision and
execution times. Retain one reproducible public example for WS12 if it works.

## What goes back to WS11

**Facilitator follow-up, 2026-12-21.** Keep the unaided reader exercise
at a stable location. Separately test [portability](macro_plan.md#ws11-portability)
with the fictional week store. In preparation on Cut 50, a closed copy
verified and listed both runs. Once the original temporary directory
expired, reading completion on the copy tried to attach the old file
(`R/backtest-handle.R:186-195`, `R/snapshot-source.R:14-28,47-48`).
Creating the runs at the final path allowed a second process to read them.
Keep this as a failing handoff case. A successful read at the original
location cannot establish portability. Use synthetic data for transfer tests.

Collect each researcher's runnable R, first interpretation, supporting calls
and rows, failed approaches and unresolved questions. Have the facilitator
check the inputs independently. For a wrong answer or costly workaround,
record the consequence and the smallest successful public recipe. Separate
incorrect economics, missing evidence, awkward composition, discovery and
inherent research choices. An honest unknown beats an invented explanation.

Follow up on the same portfolio with equivalent and changed execution settings,
their sources, precedence and [identity](../contracts.md#contract-execution-identity),
including omitted holdings under rebalance and adjust. Test an ordinary R
transition helper and the [existing substantial estimator](../../../vignettes/minimum-variance.qmd)
against [preflight, recovery](../contracts.md#contract-strategy-reproducibility)
and fresh workers. Preserve mutable-state rejection. Keep these directed
checks out of the unaided assignments.

Return actual callers and working alternatives to the [surface audit](ws11_surface_audit.md#first-candidates-not-removals).
Reconcile exports, adapter dependencies and the core boundary there. A helper
gap goes to the [due RFC](../rfc/README.md#strategy-helper-bundles).
Any new prototype or comparison follows the [spike protocol](../spike_protocol.md).
Decide what merits a cut only after examining the evidence.
