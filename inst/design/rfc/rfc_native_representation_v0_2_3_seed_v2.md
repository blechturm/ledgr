# Native representation, experiment identity and provenance

RFC Stage 5 · Seed v2 · Codex · 2026-12-22 · v0.3.0, retained v0.2.3 packet.
Revises [v1](rfc_native_representation_v0_2_3_seed.md) after the [Type 2 response](rfc_native_representation_v0_2_3_response.md)
and [Stage 4 review](rfc_native_representation_v0_2_3_response_review.md).
[D1–D8](rfc_native_representation_v0_2_3_maintainer_decisions.md) preceded this seed.
**2026-12-22 revision.** [D9–D15](rfc_native_representation_v0_2_3_maintainer_decisions.md#stage-7-resolutions)
settle the product choices. [Stage 8 corrections](rfc_native_representation_v0_2_3_final_review.md)
clarify labels, seed slots and previous selection. [F1](rfc_native_representation_v0_2_3_final_review_v3.md)
clarifies promotion audits and replay. [Contracts](../contracts.md) govern execution. Writer, layout and seed arithmetic remain proposals.
[PARAM-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#param-1) blocks release. This seed authorizes no implementation.

## 1. The promise

I select a strategy that takes the first weight in `params$weights`.
Changing `list(front = 1, back = 2)` to `list(back = 2, front = 1)`
must change the recorded input. Rearranging `weights` and `limit` at the
top level must leave the experiment unchanged. On a copied file I can
see the original weights in order, verify the selection and promote it.
[Today](../../../dev/spikes/native_persistence/probe_findings.md#extension)
the score can still say 1,002 while promotion finishes at 1,004.

**Construct once at entry.** Execute, compare and fingerprint the same
effective R values. Store them once per owner as queryable typed DuckDB
evidence. Rebuild them without executing research code. For private
fingerprints try base R serialization through the existing `digest` import.
Discard the bytes. Remove JSON and `yyjsonr`. Keep market data in SQL.

## 2. What changed the design

- **F1–F3.** [Stage 4](../../../dev/spikes/parameter_identity/probe_stage4_findings.md)
  reproduced automatic reuse at 1,003 instead of 1,006, a one-share
  walk-forward test instead of two and stale custom-indicator precomputes.
  [Grid routes](../../../R/param-grid.R#L396-L421) disagree about order.
  Repair every component that loses meaning before a parent hash sees it.
- **F4.** Live factors and timestamps can become text on promotion.
  Preserve these classes and signed zero. Sort only argument roots, including
  custom indicators. Teach access by name because positional reads can change trades.
- **F5–F6.** [Typed reads](../../../dev/spikes/native_persistence/README.md)
  restored eight candidates. [Typed JSON](../../../dev/spikes/canonical_bytes/README.md)
  preserved nine admitted cases too. The tenth hit Latin-1 admission.
  A roughly 0.5 ms saving on one synthetic slice with debug on and partial
  sweep coverage gives little reason to retain a formatter. [Batching](../../../dev/spikes/canonical_bytes/serialization_notes.md)
  changed bytes. Neither result predicts integrated speed.
- [Complete R streams](../../../dev/spikes/parameter_identity/README.md)
  changed across patches. [Prior art and probes](../../../dev/spikes/parameter_identity/prior_art.md)
  separate version headers from the body. Raw RDS blobs hide the values
  from SQL and require deserialization. Parquet through DuckDB lost factor
  metadata. Neither route removes ledgr's obligation to define equality.
- [Spike 4](../../../dev/spikes/native_reuse/README.md) recovered ten records
  and their prototype fingerprints in both directions and locally on
  Windows R 4.6.0 and 4.6.1. Nine scored per exchange. Double NA refused
  live. [Review and follow-up](../../../dev/spikes/native_reuse/probe_review_findings.md)
  add direct strategy observations and a feature-only change on each patch.
  One host, shared builds, one locale, research tables. No broad stability,
  full admission, stochastic replay, product reopen or performance proof.

## 3. Admission and equality

Apply D1–D5 and D8 to direct calls, rectangular, strategy, crossed and
named grids, scheduled inputs, precompute, workers, recovery and promotion.
Validate before lossy coercion. Grid labels may precede the experiment.
Resolve scalar consumers before economic keys, draws or features. Keep stricter consumer checks.
Refuse invalid inputs before dispatch or writes with a class, precise field
path and correction. Internal stages consume the admitted record directly.

| Value | Proposed construction and comparison |
| --- | --- |
| Strategy and feature roots | Named plain lists with unique nonblank keys. Sort each by UTF-8 bytes after conversion. Canonical empty root `list()`. [Public defaults](../../../R/backtest.R#L100-L131) make omission equal to empty. Explicit root NULL refuses, correcting v1 despite the [internal convention](../../../R/strategy-provenance.R#L36). |
| Inside a field | Keep list versus vector, length, order, names present even on empties, partial names, repeated labels and empty slots. Address elements by position. Distinguish absent, NULL, typed NA and typed empty. Reject NA names. Root depth zero, each nested list adds one, leaves add none. Accept through 16. |
| Atomic data | Fresh ordinary logical, integer, double or character vectors. Preserve type, finite double bits including both zeros and canonical typed missing values. Reject NaN and infinity in user parameters. Metric policies stay separate. |
| Text, levels and names | Validate and convert declared Latin-1 and UTF-8 to UTF-8. Allow plain ASCII in any locale. Accept other unmarked text only as valid UTF-8 in a UTF-8 locale. Refuse bytes-marked, invalid or ambiguous text. No case or Unicode composition folding. |
| Temporal values | Whole days for `Date`, whole seconds for `POSIXct` with explicit UTC. Preserve integer or double backing, typed missing and zero sign. Set class first, then `tzone = "UTC"` for `c("POSIXct", "POSIXt")`. |
| Factors | Ordinary integer codes in range or missing. Install unique character levels in order, including unused levels and an NA level, then class `factor`. Preserve missing codes separately from codes selecting the NA level. |
| Other | Refuse ordered factors, matrices, arrays, data frames, functions, environments, connections, pointers, additional classes or attributes and malformed class metadata. No arbitrary method dispatch. |

Rebuild even simple leaves, including metadata vectors. Attach names last.
Use one construction order for equivalent inputs and for reconstructed
records. A strategy may inspect attributes. Sorting only the hash input
could silently reuse different trades. Compare independently by type, shape,
ordered attributes, missing tags and exact values, including zero sign.
Allocation, source encoding marks and authoring route disappear at admission.

For a [ledgr constructor](../../../R/feature-parameters.R#L276-L287) discard
only the incidental name on the scalar argument. Keep its field key.
Preserve names in every value visible to user code. If a binding serves
both, keep the user value intact and strip only at the owned use.
Teach aliases because generated bundle IDs can change.

Include [custom indicator parameters and both functions](../../../R/indicator.R#L284-L310)
and [direct captures](../../../R/determinism.R#L151-L171). Keep the existing
capture boundary. Apply the same root rule to custom indicator `params`.
Refuse direct matrix and data-frame captures. Where supported, bind the
constructed input to execution. Refuse if its effective value cannot be guaranteed.
Avoid rewriting arbitrary closures or expanding dependency discovery.
[Precompute admission](../../../R/precompute-features.R#L542) and
[verification](../../../R/precompute-features.R#L255-L277) must agree.

## 4. Private fingerprints and identity

Propose a fixed unnamed list of domain string, integer projection version
and schema-ordered fields per identity. Specify each field's storage type,
presence and order. Feed only constructed, data-only inputs to
`digest::digest(x, algo = "sha256", serialize = TRUE, serializeVersion = 2L, skip = "auto")`.
Pin XDR v2 and the header exclusion in the encoding contract. Verify the
actual stream against independent vectors. No manual byte offset, ambient
version option, serialized column, or decoder. The [prototype](../../../dev/spikes/native_reuse/projection.R#L1-L3)
tested only the parameter pair, without this domain envelope.

Qualify expected values and bytes independently on supported builds,
platforms and locales, including equivalent constructions, text encodings,
attribute order, materialized sequences and restored inputs. Fail closed
before reuse on unsupported rules or mismatch. Keep the [explicit writer](../../../dev/spikes/parameter_identity/encoding.R#L3-L32)
as a design alternative if fixed construction still varies or independent
non-R production becomes necessary. Choose one writer before the cut.
No runtime selection. Keep [session-local keys](../contracts.md#contract-json-session-local-keys)
and [feature-map equivalence](../contracts.md#contract-json-feature-map-objects) in their own scopes.

Keep the [identity layers](../contracts.md#contract-execution-identity) and
[configuration projection](../../../R/config-hash.R#L5-L63). Bind the sealed
root, effective components, inputs, resolved features, schedules, policies,
opening and seed where applicable. Exclude local paths and IDs, resource,
display and retention choices from economics. Keep separate context checks.

- Preserve [strategy provenance](../contracts.md#contract-strategy-provenance),
  definition, bindings, helpers, providers, signal quantities, versions,
  authored and resolved schedules and [typed state](../../../R/strategy-state.R#L94-L126).
  Compare restored declarations directly. No per-pulse serialization.
- Derive omitted IDs from versioned identity and seed. On every repeat
  verify full identity, source, strategy and metric context before returning
  or mutating. Keep [mismatch refusals](../../../R/run-registration.R#L81-L106).
- Separate aliases, resolved sets, reproduction, evaluation and session
  keys. Preserve selection and no-selection rules and the [pending objective
  decision](../decisions.md#objective-filtered-walk-forward-identity).
- [Promotion](../contracts.md#contract-promotion-commit) applies recorded inputs
  and seed to the supplied experiment. Preserve source checks, differences,
  warnings, overrides and the first audit. Require exact ordered agreement
  except timestamp on repeat. Keep conflict, failed-write and no-backfill
  rules. Keep selection outside economics.

Reuse [verified components](../../../R/strategy-identity.R#L39-L54) only within
their declared scope. Bind each parameter record once. No new cache or
hash hierarchy. Report differing paths and distinctions where retained
evidence permits, without exposing private values or promising a diff from
a digest alone.

## 5. Draws, duplicate evaluations and replay

**F7 / D6.** [Current ordinary sweeps](../../../R/sweep.R#L1309-L1319)
let route and label move draws. [Walk-forward](../../../R/walk-forward-identity.R#L92-L114)
already ignores labels for seeds. Two labels for equal inputs produced
nine duplicate [score keys](../../../R/db-schema-current.R#L217-L228)
and left a committed run after the [write](../../../R/walk-forward.R#L1125-L1141) failed.

Reject duplicate effective strategy and feature pairs across a grid before
evaluation or writes, including walk-forward. Identify both rows. Group by
fingerprints and confirm equality on the records. Refuse an inconsistent
fingerprint match. Distinct candidates can share a seed. Keep unique
labels for selection and provenance. Use separate master seeds for repeats.
Replace [sorted JSON grid rows](../../../R/walk-forward-identity.R#L170-L188) with sorted effective pairs.
[Previous selection](../contracts.md#L468-L484) must carry both records into the current fold.

Propose one candidate rule v1. Use section 4 with domain `ledgr.candidate_seed`
and ordered fields `scope` (`sweep` or `walk_forward`), normalized integer
master seed, then fold and role (two NULLs for a sweep, positive integer
and `train` or `test` for walk-forward), then both parameter fingerprints as two
32-byte raw vectors in strategy then feature order. Read the first four SHA-256 bytes big-endian as
unsigned in a double. Map to `(u %% 2147483647) + 1` and cast to integer.
Exclude labels, position, authoring route, code, costs, risk and snapshot.
Pin independent vectors before adopting this untested replacement for
[today's arithmetic](../../../R/rng.R#L21-L30).

Bind candidate rule and input versions explicitly in store gates, sweep
parents, candidate provenance, sessions and promotion verification. Leave
unseeded values unseeded. Verify derivation where applicable and reuse the exact execution seed.
[Pulse rule 2](../contracts.md#L2665-L2672) guarantees equal pulse seeds on the same calendar only.
Disclose that draws and trades can change under the same master seed across the
format break. No old derivation path.

## 6. Native evidence and inspection

Prefer [one bounded parameter relation](../../../dev/spikes/native_reuse/projection.R#L49-L96).
Key by qualified owner, role and node. Keep parent and child ordinal,
type, length, names-present flag, ordered labels, typed homogeneous LIST
payloads, missingness and per-value factor levels. Retain sign and temporal
backing explicitly if needed. A list has ordered children. Empty lists,
empty vectors and NULL each have a row. Query by owner and role.

Check counts and lengths before allocation, then roots, ownership, ordinals,
reachability, depth, payload exclusivity and metadata. Refuse cycles, excess,
orphan or missing nodes. Reconstruct and verify the full fingerprint and
owner bindings. Matching bytes alone cannot establish completeness or trust.
Use bulk operations for growing collections. Keep stable facts in columns.

**F8.** The [45-field audit](../../../dev/audit/ws11a/json/README.md)
covers current paths. Probe each replacement before freezing its layout.
The following specifies evidence to preserve.

| Owner | Proposed fate of today's evidence |
| --- | --- |
| Run and provenance | Typed config, metric context, source record, components, package versions, schedule, parameters and policy references. Restore and verify declaration, resolved plan, counts and flags. Inventory stays bounded. |
| Promotion | Separate selected candidate, source sweep and ordered selection view. Keep unsaved and filtered views, original ordering, notes, missing evidence and selected versus executed components even when no parent can be joined. |
| Diagnostics | Store reconciliation as the six numeric quantities and basis at diagnostic sequence. Use typed details by kind for failures, stops, execution and risk. Distinguish missing, empty and explicit feature evidence from configured fallback. |
| Sweep parent | Keep policy, retention, metric context, cost/risk steps, effective strategy, execution assumptions and candidate-feature mapping. Reconstruct the grid only after proving IDs, original positions, seeds, inputs and ordering sufficient. |
| Candidate | Keep strategy and feature inputs, ordered warnings, fingerprints, provenance, independent risk agreement and terminal evidence. Drop metric copies only after parity on failures, missing and nonfinite cases. Never invent lineage for plain input. |
| Walk-forward | Keep session policy, versions, scores and selection evidence. One nullable completion per session, fold, role and candidate, joined to its metrics. Preserve affected IDs in order, all five flags, reasons and absence separately from false. No committed run required. |
| Snapshot | Keep envelope metadata apart from sealed instrument and family metadata. Preserve civil labels, resolutions, source, knowledge and vintage at set, membership, status, lifetime, action and session scope. Keep empty sets, revisions and entitlement clocks distinct. |
| Quarantine | Retain submitted fields, handling, origin and exact source evidence where required. Keep counted exclusions distinct from derived off-session rows. No reinterpretation of sealed values on read. |

Replace literal JSON in [diagnostics](../contracts.md#contract-result-read-surfaces)
and the [per-pulse decision](rfc_per_pulse_durable_records_v0_2_3_synthesis.md#L58-L70).
Keep exact typed values, missing states, links, clocks, order, `diagnostic_seq`, headers,
anchors, residuals, implicit rows, full validation and point decoding.
Preserve `ledgr_run_explain()` answers and refusals without strategy replay.
Keep [sweep restoration](../contracts.md#contract-result-fills-and-sweep-restoration)
and [schedule checks](../contracts.md#contract-persistence-snapshot-workflows).
Expose selected parameters as lists and cost, risk and [objective plans](../contracts.md#contract-result-business-objectives)
as ordered typed steps. Update [examples](../../../vignettes/sweeps.qmd#L758-L759).
Read only requested records plus required verification evidence. The
[inspection RFC](README.md#inspection-reporting-api) owns presentation.
Use `params` and `feature_params` lists or list-columns in the first repair.
Agree replacement columns for `config_json` and
[`completion_json`](../contracts.md#L1056-L1060) before removing them.

## 7. A closed file a colleague can inspect

Keep [one-file portability](../contracts.md#contract-snapshot-open-and-trust)
and split-store source resolution. Never follow a stored path to choose
a database. Keep catalogue qualification and verification before reuse.
Ordinary inspection is read-only. Validate owner, shape, types, ordinals,
lengths and relationships before reconstruction. No arbitrary deserialization,
class dispatch, code evaluation or research package loading. Explicit trusted
strategy recovery remains separate. Verification does not authenticate
the author or make a file safe. Preserve the disclosure about private work.

- Replace [structured provenance inputs](../../../R/availability-facts.R#L1778-L1796)
  and [instrument metadata](../../../R/snapshot_adapters.R#L216-L229) with
  native named values or documented source text. Preserve supplied bytes as
  evidence where promised. Refuse removed structured input columns explicitly.
  Do not silently drop fields or pretend opaque source text was validated.
- Replace [error-message parsing](../../../R/snapshot-hash-sql.R#L47-L87) with
  typed validation outcomes from bounded SQL work. Preserve specific invalid
  timestamp and number refusals, unrelated engine errors and borrowed settings.
- Replace the [fingerprint](../../../R/store-gate.R#L3-L34) with uniquely keyed
  typed version bindings checked at every store entry. Reject missing, extra,
  stale or malformed bindings. Bump schema and affected rule versions. Keep
  `ledgr_store_rebuild_required`. No migration, old reader or marker fallback.
- Changing sealed fields requires an explicit successor to [snapshot rule 5](../contracts.md#contract-snapshot-identity-and-verification).
  Keep coverage, ordering, logical blocks, pins, exactness and verification
  classes. Adopt new native field bytes with independent engine checks.
  Keep the root invariant under experiment writes. Hash market data in SQL.

Store shared typed evidence once per snapshot or family, linked to individual
facts. Allow optional verbatim source text. Refuse arbitrary nested fact payloads.
Check maintained adapters and representative Sharadar inputs before freezing
the layout. A ledgr rebuild need not rebuild an independent provider lake.

## 8. Proof and release boundaries

Keep one fold core, causal execution and no pulse resume throughout.
**F9 / D7.** Finish all three areas for v0.3.0. Probe snapshot risk early.
Escalate disproportionate cost before changing scope. These are proposed
boundaries. Each needs complete writers, readers, refusals and version
changes. Map rebuilds across cuts before promising a single rebuild.

1. **Identity and promotion.** Include every prerequisite read back during
   reuse. For PARAM-1 prove equal repeats and unequal conflicts before
   mutation under explicit and derived IDs. Test all routes, captured and
   explicit indicator values, stale precompute, schedules, duplicates,
   refusal boundaries and damaged evidence. Compare inputs at each consumer.
   Verify seeded draws, fills and equity across workers, save, copy, verification, selection
   and promotion at fixed inputs and calendar. Check both records, source fold and missing metrics in the first walk-forward audit and on equal repeat.
   Preserve [DONE, INCOMPLETE, finalization-only repair and atomic restart](../contracts.md#contract-persistence-completion-evidence).
2. **Experiment records and results.** Prove restoration, corruption
   refusals, selective versus full answers and read-only access. Measure
   debug-off setup, 1,000-candidate save and reopen, publication, repeated
   point reads, memory and file size. Follow [macro rules 13–14](../ledgr_v0_2_3_spec_packet/macro_plan.md#L354-L361).
3. **Snapshot and removal.** Prove seal, verification, moved-file and
   invalid-data parity. Clear the [dependency inventory](../../../dev/spikes/canonical_bytes/dependencies.md),
   including validation, options and dependency records. Remove `yyjsonr`.

Synthesis should map [durable bytes](../contracts.md#contract-json-durable-bytes),
[rectangular grids](../contracts.md#L971-L975), [NULL/NA](../contracts.md#L2771-L2773),
[store gates](../contracts.md#contract-verification-store-and-codebase-gates),
[store 132, saved sweep 8 and candidate keys](../../../R/experiment-store-schema.R#L1-L4),
execution rule 7, components, promotion v4, completion, diagnostic codec 2,
session, seed and snapshot versions. Announce rebuilds, derived IDs, labels,
bundle IDs, positional access, normalized inputs, refusals and public fields.

## 9. Questions for independent synthesis

1. Does the proposed construction cover the accepted domain, including
   shared scalar bindings and direct captures, with a precise refusal boundary?
2. Which private writer and qualification evidence suffice for durable use?
3. Can the proposed relation preserve every admitted value and permit
   bounded selective reads? Specify structural bounds and failure behavior.
4. Is the candidate mapping and version binding complete across both scopes?
5. Which records must move into the first repair and which layouts require
   further execution evidence? Separate release obligations from future
   [replicates](../horizon.md#h138) and [additional classes](../horizon.md#h139).
