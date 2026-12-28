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

## Assessment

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
   already run in DuckDB by focused decisions. The seed proposes five rules
   and no production placement change in v0.3.0.
6. **One correctness defect was found on the way** and reported at once.

## Escalated

| Item | What | Where |
| --- | --- | --- |
| Correctness defect | Two complete membership sets with equal clocks and caller-supplied IDs that sort differently by bytes and by locale: `ledgr_facts_resolve()` returns different members by session collation, a committed run refuses under an English collation, and a sweep returns different final equity (1,000,002.82 against 1,000,008.70) on one sealed snapshot. Present in v0.2.2 for the resolver. | [Probe findings, section 1](../../spikes/persisted_data_placement/probe_findings.md#1-a-determinism-defect-found-on-the-way); reproduce with `tie.R` |
| Baseline that cannot support a release claim as written | "Reproduce the dense oracle, recorded pin outcomes and v0.2.2 reference": none of the three runs on the current product today. | [Baseline record, A2 to A4](baseline_and_pmwr.md#a2-the-dense-oracle-cbf25359) |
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
| [C3 seed](../../../inst/design/rfc/rfc_persisted_data_execution_placement_v0_2_3_seed.md) and its successors | The RFC artifacts |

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

1. **The membership tie:** refuse tied complete sets, or order by bytes
   everywhere. And who owns the fix.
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
9. **C3:** the seven questions in the seed, after the response.

## Environment of every experiment

| Item | Value |
| --- | --- |
| Host | Windows 11, i9-12900K, 24 logical processors, 63.7 GiB; Balanced plan, no affinity; three agents active |
| R and packages | R 4.6.1; DuckDB 2.0.1; DBI 1.3.0; collapse 2.1.9; ps 1.9.3 |
| Release build | `git archive 4bbd890d`, `R CMD INSTALL` into `ws3-ws9-env/lib-4bbd890d`, stamped `SOURCE_COMMIT.txt` |
| v0.2.2 build | `git archive v0.2.2` (`7539be45`), same route, `ws3-ws9-env/lib-v0.2.2` |
| Stores | Disposable, in each process's temporary folder |
| Scripts and observations | `dev/spikes/persisted_data_placement/`; every CSV row carries its build |
