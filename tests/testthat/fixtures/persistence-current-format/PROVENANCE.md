# Schema catalogue reference

`schema-current-golden-rows.csv` and `schema-current-golden.csv` are the
schema-132 catalogue reference. Its baseline is the accepted schema-126
catalogue frozen at `a603b657` (LDG-3291). LDG-3320 adds two non-null
`TIMESTAMP` columns to `sweeps` at ordinals 22 and 23: `scoring_start_utc`
and `scoring_end_utc`, with no defaults. The normalized diff against the
frozen baseline has exactly twelve new column properties, no removed
properties, and no table, constraint or index changes. Global positions
of following column properties shift, and the fixture version becomes 127.
Schema 128 changes no catalogue value.
The recorded DuckDB version is 2.0.1. They moved unchanged from the archived
suite for LDG-3309. The original files had no provenance note.

## Schema 132 (Cut 53, LDG-3392)

Start with both frozen schema-131 CSVs at `24299fa7`. Insert the table
`run_features` before `run_promotion_context` in each applicable dimension.
Its six columns in order are run_id, feature_id, kind, history_class,
required_fields and input_carry. Each is VARCHAR NOT NULL with no default.
Add one primary key on (run_id, feature_id). Reindex each attribute block
and set schema_version to 132. This adds 1 table, 36 column and 7 constraint
properties. All 3,026 previous properties survive apart from positions
and the version. There is no index change.

Recompute each count and SHA-256 from the five fields starting with dimension
in CSV order, position as an integer, compact UTF-8 JSON records separated
by LF without a final LF. This independently reproduced all four old hashes
first. No output from the schema constructors supplied expected rows.

## Schema 131 (Cut 52, LDG-3377)

The authority is the accepted S3, S6 and S11 switch in LDG-3377.
Extract both schema-130 CSVs from `2740df26` using the archive command
below with the current fixture paths. Apply these three additions to the
frozen column properties in order. All are VARCHAR with no default.

| Table | Ordinal | Column | Nullable |
| --- | ---: | --- | --- |
| run_provenance | 5 | strategy_identity_json | yes |
| sweeps | 17 | strategy_source | no |
| sweeps | 18 | strategy_identity_json | no |

For each insertion shift the following ordinals in the table and global
column positions. Copy the six attributes of the former column at that
ordinal with the new name and position. All 3,008 old properties remain
apart from those shifts. The version becomes 131 throughout. Only the
column count (2,478 to 2,496) and column digest change in the summary.
Compute SHA-256 over canonical NDJSON of the five projected column
fields, checking the same calculation against the frozen digest first.
No constructor output supplies expected rows. Both the in-memory and
file constructors must reproduce the 3,026 properties.

## Schema 130 (Cut 51, LDG-3366)

The reference is the accepted Cut 51 revision 3 DDL applied to the
schema-129 rows at `fcf2cab1`. We compared the normalized published
values by dimension, object and attribute, independently of global row
position and digest. All 2,983 old properties remain. In `runs` only,
`snapshot_id` at ordinal 6 becomes non-null, and ordinals 7 through 16
move to 10 through 19. The 18 new column properties describe three
VARCHARs in order, required `snapshot_hash`, required `snapshot_source`
and nullable `snapshot_locator`, with no defaults. Seven new constraint
properties describe one CHECK for embedded with NULL or external with
an absolute path. There is no other change, including the default 109.
Both constructors reproduce 3,008 properties on DuckDB 2.0.1. The
extraction below used 130L in place of 129L. The earlier account follows.

## Schema 129 (Cut 43, LDG-3342)

The authority is the DDL accepted in decision (2) of Cut 43
(`inst/design/ledgr_v0_2_3_spec_packet/tickets.yml`), not the build. For
this change the two files were written from the build's normalized catalogue
(`ledgr_schema_catalogue_rows()` and `ledgr_schema_catalogue_digest()` on a
fresh schema) and the value diff against the schema-128 files was read
against that DDL. Compared by dimension, object, attribute and value, with
positions ignored, the diff is 122 added and 11 removed values (2,872 rows
become 2,983), and nothing else:

- Table `run_diagnostic_pulses`: one table row; five columns (`run_id
  VARCHAR`, `ts_utc TIMESTAMP`, `base_seq INTEGER`, `cells INTEGER`,
  `holds INTEGER`, all non-null, no defaults), 30 properties; four
  constraints, 28 properties: `CHECK((base_seq >= 0))`,
  `CHECK((cells >= 1))`, `CHECK(((holds >= 0) AND (holds <= cells)))`,
  `PRIMARY KEY(run_id, ts_utc)`.
- Table `run_diagnostic_anchors`: one table row; six columns (`run_id
  VARCHAR`, `instrument_id VARCHAR`, `ts_utc TIMESTAMP`, `phase INTEGER`,
  `net DOUBLE`, `event_seq INTEGER`, all non-null, no defaults), 36
  properties; three constraints, 21 properties:
  `CHECK((phase IN (0, 1, 4)))`,
  `PRIMARY KEY(run_id, instrument_id, ts_utc, phase)`,
  `UNIQUE(run_id, event_seq)`.
- `run_diagnostic_implicit`: `execution_seq`, `fill_quantity`, `fill_price`,
  `execution_ts_utc` and `event_seq` become non-null (five `is_nullable`
  values change from `YES` to `NO`); `decision_price` and
  `decision_mark_age` stay nullable.
- Index `idx_run_diagnostic_implicit_instrument` is removed (six
  properties). No index is added.

Every line of both files changes in its first column, the fixture version.
The two files were written with:

```r
con <- DBI::dbConnect(duckdb::duckdb())
ledgr:::ledgr_create_schema(con)
catalogue <- ledgr:::ledgr_schema_normalized_catalogue(con)
head <- data.frame(schema_version = 129L, duckdb_version = "2.0.1")
utils::write.csv(cbind(head, ledgr:::ledgr_schema_catalogue_rows(catalogue)),
  "schema-current-golden-rows.csv", row.names = FALSE)
utils::write.csv(cbind(head, ledgr:::ledgr_schema_catalogue_digest(catalogue)),
  "schema-current-golden.csv", row.names = FALSE)
```

The rows file records table, column, constraint and index properties; the
summary file records their counts and historical catalogue digests. Tests
compare catalogue values and counts, not incidental digest serialization.
No run output is used to establish this catalogue reference.

To extract the frozen data into a temporary directory, from a checkout with
that commit available (PowerShell):

```powershell
$destination = Join-Path ([IO.Path]::GetTempPath()) 'ledgr-schema-reference'
New-Item -ItemType Directory -Force -Path $destination
git archive -o "$destination/reference.tar" a603b657 tests/testthat/fixtures/schema-current-golden.csv tests/testthat/fixtures/schema-current-golden-rows.csv
tar -xf "$destination/reference.tar" -C $destination
```

The extraction reads Git objects only. It never executes archived R code or
regenerates reference values from the package under test.
