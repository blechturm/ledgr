# Diagnostic Records Amendment: Decision Synthesis

- Mode: Decision synthesis, RFC cycle stage 7.
- Author: Codex; date: 2026-12-13.
- Status: **accepted by the maintainer on 2026-12-13 with three changes**
  ([Acceptance and revision note](#acceptance-and-revision-note)), after the
  [Type 1 final review](rfc_diagnostic_records_v0_2_3_synthesis_final_review.md)
  (Claude, PASS with corrections). Section 7 steps 1 to 4 are applied in the
  acceptance commit. No implementation is claimed.
- Scope: macro plan WS17, D1, D4, D5, D8 and seed v1 Section 4.
  D2 is implemented; D3 is accepted and implemented and is not reopened;
  D6 is withdrawn; D7 remains outside WS17. Acceptance changes no shipped
  behavior. Implementation belongs to a separately accepted cut.
- Authority inputs: seeds v1-v4 and their four responses; the maintainer's
  decisions M1-M5; the accepted D3 synthesis; macro plan WS17; the current
  contracts. All repository citations below resolve under
  `C:/Users/maxth/ledgr-wt/cut42-roaring/`, supplied baseline `244d65e6`.
  The worktree HEAD/ref directly read as
  `claude/ws17-diagnostic-records`, `244d65e635865582a23bd9b804caff2932a477f7`.
  Git status refused ownership; no configuration was changed or clean-tree
  claim made.

Source aliases: **C** = `inst/design/contracts.md`; **P** =
`inst/design/rfc/rfc_per_pulse_durable_records_v0_2_3_synthesis.md`;
**D3** = `inst/design/rfc/rfc_diagnostic_records_v0_2_3_synthesis_d3.md`;
**M** = `inst/design/rfc/rfc_diagnostic_records_v0_2_3_maintainer_decisions.md`.
**E2**, **E3**, **E4** are respectively `seed_v2_response_probe/`,
`seed_v3_response_probe/`, `seed_v4_response_probe/` under
`C:/Users/maxth/ledgr-wt/quiet-shared/reviews/`. They are local evidence,
not repository-relative links or proposed production dependencies.

## Acceptance and revision note

Added by Claude at installation, 2026-12-13. Everything else in this document
is Codex's text, except the passages listed here.

**Acceptance.** The final review listed what the text decides beyond M1 to
M5 and the four gate cells that cannot be shown to pass today. The
maintainer was asked: "Do you accept the decision document with my three
changes (the two memory limits become record-only, and the cache needs your
yes first), accept it as written, or send it back?" and answered:
"accepted". Claude reads that as the first option, which the same message
recommended; the maintainer can correct that reading.

**The three changes, applied in place:**

1. Section 5, validation memory. The 1,536 MiB ceiling binds on the
   registered real runs. The made-up scale shapes (1.5 and 2 million fills,
   the long held-nonmember case) are measured and reported, not gated. The
   original gated them too and called the 2-million shape's excess "work to
   repair".
2. Section 5, validation memory. Whether the validation sets the integrated
   run's process peak is measured and reported, not gated. The original
   required that it not exceed the peak of the preceding phases.
3. Section 2.5. Keeping the prepared provider between reads is not adopted.
   It needs the maintainer's yes before it is built, to be asked for only if
   the whole-history explain limit cannot be met without it. The
   economic-time anchor lookup stays adopted on the original conditions.
   The original adopted both conditionally. Section 3's sentence on private
   transient preparation reuse applies only if that yes is given.

**Final-review corrections, applied in place.** Section 2.4 cites the
reduction order at `R/diagnostic-codec.R:31-33,53-156` (was `:69-156`).
Section 2.6 cites `ledgr_diagnostic_next_seq` at
`R/diagnostic-decoder.R:524-537` (was `:519`).

**Installation note.** E2 to E4, the synthesis probe and every
`C:/Users/maxth/ledgr-wt/quiet-shared/` path cited here are scratch on the
maintainer's machine and are not in the repository, as with the installed
responses. The figures are the record.

## 1. Decision and evidence

**Adopt event storage with certified decision intervals and exact position
anchors. Keep production validation before commit, and whole-trace validation
before diagnostic reads. Compute summaries from the fold's retained facts.
Keep the full logical trace on by default.** Do not extend diagnostic
validation to other result readers (M5). Accept the measured full-table
read tradeoff (M4), subject to the cut gate below. Neither decision waives
exactness, corruption refusals, or the memory and validation-time repair
required by M1 and M2.

Require anchor completeness, drop the optional instrument index but keep
integrity keys, and constrain faster explanations by Section 2.5. The general
rounding bound is a **cut-entry proof gate**, not an established theorem.

The successive responses establish why these choices differ from v1:

| Evidence | What it establishes; what it does not |
| --- | --- |
| V1 response, fractional witness | Summing ledger deltas gives `0.20000000000000001` where the book gives `0.20000000000000004`. Positions must be copied from the exact owner, not reconstructed by accounting arithmetic on read. |
| E2 broad fixture; E3/E4 parity CSVs | All-hold certification removes 49,900 holds from a 100-name, 500-pulse broad book with 100 anchors. The two private runs reconstruct 168,116 and 3,544,789 holds, with 4,479 and 74,663 anchors. Symmetric differences over every compact field are zero. This is retrospective encoding, not an installed writer. |
| E3 producer/edges; E4 ties | Exact owner capture covers synthetic fractional/opening/exit-reentry cases, including position bits. Held nonmembers account for 80/1,704 otherwise lost cells on the private runs. Two P1 helper changes, 2 then 3, need one final anchor of 3. This is not a full two-settlement corporate-action execution witness. |
| E4 faults/checker | Deleting one broad-book anchor passes the other checks and makes 499 holds wrong; a boundary-key full join refuses it. A fractional anchor changed by 0.125 refuses; gutting consistency admits it. Eight earlier planted defects still refuse; the five representable in today's form refuse there too. Gutting the conditioned close count admits an outside-axis bar substitution. These are sampled refusals, not exhaustive corruption equivalence. |
| E4 validation CSVs | Including preparation, single-call validation is 0.32 s every pulse, 0.22 s monthly, 0.08 s broad. Process high waters are 1,291/431/192 MiB, including preceding encoding and old-form copies. They establish neither integrated run peaks nor isolated validation allocations. Today's separately measured every-pulse check is 3.06 s / 5,281 MiB. |
| E4 read CSVs | Every-pulse full/history/point first reads are 3.26/7.03/3.14 s; later reads 2.91/6.32/2.66 s. Outputs match the public baseline. Later full is 51% slower than its 1.93 s baseline, accepted by M4. Later history is also 58% slower than its 3.99 s baseline; M4 does not accept that regression. |
| E4 point variants | Economic-time anchors reduce later point explain to 0.72 s; provider reuse reduces it to 0.26 s, first read 1.36 s, with exact public-row parity on the sampled query. Production invalidation and arbitrary query order were not established. |
| E4 turnover/index | At 1.5/2 million synthetic fills, unsliced validation peaks at 1,346/1,644 MiB. Slicing row checks alone changes the 2-million case from 0.89 s / 1,644 MiB to 2.36 s / 1,639 MiB. Neither temporary direct nor decoder selective-read plans use the optional instrument index; 0.01-0.03 s calls establish no benefit. Private persistent index bytes were not measured. |

E2-E4 executed installed `131f0c71`, Windows R 4.6.1/DuckDB 2.0.1,
default backend settings; their README files distinguish clocks, inputs and
limits. Those measurements are evidence, not release gates. In particular,
the 307-to-23 MiB store-size projection and integrated publication savings
remain unmeasured. Full requested output still occupies about 593 MiB in R.
The fast prototype's refusal of partial/interval membership is not authorized
product behavior.

For this synthesis, a focused rerun against exactly
`C:/Users/maxth/ledgr-wt/quiet-shared/lib-cand42-2fc398a0` passed broad,
fractional and exit/reentry compact-field comparisons and bitwise position
comparisons, plus missing-anchor and damaged-fractional refusals. The
fractional discrepancy/bound remain `2.78e-17` / `3.02e-14`. This rerun used
only existing synthetic stores read-only and temporary relations; it did not
rerun private workloads or establish new timing evidence. Reproducer:

```powershell
& 'C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe' 'C:/Users/maxth/ledgr-wt/quiet-shared/reviews/diagnostic_records_synthesis_probe.R'
```

Aggregate output: `C:/Users/maxth/ledgr-wt/quiet-shared/reviews/diagnostic_records_synthesis_probe/checks.csv`.
R 4.6.1/DuckDB 2.0.1; startup reported unavailable C.UTF-8 locale settings.
No timing job, suite, package check, power-plan change, private-store write,
worktree edit, commit, push or stash was performed. Private evidence cited
above is aggregate-only prior evidence; no private rows are installed here.

## 2. Exact amendment text for the pending WS17 cut

On acceptance, append Sections 2.1-2.6 verbatim to P under
`Amendment: diagnostic event storage (WS17)` with acceptance provenance.
They supersede P's physical-layout, summary-production and decoder-work
choices only as expressly identified here. P's logical guarantees and D3's
terminal-transfer, transaction, prefix and rollback rules remain binding.

### 2.1 D1: stored evidence and exact hold reconstruction

A current-format committed attempt stores every explicit diagnostic residual,
every existing clean-fill pair, one header for each nonempty instrument
decision block, run-wide logical coverage, exact summaries, and exact position
anchors. It omits only clean holds covered by this reconstruction rule.
Headers and anchors are evidence, not optional hints. There is one codec,
no sparse public trace, retention switch or new execution mode.

A header identifies the run and recording pulse, the sequence immediately
before its first instrument decision, the number of instrument decisions,
and the number of omitted clean holds. Header counts are nonnegative,
hold count does not exceed cell count, and pulse identity is unique. An
all-hold block still has a header. An all-physical decision block has a
header with zero omitted holds. Empty axes and scheduled skips acquire no
fabricated instrument cells. Stop-path decisions stay physical; their real
decision block, if any, is represented without certifying absent decisions.

The axis is the existing point-in-time provider's ordered members followed
by its ordered held nonmembers, derived from the exact decision-time nets.
Any retained decision ID outside both sets remains physical at its original
context ordinal, with typed ordinal residual evidence if that placement is
not derivable. Such rows count in the header's original context extent;
insert their retained placements without reordering the remaining provider
axis. They never create additional hold candidates. Thus the original
context, including any exceptional physical placements, determines sequence
ordinals; only its independently resolved member/held domain can certify holds.
The general resolver's complete/partial-set and interval precedence, fixed
basket order, exits and relisting semantics are unchanged. Resolve before
filtering an instrument so that filtering cannot change its ordinal.

Each anchor contains an instrument, recording boundary and exact final book
net. Openings initialize carry before P1; P1 precedes the decisions; P4
follows them. Opening carry must remain distinguishable from a subsequent
first-pulse change wherever a reader needs the intermediate cutoff. Within
an instrument/pulse/phase boundary, coalesce changes in canonical producer
order and store the final net exactly once, including a final zero. Retain
the association to the boundary's last position-affecting ledger event so
the economic cutoff can be recovered without guessing. No as-of query may
choose between tied physical anchor rows.

Anchor keys must equal, in both directions, the independently derived keys
of all accepted position-affecting ledger boundaries, openings included.
Include opening-position postings, position-changing fills and dispositions;
retain disposition boundaries even when their net is zero. Cash-only actions
need no anchor. Several position events at one boundary require one final
anchor, not one anchor per event. Validate event/recording-pulse associations
before using them to derive those keys. Missing, duplicate, unexplained,
nonfinite or misassociated anchors refuse. This check is required even if
the boundary's dependent holds are retained physically.

The writer copies nets from the existing book/fact owner, including opening
carry, P1 changes and P4 `net_after` (`R/fold-facts.R:221-250`, consumed at
`R/fold-loop.R:1040`). It neither sums ledger deltas nor uses
a planned fill net as an exact book net. For an omitted hold, use the latest
P1 anchor through its pulse or P4 anchor strictly before its pulse, with the
opening carry first. Literal positive zero is permitted only when complete
boundary evidence establishes that there has been no applicable position
change or opening. A missing required anchor is never a zero default.

An omitted cell must meet today's exact clean predicate, without an
actionability tolerance: unchanged original/post-risk target and holding,
finite current close, `current_close`, age zero, plain `decision_recorded`
reason and no residual evidence. Its target, quantity and before/after
positions equal the exact anchor net; its price is the sealed close. All
other logical fields, typed missing values and constant JSON decode exactly
as today's clean hold. Its sequence is header base plus context ordinal;
its compact decision order is `(ordinal - 1) * run_axis_size + run_position`.
Reason order, column order/types, timestamps, associations, JSON bytes,
numeric values and zero sign remain exact, not approximately equal.

Preserve physical holds wherever exact reconstruction is unproved. In
particular, position-changing corporate-action/disposition paths and their
dependent hold chains, and signed-zero exceptions, stay rows until their
exact producer/cutoff proof exists. A subsequent anchor ends that fallback
only when its own final-net capture and subsequent reconstruction are proved
independently of the unproved path. Cash-only actions do not invalidate a
proved position chain. Retained holds are residuals in this current codec,
not an old-format reader. Do not retain only open-position holds if an
unproved path can also change the axis or the sign of a zero.

Sizing, scheduled-skip, risk-altered, noncurrent/missing-mark, stop/error,
rejection and reconciliation evidence remain physical as today. Unchanged
economics alone never proves a clean diagnostic. No unprocessed pulse or
noninvoked ID acquires an intent, and absence never means hold.

### 2.2 D8: whole-trace validation without hold generation

Production validation checks persisted evidence before fold commit and
before any diagnostic result is returned. It never expands logical holds,
executes user callbacks, replays lot accounting or recomputes anchors.
It may scan sealed bars/facts and group typed ledger changes. Its checks are:

1. Current codec/coverage and summary evidence exists exactly once per run;
   retain current summary shape/hash checks and current-format gates.
2. Decision header intervals `[base + 1, base + cells]`, together with every
   retained singleton sequence outside those intervals, partition exactly
   `[1, logical_count]`, with no gap, overlap or invalid endpoint. Instrument
   decision rows already represented by an interval are not counted again;
   retained clean-fill execution sequences and empty-ID decision disclosures
   outside the instrument block are singletons. Empty coverage is valid only
   with no logical rows or nonempty decision blocks. Header/pulse chronology
   and all stored rows' placement must agree with the recorded prefix.
3. Every physical instrument decision belongs to exactly one header and
   ordinal, with no duplicate ID/ordinal. Its sequence/order matches the
   independently resolved axis or Section 2.1's retained exceptional placement.
   Stored decisions plus certified holds equal
   the header extent. Retained off-axis evidence has its original placement
   and cannot be used to increase the certified axis silently.
4. Preserve today's compact association, current-close price/mark and
   execution-order checks on retained pairs/holds. In particular retain
   event identity, instrument, time, quantity, price, before/after and
   decision-before-execution checks. Dropping the redundant session EXISTS
   is allowed only after successful association proves the required bar at
   that snapshot/instrument/time; it is not an unconditional deletion.
5. For each header, count finite sealed closes for exactly its resolved
   omitted-cell domain, excluding stored instrument decisions. That count
   must equal certified holds. Counts of arbitrary bars at the timestamp,
   including outside-axis bars, cannot substitute. Snapshot uniqueness and
   validated axis/decision uniqueness are prerequisites to this count proof.
6. Check anchor completeness, uniqueness, association and boundary order
   under Section 2.1, then consistency under Section 2.3. Trust the stored
   exact nets after these checks; do not compare them with FIFO replay.

Missing, duplicated or inconsistent diagnostic evidence refuses
`ledgr_diagnostic_corrupt`. Preserve the existing
`ledgr_diagnostic_resource_exhausted` translation for backend allocation
failures, without changing caller-owned memory/thread settings. Ordinary
backend errors are not disguised as successful validation. This is evidence
consistency, not an independent audit of economic tables or a cryptographic
proof against coordinated corruption of several stored facts.

### 2.3 M3: rounding and the cut-entry numerical obligation

Check each anchor against its previous stored anchor plus the sum of that
boundary's typed ledger position deltas. The initial prior net is zero
before opening postings. Do not derive either stored anchor by this sum.
Grouping multiple events at a boundary and comparing final nets is required.
Exact decoded holds still use the stored bits; the tolerance is only for
the consistency test.

The demonstrated candidate is
`abs(anchor - (previous + delta_sum)) <= gamma(8 * (h + 1)) * S`, where
`gamma(k) = k * 2^-52 / (1 - k * 2^-52)`, `h` counts cumulative prior and
current position-affecting ledger events for the instrument, and
`S = max(1, abs(previous), sum(abs(boundary_deltas)), abs(anchor))`.
The sums are over the boundary, not the run. E4 demonstrates fractional
acceptance and 0.125-damage refusal. It does **not** prove this formula for
arbitrary lot depth, cancellation or dust snapping (`R/lot-accounting.R:753-789`).

The implementing cut must settle and freeze the production bound **before
its implementation tickets are accepted**. It may adopt this candidate only
with an arithmetic derivation covering every accepted position-affecting
path, including multiple consumed lots and canonical snapping. Otherwise
the cut must supply a conservative, finite bound derived from the fixed
canonical arithmetic and typed ledger quantities, with its operation-count,
scale, summation order and snapping terms stated explicitly. The bound must
be evaluable by grouped numeric work without lot replay or hold expansion.
It must accept valid fractional/multi-lot/opening/disposition cases and refuse
the planted 0.125 change on the fractional fixture. Invalid counts/scales,
nonfinite bounds and a nonpositive gamma denominator must refuse rather
than disable the comparison. A constant guessed epsilon, a threshold fitted
to the observed maximum discrepancy, toleranced public parity, or a skipped
check on a fallback path is forbidden.

This is an immediate cut-entry obligation with the gate in Section 5, not a
claim that the candidate is already a general error theorem. Physical hold
fallback addresses reconstruction coverage; it does not waive consistency
for unproved anchor arithmetic. If no such bound meets M3 without replay,
return that design problem to the maintainer; do not silently loosen the
check or reopen the decision to trust anchors.

### 2.4 D4: producer summaries and publication

Produce the exact existing summary from the fold's retained canonical
records/counts, before persistence, without reading the stored trace back
for reduction. The decision count is physical decision rows plus decisions
represented by compact clean-fill pairs or retained compact holds, plus
certified holds. These categories are disjoint; a hold stored as an explicit
residual is already in the first category. Execution rows are not additional
decisions. Preserve today's empty-ID
disclosures and the distinct nonempty-ID decision-time domain used for
sizing. Keep stale/frozen nonzero decision and valuation-marked counts,
assumed dispositions, sizing availability, overlapping evidence/unavailability,
raw/no-instruction distinctions, rounded-zero counts, pooled numerator and
denominator, minimum/last coverage and all exact sizing value totals.

Retain the current terminal reduction order over sizing instructions in
diagnostic sequence order (`R/diagnostic-codec.R:31-33,53-156`); never add
per-pulse floating-point subtotals instead. Summary evidence supplements
irreducible instructions. Keep its exact schema and hash semantics.
After registration's known-empty initialization and restart's atomic
clearing, write the exact empty summary and zero coverage directly, without
running diagnostic validation or a trace reduction. This exception is not
permission to overwrite an existing attempt's evidence without validation
at its existing identity/snapshot/completion boundaries.

After terminal transfer, validate the actual persisted event/header/anchor
evidence in production before committing that fold. Producer summaries and
debug-only checks do not replace this boundary. D3's bounded terminal
transfers, per-pulse logical commitment, rollback, INCOMPLETE prefix,
exception handling and separate equity finalization remain unchanged.

### 2.5 D5: one decoder and bounded requested expansion

One decoder owns full and filtered logical diagnostics. Every diagnostic
read, including an empty filter, point or history explain, requires the
whole run's validation or its still-valid existing persisted-state proof
before returning any diagnostic row. Validate compact evidence first, then
expand only the requested dependency prefix/window. Filtering must not
limit validation, renumber decisions, lose needed earlier anchors, omit
next-open associations or expand the full run before selecting one point.
No strategy, indicator, risk or cost callback executes; recovered source
is never evaluated; no persistent table, projection, metadata or cache is
written. Existing snapshot verification remains required.

Keep the existing persisted-state/explicit-transaction discipline
(`R/diagnostic-decoder.R:88-134,285-327,441-452`). A proof without an
independent durable-state token is not reusable. A changed token, explicit
transaction, reopened/replaced attempt or changed codec requires fresh
validation. Cover the new tables through that same proof; do not key a
proof only by run ID or a summary hash. Do not create a durable proof cache.

Adopt the demonstrated **explanation-only** cost repair conditionally on
the cut's exactness gate: economic-time anchor lookup instead of replaying
all position history for an explain dependency. Reuse of immutable prepared
provider inputs is not adopted (maintainer, at acceptance): it needs the
maintainer's yes before it is built, to be asked for only if the
whole-history explain limit of Section 5 cannot be met without it. The
anchor lookup may be used only when the requested
economic cutoff includes or excludes each coalesced boundary in full and
the anchor is proved exact for that prefix. At equal economic timestamps,
use canonical event order and the final included net. An intermediate
cutoff inside a coalesced boundary requires today's accounting-derived
projection; do not infer an intermediate position from its final anchor.
Likewise keep today's projection on unproved producer paths.

Decision holds use recording-time P1-through/P4-before positions; explanation
availability uses the current public economic-time prefix, including fills
executed by its cutoff (`R/availability-results.R:305-348`). These are not
interchangeable lookups. The repair changes no standalone equity, returns,
fills, trades, ledger, availability or comparison reader and supplies no
economic result authority. Explain continues through the common logical
diagnostic/availability result path; no second public reconstruction API.

If the maintainer allows prepared reuse, it is private process-local state,
not public object mutation.
Key immutable preparation by verified snapshot identity and effective
configuration; key run-derived inputs additionally by store/run/attempt,
codec and the same valid persisted-state token. Invalidate on replacement,
reopen or token/config/snapshot change; do not reuse uncommitted state or
retain an operation's database connection. Mutable cursors/valuation history
must be fresh or correctly re-seek for arbitrary forward/backward query
order. A missing token disables cross-operation run-derived reuse. The
prototype's single memoized provider is not production invalidation code.
If the cut cannot prove these conditions, retain the current projection;
the point-latency gate still remains open rather than being reported passed.

M5 declines D9. No new whole-trace guard is added to other result readers,
comparison, inventory, recovery or metric APIs. Preserve their current checks,
including any existing dependency on diagnostic reads; do not remove a
check that is already there. Post-commit diagnostic corruption must refuse
before diagnostic output, not universally before every economic result.

### 2.6 Storage, identity and consumers

Keep the compact clean-fill primary/decision-sequence and execution-sequence
integrity keys. Remove its optional `(run_id, instrument_id, decision_seq)`
index; no selective-read benefit was established. Enforce header and anchor
key uniqueness as well. Exact table names, typed layout and access plans
belong to the cut; splitting tables merely to eliminate nulls is not required.

Bump diagnostic codec rule 1 to 2 and the then-current store version and
canonical fingerprint together (schema 128 becomes 129 if still current
at cut). Preserve the single opener/gate and classed
`ledgr_store_rebuild_required` refusal for older, newer, unmarked or
fingerprint-mismatched stores. No migration, old-format reader, missing-marker
fallback or compatibility argument. This is a physical representation
change, not a change to economic, strategy, snapshot or run identity rules;
record the actual version/fingerprint and dependent identity results at cut.

Sequence allocation must account for certified interval tails rather than
only physical maxima (`R/diagnostic-decoder.R:524-537`). Add every new evidence
table to attempt replacement's atomic clearing (`R/run-resume.R:6-44`),
preserving run identity/provenance/tags and posting openings once. Preserve
DONE/INCOMPLETE reuse and committed-fold finalization recovery without
callbacks, and the existing refusal of invalid terminal evidence before
deletion. Do not add diagnostic validation to recovery merely because its
tables changed. Stops remain physical, so existing stop-only consumers may
continue to read them; summaries/comparison need not generate holds.
Inventory physical consumers rather than forcing every SQL query through
a full logical expansion. Sweeps acquire no trace or new persistent work.

## 3. Exact contract consolidation proposed for implementation

These are installation instructions for the implementing cut, **not edits
at synthesis acceptance**. Stable rule-group addresses remain unchanged.

At `C#contract-persistence-fold-evidence`, retain the current logical row,
clean-form, accepted-prefix and failure rules. Replace its first paragraph's
codec description (from "Exact current-close" through "absence never means
hold.") with:

> Exact current-close clean fills may use certified compact pairs. Clean
> holds may be represented by pulse decision headers and exact final book-net
> anchors; every unproved field or path remains physical residual evidence.
> Headers certify presence, axis extent, omitted-hold count and sequence
> interval. Anchor keys cover all accepted position-affecting ledger
> boundaries, including openings, uniquely and without unexplained extras.
> Whole-trace production validation before fold commit and before diagnostic
> reads checks stored association/order, interval coverage, axis-conditioned
> finite closes, anchor completeness and ledger consistency within the
> cut's fixed arithmetic-derived bound. It neither generates holds nor
> recomputes anchors. Scheduled skips, stops and errors remain physical.
> Missing, duplicated or corrupt evidence refuses `ledgr_diagnostic_corrupt`;
> absence never means hold. Producer summaries preserve the exact terminal
> reduction values/order; they do not replace publication validation.

At `C#contract-result-read-surfaces`, replace the diagnostics paragraph
with its present text, changing "writes no table, projection, metadata or
cache" to "writes no persistent table, projection, metadata or cache", and
append:

> Whole-trace validation, or its valid persisted-state proof, precedes every
> diagnostic result, including point/filtered reads; only the requested
> dependency window is decoded. Private transient preparation/proof reuse
> follows the diagnostic-event-storage amendment's cutoff and invalidation
> rules and never changes public object state or economic result authority.
> Other result readers retain their existing validation boundaries; damage
> to diagnostic explanations does not add a refusal to their independent
> economic tables. The full logical trace remains available by default.

At `C#contract-persistence-current-format`, replace the schema number/older
range with the actual successor and the sentence beginning "Physical
diagnostic residuals" with:

> Physical diagnostic residuals, compact clean-fill pairs, certified pulse
> decision headers, exact position anchors, logical coverage and exact run
> summaries form the sole current diagnostic representation under codec
> rule 2. Missing or inconsistent evidence refuses; older representations
> have no compatibility reader.

All other clauses of those groups remain. P Section 2's logical equality,
Section 3's irreducible evidence and Section 6's proof families survive;
Section 2 above specifies their new representation and the cut's extra gate.
P Section 5's summary production now means producer reduction under 2.4;
its historical resume/control text is not revived. D3 is not amended.

## 4. Rejected alternatives and reasons retained

| Rejected or limited choice | Reason and replacement |
| --- | --- |
| Zero-holds-only omission as the general design | Leaves the broad-book repetition intact. Use exact anchors and all proved clean holds; physical residuals cover unproved paths. |
| Ledger-delta/FIFO reconstruction of stored nets on read, or equality to planned fill nets | Delta sums and planned nets fail fractional exactness; exact FIFO validation costs 1.80 s of the old 2.19 s prototype. M3 trusts anchors, with completeness and cheap consistency. |
| Check only anchors present | The deletion witness changes 499 holds while other checks pass. Require the full key join. |
| Next-physical-row placement or contiguous header bases alone | Sizing, empty-ID disclosures, executions and reconciliation interleave. Explicit intervals plus retained singletons prove the whole sequence domain. |
| Members plus retained IDs only; arbitrary bar counts | Loses held nonmembers; outside-axis bars can mask missing closes. Resolve the real axis and condition close counts on omitted cells. |
| Debug-only publication validation, readability-only scan, or summaries as integrity proof | Misses readable corruption before commit. Keep production validation of persisted evidence. Empty initialization is the narrow exception. |
| D9, every economic reader guarded by diagnostic validation | Declined by M5: those results have independent table authority. The earlier brief's universal refusal sentence is superseded by M5's diagnostic-only rule. |
| Optional instrument index retained by default; integrity keys dropped for size | Selective plans show no benefit for the optional index. Integrity keys still enforce uniqueness; isolated synthetic index bytes do not justify weakening them. |
| Row slicing as a claimed byte bound | The 2-million case barely changes peak and triples time; facts, anchor work and held-nonmember intersections remain global. Measure complete preparations, not only the sliced row query. |
| Blanket use of economic-time anchors or a single memoized provider | Decision-time and economic-time prefixes differ; coalesced boundaries lose intermediate states and mutable providers depend on query order. Apply 2.5's eligibility, fallback and invalidation rules. |
| Trace opt-in, strategy replay, sparse public output, omission of sizing/skips/reconciliation | Changes retained intent or the default public guarantee; reconciliation is not derivable from cash/events alone. Preserve the full logical trace without executing user code. |

## 5. Promoted to the implementing cut: ownership and gates

WS17 owns reserved LDG-3210's cold validation/decode repair, replacing its
WS9b reservation. This transfers that diagnostic residual only, not WS9's
general memory/worker obligations. Follow WS17's order: accepted synthesis,
Cut 41 closed, its own measured/reviewed cut, then implementation before
final format/data freeze. `tickets.yml` alone assigns tickets/workstreams
and sequences that cut. Nothing here opens or closes an implementation ticket.

The following matrix binds cut entry and independent Type 1 close review.
An unmet item stays open; neither approximate parity nor a test weakened
around a defect passes it. A design failure routes `NEEDS_TYPE_2` to the
maintainer. There is no silent budget waiver.

| Requirement | Cut-entry acceptance | Workstream/release acceptance |
| --- | --- | --- |
| Exact codec | Freeze portable canonical pre-change trace/explanation/summary/economic oracles externally to the runtime; compare private rows in memory and retain aggregates only. Assign every field/presence/order rule to a derivation or physical residual; name consumers/fallback domains. | Exact full/filtered trace, sequences, summaries, explanations and economic outputs on every proof family below, including close/reopen and prefix recovery. Check position bits/zero signs separately from SQL equality. No old runtime reader used as a comparator. |
| Anchors and rounding | Freeze the complete boundary map and the arithmetic-derived numerical bound under 2.3; its derivation and adversarial fixtures must be reviewable before implementation tickets are accepted. An unsupported gamma formula or "rounding TBD" does not open the packet. | Production exact-net capture, complete keys and consistency on openings, fractional deep/multi-lot closes, cancellation/dust, tied P1 changes and dispositions. If holds remain physical, demonstrate that fallback and its end boundary. Missing/extra/duplicate/wrong-phase anchors and fractional +0.125 damage refuse. |
| Refusals and purity | Identify current refusal witnesses and new header/anchor faults; preserve the originals. | Existing corruption classes and new missing/duplicate header, interval gap/overlap, missing/extra/tied anchor, wrong association, omitted block and outside-axis-bar faults refuse before commit and diagnostic output, including damage outside a requested point. Diff rerun results and demonstrate one targeted detector gut in scratch. No callback execution or persistent writes on reads. |
| Validation time | Protocol separates all preparation plus complete uncached validation from producer encoding, snapshot verification, summary reduction and decode. | On the registered every-pulse full-history input, median complete validation is at most **0.75 s**, before commit and on first diagnostic read. This makes "well under a second" concrete with margin above E4's 0.32 s, replacing the rejected 7.9 s slicing design. Other required workloads report the same clock; no hidden omitted preparation. |
| Validation memory | Fix the finite workload matrix and phase sampler; include the existing 100-ID 1.5-million and 2-million fill shapes plus a long held-nonmember case. | **1,536 MiB** fresh-process validation ceiling on the registered real runs. The scale shapes and the long held-nonmember case are measured and reported against the same figure, not gated (maintainer, at acceptance). On the integrated every-pulse run, report whether validation establishes a higher process peak than its preceding execution/materialization phases, and by how much; this is recorded, not gated (maintainer, at acceptance). Report all phases, inputs and backend workspace. E4 does not yet prove the real-run ceiling for an integrated implementation. |
| Reads | Freeze full, history and point queries and their exact baseline outputs. Include forward/backward/repeated/different-instrument requests and coalesced-boundary cutoff cases. | Every-pulse later full-table median/base-median ratio at most **1.60**, reflecting M4's accepted approximately 50% penalty with measurement margin. Later history explain at most **1.05** of baseline: E4's 6.32/3.99 s does not pass. Later point explain at most **1.00 s** and first point at most **2.00 s** on the unchanged verified snapshot, including required validation/preparation. First full/history reads must not regress above **1.05** of their corresponding baseline. Record first/later latency on the other families too. |
| Publication and storage | Freeze input identities, old/new format pins, stored row categories and measurement endpoints. | Record before/after rows by table/kind (including headers, anchors, residual holds and capacity), persistent bytes, terminal build/write time, summary and validation time separately, full invocation time and memory, full-result peak and explanation latency. Demonstrate omission actually occurs on the real and broad inputs; do not claim byte/publication savings from row ratios. Record actual codec/store/fingerprint and unchanged economic/snapshot/run identities. |

The 1,536 MiB figure is a **review ceiling on named measured inputs**, not
a runtime memory limit, fill-count refusal, guarantee for every valid run,
or new D3 total-memory contract. The 2-million shape currently exceeds it;
by the maintainer's change at acceptance that is reported, not a failed
gate, and neither the fixture nor the figure changes. A complete
validator's storage scales with bars, facts, events,
anchors, headers, held-nonmember/pulse intersections and backend workspace.
Few anchors do not bound those intersections. Slicing is permitted only as
an internal validation/transfer technique covering all costly preparations
and anchor work where necessary; preserve global interval and boundary
checks across slices. It creates neither partial diagnostic trust nor a
second execution path. A universal hard byte bound is not claimed.

Proof families are P Section 6's full WS15 domain: quiet/fill-heavy;
raw/mixed/helper sizing including unchanged-integer instruction placement,
guard/rounding and zero/liquidation/unavailability; declared-session
restrictions, stale/frozen marks, terminal/lifetime effects and empty axes;
due/skipped schedules; opening/carried lots, corporate actions and continued
final fills; stop-phase INCOMPLETE prefixes, rollback, fresh restart and
committed-fold publication recovery; the registered private Sharadar
reference **and** unscheduled full-history run. Add general partial/interval
membership, exits/relisting, signed-zero residuals, tied settlements and
high-turnover/held-nonmember scale coverage. The complete-set-only prototype
may not become a new product refusal. Missing private evidence stays open
for explicit maintainer disposition, never a reported pass.

Use the shared `dev/bench/timing/` harness with one new protocol folder,
not a copy, for the later cut's before/after clocks. Pin/install each arm;
old/new formats use separately produced equivalent stores, with frozen
external oracle comparisons and no compatibility code. Use at least eight
fresh-process alternating pairs per gate cell, the harness's host checks,
frozen inputs and attempt-retention rules. Ratios compare candidate median
to base median; absolute ceilings use candidate medians from the same valid
record. Short repeatable cells use a frozen repeat count with per-call
reporting; cold first-use cells remain one call per process with the required
A/A screen, not warm repetitions. Distinguish cold snapshot opening from
first diagnostic read on an already verified snapshot; time/report both,
without charging the former to the latter's stated ceiling.

Measure Windows process peak working set in fresh processes, with phase
sampling and baseline/candidate environment recorded; distinguish process
high water from R heap and incremental allocations. Include backend memory,
owned used/allocated buffers, growth copies, terminal transfer and requested
outputs. Do not retain old-form encoder copies in the candidate memory arm,
and do not treat a backend memory limit as a process bound. Apply the seven
optimization shapes in the manual: prepare/index once, grouped checks and
typed buffers, no R loop over expanding diagnostic/event/cell collections.
Use debug-on suite verification and debug-off/on comparison as required by
the repository; those are obligations of the implementation, not commands
authorized or executed by this synthesis brief.

Open mechanical choices promoted to the cut are typed DDL/names, bounded
transfer/slice sizes and exact prepared structures, the arithmetic rule
constrained by 2.3, the precise phase sampler, and the version successor if
128 has moved. The cut may not choose a weaker logical trace, reader trust
boundary or numerical/memory gate. Additional indexes need measured access
benefit and reported byte/memory cost in the cut; the default is their omission.

## 6. Future obligations recorded

No new later-window RFC obligation is created. The numerical proof,
general-resolver coverage, safe explanation reuse and integrated time/memory
proof are immediate WS17 obligations, not horizon deferrals. Keep them in
the RFC pipeline as `Obligations open` until `tickets.yml` takes ownership
or the maintainer explicitly drops one with a recorded reason.

D7's per-stage telemetry remains in its existing separate RFC route. D6's
withdrawal creates no duty to compress reconciliation later. Richer decision
graphs, retention tiers, replay and universal arbitrary-run byte guarantees
are not authorized. The DuckDB storage defect/workaround remains entirely
outside this amendment; fewer diagnostic rows are not its fix.

## 7. Installation at acceptance

These steps describe later edits. Only the named scratch output and its
focused probe were written in this session.

1. After independent Type 1 final review and maintainer acceptance, install
   this document at `inst/design/rfc/rfc_diagnostic_records_v0_2_3_synthesis.md`.
   Record actual acceptance date, final-review verdict/link and any adopted
   corrections. Preserve the evidence limits and rejected alternatives.
2. Append Section 2's exact amendment to P with a link to this synthesis
   and acceptance provenance. Add local notices to P Sections 2, 3, 5 and
   6 pointing to the WS17 amendment; leave historical text/reasons visible.
   Record that D3 is already implemented and unchanged. Mark seeds v1-v4
   historical inputs for these decisions, not implementation authority.
3. Update the diagnostic-records RFC pipeline row and decision bridge:
   D1/D4/D5/D8/default accepted for pending WS17; D2/D3 implemented;
   D6 withdrawn; D7 separate. Remove stale language that all D4-D7 remain
   open. Link M1-M5, this synthesis Sections 2-5 and the final review.
   Until ticket ownership, name the Section 5 obligations and cut-entry
   numerical proof explicitly. Do not claim a codec or store change shipped.
4. Reconcile macro WS17's routing to those decisions and move the reserved
   LDG-3210 diagnostic repair from WS9b to WS17, with pointers from the
   per-pulse-records pipeline/decision row. Preserve Cut 41 -> WS17 ->
   final-freeze order. Do not edit a generated ticket view or historical
   ticket status; the subsequent cut's `tickets.yml` owns its work/reviews.
5. At implementation, install Section 3's contract text only with its
   passing owned behavior and actual current format numbers. Update readers,
   schema/fingerprint, attempt clearing, sequence allocation and producer
   summary together. Report identity impact and all Section 5 records in
   that cut. Acceptance itself writes no runtime code, store, contract
   version, compatibility layer or private evidence into the repository.
