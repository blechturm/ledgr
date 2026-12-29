# Investigation B: statement inventory by effect

Role: inventory for the [Cut 70 proposal, revision 3](correctness_b_proposal.md),
2026-12-29. Product: integration line; every file named here is identical
there and on the release build `4bbd890d`. Nothing here is implemented.

> **Revision 3, on the maintainer's disposition of the focused Type 2
> challenge (2026-12-29): no statement is edited.** Every row marked
> PROTECT below is now disposed **CHECK** on a supplied connection (a
> setting in force is refused at the store gate or before the effect) and
> **PIN** on a connection ledgr opened. The rows are kept as written: they
> record what each statement does and what a setting could change, which is
> what the controls in the proposal's section 3 exercise. A setting changed
> and restored between two checks by coordinated caller code is outside the
> v0.3.0 guarantee and is recorded there as a residual limitation.

**How it was made.** A read-only agent followed the call chain of each of
the six caller-connection entries and `ledgr_db_init()` and listed every
SQL statement. The independent coverage review added gaps and executed a
small probe. Column "Seen": `read` means I read the lines; `map` means the
agent's listing; `review` means the reviewer's finding, with `run` where
its probe executed it. The cut confirms every `map` row line by line.

**Settings.** O: an order with no stated direction or null placement.
C: a text comparison, join, grouping or order under the default collation.

**Dispositions.**

| Code | Meaning |
| --- | --- |
| PROTECT | Revision 2: write the statement in setting-independent form. **Withdrawn in revision 3; read as CHECK on a supplied connection and PIN on an owned one** |
| INVARIANT | Already in that form. No change; kept as a witness |
| HASH | The rows read are bound by a hash checked afterwards; a different row set refuses |
| REKEY | R re-keys or re-sorts every consumer with byte order; the row set is selected by bytes |
| EXAMPLE | Changes which examples or what wording a refusal shows, not whether it refuses |
| CHECK | Covered by the settings checks around it; see the residual limitations in the proposal, section 1 |
| PIN | Runs only on a pinned connection |
| ISOLATED | Runs on a private in-memory instance ledgr never hands out |

## 1. Shared blocks on every supplied-connection entry

| Statement | Where | Setting | Effect | Disposition | Seen |
| --- | --- | --- | --- | --- | --- |
| Catalogue lookup, `duckdb_databases()`; selected in R by path and alias equality | `R/snapshot-source.R:18` | none | Which catalogue | INVARIANT | map |
| Store gate: schema metadata, no filter, no order; R matches keys and radix-sorts | `R/store-gate.R:141-143` | none | Refusal | INVARIANT | map |
| Transaction probe, two `current_transaction_id()` | `R/diagnostic-decoder.R:85-89` | none | Internal | INVARIANT | read |
| Parameter scan and payload: joins on `owner_kind`, `role`, `kind` against package constants; parent ID by bytes; integer order stated | `R/parameter-read.R:18-61` | C on constants | Returned notes; config that feeds clock, positions, publication | HASH (`:137`, `:153-160`); the cut shows a case-variant role or kind row refuses | map, review |
| Snapshot metadata read, text through `encode()` | `R/snapshot-metadata.R:69-81` | none | Returned | INVARIANT | map |

## 2. `ledgr_snapshot_create()`

| Statement | Where | Setting | Effect | Disposition | Seen |
| --- | --- | --- | --- | --- | --- |
| Duplicate check, `encode(snapshot_id)` | `R/snapshots-create.R:66-70` | none | Refusal | INVARIANT | map |
| `INSERT` of the envelope; appends of parameter owners and nodes, bound values | `R/snapshots-create.R:80-84`, `R/parameter-store.R:128-129` | none | Written | INVARIANT; witness inside a caller transaction over both tables | map, review |

## 3. `ledgr_snapshot_list()` and `ledgr_snapshot_info()`

| Statement | Where | Setting | Effect | Disposition | Seen |
| --- | --- | --- | --- | --- | --- |
| List: joins and groups on `encode(snapshot_id)`; `ORDER BY s.created_at_utc, s.snapshot_id` | `R/snapshots-list.R:71-106` | O, C on the tie-break | **Returned order.** Creation times are whole seconds, so the ID decides ties | PROTECT: both directions stated, ID by bytes | read |
| List: `s.status IN (?)` | `R/snapshots-list.R:67` | C | Which rows return | INVARIANT by domain: the argument is upper-cased and checked against three values (read), and a table constraint limits the column to the same three (map, `R/db-schema-current.R:40`) | read, map |
| Info: header and counts, `encode(snapshot_id)` | `R/snapshots-info.R:112-143` | none | Returned | INVARIANT | map |
| Info: quarantine count, `reason = ?` | `R/snapshots-info.R:76-80` | C | Returned count | PROTECT. The reason is a package constant, but rows of an unsealed snapshot can be the caller's | map, review |

## 4. `ledgr_snapshot_seal()`

| Statement | Where | Setting | Effect | Disposition | Seen |
| --- | --- | --- | --- | --- | --- |
| Status, bar and instrument counts, `encode(snapshot_id)` | `R/snapshots-seal.R:88-128` | none | Refusal | INVARIANT | map |
| Already SEALED: verification envelope, `WHERE snapshot_id = ?` | `R/snapshot-verification.R:83-90` | C | **Returned root** | PROTECT | read |
| Instruments without an instrument row; sub-second bars; bad OHLC | `R/snapshots-seal.R:291-304`, `:316-327`, `:344-386` | O, C on `instrument_id` | Refusal; examples | EXAMPLE. The class comes from the first row of a discriminator ordered explicitly descending; the cut shows its value domain | map, review |
| **Relation discovery**: `information_schema.tables` by catalogue, schema and a table-name list | `R/availability-persistence.R:102-111` | C | Which fact tables are read; a miss zeroes two stored counts | PROTECT | read |
| Up to ten fact reads, snapshot by bytes, `ORDER BY` family keys | `R/availability-persistence.R:114-122` | O, C on order | Admission; `fact_family_count`, `quarantined_observation_count` through row counts | REKEY: radix order (`R/availability-facts.R:2097-2102`, `:2168-2176`), `match()` (`R/availability-persistence.R:188`), sorted session dates (`:399`), set comparisons (`R/fact-evidence.R:231-259`). The cut traces each consumer | map, review |
| Rule-6 hash: keys, order and blocks by bytes | `R/snapshot-hash-sql.R:265-442`, `R/snapshot-native.R:69-72`, `R/observation-fields.R:192-277` | none | **Written hash** | INVARIANT. Existing tests seal under descending order, nulls first and `nocase` | map |
| Hash path's catalogue read: `table_name IN (…)`, `constraint_type = 'PRIMARY KEY'` | `R/snapshot-hash-sql.R:206-211` | C on catalogue names | Which columns are hashed | PROTECT | map, review |
| FAILED marker, metadata and SEALED updates: ID by bytes, `status = 'CREATED'` | `R/snapshots-seal.R:145-157`, `:182-194`, `R/snapshot-metadata.R:42-44` | C on `status` | **Written** | INVARIANT by domain (constraint). The marker's transaction is guarded by a settings check, LDG-3459 | read, map |

## 5. `ledgr_validate_schema()` and `ledgr_db_init()`

| Statement | Where | Setting | Effect | Disposition | Seen |
| --- | --- | --- | --- | --- | --- |
| Four catalogue reads: tables, columns, constraints, indexes, by catalogue and schema, ordered by names | `R/db-schema-current.R:592-632` | O, C | **Which rows enter** an `identical()` comparison with a private reference (`R/db-schema-validate.R:376`). Review, run: an accent-distinct catalogue gave a false refusal | PROTECT | map, review (run) |
| Init signature: three ordered `string_agg` hashes; a changed setting gives a cache miss | `R/db-schema-validate.R:383-401` | O, C | Cache key | PROTECT with the four above; under the pin during init | map |
| Store existence probe by database name | `R/store-gate.R:208-216` | C | Create or validate | PIN (init's own connection) | map |
| The private reference | `R/db-schema-validate.R:27-40` | none | Expected catalogue | ISOLATED | read |

## 6. `ledgr_state_reconstruct()`

Refuses an active or aborted caller transaction before any statement
(`R/public-api.R:222-225`, read). Everything below except binding runs in
ledgr's transaction.

| Statement | Where | Setting | Effect | Disposition | Seen |
| --- | --- | --- | --- | --- | --- |
| Run row, twice | `R/snapshot-source.R:139-142` | C `run_id` | Source choice; status decides publish or repair | PROTECT | map |
| Completion row | `R/run-finalize.R:9-13` | C | Admission | PROTECT (R compares the ID afterwards, `:35`) | map |
| Run features | `R/run-record.R:103-105` | C | Admission | PROTECT | map |
| Provenance: `LEFT JOIN … ON p.run_id = r.run_id WHERE r.run_id = ?` | `R/strategy-extract.R:11-34` | C on both | Schedule counts written to telemetry | PROTECT, both sides | map, review |
| Metric context | `R/metric-context.R:634-638` | C | Admission | PROTECT | map |
| Stop and fill existence probes | `R/derived-state.R:102-104`, `:138-140` | C | Admission | PROTECT | read |
| **Ledger replay**, `WHERE run_id = ? ORDER BY event_seq` | `R/derived-state.R:151-160` | O, C | **Equity written and returned** | PROTECT | read |
| **Stored equity**, `WHERE run_id = ? ORDER BY ts_utc` | `R/run-finalize.R:188-196` | O, C | Decides whether repair rewrites | PROTECT | map |
| **`DELETE` equity** | `R/derived-state.R:276`, `R/run-finalize.R:354-358` | C | **Write scope** | PROTECT | read |
| **`UPDATE` run status** | `R/derived-state.R:121` | C | **Write scope** | PROTECT | read |
| Telemetry upsert, `ON CONFLICT (run_id)` | `R/derived-state.R:126-132` | C. **The conflict target follows the collation.** Challenge, run: under `nocase` an upsert of one run updated every case variant and inserted nothing; with the session pin it inserted the one run | **Write scope** | PIN on owned connections, CHECK on supplied ones. No rewrite. In the case-distinct controls | read, challenge (run) |
| **Dense pulse axis**: `snapshot_id = ?`, instrument join, `DISTINCT ts_utc`, `ORDER BY ts_utc` | `R/backtest-runner.R:771-794` | O, C | **The clock** (`R/history-substrate.R:13-42`). Review, run: reversed under a descending default | PROTECT | map, review (run) |
| **Availability marks**: `snapshot_id = ?`, instrument list, no order | `R/derived-state.R:338-345` | C | **Marks written.** R places by instrument and pulse, not snapshot. Review, run: another snapshot's closes entered | PROTECT `snapshot_id`; the instrument list is exact-matched in R | read, review (run) |
| Dense close map; history start | `R/derived-state.R:286-296`, `R/backtest-runner.R:319-326` | C `snapshot_id` | Marks; calendar | PROTECT `snapshot_id` | map |
| Declared sessions, snapshot by bytes, stated order | `R/availability-provider.R:22-31` | none | Calendar | INVARIANT | map |
| Source proof: envelope, then the rule-6 hash | `R/snapshot-verification.R:83-90` | C | Admission | PROTECT (the envelope, as in section 4) | read |
| **Incomplete runs only: the decoder as write admission.** Coverage, summary, sequence intervals, pair association, anchors, the axis, residual and reconciliation reads | `R/diagnostic-decoder.R:135-148`, `:353-515`, `:527-545`, `:744-765`; `R/diagnostic-codec.R:211-215`; `R/diagnostic-records.R:22-53` | O, C throughout | **Authorizes repair or publication** | CHECK. Between two settings checks inside ledgr's transaction. WS132 writes the axis statement byte-exact. The residual is stated in the proposal | map, review |

## 7. Connections ledgr owns

| Group | Where, by example | Disposition |
| --- | --- | --- |
| Run admission and reopening, export, run lists, result and diagnostic reads, publication and repair, snapshot import, open and default selection, promotion, saved sweeps, walk-forward lookup; held, reopened and borrowed handles; workers | `R/run-store.R`, `R/backtest-results.R`, `R/snapshots-info.R:185-196`, `R/promotion-context.R`, `R/sweep-persistence.R`, `R/walk-forward*.R` | PIN, as one group. Executed for 17 surfaces under 8 settings and for a setting changed between two statements, on both DuckDB versions. The cut extends the witness to mid-run publication, recovery, saved sweeps and walk-forward lookup |
| Schema reference; CSV scratch reader; admission connection, with its positional `ORDER BY input_index` | `R/db-schema-validate.R:35`, `R/csv-utils.R:74`, `R/snapshot-native.R:8`, `:130-134` | ISOLATED: each is `duckdb::duckdb()` with no path, a fresh in-memory instance (read) |

## 8. Where caller code can run inside the six entries

| Mechanism | Found | Handling |
| --- | --- | --- |
| Lazy arguments first evaluated after the gate | `snapshot_id`, `meta` in create (`:50`, `:56`); `snapshot_id` in seal (`:84`) and info (`:108`); `status` in list (`:54`, read) | A setting left changed is refused by the next check, before the return or the effect. Create has no check beyond the gate, because its statements are invariant (section 2). A setting restored before the argument returns touches no ledgr statement |
| Method dispatch on a classed argument | Wherever an argument is re-validated, for example `R/snapshots-hash.R:35` during seal | As lazy arguments |
| Callbacks | None in these chains | - |
| Conditions signalled before the last statement | None found by reading; a driver or base warning cannot be ruled out | As lazy arguments |
| Error unwinding | Seal: an error between lines 179 and 200 reaches a caller handler with ledgr's transaction open; a hash failure is followed by the FAILED-marker transaction | The marker's guard, LDG-3459 |
| Finalizers | Possible at any allocation | Persistent change: the next check. Change and restore inside one finalizer: no ledgr statement runs under it (challenge, run). Coordinated change and restore across statements: outside the guarantee, recorded as a residual |

## 9. Counts

| | Statements |
| --- | ---: |
| Edited | none (revision 3) |
| Marked PROTECT in revision 2, now CHECK and PIN | about 30, in twelve files |
| Left as they are, with a stated reason | every other statement on the six entries |
| On pinned connections, not edited | about 180 identifier comparisons and 80 unqualified orders (static count, investigation B section 2) |
