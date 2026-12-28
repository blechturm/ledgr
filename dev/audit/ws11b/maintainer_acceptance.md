# WS11b — Maintainer acceptance, implementation preparation and allocation (verbatim, 2026-12-28)

I have reviewed the revised synthesis at 84b542ec, including the independent Type 2 response, challenge dispositions, implementation proposal, revised C10 decision, deferrals and M1 revalidation inventory.

I accept the revised WS11b synthesis, the independent challenge dispositions and the proposed P1–P5 scope for v0.3.0.

The investigation and design phase may proceed to formal acceptance recording, coordinated cut preparation and implementation review.

The existing governance process and v0.3.0 scope freeze remain in force.

## 1. Accepted implementation scope

### P1 — Promotion-context reader

Accepted as revised.
- Resolve the requested run within the experiment's snapshot.
- Preserve the selective promotion-context read.
- Refuse unknown, foreign-snapshot and orphaned run IDs using the existing applicable condition.
- Preserve malformed and incompatible evidence refusals for valid owners.
- Correct the meaning of NULL in all three applicable readers.
- Preserve committed runs following failed promotion-audit writes.
- Preserve compact audit encoding, retry equality and existing identity semantics.

Retain all proposed witnesses and the planted-fault control.

Sequence after Cut 62 integration. Revalidate after Cut 63 and the subsequent relevant M1 changes.

### P2 — Varying sweep settings first

Accepted as revised.

Judge variation on the actual printed preview rows using already-projected values and the existing display ordering.

Preserve:
- Stable projection order within groups.
- Visible missingness as a meaningful distinction.
- Existing clipping semantics.
- Existing width and row budgets.
- Candidate ordering, identity, ranking and returned values.
- Existing behaviour where only one row is displayed or variation occurs exclusively outside the preview.

Avoid additional full-population scanning.

Retain the proposed console witnesses, planted-fault control and large-sweep cost measurement.

Coordinate the shared R/sweep.R and R/sweep-review.R surfaces with M1 before implementation.

### P3 — History-frame structural integrity and presentation

Accepted as revised.

Implement the bounded print fallback, exact column-name and type checks, long-layout value and source validation, and classed helper refusals.

Preserve the distinction between originating-read metadata and the contents of a subsequently transformed frame.

The rich header must accurately qualify its claims. Structural validity cannot authenticate arbitrary edits to values.

Retain:
- Valid long-layout reordering.
- Supported appended columns.
- Existing intact-frame behaviour.
- Strict metadata-helper validation.
- Ordinary bounded tabular fallback where the rich presentation cannot be justified.

Measure the cost of the consistency checks on representative large frames.

If the full axis scan is materially expensive, return the measured trade-off and the narrowest safe alternative. Do not retain a misleading header merely to reduce print costs.

No general dplyr integration, reconstruction framework, additional dependency or S3 redesign.

### P4 — NEWS accuracy and standing removal rule

Accepted as revised.

Route delivery through WS12.

Correct the missing fact-constructor provenance removal entry and document the appropriate replacement.

Adopt the standing obligation in the release playbook's release-notes guidance. It covers removed or renamed public functions, arguments, classes, conditions and documented result-shape breaks, including P5.

Name the replacement or migration direction where applicable.

Preserve the existing pre-CRAN compatibility policy. No additional automated compatibility gate, mandatory deprecation period or compatibility guarantee.

### P5 — Fold-aligned walk-forward test runs

Accepted as revised.

Implement a plain named list aligned with the validated recorded fold prefix.

The required invariants are:

```r
length(wf$test_runs) == nrow(wf$folds)

identical(
  names(wf$test_runs),
  as.character(wf$folds$fold_seq)
)
```

Each non-`NULL` entry must correspond to the recorded test run of that fold.

Preserve:
- Live backtest handles.
- Reopened run ID strings.
- Explicit NULL positions for unavailable tests.
- Existing test exposure and scoring-status policies.
- Existing compact acquired-handle collection for unwind.
- Existing ownership, interruption, recovery and publication semantics.

Add the missing stored-reader validation that recorded fold sequences form a contiguous prefix beginning at one, including appropriate handling of valid empty prefixes.

Refuse invalid evidence through the existing condition architecture.

Use a shared private constructor where appropriate. No run should be opened solely to populate the collection.

Document the following explicitly:
- NULL means that no test is exposed through this collection for the recorded fold.
- A failed fold may nevertheless have an associated committed run.
- Unknown character names also return NULL under ordinary R list semantics.
- Numeric alignment applies to the originally returned object.
- length() now counts recorded folds.
- Available-only iteration requires filtering.
- Cleanup must respect actual resource ownership.

Migrate all affected maintained callers identified by the challenge, including tests, examples, vignettes and development scripts.

Preserve the proposed executable witnesses and positive controls, including planted sequence gaps, leading unavailable folds, terminal failures, partial execution, failed scoring, interruption, publication rollback and copied stores.

Sequence after the integrated Cut 61 recovery work. Coordinate shared lifecycle surfaces with M1.

No new export, public class, stored-format change, execution path or identity change.

## 2. Accepted C10 decision

I accept the revised C10 decision, items 1–11, including the independent challenge dispositions.

Record the accepted direction in:
1. An operative, dated maintainer acceptance record containing the accepted decision items and their boundaries.
2. A maintainer manual article explaining the architectural reasoning, alternatives and maintenance consequences.
3. A decisions.md entry pointing to the exact operative sections while outstanding obligations require it.
4. The relevant roadmap and macro-plan references, replacing the obsolete ADR requirement with the accepted core-boundary decision.
5. The existing authoritative contracts and RFC records where applicable.

Preserve the distinction between operative requirements and explanatory guidance.

Do not revive the recurring ADR process.

### Clarification to item 9

Reconcile the current wording concerning parameter binding and shared segment dispatch.

Custom indicator definitions already participate in supported parameter binding and segment dispatch. Certified provider integration additionally owns certification and attestation responsibilities.

Make the accepted text internally consistent on that distinction.

### Additional retained decisions

- Companion-owned integration checks against installed ledgr are permitted.
- Core installation, execution and qualification remain independent of companions.
- A missing public extension capability is evidence to assess rather than an automatic requirement for another export.
- Companions state the versions or range actually tested.
- Graduation remains a case-by-case decision considering demand, ownership, maintenance, documentation and dependency costs.
- Evidence-bearing validation remains in core.
- Preserve the distinction between PBO and the typed DSR/MinTRL business-objective handoff.
- Preserve private incubation and existing roadmap schedules.
- Test the vendor-shaped metadata vocabulary against another provider before widening it.

C10 acceptance moves no production code and authorizes no package extraction or publication.

Coordinate shared planning amendments through the designated planning owner. Prepare the acceptance material on the dedicated branch before integration.

## 3. C9 and explicit deferrals

I accept the revised C9 inputs and deferrals.

In particular:
- Retain ledgr_run_promotion_context() as a distinct selective reader unless an equivalent selective route is subsequently demonstrated.
- Retain ledgr_indicator_dev() as the snapshot-only raw-observation probe.
- Teach its raw-window semantics through WS12.
- Preserve the proposed evidence requirements before reconsidering the by-ID walk-forward readers or return projections.
- Preserve the remaining retirement and consolidation questions for C9.
- Do not introduce a dedicated fold-to-run accessor or close(wf) method in v0.3.0.

No generalized export cleanup is authorized.

## 4. Proposed identifier reservations and grouping

I propose the following allocation, subject to a final collision check against M1, WS3/WS9 and the current combined register.

| Cut | Workstream | Ticket | Responsibility |
| --- | --- | --- | --- |
| 66 | WS128 | LDG-3452 | P3 history-frame integrity and presentation |
| 66 | WS128 | LDG-3453 | P2 bounded sweep and review presentation |
| 67 | WS129 | LDG-3454 | P1 scoped promotion-context reader |
| 68 | WS130 | LDG-3455 | P5 fold-aligned walk-forward result and reader validation |

P4 remains with WS12.

Treat this as a coordinated reservation proposal. Publish the handoff so I can relay it to M1 and WS3/WS9.

Check the latest remote references and planning branches before registration.

Preserve M1's existing reservations through Cut 65, WS127 and LDG-3451.

Keep Cuts 67 and 68 independently reviewable even if their prerequisites finish close together.

Cut numbering does not impose an unnecessary execution dependency between independently prepared workstreams.

## 5. Implementation order and dependencies

### Cut 66

Proceed immediately with preparation of P3 and P2.

P3 has no identified production overlap with M1.

For P2, coordinate the shared sweep and review files before implementation. Prefer isolated changes to the presentation helpers and minimal call-site changes.

Cut 62 retains ownership of admission, population validation and promotion evidence.

### Cut 67

Prepare the implementation proposal now.

Implementation follows integrated Cut 62. Preserve the existing compact promotion record and repeat the appropriate cross-build and retry equality checks.

### Cut 68

Prepare the implementation proposal now.

Implementation follows integrated Cut 61, including safe retry and verified reopening.

Coordinate with M1 on any subsequent changes to R/walk-forward-inspection.R.

Keep the session writer, economic execution, recovery and identity responsibilities with M1.

### Integrated revalidation

Repeat affected witnesses after Cut 64's format transition, Cut 65's export changes and final M1 integration.

Use the revised m1_revalidation.md as the starting inventory.

Final WS11b closure requires integrated behavioural evidence.

## 6. Review and implementation authorization

Proceed with:
- Formal recording of the accepted WS11b design and challenge dispositions.
- C10 acceptance material.
- Coordinated reservation checks.
- Preparation of the three implementation cuts.
- Established independent coverage and grouping reviews.
- Preparation of the WS12 handoff.

Retain independent Type 1 implementation verification for each workstream and meaningful planted-fault controls.

Return the reviewed cut proposals for registration and implementation approval under the established process.

Do not repeat the completed Type 2 design investigation unless a new substantive design concern emerges.

## 7. WS13 preparation

Once the immediate WS11b preparation work is complete, begin early WS13 preparation alongside the remaining M1 dependencies.

Prioritize:
1. The certification amendment required by the accepted plain-suite architecture.
2. The confirmed minimal-dependency TTR failure.
3. The blocking formatting lint findings and Cut 58 comparison.
4. The CI cancellation behaviour on documentation-only pushes.
5. The terminal release fixture's references to functions removed in Cut 58.
6. Remaining certification-script compatibility with the current public API.
7. The existing pkgdown homepage exception and its WS12 dependency.

For the terminal fixture, investigate the existing replacements:

```r
summary(bt, what = "valuation")
summary(bt, what = "actions")
```

Verify downstream field equivalence and the existing economic assertions. Do not regenerate accepted reference evidence to accommodate a defect.

Coordinate with the WS3/WS9 agent, who has independently identified the terminal fixture issue and owns the historical performance and parity records.

Prepare a bounded WS13 readiness assessment and proposed implementation sequence. Do not initiate the certification campaign or change release gates.

## 8. CI and coordination

Continue monitoring the existing dispatched workflow.

Notify me when every job has reached a terminal state so the release-branch push hold can be lifted.

Preserve the complete result, including failures and their disposition. Completion of the workflow does not imply certification.

Continue resource coordination with M1 and WS3/WS9.

No release-branch merge or push is authorized by this message.

The revised WS11b design is accepted. Proceed with acceptance recording, coordinated cut preparation and early WS13 readiness work.
