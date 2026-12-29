# Cut 63 proposal · select from the reviewed population

Role: record
Status: draft
Authority: For independent cut review and maintainer approval. WS125,
LDG-3447 reserved only. The lead registers through tickets.yml after approval.

[Q6](../../../inst/design/rfc/rfc_performance_admissibility_v0_3_0_synthesis.md#3-choose-within-the-review-q6)
and its Section 8 witnesses apply after the accepted WS124 close. Integration
65ac3a8d contains Q1 on schema 136. No dependency on WS123 or a format
change. One ticket and one independent Type 1 close cover the new dispatch,
its validation, help and evidence. A method that merely forwards to the
first row would claim a choice the researcher never made.

## Installed starting point

Windows R 4.6.1, ledgr 0.3.0 installed from 65ac3a8d in an isolated
library on E, debug off before load. From this checkout with that library first:

```r
source("dev/audit/m1/common.R")
verify()
source("dev/spikes/performance_admissibility/review.R")
```

[Probe](../../spikes/performance_admissibility/review.R) on live and reopened
sweeps displayed one of three ranked rows, in grid order 3, 1, 2. Direct
review and compact top extraction both refused with
`ledgr_invalid_sweep_candidate_input`. Explicit ranked position 2 and its ID
returned identical candidates and equal promotion audits. This cash
benchmark has undefined Sharpe. The key ran once per review. Moving that
same ID to the original grid retained the reproduction key but changed
position to 1 and retry raised `ledgr_selection_conflict`. Repeating with
`tibble::new_tibble(lapply(sw, identity), nrow = nrow(sw))` in the input
list gave the same results with NULL candidate sweep_meta. Check that the
detached ranking has only names, row.names and class attributes.
`as_tibble(sw)` alone retained sweep attributes here. A singleton with
no finite Sharpe accepts implicit first on the ordinary table. Preserve
that default there alone. See [independent review](cut63-review.md).

## LDG-3447 · explicit choice

- Register one S3 method for `ledgr_candidate(review, which)`. Require an
  explicit positive whole in-bounds scalar position in the full ranking
  or a single exact nonempty ID matching once, even for one row. Reject
  omission, malformed or ambiguous selectors, empty rankings, unused
  arguments including allow_failed, and issue-only IDs. Check scalar shape
  and bounds before coercion
  (matrix(2) and 1e15 must give classed refusals without warnings). Use classed
  argument, missing-choice and invalid-evidence refusals consistent with
  [ordinary extraction](../../../R/sweep.R#L524-L597). A warned DONE member
  in both tables stays selectable. Never pick from top or issues.
- Check exact unique components, native shapes, positive preview limit,
  rank text, consecutive integer ranks and coherent counts. Reconcile
  attempted, DONE, failed and incomplete with ranking and issue populations.
  Count each warned DONE row once, including joined repeats. With grid
  rows 1, 1, 2 and a warning on row 1, retain all three positions. A
  repeated ID refuses by ID, while explicit position remains valid.
  Preserve frozen and assumed disclosures. Counts
  and settings cannot authorize a choice. Validate all ranked members
  under [Q1](../../../R/promotion-members.R#L17-L40) and require every one
  eligible DONE, including hidden alternatives. Ordinary ordered views may
  still contain valid failed and incomplete alternatives.
- Check the [preview projection](../../../R/sweep-review.R#L78-L99) against
  exactly the first min(n, ranked size) rows in order. Require the projected
  standard fields available from that view. Compare all shared native fields
  exactly including IDs, positions, flags, scores, typed missing values,
  seeds, completion and any additional ranking columns present. Respect the
  existing transformation to strategy and feature settings text. Never
  compare text to native inputs or recover evidence from it. Reject stale or
  contradictory previews with guidance to rebuild. No proof of the original
  sort from arbitrary mutable data. Never parse or reevaluate rank_by.
- Reuse the ordinary extraction body once on the intact ranked table.
  Consume its existing eligibility result for the review-specific all-DONE
  requirement. Avoid a second admission pass, a second copy of the ranked
  view or per-candidate R iteration. Keep preview work proportional to rows
  shown. No additional storage, SQL, registration, execution or ranking.
  Preserve argument forcing and caller RNG. Preserve Q1 revalidation at
  promotion including retry. No change to ordinary diagnosis, filter refusal
  or walk-forward method. Resolve overlapping help and S3 registration
  against the lead's current Cut 66 print and Cut 67 reader changes.

## Proof and integration

Extend [restoration](../../../tests/testthat/test-fills-and-sweep-restoration.R)
and [candidate evidence](../../../tests/testthat/test-candidate-evidence.R)
where each claim belongs. Require installed red then green. On live,
saved/reopened and plain reviews compare each selector with explicit
ranked-table extraction by exact candidate and compact audit, including
order, position, row, parameters, feature settings, draw and lineage or
its absence. Retry the same run through both routes, preserve the
original-grid conflict, prior binding and timestamps, and verify no new
execution. No economic, parameter, reproduction-key, context, session,
snapshot or format change. Verify these claims on the integrated build.

Exercise the pipe, selection beyond n, warning overlap, singleton and
empty populations, tied, all-missing and mixed keys, arbitrary nonnumeric
and counted expressions, RNG, and explicit undefined benchmark. Refuse
ambiguous IDs, stale preview and counts, duplicate fields, broken ranks,
hidden failed or incomplete rows and contradictory terminal evidence.
Preserve existing observer and selection controls. Confirm Cut 66 display
clipping and settings order have no selection effect. Recheck after
WS126 and WS127. Run affected topics, full debug suite, debug comparison,
production probes, installed correspondence, build, package checks and
applicable release gates under [test rules](../../../tests/README.md#running-the-suite).
Coordinate heavy work with the lead. Escalate design gaps to Type 2.

Update [candidate evidence](../../../inst/design/contracts.md#contract-promotion-candidate-evidence),
[eligibility](../../../inst/design/contracts.md#contract-promotion-selection-status)
and [restoration](../../../inst/design/contracts.md#contract-result-fills-and-sweep-restoration)
against the unchanged [commit rules](../../../inst/design/contracts.md#contract-promotion-commit).
Regenerate affected generic and review help and NAMESPACE in implementation.
Show `sw |> ledgr_sweep_review(desc(sharpe_ratio), n = 1) |> ledgr_candidate(2)`
with enough eligible rows. WS12 teaches which comparison population survives,
display versus selection scope and explicit choice versus statistical
eligibility. Screen a numeric criterion for finite scores and handle an
empty set before claiming an optimum. No additional accessor or optimizer.
