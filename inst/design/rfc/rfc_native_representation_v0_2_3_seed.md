# Native representation, experiment identity and provenance

RFC stage 2 · Seed v1 by Codex · 2026-12-22 · v0.3.0, retained v0.2.3 packet
on `release/v0.3.0`. Package source `54fc8c27`, research through `c4393f9c`
and the linked review reconciliation. **Proposal only.** Independent
[Type 2 response](../rfc_cycle.md#review-modes-workstreams-and-routes) next.
[Release scope](../ledgr_roadmap.md#native-representation) and
[PARAM-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#param-1) already bind.
No new execution path, production change or ticket order follows from this seed.
Codex also drafted the preceding research charters. Their independent
reviews covered those experiments. Stage 3 should challenge the framing
afresh, including the preference for removing the dependency.

## 1. What a researcher should be able to trust

I select a candidate with `list(front = 1, back = 2)`. My rule takes the
first weight. On a verified copy the score still says 1,002. Promotion buys
two shares and ends at 1,004. A colleague using a named SMA window cannot
even promote it. Both inputs worked live. The [public workflow](../../../dev/spikes/native_persistence/probe_findings.md#extension)
rules out a simple run-ID workaround.

**Proposal.** Keep one authoritative, typed account of what ran in the
portable DuckDB file. Inspect it as R values. Derive a versioned fingerprint
from its execution-relevant fields with a small private native byte writer.
Remove JSON and the direct `yyjsonr` dependency. No requirement to display or
persist the hash input itself. A researcher should be able to compare named
values, verify the recorded identity and see which assumptions differ.

For an accepted input, the strategy receives the same effective value that
the run records, a saved candidate recovers and promotion applies. A rejected
input fails before execution with a classed condition, its path and reason. Equal requests reuse
only after all existing admission and evidence checks. Different economic
inputs must never silently return an earlier run.

## 2. What the evidence settles

- [Spike 1](../../../dev/spikes/parameter_identity/probe_findings.md) showed both
  a false repeat and different trades under fresh IDs. [Whole R serialization](../../../dev/spikes/parameter_identity/README.md)
  restored values but changed header bytes between R 4.6.0 and 4.6.1.
  Stripping headers has no demonstrated stability guarantee.
- [Spike 2](../../../dev/spikes/native_persistence/README.md) restored eight
  candidates from selective typed reads regardless of insertion order.
  Today's JSON projection changed five parameter objects and three trades.
  The prototype proves a narrow alternative. It did not repair promotion,
  validate hostile stores or determine the general schema.
- [Spike 3](../../../dev/spikes/canonical_bytes/README.md) found both writers
  faithful on nine plain inputs under its working rule. The tenth, equivalent
  Latin-1 text, failed existing admission. [Independent review](../../../dev/spikes/canonical_bytes/review.md)
  upheld the bounded red verdict. The faster JSON writer saved about 0.5 ms
  on one synthetic 100-name slice, once in that run. Debug was on. Only 40
  of 121 sweep lookups were priced. One formatter, one locale, two Windows
  R patches. No claim about overall cost or complete experiment identity.
- [Exploratory batching](../../../dev/spikes/canonical_bytes/serialization_notes.md)
  suggests the R string loop is avoidable. The faster lengths-first variant
  changed bytes. These observations motivate a design, never a speed gate.

The loss happens in [today's mapping](../../../R/config-canonical-json.R#L144-L189).
Typed JSON could preserve the tested distinctions. It still needs explicit
shape, order and type semantics plus a formatter dependency. The
[dependency inventory](../../../dev/spikes/canonical_bytes/dependencies.md)
also identifies readers that a private writer cannot replace.

## 3. Admit once, compare what executes

Apply one recursive value rule before any parameter-dependent label, seed,
factory, precompute, worker dispatch or reuse decision. Use it at every
external entry. Keep stricter consumer checks, including scalar feature
arguments and schedules. Internal stages consume the admitted values.
Unify [precompute admission](../../../R/precompute-features.R#L542) and
[verification](../../../R/precompute-features.R#L233) with the same projection.

| Proposed domain | Meaning |
| --- | --- |
| Strategy and feature records | Named lists, including empty. Preserve top-level order. Keep current omitted or top-level NULL defaults. Below that, distinguish absence, NULL, typed missing and typed empty. |
| Nested data | Plain lists and logical, integer, finite double or character vectors. Preserve container, length, order, names and integer versus double. Allow unnamed and partially named nested sequences. Refuse NA names, duplicate nonempty names and blank top-level keys. |
| Numbers | Distinguish signed zero because R can observe its sign. Preserve typed NA. Refuse NaN and infinities in user parameters. Existing rules for nonfinite metrics remain separate. |
| Text and names | Validate and transcode declared Latin-1 and valid UTF-8 to UTF-8 before hashing **and** execution. Permit plain ASCII. Treat unmarked text as UTF-8 only under a UTF-8 native locale. Refuse bytes-marked, invalid or ambiguous input with a corrective message. No case folding or Unicode composition changes. |
| Classes | Admit plain whole-day Date values and ordinary factors with explicit codes, levels and unused levels. Normalize Date storage consistently. Initially refuse POSIXct, ordered factors, matrices, arbitrary attributes and other classed objects as parameters. Offer UTC text or explicit numeric units for timestamps. This restriction does not apply to ledgr's own typed clocks. |

Treat this as a proposed product boundary. A named scalar from a vector
lookup remains a named scalar. Grid construction must preserve it through
the same rules. A direct list and a grid row yielding equal values compare
equal. Preserve empty name slots separately from no names. Validate text
before checking uniqueness. Reconstruct only allowed built-in forms.
Never dispatch methods supplied by a stored class.

Compare recursively on these normalized values. Test against an independent
R comparator sensitive to numeric bits and typed missingness. Storage
representation, source reference, allocation history and original encoding
marks are irrelevant after admission. For ledgr-owned records, order fields
by schema and sort only genuine unordered mappings. A strategy may observe
`names(params)` and positional indexing. Do not silently sort user records.
[Feature-map equivalence](../contracts.md#contract-json-feature-map-objects)
and the distinction between declared aliases and resolved features survive.

## 4. What identifies what

Keep the [existing layers](../contracts.md#contract-execution-identity).
A stored configuration and [its identity projection](../../../R/config-hash.R#L5-L63)
serve different purposes. Define an explicit field projection per existing
identity. Bind the sealed content root, effective strategy components,
admitted parameters, resolved features, schedules, execution policies,
opening and seed where applicable. Exclude local paths, local snapshot ID,
run ID, resource controls and presentation or retention choices from
economic identity. Preserve context-specific checks outside it.

- Keep [strategy identity](../contracts.md#contract-strategy-provenance),
  definition, bindings, helper composition, provider and signal quantities,
  dependency versions and the separate authored and resolved schedule.
  Version changes to component digests. Source comparisons retain R limits.
- On an omitted ID derive the ID from the new versioned projection and seed.
  On any repeat verify the full identity, source, strategy and metric context
  before returning or mutating. Compare admitted records as required by the
  contract. A shortened ID alone proves nothing. Preserve the existing
  [mismatch refusal](../../../R/run-registration.R#L81-L106).
- Keep feature parameters, resolved sets, alias declarations, candidate
  reproduction keys, evaluation keys and walk-forward session identity
  distinct. Preserve fold/window role, selection policy, no-selection rules
  and metric context where bound. Respect the separate [pending objective
  decision](../decisions.md#objective-filtered-walk-forward-identity).
- [Promotion](../contracts.md#contract-promotion-commit) applies the recorded
  candidate inputs and execution seed to the supplied experiment. Preserve
  source requirements, observed differences, warnings and overrides.
  Keep selection outside economics. Require the complete ordered audit,
  except timestamp, to agree on repeat. Preserve the first audit and the
  existing conflict, failed-write and no-backfill rules.

Keep [state declarations](../../../R/strategy-state.R#L94-L126) as typed
fields with exact scopes, missing defaults and types. Compare the rebuilt
normalized declaration directly. Never serialize strategy state per pulse.
Preserve existing scheduling, warmup and no-lookahead rules. No hidden
strategy replay, pulse resume or second sweep engine.

**Composition.** Reuse [existing verified components](../../../R/strategy-identity.R#L39-L54) within their
declared scope. Start with one canonical projection per identity and no new
persistent cache, interning service or per-component hash hierarchy. A digest
cannot stand in for recovery data. Revisit additional reuse only for measured
repeated work with a precise lifetime and invalidation rule. Never reuse
process-local verification across files, processes or altered sources.

## 5. Private bytes and random draws

Replace the [canonical JSON rules](../contracts.md#contract-json-durable-bytes)
with a domain and version prefix, explicit type and presence tags, fixed
byte order, counts, name presence, UTF-8 byte lengths and ordered payloads.
Use signed integer widths with checked ranges, binary64 finite values,
distinct missing tags and explicit class metadata. Preserve negative zero
through DuckDB or store the necessary sign evidence. Bound counts before
allocation. Write vector lengths and data in bulk, including separate
length and text blocks. One format at every vector size. A scalar fast
path must produce identical bytes. Hash raw bytes directly with SHA-256,
without R serialization. No decoder for the fingerprint input.

Pin exact examples independently before switching producers. Validate
reconstruction from stored fields against the same projection. Keep the
[session-local key exemption](../contracts.md#contract-json-session-local-keys)
and existing runtime limits. Do not promise platform-independent strategy
source hashes or turn transient cache keys into durable proof.

**A seed is an economic input.** [Current derivation](../../../R/rng.R#L21-L30)
uses canonical text. [Ordinary sweeps](../../../R/sweep.R#L1300-L1320)
use master seed, label and grid identity parameters, including
[generated labels](../../../R/param-grid.R#L144-L146).
[Walk-forward](../../../R/walk-forward-identity.R#L92-L114) uses master seed,
fold sequence, window role and both parameter hashes. Keep these coordinates
separate. Neither strategy nor cost changes alone should move walk-forward
draws. Keep unseeded runs unseeded, exact recorded execution seeds on promotion
and [pulse rule 2](../contracts.md#L2639-L2670) for the same calendar.

**Q4 · Maintainer decision, 2026-12-22, before Stage 3.** Ledgr is
pre-CRAN with no external users. The maintainer accepts new ordinary
sweep and walk-forward candidate-seed derivation across the format break.
The same master seed may therefore produce different draws and trades
after upgrading. Version the new rules and disclose the change. Preserve
exact replay from a recorded execution seed on the same calendar. No
old derivation path or migration. The new mapping remains for design.

## 6. Native records and inspection

Use the [45-field audit](../../../dev/audit/ws11a/json/README.md) as the
coverage list, including embedded strings and the separate store fingerprint.
Model each record where it belongs. Query stable facts as columns. Use
ordered linked rows for repetitions. Keep flexible parameter values in a
bounded representation keyed by owner and strategy or feature role, with
field and element ordinals, labels, shape, type, missingness and typed values.
Represent empty containers explicitly. Prefer typed vectors in blocks over
per-element R objects. Reserve parent links for admitted nested lists.
For example, the candidate key and parameter role select the weights.
A vector records element ordinals and labels. A list has ordered children.
An empty list still has a parent. Reject orphan, repeated or absent slots.
Never key solely on a label reused in another sweep. Keep numeric measures
out of this mechanism. Avoid a generic object database or opaque R blobs.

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

Supersede literal JSON bytes in [diagnostics](../contracts.md#contract-result-read-surfaces)
and the [per-pulse decision](rfc_per_pulse_durable_records_v0_2_3_synthesis.md#L58-L70)
only for the replaced fields. Preserve exact logical values, types, missing
states, associations, timestamps, order and `diagnostic_seq`. Keep headers,
anchors, residuals, implicit rows, whole-trace validation and point-window
decoding. Keep `ledgr_run_explain()` answers and refusals. Never replay a
strategy to explain a decision. Readers return lists and tables, including
typed cost, risk and [objective plans](../contracts.md#contract-result-business-objectives).
Preserve [sweep restoration](../contracts.md#contract-result-fills-and-sweep-restoration)
and [schedule checks](../contracts.md#contract-persistence-snapshot-workflows).
Replace examples such as [promotion inspection](../../../vignettes/sweeps.qmd#L758-L759).
For example, the selected candidate should expose `params` and
`feature_params` as lists and a plan as ordered steps with typed arguments.
A point read may verify shared evidence but should materialize only the
requested records. The [inspection RFC](README.md#inspection-reporting-api)
owns function names, summaries and presentation.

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
  Never re-hash market data via the generic R parameter writer. Ledger and
  experiment writes must leave the sealed root unchanged.

## 8. Proof before release

The proposed replacements amend [durable bytes](../contracts.md#contract-json-durable-bytes),
[run and sweep records](../contracts.md#contract-persistence-snapshot-workflows)
and the [NULL/NA concession](../contracts.md#L2771-L2773). Retain the
[store entry checks](../contracts.md#contract-verification-store-and-codebase-gates).

Name every changed byte, schema and identity contract in synthesis. Include
execution rule 7, strategy components, [store 132, saved sweep 8 and
candidate keys](../../../R/experiment-store-schema.R#L1-L4),
promotion v4, completion, diagnostic codec 2, session, labels, seeds and facts.
Remove imports, options, cache and dependency recording only as their callers
move. No second engine, lookahead, parallel legacy formats or new dependency.

Prove the repair at admission and in the saved-candidate path together.
The wider snapshot, evidence and dependency changes can land separately
only with a complete current writer, reader and refusal boundary at each
step. Rebuild development files after a format change. Keep storage scope
separate from the [terminal publication study](../ledgr_v0_2_3_spec_packet/macro_plan.md#terminal-publication-spike).

Require 1–3 for [PARAM-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#param-1) and all four before release.

1. Both directions of equality, including same-ID conflict before mutation,
   omitted IDs, legitimate repeats, feature preparation and parallel sweeps.
2. Live → save → verified copy → select → promote. Compare exact effective
   values, fills and equity. Repeat for scheduled and stochastic candidates
   and walk-forward windows with the appropriate pulse calendar.
3. [Recovery](../contracts.md#contract-persistence-completion-evidence) retains
   terminal DONE and INCOMPLETE, finalization-only repair, and atomic restart
   from pulse one for unfinished attempts. Corrupt evidence must refuse.
4. Verify native reconstruction, damaged stores, moved copies, worker parity,
   filtered diagnostics against full reads and unchanged economics at fixed
   effective inputs. Check setup, publication, repeated selective reads,
   storage and memory on representative workloads before performance claims.

## 9. Questions for the Type 2 response

1. Is this value domain too narrow or already too expensive? Challenge the
   class exclusions, signed zero, name rules and text normalization.
2. Can a simpler typed representation support selective reads and faithful
   reconstruction without creating a general object store?
3. Does private native encoding deserve preference? What practical need for
   readable fingerprint bytes or independent JSON parsing remains? Is
   additional identity composition justified now?
4. Given the Section 5 decision, how should ledgr derive and version
   candidate seeds, protect their coordinates and verify deterministic
   replay? Cross-version master-seed parity is settled.
5. Which evidence, contract or performance obligation is missing, and where
   should the work split into independently releasable changes?
