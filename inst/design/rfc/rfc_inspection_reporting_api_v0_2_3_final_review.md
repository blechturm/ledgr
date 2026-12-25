# Inspection and reporting · Stage 8 final review

**REVISE · Type 1 · 2026-12-22.** Fresh Codex reviewer on `release/v0.3.0`
at `90fd1b91` plus working files. Codex drafted the brief for the maintainer.
The maintainer accepted the [brief framing](../rfc_cycle.md#briefs) and
all five findings on 2026-12-22. This review covers the files identified
by hash below. Stage 7 framing was accepted separately. D1, D2 and the accepted
native rules stand. The corrections below follow from those decisions, the
synthesis's own promises and existing contracts. No new design round is needed.

## F1 · A single test key can still give the wrong candidate

A colleague comparing candidates on a verified copy can see one candidate's
name beside another's held-out score and execution inputs. I reproduced this
on a temporary copy. The original selected `two` with `qty = 2`. Changing
only the fold's selected training key to the valid key for `one` gave a
successful verified snapshot open, session open and extraction. Both the
selection and extracted candidate said `one`. The extracted quantity was
**2**. There were nine selected training rows, nine test rows, one test key
and nine distinct test metrics. The training and test strategy fingerprints
disagreed. Both training pairs still belonged to the admitted grid.

[Section 3.5 and proof 6](rfc_inspection_reporting_api_v0_2_3_synthesis.md#L150-L156)
(lines 150–156, 252, 277) would let that case through. The
[writer](../../../R/walk-forward.R#L552-L581) carries both hashes into the
test role. [Linked-run verification](../../../R/walk-forward-inspection.R#L560-L599)
checks shared session identities. [Extraction](../../../R/walk-forward-inspection.R#L173-L203)
takes the training label at line 226 and both inputs from the run at lines
296–297. The [score key](../../../R/db-schema-current.R#L214-L229) cannot
enforce the cross-row agreement. Snapshot proof does not authenticate these
experiment rows.

Restore [v2's required-link refusal](rfc_inspection_reporting_api_v0_2_3_seed_v2.md#L224-L234).
On strict reads require the selected train evaluation, the sole recorded test
evaluation and the linked execution to agree on the effective pair wherever
those links are required. Refuse missing or contradictory required links
before comparison, degradation or extraction. Include the wrong-key witness
and a missing required link alongside the second-key test. Keep genuine
absence legal. A [none fold](../../../R/walk-forward.R#L888-L916) runs no
test and a [failed test invocation](../../../R/walk-forward.R#L735-L747)
can leave an intended ID with training rows only. Preserve the current train
score and missing selection score on a previous fold under the
[fold rule](../contracts.md#contract-execution-walk-forward-folds).
This check needs no grid payload on ordinary reads. [D2](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#L44-L55)
keeps the run authoritative for execution.

## F2 · Carry the comparison's qualifiers into the table

A researcher filtering `wf$candidate_comparison` can lose the criterion,
window and assumptions that qualify each score. [Section 3.2](rfc_inspection_reporting_api_v0_2_3_synthesis.md#L89-L95)
requires these in data. Lines 150–157 put the criterion and bounds in print
and omit the five valuation flags from the column list. A `DONE` row can
be frozen or use an assumed terminal value and still rank under
[selection status](../contracts.md#contract-promotion-selection-status),
lines 1054–1066. An absent score row and a present undefined score both
yield NA through [the current lookup](../../../R/walk-forward-inspection.R#L835-L842).

Make the applicable disclosures explicit in the comparison and its proof,
including train versus test scope, the recorded criterion, valuation flags
and distinctions among missing, undefined and withheld scores. Check a
filtered, truncated comparison with assumption-backed and absent evidence.
The [score projection](../../../R/valuation-summary.R#L505-L535) already
supplies flags where recorded. Preserve unknowns. No new evaluation follows.

## F3 · Apply the accepted seed rules in the field register

A recipient checking a promoted sweep against a walk-forward selection needs
to distinguish candidate draws from pulse draws. The [register](rfc_inspection_reporting_api_v0_2_3_native_fields.md#L139-L150)
keeps `seed_contract` and an optional `pulse_seed_contract` on `source_sweep`.
That describes [today's writer](../../../R/promotion-context.R#L195-L218)
and [reproduction key](../../../R/sweep.R#L680-L695). [Native Section 3.5](rfc_native_representation_v0_2_3_synthesis.md#L139-L144)
and its version map at line 289 retire that overload in cut 1. Amend the
map or override it in inspection Section 3.3. Both scopes require distinct
candidate and pulse markers on the bound evidence, including promotion.
Do not defer those markers to the remaining cut 2 record changes.

## F4 · Close two gaps in the summary checks

- A forwarding wrapper can supply `summary(bt, "bogus", what = "actions")`.
  [Lines 50–57 and 248](rfc_inspection_reporting_api_v0_2_3_synthesis.md#L50-L57)
  require refusing a metric override but specify only the context and rate.
  The second argument binds to `metrics` and bypasses the dots check.
  Retain [the standard-only rule](../../../R/backtest-results.R#L186-L199)
  before focused dispatch. Check both named and positional overrides, while
  allowing the forwarded defaults chosen in Section 3.1.
- A report author must be able to reprint a saved summary offline. Closing
  both objects at line 249 cannot detect a hidden reread. The
  [durability contract](../contracts.md#contract-persistence-durability),
  lines 2018–2023, permits reads after close. Today's reading method printed
  60 lines after both closes in the control below. Require zero store
  entries on reprint and exercise a summary with its store unavailable.
  At lines 62 and 89 correct the explanation for the fields. Assignment
  preserved the metric attributes. Subsetting and flattening dropped them.

## F5 · Complete the contract map and evidence counts

A reader following the amended contracts would still be directed to retired
functions and a removed inventory column. Extend [Section 8](rfc_inspection_reporting_api_v0_2_3_synthesis.md#L269-L279)
to retarget the [calendar](../contracts.md#contract-availability-activation-and-calendar)
(line 1367), [price basis](../contracts.md#contract-availability-units-and-universe)
(1405), [availability disclosure](../contracts.md#contract-availability-disclosure)
(1468), [fold evidence](../contracts.md#contract-persistence-fold-evidence)
(1961) and [corporate actions and valuation](../contracts.md#contract-result-corporate-actions)
(3470–3526). Cover [run discovery](../contracts.md#contract-persistence-run-discovery)
(2070–2086) for the schedule replacement and invalid-row flag. The overstated
candidate key claim is in [execution identity](../contracts.md#contract-execution-identity)
(805–807). The [key builder](../../../R/walk-forward-identity.R#L143-L162)
binds the resulting seed. Fold and role need not produce different keys.

Correct line 101 before using it as a parity checklist. The seven projected
fields omit **eleven** base payload fields. These comprise four window
endpoints, terminal status, two last instants, completeness and three
exposure fields. The [producer](../../../R/availability-economics.R#L363-L390)
and [register](rfc_inspection_reporting_api_v0_2_3_native_fields.md#L172-L183)
agree. With both presence flags the block has 20 fields. No register
field needs dropping. At line 155 the one-ninth row count holds for intact
[nine-metric evaluations](../../../R/walk-forward.R#L997-L1041) only.
It establishes no memory bound.

## Independent checks and limits

Reviewed working-file SHA-256 values before corrections

| File | SHA-256 |
| --- | --- |
| Inspection synthesis | `a17e05b6463c8a5f834d4aaa59b217a383256b8ddcbf21acdffd996e0e1a0aa8` |
| Field register | `580cd181f5b9bee350e4b648b7901a204b4676a452bbeb6ded7ca3d94c346afc` |
| Amended native synthesis | `8a3cf34c5e01c98d983aa1a3bd3b473a652de04c093731edc8af5403cf3cff3f` |

I read both seeds, the response, its review, the decisions, the register,
the synthesis and the native synthesis including Amendment 1. I checked
the live [pipeline](README.md#inspection-reporting-api), [decision index](../decisions.md#walk-forward-grid)
and [cut order](../ledgr_v0_2_3_spec_packet/macro_plan.md#representation-order).
The 45 physical names exactly match the [18-table catalogue](../../../dev/audit/ws11a/json/evidence.txt#L93-L139).
I traced the [point filter](../../../R/diagnostic-decoder.R#L709-L723),
[execution lookup](../../../R/availability-results.R#L784-L806), [preparation transaction](../../../R/run-resume.R#L26-L57)
and [session transaction](../../../R/walk-forward.R#L1125-L1142).
D1 retires exactly three exports. The [D2 change table](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md#L62-L76)
and [native Section 13](rfc_native_representation_v0_2_3_synthesis.md#L358-L417)
preserve one grid per published session, bounded verification, explicit
access, the existing version sequence and copied-file and cost proofs.
I found no separate defect in that amendment. Approval of inspection names
and Stage 9 routing remain pending.

Windows R 4.6.1, checked WS95 ledgr 0.3.0, UTC, debug on. All 148 R files
matched the checked source by `readLines()`. Set `R_LIBS` to the absolute
`.tmp/indicator53-24299/ws95/ledgr.Rcheck` path and use the Windows 4.6 user
library. With `Rscript --vanilla` I reran [probe.R](../../../dev/spikes/inspection_reporting/probe.R)
and [probe_fields.R](../../../dev/spikes/inspection_reporting/probe_fields.R).
The cash count, Jan 6 to Jan 7 association, guarded subset (one versus
three rows), stopped account, lost attributes on transformation, 27 by 28
score table and live versus reopened empty fingerprints reproduced.

For F1 use `LEDGR_INTERNAL_DEBUG=1` before loading ledgr, a fresh temporary
DuckDB path `db` and [capture.R](../../../dev/audit/ws11a/capture.R) lines
75–78, 176–184, 284, 329–330 and 334. Take the unique training key for
label `one`, close the test handle and snapshot, then copy the file to a
second temporary path. On that copy only, bind the key to
`UPDATE walk_forward_folds SET selected_candidate_key = ?` in the one-fold
fixture. Disconnect, open with `verify = TRUE`, open the original session ID
and compare `wf$selected` with `ledgr_candidate(wf, 1)`. The unchanged seeded
control had matching strategy hashes and different train and test keys.
For F4 call `summary()` on the closed test handle of that unchanged control.
A scratch S3 method with the proposed formals confirmed `wh` lands in dots.

These checks concern current readers and evidence. I did not implement the
proposal, qualify layouts, re-run the full gallery or measure usability or
performance. The preparation state matrix, ambiguity witnesses, per-field
round trips and product-store proofs remain with the receiving cuts.
