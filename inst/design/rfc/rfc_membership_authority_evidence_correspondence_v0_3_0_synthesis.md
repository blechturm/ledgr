# Membership authority and the correspondence of decision evidence

**Role** — RFC stage 7, Synthesis by Codex · 2026-12-29 · v0.3.0.
**Status** — Provisional until maintainer acceptance. The decisions below
describe pending work for Cut 69 and the coordinated Cut 64 transition.
**Provenance** — Independent session on `d0283a65`. Operative brief 3 at
[`57628104`](https://github.com/blechturm/ledgr/blob/57628104/dev/release/v0.3.0/briefs_for_approval.md#brief-3--membership-authority-and-evidence-correspondence-decision-synthesis).
The record includes [investigation A](https://github.com/blechturm/ledgr/blob/f357e3ad/dev/audit/ws3_ws9/correctness_a_membership.md),
[seed v1](https://github.com/blechturm/ledgr/blob/f357e3ad/inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed.md),
its [addendum](https://github.com/blechturm/ledgr/blob/f357e3ad/inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed_addendum_representation.md),
the [Type 2 response](rfc_membership_authority_evidence_correspondence_v0_3_0_response.md),
and [seed v2](https://github.com/blechturm/ledgr/blob/f357e3ad/inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed_v2.md).
Claude (Fable 5.2) wrote the seeds. Codex wrote the response in a separate
session. Stage 8 goes to a clean-context Claude reviewer.

## 1. Disposition

**Bind one required `member_digest` column on each decision pulse header,
with SHA-256 over the ordered, length-framed UTF-8 member IDs.** Capture
the prefix at the strategy boundary. Compare it at commit, in each SQL
reconstruction and on the R availability view, and verify it during
committed recovery. A4 and A6 apply together. Cut 64 carries this codec
with WS126 in one store transition.

The column uses the header's existing key and append. A point checks its
own header and full member prefix. The epoch relation can deliver equivalent
membership correspondence with additional coverage and boundary rules.
The framed list digest keeps the proof tied to the ordered IDs and avoids
the arithmetic limits of the seed's sum. The implementation owes a bounded
SQL aggregation plan and registered timing and memory evidence.

## 2. Bound decisions

### MA1. Settle membership authority at admission

Group set declarations by universe and both resolved clocks. With only
partial declarations, admit the union of their positive assertions. With
any complete declaration, every complete list must equal that list and
every partial list must be a subset of it. Two different complete lists
could each be applied last. A partial outsider survives only if asserted
after the last complete list. Agreement and containment therefore suffice
for order independence. Preserve effective-time precedence followed by
knowledge-time precedence, the existing interval rules, and the
missing-knowledge admission and runtime policy.

Use one grouped family-settlement check on exact-time construction, after
civil labels resolve, and on stored declarations at seal. Apply it to the
whole submitted bundle, including ties outside the intended run window.
Refuse with a subclass of `ledgr_fact_structural_conflict` carrying the
universe, both resolved clocks and conflicting set IDs. Distinct knowledge
instants need source evidence. Researchers who stage a pair of competing
interpretations can declare two universes. In the nine investigation A
fixtures, six refuse and three are admitted. Generated IDs, renamed IDs and
reversed submissions leave the contradictory sets contradictory.

Attribute the winning state to every declaration in its winning clock
group that asserts it. Positives cite containing complete and partial
declarations with their asserting rows. Complete omissions cite all tied
complete declarations that omit the instrument. Deduplicate and byte-sort
the evidence IDs. Apply byte order to any remaining `set_id` and interval
`fact_id` attribution tie-breaks in both R resolvers. The current snapshot
branch sorts headers without checking ambiguity. The two R resolvers then
use locale-sensitive identifier order, and SQL ranks sets and instrument
IDs using connection defaults. The seal already reads back stored rows.
[R/availability-facts.R:1054](../../../R/availability-facts.R#L1054) ·
[R/availability-facts.R:1167](../../../R/availability-facts.R#L1167) ·
[R/availability-facts.R:1253](../../../R/availability-facts.R#L1253) ·
[R/availability-provider.R:79](../../../R/availability-provider.R#L79) ·
[R/availability-provider-prepared.R:59](../../../R/availability-provider-prepared.R#L59) ·
[R/availability-provider-prepared.R:75](../../../R/availability-provider-prepared.R#L75) ·
[R/availability-persistence.R:243](../../../R/availability-persistence.R#L243) ·
[R/diagnostic-decoder.R:190](../../../R/diagnostic-decoder.R#L190)

### MA2. Commit the ordered member prefix

Give WS126 `run_diagnostic_pulses.member_digest VARCHAR NOT NULL`, exactly
64 lowercase ASCII hexadecimal characters, with a current-schema format
check. The key is the existing `(run_id, ts_utc)` and carries the association
to the header. Each fixed-universe header carries the digest of the configured
vector in configured order, including on the bar-native clock. A held-only
header carries the empty-list digest. Where the fold emits no decision
header, its existing physical evidence covers that pulse or attempt.
[R/db-schema-current.R:483](../../../R/db-schema-current.R#L483) ·
[R/fold-loop.R:1068](../../../R/fold-loop.R#L1068)

For `id`, `F(id)` is the shortest unsigned ASCII decimal length of the
ID's UTF-8 bytes, followed by ASCII `:` and those bytes. Use the exact
canonical IDs in the order supplied to the callback, with neither case
folding nor Unicode normalization. `LF` is byte `0a` and `||` concatenates
bytes. The empty prefix has zero frames. Run and pulse identity live in the
header key. An equal digest copied onto a header with the same ordered list
agrees with that header's membership. Compare headers, canonical IDs and
digest text by bytes through the proof and projection.

```text
member_digest = lowercase_hex(SHA256("ledgr:membership-axis:1" || LF
                                     || F(id_1) || ... || F(id_n)))
```

| Ordered list | Frame bytes in hex | `member_digest` |
| --- | --- | --- |
| Empty | empty | `9a1efa23634224562d127a4111ca02381e43b950ce56cb56911cd045ee986bd2` |
| `["A", "BC"]` | `313a41323a4243` | `109c7d7574bfde8577511c0b8701c5a6b7c381b01188b9c3393ba77a79f2ef07` |
| `["AB", "C"]` | `323a4142313a43` | `b63aa0a8684d461e9453ba2d4e843d9aab18ec61b28fd58eec92708351e4f8db` |
| `["A:", "é"]` (`U+00E9`) | `323a413a323ac3a9` | `6a95280c28d84fc8ea6584e915506e675ff8dcb9ba2814bd75eac196ab7e23ea` |
| `["é", "A:"]` | `323ac3a9323a413a` | `72a91a663a2e0596720883a658aacfbb32223946512b11f0659547096ba173da` |

The response runner compares these vectors in R and DuckDB. Its outer
epoch hash is evidence for the alternative layout only.
[Runner](../../../dev/spikes/membership_axis/response/probe.R) ·
[CSV](../../../dev/spikes/membership_axis/response/observations.csv)

Capture from P2's actual context axis and member flags at the callback
boundary, before the callback. The prepared provider supplies members
followed by held nonmembers. Tie each captured digest to the emitted
header, including any decision segment kept by a normal incomplete fold.
Use a typed pulse buffer and reuse a hash only when the ordered producer
prefix is known identical. A prepared view or index can enable reuse when
it identifies that exact prefix. Append the column in the existing bounded
header flush before terminal validation and fold commit. A sink that keeps
no trace, including a sweep candidate, incurs no digest capture or writes.
[R/availability-provider-prepared.R:566](../../../R/availability-provider-prepared.R#L566) ·
[R/fold-loop.R:410](../../../R/fold-loop.R#L410) ·
[R/fold-loop.R:886](../../../R/fold-loop.R#L886) ·
[R/fold-loop.R:897](../../../R/fold-loop.R#L897) ·
[R/fold-loop.R:1152](../../../R/fold-loop.R#L1152) ·
[R/output-handler.R:135](../../../R/output-handler.R#L135)

### MA3. Verify what each consumer uses

- **Commit.** Extend the existing whole-trace validator's axis statement
  in the fold transaction. Hash each used `dict` list in actual ascending
  decoder ordinal order and compare through `hx` to each header's digest.
  Treat a genuinely empty dictionary as the empty encoding. Check that the
  associations cover the selected headers exactly, member IDs are unique
  and ordinals contiguous from one. Keep validation over grouped
  dictionaries and headers. Use one comparison in the existing axis
  statement, without an extra commit-time validation query. Today the
  validator checks extent, stored order and finite closes, which can all
  agree on an equal-width substitute.
  [R/diagnostic-decoder.R:280](../../../R/diagnostic-decoder.R#L280) ·
  [R/diagnostic-decoder.R:470](../../../R/diagnostic-decoder.R#L470)
- **SQL reads.** Verify the very `hx`, `dict` and suffix the reconstructing
  statement uses. Full and instrument-selective history verify the full
  member prefix at every header in their time scope. A point verifies the
  complete prefix at the requested header, including a point served from
  stored decision rows. Keep its shortcut for generating holds. Apply
  instrument and other output filters after the proof's inputs are fixed.
  A verification branch independent of the output predicate must still
  refuse when the result is empty, with no extra public row on success.
  Preserve whole-trace coverage checks. A cache hit or another statement
  carries no proof about the reconstruction here, even in one transaction.
  Use byte-exact joins, partitions and predicates for relevant run,
  snapshot, universe, set and instrument keys, including final filters and
  projection joins. Specify sort direction and byte order where material.
  [R/diagnostic-decoder.R:553](../../../R/diagnostic-decoder.R#L553) ·
  [R/diagnostic-decoder.R:634](../../../R/diagnostic-decoder.R#L634) ·
  [R/diagnostic-decoder.R:679](../../../R/diagnostic-decoder.R#L679)
- **R availability.** Compare the ordered prefix from the actual R view
  to the header digest for the same run and pulse in the same consistent
  store read. Do this before instrument filtering or the explanation join.
  The declared-session view resolves membership again, and the bar-native
  path projects the configured vector. Both verify at committed decision
  headers on their respective scopes. At other times project the existing
  availability semantics. Preserve caller transaction ownership and keep
  interactive verification read-only. A valid SQL proof alone leaves the
  R view unchecked.
  [R/availability-results.R:538](../../../R/availability-results.R#L538) ·
  [R/availability-results.R:631](../../../R/availability-results.R#L631) ·
  [R/availability-results.R:779](../../../R/availability-results.R#L779) ·
  [R/availability-results.R:835](../../../R/availability-results.R#L835)
- **Held suffix.** At both reconstruction boundaries, require each suffix
  ID to be unique, absent from the proved prefix and held at decision time
  according to the verified position evidence. Require suffix cardinality
  `cells - member_n` and contiguous ordinals following the prefix in byte
  order. Tie the SQL check to the actual emitted suffix and the verified
  opening/P1/prior-P4 positions. Preserve anchor completeness and ledger
  replay checks. At fixed headers the entire configured order is the prefix.
  With held-only headers the suffix accounts for all `cells`.
  [R/diagnostic-decoder.R:203](../../../R/diagnostic-decoder.R#L203) ·
  [R/diagnostic-decoder.R:286](../../../R/diagnostic-decoder.R#L286) ·
  [R/diagnostic-decoder.R:421](../../../R/diagnostic-decoder.R#L421) ·
  [R/availability-results.R:385](../../../R/availability-results.R#L385)

Refuse missing or malformed required evidence, invalid associations, or
an axis mismatch as `ledgr_diagnostic_corrupt`, with decision-axis, run and
pulse context. Keep the existing class for backend resource exhaustion.
The evidence checks correspondence with the producer, including equal-width
substitution and reordering. Independent authority witnesses cover a
semantically wrong answer shared by both resolvers. Existing evidence owns
prices, targets, positions and attribution. This proof assumes intact
producer evidence and correct capture and checking. A coordinated rewrite
of evidence and inputs is outside that proof.
[R/diagnostic-decoder.R:47](../../../R/diagnostic-decoder.R#L47) ·
[R/diagnostic-decoder.R:316](../../../R/diagnostic-decoder.R#L316)

### MA4. Recover, rebuild and version

Fold rollback rolls back the header and its digest together. A normal
incomplete commit retains the accepted prefix. Where the lifecycle starts a
replacement attempt, the existing header clear and transactional replacement
include the column. On the common committed-recovery path, verify the
whole committed proof explicitly after binding the source and validating
completion, before ledger replay, repair or status publication. Cover DONE
and INCOMPLETE, both interrupted status publication and later repair.
Recovery consumes and preserves the original digest. Today's DONE path can
check terminal evidence and then replay without diagnostic axis validation.
[R/run-resume.R:23](../../../R/run-resume.R#L23) ·
[R/run-resume.R:60](../../../R/run-resume.R#L60) ·
[R/backtest-runner.R:390](../../../R/backtest-runner.R#L390) ·
[R/derived-state.R:22](../../../R/derived-state.R#L22) ·
[R/derived-state.R:69](../../../R/derived-state.R#L69)

WS132 owns this column, writer, readers, recovery check, codec and evidence.
Set `ledgr_diagnostic_codec_rule_version` from `3L` to `4L`, using the
existing enumerated store marker and per-run `codec_rule_version`. WS126
owns the combined marker, version set and `schema-current-golden` fixtures
after both workstreams' deltas are known. `136L` is the current store schema.
If it is the predecessor at coordinated review, apply `137L` once. The codec
rule is independent of fact, snapshot, configuration and run identity for
admitted inputs. Attribution can change. Older embedded and attached stores
refuse with `ledgr_store_rebuild_required`. Rebuild snapshots and rerun from
source. Rebuild submits source facts to MA1. Reject migration, backfill and
inference of prior strategy inputs.
[R/diagnostic-codec.R:1](../../../R/diagnostic-codec.R#L1) ·
[R/output-handler.R:145](../../../R/output-handler.R#L145) ·
[R/experiment-store-schema.R:1](../../../R/experiment-store-schema.R#L1) ·
[R/store-gate.R:3](../../../R/store-gate.R#L3) ·
[R/store-gate.R:154](../../../R/store-gate.R#L154) ·
[Coordination](../../../dev/release/v0.3.0/README.md)

## 3. Evidence, tradeoffs and rejected alternatives

On the approved installed integration build `a6fe82d0`, Windows R 4.6.1,
DuckDB 2.0.1, debug on, I reran the response probe and its gutted control
serially. The baseline CSV matched. The gut committed four candidate rows
under `nocase`, emitted `BBB, AAA` after a decode-only ordinal reversal and
returned empty for the affected selective point. The installed control
recovered a committed DONE run with zero strategy calls. This exercised the
published stand-in and the installed product, before integration of the new
writer, R projection and recovery checks. Seed v2 exercised the per-header
candidate with full and last-header point comparisons and damaged digests.
The filter guard was elided and the independent UNION branch still refused
in a scratch statement. Witness 2 owes selective and empty-selective read
evidence for the column.
[Response evidence](../../../dev/spikes/membership_axis/response/probe_findings.md) ·
[Seed v2 comparison](https://github.com/blechturm/ledgr/blob/f357e3ad/dev/spikes/membership_axis/observations/commitment_4bbd890d_duckdb2.0.1.csv)

- **Epoch relation (response).** Its evidence must bind `run_id`, start and
  successor or `END`, with a first-header row, starts on real header keys,
  complete coverage and no stray rows. Check every used producer/SQL epoch
  pair. Boundary binding detects a deletion or move at an affected point
  even when the surviving row's members still agree. This is a sound
  layout. It buys fewer persisted rows and cheaper commitment read-back
  on stable runs. At a million headers, seed v2 recorded 20.93 ms for the
  epoch relation and 57.18 ms for the column on DuckDB 2.0.1, and 21.79 ms
  and 55.89 ms respectively on 2.0.0. The column used about 1.75 MiB of
  additional storage in its compressed fixture. At rapid change the
  relation approaches one row per header. It adds a membership append,
  an as-of association and successor check, and attempt cleanup. Fixed
  universes save the relation but need configured-order verification. The
  column keeps one uniform proof and has fewer proof-bearing associations
  at publication and point reads. Reject the optional fixed-universe null
  and the seed v1 member-count column. The uniform digest rule covers fixed
  headers, and the certified width and verified dictionary give the counts
  needed for suffix validation.
  [Seed v2 §6](https://github.com/blechturm/ledgr/blob/f357e3ad/inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed_v2.md#6-what-each-representation-costs) ·
  [2.0.1 CSV](https://github.com/blechturm/ledgr/blob/f357e3ad/dev/spikes/membership_axis/observations/commitment_cost_duckdb2.0.1.csv) ·
  [2.0.0 CSV](https://github.com/blechturm/ledgr/blob/f357e3ad/dev/spikes/membership_axis/observations/commitment_cost_duckdb2.0.0.csv)
- **Incremental publication.** WS3's instrumented warm durable books paid
  18 DBI appends, 219 ms at 12 × 90 and 248 ms at 100 × 756, with many
  small writes. The seed v2 warm membership books took 0.64–0.72 s and
  0.97–1.14 s, with 15 `ledgr_store_append` calls taking roughly 0.14–0.16 s.
  The probes use different call boundaries. The seed's temporary-table
  append trials add 0.3–1.3 ms for the header column versus 5.9–8.7 ms
  for the extra epoch append. The latter is about 1% of a short warm book
  in that probe, before proving the production route. Its cost repeats
  for short durable books even when membership rarely changes. The seed's
  last CSV clocks the standalone axis at 22.35/34.82 ms (short/wide), the
  header/list comparison at 30.74/35.71 ms, and the epoch/list comparison
  at 25.15/38.60 ms. These are separate statements, not fused validator
  deltas. The publication runner derives timing inputs from the SQL axis
  and uses a temporary VARCHAR epoch table. Its measurements do not prove
  producer capture, BLOB writes or the exact incremental cost in the real
  transaction. Both layouts can extend the existing commit statement.
  Issuing a fresh comparison query would add that statement and its axis
  work to each book. Count the actual calls and phase costs in the cut.
  [WS3 probe §§2–3](https://github.com/blechturm/ledgr/blob/f357e3ad/dev/spikes/persisted_data_placement/probe_findings.md) ·
  [Publication runner](https://github.com/blechturm/ledgr/blob/f357e3ad/dev/spikes/membership_axis/commitment_publication.R) ·
  [Publication CSV](https://github.com/blechturm/ledgr/blob/f357e3ad/dev/spikes/membership_axis/observations/commitment_publication_4bbd890d_duckdb2.0.1.csv)
- **Weighted sum (seed v2), XOR (addendum).** The sum is fast but replaces
  the framed input with four truncated, linear aggregates and introduces
  exact-arithmetic requirements across engines and widths. The XOR loses
  order and delegates it to a separate invariant. Both are weaker proof
  inputs for stored research evidence. Adopt the response's exact framed
  input with the column. At 3,000 × 2,500 the exploratory SQL list check
  took 0.753 s and peaked at 912.5 MiB, versus roughly 0.02 s and 405 MiB
  for the sum and 0.006 s and 384 MiB for counts. This synthetic peak is
  measured for the process and cannot be added to Cut 43's figures.
  Qualify the list check against the retained Cut 43 limits (§5.4).
  Bound framed-byte aggregation across used dictionaries, reduce each
  to a digest and avoid a pulse-by-member proof relation. Neither digest
  nor storage layout licenses an unbounded sort or aggregation at
  release scale.
  [Cost CSV](https://github.com/blechturm/ledgr/blob/f357e3ad/dev/spikes/membership_axis/observations/commitment_cost_duckdb2.0.1.csv) ·
  [Cut 43 gates](../../../dev/bench/timing/protocols/cut43-diagnostic-records-1/protocol.md#gates)
- **Commit-only, width-only, and session settings alone.** Reject each as
  a correspondence safeguard. A matching width leaves substitution open.
  Correctness at commit and pinned settings can still leave a later
  resolver defect undetected. Reject persisted clean holds, a second fold
  and execution on read. Keep regenerated holds on the
  one existing decoder and the existing single fold.

## 4. Contracts to amend on implementation

- [Snapshot point-in-time facts](../contracts.md#contract-snapshot-point-in-time-facts)
  and [availability provider and timing](../contracts.md#contract-availability-provider-and-timing)
  for tied declarations, attribution and the ordered decision axis.
- [Fold evidence](../contracts.md#contract-persistence-fold-evidence) and
  [result read surfaces](../contracts.md#contract-result-read-surfaces)
  for mandatory producer correspondence, filter scope and classed refusal.
- [Completion evidence](../contracts.md#contract-persistence-completion-evidence),
  [state reconstruction](../contracts.md#contract-result-reconstruction)
  and [telemetry and recovery](../contracts.md#contract-persistence-telemetry-and-recovery)
  for verification before committed recovery can publish or repair.
- [Current store format](../contracts.md#contract-persistence-current-format)
  for the shared codec transition and the old-format refusal.

## 5. Witnesses and open questions promoted to the spec cut

1. **Authority, Cut 69.** Run the nine fixtures under C and an English
   collation, plus complete/contained-partial and complete-omission
   attribution with a later winner. Cover civil resolution, an out-of-window
   tie and low-level append followed by seal. Compare actual ordered strategy
   inputs, times, prices and targets to retained decisions. Exercise flat
   and trading runs, serial and two-worker sweeps and walk-forward.
2. **Capture and read correspondence, Cut 64.** On an admitted synthetic
   snapshot, plant an equal-width disagreement in one resolver at the
   production seam. The durable run must refuse before commit. Gut only
   the comparison and show the false record. Test full, selective and point
   diagnostics and the availability/explanation projection, with cache
   reuse, empty selective output and a stored-decision point. Exercise live,
   reopened and copied stores, fixed (both clocks), set and interval
   membership, held-only headers, suffix-only reorder and no-header cases.
   Change relevant settings between validation and decode on a shared
   instance. Hold SQL correct while faulting the R view. Include byte-distinct
   collating keys, a changed interior header, missing or malformed evidence
   and a different-list digest from another pulse or run.
3. **Lifecycle and transition, Cut 64.** Witness a retained stopped prefix,
   unexpected fold rollback and attempt replacement. Interrupt status
   publication after a committed fold and verify clean recovery preserves
   the digests with zero strategy calls. Plant a wrong digest and require
   refusal before replay, repair or status write for both DONE and
   INCOMPLETE recovery. Pin vectors in R and SQL, verify the combined
   format fingerprint and older embedded/attached refusals, and rebuild
   from admitted facts with unchanged identities. An ambiguous rebuilt
   source must refuse at admission.
4. **Cost and bounds, Cut 64.** Choose the bounded digest reduction plan and
   its batch/working-set limit at spec cut. On the shared timing harness,
   measure a short durable book, fixed and stable wide lists, rotating
   wide lists and held nonmembers. Record actual append and validation query
   counts, terminal publication, storage bytes, validation time and peak,
   and first/repeated full, selective and point reads. Exercise DuckDB 2.0.0
   and the qualification engine. Retain all eight Cut 43 gates on their
   registered cells, including 0.75 s for unscheduled commit and first
   full validation and 1,536 MiB for the cold full validation peak.
   Qualification must demonstrate the plan. If the framed codec cannot
   meet those bounds, return the measured result to the maintainer before
   freezing the version. An alternate digest requires a new disposition.

At Cut 64 review confirm the predecessor schema, final fingerprint,
independent WS132 workstream review and coordinated fixtures. The route and
ordering become operative in `tickets.yml` when the cut is registered.

## 6. Maintainer dispositions

- Accept or return the proposed combination. It declines the response's
  epoch relation and the seed's weighted-sum digest while adopting the
  response's exact list hash. The extra read-side work is the cost of this
  choice. Confirm the performance disposition in §5 and the stated proof
  boundary for shared authority or capture defects.
- Confirm early bundle refusal and attribution in MA1, including ties
  outside a run's window and same-day sources with insufficient clock
  precision. The authority rule is uniform across committed and research
  execution.
- Route Stage 8 to clean-context Claude for Type 1 verification of the
  inputs, code claims, vectors and dispositions. After maintainer acceptance,
  record pending MA1 and MA2–MA4 obligations in the RFC pipeline and decision
  register, then route them to Cut 69 and Cut 64 respectively. Keep the
  caller-settings work in investigation B and apply both workstreams before
  qualification.
- **Maintainer question (FR3)** — Until commit verification lands in
  Cut 64 / WS132, the equal-width write path stays open unless Cut 69
  retains LDG-3457 as an interim commit-time comparison.

## 7. Future obligations recorded

A future vendor-priority feature would need separate authority and a
Type 2 RFC if requested.

## Revision note

**2026-12-29.** Applied FR1, FR2, FR4, FR5 and FR6 in place after the
Type 1 final review. Recorded FR3 as a maintainer question.
[Final review](rfc_membership_authority_evidence_correspondence_v0_3_0_final_review.md)
