# Cut 57 · Native snapshot design for review

Role: record, proposed decisions for Cut 57 revision 2
Status: draft, 2026-12-22. No implementation authority.
Authority: [Native Sections 3.7, 15 and 16](../rfc/rfc_native_representation_v0_2_3_synthesis.md#37-snapshot-and-dependency-removal)
and the [public field register](../rfc/rfc_inspection_reporting_api_v0_2_3_native_fields.md#7-metadata-clocks-and-provenance)
bind. Only [tickets.yml](tickets.yml) sequences work.

These are concrete proposals for independent Type 2 review. The final
field and byte manifest, cost evidence and oracle fixtures also need
Type 2 review before freezing. A new public refusal or loss of supported
evidence goes back to the maintainer. The [first review](cut_review_57.md)
records the installed defects and the controls that distinguish them.

## 1. Membership inputs and exact references

Keep `ledgr_facts_membership_snapshots()`, its existing grouping by
effective time, knowledge time and source within a universe, and both
input shapes. Compare a tuple of typed fields, never a joined string.
The group must agree on set ID, completeness, clocks including civil
declarations, and the two optional set fields below. Compare supplied
values including missingness. Default omitted optional fields to missing.
Reject conflicting declarations before expansion or deduplication.

| Input columns | One row per member | One row with `members` |
| --- | --- | --- |
| `set_source_text`, `set_source_metadata_id` | Scalar character per row, identical within the group | Scalar character per set declaration |
| `source_text`, `source_metadata_id` | Scalar character per member | Optional list-columns of character vectors, aligned by position with `members` in the same row |
| Empty declaration | Missing instrument in an otherwise valid empty declaration carries no member fields | `character(0)` members and zero-length member vectors when supplied |

Require exact lengths. No recycling a single note, inferring ownership
from equal values, or turning an empty placeholder into an assertion.
An omitted member column supplies missing values for that row's members.
Keep member and note together when sorting. Reject conflicting duplicates.
Explicit set evidence becomes `source_text` and `source_metadata_id` on the
header. Row evidence stays on each assertion. No second user table for
headers. A complete empty set keeps its own evidence.

For example, one set has explicit note “index bulletin”, members AAA and
BBB, and respective notes “filing A” and “filing B”. Reversing both vectors
together or supplying equivalent member rows must produce the same result.
Swapping just the notes changes the assertions and the hash. Removing the
bulletin leaves the header note missing even if both filings say the same
thing. A one-member list is still a list.

For [F1](cut_review_57.md),
retain the exact ordered references already available before display
formatting in [the resolver](../../../R/availability-provider.R#L100-L207).
Carry them privately to inspection. Select by kind and exact ID within
the requested universe and eligible clocks. The public `rows$evidence_ids`
remains display text. Never parse it to select evidence or derive printed
knowledge time, including session IDs with pipes. Do not ban delimiters
or repair collisions by filtering out tomorrow's rows after a split.
Reuse the selected references, with no second resolution pass or fold
payload. Return only supporting metadata links. Unknown has no positive
witness, a complete omission cites its header, a present set member cites
header and fact, and an interval cites the applicable assertion.

## 2. Source metadata and bounds

Accept an optional `source_metadata` data frame on the owning fact
constructor, including generated calendars. One row per distinct
`source_metadata_id` within (snapshot, family, scope). IDs are nonempty
character keys with bytewise comparison. Absent links are NA. A supplied
key must resolve to one row in that scope. Reject orphan, duplicate,
cross-scope and unknown fields. Apply the same rule to set and member
links. Store the table once per family scope and expose it in the owner's
metadata. Do not attach the entire table to a query for one cutoff.
Repeated evidence in different scopes may have different owners.

The initial flat vocabulary follows the [companion inputs](../../../dev/spikes/sealed_inputs/README.md#maintained-inputs).

- Character fields are `canonical_build_id`, `adapter_policy_version`,
  `translation_policy_version`, `source_membership_policy_version`,
  `source_lifecycle_policy_version`, `source_lineage_hash`,
  `knowledge_policy` and `representation_limit`. `availability_lag_days`
  is a nonnegative integer. Omitted columns are typed missing. The
  representation limit is a statement supplied by the adapter.
- Check the alternate translator's `boundary_utc` against its set instant
  before replacing the duplicate. Preserve a discrepancy for disposition
  before conversion. Keep tier, vintage, validation, original knowledge
  and action amounts in their existing typed fields. Qlcal receives
  explicit schedule source and optional shared link and text. Keep its
  generated settings and per-date overrides separately, including override
  source and knowledge. No arbitrary nested provider payload.
- Instrument inputs add optional character `provider`, `exchange_short_name`,
  `instrument_id_policy`, `source_priority` and `source_text`. Preserve
  character priority even in CSV. No interpretation or JSON parsing of
  verbatim source text. Preserve UTF-8 bytes, including empty versus NA.

For the descriptive snapshot envelope only, use the existing bounded
native record machinery under a distinct snapshot owner outside the
sealed projections. Keep ledgr header fields typed and separate from user
metadata. Preserve the existing seal-time defaults and precedence. Use
[the existing limits](../contracts.md#contract-native-parameter-identity)
per user record, root depth zero through 16, 65,536 nodes and 16,777,216
leaf elements and factor levels each. Preflight actual sizes before
materialization. No strategy parameter semantics, strategy code or user
object evaluation. Compare admitted nested names, values, temporal types,
empty and missing states against the old API before adopting these limits.
Any previously admitted shape or size that would be lost requires a ruling.
These limits do not cap fact counts, quarantine rows or shared datasets.
No nested parameter relation inside sealed content.

Price character keys at actual width against the same source, including a
single shared build, many distinct links and long notes. Measure checkpoint
size, creation, join, seal and selective reads. The integer-link projection
is exploratory. It cannot settle storage or justify a gate waiver.

## 3. Economic order

Keep the existing eligibility, late and carried clocks, stage precedence,
refusal policy and scalar ledger scan. Within a stage and due pulse use
this ascending key, with missing last at each position.

1. Entitlement instant, stable parent instrument ID, action subtype.
2. Effective instant, knowledge instant, payment instant.
3. Gross cash per parent unit, recipient instrument ID, recipient quantity
   per parent unit.
4. Completeness, gross cash validation, recipient identity validation,
   recipient quantity validation and refusal reason when applicable.
5. Fact ID solely to distinguish otherwise economically identical effects.

Compare text by unsigned UTF-8 bytes, logical false before true, times as
UTC instants and numbers by exact admitted value with negative zero before
positive zero. Use no provider fields, SQL defaults or locale collation.
Prepare once. Do not use any unavailable fact to choose which action is
eligible. Check same-parent, late and carried events, dispositions, refusal
precedence and signed-zero cases against actual booked effects. If two rows
tied before step 5 can act differently, return the counterexample before
freeze. Prove the [Section 15 transition](../rfc/rfc_native_representation_v0_2_3_synthesis.md#15-corporate-action-ordering)
independently of hash changes. No other economic deviation is allowed.

## 4. Independent byte evidence

Use [rule 5 Section 2](../rfc/rfc_snapshot_hash_rule_5_v0_2_3_amendment.md#2-proposed-bytes-and-execution)
as the delta base. Preserve bar bytes including their section domain.
Use distinct rule 6 domains for replaced projections and root version 6.
Use fixed field order, explicit null markers and lengths, typed key order,
10,000-row logical blocks and bounded batches. Hash the typed owner table
and each reference at its actual owner. Instrument rounding, counted
quarantine and off-session exclusions retain their approved coverage.
Neither display text nor incidental row position selects or identifies data.

The independent reference is test-only R built from hand-authored raw
inputs and the written manifest. Use explicit raw bytes, `writeBin` with
specified endianness and the existing SHA-256 primitive. No production
projection, encoder, SQL generator, DuckDB sort-key function, live schema
discovery or candidate-produced expectations. Reproduce unchanged rule 5
bar pins first. Compute and retain literal scalar, row, block, section and
root bytes or digests for the new manifest before production work. Review
one bar and one ordinary fact by hand through framing. Include boundaries,
nulls, UTF-8 and swapped links. A wrong expectation must fail. Keep the
production engine check separate from this reference and from store proof.
No new execution path or production fallback.

The manifest must enumerate all 16 replacements, physical owners, exact
types, key and field order, framing and domain literals, including civil
labels, instruments, invalid submitted fields and identity derivation.
It must demonstrate the proposed input shapes, metadata bounds and
order on the base controls. This note alone does not freeze that manifest.
