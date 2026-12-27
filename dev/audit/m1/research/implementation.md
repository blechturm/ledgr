# Implementation proposal · direct diagnostic source agreement

Draft for cut review. [Accepted direction](../../../../inst/design/rfc/rfc_diagnostic_panel_source_v0_3_0_synthesis.md#direct-panel-agreement)
at 32b7fe38 and [verification](../../../../inst/design/rfc/rfc_diagnostic_panel_source_v0_3_0_synthesis.md#direct-panel-verification).
One independent workstream, one ticket after both original M1 checks.
No implementation or ticket authority here. Sequence only via tickets.yml.

## Why this remains separate

Run `Rscript --vanilla dev/audit/m1/research/direct.R --require-refusal`
and [probe.R](probe.R) from this branch against the installed candidate
before changes. Repeat on the registered parent. The historical d22beb29
witness accepts missing, renamed, malformed and swapped metadata without
changing the snapshot. Uniformly relabelling negative summary rows can
reverse both numeric decisions while satisfying the row check. Only
modified evidence has exhibited the fault. The accepted RFC adds the
direct source requirement. The original two checks remain unchanged.

## Proposed ticket and proof

Under [business objectives](../../../../inst/design/contracts.md#contract-result-business-objectives)
require the full native diagnostic at threshold construction. In
R/business-objective.R, before freezing records, require exactly one
metadata, panel and panel_hash at each respective native list level.
Use exact matching. Reject malformed containers and missing, duplicated,
prefix-only, missing-value, blank, noncharacter, nonscalar, dimensioned or
conflicting direct identities with both ledgr_invalid_diagnostic_threshold
and ledgr_invalid_args. Preserve the exact agreed summary scalar. No
coercion or fallback. Do not recurse into subordinate diagnostics.

Extend test-business-objectives.R with focused examples. Use direct.R
and the economic control for broader variants. Exercise DSR probability,
MinTRL length and both status columns with the same labels and IDs.
Distinguish a swapped direct field, a relabelled uniform summary and
mixed rows. Cover explicit trials and two-cluster DSR. A subordinate hash
alone changes nothing and cannot rescue a missing direct hash. Inspect
both error classes. Compare intact retained, reopened and equivalent
user inputs before and after for score and eligibility equality and
identical snapshot, source, criterion and objective hashes. A coherent
foreign panel constructs and fails only against the wrong sweep at
R/sweep-filter.R:211-231. Preserve selection and promotion refusals.

Consolidate the new precondition and limits in contracts.md and objective
help in the owning cut. Keep saved records and existing snapshot verification,
format, valid identities, diagnostic producers and API intact. One small
native path check per criterion. No candidate loop, recomputation or H110.
Coordinate contracts and generated help with the current packet owner.

## Qualification

Independent cut review for coverage then grouping. One Type 1 close
review after the sole ticket. Use the accepted RFC, public probes, relevant
topics, debug-on suite, debug comparison, installed production controls,
package build and check. Reconcile index entries on registration and
consolidation. No dependency on the reopening fix or inspection API.
No official numbers in this draft pending coordination.
