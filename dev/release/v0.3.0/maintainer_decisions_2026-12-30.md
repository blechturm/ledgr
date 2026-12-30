# Maintainer decisions on the morning checkpoint (2026-12-30)

Role: record. Release lead. The maintainer's message of 2026-12-30, received
about 09:15, verbatim. It answers the five decisions in
`checkpoint_2026-12-30_morning.md`. Decisions 1, 2, 3 and 5 are approved
with the dispositions below. Decision 4 stays open.

Where this record and a relayed summary differ, this record governs.

---

I approve decisions 1, 2, 3 and 5 from the morning checkpoint as proposed,
with the following dispositions. Decision 4 remains open.

## 1. History-read regression — approved

Authorize one bounded correction on LDG-3458, confined to the history-read
performance regression.

Pursue the proposed reuse of work across consecutive identical views within
the current read. Preserve the mandatory membership proof, verification
against every applicable committed header, cache invalidation protections,
transaction consistency, existing refusal behaviour and reconstruction
guarantees.

Keep the decision-read proof unchanged. No cross-read cache expansion,
relaxation of the proof boundary, broader optimization cut or threshold
amendment is authorized.

Require appropriate regression and invalidation witnesses, independent
Claude review and full requalification of the corrected candidate.

If the bounded correction proves insufficient or requires a wider design
change, return the findings to me.

## 2. Second Cut 43 gate session — approved

I accept the two stores as representing the same sealed workload on the
evidence of their identical snapshot roots and all 29 matching content
digests.

Authorize the proposed correction to the local workload registry. Preserve
the original registry, invalid attempt and all associated evidence
unchanged. No retrospective relabelling or reinterpretation of that attempt
as valid gate evidence.

Following the correction in decision 1, independent review and successful
requalification, authorize:

* One preliminary two-arm exercise through the shared runner and checker on
  the proposed two cells, with all eight pairs, approximately twelve
  minutes.
* One complete Cut 43 gate window if the preliminary exercise passes and
  all existing prerequisites are satisfied.

Retain the calibrated baseline, frozen protocol, all eight gates, existing
thresholds, host controls, exclusivity requirements and power-plan
restoration.

Any failed preliminary check, invalid attempt or gate miss returns to me.
No automatic retry.

Please incorporate the two-arm workload and label verification into future
campaign preparation.

## 3. Cut 65 early implementation — approved

I explicitly amend my previous sequencing decision of 29 December.

M1 may begin Cut 65 on a separate branch based on the current reviewed
joint Cut 64 candidate at `1c07054f`, following the normal registration
process and the previously approved proposal, corrections and test
dispositions.

The format transition is complete and the outstanding WS132 performance
correction is sufficiently isolated to permit parallel implementation.

Preserve the following boundaries:

* Cut 64 must be accepted and integrated before Cut 65 integrates or
  closes.
* Reconcile Cut 65 against the final integrated Cut 64 tree, including any
  intervening corrections.
* Preserve the existing independent reviews, rebuilt-store witnesses,
  read-path measurements and qualification requirements.
* Retain the planned combined qualification with WS136 where applicable.
* No changes to the joint candidate by M1 as part of Cut 65 implementation.

Please register and communicate the revised sequencing promptly through a
numbered update. I will reactivate M1 directly.

## 4. Certification tooling — decision deferred

I am keeping this decision open pending a separate assessment of the
proposed implementation, its effort, maintenance burden and opportunities
for simplification and reuse.

The existing accepted certification obligations remain in force. No waiver,
deferral of binding requirements, implementation authorization, repository
configuration change or publication authorization follows from this
disposition.

Continue existing authorized preparation and read-only assessment. Keep the
certification tooling proposal available for our separate discussion.

## 5. Parity — approved

Authorize all four priced direct comparisons, in the proposed order of
priority:

1. Previously unread stored values.
2. Recovery after durable completion.
3. Recorded two-fold selection.
4. Full two-worker traces.

Reuse existing harnesses, recorded inputs and evidence wherever possible.
Preserve the pin digest requirements, separate execution environments,
exact economic comparisons and existing evidence classification.

Report any genuine behavioural difference promptly. Distinguish unavailable
evidence, untested behaviour, attributed differences and independently
established agreement.

Retain the outstanding feature-union hash coverage explicitly, particularly
the two non-empty uncompared occurrences.

Bring me the consolidated results and remaining unpriced obligations before
expanding the investigation further. The applicable comparison on the joint
Cut 64 candidate remains owed.

## General direction

Proceed with decisions 1, 2, 3 and 5 in parallel wherever dependencies and
machine reservations permit.

Preserve the current governance process, agent responsibilities, scope
freeze, independent review requirements and all existing qualification and
certification gates.

Continue the campaign reuse inventory and explicitly flag any manual agent
reactivation required from me.

Please update the critical-path forecast once the bounded repair is sized.
Keep the unresolved certification tooling route visible separately in the
publication forecast.

---

## Release lead's notes (not part of the maintainer's message)

- Decision 3 amends "Sequencing and qualification" in
  `maintainer_decisions_cut65.md` ("Implementation remains conditional on
  Cut 64 integration") and the deferral recorded on 2026-12-29 at 21:15.
  Everything else in that record stands.
- Decision 2 authorizes two things in order, each once: the preliminary
  exercise, then the window. Neither starts before the decision 1
  correction is reviewed and the corrected candidate is requalified.
- The numbered update for the agents is update 59 in `messages.md`.

---

# Second message: LDG-3458 disposition and gate authorization (2026-12-30, about 09:58)

The maintainer's answer to `ldg3458_correction_findings.md` (plan
`faf90ade5`) and to the question "Do you accept the history-read cost with
no correction, set 1.24 (later history) and 1.16 (first history) as the
values you accept for gates 5 and 7, and authorize the preliminary exercise
and the one gate window on `1c07054f8`?" Verbatim.

---

I accept your recommendation to retain the existing implementation without
further product changes.

The measured cost of the additional membership verification is acceptable
for the research workload concerned. The available bounded optimizations do
not justify their implementation, maintenance, review and requalification
costs.

## 1. LDG-3458 correction

Close the proposed bounded correction without implementation.

Preserve the complete membership proof, transaction consistency, cache
invalidation protections and existing refusal behaviour.

Record the possibility of incorporating the proof into the existing
hold-generating database statement as a future performance investigation,
without implementation commitment or expansion of v0.3.0 scope.

## 2. History-read performance disposition

For the specific Cut 64 candidate "1c07054f8", I approve the following
maximum ratios for my acceptance of the additional verification cost:

- Gate 5, later history — 1.24.
- Gate 7, first history — 1.16.

This is an explicit, narrowly scoped, one-time maintainer disposition for
the introduction of the mandatory membership proof.

Preserve the frozen protocol, gate script, original 1.05 thresholds, A/A
screens and actual PASS/MISS verdicts unchanged. Record the original misses
and their separate maintainer disposition transparently.

All other gates remain binding without amendment.

A result exceeding either acceptance ceiling, any other gate miss, a failed
calibration screen or an invalid attempt returns to me. No automatic retry.

## 3. Gate authorization

I supersede the correction-dependent prerequisite in my earlier
authorization.

Authorize the preliminary two-arm exercise on the qualified candidate
"1c07054f8", followed by one complete Cut 43 gate window if the preliminary
exercise passes and all existing prerequisites are satisfied.

Retain the existing exclusivity requirements, host controls, power-plan
restoration, calibrated baseline and evidence preservation requirements.

Bring the complete valid record back to me for Cut 64 acceptance. This
message does not itself close Cut 64.

## 4. Subsequent baseline

Following acceptance of Cut 64, use the accepted Cut 64 commit as the
performance baseline for subsequent cuts, with the original 1.05
history-read limits applying unchanged.

Include the required new A/A calibration in the revised campaign budget,
preferably within the first campaign night, subject to its separate
execution authorization.

Preserve the historical baseline and cumulative regression evidence.

## 5. Delegated task execution

Given the lost time on the campaign and parity tasks, please require a
lightweight startup verification for unattended delegated work. Confirm
that the delegated process has actually begun executing and is making
progress before recording it as running.

No additional monitoring infrastructure is requested.

All other governance, scope and qualification requirements remain
unchanged. Decision 4 concerning WS13 remains open.

---

## Release lead's notes (not part of the maintainer's message)

- The gate script will print MISS for gates 5 and 7 and exit without its
  PASS line. That is the expected, recorded outcome. The disposition is
  applied in the record beside the script's verdicts, never in place of
  them.
- "Returns to me" now covers: gate 5 above 1.24, gate 7 above 1.16, any
  other gate missed, a failed A/A screen, an invalid attempt, a failed
  preliminary exercise.
- The future investigation is parked in `inst/design/horizon.md` on
  `integration/v0.3.0`.
- The startup rule is in `coordination.md` and update 60.

---

# Third message: M1's polling cadence (2026-12-30, about 10:02)

Verbatim.

---

M1 has already responded to update 59. Please read its latest handoff at
`8516c031` on `plan/m1-v0.3.0`, particularly the Cut 65 implementation
report, the fifth test disposition and the requested publication
sequencing.

I am authorizing M1 to poll your planning branch approximately every 20
minutes during bounded waiting periods of up to eight hours for the
remainder of its active v0.3.0 responsibilities.

Please continue issuing numbered updates and checking M1's published
handoffs at your checkpoints.

This changes communication cadence only. Governance, technical ownership,
qualification requirements, integration authority and maintainer decision
rights remain unchanged.

Flag any occasion where M1 genuinely requires my intervention or manual
reactivation.

---

# Fourth message: fifth test disposition for Cut 65; WS136 may start (2026-12-30, about 10:12)

Answer to "Do you approve the fifth test change for Cut 65 as M1 proposes,
and may WS136 start now on its own branch from `1c07054f8`?" Verbatim.

---

I approve both outstanding decisions.

## 1. Cut 65 — Fifth test disposition

Approve M1's proposed amendment to
`tests/testthat/test-native-sweep-inputs.R:347-350`.

Explicitly assert the `ledgr_sweep_trades_excluded` warning and the
excluded candidate ID on each affected trade read.

Preserve the existing failed-only fixture, both zero-row assertions, live
versus reopened equality, the long-return checks and all existing economic
assertions. No warning suppression.

This follows directly from the previously accepted requirement to disclose
excluded candidates even when no candidate qualifies.

Please record this as the fifth authorized test disposition and communicate
it to M1 through the numbered update channel.

## 2. WS136 — Early implementation authorized

I authorize WS136 implementation on its own dedicated branch from the
reviewed joint Cut 64 candidate at `1c07054f8`, subject to the existing
registration and review requirements.

Apply the same sequencing boundaries as Cut 65:

* No modification of the joint Cut 64 candidate.
* Preserve the previously accepted presentation design and scope.
* Cut 64 must be accepted and integrated before WS136 integrates or closes.
* Reconcile against the final integrated Cut 64 tree, including any
  intervening changes.
* Preserve all required independent reviews, presentation witnesses,
  documentation checks and qualification requirements.
* Combine qualification with Cut 65 where appropriate.

Respect the exclusive machine reservation. Preparation and implementation
may proceed, but no R execution, rendering, builds or tests until the
exclusive period has formally ended.

## 3. WS13

Decision 4 remains open.

Please bring me revision 2 after its independent re-check, together with a
concise account of why the first proposal was judged unsound, how each
substantive finding was resolved and any remaining limitations or residual
risks.

The objective remains the minimum sufficient release infrastructure that
preserves our substantive qualification requirements.

All existing governance, agent responsibilities, qualification requirements
and the v0.3.0 scope freeze remain unchanged.

---

# Fifth message: WS13 architecture decided (2026-12-30, about 10:27)

Answer to the six questions in section 9 of `ws13_minimum_alternative.md`,
revision 3 (plan `c31da8e2e`). Verbatim.

---

I have reviewed revision 3 of the minimum-sufficient alternative and the
findings of both independent checks.

I agree with your revised recommendation. The assessment has established
that most meaningful savings come from reusing existing infrastructure,
while manual publication introduces additional complexity and sacrifices
safeguards for relatively little further saving.

The following are my decisions on all six questions in section 9.

## 1. Reuse-first architecture for Parts A and B — approved

Approve the reuse-first architectural direction for the measured dependency
floor and certification.

Preserve all substantive qualification requirements and the accepted
evidence obligations.

In particular, retain:

* Single-build certification and exact artifact identification.
* Exact dependency-floor restoration and verification.
* Existing qualification checks, adapted to consume the certified archive.
* Independent coverage execution and the accepted minimal-installation
  requirements.
* Complete terminal evidence verification and registered-record validation.
* Per-job evidence, explicit failure classification and a certificate that
  refuses missing or incomplete mandatory results.
* The accepted transient-failure and retry restrictions, including
  preservation and binding of both attempts.
* The independent obligation census and its detecting witnesses.

Prefer one implementation of each check, shared between ordinary CI and
certification wherever their requirements coincide.

Avoid duplicated execution machinery, parallel validation implementations,
unnecessary persistent schemas and general-purpose release infrastructure.

## 2. Publication executor — thin protected workflow approved

Adopt the single publication script inside a thin protected GitHub Actions
workflow as the intended architecture.

Preserve GitHub as the publication executor, the protected-environment
approval before any publication write, explicit maintainer confirmation,
the existing agent-client approval requirements and the publication
evidence chain.

Do not pursue the manual-publication alternative further.

Two corrections apply to revision 3.

### 2.1 Publication ordering

I explicitly amend the ordering in D9 to authorize the following sequence
after successful verification and approval:

1. Fast-forward `main` to the certified candidate.
2. Create the release tag at that exact commit.
3. Create the curated GitHub Release with the certified source archive,
   certificate and required evidence attachments.
4. Deploy the certified website bundle unchanged.
5. Perform the required read-back, smoke checks and publication closeout.

I prefer this ordering because an unsuccessful website deployment can leave
an otherwise complete package release available.

Record partial publication accurately. A failed or unconfirmed website
deployment remains outstanding and requires explicit disposition. It does
not authorize rebuilding the website, substituting artifacts, repeating
completed mutations blindly or declaring publication fully successful.

Update the accepted wording and affected procedural references consistently
through the existing governance process.

### 2.2 Publisher provenance

The accepted publisher-provenance requirement applies to both the thin
publication workflow and the implementation it invokes.

Before any publication mutation, establish that the executing workflow and
publication script correspond to the certified candidate's versions,
including any directly invoked publication helpers that materially
determine verification or mutation behaviour.

A differing workflow or publication implementation must cause refusal.

Include detecting evidence for a changed publication script as well as a
changed workflow.

The publication rehearsal and production execution should use the same
implementation, with only the authorized execution target and mutation mode
differing.

## 3. Ruleset verification — retain D11 and plan a disposable rehearsal repository

Retain the accepted D11 obligations and all six required outcomes. I do not
approve amendment 3 at this stage.

Plan a bounded rehearsal using a disposable repository with synthetic or
appropriately screened content and configuration representative of the
production repository.

Use it to exercise the actual publication machinery, including:

* Fast-forward promotion and tag creation.
* Refusal of prohibited branch and tag operations.
* Protected-environment approval.
* Publisher provenance and artifact verification.
* Transfer and deployment of the certified website bundle.
* Interrupted publication and controlled recovery.

Preserve the production configuration comparison, including the detection
of changes since the recorded verification. Identify any material
differences between the rehearsal environment and production, and state
what the rehearsal cannot establish.

Authorization to create the disposable repository, change external settings
or exercise remote mutations will follow separately once the bounded
rehearsal plan and requirements are available.

No production repository settings, credentials or protections may be
changed under this decision.

## 4. Terminal identity path wording — approved

Approve the proposed reconciliation in section 5.

Replace both fixed references to the eight paths with:

> the paths approved in the accepted LDG-3463 transition record

The accepted LDG-3463 record is the single authoritative source for the
permitted transition set.

The constructor, certification checks and refusal witnesses must use that
same source.

The 25 observed paths remain the scope of investigation. This decision does
not constitute their acceptance.

Preserve whole-payload equality, all other reference requirements,
independent review and my separate explicit acceptance of LDG-3463.

## 5. Part A — authorized to proceed now

Authorize Part A to proceed immediately through the normal governance
process, including the operative brief, independent cut review,
registration and subsequent implementation under the established
authorization sequence.

There is no need to wait for the remaining publication and certification
design questions before advancing Part A.

Reuse the existing dependency-floor machinery, refresh the measured
dependency graph, provide exact restoration and establish the required
Ubuntu and Windows evidence.

Preserve all required failure witnesses.

Coordinate final measurement against the settled dependency graph and
ensure that any `DESCRIPTION` changes are integrated and qualified before
product freeze.

Respect the current exclusive machine reservation and subsequent machine
scheduling.

## 6. Third independent review — authorized

Authorize one focused third independent review of revision 3, incorporating
the decisions and corrections above.

The review should assess the selected architecture only.

Its scope is:

* Resolution of the four required corrections from the second independent
  review.
* Preservation of the applicable D1–D12 obligations, subject only to my
  explicit amendments.
* Publication ordering, partial-publication handling and publisher
  provenance.
* Binding of the certificate, candidate, evidence, workflow run and
  attempts.
* Exact artifact transfer, particularly the certified website bundle.
* Failure handling, missing results, retry eligibility and retention.
* Ruleset verification and rehearsal coverage.
* Any remaining substantive omission, duplication or unnecessary
  engineering complexity.

Distinguish between design defects that must be resolved before approval
and implementation assumptions that can reasonably be settled through
registered witnesses and practical rehearsal.

Do not spend further review effort on the rejected manual-publication
alternative.

A further substantive correction round returns to me under the existing
governance rules.

## 7. Planning and remaining authorization

Please provide a revised, proportionate implementation estimate and
incorporate the selected route into the bottom-up release forecast.

Identify separately:

* Part A's dependencies and effect on product freeze.
* Parts B and C's dependencies and effect on publication.
* Work that can proceed alongside existing product qualification.
* Remaining machine requirements and maintainer interventions.
* Any risks to the current January 6–7 freeze and January 11–12 publication
  expectations.

Treat the current 91–154-hour estimate as provisional. I want sufficient
itemization to understand the main cost drivers, without introducing
another extensive estimation exercise.

The architectural direction is approved. Part A and the focused third
review are authorized as stated. Parts B and C remain subject to the review
outcome and their normal operative briefs, registration and implementation
authorization.

No publication, production configuration change, external repository
creation or relaxation of qualification requirements is authorized by this
message.

All existing agent responsibilities, governance requirements and the v0.3.0
scope freeze remain unchanged.

The guiding principle remains that ledgr is the product. Release
engineering should be conventional, comprehensible, reliable and economical
to maintain. We have now established the intended architecture. Please keep
the remaining design work bounded and move towards execution.

---

# Sixth message: the parallel execution plan accepted (2026-12-30, about 11:10)

Answer to `ws13_execution_plan.md` (plan `e32d470d4`) and to the question
"May sessions B1, B2 and C start scaffolding on scratch branches once the
third review returns no design defect, and may the new certification
workflow run on `cert/scratch-*` and `evidence/scratch-*` branches in the
production repository?" Verbatim.

---

I accept the parallel execution plan and the resource-based scheduling
approach.

Please retain tooling readiness around January 6–7 as the working
objective, with January 4 as the earliest credible outcome and January
11–12 as the publication objective.

I approve the following decisions.

## 1. Bounded scaffolding before registration

Following a satisfactory focused third review with no unresolved design
defects, I authorize B1, B2 and C to begin bounded scaffolding on dedicated
scratch branches while the combined cut proposal undergoes review and
registration.

This is an explicit, limited sequencing exception for WS13.

Permitted preparation includes:

- Shared interface definitions.
- Workflow skeletons and reusable job scaffolding.
- Synthetic fixtures and development harnesses.
- Provisional evidence and certificate structures.
- Non-mutating publication verification scaffolding.

Freeze the short interface contract before starting the sessions, as
proposed.

Preserve the independent cut review's authority to require changes or
reject the approach. Prepare the required detecting witnesses before
implementing the behaviour they govern.

No integration into the product or release branches, operative cutover,
production configuration change or publication is authorized before the
applicable registration and authorization requirements are satisfied.

## 2. Hosted scratch certification runs

I authorize hosted development runs in the existing ledgr repository using
the dedicated "cert/scratch-*" and "evidence/scratch-*" branch namespaces.

Preserve the accepted trigger architecture. Certification branches trigger
certification runs, while evidence branches supply their corresponding
evidence. Avoid duplicate ordinary CI runs.

Apply the following boundaries:

- Synthetic, screened fixtures and authorized repository content only.
- Development results remain explicitly distinguishable from binding
  release evidence.
- Scratch certification results must be ineligible for actual publication.
- No publication dispatch, protected-environment approval, deployment,
  release creation, release tag creation or production ref mutation.
- No production settings, ruleset, credential or permission changes.
- No access to publication credentials or publication write permissions
  through scratch jobs.
- Preserve the existing restrictions on private data, licensed inputs and
  sensitive local information.

Use the hosted runs to settle the outstanding GitHub implementation
assumptions as early as practical.

## 3. Combined cut for Parts B and C

Approve one coordinated cut containing the three workstreams B1, B2 and C.

Retain distinct technical ownership, bounded file ownership, relevant
independent implementation reviews, detecting witnesses and qualification
obligations.

Use one coherent proposal, registration and integrated close process
wherever the existing governance permits.

Part A continues separately through its already authorized process.

## 4. Parallel execution capacity

Prefer the four-session arrangement, subject to available Codex capacity
and the existing model-consumption instructions.

Avoid unnecessary idle polling and repeated context reconstruction. Retain
the delegated-work startup verification rule.

If capacity becomes restrictive, consolidate B2 and C as proposed and
report the resulting schedule impact. Do not silently displace
higher-priority product work or required independent reviews.

## 5. Remaining conditions

The disposable repository and its bounded rehearsal plan remain subject to
separate authorization.

The existing publication approval boundary, exact-artifact requirements,
qualification gates, independent review requirements, agent
responsibilities and v0.3.0 scope freeze remain unchanged, except for the
explicit scaffolding sequencing exception above.

Respect the exclusive gate session and machine reservations.

Continue recording estimated versus actual execution durations using
existing records. In particular, distinguish productive execution time,
hosted waiting time, review turnaround and maintainer handoffs.

Please proceed accordingly.

---

# Seventh message: three points for the focused third review (2026-12-30, about 11:15)

Verbatim.

---

Please include the following three points in the already authorized focused
third review before freezing the WS13 interface contract.

## 1. Terminal evidence path reconciliation

The accepted certification amendment and the draft interface contract
currently specify different evidence directories:

- Accepted amendment: "dev/release/v0.3.0/certification/terminal/"
- Interface contract: "dev/release_evidence/terminal/"

Please reconcile these explicitly.

I prefer the version-independent location proposed in the interface
contract for reusable release infrastructure, provided it preserves the
candidate-parented evidence commit, restricted diff, write-once semantics,
retention, provenance and all existing verification requirements.

If adopting that location requires a formal amendment, bring it to me for
disposition. Ensure that the implementation, contract, checker, fixtures
and playbook ultimately refer to one authoritative location.

## 2. Protected publication job and approval sequencing

The selected architecture describes verification inside the protected
publication job before the approval wait.

Please verify this against GitHub Actions' actual execution semantics.
Environment protection rules must pass before the protected job is sent to
a runner.

My preferred sequence is:

1. I review the certification record.
2. I approve the protected publication job.
3. The publication script verifies the certificate, artifacts, provenance,
   repository state, rulesets and deployment eligibility against the
   current state.
4. Only after every verification succeeds may the authorized publication
   mutations begin.

This preserves the approval boundary and ensures that verification occurs
immediately before publication.

Avoid introducing an additional workflow stage solely to perform
pre-approval verification unless an existing binding requirement makes one
necessary.

## 3. Retry eligibility and native failure evidence

Please check the interface contract against D7 and D8 explicitly.

Ensure that:

- Retry eligibility is established and recorded before the retry.
- Only the accepted transient failure classes qualify.
- Deterministic failures cannot be retried.
- A repeated transient failure blocks certification.
- Both attempts remain bound to the same candidate and certified artifact,
  with their evidence retained.
- Missing runner or job evidence cannot silently produce a successful
  certificate.
- The per-job evidence and certificate preserve or unambiguously reference
  the smallest useful native failure block alongside the native log
  references, as required by D7.

A maximum attempt count alone is insufficient to establish retry
eligibility.

Retain the existing prohibition on a separate log parser or duplicate
evidence store.

## Review scope and sequencing

These are additional attention points within the existing focused third
review. They do not authorize a separate review cycle or a broader
redesign.

Please resolve ordinary implementation and interface corrections within
the existing authority. Return any substantive design departure, required
amendment or unresolved material finding to me.

Freeze the interface contract once the review is satisfactory and the
relevant corrections have been incorporated. Then proceed with the
previously authorized bounded scaffolding and parallel execution plan.

All existing governance, agent responsibilities, qualification
requirements, publication safeguards and scope restrictions remain
unchanged.

---

# Eighth message: the simplified WS13 architecture approved (2026-12-30, about 11:50)

Answer to `ws13_conventional_assessment.md` (plan `f160290d0`). It
supersedes the architectural choices of the fifth message where they
differ; the fifth message's amendments of D9's order, of publisher
provenance and of the terminal path wording stand. Verbatim.

---

I have reviewed "ws13_conventional_assessment.md" at "f160290d0".

I approve the simplified WS13 architectural direction and the five
amendments, subject to the corrections and conditions below. I retain the
hosted terminal-evidence check and authorize the focused third review of
this revised design.

The revised approach is considerably closer to my intended balance between
qualification rigour and engineering proportionality.

Ledgr is the product. Release engineering should remain conventional,
dependable, inexpensive to operate and straightforward to maintain.

## 1. Architectural direction — approved

Adopt the conventional alternative in place of the previously selected
architecture.

I approve:

- Reuse of the existing dependency-floor builder and verifier wherever they
  demonstrably satisfy the accepted requirements.
- Certification as an extension of the existing check workflow.
- Native GitHub facilities for job execution, diagnostics, artifact storage
  and retry handling.
- A concise, durable qualification record.
- A protected publication workflow using standard tooling.
- Elimination of the separate publication script, rehearsal driver, custom
  certificate infrastructure and four-session interface contract where the
  revised architecture makes them unnecessary.
- The proposed two-session execution arrangement.

Retain the existing principle of parallel preparation alongside product
development.

## 2. Amendment 1 — Simplified certificate approved with corrections

I approve replacing the bespoke machine-validated certificate and per-job
record architecture with the proposed combination of GitHub's certification
run, artifact identity and a concise qualification record.

Three conditions apply.

**Completeness**

A successful aggregate job alone cannot establish that every mandatory job
was included in its dependencies.

The independent census review must explicitly reconcile the accepted
obligations with the implemented workflow, including aggregate
dependencies, matrix configurations, conditional execution and skipped
checks.

Missing, failed, cancelled or improperly skipped mandatory results must
prevent certification.

**Durability**

The qualification record must remain useful after GitHub's ordinary log and
artifact retention periods expire.

Attach a durable qualification record and the required evidence to the
GitHub Release. Markdown is acceptable. Preserve the necessary candidate
and artifact identities, gate outcomes, exceptions, failure dispositions,
retry history and evidence references or attachments.

Do not recreate the previous certificate architecture to accomplish this.

**Terminal and registered evidence**

Preserve the accepted terminal-evidence requirements in full, including the
binding requirements of Section 2.3 and the existing registered-record
obligations.

The concise qualification record may reference durable outputs from the
existing checkers rather than restating them.

## 3. Amendment 2 — Procedural retry approved

I explicitly approve the procedural retry mechanism in Section 3.

The coordinator is responsible for establishing eligibility from the
original failure evidence and recording the run, affected job, failure
class, supporting evidence and time before initiating the retry.

Preserve:

- The accepted transient classes only.
- One clean retry on the same candidate and immutable build artifact.
- Both attempts and their evidence.
- The prohibition on retrying product and test failures.
- A second failure blocking certification.
- Referral of ambiguous cases to me.

Do not assume that an incorrectly classified product defect will
necessarily fail again. A successful retry does not retrospectively
establish that the original failure was transient.

I accept documented coordinator judgement and GitHub's native attempt
history in place of dedicated machine enforcement of the declaration
chronology.

No retry branch, declaration commit, custom retry workflow or generalized
failure classifier is required.

## 4. Amendment 3 — Independent census review approved

I approve replacing the permanent mechanical census checker with an
explicit independent review obligation.

Retain the independently enumerated source inventory and reconciliation
against the implemented gate structure, including workflow steps, playbook
prerequisites and binding contract requirements.

Include a bounded deliberate-omission exercise to demonstrate that the
review method detects a missing obligation.

This is cut-level verification. It does not require permanent release
machinery.

## 5. Amendment 4 — Website content identity approved

I approve replacing archive-byte identity for the website with content
identity.

The comparison must cover the complete, deterministically ordered set of
relative file paths and their content hashes, detecting changed contents,
additions, removals and renames.

Compute and verify the identity on both sides of the transfer.

The website is built once. Publication deploys the certified contents
without rebuilding or substitution.

The source package's exact-byte identity requirement remains unchanged.

## 6. Amendment 5 — Checklist-based rehearsal approved

I approve replacing the self-checking rehearsal driver with a documented
execution of the real publication workflow against the disposable
repository.

Preserve the substantive rehearsal exercises, including:

- Refusal of altered artifacts and unsuccessful or foreign certification
  runs.
- Publisher provenance and detection of a changed publication
  implementation.
- Protected approval and the agent-client confirmation boundary.
- All six ruleset outcomes.
- Actual promotion, tag creation, Release creation and certified website
  deployment.
- Interrupted publication and controlled recovery.
- Failure diagnostics and the existing required rehearsal measurements.
- Confirmation that production state remains unchanged by the rehearsal.

A checklist is sufficient to record these results. Missing mandatory
exercises or measurements leave the rehearsal incomplete.

The separate authorization requirement for creating and configuring the
disposable repository remains in force.

## 7. Hosted terminal-evidence check — retained

Retain the proposed hosted terminal-evidence check using the existing
verification functions.

This is a justified ledgr-specific addition protecting economic identity
and the connection between private qualification evidence and the certified
candidate.

Preserve the six accepted conditions, the existing refusal witnesses and
the separate independent review and maintainer acceptance of LDG-3463.

## 8. Two technical points for the focused review

**Publisher provenance**

Please investigate GitHub's native "github.workflow_sha" and
"github.workflow_ref" properties, together with the corresponding job-level
properties where applicable.

Use the simplest reliable mechanism to establish that the executing
publisher corresponds to the certified candidate's implementation. Confirm
the behaviour through the permitted hosted exercises and rehearsal.

Preserve the existing provenance obligation for any directly invoked
publication helpers.

**Artifact attestations**

The standard GitHub attestation mechanism requires additional permissions,
including "id-token: write" and "attestations: write".

Please determine whether attestations provide a material advantage over
verifying the trusted certification run, candidate identity, artifact
identity and recorded SHA-256 immediately before publication.

Attestations are optional unless an existing binding requirement
independently requires them. Prefer the simpler sufficient solution.

The existing read-only scratch-run authorization remains unchanged. This
instruction does not authorize additional permissions.

## 9. Focused third review — authorized

Redirect the already authorized focused third review to
"ws13_conventional_assessment.md", these decisions and the three previously
identified attention points.

The review should distinguish explicitly between:

1. Genuine loss of a substantive qualification requirement, evidence
   obligation or publication safeguard.
2. An intentional transfer from machine enforcement to documented human
   judgement.
3. An optional opportunity to strengthen the design.

The first category is blocking. The second is acceptable where explicitly
authorized above, with any additional departure returned to me. The third
is advisory.

Please avoid reintroducing infrastructure solely because a stronger
automated guarantee is theoretically possible.

The purpose of this review is to establish that the simplified architecture
is sufficient and sound.

## 10. Execution and next checkpoint

Continue Part A through its existing process. Once the focused review is
satisfactory, proceed with the simplified architecture through the existing
cut registration, review and implementation arrangements, adapting the
previously authorized scaffolding boundaries accordingly.

Retain the existing publication order, protected approval, scope freeze,
agent responsibilities and all substantive qualification gates.

No publication, production configuration change, external repository
creation or additional credential authority is granted by this message.

At the next checkpoint, please provide:

- The focused review verdict and any remaining substantive findings.
- Confirmation of the resulting architecture and amendments.
- Any material revision to the 50–85-hour estimate.
- Updated tooling readiness and implications for the freeze and publication
  forecast.

Unless the review identifies a substantive defect, I consider the
architectural discussion settled. I do not want another general design
cycle.

We should now move towards implementation and qualification.

---

# Ninth message: Cut 64 accepted (2026-12-30, about 12:04)

Answer to "Do you accept Cut 64 on this record, so that I merge `1c07054f8`
into `integration/v0.3.0` and close the cut in the register?" Verbatim.

---

I accept Cut 64 on candidate "1c07054f8" and the valid second Cut 43 gate
session recorded at plan "2c8fb6ae9" and audit "70acf1a7b".

Please merge the candidate into "integration/v0.3.0" and formally close Cut
64, WS126, WS132, LDG-3448, LDG-3449 and LDG-3458 in the integration
register.

## Performance disposition

I accept the measured additional cost of the mandatory membership proof
under my previously declared one-time acceptance ceilings.

- Gate 5, later history — measured 1.174, accepted against 1.24.
- Gate 7, first history — measured 1.130, accepted against 1.16.

Preserve both original MISS verdicts against 1.05, the script's actual exit
status and my separate maintainer disposition. All other gate results stand
as measured.

The first invalid window remains recorded as invalid. No further correction
or repeat window is authorized or required for this acceptance.

I acknowledge the additional recorded performance observations, including
the reduced decision-read headroom and the unscheduled-run validation
memory increase. Retain them in the evidence record. H147 remains a future
investigation without implementation commitment.

## Qualification provenance

I accept q11's applicability to "1c07054f8". Please explicitly record that
q11 qualified "ab5e0794" and that the sole intervening commit adds the
close-review confirmation to the audit record without changing product or
test code.

## Subsequent baseline

Use the accepted Cut 64 commit as the performance baseline for subsequent
cuts, with the original 1.05 history-read limits applying unchanged.

Preserve the historical baseline and cumulative regression evidence.
Include the required A/A calibration in the revised campaign budget,
subject to the existing separate execution authorization.

## Next steps

Please post the numbered update and release the dependent workstreams under
their existing authorizations.

- M1 reconciles Cut 65 against the integrated tree.
- WS136 reconciles its implementation against the integrated tree.
- Schedule the WS135 evidence repeat and Cut 68 integrated revalidation.
- Proceed with the required integrated parity comparison.
- Designate the appropriate build for the bench specialist under the
  existing qualification and machine-slot rules.

Preserve all outstanding qualification obligations, the scope freeze,
existing governance and agent responsibilities.

At the next checkpoint, please provide an updated critical path to product
freeze, particularly the standing of parity, campaign preparation and the
remaining product changes. Retain the January 4–5 freeze objective where
supported by the evidence.

Cut 64 is accepted.

---

## Release lead's notes (not part of the maintainer's message)

- Qualification provenance, as he asked: combined qualification q11
  (`qualification_q11.md`) ran on `ab5e0794`. The candidate `1c07054f8` is
  that commit plus one commit that adds the close reviewer's confirmation
  section to `dev/audit/ws132/close_review.md` and changes no file under
  `R/`, `src/`, `tests/` or `man/`.
- Merged into `integration/v0.3.0` at `e3dce41ca`; register closed at
  `5bec69a3e`. The merged tree's product, tests and help equal the
  candidate's (empty difference, checked before the merge commit).
- Performance base for later cuts: the build of `1c07054f8`.

---

# Tenth message: evidence directory; the review's corrections accepted; architecture settled (2026-12-30, about 12:08)

Answer to "Do you approve replacing the evidence directory in the accepted
Section 2.3 by `dev/release_evidence/terminal/`?" and to the WS13
checkpoint. Verbatim.

---

I approve replacing "dev/release/v0.3.0/certification/terminal/" with the
version-independent "dev/release_evidence/terminal/" in the accepted
Section 2.3.

Apply the same location consistently across the declared evidence boundary,
manifest handling, hosted verification, fixtures and release playbook.

Preserve all other substantive requirements unchanged, including:

- The existing version-specific evidence branch convention.
- Candidate as the evidence commit's sole parent.
- Write-once, additions-only evidence transport.
- Candidate and evidence commit identity.
- Manifest verification, screening and retention.
- All existing terminal qualification and refusal requirements.

This is a directory amendment only. It does not change the economic
identity transition, LDG-3463 or any qualification requirement.

I acknowledge the focused third review and accept the five corrections
described in "ws13_design.md" as consistent with the previously approved
simplified architecture.

Please install the accepted amendments in the authoritative record and
proceed through the existing implementation and review process. I consider
the architectural discussion settled.

On the potential distinction between product freeze and tooling completion,
please bring me a bounded assessment when the dates are firmer. Identify
which tooling-only changes could safely follow product freeze, how
candidate identity and existing evidence would be preserved, and whether
doing so would introduce additional machinery or requalification costs.

Keep that decision open for now. Do not introduce a new evidence-reuse
mechanism in anticipation of it.

Retain the January 4–5 product freeze objective, the existing governance
process and all substantive qualification requirements.

---

# Eleventh message: Cut 73 accepted; parity comparisons 3 and 4; calibration tonight (2026-12-30, about 12:14)

Answer to "Do you accept the Cut 73 proposal with decisions 1 to 4 as
recommended, approve comparisons 3 and 4 on the integrated build only, and
authorize the 70-minute calibration window on `1c07054f8` for tonight?"
Verbatim.

---

I approve all three requests as recommended, subject to the following
conditions.

## 1. Cut 73 — proposal accepted

I accept the Cut 73 proposal at "b5d78efa6", including the independent
review's confirmed amendments in Section 12, for registration and
implementation through the existing governance process.

Register Cut 73, WS137, LDG-3469 and LDG-3470.

**Decision 1 — Package floors**

Approve the following floors conditional on successful qualification of the
refreshed dependency graph.

- codetools 0.2-20
- DBI 1.3.0
- digest 0.6.39
- rlang 1.3.0
- tibble 3.3.1
- cpp11 0.5.5

Retain collapse 2.1.8 and duckdb 2.0.0.

Record these as qualified sufficient versions. No additional investigation
into the absolute oldest compatible versions is requested for v0.3.0.

**Decision 2 — R floor**

Retain R 4.6.0.

**Decision 3 — Ubuntu qualification**

Approve local WSL with Ubuntu and R 4.6.0 in a booked shared slot under the
existing machine-concurrency rules.

**Decision 4 — Historical graph failure**

If the historical graph cannot qualify, the snapshot search requires a
later snapshot, or any dependency floor must rise beyond the approved
values, stop and return the evidence, affected packages and proposed
disposition to me before changing the supported range.

Do not change product code or existing test expectations to accommodate a
failed floor qualification without separate authorization.

Retain the read-only restore mode, exact manifest verification, both
failure witnesses, independent Type 1 close and final-candidate
qualification obligations.

Apply the reviewer's two remaining operational notes concerning the empty
witness library and redaction of local home-directory paths.

Please reconcile the implementation schedule with Section 6 of the
proposal. Preparation and implementation may proceed now. Confirm the graph
against the settled dependency metadata and actual integrated changes
before definitive qualification. Avoid redundant qualification solely
because of scheduling.

## 2. Parity comparisons 3 and 4 — approved

Authorize the recorded two-fold selection and full two-worker trace
comparisons directly on the integrated Cut 64 build at "5bec69a3e".

Retain the historical pin, recorded input and digest requirements, separate
execution environments, exact economic comparisons and existing evidence
classification.

Use the earlier development build as an additional comparison arm only
where necessary to attribute a difference.

Preserve all substantive comparison coverage and the obligation to assess
applicability to the subsequent release candidate.

Report any genuine behavioural difference promptly.

## 3. Performance baseline calibration — authorized tonight

Authorize one exclusive A/A calibration window of approximately 70 minutes
on the accepted Cut 64 performance baseline "1c07054f8" on the evening of
December 30.

Use the existing frozen protocol, registered cells, checker, calibration
screens and host controls without modification.

Schedule this separately from M1's measurement slot, following its explicit
hand-back and once the host is available after my audio work.

Retain the numbered exclusive-period announcements, host preflight,
complete isolation, power-plan restoration on every exit path and
preservation of all attempt records.

If the prerequisites are unsatisfied, defer. An invalid attempt or failed
calibration screen returns to me without automatic retry.

On successful completion, remove the corresponding 70 minutes from the
first campaign night's budget. Preserve the historical baseline and
cumulative regression evidence.

This authorization covers the baseline calibration only. The definitive
campaign nights remain subject to separate approval.

## 4. Forecast

Retain the January 4–5 freeze objective.

Please continue to track the potential conflict between WS13 tooling
readiness and product freeze explicitly until the previously requested
assessment resolves it. Keep the existing freeze definition in force in the
meantime.

All other governance, scope, qualification and publication requirements
remain unchanged.

---

# Twelfth message: Codex on the private side; capacity priorities (2026-12-30, about 12:23)

Answer to "May Codex sessions work in `ledgr-research` under the
aggregates-only rule, reading and writing private code but printing no
vendor rows?" Verbatim.

---

I approve option (a) with the following boundaries.

Codex sessions under WS3/WS9 may work in `ledgr-research` on the
private-side campaign preparation, including the adapter, observer,
sampler-neutrality checks, Sharadar grid execution infrastructure and the
private portions of inspection and walk-forward qualification.

This authorization covers my own source code and release-related
infrastructure. It does not authorize disclosure of licensed market data to
an additional provider.

## Data handling

* Codex may read and edit the relevant private source code.
* Prefer synthetic fixtures for implementation and development checks
  wherever practical.
* Real-data execution is permitted only where consistent with the
  applicable licence and where agent-visible output is restricted to
  permitted, screened aggregates.
* Do not expose vendor rows, individual observations, private input
  identifiers, raw database contents, credentials or sensitive diagnostic
  output to agent context.
* Account for error messages, logs, debugging output and embedded fixtures
  as well as normal command output.
* Keep private execution products and records on the existing designated
  storage on E:.
* Preserve the existing repository boundaries. No private material enters
  public ledgr or ledgr-bench.

Where these restrictions cannot be satisfied, retain the affected execution
or inspection step with the existing authorized operator. Codex may still
develop the surrounding infrastructure using synthetic inputs.

Avoid building new generalized data-governance infrastructure for this
purpose. Use the existing private execution and aggregate-reporting
conventions.

## Ownership and execution

WS3/WS9 retains responsibility for the methodology, implementation
acceptance, evidence quality and campaign preparation. The coordinator
retains scheduling and independent review coordination.

Proceed with the parallel preparation already proposed, respecting the
existing file ownership and machine-concurrency rules.

Protect the following priorities if capacity becomes constrained:

1. Economic parity and correctness.
2. Campaign preparation for night 1, including shared dependencies.
3. Campaign preparation for night 2, particularly the private observer and
   shared dispatcher.
4. The measured dependency floor and remaining product qualification.
5. WS136 and certification tooling, while preserving their necessary
   readiness dates.

Keep the Cut 56 digest replacement and any proposed product instrumentation
for the Schur clock subject to my explicit disposition. No expectation
replacement, product change, qualification relaxation or additional timing
authorization follows from this message.

Please retain January 4–5 as the freeze objective pending the priced
campaign schedule. Distinguish total agent effort from elapsed
critical-path time and separate work required for the accepted campaign
from contingent or wider investigations.

All existing governance, agent responsibilities and scope restrictions
remain unchanged.

I will confirm host availability separately. Neither exclusive measurement
period should begin solely on the provisional clock time.

---

# Thirteenth message: model allocation and Claude consumption (2026-12-30, about 12:35)

Verbatim.

---

I would like to rebalance our model allocation to maintain uninterrupted
development through the weekly resets and the end of the holiday allowance.

At the latest checkpoint, Codex had 92% of its weekly allowance remaining,
while Claude had consumed 50% of its weekly allowance and 59% of its Fable
allowance. I have one Fable reset remaining.

## 1. Model allocation

Effective immediately, retain the following allocation:

* Coordinator: continue on Fable until I use the remaining reset. I will
  then switch your existing session back to Opus.
* WS3/WS9: retain Fable, including after the second reset.
* M1, WS12 and ledgr-bench: retain Codex Astra.
* Delegated implementation, investigation, testing and independent review:
  Codex Astra by default, subject to existing review requirements and
  established fallback arrangements.

I do not want to transfer WS3/WS9 at this stage. Its accumulated knowledge
of performance methodology, parity and campaign preparation is particularly
valuable while it owns the critical path.

## 2. Claude consumption

Please coordinate with WS3/WS9 to reduce aggregate Claude consumption by
approximately 35–40% relative to the preceding 24 hours, wherever
achievable without compromising release quality.

Both principal Claude sessions should concentrate on:

* Technical judgement and interpretation.
* Architecture and methodology decisions.
* Reviewing significant findings.
* Integration and cross-workstream coordination.
* Escalation of substantive maintainer decisions.

Delegate routine execution, implementation, evidence collection, mechanical
investigation, test execution, comparison tables and first-pass document
preparation to Codex wherever practical.

Continue using focused Claude reviews where independent model diversity,
persistence correctness, provider limitations or an existing requirement
justify them.

Avoid unnecessary context accumulation, repeated reading of unchanged
material and verbose intermediate reporting. Preserve the accumulated
knowledge of both principal sessions.

## 3. Codex capacity

At present, I see no reason to constrain the existing Codex parallelism on
account of token availability.

Continue the parallel campaign preparation and WS13 implementation within
the existing machine, worktree and ownership constraints.

This is not an instruction to maximize concurrency. Use additional sessions
where they shorten the critical path or remove substantive waiting.

## 4. After the second Fable reset

Once I switch the coordinator back to Opus, WS3/WS9 should become the
principal Fable consumer.

I will monitor the actual consumption rate and reassess whether a transfer
of WS3/WS9 to Astra is necessary. For now, no transfer or dedicated
handover exercise is requested.

Keep the existing handoff records sufficiently current to permit an orderly
transfer if required.

For planning purposes:

* Claude weekly reset: January 3, 14:00 Vienna time.
* Claude holiday allowance ends: January 4, 01:00 Vienna time.
* Codex weekly reset: January 6, 02:48 Vienna time, according to the latest
  usage display.

## 5. Governance and continuity

This is a resource-allocation decision only.

All existing agent responsibilities, independent review requirements,
qualification gates, scope restrictions, publication controls and
maintainer decision rights remain unchanged.

Please communicate the allocation to WS3/WS9 through the established
coordination channel and incorporate it into the existing operating
instructions.

No additional monitoring infrastructure is required. I will supply usage
figures periodically.

The objective is sustained development without capacity-related
interruptions, while retaining the January 4–5 freeze objective wherever
supported by the actual remaining work.

---

# Fourteenth message: WS136, the superseded presentation expectations (2026-12-30, about 13:34)

Answer to "Do you approve replacing the 39 superseded layout expectations in
those four test files as the close reviewer lists them, keeping every
evidence assertion?" Verbatim.

---

I approve the replacement of the 39 superseded presentation expectations
and resolution of the associated follow-on error in the four existing test
files, as classified in the independent WS136 close review at `6ae696a2e`.

This authorization is confined to adapting existing presentation assertions
to the accepted Cut 72 layout.

Preserve all substantive evidence assertions, including:

* Exact completion status, stop codes and refusal counts.
* Valuation instants, requested and achieved endpoints, pulse and holding
  disclosures.
* Explicit distinctions between unavailable, missing, zero, unknown and
  inapplicable evidence.
* Typed missing values and all corruption refusals.
* Exact fixed-basket and membership disclosures.
* Executable completion and explanation routes, including wrapped commands.
* Correct first affected instrument, decision timestamp, execution outcome
  and reason.
* Live and reopened result parity.
* The independent closed-trades assertion.

Where the accepted presentation spans multiple physical lines, compare the
reconstructed logical entry or command. Preserve ordering, adjacency,
uniqueness and width requirements wherever contracted.

Do not weaken assertions to generic substring checks, suppress failures or
remove semantic coverage.

I agree with the bounded correction to the focused completion
affected-instrument list under the existing correction round. Preserve the
complete identifiers without truncation, verify lossless reconstruction and
terminal-width compliance, and include the proposed detecting witness.

The associated NEWS and help wording corrections may proceed as proposed.

Complete the affected topic checks and independent confirmation of the
corrections. Retain the integrated qualification with Cut 65, the
applicable replay and read-path evidence, scratch rendering and my visual
acceptance before formal closure.

This disposition does not itself close WS136 or Cut 72.

All existing governance, scope and qualification requirements remain
unchanged.

---

# Fifteenth message: private Codex access, parity investigations, Cut 74, Cut 56 (2026-12-30, about 14:12)

Answer to the five decisions walked through at about 14:00. Verbatim.

---

I have reviewed the four outstanding technical decisions. Please record the
following dispositions and communicate them to the relevant agents.

## 1. Private Codex access — approved with additional safeguards

Codex may resume private-side campaign preparation under WS3/WS9's
supervision, subject to the following conditions.

- Use a fresh session with an isolated, task-specific copy of explicitly
  allow-listed source files.
- WS3/WS9 screens those files locally before making them accessible to
  Codex, including embedded expectations, identifiers, hashes, dates, paths
  and fixtures.
- Codex must have no access to the original repository history, private
  stores, historical logs, credentials or other unscreened material.
- Use synthetic fixtures for implementation and development checks.
- Real-data execution and integration remain with WS3/WS9 under the
  existing data-handling and licensing restrictions.
- Preserve the existing storage and repository boundaries.

Where these conditions cannot be satisfied, retain the affected work with
WS3/WS9.

Please keep the remedy proportional. I am not commissioning generalized
data-governance infrastructure.

## 2. Parity — targeted investigations approved

I authorize the first group of outstanding investigations in the
consolidated parity paper:

- Exact replay of the 139 downstream walk-forward differences, including
  opening, cost chain and fold carry.
- Regeneration and verification of the six seeds underlying the 54 changed
  seed fields.
- Attribution of the remaining K83 prices and targets.
- The K3/K4 reader comparison.
- Regeneration and verification of the candidate labels.

Proceed in parallel with campaign preparation where practical, under the
existing review arrangements.

For the larger group, I authorize **pricing and assessment only**:

- The 523 outstanding whole-column attributions.
- Internal assertions and unported recipes.
- Missing endpoints, deltas and worker evidence.
- The two original union sweeps.

For each, please identify the smallest sufficient investigation, estimated
effort, existing evidence that can be reused, incremental assurance gained
and the specific release claim that depends on it.

Distinguish unresolved observed differences from limitations of historical
coverage. Neither category is accepted as agreement by this decision.

The applicable release-candidate comparison remains mandatory. No parity
requirement is relaxed.

## 3. Cut 74 — proposal accepted

I accept the amended revision 2 proposal, including its closing amendments
and the final independent Type 1 and Type 2 confirmations.

Proceed with registration and implementation of WS138 and LDG-3471 through
LDG-3474 under the normal process and the accepted simplified WS13
architecture.

Retain the existing emphasis on conventional GitHub Actions infrastructure,
reuse, a small maintained code surface and documented procedures where
those satisfy the accepted requirements.

The disposable repository, bounded remote mutations, production settings,
credentials, workflow bootstrap and publication actions remain subject to
their existing separate authorizations.

The product-freeze versus tooling-completion decision remains open pending
tomorrow's assessment.

### First hosted scratch run

My independent adviser checked the three GitHub Actions records:

| Run | Result | Jobs started |
|---|---|---:|
| 52754766389 — certification | Failed | 0 |
| 52754764539 — ordinary CI on certification branch | Failed | 0 |
| 52754708314 — ordinary CI on evidence branch | Failed | 0 |

Both scratch branches already contain the intended `branches-ignore`
configuration.

A shared workflow validation problem could explain all three recorded
failures. There is currently no evidence that ordinary CI actually executed
any checks.

Please establish the precise validation error before changing the branch
filters or introducing additional machinery. Retain the existing
scratch-run acceptance requirements, including zero ordinary CI runs,
correct ref pairing, read-only permissions and explicit publication
ineligibility.

## 4. Cut 56 — replacement expectation approved

I approve the replacement sweep digest expectation documented in
`cut56_digest_difference.md`, limited to the generated candidate-label
change attributable to Cut 58, LDG-3437.

The approval rests on the demonstrated agreement at all 1,000 positions for
candidate ordering, strategy parameters, execution seeds, final equity and
trade counts.

Preserve:

- The historical baseline and its original expectation.
- The existing walk-forward expectation.
- The common useful-work comparison.
- All existing performance thresholds.
- The refusal of any further unexplained difference.

Record explicitly that this fixture primarily qualifies the assembly
workload and provides limited independent economic assurance because none
of its candidates closes a trade.

## General direction

All existing governance arrangements, agent responsibilities, scope
restrictions, independent reviews and substantive qualification
requirements remain unchanged.

Tomorrow's consolidated campaign amendment and budget should proceed as
requested. No further measurement obligation is waived by today's
decisions.

Please continue against the January 5 freeze objective where technically
credible, while retaining the evidence-based forecast.

I will confirm host availability for M1's measurement slot and the
subsequent calibration separately. Neither should start without that
confirmation and the established machine handover.

---

# Sixteenth message to the release lead: Codex model allocation (2026-12-30, about 18:55)

Verbatim. (Earlier the same afternoon the maintainer sent two messages to
WS3/WS9 directly; they are not recorded here until he confirms the text to
the release lead.)

---

We are now consuming Codex capacity considerably faster as a consequence of
the successful redistribution of work away from Claude.

Codex weekly capacity has fallen from 92% remaining around midday to 70%
remaining this evening. The next reset is January 6.

We have sufficient capacity if we allocate models more selectively.

Effective immediately, please adopt the following policy for newly delegated
Codex work.

## 1. Model allocation

**GPT-6.2 Sol with medium reasoning becomes the default delegated execution
model.**

Select the model according to the complexity and consequences of the task.

| Model | Reasoning | Intended use |
|---|---|---|
| GPT-6.3 Astra | High | Architecture, economic correctness, complex debugging, substantive independent reviews, persistence integrity and difficult methodological questions |
| GPT-6.3 Astra | Medium | Complex implementation, performance engineering and qualification methodology |
| GPT-6.2 Sol | Medium | General implementation, benchmark drivers, routine corrections, test development and bounded technical investigations |
| GPT-6.2 Sol | Low | Documentation, straightforward evidence reconciliation and routine verification |
| GPT-6 Luna | Low | Mechanical edits, formatting, test execution, record collection and inventory preparation |
| GPT-6.1 Terra | Appropriate available effort | Visual inspection, rendered documentation and presentation verification |

Use the closest available reasoning level where a specified combination is
unavailable.

Do not silently fall back to Astra High when the requested model is
unavailable. Select an appropriate alternative or report the limitation.

## 2. Application to the current release

Use the following as guidance for delegated work:

| Task | Preferred model |
|---|---|
| Residual parity attribution requiring economic reasoning | Astra High |
| Original union sweep execution | Sol Medium |
| Campaign driver implementation and bounded corrections | Sol Medium |
| Campaign methodology and substantive validity reviews | Astra High |
| Dependency-floor implementation | Sol Medium |
| Certification workflow implementation | Sol Medium |
| Publication integrity and release-critical provenance review | Astra High |
| Mechanical lint cleanup | Luna |
| Lint equivalence and semantic verification | Astra High |
| Routine test execution and evidence collection | Luna |
| Documentation preparation and reconciliation | Sol Medium |
| Rendered presentation inspection | Terra |
| Release records and inventories | Luna |

Where a task combines mechanical execution with substantive judgement,
separate those activities where practical and economical.

Prefer existing deterministic scripts for repeatable operations.

## 3. Escalation policy

Start with the least expensive suitable model for the task.

Escalate from Luna to Sol or from Sol to Astra when:

- Unexpected technical complexity emerges.
- The task requires interpretation of ambiguous contracts or accepted
  requirements.
- A finding may affect economic correctness, persistence, reproducibility or
  release integrity.
- A lower-tier model cannot resolve a substantive issue reliably.
- Continued correction attempts are likely to cost more than stronger
  reasoning.

Avoid repeated unsuccessful attempts on weaker models. Equally, avoid
unnecessary escalation for straightforward mechanical failures.

Existing correction-round limits remain binding. Changing models does not
reset a correction counter.

## 4. Independent reviews

Preserve all existing review requirements, independence rules,
clean-context requirements and acceptance criteria.

Use Astra High for substantive independent reviews involving
release-critical correctness, architecture, methodology or evidence
integrity.

Routine mechanical confirmation may use Sol where consistent with the
accepted review requirements.

No review may be omitted, weakened or converted into self-review for
resource reasons.

## 5. Resource objectives

As an indicative distribution of newly delegated tasks, aim for
approximately:

- 25% Astra.
- 55% Sol.
- 15% Luna.
- 5% Terra, where visual work exists.

These are planning guidelines, not quotas. Select models on merit and task
suitability.

Our operational objective is approximately 10 percentage points of Codex
weekly allowance per day until the January 6 reset, where compatible with
the critical path.

I will monitor actual subscription consumption. Please flag material
capacity concerns or evidence that lower-tier delegation is generating
disproportionate correction work.

Do not introduce a new tracking framework or additional administrative
reporting solely for this purpose.

## 6. Existing sessions and responsibilities

Do not interrupt productive sessions solely to change their model. Apply
this policy to new delegations and natural task boundaries.

The current five specialist roles, coordinator responsibilities, repository
ownership and authority boundaries remain unchanged. No agent transfer is
authorized.

The existing Claude consumption-reduction policy and planned transition to
Opus remain in effect.

All governance arrangements, scope restrictions, privacy safeguards,
qualification obligations, performance gates and maintainer approval
requirements remain unchanged.

Please incorporate this into the existing coordination instructions and
continuity handovers, acknowledge briefly and continue the authorized
release work.

---

# The maintainer's eight-section message to WS3/WS9 (2026-12-30, before 15:10), confirmed to the release lead at about 19:00

Sent by the maintainer to WS3/WS9 directly. WS3/WS9 relayed the text to the
release lead at about 15:12; the maintainer confirmed the complete message to
the release lead at about 19:00 ("Seventeenth message" below) and asked for
it to be installed here. Text as relayed by WS3/WS9, which verifies this
record against its own copy.

---

I have reviewed the latest campaign preparation status, parity results, remaining investigation estimates and verified-opening attribution.

Please record the following decisions and proceed accordingly.

1. Third correction rounds — authorized

I authorize one bounded third correction round for each of the following:

- Dispatcher and first/forced/warm opening.
- Reads, walk-forward and reconstruction.
- Grids.
- Short books.
- Verified opening.
- Campaign budget paper.

I accept the coordinator's proposed principle for determining which findings require correction.

Correct findings that could arise through ordinary execution, including:

- Incorrect measurements, meaningless timings and false passes.
- Stale evidence, unintended receipt reuse and accidental cross-run contamination.
- Interrupted or incomplete executions.
- Incorrect workload identity, economic comparisons or attribution.
- Failures that existing tools, scripts or authorized operating procedures can produce.
- Violations of accepted methodology, qualification requirements or binding evidence rules.

Deliberately hand-edited records and hypothetical misuse outside the authorized execution procedure may be documented as limitations where their detection is not explicitly required and their omission does not compromise substantive qualification.

This distinction does not relax any accepted corruption-detection, provenance, refusal or evidence-integrity requirement.

Retain independent confirmation of the corrections. Focus confirmations on the outstanding findings, their detecting witnesses and any affected behaviour. Avoid reopening previously settled questions without new evidence.

A fourth correction round, a material design change or any proposed relaxation of an accepted obligation returns to me.

2. Verified opening — retain the historical methodology

Retain the traced clock used by Cut 57 for methodological continuity.

I accept the attribution of the principal large-cell slowdown to Cut 57's rule-6 hash projection. The original measurements and disposition already establish that this architectural change carried a cost.

For the definitive comparison:

- The large 800,000-fact cell remains report-only, as originally specified.
- Preserve the existing tiny-cell limits, calibration requirements and private-cell obligations.
- Preserve the existing conditions for referring a one-thread loss or other applicable miss to me.
- Report the measured results and actual verdicts without reinterpretation.
- Distinguish the previously accepted cost from evidence of any additional regression where the evidence permits that distinction.

This is not a blanket acceptance of future regressions. Any new material regression or binding miss returns for disposition.

No additional product optimization or instrumentation is authorized by this decision.

3. Memory observer — synthetic qualification authorized

I authorize one 15-minute exclusive machine slot for the memory observer's synthetic controls.

The coordinator should schedule it around M1's measurement, the baseline calibration and my use of the host, under the existing exclusive-period safeguards.

Retain the prescribed host checks, power-plan handling, observer controls and evidence requirements.

If the controls fail, report the finding before committing H1 to a campaign night. Its placement on night 1 or the reserve night remains part of tomorrow's consolidated budget decision.

4. Cut 56 — two additional provenance differences accepted

I extend my previous labels-only disposition to the two independently attributed provenance differences:

- The snapshot hash change arising from Cut 57's transition from snapshot rule 5 to rule 6.
- The feature-engine fingerprint change arising from the implementation fingerprint of the bound feature helpers.

Accept the exact verified, build-specific values as pinned expectations. Do not ignore these fields generally or permit arbitrary provenance differences.

Retain:

- The historical baseline and original evidence.
- The previously approved candidate-label disposition.
- Exact economic, seed, ordering and deterministic schema comparisons.
- The unchanged walk-forward digest expectation.
- The common useful-work comparison across both arms.
- Both existing 1.000 performance bounds.
- Refusal of any further unexplained deterministic difference.

The installed-file provenance question remains subject to its ongoing technical qualification.

5. Parity — commission the next two groups

I accept the results of the five targeted investigations within the independently confirmed evidence boundaries, including the stated limitations on historical training fills and conditional score reconstruction.

I authorize the following additional investigations.

A. The 499 residual whole-column attributions

Proceed with the proposed investigation of the remaining observed differences, reusing existing replay evidence, keyed comparisons, reader checks and attributed results.

Prioritize substantive economic differences, decision boundaries, ordering, retained evidence and researcher-visible behaviour.

Distinguish confirmed attribution, unresolved observed differences and unavailable evidence explicitly.

B. The two original union sweeps

Proceed with the original "witness_prefix_reads_sweep" and "witness_sweep" investigations, including the minimum necessary standalone admission work.

Use the original recipes and inputs wherever admissible. Preserve the existing digest and comparison requirements.

If an original strategy is refused, document the refusal and its owner. A refusal establishes admission behaviour only. The existing precompute substitution does not establish original-sweep execution parity.

Remaining groups

Do not yet commission the full investigations of:

- Internal assertions and unported recipes.
- Missing endpoints, deltas and worker evidence.

These remain open for subsequent risk-based disposition. Retain the existing pricing and coverage limitations.

The applicable release-candidate comparison remains mandatory. No parity relaxation or general acceptance of historical coverage gaps is granted.

6. Record reuse — resolve applicability before measurement

The campaign will potentially measure a different commit from the eventual certified candidate. We should establish evidence applicability before consuming exclusive machine time wherever cross-commit reuse is intended.

Please complete the corrected record-reuse assessment under D5, including the separately authorized Cut 43 baseline calibration.

For each applicable record, establish:

- Named ownership.
- The declared invalidation set.
- Source commit, environment and reproduction command.
- Relevant product, dependency, harness, protocol and input identities.
- The applicable corruption-detecting checker.
- The required disposition at workstream close.
- The consequence and estimated repeat cost if reuse cannot be established.

Use existing manifests, hashes, checkers and registration mechanisms wherever sufficient.

Do not assume that documentation-only or workflow-only changes automatically preserve evidence. Equally, avoid unnecessary recomputation where the accepted requirements permit demonstrated reuse.

Bring any remaining ambiguity to me before relying on the affected record across commits. I am not commissioning generalized evidence-management infrastructure.

7. Tomorrow's consolidated campaign decision

Continue preparing the corrected budget and amendment paper as planned.

Retain the pending decisions concerning H1 placement, the noise margin, the Schur fold clock, dispatch attribution, reconstruction workspace and the final campaign budget.

The earlier direction concerning deferral of detailed optimization investigations to Horizon stands. Any amendment of an accepted obligation still requires my explicit approval.

Neither campaign night is authorized by this message.

8. Proportionality and execution

I want both of you to exercise particular judgement about the complexity of the remaining campaign machinery.

Ledgr is the product. The qualification machinery exists to establish confidence in the product.

We need reliable, reproducible measurements that satisfy the accepted obligations. We do not need a general-purpose benchmarking framework, evidence-management platform or defensive infrastructure for every conceivable misuse.

Prefer reuse, narrowly scoped corrections, existing tooling and documented operating procedures wherever these provide the required assurance.

Continue parallel preparation where dependencies and machine restrictions permit. Preserve the revised Claude consumption targets.

All existing governance arrangements, agent responsibilities, independent review requirements, substantive qualification obligations, performance gates, privacy restrictions and the product scope freeze remain unchanged.

Please record these decisions and proceed. Bring me the consolidated campaign paper and the bounded freeze-versus-tooling assessment when ready, with their actual implications for the earliest credible publication date.

---

# Seventeenth message to the release lead: confirmation, WS136, Cut 73, correction rounds, calibration provenance, evening availability (2026-12-30, about 19:00)

Verbatim.

---

I confirm the complete eight-section message previously communicated to WS3/WS9 concerning campaign corrections, verified opening, memory observer controls, Cut 56 provenance, parity commissioning, record reuse, the consolidated campaign amendment and proportionality.

Please obtain the verbatim text already received by WS3/WS9 and install it in the authoritative maintainer record.

The following additional decisions apply.

### 1. WS136

I separately authorize one bounded third correction round addressing the outstanding assertion weaknesses identified in the independent confirmation.

Keep this test-only, preserve the existing fixtures and substantive evidence assertions, and obtain focused independent confirmation.

No further product change or fourth correction round is authorized by this decision.

### 2. Cut 73 dependency-floor qualification

Retain the existing Windows and Ubuntu runs as development evidence, including their two archive-related warnings.

For the already owed settled-tree qualification, require a representative archive built with vignettes, with the same archive qualified on both platforms under the accepted floor protocol.

Apply the remaining required review corrections. Preserve the final-candidate floor qualification and existing certification requirements.

Avoid an additional intermediate archive repetition solely to replace the current development evidence.

### 3. Campaign correction rounds

I authorize:

- One bounded fourth correction round for reads, addressing the warning/refusal issue.
- One bounded third correction round for the Cut 56 port, addressing archive membership against the expected commit tree.
- One bounded fourth correction round for verified opening, implementing the proposed file-based receipt approach.

Retain the existing content checks, attempt binding, refusal of stale or unrelated receipts and independent confirmation.

File metadata may support unchanged-file checks but does not independently establish content identity.

The proportionality principle in my eight-section message continues to apply. Further rounds require my disposition.

### 4. Calibration provenance

I explicitly accept the disclosed limitation that the frozen harness does not record a digest of the compiled native binary actually loaded, specifically for the fixed-baseline A/A calibration on `1c07054f8`.

Retain all other applicable provenance, environment, source identity, dependency, input, protocol and D5 requirements.

Record the limitation explicitly. This acceptance does not establish binary identity or grant general evidence reuse across other builds.

Complete the outstanding declaration corrections and independent confirmation before measurement.

### 5. Evening machine availability

My audio work is complete. The host remains available for the following operations, subject to your numbered coordination updates and the existing exclusive-period safeguards:

1. M1's current measurement slot and hand-back.
2. The memory observer's 15-minute synthetic controls, after its driver passes independent review.
3. The previously authorized 70-minute baseline calibration, once its declarations and prerequisites are satisfactory.

You may schedule these sequentially this evening or overnight when ready. Do not waive prerequisites to fit the available time.

Retain the existing host checks, power-plan restoration, affinity safeguards, attempt limits and stop conditions. No automatic retry is authorized.

Please flag promptly if M1 requires manual reactivation.

All existing governance arrangements, agent responsibilities, scope restrictions and substantive qualification requirements remain unchanged.

Please record and proceed.

---

# The maintainer's representativeness request to WS3/WS9 (2026-12-30, about 15:16), confirmed to the release lead at about 19:03

Sent by the maintainer to WS3/WS9 directly. Text as relayed by WS3/WS9 to the
release lead at about 19:00. The maintainer confirmed it to the release lead
at about 19:03 ("confirmed", in answer to the question whether he confirms
the request as WS3/WS9 received it). The addition to Horizon entry H007 is
installed on integration once the assessment's text has passed its
independent check.

---

I have reviewed the verified-opening attribution and the original Cut 57 lifetime-width experiments.

The approximately 82% regression on the 800K lifetime fixture warrants understanding in the context of actual research workloads.

The original controlled experiments are particularly informative. Sparse lifetime projections showed a substantial regression, while matched populated evidence showed approximately unchanged execution time and lower peak memory consumption under the native representation.

I would like to establish how representative either case is of our actual Sharadar-backed snapshots.

1. Bounded representativeness assessment

WS3/WS9 should prepare a short assessment covering:

- The number and relative proportion of lifetime facts in our existing Sharadar-backed snapshots.
- The population density of the twelve civil-time fields and five provenance fields introduced by the native representation, including which fields are consistently absent.
- How closely the actual evidence resembles the sparse, matched and wide cases in the Cut 57 experiments.
- Whether similar width-related costs are plausible for other substantial native evidence tables, particularly membership and trading-status facts.
- The observed contribution of lifetime verification to total verified-opening time on representative real-data snapshots, wherever existing measurements allow that attribution.
- The practical frequency with which a researcher would incur the verification cost during ordinary snapshot reopening, repeated runs, sweeps and walk-forward research.

Please distinguish measured results, supported inferences and remaining unknowns.

The central question is whether the synthetic 800K regression indicates a material cost for our intended research workflows, and under which data characteristics that cost becomes significant.

2. Evidence and execution boundaries

Reuse existing evidence wherever possible, particularly:

- The original Cut 57 installed comparisons and lifetime-width experiments.
- The recent verified-opening attribution.
- Existing private snapshot inventories, aggregate profiles and measurement records.
- Evidence already being produced by the approved definitive campaign.

If the existing evidence is insufficient, a small aggregate-only inspection of existing private snapshots may be performed by the authorized private-side operator in a coordinated shared slot, subject to all existing data-handling restrictions.

No new timing window, store rebuild, data import, product instrumentation or additional benchmark campaign is authorized by this request.

If a conclusion requires further measurement, identify the smallest useful additional investigation and leave it uncommissioned.

This assessment should run alongside existing work without displacing campaign preparation or affecting the release critical path.

3. Horizon — native snapshot verification optimization

Please record the optimization opportunity in Horizon, extending an existing suitable entry where possible.

The entry should capture:

- The sparse native-evidence verification regression observed in Cut 57.
- The distinction between sparse and equivalently populated evidence.
- The concentration of the additional cost in DuckDB's ordered block construction and encoding of wide native rows.
- The previously identified candidate of numbering narrow keys and establishing block membership before retrieving the wide payload.
- The observed memory/time trade-off from reducing physical batch sizes.
- The outcome of the Sharadar representativeness assessment when available.

Any future optimization must preserve:

- Exact rule-6 hash bytes and snapshot identity.
- Complete verification coverage, including missing-value semantics.
- Deterministic ordering and block boundaries.
- All existing corruption refusals and trust guarantees.
- Bounded memory behaviour and representative real-data qualification.

Treat the proposed implementation as an investigation candidate. Other approaches remain open if supported by profiling.

Prioritization should follow demonstrated researcher impact and the characteristics of real datasets. No commitment to v0.3.1 or any subsequent release is made.

4. Release scope

The accepted Cut 57 disposition stands. The definitive campaign's existing verified-opening measurements, thresholds, reporting and referral obligations remain unchanged.

This is a bounded assessment and a Horizon record only. I am not reopening Cut 57 or authorizing another optimization cut for v0.3.0.

If the assessment reveals a previously unidentified material regression affecting representative research workloads, bring it to me for separate disposition.

All existing governance arrangements, agent responsibilities, privacy restrictions, qualification requirements and the scope freeze remain unchanged.

---

# Eighteenth message to the release lead: Cut 65 performance disposition, measurement applicability, combined qualification, host activity (2026-12-30, about 20:50)

Verbatim.

---

I have reviewed the Cut 65 measurement record, its independent recomputation, the second correction and the independent close confirmation.

1. Performance disposition

I accept the observed Cut 65 performance costs for v0.3.0.

In particular, I accept the measured increases in warm sweep reopening and trade extraction, including the additional allocation and memory observations, given the strengthened evidence-integrity guarantees and the absolute costs involved.

Retain the complete descriptive record, including:

* All 96 measured slots and the original observations.
* Both differences of arm medians and median paired differences, clearly distinguished.
* The reopening outlier and the recorded Python activity, without attributing causation.
* The subset-save observations and increased allocations.
* The limitations identified by the independent recomputation.

Apply the reporting corrections requested in update 68.

No performance waiver, threshold amendment or additional optimization cut is required.

Please retain the increased reopening allocation volume as a potential future optimization observation in Horizon, preferably under an existing relevant entry.

2. Measurement applicability

I accept retention of the original descriptive measurement on `da41a0869` without a repeat.

The production correction at `661c93258` is confined to an existing refusal branch for damaged evidence. The independent recheck and timing assessment establish that valid stores do not enter that branch during the measured operations.

Preserve the distinction between the measured commit and the corrected commit. Do not describe the corrected commit as directly measured.

This disposition is specific to this correction and establishes no general exemption from requalification or measurement applicability requirements.

3. Combined qualification

I acknowledge the independent close confirmation of the corrected Cut 65 implementation and authorize the coordinator to proceed with combined qualification of Cut 65 and WS136 on the reconciled integrated candidate.

Retain all existing qualification requirements, including the complete applicable test suite, debug comparison, platform checks, installed controls, evidence requirements and independent review obligations.

The outstanding integrated revalidations remain mandatory at their prescribed points.

Bring the combined qualification results and formal cut-acceptance requests to me through the existing process.

4. Host activity

Before the definitive campaign nights, please investigate the recorded Python activity during the Cut 65 session as far as the existing evidence permits.

Establish whether it represents an avoidable background workload that should be suspended during future exclusive periods.

Do not expand the measurement record retroactively or initiate another timing attempt on this account.

All existing governance arrangements, agent responsibilities, scope restrictions and substantive qualification gates remain unchanged.

Please record and proceed.

---

# Nineteenth message to the release lead: observer driver third round, 90-minute calibration booking (2026-12-30, about 20:50)

Verbatim. Sent together with the eighteenth.

---

I approve both proposals.

1. Observer driver — bounded third correction round

I authorize the single additional post-termination comparison under the narrowed criteria you propose.

Invalidate the attempt if a surviving process created after qualification launch is either:

* A child of a recorded descendant, including a recorded descendant that has already exited.
* Executing the checked Python interpreter or an executable under the relevant R installation.

Retain the existing process-identity safeguards and account for PID reuse where applicable.

The additional survivor check is observational only. It must not terminate processes discovered through that comparison. Existing cleanup of positively identified, driver-owned workers remains in force.

Document the residual limitation concerning descendants of unsampled parents outside the recognized executable set.

I accept that limitation. Do not expand this into generalized Windows process tracking or introduce additional monitoring infrastructure.

Obtain focused independent confirmation, including the existing restoration and failure-path requirements.

2. Baseline calibration — 90-minute booking approved

I authorize extending the exclusive booking for the previously approved baseline calibration on `1c07054f8` to 90 minutes.

I approve the proposed operational changes:

* A separate, non-mutating precheck.
* Digest binding between the reviewed precheck output and the file actually consumed by the window.
* Refusal of missing, changed or mismatched precheck evidence.
* A hard runner deadline at minute 85, reserving five minutes for termination, restoration and verification.
* Restoration and verification of the original power plan and affinity on every supported exit path.

A timeout, incomplete attempt or failed restoration must be recorded and referred to me. No automatic retry is authorized.

The existing calibration protocol, frozen harness, declared provenance limitations, qualification requirements and D5 obligations remain unchanged.

Proceed with the observer controls and calibration in separately announced exclusive periods once their respective prerequisites and independent confirmations are satisfactory.

The host remains available tonight and overnight as previously communicated.

Please keep both corrections narrowly scoped and proceed without further administrative expansion.

---

# Twentieth message to the release lead: calibration adequacy, reads fifth round, verified-opening receipt, Cut 56 build identity, private-input route, host discipline (2026-12-30, about 21:00)

Verbatim.

---

I have reviewed the five outstanding questions and the revised calibration declarations.

1. Calibration adequacy — all four points accepted

I accept the following evidence arrangements specifically for the fixed-baseline A/A calibration on `1c07054f8`:

* Checker wiring. Retain all three post-run checks and their failure propagation.
* Dependency evidence. Accept the pre-window dependency versions and resolved library locations, with the disclosed limitation that actual loading inside every timed process is not independently observed.
* Archive evidence. Accept the pre-window archive-against-tree verification, recorded Git and attribute identities and associated checks, with the disclosed limitation that the frozen runner's own archive contents are not independently observed.
* Capture placement. Accept declaration capture inside the exclusive period before installation and outside the measured slots.

Dependencies, libraries, Git configuration, relevant attributes and other controlled inputs must remain unchanged throughout the window.

Retain the previously accepted native-binary limitation, all remaining D5 requirements and the existing measurement safeguards.

These dispositions establish adequacy for this particular fixed-baseline noise measurement. They do not establish independently verified binary identity or general applicability to other comparisons.

Proceed with the previously authorized 90-minute calibration booking once the outstanding driver correction and independent confirmation are satisfactory, under the established numbered exclusive-period procedure.

2. Reads driver — bounded fifth correction authorized

I authorize the proposed result-file integrity correction.

Record a SHA-256 digest of each result at publication and verify it during subsequent inventory and validation. Missing or mismatched digests must refuse the affected record.

Retain the existing warning, truncation, completeness and atomic-publication checks.

Obtain focused independent confirmation using clean controls and damaged-file witnesses, including appended bytes.

Keep the implementation minimal. No additional generalized integrity framework is authorized.

3. Verified-opening receipt — accept with procedural clarification

I accept the current file-based receipt design, including its binding to the verified stores, registry, protocol, output folder and label.

Require a fresh preflight before every authorized calibration or comparison attempt, including any subsequently authorized repeat.

Record the receipt used for each attempt and preserve the existing attempt-specific sidecar checks.

Implement this as an explicit operating and protocol requirement. No further attempt-number enforcement mechanism or driver correction is requested.

Retain the disclosed limitations of file-size and modification-time checks. The actual content verification remains the responsibility of preflight and the contracted snapshot verification.

No automatic retry is authorized.

4. Cut 56 build identity — close without a fourth round

I accept the current provisioning approach supplemented by the archive-against-commit verification already developed for the calibration, applied to each relevant build before measurement.

Record precisely what has been verified and the remaining limitation concerning the frozen runner's separate installation.

Preserve the accepted provenance pins, economic comparisons, work identity, historical evidence and performance bounds.

No fourth correction round is authorized or required for this question.

5. Private-input route — bounded third correction authorized

I authorize both proposed corrections:

* Compare the declared instrument universe against the universe actually recorded by the executed workload, using an independent source of truth.
* Keep the potentially path-bearing log inside the designated private output location.

Require a detecting witness for a mismatched actual universe, including a same-size substitution, alongside the existing privacy and valid-input controls.

No real private input may pass through this route until independent confirmation is satisfactory.

All existing licensing, privacy, repository and provider-access restrictions remain in force.

6. Host discipline

Retain the Python and multimedia activity in the Cut 65 record without attributing its cause.

For future exclusive measurements I will ensure that no unrelated interactive multimedia processing, encoding, rendering or other computational work takes place on the host.

Use the existing host controls and operational coordination. I am not requesting an expanded process-monitoring framework.

7. General direction

These decisions are intended to conclude the named questions. Do not expand defensive engineering beyond the accepted requirements without identifying a credible failure mode that could compromise substantive qualification.

All existing governance arrangements, independent review requirements, agent responsibilities, performance gates, qualification obligations and the product scope freeze remain unchanged.

Please record and proceed.

---

# Twenty-first message to the release lead: third round on the calibration driver (2026-12-30, about 21:01)

The release lead asked: "Do you approve a third round on the calibration
driver limited to those three fixes?" The three fixes named in that question:
a read-back of the restored affinity; verification after the minute-85 stop
that the runner's child processes are gone, with a report if any remain; and
the checker-file existence checks restored before the window. Two further
findings (a time bound on the plan read-back and on the three checkers; a
final elapsed-time check after a normal finish) were put to him as not
meeting his rule and are left as they are.

The maintainer's answer, verbatim:

---

yes

---

# Twenty-second message, to the coordinator and WS3/WS9: temporary Codex budget and concurrency limit (2026-12-30, about 21:05)

Verbatim.

---

**To the coordinator and WS3/WS9**

Effective immediately, please adopt the following temporary resource management policy until the Codex weekly reset on January 6 at 02:48 Vienna time.

## 1. Background

I have independently analysed today's Codex usage logs.

Since the reset at 02:48 this morning, we have consumed 39% of the weekly allowance across 164 recorded sessions. Approximately 748 million tokens have been processed, with WS3/WS9 and campaign preparation accounting for approximately 62% of that volume.

Between noon and 15:41 alone, we consumed 25 percentage points of the weekly allowance.

The current execution pattern is unsustainable within the remaining allowance. We need to manage computational capacity alongside machine availability and calendar time.

## 2. Shared Codex budget

The following budget applies across the entire release, including all agents and delegated sessions.

| Date | Daily budget | Target remaining at end of day |
|---|---:|---:|
| December 30, remainder | 2 pp | 59% |
| December 31 | 11 pp | 48% |
| January 1 | 11 pp | 37% |
| January 2 | 9 pp | 28% |
| January 3 | 8 pp | 20% |
| January 4 | 7 pp | 13% |
| January 5 | 7 pp | 6% |
| Contingency reserve through reset | 6 pp | |

These are percentage points of the weekly allowance.

Unused capacity carries forward. The coordinator may redistribute the daily allocations according to actual dependencies and readiness while protecting the overall reserve.

Consumption of the contingency reserve requires my explicit approval.

Please use the actual reported allowance as the controlling measure. Processed token counts are useful for attribution but do not directly establish allowance consumption.

## 3. Concurrency

Introduce a temporary maximum of **three concurrently active Codex execution or review sessions across the entire release**.

This includes:

- Independently launched Codex sessions.
- Delegated Codex sessions and subagents.
- Active persistent Codex specialists, including M1, WS12 and ledgr-bench.

Parked sessions, existing unattended deterministic scripts and hosted CI jobs do not count while they consume no agent inference.

Allow work already underway to reach a safe stopping point. Do not discard completed work or interrupt a measurement to comply with the new limit. Start no additional sessions until capacity is available.

The coordinator manages the shared allocation through the existing coordination process. WS3/WS9 should coordinate its launches accordingly.

The three-session limit is a ceiling. There is no obligation to fill all three slots.

## 4. Model allocation

Retain the recently established model allocation and escalation policy.

- **GPT-6.3 Astra** for substantive correctness reviews, difficult investigations, economic semantics, persistence and genuinely complex implementation.
- **GPT-6.2 Sol** as the default for routine implementation, bounded corrections, campaign scripts and workflow work.
- **GPT-6 Luna** for straightforward mechanical tasks where appropriate.
- **Terra** for suitable visual inspection tasks.

Use the least expensive suitable model and reasoning effort. Escalate when the evidence or task complexity warrants it.

Existing requirements concerning reviewer independence, reviewer suitability and review depth remain fully binding.

## 5. Execution priorities

Protect work in the following order, allowing for actual critical-path dependencies:

1. Product correctness and completion.
2. Mandatory release qualification and outstanding parity obligations.
3. Campaign preparation necessary to satisfy accepted obligations.
4. Certification and publication tooling.
5. Documentation required for release.

Continue to maintain the scope freeze.

Defer discretionary investigation, speculative improvements, additional historical exploration and infrastructure enhancements that are unnecessary for the accepted release obligations.

Where possible:

- Reuse existing scripts, evidence and established infrastructure.
- Run deterministic jobs without continuous agent supervision.
- Provide delegated sessions with precise briefs and relevant file references.
- Avoid repeated reconstruction of unrelated project context.
- Keep correction confirmations focused on the findings, affected surfaces and regression risks wherever the existing review requirements permit.
- Avoid duplicating analyses that have already been independently established.

## 6. Monitoring

Please include a brief resource assessment in the morning and evening checkpoints covering:

- Current remaining weekly Codex allowance, where available.
- Consumption against the agreed budget.
- Active sessions and planned launches.
- Any material risk to the release schedule arising from resource constraints.

I will provide allowance readings where these are unavailable to you.

Use the existing coordination records. No new monitoring infrastructure, dashboards or dedicated tooling are requested.

The existing Claude conservation instructions remain in effect. Do not compensate for reduced Codex capacity by transferring substantial execution work back to Claude.

## 7. Schedule and governance

I explicitly accept that these resource constraints may move the optimistic freeze and publication dates.

Please optimise for completing v0.3.0 with sufficient remaining capacity to deal with unexpected findings, corrections and certification issues.

**All existing substantive qualification requirements, governance processes, review obligations, acceptance authorities, agent responsibilities, data restrictions and timing authorizations remain unchanged.**

Resource constraints do not authorize any waiver, reduced evidence standard, omitted comparison, premature closure or modification of an accepted protocol.

If a mandatory obligation cannot be completed within the available capacity, bring me the resulting scheduling consequence and your recommendation.

Please record this instruction and apply it through the existing coordination process. A short acknowledgement and the revised immediate execution allocation are sufficient.

The temporary budget and concurrency restriction expire at the January 6 reset unless renewed.

---

# Twenty-third message, to the coordinator and WS3/WS9: calibration driver, timeout-only process enumeration (2026-12-30, about 21:09)

Verbatim.

---

Coordinator and WS3/WS9,

I approve the proposed replacement of continuous process sampling with a single bounded wait and timeout-only process enumeration.

Please implement the following:

* No additional process-table sampling by the supervisory driver during normal measurement.
* At the minute-85 timeout, enumerate the process tree, identify the runner's discoverable descendants, terminate the owned tree and verify the outcome.
* Report any identified survivors or uncertainty explicitly. Do not terminate unrelated processes.
* A timeout invalidates the calibration regardless of whether cleanup succeeds.
* Preserve the existing power-plan and affinity restoration requirements on every exit path.

I accept the stated limitation concerning descendants whose intermediate parent has already exited before enumeration. The record must describe the actual extent of the verification and avoid claiming exhaustive process-tree detection.

This is a bounded correction to the supervisory driver. The frozen measurement protocol, workload, checker, acceptance criteria and all other safeguards remain unchanged.

Please obtain a focused independent confirmation of the correction, using Sol under the current resource policy. Reuse the existing confirmation of unaffected functionality.

Do not develop additional tracking infrastructure or pursue speculative hardening. Any further blocking finding must identify a credible operational failure affecting measurement validity, machine restoration or an existing binding requirement.

The existing 90-minute calibration authorization stands, subject to successful confirmation, a clean precheck, the exclusive machine reservation and the existing conditions. No retry is authorized.

The observer driver's separate disposition remains open.

Please observe the current Codex budget and concurrency limits. If the correction cannot reasonably be completed within tonight's remaining allocation, schedule it tomorrow.

All existing governance, agent responsibilities and substantive qualification requirements remain unchanged.

---

# Twenty-fourth message, to the coordinator and WS3/WS9: observer control driver, fourth round declined, limitation accepted (2026-12-30, about 21:12)

Verbatim.

---

Coordinator and WS3/WS9,

I decline the proposed fourth correction round for the observer control driver.

Having considered the existing implementation, the operating environment and the practical consequences of the remaining finding, I consider the current safeguards proportionate to the intended purpose.

1. Residual limitation

I explicitly accept the residual limitation concerning surviving processes whose relevant Windows process metadata is unavailable or unreadable and which consequently escape identification by the existing cleanup and survivor checks.

Record this limitation alongside the previously accepted limitation concerning descendants of unsampled parents.

The evidence must accurately describe the extent of the verification and must not claim exhaustive process-tree detection.

2. Proceed with qualification

Retain the current driver at `0e5b41e6e`, subject to independent confirmation that no other blocking findings remain.

Proceed with the previously authorized 15-minute synthetic observer qualification under the existing exclusive-period arrangements.

Immediately following execution, WS3/WS9 should perform a simple manual operational check covering:

* Unexpected surviving qualification-related processes.
* Restoration of the original power plan.
* Successful restoration of the applicable processor affinity settings.

Use existing operating-system facilities. No additional monitoring infrastructure, scripts or automated verification machinery are required.

Any actual unexplained qualification-related survivor, restoration failure or material uncertainty affecting the validity of the qualification invalidates the attempt and returns to me for disposition.

3. Scope and proportionality

Do not pursue further speculative hardening of this driver.

Further correction proposals should arise only from an observed failure or a credible outstanding defect that materially affects measurement validity, machine restoration or a binding qualification requirement.

The assurance effort invested in temporary operational tooling should remain proportionate to its purpose, exposure and consequences of failure.

4. Existing requirements

This disposition concerns the identified operational limitation only.

All substantive observer qualification requirements, synthetic controls, acceptance criteria, host safeguards, evidence requirements, independent review obligations, private-data restrictions and existing retry rules remain unchanged.

The coordinator retains scheduling authority. WS3/WS9 retains technical and operational responsibility for the observer qualification.

The current Codex resource budget and concurrency limits remain in effect.

Please record this disposition, proceed when the prerequisites are satisfied and report the qualification result through the normal coordination process.

---

# Twenty-fifth message to the release lead: proportionality of safeguards, for the v0.3.1 process review (2026-12-30, about 21:17)

Verbatim.

---

Coordinator,

Please incorporate the following into the existing v0.3.1 process review and schedule a targeted assessment of defensive programming after v0.3.0 publication.

I have observed a recurring pattern throughout v0.3.0 in which technically valid but practically irrelevant findings have led to disproportionate defensive implementation, additional complexity, performance overhead and repeated correction rounds.

The independent review process has identified numerous genuine defects and remains valuable. However, the process must also actively protect maintainability, simplicity and engineering proportionality.

1. Introduce a proportionality principle

Develop a proposed amendment to the review and implementation guidance for v0.3.1 establishing the following principle:

The complexity of a safeguard should be proportionate to the credibility, likelihood and consequences of the failure it prevents, accounting for the safeguards already present and the costs introduced by the remedy itself.

Correctness, maintainability, performance and simplicity are all engineering objectives.

A theoretically possible failure does not automatically justify preventive implementation.

2. Classification of review findings

The process review should consider distinguishing between:

* Silent economic corruption, incorrect research results, look-ahead bias and violations of substantive product guarantees.
* Plausible mistakes arising through ordinary supported usage.
* Credible operational failures, including interruption, incomplete persistence and resource exhaustion.
* Unsupported usage, deliberate misuse and manipulation of internal implementation details.
* Speculative or highly contrived combinations of failures.

These categories should inform the appropriate disposition.

Preserve strict treatment of economic correctness, research integrity, persistence integrity and explicitly contracted guarantees. Artificially constructed test cases remain valuable where they expose credible defects or violations of those guarantees.

Unsupported usage and speculative failure scenarios should generally be candidates for documented limitations, explicit API boundaries or accepted residual risk, unless their consequences justify stronger protection.

3. Expectations of independent reviewers

Consider requiring blocking findings to establish, where applicable:

* A credible route by which the failure can occur.
* Its practical consequences and likely exposure.
* The insufficiency of existing safeguards.
* The relationship to the supported contract or accepted requirement.
* The proportionality of the proposed remedy.

Reviewers should also actively identify:

* Unnecessary defensive programming.
* Duplicate or redundant validation.
* Repeated verification of invariants already established at an appropriate boundary.
* Excessive exception handling and fallback paths.
* Protection against explicitly unsupported usage.
* Safeguards that introduce greater operational risk than they remove.
* Opportunities to simplify or remove code while preserving substantive guarantees.

A reasoned recommendation to make no change, remove code or accept a residual limitation is an explicitly valued review outcome.

Implementing agents should likewise be encouraged to challenge disproportionate findings with evidence rather than automatically implementing every suggested safeguard.

4. Different assurance levels for different components

Assess whether the review process sufficiently distinguishes between:

* The economic fold and research semantics.
* Persistence, identity and evidence integrity.
* Public API behaviour and usability.
* Internal implementation details.
* Development utilities and temporary operational tooling.
* Release and measurement machinery.

A temporary qualification launcher should not automatically attract the same degree of defensive engineering as the economic fold.

5. Targeted post-publication assessment

Schedule a bounded, assessment-only review of unnecessary defensive programming accumulated during v0.3.0, following publication and as an input to v0.3.1 planning.

Prioritise:

* Redundant validation across execution, persistence and inspection boundaries.
* Defensive checks on frequently executed paths.
* Protection against unsupported manipulation of internal objects.
* Overlapping integrity checks and repeated reconstruction.
* Disproportionate operational and release tooling.
* Complexity introduced specifically through successive review and correction rounds.

For each material opportunity, identify the existing protection, the credible failure it addresses, the consequences of simplification, the approximate maintenance or performance benefit and the evidence required to demonstrate that simplification is safe.

Produce a prioritised shortlist of worthwhile candidates. Avoid an exhaustive catalogue of minor stylistic concerns.

No implementation is authorized through this assessment. Any resulting changes require separate consideration and the normal governance process.

The assessment itself should remain proportionate, reuse existing review and performance evidence wherever possible, and avoid introducing new machinery or becoming a substantial workstream of its own.

6. Scope and timing

Record these items in the appropriate v0.3.1 process-review and planning records.

Do not commission the targeted assessment before v0.3.0 publication.

The v0.3.0 scope freeze, existing implementation decisions, governance, agent responsibilities, review obligations and substantive qualification requirements remain unchanged.

No reopening of closed cuts or retrospective reassessment of accepted v0.3.0 decisions is requested.

The objective is to establish a stronger engineering culture of proportionality and restraint for subsequent versions, while retaining the correctness and research integrity standards that distinguish ledgr.

Please acknowledge and record this direction. No separate substantive proposal or investigation is required during the current release.

---

# Twenty-sixth message, to the coordinator and WS3/WS9: observer driver simplification, overnight calibration (2026-12-30, about 22:00)

Verbatim.

---

Coordinator and WS3/WS9,

I have reviewed the observer attempt record and approve the following.

1. Observer driver

The first attempt remains recorded as invalid due to the supervisory driver failure. It establishes no verdict on the observer itself.

I authorize the proposed simplification to the single bounded wait and guarded post-execution process inspection.

Remove continuous process-table sampling from the execution path. Preserve the existing deadline, restoration requirements, controlled cleanup of positively identified owned processes and manual post-execution verification.

The previously accepted residual limitations remain accepted. Document any change in detection coverage resulting from the simplification.

Before the next exclusive slot, exercise the corrected driver against a real interpreter and child process in shared mode using the test power-plan fixture, as WS3/WS9 proposes. Obtain focused independent confirmation.

I authorize one new 15-minute exclusive attempt once these prerequisites are satisfied. Preserve the original attempt record unchanged and use a separate record location.

No automatic retries or additional monitoring infrastructure.

2. Overnight baseline calibration

I authorize the 90-minute exclusive calibration window following the completion and hand-back of the current combined qualification.

The host will remain available overnight.

Repeat the inexpensive precheck before opening the window, review its output and bind the resulting digest as previously agreed.

Retain the confirmed driver, exact baseline "1c07054f8", frozen protocol, existing host checks, numbered exclusive-period announcement, minute-85 deadline, restoration requirements and single-attempt restriction.

The observer qualification is independent of this authorization and need not precede the calibration.

If any prerequisite is unsatisfied, defer the window and report the reason.

3. Remaining matters

Bring the reads driver's proposed sixth round and the resource-based forecast with tomorrow's checkpoint.

The existing Codex budget, concurrency limits and Claude conservation instructions remain in force.

All substantive qualification requirements, governance, agent responsibilities and acceptance authorities remain unchanged.

---

# Twenty-seventh message to the release lead: extension of the proportionality direction for the v0.3.1 process review (2026-12-30, about 22:30)

Verbatim.

---

Coordinator,

Please extend my previous instruction concerning proportionality and defensive programming in the v0.3.1 process review with the following considerations.

I remain strongly committed to our adversarial development and independent review process. It has repeatedly uncovered substantive defects that ordinary implementation, testing and qualification would have missed.

The objective is to preserve that strength while correcting a systematic bias towards accumulating defensive complexity.

1. Dual adversarial objectives

Consider establishing two equally legitimate objectives for existing independent reviews.

Correctness adversary

- Identify violations of substantive guarantees.
- Challenge economic correctness, research integrity, causality and reproducibility.
- Identify credible failure paths and unsupported assumptions.
- Challenge the strength and sensitivity of qualification evidence.
- Establish whether existing safeguards detect the failures they claim to prevent.

Simplicity adversary

- Identify unnecessary defensive programming and redundant validation.
- Challenge the necessity and proportionality of proposed safeguards.
- Identify repeated computation, reconstruction and verification.
- Determine whether existing boundaries already establish the required invariants.
- Identify opportunities to remove code, simplify representations and reduce maintenance obligations.
- Challenge complexity introduced by previous correction rounds, including the reviewer's own recommendations where applicable.

Both objectives should form part of the existing review brief, with their relative emphasis informed by the component and its risks.

A demonstrated opportunity to remove unnecessary production code should be considered as valuable a review contribution as identifying a defect requiring additional code.

2. Strengthen the dialectical review process

The desired outcome of adversarial review is the best justified engineering solution.

Implementing agents should critically assess review findings and their proposed remedies. They should be encouraged to present evidence-based counterarguments, alternative solutions and reasoned recommendations to retain existing behaviour.

Legitimate resolutions include:

- Correcting a demonstrated defect.
- Simplifying the implementation.
- Strengthening an existing trust boundary.
- Removing redundant protection.
- Adding a regression test or development-only assertion.
- Documenting an unsupported use.
- Accepting a residual limitation under the existing decision authority.
- Rejecting a finding on substantive grounds.
- Confirming that no change is warranted.

Finding counts, correction counts and additional safeguards are not measures of review quality.

Preserve reviewer independence and existing escalation and acceptance authorities.

3. Trust boundaries and invariant ownership

Develop the following as a standing architectural principle for ledgr:

Validate at trust boundaries. Preserve established invariants within an operation. Revalidate when the underlying evidence can credibly have changed.

For important invariants, the design and review should establish:

- Which component owns the invariant.
- Where it is initially established.
- The scope and lifetime of that guarantee.
- Which operations can invalidate it.
- Where renewed validation is necessary.

Relevant trust boundaries include public API inputs, external data, user-supplied callbacks, strategy admission, mutable objects, persistence, reconstruction, database transactions, worker boundaries and externally supplied research evidence.

Within a controlled execution path, internal helpers should ordinarily rely on guarantees established upstream.

Calling another internal function does not, by itself, constitute a new trust boundary.

Explicitly account for R's mutable environments, external pointers, user-modifiable returned objects, method dispatch and other genuine opportunities for established assumptions to become invalid.

Avoid introducing elaborate validation-state machinery, additional object hierarchies or a general caching framework to implement this principle. Prefer clear ownership, appropriately structured representations and straightforward internal contracts.

4. Burden of justification for additional production safeguards

When addressing a finding, consider the simplest adequate remedy, including:

1. Making the invalid state unrepresentable through a simpler design.
2. Establishing the invariant at an existing boundary.
3. Reusing an invariant already established upstream.
4. Adding a regression test or development-only assertion using existing facilities.
5. Documenting an unsupported use or explicitly accepted limitation.
6. Adding production runtime validation where its necessity is demonstrated.

This is a set of engineering considerations, not a mandatory sequential procedure.

Expensive consistency assertions that primarily protect against internal programming mistakes should be considered for the existing debug and development facilities where appropriate.

Substantive economic guarantees, public input validation and integrity requirements must remain effective in ordinary production execution.

Particular scrutiny should apply to safeguards introduced inside the economic fold, per-pulse operations, per-instrument operations, candidate loops and frequently repeated inspection paths.

5. The deletion test

Extend the existing concept of removal controls to include targeted deletion tests for suspected redundant safeguards.

Where justified, a reviewer or implementing agent may experimentally remove a check or defensive mechanism in an isolated scratch copy and establish:

- Whether existing tests and relevant qualification witnesses still pass.
- Whether relevant invalid inputs continue to be refused.
- Whether an upstream boundary already owns the guarantee.
- Whether any supported execution path can reach the affected code with the invariant violated.
- Whether removal simplifies the implementation, improves performance or reduces maintenance obligations.
- Whether any substantive behaviour or accepted guarantee would be lost.

Passing tests alone does not establish redundancy. The conclusion must also be supported by examination of the relevant contracts and execution paths.

Use existing fixtures, controls and measurements wherever possible.

Deletion tests should be a selectively applied review technique. They are not a new mandatory qualification gate, an exhaustive mutation-testing programme or a requirement to demonstrate redundancy for every existing validation.

Actual production deletions remain subject to the normal governance process.

6. Continuous simplification

Consider making the avoidance of unnecessary complexity a standing responsibility of implementation and review.

I would like to avoid a recurring development pattern in which feature releases accumulate defensive overhead that subsequently requires a major architectural cleanup and optimization release.

The work undertaken during v0.3.0 to eliminate repeated computation, redundant validation and unnecessary reconstruction should inform the engineering conventions of subsequent versions.

Prefer continuous, local simplification within the affected scope of a change.

Do not introduce arbitrary deletion quotas, mandatory reductions in line counts or unrelated cleanup obligations.

7. Examples for the post-publication assessment

The previously requested targeted assessment may use the following as initial investigation candidates:

- Coupling between sweep-review presentation consistency and candidate selection.
- Strategy preflight complexity and potentially excessive restrictions on ordinary R programming.
- Duplicate reconstruction of strategy-state declarations.
- Overlapping candidate seed and provenance validation.
- Overlapping retained-history validation and downstream panel projection.
- Repeated business-objective criterion validation inside candidate loops.
- Repeated walk-forward fold validation during identity construction.

These are hypotheses for investigation, including some inherited from earlier versions. They are not accepted defects, instructions to remove safeguards or commitments to implementation.

Prioritise opportunities according to likely benefit, architectural significance, risk and cost of verification.

8. Process overhead and implementation constraints

The amendment should itself follow the proportionality principle.

- No additional mandatory review rounds.
- No additional permanent agent roles.
- No separate mandatory simplicity review.
- No new qualification gates.
- No new extensive reporting requirements.
- No dedicated tooling or infrastructure without a demonstrated need and separate approval.

Integrate these principles into the existing review briefs, engineering guidance and decision process as economically as possible.

The objective is better engineering judgement within the existing governance structure.

9. Scope and timing

Incorporate this instruction into the existing v0.3.1 process-review record alongside my earlier proportionality instruction.

The targeted assessment remains scheduled for after v0.3.0 publication.

No change to the v0.3.0 scope, qualification requirements, governance, agent responsibilities, accepted decisions or release schedule is authorized by this instruction.

No immediate investigation, implementation or additional agent session is requested.

The guiding principles I would like the process review to preserve are:

Be adversarial about the guarantees.

Be sceptical about the safeguards.

Validate at the boundaries and trust established invariants within them.

Require additional complexity to earn its place.

Please record this direction. A brief acknowledgement is sufficient.
