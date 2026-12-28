# WS11b — Maintainer dispositions and independent Type 2 challenge authorization (revised, verbatim, 2026-12-28)

This revised authorization supersedes [maintainer_dispositions.md](maintainer_dispositions.md) where they differ.

I have reviewed the synthesis and supporting evidence published on audit/ws11b-v0.3.0 at 04dcdefa.

The overall assessment is encouraging. The six research workflows are achievable through documented public operations and ordinary R, including reopened and copied stores. The private adapter and indicator investigations provide particularly useful evidence for the proposed package boundary.

Proceed with independent Type 2 challenge before final synthesis acceptance.

I am adding P5 — fold-aligned walk-forward test-run representation to the proposed scope for independent challenge. This follows further investigation of the positional navigation defect identified by WS11b.

The v0.3.0 scope freeze remains intact throughout.

## 1. Baseline and coordination

Reconcile your work with the following developments:
- release/v0.3.0 at 4168ab82, incorporating revision 66.
- Accepted M1 integration at 346216d7.
- Accepted and registered Cuts 61 and 62 on plan/m1-v0.3.0 at 4d2089b1.
- The M1 coordination handoff.
- M1 reservations for Cuts 61–65, WS122–127 and LDG-3443–3451.

Preserve the original WS11b investigation baseline and its evidence. Distinguish demonstrated current behaviour, accepted forthcoming behaviour and proposed changes.

Do not wait for M1 integration before conducting the independent challenge. Identify the specific findings and witnesses that require repetition against integrated M1 behaviour.

Coordinate overlapping implementation surfaces with M1 before proposing sequencing.

## 2. Maintainer dispositions

### P1 — Promotion-context correctness repair

Accepted for v0.3.0, subject to independent challenge of the proposed repair.

The unknown-run and foreign-snapshot findings constitute demonstrated correctness defects.

Adopt the proposed direction:
- Resolve the requested run within the experiment's snapshot using the existing run-store lookup before retrieving promotion context.
- Refuse nonexistent and foreign-snapshot runs with the existing ledgr_run_not_found condition.
- Preserve existing valid direct and promoted run behaviour.
- Preserve existing corruption and incompatible-format protections.
- Correct the meaning of NULL in all three applicable readers' documentation.

The operative interpretation of NULL is that no promotion audit is stored. It cannot establish that the run was executed directly.

Preserve the accepted behaviour that a successful committed run survives a failed promotion-context write. No retrospective inference, audit backfill or new persistent marker.

Require regression evidence covering:
- Existing direct run.
- Existing promoted run with valid audit.
- Existing promoted run whose audit write failed.
- Nonexistent run.
- Run belonging to another snapshot within the same store file.
- Malformed, incompatible and orphaned audit evidence.

Include a positive control demonstrating that removing the scoped lookup reintroduces the defect.

Sequence implementation after Cut 62 and coordinate with M1. Revalidate promotion audit equality after Cut 63 and subsequent relevant integration.

No new public function, condition class or persistence requirement.

### P2 — Varying sweep settings in bounded displays

Provisionally accepted for v0.3.0.

The demonstrated 80-column display can present two apparently identical parameter combinations with materially different outcomes because a constant setting occupies space that could display a varying setting.

This undermines the inspection UX objective established by Cut 58.

Investigate the smallest presentation-only repair:
- Prefer parameter settings that vary across the displayed population.
- Preserve declaration order within varying and constant groups.
- Preserve the existing width and row budgets.
- Preserve candidate IDs, status visibility, ranking, parameter values and underlying returned objects.
- Preserve deterministic output and existing display conventions.

Cover at least:
- 80- and 120-column displays.
- Sweep and sweep-review output.
- Constant-only settings.
- Multiple varying settings.
- Missing values.
- Tied ranking criteria.
- Truncated previews.
- Different declared parameter orders.
- Relevant supported parameter types.

Avoid an expensive additional full-population traversal solely for presentation.

The independent reviewer should challenge whether the demonstrated defect meets the existing scope-freeze threshold and whether the proposed ordering introduces a different misleading presentation.

### P3 — History frames after ordinary R transformations

Provisionally accept a bounded presentation repair for independent challenge.

I am less comfortable than the synthesis with treating this entirely as a teaching issue.

The failed autoprint following ordinary transformations is a usability problem. The stale header after transformations such as filter(), head() and bind_rows() can misrepresent the returned data and therefore deserves separate correctness consideration.

Investigate the smallest reliable behaviour that achieves the following:

| Object state | Desired behaviour |
| --- | --- |
| Intact history object | Preserve the existing rich print |
| Transformed history with invalid or stale metadata | Safe ordinary tabular display |
| Metadata-dependent operation on invalid history | Informative classed refusal |
| Valid transformation whose metadata remains applicable | Preserve supported behaviour |

Specifically:
- Investigate a presentation-only fallback for transformed history frames.
- Preserve strict metadata validation and existing helper semantics.
- Do not silently reconstruct, fabricate or update provenance.
- Include the raw error after renaming value and calling ledgr_history_matrix() in the assessment.
- Assess both long and wide layouts.
- Determine whether detecting invalid metadata reliably is feasible without substantial additional machinery.

No general dplyr integration project, reconstruction framework, additional dependency or wholesale S3 redesign.

If reliable detection cannot be achieved within a bounded repair, return the evidence and propose a narrower disposition.

Teach as_tibble() before ordinary analytical reshaping through help and WS12 regardless of the implementation decision.

### P4 — NEWS accuracy and companion compatibility

Accepted.

Correct the omission of the removed provenance argument from the fact constructors through the existing WS12 publication work.

Adopt a documented obligation to name removed or renamed public functions, arguments, classes and conditions in NEWS, including the replacement or migration direction where applicable.

Preserve the existing pre-CRAN compatibility policy. Breaking changes remain permissible.

This is a documentation obligation within the existing governance and publication process. It introduces no automated compatibility mechanism, mandatory deprecation period, additional release gate or new compatibility guarantee.

The independent reviewer should challenge the proposed scope and authoritative location of this obligation.

## 3. P5 — Fold-aligned walk-forward test-run representation

New maintainer proposal. Provisionally consider inclusion in v0.3.0, subject to independent Type 2 challenge.

The WS11b navigation investigation demonstrated that:
- Three independent investigators encountered the positional navigation trap.
- wf$test_runs currently represents a compacted collection of available tests.
- A fold without an available test can shift every subsequent positional association.
- wf$test_runs[[k]] can silently return another fold's valid test run.
- Live and reopened results additionally differ in the representation of available tests.

A silent association with another fold's economic result is potentially more serious than an ordinary discoverability issue.

The proposal should be assessed under the existing correctness and research-workflow exceptions to the scope freeze.

### 3.1 Proposed semantics

Make wf$test_runs an ordinary, named, fold-aligned list.

For each recorded fold:
- Exactly one corresponding list slot exists.
- The original list position corresponds to fold_seq.
- The list element name is the character representation of fold_seq.
- An unavailable test is represented by an explicit NULL slot.
- Available live tests retain their existing backtest handles.
- Available reopened tests retain their existing run ID strings.
- The existing distinction between live and reopened representation remains documented.

For example, consider the following recorded folds:

| Fold | Outcome | Available test |
| --- | --- | --- |
| 1 | No selection | None |
| 2 | Completed | Run A |
| 3 | Completed | Run B |
| 4 | Incomplete | Run C |
| 5 | No selection | None |

The proposed live representation is:

```r
wf$test_runs <- list(
  "1" = NULL,
  "2" = run_a,
  "3" = run_b,
  "4" = run_c,
  "5" = NULL
)
```

The following associations should hold on the originally returned object:

```r
wf$test_runs[[1]]
# NULL

wf$test_runs[[2]]
# Backtest belonging to fold 2

wf$test_runs[["2"]]
# Backtest belonging to fold 2

wf$test_runs[[3]]
# Backtest belonging to fold 3
```

The corresponding reopened representation would retain IDs in the same slots.

```r
reopened$test_runs <- list(
  "1" = NULL,
  "2" = "run_a",
  "3" = "run_b",
  "4" = "run_c",
  "5" = NULL
)
```

The positional guarantee applies to the original returned collection. Ordinary user-driven subsetting, filtering or reordering of the list naturally changes positional relationships.

### 3.2 Why naming alone is insufficient

Explicitly distinguish naming from alignment.

For example:

```r
test_runs <- list(
  "2" = run_a,
  "3" = run_b
)
```

This still permits:

```r
test_runs[["2"]]  # Fold 2
test_runs[[2]]    # Fold 3
```

A named compact list therefore retains the demonstrated silent positional hazard.

The independent challenge must compare naming alone against actual fold alignment.

### 3.3 Availability and failure semantics

Investigate retaining the existing availability policy while correcting the positional association.

| Fold outcome | Proposed test_runs[[k]] |
| --- | --- |
| No selection | NULL |
| Completed test | Existing handle or ID |
| Incomplete test | Existing handle or ID where currently exposed |
| Failed before execution | NULL |
| Completed execution followed by scoring failure | Preserve the existing exposure policy |

An unavailable convenience entry must not establish that no economic execution occurred.

Preserve the authoritative fold record and recorded test_run_id for inspecting cases where a committed run exists despite a failed fold or scoring evaluation.

The intended meaning of NULL is:

No test run is exposed through this convenience collection for the corresponding fold. Consult the fold record for execution status and recorded run identity.

Challenge this wording against every reachable state.

### 3.4 Implementation direction to investigate

The existing fold constructor already requires contiguous sequence numbers beginning at one. Verify that this invariant is sufficient across all relevant construction, persistence, interruption and reopening routes.

Conceptually, a live result could use:

```r
selected_tests <- setNames(
  vector("list", length(folds)),
  as.character(seq_along(folds))
)
```

With available execution results assigned to their corresponding fold positions:

```r
if (!is.null(result$test_run)) {
  selected_tests[[fold_idx]] <- result$test_run
}
```

The reopened reader could construct the equivalent representation using validated recorded fold sequences.

These snippets are illustrative design inputs. They do not prescribe implementation.

In particular, investigate:
- Recorded folds versus planned folds.
- Partial publication and interrupted execution.
- Whether fold sequences remain contiguous in every valid persisted state.
- Whether reopening needs additional validation of the sequence invariant.
- Whether the alignment should be constructed at the result boundary while retaining the existing internal collection of acquired handles.
- Whether one small private alignment helper can serve both result constructors.
- Whether recorded run IDs and returned handles can be verified without additional store reads or duplicated expensive checks.

Remember that assigning NULL with [[<- removes an element from an R list. Preserve explicit empty positions correctly.

### 3.5 Resource ownership and compatibility

This proposal changes a publicly observable collection shape.

Existing patterns such as:

```r
invisible(lapply(wf$test_runs, close))
```

would fail in the presence of explicit NULL elements.

Investigate the smallest safe cleanup recipe, including:

```r
for (run in wf$test_runs) {
  if (inherits(run, "ledgr_backtest")) {
    close(run)
  }
}
```

Verify actual resource ownership before recommending any replacement.

Inventory all affected internal and external uses, including:
- Production cleanup and failure paths.
- Tests and fixtures.
- Help examples and vignettes.
- Benchmark and verification scripts.
- length(wf$test_runs) used to count executed tests.
- Iteration assuming every element is a handle.
- Positional access assuming a compact collection.
- Live versus reopened cleanup.
- Existing private research workflows where available.

Preserve the cleanup of acquired handles after failures, including earlier folds, and the lifetime of borrowed stores.

Do not introduce a close(wf) method as part of this proposal without a separate demonstrated need.

### 3.6 Required independent evidence

Use disposable stores and installed package behaviour.

Reproduce and compare at least:
- Every fold produces a completed test.
- First fold has no selection.
- An interior fold has no selection where reachable.
- Multiple unavailable folds where reachable.
- No available tests.
- Previous-candidate selection.
- DONE and PARTIAL tests.
- Failed execution.
- Successful execution with scoring failure.
- Interrupted or partially published sessions.
- Live, reopened and copied stores.
- Explicit fold sequences and ordinary generated fold constructors.
- Correct association of fold_seq, test_run_id and the underlying run.
- Numeric and character indexing.
- Handle cleanup on success and failure.

Distinguish reachable package states from artificial representation controls.

The intended invariant is:

```r
length(wf$test_runs) == nrow(wf$folds)
```

alongside verified alignment by fold sequence and matching recorded run identity, subject to the independent review of valid persisted states.

Include a positive control demonstrating that removing alignment or reverting to compact accumulation reproduces the original wrong-fold association.

### 3.7 Boundaries

The preferred solution should require:
- No additional exported function.
- No additional S3 collection class.
- No new execution path.
- No stored-format change.
- No identity change.
- No reopening of runs simply to construct an inspection object.
- No weakening of validation, completion or provenance requirements.

An isolated R representation experiment has already supported the feasibility of alignment across combinations of available and unavailable entries. Treat that as preliminary design evidence only. Independent installed-package verification remains necessary.

Coordinate P5 with M1's WS122, WS123 and WS124 work, particularly R/walk-forward.R, R/walk-forward-inspection.R, lifecycle tests and handle ownership.

Do not implement P5 during the challenge.

## 4. C10 — Core and companion boundary

The proposed C10 direction has my preliminary support.

Submit the complete proposal to independent challenge before acceptance.

My current preference is to retain:
- Canonical financial inputs, sealing, verified reopening and PIT semantics in core.
- Execution, accounting and reconstruction in core.
- Sweep and walk-forward evidence, inspection and selection in core.
- Evidence-bearing validation and business objectives in core.
- Certified optional indicator integrations in core.
- General-purpose third-party calculation methods in the existing R ecosystem.
- Vendor-specific integrations in independent adapters.
- ML framework integration in the future ledgr.ml companion.
- Private incubation in ledgr-research according to the accepted roadmap.

Preserve the one-way dependency boundary and the requirement that companions operate against documented public interfaces.

The independent reviewer must explicitly examine the strongest counterevidence:
- Numerical equivalence between ledgr_pbo() and pbo::pbo().
- Exact reproduction of the tested TTR calculation through an ordinary public indicator definition.
- The successful private Sharadar implementation using exported operations exclusively.
- The maintenance, dependency, certification and discoverability costs of retaining optional integrations in core.

Distinguish algorithm ownership, calculation delegation, evidence binding, input validation, certification and research provenance.

Challenge whether the proposed boundary makes the package unnecessarily broad or whether extraction would merely relocate and duplicate conformance responsibilities.

### Authoritative location

My preliminary preference is:
- A maintainer manual article explaining the decision, forces, alternatives and consequences.
- A corresponding decisions.md entry.
- Appropriate roadmap and macro-plan references.
- Binding requirements retained in their applicable authoritative records.

Reconcile the existing explicit ADR wording in the roadmap and macro plan against the governance lifecycle and inst/design/adr/README.md.

Do not revive the recurring ADR process.

Include module ownership, public extension points, companion compatibility, versioning, discovery and graduation requirements.

No actual package extraction, public companion launch or export retirement is authorized.

## 5. Independent Type 2 challenge

### Reviewer and authority

Use a fresh, independent Codex CLI session.

I have reviewed the existing agent-drafted challenge brief.

I accept that brief as the operative Type 2 brief with the amendments and additions in this message.

Record the maintainer acceptance and the revised operative brief on the audit branch.

The reviewer must remain independent of the original investigations and synthesis. Supply the operative brief, relevant baseline and evidence. Avoid inherited deliberations or additional persuasive framing from the synthesizing agent.

My preliminary preferences are explicitly open to challenge.

### Additional challenge 1 — Compare the navigation alternatives

For P5, independently compare:
1. Existing representation with improved documentation.
2. Named compact list.
3. Named fold-aligned list with explicit NULL positions.
4. A custom S3 collection with controlled indexing.
5. A dedicated fold-to-run accessor.
6. Any demonstrably simpler alternative identified during review.

Apply consistent criteria:
- Probability and consequence of silent wrong-fold retrieval.
- Ordinary R expectations.
- Discoverability.
- Live and reopened consistency.
- Resource ownership.
- Compatibility implications.
- Validation and provenance.
- Implementation complexity.
- Additional public API surface.
- Performance and memory.
- Scope-freeze eligibility.

The reviewer must actively attempt to falsify the proposed fold-aligned design.

In particular, determine:
- Whether legitimate existing callers rely on compact indexing.
- Whether an aligned list introduces a different silent failure.
- Whether unavailable entries can be represented unambiguously.
- Whether valid persisted fold sequences permit the proposed invariant.
- Whether correction of the representation is materially safer than teaching the existing ID-based recipe.
- Whether P5 qualifies as a correctness repair or should be deferred as a representation redesign.

A dedicated accessor remains a legitimate comparison alternative despite my preference to avoid increasing the export count.

### Additional challenge 2 — Presentation correctness

For P2 and P3, distinguish:
- Incorrect underlying values.
- Misleading but technically accurate presentation.
- Stale or contradictory metadata.
- Ordinary analytical operations that fail without useful guidance.
- Mere convenience or aesthetic preferences.

Challenge the proposed solution and the strongest case for deferral.

Do not combine independent defects into a general inspection redesign.

### Additional challenge 3 — Scope discipline

For every proposed v0.3.0 change, explicitly identify the applicable scope-freeze exception and its supporting reproduction.

The reviewer should recommend deferral where that evidence is insufficient.

Explicitly test whether P1–P5 can be resolved through smaller changes than those proposed.

### Additional challenge 4 — Export and companion boundaries

Retain the original challenge concerning every proposed retirement or consolidation.

In particular, look for legitimate callers that would lose:
- Snapshot-bound access.
- Selective retrieval.
- Specific error and refusal semantics.
- Access without a complete session open.
- Resource efficiency.
- A supported public extension route.
- Research evidence or provenance.

The existing number of exports is an input to the decision. It is not itself sufficient justification for retirement.

### Additional challenge 5 — Interactions with M1

Assess proposed changes against accepted and forthcoming M1 behaviour, including:
- Safe retry and publication preservation.
- Verified reopening of incomplete runs.
- Scoring-error precedence.
- Candidate admission and population integrity.
- Explicit review-based candidate extraction.
- Promotion audit equality.
- Uniform performance admissibility.
- Coordinated format transition.
- Export consistency.
- Strict contiguous-subgrid semantics under revision 66.

Identify interactions that can be assessed now and those requiring integrated execution later.

Do not treat unimplemented M1 behaviour as an existing WS11b defect.

### Required review output

Retain the original per-item verdicts:
- PROCEED
- REVISE_SEED
- REJECT

Include a separate verdict for P5 and an explicit overall recommendation.

For each material finding, provide:
1. Reproduction or source evidence.
2. Consequence for an actual researcher.
3. Strongest counterargument.
4. Smallest sufficient remedy.
5. Appropriate receiving workstream and release.
6. Remaining uncertainty or verification dependency.

Keep the review concise and evidence-led. If the additional P5 investigation requires substantial executable evidence, store that evidence separately and retain the concise review as its index.

## 6. Explicit deferrals

Unless the independent challenge establishes a stronger case for v0.3.0, retain the following dispositions.

v0.3.1 or later research:
- Pulse snapshots constructed from stored runs.
- Bindable candidate-summary tables.
- Narrower indicator-catalogue invalidation.
- Provider-attestation consolidation.
- Broader history-frame integration with analytical operations.
- Additional walk-forward navigation or resource-management conveniences beyond an accepted P5 repair.
- Sparse parameter robustness research under revision 66.

Pre-CRAN C9 decision:
- Export tiering.
- Retirement or consolidation of promotion readers.
- Retirement or consolidation of run-fill readers.
- Opening-state convenience functions.
- Indicator development utilities.
- By-ID walk-forward readers.
- Return projections.
- strategy_identity digest naming.

Retain the evidence and alternatives supporting each proposal. No general public API cleanup campaign in v0.3.0.

## 7. CI, lint and Cut 58 follow-ups

Continue the independently authorized CI and lint work.
- Retain the full remote CI result and exact tested commit.
- Notify me when the release-branch push hold can be lifted.
- Complete the comparative lint investigation and distinguish introduced, resolved and pre-existing findings.
- Route the optional TTR provider issue and other genuine certification blockers to WS13 preparation.
- Avoid an unbounded formatting or lint cleanup within WS11b.
- Remove the six verified safe Cut 58 worktrees once the remaining evidence has been secured and no active investigation depends on them.

Coordinate resource-intensive verification with M1 and WS3/WS9.

## 8. Expected next deliverables

After independent challenge:
1. Publish the independent Type 2 response and supporting evidence.
2. Review and disposition every material finding.
3. Revise the executive synthesis.
4. Revise the C10 decision proposal.
5. Produce the smallest justified v0.3.0 implementation proposal, explicitly covering P1–P5.
6. Recommend grouping and sequencing against the M1 cuts.
7. Update the M1 revalidation inventory.
8. Update the WS12 teaching and documentation handoff.
9. Record explicit deferrals and their receiving responsibilities.
10. Commit and push the revised audit branch.

Include a proposed implementation order that minimizes interference with M1. Identify any independent work that could safely proceed before M1 finishes.

Once WS11b design and repair planning are settled, I intend to use available capacity for early WS13 certification preparation. Keep that potential handoff in mind when recording remaining certification issues.

Stop for maintainer acceptance before implementation, ticket registration, shared planning amendments, contract changes or release integration.

The objective remains a coherent, discoverable and trustworthy public API with the smallest necessary v0.3.0 repair scope. Preserve the existing execution architecture, governance process and release scope freeze throughout.
