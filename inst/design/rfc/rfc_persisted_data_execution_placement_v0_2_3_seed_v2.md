# Where work on persisted data runs: R, DuckDB and the boundary between them

RFC stage 5 · Seed v2 by Claude (Fable 5.2) · 2026-12-28 · v0.3.0, retained
v0.2.3 packet. Source `release/v0.3.0` at `4bbd890d`; the tip `4168ab82`
changes design text only. **Proposal only.** Applies the
[Type 2 response](rfc_persisted_data_execution_placement_v0_2_3_response.md)
(Codex, REVISE_SEED, F1 to F8) as disposed in the
[response review](rfc_persisted_data_execution_placement_v0_2_3_response_review.md).
[Seed v1](rfc_persisted_data_execution_placement_v0_2_3_seed.md) is history.
**Revision note, 2026-12-29:** after Stage 6, Section 3.5 was replaced and
Section 5a added, in place, to resolve the question this file itself raised
(Q7) through the focused Type 2 review the maintainer required. Nothing else
changed. The one decision Section 5a raised was answered by the maintainer
on 2026-12-29 (second round of the decisions record); the note there is
updated to say so (final review FR6). The
[synthesis](rfc_persisted_data_execution_placement_v0_2_3_synthesis.md) by a
different author follows this seed. No production change, ticket, gate or
migration follows from this seed. Answers the due
[C3 entry](README.md#persisted-data-execution-placement).

Evidence: the [seed probe](../../../dev/spikes/persisted_data_placement/probe_findings.md)
and the [response probe](../../../dev/spikes/persisted_data_placement/response/probe_findings.md),
both executed on installed builds; the [boundary map](../../../dev/audit/ws3_ws9/c3_boundary_map.md);
the [reconciliation of earlier experiments](../../../dev/audit/ws3_ws9/c3_historical_evidence.md).
All timings are from the current baseline, exploratory, and need
revalidation on the retained product after M1 integrates.

## 1. The question

The C3 entry asks for criteria before work moves into DuckDB. Hashing, fact
identity and trace validation already moved, each by a focused decision with
independent pins. So the useful question is what made a move safe, what made
one unsafe, and how a contributor finds out before adoption.

The cycle found the answer the hard way. A defect in today's product
survived the existing controls, and the first seed misread it.

## 2. What the evidence shows

**Two correctness findings, both reproduced twice, both outside this RFC's
remedy.**

- *A read that produces evidence validated itself.* Clean holds are not
  stored. The reader regenerates them in SQL from its own resolution of the
  universe, and the same SQL validates the trace. With two tied complete
  membership sets of equal width, the fold (locale order) gave the strategy
  BBB nine times and the committed record shows nine decisions on AAA at
  AAA's prices. No refusal. With sets of different width the run refuses
  instead, and a sweep returns different equity by locale.
- *A read inherited the caller's settings.* On a shared instance,
  `default_order = 'DESC'` reversed the default universe and the returns
  series, changing a return and the drawdown. `default_collation = 'nocase'`
  matched two run IDs and refused a valid handle.

Neither needed a tie in prices, a float sum or a large table. Both are
ordinary ordering and equality reads.

**Cost follows crossings and route on small work, and what crosses on large
work.**

- One committed 12 x 90 run makes 18 appends, 18 marker reads and about 65
  other statements around roughly 0.07 s of R work inside its transactions.
  The append call costs 7 ms for 1 or 10,000 rows. These are leads: the
  append timing covers the call on a toy table and shows no net saving for a
  durable publication.
- A fetched result is held whole before the first chunk is returned. Chunk
  size bounds the returned chunk and nothing else. Observed process peaks
  rose from about 225 to 517 MiB between 0.5 and 2 million bar-shaped rows.
  No slope or causal split is claimed, and no ledgr reader was measured.
- One in-engine statement once set a 5.6 GiB run peak. Its repair changed
  the representation and the query together, so it does not isolate
  placement.

**R and DuckDB differ on ordinary questions.** Text order (locale against
bytes), tied-row order across threads, the bits of an unordered parallel
sum, and the bits of an *ordered* sum (SQL matches a plain loop, R's `sum()`
does not), NaN as value or as missing, decimal literals. All silent.

**Earlier records, corrected.**

| Record | Reading |
| --- | --- |
| Rule-3 retrieval memory, "about 125 MB per million bars" | Belongs to a retired path. Keep as a warning that a fetched relation is held whole. |
| Membership pruning in SQL | Failed exactness on a tie. The corrected baseline did run (eight exact cases, 1.64 and 1.61 times at 300k). The rerun after the verification work is outstanding. |
| Fact-integrity verification, 5.28 times | A win on repeated inputs and a loss on low repetition, inside R. The serializer has since changed. |
| In-engine hashing | Conformed to independent pins within each rule version. Each new rule changed the root by design and by version. Cut 57's corrected build has no full installed comparison. |

## 3. Proposal: four questions, asked together

Apply all four to new code, to a rewrite and to a change of transfer route.
They are not a ladder. Stopping at the first one that seems to settle a case
is how a "mechanical" sort skips its parity check.

### 3.1 What can change?

Trace one public call from source admission through the last dependent
read. Include omitted rows, side effects and failures.

- If precedence, authority, identity, public semantics or the evidence
  boundary needs deciding, stop for the owning RFC.
- Route a defect in supported use at once. Incorrect implementations are not
  ranked by speed.
- State a disposition for each identity the change can reach: fact,
  snapshot, configuration, candidate, stored evidence. An optimization
  preserves them exactly. An intended change goes through its owning RFC, a
  version change and refusal of incompatible stores. No old reader.

### 3.2 Where should it run?

- Default to the existing owner. Causal state, strategy callbacks,
  accounting and economic decisions stay in the shared fold. Nothing runs in
  SQL per pulse or per fill.
- Prefer set operations near persisted data when they demonstrably reduce
  work or transfer. Prefer R for data already admitted there.
- **A projection, ordering or predicate that determines a winner, hides
  invalid data or reconstructs evidence is not mechanics.** It inherits the
  full rule. Pruning needs a stated reason why each discarded class cannot
  affect any requested cutoff, supporting ID, order or refusal.
- One specification and one canonical R oracle may govern several physical
  plans. Require one answer per input, an independent check and no second
  fold. Reject duplication that is not proved equal.

### 3.3 How would disagreement surface?

Every item that applies must hold.

1. **Stated order and equality.** Each statement pins direction, null
   placement and tie keys, and compares identifiers as unsigned UTF-8 bytes
   for ordering, equality, joins, grouping and partitions. R uses radix.
   Locale `order()`, `sort()` and `split()` never decide a result. Explicit
   request order, declared universe order and economic priority are kept.
2. **Caller settings.** A read gives the same answer under any caller
   setting, or the entry refuses an unsupported setting with a classed
   condition before any effect. ledgr changes no caller setting.
3. **No incidental order.** No result depends on row order without
   `ORDER BY`, on thread count or on tied rows.
4. **Arithmetic.** A reduction placed in SQL matches its exact oracle. A
   fixed order is not enough. A tolerance exists only where the owning
   contract defines it, its inputs and the decision at the boundary, with
   both sides tested and the same classification under supported plans.
5. **Values at the crossing.** Types, precision, missing, NaN, infinities
   and signed zero are specified where they cross and tested both ways.
6. **Independent reference.** Compare exact typed results, sequence,
   evidence, identities and refusal effects with a reference that does not
   share the code under test, at every affected public boundary: run against
   sweep, live against reopened, full against filtered read. Include
   equal-width substitutions. A check that shares the producer's query proves
   nothing about the producer.
7. **Side effects of the route.** RNG state including its absence,
   transaction extent, first error, rollback, cleanup, checkpoint,
   fresh-connection visibility, read-only inspection, source and run
   catalogue qualification, and snapshot proof ahead of dependent values.
8. **Failures.** SQL returns data and R raises classed refusals. Unrelated
   driver errors propagate. Exercise failed writes and compound faults in
   refusal order; isolated faults do not show which refusal wins.
9. **Versions and perturbation.** Changed SQL semantics are checked on the
   DuckDB floor and the current release, with the relevant settings and
   data perturbed, invalid cases included.
10. **Gut.** For a disputed detector, remove the risky step in scratch and
    show the check fails.

A mismatch blocks adoption. Never route around it.

**Failure action.** No retry after disagreement, failed proof, corruption or
a partial write. Where engine-specific behaviour is essential, name the
detector, its scope and the refusal that precedes reliance. A detector
certifies what it tests, not every query or setting. Choosing among
preselected equivalent plans before any error is not a fallback.

### 3.4 What improves?

For an optimization, require a material benefit over the installed baseline
**on the affected workflow**. Compare the cheapest credible alternative or
say why it is excluded. Use the shared paired harness with its noise
estimate, matched outputs, cold and verified warm clocks where they apply,
tiny overhead and realistic scale, time and process peak. Add one and
default threads where a plan can change, and concurrency where workers take
part. Keep every H1 and release gate. Bring losses to the maintainer. With
inconclusive evidence, leave the code alone.

A correctness move does not wait for a timing record.

### 3.5 Reuse of a proof *(revised 2026-12-29 after the focused review)*

The first wording (one operation, one connection, prove again at every
entry) was challenged in the [focused Type 2 review](rfc_persisted_data_execution_placement_v0_2_3_seed_v2_review.md)
and found both too permissive and too restrictive
([dispositions](rfc_persisted_data_execution_placement_v0_2_3_seed_v2_review_dispositions.md)).
One operation on one connection inside one transaction still returned
another book's rows when a setting changed between two statements. And a
literal "prove again" would have revoked two contracted longer-lived proofs:
the process-local snapshot proof and the per-handle validation of the stored
trace. The reviewer's replacement is adopted as written:

> One operation is a caller request and its private continuations through
> cleanup. Each independent entry owns its contracted admissions and refusals.
> Retain explicitly contracted proof lifetimes, eligibility checks,
> invalidation and forced verification. For any new reuse, pass validated
> inputs privately within one operation, only for the same property, exact
> subject, ordered scope and rule, while every dependency remains stable
> through use. For live store evidence require the same admitted connection,
> qualified binding and consistent view. Show why relevant writes or changes
> in visibility, settings or interpretation cannot affect the result.
>
> At a new entry or reentry, callback return, writable gap, transaction or
> connection change, attachment change, failure or recovery, discard affected
> local authority and meet the receiving boundary's checks before reliance.
> Preserve independent extraction, promotion, terminal admission and
> publication checks. Share immutable values and derivation code without
> transferring authority. If stability is unproved, retain the checks and
> refuse where consistency cannot be established. A failed proof ends the
> attempt under its own refusal rule. No retry by another route. Apply
> §3.4 to savings.

Read with it:

- A "writable gap" is any opportunity for a relevant input or its
  interpretation to change through any connection, not only a write by
  ledgr. A consistent read view protects the rows it covers. It does not
  freeze settings.
- A handle, a successful detector or an earlier returned result confers no
  authority by itself. A proof of one property never stands in for another:
  a format marker proves no content, a header proves no market rows,
  membership checks for review do not imply promotion's pair and draw checks.
- Eighteen marker reads establish no saving. The adjacent hold and register
  pair is a measurement lead only; if registration independently accepts a
  connection it still owes the gate.
- Cut 62: pass the validated mask and original coordinates explicitly with
  the exact ordered view to a private consumer; a direct request validates
  independently; extraction and promotion each check again, also on an equal
  retry. Cut 61: one status lookup routes, terminal admission still runs;
  calendar derivation is shared code after each caller proves its own source.

## 4. Applying it to today's code

| Operation | Reading under section 3 | Route |
| --- | --- | --- |
| Hold regeneration and trace validation from one SQL axis | Fails 3.3.6: producer and check share a query | **Correctness finding.** Maintainer routes. The response prefers refusing ambiguous competing complete declarations until a precedence rule is chosen, sharing the resolved rank across consumers, and an independent comparison to the invoked axis. |
| Membership tie-break by locale in two R sites | Fails 3.3.1 | Same route. |
| Reads that inherit `default_order` and `default_collation` | Fails 3.3.1 and 3.3.2 | **Correctness finding** for shared instances. Maintainer decides whether such instances are supported and how unsupported settings refuse. |
| Snapshot hashing in DuckDB | Passes: independent grammar and pins, named detector | Keep. WS3 and WS9a still owe the realistic verified-open comparison. |
| Drawdown and total return in R and two SQL forms | 3.2: duplication not proved equal; reachable through the ordering finding | Parity review. No rewrite forced. |
| Run comparison requests fill statistics twice; listings subset per run | 3.4 lead | Inspect the duplication first. Count closes by accounting semantics, not fills. |
| Seal reads validated fact tables again for counts | 3.4 lead | Compare reusing validated counts with another full read. |
| 18 appends, 18 marker reads, two diagnostic initializations | 3.5 and 3.4 | Measurement targets on the retained product. Materiality not established. |
| Fills through a temporary table; a connection per public call | 3.4 lead | WS3 short-run profile. |
| "Chunk-bounded" reads | Assumption unproved for memory | Measure an actual reader before claiming a bound. |

## 5. Recommendation for v0.3.0

1. Accept section 3 as the placement criteria and close C3 on it.
2. Make no production placement change in v0.3.0 from this RFC. No migration
   is authorized or proposed.
3. Route the two correctness findings now, on their own path. They do not
   depend on accepting this RFC.
4. Let WS3 and WS9 measure the leads in section 4 on the retained product.
   Each returns as an unnumbered proposal or a recorded decision to keep
   the code.

## 5a. Release obligations that outlive this RFC *(added 2026-12-29)*

C3 design closure closes neither defect and is no evidence that the
affected paths meet section 3. Each row is to be linked in the RFC pipeline
and `decisions.md` as an open obligation at acceptance, with its trigger
**before the v0.3.0 product, identity and format freeze**, and in
`tickets.yml` once a workstream receives it. A timing result, M1
coordination or C3 acceptance closes neither.

| Obligation and owner | Receiving route | Minimum evidence of closure |
| --- | --- | --- |
| A. Membership precedence and committed decision evidence. WS3/WS9 preparation agent. | [Investigation A](../../../dev/audit/ws3_ws9/correctness_a_membership.md), then the route the maintainer chooses there (a focused RFC or a reviewed cut). Any format change coordinated with WS126. | Renaming IDs cannot choose authority. Temporal controls unchanged. Strategy inputs compared with persisted decisions (IDs, order, sequence, prices) on live, reopened, full and filtered reads. Equal-width substitution, unequal widths, run and sweep outcomes, and a fault that breaks correspondence under deterministic order. Installed baseline failure and corrected integrated-build evidence. Independent Type 1 acceptance linked to the finding. |
| B. Shared DuckDB settings. WS3/WS9 preparation agent. | [Investigation B](../../../dev/audit/ws3_ws9/correctness_b_shared_settings.md), then a reviewed cut on its decisions. | Unchanged answers and unchanged caller state, or refusal with no effects, under `DESC`, `nocase`, case-distinct keys, a change between statements, owned and caller-supplied connections, warm and cold reads, joins, windows and affected writes, on the DuckDB floor and the current release. Same acceptance requirements as A. |

One decision was open when this section was written and blocked synthesis:
ledgr itself adds Roaring to an instance-wide setting on every store open
and does not restore it (the contracted Cut 42 safeguard), while Stage 6
says never alter a caller's settings. **Answered on 2026-12-29:** the
maintainer accepted the safeguard "as the sole explicit, contracted
exception", with its existing scope, other exclusions, failure behaviour,
disclosure and retirement trigger, and no broader permission
([decisions record, second round](rfc_persisted_data_execution_placement_v0_2_3_maintainer_decisions.md)).

## 6. Questions for the maintainer *(answered at Stage 6)*

Answered in the [decisions record](rfc_persisted_data_execution_placement_v0_2_3_maintainer_decisions.md);
kept here as asked. Each has the author's recommendation and the strongest
objection to it.

| # | Question | Recommendation | Strongest objection |
| --- | --- | --- | --- |
| 1 | Are the four questions of section 3 the binding placement criteria? | Yes. | Focused RFCs with independent pins already qualified three moves. A standing procedure risks a second governance layer. Reply: the defect survived exactly those controls. |
| 2 | Must a check be independent of the producer it checks (3.3.6)? | Yes, at each affected public boundary. | Independent references cost code and time; the validator was built in SQL to avoid building the trace in R. Reply: the same-query check accepted a false record. |
| 3 | Is byte order with stated direction the only order and equality for identifiers (3.3.1), and do reads refuse or ignore caller settings (3.3.2)? | Byte order, yes. Prefer invariant statements; refuse only what cannot be made invariant. | Shared caller instances may be rare enough to exclude instead. That is a product choice; if excluded, the entry must refuse them. |
| 4 | May a SQL reduction enter identity, economics or an equality check only when it matches its exact oracle (3.3.4)? | Yes. Tolerances only by the owning contract. | It rules out some cheap in-engine aggregates. Reply: the anchor check already has a contract-defined bound and keeps it. |
| 5 | Is the failure action right: no retry after disagreement, named detectors with scope, preselected plans allowed? | Yes. | "No fallback" could be read to forbid legitimate plan selection. The wording above separates the two. |
| 6 | Is the evidence in 3.4 proportionate? | Yes. | It leaves "material" to judgement. Rule 16 already does. |
| 7 | Does 3.5 stand, unreviewed as it is, or should it get its own response? | Stand; it adds no permission. | It was not challenged. A short second response would cost little. |
| 8 | Does v0.3.0 close C3 with criteria, two routed defects and no placement change? | Yes. | Closing criteria while two defects in the same area are open may look premature. Reply: the criteria are what name them. |
| 9 | Where do accepted rules live? | Binding guarantees in the relevant contract groups when shipped; worked examples in the optimization manual; the decision in the synthesis. | Spreading rules over three places invites drift. |

## 7. Not decided here

- The remedy and precedence rule for tied membership declarations, and what
  happens to records already written under the ambiguity.
- Whether shared caller instances are a supported workflow.
- Any reader retirement or API change (WS11b).
- Worker transport and shared memory (WS9b).
- A feature store, point-in-time fundamentals or external regressors.
- Whether DuckDB's sort-key encoder remains the identity dependency before a
  CRAN release.

## 8. Changes from v1

| v1 | v2 | Finding |
| --- | --- | --- |
| Five ordered rules, stop at the first | Four questions asked together | Response introduction |
| SQL membership in the validator is a checker; keep | It also produces the holds a reader sees; correctness finding | F1 |
| "Four orderings" of one tie | Two R sites by locale, admission by radix, SQL by default; no fourth winner | F1 |
| Total order on a declared key | Stated direction, null placement, tie keys, byte equality everywhere; caller settings invariant or refused | F2 |
| Mechanics may run where the data is | A predicate or order that decides a winner inherits the full rule | F3 |
| Ordered sum or stated tolerance | Exact oracle; tolerance only by the owning contract | F4 |
| "Each move kept exact identity" | Conformance within a version; a disposition per identity | F5 |
| No runtime fallback | No retry after disagreement; named detectors; preselected plans allowed | F5 |
| Same-side route changes need only ordinary evidence | Route changes preserve the listed side effects | F6 |
| Chunking bounds the R heap; reduction halves growth | Chunking bounds the returned chunk; peaks kept as warnings only | F7 |
| Both ends, one thread and workers for every move | Evidence matched to the affected workflow | F8 |
| - | Reuse of a proof inside one operation | Maintainer note, unreviewed |
