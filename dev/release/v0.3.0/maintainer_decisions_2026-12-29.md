# Maintainer decisions recorded by the release lead (2026-12-29)

Summary of the maintainer's message "Message to the release coordinator"
(received 2026-12-28 late). The maintainer's own text is the authority; this
record routes it. Scope freeze, governance and the division of
responsibilities are unchanged. No product scope, release-branch merge or
push, certification acceptance, freeze or publication is authorized.

| # | Decision | Status | Receiver |
| --- | --- | --- | --- |
| 1 | **C3:** accept the architectural direction, the six review-finding dispositions and the revised synthesis at `b2c4b8a6` as substantively acceptable. The clean-context Claude final review counts as an independent invocation. **Before formal Stage 9 acceptance**, the original agent-drafted synthesis and final-review briefs must be presented, with a framing confirmation. Preserved: <ul><li>one economic path and the canonical R reference;</li><li>all four placement questions applied together;</li><li>no migration authorized by C3;</li><li>the proof-reuse restrictions;</li><li>the Roaring sole exception;</li><li>A and B as separate pre-freeze blockers;</li><li>the WS3/WS9a referrals, including the drawdown and total-return parity review.</li></ul> | Synthesis brief obtained (outside the repository). Final-review brief requested from WS3/WS9 | Release lead (routing after confirmation); WS3/WS9 (briefs) |
| 2 | **Private Sharadar adapter:** port immediately in `ledgr-research`. <ul><li>Public operations only.</li><li>Replace `provenance` and the three provenance list-columns with `source_metadata_id` and `source_metadata`.</li><li>Preserve lineage and adapter-policy identity.</li><li>Explain the snapshot identity change against rule 6.</li><li>Verify build, seal, reopen and research operations.</li><li>Reconcile the declared ledgr dependency and tested versions.</li><li>Private material stays private.</li><li>Disposable stores only.</li><li>Push a dedicated branch with a handoff.</li></ul> No lake rebuild. Revalidate after Cut 64 and the A and B changes | Authorized | WS3/WS9 |
| 3 | **WS3 matched v0.2.2 protocol:** direction accepted. Focused revision before registration on four findings: <ul><li>3.1 every durable book verified;</li><li>3.2 cold and warm clocks, matrix and sidecar reconciled, with the sidecar exercised;</li><li>3.3 economic equivalence strengthened (explicit columns, no silent `intersect()`, candidate-level sweep qualification);</li><li>3.4 N100 denominator and clock boundaries stated.</li></ul> Return the revised protocol with dispositions and targeted executable verification. No RFC. Do not register the draft or start definitive timing | Returned for revision | WS3/WS9 |
| 4 | **Certification amendment:** direction and gate structure accepted, subject to three corrections: <ul><li>4.1 terminal fixture and G9 reconciled with Cut 71 and LDG-3463, defining what runs locally and what G9 and G10 verify and bind;</li><li>4.2 G11 wording allows hard dependencies, testthat and the tooling closure, refuses unrelated optional packages, and verifies the visible environment;</li><li>4.3 tooling clauses reference the registered Cut 71 and LDG-3464.</li></ul> Then return for final acceptance. Tooling preparation may continue | Correction in progress | Release lead |
| 5 | **Semantic lint:** retirement confirmed (`464ea74f` justified); record it in the amendment and the gate census. Formatting lint stays blocking. Plan one bounded mechanical cleanup cut after the overlapping M1, WS11b and correctness changes integrate: recount, resolve the full inventory, no suppression or relaxation, whole suite and debug comparison. Semantic analysis goes to v0.3.1 | Recorded | Release lead |
| 6 | **PMwR amendment:** direction accepted (1.3-1 pin, reference container, four workloads, five fresh processes, cold and warm, Linux memory separate, regenerated inputs with hashes). Before formal acceptance: <ul><li>verify the bench revision, lock, adapter and qualification records;</li><li>rerun untimed qualification on the integrated product;</li><li>confirm native trade and balance agreement;</li><li>verify the retained product runs and seals in the image;</li><li>apply the invalidation rules;</li><li>reproducible evidence at a named commit.</li></ul> **Counterbalanced order is not yet replaced:** prefer fresh counterbalanced measurements; otherwise return a bounded blocked-execution alternative with drift control. No peer campaign restart, publication or bench push | Prerequisites and timing-order alternative due | WS3/WS9 |
| 7 | **Record corrections:** <ul><li>a dated correction to the mislabelled `14252ffb` baseline, preserving the original;</li><li>the walk-forward session identity wording and stale identity-version references, through WS12/WS13 consistency work.</li></ul> No identity, hashing or execution change | Authorized | WS3 (record), release lead (WS12/WS13) |
| 8 | **Next checkpoint report:** decisions implemented, remaining decisions, integration state and queue, critical-path changes, new blockers | Standing | Release lead |

## Second set (2026-12-29, after checkpoint 4)

| Decision | Status | Receiver |
| --- | --- | --- |
| **Investigation B:** accept the independent Type 2 response; withdraw the derived-connection preference for caller-supplied connections. Prepare a bounded proposal: <ul><li>keep the existing caller connection;</li><li>transaction-aware settings checks with relevant rechecks;</li><li>explicit statement-level protection where required;</li><li>session pinning for ledgr-owned connections;</li><li>initialization overrides reset before the ownership handover.</li></ul> Preserve Roaring, transaction ownership, catalogue identity, refusal semantics and caller settings. Do not assume instrumentation is the only source of transient changes: inventory setting-sensitive operations, establish their exposure under supported usage and disposition the residual. No silent economic or evidence corruption under supported workflows. Verify independently on DuckDB 2.0.0 and 2.0.1. No indiscriminate rewriting. Escalate if a bounded repair is insufficient | Direction approved; proposal preparation; implementation via the cut process | WS3/WS9 |
| **Certification amendment:** accepted at `91a79df3`. Evidence commit accepted as transport; G10 authoritative. Conditions: <ul><li>exact SHA binding;</li><li>parent and restricted-diff verification;</li><li>sensitive-output screening before any public push;</li><li>defined retention;</li><li>local provenance kept distinct from G9 checks;</li><li>LDG-3463 accepted separately.</li></ul> | Recorded on `integration/v0.3.0` `222168e5` (`rfc_release_candidate_ci_evidence_v0_3_0_maintainer_decisions.md`); synthesis header, `decisions.md` and pipeline updated | Release lead (T7 tooling cut) |
| **Membership:** seed v2 must assess the incremental publication cost of the epoch relation and of the pulse-header column, including extra appends and validation queries, given the fixed per-book write cost. Full correctness under either representation. No representation decision yet | Routed | WS3/WS9 |
| **C3:** unchanged. Present both briefs; if the final-review brief cannot be recovered, say so and propose the smallest governance-consistent resolution | Awaiting WS3/WS9 | WS3/WS9, then release lead |

**Brief 3 approved** by the maintainer on 2026-12-29: the membership synthesis brief at `57628104` is operative. The synthesis is running in a fresh Codex session; the final review goes to a clean-context Claude.

## Membership design (maintainer, 2026-12-29)

- **Accepted:** the substantive membership design at `a6c3bc83`, MA1–MA4 and
  the representation.
- **Authority (MA1):** the order-independent admission rule, including
  refusal of contradictory declarations outside the run window. Attribution
  goes to all applicable declarations. Vendor priority is deferred to a
  separate future decision.
- **Representation:** a required `member_digest` column on decision pulse
  headers, SHA-256 over the ordered, length-framed UTF-8 member IDs.
  - Identity semantics and the single Cut 64 transition are kept.
  - WS126 owns the combined marker and fixtures. WS132 owns capture,
    encoding, verification and its independent evidence.
  - All eight Cut 43 gates apply; no new gate.
  - Integrated read-side performance and memory evidence is due before
    format freeze. Material regressions return to the maintainer.
- **FR3:** LDG-3457 stays in Cut 69 as a bounded interim commit-time
  comparison.
  - Prefer an implementation that feeds the final Cut 64 verification path.
    No extra persistent representation, parallel validation or substantial
    throwaway machinery; escalate if early protection needs it.
  - The final product has one coherent commit-time mechanism.
- **Final review:** its findings and dispositions are accepted. Framing
  confirmation of the agent-drafted final-review brief is pending; it is
  reproduced verbatim at
  `inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_final_review_brief.md`.
  Stage 9 routing follows that confirmation. B stays separate.

### Amendment (maintainer, 2026-12-29): FR3 reversed; LDG-3457 withdrawn

The FR3 decision above ("retain LDG-3457 in Cut 69 as an interim check") is
**superseded** and kept here for history. No release ships between Cuts 69
and 64, and WS132 already requires commit-time verification, so a separate
temporary mechanism adds work without improving the shipped product.

- **Cut 69** keeps MA1: deterministic membership authority, admission and
  attribution.
- **Cut 64 / WS132** owns MA2–MA4 in full, including the mandatory
  commit-time comparison against the actual strategy inputs.
- The equal-width substitution reproduction and its positive control are
  WS132 acceptance evidence.
- **Interim limitation:** development builds before Cut 64 must not be used
  to establish authoritative membership-correspondence evidence.
- **Allocation:** Cut 69 / WS131 / LDG-3456 (MA1); LDG-3457 withdrawn and
  never registered; WS132 / LDG-3458 in Cut 64 (MA2–MA4).
- This changes sequencing only. Correctness requirements, performance gates
  and pre-freeze obligations are unchanged. The cut-review process applies to
  the revised allocation. No further RFC cycle. B stays separate.

**Framing confirmed:** the maintainer confirmed the final-review brief and
accepted the review and the patched synthesis. Stage 9 is complete.

## Console presentation refinement (maintainer, 2026-12-29)

A bounded presentation-quality exception for v0.3.0. The aim is a coherent,
professional console experience across the introductory research journey.
The trigger is WS12's finding that the `ledgr_run_explain()` single-decision
print is dense, emphasizes object structure over the research outcome, and
makes requested versus achieved holdings hard to read.

**Surfaces to assess:**
- backtest printing;
- single-decision explanations (the primary implementation candidate);
- explanation histories;
- full and focused summaries;
- snapshot and pulse-context printing where introductory workflows use them;
- consistency with the sweep and walk-forward prints.

Other surfaces enter implementation only where rendered evidence shows a
material improvement.

**Assessment conditions:**
- interactive and non-interactive output;
- plain text and Quarto;
- 80 and 120 columns, and narrow rendering;
- intraday timestamps;
- incomplete runs and unusual execution outcomes.

**Boundaries:**
- no new exports or arguments;
- no change to returned classes, columns or values;
- no extra database reads;
- no change to execution, persistence, identities or statistics;
- no loss of warnings, evidence or disclosures;
- no new framework or dependency without separate justification;
- no reopening completed inspection cuts for style;
- the scope freeze is otherwise unchanged;
- WS11a and WS11b architecture and decisions are preserved.

**Division:** WS12 prepares the editorial evidence and a before-and-after
gallery. The release lead prepares the feasibility assessment, the affected
contracts and tests, the coordination requirements and the smallest
grouping. The maintainer reviews the visual direction before any production
work. No cut is allocated and no qualification campaign is started yet. The
work stays parallel to the correctness path. Implementation is coordinated
with M1 and WS12 to avoid re-rendering and duplicate verification.

### Visual direction accepted; cut proposal authorized (maintainer, 2026-12-29)

The maintainer reviewed WS12's checkpoint at `1f54caea`
(`dev/audit/ws12/presentation/gallery.md`, `handoff.md` and
`evidence.md`). He accepted the visual direction and authorized preparing a
bounded implementation proposal, with an independent coverage and grouping
review.

**Surfaces:**

| Surface | Disposition |
| --- | --- |
| Single-decision explanation | Essential |
| Decision histories | Essential |
| Explicit explanation selections | Essential |
| Backtest overview | Essential |
| Snapshot | Essential |
| Pulse context | High |
| Full summary opening | High |
| Focused completion summary | High |
| Valuation opening | Conditional: only if local and cheap |
| Sizing redesign; corporate-action presentation; sweep, review, walk-forward and target prints | Outside scope |

**Binding visual and evidence principles:**
- the vertical single-decision layout;
- strategy and post-risk targets both shown where they differ;
- explicit unavailable targets;
- absent and refused attempts kept distinct;
- no inferred prices, sizes, fees or affordability;
- UTC and timestamp precision kept;
- ordinary S3 return and invisible print;
- the structural header removed from complete single-decision displays, with
  the conversion hint reconciled with discovery requirements;
- histories keep counts, preview limits, omitted rows, attribution and
  discovery, with narrow-width continuation;
- selections keep exact names and order;
- the backtest overview grouped, with cash refusals prominent and every
  disclosure kept;
- snapshot dates in readable UTC;
- no internal pulse terminology;
- the full summary opening aligned with the overview;
- the completion summary's requested and achieved periods aligned.

**Technical boundaries** as before: no new exports, arguments, classes,
columns, values, reads, read-boundary changes, execution, statistics,
persistence, identity, format, lifecycle or dependency changes; no
rendering framework, templating, colour, Unicode or interactivity
requirement; no new gates; no reopening of unrelated inspection work. Small
shared helpers only where they remove real duplication. Production code
must handle arbitrary identifiers, values, evidence states and reason
codes.

**Grouping:** the preferred shape is one cut with one integrated
qualification, possibly with workstreams for explanation, run and context
presentation. No cut per print method. Identifiers come from the normal
collision check and stay unregistered until the proposal is accepted.

**Next checkpoint returns:**
1. allocation and grouping;
2. the smallest footprint;
3. affected methods, contracts and tests;
4. conflicts with accepted obligations;
5. ownership and sequencing against M1 and WS12;
6. reusable and incremental verification;
7. the effect on the critical path;
8. conditional items recommended for exclusion.

### Cut 72 approved (maintainer, 2026-12-29)

Asked "Do you approve Cut 72 as proposed, with D1 option a and D2 option
b?", the maintainer answered "yes". The proposal is at `700f15ad`
(`cut72_proposal.md`; review `cut72_review.md`, PASS_AFTER_PATCHES after
three rounds).

- **D1, option a:** the overview's `Point in time:` entry is one labelled
  entry that may continue on indented lines. One contract sentence in
  `#contract-availability-disclosure`, keeping the `summary()` clause and the
  no-assumption-label rule.
- **D2, option b:** the full summary's completion section and the run-info
  print stay verbatim. Only the focused completion print takes the aligned
  layout.
- The valuation opening is excluded.

Registered on `integration/v0.3.0` at `9b6cd5c2`: Cut 72, WS135 (LDG-3465,
LDG-3466) and WS136 (LDG-3467, LDG-3468).

Not covered by this answer: the corporate-action refusal-count discrepancy
in the overview, which stays routed to the maintainer, and the Cut 69
evidence-ID sorting ruling, which stands as the release lead's ruling on
the accepted text unless the maintainer overrides it.

### Cut 69 sorting and corporate-action counts (maintainer, 2026-12-29)

Answering "1: sort everywhere is good. 2: accepted":

1. **Cut 69 evidence IDs.** Every membership citation is deduplicated and
   byte-sorted, including the single-declaration case (`fact:…|set:…`), as
   the accepted MA1 text states. No exception for existing text.
2. **Corporate-action refusal counts.** The overview `print(bt)` shows the
   two refusal counts the contract requires of `print()`. The fix is folded
   into WS136's LDG-3467 (register `integration/v0.3.0`), with a witness that
   fails on today's overview.

### Cut 69 third correction round authorized (maintainer, 2026-12-29)

The round 2 re-check (`dev/audit/ws131/close_review.md` on
`fix/ws131-membership-ties`) was CHANGES_REQUIRED, with findings 1, 2, 4, 5
and 6 resolved. Asked "Do you authorize a third correction round on Cut 69,
limited to those two items?", the maintainer answered "yes". The round is
limited to:

1. **Finding 3:** the remaining shapes on the detail path. Clock groups are
   built on first detail use, the detail-only vector is dropped from the
   ordinary plan, only the winning span is looked up, and each cell is
   collapsed once at the boundary.
2. **Finding 7:** the probe compares ordered rows of time, instrument,
   numeric price and target. The owed evidence run follows a passing
   re-check.

### Cut 67 closed, LDG-3461 and LDG-3462 accepted, Cut 69 probe disposition (maintainer, 2026-12-29)

Asked "Do you close Cut 67 and accept LDG-3461 and LDG-3462, and approve the
Cut 69 probe fix within the evidence run?", the maintainer answered "yes".

- **Cut 67** (WS129, LDG-3454) is closed after its close review and
  combined qualification q2 (`qualification_q2.md`).
- **LDG-3461 and LDG-3462** are complete. Cut 71 stays open for LDG-3463.
- The q2 candidate `cf7daf27` is merged into `integration/v0.3.0` at
  `6fc21983`. Only planning files differ from the qualified tree. The
  register closure is at `71fd1ab4`.
- **Cut 69:**
  - Round 3 resolved finding 3; the product passes.
  - The remaining probe item (finding 7: capture callback values as numbers,
    with no `%.17g` text round trip) is applied within the owed evidence
    run, with no further product round.
  - Codex checks the probe lines together with the evidence record.

### Explanation prints: exact codes, with full reason combinations (maintainer, 2026-12-29)

The WS135 prints show outcome and reason codes exactly (`no_fill`,
`insufficient_cash`), where the accepted gallery showed "No fill" and
"Insufficient cash". The approval question for Cut 72 had not named this
point, so it went back to the maintainer.

- He noted that `no_fill` alone is not enough information, and that when
  the exact reason is a combination of codes, the combination must be shown
  ("if the exact reason why there is no fill are the permutations of the two
  labels we need to show that").
- Asked "Do you want exact codes kept, with history rows and the tally
  showing the full reason combination as above?", he answered "yes".

**Decision:**
- Codes print exactly; no label map.
- History rows print the exact stored combination (`execution_reasons`),
  for example `trading_halted|insufficient_cash`, not only the primary
  reason.
- The whole-result tally gives the reason combinations of every outcome
  other than a plain fill, counted over the whole result.
- The single-decision view is unchanged: the primary reason on its own
  line, and all reasons when they differ.

Recorded in LDG-3465's scope on `integration/v0.3.0`. Implemented as a
WS135 correction with a focused re-check; it rides the qualification after
q3.

### Release campaign shape and PMwR decisions (maintainer, 2026-12-29)

Sources: WS3/WS9's `campaign_minimum.md` (`6110165e`), the maintainer's
written position on it, the independent check (`campaign_minimum_check.md`)
and `pmwr_amendment_consolidated.md`. Asked "Do you confirm the campaign as
you outlined it, with the verified-opening gates and the clocked short-book
split kept, and the PMwR decisions 1 to 6 and 9 as recommended?", the
maintainer answered "yes".

**Campaign.** The full campaign (981 to 1,001 exclusive minutes) is
replaced by the reduced campaign with these dispositions. Every binding
gate, parity and the measurement-integrity rules are unchanged.

| Item | Decision |
| --- | --- |
| Synthetic grid, obligation 4 | **Not amended.** All nine cells stay: 10, 100 and 1,000 candidates at 1, 2 and 4 workers |
| Sharadar 1,000 candidates on five years, obligation 4 | **Amended:** four workers only, one run. Reinstate if the run fails or its cost per candidate exceeds the scaled 100-candidate figure by more than 20%. The comparison accounts for the differing windows; unexpected memory growth or a worker failure triggers investigation; no quantitative real-data speedup claim at 1,000 without a measured sequential reference |
| Shared-memory feasibility comparison, obligation 25 | **Amended:** deferred to the sweep-architecture RFC with its research questions. Kept in v0.3.0: H1's five limits, the staged-copy measurement and the 10% referral, parent and worker memory evidence, worker parity, RNG equivalence, the supported worker envelope and guidance |
| One-worker phase profile (G4), obligations 5 and 22 | **Kept** |
| Short-book attribution, obligation 6 | **Kept in full:** counts and the clocked early/late split |
| Verified opening, obligation 15 and the snapshot method | **Gates kept:** both tiny fixtures, the same-workload A/A calibration, the saving and one-thread checks. WS3/WS9 prices it |
| Matched v0.2.2 grid cell | B's grid cell serves obligation 4's matched cell, with the larger geometry reported separately |
| Memory sampler beside timed runs | Only with demonstrated measurement neutrality and protocol compatibility; otherwise its own memory window |
| Other reductions (A/A subset, one Sharadar repetition at 100, walk-forward and inspection subsets) | As in revision 2 of the proposal, corrected per the independent check |

WS3/WS9 delivers revision 2 with the priced total (estimate: about 10 to
10.5 exclusive hours, two nights). The campaign runs overnight, unattended,
under the stop rules of the proposal's section 7. The macro-plan record of
the two amendments is installed with revision 2. Registration and execution
still need the integrated Cut 64 candidate and the maintainer's go-ahead
per night.

**PMwR.** Decisions on the open points of the amendment
(`pmwr_amendment_consolidated.md`, section 2):

1. Blocked timing with drift control: the stored PMwR block and fresh ledgr
   timing on the frozen build, with both sessions' statements, plus one
   same-session control run (about 25 minutes) that stores nothing.
2. Linux one-process memory reported as a separate metric.
3. The power plan is declared; the launcher that sets and restores it is
   versioned.
4. A short timing slot for the four rows; the 600-minute cap is confirmed
   later, for the publication run.
5. Docker Desktop and WSL updates are held until the release-side runs.
6. Pre-tag evidence is a development run on the frozen commit; the run on
   the tag is the bench's publication step.
9. WS3's ratio admission checks apply.

Decisions 7 (an equity-only ratio) and 8 (the bench push and image
publication) wait for publication. Formal acceptance of the amendment still
waits for its prerequisites on the frozen build.

### Concurrency trial and the six-cell verified-opening protocol (maintainer, 2026-12-29)

Asked "Do you approve starting q4 beside q3 now, and the six-cell
verified-opening protocol for the campaign?", the maintainer answered
"yes".

- **Concurrency trial.** Combined qualification q4 (`candidate/v0.3.0-q4`
  at `bb32b44e`: the q3 candidate plus WS123) runs beside q3. Each has its
  own source archive, library, temp folder on E: and WSL directory; neither
  is a timing measurement. If either fails, it is rerun alone before the
  failure is read. This is a trial. A standing change to the
  one-heavy-job rule needs its own approval.
- **Verified opening.** The campaign uses a six-cell successor protocol:
  both tiny fixtures, the real workload at default, one and four threads,
  and the 800k case, in a calibration window and a comparison window. Every
  gate and named case stays. The dense cold cell and the four warm cells
  are dropped; the Cut 43 gate window times those warm clocks. This replaces
  the registered protocol's "all eleven cells in each window" for the
  retained build. Estimated campaign total: 10.5 to 10.7 exclusive hours.

### Cut 69 closed; home-directory paths (maintainer, 2026-12-29)

**Cut 69.** The maintainer's words: "I accept the independent review and
qualification evidence and approve closure of Cut 69 (WS131, LDG-3456). The
production-line variance is accepted as justified by the validation,
deterministic resolution and attribution requirements. The recorded cost
evidence is sufficient for this cut." Merged into `integration/v0.3.0` at
`7391f90d`; register closure at `d7538e05`. Qualification record:
`qualification_q3.md`.

**Home-directory paths.** Commit `7e1d1a1c` on `fix/ws133-shared-settings`
carries six ordinary local paths under the Windows user folder in a task
file, later redacted at `3238455b`. It holds no credentials or other
sensitive data. The maintainer's decision:
- keep the no-rewrite rule; no branch is rewritten;
- keep the affected commit out of the release history: Cut 70 integrates as
  one squashed commit;
- redact the remaining coordinator paths in a forward commit (three lines in
  `coordination.md` and `messages.md`; done);
- remind agents to use repository-relative paths or `<home>` (update 42);
- consider a simple automated check for home-directory prefixes in the
  scheduled v0.3.1 governance review;
- no new workstream or qualification gate.

For the record: the same user-folder prefix appears in files that are
already on `main` and in the release tree from earlier cuts (probe scripts
with default library paths, evidence commands, older packets). They are not
changed here.

### WS132 go-ahead; q5 beside q4 (maintainer, 2026-12-29)

Asked "Do you approve WS132's implementation once Cut 64 is registered, and
starting q5 beside q4 now?", the maintainer answered "yes".

- **WS132** (LDG-3458, the membership digest): WS3/WS9 may implement it as
  soon as Cut 64 is registered with it. Until then, preparation only. WS126
  and WS132 share one integration baseline and one format transition, with
  separate ownership and separate independent reviews.
- **q5** (`candidate/v0.3.0-q5` at `ec547564`: the q4 candidate plus Cut 70
  at `9011e79d` and the WS135 reason-combination correction at `1bb5565c`)
  runs beside q4, under the same isolation as the q4 trial. A standing
  change to the one-heavy-job rule still needs its own approval.

### Parity scope for the pin outcomes and the private v0.2.2 worker (maintainer, 2026-12-29)

Sources on `audit/ws3-ws9-v0.3.0`: `dev/audit/ws3_ws9/parity/pin_port_map.md`
and `private_worker_port_map.md`. Asked "Do you approve porting 164 pin
workloads with the 64 internal ones recorded as not ported, and the six
private-worker defaults?", the maintainer answered "yes". This disposes
what "reproduce" means under measurement obligation 1 for these two
records.

**Pin outcomes (235 recorded workloads).**
- Five crossover workloads are ported already, with no value differing.
- 164 more are ported through exported functions and copied fixtures.
- 64 that drive engine internals (the `max_pulses` field, explicit fold
  lists, other single internals, fold seats and the fold probe) and the 2
  retired at the switch are recorded as not ported, with the reason per
  class. The probe is not rebuilt.
- Every difference is listed and attributed to its owning cut. Tables with
  no public reader are listed as not compared.

**Private v0.2.2 parity worker.** The six proposed defaults are accepted:
1. a content check of every snapshot table against the reference replaces
   snapshot-hash equality across versions;
2. only the tables the v0.2.2 reference froze are compared: equity, fills,
   ledger, sweep candidates, walk-forward folds and scores;
3. a table whose public shape changed is compared on shared outcome columns
   from a committed column list, ordered by an outcome key;
4. numeric equality stays exact; a difference is listed and attributed,
   never tolerated in advance;
5. printed text and summary objects are not compared;
6. a new commit gate names the v0.2.2 tag and the retained product.

### Cut 64 approved; registration and implementation authorized (maintainer, 2026-12-29)

The maintainer's words: "I approve the joint Cut 64 proposal as submitted at
`80151a712` on `plan/m1-cut64`, including the reconciled WS132 proposal, the
independent review briefs and responses, the applied corrections and the
final focused verification. I accept the proposed grouping, ownership,
implementation sequence and qualification requirements."

**Registered** on `integration/v0.3.0` at `8a23c32d`: Cut 64 with WS126
(M1: LDG-3448, then LDG-3449) and WS132 (WS3/WS9: LDG-3458).

**Authorization.** Both owners may implement once the cut is registered and
the release lead has named the common implementation baseline. LDG-3448 and
LDG-3458 run in parallel; the coordinated transition under LDG-3449 follows.
This confirms the earlier WS132 implementation authorization.

**Format transition, confirmed as proposed.**
- One common implementation baseline.
- One verified predecessor and one combined candidate format marker,
  applied by WS126 **before timing**. This supersedes the marker-after-window
  order in WS132's earlier handoff.
- The accepted membership digest representation and diagnostic codec
  transition.
- No intermediate consumer format, migration, compatibility reader,
  retrospective masking or historical inference.
- Existing component versions and identity semantics stay where the
  proposal specifies and the implementation evidence confirms.
- The candidate marker is provisional until qualification passes. No second
  marker edit is authorized.

**Qualification and acceptance, unchanged in full.** Separate independent
implementation and close reviews for WS126 and WS132; installed positive
and negative controls; corruption and removal witnesses; identity and
recovery verification; the combined debug qualification, debug comparison
and both package checks; all eight Cut 43 gates on the calibrated base
`a4813f38`, the registered protocol, ten cells and eight pairs, under the
exclusive conditions. A gate miss, material regression, unexplained
identity movement, changed proof boundary or substantive design departure
returns to the maintainer. No threshold or requirement is relaxed.

**Implementation discipline.** Keep to the accepted design: the shared
performance policy, existing validation boundaries, bounded membership
capture and reuse of the existing diagnostic reconstruction. Review
emphasis, without new tickets or gates: the complexity and maintainability
of the diagnostic decoder; no unnecessary duplication, speculative
abstraction or unrelated refactoring.

**Not covered.** Final workstream acceptance, the format freeze,
measurement execution and publication keep their own decisions.

**Common implementation baseline** (release lead): branch
`baseline/cut64-v0.3.0` at `0d02fec7`. It is `integration/v0.3.0` at
`8a23c32d` plus WS123 (merged from `3e47ed89`), Cut 70 (one squashed commit
from `9011e79d`) and WS135 (merged from `1bb5565c`). Its product code and
tests equal the q5 candidate `ec547564`. It is provisional: WS123, Cut 70
and WS135 are not yet closed. A correction to any of them lands on the
baseline as a further commit, never as a rewrite.

### Machine concurrency rule; compute allocation (maintainer, 2026-12-29)

**Concurrency.** Evidence: `qualification_q4.md`, "Concurrency trial". Asked
"Do you approve the standing rule of up to two isolated correctness jobs at
once, and one trial of the Windows and Linux checks of a single job running
in parallel?", the maintainer answered "yes".
- The standing rule is in `coordination.md`, "Machine queue": exclusive
  work keeps its isolation in full; at most two isolated correctness jobs
  share the machine; light work runs beside them.
- One trial may run the Windows and Linux checks of a single job in
  parallel. It becomes standard only after a clean run.

**Compute.** The maintainer used the first Fable reset and asked for about
30% less Claude consumption while keeping throughput: Codex as the default
executor for coherent delegated units, Claude for coordination, judgement,
acceptance and reviews where its view adds confidence. An operating target,
not a cap. No governance change.

### Two test dispositions: Cut 70 seal refusal; WS132 recovery refusal (maintainer, 2026-12-29)

Context: `qualification_q5_q6.md` (one failing test on the Cut 70 build)
and WS3/WS9's analyses. The maintainer's words: "I approve both
dispositions."

**Cut 70.** "Retain the public seal refusal under unsupported DuckDB
settings. Amend the existing Cut 57 test to expect the typed refusal and
verify that the snapshot remains unchanged. Preserve the independent
hash-level demonstration of immunity to caller settings, including the
existing macro-shadowing, canonical ordering, thread-setting and
attached-source verification coverage."

**WS132.** "Approve refusal during recovery when an edited ledger
contradicts the run's retained diagnostic evidence. Amend the
reconstruction contract and corresponding test accordingly. Preserve the
following distinctions.
- The ledger remains the authoritative source for economic reconstruction.
- Recovery must refuse detectable contradictions between the ledger and
  retained evidence before replay, repair or publication.
- Snapshot verification does not authenticate ledger events. Coherent
  alterations that evade the available consistency checks may still affect
  reconstruction.

Verify that the refusal leaves persistent state unchanged. Preserve the
existing positive reconstruction, projection repair and rollback coverage.
Keep this within the approved WS132 validation architecture. No additional
authentication mechanism, independent reconstruction implementation or
expansion of scope is authorized."

**Also.** Both corrections proceed, with publication through the
established process and the necessary combined requalification. All
independent reviews and qualification gates are preserved. "q5 and q6
remain failed qualification records." The row-level reconciliation of the
outstanding pin-outcome differences is agreed: "No relaxation of parity
requirements."

**Pin-outcome scope, for the record.** The port reproduced 155 workloads
through public functions, with 5 earlier, and classified 75 as not ported:
63 engine-internal, 2 retired, and 10 whose recorded strategies keep a
mutable environment across pulses, which strategy admission refuses. The
earlier decision named 164 and 64 from a static count.

### WS132 proof boundary and point-read cost; parity reconciliation (maintainer, 2026-12-29)

Addressed to the release lead and WS3/WS9, after the preliminary WS132
cost look (point read: first 1.125, later 1.264; first history read 1.052).

**Binding interpretation.** The accepted synthesis
(`rfc_membership_authority_evidence_correspondence_v0_3_0_synthesis.md`,
lines 143 to 152) says: "A point verifies the complete prefix at the
requested header, including a point served from stored decision rows. Keep
its shortcut for generating holds." The accepted WS132 proposal, section 2,
confirms it. "The mandatory membership proof therefore stands, including
for stored-point reads. No relaxation of the proof boundary is authorized."
Verification stays within the reconstructing statement, independent of
output filtering, with refusal on empty filtered results where applicable,
and without relying on an earlier verification or a cache hit as proof.

**Point-read performance.** Investigate, within the existing WS132
implementation and review scope, whether the implementation removed more
of the stored-point optimization than necessary: keep the shortcut that
avoids generating omitted holds when a stored decision already answers the
request (`R/diagnostic-decoder.R`, lines 776 to 786 at `3d331093`), while
verifying the complete ordered prefix at the requested header. Establish:
- which operations account for the additional 0.2 seconds per point read;
- whether unnecessary axis resolution, hold generation, materialization or
  other work can be avoided;
- whether a simpler, cheaper statement satisfies the accepted verification;
- the measured effect and complexity of any credible alternative.

Keep the corruption, substitution and removal controls, including
stored-point and empty-filtered reads. Keep it proportionate: "I do not
want another cache, a second decoder, additional persisted evidence,
speculative abstractions or substantial architectural complexity
introduced merely to recover 200 milliseconds." If the current
implementation is the simplest economical one, report that with evidence.

**History reads and qualification.** Continue the investigation of the
first-history figure. All eight Cut 43 gates stay binding under the
registered protocol: no threshold change, methodological relaxation,
selective retry or removed cell. The shared-machine figures are
preparation evidence; formal qualification on the joint candidate decides.
Material regressions stay with the maintainer even where gates pass. He is
"provisionally comfortable with the projected absolute point-read timings
if the implementation is economical and the formal gates pass. This is not
advance acceptance."

**Parity.** Continue the row-level reconciliation of the 50 outstanding
kinds, with particular attention to: exact-price propagation through
sizing, fees, cash, positions, realized P&L and equity; the
`s2_sizing_batch` and `s2_sizing_combo` cases and their transformed
execution prices; discontinuities at affordability, lot rounding, risk
limits and rebalancing thresholds; complete sweep vectors where the kept
first pairs do not establish column maxima; candidate ranking or selection
consequences; and owners for the structural and diagnostic differences.
"Small magnitude alone is insufficient grounds for accepting an unexplained
difference." A genuine economic discrepancy, unexplained decision change or
evidence-integrity finding is escalated.

**Scope.** Both investigations stay within the existing workstreams. No
optimization cut, scope expansion, governance change or weakened
qualification. The consolidated WS132 performance assessment and any
substantive parity finding return to the maintainer; otherwise the
implementation, independent review and qualification sequence proceeds.

### WS123 accepted, Cut 61 closed; Cut 68 starts (maintainer, 2026-12-29)

The maintainer's words: "I accept WS123 (LDG-3444 and LDG-3464) and close
Cut 61, including the independent review briefs and responses, installed
production evidence, Windows alias controls, dedicated CI results and
combined q4 qualification."

- Merged into `integration/v0.3.0` at `4e5a043e`; register closure at
  `2ff4dd1c`.
- "The existing hosted lint findings remain with WS13 under the planned
  cleanup. No release certification requirement is waived."
- Cut 68 proceeds through Codex immediately after integration, keeping the
  planned revalidation against Cuts 64 and 65. Branch
  `fix/ws130-walk-forward-folds` from `2ff4dd1c`.
- The publication and qualification sequence of update 45 continues for
  WS125 and WS126.
- **Routine, retained at the maintainer's request:** the release lead reads
  every specialist handoff at the start of each status check, and flags any
  agent awaiting manual reactivation or an outstanding coordination
  response.

### Cut 70 closed; WS135 accepted (maintainer, 2026-12-29)

Evidence: `qualification_q8.md`. Asked "Do you close Cut 70 and accept
WS135?", the maintainer answered "yes".

- **Cut 70** (WS133, LDG-3459, LDG-3460) is closed.
- **WS135** (LDG-3465, LDG-3466) is accepted. Cut 72 stays open for WS136.
  Owed, as the cut requires: a repeat of the explanation read and print
  evidence after Cut 64.
- Integrated by merging `baseline/cut64-v0.3.0` into `integration/v0.3.0`
  at `005e6541`; register closure at `bd13d602`. Cut 70 arrives as squashed
  commits, so its early task-file commit is not in the history. The
  integration tree's product code equals the qualified baseline.
- **One-off, same day:** the maintainer allowed a third concurrent
  qualification (q9, Cut 68) beside q7 and q8. The standing limit stays at
  two.

### Cut 63 closed (maintainer, 2026-12-29)

Evidence: `qualification_q7.md` and M1's `handoff-ws125.md` and
`handoff-q7.md` on `plan/m1-v0.3.0`. Asked "Do you close Cut 63?", the
maintainer answered "yes". Cut 63 (WS125, LDG-3447) is closed and merged
into `integration/v0.3.0` at `fd427724`; register closure at `1b6d4552`.

### Cut 68 closed; option C approved for WS132; campaign and parity (maintainer, 2026-12-29, evening)

The maintainer's message, verbatim:

> I accept WS130 (LDG-3455) and close Cut 68, including the independent
> review and its focused confirmation, both changed test expectations, and
> the q9 qualification evidence.
>
> The fold-aligned result shape and stronger per-slot verification are
> justified. Proceed with integration and register closure. Preserve the
> planned integrated revalidation after Cuts 64 and 65.
>
> WS132 — consistent availability reads
>
> I approve implementation of option C subject to the following
> conditions, retaining your proposed safeguards wherever they are
> stronger.
>
> 1. Cache reuse within an explicit transaction is eligible only when
>    ledgr itself established the read transaction on a previously idle
>    connection. Caller-owned transactions retain cold validation. Never
>    commit or roll back a caller's transaction.
>
> 2. Establish and preserve one consistent database snapshot across all
>    contributing reads, including diagnostic evidence, membership,
>    positions, marks, header verification and the resulting availability
>    or explanation projection.
>
> 3. Preserve existing cache invalidation protections. Explicitly address
>    the possibility that a concurrent commit changes the persisted-state
>    metadata after the read snapshot has been established. Validation of
>    snapshot A must never be published or reused as validation of
>    snapshot B. Where safe correspondence cannot be established, validate
>    cold. The filesystem probe is supporting evidence, not a general
>    guarantee.
>
> 4. Preserve mandatory membership proof within every reconstructing
>    statement, including stored points and empty filtered results,
>    independently of whole-trace validation-cache reuse.
>
> 5. Demonstrate the relevant concurrent modification, stale-cache,
>    caller-owned transaction, rollback and error-path cases on both
>    supported DuckDB versions. Preserve interactive read-only behaviour,
>    independent implementation review, integrated qualification and all
>    eight Cut 43 performance gates.
>
> Keep the implementation focused. Avoid a new general-purpose transaction
> framework, additional persisted evidence or unnecessary cache machinery.
> If safe reuse requires substantially broader architectural changes,
> return to me before expanding the implementation.
>
> This authorizes the correction within WS132. Final implementation
> acceptance, the format transition and performance qualification remain
> subject to the established process.
>
> Campaign and parity
>
> I acknowledge withdrawal of the six campaign decisions. No campaign
> amendment or reduction in required evidence is approved at this point.
> Bring me the corrected consolidated decisions and reconciled night
> budgets after independent verification.
>
> The historical capture results are encouraging. Complete the independent
> check of the bounds, restart recipes, remaining identity evidence and
> coverage limitations before requesting my parity disposition. No
> relaxation of parity requirements.
>
> WS132 remains the immediate priority. Preserve the existing scope
> freeze, governance process and agent responsibilities.

**The release lead's proposed safeguards, which the maintainer retains
"wherever they are stronger"** (as put to him before this decision):

1. The store-state token is read inside the transaction; any mismatch
   validates cold.
2. The reviewer's interleaving (a second connection deletes one sealed
   close after the header check and before the marks are read) is a
   witness that fails before the fix.
3. The clean-context Fable close review examines the token specifically.
4. The file look comes only after the first SQL read of the store, because
   DuckDB fixes a transaction's snapshot at the first statement that reads
   the store, not at BEGIN (`dev/audit/ws132/snapshot_probe.R` on
   `fix/ws132-member-digest`).
5. Inside ledgr's own read transaction a cached proof may be used, never
   stored. The proof is stored only by the existing validation outside a
   transaction, unchanged, run once before BEGIN. A miss inside the
   transaction validates cold and stores nothing.

**Release lead's reading, for the implementer.**
- This is correction round 2 of WS132, finding 2. The cache rule may now be
  changed in the one case of condition 1.
- Condition 3 is stricter than the probe: the argument for correspondence
  between the validated state and the snapshot must be stated in the
  handoff and the contract, and where it cannot be made the read validates
  cold. The probe's 70 observed commits support it and do not prove it.
- Condition 5 names the witness classes: concurrent modification, stale
  cache, caller-owned transaction, rollback and error path, on DuckDB 2.0.0
  and 2.0.1.
- Broader architecture than a read transaction around the view's reads and
  the one cache condition returns to the maintainer first.

### Allocation and sequencing confirmed; Cut 65 after Cut 64 (maintainer, 2026-12-29, 21:15)

Verbatim:

> Keep the current allocation and sequencing.
>
> Defer Cut 65 implementation until Cut 64 integrates, as originally
> planned. M1 can remain parked until the joint candidate is ready. There
> is no need to generate additional work simply to maintain utilization.
>
> Please flag explicitly when M1 needs manual reactivation for LDG-3449.
>
> Continue with the WS132 probe, correction and independent re-check as
> agreed. Keep parity remediation and campaign preparation progressing
> alongside it.
>
> If the joint candidate becomes available tonight, prioritize the format
> transition and combined qualification under the existing authorization
> and machine-queue rules.
>
> All governance, qualification requirements and agent responsibilities
> remain unchanged.

### Working forecast accepted; scheduling improvements; capacity; parity and calibration direction (maintainer, 2026-12-29, about 22:30)

Evidence: `forecast_2026-12-29.md`, `parity_table_check.md`,
`protocol_review_ws3_integrated_1.md`. Verbatim:

> I accept January 6–7 as the working freeze forecast and January 11–12 as
> the working publication forecast. Retain January 4–5 as the achievable
> clean-path objective, without compromising qualification or governance.
>
> Please proceed with the proposed scheduling improvements under the
> existing rules.
>
> **1. M1 and WS12**
>
> Post both the standing instruction for M1 and the reactivation note for
> WS12. I will nudge both sessions tonight.
>
> M1 may proceed with LDG-3449 when the joint candidate and your
> corresponding numbered update are available, following successful
> independent re-check of WS132 and the existing authorization. Retain the
> agreed sequencing for Cut 65.
>
> WS12 may resume bounded preparation against the current integration tip,
> covering integrated changes, NEWS, article preparation, reference and
> help-edit inventories and other stable material. Preserve published
> history when incorporating integration. Final executable documentation
> and evidence remain subject to the existing dependencies.
>
> Continue explicitly flagging any manual reactivation required from me.
> Avoid continuous model-driven polling.
>
> **2. Capacity correction**
>
> M1 is already running on Codex Astra, as are WS12 and ledgr-bench. Only
> the coordinator and WS3/WS9 are currently running on Claude.
>
> The Claude holiday multiplier ends January 3. The weekly allowance resets
> January 3 at 14:00. Codex resets January 5 at 00:23. I have one remaining
> Fable reset and will notify you when I use it.
>
> Retain the existing consumption guidance and responsibility allocation.
>
> **3. Scheduling improvements**
>
> I support the proposed second WS3/WS9 worktree, advance preparation of
> the lint and certification material, combined qualification of Cut 65
> and WS136 where applicable, advance submission of maintainer decisions,
> and untimed integrated-candidate bench qualification under the existing
> prerequisites.
>
> Please bring the Cut 65 proposal, lint proposal and calibration-noise
> recommendation as soon as each is decision-ready. Approval of a proposal
> does not supersede its implementation dependencies.
>
> **4. Campaign accounting**
>
> Please reconcile the Cut 43 gate window in the revised forecast and
> campaign budget. It currently appears both in the Cut 64 qualification
> sequence and in the original night-one allowance.
>
> Reuse the qualification record wherever the existing applicability and
> invalidation rules permit. If a repeat is required, identify the
> specific reason and price it separately. Preserve all eight gates.
>
> **5. Parity**
>
> I accept the independent review's findings and the proposed corrective
> work. The exact replay is useful conditional arithmetic evidence.
>
> Please distinguish independently compared economic events, arithmetic
> conditional on those events, identity reconciliation, structural
> differences and outstanding coverage explicitly in the revised table.
>
> Prefer direct comparison of recorded historical and current values
> wherever available. Avoid developing another independent implementation
> of the economic engine where simpler evidence discharges the obligation.
>
> No parity relaxation or acceptance of outstanding gaps is granted. Treat
> parity as near-critical until the revised evidence passes independent
> review and the remaining questions are ready for my disposition.
>
> **6. Calibration**
>
> Bring the proposed calibration-noise margin with its empirical or
> methodological basis before registration and measurement. Keep
> calibration validity distinct from the economic interpretation of
> performance differences.
>
> All existing governance, independent reviews, qualification gates, scope
> freeze, agent responsibilities and timing-authority requirements remain
> unchanged.
>
> Max

### Lint cleanup: option A approved (maintainer, 2026-12-29, 22:20)

Evidence: `lint_cleanup_proposal.md` (399 blocking findings on integration
`c9ee62fb`: 185 layout-only, 214 token-level). Asked "Do you approve option
A for the lint cleanup cut: layout fixes and mechanical token-level fixes
in one cut of two commits, each with its proof, to run after Cut 64, Cut 65
and the run presentation integrate?", the maintainer answered, verbatim:

> I approve option A for the lint cleanup.
>
> Proceed with one bounded cut comprising two separately reviewable
> commits, the first for layout-only changes and the second for the
> specified mechanical token-level changes. Retain the existing blocking
> lint configuration without suppressions or exceptions.
>
> Sequence the cut after Cut 64, Cut 65 and WS136 integrate, as proposed.
> Recount against the retained integration tip before implementation.
>
> For the second commit, restrict the equivalence checker to the explicitly
> authorized transformations. Please account for ledgr's use of deparsed
> function bodies and source representations in deterministic fingerprints
> and strategy identity. Normalized expression-tree equivalence alone does
> not establish identity equivalence.
>
> Preserve all existing economic assertions, expected values, fixtures,
> identity requirements, independent reviews and qualification gates.
> Return any unexpected identity movement or non-mechanical change to me.
>
> Retain the 70-minute Cut 43 gate window as a separately identified
> contingency in the campaign budget. Once Cut 65, WS136 and lint have
> integrated, bring me one consolidated applicability assessment covering
> all changes since the Cut 64 gate window. Reuse valid evidence wherever
> justified. I am not granting an advance waiver.
>
> The WS132 Claude fallback is appropriate. Continue as planned.
>
> The existing scope freeze, governance process and agent responsibilities
> remain unchanged.

**Release lead's notes.**
- The authorized token-level transformations are exactly three: a compound
  semicolon becomes a newline; a multi-line function body is wrapped in
  braces; an `if`/`else` with braces on one branch gets them on both.
- Before the second commit, an inventory of every place where ledgr
  deparses a function body or hashes source text (strategy identity,
  deterministic fingerprints, worker bootstrap agreement, test fixtures
  that pin such values), and for each edited function whether it can reach
  one. Identity values are compared before and after on the installed
  build, not inferred from tree equivalence.
- The cut is not registered. It is registered when its dependencies have
  integrated and the recount is done.
- Owed to the maintainer after Cut 65, WS136 and the lint cut integrate:
  one applicability assessment of the Cut 64 gate record over all changes
  since the window.

### Overnight arrangements for the night of 2026-12-29 (maintainer, 22:40)

Asked "Do you want to give M1 the bounded overnight check? May the Cut 43
gate window run tonight if the qualification is clean and the host is
idle? And do you pre-authorize a bounded third WS132 correction round
within the approved design?", the maintainer answered, verbatim:

> I approve the following overnight arrangements.
>
> **1. M1 monitoring**
>
> Authorize bounded checks for the joint Cut 64 candidate and its
> corresponding numbered update every 20–30 minutes until 04:00 Vienna
> time. Prefer a lightweight deterministic check where practical, avoiding
> repeated model invocations. Once both triggers exist following a
> successful WS132 re-check, proceed under the existing LDG-3449
> authorization. If triggered before 04:00, continue the authorized work
> through completion.
>
> **2. Cut 43 gate window**
>
> I authorize one exclusive Cut 43 qualification window tonight,
> conditional on successful completion of the independent WS132 re-check,
> the joint candidate, the format transition, its independent review and
> the combined qualification.
>
> Preserve all existing measurement protocols, baselines, host checks,
> exclusivity requirements and eight performance gates. Coordinate machine
> ownership explicitly. If any prerequisite fails, the host is unsuitable
> or an unexpected process is present, defer the window. Restore the
> machine's original power plan on every exit path.
>
> Record all attempts and results. Any gate miss or invalid attempt returns
> to me under the existing rules. No automatic repeat, threshold change or
> wider performance campaign is authorized.
>
> **3. WS132 third correction round**
>
> I am retaining this decision. If the independent re-check requires a
> third correction round, document the remaining findings, their
> implications, the smallest credible remedy and your assessment of whether
> the implementation, design or brief needs reconsideration. Bring that to
> me in the morning.
>
> Continue all independent authorized work in the meantime, subject to
> machine exclusivity.
>
> Please prepare a morning checkpoint covering completed work,
> qualification results, outstanding decisions and the updated critical
> path.
>
> Existing governance, scope freeze, agent responsibilities and
> qualification requirements remain unchanged.

### WS132 close review: finding 3 taken before the gate window (maintainer, 2026-12-29, 23:30)

Evidence: `dev/audit/ws132/close_review.md` on `candidate/v0.3.0-cut64`
(PASS_AFTER_PATCHES at `7bdc7dc8`, independent clean-context Claude
reviewer). Asked "Do you approve taking finding 3's two-line product patch
tonight, before the gate window?", the maintainer answered, verbatim:

> I approve option A. Take finding 3 tonight before the Cut 43 gate window.
>
> The demonstrated case falls within the intent of my existing condition 4
> requiring mandatory membership proof independently of whole-trace
> validation-cache reuse.
>
> Authorize WS3/WS9 to apply the narrowly scoped two-line correction
> alongside the required test and documentation patches.
>
> Include a permanent regression witness for finding 3 that exercises the
> reused-validation case and demonstrates that removing the correction
> restores the failure. Preserve the existing proof boundary, refusal
> semantics and all baseline economic assertions.
>
> I accept the proposed clarification of NEWS and the contract regarding
> the transaction boundary, provided the wording accurately describes the
> implemented guarantees and all contributing reads remain covered by the
> consistent snapshot.
>
> Have the independent reviewer confirm the patches, requalify the
> resulting candidate and proceed with the previously authorized single
> exclusive Cut 43 gate window once all prerequisites are satisfied.
>
> Retain all eight performance gates, host controls, power-plan restoration
> and the existing stop and escalation conditions. No automatic retry or
> broader product change is authorized.
>
> An estimated completion of 03:30 is entirely acceptable.
>
> Please report the final candidate commit, review confirmation,
> qualification results and gate results in the morning checkpoint. Formal
> Cut 64 acceptance remains with me.

