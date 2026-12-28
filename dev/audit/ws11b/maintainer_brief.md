# WS11b — Public API and package boundary audit (maintainer brief, verbatim, 2026-12-28)

Mode: Type 2 audit and architectural decision preparation

Cut 58 is confirmed closed, integrated and published at e062efe08ef4a68d31067c208581dc96acd0332d on release/v0.3.0.

You are authorized to begin WS11b while the second agent completes the M1 integration and correctness programme.

You own the WS11b investigation. M1 remains a separate workstream.

The v0.3.0 scope freeze remains intact.

## 1. Operative brief

Examine ledgr's public API as an integrated research product.

Can researchers complete the six supported research workflows using documented public operations and ordinary R table manipulation without understanding implementation records, reconstructing object relationships or managing internal resource ownership?

Which public capabilities earn their place in ledgr core? Where are we imposing unnecessary cognitive or operational costs on researchers? Which responsibilities should remain in core, and which belong in companion packages or the wider R ecosystem?

Challenge the framing where appropriate. Preserve capabilities that serve legitimate research, recovery, inspection or interoperability needs.

Return evidence-based recommendations, the proposed C10 architecture decision and the smallest justified implementation scope.

## 2. Authorization and working environment

Create an isolated worktree and branch. Suggested branch: audit/ws11b-v0.3.0. Suggested worktree: <home>\ledgr-wt\ws11b

Fetch and verify the current remote release branch before starting. Record the exact baseline, installed package correspondence, environment and relevant dependency versions.

You may:
- Inspect the entire codebase and design history.
- Run installed-package experiments and targeted tests.
- Create disposable synthetic experiments and stores.
- Use existing private research adapters and authorized local datasets.
- Create audit scripts, evidence, inventories and decision proposals.
- Commit and push your work to the dedicated audit branch.

You may not yet:
- Modify production code or existing package tests.
- Change public contracts, exports or method registrations.
- Modify the shared macro plan, roadmap, horizon or RFC pipeline.
- Allocate tickets, cut numbers or workstream identifiers.
- Merge into release/v0.3.0.
- Implement a proposed API repair.
- Start a broad refactoring or optimization campaign.

Keep the shared release worktree available to the M1 agent.

## 3. Required reading

Start with the current versions of: AGENTS.md; inst/design/README.md; inst/design/contracts.md; inst/design/decisions.md; inst/design/ledgr_roadmap.md; inst/design/rfc_cycle.md; inst/design/spike_protocol.md; inst/design/adr/README.md; inst/design/rfc/README.md.

Within the active packet, read inst/design/ledgr_v0_2_3_spec_packet/: macro_plan.md, tickets.yml, ws11_surface_audit.md, ws11_research_exercise.md.

Pay particular attention to: remaining release order and scope-freeze provisions; WS11, WS11a and WS11b; revisions 57–65, especially 61 and 65; the accepted inspection and reporting RFC, including its amendments; the documentation roles and inspection teaching RFC; the API naming consistency RFC and its remaining obligations; the accepted feature-engine and external-indicator decisions; the reusable strategy helpers and snapshot portability decisions; the roadmap's companion-package boundary and C10 indicator case study.

Reconcile these with: inst/design/audits/v0_2_2_export_shape_audit.md; dev/audit/ws11a/; dev/audit/cut58/; dev/spikes/research_ux/; dev/spikes/inspection_reporting/.

Credit existing investigations. Reproduce relevant findings against the current installed package where the underlying implementation has changed.

## 4. Coordinate with M1

Branches with relevant work outside the current release baseline: audit/m1-v0.3.0 a6da27b7; fix/m1-direct-source 37ec38dd; fix/m1-incomplete-reopen 52456ee4; rfc/m1-performance-eligibility 70ff12a2. Read the accepted M1 decisions and relevant evidence directly from those branches. Do not merge them into your audit baseline or duplicate their investigations unnecessarily.

Distinguish throughout the audit: (1) current installed behaviour on the pinned Cut 58 baseline; (2) accepted behaviour pending M1 implementation; (3) new findings attributable to WS11b; (4) questions requiring revalidation after M1 integration.

M1 owns: diagnostic evidence integrity; safe walk-forward retry; verified incomplete-run reopening; candidate admission and promotion eligibility; explicit candidate extraction from sweep reviews; performance admissibility and inspection classification; the coordinated durable format transition; retained return, equity and trade export corrections. Treat these as existing obligations.

Use Q6 as a reference example of the public workflow principle. The accepted future operation is:

```r
candidate <- sw |>
  ledgr_sweep_review(rank_by = desc(sharpe_ratio)) |>
  ledgr_candidate(1)
```

The researcher's comparison population and selection provenance must survive the operation. Explicit position does not establish statistical eligibility. Do not assume the method already exists on the Cut 58 baseline. Where an assessment depends on pending M1 behaviour, record the dependency and continue independent work.

## 5. Investigation A — Public API inventory

Rebuild the public surface inventory against the integrated Cut 58 package. The checked-out NAMESPACE currently appears to contain 184 explicit exports and 107 S3 registrations. Verify these numbers independently.

Distinguish: explicitly exported functions; S3 generics and registered methods; public result classes; documented object components and table schemas; public condition classes; documented attributes; recovery and low-level inspection interfaces; teaching and fixture helpers; extension and adapter interfaces; functions that primarily project another public result.

For each relevant surface, record: its purpose and supported research task; its input and output contracts; known callers and examples; its relationship to adjacent public operations; whether it owns unique semantics, validation or evidence; whether equivalent functionality exists elsewhere. Include ledgr_sweep_strategy() and the newly delivered Cut 58 surfaces.

Check agreement between exports, actual installed dispatch, Rd aliases, examples and pkgdown navigation. Distinguish discoverability problems from missing functionality. Do not establish an arbitrary export-count target. A small public API is desirable only when it preserves useful capabilities and makes the package easier to use.

## 6. Investigation B — Complete the six research workflows

Execute the existing six research tasks against the installed package.

| Task | Research question |
| --- | --- |
| 1 | Can I implement an indicator strategy and explain its first trade? |
| 2 | Can I validate a custom indicator against an independent calculation? |
| 3 | Can I explain how a rebalance produced the resulting positions? |
| 4 | Can I explain why a requested trade did not execute? |
| 5 | Can I compare candidates and evaluate the selection out of sample? |
| 6 | Can I reopen a colleague's experiment and explain the same decision independently? |

Reuse the existing fixtures and evidence where appropriate. Start each task using the installed package, public help and documented operations. Examine internal implementation only after recording what the researcher can accomplish through the public surface.

For each task, establish: the shortest correct and understandable working example; what a researcher needs to know before starting; which public operations answer the next natural question; which decisions require manual reconstruction; what information is lost during filtering, transformation or reopening; whether equivalent live and reopened workflows exist; whether the result can be used in ordinary R analysis; whether the researcher can distinguish recorded facts from inferred explanations; which limitations affect correctness, reproducibility or convenience.

Reuse the four additional WS11a research questions concerning aligned indicator histories, actual indicator inputs, held-out candidate evaluation and parameter sensitivity.

Apply revision 65 explicitly. What constitutes unnecessary knowledge of internals? Ordinary operations such as these are acceptable when their inputs are documented public results:

```r
results$run_id
comparison |> dplyr::filter(selected)
returns |> dplyr::group_by(candidate_id)
```

Investigate cases where researchers instead need to: traverse several nested implementation records; extract private attributes to understand a result; know how internal handles or connections are owned; infer relationships from list positions; manually transfer identity or provenance between objects; parse console output; reconstruct an association that ledgr already knows; read undocumented database tables; know the internal representation of a parameter or evidence record.

Do not treat every use of $, list columns or ordinary joins as a defect. The issue is whether the researcher must understand ledgr's implementation to answer a supported research question.

## 7. Investigation C — Specific public workflow questions

### C1. Walk-forward navigation
Start with a completed walk-forward study. Can a researcher: identify the selected training candidate; locate the corresponding held-out evaluation; open the actual held-out backtest; inspect its fills, performance, completion and decision evidence; repeat the workflow after reopening the session? Exercise: multiple folds; a fold without a test; previous-selection reuse; failed evaluations; a scoring failure following successful execution; partial test runs; live and reopened sessions. Pay particular attention to the distinction between `ledgr_candidate(wf, fold_seq)` and retrieving the actual test-run handle. Investigate the relationship between wf$test_runs, wf$candidate_comparison, fold sequence and test_run_id. Determine whether a public fold-to-run operation is justified. Evaluate existing recipes before proposing any new function.

### C2. Resource ownership
Determine how a researcher is expected to release resources associated with a walk-forward result. Investigate examples such as `invisible(lapply(wf$test_runs, close))`. Check whether they work consistently across live and reopened objects and whether they require knowledge of internal representation. Assess whether an idiomatic operation such as `close(wf)` would address a demonstrated problem. Consider borrowed versus owned resources, partial failures, repeated closure and the lifetime of independently opened handles. Do not implement a method during this audit.

### C3. Programmatic sweep analysis
Cut 58 improved the presentation of sweep settings. Determine whether the returned values support equally straightforward programmatic analysis. Use a realistic parameter sweep and attempt to: construct a parameter-versus-performance table; plot a two-dimensional sensitivity heatmap; examine neighbouring settings around a candidate; compare strategy and feature parameters; join additional analyst annotations; identify unsuccessful and incomplete trials; reproduce the analysis after reopening. Exercise overlapping parameter names, structured settings, missing combinations and non-scalar parameters. Keep presentation tables distinct from evidence-bearing selection populations. Determine whether ordinary R manipulation is sufficient or whether a public projection is justified.

### C4. Promotion provenance
Starting with a promoted run, establish whether a researcher can identify: the selected candidate; the original comparison population; the selected position; the effective parameters; the ranking or selection information actually recorded; the source experiment; the limits of the available evidence. Compare `ledgr_promotion_context(bt)` with `ledgr_run_promotion_context(ex, run_id)`. Determine whether either requires unnecessary traversal of nested records. Preserve the distinction between a compact promotion audit and a complete saved sweep. A recorded source ID does not guarantee a reopenable source artifact.

### C5. Decision explanations
Use a portfolio with multiple instruments and explain one rebalance. Investigate whether the researcher can reconcile: intended weights; sizing and available cash; rounded quantities; existing positions; risk adjustments; attempted trades; actual fills; resulting positions and cash. Compare the necessary calls and joins with the single-instrument explanation workflow. Record gaps for the existing v0.3.1 investigation unless they meet the v0.3.0 scope-freeze criteria. Keep historical explanation distinct from prospective decision preview or strategy reevaluation.

### C6. Indicator discovery and analysis
Determine whether researchers can discover available indicators, identify their outputs, understand warm-up requirements and inspect the recorded preparation of an existing experiment. Compare a multi-output indicator and price history using the current API. Preserve distinctions between: historical prices restated at a cutoff; information available at a particular decision; warm-up observations; missing sessions and carry policies; recorded preparation and actual strategy consultation. Use the existing TTR and native examples. Keep catalogue expansion outside this audit.

## 8. Investigation D — H4 and H1 surface review

Complete the outstanding historical export and thin-surface investigations.

H4 areas — explicitly address all seven original areas: (1) validation toolkit and PBO; (2) business objectives; (3) sweep filtering and review; (4) synthetic point-in-time input generation; (5) indicator development; (6) signal strategy helpers; (7) walk-forward inspection. Use an actual private Sharadar sweep and promoted run where available and appropriate. Include the native public alternative. For teaching-specific or developer-specific capabilities, use representative independent examples. Do not force them into an unsuitable vendor-data scenario. Keep vendor data, private code, credentials and identifying local paths outside committed evidence.

H1 overlap candidates — revisit the relevant historical findings:

| Surface | Comparison |
| --- | --- |
| Retained returns | Long, data-frame, matrix, wide, panel and xts projections |
| Interactive feature inspection | ledgr_pulse_features() and ledgr_pulse_wide() |
| Promotion inspection | Handle-based and experiment-bound readers |
| Fills | ledgr_run_fills() and ledgr_results(x, "fills") |
| Broker opening | The permanently refusing ledgr_opening_from_broker() placeholder |
| Walk-forward inspection | By-ID folds and scores versus opening a session once |

Also settle the outstanding strategy_identity naming question for digest versus full record.

For every proposed simplification or retirement, establish: the real caller and research task; a working replacement; semantic and class equivalence where required; differences in source requirements and validation; error and corruption behaviour; resource and read costs where material; effects on documented workflows and known companion consumers. Two functions calling the same private helper is insufficient evidence of redundancy. In particular, preserve genuinely useful operations that avoid opening an entire result or requiring an unavailable source.

Recommend one of: Keep; Improve documentation; Simplify; Consolidate; Retire; Defer. Provide a reason for each substantial recommendation and rejected alternative.

## 9. Investigation E — C10 package boundary

Prepare the evidence for one core-boundary architecture decision. The roadmap requires four inputs.

E1. Export census — use the verified inventory from Investigation A. Group exports by responsibility and research workflow.

E2. Coupling and size map — for each plausible companion-package boundary, examine: production code size; public entry points; direct and indirect dependencies; internal helpers required; shared validation and identity rules; S3 dispatch and result classes; test and documentation responsibilities; optional and mandatory dependencies; maintenance and compatibility costs. Reconcile revision 61's maintainability evidence with the integrated Cut 58 tree. Reuse the existing M1 ownership map and advisory comparison where appropriate. Distinguish logical responsibility from physical file location. Treat static call-graph evidence as a lead requiring source verification. Avoid equating a large module with a good extraction candidate. Do not implement automated complexity checks or module enforcement in this version.

E3. Private adapter audit — examine the existing private Sharadar and crypto adapters where available. Determine: which public APIs they actually consume; whether current production paths require private functions or undocumented structures; which dependencies belong to historical probes; whether vendor-specific concerns leak into core; which public capabilities would be required for independent maintenance. Use current production behaviour and executable examples wherever possible.

E4. Public extension inventory — identify supported public extension mechanisms for: data ingestion and sealing; strategy authoring; reusable helper functions; indicators and feature definitions; cost and risk models; parameter sweeps; validation and business objectives; walk-forward research; result inspection and external analysis. Distinguish supported extension points from accidental access to implementation details.

E5. Candidate companion boundaries — assess at minimum:

| Area | Question |
| --- | --- |
| Sharadar | Can the private adapter remain independent using public interfaces? |
| ledgr.crypto2 | Is the public boundary sufficient for the separate future package? |
| ledgr.ml | Which current public seams support private experimentation, and which future responsibilities remain in core? |
| Indicator adapters | What is gained and lost by keeping certified optional integrations in core? |
| Validation and diagnostics | Which responsibilities depend intrinsically on ledgr's research evidence? |
| Reporting and visualization | Which capabilities can operate independently on public research results? |
| Research utilities | When would a companion package provide more value than a worked example? |

Respect existing accepted direction: sealing, point-in-time eligibility, execution, accounting and reconstruction remain core responsibilities; companion packages consume public ledgr interfaces in one direction; core must remain functional without any companion package; the Sharadar adapter remains private through v0.3.0; public crypto integration remains a separate project; formal private incubation of ledgr.ml remains scheduled from v0.3.4; the verified TTR and proposed talib adapters remain in core with optional dependencies. Do not reopen these decisions without concrete contradictory evidence.

E6. Mandatory indicator case study — apply the accepted feature-engine C10 case study: count exported constructors and helpers separately from catalogue entries; measure adapter implementation, testing, documentation and CI responsibilities; trace certification, binding, segment dispatch, inspection and dependency provenance; establish what an ordinary external indicator definition can reproduce; explain what would require internal knowledge or a new extension contract; assess the identity implications of catalogue-only changes; record Cut 58's provider-attestation duplication referral. Label estimates for future talib support explicitly. No implementation or catalogue expansion.

E7. Architecture decision proposal — prepare one proposed C10 decision containing: core responsibilities; supported public extension points; private incubation boundaries; the one-way dependency rule; compatibility and versioning expectations; package graduation criteria; minimum independent installation and testing expectations; discoverability across core and companion documentation; alternatives considered and reasons for rejection; consequences and maintenance costs. The roadmap explicitly calls for a C10 ADR. Reconcile this with inst/design/adr/README.md and the current governance lifecycle. Prepare the proposed decision within the audit artifacts. Recommend its eventual authoritative location for maintainer acceptance. Do not silently restore a general ADR process.

## 10. Scope discipline

The v0.3.0 scope freeze admits new implementation only where evidence demonstrates: (1) a correctness or data-integrity defect; (2) a material obstacle to one of the six supported research tasks; (3) a requirement for reliable certification or publication.

| Classification | Expected route |
| --- | --- |
| Confirmed correctness defect | Immediate escalation and smallest proposed repair |
| Material research workflow obstruction | Candidate v0.3.0 repair |
| Existing accepted obligation | Reconcile with its current owner |
| Discoverability or teaching issue | WS12 |
| Useful convenience improvement | v0.3.1 or Horizon |
| Architectural possibility without demonstrated need | Defer |
| No demonstrated problem | Retain and explain |

In particular: no general accessor expansion; no wholesale S3 redesign; no automatic getter for every nested field; no new execution path; no public companion-package launch; no package extraction; no export-tier rollout (C9 remains deferred to the CRAN decision); no new release gate; no general code-cleanup campaign. Where a proposed change affects public semantics, evidence boundaries or an accepted contract, identify the appropriate RFC route before proposing implementation.

## 11. Evidence and deliverables

Keep the durable audit evidence together under an appropriate location such as dev/audit/ws11b/. Use a compact structure appropriate to the investigation. Avoid duplicating existing reports.

The completed audit should provide: (1) executive assessment of the public API and package boundary; (2) reproducible export inventory with classifications and known consumers; (3) six-workflow findings table extending the existing WS11 evidence; (4) executable probes for material findings; (5) H1 and H4 disposition table with tested alternatives; (6) coupling and ownership map for C10; (7) private adapter and extension-point assessment; (8) proposed C10 architecture decision; (9) WS12 teaching handoff with the shortest verified public examples; (10) proposed implementation scope, including dependencies, review modes and affected contracts; (11) M1 revalidation inventory identifying which observations must be repeated after integration.

For each material finding, identify the concrete researcher task, observed behaviour, consequence, evidence, proposed remedy and receiving owner. Keep evidence proportionate. Reuse trusted fixtures and prior probes. Follow the spike protocol where an investigation becomes an actual prototype or comparative experiment. No arbitrary function-count, line-count or usability-score targets.

## 12. Independent challenge

Follow the existing governance process. This is a Type 2 investigation. Its findings should remain open to disagreement, including the possibility that a proposed simplification removes valuable functionality or that a teaching problem has been mistaken for a product defect. Prepare the material required for an independent challenge under the maintainer's brief and role-rotation rules. Clearly identify any agent-drafted operative brief. Do not convert provisional recommendations into accepted architectural decisions or ticket obligations.

## 13. Reporting and stopping point

Proceed autonomously through the authorized audit work. Escalate immediately if you discover: a previously unknown correctness or data-loss defect; a material conflict with M1's accepted design; an ordinary recommended workflow that can silently produce misleading research results; a private adapter dependency that makes the proposed public boundary untenable; a decision that cannot be resolved within the accepted direction. Otherwise, complete the investigation and publish the dedicated audit branch.

Return with: your overall assessment; the strongest evidence against your own recommendations; the specific changes you consider necessary before v0.3.0; the changes you recommend deferring; the proposed core and companion boundary; the smallest sensible implementation sequence; outstanding dependencies on M1; the decisions required from me. Stop before implementation, ticket registration, acceptance of the C10 decision or release-branch integration.
