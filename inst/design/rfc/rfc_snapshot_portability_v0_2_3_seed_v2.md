# Portable experiments and the source of a recorded run

Role: record, WS11 RFC stage 5 for v0.3.0 in the retained v0.2.3 packet.
Status: draft seed v2 by Codex, 2026-12-21. Next is independent decision synthesis.
Authority: [P1–P4](rfc_snapshot_portability_v0_2_3_maintainer_decisions.md)
are accepted product choices. The design below is proposed. No ticket or
implementation authority.

This replaces [seed v1](rfc_snapshot_portability_v0_2_3_seed.md) for the
decision. It incorporates the [Type 2 response](rfc_snapshot_portability_v0_2_3_response.md)
and [response review](rfc_snapshot_portability_v0_2_3_response_review.md).
The maintainer settled the stage 6 choices at the stage 4 handoff.

## 1. What a researcher can rely on

I close one current-format DuckDB file, give it a different name and move
it to a colleague's machine. They can verify the sealed data, find a run,
explain a fill and a missed purchase, and inspect its recorded code without
my directory, scripts or R session. They may explicitly run trusted code
with the required dependencies and add a variation to their copy.

The [single-file decision](../ledgr_roadmap.md#portable-experiments) covers
a sealed snapshot alone or together with many experiments. Keep internal
split stores. A run that depends on a separate file still needs that source
for some answers. No public split workflow, rebinding, catalogue, search,
selective export, incremental storage or lifetime archive promise.

For every operation establish three things separately. Which store contains
the run? Which snapshot did the run use? Which rows will supply this answer?
The first two can be known even when the third cannot be verified.

## 2. Why the distinction matters

Both [probe](../../../dev/spikes/snapshot_portability/probe.R) and
[review probe](../../../dev/spikes/snapshot_portability/response_review_probe.R)
ran again on 2026-12-21 with debug enabled, Windows, R 4.6.1, DuckDB 2.0.1
and installed Cut 50 (`b9fa01ad`, package unchanged at `7b9393cc`).
See the [observations](../../../dev/spikes/snapshot_portability/probe_findings.md)
and [stage 4 results](rfc_snapshot_portability_v0_2_3_response_review.md#evidence-checked-after-the-seed)
for reproduction and limits. These are failures of today's package.

- A verified copy listed and opened a run but could not read equity with
  the original absent. Verifying the original could let a damaged copy
  borrow its proof. Reopening changes only the run path
  (`R/run-store.R:1158-1175`, `R/walk-forward-inspection.R:492-513`).
- A different valid source of the same ID changed a split run's persisted
  equity from 1,001 to 1,031. The same change was possible with an intact
  main store and a caller's temporary view. The hash used the real close
  of 12, the calculation saw 42 (`R/snapshot-hash-sql.R:147-157`,
  `R/snapshot-source.R:110-133`, `R/derived-state.R:98,228-239`).
- A damaged calendar changed a reported recording close from 16:00 to
  17:00. After a volume-only change, cold completion and diagnostics
  succeeded while explanation and forced open refused. A diagnostic check
  cannot establish the integrity of its snapshot inputs.
- Substitution under one ID made list and info report the replacement
  root while the run retained the original. The inventory reads the local
  snapshot header by ID (`R/run-store.R:138-149`).

F1–F2 distinguish existing verification and reconstruction duties from
new product decisions. P1 changes the format, P2 clarifies unavailable
evidence, P3 strengthens explicit recovery and P4 changes public discovery.
Keep the [WS11 repair](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-portability)
together behind the design decision.

## 3. P1. Record the source at registration

The public runner would choose embedded by construction. The private split
caller specifies its separate source explicitly. Resolve a relative external
input against the creation context once and require a stable absolute
locator before storing it. Reject an ambiguous or unusable binding.
Never infer kind by normalising or comparing paths at reopen.

Write the proposed fields atomically with config and identity on each run
(`R/db-schema-current.R:40-51`, `R/run-registration.R:54-88`).

| Field | Rule |
| --- | --- |
| `snapshot_id` | Required store-local ID, consistent with the config. |
| `snapshot_hash` | Required expected rule-5 root from the prepared experiment, also retained in the config. |
| `snapshot_source` | Required, exactly `embedded` or `external`. |
| `snapshot_locator` | NULL for embedded. Required nonempty absolute location for external. |

Constrain valid combinations in the schema and validate external input.
Strip `db_path` and `data.snapshot_db_path` from durable run config.
Supply runtime locations from the actual store and binding where needed
before validating a runtime config. Never patch stored JSON during a read.
A new file path cannot repair a missing embedded source. A same-ID local
snapshot cannot replace a missing external source.

Keep [execution identity rule 7](../contracts.md#contract-execution-identity)
and [snapshot rule 5](../contracts.md#contract-snapshot-identity-and-verification).
Only the content root among those four fields enters the economic hash
(`R/config-hash.R:12-19,28-40`). Preserve exact run, candidate, experiment
and session identities for unchanged inputs. A particular run still
requires its registered ID and root, even where another ID has equal bytes.
Follow the existing sweep and session root comparisons
(`R/sweep-persistence.R:355-370`, `R/walk-forward-inspection.R:400-403,440-447`).

Compare the row's ID and root with the config directly. Rehashing ordinary
decoded JSON rejected valid `list(1L)` and `list(1L, 2.1)` parameters in the
probe (`R/config-canonical-json.R:19-24,75-80`). No second identity payload.
Bump the [current store version and fingerprint](../contracts.md#contract-persistence-current-format).
Older stores refuse with `ledgr_store_rebuild_required`. Regenerate examples
from source and coordinate the planned lake rebuild after the format freeze.
No migration, inferred marker or compatibility path.

## 4. One rule for choosing and verifying rows

Use a single internal resolver with two inputs depending on lifecycle.

1. Before registration, use the declared source, destination and prepared
   experiment identity. Resolve and verify the source before querying
   fact knowledge. Preserve [causal admission](../contracts.md#contract-availability-provider-and-timing)
   before registration. The current check precedes the later snapshot
   guard and DONE can return early (`R/backtest-runner.R:375-393,419-431`).
2. For an existing run, use the actual run connection and run ID. Read
   the binding on that connection and check it against the config and
   any supplied handle or invocation. Never silently change bindings.
   Reconcile identity before reuse, restart or replacement. Retain
   `ledgr_run_hash_mismatch` for conflicting requests, terminal idempotence,
   incomplete-prefix validation and [finalisation-only recovery](../contracts.md#contract-persistence-completion-evidence).

For embedded runs use the run catalogue itself. Never probe the old path,
even if it happens to exist. For external runs attach only the recorded
source, read-only and only when needed. Apply the [store gate](../contracts.md#contract-verification-store-and-codebase-gates)
to opened, borrowed and attached stores. Bind the run row, ledger and
write target to the run catalogue. Bind the snapshot envelope, hash and
every consumed snapshot relation to the selected source catalogue.

Prefer qualified relations. If a reader cannot guarantee its binding,
refuse before consuming rows or writing. An attachment name alone is
insufficient. On a shared connection, isolate and release ledgr-owned views
and attachments on success and failure. Leave caller objects intact.
Reusing the connection after a split recovery must work for an embedded
run. These rules also apply to linked runs and diagnostic queries.

Check the run's expected ID, seal, rule and root against the actual source
before snapshot values affect an answer. On a proof-cache hit compare the
expected root before returning. On a miss verify the complete source.
Key proof to the actual source store, ID, rule, root and process. Preserve
invalidation and the restrictions on unresolved and in-memory stores
(`R/snapshot-verification.R:89-105,138-197`). Preserve eager open and
ordinary outer-operation proof reuse. No rehash per pulse, candidate or fold.

## 5. P2 and P4. What a reader may learn

Acquiring a run connection must no longer attach an external file
(`R/backtest-handle.R:181-199`). Apply the [three read classes](../contracts.md#contract-snapshot-identity-and-verification)
to all inputs of an operation, including derived fields.

- **Discovery.** List and info report the registered root and source kind.
  Compare row and config identity. For embedded runs also compare the local
  sealed header. Flag inconsistent records individually, without hiding
  healthy neighbours. A local mismatch flag is true for inconsistent
  evidence and false for a matching embedded header. Use typed missing
  for a consistent external record whose source has not been consulted.
  Do not contact the external file or expose the locator in inventory.
- **Durable results.** Check the run record without proving market rows.
  Ledger, equity, returns and bar-native fills and trades remain readable
  with the separate source absent. Do not introduce diagnostic validation
  into independent economic reads. Normal embedded reopen also checks the
  local header against the registered identity. Fail a mismatch before
  presenting the handle as usable.
- **Snapshot-dependent results.** Require the source proof for calendar
  alignment, bars, membership, marks, incomplete bounds and any diagnostic
  decoding or validation that uses snapshot rows. Preserve whole-trace
  validation and exact filtered [explanations](../contracts.md#contract-result-read-surfaces).
  An unavailable required session calendar refuses the fill or trade read.
  A valid calendar with no unique association keeps typed missing alignment
  (`R/execution-timing.R:145-177`, `R/backtest-fills.R:171-189`).
  Use the verified catalogue throughout, avoiding a separate unverified
  calendar open (`R/availability-results.R:301-310,517-531`).

Keep discovery independent by deriving its existing projections from
durable evidence. Account for stopped IDs and frozen valuations explicitly
(`R/availability-results.R:68-76,98-121`, `R/valuation-summary.R:622-676`).
Use exact run-side evidence or persist any indispensable missing projection
at finalisation. Preserve [field meaning, order and missingness](../contracts.md#contract-persistence-run-discovery).
Do not silently substitute zeros, drop a field or bypass diagnostic checks.
A metrics path that skips recording times can still need completion
(`R/backtest-results.R:217,439`). Trace the full path before classifying it.

Separate unavailable source, identity mismatch and corrupt rows. Preserve
specific format, verification, diagnostic and terminal refusal classes.
Document new public conditions. No reader runs strategy, indicator, helper,
risk or cost code, writes persistent evidence or silently initiates recovery.

## 6. P3. Explicit recovery writes require fresh proof

For `ledgr_state_reconstruct(run_id, con)`, verify the full selected source
afresh in the same operation before calculating any projection that will
be written. Compare its root to the recorded one and keep the verified
rows stable through calculation. Refuse if that cannot be guaranteed.
Check the run evidence and calculate from the recorded ledger and verified
inputs. Replace derived results atomically in the intended run catalogue.
A refusal leaves existing results untouched, including after reconnect.

This covers a missing or partial destination as well as a differing one.
An exact no-op may skip replacement. Never write a previously calculated
unverified result after a later proof. Preserve [exact reconstruction](../contracts.md#contract-result-reconstruction),
the last fully valued pulse, later executed fills and legitimate empty
prefixes. No strategy replay, changes to execution time or lookahead.

F9's compare-first rule allowed unverified creation when stored rows were
absent. Its additional inference also fails. Changing a fill and cash delta
in the ledger left snapshot verification intact and moved rebuilt equity
from 1,001 to 1,002. The ledger remains the declared input authority.
Reject detected contradictions. No wider guarantee of ledger authenticity
or detection of coordinated edits follows from a snapshot hash.

The synthesis would need to amend the [accepted verification boundary](rfc_snapshot_verification_policy_v0_2_2_synthesis.md#33-trust-boundary)
and [rule-5 proof policy](rfc_snapshot_hash_rule_5_v0_2_3_amendment.md#3-proof-and-format-boundary)
for explicit recovery writes. Keep ordinary execution and reads on the
existing policy. Internal carry consumes the prepared substrate. Keep
any compute-only carry path free of recovery writes
(`R/walk-forward.R:156-173,216,805-815,1194-1203`). Measure explicit
recovery and ordinary repeated reads separately. Costs inform implementation
without weakening P3.

## 7. Evidence before a portability claim

Use the full [WS11 matrix](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-portability).
The probes establish the failures on Cut 50. The following evidence remains due.

- In fresh processes move closed files across directories and names. Change
  working directory. Leave the old path present, absent, replaced by another
  valid store or occupied by a non-store. Cover multiple IDs, both clocks,
  a bare snapshot and populated files, archived and incomplete runs.
- Compare exact identities, completion, ledger, fills, cash, fees, equity,
  diagnostics, explanations, saved sweeps, promotion and walk-forward links.
  Repeat a request, reject a conflict and add a distinct variation. Verify
  unchanged original history and sealed inputs. Check no code runs on read.
- Exercise valid split use, absent and wrong sources, mixed connections,
  caller views, cold and warm damage, original versus copy proof keys,
  missing projections and refusal followed by reconnect. Check the
  [split-store regression](../../../tests/testthat/test-result-reads-and-explanations.R)
  and unchanged identity for the parameter shapes that defeated rehashing.

[WS12](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-portability) teaches
one redistributable project, one fill and one missed purchase. Inventory
each snapshot including archived runs. List is snapshot-scoped and hides
archives by default (`R/run-store.R:871-879`). Copying discloses the entire
file, including other studies, code, notes and data. A local comparison
cannot certify completeness, safety or redistribution rights.
[WS13](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws13-portability) independently
rehearses the handoff on another supported machine after the separate
[helper work](README.md#strategy-helper-bundles).

## 8. Questions for synthesis

1. Which source binding and connection lifetime guarantee that every query
   reads the verified rows and writes only the intended run catalogue?
2. Which discovery projections can use existing durable evidence exactly?
   What minimal extra evidence, if any, keeps discovery independent?
3. Where should the resolver and proof checks sit across new runs, linked
   reads, early returns, explicit recovery and carry without duplicate work?

Keep public field spellings, condition names, concrete fixtures and ticket
order for the cut once the semantics are settled. The separate helper
cycle stays due. No new future RFC obligation is proposed.
