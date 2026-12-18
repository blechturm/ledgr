# Workstream 73 close review, round 2

Date: 2026-12-18.
Mode: Type 1, focused correction review.
Reviewer: Codex (GPT-6), independent clean-context session; not the round 1 author.
Reviewed commit: cf625d2f; round 1 reviewed af9bb9a9; workstream base 717a258e.
The operative brief was drafted by Claude, the implementing agent. It says
the maintainer requested this review but had not read the brief.

Verdict: CHANGES_REQUIRED

The corrections restore the identity detectors and correct the fixture-file
count. The costed run's sizing, price, fee and cash links now have executable
attribution, including rejection of the predecessor's quantity fault. F1 is
partly resolved: changed realized P&L remains outside that attribution, and
the trace can pass incomplete or inconsistent published tables. No product
defect or Type 2 concern was found. These are evidence/checker corrections,
not a request to change the accepted design or execution engine.

## Status of round 1 findings

| Finding | Status | Result |
| --- | --- | --- |
| F1, high | Partly resolved | The inspected arithmetic links hold in every recorded arm and reject the original quantity fault. R2-1 and R2-2 remain. |
| F2, medium | Resolved | Both loops contain the exact additions requested, retain every previous planted value, and retain the refusal assertions. The coercion fault now fails. |
| F3, low | Resolved | LDG-3345 now says eight import-changed files. The reproduced report agrees. R2-3 is a separate, minor record imprecision. |

## Findings

### R2-1 - Changed realized P&L is outside the claimed complete attribution

Severity: high. Blocks: yes. Product defect: no; evidence/checker defect.

Evidence: dev/bench/v0_2_3_cut44_precision/quantity_trace.R:164 checks
quantity, price, fee, side and instrument in the fills table, but never
checks its realized_pnl column. That column changes in 29 of 45 rows in
each equal-stored-price pair (baseline/fill and import/both). It is part of
the replacement fixture at
tests/testthat/fixtures/fold-accounting/costed-run-fills.csv:1.

In my own scratch copy of the both arm I added 1000 to the final fill's
realized_pnl, changing -0.11761711419838794 to 999.88238288580158.
The unchanged quantity_trace.R returned status 0, 719 links checked and
zero failed. No other cell was changed. Thus the conclusion at
dev/bench/v0_2_3_cut44_precision/README.md:280, "every published number",
does not follow. The same overstatement appears in
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:18182 and in the current
correction account at :9634. The provenance's closing assertion that an
unattributed changed cell fails is also too broad
(tests/testthat/fixtures/fold-accounting/PROVENANCE.md:136).

The missing derivation is existing accounting, not new semantics:
R/lot-accounting.R:771 accumulates FIFO realization from each consumed
lot's quantity and entry price, and R/accounting-replay.R:726 projects
realized_close onto closing fills, with zero for opening fills. Checked
fees and cash do not constrain this published column.

Required correction: complete the costed fixture attribution with the
unchanged FIFO realization and leg projection, preserving their operation
order. Verify every published realized_pnl and action from the explained
fills and their prior lots, with the frozen opening state; demonstrate
rejection of the P&L fault. Rerun on all four arms and the candidate, then
update the README, ticket, close_review and relevant provenance to the
actual coverage and result. Merely narrowing the prose leaves changed
fixture cells without decision (13)'s attribution. Executable correction
and re-review are needed; there is no sufficient prose-only patch.

Authority: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8834,
Cut 44 decision (13); inst/design/contracts.md#contract-execution-accounting-events.

### R2-2 - Successful tracing does not establish complete table correspondence

Severity: medium. Blocks: yes. Product defect: no; evidence/checker defect.

Evidence: dev/bench/v0_2_3_cut44_precision/quantity_trace.R:106 selects
decisions by the equity table's timestamps and takes only the first match
per instrument. At :162 it silently discards repeated fill event sequences;
at :163 it matches fills to ledger events in one direction only. At :165 it
does not compare fill timestamps or actions. The ledger projection at :84
drops event_type; the decision checks do not examine stage or diagnostic_seq.
The pulse list at :62 comes from the table being checked, without checking
it against the frozen scenario's complete clock.

Each of these independent scratch faults returned status 0:

- Remove the final fill row: 718 links, zero failed, while all 45 ledger
  events remain. The ledger-to-fills direction is never checked.
- Append a second final fill with the same event_seq and qty set to 1000:
  719 links, zero failed; deduplication hides the row.
- Change the final fill timestamp to 2040-01-01T00:00:00Z: 719 links,
  zero failed.
- Append a duplicate final decision with target_after_risk set to 1000:
  719 links, zero failed; match() ignores the added decision.
- Change the final ledger event_type to CASHFLOW, or the final decision
  stage to sizing: each still passes all 719 links.

The actual recorded tables have the expected rows and equal stable
metadata across arms; I checked that separately. The defect is in the
new checker's claim to account for every published table and reject an
unexplained difference. Its all(used) check at :159 correctly covers
ledger events without decisions, but does not cover these other directions.

Required correction: validate the fixed scenario's complete clock, row
counts, keys and order against its frozen inputs; account for every
decision and every fill row, with correspondence in both directions.
Reject unexpected duplicates rather than dropping them. For this long-only
scenario check the expected leg/action shape, execution timestamps and
event kinds, and preserve equality of the unaffected sequence/stage/key
fields across the arms. Keep the existing arithmetic and unmatched-ledger
check. Demonstrate rejection of missing, extra and mistimed rows, including
the faults above, and update the advertised coverage. This is a bounded
fixture checker correction, not a new product validator or execution path.

Authority: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:8834,
decision (13), and workstream 73 review.reason at :9660;
inst/design/contracts.md#contract-execution-accounting-events.

### R2-3 - The ticket overstates the wrong-mode demonstration

Severity: low. Blocks: no. Product defect: no; record imprecision.

Evidence: inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:18188 says
"each arm read in the wrong rounding mode fails 90 links".
dev/bench/v0_2_3_cut44_precision/quantity_trace_arms.R:49 demonstrates
that result on baseline and both only. The README at :292 describes the
actual two runs correctly; my reruns reproduce them.

Exact correction: replace "each arm read in the wrong rounding mode
fails 90 links" with "the baseline arm read as unrounded and the both arm
read as rounded each fail 90 links". No added run is needed for this point.

## Checks found clean

The trace's inspected arithmetic matches the product expression by
expression on this scenario. Positions value sums the held quantities
times closes in A/B/C order; decision equity is cash plus that sum
(R/fold-loop.R:382, :273). Sizing preserves the multiplication order and
the scale of 1 before division and floor
(R/strategy-helpers.R:653, :678). The cap uses the same nonzero threshold,
zero-equity branch and sign/pmin formula (R/risk-model.R:436, :451).
The action threshold is the fold's sqrt(double epsilon) test
(R/fold-loop.R:547). Next-open pricing, fixed fee then notional fee on
the unrounded transformed price, publication deltas, and sequential cash
addition agree with R/cost-model.R:424, R/ledger-writer.R:7 and
R/fold-loop.R:666. No arithmetic-order error was found in the covered links.

All 45 ledger events are demanded by decisions; all nonfinal actionable
decisions have their fills, and the final pulse correctly has no next
opportunity. I independently applied the planner's generator-first,
stable-ID cash scan to the explained deltas in each arm
(R/fold-plan.R:71). Every candidate is affordable; the minimum virtual
cash across all four arms is 1353.4108146794842. Thus no affordability
boundary or unexplained admission change occurs here. The trace's fill
presence assertion alone is not a computation of affordability, but the
independent scan confirms the stated absence of rejection.

For tight cash and sizing notice, the event keys, admissions, sides and
quantities are identical across all four arms. The zero-cost relation to
stored opens and the stored-against-input check sufficiently attribute
their price changes; no later quantity chain needs a costed-style trace.
fixture_report.R:51 now refuses a side/quantity difference outside the
costed run in the two equal-stored-price pairs it compares. Its chronology
is correctly labelled context. I found no additional unresolved quantity
attribution in those scenarios.

F2's exact additions are at
tests/testthat/test-execution-and-feature-identity.R:52 and
tests/testthat/test-persistence-current-format.R:137. Every former value
is retained. Searching the remaining identity/format cases found no other
current-number type fault masked by the 6-to-7 change: the stored config
case still plants string "7" (:281 of the identity file), while integer
6 deliberately tests an older rule. Saved-sweep schema 7 is a separate,
unchanged format marker. No refusal class or required message was weakened.

The supplied diff contains 24 files and no R/ or src/ file. The only test
expectation edits since round 1 are the two loop additions. No existing
fixture CSV value changes in that diff. All twelve fixture files in each
regenerated arm equal their earlier files byte for byte, on both recorded
platforms (96 file comparisons). All 208 digests and sizes in
dev/bench/v0_2_3_cut44_precision/records/digests.csv match their records.
Committed import/both tables match the regenerated sets, and all twelve
candidate tables match the installed suite fixtures. Eight files have
nonzero import differences, as the corrected LDG-3345 evidence now says.
The provenance's source/arm/digest account remains supported; its claimed
completeness needs the corrections above.

The recorded post-correction suites each contain 77 files, 631 blocks and
8,322 expectations, no failures, errors or skips. Against the preceding
record, only the corrected blocks change: 9 to 11 and 7 to 9 expectations.
The blocking lint record reports 229 files and no findings. These are
recomputed record checks, not whole-suite or lint reruns by this review.

The workstream-74 control belongs before any sizing edits. Deferring its
config hash, targets and full diagnostics capture to the start of LDG-3348,
which edits no product file, is acceptable and does not itself block
workstream 73. The retained exact-price installed build and same sealed
content are the right inputs. Preserve this as an owed prerequisite, as
dev/bench/v0_2_3_cut44_precision/README.md:519 explicitly does; do not
treat the earlier selected-output records as that completed control.

The close_review record accurately recounts round 1's verdict, findings,
severities, product/design disposition, clean observations, execution
limits and workstream-74 note. It leaves the workstream open. Its embedded
account of the subsequent F1 correction overstates completeness and must
be updated with R2-1/R2-2; this is not a misquotation of round 1's verdict.

## Executed and not executed

Executed with the prescribed Rscript and, where ledgr was loaded, only
the named installed candidate library, never load_all():

- quantity_trace_arms.R on the Windows fixture set and, on this Windows
  host, the Ubuntu fixture set. Four correct modes pass 719 links each;
  the two demonstrated wrong modes fail 90 each; all five supplied
  planted faults fail as recorded.
- quantity_trace.R directly on the committed import and both sets and the
  recorded candidate set: 719 links each, no failures.
- Independently copied the both arm and planted the seven new fault cases
  above plus the predecessor's last-ledger-quantity-plus-1000 fault. The
  quantity fault fails two links; the seven new cases expose R2-1 and
  R2-2 as described.
- fixture_report.R on the unmodified Windows set: the eight-file import
  disposition, 70 differing costed quantities and no noncosted quantity
  differences reproduce; FIXTURE REPORT OK.
- plant_identity_coercion.R on the identity topic in this checkout and in
  the round-1 checkout: double-7 hashing is accepted under the planted
  fault in both; this checkout fails 2 of 150 expectations, whereas the
  round-1 checkout passes all 148 and reports FAULT NOT DETECTED.
- The two corrected topic files on the unfaulted installed candidate,
  debug enabled before loading: 150 and 191 expectations, all passing,
  no errors or skips.
- Independent digest, fixture equality, stable-field equality, changed
  P&L counts, affordability and recorded suite-count checks described above.

R startup reported unsupported inherited C.UTF-8 locale settings; the
focused topics passed. No native Ubuntu execution, whole suite, package
build/check, timing job, debug-comparison job, fresh fixture extraction,
private census or workstream-74 implementation was run. No private data
was opened. Scratch writes used new review-owned directories in the
brief's permitted shared cut folder. The only repository file written
was this report; no commit, push or branch change was made.
