# Cut 44 cut review, round 2

Date: 2026-12-18
Mode: Type 1, focused
Reviewer: Codex (GPT-6); independent clean-context session; not the round 1 author
Reviewed commit: 28cd12be9f047f9b2f3ef19be928be0eb73f064f, branch claude/ws10-records
Brief: drafted by Claude, the implementing agent; it states that the maintainer had not read it.

Verdict: PASS_AFTER_PATCHES

The round 1 remedies are incorporated with their intended meaning, except
that the new exact-price identity disposition overgeneralizes which
reproduction keys remain unchanged. R1 corrects that disposition without
changing the accepted design or the implementation scope. R2 corrects the
historical review summary. Apply both patches below verbatim; neither needs
another cut review. No NEEDS_TYPE_2 point was found.

## Round 1 findings

All line references below refer to the inspected revision 2 files. Decision,
ticket, review and release text were checked together, including remedies
carried by an explicit reference to a cut decision.

| Finding | Status | Remedy and locations |
| --- | --- | --- |
| F1 | Resolved | Decision (13) conditions fee equality and the price relation on equal stored opens, sides and quantities, names the correct arm pairs, and attributes subsequent cash/sizing effects. LDG-3345 and LDG-3347, workstream 73's review and the release-impact text repeat the conditions. See inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8771, :17990, :18079, :9558 and :8842. |
| F2 | Resolved | LDG-3349 refuses fractional execution on all four named routes and tests construction without fractional execution. Executed lifecycle evidence belongs to LDG-3350. Sequencing and workstream 74's review agree. See inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:18187, :18217, :18295, :8865 and :9565. |
| F3 | Resolved | Decision (3) uses experiment-derived inspection, keeps snapshot-form inspection whole-unit and preserves read-only behavior. The optional argument is removed from LDG-3349 and the release surface; LDG-3350 owns the first-pulse comparison and help. See inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8640, :18166, :8848, :18305 and :9565. |
| F4 | Resolved | Decisions (4)/(5) name the config shape, canonical member example, separate codec binding, current-only readers and cross-workstream store refusal. Decision (8) names durable carriers; LDG-3349 supplies refusal witnesses and separate current-format whole-unit controls; LDG-3352 records actual markers. See inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8646, :8671, :8719, :18168, :18211, :18227 and :18381. |
| F5 | Partly resolved | The full carrier map, explicit step sensitivity in all named projections, unchanged cost identity and disclosure wording are in decision (8), LDG-3349/3350 and workstream 74's review. The added claim that every reproduction key stays unchanged under rule 7 is false for walk-forward candidates; R1 supplies the remaining correction. See inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8667, :8701, :18173, :18202, :18295 and :9565. |
| F6 | Resolved | Decision (10) retains target-quantity units and the supplied field/reason mapping. Decision (9), LDG-3350 and the review require common budgets/scale, unchanged mixed-call whole-unit evidence, atomic refusal and separate diagnostic-summary checks, including zero/underflow. See inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8737, :8746, :18255, :18265 and :9565. |
| F7 | Resolved | Decision (13) supplies the independent replacement source, reviewed value diffs, provenance requirements and identity/format exceptions. LDG-3345 inventories the named consumers and captures the resolver seam; LDG-3346 limits its no-other-change assertion to its inventory; LDG-3347 and workstream 73 enforce the source/provenance rule. See inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8782, :17948, :17969, :18043, :18096 and :9558. |
| F8 | Resolved | LDG-3350 and workstream 74 explicitly exercise literal off-grid raw targets, supported spot-FIFO parity and declared-session refusal. Decisions (11)/(18), contract-text ownership and the out-of-scope text agree that no compiled implementation or admission capability is added. See inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8761, :8832, :8886, :18279, :18355 and :9565. |
| F9 | Resolved | Decision (15) and LDG-3352 register cells/endpoints/repeats/checker, A/A noise and frozen bounds, eight alternating pairs, foreign-process invalidation and retained attempts. Decision (18) includes timing and required-evidence stops; workstream 74 checks the frozen bounds. See inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8804, :8834, :18372 and :9565. |

## Findings and exact patches

### R1 - A walk-forward reproduction key inherits the changed session ID

Severity: medium. Blocks: yes, until patched.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8667, :18072,
:18103 and :9558; R/walk-forward-inspection.R:288; R/sweep.R:981,
:621 and :675; R/walk-forward-identity.R:33, :176 and :201.

The walk-forward candidate payload has no identity-rule input, so its
candidate_key does not change from a rule bump alone. An ordinary sweep's
reproduction projection likewise has no direct rule input. However,
walk-forward extraction sets the candidate row's sweep_id attribute to
session_id. ledgr_candidate_sweep_meta() copies that attribute, and the
reproduction key includes it as source_sweep.sweep_id. A changed session_id
therefore changes a walk-forward reproduction key even when candidate_key
is equal. The cut's unqualified equality acceptance would require changing
correct existing behavior to make it pass.

This is a correction to a new cut-owned disposition, not a request to add
the execution rule to another identity domain. Config-derived identity,
session identity and current-only store/saved-sweep gates satisfy synthesis
Section 1 and gate 5.3. The disposition must describe their actual layering
(contract-execution-identity).

In decision (5), replace the two sentences beginning "The walk-forward
candidate_key" and ending "that is the recorded disposition." with:

> The walk-forward candidate_key and an ordinary-sweep reproduction key have
> no direct identity-rule input and, with their other projected inputs fixed,
> do not change from the rule bump alone. A walk-forward candidate's
> reproduction key does change: source_sweep.sweep_id carries session_id.
> Exact-price execution is disambiguated by config-derived identity, the
> session envelope where present, and the current-only saved-sweep/store
> gates; saved sweeps also record identity_rule_version on their parent row.
> This is the recorded disposition.

In LDG-3347's scope, replace "including the disposition that the candidate
keys do not contain the rule" with:

> including decision (5)'s separate dispositions for the walk-forward
> candidate_key and ordinary-sweep and walk-forward reproduction keys

Replace LDG-3347's entire identity acceptance item at :18103 with:

> Identity rule 7 is the exact integer in every config, session and saved
> sweep; a rule-6 config, session, sweep or store refuses with its existing
> classed condition. config_hash, the walk-forward experiment hash and
> session_id change with the rule. With other projected inputs fixed, the
> walk-forward candidate_key and ordinary-sweep reproduction key do not
> change from the rule bump alone; a walk-forward reproduction key changes
> through source_sweep.sweep_id, which carries session_id. Snapshot hash
> rule 5, store schema 129 and saved-sweep schema 7 are unchanged; the new
> fingerprint is recorded.

In workstream 73's review, replace "the recorded disposition for the
candidate keys is true of the code" with:

> decision (5)'s separate key dispositions are true of the code: with other
> projected inputs fixed the walk-forward candidate_key and ordinary-sweep
> reproduction key do not change from the rule bump alone, while a
> walk-forward reproduction key changes through source_sweep.sweep_id
> because it carries session_id

### R2 - The round 1 record overstates its clean findings and changes attribution

Severity: low. Blocks: no independently; patch the record with R1.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8526;
inst/design/ledgr_v0_2_3_spec_packet/cut_review_44.md:5, :441, :447 and :459.

The verdict, nine finding summaries, severities and execution limits are
substantially accurate. The report identifies its reviewer as Codex
(GPT-6), not the CLI/model/effort attribution in the record. It does not
declare "every cited source line" clean or establish that no other price
round exists without scope; its clean observations identify particular
seams and preserve the instrument-field encoder. Its workstream-order
approval is expressly conditional on F2. Finally, "all nine applied" is
too absolute while R1 remains. Preserve the consequential findings with
this exact replacement for the complete cut_review paragraph value:

> Round 1: CHANGES_REQUIRED at 74192ce9 in [cut_review_44.md](cut_review_44.md)
> (Codex (GPT-6), independent clean-context Type 1 session; brief drafted by
> Claude, who stated that the maintainer had not read it). Nine findings,
> no Type 2 concern and no request to change the accepted step set, price
> rule, cash cap or public context surface. F1 (high): fee equality and the
> old/new price relation require equal resolver inputs; import and later
> cash/sizing effects need attribution. F2 (high): LDG-3349 could not supply
> successful fractional lifecycle evidence before LDG-3350 removed its
> refusal; move that evidence and cover sweep, walk-forward and inspection
> in the temporary refusal. F3 (medium): use the existing experiment-owned
> inspection route without a second declaration. F4 (high): separately
> version the stored quantity-step codec and name its path, shape, durable
> carriers and fingerprint binding. F5 (medium): enumerate all carriers and
> explicitly bind effective steps in walk-forward candidate payloads and
> reproduction keys; distinguish config-derived identity changes. F6
> (medium): keep diagnostic quantities in target units and witness mixed
> whole-unit/fractional calls. F7 (medium): use independent frozen inputs
> and reviewed transformations for fixture replacements, preserve provenance
> and corruption properties, and inventory economic and identity/format
> consumers. F8 (medium): explicitly witness supported compiled admission
> and literal raw targets under a fractional declaration. F9 (low): make
> timing reproducible with registered cells, A/A noise, frozen bounds and
> explicit stops. Revision 2 incorporates these remedies and makes the
> requested codec and carrier choices; their correctness is subject to the
> focused round 2 review. Round 1 found the inspected rounding seams, rule-7
> marker/fingerprint mechanism, measured-input limits and serial workstream
> structure sound, subject to its findings, including F2's lifecycle
> dependency correction. It ran no R process and opened no private data;
> git refused its status commands, so it read files and repository metadata
> without establishing a clean working tree.

## What was found clean

The config path sizing.quantity_step is a cut-owned addition. Its three
members, dropping explicit ones, canonical ID ordering and strict current
reader are consistent with synthesis Sections 2 and 6. The example's member
order and integer rendering are correct when rule_version is 1L and digits
is c(5L, 7L). canonical_json() recursively sorts named members by radix
order, preserves integer vectors, then calls the fixed yyjsonr writer
(R/config-canonical-json.R:28, :171 and :181). The durable-byte references
distinguish integers from whole doubles
(tests/testthat/test-json-durable-bytes.R:10). The cut shows a config member
fragment; as a complete object its canonical encoding is:

```json
{"sizing":{"quantity_step":{"digits":[5,7],"instrument_ids":["BTC","SHIB"],"rule_version":1}}}
```

The proposed ledgr_quantity_step_rule_version = 1L matches the discovery
pattern and scalar filter in R/store-gate.R:3. Adding it changes the store
fingerprint and causes cross-workstream refusal through :183. It is not
present yet; LDG-3349 owns its installation. That storage binding is
separate from config_hash_payload() (R/config-hash.R:29). Including the
same number inside a fractional policy does not add it to whole-unit
execution identity, provided the normalized whole-unit config omits the
new field/container as specified. Separate current-format stores with
equal sealed content are the correct whole-unit control.

Both proposed saved-sweep locations exist. R/sweep.R:425 constructs
execution_assumptions; R/sweep-persistence-schema.R:80 serializes it and
:154 serializes candidate provenance. R/sweep-persistence.R:499 reads the
parent JSON, :514 reads candidate provenance, :562 restores the candidate
column and :606 restores the execution-assumptions attribute. These
carriers can preserve the new policy without DDL. They do not already
validate quantity steps; the cut explicitly assigns that work and its
malformed-policy witnesses to LDG-3349.

Omitting the normalized whole-unit policy from the candidate payloads is
sound. R/walk-forward-identity.R:55 conditionally adds schedule identity;
R/sweep.R:613 and :682 omit absent schedule identity in reproduction keys.
The equivalent conditional step addition leaves existing payloads intact.
For whole-unit comparisons between workstreams 73 and 74, session inputs
also remain equal, so the walk-forward reproduction-key route identified
in R1 introduces no additional difference. Step sensitivity must still be
tested directly in each projection, as revision 2 now requires.

The inspection decision uses the existing authority check at
R/pulse-snapshot.R:135. The diagnostic replacement matches the existing
target-unit mapping at R/strategy-helpers.R:677 and :703. The new mixed-call,
literal-target, compiled-parity, fixture-source and timing clauses enforce
the round 1 remedies. The explicit fail-closed compiled stop and the
unperformed-private-replay clause reinforce existing gate ownership.

Apart from R1, I found no contradiction among decisions, ticket ownership,
review instructions, release impact, sequencing or exclusions. The serial
dependencies now permit the required evidence. No addition chooses a
different accepted step set, price rule, cash cap or public context surface.
Section 6's naming, codec, private hand-off, diagnostics and disclosure
choices remain within the cut's authority. The optional sizing basis,
affordability policy, venue rules, public adapter and final lake rebuild
retain their separate owners.

## What was run and limits

- Read the brief, round 1 report, supplied round-1-to-round-2 diff, cut 44,
  both workstreams, all eight tickets, accepted synthesis and maintainer
  decisions, macro-plan WS10 section, four named contract groups, AGENTS.md,
  tests/README.md and relevant RFC-cycle record guidance.
- Used read-only Get-Content and rg commands to inspect the JSON writer and
  literal-byte references, store gate, config hashing, inspection authority,
  diagnostic mapping, sweep identity/metadata and persistence, promotion,
  and walk-forward identity/extraction paths. Canonical encoding was checked
  from source and existing literal references; no runtime probe is claimed.
- Read repository metadata directly: HEAD names claude/ws10-records and its
  loose ref names the full reviewed commit above. No git working-tree status
  or content-to-commit equality was independently established; conclusions
  concern the inspected files and supplied diff.
- Ran no R process, install, test suite, package check or timing job. Opened
  no private data, vendor data or private research checkout. Made no branch
  change, commit or push. Wrote only this report.
