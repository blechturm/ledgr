# Schema catalogue reference

`schema-current-golden-rows.csv` and `schema-current-golden.csv` are the
schema-130 catalogue reference. Its baseline is the accepted schema-126
catalogue frozen at `a603b657` (LDG-3291). LDG-3320 adds two non-null
`TIMESTAMP` columns to `sweeps` at ordinals 22 and 23: `scoring_start_utc`
and `scoring_end_utc`, with no defaults. The normalized diff against the
frozen baseline has exactly twelve new column properties, no removed
properties, and no table, constraint or index changes. Global positions
of following column properties shift, and the fixture version becomes 127.
Schema 128 changes no catalogue value.
The recorded DuckDB version is 2.0.1. They moved unchanged from the archived
suite for LDG-3309. The original files had no provenance note.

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
