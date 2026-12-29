# Persisted-data execution placement in R and DuckDB · Synthesis

RFC Stage 7 · Decision synthesis · Codex · [C3](README.md#persisted-data-execution-placement),
v0.3.0, retained v0.2.3 packet.

**Revision note · [Final review of 2026-12-29](rfc_persisted_data_execution_placement_v0_2_3_final_review.md).**
Patched FR1–FR5 in place.

**Accepted by the maintainer on 2026-12-29 (Stage 9).** The maintainer confirmed
the framing of both agent-drafted briefs ([synthesis brief](rfc_persisted_data_execution_placement_v0_2_3_synthesis_brief.md),
[final-review brief](rfc_persisted_data_execution_placement_v0_2_3_final_review_brief.md), local paths redacted),
accepted the clean-context final review as an independent invocation and accepted
this synthesis with its applied corrections. The provisional note below is historical.
Acceptance authorizes no production placement migration, governance machinery or
release gate. Obligations A and B remain separate pre-freeze blockers.

**Provisional.** The maintainer authorized independent synthesis on
2026-12-29 and supplied no brief text. Claude, the seed author, drafted
the synthesis brief (kept outside the repository).
Under [Briefs](../rfc_cycle.md#briefs) this synthesis
remains provisional until the maintainer rereads brief and synthesis
together and accepts the framing. Independent Type 1 final verification
precedes acceptance and routing.

Claude wrote [seed v1](rfc_persisted_data_execution_placement_v0_2_3_seed.md),
the [response review](rfc_persisted_data_execution_placement_v0_2_3_response_review.md),
[seed v2](rfc_persisted_data_execution_placement_v0_2_3_seed_v2.md) and the
[focused dispositions](rfc_persisted_data_execution_placement_v0_2_3_seed_v2_review_dispositions.md).
Codex wrote both independent Type 2 challenges, the
[response](rfc_persisted_data_execution_placement_v0_2_3_response.md) and
[focused review](rfc_persisted_data_execution_placement_v0_2_3_seed_v2_review.md).
Both rounds of [maintainer decisions](rfc_persisted_data_execution_placement_v0_2_3_maintainer_decisions.md)
govern. I accept both disposition records, including revised Sections 3.5
and 5a of seed v2. I checked the cited R source against the recorded
[seed](../../../dev/spikes/persisted_data_placement/probe_findings.md),
[response](../../../dev/spikes/persisted_data_placement/response/probe_findings.md)
and [focused](../../../dev/spikes/persisted_data_placement/review_3_5/probe_findings.md)
experiments without rerunning them. Product examples use installed
`4bbd890d` on Windows, R 4.6.1 and DuckDB 2.0.1.

## 1. Decision for v0.3.0 · Q1, Q8

Keep one economic fold. R and DuckDB may share the work, but every
qualified plan must give the same answer for the same inputs. Apply
**all four questions** together to new work, rewrites and transfer changes
even within one engine. Scale evidence to risk in existing reviews.

Acceptance and traceable routing can close C3. **Both Section 6 defects
still block the freeze.** C3 certifies no existing path, authorizes no
production work, migration, redesign or new execution path, and adds no
governance system, review ceremony or release gate.

## 2. Placement decisions

### 2.1 What can change?

Trace the public request from admission through the last dependent read,
including omitted evidence, effects and failures. Route supported defects
immediately. A choice of precedence, authority, public semantics, identity
or evidence boundary belongs to its owning RFC.

Account for every affected identity (fact, snapshot, configuration,
candidate, run, stored evidence). Optimizations preserve each exactly.
Version intentional changes, bump affected store bindings and refuse
incompatible stores with a classed condition. No migration or legacy reader.
[Rule 6](../contracts.md#contract-snapshot-identity-and-verification)
retained bar bytes while deliberately changing the root.

### 2.2 Where should it run?

Keep the existing owner by default. Contracts and specifications define
meaning. Canonical R is the executable oracle regardless of runtime plan.
`ledgr_run()` and `ledgr_sweep()` share the
[fold](../contracts.md#contract-execution-fold-core) for causal state,
callbacks, targets, risk, fills and accounting (`R/backtest-runner.R:695–696`,
`R/sweep.R:1805–1811`, `R/fold-engine.R:190–192`). Keep SQL out of each
pulse and fill. Preserve [one terminal event transfer](../contracts.md#contract-execution-event-staging)
in bounded batches.

Prefer R for inputs already admitted there. Prefer set operations near
persisted data when they demonstrably reduce work or transfer. DuckDB can
filter, project, group, check integrity and compute specified encodings.
Rule 6 uses SQL block digests and R root assembly
(`R/snapshot-hash-sql.R:289–311`, `R/snapshots-hash.R:57–73`). Even
in-memory fact IDs use a private DuckDB connection
(`R/snapshot-native.R:5–19,116–128`).

A filter, rank or projection that chooses a winner, hides invalid data or
reconstructs evidence inherits the full rule.
Show why each discarded class cannot affect the answer, support IDs, order
or refusals at **any** requested effective and knowledge cutoff. A complete
set can turn omission into a negative (`R/availability-provider.R:73–85,124–150`).
A suffix sufficient for one inspection can lose earlier pulses. Prefer a
proven superset for the canonical resolver when cheaper.

### 2.3 How would disagreement surface? · Q2–Q5

**Independent evidence.** A producer cannot verify its own semantics by
repeating its computation. Qualify each affected public boundary against
an independent executable reference. At runtime validate persisted and
external inputs. Wherever research evidence could silently diverge from
execution, independently check reconstructed evidence against the economic
state presented to the strategy. Reuse integrity proofs only under
Section 3. This requires neither strategy replay nor duplicating every read.

**Membership shows why.** Admission sorts headers by radix. Inspection and
fold preparation re-sort tied IDs by locale (`R/availability-facts.R:1172–1189`,
`R/availability-provider.R:75–85`, `R/availability-provider-prepared.R:54–71`).
The pulse header counts cells and holds without naming omitted instruments
(`R/fold-loop.R:431–460,905–921`, `R/db-schema-current.R:483–490`).
Validation checks placement and counts eligible closes using the same
`ledgr_diagnostic_axis_cte()` that supplies membership for decoding omitted
holds (`R/diagnostic-decoder.R:227–244,470–498,634–675`).

[Unequal widths](../../../dev/spikes/persisted_data_placement/observations/tie_4bbd890d.csv)
exposed a committed refusal and locale-dependent sweep equity.
[Equal widths](../../../dev/spikes/persisted_data_placement/response/holds-4bbd890d.csv)
let nine BBB calls become nine AAA decisions without refusal. At sequence
2, BBB closed at 54.3803234. The record showed AAA at 48.2704294. Matching
roots, counts, equity or resolver outputs cannot prove what the strategy
saw. Bind the ordered axis at commit and on read, omitted cells included.

**Order and equality.** Use unsigned UTF-8 bytes for stable ID ordering
and equality, radix order in R. Preserve explicit request order, declared
universe order, economic priority and domain precedence. Byte order cannot
choose a vendor. Specify direction, null placement and complete tie keys.
No result may depend on incidental order, locale or thread count.

Support shared instances. Make relevant statements invariant to caller
settings through use, including predicates, joins, grouping, distinctness,
ranges, partitions, windows and writes. Refuse unsupported configurations
with a classed condition before effects. Never alter caller settings,
even temporarily, with one contracted exception.

**Cut 42.** Every `ledgr_store_open()` adds Roaring to disabled compression
methods before creation or validation, preserving other exclusions.
Fail the open if this fails. Disclose that the setting affects all joined
callers and is not restored at close. It covers subsequent compression
on that instance only (`R/store-gate.R:240–266`).
Retire when the DESCRIPTION DuckDB floor reaches a release fixing the fault
([connections](../contracts.md#contract-persistence-connections),
[macro plan](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws17-stored-diagnostic-trace-redesign-maintainer-2026-12-12)).

**Values.** Specify and test both directions for types, precision, clocks,
NA, NULL, NaN, infinities and signed zero where applicable. Require exact
reference reductions for identity, economics, evidence, selection and
equality. Ordered SQL differed from R `sum()` on
[four of nine prefixes](../../../dev/spikes/persisted_data_placement/response/prefix-4bbd890d.csv).
Only the owning contract can grant tolerance. Keep its input domain and
identical classification at and around the boundary under every supported
plan. The anchor consistency bound (`R/diagnostic-decoder.R:449–468`)
grants no latitude in recorded anchors.

**Parity.** Compare exact typed results, sequences, evidence, identities,
refusals and effects across affected boundaries (run/sweep, live/reopen,
full/filtered). For changed SQL semantics perturb inputs, settings and plans
on the DuckDB floor and current release. Include invalid inputs, failed writes and
compound faults in refusal order. For disputed detectors introduce the
fault in scratch and show detection.

Preserve draws, caller RNG state including absence, transaction extent,
first error, rollback, cleanup, checkpoint and fresh-connection visibility
(`R/rng.R:225–242`, `R/output-handler.R:75–93`). Return validation data
to R for classed refusals. Propagate unrelated driver errors.

**Fail closed.** Disagreement blocks adoption. Never retry through another
implementation after disagreement, failed proof, corruption, partial write
or unexpected engine failure compromising the operation. Preselection among
independently qualified equivalent plans is allowed. For essential engine
behavior name the detector, scope, limits and refusal before reliance.
The generation-scoped encoding witness raises
`ledgr_snapshot_hash_engine_incompatible` on byte or digest drift. It
checks those pins alone, leaving snapshot integrity, other queries and
general engine compatibility unproved
(`R/snapshot-hash-sql.R:150–183,458–477`).

### 2.4 What improves? · Q6

Adopt an optimization only for material benefit on the affected installed
workflow. Compare the retained baseline and cheapest credible alternative
or explain the latter's exclusion. Use the [shared paired harness](../../../dev/bench/timing/),
matched workloads, economic parity, noise assessment, time and process
peak. Distinguish tiny and realistic sizes, cold and verified warm work,
one and default threads for sensitive plans, parent and worker peaks where
concurrent. Keep H1 and all [release gates](../contracts.md#contract-verification-release-gates).
Refer losses to the maintainer. If inconclusive, keep the implementation.
Correctness repairs require no speed gain.

## 3. Proof reuse · Q7

One operation spans one caller request and its private continuations through
cleanup. Each independent entry owns its admissions and refusals. Gate
every open, acceptance, borrow and attachment against the actual qualified
catalogue. Preserve split run/source bindings, read-only inspection and
release of owned resources only (`R/store-gate.R:129–201`,
`R/snapshot-source.R:161–207`). A format check proves no content.
A handle, a successful detector or an earlier returned result confers no
authority by itself. Membership checks for review do not imply promotion's
pair and draw checks.

For **new reuse**, pass validated inputs privately within that operation
only for the same property, exact subject, ordered scope and rule. Establish
stability of every dependency through use. Live evidence requires the same
admitted connection, qualified binding and consistent view. Show why
relevant writes or changes in visibility, settings or interpretation
through any connection cannot affect the result.

Discard affected local authority on new entry or reentry, callback return,
transaction, connection or attachment change, failure or recovery. Any
opportunity to change inputs or their interpretation through any connection
counts as a writable gap and has the same effect. Meet the receiving
checks before reliance.
Share immutable inputs and derivation code without transferring authority.
If stability is unproved, retain checks and refuse where consistency cannot
be established. Failed proof ends the attempt. Section 2.4 governs savings.

Keep existing contracted lifetimes without extending them by analogy.

- [Snapshot proof](../contracts.md#contract-snapshot-identity-and-verification)
  is process-local after committed seal or full verification. Recheck actual
  source, ID, SEALED header, rule, root and applicable expected root before
  reuse. No unresolved or memory-store hits. Keep failure invalidation,
  forced verification and proof before dependent values. Metadata and local
  results retain their own checks (`R/snapshots-seal.R:208–216`,
  `R/snapshot-verification.R:3–42,119–166`, `R/snapshots-list.R:197–205`).
- [Whole-trace validation](../contracts.md#contract-result-read-surfaces)
  can use a valid per-handle persisted-state proof. Coverage and summary
  are rechecked. Explicit transactions prevent hits. The comparison omits
  query settings (`R/diagnostic-decoder.R:94–126,553–615`).
  [Warm and cold](../../../dev/spikes/persisted_data_placement/review_3_5/diagnostics.csv)
  reads both showed BBB for nine AAA calls under `nocase`. Revalidating
  more often cannot establish the missing correspondence.

Preserve [M1](rfc_persisted_data_execution_placement_v0_2_3_seed_v2_review.md)
responsibilities. In Cut 61 one lookup routes, terminal admission remains
independent and calendar derivation follows each caller's source proof.
Recovery rechecks inside the publication transaction and forces verification
(`R/public-api.R:220–236`, `R/derived-state.R:22–33`). In Cut 62 pass the
validated mask and original coordinates privately with the exact ordered
view. Direct requests validate independently. Extraction and promotion
each check again even on equal retries.

## 4. Rejected alternatives

- **First matching rule or focused reviews alone.** The seed and earlier
  controls missed a producer inside a check. Exempting transfer changes
  risks altering draws or durability.
- **One engine or one physical plan.** Rule 6 shows how independent pins
  can govern several plans. Unproved duplication and fallback after
  disagreement would let the implementation decide meaning.
- **One transaction as proof.** [Changing collation between statements](../../../dev/spikes/persisted_data_placement/review_3_5/transaction.csv)
  returned 18 rows labelled `Alpha`, nine from `alpha`, on one borrowed
  connection in one transaction. Admission and retrieval compare the key
  separately and the result repeats the requested label
  (`R/backtest-handle.R:215–219`, `R/snapshot-source.R:138–143`,
  `R/backtest-results.R:1–12,1472–1482,1513–1517`). This was a forced
  schedule, with no estimate of incidence.
- **Universal benchmarks or migration on proxy measurements.** Test the
  affected workflow. [18 appends and 18 marker reads](../../../dev/spikes/persisted_data_placement/observations/summary_database_time.csv)
  in a short run establish no saving. Only a private continuation of one
  checked acquisition could avoid repeating its gate (`R/snapshot.R:54–74,110–124`).
  [Append timings](../../../dev/spikes/persisted_data_placement/append.R) excluded commit.
  A [10,000-row fetch](../../../dev/spikes/persisted_data_placement/response/fetch-4bbd890d.csv)
  retained the full 180,000-row R frame. The [reduction](../../../dev/spikes/persisted_data_placement/retrieval.R)
  did different work. Neither chunk size nor the retired [rule-3 estimate](../../../dev/bench/v0_2_2_snapshot_hash_rule3/evidence/ldg3019/summary.md)
  bounds reader memory.

## 5. Contracts to amend on implementation · Q9

C3 changes no shipped contract, version or identity. Keep rationale here,
examples in the [optimization](../manual/optimization_coding_style.qmd)
and [benchmark](../manual/benchmark_methodology.qmd) manuals, and shipped
guarantees in their existing groups.

- A owns [facts](../contracts.md#contract-snapshot-point-in-time-facts),
  [provider order](../contracts.md#contract-availability-provider-and-timing),
  [inspection](../contracts.md#contract-availability-fact-inspection),
  [fold evidence](../contracts.md#contract-persistence-fold-evidence) and
  [result reads](../contracts.md#contract-result-read-surfaces). Coordinate
  any [format](../contracts.md#contract-persistence-current-format) change
  and fingerprint with WS126.
- B owns [connections](../contracts.md#contract-persistence-connections)
  and [store admission](../contracts.md#contract-verification-store-and-codebase-gates).
  Carry through affected reads, [metrics](../contracts.md#contract-result-standard-metrics)
  and [reconstruction](../contracts.md#contract-result-reconstruction).

## 6. Separate release obligations and routes

Both findings block the **v0.3.0 product, identity and format freeze** independently
of C3, M1 and timings. The WS3/WS9 preparation agent owns both technical
investigations. The WS11b release lead owns integration, scheduling and
coordination. Each needs its own implementation proposal and independent verification.
Link the installed baseline failure, corrected integrated-build evidence,
identity and refusal decisions, affected checks rerun and independent
Type 1 acceptance to each finding. Repeat the warm/cold diagnostic case
across both repairs. Escalate unresolved issues to the maintainer.

### A. Membership authority and committed decisions

[Investigation A](../../../dev/audit/ws3_ws9/correctness_a_membership.md)
feeds the authorized focused Type 2 RFC. Coordinate format implications
with WS126 immediately. Preserve temporal precedence. Follow the supported
order-independent rule of refusing ambiguity when permuting tied declarations
can change membership. Renaming IDs must never choose authority. Resolve
equivalent attribution, complete and partial ties, refusal timing, prior
records and the precise runtime binding there. Never infer historical
inputs from today's resolver, locale or engine.

Compare the actual invoked axis, including held nonmembers, with persisted
and decoded decisions by ID, order, time, sequence, price and target on live,
reopened, full and filtered reads. Cover both clocks, renamed and reordered
inputs, equal and unequal widths, run and sweep outcomes. Inject an
equal-width substitution on admitted data under deterministic order and
require refusal even if the original tie now refuses at admission.

### B. Shared DuckDB settings

[Investigation B](../../../dev/audit/ws3_ws9/correctness_b_shared_settings.md)
must resolve protection through use before a reviewed cut. Inventory risks
and prefer invariant statements. Session-local settings are the preferred
candidate on ledgr-owned connections. Reject indiscriminate rewriting.
Exclude shared instances categorically only if narrower protections are
shown insufficient. Assess whether entry and callback checks cover
changes between statements on caller-supplied connections. An owned
session's protection cannot establish that. Preserve transaction
visibility and settle the `ledgr_db_init()`
handoff (`R/public-api.R:118–133`).

Prove unchanged answers and caller state subject only to Cut 42, or classed
refusal before effects. Exercise [DESC and nocase](../../../dev/spikes/persisted_data_placement/response/settings-4bbd890d.csv),
case-distinct keys, the tie-free interleaving in Section 4, owned, borrowed
and caller-supplied connections, cold and warm reads, joins, windows,
recovery and affected writes on the DuckDB floor and current release.
DESC reversed the return series and changed drawdown
(`R/backtest-results.R:1–29,276–290`). A unique time key alone leaves
direction unspecified.

## 7. Open questions promoted to spec cut

None. C3 creates no cut. A and B have separate design routes.
[WS3 and WS9a](../ledgr_v0_2_3_spec_packet/macro_plan.md#verified-open-follow-up)
retain the verified-open comparison and measurement of duplication,
transfer and reader peaks after M1. Retain the parity review of drawdown
and total return across the R kernel and both SQL forms. Each measured lead
returns as an unnumbered proposal or a recorded decision to keep the code.
The
[corrected pruning baseline](../spikes/duckdb_membership_resolution_spike/closeout.md)
still needs its post-verification rerun before use. The
[fact-integrity gain](../spikes/fact_integrity_verification_spike/closeout.md)
depended on repetition. Neither selects a plan.

## 8. Future obligations and horizon

At acceptance link Sections 6A and 6B separately as **Obligations open**
in the [pipeline](README.md#persisted-data-execution-placement), with owner,
trigger, reproducer and route. Reflect pending decisions in
[decisions.md](../decisions.md). At [transfer](../rfc_cycle.md#post-synthesis-horizon-entry-pattern)
link each receiving owner, workstream and acceptance items in
[tickets.yml](../ledgr_v0_2_3_spec_packet/tickets.yml), which alone sequences
the cut. Keep both blockers visible through verification.

C3 requires no additional later RFC. WS13 retains the
[pre-CRAN encoder reassessment](rfc_snapshot_hash_rule_5_v0_2_3_amendment.md#5-alternatives-and-routing).
WS9b retains worker transport, WS11b reader and API choices, and the
[external data RFC](README.md#instrument-master-data) its own storage
decisions. A feature store or broader SQL migration remains speculative.
Use the horizon only if useful. No ADR or new register.
