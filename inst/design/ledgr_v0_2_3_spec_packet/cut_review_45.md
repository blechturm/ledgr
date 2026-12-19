# Cut 45 cut review: optional sizing basis

Date: 2026-12-19
Mode: Type 1
Reviewer: Codex (GPT-6), independent clean-context session
Reviewed commit: 5d50665813d22267c1176de475fdb8696fb44d50
Brief provenance: drafted by Claude; the brief states that the maintainer has
not read it or the cut. This review remains provisional pending the
maintainer's reading of brief and response together, under
inst/design/rfc_cycle.md:356.

Verdict: CHANGES_REQUIRED

The accepted direction does not need redesign on the evidence inspected.
The draft needs a concrete account of the weight-dependent hand-off,
concrete refusal messages, several detecting acceptance items, and a
consistent timing obligation. Findings concern the cut, not an implemented
product defect. No cut text was patched in this review.

## Findings

### F1 - The proposed line split does not yet specify the weight-dependent hand-off

Severity: high. Blocks: yes.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9108,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9123,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19626,
R/strategy-helpers.R:416, R/strategy-helpers.R:472,
R/strategy-helpers.R:608, R/strategy-helpers.R:657,
R/strategy-helpers.R:781.

The resolver is described as the current lines 413-638, and preparation
passes resize IDs before weights exist. Those lines currently validate
actual amounts, choose the ID-matching path from their names, and compute
positive_weights, needs_base and base_origin from their values. The sizer
then uses positive_weights. A resolution made with placeholder weights
cannot simply be handed to the current tail when actual weights arrive.
For example, preparing with positive placeholders and consuming all zeros
would retain the positive selection and the wrong capital_base_origin;
preparing with zeros would omit positive sizing on consumption.

There is a second hand-off inside the proposed boundary: rebalance
classification writes liquidation target values and sizing columns before
line 638 (R/strategy-helpers.R:529 and R/strategy-helpers.R:539); adjust
does the same for exits at R/strategy-helpers.R:582. The payload must retain
that classification without invoking trial sizing. Quantity-step digits
are aligned at R/strategy-helpers.R:442 and used at :702 and :733; carrying
only a base and resize IDs is insufficient. None of these facts prevents
the accepted shared resolver. They prevent treating this as an unqualified
contiguous extraction with a fully reusable pre-weight state.

Exact replacement for decision (3), retaining its number:

> (3) Resolver placement and hand-off. Keep one private classification,
> reservation and base resolver in R/strategy-helpers.R, shared by both
> bare verbs and ledgr_adjust_basis(). Preserve the bare entry's existing
> validation and refusal order, including amount validation, the
> positive-weight-dependent default/required capital-base decision and
> its origin metadata. Preparation supplies validated resize IDs and its
> required explicit capital base; it does not invent desired weights.
> The private resolution carries the decision axis, matching/index state,
> positions, holding values, closes, aligned quantity-step digits,
> weighted/addition IDs, keep/leaver/exit classification, reservation,
> additions and resolved base. Carry classification's liquidation masks
> or equivalent primitive state to the sizer. Consumption validates and
> aligns the actual weights, derives their zero/positive masks and the
> corresponding origin metadata, then sizes once from the stored
> resolution. Do not retain masks or metadata derived from placeholder
> weights, and do not resolve classification, reservation or base again.
> Preserve the existing plain-operand matching gates and fallback on the
> bare paths. Final sizing preserves operation order, including
> weights * invest_fraction * base, the unavailable-price guard against
> base, quantity steps, targets, notes and evidence. Preparation calls no
> sizer and constructs no trial target.

Add this acceptance item to LDG-3355, and make LDG-3357's stored-resolution
scope refer to this hand-off:

> Record the resolver/sizer fields and their axes. Demonstrate the bare
> paths against the base build for positive, mixed and all-zero weights,
> omitted and supplied capital bases, keep/leaver and exit liquidations,
> the plain and fallback ID-matching cases (including the 32-ID boundary),
> and whole-unit and fractional sizing. Compare origin and sizing
> attributes as well as named quantities, notes and refusal order. At
> basis consumption the actual weights determine zero/positive masks and
> origin metadata; all-zero consumption with bound exits matches the
> explicit bare counterpart. Reuse existing witnesses where they detect
> these properties; do not create per-ticket tests.

### F2 - Section 6's concrete messages are still delegated to implementation

Severity: medium. Blocks: yes.

Evidence: inst/design/rfc/rfc_portfolio_construction_v0_2_3_synthesis.md:255,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9168,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9178,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19644,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19681.

The class allocation is mostly concrete and reuses appropriate existing
classes. "Each with its own message" is not the concrete messages the
synthesis hands to the cut. The acceptance items check classes only. Also
qualify "every consumption refusal": existing weight-validation and final
sizing conditions must not accidentally be converted to the new class.

Exact replacement for the end of decision (9), starting at "New: one class":

> New: ledgr_invalid_adjust_basis (also
> ledgr_invalid_strategy_helper) for basis admission refusals, with these
> messages: non-basis, "`basis` must be a ledgr_adjust_basis object.";
> other context, "`basis` was prepared from a different pulse context.";
> differing weight set, "`weights` must name exactly the basis
> instruments."; competing arguments, "With `basis`, do not supply %s."
> where %s lists the supplied competing argument names in signature
> order; positive weight on zero budget, "Positive `weights` cannot
> consume a zero-budget basis." Existing malformed-weight and final
> sizing refusals keep their existing classes and messages. New
> preparation messages are: invalid native context, "`ctx` must be a
> native prepared ledgr_pulse_context with a pulse lookup environment.";
> malformed character selection, "`instruments` must contain at least one
> unique, non-missing, nonempty instrument ID."; selected short,
> "Cannot resize short-held instruments: %s." with IDs in selection
> order. The existing history consistency, axis, eligibility, exit,
> fraction, overlap and required-mark messages are reused at their owning
> checks. A missing or NULL capital_base refuses with
> ledgr_invalid_strategy_helper and "`capital_base` must be
> "total_equity" or "remaining_equity" for ledgr_adjust_basis()."

Add to LDG-3356 and LDG-3357's refusal acceptance items:

> Check the decision (9) class and message detail for each refusal;
> distinguish basis admission from ordinary malformed weights and final
> sizing refusals. The bare path retains its existing messages.

### F3 - Several bound properties have only an indirect evidence owner

Severity: medium. Blocks: yes.

Evidence: inst/design/rfc/rfc_portfolio_construction_v0_2_3_synthesis.md:136,
inst/design/rfc/rfc_portfolio_construction_v0_2_3_synthesis.md:195,
inst/design/rfc/rfc_portfolio_construction_v0_2_3_synthesis.md:225,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9125,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19650,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19675,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19686.

The missing or soft acceptance witnesses are:

- D3 and Section 4.3: production-basis consumption with no sizing close,
  the skipped-held-exposure guard, and ordinary sizing evidence/notes
  exactly once. LDG-3356 checks a stale mark in the quote; LDG-3357 checks
  parity on two fixtures. Neither explicitly requires a basis case that
  exercises this guard. WS75 mentions unavailable prices and scaled
  budgets for the unchanged bare verbs, not this new consumption case.
- Section 4.3: silence on every preparation/consumption refusal. The
  explicit consumption silence assertion is limited to zero budget.
- D2's observations-not-setters rule: the private-attribute decision has
  no acceptance item that changes readable elements and checks that
  consumption still uses the original resolution.
- Section 3: no hash, snapshot/store access, value-matrix copy/refetch or
  new per-pulse witness allocation, and requested book work bounded by
  the decision axis. LDG-3356 explicitly owns no history-cell read and
  the unused path, but leaves the remaining limits to a general synthesis
  citation. These need a recorded source inspection, not source-reading
  test code or a new observer.

Exact additional acceptance item for LDG-3357:

> Exercise a production basis with a held resize ID valued by a
> permissible stale mark but lacking a sizing close, alongside a priced
> resize ID. Check the prepared denominator by hand, then the native
> skipped-held-exposure scaling against the resolved base, without a
> second reservation or weight redistribution. Check full named
> quantities, sizing fields and reason codes independently as well as
> against the bare call. Preparation and every admission refusal leave
> sizing notes unchanged; successful consumption produces the ordinary
> sizing evidence and skip disclosure once. Mutating each readable basis
> element leaves consumption on the original private resolution.

Exact additional acceptance item for LDG-3356:

> Record a source inspection of preparation and its hand-off: book work
> is bounded by the current decision axis apart from existing history
> identity metadata checks; no numeric history scan, value-matrix copy,
> refetch, hash or snapshot/store access occurs, and no new per-pulse
> identity witness is allocated. The unused callback path adds no context
> preparation, materialization or diagnostic work. Keep behavioral tests
> within tests/README.md; no source-inspecting test or general observer.

The bare verb is a useful differential witness for the binding, but it
shares the new resolver and sizer with the basis and therefore cannot be
the sole correctness oracle. The draft's hand-computed quotes and retained
base figures are good independent checks. Make the division explicit by
replacing decision (10)'s oracle sentences with:

> Independently computed arithmetic beside the test and unchanged frozen
> base records establish expected budgets, current weights, named
> quantities and diagnostic meanings. The bare call on the same public
> context, explicit resize weights, capital base, fraction and exit mask
> is an additional differential witness of binding and parity; it is not
> the sole oracle for the shared resolver or sizer. Tests do not obtain
> expected resolved inputs by calling the candidate resolver. No
> expectation is recorded from the candidate.

Extend decision (14) with:

> A failed or missing required acceptance witness, a forbidden preparation
> side effect, or a quote/consumption result that disagrees with its
> independent arithmetic also stops the cut for maintainer disposition.
> A distinct bare-verb defect keeps its reproducer and contracted
> expectation and receives a separate owner under M1.

### F4 - Timing is both described as ungated and given a new numerical gate

Severity: medium. Blocks: yes.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9201,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9265,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19724,
inst/design/rfc/rfc_portfolio_construction_v0_2_3_synthesis.md:235,
dev/bench/timing/protocols/cut44-precision-1/protocol.md:26,
dev/bench/timing/protocols/cut44-precision-1/protocol.md:49,
dev/bench/v0_2_3_cut44_precision/timing/bounds.csv:2.

An end-to-end record for the touched bare strategy path is proportionate
and satisfies the file-level review obligation. Eight alternating pairs
are the shared harness's ordinary paired protocol, not an objection.
However, "reported and not gated" followed by a mandatory 1.03 return is
a gate in effect. Cut 44 really did freeze 1.03, but for named Cut 44
workloads from its own A/A record, not for arbitrary future cells.

Also, "base against final candidate ... one basis cell" has no specified
base-arm program: the base has no production basis. It must not silently
time a prototype as if it were the same capability or comparable work.
An invalid/missing timing record is absent from decision (14)'s stopping
list. This is a cut-record problem, not a reason to reopen the accepted
optional API design.

Exact replacement for decision (12):

> (12) Timing. Record end-to-end timing for the changed bare-verb strategy
> path under the file-level review_obligations, using one Cut 45 protocol
> folder in the shared harness. Register the two bare-verb run cells,
> clock endpoints, input/work identity, repeats and host conditions
> before the first slot; retain at least eight alternating fresh-process
> pairs per cell and every attempt. Section 4.4 adds no separate
> sizing-basis timing gate. Do not import Cut 44's cell-specific 1.03
> bound. If a basis cost observation is retained, report it separately
> with its actual comparator and work difference stated: the base build
> has no production basis. No speed claim. The window waits for the
> maintainer's word that the machine is free. Missing or invalid timing
> evidence returns to the maintainer; no selected subset or silent waiver
> closes the obligation. Any proposed numerical performance gate beyond
> existing obligations needs an explicit maintainer disposition and a
> registered applicable protocol before measurement.

Replace LDG-3358's timing acceptance with:

> The decision (12) protocol and complete valid end-to-end record exist,
> identify the actual programs and work compared, and keep every
> attempt. Any optional basis observation is separate and descriptive.
> No Cut 44 bound is applied to an unregistered replacement cell, no
> separate sizing-basis timing gate is introduced, and no speed claim is
> made. Missing or invalid evidence returns to the maintainer.

### F5 - Contract publication is assigned later than the cut's own rule says

Severity: low. Blocks: no, provided corrected before implementation.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9210,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19661,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19706.

Decision (13) requires contract text in the ticket that makes it true,
but the full optional behavior lands in LDG-3357 and its contract bullet
is assigned to LDG-3358. The serial dependencies are otherwise sound.

Exact addition to LDG-3357's scope:

> Install the optional-basis bullet in contract-availability-targets and
> the consuming verb's argument help with the passing implementation.

Replace LDG-3358 scope (a) with:

> (a) Verify the installed optional-basis contract bullet against the
> final build and put it to the maintainer at close.

## Coverage and what was clean

The following is the clause-to-ticket audit, not a claim that draft
acceptance has already passed. "Soft" identifies the gaps above.

| Accepted requirement | Owning ticket and detecting acceptance |
| --- | --- |
| D1 native context; nonempty unique eligible resize IDs; character/native matrix; selected-short refusal | LDG-3356 quote and input-refusal items |
| D1 admitted IDs and matrix consistency without reading numeric cells | LDG-3356 quote, malformed-history and preparation items; remaining resource limits are soft (F3) |
| D1 required base, fraction, aligned exit, overlap, exact keeps, absolute reservation including shorts/nonmembers/exclusions | LDG-3356 hand-computation and refusal items |
| D1 denominator, ordered actual current weights, unheld zero, no normalization/cash ID | LDG-3356 hand-computation item on both bases |
| D1/M2 valid zero, NULL weights, required marks and permitted stale marks | LDG-3356 zero/mark item; quote-refusal boundary fixtures explicitly allowed |
| D2 exact set/reorder; no missing-weight inference; four competing inputs including explicit defaults/NULL | LDG-3357 parity and refusal items |
| D2 context reference identity, same-time independent inspection, later live pulse | LDG-3357 refusal item; readable observations remain soft (F3) |
| D2/M1/M2 whole zero-budget refusal; all-zero/exits; unchanged omitted/NULL path | LDG-3357 direct-control and refusal items |
| D3 shared resolution and existing sizing arithmetic, prices, steps and authority | LDG-3355 split and LDG-3357 parity; hand-off needs F1, guard/disclosure witness needs F3 |
| Section 3 turnover and rotation authoring, full/partial/band/causal-state composition; direct defaults | LDG-3354 retains all five exercises; LDG-3358 executed teaching; WS75 hand review |
| Section 3 no new execution path, context field, dependency, stored basis/identity/format | Cut out_of_scope and identity record; preparation cost/access limits need the explicit inspection item in F3 |
| Section 4.1 controls and cold reading of basis witnesses | LDG-3354 rerun, LDG-3358 teaching, WS75 by-hand quote and composition review |
| Section 4.2 quantities/fills/diagnostics; DROP, cap, missing EEE/DDD cash refusal; inputs/lifetime/shorts | LDG-3356 and LDG-3357 acceptance, WS75 review; concrete messages need F2 |
| Section 4.3 zero/base/marks and bare transfer | LDG-3356 and LDG-3357 explicit items; silence and once-only no-close consumption need F3 |
| Section 4.4 scheduled run, sweep/promotion, walk-forward route, comparable outputs, no source-hash oracle | LDG-3357 final item and WS75 review; shape/unused-path checks in LDG-3355/3356; timing needs F4 |

Source facts checked by reading their bodies:

- The source ranges in measured input (b) correctly identify the existing
  validations, classifications, reservation, base, price/step sizing,
  additions, notes and evidence. F1 qualifies the proposed extraction,
  not those line addresses. Both public verbs call ledgr_target_size()
  (R/strategy-helpers.R:351 and R/strategy-helpers.R:393).
- Decision (5)'s quote agrees with native adjust's base for the same
  resize and exit sets with no additions: preserved excludes resize
  IDs, exits clear preserve, reservation is sum(abs(values)), remaining
  equity is max(0, equity - reserved - additions), and additions are zero
  here (R/strategy-helpers.R:582, :592, :600, :634). The investment
  fraction belongs in the quote; the final weighted arithmetic and guard
  must remain as written at :672 and :690. A sizing close is separate
  from the risk mark used by holding_value (R/pulse-context.R:160).
- The fold allocates a fresh lookup at every pulse-context call
  (R/fold-loop.R:259, :263, :440). The notes environment is run-long
  (R/fold-loop.R:126). Inspection reaches that same fold and captures
  its context (R/pulse-snapshot.R:416, :446, :465). Sweep workers reach
  candidate execution and the same fold (R/sweep.R:1655, :1513, :1861).
  Walk-forward training uses sweep_window, and a new test execution uses
  run_window (R/walk-forward.R:604, :1172); committed runs call the same
  fold at R/backtest-runner.R:743 and R/fold-engine.R:223. There is no
  production lookup reuse across those pulse/inspection contexts.
  The fixture constructor intentionally passes its shell's existing
  lookup into its final builder (R/pulse-context.R:60, :64), and the
  refresh helper can mutate that lookup (:476). That is not another live
  pulse; it is consistent with the accepted non-authentication limit.
- History consistency reads native identity metadata, dimensions and
  dimnames, and returns metadata without scanning numeric matrix cells
  (R/history-frame.R:1402, :1418, :1428). A class-preserving relabel no
  longer matches recorded dimnames and refuses. align_weights uses that
  check at :1767; the subset method drops provenance at :1574. The
  response probe explicitly exercises a relabel at
  dev/spikes/portfolio-sizing-basis/response_review_probe.R:59.
- Preflight consults ledgr's exports, rather than a fixed allowlist of
  ledgr function names (R/strategy-preflight.R:755, :777). No extra
  public-function registry is required by this cut.

The measured inputs are appropriate for this bounded cut: two workflows
actually depend on the denominator before choosing weights, while three
controls demonstrate ordinary composition. The probe's trial target and
value-equality lifetime shim are expressly prototypes
(dev/spikes/portfolio-sizing-basis/probe.R:80, :93, :111), not proof of
production silence, identity or parity. The draft appropriately schedules
new production evidence and a base rerun before product edits. The seed
and response-review records support the historical installed Cut 30
attribution and success markers
(inst/design/rfc/rfc_portfolio_construction_v0_2_3_seed.md:45,
inst/design/rfc/rfc_portfolio_construction_v0_2_3_response_review.md:103).
The worked budgets/targets and failed-sale controls are present in
probe.R:290, :304, :331 and :341; the transfer and distinct lookup checks
are in response_review_probe.R:22 and :29. No new measurement is asserted
by the draft. The NMOF/quadprog distinction is correctly disclosed.

The test locations are existing contract topics. A small synthetic-book
helper, deterministic estimator inputs, independent arithmetic and
unchanged frozen fixtures fit tests/README.md:32, :40 and :85 and
AGENTS.md. A shared candidate bare call alone would not satisfy :40;
F3 preserves its differential role while making the independent oracle
explicit. No new test file, per-ticket test requirement, candidate-derived
fixture or silent weakening is warranted.

The serial chain LDG-3354 -> LDG-3355 -> LDG-3356 -> LDG-3357 -> LDG-3358
puts the baseline/inventory before edits and the shared resolver before
both consumers. The single workstream is coherent. The close review,
independence and third-round escalation match the file-level governance;
there is no ratio gate. F5 is the only publication-order inconsistency
found. Required help, condition reference, pkgdown index, NEWS, executed
teaching, pipeline/bridge/macro-plan updates and final package checks all
have owners. The future sleeve, shorting, precision, affordability,
learned-policy and incremental-session routes stay outside this cut. No
accepted API spelling, mark rule, zero behavior, context identity or
competing-input rule is legitimately reopened by these findings.

## What was run

- Read the brief and performed repository-relative source/document
  inspection with Get-Content and rg, including Cut 44's cut entry,
  Cut 45, WS75, the five tickets, accepted synthesis/M1-M3, WS10,
  contracts, test rules, optimization rules, RFC evidence and the Cut 44
  timing protocol/bounds.
- Verified the reviewed commit from worktree HEAD metadata. Read-only
  git status/log attempts were refused by Git's unsafe-repository check,
  including attempts with a per-command safe.directory setting. No Git
  configuration was changed and no successful status/diff is claimed.
- No R probe, installation, test suite, package check, rendering or timing
  job was run. No private data was opened. Only this report was written;
  no product/ticket edit, commit, push or branch change was made.
- Checked the report for non-ASCII text and home/private path strings;
  none were found.
