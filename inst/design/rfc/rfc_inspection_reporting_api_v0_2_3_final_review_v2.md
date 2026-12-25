# Inspection and reporting · Focused Stage 8 verification of revision 2

**REVISE · Type 1 · 2026-12-22.** F1 remains open for a recorded test whose
scoring failed. F2–F5 pass. This is a correction within the
[accepted findings](rfc_inspection_reporting_api_v0_2_3_final_review.md#L11-L118).
No design question needs reopening. Codex drafted the brief for the
maintainer. The maintainer accepted the [focused framing](../rfc_cycle.md#briefs)
and residual F1 on 2026-12-22 and requested revision 3 and F1-only verification.

## F1 · A failed fold can have a finished test

[Section 3.5](rfc_inspection_reporting_api_v0_2_3_synthesis.md#L153-L161)
and [proof 6](rfc_inspection_reporting_api_v0_2_3_synthesis.md#L260)
cover the original wrong key, second test key and missing link on a selected
`DONE` or `PARTIAL` fold. I reproduced the original witness. The seeded
control selected `two`. Both parameter hashes agreed across train, test and
run even though the train and test keys differed. Changing just the selected
key to the training key for `one` left the same held-out annualized return
(about −0.5326) beside `one` and extracted `qty = 2`. The new pair check
would reject this.

**Residual.** A colleague diagnosing a failed session can still blame the
wrong candidate. Line 156 limits the required three-way agreement to
`DONE` and `PARTIAL` folds. The writer has two failure paths after selection.

- A [failed invocation](../../../R/walk-forward.R#L735-L747) can record
  training rows and an intended run ID alone. Requiring a test here would
  reject legitimate evidence.
- A [scoring error](../../../R/walk-forward.R#L924-L949) after execution
  produces test rows. The [failed fold](../../../R/walk-forward.R#L788-L807)
  retains those rows, the selection time, key and run ID. The session
  [persists before the error propagates](../../../R/walk-forward.R#L280-L296).
  Today's [linked-run check](../../../R/walk-forward-inspection.R#L560-L575)
  skips this fold. [Degradation](../../../R/walk-forward-inspection.R#L731-L754)
  still joins its selected training row to its test evidence.

I induced a scoring error on the same fixture. The committed run was
`DONE`, the fold and session were `FAILED`, and the writer recorded nine
failed test rows under one key. Both hashes agreed. On a verified copy I
changed only the selected training key. Degradation now named `one` instead
of `two`, the strategy hashes disagreed and both by-ID readers succeeded
(27 scores, one fold). Extraction already refused this failed fold
[on status](../../../R/walk-forward-inspection.R#L163-L171). There was no
numeric test score to extract.

Apply [F1](rfc_inspection_reporting_api_v0_2_3_final_review.md#L33-L45)
to any recorded test, including this failure path. Require agreement with
the selected training evaluation and actual run on strict reads before
building a comparison, degradation table or extraction.
Keep the existing requirement for missing links on selected finished folds.
Correct the claim that today's verification already reads every needed run.
In proof 6 keep the intact scoring failure readable and reject a wrong key
or missing required run on its copy. Keep the training-only invocation
failure legal. This follows [seed v2](rfc_inspection_reporting_api_v0_2_3_seed_v2.md#L224-L234)
and the [run authority rule](rfc_native_representation_v0_2_3_synthesis.md#L368-L396).
No grid payload or new evaluation is needed.

The [fold rule](../contracts.md#contract-execution-walk-forward-folds)
still covers previous and none folds. The [interrupt handler](../../../R/walk-forward.R#L221-L232)
breaks before appending the interrupted fold. An interrupted session alone
does not establish another recorded test.

## Other dispositions

- **F2 · PASS.** [Rows and proof](rfc_inspection_reporting_api_v0_2_3_synthesis.md#L153-L161)
  (also line 260) retain the recorded criterion, role, bounds, policy, five
  valuation flags, filtered counts and distinct score states. I checked the
  [projection](../../../R/valuation-summary.R#L505-L535) against
  [selection eligibility](../contracts.md#contract-promotion-selection-status).
  Role matters. [Training](../../../R/sweep.R#L1932-L1941) explicitly blanks
  annualized return on incomplete folds. [Test metrics](../../../R/backtest-results.R#L437-L448)
  withhold three measures on incomplete performance. The rule to preserve
  unknowns prevents inferring a reason from an NA alone.
- **F3 · PASS.** The [register](rfc_inspection_reporting_api_v0_2_3_native_fields.md#L170-L185)
  requires both markers from cut 1 on both scopes, including provenance,
  reproduction and promotion (also lines 49–56, 74, 110 and 158).
  [Native rules](rfc_native_representation_v0_2_3_synthesis.md#L139-L146)
  and the [version map](rfc_native_representation_v0_2_3_synthesis.md#L287-L290)
  agree. I checked the old overload in [promotion](../../../R/promotion-context.R#L193-L217)
  and [reproduction](../../../R/sweep.R#L680-L695) against the existing
  [session pair](../../../R/walk-forward.R#L1109-L1110).
- **F4 · PASS.** [Dispatch](rfc_inspection_reporting_api_v0_2_3_synthesis.md#L50-L64)
  retains the [standard-only refusal](../../../R/backtest-results.R#L189-L197)
  before a focused read. [Proofs 2–3](rfc_inspection_reporting_api_v0_2_3_synthesis.md#L256-L257)
  cover named and positional arguments, defaults, zero store entries and
  unchanged offline output. A scratch S3 method confirmed positional
  `"bogus"` bound to `metrics` and `wh` landed in dots. Today's summary
  printed 60 lines after both closes, consistent with
  [durability](../contracts.md#contract-persistence-durability). Assignment
  kept the withheld attribute. Subsetting and flattening lost it.
- **F5 · PASS.** I searched the three retired names in the contracts.
  [Section 8](rfc_inspection_reporting_api_v0_2_3_synthesis.md#L281-L290)
  covers all occurrences, the [inventory flag](../contracts.md#contract-persistence-run-discovery)
  and [execution identity](../contracts.md#contract-execution-identity).
  [The key](../../../R/walk-forward-identity.R#L143-L162) receives the
  derived seed. [Twelve base fields](../../../R/availability-economics.R#L363-L390)
  minus the one already projected leave eleven. Seven plus eleven plus two
  presence flags give [20](rfc_inspection_reporting_api_v0_2_3_native_fields.md#L207-L218).
  The [nine metrics](../../../R/walk-forward.R#L997-L1041) support the
  intact row ratio only, as revised at lines 159 and 337.

## Evidence and limits

Reviewed `release/v0.3.0` at `90fd1b91` plus working files. SHA-256 values
identify the reviewed versions.

| File | SHA-256 |
| --- | --- |
| Inspection synthesis | `227cae11587c6af8b16d5f03b01675090cec44fb316518105b7bca5a4ac980f5` |
| Field register | `153b2243c35f2e1d73478da862c598273cde80be229636cb4fb3984402986ba8` |
| Native revision 4 with Section 13 | `8a3cf34c5e01c98d983aa1a3bd3b473a652de04c093731edc8af5403cf3cff3f` |

Windows R 4.6.1, UTC, `LEDGR_INTERNAL_DEBUG=1` before load, ledgr 0.3.0
from the absolute `.tmp/indicator53-24299/ws95/ledgr.Rcheck` library.
All 148 R files matched its checked sources by `readLines()`. I ran
`Rscript --vanilla -` with [the reader probe](../../../dev/spikes/inspection_reporting/probe.R)
in memory, setting its directory explicitly for stdin. For F1 use the
[original reproduction](rfc_inspection_reporting_api_v0_2_3_final_review.md#L154-L164).
For the second control in a fresh temporary store, run this immediately
before [capture.R line 334](../../../dev/audit/ws11a/capture.R#L329-L334).

```r
trace("ledgr_compute_metrics", where = asNamespace("ledgr"),
      tracer = quote({ flagged_bt <<- bt; stop("metric error") }), print = FALSE)
```

Catch the error, untrace the function, close `flagged_bt` and the snapshot,
and read the sole session ID from `walk_forward_sessions`. Verify and open
the intact file before repeating the original single-key change on a copy.
The fault was injected in memory. The package wrote the failure evidence.
I checked the existing reader and writer, without implementing the proposal
or qualifying future layouts, performance or usability. [D1 and D2](rfc_inspection_reporting_api_v0_2_3_maintainer_decisions.md)
stand. This review changes no shipped behavior or cut order.
