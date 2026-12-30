# Schema catalogue reference

`schema-current-golden-rows.csv` and `schema-current-golden.csv` are the
schema-137 catalogue reference. Its baseline is the accepted schema-126
catalogue frozen at `a603b657` (LDG-3291). LDG-3320 adds two non-null
`TIMESTAMP` columns to `sweeps` at ordinals 22 and 23: `scoring_start_utc`
and `scoring_end_utc`, with no defaults. The normalized diff against the
frozen baseline has exactly twelve new column properties, no removed
properties, and no table, constraint or index changes. Global positions
of following column properties shift, and the fixture version becomes 127.
Schema 128 changes no catalogue value.
The recorded DuckDB version is 2.0.1. They moved unchanged from the archived
suite for LDG-3309. The original files had no provenance note.

## Schema 137 candidate, LDG-3449

Starting from the schema-136 fixtures at 9a8a4017a, use the measured
[WS132 catalogue delta](https://github.com/blechturm/ledgr/blob/497f4c89/dev/audit/ws3_ws9/ws132_delta.md#1-column-and-catalogue-delta).
The two rows measured on b5f06b03 agree in DuckDB 2.0.0 and 2.0.1.
At column position 124 insert six properties of
`run_diagnostic_pulses.member_digest` (ordinal 6, VARCHAR, non-null,
no default). At constraint position 25 insert seven properties of
`CHECK(regexp_full_match(member_digest, '[0-9a-f]{64}'))` before the
primary key. Advance each later position by one within those two
dimensions. Use 137 in the version column of both fixtures. The counts
become 4428 column and 539 constraint properties. The 46 table and
54 index properties remain unchanged. The performance rules add no
catalogue properties.

## Schema 136, LDG-3433

The grouped versions record changes typed node values without changing the
catalogue. In both schema-135 reference files, update only the first column
from 135 to 136. Counts and all catalogue properties retain the frozen values.

## Schema 135, LDG-3420

Starting at d545ed83, expand the ordered declarations and nullable suffixes
in dev/bench/cut57/manifest.md. Prefix snapshot_id on each child and each
primary key. Replace snapshots.meta_json in place with the recorded fields,
required fingerprint and presence mask. Keep checks, indexes and unrelated
objects unchanged. Sort tables and keys by name and columns by ordinal within
table. Expand attributes as in the previous catalogue. The resulting 46 tables,
737 columns, 76 constraints and 9 indexes agree property by property with a
fresh database. The counts file retires the unused historical JSON digests.

## Schema 134, LDG-3411

Starting from 11352356, replace the session metadata column by the ten
typed fields (only the criterion may be absent), member count and
ordered binding. Add walk_forward_grid with session and integer member
as primary key, label and two fingerprints. Reuse the parameter tables.
Derive the new catalogue properties from those declarations and the
two-part fold primary key template. Reorder and rehash as below.

## Schema 134, LDG-3409 and LDG-3410

Transform the frozen d3151584 catalogue by column name. Keep table,
constraint and index rows. In sweeps substitute retention version and
two selectors, parent, strategy, execution and definitions bindings
for the old text payloads. Keep risk hash required at the parent.
Append ordered alias lists, status detail and feature-set evidence
to the sweep map. Remove metrics and fingerprints copies. Substitute
warning widths, classes and messages, version, seed markers and resolved
schedule binding for the candidate text columns. Promotion swaps source
and summary text for bindings and adds ten scalar metrics to each member.
Renumber within each table, sort and recompute the fixture digests from
these independently edited rows. The installed constructors are the
subjects of comparison.

## Schema 134, LDG-3408

Start at 2d08ee69 and verify the four digests as below. Replace
sweep_candidates.completion_json with the 20 fields in the inspection
register, Section 6, in order. Presence of completion and the VARCHAR[]
of IDs are non-null. Missing IDs use a single missing element. Move
the shared walk_forward_scores columns to walk_forward_evaluations
with the same block, retaining the natural key (session_id, fold_seq,
window, candidate_key) on both sides. Retain the window check on both.
Only scores add metric_name to the primary key and keep metric_value.
Move the status check and fold index to evaluations. Reorder ordinals,
objects and positions. The net increase is one table property, 42
columns and two constraints. Recompute the four reference digests from
the edited catalogue independently of package execution.

## Schema 134, LDG-3406

Start at 2b5a36fd and check the four digests as below. Replace the final
two run_diagnostics text columns with six nullable DOUBLEs in D3 order,
exposure_basis VARCHAR, source_ts_utc TIMESTAMP, mark_permissible BOOLEAN,
contribution DOUBLE, risk_step VARCHAR, condition_class VARCHAR[], message
and feature_set_hash VARCHAR, feature_fingerprints VARCHAR[]. All nullable.
Insert reconciliation_hash VARCHAR NOT NULL before summary_hash in
run_diagnostic_summary. No defaults. Reindex as below. The net increase
is 84 column properties. No table, constraint or index change.

## Schema 134, LDG-3405

Start with the LDG-3403 files at 6f25eec9. Verify all four digests first.
For runs rename the config and metric context JSON columns to config_binding
and context_binding. Insert config_snapshot_id, config_snapshot_hash,
config_schedule_hash, feature_set_hash, timing_type, availability_active,
provider_version and execution_timing_version after config_hash (BOOLEAN for
active, INTEGER for timing version, otherwise VARCHAR). In run_provenance
rename strategy_identity_json and dependency_versions_json to identity_binding
and versions_binding. Replace schedule_json by schedule_type, schedule_version,
schedule_day, schedule_text and schedule_dates (VARCHAR, INTEGER, INTEGER,
VARCHAR, VARCHAR[]). All additions are nullable without defaults. Change
run_features.required_fields to VARCHAR[], retaining NOT NULL. Reindex
ordinals and each property block (+72 rows), digest as for schema 132.

## Schema 134 (Cut 55, LDG-3403)

Start with df69f65b and reproduce all four hashes as in schema 132.
In ledgr_schema_metadata retain the primary key and required timestamp.
Replace the second column value with nullable INTEGER and insert nullable
VARCHAR text_value at ordinal 3. Move updated_at_utc to 4. Add one CHECK
before the primary key on columns value and text_value, requiring exactly
one non-NULL. Its normalized expression is
`(("value" IS NULL) != (text_value IS NULL))`. Reindex each attribute
block and set version 134. This adds six column properties and seven
constraint properties. Recompute the digests using the schema 132 procedure.
No rows came from the candidate catalogue.

## Schema 133 (Cut 54, LDG-3395, LDG-3397, LDG-3398 and LDG-3400)

Start with both frozen schema-132 files at `c5914141`. Reproduce the four
old hashes by the procedure below before applying the following delta.
Insert three tables, each with one primary key and no defaults.

- `parameter_owners` and `parameter_nodes` start with owner_kind, parent_id,
  member and role (text, text, integer, text). These form the owner key.
  Append fingerprint, node_count, element_count and binding to the first
  (text, integer, integer, text). All owner columns are required.
- Extend the node key with node. Follow it with parent_node, sibling, kind,
  backing, size, named, labels, levels, flags, ints, doubles and strings.
  Ordinals and size are integer, named is boolean, kind and backing are
  text. The last six are arrays of text, text, boolean, integer, double and
  text. Only backing and the arrays are nullable. DuckDB quotes `"role"`
  in both key descriptions.
- `sweep_parameter_map` keys on sweep_id and map_position, then has
  candidate_row, label, strategy_hash, feature_hash, resolution and
  definition_links. The position and row are integers, links an integer
  array, the rest text. All required.
- Append map_count, map_digest, saved_count and saved_digest to sweeps at
  25–28, and saved_position and map_position to sweep_candidates at 29–30.
  All six are nullable integers except the two nullable text digests.

- At the live switch remove run_provenance.strategy_params_json (ordinal
  7) and decrement subsequent ordinals in that table. Retain the hash.

- For saved sweep 9 remove params_json and feature_params_json from
  sweep_candidates, shifting later fields down two. Replace sweeps.grid_json
  at ordinal 23 with nullable integer master_seed followed by required
  text candidate_seed_contract and pulse_seed_contract. Shift later fields
  up two. Allow NULL feature_set_hash in sweep_candidates and
  walk_forward_scores for unresolved failures. This leaves the total column
  count unchanged. Recompute the column digest from those fixture rows.

- Promotion v5 replaces selected_candidate_json and candidate_summary_json
  with required integers selected_position and member_count. Insert
  run_promotion_members after run_promotion_context, keyed by run_id and
  member. Start with run_id, member, candidate_row, strategy_hash,
  feature_hash and summary_json, all required except candidate_row.
  Append nullable session_id, fold_id, fold_seq, train_candidate_key,
  test_candidate_key, test_run_id, selection_metric, selected_train_metric_value,
  selected_test_metric_value, selection_rationale, selection_source and
  selection_source_fold_seq. Use integer positions and sequences, double
  scores and text otherwise. No defaults. Recheck all four preceding hashes
  before adding one table, 108 column properties and seven key properties.

Reindex by attribute block and set version 133. The independent delta
adds 4 table, 342 column and 28 constraint properties and removes six
column properties. Index rows are
unchanged. No observed catalogue or DDL output supplied expected values.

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
summary file records their counts. Tests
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
