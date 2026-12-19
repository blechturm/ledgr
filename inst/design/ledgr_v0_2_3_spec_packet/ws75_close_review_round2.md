# Workstream 75 close review, round 2

Date: 2026-12-19.
Mode: focused Type 1 close review, Cut 45, workstream 75.
Reviewer: Codex (GPT-6), independent clean-context session; not the round 1
author or the implementer.
Reviewed commit: 16ece780; correction from fe6ef5dd; original base 8f6b2a4e.
The operative brief was drafted by Claude. It says the maintainer directed
the correction and second review but had not read the brief. This review's
framing remains provisional until maintainer acceptance under
inst/design/rfc_cycle.md:354.

Verdict: **PASS** for the work that can be reviewed now.

F1 and F2 are resolved. No new corrective finding, product defect or Type 2
concern was found. Timing has not run and is outside this verdict; this is
not acceptance of the timing obligation or closure of LDG-3358 and Cut 45.

## Findings and dispositions

### R1. F1's missing acceptance witnesses are supplied

Severity: informational, resolved (round 1: medium). Blocks: no.
Product defect: no; the prior issue was an acceptance-evidence gap.
Correction required: none.

The acceptance items remain unchanged: both-fixture quotes on both bases
at inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19813, and quantities and
sizing-evidence parity at :19890. The added checks now consume the native
history-derived basis on both core and excluded-DROP books
(tests/testthat/test-strategy-outputs.R:426). They retain the earlier
admitted-ID and remaining-budget assertions.

The expectations are independent hand arithmetic. The fixture fixes the
decision closes at 100, opening AAA 600, BBB 120 and CORE 200, with DROP 50
on the drop book, and cash bringing decision equity to 100,000
(tests/testthat/helper-data.R:306, :316, :321, :322). With weights 0.75/0.25
and fraction 0.9:

| Book | Kept exposure | Remaining budget | Remaining targets AAA / BBB | Total budget | Total targets AAA / BBB |
| --- | ---: | ---: | ---: | ---: | ---: |
| core | 20,000 | 72,000 | 540 / 180 | 90,000 | 675 / 225 |
| excluded DROP | 25,000 | 67,500 | 506 / 168 | 90,000 | 675 / 225 |

The drop requests are 506.25 and 168.75 before flooring. CORE remains 200
and DROP remains 50. Current weights are 60,000 and 12,000 divided by the
applicable budget. These expectations use fixture constants and arithmetic,
not the candidate resolver or recorded candidate outputs. Full named
quantities, evidence IDs, reasons, prior positions and requested quantities
are checked independently on remaining equity; full-object equality to the
direct call also compares every sizing attribute on both bases
(tests/testthat/test-strategy-outputs.R:439, :443, :445, :450, :453, :456,
:457). Reversed weights are checked at :449. Total-equity evidence is
checked differentially, rather than separately pinning every evidence field.

The successful nonmember quote selects only AAA, leaving OUT unmentioned
(tests/testthat/test-strategy-outputs.R:572, :586). Cash 1,000 plus OUT's
2 * 5 gives equity 1,010: remaining budget 1,000, total budget 1,010,
AAA current weight zero, and floor(0.5 * 1,000 / 13) = 38. Assertions check
the complete AAA 38 / OUT 2 vector, reserved value 10 and direct-call
equality (:587, :589, :591, :592, :593).

The scheduled strategies independently call the public basis and bare verb
on the admitted history IDs
(tests/testthat/test-execution-and-target-semantics.R:287, :298). The new
block checks exact fill IDs, sides and quantities: sell 600 - 540 = 60 AAA
and buy 180 - 120 = 60 BBB on core; sell 600 - 506 = 94 AAA and buy
168 - 120 = 48 BBB on drop. Only AAA and BBB trade (:314, :330).
Fills, equity and diagnostics are compared after removing only run_id;
the matched sweep compares final equity, and promotion compares all three
outputs (:308, :333, :335, :339). These scheduled cases use remaining
equity. The sweep comparison does not claim a persisted fill trace.

Detecting power is adequate for F1. A wrong denominator changes budgets,
current weights and the independently expected targets; a second reservation
changes the checked budgets. OUT's rounded quantity alone would not detect
a second 10 deduction, but its budget and reserved-value checks do. The full
target vectors detect loss of CORE, DROP or OUT. The new same-context cases
alone do not detect an unbound basis: the retained independent same-time
context refusal (tests/testthat/test-strategy-outputs.R:670) and later-live-
pulse refusal (tests/testthat/test-execution-and-target-semantics.R:343)
provide that detector, and both were rerun. Consumption still checks lookup
reference identity at R/strategy-helpers.R:579.

### R2. F2's exact wording correction is applied

Severity: informational, resolved (round 1: low). Blocks: no.
Product defect: no; evidence wording only. Correction required: none.

dev/bench/v0_2_3_cut45_sizing_basis/README.md:139 replaces the disputed
phrase with "the listed eligibility, overlap, leaver-policy and
capital-base refusals," exactly as requested. The subsequent quantity-step
refusal and measured 75-case, 39-target, 36-refusal counts remain intact
(:132, :140). The historical report and correction narrative may still
quote the rejected phrase; they do not assert exhaustive grid coverage.

## Evidence text and checks found clean

No new unsupported result claim was found in the correction README or
ticket text. The README distinguishes remaining-equity evidence fields,
total-equity quantities/direct equality, run parity, sweep final equity and
promotion parity (dev/bench/v0_2_3_cut45_sizing_basis/README.md:310, :321).
The close_review field preserves the prior rejection and maintainer-directed
correction (inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:10193).
The new execution witness is one added behavior-named test block in an
existing topic file; no old assertion or fixture was weakened.

The correction's 565 expectations and increase of 40 are supported by the
fresh runs: 469 in strategy outputs and 96 in execution semantics, versus
round 1's 441 and 84. Supplied topic-r1fix count records match the fresh
records in each debug mode. The supplied lint-r1fix record has 230 source
files and no findings; I inspected it, rather than rerunning lint. Its
metadata says working-tree, so it is not an independently commit-pinned lint
run. The earlier broad verification remains explicitly dated to 475c376e
(dev/bench/v0_2_3_cut45_sizing_basis/README.md:295); it is not a claim that
the enlarged whole suite was rerun on 16ece780.

The correction diff changes no R/ file. A focused source re-read found no
missed blocker: preparation uses the shared resolver without sizing, target
construction or note publication (R/strategy-helpers.R:504); matrix admission
uses metadata/dimensions/dimnames (R/history-frame.R:1418); preserved exposure
is summed once (R/strategy-helpers.R:860, :868); consumption uses the stored
base and resolution in one shared-sizer call (:593). Name matching is
independent of the capital-base choice (:592). These agree with
inst/design/contracts.md#contract-availability-targets and synthesis D1-D3.

The seven-shape conclusion is unchanged: no per-instrument frame assembly,
looped table subset, scalar parsing, per-row JSON, repeated resolution,
pairwise validator or environment-held scalar buffer write was introduced.
No new production loop or execution branch appears. Run and sweep still
reach the shared fold (R/backtest-runner.R:743; R/sweep.R:1861), and the
walk-forward training route still uses the sweep window
(R/walk-forward.R:604). The sealed synthetic books are appropriate inputs:
their cash, prices, held exclusions and next opens isolate the accepted
economics, while fixed weights keep an estimator out of the correctness
oracle. No design change is needed to resolve this review.

## Timing waits

The timing obligation has not run and was not reviewed or counted as passed.
LDG-3358 remains open for its timing window
(inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19963, :20010).
This verdict neither waives that record nor makes a speed claim.

## Execution record and limits

Ran the prescribed R 4.6.1 executable with the installed cand-final library
through dev/bench/v0_2_3_cut44_precision/run_suite.R, using this source tree
and selecting only test-strategy-outputs.R and
test-execution-and-target-semantics.R. Separate fresh processes set debug
to 1 and 0 before package load. Each completed with exit 0:

- Debug 1: 565 expectations; 0 failures, errors or skips.
- Debug 0: 565 expectations; 0 failures, errors or skips.

Failure CSVs are header-only. New outputs in the authorized shared evidence
location are review-ws75-round2-codex-debug1.csv and
review-ws75-round2-codex-debug0.csv, with their corresponding _counts.csv
files. R startup emitted locale-setting warnings. The runner asserts that
the loaded ledgr namespace comes from the requested installed library
(dev/bench/v0_2_3_cut44_precision/run_suite.R:21).

Read the round 1 report, correction diff, acceptance/authority text, relevant
fixture and product source, supplied correction topic records and supplied
lint summary. Did not rerun the whole suite, build/check, timing, bare grid,
RFC probes, debug-comparison, lint, article rendering, walk-forward workload
or a mutation campaign. Did not use load_all(), open private/vendor data,
change product/tests/tickets, or commit, push or change branches. The sole
repository edit is this report; other writes are the permitted new test
outputs.
