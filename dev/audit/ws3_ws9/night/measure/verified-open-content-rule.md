# Verified-opening common content

The registry selects v2 for `sharadar` and v1 for `tiny_bars`,
`tiny_facts` and `large_facts`. Both formats use the same rule for a
given fixture and must have equal digests.

## Common-content v1

`verified_open_content()` in the draft workload implements this rule for
schemas 134 and 137. Each query filters exactly the supplied snapshot_id.
The digest covers these explicit fields (field order below is immaterial):

| snapshot_ table suffix | Fields |
| --- | --- |
| bars | instrument_id,ts_utc,open,high,low,close,volume |
| instruments | instrument_id,symbol,currency,asset_class,multiplier,tick_size |
| fact_families | family,scope_id |
| lifetime | fact_id,instrument_id,effective_from,effective_to,knowledge_time,assertion,terminal_event |
| membership | fact_id,instrument_id,universe_id,set_id,effective_from,effective_to,knowledge_time,member |
| membership_sets | universe_id,set_id,effective_from,knowledge_time,complete |
| trading_status | fact_id,instrument_id,effective_from,effective_to,knowledge_time,status,source,precedence,revision_id,supersedes_fact_id |
| sessions | venue_id,session_date,effective_from,effective_to,knowledge_time,status,session_open,session_close |
| observation_quarantine | quarantine_id,supplied_instrument_id,supplied_ts_utc,reason |
| equity_corporate_actions | fact_id,subtype,parent_instrument_id,entitlement_time,effective_time,knowledge_time,payment_time,complete,refusal_reason,provenance_tier,upstream_build_id,bar_vintage_id,gross_cash_per_parent_unit,gross_cash_validated,recipient_instrument_id,recipient_identity_validated,recipient_quantity_per_parent_unit,recipient_quantity_validated |

Sort table suffixes and field names in ascending ASCII byte order. For each
value, TIMESTAMP becomes signed integer microseconds since the Unix epoch
using DuckDB epoch_us(), DOUBLE becomes printf('%.17g', value) with either
signed zero normalized to zero, and other types use DuckDB CAST AS VARCHAR
(DATE is YYYY-MM-DD, BOOLEAN is true/false, integers are decimal).
Encode that text as UTF-8 bytes and then uppercase hexadecimal. A NULL is
the ASCII token `N;`; a non-NULL is `V<hex character count>:<hex>;`.
Concatenate field tokens with no separator and SHA-256 the resulting ASCII
row string, yielding lowercase hex. Sort these row hashes ascending, retain
duplicates, concatenate without separators, and SHA-256 again; an empty
table hashes the empty string. Thus physical row order never matters.

One section line is `suffix|field:TYPE,field:TYPE,...|count|tablehash`, using
the sorted field names, DuckDB DESCRIBE column_type strings, decimal row count,
and lowercase table hash. Concatenate sorted section lines with LF, prefix
`ledgr-common-content-v1` plus LF, append one final LF, and SHA-256 those
UTF-8 bytes without R serialization. The lowercase 64-hex result is content_digest.

Excluded: snapshot_id, roots, status, timestamps of creation/sealing,
snapshot header metadata (including price-basis representation), format-specific
provenance, JSON/civil evidence encodings and their native replacement columns,
family version fields and format-specific family metadata, and native-only
source metadata, session overrides and observation fields/levels tables.
This explicitly limited common-field parity digest does not establish equivalence
of those excluded values. Sealed status and each registered root are checked
separately. Changing this projection or encoding requires a new digest rule.

## Common-content v2 (Sharadar)

Omit `fact_id` from lifetime, membership and equity corporate actions.
Omit `set_id` from membership sets. In membership, replace `set_id`
with four fields from the membership set it names in the same snapshot:
`set_universe_id`, `set_effective_from`, `set_knowledge_time` and
`set_complete`. These fields use the referenced columns' types and the
v1 value encodings. Each member still contributes a row hash, including
duplicate member rows.

Refuse a NULL member `set_id` or one that matches zero or multiple sets
in the snapshot. Also refuse two sets with identical universe, effective
time, knowledge time and completeness, even if neither has any members.
A member moved to a different distinguishable set changes the digest.

Trading status retains both `fact_id` and `supersedes_fact_id`. All other
fields, type strings, hashing, aggregation and section lines follow v1.
The prefix is `ledgr-common-content-v2`.
