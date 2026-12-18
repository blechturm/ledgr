# Workstream 73 close review, round 3

Date: 2026-12-18.
Mode: Type 1, focused correction review.
Reviewer: Codex (GPT-6), independent clean-context session; not the author
of rounds 1 or 2.
Reviewed commit: b323da2b, as identified by the brief; preceding review:
cf625d2f; workstream base: 717a258e. No Git operation was needed.
The operative brief was drafted by Claude, the implementing agent. It says
the maintainer requested review until green and had not read the brief.
This review remains provisional pending the maintainer's acceptance of the
brief and response together (inst/design/rfc_cycle.md:356).

Verdict: PASS_AFTER_PATCHES

F1 and all three round-2 findings are resolved. No product defect, remaining
executable attribution gap or Type 2 concern was found. Two low-severity
wording corrections remain below, with exact replacements requiring no
further review. Neither blocks the technical close. Any further correction
round goes to the maintainer, as the brief and
inst/design/rfc_cycle.md:333 require; this report does not close the
workstream or change its ticket status.

## Status of earlier findings

| Finding | Status | Result |
| --- | --- | --- |
| F1, high | Resolved | The costed run's changed quantities and downstream economics, now including realized P&L, have executable attribution. The other scenarios retain the sufficient attribution confirmed in round 2. |
| R2-1, high | Resolved | FIFO consumption, leg quantities, leg fees, actions and gross realized P&L match the product in operation order. Both the supplied P&L faults and my independent opening-leg P&L fault are rejected. |
| R2-2, medium | Resolved | Complete scenario clock and decision keys, gapless FILL ledger, bidirectional leg correspondence and duplicate rejection are checked. The arms checker preserves unaffected metadata exactly. All six earlier faults and the independent faults below are rejected. |
| R2-3, low | Resolved | The ticket names baseline-as-unrounded and both-as-rounded, rather than claiming every arm was run in the wrong mode. Both fail 90 checks when rerun. |

Round 1's F2 and F3 remain resolved; their code and corrected count have not
changed since round 2. I did not repeat the identity-topic experiments.

## New findings

### R3-1 - The correction account incorrectly excludes all of tests/

Severity: low. Blocks close: no; advisory record correction.
Product defect: no.

Evidence: dev/bench/v0_2_3_cut44_precision/README.md:570 and
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:9666 and :18234 say these
corrections change nothing under tests/. Four fixture PROVENANCE.md files
under tests/ do change. The supplied changed-file list and diff confirm
that only their prose changes; no fixture CSV or test R file changes.
For example, tests/testthat/fixtures/fold-accounting/PROVENANCE.md:132
contains the new coverage account. The implementation scope is clean;
the record's description is broader than that fact.

Exact corrections:

- At README.md:570, replace the sentence beginning "No file under" with:
  "No product source, test R file or fixture CSV changes with these
  corrections; the four fixture `PROVENANCE.md` files are updated."
- At tickets.yml:9666, replace "Corrected, with no change under R/, src/ or
  tests/: the trace" with "Corrected, with no product source, test R file
  or fixture CSV change (the four fixture PROVENANCE.md files are
  updated): the trace".
- At tickets.yml:18234, replace "in quantity_trace.R, with no change under
  R/, src/ or tests/. Rows:" with "in quantity_trace.R, with no product
  source, test R file or fixture CSV change; the four fixture
  PROVENANCE.md files are updated. Rows:".

These replacements concern only the post-round-2 account, not the
historical statements about LDG-3345's original capture.

### R3-2 - The README calls metadata an arithmetic derivation

Severity: low. Blocks close: no; advisory precision of coverage wording.
Product defect: no.

Evidence: dev/bench/v0_2_3_cut44_precision/README.md:291 says "every cell"
of the four tables is the fixed arithmetic applied to stored prices.
Economic values are derived that way; diagnostic_seq is locally checked
for strict increase, not recomputed from the scenario's diagnostic
emission counts (quantity_trace.R:124). Exact equality of that unaffected
column is supplied separately by quantity_trace_arms.R:145 and :154.

I increased only the final decision's diagnostic_seq by one. The local
trace still passed 958 checks. I then copied all four arms into scratch
with only that changed both-arm sequence: the full arms checker rejected
it on stable-field equality, with every other summary row succeeding.
Thus this is a wording issue, not another R2-2 failure: the complete
attribution procedure detects the changed unaffected field. Every column
has a check, but a single-arm pass alone does not establish exact sequence
identity. Similarly, fills are matched by leg key locally; cross-arm
metadata equality also preserves their recorded order.

Exact correction: replace the first sentence at README.md:291, ending
"whether the booked price is rounded.", with:

> Every economic value in the costed run's four fixture tables is this
> fixed arithmetic applied to the arm's stored prices, with one switch:
> whether the booked price is rounded. Row metadata is checked against
> the scenario's structure; unaffected metadata, including the diagnostic
> sequence, is also compared exactly across arms by `quantity_trace_arms.R`.

Retain the following historical parenthesis and attribution account.
The ticket and provenance already distinguish structural checks from
economic recomputation and need no analogous coverage correction.

## What is clean

The new lot calculation is the product's calculation for this scenario.
The opening state is cash 5000 and no lots
(tests/testthat/helper-workloads.R:50). Each buy appends its quantity at
the booked fill price, without adding fees to that price. Each sale takes
the oldest live lot first, accumulates
`((booked - lot_price) * 1) * take`, subtracts take, and snaps the remainder
and consumed lot using epsilon times max(1, quantity, remaining lot).
The ordering in quantity_trace.R:161 matches R/lot-accounting.R:751,
:771 and :779; its tolerance matches ledgr_lot_tol at :432 on these finite
inputs. Consumption removes a lot only when the product would consume it.
The scenario never opens a short or sells beyond its lots.

Closing fees use fee times close quantity divided by total quantity,
and opening fees take the remainder, including the multiply-before-divide
order (quantity_trace.R:194; R/lot-accounting.R:218). The realized column
is gross closing realization, with zero on OPEN legs, rather than net
realization after fees. This and CLOSE/OPEN projection match
R/accounting-replay.R:699 and :726. As an independent execution check,
I applied the installed candidate's canonical R ledgr_lot_general and
ledgr_fill_leg_fees to every explained ledger event, initially empty,
in all four arms and the candidate. All 225 published legs agreed exactly
on action, quantity, fee and realized P&L.

The scenario clock is constructed independently of the checked table.
Equity has exactly its 30 ordered timestamps; stored bars have exactly
90 unique instrument/pulse keys; decisions have exactly those 90 keys,
stage decision and increasing diagnostic sequence. The ledger has ordered,
gapless event numbers, FILL kinds, known instruments and sides, and clock
timestamps. Every demanded nonfinal fill must exist and every ledger
event must be demanded. The fills check counts rows, refuses duplicate
event/action keys, checks key sets in both directions and checks all leg
fields (quantity_trace.R:114, :125, :258 and :261). No published column
of these four fixture tables is left outside the combined checks.

The earlier sizing, cap, price, fee, publication and sequential cash
expressions are preserved. No new product execution path, production
loop or execution-mode branch was introduced. The supplied 17-file
changed list contains no R/, src/, tests/testthat/*.R or fixture CSV
change. The four provenance edits concern the costed trace expressly;
they do not claim a new trace for tight cash or sizing notice.

The README, LDG-3345's three evidence entries and close_review retain
the consequential rejection reasons of both earlier reviews. The latest
entry explicitly corrects the earlier claim about complete attribution.
Apart from R3-1 and R3-2, their current account matches the inspected code
and reproduced records. The workstream remains open pending acceptance.

All 318 inventory digests and sizes match. All twelve fixture CSVs agree
byte for byte between the Windows and Ubuntu records in each arm (48
pairs); committed import/both fixtures agree with those records (24
pairs); candidate fixtures agree with the installed test fixtures (12
pairs). Both recorded arm summaries and all five committed trace summaries
reproduce. The twelve changed-cell counts in the README and provenance
reproduce, including eight import-changed files.

Consequently F1's complete changed-cell attribution is now supported:
costed quantities, fees, cash, equity and realized P&L follow the stored
prices and the fill-round switch through unchanged arithmetic; unaffected
metadata is equal. For tight cash and sizing notice the unchanged
quantities, the stored-against-input checks and the fill-round relation
remain sufficient, as round 2 found. fixture_report.R again returns OK,
with no noncosted quantity difference, no equal-quantity fee difference
and no violation of the old-price/round-new relation. Its cash chronology
is still only context. No new fixture expectations were taken from the
candidate. Earlier source/provenance independence findings were retained,
not reestablished by rebuilding arms in this review.

## Executed and not executed

Used the prescribed Windows Rscript. Where ledgr was loaded, only the
named installed candidate library was used, with debug enabled before
loading; never load_all(). All scratch writes used new review-owned
directories under the permitted shared cut folder.

- Ran quantity_trace_arms.R on the Windows fixture set and, on this
  Windows host, the Ubuntu fixture set. Four correct modes pass 958 checks
  each; both demonstrated wrong modes fail 90. All supplied fault runs
  end as required. Each summary has 22 trace invocations and the final
  stable-field equality check, 23 successful required outcomes in total.
- Ran quantity_trace.R directly on the recorded candidate and committed
  import/both tables, using their corresponding stored bars: 958 checks
  each, zero failed.
- Independently replanted all six R2-2 faults. Removed final fill: two
  failed checks; appended duplicate final fill with quantity 1000: two;
  fill time moved to 2040: one; extra decision with target 1000: three;
  CASHFLOW event kind: one; sizing stage: one. Every process exited 1.
- Planted six additional faults, none used by the earlier reports or the
  script demonstration: nonzero realized P&L on an OPEN leg; a fill's
  instrument changed from C to A; a final ledger sequence gap; a removed
  interior decision; a changed equity positions_value; a changed fills-
  table fee. They failed 1, 1, 1, 2, 2 and 1 checks respectively, each
  exiting 1. The OPEN-leg fault independently tests the realized column.
- Tested the monotonic diagnostic-sequence change locally and through
  the full arms checker, as described in R3-2.
- Ran the canonical lot-kernel comparison, digest/size checks, fixture
  byte comparisons, record comparisons and fixture_report.R described
  above.

Two scratch harness assertions were corrected during preparation: an
initial instrument assignment made no change, and an initial fixture
count included nonfixture CSVs. The corrected probes and comparisons
passed; neither was a product or evidence-script failure. R startup
reported unsupported inherited C.UTF-8 locale settings.

Did not run native Ubuntu, whole-suite tests, single test files, package
build/check, timing, debug-comparison, fresh fixture extraction, library
rebuilds, private census or workstream-74 implementation. Round 2's
affordability scan is retained evidence, not a scan rerun here. The private
count before the freeze and workstream 74's full same-snapshot control
capture before sizing edits remain owed, as the records already say.
No private data was opened. No commit, push or branch change was made.
The only repository file written was this report.
