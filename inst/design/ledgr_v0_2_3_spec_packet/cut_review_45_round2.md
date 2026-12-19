# Cut 45 cut review, round 2

Date: 2026-12-19
Mode: Focused Type 1
Reviewer: Codex (GPT-6), clean-context session, not the round 1 author
Reviewed commit: 987f075b1d5261cab2fa316c5bb9134432fabc11
Brief provenance: drafted by Claude. The brief says the maintainer has not
read it, the cut or the round 1 report. This review remains provisional
until the maintainer reads brief and response together and accepts the
framing, under inst/design/rfc_cycle.md:356.

Verdict: PASS_AFTER_PATCHES

The revision applies all five findings' requested text in full. Three
bounded cut-text corrections remain below, including defects in the round
1 recommendations themselves. Apply them before acceptance. They need no
further cut review if applied exactly; none changes the accepted design.
No product or ticket text was patched in this review.

## Findings

### R1 - A predecessor ticket requires consumption introduced by its successors

Severity: medium. Blocks: yes, until patched.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19687,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19693,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19704,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19757,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9300.

F1's acceptance item was copied exactly into LDG-3355, as requested, but
its consumption sentences require the production basis from LDG-3356 and
the consuming argument from LDG-3357. LDG-3355 promises no public change.
In the binding serial order it cannot pass those sentences before its
successors. Omitting consumption would leave the item unmet; treating an
absent basis branch as passing would make that part vacuous. This is an
ownership error in round 1's recommendation, not an incomplete copy.

Replace LDG-3355's last acceptance item with:

> Record the resolver/sizer fields and their axes. Demonstrate the bare
> paths against the base build for positive, mixed and all-zero weights,
> omitted and supplied capital bases, keep/leaver and exit liquidations,
> the plain and fallback ID-matching cases (including the 32-ID boundary),
> and whole-unit and fractional sizing. Compare origin and sizing
> attributes as well as named quantities, notes and refusal order. Reuse
> existing witnesses where they detect these properties; do not create
> per-ticket tests.

Add this acceptance item to LDG-3357:

> At basis consumption the actual weights determine zero/positive masks
> and origin metadata; all-zero consumption with bound exits matches the
> explicit bare counterpart, including origin and sizing attributes,
> named quantities, notes and sizing evidence. Reuse existing witnesses
> where they detect these properties; do not create per-ticket tests.

### R2 - The consumption acceptance still assigns the new class too broadly

Severity: low. Blocks: yes, until patched.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9211,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9219,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19780,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19790,
R/strategy-helpers.R:418, R/strategy-helpers.R:810,
inst/design/contracts.md:1606.

Decision (9) correctly limits ledgr_invalid_adjust_basis to admission and
preserves ordinary malformed-weight and final-sizing conditions. The old
acceptance still begins "Each consumption refusal ... with class
ledgr_invalid_adjust_basis". Its enumerated cases are admission cases,
but its universal wording contradicts both the decision and the next
acceptance item. For example, an exact-set vector containing a negative
weight must retain ledgr_invalid_strategy_type; quantity-step overflow
retains ledgr_quantity_step_out_of_range. No existing product refusal has
actually been re-classed in this documentation-only revision.

Replace the opening of that acceptance item, through its colon, with:

> Each basis-admission refusal has a witness with class
> ledgr_invalid_adjust_basis:

Keep the enumerated cases and the following malformed-weight/final-sizing
acceptance unchanged.

### R3 - Two preparation refusals have no applicable existing message

Severity: medium. Blocks: yes, until patched.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9173,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9187,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9226,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19723,
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19728,
R/history-frame.R:1404, R/history-frame.R:1408,
R/history-frame.R:1439, R/strategy-helpers.R:592,
R/strategy-helpers.R:598, R/strategy-helpers.R:680,
R/strategy-helpers.R:887,
inst/design/rfc/rfc_portfolio_construction_v0_2_3_synthesis.md:255.

F2's replacement was copied in full, but "existing ... messages are reused
at their owning checks" does not settle these new boundaries:

- An intact native history frame must refuse as an instrument input.
  The existing consistency check accepts such frames; its admission
  message explicitly permits a "history frame or matrix". There is no
  existing matrix-only admission message to reuse here.
- A held resize ID needs a finite holding_value at preparation even
  when it has a good sizing close. It is excluded from preserved IDs,
  and it is not a skipped ID in this example. The existing "Cannot
  preserve" and "Cannot keep skipped" messages belong to different
  checks. The synthesis explicitly requires this additional quote check
  (synthesis:93). It may use the permitted boundary fixture.

Their classes are already allocated correctly. Their concrete messages
remain delegated to implementation, so the added message acceptance has
no specified expected detail for these cases. This was missed in round 1.

Replace decision (9)'s sentence beginning "The existing history
consistency" and ending "owning checks." with:

> For an instruments input that is neither character IDs nor a native
> ledgr_history_matrix, refuse with ledgr_invalid_history_result (also
> ledgr_invalid_args) and "`instruments` must be character instrument IDs
> or an intact ledgr_history_matrix." On the native matrix path, reuse
> ledgr_history_require_consistent() and its existing classes and
> messages. For a held resize ID without a finite holding_value,
> preparation calls ledgr_target_sizing_abort() with "Cannot quote held
> resize `%s` without a permissible valuation mark." and instrument_id
> set to the first such ID in selection order. Existing preserved-mark,
> axis, eligibility, exit, fraction and overlap checks retain their
> existing classes and messages. Bare-verb checks remain unchanged.

The existing LDG-3356 class-and-message acceptance then owns both messages;
no new test file or observer is needed.

## Resolution audit and what was clean

| Round 1 finding | Revision 2 result |
| --- | --- |
| F1 | Decision (3) is replaced in full at tickets.yml:9134. LDG-3355 has the full added item at :19687, and LDG-3357 explicitly uses the hand-off at :19763. The hand-off is coherent; R1 corrects the acceptance ownership requested by round 1. |
| F2 | The complete replacement is at tickets.yml:9210, and both refusal acceptance additions are at :19734 and :19790. R2 corrects the surviving universal wording; R3 completes two cases the replacement missed. |
| F3 | Both additions are present in full at tickets.yml:19743 and :19795. Decision (10)'s independent oracle is at :9240 and decision (14)'s full stopping extension at :9282. |
| F4 | Decision (12) and LDG-3358's timing acceptance are replaced in full at tickets.yml:9260 and :19840. They agree: registered bare-verb comparisons, all attempts, no imported Cut 44 bound, optional basis observations with their actual comparator, and missing/invalid evidence returned to the maintainer. |
| F5 | LDG-3357 installs the contract and consuming help at tickets.yml:19764; LDG-3358 verifies the contract at :19823. Sequencing is updated at :9302. LDG-3358's old title is stale, but its explicit scope now gives the correct owner. |

The changed hand-off agrees with decisions (4)-(8). Private state, rather
than readable observations, drives consumption. Preparation supplies IDs
and an explicit base without placeholder weights or trial sizing. Actual
weights supply the zero/positive masks and origin metadata at consumption;
classification, reservation and base are retained. The quote remains
fraction times the native base, with absolute reservation of other held
positions and no reservation for exits. The final sizer retains
weights * invest_fraction * base, the guard against base, aligned quantity
steps, liquidation evidence and ordinary disclosures once
(R/strategy-helpers.R:592, :608, :634, :672, :690, :702, :779).

Decision (6)'s identity witness remains the existing per-context lookup
environment. The fold creates it inside pulse_context(), and the context
stores it (R/fold-loop.R:259, :263; R/pulse-context.R:30). No new identity
witness, execution branch, stored format or dependency is proposed.
History metadata validation can avoid a value scan
(R/history-frame.R:1418). The source-inspection acceptance properly owns
the additional resource restrictions without source-reading tests.

The new messages otherwise fit the neighboring helper messages: named
arguments use backticks, object/type and numerical refusals have distinct
messages, competing arguments follow the existing signature order
(R/strategy-helpers.R:387), and the new class inherits the helper class.
Missing/NULL required capital_base is a new preparation refusal; the bare
verb's NULL/default behavior and its existing class vectors remain intact.

The added guard witness can fail on a wrong denominator, repeated
reservation, redistribution or missing scaling; independent quantities,
sizing fields and reason codes supplement shared-code parity. Readable-field
mutation and refusal silence also have observable outcomes. Apart from
R1's unavailable predecessor witness and R3's unspecified message details,
I found no acceptance item that becomes vacuous in this revision.

The serial baseline -> resolver -> preparation -> consumption -> final
verification route remains appropriate after R1. The accepted M1-M3,
WS10 ordering, teaching, whole-suite/debug comparison and package-check
owners are preserved. No additional acceptance blocker or Type 2 concern
was found within this focused review.

## What I ran

- Read the brief, round 1 report and supplied round 1-to-2 diff, then
  inspected the current Cut 45, WS75 and all five tickets with Get-Content
  and rg. Cross-checked the accepted synthesis Sections 2-4, 6-7, M1-M3,
  WS10, contract-availability-targets and valuation rules, AGENTS.md,
  tests/README.md, optimization rules/seven shapes, and the cited helper,
  history, context and fold source.
- Verified the full reviewed commit from worktree HEAD metadata. Used the
  supplied diff; no successful Git status/diff is claimed.
- Ran no R process, install, test suite, package check, rendering or timing
  job. Opened no private data. Wrote only this report; no commit, push or
  branch change.
- Checked this report for non-ASCII text and home/private path strings.
