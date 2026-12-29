# WS3 and WS9 readiness

Role: audit record and decision package. Type 2 investigation and measurement
preparation for the remaining performance and resource work in v0.3.0, with
the C3 placement RFC cycle through its preparation stages.
Status: 2026-12-28, for the maintainer. Branch `audit/ws3-ws9-v0.3.0`, based
on `release/v0.3.0` at `4bbd890d`. The release tip `4168ab82` (revision 66)
changes design text only, so the product measured here is the tip's product.

Nothing here changes production code, tests, contracts, plans, tickets, the
timing harness, a threshold, or another repository. No authoritative
measurement was run.

## Checkpoint, 2026-12-28 late: under the release lead's protocol

Coordination now runs through the release lead
([protocol](https://github.com/blechturm/ledgr/blob/8a0ddd92/dev/release/v0.3.0/coordination.md)).
The current handoff is the [checkpoint handoff](handoff-2026-12-28-checkpoint.md).
Added at this checkpoint:

| Added | What it holds |
| --- | --- |
| [Representation addendum](../../../inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed_addendum_representation.md) to the membership RFC seed | The stored commitment as one column on the pulse header; digest definition with test vectors; what it catches on the release build; measured alternatives |
| [Investigation B, section 7b](correctness_b_shared_settings.md) | A peer's setting between two of ledgr's statements on a connection ledgr opened: 18 rows, nine from another book, as installed; nine correct rows with the session pin |
| [WS13 handoff](ws13_handoff.md), corrected | The release lead's two further terminal-fixture breaks |

Files below that are dated 2026-12-29 were written on 2026-12-28.

## Update, 2026-12-29: after the maintainer's decisions

The maintainer reviewed the package at `2d5efd48`, decided Stage 6 of C3,
assigned both correctness defects to this work and accepted the campaign in
principle. Since then, on this branch:

| Added | What it holds |
| --- | --- |
| [Stage 6 decisions](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_maintainer_decisions.md) | Q1 to Q6, Q8, Q9 accepted; Q7 sent to a focused review |
| [Focused Type 2 review](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_seed_v2_review.md), its [probe](../../spikes/persisted_data_placement/review_3_5/probe_findings.md), and my [dispositions](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_seed_v2_review_dispositions.md) | Section 3.5: REVISE_SEED, all findings accepted and reproduced; the seed's Section 3.5 replaced and Section 5a added |
| [Investigation A](correctness_a_membership.md) | Membership precedence and committed decision evidence: nine fixtures, tie semantics, three ways to bind the record to the strategy's axis, seven decisions |
| [Investigation B](correctness_b_shared_settings.md) | Shared DuckDB settings: 17 surfaces under 8 settings on DuckDB 2.0.0 and 2.0.1, a session-pin control that removes all 28 differences, five decisions |
| [Parity and runner readiness](parity_readiness.md) | Which existing workloads still run (executed), the anchors' reproduction rule, the proposed baseline corrections |
| [Campaign, revision 2](campaign.md) | Arithmetic reconciled: 862 processes, 14.0 hours of exclusive time, four sittings |
| [PMwR amendment draft](pmwr_amendment_draft.md) | Revision 35 against the qualified bench method |
| [WS13 handoff](ws13_handoff.md) | Terminal fixture (replacement fields verified), minimal dependencies, lint, evidence inconsistencies |

**Where C3 stands (updated after the second-round decisions).** The
maintainer accepted the Cut 42 Roaring safeguard as the sole contracted
exception and accepted Sections 3.5 and 5a. Stages 7 and 8 are done:
[synthesis](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_synthesis.md)
by Codex, [final review](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_final_review.md)
by a clean-context reviewer (PASS_AFTER_PATCHES; FR1 to FR5 patched in the
synthesis by its author, FR6 in seed v2). Both are **provisional**: their
briefs were drafted by the seed author because none was supplied. Waiting
on: the maintainer's acceptance of that framing and of the synthesis; then
obligation routing in the pipeline and `decisions.md`, which this branch
does not edit.

**After the second-round decisions, also added:** the
[membership RFC seed](../../../inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed.md)
(its response needs a maintainer-written brief); caller-supplied connections
in [investigation B, section 7a](correctness_b_shared_settings.md); the
[release-lead handoff](release_lead_handoff.md); the
[note for WS126](ws126_format_note.md); and a
[draft timing protocol](protocol_draft/README.md) whose workloads produce
identical fills and final equity on v0.2.2 and the release build.

**New since the first report, both escalated when found.** A caller's
setting changed between two of ledgr's statements returns another run's
equity rows under the requested run ID (inside one transaction). A caller's
`nocase` setting flips a correctly recorded membership run's decoded record
to the other instrument at read time.

**How to read every number on this branch.** Five kinds of evidence, never
mixed:

| Kind | Where | Use |
| --- | --- | --- |
| 1. Historical | The two evidence inventories; records before Cut 28, 43, 54 to 57 or 58 | Context only |
| 2. Current baseline | Every probe here: product `4bbd890d`, equal to release `4168ab82`, one process per cell, shared host | Leads and reproductions. No timing here supports a decision |
| 3. Accepted, not yet in the product | M1 Cuts 59 to 62 (61 and 62 registered, in implementation), reserved 63 to 65; WS11b Cuts 66 to 68 accepted at `84b542ec`; revision 66 | Changes what must be measured, and which scripts need porting |
| 4. To repeat after integration | Listed in the [matrix, section 6](measurement_matrix.md#6-current-baseline-observations-and-what-must-be-revalidated) | Recount and remeasure on the retained product |
| 5. Definitive | Nothing yet | The retained product, then the frozen build |

**Evidence kept.** All raw probe observations stay in the repository as text:
45 CSV files, 2.93 MiB, of which four per-call ledgers are 2.7 MiB. Lossless
gzip would bring those four to 0.28 MiB and `collate.R` reads compressed
files unchanged. Recommendation: keep text while the work is under review,
compress those four if the branch is proposed for integration. No private
market data, credentials or private adapter code is on the branch. The
reproduction entry points no longer contain machine-specific paths; the
portable checkers reproduced the recorded files.

## Assessment (first report, 2026-12-28)

1. **The release is not ready to be measured, and that is expected.** The
   retained product does not exist yet: M1 has two closed cuts off the release
   branch, two accepted cuts in implementation and three reserved, one of
   which changes the stored format. Authoritative WS3 and WS9 records belong
   after that. Preparation can proceed now and most of it has no dependency.
2. **Three of the four parity anchors cannot be reproduced as they stand.**
   The dense lane has not run since 2026-11-29. The pin outcomes and the
   private real-data gate were last run at Cut 28. Each needs a port and a
   list of accepted differences by cut. The dense oracle needs a maintainer
   disposition first, because the mode it froze is gone.
3. **The short-book regression is real in direction and has a plausible
   cause.** On the current baseline a warm 12 x 90 committed run takes about
   twice as long as on v0.2.2, while a 100 x 756 run is faster. The fold got
   several times faster; the fixed database work per book roughly tripled,
   led by 18 appends where v0.2.2 made 2. This is one exploratory process per
   build. The bench container agrees on direction and not on size.
4. **The shared timing harness is sufficient.** v0.2.2 works as a base arm
   without change. What is missing (memory, phase clocks, counts, a second
   clock per process) is solved by a protocol's workload file, a sidecar and
   a companion script, as Cuts 56 and 57 did. No harness change is proposed.
5. **C3 is answerable now, and the answer is mostly "leave it".** The
   original question is stale: hashing, fact identity and trace validation
   already run in DuckDB by focused decisions. The cycle ran through an
   independent Type 2 response (Codex, REVISE_SEED, eight findings, all
   accepted) to [seed v2](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_seed_v2.md):
   four questions asked together, and no production placement change in
   v0.3.0. It stops before maintainer decisions.
6. **Two correctness defects were found on the way** and reported at once.
   Neither depends on the RFC. A third item, a release check that calls
   removed functions, belongs to WS13.

## Escalated

| Item | What | Where |
| --- | --- | --- |
| Correctness defect 1: tied membership sets | Two complete membership sets with equal clocks and caller-supplied IDs that sort differently by bytes and by locale. On one sealed snapshot: `ledgr_facts_resolve()` returns different members by session collation; a sweep returns different final equity (1,000,002.82 against 1,000,008.70); with sets of different width a committed run refuses under an English collation. **With sets of equal width the committed run does not refuse: the strategy is called on BBB nine times and the committed record shows nine decisions on AAA at AAA's prices.** Clean holds are regenerated in SQL by the same query that validates the trace. v0.2.2 records what the strategy saw. | [Probe findings, section 1](../../spikes/persisted_data_placement/probe_findings.md#1-a-determinism-defect-found-on-the-way) and `tie.R`; [response F1](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_response.md) and `response/check.R`, rerun by the author |
| Correctness defect 2: caller settings on a shared instance | With `default_order = 'DESC'` set on another connection to the same file, the default universe and the returns series reverse; one return changes from +8.14e-8 to -1.10e-6 and minimum drawdown from -5.4e-7 to -3.2e-6, with no refusal. With `default_collation = 'nocase'`, run IDs `Alpha` and `alpha` both match and a valid handle refuses `ledgr_run_not_found`. Reset restores both. | [Response F2](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_response.md); `response/settings-4bbd890d.csv` |
| A release check that cannot run (WS13's, static reading only) | `dev/bench/v0_2_2_long_window_regression/terminal_release.R` lines 140 and 141 call `ledgr_valuation_summary()` and `ledgr_corporate_action_summary()`. Cut 58 removed both; neither is defined in `R/` or exported. The definition of done asks for the terminal fixture on the committed candidate. Not executed here. | [Spikes inventory](evidence_spikes.md) |
| Baseline that cannot support a release claim as written | "Reproduce the dense oracle, recorded pin outcomes and v0.2.2 reference": none of the three runs on the current product today. | [Baseline record, A2 to A4](baseline_and_pmwr.md#a2-the-dense-oracle-cbf25359) |
| A mislabelled baseline in an existing record | `dev/bench/timing/records/ws5-timing-1/README.md` calls `14252ffb` "the v0.2.2 release base" and reports every cell within 1.10. That commit is the Cut 6 head of 2026-11-01. The tag is `7539be45`. No comparison against the real tag exists after Cut 28. | [Bench inventory](evidence_bench.md); checked with `git log -1 14252ffb` |
| A v0.2.2 arm can abort a timing window | v0.2.2 has no workaround for the DuckDB 2.0.1 fault that corrupted 5 of 200 control runs in Cut 42. The harness never retries, so one failed slot invalidates a window. Give both arms a DuckDB 2.0.0 library through `R_LIBS` for that window, or accept the risk knowingly. | [Baseline record, A1](baseline_and_pmwr.md#a1-release-source-installations-comparability) |
| Contradiction between accepted texts | Revision 35 keeps the peer clock and memory clauses unchanged and names PMwR 1.3-0. The bench design calls those clauses history, runs in a container without affinity, and pins and qualifies 1.3-1. | [Baseline record, B4](baseline_and_pmwr.md#b4-clocks-and-memory) |
| Resource risk | Each worker process starts DuckDB with 24 threads. A verified process floors near 1.1 GiB on the private store. Eight workers would ask for about 192 threads and 16 to 20 GiB (estimate) on a 63.7 GiB host that had 28 GiB free during this work. | [Campaign, section 2](campaign.md#2-campaigns) |
| A lesson for every timed cell | The first matched probe ran v0.2.2 with a strategy that could not read its features. It traded nothing and produced plausible timings. A zero-fill arm must fail the cell. | [Matrix, 4.1](measurement_matrix.md#41-parity-untimed-before-any-clock) |

## What is here

| File | Content |
| --- | --- |
| [obligations.md](obligations.md) | 32 rows: every remaining obligation, its source, evidence class, what is needed, and whether it is a release requirement |
| [evidence_bench.md](evidence_bench.md), [evidence_spikes.md](evidence_spikes.md) | Every relevant performance record, classified from still applicable to superseded, with the later change that touches it |
| [baseline_and_pmwr.md](baseline_and_pmwr.md) | v0.2.2 source and installations, the oracle, the pins, the private reference, intended differences since v0.2.2, walk-forward identity wording, the bench repository and PMwR |
| [measurement_matrix.md](measurement_matrix.md) | Which instrument may decide what; harness review; installations; every workload cell; reuse and invalidation; baseline observations against revalidation |
| [campaign.md](campaign.md) | Cells, processes, elapsed, memory, order, windows, interruption; necessary against conditional; the unnumbered implementation sequence |
| [m1_ws11b_dependencies.md](m1_ws11b_dependencies.md) | M1's lifecycle counts and cuts, destructive cases to avoid, WS11b's state, the dependency table, reserved identifiers |
| [c3_boundary_map.md](c3_boundary_map.md), [c3_historical_evidence.md](c3_historical_evidence.md) | How ten operations cross the boundary today; 24 earlier experiments reconciled |
| [C3 probe](../../spikes/persisted_data_placement/probe_findings.md) | Executed evidence, scripts and observations |
| C3 RFC: [seed v1](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_seed.md), [response](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_response.md) with its [probe](../../spikes/persisted_data_placement/response/probe_findings.md), [response review](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_response_review.md), [seed v2](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_seed_v2.md) | Stages 1 to 5. Seed v2 section 6 holds the nine maintainer questions with a recommendation and the strongest objection each |

The inventories were drafted by read-only sub-agents and checked by the
author against source where a conclusion rests on them. Each states what it
read in full and what it only searched.

## Evidence that can be reused

| Reusable as it stands | Reusable after a named check | Not reusable |
| --- | --- | --- |
| Cut 58 read-boundary counts (queries, proofs, decodes, rows): installed build with the same product files as the baseline | Verified-open component spikes at `5359b7d3` (recheck on the retained build) | Almost every fold, sweep, feature and persistence time taken before Cut 28, Cut 43, Cuts 54 to 57 or Cut 58 |
| The staged-copy referral (11.10% to 11.38%, above the line in every record since Cut 51) | Cut 56 installed ratios on two short grids | Cut 58 elapsed times (single observations under load) |
| M1's lifecycle counts, reproduced here on two other shapes | The v0.2.2 strategy body and work string of the Cut 28 protocol | The mori feasibility spike (object, fold and workload all changed) |
| The append-route cost and the chunked-fetch result (DuckDB client properties) | PMwR 1.3-1 peer timings (image, host and adapter unchanged) | Any v0.2.2 ratio before Cut 52 as a statement about the release |

## Principal risks, in order

Ranked by researcher impact, frequency, scaling, strength of evidence, risk
of exhaustion, correctness consequences and cost of a reliable answer.

| # | Risk | Why it ranks here | Uncertainty |
| --- | --- | --- | --- |
| 1 | Many short independent books are slow | The most frequent research loop: edit, run, inspect. Fixed cost per book, so it does not shrink with small data. Cheap to establish. | Size of the gap: 1.35 times in the container, about 2 times here for the run alone. Neither matched. |
| 2 | Parity cannot be shown | A release requirement with no working runner. Cost is ports and a difference list, not machine time. | What the maintainer accepts as "reproduce" for the dense oracle. |
| 3 | Worker memory and thread oversubscription | The only place a user can exhaust a machine by following the documented path. The referral line is crossed; the envelope is unmeasured. | Everything above two workers. Shared pages are invisible to the job counter. |
| 4 | Verified open on real data | Paid by every fresh process. Cut 57 closed by exception and the corrected build has no installed comparison. | 13 to 27 ms of unexplained same-build noise on small cells. |
| 5 | Read costs that grow with history | Listings replay whole ledgers per run; by-ID reads repeat a session's proofs; chunked fetch does not bound process memory. Grows with runs and with fills. | No ledgr reader measured on a large ledger. WS11b may change the readers. |
| 6 | Real-data grids | The cost of 1,000 candidates on full history is unknown and probably hours. | No timing of a real grid on the retained build exists. |
| 7 | The peer record | A release commitment that cannot be met as written. Not a performance risk. | Needs a ledgr-side amendment. |

## Findings that could lead to a change

None is proposed for v0.3.0 by this work. Each needs the matched record first.

| Workflow | Observed (current baseline, exploratory) | Cause and evidence | Smallest plausible remedy | Contract and identity | Reverify | In this release? |
| --- | --- | --- | --- | --- | --- | --- |
| Point-in-time universes with tied complete sets | Results depend on session collation | Locale `order()` on `set_id` in the provider and resolver; radix and byte order elsewhere. `tie.R` | Refuse tied complete sets at construction, or use byte order in the two calls | Changes which set wins only where runs refuse today | Membership tests under two collations; the SQL checker | Maintainer's call; correctness exception route |
| Short committed runs | 18 appends cost about 0.22 s of a 0.67 s run under instrumentation; cost does not follow rows | `dbAppendTable` is 7 ms per call for 1 to 10,000 rows; the qualified path adds two `DESCRIBE` queries. `append.R`, `probe.R` | Fewer appends, or a cheaper route inside the one append helper | The helper restores `.Random.seed` by contract; publication is atomic; no identity change | Every persistence and recovery test; H1 | Only if the matched record shows it is material |
| Fresh committed run | 18 marker reads, about 0.03 to 0.04 s; two diagnostic initializations | M1 trace, reproduced | None proposed. The contract rechecks on every entry. The adjacent hold and register pair is M1's only named candidate | Format gate contract | Interruption on both sides of each commit | Measurement target. Materiality not established |
| Every result read | A connection per public call, 26 to 40 ms under instrumentation | `probe.R` | None proposed | Connection ownership contract | - | No |
| Fills read | 16 statements and a temporary-table round trip for 121 fills | `probe.R`; [boundary map, section 8](c3_boundary_map.md#8-accounting-and-ledger-reconstruction-on-read) | Skip the temporary table when the result fits one batch | Order, fees, recording pulses, corruption refusals must hold | Fills parity on empty, one-batch and large reads | Experiment R7 first |
| Run listings | Whole event ledgers replayed for three numbers per run | [Boundary map, section 8](c3_boundary_map.md#8-accounting-and-ledger-reconstruction-on-read) | With WS11b's reader dispositions | Result contract | - | Experiment R6 first |
| Large reads | Chunked `dbFetch` gives no bound on process memory | `retrieval.R` | Bound by key range where a bound is claimed | - | A ledgr reader on a large ledger | Experiment M8 first |

## Dependencies

| Depends on | For |
| --- | --- |
| M1 Cuts 59 and 60 merged to release | The definition of "the retained product" |
| Cut 61 (accepted) | Repeated walk-forward, resume, reads on stopped runs. Until then disposable stores only |
| Cut 62 (accepted) | Candidate extraction, promotion and review timings; grids with failed interior levels refuse under revision 66 |
| Cuts 63 to 65 (reserved) | The final selection call; **Cut 64 changes the stored format and voids every persisted measurement before it** |
| WS11b | Which readers survive; a working private adapter on schema 136; an explanation of the changed snapshot hash |
| Product freeze | The one lake rebuild, the final record, the PMwR rows |
| The maintainer | The dispositions listed below; a machine window; each H1 attempt |

## Decisions asked of the maintainer

**Open as of 2026-12-29** (the list below it is the first report's; items 2
to 8 there were decided on 2026-12-29):

1. **C3:** accept the framing of the two agent-drafted briefs (synthesis and
   final review), and the synthesis as patched. (The Roaring setting was
   decided on 2026-12-29: the sole contracted exception.)
1a. **The membership RFC's response brief**, which the maintainer writes.
2. **Investigation A**, seven decisions (the tie rule is supported; the rest
   go through the RFC): tie semantics; attribution for
   equivalent declarations; when a future tie refuses; commit-time check
   alone or with a stored commitment; carrying the format change in Cut 64
   with WS126; old records; the route.
3. **Investigation B**, five decisions: session pin as the primary repair;
   the Roaring disposition again from B's side; scope of the statement
   rewrites; refusal on caller-supplied connections; the route.
4. **C3 Section 3.5** as revised, and Section 5a's two obligations.
5. **The PMwR amendment draft**, and whether to verify the 1.3-1
   qualification by rerunning the bench's untimed qualification.
6. **The proposed corrections** to the mislabelled timing record and the
   session-identity wording.
7. **The campaign, revision 2**: four sittings, 14.0 hours, what to drop first.

### First report (2026-12-28)

1. **The two correctness defects:** for tied membership declarations, a
   precedence rule or a refusal, an independent check of regenerated holds
   against the axis the strategy saw, and what happens to records already
   written; for caller settings, whether shared instances are supported.
   And who owns each fix.
2. **The dense oracle:** what "reproduce" means now that dense mode is
   removed and six differences are accepted.
3. **The short-run comparison:** Windows shared harness, as the plan says, or
   the bench container row. Not both pooled.
4. **The peer record:** authorize the ledgr-side amendment for PMwR 1.3-1,
   the container clocks and the memory method, or direct the bench back to
   the accepted clauses.
5. **The session-input wording** in the execution-identity contract.
6. **Real-data grid size:** a bound for the 1,000-candidate cell.
7. **The shared-memory arm:** whether a private development library may hold
   the package for a feasibility comparison, and whether eight workers is in
   scope on this host.
8. **A machine window:** about nine hours across three sittings, after M1
   and WS11b integrate.
9. **C3:** the nine questions in seed v2, section 6.
10. **The terminal release fixture:** route the removed-function calls to
    WS13 before the rehearsal.

## Environment of every experiment

| Item | Value |
| --- | --- |
| Host | Windows 11, i9-12900K, 24 logical processors, 63.7 GiB; Balanced plan, no affinity; three agents active |
| R and packages | R 4.6.1; DuckDB 2.0.1; DBI 1.3.0; collapse 2.1.9; ps 1.9.3 |
| Release build | `git archive 4bbd890d`, `R CMD INSTALL` into `ws3-ws9-env/lib-4bbd890d`, stamped `SOURCE_COMMIT.txt` |
| v0.2.2 build | `git archive v0.2.2` (`7539be45`), same route, `ws3-ws9-env/lib-v0.2.2` |
| Stores | Disposable, in each process's temporary folder |
| Scripts and observations | `dev/spikes/persisted_data_placement/`; every CSV row carries its build |
