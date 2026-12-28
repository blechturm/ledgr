# Investigation B §7a · Caller-supplied connections

**Verdict · REVISE.** Reject a blanket C3 switch for the six DBI entries.
The pinned sibling handles committed data, but it breaks transactional
snapshot staging. Keep the caller's connection and use C2 with checks that
respect transaction ownership. Protect any setting-sensitive SQL in
caller-owned writes at the statement level. An idle-only sibling would
still need these checks for borrowed transactions and an explicit transfer
of catalogue identity for in-memory stores.

Independent Type 2 review of Brief 2 and investigation B at
`8242680f:dev/audit/ws3_ws9/correctness_b_shared_settings.md` and
`8242680f:dev/spikes/shared_settings/caller.R`. Executed the installed
`a6fe82d0` build with internal debug enabled and DuckDB 2.0.1. The cut needs
to rerun these new witnesses on the DuckDB 2.0.0 floor. [Observations](../../spikes/shared_settings/caller_review/observations.csv)

| Workflow | Executed result |
| --- | --- |
| Create, append, seal | A pinned sibling created `Alpha` while the caller had `DESC` and `nocase`. It saw 0 bars before the caller's commit and 3 after. The caller saw `SEALED` and the matching hash. Forced reopen verified the hash. Sibling reconstruction repaired committed equity to `1000, 1000, 1001`. |
| Active caller transaction | Create and appends staged together. Caller info and list saw them, and caller rollback removed snapshot, metadata and bars. The sibling missed the pending snapshot, and a sibling create survived caller rollback. Caller schema validation saw pending DDL, while sibling validation passed. Sealing an already SEALED snapshot returned its hash on the caller. Sealing a populated CREATED snapshot on the caller raised a DuckDB nested transaction error and left the transaction aborted. The sibling missed that pending snapshot. |
| Aborted transaction | Create, seal, list, info and validation raised `duckdb_error` and left rollback to the caller. Reconstruction raised `ledgr_invalid_con` on both active and aborted caller transactions. A naïve sibling call could reconstruct while the caller was active and could read committed rows while the caller was aborted. |
| Catalogue and cleanup | Caller and sibling used the file's store under `USE decoy` and temporary shadows. The sibling could see the attached catalogue but lacked caller temporary tables. Its cleanup preserved the caller's catalogue, temp tables and connection on success and refusal. For an in-memory store with a second in-memory catalogue attached, caller info succeeded and naïve derivation refused `ledgr_invalid_store`. |

### Behaviour the cut must state

1. Use the supplied DBI connection for all six entries. Create joins an
   active caller transaction, and list, info and validation inspect its
   view. Preserve snapshot status and seal refusals. Reconstruction must
   refuse active and aborted transactions with `ledgr_invalid_con` before
   reading markers and retain its verified-source, repair and publication
   rules. Keep the caller's rollback, commit, attachments and connection
   under caller control. [Snapshot workflows](../../../inst/design/contracts.md#contract-persistence-snapshot-workflows) · [Reconstruction](../../../inst/design/contracts.md#contract-result-reconstruction) · [Store gate](../../../inst/design/contracts.md#contract-verification-store-and-codebase-gates)
2. At the existing store boundary, require effective ascending order, nulls
   last and default binary collation. Normalize confirmed equivalent
   readbacks such as `ASC` and `ASCENDING`. Refuse a mismatch with a classed
   condition naming the setting, preserving argument, transaction and
   format refusals. Recheck after evaluating caller code inside the call,
   including lazy arguments forced after entry, and before returning a
   read or committing a ledgr-owned transaction. Cover sealing's FAILED
   marker as a write and keep settings refusals out of that failure path.
   The probe's late check rolled back an owned create but left a refused
   create visible inside a borrowed transaction. For borrowed create,
   check before the first write and keep publication SQL invariant
   throughout. The current duplicate check uses byte equality and the
   writes publish explicit values. [Create](../../../R/snapshots-create.R) · [Parameter publication](../../../R/parameter-store.R) · [Seal](../../../R/snapshots-seal.R)
3. Keep the initialization pin through `ledgr_db_init()` creation and
   validation, then clear the three session overrides before returning
   ownership. The traced pin let validation succeed under peer
   `DESC/NULLS_FIRST/nocase`. `RESET SESSION` restored the fresh-session
   values and the connection followed a later global reset. Failure
   cleanup closed the opened connection and preserved the peer. Keep
   caller settings under caller control with the Cut 42 Roaring exception.
   The caller's RLE exclusion survived. [Connections](../../../inst/design/contracts.md#contract-persistence-connections) · [Ownership handover](../../../R/public-api.R)

**Residual risk.** A lazy `status` argument changed the default order after
the list gate and reversed the result. A final check caught a persistent
change. A trace that changed the order for the query and reset it before
return defeated both checks. A pinned sibling preserved the baseline order
in that schedule. C2 therefore detects settings observed at the checks.
Sensitive statements that must also survive a transient change need
explicit SQL semantics. [Between-statement and precommit evidence](../../spikes/shared_settings/caller_review/observations.csv)
