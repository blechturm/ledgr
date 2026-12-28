# Native representation, experiment identity and provenance · Synthesis

RFC Stage 7, revision 4 · Decision synthesis · Claude Fable 5.2 · Record date 2026-12-22 · v0.3.0, retained v0.2.3 packet on `release/v0.3.0` at `90fd1b91` plus working files. **Amended 2026-12-22.** The maintainer chose B in inspection Choice 1. [Amendment 1](#13-portable-walk-forward-grids) adds the session grid. [Change table](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d2-change-table).

**Post-acceptance clarification, 2026-12-22.** [Section 14](#14-exact-ties-across-candidate-key-versions)
records the maintainer's Cut 55 decision. Earlier reviews cover revision 4
and the grid decision, before this clarification and the subsequent Cut 57 decisions on [ordering](#15-corporate-action-ordering) and [membership evidence](#16-membership-evidence).

This synthesis weighs [seed v1](rfc_native_representation_v0_2_3_seed.md), the [Type 2 response](rfc_native_representation_v0_2_3_response.md), the [Stage 4 review](rfc_native_representation_v0_2_3_response_review.md) and [seed v2](rfc_native_representation_v0_2_3_seed_v2.md). [Decisions D1–D15](rfc_native_representation_v0_2_3_maintainer_decisions.md) bind and are not reopened. The maintainer accepted the framing of the original brief. Codex drafted the briefs for revisions 2, 3 and 4. The maintainer accepted the framing and all four findings of the [Stage 8 review](rfc_native_representation_v0_2_3_final_review.md) of revision 2, then the framing and sole finding F1 of the [Stage 8 verification](rfc_native_representation_v0_2_3_final_review_v3.md) of revision 3. **Accepted and closed through Stage 9, 2026-12-22.** The maintainer accepted the [focused review framing and revision 4](rfc_native_representation_v0_2_3_final_review_v3.md#focused-confirmation). Section 3 binds pending implementation, with proof and amendment duties in Sections 7–8. Section 9 stays with the receiving cuts. Section 10 is routed through the [pipeline](README.md#native-representation) and [Horizon](../horizon.md#h140). See the [decision index](../decisions.md#native-representation). Shipped behavior and ticket order are unchanged. [PARAM-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#param-1) stays open until a reviewed repair lands.

All four sessions were read-only and I executed nothing. The follow-up probe figures were reported to the revision 2 session, which read the script without running it. The previous-selection figures and the seed reduction values come from the Stage 8 review's recorded observations. The revision 3 session read that probe script and the cited code without running either. The promotion audit observations come from the Stage 8 verification of revision 3. The revision 4 session read the cited audit, encoder, extraction and promotion code and ran nothing. Statements about current code rest on the cited lines. Statements about runtime behavior rest on the recorded spike and probe evidence. Section 12 lists what that leaves unverified.

Process record. The maintainer settled Stage 6 ahead of Stage 5, as the decisions file states. Seed v2 is by Codex and this synthesis by Claude, which satisfies the rotation rule. The Stage 3 response came from a separate session of the same model. The Stage 8 review of revision 2 is by Codex, a different author from this synthesis. The Stage 8 verification of revision 3 is by a fresh Codex reviewer. Rule numbers below name formats, never ledgr releases.

**Revision 2 · 2026-12-22.** The maintainer resolved every item in Section 6 as [D9–D15](rfc_native_representation_v0_2_3_maintainer_decisions.md#stage-7-resolutions). This revision carries those resolutions through the file in place, as the [naming rule](../rfc_cycle.md#file-naming-conventions) allows where a file asked for the resolution itself. D9, D10 and D11 settle Choices 1 to 3 as recommended, with D11 refining the provider rule. D12 and D15 confirm two readings, and D15 widens its own to list-columns and every text surface. D13 and D14 reverse the other two, so a missing factor level label and repeated names inside a value are admitted and preserved. Sections 1, 2, 3.1, 3.3, 3.4, 3.6, 3.7, 3.8, 4, 5, 6, 7, 9, 10, 11 and 12 changed. Sections 3.2, 3.5 and 8 did not. No other decision moved and no scope was added. Seed v2 has since received its D9–D15 corrections in a dated revision of its own. Its writer, layout and seed arithmetic remain proposals. Where it differs from the decisions, the decisions govern. The [follow-up probe](../../../dev/spikes/native_reuse/probe_decisions.R) enters as research-projection evidence and proves nothing about the integrated product.

**Revision 3 · 2026-12-22.** The [Stage 8 review](rfc_native_representation_v0_2_3_final_review.md) returned REVISE on revision 2 with four findings, and the maintainer accepted its framing and all four. This revision patches them in place, as the [final review rule](../rfc_cycle.md#final-review-scope) provides. Finding 1 records a current defect and binds its repair to cut 1. A previous-selection fallback keeps only the strategy hash and can run another candidate's feature settings, so the fallback now carries the complete selected pair. Finding 2 spells out the eight slots of the candidate seed envelope, states that the seed reduction is many-to-one, rests replay on an actual draw and completes the version map with both identity bumps and the walk-forward session and candidate schemas. Finding 3 checks each parameter record at its own consumer and separates provisional authoring labels from effective identity. Finding 4 closes three traced questions, scopes D15 to records a public result exposes, and corrects the seed sentence above, the disclosures and the CI statement. Current defects stay in Section 2, repairs in Section 3 and proof in Section 7. Sections 1, 2, 3.1, 3.4, 3.5, 3.6, 3.8, 4, 5, 7, 8, 9, 11 and 12 changed. Sections 3.2, 3.3, 3.7, 6 and 10 did not. D1–D15 and every other decision, rationale, evidence limit and rejected alternative stand. No scope was added. The fallback repair enforces the [existing fold rule](../contracts.md#contract-execution-walk-forward-folds), and [PARAM-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#param-1) already records the case.

**Revision 4 · 2026-12-22.** The [Stage 8 verification](rfc_native_representation_v0_2_3_final_review_v3.md) of revision 3 confirmed the four accepted corrections and returned REVISE with one finding, F1. The maintainer accepted its framing and F1. Codex drafted the brief for this revision. It patches F1 in place under the same [final review rule](../rfc_cycle.md#final-review-scope). A walk-forward candidate with a valid missing selected metric promotes today without its audit, and the exact repeat then refuses. Section 2 records that as current behavior. Section 3.3 binds the repair to cut 1, Section 3.8 names the carrier and obligations 6 and 14 in Section 7 carry the proof. Section 3.5 now separates replay of the exact execution seed from equality of draws, which is claimed only on the same pulse calendar. That is a clarification and changes no behavior. Sections 2, 3.3, 3.5, 3.8, 4, 7, 8, 11 and 12 changed, with the header paragraphs. Sections 1, 3.1, 3.2, 3.4, 3.6, 3.7, 5, 6, 9 and 10 did not. The four earlier findings, D1–D15 and every other decision, rationale, evidence limit and rejected alternative stand. No scope was added. The repair enforces the existing [promotion audit rule](../contracts.md#contract-promotion-commit) and [fold rule](../contracts.md#contract-execution-walk-forward-folds), and [PARAM-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#param-1) tracks the case for the first repair.

## 1. Verdict

v0.3.0 should do five things.

1. Construct every admitted parameter value once in one fixed form. Use that value for execution, comparison, fingerprints, storage and recovery.
2. Fingerprint ledgr-defined envelopes of constructed values with base R serialization version 2 through the existing `digest` import. Guard it with pinned bytes and a fail-closed engine check. The explicit writer is the named fallback, never a second runtime path.
3. Store each parameter record once in one bounded typed relation. The reader validates structure, rebuilds through the same constructor and verifies the fingerprint before any value is returned or promoted.
4. Derive candidate draws by one versioned rule over master seed, scope, walk-forward coordinates and the two parameter fingerprints. Reject duplicate effective candidates before execution or writes. Carry the complete selected pair into a walk-forward fallback on the previous selection.
5. Land three release-ready cuts. The first closes PARAM-1. The second moves experiment records and results. The third moves the snapshot and removes `yyjsonr`.

The maintainer has resolved the three product choices and four readings that Section 6 raised, as D9–D15. Everything else is decided here or promoted to the spec cut in Section 9.

## 2. Today's behavior

Read at HEAD. Economic figures are the recorded probe results.

| Behavior at HEAD | Supported workflow and failure | Promise at stake |
| --- | --- | --- |
| The identity text sorts named vectors into lists, sorts named lists and turns factors and timestamps into text (mapping at `be7c1d87:R/config-canonical-json.R:145–189`). Admission hashes that text and passes the original value on ([admission](../../../R/strategy-provenance.R#L35-L57), [run entry](../../../R/backtest.R#L176-L184)). | Any run or sweep with a named vector, a list or a classed value. Different inputs share one identity. | Different economic inputs never return an earlier run. |
| Reuse compares only the config hash, and an omitted ID derives from the same hash ([derivation](../../../R/run-registration.R#L20-L28), [comparison](../../../R/run-registration.R#L81-L84)). | Repeat a run with or without `run_id`. Request B returned A at 1,003 where fresh B gave 1,006 ([Stage 4 probes](../../../dev/spikes/parameter_identity/probe_stage4_findings.md)). | [Execution identity](../contracts.md#contract-execution-identity). |
| Reopen parses the stored text and promotion executes it ([reader](../../../R/sweep-persistence.R#L568-L569), [promotion](../../../R/sweep.R#L860-L866)). The audit compares the same strings ([audit](../../../R/promotion-context.R#L84-L86)). | Save, copy, verify, reopen, promote. The score said 1,002 and the promoted run ended at 1,004. A named SMA window refused ([extension](../../../dev/spikes/native_persistence/probe_findings.md#extension)). | Promotion applies the selected parameters and replays exactly ([contract](../contracts.md#L989-L993), [commit](../contracts.md#L1015-L1018)). |
| Frame and strategy grids sort field names ([sort](../../../R/param-grid.R#L402-L407)). Crossed and named grids keep supplied order ([cross](../../../R/param-grid.R#L88-L91), [named](../../../R/param-grid.R#L108)). | One authored grid delivers different orders and trades by route. | One experiment has one identity. |
| Sweep seeds salt with the label and a route-dependent value ([seed](../../../R/sweep.R#L1303-L1320), [identity value](../../../R/param-grid.R#L276), [other route](../../../R/param-grid.R#L420)). | Renaming or rerouting moves draws. Fixed label and inputs gave 1,007 against 1,011. | Labels are presentation. |
| Custom indicator parameters and direct captures pass through the same lossy text ([fingerprint](../../../R/indicator.R#L284-L311), [payload](../../../R/determinism.R#L91-L102), [captures](../../../R/determinism.R#L151-L164)). | A custom indicator with a weights vector. A stale run and a stale precompute were accepted. On direct calls a positional read returned 50 against 10 under one fingerprint, and a function testing for a captured data frame returned 1 against 0 under one fingerprint ([follow-up probe](../../../dev/spikes/native_reuse/probe_decisions.R)). | Feature identity distinguishes what was computed ([contract](../contracts.md#L859-L864)). |
| The walk-forward grid hash sorts lossy row text ([hash](../../../R/walk-forward-identity.R#L170-L188)). A finished test run is reused by ID ([reuse](../../../R/walk-forward.R#L1161-L1167)). The score key has no label and the session write follows the run ([key](../../../R/db-schema-current.R#L214-L229), [write](../../../R/walk-forward.R#L1125-L1142)). | A stale test run bought one share against two. Two labels on equal inputs aborted the write after a run row existed. By code reading a nested reorder shares the candidate key too ([hashes](../../../R/walk-forward.R#L497-L498)). | Evaluation evidence matches what executed. |
| A previous-selection fallback keeps only the strategy parameter hash of the last training selection ([carry](../../../R/walk-forward.R#L240-L242), [value](../../../R/walk-forward.R#L841)). It takes the first current train row with that hash and runs that row's feature settings ([match](../../../R/walk-forward.R#L668-L669), [first row](../../../R/walk-forward.R#L699-L703), [test run](../../../R/walk-forward.R#L723-L731)). The session grid hash ignores row order ([sort](../../../R/walk-forward-identity.R#L183-L185)). | Default `no_selection = "previous"` with two candidates that share strategy inputs and differ in SMA window. Training selected SMA 2. The fallback fold then ran SMA 3 under grid order `3, 2` and SMA 2 under order `2, 3`, ending at 1,002.25 against 1,001.25 under one session ID ([probe](../../../dev/spikes/parameter_identity/probe_previous.R), [observations](rfc_native_representation_v0_2_3_final_review.md#independent-observations)). No lossy text, duplicate or stale file is involved. | A fallback fold runs the parameters most recently selected in training ([contract](../contracts.md#L468-L474)). |
| The audit writer encodes each candidate's whole provenance record as nested text ([writer](../../../R/promotion-context.R#L168-L170), [record](../../../R/promotion-context.R#L260-L262)) through an encoder that rejects every missing double (check at `be7c1d87:R/config-canonical-json.R:161–166`). Walk-forward extraction puts the selected train and test metric values in that record, and the train value is always missing on a previous selection ([values](../../../R/walk-forward-inspection.R#L213-L218), [provenance](../../../R/walk-forward-inspection.R#L250-L262)). The write follows the committed run ([flow](../../../R/sweep.R#L859-L868)). Its failure warns ([warning](../../../R/promotion-context.R#L117-L134)), and a repeat cannot supply a missing audit ([prior check](../../../R/promotion-context.R#L56-L81)). | Extract a walk-forward candidate and promote it. A trained fold with test Sharpe NA and a previous fold with train Sharpe NA each committed with `ledgr_promotion_context_write_failed` and a NULL promotion context. Each exact repeat refused with `ledgr_selection_conflict` ([finding](rfc_native_representation_v0_2_3_final_review_v3.md#L28-L44), [reproduction](rfc_native_representation_v0_2_3_final_review_v3.md#reproduction-and-limits)). The warning and the refusal work as contracted. The defect is that a valid missing metric becomes a write failure. Both windows used SMA 2, so neither grid order nor lossy parameter text is involved. | A promoted run stores its selection audit and an equal repeat returns ([contract](../contracts.md#L1020-L1046)). A previous fold's train metric reads NA in candidate provenance ([contract](../contracts.md#L468-L484)). |
| Precompute admission and verification both hash the text of the candidate spec ([admission](../../../R/precompute-features.R#L542), [verification](../../../R/precompute-features.R#L233-L243)). | Precomputed features accepted for a different candidate. | Stale payloads refuse. |
| Four hash idioms coexist and the config carries value, text and hash per record ([config](../../../R/config-hash.R#L1-L3), [walk-forward](../../../R/walk-forward-identity.R#L4-L6), [seed](../../../R/rng.R#L23-L24), [strategy](../../../R/strategy-identity.R#L39-L50), [triple](../../../R/backtest-config.R#L289-L294)). | No failure by itself. It multiplies the places a repair must reach. | One identity rule. |
| The store gate discovers constants by name pattern and validates a JSON string ([pattern](../../../R/store-gate.R#L3-L12), [parser](../../../R/store-gate.R#L126-L140)). The pattern misses the walk-forward seed contract, promotion v4, provenance v3 and reproduction key v3 ([constants](../../../R/experiment-store-schema.R#L3-L4), [promotion](../../../R/promotion-context.R#L1), [walk-forward](../../../R/walk-forward-identity.R#L2)). | No defect shown. Each missed constant has its own reader check. | [Store gates](../contracts.md#contract-verification-store-and-codebase-gates). |
| Sealed tables hold JSON strings inside the rule 5 layout ([layout](../../../R/snapshot-hash-sql.R#L3-L32)). Validation parses engine error text ([parsing](../../../R/snapshot-hash-sql.R#L47-L73)). Fact provenance is built per row in R ([provenance](../../../R/availability-facts.R#L1778-L1809)). | No correctness defect shown. These block dependency removal, and the per-row loop conflicts with the ingest coding style. | [Snapshot identity](../contracts.md#contract-snapshot-identity-and-verification). |

One precedent matters for Section 3.2. Snapshot rule 5 already delegates durable bytes to DuckDB's encoder behind a process-local check against literal pins, and drift refuses with a classed condition ([contract](../contracts.md#L1146-L1149)).

## 3. Decisions

### 3.1 Admission and construction · Q1

Seed v2 Section 3 is accepted with the precisions below. One internal constructor owns validation and construction. Every external entry calls it before any key, seed, factory, precompute, worker dispatch or reuse decision. The grid helpers call it at authoring, before they generate a label. Such a label is provisional. The effective record exists only at admission to an experiment, once the shared-binding rule below has run. Equality, duplicates, reuse and draws read effective records and never a label. Recovery calls the same constructor on values rebuilt from typed rows. Construction must be idempotent. Validation refuses and never coerces.

| Value | Rule |
| --- | --- |
| Strategy and feature roots | Named plain lists with unique nonblank keys after UTF-8 conversion, sorted by UTF-8 bytes (D1). The canonical empty root is `list()`. Omission equals empty. An explicit NULL root refuses, which is today's public behavior ([entry check](../../../R/backtest.R#L126-L131)). That holds at run entry and is retained there. The route-specific sort in grid normalization goes away. |
| Inside a field | Keep list against vector, length, order, names present or absent, partial names and empty slots. Distinguish absent, NULL, typed missing and typed empty. Keep repeated nonempty names in their original positions and never merge, rename or reorder them (D14). Refuse missing names, a question D14 keeps apart from the missing factor level in D13. |
| Depth and size | A list's depth is its count of list ancestors. The root is zero. Accept through 16 (D4). Starting bounds are 65,536 nodes and 16,777,216 atomic elements per record. Admission and the reader use the same numbers. |
| Atomic data | Freshly allocated logical, integer, double or character vectors. Preserve type and double bits including both zeros (D2). Write every missing double as the one canonical `NA_real_`. Refuse NaN and infinities. |
| Text, names and levels | Convert declared Latin-1 and UTF-8 to UTF-8. Accept ASCII in any locale. Accept other unmarked text only as valid UTF-8 under a UTF-8 locale. Refuse bytes-marked, invalid or ambiguous text. No case or composition folding. |
| Temporal | `Date` in whole days. `POSIXct` in whole seconds with `tzone` exactly `"UTC"`. Preserve integer or double backing (D12), typed missing and zero sign. Class first, then `tzone`, names last. Any other time zone, a missing zone and `POSIXlt` refuse with the correction. |
| Factors | Codes in range or missing. Unique character levels in order including unused ones. One level may be the missing label (D13). A missing code stays distinct from a code that selects that level, including both in one vector. Class exactly `factor`. |
| Everything else | Refuse ordered factors, arrays, matrices, data frames, functions, environments, connections, pointers, S4 objects, other classes and any further attribute. Never dispatch a method from a stored class. |

**Refusal boundary.** Every refusal fires before execution, dispatch or any write. It carries a class, the field path and a correction. Where a name repeats among its siblings, the path step is the ordinal position (D14). The rectangular frame keeps its stricter unclassed column rule ([contract](../contracts.md#contract-promotion-candidate-evidence), [check](../../../R/param-grid.R#L339-L353)).

**Shared scalar bindings (D5).** The strategy record is never stripped, since user code reads it. A ledgr-owned consumer that needs a scalar strips its own copy, and its own identity binds the unnamed value. In the feature record, a length-one atomic field consumed only by ledgr-owned constructor arguments is stored and fingerprinted unnamed. A field that any consumer forwards to research code stays intact. So does a field no declaration references. The declaration table already names each consumer ([resolution](../../../R/feature-parameters.R#L138-L177)). Generated labels are built at grid construction ([labels](../../../R/param-grid.R#L139-L149)), before an experiment identifies the scalar consumers. They are provisional authoring labels over the constructed, unstripped value. They name rows for selection and display. They supply no evidence for equality, duplicates, reuse or draw derivation. Effective identity is the fingerprint pair computed at admission to an experiment, after this rule has run. Two rows that differ only by an incidental name keep distinct labels and are still duplicates at sweep admission.

**Custom indicators.** Indicator `params` reach research code as an argument ([call](../../../R/features-engine.R#L217-L221)). Construct them once in `ledgr_indicator()`, deliver the constructed value and fingerprint that value. Names stay (D5). Top-level keys follow the root rule under D9. They must be unique and nonblank, and they are sorted by UTF-8 bytes before delivery and fingerprinting. The window function and the series function receive the same sorted record. Order and names inside each value stay. Teach access by name, since `params[[1]]` can change its answer. By code reading, today's constructor checks only that names are present and nonblank ([check](../../../R/indicator.R#L125-L130)), so a repeated key becomes a new refusal.

**Direct captures.** A function reads a capture from its environment, so ledgr cannot deliver a constructed value without rewriting closures. It will not rewrite them. Fingerprint the constructed form. Accept a captured data value only when construction changes nothing the function can read through ordinary value access, meaning type, length, number bits, missingness, text bytes, names, class, levels and time zone. Otherwise refuse at admission, name the capture and point to `params`. Attribute storage order and encoding marks on identical bytes stay outside that test. A variant that inspects them is an artificial counterexample under the [product relevance rule](../rfc_cycle.md#briefs). Function and language captures keep today's static signature ([signature](../../../R/determinism.R#L52-L61)). The constructor-owned data hash route stays ([override](../../../R/indicator.R#L313-L328)). The capture boundary does not widen. A data frame or matrix captured directly refuses in v0.3.0 (D10). The refusal names the capture and shows how to pass small static settings as supported values through `params`. Time-dependent research data needs a causal input path, which a capture is not. The constructor-owned route keeps its distinct identity. No second value domain and no broader closure inspection follow from this. Revisit only for a concrete use under [H139](../horizon.md#h139).

**Comparison.** Compare constructed values with an independent bit-exact comparator over type, shape, ordered attributes, missing tags and values. Fingerprint equality and comparator equality must agree on generated values in both directions. Names compare by position, so repeated names need no special case (D14). A missing code and a code selecting a missing level differ in the codes themselves (D13).

### 3.2 Private writer · Q2

**Decision.** Use base R serialization, XDR version 2, hashed with SHA-256 after the 14-byte header. Call `digest(x, algo = "sha256", serialize = TRUE, serializeVersion = 2L, skip = "auto")` on ledgr-defined envelopes of constructed, data-only values. Discard the bytes. Choose this one writer before the cut. No runtime selection.

Why this writer.

- **Failure direction.** PARAM-1 is a false-equality defect. A faithful serializer writes everything in the object, so a miss in construction produces a false difference and a refusal. A hand-written writer must prove its own injectivity, and a bug there reproduces the PARAM-1 class.
- **Evidence.** [Spike 4](../../../dev/spikes/native_reuse/README.md) recovered ten records and fingerprints in both directions on R 4.6.0 and 4.6.1. The [prior-art probe](../../../dev/spikes/parameter_identity/prior_art.md#what-ran) matched the digest to a direct hash of the body. It narrates equal bodies on seven R versions.
- **Cost already paid.** D8 requires fixed construction whichever writer is used.
- **Precedent.** The rule 5 engine check is the same pattern for a delegated encoder.

Conditions that make it durable.

1. **Pinned bytes are normative.** The encoding contract names the envelope, the construction and the XDR version 2 body. Checked-in literals define the bytes. If R ever diverges, the producer changes and the identity does not.
2. **Engine check.** Before first identity use in a process, compute a small pinned set and compare. Drift refuses with a classed condition, following the rule 5 precedent. Fingerprints feed candidate seeds, so silent drift would move draws in a new sweep with no stored value to contradict it. This check exists for that case.
3. **Envelope.** A fixed unnamed list of domain string, integer version and schema-ordered fields. Fixed arity per version. An inapplicable field is an explicit NULL, never an omission. Ledgr-owned unordered mappings sort by UTF-8 bytes. User values keep their constructed order. The parameter record envelope carries its role.
4. **One hash rule.** SHA-256 over those body bytes for every identity that moves. The four idioms in Section 2 retire as their callers move.
5. **Interface check.** One test ties the `digest` call to base `serialize()` output minus the header, hashed raw.

**Hazards the qualification must cover.** These come from my knowledge of R and were not executed here. Object header state that `identical()` ignores can enter a serialized stream, for example on a vector grown by assignment. A missing double can carry more than one bit pattern. Encoding marks and attribute order are written. `as.integer()`, `as.numeric()` and `enc2utf8()` can return their argument unchanged, so none of them is a construction. The [prototype](../../../dev/spikes/native_reuse/projection.R#L28-L34) passes plain leaves through and predates D8.

**Rejected as the production writer.** The [explicit typed writer](../../../dev/spikes/parameter_identity/encoding.R#L3-L32) qualified in Spike 1 and stays the fallback. It needs a decoder to prove injectivity that the release would otherwise not carry. It has no timestamp support yet ([limits](../../../dev/spikes/parameter_identity/README.md#L35-L39)). Every future class would need grammar as well as construction. Its real advantage is bytes independent of R, and no consumer needs that today. Switch to it only if a qualified build yields different bytes for one construction that cannot be fixed, if R changes the version 2 body for an admitted type, or if a non-R producer becomes a requirement. A switch is a versioned format break.

### 3.3 Identity layers and comparison

Keep the [existing layers](../contracts.md#contract-execution-identity) and the [configuration projection](../../../R/config-hash.R#L5-L63) as seed v2 Section 4 states them. Additions follow.

- **Bind once.** Each parameter record appears in a projection as its fingerprint only. The value, text and hash triple becomes value and fingerprint.
- **Repair below the parent.** Indicator and capture fingerprints change in the first cut. A parent hash cannot recover meaning lost in a component.
- **Compute once.** Fingerprints and seeds are computed at admission in the parent process. Workers receive them and never re-derive identity from transported values.
- **Repeat check.** On an explicit or derived ID, verify identity, source, strategy and metric context before returning or mutating. Keep the [existing refusals](../../../R/run-registration.R#L81-L118).
- **Named difference.** On a parameter mismatch, compare the stored typed record with the constructed invocation. Report differing field paths and the kind of distinction, such as order, type, names, zero sign, storage type or class. Where a name repeats among its siblings, the path step is the ordinal position (D14). Print no values. Name other components only where a separate recorded hash already exists. No new hash hierarchy.
- **Promotion.** Before the fold starts, the promoted run's admitted record fingerprints must equal the candidate's recorded ones. Otherwise refuse. The audit compares typed evidence and stays exact and ordered except for timestamp. Conflict, failed-write and no-backfill rules stay. A valid missing value in the selected evidence is no write failure. This repairs the audit defect in Section 2. It belongs to cut 1 and is tracked with [PARAM-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#param-1). The first audit of a walk-forward candidate records a missing selected train or test metric as a typed missing value, with the selection source, the source fold and both parameter records. It reads back as NA and is never dropped or replaced by a finite value. An equal repeat finds that audit, compares a missing metric as equal to itself and returns. Replacing the parameter text alone would not repair this, because the metric sits in the nested provenance record that the same encoder rejects. The [warning and no-backfill rules](../contracts.md#contract-promotion-commit) keep governing a genuine write failure.
- **State and schedules.** Compare [typed state declarations](../../../R/strategy-state.R#L94-L126) directly. No per-pulse serialization. Schedule resolution is a ledgr-owned scalar use under D5.

### 3.4 Parameter relation · Q3

**Amended by [Amendment 1](#13-portable-walk-forward-grids) for session grid ownership.** **Decision.** One relation holds every persisted parameter record. Its logical shape follows the [Spike 4 prototype](../../../dev/spikes/native_reuse/projection.R#L49-L96). Physical names belong to the cut.

- **Key.** Qualified owner, role and node ordinal. Owners are a run, a sweep candidate qualified by its sweep, a promotion selection with its listed alternatives, and an indicator definition under its run or sweep parent. A walk-forward selection adds no owner. Extraction takes both records from the linked test run ([read](../../../R/walk-forward-inspection.R#L296-L297)), so they belong to that run. Never key on a label alone.
- **Node.** Parent ordinal, child position, kind from a closed set, temporal backing, length, names-present flag, ordered labels, one typed homogeneous LIST payload and factor levels. Labels are stored by position and may repeat below the root (D14). Levels keep their order, unused entries and a missing label where present (D13). Temporal backing is integer or double as admitted (D12). Empty lists, empty vectors and NULL each have a row.
- **Fingerprint.** Stored on the owning record, where identity checks read it without touching nodes.
- **Selective read.** A query by owner and role returns only that record. Read and bound the declared counts before any payload is materialized.

Structural checks, all before reconstruction.

1. Exactly one root per owner and role. Ordinals are contiguous from one.
2. Every parent ordinal is lower than its node's ordinal. That excludes cycles and orphans without a graph walk.
3. Child positions are contiguous. Only list nodes have children. Depth and both bounds hold.
4. Exactly the payload column for the kind is present. Its length equals the declared length. Labels exist exactly when the flag says so.
5. Factor codes are missing or lie within the levels. Levels are unique, counting a missing label once. Temporal values are whole. Doubles are finite or missing.
6. Root keys are unique, nonblank and already in canonical order, for indicator `params` as for the two argument records (D9). A repeated label below the root is legal (D14).

**Failure behavior.** Any failed check is a classed refusal. Nothing partial is returned, and reads never repair or write. After the checks pass, rebuild through the constructor, recompute the fingerprint and compare it with the owner's stored value and with the owner's own identity binding. A matching digest alone proves neither completeness nor trust.

**Evidence and limits.** The prototype preserved every exercised value through research tables on one host, including dates, UTC times, factors with unused levels, signed zero, missing values, empties and NULL. It did not cover the product store, bulk writes, hostile rows or non-ASCII labels ([limits](../../../dev/spikes/native_reuse/README.md#L62-L68)). The [follow-up probe](../../../dev/spikes/native_reuse/probe_decisions.R) carried five further cases through an in-memory table on Windows R 4.6.1 with matching values and prototype fingerprints. They were a vector and a list with repeated names, a missing factor code, a missing level label, and both in one vector. That is research-projection evidence only. D13 requires integrated persistence evidence, which obligations 6 and 13 in Section 7 now carry. Build rows in bulk per sweep. Spike 2 measured the per-field alternative at 4.988 ms against 0.197 ms for eight candidates ([costs](../../../dev/spikes/native_persistence/README.md#L32-L41)). The layout freezes only after the probe in Section 7.

### 3.5 Draws, duplicates and replay · Q4

**Candidate seed rule 1.** The envelope follows condition 3 of Section 3.2 and has eight slots at fixed arity. In order they are the domain string `ledgr.candidate_seed`, the integer rule version 1, the scope string `sweep` or `walk_forward`, the normalized integer master seed, the positive integer fold sequence, the role string `train` or `test`, the strategy record fingerprint and the feature record fingerprint, each fingerprint a 32-byte raw vector. An ordinary sweep has no fold and no role, so its fifth and sixth slots are explicit NULLs and are never dropped. Pin examples only against this layout. Read the first four SHA-256 bytes big-endian as an unsigned value held in a double. The seed is that value modulo 2147483647, plus one, so it lies between 1 and 2147483647. The reduction is many-to-one. The unsigned values 0, 2147483647 and 4294967294 all give seed 1, which the [Stage 8 review](rfc_native_representation_v0_2_3_final_review.md#independent-observations) confirmed in R. A changed coordinate therefore always changes the envelope and need not change the seed. Labels, row position, authoring route, code, cost, risk and snapshot stay out (D6). One function owns the rule for both scopes, including the walk-forward override path ([override](../../../R/sweep.R#L1295-L1298)). Unseeded stays unseeded. The arithmetic is untested and replaces [today's derivation](../../../R/rng.R#L21-L31).

The mapping is complete with four bindings.

1. **Input versions.** Each fingerprint carries its own domain and version, so the rule binds its inputs' formats.
2. **Markers.** Both scopes record a candidate-seed rule marker and a pulse-seed rule marker under distinct names. Today's `seed_contract` means the pulse rule on sweeps and the derivation on walk-forward ([validation](../../../R/rng.R#L106-L141)). That overload retires.
3. **Gates.** One new rule constant, named to match the store gate, recorded on sweep parents, candidate provenance, sessions and promotion evidence.
4. **Promotion.** Recompute the seed from the restored records, recorded master seed and coordinates. Refuse a mismatch as damaged evidence. Then pass the recorded execution seed to the promoted run unchanged. That replays the exact execution seed and holds for every seeded promotion. Promotion already passes it this way ([call](../../../R/sweep.R#L840-L866)), and the [Stage 8 verification](rfc_native_representation_v0_2_3_final_review_v3.md#reproduction-and-limits) saw the same seed before and after in both promotions. Equality of draws is a separate claim. It holds only on the same pulse calendar, where each position gets the same pulse seed. A walk-forward candidate promoted from a four-bar test window into a twelve-bar run keeps its execution seed and need not repeat its draws, which the [pulse contract](../contracts.md#contract-strategy-reproducibility) expects.

[Pulse rule 2](../contracts.md#contract-strategy-reproducibility) does not change, in the contract or in [code](../../../R/rng.R#L33-L45).

**Duplicates.** Group candidates by fingerprint pair after D1 and D5. Confirm equality on the values. Refuse duplicates before evaluation or any write, naming both rows. A fingerprint match with unequal values is an internal error. This applies to walk-forward, where it removes the write failure in Section 2. Two candidates that share a strategy record and differ in the feature record are distinct pairs and stay admissible. Distinct candidates may share a seed, since a seed is never a key.

**Grid identity.** The walk-forward grid identity becomes the byte-sorted set of fingerprint pairs. Row order and labels stay outside it, as today.

**Previous selection.** This repairs the defect in Section 2. It belongs to cut 1 and to [PARAM-1](../ledgr_v0_2_3_spec_packet/macro_plan.md#param-1), which already records the case. The [fold lifecycle rule](../contracts.md#contract-execution-walk-forward-folds) promises that a fallback fold runs the parameters most recently selected in training, and that means the complete effective pair. The session carries both fingerprints of the last training selection from fold to fold. A fallback fold locates the one current-fold train row with that pair and runs that row's two records on the current fold's test calendar with the current fold's `test` seed. The duplicate rule makes the row unique, so a second match is an internal error. No match fails the fold as it does today ([fallback](../../../R/walk-forward.R#L685-L695)). The existing rules stay. The fold names its source and source fold, its train metric reads NA while the stored score row is unchanged, and a fold with no earlier training selection runs no test window. Fingerprints and duplicate refusal alone would not repair this, because the fallback would still match on one record.

### 3.6 Experiment records and results

**Amended by [Amendment 1](#13-portable-walk-forward-grids) for additional session evidence.** The seed v2 Section 6 table is accepted as the list of evidence to preserve. No layout is accepted. The [audit](../../../dev/audit/ws11a/json/README.md) exercised current paths only, and no replacement has run. Each seam needs a probe before its layout freezes. Three points bind now.

- Reconciliation becomes six typed numbers and a basis at the diagnostic sequence. The per-pulse text writer goes, which satisfies [macro rule 14](../ledgr_v0_2_3_spec_packet/macro_plan.md#1-planning-rules).
- Completion is stored once per evaluation, keyed by session, fold, role and candidate. Today it repeats per metric ([schema](../../../R/db-schema-current.R#L214-L229)).
- The store gate becomes uniquely keyed typed bindings that enumerate constants explicitly. `ledgr_store_rebuild_required` stays.

The [inspection RFC](README.md#inspection-reporting-api) owns reader names and presentation. D15 settles the parameter records ahead of that RFC. Wherever a public result exposed them as text, the first repair exposes `params` and `feature_params` as lists, or as list-columns in tables. D15 reaches only records a public result genuinely exposes. The run listing drops `config_json` and `strategy_params_json` before it returns ([listing](../../../R/run-store.R#L903-L904)), so it is not such a surface. Agree replacements for `config_json` and `completion_json` before removing them.

### 3.7 Snapshot and dependency removal

Seed v2 Section 7 is accepted as direction. Sealed tables get typed columns for what ledgr interprets. No nested value relation enters a sealed table. Market data is hashed in SQL and never through the R parameter writer. A successor to rule 5 changes every snapshot root and keeps the engine pin check. Validation outcomes become typed results from bounded SQL work. Removed structured input columns refuse explicitly. A ledgr rebuild does not imply rebuilding an independent provider lake.

**Provider provenance (D11).** Interpreted evidence gets typed fields. Metadata shared by many facts is stored once at snapshot scope or at dataset or fact-family scope. Each fact keeps its links to observation-specific source, knowledge and revisions. A provider may attach optional verbatim source text, which ledgr hashes as evidence and gives no semantics. No arbitrary nested payload sits on an individual fact and no ledgr structure is encoded as text. Removed inputs refuse explicitly. A change in provenance must still change snapshot identity. The schema freezes only after a probe of the maintained adapters and representative Sharadar inputs.

### 3.8 Release boundaries · Q5

| Cut | Contains (see [Amendment 1](#13-portable-walk-forward-grids) for cut 2) | Format effect |
| --- | --- | --- |
| 1 · Identity and promotion | Constructor at every entry. Writer, pins and engine check. Fingerprints for both records, indicators and captures. Relation for runs, candidates, promotion selections and indicator parameters. Seed rule, duplicates, grid identity, the previous-selection pair, generated labels and bundle suffixes. Walk-forward extraction from the linked test run's typed records. Precompute admission and verification. Named-difference refusal. The walk-forward selection evidence in a promotion audit, typed, with a missing selected metric preserved. Parameter records exposed as `params` and `feature_params` lists or list-columns wherever a public result exposed them as text (D15). | Experiment stores rebuild. Snapshot roots unchanged. Closes PARAM-1. |
| 2 · Records and results | Completion, diagnostics, sweep and walk-forward records, promotion records, remaining identity projections, typed store bindings, redundant copies. | Experiment stores rebuild again. Config-derived identities change a second time. |
| 3 · Snapshot and removal | Typed sealed fields, provider provenance under D11, rule 5 successor, external inputs, typed validation outcomes, dependency record, removal of `yyjsonr`. | Snapshot roots change. The production lake rebuild stays after freeze. |

**The test for cut 1.** After it, no admitted parameter, indicator parameter or capture value passes through `canonical_json()` on any path that feeds identity, storage, recovery or seeds. Remaining JSON projections bind fingerprints and carry no such value. That moves run parameters, the config's embedded copies, candidate parameters, the parameter fields of `grid_json`, the parameters embedded in the three promotion records ([records](../../../R/promotion-context.R#L176-L244)) and the records that walk-forward extraction takes from the linked test run's config ([read](../../../R/walk-forward-inspection.R#L296-L297)). One carrier of no parameter value moves with them. Walk-forward extraction puts the selected train and test metric values, the selection source and the source fold in candidate provenance ([provenance](../../../R/walk-forward-inspection.R#L250-L262)), and the audit writes that record through the same encoder ([record](../../../R/promotion-context.R#L260-L262)). Cut 1 records this selection evidence in the audit as typed values with a missing metric preserved. Its layout belongs to the cut. Every other promotion and provenance field still moves in cut 2.

Identity values change in cut 1 and again in cut 2. That is accepted, because cut 2 replaces text fields the config projection still embeds. Each cut bumps its versions once and stays release-ready. Section 8 maps both identity bumps and the walk-forward schema versions. Probe snapshot risk alongside cut 1 (D7). `tickets.yml` alone sequences the work.

## 4. Rejected alternatives

| Alternative | Reason |
| --- | --- |
| Typed JSON for identity | [Spike 3](../../../dev/spikes/canonical_bytes/README.md) found no advantage. Number text stays delegated to one formatter version ([contract](../contracts.md#L2192-L2195)). It keeps the dependency and still needs ledgr's type and order rules. |
| Explicit writer as production writer | Section 3.2. Kept as the fallback with named triggers. |
| Whole serialized objects as stored columns | Opaque to SQL, and deserialization would precede value checks ([probe](../../../dev/spikes/parameter_identity/prior_art.md#L66-L69)). The roadmap excludes opaque blobs. |
| Hand-stripping stream headers, version 3 streams | Version 3 changed bytes on one host. Use the supported interface and pin version 2. |
| `rlang` hash, DuckDB `hash()`, VARIANT, Parquet for factors | Merged zero signs, unstable across releases, reordered keys and lost factor metadata, in that order ([prior art](../../../dev/spikes/parameter_identity/prior_art.md#L16-L25)). |
| Sorting only the hash input (v1 reading) | A strategy can read order and attributes, so identity would diverge from execution. D8 forbids it. |
| Pass-through of plain leaves | Equal values can differ in bytes. D8 requires evidence per construction that nobody has. |
| Two-level nesting, no factors, normalized zero (response) | Superseded by D2, D3 and D4. |
| Label as a draw coordinate | Superseded by D6. Replicates are [H138](../horizon.md#h138). |
| Rewriting closures to deliver constructed captures | Arbitrary environment surgery for a case a refusal handles. |
| New caches, interning or per-component hash hierarchy | One config hash per run and none per sweep on the measured workloads ([cost](../../../dev/spikes/canonical_bytes/cost.md#L20-L30)). No measured repeated work. |
| An identity speed gate | About half a millisecond per run, debug on, partial coverage. Measure once on integrated workloads. |
| Binding Sections 6 and 7 as layouts now | No replacement has executed. They bind as preservation requirements. |
| Promising a single rebuild | Cuts 1 and 2 both change experiment-store formats. |
| Declared order for indicator `params` (Choice 1 B) | D9 took A. One sort rule then covers all three named records. B would bind argument order into indicator identity. |
| Admitting captured data frames and matrices (Choice 2 B) | D10 refuses them in v0.3.0. Admission would create a second value domain for classes D3 deferred. Parked under [H139](../horizon.md#h139). |
| Nested native values on a sealed fact (Choice 3 B) | D11 excludes arbitrary nested payloads on individual facts. It would put a value relation inside sealed tables. |
| Refusing a missing factor level label (original seed v2 and the first synthesis) | Reversed by D13. `factor(x, exclude = NULL)` builds such a factor, and the probe cases survived the research projection. |
| Refusing repeated nonempty names inside a value (original seed v2 and the first synthesis) | Reversed by D14. The probe cases survived the research projection. Unique keys stay required at the roots. |
| Matching a fallback on the strategy record alone | Today's behavior. It ran another candidate's feature settings by grid order under one session identity. |
| Refusing candidates that share a strategy record | They are distinct effective pairs and a legitimate grid. Only equal pairs are duplicates. |
| A generated label as evidence of equality or as a draw input | Labels exist before an experiment identifies the scalar consumers. D6 already keeps them out of draws. |
| Reading `ctx$pulse_seed` as the proof of replay | It shows the seed and not the draws. The proof needs an actual draw. |
| Asserting that every coordinate moves the seed | The reduction is many-to-one. Distinctness is proved on envelopes and seed differences only on pinned witnesses. |
| Dropping a missing selected metric from the audit, writing a finite value in its place or backfilling the audit on a repeat | The fold contract reports that metric as NA in candidate provenance, and the promotion contract forbids a backfill after a failed write. |
| Reading promotion replay as equal draws on any calendar | The pulse contract claims no equality between calendars of different length. Promotion replays the exact execution seed. |

## 5. Answers to seed v2 Section 9

| Question | Answer |
| --- | --- |
| Q1 · Construction and refusal boundary | Yes, with Section 3.1. Shared bindings strip only at the owned use. Generated labels are provisional, and effective identity forms at admission to an experiment. Captures are accepted only in constructed form and otherwise refuse. D9 sorts indicator keys and D10 refuses captured data frames and matrices. D12 to D14 fix temporal backing, missing level labels and repeated names. |
| Q2 · Writer and qualification | Base serialization version 2 through `digest` over ledgr envelopes. Durable with normative pinned bytes, a fail-closed engine check and the qualification matrix in Section 7. Explicit writer as fallback. |
| Q3 · Relation and bounds | Yes on the exercised domain. Missing level labels and repeated names are exercised on the research projection only. One relation with the six structural checks, two-phase bounded reads and classed refusals in Section 3.4. Layout freezes after a product-store probe. |
| Q4 · Candidate mapping | Complete with the eight envelope slots and the four bindings in Section 3.5 and with the session and candidate schema versions in Section 8. The arithmetic needs independent vectors before adoption, and its reduction is many-to-one. |
| Q5 · First repair and evidence | Cut 1 moves every carrier of an admitted value and exposes the records as lists (D15). It also carries the complete selected pair into a previous-selection fallback. Experiment-record and snapshot layouts need execution evidence first, including the provider probe under D11. Replicates and further classes are future work. |

## 6. Choices and their resolutions

The maintainer resolved every item below on 2026-12-22 as [D9–D15](rfc_native_representation_v0_2_3_maintainer_decisions.md#stage-7-resolutions). Each choice stays as it was put, with its options and my recommendation, and now carries its disposition. The decisions file governs if the wording here differs.

**Choice 1 · Top-level order of custom indicator `params`.** D1 names the strategy and feature records only. Indicator `params` are a third named record delivered to research code. Today identity ignores their top-level order while execution keeps it, so a positional read can differ under one fingerprint. The first synthesis read this from code. The follow-up probe then reproduced it on direct calls, where `params[[1]]` returned 50 against 10 under one fingerprint.

- **A · Sort keys as in D1.** One rule to teach. `params[[1]]` inside an indicator returns the first key in byte order. **Accepted as D9.** Keys must also be unique and nonblank, and the rule covers the window and the series function.
- **B · Preserve declared order and bind it.** Delivered values do not change. Rearranged arguments become a different indicator. **Not taken.**

I recommend A.

**Choice 2 · Captured data frames and matrices in custom indicators.** Today a captured data frame is fingerprinted as its column list ([payload](../../../R/determinism.R#L92-L96)), which collides with a plain list. The follow-up probe reproduced the collision on direct calls, where a function testing `is.data.frame()` returned 1 against 0 under one fingerprint. What bytes a captured matrix produces is still not established. D3 defers both classes for parameters. A lookup table captured by an indicator is a plausible advanced use.

- **A · Refuse in v0.3.0.** The correction is plain vectors through `params` or ledgr's CSV constructor. Widen under [H139](../horizon.md#h139). **Accepted as D10.** The refusal names the capture. Small static settings go through `params` as supported values, and time-dependent research data needs a causal input path. Constructor-owned data identities stay distinct.
- **B · Admit for captures only.** Needs dimension, name and row-order rules for a class D3 deferred. **Not taken.**

I recommend A. It removes an input that works live today and belongs in NEWS.

**Choice 3 · What a provider may attach to a sealed fact.** Today a provider supplies a nested list or JSON text. D11 decides the product rule now. The schema still waits for a probe of the maintained adapters and representative Sharadar inputs.

- **A · Typed interpreted fields plus one optional verbatim text.** Ledgr stores and hashes the text as bytes and never claims to have validated it. **Accepted and refined by D11.** Shared metadata is kept once at snapshot scope or at dataset or fact-family scope, with links to observation-specific source, knowledge and revisions preserved. No ledgr structure is encoded as text. Removed inputs refuse explicitly, and identity stays sensitive to provenance changes.
- **B · Nested native values.** Needs a value relation inside sealed tables. **Not taken.**

I recommend A. It removes the nested list input.

**Readings, now ruled.** The first synthesis decided these without a maintainer ruling. D12 to D15 rule on each.

- Temporal backing type is preserved, since `typeof()` can observe it and D2 and D3 keep such distinctions. **Confirmed by D12** for Date and UTC POSIXct through comparison, identity and recovery.
- A factor with a missing level label refuses as not ordinary. **Reversed by D13.** An ordinary factor may carry a missing level label. A missing code stays separate from a code selecting that level, including both in one vector, and unused levels keep their order. Integrated persistence evidence is required.
- Repeated nonempty names inside a value refuse. **Reversed by D14.** Repeated names inside vector and list values are preserved in their original positions and indexed by ordinal where a name is ambiguous. Unique keys stay required at the roots under D1 and D9.
- Where a public result embedded parameter text, cut 1 returns `params` and `feature_params` as lists, matching the reopened sweep ([reader](../../../R/sweep-persistence.R#L568-L569)). Other names wait for the inspection RFC. **Confirmed and widened by D15** to every place that exposed these records as text, with list-columns in tables.

## 7. Proof obligations

**Proof additions for session grids in [Amendment 1](#13-portable-walk-forward-grids).** **Cut 1, required to close PARAM-1.**

1. **Routes.** Direct, frame, strategy, crossed, named and baseline routes yield the same constructed value and fingerprints for equal input. Every refusal precedes execution and names its path.
2. **Writer qualification.** Equivalent constructions converge. Cover a materialized sequence, a grown vector, permuted attribute order, Latin-1, marked and unmarked UTF-8 text, and a missing value from arithmetic. Every accepted distinction diverges. Cover order, names present against empty, NULL against empty against absent, typed missing, zero sign, list against vector, integer against double, levels, class and backing, repeated names in either order, and a missing code against a code selecting a missing level (D13, D14). Cover the R floor and release on Linux and Windows, under a UTF-8 and a C locale. The full [CI matrix](../../../.github/workflows/R-CMD-check.yaml#L99) supplies release on both platforms and the floor on Linux only. The floor on Windows and the pass under a C locale are extra qualification outside CI, since the workflow has no such job. Run them once per writer version and record the results with the pins.
3. **Pins.** Hand-assembled expected bodies for a small set covering each kind and the envelope. Hash literals for larger cases, recorded on two builds. Include a sweep seed envelope with its two NULL slots and a walk-forward one. A planted drift trips the engine check.
4. **Both directions of equality.** Explicit and derived IDs. A conflict refuses before mutation. An equal repeat returns. The scalar controls still separate.
5. **Indicators and captures.** Same-ID indicators differing in order inside a value or in container get distinct fingerprints. Indicators differing only in top-level key order get one fingerprint, and the window and series functions receive the same sorted record (D9). A repeated top-level key refuses. A stale precompute refuses. A capture outside constructed form refuses. A captured data frame or matrix refuses and names the capture (D10).
6. **Saved path.** Live, save, copy, verify, reopen, select, promote. Check each record at its own consumer. The strategy function receives only the strategy record ([call](../../../R/fold-loop.R#L444)), so compare that record with what it received. Compare the feature record with the effective record and with the arguments its ledgr-owned constructors resolved ([resolution](../../../R/feature-parameters.R#L181-L188)), including the D5 strip at the owned use. Indicator `params` are checked at delivery under obligation 5 ([delivery](../../../R/features-engine.R#L216-L222)). Compare full fills and equity. Include classes, a nested list, both zero signs and a named scalar window. Include integer and double temporal backing (D12), a factor holding a missing code and a missing level together with an unused level (D13), and repeated names in a vector and in a list (D14). The public `params` list equals the record the strategy received, and the public `feature_params` list equals the effective feature record (D15). Include a walk-forward selection extracted from its linked test run. Promote a trained selection whose selected test metric is missing. The first promotion raises no `ledgr_promotion_context_write_failed`. Its audit reads back through `ledgr_promotion_context()` with that metric NA, the selection source, the source fold and both parameter records. The promoted run carries the candidate's recorded execution seed. Equal draws are asserted only where the promoted run has the candidate's pulse calendar, so a four-bar test window promoted into a twelve-bar run is held to its seed alone. An exact repeat returns the same run and leaves the first audit row unchanged. A planted failure of the audit write still warns, returns the committed run and is never backfilled by a repeat.
7. **Draws.** Three separate checks. Independent vectors pin the arithmetic, including the unsigned values 0, 2147483647 and 4294967294 that all reduce to seed 1. Envelope checks show that label, row and route leave the envelope unchanged and that each coordinate yields a distinct envelope. A seed difference is asserted only on pinned witnesses, since distinct envelopes may share a seed. Stochastic replay uses a strategy that makes an actual draw and trades on it, with one and several workers and through save, reopen and promotion on the same calendar. Reading `ctx$pulse_seed` alone does not prove replay. Walk-forward train and test windows run on their own calendars.
8. **Duplicates.** Refused before execution in sweeps and walk-forward, with no run row left behind. Two candidates that share a strategy record and differ in the feature record are admitted.
9. **Recovery.** DONE, INCOMPLETE, finalization-only repair and restart from pulse one hold ([contract](../contracts.md#contract-persistence-completion-evidence)).
10. **Damaged evidence.** One planted fault per structural check, plus a fingerprint mismatch. Each refuses with nothing returned or written.
11. **Carrier test.** The Section 3.8 test holds by search and by trace.
12. **Unchanged economics.** Plain scalar runs at a fixed execution seed keep fills and equity across the cut.
13. **Layout probe.** Before the relation freezes, run it in the product store with bulk writes at 1,000 candidates, non-ASCII labels and levels, repeated labels, a missing level label, missing values inside each payload type, depth 16 and 17, and a copied file.
14. **Previous selection.** Two candidates share a strategy record and differ in a feature setting, in a session where a fold selects in training and a later fold falls back. In both grid orders the fallback runs the selected pair. The session ID, the run selection, fills and equity agree across the two orders. The candidate values recovered from the linked test run equal the selected pair. A seeded session shows the fallback using its own fold's test seed and calendar. Source, source fold and the NA train metric read as contracted. Both candidates are admitted, and a fallback with no matching train row still fails the fold. Promote the fallback fold's candidate under a fresh run ID. Its first audit reads back with the train metric NA, the source `previous`, the source fold and the selected pair. The promoted run carries the candidate's recorded execution seed, and an exact repeat returns.

The suite runs with debug on, and `tools/debug-comparison.R` compares debug off against on, as AGENTS.md requires.

**Cut 2.** Restoration parity against current readers for every audited field. Corruption refusals. Selective against full answers. Read-only access. One debug-off measurement of setup, 1,000-candidate save and reopen, publication without the per-pulse writer, repeated point reads, memory and file size, under [macro rules 13 and 14](../ledgr_v0_2_3_spec_packet/macro_plan.md#1-planning-rules).

**Cut 3.** Seal, verification, moved-file and invalid-data parity. Engine pins for the new rule. An unchanged root under experiment writes. Before the sealed schema freezes, probe the maintained adapters and representative Sharadar inputs (D11). A provenance change moves the root, shared metadata is stored once with its links intact, and removed inputs refuse. The [dependency inventory](../../../dev/spikes/canonical_bytes/dependencies.md) cleared, including the [dependency record](../../../R/strategy-provenance.R#L59-L74) and the [import](../../../DESCRIPTION#L29).

## 8. Contracts and versions to amend

| Text or constant | Change (see [Amendment 1](#13-portable-walk-forward-grids) for session grids) | Cut |
| --- | --- | --- |
| [Durable canonical bytes](../contracts.md#contract-json-durable-bytes) | Add the identity encoding contract in cut 1. Retire the JSON section and `ledgr_canonical_json_rule_version` when the last caller moves. | 1, 3 |
| [NULL and NA concession](../contracts.md#L2771-L2773) | Remove. | 1 |
| [Rectangular grids](../contracts.md#L971-L979) | Column order is not identity. Duplicates are defined on effective values. | 1 |
| [Candidate evidence and promotion](../contracts.md#L989-L1043) | Seed markers, provenance v3 to v4, reproduction key v3 to v4, promotion v4 to v5, audit over typed evidence. State that a valid missing selected metric is recorded in the audit and is no write failure. The warning and no-backfill rules do not change. | 1 |
| [Execution identity](../contracts.md#contract-execution-identity) | Identity rule 7 to 8 in cut 1, where parameter records bind by fingerprint. Rule 8 to 9 in cut 2, where the remaining text fields leave the configuration projection. | 1, 2 |
| [Seed markers](../contracts.md#L2650-L2664) | Candidate seed rule 1 for both scopes, recorded beside the pulse-seed marker under distinct names. `ledgr_walk_forward_seed_contract` retires. The sentence that sweep seeds are unchanged is superseded. Pulse rule 2 and its constant stay. | 1 |
| Walk-forward [session](../../../R/walk-forward-folds.R#L1) and [candidate](../../../R/walk-forward-identity.R#L1) schema versions, bound separately by the [session writer](../../../R/walk-forward.R#L1104-L1111) and [reader](../../../R/walk-forward-inspection.R#L468-L491) | Session v2 to v3 and candidate v3 to v4 in cut 1, for the grid identity, the fingerprint pair, the seed rule and its markers. Each bumps again in cut 2 where its records or remaining projection move. Both constants sit in the store fingerprint by name ([pattern](../../../R/store-gate.R#L3-L5)). The inline grid projection version follows the grid identity ([literal](../../../R/walk-forward-identity.R#L186)). | 1, 2 |
| [Walk-forward fold lifecycle](../contracts.md#L468-L485) | Wording only. The parameters a fallback fold reuses are the complete strategy and feature pair. The rule itself does not change. | 1 |
| [Engine IDs readable by a strategy](../contracts.md#contract-context-pulse-data) | Unchanged rule. Bundle IDs change and are disclosed. | 1 |
| [Current store format](../contracts.md#contract-persistence-current-format) | Schema 132 bumps in every cut. Saved sweep 8 bumps in cuts 1 and 2. | 1, 2, 3 |
| [Strategy provenance](../contracts.md#contract-strategy-provenance) | Parameter hash in cut 1. Component digest rule 1 to 2 when its writer moves. | 1, 2 |
| [Completion evidence](../contracts.md#L1981-L2000) and [selection status](../contracts.md#L1054-L1060) | Typed completion at evaluation scope. `completion_json` retires after the inspection RFC names its replacement. | 2 |
| [Diagnostic reads](../contracts.md#L3360-L3367) and the [per-pulse decision](rfc_per_pulse_durable_records_v0_2_3_synthesis.md#L65-L67) | Literal JSON bytes superseded for replaced fields only. Diagnostic codec 2 to 3. Values, types, order and `diagnostic_seq` stay. | 2 |
| [Store gates](../contracts.md#L4110-L4116) | Explicit typed bindings replace pattern discovery. | 2 |
| [Snapshot identity](../contracts.md#L1137-L1153) | Successor to rule 5. Engine check kept. | 3 |

New constants are the parameter value rule, the identity encoding rule and the candidate seed rule, each at 1. `ledgr_pulse_seed_rule_version` stays at 2.

## 9. Open questions promoted to spec cut

1. Enumerate every identity projection and every `canonical_json()` call that touches an admitted value, and assign each to a cut. The response counted 170 helper matches in 55 files, which I did not recount.
2. Closed by trace. Walk-forward extraction reads the [linked test run](../../../R/walk-forward-inspection.R#L193-L202), [decodes its config](../../../R/walk-forward-inspection.R#L507-L537) and [takes both records from it](../../../R/walk-forward-inspection.R#L294-L298). The owner is that run. Cut 1 covers the read, as Sections 3.4 and 3.8 state.
3. Establish whether any registered constructor forwards a feature parameter to research code. If none does, do not build that branch.
4. Closed by trace. Risk references resolve against the strategy record in a [run](../../../R/backtest-runner.R#L620) and in a [sweep](../../../R/sweep.R#L1762). That is a ledgr-owned scalar use of the strategy record under D5. [Quantity steps](../../../R/quantity-step.R#L29-L33) reject parameter references, so they read no record.
5. Confirm both size bounds after the layout probe.
6. Name the new public condition classes and document them, as the [gate](../contracts.md#contract-verification-store-and-codebase-gates) requires.
7. Fix the exact comparator for capture acceptance.
8. Decide whether `grid_json` is dropped or only stripped of parameters in cut 1, using the audit's edge cases.
9. Fix the provisional label format over the constructed authoring value and the bundle suffix format over the effective resolved arguments.
10. Decide whether DESCRIPTION needs a `digest` floor ([import](../../../DESCRIPTION#L25)), and where the engine check runs.
11. Fix the canonical key sort with non-ASCII test keys, for indicator `params` as well (D9).
12. Enumerate the public surfaces that genuinely expose a parameter record as text and move each to `params` and `feature_params` in cut 1 (D15). The run listing is not one, since it [drops its detail columns](../../../R/run-store.R#L903-L904) before returning. The rest of the inventory belongs to the cut.
13. Fix the path notation for an ordinal step and the wording of the capture refusal with its two corrections (D10, D14).
14. Settle how a NULL `feature` or `strategy` entry in a named candidate reads under the root rule. Today it reads as omission ([spec](../../../R/param-grid.R#L270-L273)). A refusal there would be new and would join the NEWS list.

## 10. Future obligations and horizon

**Accepted obligations, for the RFC pipeline.**

- **Identity bytes and the CRAN policy.** Before the first CRAN release, the [compatibility policy](../rfc_cycle.md#pre-cran-compatibility-policy) must state whether durable identity may keep resting on pinned R serialization bytes or must move to a ledgr-owned grammar. The trigger is the start of that policy work.
- **Inspection names.** The inspection RFC must name replacements for the public text columns before cut 2 removes them.
- **Snapshot proportionality.** If the cut 3 probe shows disproportionate cost, return to the maintainer before changing scope (D7).

**Speculative, horizon only.** [Replicates](../horizon.md#h138) and [additional value classes](../horizon.md#h139) are already recorded. H139 also holds captured data frames and matrices, to be revisited only for a concrete use (D10). Independent non-R verification of fingerprints and component-level difference reports would add to that list if a use appears. None of this is authorized.

## 11. Disclosures for NEWS

- For the second cut explain [exact training ties](#14-exact-ties-across-candidate-key-versions).
  A new candidate key can change a tied winner, the held-out trades and a
  later fallback even when each fixed candidate reproduces exactly.

- Affected hashes and generated IDs can change, including config hashes, derived run IDs, walk-forward session IDs, generated candidate labels and bundle feature IDs. See also [Amendment 1](#13-portable-walk-forward-grids) for the grid disclosure.
- The same master seed can give different draws and trades. Replay from a recorded execution seed on the same calendar is preserved.
- Top-level parameter fields arrive sorted by name, including custom indicator `params` in the window and series functions (D9). Positional reads at top level can change.
- A length-one feature argument consumed only by ledgr-owned constructors loses an incidental name before resolution and identity (D5). Names on values passed to research code stay, including the strategy record and custom indicator `params`.
- Duplicate effective candidates refuse.
- Under the default `no_selection = "previous"`, a fallback fold runs the complete previously selected candidate, including its feature settings. A session whose candidates share strategy inputs can change.
- Promoting a walk-forward candidate whose selected train or test metric is missing records its selection audit, and an equal repeat returns. Today the run commits with a warning and no audit, and the repeat refuses.
- New refusals cover non-UTC or fractional timestamps, fractional dates, ordered factors, arrays, data frames, NaN and infinities, repeated top-level indicator keys, captures outside constructed form and data frames or matrices captured by a custom indicator. Some routes already refuse some of these.
- An explicit NULL record already refuses at run entry ([entry check](../../../R/backtest.R#L125-L131)). That is retained behavior and no new refusal.
- Experiment stores rebuild after cuts 1 and 2. Snapshots rebuild after cut 3.
- Provider inputs change in cut 3. Nested payloads on individual facts and ledgr structures encoded as text refuse (D11).
- Parameter records appear as `params` and `feature_params` lists, or list-columns in tables, from cut 1 (D15). Other public text columns give way to typed columns once the inspection RFC names them.

## 12. Verification limits

- I executed nothing. All economic figures come from the recorded probes and spikes.
- The follow-up probe figures were reported to the revision 2 session from a run on Windows R 4.6.1 against the local checked package. I read the script and did not run it. It calls two indicator functions directly and carries five values through an in-memory research table. It is no integrated proof of D9, D10, D13 or D14.
- The previous-selection figures, the shared session ID and the seed reduction values come from the Stage 8 review's observations on Windows R 4.6.1. I read the probe script and the fallback code and ran neither. The repair in Section 3.5 is unbuilt and unproved.
- The promotion audit observations come from the [Stage 8 verification](rfc_native_representation_v0_2_3_final_review_v3.md#reproduction-and-limits) of revision 3 on Windows R 4.6.1. They are the two warnings, the NULL contexts, the repeat refusals, the Sharpe values and the execution seeds. I read the audit writer, the encoder check, the extraction code and the promotion flow and ran nothing. The audit repair in Section 3.3 is unbuilt and unproved, and its typed layout is unprobed. Beyond the walk-forward selection evidence, I did not enumerate which candidate provenance fields can hold a missing double. The review reports that the rest of the provenance encoded in both cases.
- The eight-slot seed envelope has no pinned bytes, and the serialization of its NULL slots was not executed here. The cut 2 bumps in Section 8 follow from the format rule and from no probed layout.
- The hazards in Section 3.2 come from my knowledge of R and are unverified here.
- The seed arithmetic, every byte layout, DuckDB behavior for missing values inside LIST columns and the canonical key sort are untested in the product store. In memory, the follow-up probe carried a missing code and a missing level label through LIST columns.
- The nested walk-forward case in Section 2 comes from reading code. So does the claim that a repeated indicator key passes today. Captured matrix bytes remain unestablished.
- The risk, quantity-step and walk-forward extraction paths are traced by reading the cited lines, without execution. I did not check Section 3.6 field by field against the 45-field audit. No adapter or Sharadar input was read or probed for D11. The public surfaces under D15 are not enumerated beyond the run listing, and only run entry was read for the NULL root.
- Qualification on the CI matrix says nothing about macOS or other architectures, and it holds the R floor on Linux only. The engine check is the guard elsewhere.
- The cited evidence covers one host, one locale, two Windows R patches and shared binaries.

## 13. Portable walk-forward grids

**Amendment 1 · 2026-12-22.** The maintainer chose B for v0.3.0.
[Inspection D2](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d2-retain-the-effective-walk-forward-grid) records the decision. The [decision index](../decisions.md#walk-forward-grid)
and [pipeline](README.md#native-representation) track implementation. No ticket is cut.

The [D2 change table](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#d2-change-table) forms part of Section 13.
It identifies each amended section and the rules retained for grid identity
and selected test runs.

**Ownership.** Each persisted session owns its complete admitted effective grid.
Store one pair of constructed `params` and `feature_params` records per grid
candidate using the same bounded relation, including empty roots. Qualify the
candidate by session and both fingerprints. Preserve candidate labels for
display. Physical keys belong to the cut. Reuse the values and fingerprints
from admission. No copy per fold, metric or evaluation. No new identity input,
serialization path, execution mode or draw rule. A committed test run still
owns the inputs it executed.

**Publication.** Bulk write the grid with the [session transaction](../../../R/walk-forward.R#L1125-L1140).
Every published session, including failed, interrupted and partial sessions,
carries the full admitted grid even if some candidates have no recorded scores.
A declaration alone proves no evaluation. A refusal before publication creates
no grid. An atomic replacement leaves no stale or orphaned records. Preserve
existing repeat, conflict, rollback and test-run restart guarantees. Cover the
grid in the existing cut 2 schema and store checks. No extra rebuild or legacy
reader. Cut 1 still closes PARAM-1 on its own evidence.

**Inspection.** Provide explicit read-only access from a verified copy, keyed
by session. Return a native R table with one row per admitted pair, session ID,
label, both fingerprints and the two parameter list-columns. Match training
scores by session and both fingerprints. Do not use a fold-specific candidate
key as a grid key. Use the existing fold selection and test-run links for
held-out results. Preserve recorded labels without giving them identity weight.
WS11a settles the public spelling and presentation before native cut 2. Ordinary
opening, listing, comparison and printing need no parameter payload. Keep
required source and binding checks on their own routes.

On grid read, enforce the Section 3.4 bounds, structural checks and reconstruction.
Verify both fingerprints, uniqueness, complete grid identity against the
session and unambiguous membership of recorded training pairs. Missing,
foreign, duplicate or inconsistent required evidence refuses with a classed
condition. Never return a partial grid, consult research code or repair on read.

**Proof and release.** Exercise the owner in the existing Section 7 layout probe before
freeze. At cut 2 compare the admitted values to a moved copy without the
author's grid or research dependencies. Include a never-selected candidate,
equal strategy inputs with different feature inputs, reordered labels, fallback,
no selection, failed and interrupted sessions, empty scores, repeat and rollback.
Plant missing, extra and corrupted records. Within a version check unchanged selections,
seeds, fills and equity, no callbacks or writes and no eager grid payload on
ordinary reads. For the cross-version control apply [Section 14](#14-exact-ties-across-candidate-key-versions).
Extend the existing 1,000-candidate measurement with bulk save,
file size, memory, ordinary open and explicit grid read across multiple folds.
Verify grid record counts stay constant as folds increase. No speed or size
result is assumed.

WS12 and NEWS explain that sharing the file now includes **all admitted
candidate settings**, including unsuccessful ones. WS13 repeats the handoff.
A copied grid does not restore author scripts, package environments or
unobserved test results.

## 14. Exact ties across candidate key versions

**Maintainer decision, 2026-12-22, Cut 55 review.** Retain the
[ascending candidate key rule](rfc_walk_forward_evaluation_v0_1_9_x_synthesis.md#selection-rules).
The version participates in [each key](../../../R/walk-forward-identity.R#L33-L64).
A version change can reverse that order. The [selector](../../../R/walk-forward-selection.R#L154-L181)
uses only eligible training scores. No previous key, label, grid position,
tolerance or held-out result participates.

For the comparison from Cut 54 to Cut 55 only, allow a different winning
pair **only** when the same eligible candidates have the same training
scores, both winners share the exact finite optimum and each is first by
its own version's ascending key. Prove the changed order from the actual
keys. A strict winner must stay the same. Compare effective pairs, never
changed labels alone. Disclosure is required in NEWS and walk-forward help.

Match both alternatives individually across versions under the same
inputs, opening, history, execution seed and calendar. Require identical
decisions, fills, ledger and equity per fixed candidate. Show any changed
held-out result follows solely from that selection. Follow previous
selection and carried openings from each branch. Compare like openings
independently. Any unexplained difference blocks close. Within one version
publication, copying, reopening, verification and extraction must never
change the winner. Grid persistence itself has no selection effect.

**Observed sensitivity, not a prediction.** On Cut 54 `df69f65b`, R 4.6.1
with debug off, the [synthetic book](../../../dev/spikes/inspection_cost/fixtures.R)
with opening cash 1,000, zero costs, seed 42 and four-day train and test
windows starting January 1, 2020 gave zero annualized training return for
both targets. The strategy stayed flat below 14 and otherwise requested
`k` units. With `k` of 8 and 5, the two observed test quantities were
8 and 5 in separate controls. Recomputing the existing candidate payloads
with only `candidate_schema_version` set to v5 reversed the v4 key order.
The test exercised sensitivity to the field, not the future native writer.
The receiving cut must demonstrate its own real keys and outcomes.

## 15. Corporate action ordering

**Maintainer decision, 2026-12-22 · Option B, implemented in WS111.**
Qualified in [Cut 57](#17-implementation-record) with the [timing exception](../ledgr_v0_2_3_spec_packet/ws113_optimization.md#cut-disposition).
For the same admitted actions, changing descriptive provenance alone may
change evidence IDs and the snapshot root. It must leave the order of
economically distinct effects and their economic results unchanged.
This applies to the [accounting events](../contracts.md#contract-execution-accounting-events)
and [ordered cash scan](../contracts.md#contract-execution-fold-carrier)
in the native snapshot cut.

Keep the existing entitlement, knowledge, eligibility and posting clocks,
late arrivals, carried entitlements, settlement stages and refusal rules.
Only order effects due together within the same stage. Preserve entitlement
time as the primary order. Break ties by stable parent instrument ID in
locale-independent byte order, then action type and relevant typed economic
terms. Fact ID may break a remaining tie only between economically identical
effects. Never let a provider note, input position or future assertion
decide which distinct effect posts first. Prepare the order once. Publish
each event separately and add its cash delta in ledger sequence, exactly as
in replay. No aggregation, rounding convention or tolerance change.

The [installed example](../../../dev/spikes/sealed_inputs/README.md#same-time-effects)
shows why the current fact-ID tie break must change. Combining credits
would also change replay semantics. Changing arithmetic throughout ledgr
would reach beyond this decision. Tolerances cannot govern user comparisons.

**Transition and proof.** Allow a one-time difference from the pre-switch
build only where the old fact-ID tie break and approved economic order
differ. Exhibit both sequences under matched inputs, identify the first
difference and trace any consequential change in decisions, fills and
results. All other differences block acceptance. Section 14 gives no
exception here. Within the new rule require exact repeat, run and sweep
agreement and ledger reconstruction. Vary only descriptive evidence and
input order to prove economic invariance while retaining source links.
Pin the full ordering fields and null handling, including same-parent
events, late credits, dispositions and refusals, before the switch.
Measure the effect on matched Sharadar reference workloads and disclose
the change in NEWS and the accounting documentation. No legacy ordering
mode. [Cut 57](../ledgr_v0_2_3_spec_packet/tickets.yml) owns the switch.

## 16. Membership evidence

**Maintainer decision, 2026-12-22 · Option C, implemented in WS111.**
Qualified in [Cut 57](#17-implementation-record) with the [timing exception](../ledgr_v0_2_3_spec_packet/ws113_optimization.md#cut-disposition).
Separate the evidence for a dated constituent list from the evidence for
its members. Keep [both input shapes](../contracts.md#contract-snapshot-point-in-time-facts)
and allow ordinary use without a separate table of headers.

- Keep explicitly shared dataset or family metadata once under D11.
  A set owns its universe, set ID, source, effective and knowledge clocks,
  completeness declaration and any explicitly supplied set evidence.
  Each member owns its assertion, links and optional member evidence.
  Sharing storage does not change who made which assertion.
- Additional provenance is optional. Admit differing member notes without
  requiring a set note. Absent set evidence stays absent even when every
  member has the same note. Never infer it from the first row, a common
  value or an aggregate of member records. Agree on set-level fields within
  a group or refuse conflicting declarations. Preserve the existing source
  and clock grouping and required validations.
- Keep the header of a complete empty set. Once effective and knowable,
  omission from a complete set cites that header alone. Partial omission
  alone establishes no negative assertion. Preserve [cutoff-scoped
  resolution and retrospective history](../contracts.md#contract-availability-fact-inspection).
  No member note may become the explanation for another instrument's absence.
- Reordering the same membership inputs cannot change evidence ownership,
  normalized IDs, hashes or answers. Equivalent declarations through either
  constructor shape must agree. Changing evidence must still affect identity
  at its proper owner. Specify the native input fields and conflict refusals
  in [Cut 57](../ledgr_v0_2_3_spec_packet/tickets.yml) before the switch.

The [base probe](../../../dev/spikes/sealed_inputs/probe_findings.md)
showed order-dependent header provenance and family identity. Requiring
uniform notes would prevent individual corrections. Requiring two tables
would complicate ordinary use. Combining member notes would attribute a
claim of completeness to records that cannot establish it.

**WS110 dispositions, 2026-12-22, implemented in WS111.** Reject
conflicting evidence for the same instrument within one set in the
constructor. Today reversing two such rows changes the cited assertion
and the seal subsequently fails. Different members may still carry
different notes. Preserve the existing list-shape duplicate refusal.

For the descriptive snapshot envelope in Section 3.7 alone, the maintainer
accepts the [bounded native record vocabulary](../contracts.md#contract-native-parameter-identity)
and explicit refusal of unsupported shapes and sizes at admission.
[The probe](../../../dev/bench/cut57/evidence/bounds.csv) shows why the
old admission set is wider. Document plain named-list and vector conversions,
including temporal values, dimensions, factors and bytes. Never discard
attributes silently. No change to sealed facts, quarantine or parameters.

**WS110 review rulings, 2026-12-22, implemented in WS111.** Keep
compatible declared counts distinct from actual counts even on mismatch.
Refuse wrong reserved types explicitly. On invalid or off-session rows
require plain scalar observation fields, Date, POSIXct or factors. Refuse
unsupported extras explicitly and teach conversion. Extras on ordinary
accepted bars remain ignored. See [return shapes and conditions](../../../dev/bench/cut57/manifest.md)
and [base observations](../../../dev/bench/cut57/evidence/extras.csv).

## 17. Implementation record

[Cut 54](../../../dev/identity/qualification.md) closed PARAM-1.
[Cut 55](../../../dev/identity/native-boundary.md) delivered experiment
records and session grids. [Cut 57](../../../dev/bench/cut57/README.md#ws113-installed-qualification)
delivered the last 16 fields, Sections 15–16 and codec removal.
Rebuild stores for schema 135, snapshot rule 6 and fact family and
bundle version 2. The [timing disposition](../ledgr_v0_2_3_spec_packet/ws113_optimization.md#cut-disposition)
is limited to Cut 57. The [inspection handoff](../ledgr_v0_2_3_spec_packet/macro_plan.md#ws11-inspection-reporting),
integrated release checks and Section 10 compatibility decision remain.
The earlier sections record the proposal and its review at acceptance.
