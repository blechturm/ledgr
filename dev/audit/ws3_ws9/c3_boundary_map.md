# C3 boundary map: how operations cross R and DuckDB today

Research input for the C3 RFC (execution placement between R and DuckDB).
Descriptive only. No change is proposed here.

- Source: worktree `ws3-ws9`, `release/v0.3.0` at `4bbd890d`.
- Method: every SQL touchpoint in `R/*.R` was located by search, then the
  enclosing functions were read. Nothing was executed.
- `[inferred]` marks a statement not confirmed by reading the code that
  decides it. `[probe]` marks a question that needs an executed probe
  (collected in section F).
- Links are relative to this file.

## Files read

Read in full: `snapshot-hash-sql.R`, `snapshot-native.R`, `snapshots-hash.R`,
`snapshot-verification.R`, `snapshot-source.R`, `snapshot-metadata.R`,
`availability-persistence.R`, `availability-provider.R`,
`availability-provider-prepared.R`, `availability-ingest.R`,
`fact-evidence.R`, `history-prepare.R`, `store-gate.R`, `csv-utils.R`,
`run-registration.R`, `run-resume.R`, `run-preparation.R`, `run-snapshot.R`,
`run-finalize.R`, `derived-state.R`, `backtest-fills.R`,
`diagnostic-decoder.R`, `diagnostic-codec.R`, `parameter-read.R`,
`parameter-store.R`, `parameter-membership.R`, `walk-forward-grid.R`.

Sampled (SQL call sites and their enclosing functions): `snapshot_adapters.R`
(1-420), `snapshots-seal.R`, `snapshots-create.R`, `snapshots-info.R`,
`snapshots-list.R`, `snapshot.R`, `observation-fields.R`, `public-api.R`
(1-105), `experiment.R` (425-533), `precompute-features.R` (396-520),
`history-substrate.R` (365-413, 846-925, 1340-1477), `availability-facts.R`
(1167-1252, 1935-2374), `backtest.R` (160-269), `backtest-runner.R`
(120-880), `output-handler.R` (60-190), `fold-loop.R` (96-113, 836-919,
1140-1166), `run-store.R`, `backtest-results.R`, `backtest-handle.R`,
`availability-results.R`, `valuation-summary.R`, `diagnostic-records.R`,
`lot-accounting.R` (350-392), `corporate-action-results.R`,
`corporate-action-settlement.R` (1-25), `sizing-evidence.R`,
`execution-timing.R`, `feature-inspection.R`, `indicator-dev.R`,
`sweep.R` (180-269), `sweep-persistence.R`, `walk-forward.R` (284-297,
1150-1409), `walk-forward-inspection.R`, `walk-forward-list.R`,
`walk-forward-selection.R`, `promotion-context.R`, `promotion-members.R`,
`db-schema-current.R` (keys and indexes only), `db-schema-validate.R`,
`rng.R` (215-242), and the contract sections named below.

Not read: `src/*.cpp`, `accounting-replay.R`, the fold internals, the body of
`sweep.R`, `run-record.R`, `run-parameters.R`, `run-tags.R`,
`strategy-extract.R`, `metric-context.R`, `snapshot-quarantine.R`,
`availability-inspection.R`, `availability-policy.R`, `pulse-snapshot.R`,
`sweep-inputs.R`. Statements about them are `[inferred]`.

## 0. Machinery shared by every operation

| Piece | Where | What it does at the boundary |
| --- | --- | --- |
| Open | [store-gate.R:230-267](../../../R/store-gate.R#L230-L267), [public-api.R:10-40](../../../R/public-api.R#L10-L40) | `DBI::dbConnect(drv, dbdir = path)`, up to 50 attempts. Never opened `read_only`. Then `SET disabled_compression_methods = ...roaring` on the instance. |
| Format gate | [store-gate.R:129-201](../../../R/store-gate.R#L129-L201) | `SELECT *, typeof(COLUMNS(*)) FROM ledgr_schema_metadata`: the whole marker table (about 46 rows) goes to R, R compares it with the expected markers. Runs on almost every entry: [snapshot.R:62-67](../../../R/snapshot.R#L62-L67), [backtest-handle.R:150](../../../R/backtest-handle.R#L150), [backtest-handle.R:215](../../../R/backtest-handle.R#L215), [run-store.R:20](../../../R/run-store.R#L20), [run-store.R:79](../../../R/run-store.R#L79), [snapshots-info.R:107](../../../R/snapshots-info.R#L107), [snapshots-info.R:186](../../../R/snapshots-info.R#L186). |
| Catalogue identity | [snapshot-source.R:17-65](../../../R/snapshot-source.R#L17-L65) | `duckdb_databases()` query, cached as a connection attribute. `ledgr_sql()` expands `{run}` and `{source}` to a quoted catalogue prefix. |
| Split store | [snapshot-source.R:161-202](../../../R/snapshot-source.R#L161-L202) | External snapshot file is `ATTACH ... (READ_ONLY)` per operation and `DETACH`ed on release. The only read-only access mode in the package. |
| Held connection | [snapshot.R:83-168](../../../R/snapshot.R#L83-L168) | One connection per store file per public call; nested opens borrow it. |
| Append | [rng.R:229-242](../../../R/rng.R#L229-L242) | Every append is `DBI::dbAppendTable()` through one wrapper that restores `.Random.seed`. |
| Transaction | [output-handler.R:78-93](../../../R/output-handler.R#L78-L93) | `DBI::dbWithTransaction()` with interrupt re-raise. |
| Transaction probe | [diagnostic-decoder.R:82-92](../../../R/diagnostic-decoder.R#L82-L92) | Two `SELECT current_transaction_id()` round trips. Called by every parameter read and write and by several readers. |
| Registered frame | [diagnostic-decoder.R:157-164](../../../R/diagnostic-decoder.R#L157-L164) | `duckdb::duckdb_register()` under a temp name, unregistered by the caller. |
| Checkpoint | [public-api.R:85-103](../../../R/public-api.R#L85-L103), [run-store.R:65-76](../../../R/run-store.R#L65-L76) | `CHECKPOINT "<catalog>"`. `ledgr_run_store_close()` issues it after every use, pure reads and borrowed connections included. |

Two spellings of identifier equality coexist. The snapshot paths use
`system.main.encode(col) = system.main.encode(?::VARCHAR)` (bytes, by
construction). Run-store paths and several snapshot readers use plain
`col = ?` (DuckDB default VARCHAR comparison). Example of both on the same
table: [snapshot-verification.R:87](../../../R/snapshot-verification.R#L87)
against [snapshots-hash.R:52](../../../R/snapshots-hash.R#L52). Whether the
function-wrapped form can use the primary-key index or zone maps is `[probe]`;
the hash path adds an explicit `COLLATE "binary"` predicate "to allow
row-group pruning" ([snapshot-hash-sql.R:371-376](../../../R/snapshot-hash-sql.R#L371-L376)).

Keys that matter below ([db-schema-current.R](../../../R/db-schema-current.R#L48-L54)):
`snapshot_bars` PK `(snapshot_id, instrument_id, ts_utc)`, OHLC `NOT NULL`,
index `(snapshot_id, ts_utc)`; `ledger_events` PK `event_id` only (no key on
`(run_id, event_seq)`); `equity_curve` PK `(run_id, ts_utc)`;
`run_diagnostics` PK `(run_id, diagnostic_seq)`.

## 1. Snapshot ingestion and sealing

Entry points. `ledgr_snapshot_from_df()`
([snapshot_adapters.R:46-389](../../../R/snapshot_adapters.R#L46-L389)).
`ledgr_snapshot_from_csv()` reads with `ledgr_read_csv_strict()`
([csv-utils.R:43-102](../../../R/csv-utils.R#L43-L102)) and then calls
`from_df` ([snapshot_adapters.R:477-484](../../../R/snapshot_adapters.R#L477-L484), sampled).
Low level: `ledgr_snapshot_create()`
([snapshots-create.R:44-90](../../../R/snapshots-create.R#L44-L90)), caller
appends, `ledgr_snapshot_seal()`
([snapshots-seal.R:72-225](../../../R/snapshots-seal.R#L72-L225)).

Chain in `from_df`: R validation (85-148) -> `ledgr_store_open("create")`
(250) -> `dbBegin` (255) -> snapshot header insert (258) -> two bulk copies
(285-344) -> `ledgr_snapshot_write_availability()` (345-354) -> metadata
`UPDATE` (383) -> `dbCommit` (384) -> seal (386).

Chain in seal: header read (88-95); two `COUNT(*)` (119-128);
`ledgr_snapshot_validate_for_seal()` (290-395);
`ledgr_snapshot_validate_availability_for_seal()`
([availability-persistence.R:243-470](../../../R/availability-persistence.R#L243-L470));
`ledgr_snapshot_metadata_for_seal()` (227-288); `BEGIN` (164);
`ledgr_snapshot_hash()` ([snapshots-hash.R:30-74](../../../R/snapshots-hash.R#L30-L74));
`UPDATE ... SET status = 'SEALED'` (182-194); read-back check (196-206);
`COMMIT` (208); strict `CHECKPOINT` (216).

What crosses.

- CSV: a private in-memory DuckDB reads the file (`read_csv_auto` with text
  columns forced to VARCHAR) and materializes all rows in R with
  `dbGetQuery` (two statements: a `LIMIT 0` sniff and the read). DuckDB is
  "a reader and nothing more"; the frame is then validated in R and sent back
  to the store. Bars cross DuckDB -> R -> DuckDB.
- Bars and instruments, R -> DuckDB: `duckdb_register(df)`, then
  `COPY (SELECT CAST(...) FROM <registered>) TO '<tmp>.parquet'`, then
  `COPY <table> FROM '<tmp>.parquet'`
  ([snapshot_adapters.R:285-300](../../../R/snapshot_adapters.R#L285-L300)).
  Rows: bars x 8 columns, through a temporary Parquet file on disk.
- Facts, R -> DuckDB: one `dbAppendTable` per fact table per family
  ([availability-persistence.R:19-39](../../../R/availability-persistence.R#L19-L39)).
- Fact identity at construction (before any store exists): fact IDs, set
  IDs, family hashes and the bundle hash are computed by registering R frames
  on a private, process-local, in-memory connection opened with
  `threads = "1"` and running `sha256(create_sort_key(...))` there
  ([snapshot-native.R:5-19](../../../R/snapshot-native.R#L5-L19),
  [116-154](../../../R/snapshot-native.R#L116-L154)). R -> DuckDB -> R per call.
- Seal validation, DuckDB -> R: every fact table of the snapshot is read
  whole (`SELECT * EXCLUDE (snapshot_id) ... ORDER BY <keys>`,
  [availability-persistence.R:99-126](../../../R/availability-persistence.R#L99-L126))
  and validated in R. It is read a second time for the metadata counts
  ([snapshots-seal.R:267](../../../R/snapshots-seal.R#L267)). All instrument IDs
  are read as well ([availability-persistence.R:297-301](../../../R/availability-persistence.R#L297-L301)).

Where the hash is computed.

- Bars and fact tables: in DuckDB. Each row becomes a typed `row(...)`; rows
  are numbered by `row_number() OVER (ORDER BY <encoded keys>)`, grouped into
  blocks of 10,000, and each block is
  `sha256(domain || create_sort_key(list(content ORDER BY rn)))`
  ([snapshot-hash-sql.R:122-146](../../../R/snapshot-hash-sql.R#L122-L146),
  [289-304](../../../R/snapshot-hash-sql.R#L289-L304)). Section digest:
  `sha256(... string_agg(digest, '' ORDER BY block_no))` (306-312).
- Tables above 400,000 rows: one boundary query (window over all keys,
  332-362) returns every 400,000th key to R; then one query per batch with
  scalar range predicates (364-456). R keeps only block digests. The loop is
  "one query per bounded physical batch, not per row".
- Instruments: streamed to R with `dbSendQuery`/`dbFetch` in blocks of at
  most 10,000, `multiplier` and `tick_size` rounded to 8 digits and `-0`
  normalized in R, then the block is registered back into DuckDB to be
  encoded ([snapshot-native.R:64-114](../../../R/snapshot-native.R#L64-L114)).
  DuckDB -> R -> DuckDB -> R.
- Quarantined observations: validated in SQL, then a joined and hashed
  projection is streamed to R in batches and registered on the private
  connection to be encoded
  ([observation-fields.R:249-290](../../../R/observation-fields.R#L249-L290)).
- Root: R, `digest::digest` over `"LEDGR-SNAPSHOT"`, the rule number and the
  section manifest ([snapshots-hash.R:68-73](../../../R/snapshots-hash.R#L68-L73)).
  Section digests come from DuckDB `sha256` for batched sections
  ([snapshot-hash-sql.R:455](../../../R/snapshot-hash-sql.R#L455)) and from R
  `digest` for instruments and quarantine
  ([snapshot-native.R:58-62](../../../R/snapshot-native.R#L58-L62)). Two SHA-256
  implementations feed one root.

Ordering. Hash order is `system.main.encode(text key) ASC NULLS LAST` plus
typed keys ([snapshot-hash-sql.R:231-236](../../../R/snapshot-hash-sql.R#L231-L236)).
It is total because key uniqueness is proven from the catalogue primary key
(197-227) or, failing that, checked with `count(DISTINCT row(...))`
(244-249). R sorts instruments with `order(method = "radix")` before the
write ([snapshot_adapters.R:222](../../../R/snapshot_adapters.R#L222)) but the
physical order does not reach the hash.

Engine pin. Once per process generation the code compares DuckDB's actual
sort-key bytes and `sha256` with literal pins
([snapshot-hash-sql.R:150-183](../../../R/snapshot-hash-sql.R#L150-L183)) and
refuses with `ledgr_snapshot_hash_engine_incompatible`.

Types. Timestamps: R POSIXct -> `CAST(ts_utc AS TIMESTAMP)`; the hash uses
`epoch_us // 1000000` and checks whole seconds and finiteness in SQL
(116-119, 128). Dates: days since epoch. Non-bar numerics: NaN encoded as
NULL (130); negative zero carried as a sign mask (133-139). Batch endpoints
are bound as exact microsecond integers, "not R doubles" (423-428). Volume is
rounded to 8 digits in R before the write
([snapshot_adapters.R:129](../../../R/snapshot_adapters.R#L129)).

Guarantee and refusals. `contract-snapshot-identity-and-verification`
([contracts.md:1236-1282](../../../inst/design/contracts.md#L1236-L1282)): rule 6
is the sole content identity; physical order, batches, threads cannot change
it. Refusals are raised in R after SQL returns counts ("Validation is data,
never exception text", [snapshot-hash-sql.R:105-106](../../../R/snapshot-hash-sql.R#L105-L106)):
`ledgr_snapshot_hash_invalid_timestamp`, `ledgr_snapshot_hash_encoding_invalid`,
`ledgr_snapshot_hash_order_invalid`, `LEDGR_SNAPSHOT_SEAL_FAILED`,
`LEDGR_SNAPSHOT_EMPTY`, `LEDGR_SNAPSHOT_OHLC_INVALID`,
`LEDGR_SNAPSHOT_REFERENTIAL_INTEGRITY`. One driver error is rewrapped: a
failed `COPY` becomes `ledgr_invalid_args` "likely duplicate PKs"
([snapshot_adapters.R:317-343](../../../R/snapshot_adapters.R#L317-L343)).

Scaling. Bars cross once on the way in. The hash scans the bar table for the
counts query, once for the boundary plan, and once per 400,000-row batch
through range predicates. Fact tables cross three times at ingest (write,
two read-backs).

Connections. `from_df` owns one read-write connection; load is one explicit
transaction; the hash runs inside a second transaction opened with raw
`BEGIN TRANSACTION` ([snapshots-seal.R:164-208](../../../R/snapshots-seal.R#L164-L208)).

## 2. Snapshot hash verification on open

Core: `ledgr_snapshot_ensure_verified()`
([snapshot-verification.R:100-167](../../../R/snapshot-verification.R#L100-L167)).

- Every call, warm or cold, runs one envelope query
  (`SELECT status, snapshot_hash, hash_rule_version FROM snapshots WHERE
  snapshot_id = ?`, 82-98). R checks status, root, rule and the expected root.
- Warm hit: an R environment lookup keyed by
  `sha256(store key, snapshot id, root, rule)` (24-59). No rows are read.
- Miss or `force = TRUE`: the full `ledgr_snapshot_hash()` of section 1.
  Mismatch raises the caller's corruption class.
- The proof is process-local, PID-guarded and never persisted. A new R
  process pays the full hash again at its first content-dependent read.

| Case | Entry | Cost |
| --- | --- | --- |
| First verified open | `ledgr_snapshot_open(verify = TRUE)` ([snapshots-list.R:174-208](../../../R/snapshots-list.R#L174-L208)); or the first content read through `ledgr_snapshot_ensure_handle()` ([history-prepare.R:114](../../../R/history-prepare.R#L114), [sweep.R:219](../../../R/sweep.R#L219), [walk-forward.R:148](../../../R/walk-forward.R#L148), [experiment.R:487](../../../R/experiment.R#L487)) | Full hash. |
| Run-bound proof | `ledgr_prove_source()` ([snapshot-source.R:204-208](../../../R/snapshot-source.R#L204-L208)) from registration ([run-registration.R:150](../../../R/run-registration.R#L150)) and from result readers on first snapshot-dependent read ([backtest-handle.R:229-239](../../../R/backtest-handle.R#L229-L239)) | Envelope query; full hash if cold. |
| Repeated explicit verification | `ledgr_snapshot_validate()` ([snapshots-hash.R:94-102](../../../R/snapshots-hash.R#L94-L102)), `verify = TRUE`, recovery ([derived-state.R:30](../../../R/derived-state.R#L30)) | Full hash every time (`force`). |
| Reuse of a verified preparation | any later call in the same process | Envelope query plus R lookup. |

Saved-sweep open also proves the snapshot
([sweep-persistence.R:403-407](../../../R/sweep-persistence.R#L403-L407)), so a
cold `ledgr_sweep_open()` pays a full bar hash.

Threads. Verification sets nothing on the source connection
("Verification never changes caller threads"). Order independence rests on
the `ORDER BY` inside `list()`, `string_agg()` and the windows.

Refusals (all from R): `LEDGR_SNAPSHOT_NOT_FOUND`,
`LEDGR_SNAPSHOT_NOT_SEALED`, `ledgr_snapshot_hash_rule_unsupported`,
`ledgr_run_snapshot_mismatch`, `LEDGR_SNAPSHOT_CORRUPTED` or the caller's
class.

## 3. Fact availability and point-in-time resolution

Entry: every execution path builds the history substrate
([history-prepare.R:109-140](../../../R/history-prepare.R#L109-L140)), which
calls `ledgr_availability_provider_data()`
([availability-provider.R:34-58](../../../R/availability-provider.R#L34-L58)).

SQL: six statements of the shape
`SELECT <cols> FROM <fact table> WHERE encode(snapshot_id) = encode(?)
ORDER BY <encoded keys> ASC NULLS LAST` (15-32). Tables: fact families,
membership sets, membership, trading status, lifetime, sessions. Evidence
columns are dropped. There is no filter by universe, instrument or window:
the whole fact table of the snapshot crosses to R.

Resolution: R only.

- Knowledge rule: a row applies at `t` when `effective_from <= t`,
  `knowledge_time <= t` and `t < effective_to`
  ([availability-provider.R:60-66](../../../R/availability-provider.R#L60-L66);
  compiled form [availability-provider-prepared.R:78](../../../R/availability-provider-prepared.R#L78),
  [299-301](../../../R/availability-provider-prepared.R#L299-L301)).
- Trading status: drop rows superseded by an applicable descendant, keep the
  highest precedence, one distinct status or `"conflicting"`
  ([history-substrate.R:369-392](../../../R/history-substrate.R#L369-L392)).
- Lifetime: the applicable row with the highest rank by
  (effective, knowledge, row order) ([394-412](../../../R/history-substrate.R#L394-L412)).
- Facts are compiled once into per-instrument segments and cursors
  ([availability-provider-prepared.R:280-374](../../../R/availability-provider-prepared.R#L280-L374));
  the fold calls `decision_view()` per pulse (566-609). The compile loops in R
  over instruments and their fact boundaries (292-306).

The indexes `idx_snapshot_membership_cutoff`, `idx_snapshot_status_cutoff`,
`idx_snapshot_lifetime_cutoff` exist
([db-schema-current.R:532-549](../../../R/db-schema-current.R#L532-L549)), but no
resolution path found issues a cutoff query that could use them `[inferred]`.

Duplicated rules.

- Missing knowledge time: SQL `COUNT(*) ... WHERE knowledge_time IS NULL`
  ([availability-provider.R:318-336](../../../R/availability-provider.R#L318-L336))
  and R on the frames already in memory (339-351). The comment says "The same
  check".
- Membership resolution: R provider plan
  ([availability-provider-prepared.R:54-269](../../../R/availability-provider-prepared.R#L54-L269)),
  R resolver ([availability-provider.R:68-218](../../../R/availability-provider.R#L68-L218),
  callers not read), R segment counter
  ([history-substrate.R:846-923](../../../R/history-substrate.R#L846-L923)), and
  SQL in the diagnostic decoder
  ([diagnostic-decoder.R:190-299](../../../R/diagnostic-decoder.R#L190-L299),
  "Membership is resolved as the provider resolves it").
- Status conflict rule: `ledgr_history_status_resolve_applicable()` and
  `ledgr_status_runtime_conflicts()`
  ([availability-facts.R:2334-2373](../../../R/availability-facts.R#L2334-L2373)),
  both R.

Ordering. SQL returns rows ordered by `(effective_from, knowledge_time,
encode(id))`. R sorts again, with different methods in different copies:

| Copy | Call | Text collation of the tie-break |
| --- | --- | --- |
| Provider plan | `order(effective_from, knowledge_time, set_id)` and `..., fact_id` ([availability-provider-prepared.R:59](../../../R/availability-provider-prepared.R#L59), [75](../../../R/availability-provider-prepared.R#L75)) | R default: locale |
| Resolver | [availability-provider.R:79-83](../../../R/availability-provider.R#L79-L83), [104-108](../../../R/availability-provider.R#L104-L108) | R default: locale |
| Segment counter | [history-substrate.R:864-867](../../../R/history-substrate.R#L864-L867) (radix), [899](../../../R/history-substrate.R#L899) (default) | mixed |
| SQL decoder | `ROW_NUMBER() OVER (ORDER BY effective_from, knowledge_time, set_id)`, `fact_id DESC` ([diagnostic-decoder.R:228](../../../R/diagnostic-decoder.R#L228), [271-272](../../../R/diagnostic-decoder.R#L271-L272)) | DuckDB default VARCHAR |

IDs produced by `ledgr_facts()` are `set_` or `fact_` plus lower-case hex
([snapshot-native.R:116-135](../../../R/snapshot-native.R#L116-L135)), for which
these collations agree `[inferred]`. Rows written through the low-level
append path are `[probe]`.

Types. TIMESTAMP -> POSIXct -> numeric seconds; a missing knowledge or
effective time becomes `Inf` (64, 79).

Refusal: `ledgr_fact_knowledge_missing` (R).

## 4. Universe membership resolution

- Default universe: `SELECT instrument_id FROM snapshot_instruments WHERE
  snapshot_id = ? ORDER BY instrument_id`
  ([experiment.R:497-509](../../../R/experiment.R#L497-L509)). The SQL order
  (DuckDB default VARCHAR) becomes the universe order and the row order of
  every bar plane. R only checks subset and duplicates (511-533).
- Point-in-time membership: R, as in section 3. The provider key is
  `order(enc2utf8(ids), method = "radix")`
  ([availability-provider.R:9-13](../../../R/availability-provider.R#L9-L13)).
  Members come back in key order; the decision axis is members, then held
  nonmembers in the same order
  ([availability-provider-prepared.R:566-577](../../../R/availability-provider-prepared.R#L566-L577)).
- SQL copy of the axis: `ROW_NUMBER() OVER (ORDER BY instrument_id) AS irank`
  over the registered config axis, ordinals by `irank`
  ([diagnostic-decoder.R:197-198](../../../R/diagnostic-decoder.R#L197-L198),
  [280-281](../../../R/diagnostic-decoder.R#L280-L281),
  [293-294](../../../R/diagnostic-decoder.R#L293-L294)). Validation requires each
  stored decision at `base_seq + ordinal` (486-488). So R radix order and
  DuckDB's default string order are compared row for row on every validated
  run with a membership rule.
- Run guard: universe within snapshot instruments, by an `UNNEST([...])`
  anti-join ([run-snapshot.R:12-22](../../../R/run-snapshot.R#L12-L22)); the same
  rule in R at experiment construction (521).

## 5. Validation and integrity at ingest and seal

| Rule | R copies | SQL or engine copies |
| --- | --- | --- |
| OHLC bounds | [snapshot_adapters.R:131-135](../../../R/snapshot_adapters.R#L131-L135) (bounds only); [availability-ingest.R:143-147](../../../R/availability-ingest.R#L143-L147) (non-positive, then bounds) | [snapshots-seal.R:344-363](../../../R/snapshots-seal.R#L344-L363) (bounds and `low > 0`) |
| Finite numbers | [snapshot_adapters.R:107-121](../../../R/snapshot_adapters.R#L107-L121); [availability-ingest.R:137-139](../../../R/availability-ingest.R#L137-L139) | hash counts query `isfinite` ([snapshot-hash-sql.R:107-120](../../../R/snapshot-hash-sql.R#L107-L120)); `NOT NULL` columns |
| Whole-second times | timestamp normalizer (not read); fact columns at seal ([availability-persistence.R:341-367](../../../R/availability-persistence.R#L341-L367)) | [snapshots-seal.R:316-327](../../../R/snapshots-seal.R#L316-L327); hash counts query (116-118) |
| Duplicate bar key | [snapshot_adapters.R:145-148](../../../R/snapshot_adapters.R#L145-L148); [availability-ingest.R:155-159](../../../R/availability-ingest.R#L155-L159); hydration ([history-prepare.R:79](../../../R/history-prepare.R#L79), [146-149](../../../R/history-prepare.R#L146-L149)) | primary key (COPY error); `count(DISTINCT)` fallback ([snapshot-hash-sql.R:244-249](../../../R/snapshot-hash-sql.R#L244-L249)) |
| Bars reference instruments | [snapshot_adapters.R:186-192](../../../R/snapshot_adapters.R#L186-L192) | `LEFT JOIN ... IS NULL` with `SELECT DISTINCT ... ORDER BY` ([snapshots-seal.R:291-304](../../../R/snapshots-seal.R#L291-L304)) |
| Facts reference instruments | [availability-ingest.R:271-279](../../../R/availability-ingest.R#L271-L279); at seal on rows read back ([availability-persistence.R:296-328](../../../R/availability-persistence.R#L296-L328)) | none |
| Intervals, membership conflicts, status supersession and tied-source conflicts, lifetime conflicts, session completeness | once in R, run at construction ([availability-facts.R:1167-1246](../../../R/availability-facts.R#L1167-L1246)) and again at seal on rows read back ([availability-persistence.R:330-444](../../../R/availability-persistence.R#L330-L444)) | none (table `CHECK`s on enumerations only) |
| Quarantine field structure | `ledgr_observation_check()` ([observation-fields.R:128-172](../../../R/observation-fields.R#L128-L172)) | `ledgr_observation_partition()` ([observation-fields.R:189-247](../../../R/observation-fields.R#L189-L247)): the same predicates as one SQL boolean |
| Per-instrument chronological order | `tapply` closure per instrument ([snapshot_adapters.R:137-143](../../../R/snapshot_adapters.R#L137-L143)) | none |

Observations.

- The bar rules exist in two or three places with different shapes. The
  no-facts `from_df` path does not test positivity in R; the seal SQL does.
- The fact rules exist once, in R. To apply them to stored rows the seal
  reads every fact table into R.
- Seal validation queries return at most five example rows (`LIMIT 5` with a
  total `ORDER BY`); the row sets stay in DuckDB.

Refusals: `ledgr_invalid_args` and subclasses at construction;
`ledgr_snapshot_fact_*`, `ledgr_snapshot_sessions_invalid`,
`ledgr_snapshot_quarantine_unacknowledged`, `ledgr_fact_structural_conflict`,
`ledgr_fact_invalid_supersession` at seal. All from R.

## 6. History and feature preparation

Entry: `ledgr_history_substrate_for_experiment()`
([history-prepare.R:109-140](../../../R/history-prepare.R#L109-L140)) from
`ledgr_run` ([backtest.R:258](../../../R/backtest.R#L258), forced lazily at
[run-registration.R:152](../../../R/run-registration.R#L152)), `ledgr_sweep`
([sweep.R:253](../../../R/sweep.R#L253)), walk-forward
([walk-forward.R:166](../../../R/walk-forward.R#L166)) and feature precompute.

SQL.

- Axis: `SELECT DISTINCT ts_utc FROM snapshot_bars WHERE snapshot_id = ? AND
  instrument_id IN (?, ...) AND ts_utc >= ? AND ts_utc <= ? ORDER BY ts_utc`
  (bar-native), or the same with `LIMIT 1` as an existence check
  ([history-prepare.R:25-39](../../../R/history-prepare.R#L25-L39)).
- Declared sessions: `MIN(ts_utc), MAX(ts_utc)` over the range
  ([snapshots-info.R:160-168](../../../R/snapshots-info.R#L160-L168)); the
  calendar itself is built in R from the session rows.
- Hydration: per chunk of sessions,
  `SELECT instrument_id, ts_utc, open, high, low, close, volume ... WHERE
  ... instrument_id IN (?, ...) AND ts_utc >= ? AND ts_utc <= ?
  ORDER BY instrument_id, ts_utc`
  ([precompute-features.R:488-515](../../../R/precompute-features.R#L488-L515)).
  Chunk width is `4 * max(252, ceiling(126000 / instruments))` sessions
  ([history-prepare.R:17-19](../../../R/history-prepare.R#L17-L19)).

What crosses: bars of the universe in range, 7 columns, DuckDB -> R by full
`dbGetQuery` materialization per chunk as a long frame. R places each row
into `instruments x sessions` matrices with `collapse::fmatch`
([history-prepare.R:51-95](../../../R/history-prepare.R#L51-L95)). Placement is
by match, so the SQL `ORDER BY` of the hydration query is not relied on
`[inferred]`. The instrument list is bound as one parameter per instrument in
every chunk query.

After hydration nothing touches DuckDB: gap runs in C++
([history-substrate.R:1420-1426](../../../R/history-substrate.R#L1420-L1426)),
masks, carry, feature series and indicators in R (not read). Feature values
are not persisted; only `run_features` evidence rows are
([run-resume.R:4-16](../../../R/run-resume.R#L4-L16)).

Other preparation reads: corporate-action rows, whole table with a 17-key
`ORDER BY` ([corporate-action-settlement.R:1-18](../../../R/corporate-action-settlement.R#L1-L18));
`epoch(MIN(ts_utc))` over the snapshot's bars
([backtest-runner.R:318-328](../../../R/backtest-runner.R#L318-L328)).

Types: `DOUBLE NULL` -> `NA_real_`; the planes start as `NA`; timestamps are
compared as POSIXct by `fmatch`.

Refusals (R): `ledgr_precomputed_coverage_error`,
`ledgr_history_duplicate_bar`, `ledgr_sessions_incomplete`,
`ledgr_run_window_too_short`.

## 7. Run-store lifecycle

Entry: `ledgr_run()` -> `ledgr_run_fold_impl()`
([backtest-runner.R:330-762](../../../R/backtest-runner.R#L330-L762)).

| Step | Where | SQL |
| --- | --- | --- |
| Open | 356-368 | held or `ledgr_store_open("create")`; on exit `CHECKPOINT`, close if owned |
| Schema | [db-schema-validate.R:382-414](../../../R/db-schema-validate.R#L382-L414) | `md5(string_agg(table_name \|\| sql ORDER BY table_name))` over tables, indexes, views; cached per signature |
| Registration | [run-registration.R:32-38](../../../R/run-registration.R#L32-L38), [148-191](../../../R/run-registration.R#L148-L191) | run row read; source bind (`ATTACH` if external); proof (section 2); fact-knowledge count; new run in one transaction: provenance append, `INSERT INTO runs`, parameter owner and node appends, diagnostic init, read-back |
| Repeat or recovery | [backtest-runner.R:394-398](../../../R/backtest-runner.R#L394-L398), [derived-state.R:22-118](../../../R/derived-state.R#L22-L118) | one transaction: marker recheck, forced full snapshot hash, full ledger read, mark read, R replay, equity compare or replace |
| Coverage guard | [run-snapshot.R:1-69](../../../R/run-snapshot.R#L1-L69) | `UNNEST` anti-join; `SELECT DISTINCT ts_utc ... ORDER BY ts_utc` used only for its length |
| Attempt restart | [run-resume.R:23-81](../../../R/run-resume.R#L23-L81) | one transaction: 11 `DELETE`s on a retry, opening events and anchors, `run_features`, diagnostic init |
| Fold | [fold-loop.R:1152](../../../R/fold-loop.R#L1152) | the whole fold in one transaction |
| Terminal publication | [fold-loop.R:110](../../../R/fold-loop.R#L110), [843-911](../../../R/fold-loop.R#L843-L911) | appends in batches of at most 65,536 rows to `ledger_events`, `run_diagnostics`, `run_diagnostic_implicit`, `run_diagnostic_pulses`, `run_diagnostic_anchors`; coverage upsert; summary and completion `DELETE` plus append |
| Evidence validation | [fold-loop.R:916-918](../../../R/fold-loop.R#L916-L918), [diagnostic-decoder.R:342-523](../../../R/diagnostic-decoder.R#L342-L523) | before commit, inside the fold transaction: grouped SQL over diagnostics, ledger, anchors and snapshot bars (section A) |
| Finalize | [run-finalize.R:312-364](../../../R/run-finalize.R#L312-L364), [393-396](../../../R/run-finalize.R#L393-L396) | one transaction: `DELETE FROM equity_curve`, append, status `UPDATE` |
| Telemetry | [backtest-runner.R:155-186](../../../R/backtest-runner.R#L155-L186) | `INSERT OR REPLACE` |
| Failure guard | [backtest-runner.R:290-316](../../../R/backtest-runner.R#L290-L316) | `UPDATE runs SET status = 'FAILED'` |

During the pulse loop events are staged in R typed buffers
([output-handler.R:384-520](../../../R/output-handler.R#L384-L520)); no SQL per
pulse was found `[inferred]`. The write transaction stays open for the
duration of the fold.

What crosses, R -> DuckDB: events (fills plus corporate-action rows),
residual diagnostic rows, clean-fill pairs, one header per decision pulse,
position anchors, equity (pulses x 7). Clean holds are not stored. Mechanism:
`dbAppendTable`, a fixed number of calls plus one per 65,536 rows per table.

Rules computed in R and stored: `event_seq`, `cash_delta`, `position_delta`,
equity, the diagnostic summary and its hash
([diagnostic-codec.R:46-205](../../../R/diagnostic-codec.R#L46-L205)).

Recovery duplicates the fold's valuation in R: dense closes
([derived-state.R:284-331](../../../R/derived-state.R#L284-L331), `ORDER BY ts_utc,
instrument_id`, placed by match) and last observed close
([335-364](../../../R/derived-state.R#L335-L364), no `ORDER BY`, all bars of the
universe up to the end including pre-window history). The bar-native pulse
axis for recovery is a third query shape with a `CROSS JOIN` missing-bar
count ([backtest-runner.R:764-813](../../../R/backtest-runner.R#L764-L813)).

Types. POSIXct -> TIMESTAMP. R `NA` -> NULL, NaN stays NaN; the summary
collector reproduces "the stored comparison `quantity <> 0`: a missing
quantity is not counted, a NaN one is"
([diagnostic-codec.R:59-61](../../../R/diagnostic-codec.R#L59-L61)). The summary
hash is `digest::digest` of the row as read back, so it depends on the exact
R types the driver returns (207-243).

Guarantee: one execution path, atomic fold, cross-connection read-back
([contracts.md:1955-1974](../../../inst/design/contracts.md#L1955-L1974)),
reconstruction ([contracts.md:3957-3986](../../../inst/design/contracts.md#L3957-L3986)).
Refusals: `ledgr_run_hash_mismatch`, `ledgr_run_snapshot_mismatch`,
`ledgr_run_terminal_evidence_invalid`, `ledgr_diagnostic_corrupt`,
`ledgr_invariant_violation`, `ledgr_checkpoint_failed`, all from R. One class
is derived from driver error text: `ledgr_diagnostic_resource_exhausted`
matches "out of memory|failed to pin block|could not allocate"
([diagnostic-decoder.R:47-69](../../../R/diagnostic-decoder.R#L47-L69)).

## 8. Accounting and ledger reconstruction on read

All accounting is R: `ledgr_prepare_accounting_events()` and
`ledgr_replay_accounting_events()` over the FIFO lot kernel (not read in
full). SQL selects a run's events and orders by `event_seq`. Uniqueness of
`event_seq` within a run comes from how R builds it; the table key is
`event_id`.

Every caller below materializes `SELECT *` (all typed columns) of the
selected events.

| Caller | Where | Rows read | Answer |
| --- | --- | --- | --- |
| Fills, trades | [backtest-fills.R:70-183](../../../R/backtest-fills.R#L70-L183) | all cash, disposition and fill events, `dbFetch` chunks of 50,000 | fill rows |
| Metrics | [backtest-results.R:205-244](../../../R/backtest-results.R#L205-L244) | equity plus the fills path | 9 scalars |
| Print headline | [backtest-results.R:519-570](../../../R/backtest-results.R#L519-L570) | all such events | one count |
| Run list, info, compare | [run-store.R:284-334](../../../R/run-store.R#L284-L334) | all such events of every listed run, `ORDER BY run_id, event_seq` | `n_trades`, `win_rate`, `avg_trade` per run |
| Availability positions | [availability-results.R:385-437](../../../R/availability-results.R#L385-L437) | anchors joined to events, or all events | position per instrument and time |
| Corporate actions | [corporate-action-results.R:115-154](../../../R/corporate-action-results.R#L115-L154) | events of selected instruments | summary |
| Recovery | [derived-state.R:151-160](../../../R/derived-state.R#L151-L160) | all events | equity prefix |
| Walk-forward carry | [walk-forward.R:1348-1363](../../../R/walk-forward.R#L1348-L1363) | all events of the previous test run, once per fold | opening state |
| Raw ledger | [backtest-results.R:1494-1505](../../../R/backtest-results.R#L1494-L1505) | all events | the table |

Fills take a double trip: events DuckDB -> R, replay in R per chunk with the
lot book carried across chunks, fill rows appended to a session `TEMP TABLE`,
then `SELECT * FROM <temp> ORDER BY event_seq` back to R (90-114, 165-174).

Run discovery replays once per fetch: `ledgr_run_store_fetch()` calls the
fill statistics for `n_trades`
([run-store.R:238-243](../../../R/run-store.R#L238-L243)) and
`ledgr_run_compare()` calls them again
([run-store.R:733](../../../R/run-store.R#L733)). Inside, R subsets the combined
frame once per run (`rows[rows$run_id == run_id, ]`, 313-331).

Equity is read as stored (`ORDER BY ts_utc`, total by key). Returns and
drawdown for the table are R ([backtest-results.R:14-30](../../../R/backtest-results.R#L14-L30),
[276-291](../../../R/backtest-results.R#L276-L291)).

Duplicated metric arithmetic.

| Quantity | R | SQL |
| --- | --- | --- |
| Maximum drawdown | `compute_max_drawdown()` ([backtest-results.R:60-65](../../../R/backtest-results.R#L60-L65)), also sweeps (`fold-metrics.R:38`) | window `MAX(equity) OVER (ORDER BY ts_utc ...)`, `MIN(equity / NULLIF(running_max, 0) - 1)` in [backtest-results.R:519-540](../../../R/backtest-results.R#L519-L540) and [run-store.R:207-214](../../../R/run-store.R#L207-L214) |
| First and final equity, total return | [backtest-results.R:222-228](../../../R/backtest-results.R#L222-L228) | `ARG_MIN/ARG_MAX(equity, ts_utc)` (536-537); `first/last(equity ORDER BY ts_utc)` ([run-store.R:211-212](../../../R/run-store.R#L211-L212)) |

The forms differ at the edges: R divides by a zero running maximum, SQL
turns it into NULL; R drops NaN with `na.rm`, SQL `MIN` ignores NULL
`[probe]`.

Position arithmetic in SQL: the anchor chain check sums `position_delta` per
instrument and boundary and compares with stored anchors under a rounding
bound ([diagnostic-decoder.R:449-462](../../../R/diagnostic-decoder.R#L449-L462)).
`SUM` order within a group is not fixed; the tolerance absorbs it.

No caller was found for `ledgr_state_asof()`
([backtest-runner.R:815-865](../../../R/backtest-runner.R#L815-L865), reads a
`bars` table) or `ledgr_lot_book_asof()`
([lot-accounting.R:379-392](../../../R/lot-accounting.R#L379-L392)) in `R/`
`[inferred]`.

## 9. Result retrieval and projection

Connection: `ledgr_backtest_read_connection()`
([backtest-handle.R:186-250](../../../R/backtest-handle.R#L186-L250)) uses the
held, the handle's or a temporary read-write connection; checks the marker;
reads the run's source row; binds and proves the snapshot lazily at the first
snapshot-dependent read.

Diagnostic evidence is validated before any decode
([diagnostic-decoder.R:553-616](../../../R/diagnostic-decoder.R#L553-L616)). Inside
one public call the proof is cached per handle, keyed on the coverage and
summary rows plus the size and mtime of the database file and its `.wal`
(94-127).

| Surface | Where | What runs |
| --- | --- | --- |
| `print(bt)` | [backtest-results.R:651-722](../../../R/backtest-results.R#L651-L722) | SQL equity window; all events to R for one count; filtered decodes for valuation and cash refusals; equity read; summary row; `DISTINCT currency`; last equity row |
| `summary(bt)` | [backtest-results.R:988-1041](../../../R/backtest-results.R#L988-L1041) | full equity and fills path for metrics in R; the same producers; `COUNT(*) ... GROUP BY instrument_id` over the run window (1315-1325) |
| Diagnostics | [diagnostic-decoder.R:679-795](../../../R/diagnostic-decoder.R#L679-L795) | one statement: stored rows `UNION ALL BY NAME` pair halves `UNION ALL` generated holds, filtered, `ORDER BY diagnostic_seq`; a second query for payload rows |
| Explain one decision | [availability-results.R:758-915](../../../R/availability-results.R#L758-L915) | point decode; whole fact tables to rebuild the provider (549); positions from anchors; all bars of the instrument up to the time (461-488); R per-time loop (571-610); a further stop decode (867) |
| Availability table | [availability-results.R:538-629](../../../R/availability-results.R#L538-L629) | as above for every pulse; `decision_view()` in an R loop over pulses |
| Run list, info | [run-store.R:78-246](../../../R/run-store.R#L78-L246) | joined run rows; tags, provenance, telemetry; SQL drawdown window per run; event replay (section 8) |
| Corporate actions | [corporate-action-results.R:241-334](../../../R/corporate-action-results.R#L241-L334) | when a held acquisition or spin-off fact exists: all bars of the snapshot, 3 columns, `ORDER BY instrument_id, ts_utc`, for a few close lookups (309-316) |

Hold generation. A clean hold is not stored. The decoder regenerates every
hold in SQL from pulse headers, the resolved axis, anchors and sealed closes
([diagnostic-decoder.R:634-677](../../../R/diagnostic-decoder.R#L634-L677)). An
unfiltered diagnostics read returns about pulses x axis rows x 21 columns to
R. The hold branch is skipped only when the filter excludes the hold
constants (696-698).

Ordering. `diagnostic_seq` is unique per run (key and validation). Several
runs: R sorts the run IDs with radix and binds per-run results (790).

Types. LIST columns (`condition_class`, `feature_fingerprints`) <-> R lists.
Reconciliation hashes bind time "at DuckDB TIMESTAMP precision"
([diagnostic-records.R:8-16](../../../R/diagnostic-records.R#L8-L16)).

Guarantee: result reads use persisted evidence and prove snapshot rows before
they affect returned data. Refusals: `ledgr_diagnostic_corrupt` (R, from SQL
counts), `ledgr_run_explanation_unavailable`, `ledgr_run_not_found`.

## 10. Sweep and walk-forward research evidence

Sweep execution writes nothing to the store; candidates use memory sinks
([output-handler.R:206](../../../R/output-handler.R#L206)). It reads the snapshot
once (corporate-action rows at [sweep.R:248-251](../../../R/sweep.R#L248-L251),
the substrate) `[sweep.R body not read]`.

| Operation | Where | Boundary behaviour |
| --- | --- | --- |
| `ledgr_sweep_save()` | [sweep-persistence.R:58-87](../../../R/sweep-persistence.R#L58-L87), [parameter-membership.R:53-73](../../../R/parameter-membership.R#L53-L73) | one transaction: `sweeps`, `sweep_parameter_map`, `sweep_candidates`, parameter owners and nodes, `sweep_returns` (candidates x pulses), `sweep_trades`; strict checkpoint. Membership digests are computed in R. |
| `ledgr_sweep_open()` | [sweep-persistence.R:95-110](../../../R/sweep-persistence.R#L95-L110), [397-488](../../../R/sweep-persistence.R#L397-L488) | one transaction: parent row; snapshot proof (full hash if cold); records; candidates `ORDER BY candidate_row`; all returns and trades with an `INNER JOIN` to candidates, `ORDER BY candidate_row, pulse_index` |
| `ledgr_sweep_list()` | [sweep-persistence.R:116-144](../../../R/sweep-persistence.R#L116-L144) | `LEFT JOIN`, `GROUP BY`, `COUNT`, `SUM(CASE ...)`, `ORDER BY created_at_utc DESC, sweep_id DESC` |
| Parameter records | [parameter-read.R:145-168](../../../R/parameter-read.R#L145-L168) | register a key frame; scan query that validates node shape in SQL (17-48); payload query with LIST columns `ORDER BY request_id, node` (52-63); tree rebuild and fingerprint in R (65-140) |
| Session publish | [walk-forward.R:1242-1264](../../../R/walk-forward.R#L1242-L1264), [walk-forward-grid.R:24-44](../../../R/walk-forward-grid.R#L24-L44) | one transaction: 7 `DELETE`s, grid, parameter records, session, folds, evaluations, scores |
| Per fold while running | [walk-forward.R:1306-1315](../../../R/walk-forward.R#L1306-L1315), [1348-1363](../../../R/walk-forward.R#L1348-L1363) | status probe (store open, one row, checkpoint on close); the test run is a full section 7; carry reads the previous run's whole ledger and replays in R |
| Session read | [walk-forward-inspection.R:422-480](../../../R/walk-forward-inspection.R#L422-L480) | header; folds; evaluations `ORDER BY fold_seq, "window", candidate_key`; scores; join in R with `collapse::fmatch` ([walk-forward.R:1150-1162](../../../R/walk-forward.R#L1150-L1162)) |
| Linked-run check | [walk-forward-inspection.R:606-687](../../../R/walk-forward-inspection.R#L606-L687) | R loop over test folds; per fold a joined run row, config and parameter reads, a completion read |
| Session list | [walk-forward-list.R:50-104](../../../R/walk-forward-list.R#L50-L104) | one grouped query; identity recomputed in R per session |
| Grid read | [walk-forward-grid.R:66-111](../../../R/walk-forward-grid.R#L66-L111) | `ANTI JOIN` of evaluations against the grid; `UNION ALL ... LIMIT 1` extra-owner check |
| Promotion | [promotion-context.R:56-120](../../../R/promotion-context.R#L56-L120), [142-180](../../../R/promotion-context.R#L142-L180), [promotion-members.R:89-132](../../../R/promotion-members.R#L89-L132) | prior check with two `LEFT JOIN`s; write in one transaction; read by run ID through parameter records |

Scores, selection and tie-breaks are R; ties break on
`order(candidate_key, method = "radix")`
([walk-forward-selection.R:170-173](../../../R/walk-forward-selection.R#L170-L173)).
`"window"` sorts as text (`test` before `train`) in SQL and with radix in R
([walk-forward.R:290-296](../../../R/walk-forward.R#L290-L296)).

Types. Parameter values are stored as typed node rows with LIST columns
(`contract-json-durable-bytes`, [contracts.md:2527-2534](../../../inst/design/contracts.md#L2527-L2534)).
The payload query flags the R integer sentinel and non-finite doubles in SQL
"before DBI can normalize them" ([parameter-read.R:50-58](../../../R/parameter-read.R#L50-L58)).

Refusals: `ledgr_parameter_evidence_invalid`,
`ledgr_sweep_schema_incompatible`, `ledgr_walk_forward_invalid_session`,
`ledgr_walk_forward_evidence_invalid`, `ledgr_selection_conflict`. One class
is derived from driver error text ("String contains null byte",
[parameter-read.R:3-12](../../../R/parameter-read.R#L3-L12)).

## A. SQL that carries economic or validation meaning

| Where | Relational logic | Meaning |
| --- | --- | --- |
| [snapshot-hash-sql.R:122-456](../../../R/snapshot-hash-sql.R#L122-L456) | window numbering, list aggregate, `create_sort_key`, `sha256`, range scans | content identity |
| [snapshot-hash-sql.R:107-120](../../../R/snapshot-hash-sql.R#L107-L120), [238-283](../../../R/snapshot-hash-sql.R#L238-L283) | `bool_or`, `count(DISTINCT row(...))`, `UNION ALL` | finite values, whole seconds, key uniqueness |
| [observation-fields.R:189-247](../../../R/observation-fields.R#L189-L247) | CTEs, `FULL JOIN`, `EXISTS`, grouped counts | quarantine evidence validity |
| [observation-fields.R:263-276](../../../R/observation-fields.R#L263-L276) | `string_agg`, `GROUP BY`, `LEFT JOIN`, filtered `max` pivot | quarantine cell hashes |
| [snapshots-seal.R:291-363](../../../R/snapshots-seal.R#L291-L363) | anti-join; predicates | referential integrity, sub-second, OHLC |
| [availability-provider.R:318-336](../../../R/availability-provider.R#L318-L336) | `UNION ALL` counts | missing knowledge time |
| [run-snapshot.R:12-48](../../../R/run-snapshot.R#L12-L48) | `UNNEST` anti-join; `DISTINCT` | universe and window coverage |
| [backtest-runner.R:764-813](../../../R/backtest-runner.R#L764-L813) | `CROSS JOIN` instruments x pulses, `LEFT JOIN` bars | dense pulse axis and missing bars |
| [diagnostic-decoder.R:190-299](../../../R/diagnostic-decoder.R#L190-L299) | windows (`ROW_NUMBER`, `LEAD`, `LAG`, running `MAX`), `ASOF JOIN`, range joins, `QUALIFY` | point-in-time membership and the decision axis |
| [diagnostic-decoder.R:342-523](../../../R/diagnostic-decoder.R#L342-L523) | interval partition, joins to ledger and bars, `FULL JOIN` of anchors, windowed sums with a float bound, grouped close counts | diagnostic evidence integrity |
| [diagnostic-decoder.R:634-677](../../../R/diagnostic-decoder.R#L634-L677) | `ASOF JOIN`, `UNNEST(range())`, `NOT EXISTS` | generation of clean holds with position and close |
| [diagnostic-decoder.R:818-847](../../../R/diagnostic-decoder.R#L818-L847) | grouped extents, `lag` | coverage for discovery |
| [diagnostic-records.R:18-47](../../../R/diagnostic-records.R#L18-L47) | row predicates including `abs(quantity * price)` | residual evidence validity |
| [availability-results.R:388-407](../../../R/availability-results.R#L388-L407) | join, `GROUP BY` | whether anchors alone prove opening positions |
| [backtest-results.R:519-540](../../../R/backtest-results.R#L519-L540), [run-store.R:207-214](../../../R/run-store.R#L207-L214) | window, `ARG_MIN`/`ARG_MAX`, `first`/`last` | drawdown, first and final equity |
| [parameter-read.R:17-63](../../../R/parameter-read.R#L17-L63), [snapshot-metadata.R:69-80](../../../R/snapshot-metadata.R#L69-L80) | grouped `bool_and`, list functions | stored record shape |
| [parameter-membership.R:79-93](../../../R/parameter-membership.R#L79-L93) | scalar subqueries | sweep membership counts |
| [walk-forward-grid.R:88-99](../../../R/walk-forward-grid.R#L88-L99) | `ANTI JOIN` | evaluations inside the admitted grid |
| [run-store.R:98-104](../../../R/run-store.R#L98-L104), [snapshots-info.R:112-139](../../../R/snapshots-info.R#L112-L139), [sweep-persistence.R:124-141](../../../R/sweep-persistence.R#L124-L141), [walk-forward-list.R:58-64](../../../R/walk-forward-list.R#L58-L64) | joins and grouped counts | listings |

## B. Whole persisted relations materialized in R, then reduced in R

| Where | Relation read | What R keeps |
| --- | --- | --- |
| [availability-provider.R:34-58](../../../R/availability-provider.R#L34-L58) | all fact tables of the snapshot | the experiment universe's plan |
| [availability-persistence.R:99-126](../../../R/availability-persistence.R#L99-L126) (twice per seal) | all fact tables, all columns | pass or fail; two counts |
| [run-store.R:284-334](../../../R/run-store.R#L284-L334) | all cash, disposition and fill events of all listed runs, all columns | three numbers per run |
| [backtest-results.R:551-568](../../../R/backtest-results.R#L551-L568) | all such events of a run | one count |
| [run-snapshot.R:38-48](../../../R/run-snapshot.R#L38-L48) | distinct bar times of the window | their count |
| [corporate-action-results.R:309-316](../../../R/corporate-action-results.R#L309-L316) | all bars of the snapshot | a few closes |
| [availability-results.R:461-488](../../../R/availability-results.R#L461-L488) | all bars of the asked instruments up to the time | marks at the asked times |
| [derived-state.R:335-345](../../../R/derived-state.R#L335-L345) | all bars of the universe up to the end | last close per valued pulse |
| [run-finalize.R:114-118](../../../R/run-finalize.R#L114-L118) | equity timestamps of a run | equality with the calendar |
| [valuation-summary.R:121-125](../../../R/valuation-summary.R#L121-L125) | equity of a run | frozen-weight maxima |
| [snapshot.R:340-353](../../../R/snapshot.R#L340-L353) | grouped per instrument, no `ORDER BY` | printed as returned |

Related, inside DuckDB: the snapshot header read with counts groups
`snapshot_bars` of every snapshot in the file by encoded ID before joining to
one header row ([snapshots-info.R:112-139](../../../R/snapshots-info.R#L112-L139));
whether the filter is pushed into the grouped subquery is `[probe]`.

Per-item query loops.

| Where | Loop | Per item |
| --- | --- | --- |
| [walk-forward-inspection.R:656-677](../../../R/walk-forward-inspection.R#L656-L677) | test folds | joined run row, config and parameter reads, completion read |
| [walk-forward.R:1287](../../../R/walk-forward.R#L1287), [1306-1315](../../../R/walk-forward.R#L1306-L1315), [1348-1358](../../../R/walk-forward.R#L1348-L1358) | folds during execution | store open and close with checkpoint; one status row; a whole ledger |
| [snapshots-list.R:126](../../../R/snapshots-list.R#L126), [219](../../../R/snapshots-list.R#L219) | snapshots | metadata record read |
| [diagnostic-decoder.R:595-600](../../../R/diagnostic-decoder.R#L595-L600), [790](../../../R/diagnostic-decoder.R#L790) | runs | full validation; full decode |
| [indicator-dev.R:129-145](../../../R/indicator-dev.R#L129-L145) | dates | one `ORDER BY ts_utc DESC LIMIT ?` window |
| [history-prepare.R:63-92](../../../R/history-prepare.R#L63-L92), [snapshot-hash-sql.R:436-452](../../../R/snapshot-hash-sql.R#L436-L452) | chunks or batches (bounded by size, not per row) | one range query |

## C. Temp tables and registered frames

| Object | Created | Used | Removed |
| --- | --- | --- | --- |
| `ledgr_ingest_*` registered frame | [snapshot_adapters.R:288](../../../R/snapshot_adapters.R#L288) | source of `COPY ... TO parquet` | `on.exit` unregister (289) |
| `ledgr_ingest_*.parquet` temp file | [snapshot_adapters.R:287-295](../../../R/snapshot_adapters.R#L287-L295) | `COPY <table> FROM` | `on.exit` unlink (290) |
| `ledgr_input_*` registered frame | [snapshot-native.R:15-19](../../../R/snapshot-native.R#L15-L19) | fact IDs, section hashes, block encoding; on the private connection, or the source connection for a single instrument block (107) | `on.exit` release |
| `ledgr_levels_*` | [observation-fields.R:76](../../../R/observation-fields.R#L76) | level suffixes for cell hashes | `on.exit` release |
| `ledgr_keys_*` | [parameter-read.R:149](../../../R/parameter-read.R#L149) | request keys joined to parameter nodes | `on.exit` release |
| `ledgr_diagnostic_axis_*`, `ledgr_diagnostic_opening_*` | [diagnostic-decoder.R:417-420](../../../R/diagnostic-decoder.R#L417-L420), [734](../../../R/diagnostic-decoder.R#L734) | config axis and opening positions inside validation and decode | `on.exit` release |
| `temp_fills_*` `TEMP TABLE` | [backtest-fills.R:91-110](../../../R/backtest-fills.R#L91-L110) | accumulates replayed fills | `DROP TABLE IF EXISTS` on exit, skipped when the connection itself is temporary (112-114) |
| `ledgr_source_*` attached catalogue | [snapshot-source.R:174-193](../../../R/snapshot-source.R#L174-L193) | external snapshot, read-only | `DETACH` on release |
| DBI append view | inside `dbAppendTable` ([rng.R:225-242](../../../R/rng.R#L225-L242)) | each append | by the driver |

Names come from `basename(tempfile(...))`. Registered frames live on the
connection that also runs the caller's transaction.

## D. Thread, pragma and version settings

| Setting | Where | Note |
| --- | --- | --- |
| `threads = "1"` | [snapshot-native.R:8](../../../R/snapshot-native.R#L8) | private in-memory admission connection only |
| `SET disabled_compression_methods` (adds `roaring`) | [store-gate.R:253-256](../../../R/store-gate.R#L253-L256) | every `ledgr_store_open()`; instance-wide; not restored |
| `shared_home = FALSE` | [public-api.R:1-8](../../../R/public-api.R#L1-L8) | when the installed duckdb has the argument |
| `COLLATE "binary"` | [snapshot-hash-sql.R:374](../../../R/snapshot-hash-sql.R#L374) | the only explicit collation in SQL |
| `duckdb (>= 2.0.0)` | `DESCRIPTION` line 26 | floor |

Not set anywhere: threads on store connections, `memory_limit` (the decoder
explains why it must not touch it,
[diagnostic-decoder.R:43-46](../../../R/diagnostic-decoder.R#L43-L46)),
`default_collation`, `preserve_insertion_order`, time zone, `bigint` mapping.
No `packageVersion("duckdb")` check exists; version sensitivity is handled by
the engine pin (section 1), by a formals check, and by comments naming 1.5.6,
2.0.0 and 2.0.1 behaviour ([public-api.R:20-63](../../../R/public-api.R#L20-L63),
[snapshot-hash-sql.R:365](../../../R/snapshot-hash-sql.R#L365),
[store-gate.R:244-252](../../../R/store-gate.R#L244-L252)). ledgr can join a
caller's already-open instance with the caller's settings
([public-api.R:56-83](../../../R/public-api.R#L56-L83)).

## E. Where string order is established, and where the two meet

Established in SQL.

- Bytes, explicitly: every hash path (`encode(col) ASC NULLS LAST`), fact
  reads for the provider, corporate-action rows.
- DuckDB default VARCHAR order: default universe
  ([experiment.R:500](../../../R/experiment.R#L500)); decoder axis rank and set
  rank ([diagnostic-decoder.R:198](../../../R/diagnostic-decoder.R#L198),
  [228](../../../R/diagnostic-decoder.R#L228)); seal read-back of facts; run and
  sweep listings; walk-forward evaluations; hydration and mark reads.

Established in R.

- C-locale, explicit radix: provider key, instrument sort at ingest, fact
  settle order (except corporate actions,
  [availability-facts.R:1236-1241](../../../R/availability-facts.R#L1236-L1241)),
  section names, feature definition order, selection ties, run-ID order in
  the decoder, valuation rows.
- Locale (default `order()` with a character key): membership header and
  interval tie-breaks (section 3 table); warm-up diagnostics
  ([backtest-results.R:1257](../../../R/backtest-results.R#L1257)); frozen rows
  before a later radix sort ([valuation-summary.R:120](../../../R/valuation-summary.R#L120),
  [165](../../../R/valuation-summary.R#L165)).

Where the two are compared or merged.

1. Decision ordinals: R radix member order (fold) against SQL default order
   (`irank`), checked for equality per stored decision. Section 4.
2. Membership set rank: R locale `order()` in the provider plan against SQL
   default order in the decoder; the result decides which of two tied sets
   wins. Section 3.
3. Universe order: SQL default order feeds R planes; later the provider key
   re-sorts with radix. The axis is members in key order, so the two orders
   meet when a membership rule is used.
4. Elsewhere R places rows by `match`/`fmatch`, not by position, so the SQL
   order is not load-bearing (hydration, marks, tags, provenance, counts).

No `stringi` or ICU call was found. `collapse` is used for matching
(`fmatch`, `any_duplicated`), not ordering, in the files read.

## F. Not determinable by reading; needs an executed probe

1. Whether `system.main.encode(col) = encode(?)` and `ORDER BY encode(col)`
   use the primary-key index or zone maps, and how the plain `col = ?`
   spelling differs in plan and time on the same table.
2. Whether the header-with-counts query pushes the snapshot filter into its
   grouped subqueries, or aggregates every snapshot's bars.
3. Whether DuckDB's default VARCHAR order equals byte order for all
   identifiers in use, and whether a joined caller instance with a different
   `default_collation` changes `ORDER BY instrument_id` (universe order,
   decoder ranks).
4. Whether R's locale `order()` can differ from byte order for any stored
   `set_id` or `fact_id`, including rows written through the low-level
   append path, on Windows and Linux locales.
5. Driver type mapping at the crossing: BIGINT counts and `row_number()`
   (double or integer64), TIMESTAMP zone attribute, LIST to R list, NaN
   against NULL round trip; stability of the R-serialization summary hash
   across duckdb releases.
6. Thread sensitivity: time and peak memory of the hash batches (list
   aggregate per 10,000-row block), the diagnostic validation and the hold
   decode at 1 and N threads; that the root is identical across thread counts.
7. Cost of the Parquet temp-file round trip against a direct insert from the
   registered frame and against `dbAppendTable`.
8. Cost of the hydration `ORDER BY` and of binding one parameter per
   instrument per chunk at large universes.
9. Real size of the fact tables crossing at preparation and at seal on a
   point-in-time universe (membership set rows), and the R time of the
   per-instrument segment compile.
10. Fixed cost per call of: marker read, transaction probe, register and
    unregister, `CHECKPOINT` after pure reads, store open with retry.
11. Edge agreement of drawdown and total return between the R kernel and the
    two SQL forms (zero or negative running maximum, NaN equity, one row).
12. Whether an ISO string with `T` and `Z` bound to a TIMESTAMP comparison
    ([indicator-dev.R:60-64](../../../R/indicator-dev.R#L60-L64)) casts as
    intended on all supported duckdb versions.
13. Time the fold's write transaction is held and the peak memory of the
    in-transaction validation at large pulses x instruments.
14. Whether the cutoff indexes on the fact tables are used by any query.
