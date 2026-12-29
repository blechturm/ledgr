# WS12 · Editorial preparation and release lead handoff

**Lead, updates 28–29 acknowledged.** Please reconcile the provisional
Cut 72 proposal against [the updated technical handoff at 91634f20](https://github.com/blechturm/ledgr/blob/91634f20/dev/audit/ws12/presentation/handoff.md).
The [decision record](https://github.com/blechturm/ledgr/blob/c8182031/dev/release/v0.3.0/maintainer_decisions_2026-12-29.md)
sets high priority for the pulse, full summary opening and focused
completion. Only the valuation opening is conditional. The overview,
snapshot and explanation family are essential. Run displays follow
M1's metric decisions. Keep full rendering for the frozen product.

**Updates 24–27.** Visual direction and twelve drafts accepted
at **1f54caea**. Please proceed with the bounded implementation proposal
using the [updated priorities and field mapping](presentation/handoff.md).
The [gallery](presentation/gallery.md) at **bad8a4e8** remains historical
evidence. The new handoff supersedes its approval status and priorities.
Coordinate with M1 on Cut 64 before refreshing output. Production
acceptance follows an installed comparison. The Cut 43 window has closed.
The maintainer lifted the R hold. Light serial checks have resumed.

Integration **a4813f38** registers Cuts 63, 69 and 70. Its installation
inputs match the prior product. WS12 retains merge base **b5f06b03**
and installation **3c64111e** including Cut 66. [Execution evidence](evidence.md) distinguishes
live prints and review-only layouts. No product, shipping, dependency,
contract or allocation changes. No integration request.

**Accepted preview at 1f54caea.** Open `ledgr-wt/ws12-console-review/index.html`
under the shared user profile or extract the adjacent ZIP. Includes the
twelve revised guides with installed output, the console gallery,
three labelled alternatives and plain transcripts.

**Editorial decisions.** Quickstart uses seven short chunks so the
refusal, purchase, fill and cleanup each get an immediate explanation.
The alternative authoring style and conflicting weights follow the
main investigations. Reading brings the approved bar forward. Receipt
leads to a separate sender checklist and controlled price change.
Import links directly to the correction. Indicators starts with the
native SMA. Reproduction shows the match before restoration advice.
Use tables for the failed rotation at common marks, the changed fill
mix, the three neighbouring settings and the train/test timeline. Three
scores are easy to compare directly and don't support interpolation.
No new figure proposed under M7.

- **Learn.** [Quickstart](quickstart.qmd) → [Strategy Basics](strategy-development.qmd)
  → [Portfolio Targets](strategy-authoring-tools.qmd) → [Reading a Run](metrics-and-accounting.qmd).
- **Inspect and repeat.** [Experiment Store](experiment-store.qmd),
  [Import](data-input-and-snapshots.qmd), [Indicators](indicators.qmd),
  [Execution](execution-semantics.qmd), [Reproducibility](reproducibility.qmd).
- **Compare and evaluate.** [What a Comparison Establishes](research-workflow.qmd),
  [Nearby settings](sweeps.qmd), [Held-out results](walk-forward.qmd).
- **Proposals.** [Six visible-setup repairs](visible-setup.patch),
  [discovery, wording and four worked help examples](help-proposals.md),
  [README, NEWS and navigation](shared-copy.md). The patch is against
  the existing sources. Carry the script example into the approved
  patterns material when splitting Portfolio Targets. Don't apply that
  hunk over the replacement tutorial.

## Research questions for future routing

For [revision 67](../../../inst/design/ledgr_roadmap.md#ws12-workflow-evidence).
No new product work requested. No correctness defect found in the
tested table operations.

| Question and example | Teaching change | Remaining friction |
| --- | --- | --- |
| [Which purchase failed?](metrics-and-accounting.qmd#which-purchase-failed) | Filter the explanation history and keep the earliest row. It retains its class and all 23 columns. | Diagnostics still needed across instruments. Explanation `ts_utc` becomes `decision_ts_utc` there. |
| [What actually filled?](quickstart.qmd#what-does-a-successful-purchase-look-like) | Use the returned attempt time and instrument inside one run. | Quantity held, quantity requested and quantity traded have different meanings. Actual fill terms still need another read. |
| [What could I afford?](metrics-and-accounting.qmd#where-was-the-money) and [what if the price changed?](experiment-store.qmd) | Reuse the decision key. Count cash once and calculate with unrounded values. | Both pages reconstruct cost. The decision balance alone can't establish cash at every step. [A failed sale](execution-semantics.qmd) shows why the order matters. |
| [Did I lose precision?](metrics-and-accounting.qmd#work-back-from-a-fill) | Direct verbs work. The tibble shows 65.5 for 65.52536585. Use a cents table in Reading and format the last price column for display in the two short fill examples. | Presentation choice, no precision loss. Explanation selection can abbreviate target and position headings. |
| [Which studies would I disclose?](experiment-store.qmd#before-you-send-a-file) | Carry the only run ID forward and list archived runs, sweeps and sessions. | Inventory still requires multiple readers for each snapshot. |
| [Why can't I read a history window?](indicators.qmd) | Distinguish an instrument pulse from an experiment pulse. Supply a [cutoff example](help-proposals.md). | The two pulse forms look similar. Current-feature inspection works on both but the first lacks experiment history. |
| [Which decision did I ask about?](presentation/gallery.md) | Show outcome and both positions on a single complete row. | The current 48-column view loses the reason and both target and result. Visual direction accepted. Verify after implementation. |
| [How do I inspect the five-day case?](sweeps.qmd#inspect-a-setting-you-chose-in-advance) | Match the feature value and completed status in the full sweep and require one row. | Even ranked extraction won't resolve a pre-specified parameter. Mapping a list column to a source row invites mistaken rank substitution. Route to v0.3.1. |
| [Which rule won the first fold?](walk-forward.qmd#how-did-the-winner-fare) | Join the admitted grid by session and both parameter hashes. Expand the settings. | A quantity alone can describe several rules. Recovering a window length requires knowledge of three identity fields. Route to v0.3.1. |
| [Which handles do I own?](walk-forward.qmd#finish-the-inspection) | Close the reopened test, then each live test handle before the snapshot. | Opening one stored run doesn't release handles from the original evaluation. Keep as lifecycle evidence. |

## Coordination and dependencies

- [Earlier assessment](https://github.com/blechturm/ledgr/blob/5649348a/dev/audit/ws12/README.md)
  and R2 dispositions stand. Preserve the current guides and essays.
  Keep advanced recovery, random-seed, calendar and strategy-memory
  examples pending the final contract and offline coverage review.
- Drafts use the current complete sweep for a pre-specified setting.
  Teach direct winner extraction after Cut 63. Keep the full population. Reconcile exclusions and stable regions after 62.
  Recheck metric eligibility, format, receipt and exports after Cuts
  61 and 64–65, promotion context after 67, fold slots and cleanup
  after 68, membership and connection boundaries after 69–70.
  No claims on pending shapes. The fold example follows `test_run_id`.
- M1 keeps README correctness. Lead serializes shared wording, P4,
  reference and navigation. Frozen execution, full rendering, homepage
  exception, link checks, both install routes, cold read and WS13
  independent receipt remain separate. Production verification is pending.

**Lead action on revision 67 links.** The short IDs are correct but
the full SHA links under `#ws12-workflow-evidence` have stale suffixes.
Use [accepted drafts](https://github.com/blechturm/ledgr/tree/dd246512e8f95603ae96f0cf5c514570fc40b062/dev/audit/ws12)
and [verification](https://github.com/blechturm/ledgr/tree/ee01b6e82cb6e218d3920e45b0f11ffd75eea177/dev/audit/ws12).
Please reconcile the same prefixes wherever expanded. The macro-plan
failed-sale example still names retired `ledgr_run_completion(bt)`.
[Execution draft](execution-semantics.qmd) verifies its intent with
`summary(bt, what = "completion")` and the reopened diagnostics.
