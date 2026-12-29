# WS12 · Editorial preparation and release lead handoff

The maintainer accepted the second checkpoint and the composition bar.
[Update 21](https://github.com/blechturm/ledgr/blob/b434431c/dev/release/v0.3.0/messages.md)
authorizes broader preparation. Drafts **e96d4c76** on
`prep/ws12-v0.3.0` include integration **b5f06b03** by merge.
Preserve the published history. [Execution evidence](evidence.md)
covers the installed **3c64111e** product, including Cut 66.
Only `dev/audit/ws12/` differs from the base. No product, identity,
shipping, dependency, gate or allocation changes. No integration request.

**Private preview.** Under the shared user profile open
`ledgr-wt/ws12-review-e96d4c76/index.html` or extract the adjacent ZIP.
Six targeted pages, 51 chunks. The approved bar uses recorded values,
ggplot2 and the website's light colours. No further figures proposed.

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
| [What actually filled?](quickstart.qmd#follow-two-decisions) | Use the returned attempt time and instrument inside one run. | Quantity held, quantity requested and quantity traded have different meanings. Actual fill terms still need another read. |
| [What could I afford?](metrics-and-accounting.qmd#where-was-the-money) and [what if the price changed?](experiment-store.qmd) | Reuse the decision key. Count cash once and calculate with unrounded values. | Both pages reconstruct cost. The decision balance alone can't establish cash at every step. [A failed sale](execution-semantics.qmd) shows why the order matters. |
| [Did I lose precision?](metrics-and-accounting.qmd#work-back-from-a-fill) | Direct verbs work. The tibble shows 65.5 for 65.52536585. Use a cents table in Reading and a final data-frame display in the two short fill examples. | Presentation choice, no precision loss. Explanation selection can abbreviate target and position headings. |
| [Which studies would I disclose?](experiment-store.qmd#before-you-send-a-file) | Carry the only run ID forward and list archived runs, sweeps and sessions. | Inventory still requires multiple readers for each snapshot. |
| [Why can't I read a history window?](indicators.qmd) | Distinguish an instrument pulse from an experiment pulse. Supply a [cutoff example](help-proposals.md). | The two pulse forms look similar. Current-feature inspection works on both but the first lacks experiment history. |

## Coordination and dependencies

- [Earlier assessment](https://github.com/blechturm/ledgr/blob/5649348a/dev/audit/ws12/README.md)
  and R2 dispositions stand. Preserve the current guides and essays.
  Keep advanced recovery, random-seed, calendar and strategy-memory
  examples pending the final contract and offline coverage review.
- Drafts use the current complete sweep for a pre-specified setting.
  Teach direct winner extraction after Cut 63. Keep the full population.
  Recheck metric eligibility, format, receipt and exports after Cuts
  61 and 64–65, promotion context after 67, fold slots and cleanup
  after 68, membership and connection boundaries after 69–70.
  No claims on pending shapes. The fold example follows `test_run_id`.
- M1 keeps README correctness. Lead serializes shared wording, P4,
  reference and navigation. Frozen execution, full rendering, homepage
  exception, link checks, both install routes, cold read and WS13
  independent receipt remain separate. No new maintainer decision.

**Lead action on revision 67 links.** The short IDs are correct but
the full SHA links under `#ws12-workflow-evidence` have stale suffixes.
Use [accepted drafts](https://github.com/blechturm/ledgr/tree/dd246512e8f95603ae96f0cf5c514570fc40b062/dev/audit/ws12)
and [verification](https://github.com/blechturm/ledgr/tree/ee01b6e82cb6e218d3920e45b0f11ffd75eea177/dev/audit/ws12).
Please reconcile the same prefixes wherever expanded. The macro-plan
failed-sale example still names retired `ledgr_run_completion(bt)`.
[Execution draft](execution-semantics.qmd) verifies its intent with
`summary(bt, what = "completion")` and the reopened diagnostics.
