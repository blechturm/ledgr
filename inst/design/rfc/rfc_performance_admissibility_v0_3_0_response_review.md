# Performance admissibility · response review

Role: record
Status: draft
Authority: Non-binding Stage 4 by the original seed author, Codex, 2026-12-28.
The maintainer supplied the [Stage 3](rfc_performance_admissibility_v0_3_0_response.md)
Type 2 brief. Independent author eligibility_response reviewed seed 50d82719.
One response, revision recommended. These are editorial dispositions for
seed v2, not maintainer decisions or an independent review of my own work.

| Response | Disposition and evidence |
|---|---|
| Separate attempts, prefix analysis, comparable population and the historical choice | Incorporate. Counts matter even after withholding. Retain all evaluations, stop reasons and achieved facts. A finite-only comparison and a review position answer different questions. |
| Trade leak and ordinal rank | Confirmed by rerunning the response snippet. Only the stopped row generated trades (+1 and 0), live and reopened. Naming it refused. The completed cash row was position 1 with missing Sharpe. [Separate trade case](../../../dev/spikes/performance_admissibility/trades.R) confirms one unqualified win. Include the same population issue here. Keep existing review semantics and teach an empty finite set. No automatic win was shown. |
| Typed completion block for every member | Prefer over the four-field seed. [Views](../../../dev/spikes/performance_admissibility/views.R) shows a join suffixing both statuses admits NA. Artificially relabelling just status made the stopped row rank first, enter filtering and form a singleton panel even though save refused. This materially tests contradictory evidence. It does not show automatic selection on untouched rows. Require positive admission twice. |
| Historical claim | Agree on a compact selection audit. The reviewer’s selected DONE repeat succeeded after removing six source qualifiers. By contrast [repeat](../../../dev/spikes/performance_admissibility/repeat.R) changed only two unselected rates to NA in a local copy. Same selected key and panel hash, yet ledgr_selection_conflict. Original retry preserved its audit. Do not mask old rows on read or infer historical source eligibility from a target. |
| Uniform withholding | Recommend, disclosing loss for unretained paths and training. A short completed sample remains a separate question. Preserve counts and raw observations where held. |
| Wide and trade exports | Revise silent omission to refusal for ambiguous wide defaults. Prefer completed-only trade defaults with explicit qualified stopped trade access over returning mixed trades by default. Existing code pooling trades might ignore a new column. Bring both choices to the maintainer. |
| Inspection and recovery | Incorporate error-first interpretation. Preserve evidence actually recorded. No obligation to capture lost worker state. Distinguish missing criterion, no test and invalid missing score rows. Keep recovery separate. |
| Investigative lineage | Retain direct runs in this release. [Windows](../../../dev/spikes/performance_admissibility/windows.R) recovered parameters by both fingerprints. Direct execution matched the prefix but requested January 14 instead of January 7. A linked incomplete test opened without extraction. Do not promise exact training replay. |

Proceed to revised seed and product decisions. No third correction, implementation or acceptance.
