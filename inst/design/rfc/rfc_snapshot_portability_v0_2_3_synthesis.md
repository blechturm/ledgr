# Portable experiments and the source of a recorded run

Role: record, WS11 RFC stage 7 (decision synthesis) for v0.3.0 in the retained v0.2.3 packet.
Status: accepted 2026-12-21 by the maintainer, revision 2 after Type 1 review.
Authority: binding WS11 design and conditional obligations. Implementation
requires an accepted cut. Current behaviour remains in [contracts](../contracts.md).

**Revision 2, 2026-12-21.** Codex applied [final review F1–F5](rfc_snapshot_portability_v0_2_3_final_review.md)
to Claude's synthesis. The corrections cover admission order, catalogue scope, discovery projections,
the probe controls and the two release handoffs. P1–P4 stand.

**Author.** Claude Fable 5.2 (`claude-fable-5-2`), fresh session. The same model wrote the Type 2 response and
neither seed. Codex wrote both seeds and the stage 4 review and drafted the synthesis brief.
The maintainer accepted both agent-drafted framings and the revised synthesis on 2026-12-21.
**Inputs.** [seed v1](rfc_snapshot_portability_v0_2_3_seed.md), [response](rfc_snapshot_portability_v0_2_3_response.md),
[review](rfc_snapshot_portability_v0_2_3_response_review.md), [decisions](rfc_snapshot_portability_v0_2_3_maintainer_decisions.md),
[seed v2](rfc_snapshot_portability_v0_2_3_seed_v2.md), the [probe record](../../../dev/spikes/snapshot_portability/probe_findings.md)
and both probe scripts, the cited contracts, roadmap, macro plan and prior verification records, and `R/` and `tests/`.
**Baseline** was `release/v0.3.0` at `7b9393cc` plus local RFC and probe files. Claude reviewed read-only.
The maintainer settled stage 6 at the stage 4 handoff before seed v2. Section 10 records stage 9.

**[W]** denotes Cut 50 probe output supplied by Codex from synthetic stores on one Windows host.
**[C]** denotes source inspection, **[D]** accepted design and **[O]** evidence or obligations.

## 1. Guarantees for v0.3.0

The five guarantees below implement the accepted P1–P4 decisions.

- **G1. The file is the source.** A closed current-format file with a sealed snapshot alone or with many
  experiments supports inspection with a compatible ledgr build. Embedded runs use only that file for
  research evidence. No reader opens, tests or normalises the author's old path after a move or rename.
- **G2. Rows are bound before they count.** Each run records the snapshot ID and rule-5 root it used. Before a
  snapshot row affects an answer, ledgr establishes that the rows about to be read sit in the run's bound
  source, carry that root and are proven in this process. Otherwise the operation refuses with a named condition.
- **G3. Reads follow their actual inputs.** With an external source unavailable, reads that need only run evidence still
  work. Reads that need snapshot rows refuse. Nothing substitutes a typed missing value, a same-ID local
  snapshot or a file found elsewhere.
- **G4. Recovery uses verified rows.** An explicit recovery write happens only after a fresh complete proof of
  the bound source, computed from those same rows. A refusal leaves stored results unchanged.
- **G5. Discovery reports the record.** Run list and info show the registered root, the source kind and a
  per-run mismatch flag. Inspection executes no user code and writes no persistent evidence.

**Limits.** No certification of a whole file, its completeness, safety or redistribution rights. No
guarantee of ledger or config authenticity against a coherent rewrite, or detection of out-of-band edits
after proof on ordinary reads. Older stores refuse. The promise excludes R objects saved from the author's
session, such as walk-forward result locators (`R/walk-forward-inspection.R:333-341`), and relocation,
search or rebinding of external sources.

## 2. Evidence and its limits

| # | Setup | Supplied output [W] | Reading |
| --- | --- | --- | --- |
| W1 | Copy, original removed | Lists and opens. Completion, equity, fills, explanation and recovery raise `duckdb_error`. Equity stays 1,000 / 1,000 / 1,001. | These reads try to attach the author's file. |
| W2 | Copy, different sealed same-ID store at the old path | Completion and explanation raise `ledgr_diagnostic_corrupt`. Equity and fill price are unchanged. | The old path is consulted. |
| W3 | Split run, same-ID source with a different root | Recovery returns and persists 1,031. | No root comparison precedes the write. |
| W4 | Split run, source absent | Recovery, equity, fills and diagnostics raise `duckdb_error`. Stored equity is intact. | Eager attachment blocks durable reads. |
| W5 | Verify, damage a bar, recover in that process | 1,031 persisted. A fresh process refuses with `LEDGR_SNAPSHOT_CORRUPTED` and 1,031 remains. | The accepted post-proof limit reaches a write. |
| W6 | Split then embedded recovery on one connection | Split gives 1,031. Embedded then refuses with `LEDGR_SNAPSHOT_CORRUPTED`. Temp views `bars`, `snapshots`, `snapshot_bars` remain. A new connection recovers 1,001. | ledgr's own views outlive their run. |
| W7 | Caller temp view `snapshot_bars` showing 42 over a stored 12 | Forced verification of the real store succeeds. Recovery persists 1,031. | Proof and rows came from different relations. |
| W8 | Original present. First try an intact copy cold. Then verify the original and change the copy's last bar. | Cold recovery fails looking for `ledgr_snapshot_src`. Warm recovery persists 1,031 on the damaged copy. | A proof keyed to a stored path covered another file. |
| W9 | Volume-only edit, cold processes | Equity, fills, `DONE` and eight diagnostic rows return. Explanation and forced open refuse. | Diagnostic consistency is not snapshot proof. |
| W10 | Session close edited, cold open with `verify = FALSE` | Fills report 17:00 instead of 16:00. Forced verification refuses. | An unverified calendar reaches returned data. |
| W11 | Same-ID substitution with a valid new root in one file | List and info show the replacement root. The handle's config keeps the original. | Discovery reads the local header. |
| W12 | Fill price and cash delta edited in the ledger | Proof passes. Recovery persists 1,000 / 1,001 / 1,002. | Snapshot proof says nothing about the ledger. |
| W13 | Rehash of decoded config, six parameter shapes | `list(1L)` and `list(1L, 2.1)` mismatch. Four match. | Rehashing is not a comparison. |

Source inspection adds six points.

- **[C]** The proof reads its envelope through the unqualified name `snapshots` and hashes a qualified
  catalogue (`R/snapshot-verification.R:99-107,182-185`, `R/snapshot-hash-sql.R:147-157`). That mismatch
  explains W6. In W7 the caller shadows the runtime bars input while the real store verifies
  (`R/snapshot-source.R:123-133`, `R/derived-state.R:228-239`).
- **[C]** The run's `snapshot_id` is rewritten after registration (`R/run-snapshot.R:99-103`), although
  registration already wrote and checked it (`R/run-registration.R:66,80,132-137`).
- **[C]** The fact-knowledge check precedes the runner's source attachment
  (`R/backtest-runner.R:375-393,419-430`, `R/availability-provider.R:307-325`). A fresh split connection
  counts the run store's own fact tables. On a shared connection prior views can shadow them.
- **[C]** Diagnostic decode requires whole-trace validation or its valid cached proof. Validation uses
  bars and, for dynamic universes, membership (`R/diagnostic-decoder.R:215-240,381-389,532-572,684-687`).
  Run info reaches it for any run with completion evidence (`R/run-store.R:1018`, `R/availability-results.R:68-77`). Run list reaches it for
  frozen runs (`R/valuation-summary.R:637-643`). Neither proves the snapshot first.
- **[C]** An absent source surfaces as a raw `duckdb_error` from `ATTACH` (`R/snapshot-source.R:48`) or as
  `ledgr_store_rebuild_required` from the opener (`R/store-gate.R:244-249`). Neither names the cause.
- **[C]** Public discovery takes a snapshot handle for the run store and filters by its ID
  (`R/run-store.R:22-56,875-879,1006-1018`). The split regression's run store holds no snapshot and uses an internal
  constructor (`tests/testthat/test-result-reads-and-explanations.R:223,231`).

**Limits.** The two original probes ran on one host with three-bar fixtures. They cover no incomplete run, saved sweep,
promotion, walk-forward session or second operating system, and they measure no cost. They show what Cut 50
does. They do not show that the design below works.

## 3. Accepted design

### 3.1 The record (P1) [D]

- `runs` gains a required `snapshot_hash`, a required `snapshot_source` (`embedded` or `external`) and a
  `snapshot_locator` that is NULL exactly when the source is embedded. `snapshot_id` becomes required. The
  schema enforces the combinations (`R/db-schema-current.R:39-52`).
- All four fields are written once, in the registration transaction with config and hash
  (`R/run-registration.R:56-88`). No later statement updates them.
- Source kind is an explicit input of the private runner. `ledgr_run()` passes none, so every public run is
  embedded by construction. Only the private split caller supplies a source. A relative input resolves once at
  creation. Require a nonempty absolute external locator and refuse an ambiguous or unusable binding.
- No reader derives kind or identity by comparing or normalising paths (`R/snapshot-source.R:1-12,27`).
- The stored config drops `db_path` and `data.snapshot_db_path` (`R/backtest-config.R:218,307`). A runtime
  config takes its location from the store actually open. Stored JSON is never patched on read.
- Row and config are compared field by field on ID and root. Decoded JSON is never rehashed (W13).
- The binding is immutable. A repeated request that declares a different kind or locator for an existing run
  ID refuses before any reuse, restart or replacement.
- **Execution identity stays unchanged.** Both removed fields are already outside the payload (`R/config-hash.R:30,35`,
  `tests/testthat/test-execution-and-feature-identity.R:57-64`). Rule 7 and rule 5 are unchanged.
- **Store format.** The schema moves from 129 to its next version and the fingerprint follows. Older
  stores refuse with `ledgr_store_rebuild_required`. No migration, inferred marker or legacy reader.

<a id="source-binding"></a>

### 3.2 Binding and connection lifetime (seed v2 question 1) [D]

Resolve each distinct binding within the outer operation. It identifies the run catalogue, source catalogue,
snapshot ID, expected root and rule, and the store key of the actual source. Gate every opened, borrowed,
supplied or attached persistent store first (`inst/design/contracts.md:3834-3839`).

- **Embedded.** The source catalogue is the run connection's own database. The recorded history of where the
  file once lived plays no part.
- **External.** Only when source rows are needed, attach the recorded location read-only under an alias
  unique to the operation, pass it through the store gate and release it on success and failure.
  Never trust a pre-existing attachment by name (`R/backtest-handle.R:189-195`).
- **Qualified relations are mandatory.** Bind snapshot relations to the selected source and all run
  evidence and write targets to the run catalogue, including the initial lookup, ledger and linked runs.
  ledgr stops creating views named `snapshots`, `snapshot_bars`, `bars`, `instruments` or a fact table
  (`R/snapshot-source.R:61-63,110-133`).
- Refuse before consuming rows or writing if the binding cannot be guaranteed. Checking for temporary
  names alone is insufficient. Leave the caller's objects intact. W7 shows why clearing ledgr's own
  views cannot protect a reader from a caller's view.
- Envelope, proof hash and row reads use the same catalogue.
- The proof key is the store key of the catalogue actually read, with ID, root, rule and process as accepted.
  It never comes from a stored string (`R/derived-state.R:39-46`). A copy cannot hit the original's entry (W8).
- **Lifetime.** No binding survives the operation on a handle, connection or held store
  (`R/snapshot.R:98-108`). Acquiring a run connection attaches nothing (`R/backtest-handle.R:186-199`).
  Reuse the outer proof across sweep candidates or folds. Keep the process proof's existing invalidation,
  eager verification and exclusions for unresolved or in-memory stores (`inst/design/contracts.md:1126-1133,1261-1267`).

### 3.3 Resolver and proof placement (seed v2 question 3) [D]

One internal resolver has two entries and replaces the path-driven sites at `R/backtest-handle.R:194`,
`R/backtest-results.R:1066`, `R/derived-state.R:40`, `R/run-snapshot.R:12`, `R/snapshot-verification.R:240`
and `R/availability-results.R:306`.

1. **Before registration.** Inputs are the declared kind and locator and the prepared config's ID and root.
   Bind and verify before the first source-dependent query, including the fact-knowledge check.
   Keep that check on the bound source before registration. Reuse an eligible proof from experiment
   validation or preparation (`R/experiment.R:470-474`, `R/history-prepare.R:114-125`).
2. **Existing run.** Inputs are the connection and run ID. Kind, locator, ID and root come from the row.
   Handle readers, linked walk-forward runs (`R/walk-forward-inspection.R:492-513`), restart and recovery all
   use it. Compare the stored identity with the config and any supplied handle or invocation before
   reuse, restart or replacement. Retain the metric-context and conflict checks
   (`R/run-registration.R:102-138`). A handle's config supplies no location.

- **Proof check.** Run-bound callers pass a required expected root to the ensure step. It is compared on a
  cache hit and on a miss, before returning (`R/snapshot-verification.R:175-197`). For a new run the
  expectation is the config root. The substrate-owner check stays (`R/backtest-runner.R:451-458`).
- **Early returns.** Registration looks up a repeated `DONE` row before the return
  (`R/run-registration.R:33-54,102-145`, `R/backtest-runner.R:375-393`). After admission and identity
  agreement the return itself needs no additional snapshot read or proof. Repeat or reopen of
  `INCOMPLETE` validates the calendar, exact prefix
  and stop evidence after proof. Preserve finalisation alone for `RUNNING` or `FAILED` with valid committed
  completion and refuse contradictory evidence (`R/backtest-runner.R:470-497`, `R/run-store.R:1200-1234`,
  [completion evidence](../contracts.md#contract-persistence-completion-evidence)).
- **Carry.** Carry consumes the prepared substrate (`R/walk-forward.R:156-160,805-816`),
  never calls the public recovery entry, writes nothing and pays no forced proof.
- No hashing per pulse, candidate or fold (`inst/design/contracts.md:619-627`).

<a id="reader-dependencies"></a>

### 3.4 What a reader may learn (P2, P4, seed v2 question 2) [D]

| Class | Operations | Requirement | External source absent |
| --- | --- | --- | --- |
| Discovery | Run list, run info | Report local agreement as evidence. Compare row and config ID and root, plus the local sealed header for embedded runs. No external contact or market row proof. | Works. A consistent external record has a typed missing flag. |
| Durable results | Ledger, equity, returns, metrics, bar-native fills and trades | Record agreement. Embedded reopen also checks the header. | Works. |
| Snapshot dependent | Calendar alignment, diagnostic decoding, explanations, detailed completion with diagnostics, availability, valuation, corporate-action and warmup summaries using snapshot rows, backtest print and summary, `INCOMPLETE` open | Binding plus proof with the expected root. | Refuses by name. |

**Discovery needs no additional stored projection.** Existing completion and valuation fields have run-side inputs.

- The completion projection comes from `run_completion` and the stored `stopped` rows. Run list already reads
  it this way (`R/availability-results.R:98-135`). Order by diagnostic sequence within run before taking
  distinct nonempty IDs, matching the decoder (`R/diagnostic-decoder.R:743-750`). Preserve unknown,
  known-empty and known sets, including retained completion on failed runs.
- Valuation state and counts come from `run_diagnostic_summary`, which carries its own hash
  (`R/diagnostic-decoder.R:550-553,793-801`). Frozen weight and value come from stored `frozen_close` rows and
  equity. Keep the existing held-quantity, decision or marked-valuation filters, instrument and time
  order, and reducer. A freeze notice alone contributes no session. A held frozen decision without
  matching equity contributes a session but no weight (`R/valuation-summary.R:197-226,622-676`).
- **[C]** In valid codec-2 evidence neither generated holds nor compact pairs can contribute stopped
  or frozen rows (`R/diagnostic-decoder.R:17-38,388,694-698`, `R/fold-loop.R:1061`).

Use the codec's run-side projections for discovery without invoking full trace decoding. Retain coverage,
summary hash, completion and schedule checks, existing field order and typed missingness
([run discovery](../contracts.md#contract-persistence-run-discovery)). All diagnostic results still
require whole-trace validation or its valid proof, including filtered explanations
([result reads](../contracts.md#contract-result-read-surfaces)).
For metrics, read the completion row directly. Withhold annualised figures only when evidence exists
and `complete_performance` is false. Context, equity and fills without recording alignment are local
(`R/backtest-results.R:198-217,439,738-741`, `R/run-finalize.R:8-21`).

**Gate.** The cut compares stored and decoded `stopped` and `frozen_close` rows on fixtures with pairs,
holds and a frozen run. If valid run-side evidence cannot supply an exact field, persist only that missing
projection at finalisation within the same format bump. A faulty projection must be fixed. No zero-fill and no dropped field.

**P4 output.** List and info report the registered root where they now report the local header's
(`R/run-store.R:138-149`), plus the source kind and a mismatch flag. The flag is TRUE for inconsistent
evidence, FALSE for a matching embedded header and typed missing for a consistent external record. The locator
is not shown. Flagged and healthy rows stay listed together, following the schedule-evidence precedent
(`inst/design/contracts.md:1985-1990`). Require `ledgr_run_open()` to refuse an embedded mismatch
before returning a handle. The current query filters only by run and snapshot IDs (`R/run-store.R:1131-1141`).

**P2.** Session fills and trades that require alignment need a verified calendar and refuse without it
(`R/execution-timing.R:157-177`, `R/backtest-fills.R:171-178,188-190`). An empty fill set needs no alignment
(`R/backtest-fills.R:71-83`). An ambiguous or absent association in a valid calendar stays typed missing
(`R/execution-timing.R:145-153`).
Remove the separate unverified open and local root lookup (`R/availability-results.R:301-311,517-532`).

<a id="explicit-recovery"></a>

### 3.5 Explicit recovery (P3) [D]

For `ledgr_state_reconstruct(run_id, con)` (`R/public-api.R:183-222`), apply the following steps.

1. Gate the connection, resolve the binding from the run row and check row against config.
2. Recompute the complete root of the bound source, whatever the cache holds, and compare it with the
   recorded root.
3. Calculate from the run catalogue's ledger and the source catalogue's rows, the same catalogue just proven.
4. If the result exactly equals the stored rows, write nothing. Otherwise replace atomically, including
   missing or partial projections, in the run catalogue (`R/derived-state.R:201-205`).
5. Any refusal leaves stored rows untouched, including after reconnect.

- Proof, reads and replacement must see one consistent state. Where that cannot be guaranteed, recovery
  refuses.
- The ledger stays the declared input authority and the cash and position identities stay
  (`R/derived-state.R:173-196`). Refuse detected contradictions. W12 remains possible because the
  snapshot proof cannot authenticate a coherently edited ledger.
- Preserve the last fully valued prefix and later executed fills (`inst/design/contracts.md:3310-3322`).
  An empty prefix stays empty. Preserve the refusal when no pulse was valued (`R/derived-state.R:280-294`).
  Never replay strategy code, change execution times or admit future information.
- Scope is the recovery write only. Execution and ordinary reads keep the accepted policy.
- Forced verification took about 1.1 s per file on two roughly 209 MiB slices, one observation each
  (`dev/spikes/snapshot_storage/probe_findings.md:32-37`). This informs the cut without gating P3.

### 3.6 Refusals [D]

Distinguish unavailable source, ID or root mismatch and corrupt rows. Retain specific verification,
diagnostic and terminal refusals. The resolver classifies an unavailable external source directly. A
non-store at the locator keeps `ledgr_store_rebuild_required`. New public classes need an alias and prose
(`inst/design/contracts.md:3850-3853`).

## 4. The disagreement, weighed

| Point | Response | Review and seed v2 | Settled |
| --- | --- | --- | --- |
| Recovery | Compare first, prove only when stored rows differ (F9) | Fresh proof for every write | P3 wins. An empty destination stays unprotected under F9. Proof and rows can differ (W7). A passing proof cannot identify the damaged side (W12). |
| Name binding | Resolver owns views and can defer qualification (F6) | Qualify or refuse | Qualify. W7 shows a caller's view defeats cleanup of ledgr's own views. |
| Resolver inputs | Connection and run ID | That holds only once the row exists | Two entries (3.3). The knowledge check precedes registration. DONE returns after lookup but before the later guard. |
| Surviving reads | Bar-native fills, trades and metrics subject to tracing (F5) | Classify by actual inputs | Trades follow fills for session alignment. Metrics survive once they read completion evidence directly. |
| Discovery | Infer self-containment if every run matches local metadata (F10) | Per-run evidence only | Per-run only, per P4. The list is snapshot-scoped and hides archives by default (`R/run-store.R:82-89`). |
| Framing | Four defects of different kinds (F1) | Keep one repair behind the decision | Both. The cut records the missing root comparison and unproven row reads as departures from `inst/design/contracts.md:1119-1125`, with no contract change. The format and the recovery policy are new. |
| Evidence | Freeze about ten cases first (F12) | That cap is for a spike's first set | The full WS11 matrix is release coverage. Section 6 distinguishes regressions from controls. |

## 5. Rejected, and why

- **Compare-then-replace recovery (F9).** See Section 4.
- **Today's limit for recovery.** It leaves W5, W7 and W8 able to overwrite results.
- **Repair without a format change, by equality of two stored strings.** It keeps the author's paths in every
  copy, cannot decide aliases or relative paths, and is a reader convention that no gate enforces.
- **Kind derived from two paths at registration.** It carries `normalizePath()` ambiguity into the new format.
- **Eager source attachment for every reader.** W4 shows it prevents independent economic reads.
- **Typed missing for an unavailable calendar.** That value already means an ambiguous association in a valid
  calendar (P2).
- **Rehashing the decoded config, or a second verbatim identity payload.** W13 refutes the first. The second
  is an identity redesign.
- **Persisting the fill recording time.** It changes written evidence to avoid a read that can simply refuse.
- **Lookup by root alone, a same-ID local stand-in, file search, automatic rebinding, a public locator API.**
  Each lets a source other than the recorded one answer.
- **A file-wide portability badge.** A per-run metadata comparison cannot certify a file.
- **Requiring snapshot proof or duplicating discovery projections by default.** The first makes listing
  a file cost a full proof and fail without an external source. The second duplicates evidence already stored.
- **Proof per fold, pulse or candidate.** P3 changes the recovery write boundary only.
- **Migration, legacy decoder or optional marker.** Pre-CRAN policy (`inst/design/rfc_cycle.md:144-159`).

## 6. Evidence owed before the claim [O]

The probes establish failures. A portability claim needs the full
[WS11 matrix](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-portability) on the implemented design, in fresh
processes. The cut must demonstrate these outcomes.

| Witness | Required outcome |
| --- | --- |
| W1, W2 | Leave the old path present, absent, replaced by another valid store or occupied by a non-store. Reads agree exactly. Independently check that no code consults that path. Success with a non-store alone cannot prove this. |
| W3, W4 | A substituted source refuses before any write. With the source absent, equity, ledger and bar-native fills return and snapshot-dependent reads refuse by name. |
| W5, W8 | Intact cold copy recovers exactly. Recovery refuses damaged rows warm or cold, including with a verified original and a missing or partial destination. Check again after reconnect. |
| W6, W7 | Split then embedded recovery succeeds on one connection. A caller's view changes no result and survives. |
| W9, W10 | Completion details, diagnostics and session fills refuse over a snapshot that fails proof. |
| W11 | List and info report the registered root and flag the run. Open refuses. |
| W12 | Unchanged, and documented as the ledger-authority limit. |
| W13 | All six shapes keep their identity and remain readable, including the two rehash failures. |

Also cover the [split regression](../../../tests/testthat/test-result-reads-and-explanations.R)
(lines 205–248), both clocks, multiple IDs, bare and populated files, archived and incomplete runs, renames,
directory and working-directory changes. Compare exact identities, completion, ledger, fills, cash, fees,
equity, diagnostics, explanations, saved sweeps, promotion and walk-forward links. Check no callbacks or
persistent writes on inspection. Repeat a request, reject a conflict and add a variation to the copy.
Verify unchanged inputs and original history. Measure recovery and repeated reads separately.

Recheck the combined handoff after both WS11 designs land and before format freeze
([revision 36](../ledgr_v0_2_3_spec_packet/macro_plan.md#revision-36)).
[WS12](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws12-portability) teaches a redistributable example,
including a fill and a missed purchase. Inventory each snapshot including archives. Copying discloses
the entire file, including other studies, code, notes and data. Check redistribution rights separately.
[WS13](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws13-portability) subsequently repeats the handoff with
the installed candidate and rendered instructions on another supported machine, preferably another
operating system. Local probes cannot substitute for it.

## 7. Amendments to accepted texts

Each takes effect when the implementing cut lands, not on acceptance of this record.

| Target/address | Disposition | Replacement/retained |
| --- | --- | --- |
| [Verification policy 3.2](rfc_snapshot_verification_policy_v0_2_2_synthesis.md#32-the-verified-set) | amended | [Sections 3.2–3.3](#source-binding). Clarify the actual catalogue key and compare the expected root even on hits. |
| [Verification policy 3.3](rfc_snapshot_verification_policy_v0_2_2_synthesis.md#33-trust-boundary) | amended | [Section 3.5](#explicit-recovery). Require fresh complete proof for explicit recovery writes. Ordinary ensure after proof stays unchanged. |
| [Verification policy 3.4](rfc_snapshot_verification_policy_v0_2_2_synthesis.md#34-read-classes) | amended | [Sections 3.4–3.5](#reader-dependencies). Embedded reopen compares the local header. Recovery requires fresh proof before writing. |
| [Rule-5 amendment 3](rfc_snapshot_hash_rule_5_v0_2_3_amendment.md#3-proof-and-format-boundary) | amended | [Section 3.5](#explicit-recovery) changes the proof boundary for explicit recovery writes only. Bytes, rule, key fields and invalidation stay unchanged. |

The implementing cut consolidates these [pending contract changes](../decisions.md#snapshot-portability)
in [Snapshot identity](../contracts.md#contract-snapshot-identity-and-verification), [open and trust](../contracts.md#contract-snapshot-open-and-trust), [current format](../contracts.md#contract-persistence-current-format), [discovery](../contracts.md#contract-persistence-run-discovery), [lifecycle](../contracts.md#contract-persistence-run-lifecycle), [result reads](../contracts.md#contract-result-read-surfaces), [reconstruction](../contracts.md#contract-result-reconstruction), [store gates](../contracts.md#contract-verification-store-and-codebase-gates).

## 8. Open questions promoted to the spec cut

Each has a default that stands unless the cut records a reason to change it.

1. **Spellings.** Use seed v2's column names by default. Place new discovery fields with
   `schedule_evidence_invalid` before the completion tail.
2. **Condition classes.** Default to two new public classes for unavailable source and identity
   mismatch. A binding conflict reuses `ledgr_run_hash_mismatch`.
3. **Recovery consistency mechanism.** Default to one transaction spanning proof, reads and replacement.
   Refuse recovery when the caller's connection is already inside a transaction.
4. **Failed proof for a new run ID.** Default to refusal without writing a run row, as for the
   fact-knowledge refusal. Retain existing failure semantics for matching attempts and leave terminal
   rows unchanged (`R/run-snapshot.R:11-30`, `inst/design/contracts.md:1875-1883`).
5. **Null-substrate carry branch** (`R/walk-forward.R:807-808,1194-1203`). The sole production caller
   supplies a substrate (`R/walk-forward.R:203-216`). Delete the branch by default or convert it to a
   non-writing read.
6. **Format coordination with helper bundles.** Bumps may land separately. Rebuild the lake once after
   freeze (`inst/design/ledgr_roadmap.md:99`).
7. **Workstreams and review points.** `tickets.yml` decides. The discovery output and condition classes change
   public semantics and take Type 2 first.

## 9. Future obligations recorded [O]

The maintainer accepted two conditional obligations beyond seed v2 on 2026-12-21.
Neither schedules work in v0.3.0.

1. <a id="run-evidence-authenticity"></a>**Run-evidence authenticity.** If authenticated or tamper-evident ledger, config or results enter
   committed scope, require a separate RFC before making that claim. Until then documentation must
   avoid implying it.
2. <a id="public-external-sources"></a>**Public external sources.** If a release proposes a public API that binds, relocates or rebinds
   an external source, require a separate RFC first.

Selective export, shared repositories, incremental vintages and archival export stay speculative in the
existing horizon entries. This record adds none.

## 10. Choices made here, acceptance routing and review boundary

**Choices accepted beyond seed v2 and P1–P4.**

- Qualification is mandatory where seed v2 preferred it (3.2).
- Attachments are operation-scoped under a unique alias (3.2).
- Discovery projections and metric withholding no longer trigger full trace validation.
  `ledgr_run_completion()` with completion evidence, diagnostics and explanations retain it (3.4).
- The binding is immutable on a repeated request (3.1).
- The defaults in Section 8, items 3 and 4.
- Both conditional obligations in Section 9.

**Routing completed 2026-12-21.** The maintainer accepted revision 2 after the
[Type 1 final review](rfc_snapshot_portability_v0_2_3_final_review.md) returned `PASS_AFTER_PATCHES`.
The [decision bridge](../decisions.md#snapshot-portability) and the notices in Section 7's two
source records identify the pending changes. The [WS11 repair](README.md#snapshot-portability)
awaits a cut. Section 8 stays with that cut. The pipeline separately records
[run-evidence authenticity](README.md#run-evidence-authenticity) and
[public external sources](README.md#public-external-sources) as `Obligations open`.
