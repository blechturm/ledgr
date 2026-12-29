# Cut 70 LDG-3460 statement dispositions

Proposal for the owner. Second-task refresh at HEAD 5001bb0ec, after the
WS123 merge and the recovery pre-commit settings check. Starts from
`../ws3_ws9/correctness_b_inventory.md` in the audit checkout and revision 3,
sections 1-6. No SQL or production file is changed. Locations below are
statement issue sites or the literal builder, not historical line numbers.
Shared statements are listed once; repetition on a call chain does not create
a different disposition. DDL and parameterized families are expanded below.
DBI transaction and append operations are included, even when the driver
implements part of them without SQL. PRIVATE denotes the separate in-memory
schema reference or native admission instance, never the supplied connection.

One disposition per row. CHECK means the supplied-connection route (the same
statement on an owned connection additionally benefits from the pin). PIN is
reserved for statements reached only through an owned open. OPEN is an
unresolved row rather than an invented eighth disposition. No claim is made
about coordinated transient interference excluded by proposal section 1.

| Location | Statement / effect | Disposition | Code reason |
| --- | --- | --- | --- |
| R/snapshot-source.R:18 | Catalogue names and paths; selects source | INVARIANT | No text predicate in SQL; exact R equality selects the catalogue. |
| R/store-gate.R:217 | Metadata, types and effective settings; admission | INVARIANT | Reads every metadata row; R matches keys, validates shape and refuses settings. |
| R/store-gate.R:199 | SELECT current_setting, three columns; return/commit admission | INVARIANT | No row-dependent ordering or text comparison; R validates literal values. |
| R/diagnostic-decoder.R:85,89 | Two transaction-ID SELECTs | INVARIANT | Scalar integer identity; independent of the three settings. |
| R/output-handler.R:82 | DBI BEGIN, COMMIT, error ROLLBACK | INVARIANT | Transaction commands contain no selection, key or order. |
| R/parameter-read.R:18-46 via :6 | Parameter shape scan SELECT; config/notes admission | HASH | Binding and counts are checked in parameter_read before payload use. |
| R/parameter-read.R:52-61 via :6 | Ordered parameter payload SELECT; config/notes | HASH | Tree shape and restored value fingerprint checked in parameter_restore before use. |
| R/snapshot-metadata.R:78-89 | Empty metadata owner/tree proof; notes | INVARIANT | Owner kind, ID, role and kind use encode; aggregate plus LIMIT 2 detects multiplicity. |
| R/snapshots-info.R:198-199 | Snapshot metadata rows; notes/header | INVARIANT | The single-ID route reached by seal uses encode; implicit-open all-row ordering is outside these seven entries. |
| R/rng.R:246; R/parameter-store.R:128 | Append parameter_owners | INVARIANT | Qualified destination, bound rows, no predicate or implicit ordering. |
| R/rng.R:246; R/parameter-store.R:129 | Append parameter_nodes | INVARIANT | Qualified destination, bound rows, no predicate or implicit ordering. |
| R/snapshots-create.R:66-70 | Duplicate snapshot ID count | INVARIANT | Both sides of ID equality encoded. |
| R/snapshots-create.R:80-84 | INSERT snapshot envelope | INVARIANT | Explicit columns and bound values; no selection. |
| R/snapshots-list.R:71-106 | Header/count SELECT, optional status filter, implicit list order | CHECK | Entry gate and both successful-return checks protect the supplied route; status domain constrained. |
| R/snapshots-info.R:146; R/snapshots-info.R:114-144 | Header/count SELECT | INVARIANT | Snapshot joins, groups and filter use encoded IDs, no returned multirow order. |
| R/snapshots-info.R:76 | Quarantine reason count | CHECK | Reason text comparison can collate; info checks before return at line 86. |
| R/snapshots-seal.R:88 | Status/root SELECT | INVARIANT | Encoded snapshot ID. |
| R/snapshots-seal.R:122 | Bar count | INVARIANT | Encoded snapshot ID. |
| R/snapshots-seal.R:127 | Instrument count | INVARIANT | Encoded snapshot ID. |
| R/snapshot-verification.R:83 | Verification envelope; returned root/source admission | CHECK | Text ID equality depends on collation; entry and later seal check protect successful return. |
| R/snapshots-seal.R:310 | Missing instruments SELECT | EXAMPLE | Join and scope are encoded; collation/order can change examples, never whether a missing instrument exists. |
| R/snapshots-seal.R:335 | Subsecond bar SELECT LIMIT 5 | EXAMPLE | Encoded scope and numeric timestamp predicate; any row means same refusal. |
| R/snapshots-seal.R:363 | Invalid OHLC SELECT LIMIT 5 | EXAMPLE | non_positive explicitly DESC selects the subclass first; its domain is TRUE/FALSE, never NULL for a selected invalid constrained bar. |
| R/availability-persistence.R:102 | Discover availability tables | CHECK | Catalogue/table-name text predicates; seal checks before effects. |
| R/availability-persistence.R:114 | Read snapshot_fact_families | CHECK | Encoded scope, implicit key order; seal checks before effects. |
| R/availability-persistence.R:114 | Read snapshot_source_metadata | CHECK | Same builder and seal checks. |
| R/availability-persistence.R:114 | Read snapshot_session_overrides | CHECK | Same builder and seal checks. |
| R/availability-persistence.R:114 | Read snapshot_membership_sets | CHECK | Same builder and seal checks. |
| R/availability-persistence.R:114 | Read snapshot_membership | CHECK | Same builder and seal checks. |
| R/availability-persistence.R:114 | Read snapshot_trading_status | CHECK | Same builder and seal checks. |
| R/availability-persistence.R:114 | Read snapshot_lifetime | CHECK | Same builder and seal checks. |
| R/availability-persistence.R:114 | Read snapshot_equity_corporate_actions | CHECK | Same builder and seal checks. |
| R/availability-persistence.R:114 | Read snapshot_sessions | CHECK | Same builder and seal checks. |
| R/availability-persistence.R:114 | Read snapshot_observation_quarantine | CHECK | Same builder and seal checks; count is consumed as metadata. |
| R/availability-persistence.R:50 | Hash-rule SELECT | INVARIANT | Encoded snapshot ID; scalar integer rule. |
| R/availability-persistence.R:297 | Known instrument IDs for fact admission | INVARIANT | Encoded snapshot filter; exact membership tests run in R. |
| R/snapshots-seal.R:249 | Bar count/min/max for metadata | INVARIANT | Encoded scope, order-independent aggregates. |
| R/snapshots-seal.R:261 | Instrument count for metadata | INVARIANT | Encoded snapshot ID. |
| R/snapshot-metadata.R:42 | UPDATE typed metadata | INVARIANT | Encoded scope, bound values; status constrained to uppercase enum. |
| R/snapshots-seal.R:159,176 | FAILED-marker BEGIN/COMMIT | INVARIANT | Transaction commands; marker guard checks before starting it. |
| R/snapshots-seal.R:161 | UPDATE FAILED marker | INVARIANT | Encoded ID; constrained status; settings guard at line 146. |
| R/snapshots-seal.R:180,181,187,219,227 | Main seal BEGIN/ROLLBACK/COMMIT (including error rollback) | INVARIANT | No key/order; pre-commit settings check is last query. |
| R/snapshots-seal.R:198 | UPDATE SEALED status/root/time | INVARIANT | Encoded ID; constrained status. |
| R/snapshots-seal.R:212 | Verify sealed transition SELECT | INVARIANT | Encoded ID; exactly one row checked in R. |
| R/public-api.R:92 | CHECKPOINT qualified catalogue | INVARIANT | No row selection or order. |
| R/snapshots-hash.R:52 | Hash-rule marker SELECT | INVARIANT | Encoded snapshot ID. |
| R/snapshot-hash-sql.R:152 | Native-engine witness SELECT | INVARIANT | Literal witness with explicit sort keys/directions. |
| R/snapshot-hash-sql.R:206 | Hash catalogue types/primary keys UNION | CHECK | Catalogue/schema encoded; table-name list and constraint_type compare text; successful seal checks before effect. Recovery has additional entry gates. |
| R/snapshot-hash-sql.R:265 | Combined section count/key-validity/empty digest SELECT | INVARIANT | Encoded scope and text keys; aggregates independent of input order. |
| R/snapshot-hash-sql.R:353 | Batch boundary SELECT | INVARIANT | Encoded keys with ASC NULLS LAST; R checks exact boundary positions. |
| R/snapshot-hash-sql.R:442 | Bounded block SELECT per table/range | INVARIANT | Encoded scope/keys; explicit ASC NULLS LAST, returned block numbers index the digest vector. |
| R/snapshot-hash-sql.R:455 | SHA256 bound section payload | INVARIANT | Scalar bound string; no comparison or order. |
| R/snapshot-hash-sql.R:494 | UNION of small-section digest queries | INVARIANT | Encoded keys/scope and explicit ordered aggregation; results keyed by section. |
| R/snapshot-native.R:72 | Instrument cursor SELECT | INVARIANT | Encoded snapshot ID and instrument order ASC NULLS LAST. |
| R/snapshot-native.R:18 via :108 | Registered instrument-block hash query | INVARIANT | On supplied source, positional input_index or encoded keys with explicit order; private execution is additionally isolated. |
| R/observation-fields.R:244 | Observation admission aggregate | INVARIANT | Scope, reason, field names and quarantine keys encoded. |
| R/observation-fields.R:277 | Observation cursor SELECT | INVARIANT | Encoded joins/scope, integer level order explicit ASC. |
| R/store-gate.R:338 | Roaring compression SET | INVARIANT | Precedes pin; scalar setting/concat only, no data keys or unqualified order. |
| R/store-gate.R:147 | SET SESSION default_order | INVARIANT | Literal setting assignment; establishes part of the pin without reading store rows. |
| R/store-gate.R:148 | SET SESSION default_null_order | INVARIANT | Literal setting assignment; establishes part of the pin without reading store rows. |
| R/store-gate.R:149 | SET SESSION default_collation | INVARIANT | Literal setting assignment; establishes part of the pin without reading store rows. |
| R/store-gate.R:156 | RESET SESSION default_order | INVARIANT | Handover assignment, no row keys/order; session scope leaves peers unchanged. |
| R/store-gate.R:156 | RESET SESSION default_null_order | INVARIANT | Handover assignment, no row keys/order; session scope leaves peers unchanged. |
| R/store-gate.R:156 | RESET SESSION default_collation | INVARIANT | Handover assignment, no row keys/order; session scope leaves peers unchanged. |
| R/store-gate.R:293 | Store occupancy SELECT | PIN | Init's connection is pinned before this database-name predicate. |
| R/store-gate.R:306-311; R/rng.R:246 | DBI transaction and marker append | PIN | Empty-store init only, pin held throughout schema publication. |
| R/db-schema-validate.R:383 | Schema signature SELECT with three ordered aggregates | PIN | Called by init under pin; this entry is not public validate. |
| R/db-schema-current.R:592 | Tables catalogue SELECT | CHECK | Supplied validate entry/return checks; init uses pin. |
| R/db-schema-current.R:601 | Columns catalogue SELECT | CHECK | Same protected route; text catalogue filter/order. |
| R/db-schema-current.R:611 | Constraints catalogue SELECT | CHECK | Same protected route; text catalogue filter/order. |
| R/db-schema-current.R:626 | Indexes catalogue SELECT | CHECK | Same protected route; text catalogue filter/order. |
| R/db-schema-validate.R:37-39; R/db-schema-current.R:574,592-632 | Reference DDL and four catalogue SELECTs | ISOLATED | Fresh private in-memory connection; never supplied or handed out. |
| R/snapshot-source.R:159 | Run source SELECT, before binding and in transaction | CHECK | run_id text equality; recovery repeats store gate after binding and inside transaction, then checks settings at R/derived-state.R:36 before commit. |
| R/snapshot-source.R:193 | Attached catalogue names SELECT | INVARIANT | No predicate/order; collision check in R lowercases aliases. |
| R/snapshot-source.R:202,209 | DETACH and ATTACH READ_ONLY | INVARIANT | Quoted aliases/paths, no text comparison or row order. |
| R/run-finalize.R:9 | Completion row SELECT | CHECK | run_id equality; admission requires one row and exact ID, inside gated recovery. |
| R/run-record.R:103 | Run features SELECT | CHECK | run_id equality; gated recovery, field-set validation. |
| R/strategy-extract.R:11-34 | Run/provenance LEFT JOIN SELECT | CHECK | Both ID comparisons follow collation; recovery gates precede it. |
| R/metric-context.R:634 | Metric context SELECT | CHECK | run_id equality; gated recovery. |
| R/derived-state.R:112 | Stop existence SELECT | CHECK | run_id/outcome text predicates; recovery gates and pre-commit settings check at R/derived-state.R:36. |
| R/derived-state.R:148 | Fill existence SELECT | CHECK | run_id/event_type text predicates; recovery gates and pre-commit settings check at R/derived-state.R:36. |
| R/derived-state.R:161 | Ordered ledger replay SELECT | CHECK | run_id and implicit event_seq order; recovery gates and pre-commit settings check at R/derived-state.R:36. |
| R/run-finalize.R:188 | Stored equity SELECT | CHECK | run_id and implicit time order; inside gated recovery. |
| R/derived-state.R:286 | DELETE repair equity | CHECK | Runs inside ledgr_recover_run's transaction; R/derived-state.R:36 checks settings after rebuilding and before commit, so a setting left changed rolls back the deletion. |
| R/run-finalize.R:354 | DELETE publication equity | CHECK | Recovery publication uses this producer inside the same transaction; R/derived-state.R:36 refuses a setting left changed before commit and rolls back its written scope. |
| R/rng.R:246 via R/derived-state.R:287 and R/run-finalize.R:359 | Append rebuilt equity | INVARIANT | Bound typed rows into qualified relation; deletion admission is separately CHECK. |
| R/derived-state.R:131 | UPDATE run terminal status | CHECK | ledgr_publish_status runs inside recovery's transaction; the settings check at R/derived-state.R:36 precedes commit and rolls back any wrong-book update. |
| R/derived-state.R:136 | Telemetry ON CONFLICT upsert | CHECK | Collation-sensitive conflict target; the recovery transaction's settings check at R/derived-state.R:36 refuses before commit and rolls back the upsert. |
| R/backtest-runner.R:771 | Dense pulse axis SELECT | CHECK | Snapshot/instrument text filters and implicit chronology; recovery entry gates. |
| R/derived-state.R:348 | Availability marks SELECT | CHECK | Snapshot text filter can include a collating sibling; recovery gates and pre-commit settings check at R/derived-state.R:36. |
| R/derived-state.R:296 | Dense closes SELECT | CHECK | Snapshot text filter and implicit order; recovery gates and pre-commit settings check at R/derived-state.R:36. |
| R/backtest-runner.R:319 | History-start MIN timestamp SELECT | CHECK | Snapshot text filter; recovery entry gates. |
| R/availability-provider.R:22 via :357 | Declared sessions SELECT | INVARIANT | Snapshot encoded, encoded text keys and explicit ASC NULLS LAST. |
| R/diagnostic-decoder.R:135 | Diagnostic run-axis SELECT | CHECK | Text ID predicate; incomplete recovery gates. |
| R/diagnostic-decoder.R:353 | Interval/chronology aggregate SELECT | CHECK | Text run ID and implicit window order; incomplete recovery gates. |
| R/diagnostic-decoder.R:374 | Pair and physical-fill association aggregate SELECT | CHECK | Text joins across snapshot/run/ledger; same incomplete recovery gates. |
| R/diagnostic-decoder.R:404 | Execution-sequence order aggregate SELECT | CHECK | Implicit window order; same incomplete recovery gates. |
| R/diagnostic-decoder.R:426 | Anchor key/opening/chain aggregate SELECT | CHECK | Text instrument keys and implicit window order; same incomplete recovery gates. |
| R/diagnostic-decoder.R:470 | Decision-axis and finite-close aggregate SELECT | CHECK | Text snapshot/instrument keys and implicit window order; same incomplete recovery gates. |
| R/diagnostic-decoder.R:527 | Diagnostic coverage SELECT | CHECK | Text run ID list; same incomplete recovery gates. |
| R/diagnostic-decoder.R:744 | Logical diagnostic SELECT, including optional held-row CTE | CHECK | Same gates; read results authorize incomplete recovery only. |
| R/diagnostic-decoder.R:763 | Special diagnostic records SELECT | CHECK | Same gates; physical stop/error/feature rows constrain held-row materialization. |
| R/diagnostic-codec.R:211 | Diagnostic summary SELECT | CHECK | Text run IDs; same incomplete recovery gates. |
| R/diagnostic-records.R:22 | Invalid residual discriminator SELECT LIMIT 1 | CHECK | Text run IDs; same incomplete recovery gates. |
| R/diagnostic-records.R:50 | Reconciliation cash/exposure SELECT | CHECK | Text run IDs and implicit sequence order; summary fingerprint checked afterwards. |
| R/diagnostic-decoder.R:159,162; R/parameter-read.R:147 | Register/unregister request relations | INVARIANT | Driver relation registration, no SQL comparison/order; read SQL separately listed. |

## Shared builders and branches

| Location | Statement / effect | Disposition | Code reason |
| --- | --- | --- | --- |
| R/snapshots-info.R:144 via :146 | Small header SELECT used during source preparation | INVARIANT | Single encoded snapshot identity, no order. |
| R/snapshot-native.R:18 via :108 | Per-instrument-block native query on private admission connection | ISOLATED | For multiple blocks, encoding uses the fresh process-private in-memory connection from :8. |
| R/snapshot-hash-sql.R:152 via R/snapshot-native.R:11 | Engine witness on private admission connection | ISOLATED | The same witness builder can run on a private admission instance, never a caller's database. |
| R/observation-fields.R:284 via R/snapshot-native.R:18 | Observation block hash SELECT | ISOLATED | The cursor batch is registered on the private admission connection; explicit encoded content order. |

Observation SQL :176 is used by snapshot_quarantine, outside these entries;
the :277 cursor is a different statement. Native fact-ID/bundle builders
and the CSV scratch reader are not reached by these seven entries: importing
rows with snapshot_from_df is a different entry. Decoder next-sequence,
discovery-summary, stopped-ID and frozen-mark convenience readers (:800,
:823, :853, :862) are likewise not called by recovery's stop decoder chain.

The audit inventory's REKEY rows were deliberately assigned CHECK here:
that is justified by the current seal boundary without asserting that every
availability consumer has independently been proved to rekey. Recovery's
CHECK now includes the effect boundary: ledgr_recover_run checks settings at
R/derived-state.R:36 after rebuilding and before its transaction commits.
The four formerly OPEN write rows are CHECK on that code reason. No rows
were reopened: the WS123 changes preserve the other stated reasons.
Every row naming R/derived-state.R, R/snapshot-source.R or R/public-api.R
was rechecked against this checkout. There are no rows naming R/run-store.R
or R/promotion-context.R; their recovery call paths were inspected for any
change invalidating a listed reason.

## Init DDL expansion

Each literal below is executed by R/db-schema-current.R:574. Its effect is
creation of the named table/index in the qualified main catalogue. Each is
PIN on init (the same literal is ISOLATED in the private reference). Pin is
already established before render_current; no statement is edited.

| Literal location | Statement / effect | Disposition | Reason |
| --- | --- | --- | --- |
| R/db-schema-current.R:19 | CREATE TABLE instruments | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:24 | CREATE TABLE equity_curve | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:30 | CREATE TABLE snapshots | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:43 | CREATE TABLE snapshot_instruments | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:49 | CREATE TABLE snapshot_bars | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:56 | CREATE TABLE runs | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:79 | CREATE TABLE bars | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:90 | CREATE TABLE ledger_events | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:112 | CREATE TABLE ledgr_schema_metadata | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:118 | CREATE TABLE run_promotion_context | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:126 | CREATE TABLE run_promotion_members | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:139 | CREATE TABLE run_provenance | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:151 | CREATE TABLE run_telemetry | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:158 | CREATE TABLE run_tags | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:163 | CREATE TABLE parameter_owners | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:170 | CREATE TABLE parameter_nodes | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:179 | CREATE TABLE sweep_parameter_map | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:189 | CREATE TABLE sweeps | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:211 | CREATE TABLE sweep_candidates | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:232 | CREATE TABLE sweep_returns | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:239 | CREATE TABLE sweep_trades | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:246 | CREATE TABLE walk_forward_sessions | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:264 | CREATE TABLE walk_forward_grid | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:270 | CREATE TABLE walk_forward_folds | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:289 | CREATE TABLE walk_forward_evaluations | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:303 | CREATE TABLE walk_forward_scores | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:311 | CREATE TABLE snapshot_fact_families | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:323 | CREATE TABLE snapshot_source_metadata | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:332 | CREATE TABLE snapshot_session_overrides | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:338 | CREATE TABLE snapshot_membership_sets | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:348 | CREATE TABLE snapshot_membership | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:361 | CREATE TABLE snapshot_trading_status | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:375 | CREATE TABLE snapshot_lifetime | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:389 | CREATE TABLE snapshot_equity_corporate_actions | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:409 | CREATE TABLE snapshot_sessions | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:418 | CREATE TABLE snapshot_observation_quarantine | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:424 | CREATE TABLE snapshot_observation_fields | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:431 | CREATE TABLE snapshot_observation_levels | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:435 | CREATE TABLE run_features | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:442 | CREATE TABLE run_completion | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:453 | CREATE TABLE run_diagnostics | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:471 | CREATE TABLE run_diagnostic_implicit | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:484 | CREATE TABLE run_diagnostic_pulses | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:492 | CREATE TABLE run_diagnostic_anchors | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:500 | CREATE TABLE run_diagnostic_coverage | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:505 | CREATE TABLE run_diagnostic_summary | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:520 | CREATE INDEX idx_sweep_returns_timestamp | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:524 | CREATE INDEX idx_sweep_trades_close_ts | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:528 | CREATE INDEX idx_walk_forward_evaluations_fold | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:532 | CREATE INDEX idx_snapshot_membership_cutoff | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:536 | CREATE INDEX idx_snapshot_status_cutoff | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:540 | CREATE INDEX idx_snapshot_lifetime_cutoff | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:544 | CREATE INDEX idx_snapshot_corporate_action_cutoff | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:549 | CREATE INDEX idx_snapshot_sessions_close | PIN | Init holds the session pin before rendering this literal. |
| R/db-schema-current.R:553 | CREATE INDEX idx_snapshot_bars_ts | PIN | Init holds the session pin before rendering this literal. |


