# Cut 57 · Field and byte manifest

Role: record, accepted WS110 specification for LDG-3418
Status: accepted. Revision 2 with the two focused patches, 2026-12-22. No shipped behavior changes here.
Authority: [Native decisions](../../../inst/design/rfc/rfc_native_representation_v0_2_3_synthesis.md#37-snapshot-and-dependency-removal),
[public fields](../../../inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_native_fields.md#7-metadata-clocks-and-provenance),
[Cut 57](../../../inst/design/ledgr_v0_2_3_spec_packet/tickets.yml).
[Base results and cost](README.md) precede this proposal.

## Admission

Adopt [input shapes, link vocabulary and economic order](../../../inst/design/ledgr_v0_2_3_spec_packet/cut57_design.md)
with the following precision. Compare fields as tuples. With row or list
inputs for one set, a set note "bulletin" with AAA/a, BBB/b yields a
header with "bulletin" and facts carrying a and b. Reverse the pairs
and expect exactly the same bytes. With no set note the header text is
NULL even for a/a. A complete empty list still has that header. Partial
omission has no negative witness. Reject contradictory set declarations
and conflicting duplicate members at construction with
`ledgr_fact_invalid_membership_set`. Collapse identical repeated rows
as today. Duplicate IDs in one members vector still fail
`ledgr_fact_invalid_membership_list`. Preserve list variant length and
ambiguity failures. Do not assign arbitrary member notes to the synthetic
row of an empty set. Require set fields even on that row to agree.

Accept the proposed optional columns (missing means typed NA) and one
optional `source_metadata` data frame per constructor. Preserve byte-exact
UTF-8 including blank text versus NA. Source and ID values must be nonblank.
Default source "user" except required status source, and "qlcal" for an
assumed generated calendar. Require explicit generated source with
evidenced knowledge. Remove the qlcal provenance argument in favor of
`source`, `source_text`, `source_metadata_id` and `source_metadata`.
Overrides inherit omitted source fields, permit explicit missing optional
evidence, and replace a full date exactly once. Preserve all declared
schedule and override inputs even when the effective values coincide.
Reject invalid links/metadata with `ledgr_fact_invalid_provenance`,
including unknown provider columns in the dictionary. Refuse removed
encoded inputs even alongside valid replacements, before column selection,
including instrument CSV, low-level paths and nested per-row provenance.
Use `ledgr_invalid_args` as parent. Retain more specific existing refusals.

Bind the [adapter handoff](../../spikes/sealed_inputs/README.md#maintained-inputs)
including the external audit. For Sharadar build use the 49-byte build ID
itself where unique, not a second dictionary. Retain 36-byte policy, source
and tier fields. Alternate membership drops boundary_utc only on equality
with effective time. Use explicit translation IDs for differing policies.
Project lifetime policy independently. Qlcal schedule and per-date links
use the owning venue. FMP instrument fields are all text, including priority
from CSV. Validate the selected universe upstream. No vendor dispatch.
Keep auditable source fields outside fold state.

## Physical owners and ordered projections

Schema 135, snapshot rule 6, family/bundle 2. Require exact markers
including each child before interpretation or hashing. See LDG-3419/20
for refusal classes. All tables below except `snapshots` have required
`snapshot_id` VARCHAR first and as first primary key component, scoped
to one parent. It never enters a section. `S` VARCHAR, `I` INTEGER,
`T` TIMESTAMP (whole UTC seconds), `D` DATE, `B` BOOLEAN, `N` DOUBLE.
Suffix ? permits NULL, subject to family validation. Names without a type
are S. No list, nested value tree or serialized record in sealed evidence.
Keys and joins bytewise, all IDs exact. Unknown or extra owners, unresolved
links, orphan rows, duplicate keys and mixed snapshots fail closed.
Use explicit key constraints and anti-joins, never an inner join as validation.

**One unsealed replacement.** Replace `snapshots.meta_json` with nullable
recorded columns in the existing row, in this order:
`created_at:T start_date:T end_date:T n_bars:I n_instruments:I
fact_family_count:I quarantined_observation_count:I price_basis:S
snapshot_hash_rule_version:I user_fingerprint:S`. Use a presence bit
per optional recorded field (integer `metadata_mask` in listed bit order
from bit 0, excluding fingerprint). Preserve authoritative top-level times,
status, counts, error and hash_rule_version separately. Store other user
entries with the [existing typed tables](../../../R/db-schema-current.R#L159-L174)
under (snapshot, snapshot_id, 0, metadata), including empty record,
pinned by user_fingerprint with the same node, count and binding checks,
always source-qualified through the snapshot catalogue for parent and
nodes, including attached reads. Relocation carries the complete owner
in the snapshot file. Never fall through to a same-ID run or temp table.
Keep all envelope fields
outside the sealed projections. In one transaction separate user and
reserved keys. The maintainer chose to keep compatible recorded values.
For example n_bars = 999L on three bars stays 999L in metadata and the
live bar_count stays 3. Require declared scalar type, allowing exact whole
finite in-range numeric to integer, UTC instants as above, basis as a
valid basis label. Do not compare recorded counts to computed counts for
admission. Register `ledgr_invalid_snapshot_metadata` under ledgr_invalid_args
for wrong types. A set mask bit with SQL NULL returns a named missing
value of the declared type. Unset means omitted and requires SQL NULL.
For a reserved field normalize NULL, zero length, scalar NA and empty
string to typed missing. Retain the presence bit on creation until the
[existing fill rules](../../../R/snapshots-seal.R#L260-L302) apply.
Return one named record in info and listing and native handle metadata,
preserve CREATED and FAILED. Keep header-only paths cheap. Execution basis
still separately validated and bound to config. No metadata can change
proof, status, actual counts or verification markers. Preserve existing
start/end presentation derived from recorded instants.

Maintainer accepted [bounded vocabulary](../../../inst/design/contracts.md#contract-native-parameter-identity)
for this optional record. Validate before splitting, no evaluation.
Depth counts list nodes 0 through 16, leaves may follow, 65,536 nodes,
16,777,216 elements and as many factor levels. Require unique nonblank
root names. Normalize explicit UTC seconds, ordinary factors, plain lists
and atomic vectors as in the existing record. With unsupported values,
fail at admission with `ledgr_invalid_snapshot_metadata` and path.
Teach unique names, matrix as values plus dimensions, ordered factor as
labels with explicit order, raw as integer bytes, UTC conversion before
submission, and external reference for very large descriptive notes.
For integer64 use explicit decimal text. For hms and difftime use numeric
seconds and record units. Supply plain list values without AsIs attributes.
Never apply those limits to observation counts.

**Fifteen sealed replacements.** The following twelve sections are
always present. Use the full table name `snapshot_` plus the name below.
Keys in parentheses are also the section ordering. Left to right fields
are the projection and physical data order unless stated otherwise.
Keep [rule 5](../../../inst/design/rfc/rfc_snapshot_hash_rule_5_v0_2_3_amendment.md#2-proposed-bytes-and-execution)
fields, types, key order and nullability before the first removed field
for bars, sets, actions, membership, lifetime, status and sessions.
Delete both JSON suffixes when present. The exact expansions follow.

`P` = `source knowledge knowledge_reason:S? source_text:S? source_metadata_id:S?`.
For status omit the already present source. For each clock f,
`C(f)` = `f_civil_date:D? f_calendar_id:S? f_timezone:S? f_venue_id:S?`.
The existing f:T is resolved_ts_utc. For an unresolved in-memory declaration
keep date only and missing resolution in civil_time, using the existing
midnight staging value for f until resolution. No labels means all four
NULL. Resolve using exactly one declared open session, open for interval
and knowledge fields, close for event fields. Require agreement with
the actual session and all four fields at seal. Preserve missing knowledge
under audit-only policy. Use `C` in the exact field order printed below.

```text
bars (instrument_id ts_utc)
 instrument_id ts_utc:T open:N high:N low:N close:N volume:N?
instruments (instrument_id)
 instrument_id symbol:S? currency:S? asset_class:S? multiplier:N? tick_size:N?
 provider:S? exchange_short_name:S? instrument_id_policy:S? source_priority:S? source_text:S?
fact_families (family scope_id)
 family scope_id family_schema_version:I knowledge:S? knowledge_assumption:S? shape:S?
 contract:S? snapshot_bound:B? upstream_vintage_bound:B? calendar_id:S? timezone:S?
 coverage_start:D? coverage_end:D? schedule_basis:S? provider:S? provider_version:S?
 calendar_name:S? adapter_normalization_version:I? declared_session_open:S?
 declared_session_close:S? schedule_source:S? schedule_source_text:S? schedule_source_metadata_id:S?
 disposition:S? invalid_observations:S? acknowledged:B? row_count:I?
source_metadata (family scope_id source_metadata_id)
 family scope_id source_metadata_id canonical_build_id:S? adapter_policy_version:S?
 translation_policy_version:S? source_membership_policy_version:S? source_lifecycle_policy_version:S?
 source_lineage_hash:S? knowledge_policy:S? representation_limit:S? availability_lag_days:I?
session_overrides (venue_id session_date)
 venue_id session_date:D status session_open:S? session_close:S? knowledge_time:T?
 source source_text:S? source_metadata_id:S?
membership_sets (universe_id set_id)
 universe_id set_id effective_from:T knowledge_time:T? complete:B C(effective_from) C(knowledge_time) P
membership (fact_id)
 fact_id instrument_id universe_id set_id:S? effective_from:T effective_to:T? knowledge_time:T? member:B
 C(effective_from) C(effective_to) C(knowledge_time) P
trading_status (fact_id)
 fact_id instrument_id effective_from:T effective_to:T? knowledge_time:T? status source precedence:I
 revision_id:S? supersedes_fact_id:S? C(effective_from) C(effective_to) C(knowledge_time) P-without-source
lifetime (fact_id)
 fact_id instrument_id effective_from:T effective_to:T? knowledge_time:T? assertion terminal_event:S?
 C(effective_from) C(effective_to) C(knowledge_time) P
equity_corporate_actions (fact_id)
 fact_id subtype parent_instrument_id entitlement_time:T? effective_time:T? knowledge_time:T? payment_time:T?
 complete:B refusal_reason:S? provenance_tier upstream_build_id:S? bar_vintage_id:S?
 gross_cash_per_parent_unit:N? gross_cash_validated:B recipient_instrument_id:S?
 recipient_identity_validated:B recipient_quantity_per_parent_unit:N? recipient_quantity_validated:B
 C(entitlement_time) C(effective_time) C(knowledge_time) C(payment_time) P
sessions (venue_id session_date)
 venue_id session_date:D effective_from:T effective_to:T knowledge_time:T? status session_open:T? session_close:T? P
observation_quarantine (physical quarantine_id, projected order below)
 quarantine_id supplied_instrument_id:S? supplied_ts_utc:T? reason source disposition
```

Owner scopes are universe for membership, venue for sessions, `instrument`
for lifetime and status, `equity` for actions and `invalid_observations`
for observation_quarantine. Derive universe_id/venue_id in family metadata
from scope. Preserve the existing family shape, knowledge/assumption and
contract labels. For actions expose sorted provenance_tiers from two
presence flags matching rows, both false for empty. For other families
those flags are NULL. Store generated-only fields only on generated
schedules. Use existing normalized HH:MM:SS and override wall labels and
their resolved session rows. Enforce coverage, closures and overrides.
Retain existing evidenced, assumed and assume_effective labels at their
respective owners, including assumed action reason knowledge_assume_effective.
No invention of knowledge when missing. Preserve source, observation
revision, evidence links and audit-only refusals. Positive lag or zero,
dictionary fields per [vocabulary](../../../inst/design/ledgr_v0_2_3_spec_packet/cut57_design.md#2-source-metadata-and-bounds).
Retain one acknowledgment header even at zero counted exclusions.

All six fact/header provenance columns become P. The five civil columns
become C groups. Return civil_time and evidence fields exactly per
[register](../../../inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_native_fields.md#4-snapshot-facts-and-quarantine--16).
Expose shared records once on family metadata and experiment headers.
For history and resolution return only links from the selected assertions
and headers and the corresponding source_metadata rows in metadata.
Exclude unselected overrides and family-wide payloads. Keep exact private
references by kind, scope and key through evidence selection and print.
Never parse display strings. Only the supporting session may supply its
printed time. Preserve ordinary rows and presentation order and keep
structured evidence off the pulse path.

## Invalid and off-session submissions

Replace original_row_json by flat `snapshot_observation_fields`, physical key
(snapshot_id,quarantine_id,field_name), plus `ordinal:I kind state text:S?
integer_value:I? number:N? flag:B? zone:S? backing:S?`. Names unique per submission,
ordinals contiguous from one. One scalar per original column, no nested
payload. On retained observations only, refuse any other kind or
nonstandard attribute (including raw, integer64, difftime, hms and list cells)
with new `ledgr_invalid_observation_field` under ledgr_invalid_args,
naming the column and kind before any write. Teach explicit decimal text
for integer64, integer byte values for raw, numeric seconds for durations, and extraction of a scalar
column for list values. Do not inspect unrelated extras of ordinary bars.
Use the same rule for off-session and invalid records. For the six required keys and optional volume use fixed positions
in the projected row below. Additional fields are stored identically and
never enter its bytes. Preserve original names, order and kind in original_row.
Use kind `character integer double logical Date POSIXct factor ordered`.
Typed missing state `na`, nonfinite `nan pos_inf neg_inf` only for double,
otherwise `value`. Only that value slot is populated. Date is numeric
epoch days, POSIXct numeric seconds with original zone, including absent
zone. Store backing integer or double for these two kinds only, restoring
storage type. An absent zone uses NULL. All other backing fields NULL. Preserve genuine fractional submissions outside the valid-bar parser.
Store factor codes in integer_value and level order once per submitted
column in `snapshot_observation_levels(snapshot_id,field_name,level_index:I,
label:S?)` keyed on first three, one-based. Distinguish zero levels and
missing codes. Each factor column has one consistent dictionary per import.
Reject malformed, extra, missing or conflicting slots, keys, ordinals,
levels or types before projecting. Counted and off-session records both
return source and disposition from the header. Require the exact existing
source ledgr_snapshot_from_df, disposition excluded or sealed_not_a_pulse
respectively and validate against the bar and session partition.

Hash only counted exclusions. Order by supplied_instrument_id,
supplied_ts_utc, reason, then encoded row bytes, NULL last. No physical
ID, ordinal, extra key, off-session descriptor or derivative in this
sort or projection. One row encodes supplied_instrument_id, supplied_ts_utc,
reason, source, disposition then seven S fields in order instrument_id,
ts_utc, open, high, low, close, volume. Only absent volume gives a NULL
field. Each present field is the lowercase hex digest H of
`LEDGR-R6-CELL:` then row(kind,state,text,integer_value,number,flag,zone,backing)
then a sequence of row(level_index,label) in level order for factors only.
This uses typed binary rows below, never saved strings. No hidden ID link
in these bytes. Excludes extras even from ordering. Validate all slots
before hashing in bounded work. Malformed stored observation fields
raise `ledgr_snapshot_observation_invalid` under ledgr_invalid_state.
Use `ledgr_invalid_facts` on invalid supplied objects, and
`ledgr_snapshot_fact_evidence_invalid` under ledgr_invalid_state for
corrupt stored typed evidence in place of the old JSON condition. Off-session bars remain covered by bars.

## Bytes and identity

Use the [rule 5 scalar, row, list and block grammar](../../../inst/design/rfc/rfc_snapshot_hash_rule_5_v0_2_3_amendment.md#2-proposed-bytes-and-execution)
literally. S incremented bytes and zero terminator, I big-endian signed
biased, D and T signed biased 64-bit days/seconds, B 00/01. IEEE doubles
and trailing signed-zero mask exactly there, including on one-number cells.
Row is 01 followed by values tagged 01 or NULL 02 and mask when applicable.
List is 01, concatenated rows, 00. Sort text as unsigned UTF-8 bytes.
H = SHA-256 lowercase ASCII hex. Literal domains ASCII, no NUL.
10,000 rows per logical block except final, physical batches up to 400,000
on whole blocks, strict increasing unique keys except equal projected
exclusions retain multiplicity. SQL for bars and ordinary facts, bounded
typed validation outcomes before digest use. Preserve qualified references,
key and endpoint checks, caller settings, NaN handling and refusals under
rule 5. Check backend bytes before reuse. No error-text decoder.

Use `LEDGR-R6-BLOCK:` and `LEDGR-R6-SECTION:` replacing R5 in rule 5
for every section except bars, including instruments and counted exclusions.
For instruments first round multiplier and tick_size in R exactly as today
to 8 decimals and normalize signed zeros. Same row grammar after that.
Bars keep both R5 domains and every byte. Zero rows means zero blocks.
Sort all twelve full names bytewise. Root is H of `LEDGR-SNAPSHOT`,
06 00 00 00, then colon-separated name and section digest pairs as in
rule 5. No paths, snapshot ID, envelope, experiment or execution settings.

For these other hashes concatenate the literal prefix and bytes below.
A single row is not wrapped in a list. A digest substring counts hex digits.
Use bounded bulk operations over facts. No R digest loop over assertions.

- Set without explicit set_id uses `set_` plus first 24 of
  H(`LEDGR-R6-SET:` + row(effective_from,knowledge_time,source)), scoped
  by universe. Preserve the existing grouping on staged instants and
  require matching civil declarations. User set IDs retained bytewise.
- Fact uses `fact_` plus first 32 of H(`LEDGR-R6-SUPPLIED:` +
  row(family,source,supplied_id)) for nonempty source IDs. Else first 32
  with same output prefix from H(`LEDGR-R6-ASSERTION:` + row(family,scope_id)
  + projected fact row without fact_id). As on base compute before
  resolution and status relinking. Use staged instants and original civil
  dates with missing resolution fields. Snapshot members have no supplied
  fact ID. Keep supplied, generated and canonical IDs distinct. Resolve
  supersedes_fact_id through the same-source unique supplied map, otherwise
  require an exact canonical target and validate the forest. Preserve
  identical-assertion deduplication and incompatible-ID refusal.
- Quarantine uses `quarantine_` plus first 32 of H(`LEDGR-R6-REJECT:` +
  row(supplied_instrument_id,supplied_ts_utc,reason,source,disposition) +
  concatenated row(field_name,cell_digest) sorted by field name, extras
  included). Duplicate invalid identities refuse. Off-session ID unchanged
  `off_session_` + instrument + `@` + UTC YYYY-MM-DDTHH:MM:SSZ.
- Family integrity is H(`LEDGR-R6-FAMILY:` + row(2L,family,scope_id) +
  the root-style manifest of only the rows owned by that (family, scope_id)).
  Use full table names, restricted counts and block numbering from zero.
  Each such manifest includes fact_families filtered to its single header,
  source_metadata filtered on both keys and exactly its data tables:
  membership_sets and membership filtered by universe, sessions and
  session_overrides filtered by venue, or the sole table of the same name
  for status, lifetime or actions. No bars, instruments, unrelated scope
  or derived family hash in the projection. observation_quarantine is a
  store-only declaration, never an R fact family or bundle input. Its
  header goes in the snapshot fact_families section and only the counted
  projection above in observation_quarantine. No separate family digest.
  Use canonical section order even on empty sections,
  and current staged or resolved values. Bundle is H(`LEDGR-R6-BUNDLE:` +
  list of row(2L,family,scope_id,family_hash) sorted by family then scope).
  Check integrity before civil settlement, rehash affected families after.
  Never rederive fact IDs from settled values. No fallback or dual encoder.

## Economics and proof

Adopt [the full five-part key](../../../inst/design/ledgr_v0_2_3_spec_packet/cut57_design.md#3-economic-order)
exactly, including NULL last on each term, unrounded amounts and sign of
zero. Use an explicit secondary sign rank within each numeric term,
before advancing to the next term. Radix sorting alone ties both zeros.
Compare refusal_reason as stored. Keep the existing entitlement,
cash, acquisition, quantity and refusal stages and selection rules. Rank
once, preserve relative order within due groups and scalar ledger replay.
Preserve all ordered affected parents and source_fact_ids on cash refusal,
not only the first one. Same-parent duplicate dispositions already refuse.
An unexplained divergence, including tie-sensitive non-action evidence,
blocks WS111. Check each derived identifier through config, candidate,
reproduction, recovery and promotion. No version changes beyond Cut 57.

[Oracle](oracle.R) uses handwritten rows and a test-only raw R grammar.
Challenge against unchanged bar pins first, then an empty manifest and
populated owner/link and bar cases. Pin row, scalar, block, section and
root evidence including a source mutation, crossed links and 10,001 rows.
Review predictions before retaining them. Test corruption at the switch
apart from runtime engine checks. No schema discovery or production writer.
