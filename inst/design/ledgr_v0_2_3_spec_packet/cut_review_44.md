# Cut 44 cut review: exact prices and quantity steps

Date: 2026-12-18
Mode: Type 1
Reviewer: Codex (GPT-6), independent clean-context session
Reviewed commit: 74192ce989ae4f47e4a1cf25a431b8b47d75c8ca, branch claude/ws10-records
Brief: drafted by Claude, the implementing agent; the brief says the maintainer had not read it.

Verdict: CHANGES_REQUIRED

The accepted precision design is implementable on the inspected core. The cut
needs corrections before acceptance: it imposes a false fee invariant, requires
execution evidence before its own execution refusal is removed, leaves the
stored-policy boundary insufficiently versioned, and does not completely specify
the policy's identity and diagnostic treatment. These are Type 1 findings about
conformance and implementation inputs. No finding asks to change the accepted
step set, price rule, cash cap or public context surface; no NEEDS_TYPE_2 point
was found.

## Findings

### F1 - Fee equality and the fixture price relation are overgeneralized

Severity: high. Blocks: yes.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8685
(decision 13), :8726 (release impact), :9434 (workstream 73 review), :17938
(LDG-3347 acceptance); R/cost-model.R:425, :429, :435, :438;
inst/design/rfc/rfc_asset_precision_tradability_v0_2_3_synthesis.md:39, :157.

Removing only the final fill round leaves fees equal for equal resolver inputs.
Removing import rounding can change the input open and hence a notional fee,
even for a fixed quantity. Changed cash can also change later quantities and
therefore later fees. The proposed synthetic long-decimal book with notional
fees can legitimately violate LDG-3347's "fees are equal to the base on every
registered case." The release statement "fees do not" and the close-review
instruction have the same problem. The Windows note establishes unchanged fees
on its short Sharadar control, not a general invariant
(dev/spikes/ws10-precision/probe_findings.md:24).

Likewise, an old combined-arm fill is not necessarily the eight-decimal round of
the new combined-arm transform: the two transforms can start from different
imported opens. That relation is detecting only between arms with the same
stored open, side and quantity. Decision 13 currently makes legitimate import
effects impossible to attribute by its prescribed relation.

Replace the fee-equality statements and decision 13's fixture attribution rule
with this text, repeating the condition in LDG-3347 and the workstream review:

> With equal stored opens, sides and quantities, removing the final fill round
> changes no fee: the old booked price is the eight-decimal round of the new
> transformed price. Compare that relation between the baseline and fill-only
> arms, and between the import-only and combined arms. Import changes are proved
> from the same frozen raw input doubles and their admitted stored values.
> Attribute any changed fee to a changed input price or quantity through the
> unchanged cost steps in their unchanged order. Attribute later quantity and
> fill-admission differences through changed cash and the existing sizing and
> affordability arithmetic. Preserve equality on every unaffected field. An
> unexplained difference stops the ticket.

Replace the release-impact sentence ending "fees do not" with:

> Removing the final fill round changes booked prices, cash and outcomes where
> rounding previously changed the price. It leaves fees unchanged for equal
> resolver inputs; changed imported prices or later quantities can change fees
> through the unchanged fee arithmetic.

This corrects the expected economics; it does not authorize changing fee bases,
fee order or affordability (contract-execution-cost-model).

### F2 - LDG-3349 cannot supply its lifecycle evidence before LDG-3350

Severity: high. Blocks: yes.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:18020, :18036,
:18045, :18054, :18063; R/sweep.R:784, :803, :813;
R/run-store.R:1141; R/pulse-snapshot.R:407.

LDG-3349 keeps whole-unit sizing and refuses fractional declarations at run
start, but requires the policy after promotion, in a walk-forward session and
after reopen and recovery. Promotion calls ledgr_run(); a failed candidate
cannot be promoted. A run refused at setup cannot provide a successful
fractional run for reopen/recovery. LDG-3350 removes the refusal but depends on
full LDG-3349 closure. The omission control against workstream 73 can run in
LDG-3349; it does not witness a fractional policy surviving those paths.

The temporary refusal must also cover sweep execution and inspection, which
uses the sweep preparation path. Otherwise those paths can silently size a
fractional declaration as whole units during the intermediate ticket.

Replace LDG-3349's temporary-refusal sentence with:

> Until LDG-3350 installs fractional sizing, a nonempty fractional policy
> refuses before execution on committed runs, sweep candidates, walk-forward
> execution and experiment-derived inspection. Declaration, canonical encoding,
> validation, identity and carrier construction are tested here without
> executing a fractional policy. Omitted, NULL and all-ones execution remains
> available and is compared with workstream 73.

Move LDG-3349's acceptance item beginning "The recorded policy is equal after"
to LDG-3350, and replace it there with:

> On the implemented fractional helper, the recorded policy and its resulting
> targets survive sweep save/open, promotion, walk-forward candidate extraction
> and promotion, workers, reopen and valid same-format recovery. Promotion into
> an experiment with a different declaration uses the candidate's recorded
> policy. A malformed stored policy refuses and is not repaired.

Keep the serial dependency. This makes the required evidence possible without
closing a predecessor with evidence owed by its dependent ticket.

### F3 - Inspection already has an experiment-owned route

Severity: medium. Blocks: yes.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8613 (decision 3),
:18010; R/pulse-snapshot.R:3, :7, :20, :135, :155, :230, :407;
inst/design/rfc/rfc_asset_precision_tradability_v0_2_3_synthesis.md:54.

The proposed argument would not itself be a public context field. It is,
however, a second public declaration on a function expressly documented as an
inspection helper, while synthesis Section 2 says one experiment-owned
declaration and "No new ... helper argument." It is unnecessary: the existing
experiment form derives configuration from the experiment and rejects supplied
configuration overrides. Decision 3 also incorrectly says inspection without
the argument uses whole units, even when passed a fractional experiment.
"Unless struck" leaves this cut-owned API choice unresolved.

Replace decision 3 with:

> Inspection adds no quantity_step argument. ledgr_pulse_snapshot(exp, ...)
> derives the recorded policy from its experiment through the shared
> preparation and private sizing hand-off, and produces the same helper target
> and sizing evidence as the run's first pulse. Snapshot-form inspection builds
> its existing synthetic whole-unit experiment. Help states this distinction.
> Neither form writes persistent ledgr tables.

Remove the optional inspection argument from LDG-3349 and the release-impact
surface list. Add the first-pulse sizing/evidence comparison to LDG-3350's
inspection acceptance. This follows the accepted design without a new public
context surface (contract-availability-targets).

### F4 - Rule 7 identity normalization does not version the later stored codec

Severity: high. Blocks: yes.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8626 (decision 5),
:18012, :18148; R/experiment-store-schema.R:1; R/store-gate.R:3, :14, :183;
R/config-validate.R:20, :419; R/config-hash.R:29; AGENTS.md:21;
inst/design/rfc/rfc_asset_precision_tradability_v0_2_3_synthesis.md:189.

Rule 6 -> 7 is the right existing marker for exact-price execution. It changes
config_hash, the walk-forward experiment hash and session_id; the store
fingerprint discovers the constant and changes too. Schema 129 and saved-sweep
schema 7 are indeed today's values. Adding an absent-by-default fractional
field under identity rule 7 is sound for whole-unit identity normalization.
It does not, by itself, distinguish workstream 73's stored form from workstream
74's new config/provenance codec. The draft conditions a version bump only on
a table/column change. AGENTS.md requires a version bump for a stored-format
change, including JSON/provenance, and old forms must refuse.

With unchanged constants, the opener sees the same fingerprint. Today's config
validator checks known fields without rejecting every unknown top-level field;
a workstream-73 reader is not thereby proved to refuse a later step-bearing
record. Conversely, silently accepting the earlier provenance shape is not a
substitute for a current-only codec decision. The cut must name the actual
field path, JSON shape and durable carrier locations before acceptance, not
leave them to "if ... needs a stored column."

Replace the schema-disposition portion of decision 5 with:

> Identity rule 7 remains the exact-price rule in both workstreams. The
> whole-unit config omits the quantity-step field, so its execution identity
> stays equal between the workstreams. Workstream 74 separately versions its
> stored quantity-step codec with a current-format binding included in the
> store fingerprint; this binding is not added to whole-unit execution
> identity. Stores with the earlier or a mismatched fingerprint refuse through
> the existing opener with ledgr_store_rebuild_required. Config, sweep and
> candidate provenance readers validate the selected current codec, with no
> old-form reader or repair. Table schema numbers can remain 129 and 7 only if
> their DDL stays unchanged; a DDL change bumps its schema as well.

Before accepting the cut, supply the concrete config field path and canonical
JSON example, the sweep parent/candidate and walk-forward durable locations,
and the chosen codec binding name/value in decision 4/5 and LDG-3349. Those are
cut-owned choices; this review does not choose an alternative storage design.
Add detecting cross-workstream format-refusal records to LDG-3349 and record
the actual markers at close (contract-execution-identity).
If the codec marker changes the containing store's fingerprint, create the
whole-unit controls in separate current-format stores with the same sealed
snapshot content and compare with workstream 73's frozen outputs. Do not add
an earlier-store reader to obtain the control.

### F5 - Following cost_plan_json alone is not a complete identity map

Severity: medium. Blocks: yes.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8654 (decision 8),
:18016, :18032; R/backtest.R:199; R/sweep.R:619, :652, :803, :1013, :1394;
R/sweep-persistence-schema.R:25; R/sweep-persistence.R:735;
R/walk-forward.R:438, :472, :501, :549;
R/walk-forward-identity.R:33; R/walk-forward-inspection.R:227.

The analogy is useful for transport, but exactness needs separate statements
for identities that consume cost_model_hash rather than cost_plan_json. In
particular, walk-forward candidate payloads do not consume config_hash,
experiment_hash or identity_rule_version. Changing rule 7 or adding a config
field does not automatically change their candidate_key. The candidate
reproduction key is another explicit projection; it does not automatically
include a new provenance field. A changed session_id alone cannot witness the
required candidate sensitivity. Nor should the policy be folded into cost
identity: that identity describes the cost model.

The inspected transport is: experiment -> run config -> runner; experiment
payload -> sweep candidate and worker task; sweep attributes and candidate
provenance -> saved parent/candidate rows -> restored attributes/provenance;
candidate -> promotion's experiment -> ledgr_run(). Walk-forward has its own
base config/session envelope, train/test candidate identities and a reopened
candidate reconstructed from the linked test-run config. Reopen reads
config_json; it is not reconstructing an experiment through a cost-plan call.
These routes need named policy owners and validation, including failed
candidates and the retained sweep attributes.

Add to decision 8 and LDG-3349:

> Carry the canonical effective policy through the run config, sweep experiment
> payload and worker task, sweep metadata and every candidate provenance path,
> save/open, retained sweep attribute copying, promotion, walk-forward base
> configuration and linked-run candidate reconstruction. Promotion copies the
> candidate's recorded policy before ledgr_run(), as it copies candidate cost
> identity. Bind the normalized policy explicitly in the walk-forward train
> and test candidate identity payloads and in candidate reproduction keys;
> these do not inherit new config fields automatically. Keep cost identity
> unchanged. Recorded-policy validation and whole-unit normalization are the
> same at each external boundary. Plans and reopened evidence state
> "Quantity steps: whole units (default)." for the normalized empty policy.
> Otherwise they list the effective fractional instrument IDs and decimal
> steps in canonical ID order and state "Unlisted instruments: whole units."
> They expose no new per-row field.

Add an acceptance that changes only one effective step, holds the other identity
inputs fixed and checks run config_hash, sweep candidate reproduction evidence,
walk-forward train/test candidate_key and session_id, before and after saved
reopen/promotion. Omitted, NULL and explicit ones remain equal. Clarify that the
rule-7 bump automatically changes config-derived identities, rather than
claiming every candidate identifier changes solely from that bump.

### F6 - Fractional add diagnostics mix increments with target quantities

Severity: medium. Blocks: yes.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8672 (decision 10),
:18058, :18071; R/strategy-helpers.R:677, :703, :707, :710, :753;
R/fold-loop.R:799; R/diagnostic-codec.R:127, :138;
tests/testthat/test-strategy-outputs.R:395.

Today's weighted evidence has an unscaled requested target and a scaled
pre-floor target. Today's add evidence has H + A/P in both fields, followed by
the full resulting target in rounded_quantity. Decision 10 instead puts a
"nominal quotient" in pre-floor for every fractional row while retaining the
full target in rounded_quantity. For H=1, P=1, A=0.1 and step 0.1, the accepted
collapsed add returns target 1. Recording pre-floor 0.1 and rounded 1 feeds
the unchanged summary a coverage ratio of 10 for this single row. The summary
multiplies both fields by price as target quantities. That is a diagnostic
change beyond simply using the existing field/reason vocabulary.

Replace decision 10 with:

> Diagnostics retain target-quantity units and the existing fields and reason
> vocabulary. Weighted requested_quantity is requested_value / P and
> pre_floor_quantity is fl(requested_value * scale) / P. For add_value both
> requested_quantity and pre_floor_quantity are fl(H + fl(A/P));
> rounded_quantity is the full returned target for both rules. A collapsed
> held add keeps H with sizing_rounded, never a liquidation reason; a positive
> add from zero that collapses uses sizing_rounded_to_zero_addition. Weighted
> zero and positive weighted amounts that size to zero keep their respective
> existing reason meanings. Zero budgets and unavailable prices retain their
> specified target/holding behavior. No field or reason is added.

Add field-by-field and summary assertions for these cases, including zero and
underflow. The oracle must check arithmetic separately from diagnostic mapping.

The measured whole-unit formulas are otherwise correct. Whole-unit lines can
retain their arithmetic in a mixed call: compute the existing common budgets
and scale once, then apply the appropriate sizing rule by instrument. Do not
recompute scale on just the whole-unit subset. Add this acceptance to LDG-3350:

> In one call containing whole-unit and fractional instruments, each step-one
> instrument's target and sizing evidence equal today's arithmetic for the same
> context, requested values and scale, bit for bit; it receives no fractional
> range or budget check. Exercise both verbs, scaled budgets and a fractional
> refusal in the same call, which returns no partial target or sizing note.

The current all-ones controls alone do not witness that mixed-call promise.

### F7 - Fixture refresh needs an independent source and explicit exceptions

Severity: medium. Blocks: yes.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8685, :17824,
:17862, :17927; tests/README.md:89; tests/testthat/test-fold-accounting.R:216;
tests/testthat/fixtures/fold-accounting/PROVENANCE.md:3, :13, :56;
dev/pin_reference/extract-pin-reference.R:1;
tests/testthat/test-json-durable-bytes.R:57;
tests/testthat/test-persistence-current-format.R:106;
tests/testthat/test-execution-and-feature-identity.R:279.

The economic inventory can be completed before product edits using the pinned
base and the two scratch attribution arms. However, decision 13's bare
"re-extraction" is insufficient under tests/README.md: existing extractors
select digest-verified records from the old pin and load no ledgr. Re-running
them cannot create exact-price outputs; taking expectations from the final
candidate would make the candidate its own oracle. The rule must name the
independent replacement source, accepted value diff and provenance update.

LDG-3345 also restricts its runner to public readers while including every
fixture. cost-resolution.csv is an internal resolver batch fixture, not a
public run table. It needs its recorded input batches and a direct seam capture.
The required inventory should include identity/format pins as well as economic
ones; otherwise the "outside the inventory ... stops" rule collides with
LDG-3347's required identity changes. LDG-3346's "no other test changed" also
needs to refer to its inventoried scope, not negate those authorized changes.

Add to decision 13 and LDG-3345:

> Inventory economic and identity/format expectations, their consumers and
> owning tickets before product edits. Preserve frozen base files and input
> doubles. For an internal resolver fixture, capture its same recorded input
> batches directly at that seam; public readers remain the source for run
> outputs. Replacement fixture values come from the independent frozen inputs
> and explicitly reviewed exact-price transformations/attribution arms, never
> by recording the final candidate as its own expectation. Review each value
> diff and update the fixture's PROVENANCE.md with authority, exact inputs,
> extraction/transformation command, source commit and digests before replacing
> it. Keep unaffected pin cells. Explicit exceptions include current identity
> literals/messages and format pins affected by the selected codec/DDL; preserve
> every corruption property and refusal class. An unlisted or unexplained
> change stops its ticket. A product defect is reported, not re-pinned away.

Concrete consumers to include beyond the two price-topic files are
test-execution-and-feature-identity.R, test-persistence-current-format.R and
test-json-durable-bytes.R. Economic consumers to inspect by scenario include
test-strategy-outputs.R:557 (sizing diagnostics/fills/ledger/equity),
test-strategy-reproducibility.R:413 (restart records), and
test-fold-core.R:58 (tight-cash records), as well as cost-resolution.csv and
the costed-run records in test-fold-accounting.R:147. This is an inventory of
consumers, not a claim that every one of their values must change. Include the
corresponding tools/debug-comparison.R workload when a pin-backed run is added,
as tests/README.md:98 requires. No new test file is needed.

### F8 - Compiled admission and literal targets have only implicit ownership

Severity: medium. Blocks: yes.

Evidence: inst/design/rfc/rfc_asset_precision_tradability_v0_2_3_synthesis.md:63,
:165; inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:18058, :18076, :8754;
tests/testthat/test-compiled-accounting.R:51, :119;
tests/testthat/test-execution-and-target-semantics.R:1;
inst/design/contracts.md:1512.

Gate 5.2 explicitly includes compiled admission where already supported. The
ticket behavior list and workstream-74 review do not name it; the broad
"compiled code" exclusion must not exclude exercising the existing supported
spot-FIFO sweep path. Synthesis Section 2 also preserves literal raw targets;
the draft's arithmetic tickets do not give that a detecting acceptance under
an active fractional declaration. Existing tests without a declaration do not
detect accidental application of the grid to all strategy targets.

Add to LDG-3350 acceptance and the workstream-74 review:

> A fractional declaration changes only the two native sizing verbs. A full
> raw named target deliberately off the declared grid remains literal through
> native execution. On the existing supported bar-native fixed-basket sweep
> path, a fractional-helper case has equal canonical-R and selected spot-FIFO
> outcomes and retained evidence; declared-session compiled admission still
> refuses at preparation with ledgr_compiled_availability_unsupported. Extend
> the existing target and compiled-accounting topic cases. This adds no
> compiled implementation or new admission capability; a divergence returns
> to the maintainer and fails closed.

### F9 - Make the small timing gate reproducible and include it in stopping

Severity: low. Blocks: no, provided patched before its protocol is run.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8699 (decision 15),
:8716 (decision 18), :18143;
inst/design/manual/benchmark_methodology.qmd:250, :257, :340, :346.

One final paired record with whole-unit run/sweep cells and a separately
reported fractional cell is proportionate. It need not become a new speed
study or a copy of the peer matrix. "Beyond its noise" still needs a frozen
numerical interpretation; the shared harness takes explicit per-cell bounds.
Decision 18 names synthesis gates, but not this additional cut timing gate.

Append to decisions 15 and 18, respectively:

> Register the cells, clock endpoints, repeat counts and checker before the
> first timing slot. Use the shared harness's at-least-eight alternating
> fresh-process pairs per cell and an A/A noise record; freeze numerical
> whole-unit bounds from that noise before observing candidate ratios. Report
> the fractional cell separately without a speed claim. Invalidate a window
> with a foreign R process under this cut's stricter host rule. Keep every
> attempt and require maintainer disposition for a retry.

> A missed whole-unit timing bound, invalid timing record, or missing required
> final-core/private evidence also returns to the maintainer; no selected
> subset, widened bound or silent waiver closes the cut.

## Coverage and limits

The following maps the binding clauses to their intended owners. A named
finding means the owner or acceptance is presently incomplete, rather than
the accepted clause being optional.

| Binding scope | Owner and assessment |
| --- | --- |
| Section 1 import: both lanes, raw bounds/positivity, exact OHLC, unchanged volume and admission policies, direct-seal parity, separate CSV boundary | LDG-3345/3346; explicit failing witnesses. Correct source seams. |
| Section 1 execution: final round only, spread/fee order, validity, risk, affordability, events and lots | LDG-3345/3347; good witnesses, but F1 corrects the false cross-arm invariant. |
| Section 1 identity: exact execution disambiguation, content-sensitive roots, unchanged Rule 5/instrument rule, current-only refusals | LDG-3347; correct rule-7 choice. F4 separates the later codec boundary; F5 narrows the claim about identities that change automatically. |
| Section 2 declaration/validation, prepare once, shared private hand-off, no public field/column/helper override, separate sizing basis uses same policy | LDG-3349/3350; the sizing basis is correctly left to the next cut. F3 removes the extra declaration; F4/F5 complete encoding and carriers. |
| Section 2 step-one arithmetic/diagnostics, raw targets, kept positions, exits/leavers/unavailable prices, weighted zero versus collapsed add | LDG-3350; explicit behavior cases except the weak raw-target owner in F8; F6 adds mixed-policy and diagnostic witnesses. |
| Section 2 identity/lifecycle, recorded recovery and plan/reopened disclosure | LDG-3349/3350/3352; F2 fixes evidence order and F4/F5 specify the durable/identity boundary. Disclosure is owned, but exact default/fractional wording remains to be installed and reviewed. |
| Section 3: digits 1..7, K, separately rounded operations, A, finite/range refusal without clamp, zero/underflow, maximal weighted and represented-delta add search | LDG-3348/3350; the oracle, boundary cases and four mutations give failing acceptance. No different grid, epsilon or cash guarantee is proposed. F6 concerns its diagnostic use, not the arithmetic. |
| Section 3 decision-price-before-risk scope and unchanged action threshold | Decisions 7/9/11, LDG-3350/3352; preserved and disclosed, with actionable and held-position cases. |
| Gate 5.1 price four arms, lanes, platforms, CSV and economic attribution | LDG-3345/3346/3347; F1/F7 repair attribution and frozen-reference handling. |
| Gate 5.2 sizing/native parity, both verbs/clocks, holdings, availability, scaled budgets, buys/exits/FIFO/terminal/reread | LDG-3348/3350; detecting case list. Compiled admission is missing an explicit acceptance (F8); mixed-call and fractional diagnostic checks are soft (F6). |
| Gate 5.3 changed-step identities and save/open/promotion/walk-forward/workers/recovery, exact-price version, current-only refusals | LDG-3347/3349/3350/3352; F2/F4/F5. |
| Gate 5.4 actual final-core private replay, causal membership/calendar/cost/account/cushion, native arithmetic, completion/coverage/zero/refusals and privacy | LDG-3351; explicitly owned. A missing replay or material failure cannot count as a pass. Counts/verdict stay public and detailed evidence private. |

Section 6's API naming, validation classes, explicit-one normalization, private
alignment, range refusal and bounded search have substantive proposed answers.
The inspection choice is improperly conditional (F3); config/codec markers and
the durable shape need a concrete answer (F4/F5); diagnostics need the corrected
units (F6). Disclosure has an owner but only a semantic outline: specify the
literal default description and how effective fractional IDs/steps are shown
on plan and reopened evidence in the patch. No new per-row field is needed.
The cut does not authorize a different price rule, step set or cash cap.

Decision 18's existing stops for an unattributed difference, one-bit oracle
disagreement, same-snapshot whole-unit drift and missed synthesis gates are
appropriate. Apply F9 to its additional timing/evidence obligations. The serial
workstreams, pre-edit base capture, pre-sizing oracle and workstream reviews
are otherwise sound; F2 is the concrete dependency contradiction. Cut 43's
frozen-reference discipline is a useful precedent, especially its explicit
fixture exceptions, but its memory/latency matrix need not be imported here.

## What was found clean

I read the cited current source, not just the search hits. The three product
rounding seams and the two test callers of price_round_digits are as described:
R/snapshot_adapters.R:123 rounds OHLC and volume before bounds;
R/availability-ingest.R:141 tests rounded positivity while :143 tests raw bounds
and :176 stores rounded OHLC; R/snapshots-seal.R:369 validates stored doubles;
R/cost-model.R:438 rounds last; R/fold-plan.R:138 checks raw and resolved price
validity before planning. The run and sweep resolver call sites at
R/backtest-runner.R:534 and R/sweep.R:1688 are current. The action threshold
constant at R/fold-loop.R:224 is unchanged by the proposed arithmetic.

No additional price_round_digits user was found in R/, tests/, tools/,
dev/bench/timing/, vignettes/ or man/. Other rounds in the searched tree have
different ownership: simulator volume, timestamp checks, display values and
explicitly rounded fixture inputs. For example,
dev/bench/timing/protocols/cut24-feature-1/workloads.R:50 constructs and rounds
its own bars; these are frozen workload inputs, not another importer or
execution rule to remove. Vignette price rounding at
vignettes/risk-and-cost.qmd:276 is presentation of a result. The number encoder
at R/snapshots-hash.R:82 is retained for instrument fields, as the Rule 5
instrument-section call at :373 shows; it is not an overlooked OHLC rounding
path. Its independent instrument-number reference stays as well. Removing all
round() hits would violate the cut's scope.

Rule 7 changes the existing store fingerprint without requiring a table change:
R/store-gate.R:3 discovers scalar schema/rule bindings and :183 checks the
current fingerprint before admitting a store. Config validation and registration,
saved-sweep validation, session validation and identity help all have existing
rule owners. Rule-number test consumers include the three files named in F7;
R/identity-reference.R:14 and man/ledgr_identity_fields.Rd:24 also need the
corresponding current text. Snapshot hash Rule 5 remains a separate domain.
The current spot-FIFO selector performs admission checks on the canonical fold
(R/fold-loop.R:99); F8 preserves and exercises that selector, not a second
execution engine.

The RFC notes are the right basis for this cut, with their stated limits.
The synthetic equity/tiny-price results, short-projection counts and raw-target
action evidence match dev/spikes/ws10-precision/probe_findings.md:15 and :35.
The grid/budget counts, quotient mutations, 82 bounded-search cases and 35
legacy controls match dev/spikes/ws10-precision/rounding_findings.md:8. The
draft correctly does not call the held-add witness a tested held-add prototype,
does not claim the full production projection was measured, and keeps the
final-core replay owed. Those aggregate notes are not fresh current-tree
measurements or independently available executable oracle records; LDG-3345
and LDG-3348 correctly require new detecting repository evidence. The bounded
search exception is stated and has a count/report owner; it must not be assumed
rare on all workloads merely because the earlier spike used fallback 82 times.

The plan keeps one fold core, the no-lookahead and seal/verification boundaries,
literal strategy-target ownership, the existing affordability tolerance and lot
semantics. The price-first order matches macro_plan.md:718 and :726. Separate
affordability policy, venue rules, public adapter promotion, the sizing-basis
cut and the final post-freeze lake rebuild stay with their existing owners.
There is no accepted-design concern to route to Type 2.

## What was run

- Read the brief, repository AGENTS.md, design index, relevant roadmap/RFC-cycle
  guidance, macro WS10 section, the accepted synthesis and maintainer decisions,
  four contract groups, tests/README.md, optimization rules, timing methodology,
  probe notes, Cut 43's form, Cut 44, both workstreams and all eight tickets.
- Used read-only Get-Content and rg searches/reads across the cited code, tests,
  fixture provenance and extractor, tools, timing protocols/records, vignettes
  and man pages; traced the run, sweep/worker, save/open, promotion,
  walk-forward, inspection and recorded-config reader paths described above.
- Attempted read-only git status/rev-parse. Git refused repository ownership,
  including with process-local safe-directory arguments. No global setting
  was changed. Read the worktree HEAD and referenced branch metadata directly;
  they name claude/ws10-records at the full reviewed commit recorded above.
  A clean working-tree status was therefore not independently established by
  git; conclusions refer to the inspected files.
- No R process, install, probe, test suite, package check or timing job ran.
  No private data, private research checkout or vendor source was opened.
  No branch change, commit or push was made. Only this report was written.
