# Maintainer decisions, 2027-01-01

Role: record. The maintainer's messages to the release lead, verbatim, in
order. Numbering continues from `maintainer_decisions_2026-12-31.md`.

# Forty-fifth message to the release lead: campaign runner corrections, Schur rehearsal, assessment of night 1 (2027-01-01, before 01:23)

It answers the release lead's request of 2026-12-31 about the campaign
runner. "Tonight" is the evening of January 1, as section 2 states.

To the coordinator and WS3/WS9,

I authorize the proposed campaign runner corrections and the Schur rehearsal tonight. I would also like you to assess whether binding night 1 can follow immediately afterwards.

1. Campaign runner corrections — approved

Proceed with the three proposed corrections:

- Restrict process enumeration to processes created since the row began, retaining coverage of all relevant descendants.
- Tolerate a process that has demonstrably terminated, while retaining the refusal for a live process whose memory cannot be established.
- Reject unknown command-line options before starting work or changing host settings.

One implementation session and one focused independent confirmation are authorized.

Demonstrate with real processes that the memory guard still detects relevant descendants and enforces the existing memory limit.

Preserve all existing measurement protocols, sampling frequencies, memory limits, restoration requirements and host checks.

Leave the existing overnight scheduling restriction unchanged for v0.3.0. Record configurable, explicitly authorized measurement windows under the planned benchmark infrastructure consolidation for v0.3.1.

2. Schur rehearsal — authorized

I authorize one repeat of the interrupted Schur row on January 1, from 22:00 to 22:30 CET.

- Use the corrected and independently confirmed runner.
- Apply the usual exclusive-period and host-readiness procedures.
- Use a new record location and preserve the original rehearsal evidence.
- Confirm completion of all 32 slots, the expected work and successful restoration.
- One attempt only. Any failure returns to me.

The four previously completed rehearsal rows retain their existing status. No repeat of those rows is requested.

The rehearsal remains preparation evidence only.

3. Assess binding night 1 immediately afterwards

Please work backwards from a potential 22:30 start for binding night 1 tonight.

The current maximum estimate of 302 minutes would put completion at approximately 03:32, leaving more than three hours before the existing 07:00 cutoff.

I see no inherent reason to dedicate an entire overnight window to a ten-minute rehearsal if the remaining prerequisites can be satisfied during the day.

Please establish whether this is feasible, including:

- Completion, integration and qualification of the lint cleanup and retained product candidate.
- Completion and confirmation of the campaign runner corrections.
- H1 readiness and its remaining authorization requirements.
- Candidate-specific installations, rebuilt stores, input registries and evidence declarations.
- Applicability of the existing calibration and previously accepted records.
- Completion of the required untimed work-label comparisons and preflight checks.
- A complete, executable and independently confirmed night 1 sheet.
- Any remaining substantive qualification or governance dependencies.

Prioritize work that enables this start within the existing resource budget and concurrency limits. Continue independent preparation in parallel wherever possible.

4. Decision checkpoint

Please give me a concise readiness assessment as early as practicable today, with a final recommendation before the rehearsal.

For each remaining blocker, distinguish:

- Actual outstanding implementation or qualification work.
- Mandatory sequential dependencies.
- Measured durations and estimated durations.
- Operational scheduling assumptions and discretionary contingency.

If tonight is infeasible, identify the concrete reason and the earliest technically credible alternative. January 2 should be assessed explicitly before retaining January 4 as the working date.

This message authorizes the runner corrections and the Schur rehearsal only. Binding night 1 remains subject to my separate explicit authorization and successful completion of all prerequisites, including the rehearsal.

If the rehearsal succeeds and every other condition is satisfied, I am prepared to make that decision tonight.

5. Boundaries

All existing substantive qualification requirements, governance, independent review requirements, agent responsibilities, resource limits and the product scope freeze remain unchanged.

No gate, threshold, evidence obligation or confirmation may be weakened to achieve an earlier start. No speculative product changes or additional permanent infrastructure are authorized.

The objective is to remove avoidable calendar delays while preserving the full integrity of the release evidence.

# Forty-sixth message to the release lead: feature engine version may change once (2027-01-01, before 01:33)

Asked "Do you approve the feature engine version changing once through the
lint cleanup, with the before-and-after comparison extended as described?",
the maintainer answered: "yes".

**What was put to the maintainer.** The independent coverage check of Cut 75
(fresh Codex session) returned CHANGES_REQUIRED. One of the 48 token-level
fixes under `R/` adds braces in `ledgr_feature_adapter_ttr_candidates`
(`R/indicator-ttr.R:1216`), whose deparsed body enters
`ledgr_feature_engine_version()`. Sweeps store that value, and ledgr checks it
before it reuses prepared features. The release lead checked all 48 against
the 171 bound functions: no other fix reaches it. Features prepared with an
earlier development build must be prepared again, as the v0.3.0 release notes
already say for earlier changes of the value.

**What is approved.** This one movement. The comparison on installed builds
also covers the feature engine version, stored strategy sources and feature
fingerprints. Any other movement still returns to the maintainer.

# Forty-seventh message to the release lead: bring eligible release work forward, ranked fallback queue for January 1 to 2 (2027-01-01, before 01:34)

To the coordinator and WS3/WS9,

Update 95 is acknowledged. I would like to extend today's scheduling assessment beyond night 1 readiness.

Please bring forward all remaining release work that can usefully proceed today without compromising existing qualification requirements, governance, resource limits or the integrity of the final evidence.

Our objective is to minimize avoidable calendar delays and make productive use of the January 1–2 overnight window, even if binding night 1 cannot proceed.

1. Bring forward eligible work

In addition to the work already commissioned in update 95, please assess and advance the following.

Cut 73 — LDG-3469 and LDG-3470, dependency floor

- Prepare everything that does not require the settled product commit immediately.
- Schedule the definitive qualification at the earliest eligible point following lint integration.
- Establish whether the floor qualification and integrated qualification can share archive construction, preparation or other existing evidence while retaining their respective environments, checks and evidence requirements.
- Clarify the exact sequencing dependency between Cut 73 integration and the binding campaign candidate.

Cut 71 — LDG-3463, terminal identity transition

- Begin or complete the attribution of the 25 observed identity paths to their responsible cuts and changes in identity inputs or encoding.
- Prepare the comparison and explanatory record now wherever possible.
- Reserve the definitive comparison, independent review and acceptance for the eligible integrated build.
- Retain the original reference and all economic and recovery assertions unchanged.

Integrated functional revalidation

Bring forward the outstanding integrated revalidation obligations for:

- Cut 63 — LDG-3447, candidate selection.
- Cut 65 — LDG-3450 and LDG-3451, retained exports and persistence.
- Cut 68 — LDG-3455, walk-forward fold alignment.

Use the earliest eligible integrated build and existing qualification executions wherever they genuinely discharge the obligations. Avoid intermediate repetitions that would have to be performed again solely because of scheduling.

Night 2 preparation

Once night 1 preparation is protected, advance all independent work on:

- Remaining protocol registration.
- Private workload and input preparation.
- Sampler compatibility and the second reconstruction size.
- Outstanding executable sheet entries.
- Preparation of the representative private rehearsal, including the unresolved runtime and timeout questions for the larger workloads.

Preserve all private-data restrictions and operator responsibilities.

Cut 74 — LDG-3471 through LDG-3474

Continue work under the accepted simplified architecture wherever dependencies and available capacity permit. Prioritize work that can proceed independently of the final candidate and LDG-3463.

The disposable repository, settings changes, publication operations and other separately reserved decisions remain subject to their existing authorizations.

WS12

The January 1 documentation and vignette preparation slot stands. Advance eligible preparation while retaining the existing frozen-build rendering requirements.

2. Use available capacity efficiently

Retain the existing Codex budget of 11 percentage points for January 1, the three-session concurrency limit, the standing slot allocation and the agreed model allocation and escalation policy.

No additional Codex allowance is authorized.

In particular:

- Prefer existing deterministic scripts and commands for qualification, verification and preparation.
- Run long deterministic jobs without continuous agent supervision where practical.
- Use the existing allowance for two simultaneous shared heavy jobs where compatible with their resource requirements.
- Reuse existing evidence only where its applicability is established.
- Protect runner correction, lint and night 1 readiness from displacement by lower-priority work.
- Avoid additional administrative artifacts or discretionary review rounds simply to support scheduling.

If the budget prevents bringing an item forward, identify that explicitly.

3. Prepare a ranked fallback queue for January 1–2

The primary objective remains the authorized Schur rehearsal at 22:00 CET on January 1, followed by a potential binding night 1 start at 22:30 CET.

If night 1 is unavailable, I want a productive alternative ready before the rehearsal begins.

My proposed priority order is:

1. Binding night 1, if fully ready and separately authorized.
2. Representative private night 2 rehearsal, particularly the larger workloads whose runtime, resource use and timeout adequacy remain uncertain.
3. Other outstanding campaign rehearsals and qualification exercises that materially reduce uncertainty or unblock a binding night.
4. Heavy integrated qualification, dependency-floor qualification, functional revalidation and store preparation that can run unattended under their applicable machine rules.
5. Other authorized release-critical work that would otherwise consume a later machine window.

The coordinator may recommend a different ordering where it demonstrably shortens the critical path or retires a more material risk.

For each realistic fallback, give me:

- The exact work and owner.
- Outstanding prerequisites.
- Expected duration and maximum booking.
- Required host conditions.
- Whether the result is preparation evidence or binding qualification evidence.
- What subsequent work it unlocks.
- Any additional authorization required from me.

Prepare executable alternatives in advance wherever this is inexpensive. Avoid building speculative machinery for unlikely contingencies.

4. Scheduling principle

Please distinguish genuine dependencies from inherited calendar assumptions.

For every significant remaining release activity, establish whether it waits for:

- A specific product commit or accepted predecessor.
- A mandatory qualification or review result.
- Exclusive machine access.
- Agent or allowance capacity.
- A maintainer decision.
- An existing scheduling assumption that can be reconsidered.

Where the final item is the only constraint, bring the work forward.

Please include the findings in the January 1 readiness assessment and provide the ranked overnight alternatives early enough for me to authorize the selected option before 22:00 CET.

5. Boundaries

All existing substantive qualification requirements, governance, independent review obligations, agent responsibilities, private-data restrictions, product scope freeze and resource budgets remain unchanged.

This instruction authorizes bringing forward work already within existing authority and preparing the fallback queue.

It does not authorize either binding campaign night, additional rehearsal attempts, new exclusive windows, publication operations or any change to accepted evidence requirements.

The January 1 Schur rehearsal retains its existing authorization and conditions.

I want us to be ambitious about scheduling and conservative about correctness. If we can recover calendar time through better sequencing, parallel preparation and existing tooling, we should do so.

# Forty-eighth message to the release lead: content check of the verified-opening protocol (2027-01-01, before 01:48)

Context: the registered protocol refused the private pair, because its
content check compares identifiers that each store format generates in its
own way ([finding](https://github.com/blechturm/ledgr/blob/4b804ac6e/dev/audit/ws3_ws9/night/verified_open_registry_2027-01-01.md)).
The release lead proposed option B: leave the generated identifiers out and
compare each membership link through the content of the list it names, for
the private fixture only. The read-only comparison named in the message had
already passed when it arrived: equal content in every affected table, no
unresolved link, no ambiguous link.

> I approve option B, subject to the read-only comparison confirming equivalence without ambiguity.
>
> Please proceed with the bounded correction to the private verified-opening protocol.
>
> - Compare membership relationships through the substantive identity of the referenced membership set, including universe, effective time, knowledge time and completeness.
> - Require an unambiguous mapping and preserve row multiplicities. Missing, ambiguous or incorrectly assigned relationships must be refused.
> - Exclude generated identifiers from direct equality only where the investigated format transition demonstrably requires it.
> - Retain the existing comparison of trading-status identifiers and "supersedes_fact_id", since the investigation identifies no discrepancy in that table. Do not generalize the exception unnecessarily.
> - Keep the existing public-fixture comparison unchanged.
>
> Include the proposed negative witness that moves a member to a different membership set and demonstrate that the corrected check refuses it.
>
> Update the protocol text, registered implementation and corresponding drafts consistently. One bounded implementation round, one independent confirmation and re-registration are authorized.
>
> Preserve all existing private-data restrictions, preflight requirements, store integrity checks, economic comparisons, work labels, timing boundaries, repetitions, thresholds and qualification obligations.
>
> If the read-only investigation reveals an actual substantive difference or ambiguous relationship, stop and return it to me before proceeding.
>
> No product changes, adapter changes or store rebuilds are authorized by this decision.
>
> Continue pursuing the January 1–2 overnight window. Binding night 1 remains subject to my separate explicit authorization.

# Forty-ninth message to the release lead: one redundant pair of braces in the lint cleanup (2027-01-01, before 02:04)

Context: after the layout commit (`e16e36adb`, local) one layout finding
remains, `R/snapshot_adapters.R:302`. A standalone block opens there
directly after a function definition. Whitespace cannot clear it, and
removing the pair is none of the three approved transformations.

> Approved.
>
> Remove the single redundant pair of braces in "ledgr_snapshot_from_df()" as an additional explicitly authorized mechanical transformation under Cut 75.
>
> Keep it in its own small commit, preserve statement order, comments and literal values, including the multiline SQL strings, and include it in the existing independent lint review.
>
> Retain the before-and-after identity comparisons, unchanged blocking lint configuration and all existing qualification requirements. Any unexpected identity movement or behavioural difference returns to me under the existing rules.
>
> No additional review round is required solely for this amendment.
>
> Proceed with the remaining work as planned.

# Fiftieth message to the release lead: four approvals (2027-01-01, before 09:15)

The release lead asked:

> Do you approve (1) registering the corrected v0.2.2 comparison protocol, (2) accepting the five limits for the Cut 43 gate run on the release candidate, (3) closing Cut 75, and (4) closing Cut 73?

The maintainer answered:

> yes

The five limits, as listed to the maintainer, for this gate run only:

1. The run doesn't record which compiled ledgr file was loaded.
2. Package versions and locations are checked before the run, not inside each
   timed process.
3. The source archives that the measurement tool builds itself aren't checked
   again.
4. The run's settings are recorded just before launch, so they show the normal
   power plan. The switch to high performance is logged separately and checked
   in every slot.
5. The work labels are compared by hand in the morning.

The question also stated that none of the four authorizes night 1. Binding
night 1 still needs the maintainer's separate explicit authorization.

# Fifty-first message to the release lead: night 1, then the private grid rehearsal (2027-01-01, before 09:28)

Addressed to the coordinator and WS3/WS9. It authorizes preparation only.

> To the coordinator and WS3/WS9,
>
> Having considered the extended-window assessment and the subsequent preparation progress, I favour Scenario C — binding night 1 followed immediately by the private Sharadar grid rehearsal.
>
> Please prepare this as the preferred execution sequence for the January 1–2 overnight window.
>
> 1. Execution sequence
>
> Date| Time (CET)| Activity
> January 1| 22:00| Previously authorized Schur rehearsal
> January 1| 22:30| Proposed binding night 1, subject to separate authorization
> January 2| Approximately 02:47| Expected completion of night 1
> January 2| Immediately afterwards| Proposed private Sharadar grid rehearsal
> January 2| Approximately 04:40| Estimated completion of both launches
>
> I remain prepared to make the host exclusively available until noon on January 2.
>
> Retain the existing runner and its 07:00 cutoff. No scheduling modification is requested.
>
> 2. Private Sharadar grid rehearsal
>
> Please complete the preparation of the representative private grid rehearsal using the existing confirmed drivers, prepared descriptors and approved workloads.
>
> The principal objectives are to establish:
>
> - Actual end-to-end runtime against the provisional 114-minute allowance.
> - Whether the larger workloads fit within the existing inner timeout limits.
> - Store-copying, verified-opening and preparation overhead.
> - Successful execution of the intended workloads and their existing correctness checks.
> - Memory behaviour, scratch-space requirements and successful host restoration.
> - Any remaining operational blockers or necessary corrections before binding night 2.
>
> Use the existing instrumentation and evidence wherever possible. No additional optimization investigation or speculative tooling is requested.
>
> This remains a rehearsal. No resulting measurement is promoted to binding campaign evidence.
>
> 3. Unattended transition
>
> Prepare the simplest reliable transition between the two launches, using existing mechanisms.
>
> - Separate launch commands, sheets, report folders and evidence classifications.
> - Preserve all applicable preflight, host admission, power-plan, affinity, memory, integrity and restoration checks.
> - Permit preparation for an unattended transition without requiring me to wake during the night.
> - The second launch must remain conditional on a healthy host, successful restoration and satisfaction of its own prerequisites.
> - An independent performance miss in night 1 need not prevent a separately authorized rehearsal. A host failure, unresolved runner failure, integrity concern or condition that could invalidate the rehearsal must prevent it.
> - No automatic retry of either launch.
>
> Please demonstrate that the proposed transition respects these conditions, bearing in mind that a zero runner exit status alone does not establish that every row succeeded.
>
> 4. Priorities and resources
>
> Protect binding night 1 readiness above all else.
>
> I prefer retiring the uncertainty surrounding the substantial private workloads over spending additional capacity bringing forward the three comparatively inexpensive public workloads from night 2.
>
> Keep the existing Codex budget, concurrency limits, model allocation, agent responsibilities and private-data restrictions unchanged.
>
> All private inputs and detailed outputs remain within the existing approved boundaries. Only authorized aggregate observations may leave them.
>
> 5. Final authorization
>
> Include the proposed combined execution sequence in this afternoon's readiness assessment, together with outstanding prerequisites, estimated and maximum durations, transition conditions and any remaining decision required from me.
>
> This instruction authorizes preparation only.
>
> The previously authorized Schur rehearsal remains unchanged. Binding night 1 and the subsequent private Sharadar grid rehearsal each require my separate explicit authorization. Please present both decisions so that I can settle them before the unattended execution begins.
>
> All existing substantive qualification requirements, governance, measurement protocols, performance gates, memory limits, evidence obligations, stop conditions, retry restrictions and product scope boundaries remain unchanged.

# Fifty-second message to the release lead: both campaigns in one window (2027-01-01, before 09:41)

Addressed to the coordinator and WS3/WS9. It revises the objective of the
fifty-first message. It authorizes accelerated preparation, no launch.

> To the coordinator and WS3/WS9,
>
> I am revising today's scheduling objective.
>
> Our primary objective is now to prepare and execute both binding campaigns during the January 1–2 exclusive window.
>
> The host can be available exclusively from January 1 at 22:30 CET until January 2 at noon. This provides 810 minutes against approximately 623 minutes of currently planned campaign work excluding H1, or 668 minutes including it.
>
> We have the entire remaining day to prepare. The candidate is qualified and Cuts 73 and 75 are closed. Please reassess the execution plan against the actual situation now.
>
> 1. Start remaining campaign preparation immediately
>
> Subject to existing authorization boundaries, bring forward all remaining work required for binding execution, including:
>
> - Candidate-specific corrections to the public reads, walk-forward and reconstruction drivers.
> - Short-book protocol corrections, qualification and registration.
> - Synthetic grid preparation, Cut 56 candidate identities and protocol registration.
> - Sampler neutrality and compatibility preparation.
> - Private reads, walk-forward and Sharadar grid preparation and qualification.
> - The second reconstruction size.
> - Outstanding memory measurement prerequisites and executable sheet entries.
>
> Where a specific correction requires my authorization, bring it to me immediately in a consolidated decision request. Do not postpone otherwise authorized work while waiting for unrelated decisions.
>
> 2. Treat the two nights as a scheduling convention
>
> The campaign assessment establishes that neither campaign depends generally on the other's results.
>
> Organize execution around actual methodological dependencies, available machine time and qualification readiness.
>
> Retain the separate protocols, evidence records, calibration requirements and substantive sequencing dependencies, including the mandatory sampler qualification sequence.
>
> 3. Reconsider the Sharadar rehearsal
>
> The proposed rehearsal executes the same 24 workloads as the binding measurement.
>
> Establish whether we can qualify the inputs and measurement procedure during the day and designate the first complete execution as binding in advance.
>
> If concurrent memory sampling prevents this, assess whether separately qualified memory measurement would preserve all substantive obligations.
>
> Do not retrospectively promote rehearsal results or reclassify failed binding attempts. Any necessary amendment remains mine to approve.
>
> 4. Extended execution window
>
> Assess the smallest correction necessary to permit an explicitly authorized noon deadline while retaining the existing default scheduling protection.
>
> If necessary, bring me that correction for approval immediately, including its focused confirmation requirements. Do not let the original 07:00 scheduling assumption determine campaign scope.
>
> 5. Resource allocation
>
> Campaign readiness takes priority over discretionary documentation preparation, certification tooling implementation and other work that can safely wait until January 2.
>
> Retain the existing Codex budget, concurrency limits, model allocation and agent responsibilities. Use the available slots efficiently and run deterministic qualification steps without continuous agent supervision wherever practical.
>
> 6. Readiness checkpoint
>
> Please provide an initial execution assessment by 12:00 CET, or as soon as possible thereafter, showing:
>
> - Every remaining campaign preparation task.
> - Its owner, actual dependencies and estimated completion time.
> - Work already underway.
> - Remaining decisions required from me.
> - The earliest credible readiness of the complete campaign.
>
> For every measurement proposed for deferral, identify the concrete reason it cannot be made ready today.
>
> Our fallback order is:
>
> 1. Both complete binding campaigns.
> 2. Both campaigns with only specifically identified, genuinely unready measurements deferred.
> 3. Night 1 plus the maximum independently qualified binding coverage from night 2.
> 4. Targeted rehearsals where binding execution is genuinely unavailable.
>
> 7. Governance
>
> All existing substantive qualification requirements, governance, performance thresholds, memory limits, evidence requirements, independent reviews, private-data restrictions and the product scope freeze remain unchanged.
>
> This instruction authorizes accelerated preparation within existing authority. It does not authorize either binding campaign, additional live attempts, runner changes or methodological amendments that remain reserved for my decision.
>
> Final execution authorization remains separate.
>
> Please proceed on the assumption that we intend to finish the campaign within the available window unless concrete evidence establishes that this is infeasible.
>
> I do not want us to spend another calendar day waiting simply because the original plan was organized around two nights.

# Fifty-third message to the release lead: why fixed hours (2027-01-01, before 09:51)

Context: the release lead had asked for a deadline option of the night runner.

> okay why do we have deadlines why not start these checks as soon as we have time for them?

The release lead answered that no measurement reason exists, and asked:

> Do you approve (1) changing the night runner so that a launch can start at any hour with an end time you set, after one independent confirmation, and (2) running the single Schur rehearsal as soon as preparation is ready and you release the computer, instead of at 22:00?

# Fifty-fourth message to the release lead: both approved (2027-01-01, before 09:51)

The maintainer answered:

> approved

**What this covers.** The runner change with one independent confirmation, and
the start time of the one Schur rehearsal. The rehearsal keeps every other
condition of the forty-fifth message and waits for the maintainer's release of
the computer.

**What it does not cover.** Either binding campaign, a second Schur attempt, or
any other runner change. The rule that a row's maximum must fit before the end
time came from WS3/WS9 after the request (the release lead's first proposal
used the estimate); the maintainer is told of it.

# Fifty-fifth message to the release lead: four decisions for the combined window (2027-01-01, before 10:51)

The release lead gave the execution assessment that the fifty-second message
asked for, and asked:

> Do you approve (1) moving the four memory items to a later session, (2) counting tonight's first complete Sharadar grid run as binding, (3) one exclusive rehearsal of the short-book row right after the Schur rehearsal, and (4) running both campaigns in one launch where an invalid row stops only its own group?

The maintainer answered:

> yes

As put to the maintainer:

1. **Deferred to one later memory session,** still owed before the release:
   worker memory sampling (`sampler_neutrality`) and its compatibility record
   (the tool does not exist yet); the H1 memory record (6 to 8 hours of work and
   three quiet daytime slots); separate phase and workspace memory evidence for
   reconstruction (Q11, needs new instrumentation).
2. **Sharadar grid:** the first complete run tonight is binding, designated in
   advance. If it fails, it has failed; there is no retry.
3. **Short books:** one exclusive rehearsal after the Schur rehearsal, about 35
   minutes, at most 60. Preparation evidence only.
4. **One launch for both campaigns.** A host failure stops everything. An
   invalid result stops only the rows that belong with it. This replaces the
   condition of the fifty-first message that an integrity concern in night 1
   stops what follows.

**Not covered.** The launch of either binding campaign; the release lead asks
for that separately after the rehearsals.

# Fifty-sixth message to the release lead: the computer is free all day (2027-01-01, before 10:52)

Asked when the computer can be left completely idle at the earliest, the
maintainer answered:

> I don't need the computer at all today

**What this covers.** The release of the computer that the fifty-fourth message
left open: both rehearsals may run today as soon as their preparation is ready.
It authorizes no campaign launch.

# Fifty-seventh message to the release lead: store copies and open programs (2027-01-01, before 11:00)

> okay we can't keep the 55gb after wr ran the campaign but intermittently it's okay
>
> please check which other programs we need to close on the host

**What this covers.** The store copies of the campaign may exist during the run
and the morning checks. The ones the launch note names as deletable are deleted
after those checks; the evidence stays.

# Fifty-eighth message to the release lead: closing the programs (2027-01-01, before 11:04)

Asked to approve (1) a limit of 260 instead of 188 minutes for the row
`synthetic_grids` and (2) closing a named list of programs on the computer, the
maintainer answered:

> I am not at the computer, it would be good if you do it.

**What this covers.** Item 2. The release lead asked the programs to close in
the normal way; some did not react and were left running. Positron was on the
list and was left open, because the WS3/WS9 session runs inside it.

**Not covered.** Item 1, which is asked again.

# Fifty-ninth message to the release lead: four points before the rehearsals (2027-01-01, before 12:02)

The Schur launch of 11:13 was refused by the runner's argument check: its end
time lay more than 24 hours ahead. No slot ran and no record folder was made.
The maintainer was asked to confirm four points and answered:

> yes

As put to the maintainer:

1. The refused launch does not count as the one attempt; the Schur rehearsal
   starts now.
2. The row `synthetic_grids` may take up to 260 minutes instead of 188.
3. The row `walk_forward_private` moves to a later session. It stays owed.
4. The short-book rehearsal starts through the Windows scheduler. If that works,
   the campaign starts that way too, after a separate go-ahead.

The maintainer had given WS3/WS9 the same answers directly before.

**Not covered.** The launch of the campaign.

# Sixtieth message to the release lead: the campaign may start (2027-01-01, before 12:36)

Told that the Schur rehearsal had passed, that the short-book rehearsal was
running, and that the release lead would ask for the campaign's go-ahead if it
passed, the maintainer answered:

> if it passes I am granting the permission in advance

**What this covers.** One launch of both binding campaigns: the 15 rows of
`campaign.csv` on the candidate `ebc9cb24af6697e3e1bf00c7e744aa56fefc07c6`,
through the Windows scheduler, until 2027-01-02, 12:00. The release lead told the
maintainer in the same exchange what counts as passed: verdict, 16 slots, eight
commands, restoration, and a scheduler task at normal priority that ran to its
end. All of it is met (update 118).

**Not covered.** A second launch, a changed sheet or candidate, and anything
after a failed or invalid row. Those return to the maintainer.

# Sixty-first message to the release lead: one added line in the launch file (2027-01-01, before 12:50)

Before the start, WS3/WS9 found that R started by the Windows scheduler takes the
Documents folder as its home folder and would read two personal settings files
there that the calibration never read. The maintainer was asked to approve one
added line in the launch file, which sets the calibration's home folder, and then
the start of the campaign through the scheduler once the tests have passed and the
release lead has checked the file. The maintainer answered:

> yes

**What this covers.** That line, and the one launch of the sixtieth message with
the changed file. Candidate, sheet, measurements and pass criteria are unchanged.

# Sixty-second message to the release lead: complete LDG-3463 by reuse (2027-01-01, about 13:00, recorded 19:37)

Recorded after the campaign, because nothing was committed during the exclusive
window. The maintainer wrote:

> Please proceed with completing LDG-3463 using a reuse-first approach. I have
> reviewed your January 1 attribution report. The existing investigation appears to
> account for all 25 identity differences across the six identity families, with
> unchanged economic outputs and successful recovery checks.

The operative points, in the maintainer's words:

1. **Evidence.** "Reuse the existing LDG-3462 diagnostic, Cut 64 identity rehearsal
   and January 1 integrated comparison", "Commit the supporting evidence required for
   independent verification, respecting the existing provenance and redaction rules.
   Avoid repeating historical investigations unless the independent review identifies
   a concrete evidentiary gap."
2. **Mechanism.** "Adapt the existing `terminal_update_target()` implementation
   pattern into the single shared, read-only comparison-target constructor required by
   the accepted certification amendment." The original `expected.json` and the
   historical controls stay unchanged; the target comes "exclusively from the verified
   original reference and the separately approved transition record"; "exactly the 25
   authorized identity paths, with verified old and new values"; the legacy `--accept`
   route keeps refusing. "Avoid introducing a general migration framework, additional
   abstraction layers or parallel comparison implementations."
3. **Qualification.** "Retain every existing requirement, including exact
   whole-payload comparison, economic assertions, schema checks, interruption and
   recovery evidence, positive controls, transition-specific refusal witnesses, build
   provenance and the same-R-version basis for source identity attribution. The final
   two-clone certification and G9 obligations remain separate and unchanged."
4. **Close.** "Proceed through the existing independent Type 1 review and return the
   completed transition record, supporting evidence and review verdict to me for
   explicit acceptance before closing LDG-3463 and Cut 71. Any unexplained identity
   movement, economic discrepancy or material evidence gap must be escalated under the
   existing rules. I regard the historical attribution investigation as substantially
   complete, subject to independent confirmation."

Scheduling: "within the existing Codex budget and concurrency limits, following the
campaign hand-back". Governance, responsibilities and release scope are unchanged.

After the campaign's end the release lead reported the results and the next steps.
The maintainer answered:

> go ahead

**What this covers.** The follow-up checks and the start of LDG-3463. It decides
nothing about the two rows that did not pass; they return with a recommendation.

# Sixty-third message to the release lead and WS3/WS9: investigate the short-run and Schur regressions (2027-01-01, 19:56)

The maintainer asks for "a bounded investigation of the short-run and Schur
regressions, with existing evidence reused wherever possible", to "understand where
the additional time goes, establish whether the two regressions share a cause and
inform our optimization priorities for v0.3.1".

1. **Short runs.** Establish how much of the difference (about 270 ms per run) can be
   attributed to: "Experiment construction and validation"; "Run registration, strategy
   provenance and engine fingerprinting"; "Typed parameter storage and associated
   database operations"; "Feature preparation and certification"; "Fold execution and
   terminal publication"; "Result retrieval, accounting reconstruction, integrity checks
   and cleanup". "Compare database queries, appends and transaction counts where existing
   evidence permits." "Distinguish absolute costs from differences between versions.
   Identify overlapping measurements and leave any unexplained remainder explicit."
2. **Schur.** "Establish whether the same lifecycle costs identified above plausibly
   explain this difference, taking account of the different baseline and clock
   boundaries", in particular typed parameter storage and added registration and
   publication work. "Preserve the existing mandatory Schur repeat and its acceptance
   rules. Keep the three registered comparisons separate."
3. **History panels.** "double-check that history access remains performant", reusing the
   Cut 52 profiles and later investigations. Where possible: the Schur workload (4
   instruments, ten periods); ideally 500 instruments and 252 periods; feature against
   price history; first against repeated access. "Distinguish historical measurements from
   evidence applicable to the current candidate."
4. **Proportionality.** "If that evidence is insufficient, bring me one consolidated
   proposal for the smallest additional diagnostic exercise needed, with its expected
   information value, resource cost and duration." "Do not commission a new benchmark
   framework, introduce product instrumentation or add qualification gates."
5. **Deliverable.** "One concise assessment": established causes with measured
   contributions; plausible contributors and strength of evidence; shared cause or not;
   history panels and remaining uncertainty; ranked opportunities for v0.3.1. "Record
   worthwhile optimization opportunities in Horizon, consolidating with existing entries
   where applicable. Include opportunities to eliminate redundant work while preserving
   trust boundaries, economic correctness and evidence integrity."

Scope: "This authorizes investigation only. No product optimization is authorized for
v0.3.0. All existing qualification requirements, mandatory repeats, acceptance criteria,
agent responsibilities and resource budgets remain in force. Do not delay the freeze for
discretionary optimization research. Any finding that affects an existing release
obligation comes back to me through the established process."

The three approvals asked for after update 121 are not answered by this message.

# Sixty-fourth message to the release lead and WS3/WS9: verified opening, assembly fingerprints, combined window (2027-01-01, 20:01)

**1. Verified opening: exception for v0.3.0.** "I accept the measured verified-opening
costs for this release. The evidence indicates that the additional costs were already
present when Cut 57 was accepted and have subsequently decreased."

- "Preserve the original measurements, limits and MISS verdicts exactly as recorded."
- "Record my acceptance as a separate, release-specific disposition."
- "Disclose the material costs in NEWS."
- "Retain the optimization opportunities in Horizon, including the 800K-facts case and its
  relevance to realistic research workloads."
- "This establishes no permanent relaxation of the performance requirements."

**2. Assembly fingerprints: replacement approved.** "I authorize replacing both
installed-package fingerprints under the actual campaign launch locale, subject to the
following conditions."

- "Both installations must be reproduced from their designated, unchanged source archives."
- "Confirm that the differences are attributable to the established serialization-header
  encoding issue."
- "Preserve the original fingerprints and failed attempt in the evidence record."
- "Verify that the runner's actual installation reproduces both replacement fingerprints
  before opening the exclusive window."
- "Any additional unexplained difference returns to me."
- "All other aspects of the registered assembly protocol remain unchanged."

**3. Combined window: all four measurements stay.** "I decline the proposed omission of the
same-version control and the second Sharadar measurement." Expected minutes: full Schur
repeat 12, Cut 56 assembly 16, 500-instrument same-version control 7, second 100-candidate
Sharadar measurement 20; total 55. "The 500-instrument result is among our strongest
performance claims, and the unexpectedly favourable Sharadar scaling deserves
confirmation." "Include the previously deferred memory measurements and private
walk-forward workload in the same window wherever their prerequisites are satisfied and
doing so is compatible with the registered protocols. Do not hold ready measurements
unnecessarily for unrelated outstanding work." "Please bring me the earliest feasible
combined schedule, including preparation still required, expected duration, maximum
duration and any genuine dependencies. Consider the remaining availability tonight as well
as January 2. Final authorization of the exclusive window remains separate."

**4. Schur investigation.** "Please include the incremental cost of helper composition,
strategy identity and provenance in the existing short-run investigation. Keep the three
Schur comparisons distinct and preserve the agreed confirmation criteria."

Scope: "All existing qualification requirements, governance, agent responsibilities, data
restrictions and resource budgets remain unchanged. No additional product optimization,
discretionary instrumentation or scope expansion is authorized. The January 2 product
freeze remains our objective, subject to the actual qualification results."

# Sixty-fifth message to the release lead and WS3/WS9: windows tonight, split allowed (2027-01-01, 20:07)

Asked for one exclusive window tonight through the Windows scheduler and for the use of a
later control, the maintainer wrote:

> The host is available. Please bring the measurements forward and start as soon as their
> prerequisites are satisfied.
>
> I authorize splitting tonight's exclusive window into multiple shorter windows if that
> allows us to complete the outstanding measurements earlier.

- "Start Schur and the 500-instrument comparison with its same-version control as soon as
  they are qualified and ready."
- "Run the assembly measurement and Sharadar repeat as soon as their respective
  preparations and checks are complete."
- "Keep the 500-instrument comparison and its control together, under identical conditions,
  with the previously specified evidence disposition."
- "Where splitting would delay preparation more than it saves, retain the combined window."
- Readiness times are "estimates rather than earliest permissible starts".
- "Each exclusive window remains subject to all established host controls, prerequisite
  checks, dry runs, numbered announcements, restoration requirements and evidence rules."
- "The authorization remains one attempt per measurement, with no automatic retries,
  regardless of how many windows are used."
- "Please also bring forward preparation of the private walk-forward and outstanding memory
  measurements wherever genuinely possible, without interfering with the exclusive periods."
- "No additional product changes or measurement exemptions are authorized." "Optimize for the
  earliest valid completion of the outstanding work. The January 2 product freeze remains our
  objective."

**Release lead's reading of the 500-instrument pair, fixed before any result.** The
comparison runs again beside its control. The January 1 record stays the binding version
comparison and is not replaced. Tonight's comparison is read with tonight's control under
the margin rule. Both are reported. If they disagree, the maintainer decides.

# Sixty-sixth message to the release lead and WS3/WS9: Schur regression accepted for v0.3.0 (2027-01-01, received during window B, recorded 21:32)

"I approve accepting the confirmed Schur performance regression as an explicit exception
for v0.3.0 only."

- "Preserve both measurement records, the original acceptance criteria and the confirmed
  regression verdicts unchanged."
- "Record the additional elapsed time of approximately 90 ms per saved run and disclose the
  regression in NEWS."
- "Record separately that the additional cost attributed to strategy composition in the
  first measurement was not reproduced."
- "Preserve the existing economic correctness and fold performance findings."

"Continue the authorized investigation into the short-run and Schur regressions. Establish
whether they share a common cause, with particular attention to registration, provenance,
typed parameter persistence, integrity verification and other lifecycle costs."

"Prioritize the resulting performance investigation and corrective work in v0.3.1.
Consolidate the relevant Horizon entries and avoid treating the two regressions as
independent optimization projects until their causes are established."

"If the investigation reveals a correctness, integrity or architectural defect with
consequences beyond elapsed time, return it to me before freeze."

"This exception does not establish a general relaxation of performance requirements or
authorize further exceptions."

"The 500-instrument comparison and its accompanying control are accepted as reported, with
the observed variation retained in the evidence."

"Continue with Window B as authorized. All remaining qualification requirements,
governance, agent responsibilities and resource budgets remain unchanged. The January 2
product freeze remains our objective."

## Disposition: Schur, v0.3.0 only

| Comparison, full-run clock | Records | Verdict, unchanged | Disposition |
| --- | --- | --- | --- |
| Build (handwritten, `19c05266` to candidate) | 1.129, 1.120 | confirmed regression | accepted for v0.3.0 only; about 90 ms per saved run |
| Original (older handwritten to composed on the candidate) | 1.197, 1.120 | confirmed regression | accepted for v0.3.0 only |
| Helper (handwritten to composed, both on the candidate) | 1.060, 1.000 | not reproduced | none needed |

Economics equal in both records (42 observations each). The fold clock shows no confirmed
slowdown. Open: NEWS disclosure; correction first in line for v0.3.1.

# Sixty-seventh message to the release lead: two roadmap commits for v0.3.1 (2027-01-01, 21:38)

The maintainer asked to cherry-pick `b9a30b4f2` and `086295982` from
`plan/v0.3.1-safeguard-review` into `integration/v0.3.0` in this order, to "preserve
authorship, verify that the resulting changes are confined to the roadmap and push
integration". The second "explicitly builds on the investigation already underway under
WS3/WS9. Please consolidate the findings and avoid duplicating work."

"Both amendments leave v0.3.0 scope, product implementation, qualification requirements,
governance, resource budgets and release priorities unchanged. They introduce no
additional release gate, measurement obligation or authorization for product changes." "No
separate workstream or additional review round is requested."

Done: `7f6a45fad` and `f06569dab` on `integration/v0.3.0`; patches identical to the
originals, author and author dates kept, only `inst/design/ledgr_roadmap.md` changed (74
lines added).
