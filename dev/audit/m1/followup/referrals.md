# WS3 and WS9a referral · measured operations, unmeasured cost

Reproduce the exact [trace](../lifecycle.R) and [full counts](../lifecycle.md)
with `Rscript --vanilla dev/audit/m1/lifecycle.R` at 00c8afd0. Windows x64,
R 4.6.1, installed e2caaa78 product, rerun with the same package tree at
d22beb29. Debug off before loading. One local store, prepared experiment,
A closes 10,10,12,11, initial cash 1,000, constant target 2, zero costs,
no features. Four calls in order on one snapshot then a one-row named
sweep with empty strategy parameters and default retention. Trace includes
nested calls through public return, excludes subsequent result reads and
close. Restart follows an injected pre-fold failure, recovery a post-fold
finalization failure. Both start from FAILED. Separate tests cover RUNNING.
These are call counts with warm-state effects. Do not time traced runs.

| Operation and source | Fresh / DONE repeat / restart / recover / sweep | Trust and possible reuse | Receiver and measurement |
| --- | --- | --- | --- |
| Empty diagnostic initialization, R/run-registration.R:154-183, R/run-resume.R:23-58, R/diagnostic-codec.R:8-35 | 2 / 0 / 1 / 0 / 0. Summary writes 3 / 0 / 2 / 0 / 0 | CREATED must be readable after interruption. Only the second fresh empty write is a candidate if still pristine across the transaction gap. A callback, concurrent alteration, retry, prior logical diagnostics or preparation failure defeats that premise. Preserve restart clear, final summary and atomic transitions. | WS3 attribute upsert, build, hash, delete and append in independent short runs. WS9a attribute allocation and driver time. Check interruption on both sides of each commit. |
| Marker reads at connection and registration, R/backtest.R:155-200, R/snapshot.R:52-78,112-122,152-166, R/store-gate.R:129-201 | 18 / 4 / 18 / 19 / 20 with one store open each. Five register checks on fresh and six on sweep | Isolate adjacent same-connection hold/register pairs without intervening user code. New public entry, callback, writable gap, attachment, changed catalog, source or connection requires independent admission. A marker is distinct from content proof. | WS3 separate short-run setup and sweep setup. WS9a separate DuckDB connection, marker SQL, driver and proof costs on local and split stores. |
| Database qualification, schema and proof, R/snapshot-source.R:16-50, R/db-schema-validate.R:27-40,382-414, R/snapshot-verification.R:100-166 | Database helper 101 / 20 / 111 / 74 / 40 versus actual lookup 3 / 1 / 1 / 1 / 1. Signature 1 / 1 / 1 / 1 / 0, normalized catalog 2 on fresh only. Verification calls 2 / 1 / 2 / 3 / 2, snapshot hash 1 on recovery only | Cached attributes and verified roots already distinguish cheap lookups. Preserve schema invalidation, new public reads, bound-source and forced transaction-local recovery proof. No reuse proposed across reads. | WS9a measure cold and repeated inspection on Cut 58 with proof counts, metadata retrieval, rows decoded versus used, elapsed and peak memory. Separate source verification from opening a connection. |
| Admission and materialization, R/execution-spec.R:136-149, R/fold-loop.R:51,971-1106, R/output-handler.R:15-32,317-321 | Spec checks 2 / 0 / 2 / 0 / 2, fold 1 / 0 / 1 / 0 / 1 | Separate entry can receive modified input. Keep refusals. Memory output builds some discarded fields. Retention, order, sequence gaps and refusal reasons constrain any future reduction. | WS3 separate preparation, fold and terminal work. WS9a measure allocations by phase and retention, alongside durable publication. |

Use the integrated 12x90_N100 comparison for independent books, grid
and sweep with the evidence differences explicit. Recount after integration.
Credit [Cut 56](../../../bench/cut56/README.md) candidate assembly,
[Cut 57](../../../bench/cut57/README.md) verified-open exceptions and
[WS113](../../../../inst/design/ledgr_v0_2_3_spec_packet/ws113_optimization.md).
Use the shared timing protocol only if a receiving investigation is opened.
No speedup estimate, cache, weakened check, new campaign or H110 trigger.
