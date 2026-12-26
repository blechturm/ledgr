# What still crosses the sealed boundary

Role: record, non-binding research for the maintainer
Status: working evidence for Cut 57 revision 1, 2026-12-22
Authority: Only the accepted contracts and decisions bind implementation.

**2026-12-22 · exploratory, non-binding.** Installed f7ec41ef (same R, src,
DESCRIPTION and NAMESPACE as be7c1d87), Windows R 4.6.1, DuckDB 2.0.1, UTC,
debug off. [Probe](probe.R) opened the closed Cut 56 candidate W1 snapshot
read-only, without a WAL. No credentials, market rows or stored roots here.

The [catalogue](evidence/inventory.csv) has 16 text fields in ten tables.
This is the [accepted field map](../../../inst/design/rfc/rfc_inspection_reporting_api_v0_2_3_native_fields.md#4-snapshot-facts-and-quarantine--16)
checked against a 627,060,736-byte database. Counts are per column.

| Role | Columns | Observation |
| --- | ---: | --- |
| Snapshot envelope, instrument evidence, family settings | 3 | One envelope, 0 populated among 1,166 instruments, 4 distinct family records |
| Civil labels on sets, membership, status, lifetime, actions | 5 | 6,810 distinct values on 57,593 actions, 29,199,651 expanded bytes. Only empty records on populated non-action tables |
| Provenance on those five and sessions | 6 | One variant per populated table, 83,275,098 expanded bytes total. No trading status |
| Submitted observation and its provenance | 2 | No exclusions or off-session descriptors on W1. See [synthetic cases](evidence/scale.csv) |

Membership alone has 290,811 copies of 229 bytes. DuckDB reports Constant
and DICT_FSST with one nonnegative block ID for that column. Blocks can be
shared. Neither the expanded 66,595,719 bytes nor the block count gives
recoverable disk space. This is within one file, separate from [duplication
across vintages](../snapshot_storage/probe_findings.md).

| Installed rule 5, four threads, warm after scans | Seconds, first execution |
| --- | --- |
| Full content hash, matched the stored root each time | 4.63, 4.45 |
| SQL bars only, 5,481,906 rows | 4.04, 4.09 |
| Other SQL sections, 360,290 rows including headers | 0.43, 0.43 |

The section order was bars, others, others, bars with validated counts
reused. Excludes catalogue, count/key checks, instruments, quarantine
and final root. Do not add clocks or assign the entire fact cost to JSON.
This agrees with the [earlier file](../native_layout/snapshot_cost.md).
Keep bounded SQL hashing. Investigate admission and verification separately.

[Moved-file runs](evidence/effects.csv) held prices and snapshot ID fixed
except for an invalid high. Provider evidence changed the root with a stable
supplied-ID mapping, and changed both derived ID and root without one.
An invalid high moved the root. A vendor extra remained readable but did
not move it. Non-JSON instrument text sealed and affected identity. Changing
only the price basis did not change the root, but distribution-adjusted
execution refused. [Envelope](../../../R/snapshots-create.R#L36-L49) and
[execution checks](../../../R/snapshot_adapters.R#L767-L805) must stay distinct.

[One ordering trap](evidence/owners.csv) surfaced before sealing. Reversing
two members with different evidence changed both the header and family
hash. Uniform evidence did not. The [constructor](../../../R/availability-facts.R#L199-L258)
copies the first member's provenance to the header. History had three evidence
rows and resolution just before the set had none. This is a family probe,
not a demonstrated change in trades. A CREATED envelope also admitted named
nested user metadata. Neither case warrants discarding a supplied value.
