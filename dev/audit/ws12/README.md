# WS12 · Editorial preparation and release lead handoff

## January 2 · NEWS and documentation cut proposal

**Hand-back to the lead.** Floating slot 10:59–11:05 CET on January 2,
released on push. Updates 131, 135 and 140. One session on `c5c2da2b9`.
No measurements, R, render, product edits or shared-file changes.

- [NEWS text for figure check and insertion](shared-copy.md#saving-runs-and-opening-verified-snapshots)
  uses only update 131. The short runs compare with v0.2.2, Schur with
  `19c05266`, first verified opening with `be7c1d87`. The current
  [sweep guide](../../../vignettes/sweeps.qmd) confirms that evaluating
  a grid does not commit a run per candidate. No causal attribution.
- [Stage E proposal](docs_cut_proposal.md) covers 28 current sources,
  the conditional Strategy Patterns split, help and release checks.
  Checked the source list, 15 direct help mappings and local link paths.
  Reconcile M1’s outstanding README lines 66–72 and the manual’s earlier
  hash rules before publication. Independent cut review and maintainer
  acceptance remain outstanding. The final render waits for freeze.

## January 1 · documentation refresh

**Hand-back to the release lead.** WS12 used the floating slot
09:27–09:38 CET on 1 January 2027, released on push. Updates 90–91,
95–96 and 101. Shared mode, one serial preparation session on
`a919d16d1`. No machine reservation or outstanding WS12 job.

- [Quickstart](quickstart.qmd), [Reading a Run](metrics-and-accounting.qmd),
  [the rotation](execution-semantics.qmd) and [the held-out test](walk-forward.qmd)
  now use the accepted completion and data disclosures. Route
  [README copy](shared-copy.md) through its owners.
- The [preparation patch](visible-setup.patch) extends the six earlier
  proposals. Apply only to an isolated copy for review. It includes
  Cash Distributions, the adapter, the session example and metric
  comparison. Reconcile overlapping drafts before any registered cut.
- [Execution and stale-page coverage](evidence.md#january-1-refresh).
  Local sources and plain console captures are in
  `<home>/ledgr-wt/ws12-refresh-a919d16d1/`. No new blocker.
  No shipping files, committed renders or shared authorities changed.
  The final render awaits the lead’s instruction on `ebc9cb24a` or
  its named successor.

## Update 89 · consolidated WS136 visual review

**Final visual acceptance granted on 31 December 2026.** The maintainer
accepted all ten review points on [WS136 at 36e892cf4](https://github.com/blechturm/ledgr/commit/36e892cf437857e98743ca97c4b6df42b9dfd9a0)
against the [consolidated review and evidence at 2e2bc4541](https://github.com/blechturm/ledgr/blob/2e2bc4541fa9fe7c925afa31f1ac062a4936ee22/dev/audit/ws12/evidence.md#ws136-consolidated-scratch-render).
This covers the financial overview and summary, focused completion,
narrow layouts, missing-value alignment, stop reasons, cash refusals
and economic-event disclosures. No further visual round requested.

The release lead owns qualification, integration and closure of WS136
and Cut 72, including the integrated checks and release of dependent
work. Existing review, test and evidence obligations, scope freeze,
resource budget and deferred work stand.

**WS12 next.** Once the lead assigns the slot, apply the
[article adjustments](ws136_editorial.md#update-87--data-limitations).
In Reading a Run, locate cash refusals below Closed Trades and use the
[completion labels](ws136_editorial.md#update-88--completion-view).
Regenerate affected examples from the designated installed integration
build. Keep production rendering in the release sequence.

Local review at `<home>/ledgr-wt/ws12-ws136-36e892cf4/index.html`
and the adjacent ZIP.

Floating slot 17:58–18:04 CET on 31 December, released on push.

## Update 86 · revised WS136 visual review

**Ready for maintainer review.** Open
`<home>/ledgr-wt/ws12-ws136-c038ad440/index.html` or extract the
adjacent ZIP. The index links ten places to inspect. The
[render checks](evidence.md#ws136-revised-scratch-render) cover five
changed articles and four small console cases. Update 85 retained
[the sentence](ws136_editorial.md) verbatim.

**Lead — one wording defect.** [The rotation](execution-semantics.qmd#can-a-completed-run-contain-a-refusal)
prints `1 cash refusals (insufficient_cash)` for BBB. The count is
right. [The shared line](https://github.com/blechturm/ledgr/blob/c038ad440/R/availability-results.R#L242-L248)
uses the plural for every positive count. Recommend singular for one.
Left the output unchanged. WS12 will replace “near the top” in Reading
a Run at the editorial pass. No merge or production refresh.

Floating slot released on push at 15:47 CET on 31 December.
Visual acceptance and qualification remain with the maintainer and lead.

## Updates 75 and 76 · WS136 scratch render

**Floating Codex slot released on this push (2026-12-31 12:20 +01:00).**
Start notice `4c603f6d9` at 12:14 CET. The
[rendered output and checks](evidence.md#ws136-visual-review) are
ready for maintainer visual acceptance on q12 `bc6e57f19` with
WS136 `4582198da`. Open
`<home>/ledgr-wt/ws12-ws136-bc6e57f19/index.html` or the adjacent ZIP.
No product change requested. The remaining vignette refresh is queued
separately. The update 53 notes below describe the earlier baseline.

## Update 53 · integrated preparation

**Lead — ready for the next reconciliation.** Merged integration
`c9ee62fb` at `5f63bc3a2`, preserving published history. Both
[installed scratch checks](evidence.md#integrated-preparation) passed.
[Nearby settings](sweeps.qmd) now chooses by rank and by ID beyond the
preview, then verifies the selection record. [Held-out results](walk-forward.qmd)
follows one named fold from live handle to saved ID. Kept the integrated
walk-forward and causal-history sources. The setup patch now preserves
their guarded cleanup.

- [NEWS copy](shared-copy.md#proposed-news-wording) covers the stable
  changes and identifies paragraphs already in integration. Updated the
  receipt and membership guidance and comparison links. WS135's exact
  codes and discovery routes stand.
- [Reference and help](help-proposals.md#reference-index-for-the-lead)
  include the installed topic check, proposed grouping, revised examples
  and supplied-connection advice. No shipping edits or integration request.
- **From the lead:** route shared copy and help through their owners,
  and name the next integrated build after Cuts 64 and 65. No blocker
  or additional maintainer decision on the stable material.

| Dependency | WS12 reconciliation |
| --- | --- |
| Cut 64 | Recheck metric admissibility, withheld reasons, score states, membership evidence, stored format, receipt and rebuild guidance. |
| Cut 65 | Check wide returns, trade access and exports against the same eligible runs before finalizing comparison and accounting examples. |
| WS136 after Cut 64 | Check the overview, summary lead and focused completion against installed output. Keep both corporate-action refusal counts distinct from cash refusals. Run info and the embedded completion block remain controls. |
| Integration and freeze | Revalidate the candidate and fold workflows. Reconcile shared copy with M1 and the lead. Execute in clean installations, verify both offline routes and links, render once on the frozen product, cold-read and pass receipt to WS13. |

The [visual handoff](presentation/handoff.md)
and [gallery](presentation/gallery.md) are prior design evidence.

**Accepted preview at 1f54caea.** Open `<home>/ledgr-wt/ws12-console-review/index.html`
or extract the adjacent ZIP. Includes the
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
- **Proposals.** [Visible setup and article repairs](visible-setup.patch),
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
| [Did I lose precision?](metrics-and-accounting.qmd#work-back-from-a-fill) | Direct verbs work. The tibble shows 65.5 for 65.52536585. Use a cents table in Reading and format the last price column for display in the two short fill examples. | Presentation choice, no precision loss. WS135 keeps selected explanation headings. |
| [Which studies would I disclose?](experiment-store.qmd#before-you-send-a-file) | Carry the only run ID forward and list archived runs, sweeps and sessions. | Inventory still requires multiple readers for each snapshot. |
| [Why can't I read a history window?](indicators.qmd) | Distinguish an instrument pulse from an experiment pulse. Supply a [cutoff example](help-proposals.md). | The two pulse forms look similar. Current-feature inspection works on both but the first lacks experiment history. |
| [Which decision did I ask about?](presentation/gallery.md) | Show outcome and both positions on a single complete row. | WS135 corrected the old clipped view. Keep the [installed evidence](evidence.md#ws135-scratch-render) and recheck with WS136. |
| [How do I inspect the five-day case?](sweeps.qmd#inspect-a-setting-you-chose-in-advance) | Expand the feature settings, require one completed match and use its ID in the review. | Cut 63 handles rank and ID. Parameter lookup still needs expansion and a uniqueness check. Route to v0.3.1. |
| [Which rule won the first fold?](walk-forward.qmd#how-did-the-winner-fare) | Join the admitted grid by session and both parameter hashes. Expand the settings. | A quantity alone can describe several rules. Recovering a window length requires knowledge of three identity fields. Route to v0.3.1. |
| [Which handles do I own?](walk-forward.qmd#finish-the-inspection) | Close the reopened test, then each live test handle before the snapshot. | Opening one stored run doesn't release handles from the original evaluation. Keep as lifecycle evidence. |

## Coordination and dependencies

- [Earlier assessment](https://github.com/blechturm/ledgr/blob/5649348a/dev/audit/ws12/README.md)
  and R2 dispositions stand. Preserve the current guides and essays.
  Keep advanced recovery, random-seed, calendar and strategy-memory
  examples pending the final contract and offline coverage review.
- The [review example](sweeps.qmd#which-window-ranked-first) uses the
  full ranking. The [fold example](walk-forward.qmd#open-the-test-by-its-id)
  keeps the stored ID lookup. Earlier compact-list warnings are historical.
- M1 keeps README correctness. Lead serializes shared wording, P4,
  reference and navigation. Frozen execution, full rendering, homepage
  exception, link checks, both install routes, cold read and WS13
  independent receipt remain separate. Production verification is pending.

**Earlier note on revision 67 links.** The short IDs are correct but
the full SHA links under `#ws12-workflow-evidence` have stale suffixes.
Use [accepted drafts](https://github.com/blechturm/ledgr/tree/dd246512e8f95603ae96f0cf5c514570fc40b062/dev/audit/ws12)
and [verification](https://github.com/blechturm/ledgr/tree/ee01b6e82cb6e218d3920e45b0f11ffd75eea177/dev/audit/ws12).
Please reconcile the same prefixes wherever expanded. The macro-plan
failed-sale example still names retired `ledgr_run_completion(bt)`.
[Execution draft](execution-semantics.qmd) verifies its intent with
`summary(bt, what = "completion")` and the reopened diagnostics.
