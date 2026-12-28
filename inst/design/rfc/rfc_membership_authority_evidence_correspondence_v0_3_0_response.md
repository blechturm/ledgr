# Membership authority and the correspondence of decision evidence

RFC stage 3 · Response by Codex · Type 2 · 2026-12-28 · v0.3.0

**REVISE_SEED.** Keep order-independent authority and the stored commitment.
Bind the epoch boundaries, check the exact reconstruction returned by each
reader, and verify committed evidence during recovery. The installed build
demonstrates disagreements in both the SQL diagnostics and the R
availability projection. [Seed v1](https://github.com/blechturm/ledgr/blob/8242680f/inst/design/rfc/rfc_membership_authority_evidence_correspondence_v0_3_0_seed.md) ·
[Probe observations](../../../dev/spikes/membership_axis/response/observations.csv)

## 1. Representation for Cut 64

Use **`run_diagnostic_membership_epochs(run_id VARCHAR, first_ts_utc TIMESTAMP, digest BLOB NOT NULL)`**
in the run store, with primary key `(run_id, first_ts_utc)`. Check for a
finite whole-second timestamp and exactly 32 digest bytes. Store one row at
the first pulse header and at each subsequent header whose ordered member
prefix differs from the previous header's. These are run-local
boundaries, independent of how either resolver segments the facts. Use the
next row's start as the exclusive end. The final row uses `END`. Store the
empty prefix when a header contains held nonmembers only. Fixed universes
and traces with no decision headers have zero rows under this rule. An
empty strategy context without a header contributes no instrument decision to
reconstruct. A skip or pre-decision stop carries its existing physical evidence.
[Provider and timing](../contracts.md#contract-availability-provider-and-timing) ·
[Pulse schema](../../../R/db-schema-current.R#L483) ·
[Header emission](../../../R/fold-loop.R#L1068)

The digest covers the run key, both boundary coordinates, and the ordered
member IDs. There is one payload column. The ID framing carries the extent
of the list, and pulse headers already certify the total decision width. A
member count duplicates evidence. A start-only digest of IDs leaves a
deleted or moved boundary undetectable from a point at which the surviving
row still happens to name the right members. Binding the successor detects
that damage with the same stored columns. The primary key also makes each
start unambiguous. [Boundary damage observations](../../../dev/spikes/membership_axis/response/observations.csv)

### Digest rule

For a string `x`, let `F(x)` be the shortest unsigned ASCII decimal byte
length, an ASCII colon, and the exact UTF-8 bytes of `x`. Compare and join
keys by bytes. Apply no case folding or Unicode normalization. Frame
canonical instrument IDs in their supplied order, with no extra separator.
Define `second(t)` as the shortest signed ASCII decimal of the exact
whole UTC seconds since the Unix epoch, with no plus sign and with zero
encoded as `0`. LF below is the single byte `0a`.

```text
axis = lowercase_hex(SHA256("ledgr:membership-axis:1" || LF
                            || F(id_1) || ... || F(id_n)))
digest = SHA256("ledgr:membership-epoch:1" || LF
                || F(run_id) || F(second(first_ts_utc))
                || F(second(next_first_ts_utc) or "END") || axis)
```

With IDs `["A:", "é"]` the bytes after the axis prefix are
`323a413a323ac3a9`. The axis hash is
`6a95280c28d84fc8ea6584e915506e675ff8dcb9ba2814bd75eac196ab7e23ea`.
With run ID `r`, first second `0` and end `END`, the epoch hash is
`e905518a85115d020f1cd505e5c32e899b590f54af10a72f3f5ea47e065ec3df`.
Store the 32 bytes of that last value. The empty-list axis hash is
`9a1efa23634224562d127a4111ca02381e43b950ce56cb56911cd045ee986bd2`.
R and DuckDB agreed on these vectors and on the framing distinctions
between `["A", "BC"]` and `["AB", "C"]` and between the two orders of the
UTF-8 vector. [Encoding probe](../../../dev/spikes/membership_axis/response/probe.R)

### Writer, checks and lifecycle

- **Capture at P2.** Use the ordered member prefix from the context handed
  to the strategy, at the existing context and decision-record boundary.
  Associate it with the pulse that produces the header, including a
  decision segment retained by a normal incomplete fold. Retain the last
  prefix and a typed buffer of starts and axis digests. Close each row
  with the next start. Publish the relation in bounded batches with the
  pulse headers, before whole-trace validation and fold commit. Sweeps
  have no persisted diagnostics. [P2](../../../R/fold-loop.R#L408) ·
  [Terminal writes and validation](../../../R/fold-loop.R#L836)
- **Verify at commit.** Map each header to the stored epoch by predecessor
  start and to the SQL dictionary used for that pulse. Hash each used SQL
  dictionary in decoder ordinal order and compare each distinct
  `(stored epoch, SQL epoch)` association. This handles SQL epochs that
  split a producer epoch and detects a wrong list at an interior pulse.
  Require unique dictionary IDs and contiguous one-based member ordinals.
  Check relation ownership, coverage from the first header, exact header
  keys at starts, and the absence of stray rows. Preserve the existing
  extent, sequence, prices and ledger checks. Refuse missing evidence or a
  mismatch as `ledgr_diagnostic_corrupt` with run and pulse or epoch context.
  [Fold evidence](../contracts.md#contract-persistence-fold-evidence) ·
  [Axis validator](../../../R/diagnostic-decoder.R#L470)
- **Verify what each diagnostic read uses.** In the statement that presents
  reconstructed holds, verify the very `hx` and `dict` used for
  reconstruction before projecting any instrument filter or yielding an
  empty result. A point verifies the full member list at the requested
  header against the covering row and uses its successor to verify the
  boundary. It can keep the existing stored-decision shortcut for hold
  generation while verifying the relevant membership if that read uses
  it. Keep whole-trace validation where the contract requires it. The
  current validation cache keys store metadata and logical coverage and
  the decoder then builds a separate axis CTE. A hit or an earlier
  statement cannot certify that later CTE. A mismatch must reach the
  caller as a refusal, including a selective result with zero rows.
  [Validation cache](../../../R/diagnostic-decoder.R#L553) ·
  [Decoder queries](../../../R/diagnostic-decoder.R#L679)
- **Verify the R availability projection too.** `ledgr_results(bt,
  "availability")` and `ledgr_run_explain()` use a fresh R decision view
  after diagnostics. At committed decision headers, either consume the
  already verified membership or compare the full ordered member prefix
  of that view before its filter, using the same store read. Without this,
  point explanations can fail their trace-to-availability join even when
  the SQL commitment check passes. Availability at times without a
  strategy decision retains its own semantics. [Availability
  reconstruction](../../../R/availability-results.R#L549) ·
  [Explanation join](../../../R/availability-results.R#L838) ·
  [Result reads](../contracts.md#contract-result-read-surfaces)
- **Keep the held suffix and fixed order accountable.** For membership
  universes, verify that generated suffix IDs have nonzero
  decision-time net in the verified anchors, are absent from the proved
  member prefix, are unique, and in byte order after the prefix. The
  certified header width minus the proven member width supplies the
  suffix count. Check the actual ordinals and use byte-exact joins through
  projection. For fixed universes, compare the reconstructed dictionary
  and ordinals directly against the verified configured instrument
  vector. These checks use evidence the store already owns. The member
  digest alone cannot detect an extra-only reordering.
  [Full decision axis](../contracts.md#contract-availability-provider-and-timing) ·
  [Axis inputs](../../../R/diagnostic-decoder.R#L166) ·
  [Held suffix witness](../../../dev/spikes/membership_axis/response/observations.csv)
- **Recover the committed attempt.** Append and validate in the fold
  transaction. An unexpected abort rolls the relation back with the pulse
  headers. A restart without committed completion clears the relation
  with the other attempt-owned tables. A normal incomplete commit keeps
  its accepted prefix. Recovery with committed completion verifies the
  stored membership evidence before replay, repair or status publication.
  In particular, the current DONE recovery path must gain an explicit
  check. Recovery preserves the rows and never derives them from the
  reader. [Attempt cleanup](../../../R/run-resume.R#L58) ·
  [Recovery](../../../R/derived-state.R#L46)
- **Version with WS126.** Bump the already enumerated
  `ledgr_diagnostic_codec_rule_version` from `3L` to `4L` and bind the
  encoding above to codec 4. Use the same rule in per-run codec coverage.
  The encoding needs no per-row version or second format marker. WS126
  reserves the new relation and the one store schema bump, `137L` if
  `136L` is still the predecessor at the Cut 64 review. Preserve fact,
  snapshot, configuration and run identity for admitted data. The old
  format refuses with `ledgr_store_rebuild_required`. Rebuild snapshots and
  rerun from source. [Codec](../../../R/diagnostic-codec.R#L6) ·
  [Store gate](../../../R/store-gate.R#L3) ·
  [WS126 coordination note](https://github.com/blechturm/ledgr/blob/8242680f/dev/audit/ws3_ws9/ws126_format_note.md)

## 2. Failure modes and executed evidence

Windows R 4.6.1, installed ledgr v0.3.0 at integration commit `a6fe82d0`,
DuckDB 2.0.1, internal debug enabled. The probe used a sealed synthetic
three-instrument snapshot with 14 decision pulses. It captured the
strategy's inputs by condition and checked ID order, timestamps, close
prices and targets against the public flat-run diagnostics. It exercised
the candidate DDL, R encoding and comparison against `hx` and `dict` in
the installed SQL hold CTE, using disposable stores. The publication
transaction is a stand-in around the new relation. The installed recovery
control finalized a RUNNING row as DONE with zero strategy calls and
identical diagnostics. Checking the new relation inside that path remains
a cut obligation.
[Runner, checker and findings](../../../dev/spikes/membership_axis/response/probe_findings.md)

| Fault or control | Result |
| --- | --- |
| Equal-width substitution | A real run under English R collation gave the strategy `BBB` and recorded `AAA`. Under C, the strategy and public record agreed. The stand-in publication under DuckDB `nocase` refused with zero rows committed. Removing the comparison committed all four rows. |
| Later resolver or setting change | On a copied C run, `nocase` flipped the first four diagnostics from `AAA` to `BBB`. Public selective history shortened and the point became unavailable. `DESC` also changed the full output. The candidate check refused for all three scopes under either setting. A clean copy preserved the proof. |
| Decode-only reordering | Reversing SQL member ordinals in the point statement refused. With the comparison removed, the point emitted `BBB, AAA`. Reversing held nonmember ordinals left the member digest valid and emitted `AAA, CCC, BBB`. The independent byte-order check refused that suffix. |
| R projection disagreement | Changing only R collation on the C run left the SQL record at `AAA`, made the public availability plane report `BBB`, and made the point explanation unavailable. A SQL-only commitment check has no input from that projection. |
| Damaged rows | Replacing a digest, deleting the middle boundary, and moving the terminal boundary each refused on a full read and at an affected point. In the boundary cases the requested point's member IDs could still agree. The implementation owes missing initial row, null or invalid payload, orphan and restart cases. |

These are correspondence checks between the executed producer input and a
reader's reconstruction. If both resolvers make the same domain mistake,
they can agree on the wrong members. Test authority independently from
correspondence. The digest covers neither declaration attribution nor prices,
positions, targets or restrictions. Existing sealed bars, header extents,
physical residuals and anchor/ledger validation still supply their own
evidence. The proof assumes intact producer evidence and a correct check
at the output boundary. A coordinated rewrite of both inputs, a shared
encoding or capture defect, or a later projection that changes verified
keys requires other controls. A scoped point check detects damage relevant
to that point and its epoch boundary. Whole-run validation checks the rest.

## 3. Publication and read cost

Let `P` be the number of decision headers, `E` the number of producer
epochs, and `B` the total framed member bytes across producer epochs.
Publication adds `E` keys, timestamps and 32-byte payloads, plus table and
index overhead. Even a constant member list needs one row. A list that
changes at every decision needs `P` rows. At P2, comparing the actual
prefix against the previous one can cost a scan of its width per pulse.
An exact, reused ordered view can avoid that scan if the same view is
actually handed to P2. Hashing touches `B` bytes and terminal staging
needs the last prefix, compact epoch buffers and bounded append frames.
Holding lists for all pulses or resolving them again at publication would
reintroduce the shape Cut 43 removed.

Commit and full/history decode add a range match over headers, grouped
hashing over used dictionary bytes, and a fixed-size comparison per
distinct epoch pair. The selective instrument predicate does not shrink
the proof to that instrument. Point decode adds one dictionary and a
covering row with its successor. It still pays current snapshot,
membership span construction and applicable whole-trace validation
costs. A cold read can pay for both whole-trace validation and the
decoder's own comparison. An availability projection that keeps a
separate resolver also pays for verifying its vectors. The point bounds
describe logical proof work. The probe derives
successors with a window over the epoch table, and the cut must measure the
actual predecessor and successor lookup plan. On the fixture the proof
traversed 14 headers and hashed five ID
entries across four dictionaries for full and selective reads. The point
traversed one header and hashed one ID in one dictionary. Release-scale
timing and memory remain to be measured.

Use existing grouped SQL and bound the intermediate UTF-8 aggregation,
including on frequent wide membership changes. `string_agg` in the
probe can retain many large groups at once. The cut should measure the
candidate with a stable wide list, a rotating wide list and held
nonmembers on the relevant shared timing harness. Record terminal
publication, first and repeated full/history/point reads, table bytes
and validation process peaks. Cut 43's reference is a 1,536 MiB
validation peak limit on cold full reads and 0.75 s validation limits
for the unscheduled commit and first full read. Its registered clocks and
memory record still matter if the first point's axis proof itself is small.
Keep validation free of a pulse-by-member cell relation, regenerated holds
or a growing R list of dictionaries. Measure with the floor DuckDB 2.0.0
and the qualification engine. The response used 2.0.1 only.
[Cut 43 timing protocol](../../../dev/bench/timing/protocols/cut43-diagnostic-records-1/protocol.md#gates) ·
[Cut 43 evidence](../../../dev/bench/v0_2_3_cut43_diagnostic_records/README.md#timing-protocol)

## 4. Authority and the decisions before a cut

At one universe and a pair of resolved clocks, partial declarations are
positive assertions. With no complete set their union is order-independent.
With a complete set, any complete set could be applied last, so all complete
sets must agree. Each partial set must be a subset of that complete list,
because an outsider survives exactly when asserted after the last complete
set. Those conditions are necessary and sufficient. The probe forced both
orders by offsetting the knowledge clock by one second. A complete
`{AAA}` and partial `{BBB}` gave `{AAA, BBB}` or `{AAA}`. A partial
`{BBB}` inside complete `{AAA, BBB}` gave the same membership both ways.
Equivalent complete sets and the union of two partials also agreed.
[Fact authority](../contracts.md#contract-snapshot-point-in-time-facts) ·
[Investigation A and original fixtures](https://github.com/blechturm/ledgr/blob/8242680f/dev/audit/ws3_ws9/correctness_a_membership.md)

This refuses legitimate inputs when clock precision loses their real
precedence. Examples include an intraday addition and an end-of-day
complete file both labeled only by civil date, or two alternatives
intentionally staged in one universe for later selection. The former
requires evidence of distinct knowledge instants, or separately identified
universes if both interpretations are under study. The latter belongs in
separate universes. Renaming IDs or inventing a later timestamp should not
give one source authority. Early settlement also refuses a tie beyond a
particular run's window or already eclipsed before it becomes knowable.
Conflicts are identified per universe, but a bundle containing a conflict
cannot seal as submitted. This is a real admission cost of promising a
reusable, unambiguous sealed snapshot.

| Seed §9 question | Disposition before cutting |
| --- | --- |
| 1. Authority | Adopt the rule above in family settlement. Group by resolved clocks within the universe, compare equivalent complete lists and test partial containment against one representative. Use grouped membership operations. Correct the seed's fixture expectation to six refusals and three admissions. The renamed, reversed-row and generated-ID variants still contain two tied contradictory complete declarations. |
| 2. Attribution | Cite every tied declaration that actually asserts the state, including complete omissions for negative states and containing partials for positive states. Keep clocks and causes on existing evidence surfaces and deduplicate and byte-sort their evidence IDs. Require an exact evidence example with agreeing complete and partial inputs, including a negative and a later winner. |
| 3. When to refuse | Settle when the clocks are available at construction or civil resolution, and repeat admission on rows read back at seal. Require a class under `ledgr_fact_structural_conflict` with universe, both clocks and conflicting set IDs. Witness civil labels, an out-of-window tie and direct append followed by seal. |
| 4. Binding | A4 is the stored proof plus commit check, with each reconstructing query and the R availability projection covered. Require the same-width fault and its gutted control on actual committed runs, then full/history/point, explicit and held-only cases, partial/interval membership, stop, rollback, restart and interrupted DONE publication. Use the same fold for trading runs, sweeps and walk-forward to verify authority. |
| 5. Format | Bring the exact layout, codec rule and single store bump in §1 to WS126 before Cut 64 fixes its format constants. Keep membership correctness as its own reviewed workstream. Confirm the transition and owners in the cut. |
| 6. Old records | A6 requires classed old-format refusal and rebuild from source, including for previously admitted snapshots with contradictory ties. Witness the gate on old embedded and attached stores and a clean rebuild with the same identities where the facts are admitted. |

The deciding changes for seed v2 are boundary binding, the two
reconstruction sites, and the explicit check on committed recovery.
Commit-only comparison fails the copied-store witness. The revised
representation warrants Cut 64 scheduling once those obligations are in
the accepted design.
