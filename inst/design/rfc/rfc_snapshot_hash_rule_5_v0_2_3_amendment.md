# Focused Amendment: Snapshot Hash Rule 5

Role: record, focused rule-5 amendment.
Status: amended 2026-12-21.
Authority: accepted rule 5, amended by Cut 51 in Section 3 only.
Amendments: 2026-12-21 [portable experiments, Section 7](rfc_snapshot_portability_v0_2_3_synthesis.md#7-amendments-to-accepted-texts).
The maintainer accepted revision 2. Cut 51 implements the recovery change.

**Original decision.** Revised after [Type 2 review](rfc_snapshot_hash_rule_5_v0_2_3_amendment_review.md).
[focused confirmation](rfc_snapshot_hash_rule_5_v0_2_3_amendment_confirmation.md)
returned `PASS_AFTER_PATCHES`; the four document patches are applied.
Accepted by the maintainer on 2026-12-07; implemented by Cut 33 /
LDG-3328, closed 2026-12-08. Rule 5 is current on the v0.2.3 release branch.
**Author:** Codex, for maintainer adjudication. **Date:** 2026-12-06.
**Parent authority:** [snapshot verification synthesis](rfc_snapshot_verification_policy_v0_2_2_synthesis.md)
and the [Snapshot Contract](../contracts.md#contract-snapshot-identity-and-verification).
**Route:** [WS14 first bounded pass](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws14-performance-convergence-checkpoint).
The proof still covers the full sealed snapshot. The value identity is
stricter: bars preserve exact stored doubles, including signed zero,
instead of rounding to eight decimals and folding zero as rule 4 does.
Ordinary fact doubles move from canonical JSON numbers to exact admitted
binary64 values. Instrument rounding, quarantine scope, admission and
execution values do not change.

## 1. Decision and evidence

Compute the bar and ordinary fact block and section digests inside DuckDB
using bounded binary blocks and SHA-256, with no extension. Keep instrument
hashing and counted quarantine in R. R also assembles the small section
manifest, compares the root and owns the verification proof. No covered bar
or ordinary fact rows move into R just to be verified. No other ledgr hash
moves.

This replaces the previous SQL text format in this draft. It keeps the
decisions on instrument rounding and admitted fact values. Keep the
native-packer R hybrid with `digest` as a performance comparator, not a
second encoder or fallback for rule 5.

**Maintainer decisions (2026-12-07).** Keep the binary DuckDB candidate,
conditional on the runtime byte check in Section 3 and installed comparison
in Section 4. Reassess the dependency on DuckDB's encoder before the first
CRAN release. At default threads, installed rule 5 must beat installed
rule 4 on Sharadar by more than measured timing noise, with no peak RSS
increase. A one-thread loss against installed rule 4 returns to the
maintainer for explicit disposition; no thread minimum or codec switch.
This settles the two design choices, not acceptance of the amendment.

Three paired fresh processes per setting on installed `71d2684c`,
Windows R 4.6.1 and DuckDB 2.0.1. Cold wall includes the connection and
first use. Each arm computed its own prototype root on the same read-only
Sharadar store (5,481,906 bars); the roots are not interchangeable. Times
and peak working sets are medians, from two matched comparison matrices.

| DuckDB threads | Native-packer R hybrid | DuckDB binary |
|---|---:|---:|
| 1 | 7.41 s / 1,321 MiB | 12.24 s / 1,056 MiB |
| 4 | 6.91 s / 1,331 MiB | 5.78 s / 1,077 MiB |
| Unset (observed 16 on this host) | 6.85 s / 1,359 MiB | 3.70 s / 1,137 MiB |

Against the R prototype, binary SQL took 46% less time and 222 MiB less
RSS at default threads, and 65% longer at one thread. Neither arm is
shipped rule 4 or an installed rule-5 verifier. The prototypes used
read-only opens, disabled the temporary directory and disabled extension
autoload and install. The installed comparison uses the normal opener;
its spill and connection costs may differ. No paired one-thread result
against installed rule 4 exists in these records.

Windows and Ubuntu on DuckDB 2.0.1 agreed on all 590 Sharadar SQL block
digests and the full prototype root, with physical batch sizes of 400,000
and 200,000 respectively. They agreed on the tiny root too. On each
platform a separate R encoder matched 17.3 MB of actual bytes across
40,000 sampled Sharadar bar, membership, corporate-action and session
rows, four of the eight SQL-hashed tables. Both OS runs used the same
x86-64 host and store (Ubuntu via `/mnt/e`); no macOS or arm64 result is
claimed. Public synthetic comparisons passed on DuckDB 2.0.0 and 2.0.1 on
both platforms: 65,567 numeric cases, ten timestamp endpoints, and a
mixed typed block. These include signed zero, subnormals, and infinite
DATE and timestamp refusals. This checks the tested versions, not a
DuckDB promise about the bytes of its sort keys on future versions.

Research records and code (paths under ledgr-research `.scratch/`; only
aggregate records or public synthetic inputs are shared):

- `.scratch/ws14-verification-default/summary.csv` (unset threads).
- `.scratch/ws14-verification-thread-budget/summary.csv` and
  `worker-isolation.csv` (one and four threads, and two real workers).
- `.scratch/ws14-duckdb-binary/` (independent byte oracle, synthetic cases,
  sample digests, and per-block root evidence on both platforms).
- `.scratch/ws14-duckdb-bounded-followup/benchmark.R` (`bounded_select`
  and `small_select`), `ws14-duckdb-no-extension-spike/{codec,run}.R`,
  and `ws14-duckdb-fingerprint-spike/fingerprint.R` supply batching,
  projections, and the two retained R sections. `ws14-duckdb-codec-versions/probe.R`
  supplies numeric cases. `ws14-typed-bar-spike/` supplies the peak sampler.
- The R comparator entry is `.scratch/ws14-r-hybrid-options/run.R`,
  building on `ws14-r-hybrid-packer-spike/run.R`,
  `ws14-hybrid-backend-spike/run.R`, `ws14-hybrid-hash-spike/spike.R`,
  and `ws14-r-serialize-spike/spike.R`. The latter reuses the bar and
  fact kernels in `ws14-r4-one-buffer-spike/`, `ws14-typed-bar-spike/`,
  `ws14-typed-fact-spike/` and `ws14-fact-copy-spike/`.
- The tiny cross-platform root used the public synthetic store at
  `.scratch/ws14-openssl-dense-spike/tiny.duckdb`.


## 2. Proposed bytes and execution

**Coverage and order.** Use the sealed schema and fixed projections below,
not columns discovered by enumerating a live table. Validate the expected
types. Do not hash snapshot ID, envelope metadata, or location. Covered
values retain their existing ingest/seal admission rules; hashing must not
silently coerce invalid evidence. Never use a SQL plan's incidental order.
Instrument IDs and text keys sort by unsigned UTF-8 bytes; UTC timestamps
and dates sort by their values. Compare text as UTF-8 BLOBs, including in
range predicates. Specify `ASC NULLS LAST` on every ordering term in
range planning, row numbering, block list and section aggregation; never
inherit caller order, collation or NULL defaults. Markers alone do not
prove a projection has the expected primary keys. Rely on key constraints
only where confirmed on the actual source catalogue; otherwise check
nonmissing and unique keys at the encoder boundary. In either case, check
the batch endpoints and prove canonical positions across boundaries.

**DuckDB projections.** These are the row fields in encoding order. Key
tuples are the current keys after excluding snapshot ID:

| Table | Sort key | Fields, in order |
|---|---|---|
| snapshot_bars | instrument_id, ts_utc | instrument_id, ts_utc, open, high, low, close, volume |
| snapshot_fact_families | family, scope_id | family, scope_id, family_schema_version, metadata_json |
| snapshot_membership_sets | universe_id, set_id | universe_id, set_id, effective_from, knowledge_time, complete, civil_time_json, provenance_json |
| snapshot_membership | fact_id | fact_id, instrument_id, universe_id, set_id, effective_from, effective_to, knowledge_time, member, civil_time_json, provenance_json |
| snapshot_trading_status | fact_id | fact_id, instrument_id, effective_from, effective_to, knowledge_time, status, source, precedence, revision_id, supersedes_fact_id, civil_time_json, provenance_json |
| snapshot_lifetime | fact_id | fact_id, instrument_id, effective_from, effective_to, knowledge_time, assertion, terminal_event, civil_time_json, provenance_json |
| snapshot_equity_corporate_actions | fact_id | fact_id, subtype, parent_instrument_id, entitlement_time, effective_time, knowledge_time, payment_time, complete, refusal_reason, provenance_tier, upstream_build_id, bar_vintage_id, gross_cash_per_parent_unit, gross_cash_validated, recipient_instrument_id, recipient_identity_validated, recipient_quantity_per_parent_unit, recipient_quantity_validated, civil_time_json, provenance_json |
| snapshot_sessions | venue_id, session_date | venue_id, session_date, effective_from, effective_to, knowledge_time, status, session_open, session_close, provenance_json |

**Binary block payload.** Specify the tested subset of DuckDB's
`create_sort_key` byte grammar below. The reference is the independent
R encoder for these bytes, not whatever a future DuckDB build emits.
The SQL packs one ordered list of positional rows to a BLOB and hashes
the block's framed bytes with SHA-256.

- A block list starts with byte `01` and ends with `00`. Each present
  row starts with `01`, then emits its fields in the declared order.
  Each nonmissing field starts with `01`; a missing field is just `02`.
- VARCHAR emits the exact UTF-8 bytes, each incremented by one, then
  `00`. Empty text still has the terminator and differs from missing.
  No case folding or Unicode normalization. Stored civil-time, metadata
  and provenance JSON is covered as text, not reformatted in SQL.
- INTEGER emits signed 32-bit big-endian bytes with the high sign bit
  flipped. BOOLEAN emits `00` or `01` after the presence marker.
- TIMESTAMP emits signed whole UTC epoch seconds, and DATE emits signed
  whole days from 1970-01-01. Both use 64-bit big-endian bytes with the
  high sign bit flipped. Explicitly refuse infinite dates or timestamps,
  and reject a nonzero timestamp microsecond remainder before dividing.
  Invalid clocks and dates use `ledgr_snapshot_hash_invalid_timestamp`.
- DOUBLE starts from the stored IEEE binary64 bits, in big-endian order:
  flip the high sign bit for a nonnegative value and invert all bytes
  for a negative nonzero value. Encode both zeros as positive zero in
  the field. For a row with doubles, append one present signed
  8-bit integer (high sign bit flipped), whose bit `j` is set when
  double field `j` in projection order contains negative zero, counting
  from zero. This preserves both signed zeros without rendering numbers
  as text. The nonnegative signed-byte mask supports at most seven double
  fields in a row; the fixed projections fit. No rounding of bars or
  ordinary fact doubles.
- Bar NaN and infinity refuse before encoding; admitted fact NaN remains
  missing and fact infinities refuse. Unsupported types and non-finite
  numbers that must refuse use `ledgr_snapshot_hash_encoding_invalid`.
  Preserve the existing `ledgr_invalid_state` parent and key-order and
  quarantine conditions. Translate only exact private DuckDB error
  sentinels (not substring matches) into these conditions. Preserve other
  DuckDB errors and invalidate the affected proof on failure.

Logical blocks have 10,000 rows except the final partial block, with
zero-based block indices. `Hhex` is SHA-256 written as 64 lower-case
hexadecimal ASCII bytes and `||` is concatenation. Counts and indices in
the framing are decimal ASCII; the payload is binary.

```text
block = Hhex("LEDGR-R5-BLOCK:" || table || ":" || block_index || ":" ||
             block_rows || ":" || binary_rows)
section = Hhex("LEDGR-R5-SECTION:" || table || ":" || table_rows || ":" ||
               block_count || ":" || block_digests_in_order)
```


Block digests have no separator; an empty table has zero rows, zero
blocks and no concatenated digests. Empty and nonempty ordinary tables
are always represented by their sections. The labels above are literal
byte domains, not configurable settings.

**Two R sections.** Use the current sealed instrument section byte for
byte, including its existing field order, domains, and eight-decimal
rounding and signed-zero normalization for multiplier and tick size.
Bar doubles, by contrast, identify the exact stored values. Do not retain
a complete rule-4 encoder just to share this component. The canonical
ordering rule applies to these sections too: the instrument SQL read
uses the explicit bytewise order above, and the R quarantine projection
sorts UTF-8 keys by byte order, not session collation. Caller defaults
cannot change the root or cause an otherwise valid stream to refuse.

Counted quarantine uses the current JSON bar-key projection and existing
malformed-evidence refusals. Exclude derived off-session rows, the stored
quarantine ID and extra supplied bar keys. Sort by supplied instrument
ID, supplied time, reason, projected original row and provenance, with
missing last. Tied rows have the same covered values. Use the existing
canonical fact-frame JSON on this projection, with `[]` when empty:
`Hhex("LEDGR-R5-QUARANTINE:" || UTF8(canonical_frame_json))`.
This is the existing R JSON path on the narrow exception, not the
DuckDB JSON extension or a new JSON envelope for ordinary facts.

**Root and batching.** Sort the ten section names bytewise. Form a manifest
with `table_name || ":" || section_hex` for each, separated by one colon
with no final separator. The root is
`Hhex("LEDGR-SNAPSHOT" || le32(5) || manifest)`, where `le32(5)` is
`05 00 00 00` and the domain has no terminating NUL. The root envelope
and the new block, section and quarantine domains replace the measured
`WS14-*` prototype domains. The `proto:` roots are not production pins.

Batch bar and ordinary fact queries physically, up to 400,000 rows per
execution batch. Non-final batches contain whole logical blocks and may
be smaller, in multiples of 10,000 rows. Obtain boundary keys from a
key-only plan. Restrict each query to its disjoint, half-open key
range before numbering rows and collecting binary blocks. Do not select
and re-sort the full history of an instrument that straddles a boundary.
Retain only section or block digests between batches. A table that fits in
one batch does not need a range plan. The new binary path did not measure
an ordinary fact table above the cap; the cut must demonstrate it. The
row cap is not a process memory promise. Execution batch size, physical
insertion order, thread count and chosen valid query plan cannot enter
identity. No extension install, load or network access on this path.

**Thread policy.** Snapshot hash rule 5 never sets `threads`. Hash on the
instance used by the normal store or caller-owned connection, including
the run-store instance with the snapshot attached in split mode. A fresh
instance gets DuckDB's default; a previously configured instance keeps
its budget. `SET threads` also affects sibling connections and a live
file may refuse reopening under different settings. No second instance,
public knob, worker tuning or codec switch. Several fresh processes can
each use the host's available cores. In the synthetic two-worker probe the
parent verified once and workers did not open the store or inherit proof.
The harness opened the verifier instance and later reopened at one thread;
that does not prove a caller's live instance is unchanged by production.
Time parent verification separately from sweep worker execution.


## 3. Proof and format boundary

Accepted amendment 2026-12-21, [implemented by Cut 51](../contracts.md#contract-result-reconstruction).
See [explicit recovery](rfc_snapshot_portability_v0_2_3_synthesis.md#explicit-recovery)
for the fresh proof required before writing. Rule-5 bytes and ordinary verification remain unchanged.

The current hash-rule marker becomes 5 and the store schema moves to its
next version (128 from this baseline); refresh the format fingerprint
and its pins. Previous stores refuse through `ledgr_store_rebuild_required`.
In a current store, a missing or non-5 marker refuses through
`ledgr_snapshot_hash_rule_unsupported`. No old-rule encoder, migration,
legacy reader, missing-marker default, fallback or automatic reseal.
Rebuild separately from source. Snapshot-derived run and session IDs
can change; execution data and economics must not.

Cold verification still reads the whole covered snapshot, regardless of
scoring window. R still compares the result before snapshot-dependent rows
can affect an output. Keep the three read classes, forced verification,
and process-local reuse keyed by PID/generation, snapshot store (also in
split mode), ID, root and rule. Only committed seal or successful complete
verification may establish proof. Keep invalidation on failure and the
existing in-memory restriction. No sidecar, stored row digests relied
on as proof, new trust boundary or verification bypass. Policy/config,
feature, run and other ledgr hashes stay where they are.

**Engine compatibility check.** Before the first rule-5 seal or complete
verification in a process, run fixed public literal inputs through the
same DuckDB encoding and SHA-256 built-ins used on real data. Compare raw
bytes and a digest with literal pins authored from the independent R
oracle. Cover every used field type, missing and present fields, signed
zero, a non-ASCII long string and list/row framing with multiple rows.
Run the check on the operation's instance after the existing format and
marker guards and before a seal can write a root or a cold check can
accept one. Cache only a successful check for the loaded engine in the
current PID/generation, not per snapshot or as a durable record. A byte
or digest mismatch refuses with `ledgr_snapshot_hash_engine_incompatible`
(parent `ledgr_invalid_state`), not a corrupt-snapshot error. It establishes
no proof; retain the normal affected-entry invalidation and never fall
back to R. This small check detects drift in the pinned cases; it does
not replace the wider CI byte and root pins.

The SQL must bind the actual built-ins under the caller's catalogue,
including `create_sort_key`, `sha256` and the bytewise text-key conversion.
Prove that a caller's functions cannot substitute an encoding or digest
on a later connection after the process check is warm. If built-in
binding cannot be assured, fail closed before using the affected path and
return the design to the maintainer; do not broaden the trust boundary.

## 4. Detecting evidence before adoption

1. **Bytes.** Freeze literal public scalar, row, section and root pins,
   including one bar and one ordinary fact block authored independently
   of the SQL producer. Include a block boundary and an execution batch
   boundary, empty tables, non-ASCII and delimiter-bearing text, missing
   versus empty, both signed zeros, adjacent doubles, subnormals, UTC
   endpoints, whole DATEs and counted versus derived quarantine. Pin the
   exact current R instrument section including a rounding half-step.
   Run raw-byte and production-root pins on Windows and Ubuntu with the
   minimum and current DuckDB versions. Build each public store from the
   same raw sources on each platform. Detect drift on engine upgrades;
   never refresh expected bytes simply to make a new version green. The
   installed CI obligation uses the two release CI platforms; the spike
   does not establish macOS or arm64 support.
2. **Scope and refusals.** Pin the inherited marker, proof and refusal
   behavior. Refuse both infinite DATEs, infinite or fractional times,
   malformed counted quarantine and bad type/numeric/key evidence.
   Show a covered bar or fact clock mutation is caught on a cold open
   outside the scored window. Vary thread count, physical order and
   execution batching without re-keying, including a large ordinary
   fact table. Inject a changed engine byte and show that seal commits no
   root and cold verification refuses with the compatibility condition,
   without populating proof. Repeated eligible operations in the same
   process run a successful engine check only once; a fresh process
   starts cold. Use nondefault order, collation and NULL settings on
   borrowed connections for seal and verify; the root must be canonical
   without changing the settings. Verify built-in binding also when the
   compatibility check is already warm. Record a private source rebuild
   and compare its economic outputs to the separately sealed baseline;
   no private rows exported.
3. **Growth and memory.** Include boundary planning and all physical
   batches in the clock. Preregister one DuckDB thread for both installed
   arms on the growth lane; this is a harness control, not a product
   setting. Gate the endpoint growth exponent at 1.10 over
   0.5M, 1M, 2M and 5M bars for both instrument-major and date-major
   physical order. Separately run at least three sizes of an ordinary
   fact table, including a multi-batch size above 400,000 rows, with the
   same exponent limit. Register sizes, order and method before timing.
   Report planner time, total cold wall and peak RSS against installed
   rule 4 and disclose spill, if any. Report dense and large-fact cold
   wall and memory separately from Sharadar. The bounded SQL query is
   not a one-block or whole-process memory guarantee.
4. **Installed clocks and adoption.** Keep the fact-free 128-bar shape
   and a small facts-bearing shape, with fresh installed rule-4 versus
   installed rule-5 processes and same-source stores for each rule. Use
   `ledgr_snapshot_open(..., verify = TRUE)` after loading ledgr; include
   connection, the engine check and first use. Register at least 12
   alternating pairs per tiny fixture and a same-build A/A run. Median
   absolute A/A paired difference must be at most 5 ms, and the paired
   median slowdown at most 10 ms per tiny fixture. An inconclusive or
   missed result returns to the maintainer.

   On the same registered host, compare installed rule 5 with the actual
   installed rule 4 from `71d2684c` on separately sealed Sharadar stores
   from the same source. Keep hardware, affinity, dependencies, open
   path and paired sampling the same. In the primary default-thread
   arm, the median paired cold wall saving must exceed the preregistered
   same-build A/A noise (median absolute paired difference); median peak
   RSS must not exceed rule 4. Use alternating fresh processes and
   preregister the paired repeat count and noise protocol. A tie,
   inconclusive result or miss does not pass. Measure both installed
   arms also at one and four threads via the benchmark harness, not a
   product setting. Report **any** one-thread median slowdown against
   rule 4 to the maintainer, including its size and noise; never assume
   an exception or substitute the R hybrid result. No hosted or
   test-suite timing gate.
5. **Thread isolation.** Confirm by source inspection that the verifier
   and its open path never set or override `threads`. Check a caller's
   existing connection and its sibling before and after the real public
   seal/verify path, and the run-store instance in split mode. Keep the
   worker witness: one parent verification, no worker open or proof,
   identical results and unchanged worker settings. Probe-only evidence
   does not certify the installed candidate.

## 5. Alternatives and routing

- **R hybrid:** the native-packer comparator wins at one thread, but
  takes more cold time and RSS at the DuckDB default on Sharadar. Preserve
  it as comparative evidence, not a per-machine encoder or fallback.
- **SQL decimal or hex text:** text casts do not bind an independent
  portable grammar. The exact hex formatter was portable in the probe
  but too expensive. Use binary framing instead.
- **SQL JSON or one-shot SQL:** extension loading hurt tiny opens, and
  one-shot grouping retained far more live data. Neither is a fallback.
- **One-buffer rule 4:** the best byte-preserving comparator; not a second
  implementation bundled into rule 5.
- **Generic cast of a whole row, unordered MD5 or summed row hashes:**
  insufficient byte framing, stability or identity guarantees. A checksum
  is not proof against wholesale replacement of both content and root.

The [Type 2 review](rfc_snapshot_hash_rule_5_v0_2_3_amendment_review.md)
and [focused confirmation](rfc_snapshot_hash_rule_5_v0_2_3_amendment_confirmation.md)
record the changes above. Upon acceptance the following map supersedes
only the named parent choices for rule 5, not rule 4's shipped behavior.

| Parent synthesis | Superseded for snapshot hash rule 5 only | Retained |
|---|---|---|
| D1 and Section 3.1 | SQL computes ordinary bar/fact bytes and digests under Sections 2-3; bars no longer round and ordinary facts use binary doubles. | Independent R byte oracle, R instrument rounding, counted quarantine, canonical order, logical blocks and root framing by rule. |
| Section 4, DuckDB rejection | Reconsider placement for binary SQL with an R oracle and a runtime byte check; installed evidence must pass Section 4 above. | Typed text remains rejected; the one-thread cost concern is not waived. |
| D8 and Section 6, gates 3-4 | The former one-thread 1.5 us/bar cap and R encoder-share report give way to the installed one-thread comparison and explicit maintainer disposition for a loss. Use this amendment's cold/noise, growth and peak-RSS gates; SQL batches replace the R one-block retention requirement. | Other proof, failure-sensitivity and end-to-end gates; explicit memory and planner-time evidence. |
| D9 and Section 9, placement and fact projection | This focused amendment decides this rule's placement within WS14, without a separate general placement RFC; measure the changed fact path. | The broader placement question, all other hashes and unrelated proof/reader obligations. |

The dated parent notice, [decisions bridge](../decisions.md#snapshot-hash-rule-5),
pending contract note and [Cut 33](../ledgr_v0_2_3_spec_packet/tickets.yml)
route this decision. The WS13 release-certification owner records the
reassessment before the first CRAN release; determine whether DuckDB
upgrades can break rule-5 use and whether to retain the dependency.
LDG-3328 owns Section 4 and replaces the pending contract note when rule 5
lands. The separate LDG-3329 measures metadata cleanup and records the
Sharadar and dense reprofile before any bounded history or sweep reuse cut.
The maintainer accepted Cut 33 separately on 2026-12-07; implementation
is gated by its tickets.

**Revision note (2026-12-06):** the prior Type 2 review and maintainer
resolution supported vectorized R, unchanged instrument rounding and
unchanged fact admission. The first SQL draft proposed a text codec.

**Revision note (2026-12-07):** advance binary DuckDB with default thread
behavior. The independent R byte check and same-store portability passed,
and the default-thread head-to-head favored SQL for time and RSS. The
prior instrument and fact-admission decisions stand. Rule 4 remains
current until a reviewed rule is accepted and implemented.

**Review revision (2026-12-07):** record the two maintainer decisions;
add fail-closed engine compatibility, explicit bytewise SQL ordering,
bounded growth and installed comparison gates, and the supersession map.
Clarify the thread policy, the stricter value identity and the limits of
the prototype records. Bring back any installed one-thread loss.

**Confirmation patches (2026-12-07):** complete the comparator pointers,
name the retired one-thread cap, preregister the one-thread growth lane,
and apply canonical order to the two R-section reads as well.

**Acceptance (2026-12-07):** the maintainer accepted after confirmation
and P1-P4. Rule 5 remains pending implementation and adoption evidence.
