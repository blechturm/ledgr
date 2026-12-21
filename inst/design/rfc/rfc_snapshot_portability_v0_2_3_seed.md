# Portable experiments and the source of a recorded run

Role: record, RFC stage 2 for WS11 in v0.3.0 (retained v0.2.3 packet).
Status: draft seed v1 by Codex, 2026-12-21. Independent Type 2 response next.
Authority: design input only. No contract change, ticket cut or implementation.

## 1. The promise

I close my project, copy one DuckDB file and change its name. A colleague
opens it with a compatible ledgr build, verifies the data and explains a
missed purchase without my machine, scripts or R session. I can do the same
after moving a directory. Only an explicit execution may run research code.

The maintainer chose [one current-format file](../ledgr_roadmap.md#portable-experiments)
for a sealed snapshot alone or together with many experiments.
[Revision 36](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-36) puts
source integrity first. The design question is how a run identifies its
source after relocation, including when a low-level caller supplies only a
run ID and a DBI connection. Internal split stores remain supported.

## 2. A copy can open and still give the wrong answer

The [executed probe](../../../dev/spikes/snapshot_portability/probe_findings.md)
uses Cut 50 on Windows. The package is unchanged at `7b9393cc`.

- With the original gone, a verified copy lists and opens the run. Even
  equity fails to read. A different valid file at the old location can
  make the copied run report corrupt diagnostics while equity looks right.
- Replacing the source of a genuine split run with a different sealed
  snapshot of the same ID changes persisted ending equity from 1,001 to
  1,031 on reconstruction. The changed amount survives reconnect.
- A cold declared-session fill read returns a changed recording time from
  damaged calendar rows. Forced verification rejects those rows. This
  matters even when nobody moves the file.

The normal run uses the snapshot path for its run store and records both
locations (`R/backtest.R:220`, `R/backtest-config.R:218,303-307`,
`R/run-registration.R:9-12,60-77`). Reopening overwrites the run location
alone (`R/run-store.R:1158-1175`, `R/walk-forward-inspection.R:492-513`).
The read connection can then attach the original as an external source
(`R/backtest-handle.R:186-195`, `R/snapshot-source.R:14-28,47-63`).
Recovery reads the stored configuration independently of the handle
(`R/public-api.R:199-222`, `R/derived-state.R:12-48`). Fixing just
`ledgr_run_open()` would leave both linked reads and recovery exposed.

## 3. Record where to look separately from what must match

**Proposal.** At registration, record one explicit choice per run, embedded
or external. Derive it from the execution setup while both locations are known. Bind
the choice at the write boundary, including the internal split setup that
changes the destination after configuration construction. Do not infer it
from the caller's working directory, a filename, an available snapshot ID
or the contents of the recipient's filesystem.

- **Embedded.** Use the actual open run store. Resolve both runtime locations
  from that store, including on linked handles and direct DBI recovery.
  Do not open, stat, normalise or attempt to repair the author's path.
  Missing local evidence is a refusal, even if a matching original exists.
- **External.** Record the one separate source locator at creation. Use it
  only for dependent operations, with read-only access. A local snapshot
  with the right name cannot stand in. A split run still depends on that
  source after a move. No search, automatic rebinding or public locator API.

Prefer a required source kind on the run row with a locator only for an
external source. Omit machine paths from durable run configs and supply
runtime paths before validation. Avoid duplicating the locator in JSON.
An alternative is one required locator in the stored config itself.
Comparing two saved strings before overwriting either is cheaper but has
to explain aliases, relative paths and what happens when one is missing.

This changes the [store format](../contracts.md#contract-persistence-current-format).
Bump its version and fingerprint. Earlier stores refuse with
`ledgr_store_rebuild_required`. Regenerate examples from source. No migration,
legacy decoder, optional marker or in-place rewrite on read. Challenge the
format change if today's records already encode the distinction reliably.

**Identity.** Keep [rule 7](../contracts.md#contract-execution-identity)
and [snapshot rule 5](../contracts.md#contract-snapshot-identity-and-verification).
Only the sealed content root among these source fields enters execution
identity (`R/config-hash.R:12-19,28-40`). Paths, storage choice and the
store-local snapshot ID stay out. Resolving an existing run nevertheless
requires its exact registered ID and root. Two IDs can name equal content
without being interchangeable for recovery. Keep existing same-ID reuse,
conflict refusals and walk-forward override checks
(`R/run-registration.R:102-138`, `R/walk-forward-inspection.R:360-371`).

## 4. Resolve once for the operation, verify before use

Use one internal resolution rule across registration, reopening, linked
runs and recovery. Keep the [current-store gate](../contracts.md#contract-verification-store-and-codebase-gates)
on every connection and attachment. A reused connection must not inherit
another run's temporary views or verification key. The verified catalogue
must supply the values throughout the operation. Refuse an ambiguous
source. An unresolved store key cannot support proof reuse.
Leave borrowed connections usable on success and error.

Preserve the [three read classes](../contracts.md#contract-snapshot-identity-and-verification)
and [split-store boundary](../contracts.md#contract-snapshot-open-and-trust)
(contracts.md:1119-1133,1261-1267).
Classify by the actual inputs to the answer.

1. Discovery can report stored metadata without proving rows. A successful
   inventory, handle or header check cannot attest to the underlying data.
2. Keep independent run evidence readable without attaching an external
   source. Check the recorded identity using run-store evidence. Preserve
   independent validation of equity and bar-native fills. The probe shows
   that a missing split source currently blocks both. Extending independence to
   that case needs an explicit rule. I propose comparing the recorded
   config root to a required root recorded on the run row at registration.
   This establishes agreement within the run record alone. It says nothing
   about source availability or current row integrity.
3. Before any snapshot value contributes, resolve the exact ID, require
   current rule and seal, ensure proof on the actual source and compare
   its root with the run's expected root, including on cache hits. For a
   new run the expectation comes from the prepared experiment. Preserve
   forced verification and process-local reuse. Sweep and walk-forward
   guards reuse the outer proof, never rehash per pulse, candidate or fold.

For example, bar-native fills already carry the recording time. A session
fill needs a calendar lookup (`R/backtest-fills.R:171-175`,
`R/execution-timing.R:157-177`, `R/availability-results.R:301-310`).
A valid calendar with an ambiguous association can yield typed missing.
A wrong or corrupt calendar must refuse. Likewise, protect diagnostic
validation and decoding that use membership and bars
(`R/diagnostic-decoder.R:236-240,384,655-662`), completion, explanations,
incomplete bounds, summary bar counts and saved selection readers.
Preserve [exact result semantics](../contracts.md#contract-result-read-surfaces),
including the split-store damage control that still returns bar-native
fills (tests/testthat/test-result-reads-and-explanations.R:226-247).
Inspection never writes back or runs a strategy, helper or callback.

## 5. Recovery has a write boundary

[Reconstruction](../contracts.md#contract-result-reconstruction) is explicit
recovery. The source verifier checks a snapshot against its own envelope
(`R/snapshot-verification.R:138-197`). Recovery must also establish that
this is the source the run used, before deriving marks or touching results.

Record the expected root beside `runs.snapshot_id` in the same transaction
as the original config and execution hash. Reject disagreement between
these fields and the config's ID and root. Compare both against the actual
source for dependent operations. This deliberate redundancy lets a reader
detect an inconsistent source record independently of decoding the full
economic identity. It makes no claim to authenticate a deliberately
rewritten file. On a repeated request or a restart, establish agreement
before replacing any existing evidence. Retain the run-level restart and
failure semantics in [the persistence contract](../contracts.md#contract-persistence-fold-evidence).

Do not rehash the ordinary decoded config as a shortcut. The probe found
two valid parameter shapes for which this changes the execution hash
(`R/config-canonical-json.R:19-24,75-80`). A lossless comparison would need
its own evidence. Deriving an expected root from the replacement source
would let that source authorise itself.

Require the same verified source through calculation and atomic replacement
(`R/derived-state.R:201-209`). Missing, unsealed, damaged, wrong-ID or
wrong-root inputs must produce a classed refusal before replacement.
Preserve specific existing conditions. Distinguish a valid but unrelated
source from corrupted rows. Check durable evidence again after reconnect.
Keep the exact valued prefix and later fills of an incomplete run distinct.
No recovery through strategy replay, changes to economic decisions or
changes to the no-lookahead clock.

**A decision about warm verification.** The probe also changed a bar by
SQL after verification without changing the header. Warm recovery wrote
1,031. Cold recovery caught the damage too late. This is outside the
[accepted protection after verification](rfc_snapshot_verification_policy_v0_2_2_synthesis.md#33-trust-boundary).
A comparison of two stored roots cannot detect it.

I favour fresh complete verification for an independently requested
destructive rebuild, with a specific amendment to the
[verification policy](rfc_snapshot_hash_rule_5_v0_2_3_amendment.md#3-proof-and-format-boundary).
Keep ordinary reads and execution on the existing policy. Check the
conditional carry path (`R/walk-forward.R:805-812,1194-1203`) before
choosing the boundary. An internal carry must reuse the outer operation's
verified source and avoid a full hash per fold (contracts.md:620-625).
An alternative is to retain today's explicit trust limit and require eager
verification after outside changes. That leaves the demonstrated overwrite
possible. Measure the cost of the stronger rule on a representative store
before deciding.

## 6. What would justify the claim

Use the [WS11 cases](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-portability)
as the release scope. A new run on a copied snapshot is only a control.
The decisive comparison reopens old evidence.

- Close all writers and handles. Change directory, filename and working
  directory. In fresh processes leave the original present, absent and
  replaced. Include relative paths, multiple snapshot IDs, both clocks, a
  snapshot alone and a populated store. Show independence even when a
  reachable original could conceal a stale lookup.
- Compare exact identities, completion, ledger, fills, cash, fees, equity,
  diagnostics and explanations for completed and incomplete runs. Include
  saved sweep returns, promotion, walk-forward selections and linked runs.
  Check inspection without the author's code. Separately repeat the same
  request, reject a conflict and add a variation to the copy. Recheck
  original history and both sealed inputs.
- Keep the [split control](../../../tests/testthat/test-result-reads-and-explanations.R)
  and valid reconstruction. Exercise absent, damaged and substituted
  sources, cold and warm, and compare persisted results after refusal
  and reconnect. Verify the actual fill recording time on both clocks.

[WS12](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-portability) teaches
one redistributable project, one fill and one missed purchase. Before
copying, inventory the whole file, including other studies, archived runs,
notes, data and code. Explain redistribution rights and inventory limits.
Inspection is no guarantee that a file or its code is safe to trust.
Running a variation requires trusted code and its dependencies.
[WS13](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws13-portability) repeats
the handoff independently on another supported machine after the
[helper work](README.md#strategy-helper-bundles). Local probes cannot
substitute for that rehearsal.

Keep selective export, shared repositories, incremental vintages,
experiment administration and archival guarantees outside this cycle.
An accepted synthesis can inform Cut 51. This seed opens no tickets.

## 7. Open questions

1. What is the smallest durable distinction that survives a move without
   consulting a historical path or confusing an internal split run?
2. Which independent reads should survive an absent split source, and
   what recorded evidence establishes their identity without attaching it?
3. Where must source verification and identity comparison happen so that
   direct DBI recovery, linked runs and derived fields cannot diverge?
4. Is stronger protection for explicit recovery worth changing the
   accepted post-verification boundary? What alternative preserves both
   the evidence and the cost of ordinary execution?
