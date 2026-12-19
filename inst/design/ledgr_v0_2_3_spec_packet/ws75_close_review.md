# Workstream 75 close review: optional sizing basis

Date: 2026-12-19.
Mode: Type 1 close review of workstream 75, Cut 45.
Reviewer: Codex (GPT-6), independent clean-context session; not the implementer
or an author of the cut or its earlier reviews.
Reviewed commit: fe6ef5dd; base: 8f6b2a4e.
The operative close-review brief was drafted by Claude; it says the maintainer
had not read it.

Verdict: **CHANGES_REQUIRED** for the work that can be reviewed now.

No product defect or accepted-design concern was found. F1 is a missing
required acceptance witness, which decision (14) explicitly returns for
maintainer disposition. F2 corrects an evidence overstatement. The timing
window is outside this verdict, neither passed nor failed.

## Findings

### F1. Required fixture coverage ends at preparation

Severity: medium. Blocks: yes. Product defect: no; acceptance-evidence gap.

The production basis is never consumed on the core/DROP books in the new
tests. Their loop ends after checking admitted IDs, remaining-equity budget
and current weights (tests/testthat/test-strategy-outputs.R:419). Total-equity
preparation on these books is also absent. The consuming comparison starts
with the rotation book (tests/testthat/test-strategy-outputs.R:559), and every
scheduled run/sweep/promotion case also selects only that geometry
(tests/testthat/test-execution-and-target-semantics.R:239).

There is a second omitted input condition: the held-nonmember setup checks
only refusal when OUT is selected (tests/testthat/test-strategy-outputs.R:545).
It never leaves OUT unmentioned and checks its reservation in a successful
quote. All instruments of basis_book() are fixed-basket members
(tests/testthat/helper-data.R:335), so its excluded DROP is not a nonmember
witness.

These are explicit requirements, not additional review scope:
inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19791 requires both fixtures,
both bases and unmentioned held nonmembers; :19867 requires basis/direct
quantities and sizing evidence on both fixtures; :10195 requires quantities,
fills and diagnostics including kept DROP. The synthesis also requires the
two budget-dependent fixtures in
inst/design/rfc/rfc_portfolio_construction_v0_2_3_synthesis.md:208.
The old RFC probes deliberately use prototypes, not the production basis
(dev/bench/v0_2_3_cut45_sizing_basis/README.md:62). The solver article is not
an independent arithmetic/direct-call comparison on these fixtures either.
Passing all existing tests therefore does not discharge these items.

Correction: extend the existing topic blocks and existing helpers, without
changing their current assertions or adding a new test file:

- Consume a history-derived production basis on both core and excluded-DROP
  books, with deterministic weights and independent expected full quantities,
  sizing fields and reason codes. Check both bases and reordered weights,
  then compare to the bare call as the second witness. For example, with
  weights AAA = 0.75, BBB = 0.25 and fraction 0.9, the remaining-equity
  budgets are 72,000 and 67,500. At closes of 100 the respective targets are
  AAA 540, BBB 180, CORE 200; and AAA 506, BBB 168, CORE 200, DROP 50.
  On total equity the budget is 90,000 and resized targets are AAA 675,
  BBB 225, with CORE and DROP still kept. Check current weights against
  each denominator as well.
- Extend the scheduled comparison to these books, including excluded DROP,
  comparing production-basis and direct strategies in fills, equity and
  diagnostics. Keep the public run/sweep/promotion comparisons at comparable
  boundaries. For the remaining-equity example, the next-open prices are
  100: core sells 60 AAA and buys 60 BBB; excluded-DROP sells 94 AAA and
  buys 48 BBB; CORE and DROP do not trade. These provide independent fill
  checks before differential equality.
- Extend the existing OUT setup with a successful quote selecting only AAA.
  Its cash is 1,000 and kept OUT is 2 at 5, so equity is 1,010, remaining
  budget is 1,000, total-equity budget is 1,010, and AAA's current weight is
  zero. Check the kept quantity and reservation, then successful consumption
  against hand arithmetic and the direct call.

Rerun the affected topic files in both debug modes and update the evidence
to the actual results. This needs implementation and review; it is not an
exact text-only patch eligible for PASS_AFTER_PATCHES. Preserve decision
(14)'s maintainer-disposition requirement for the missing witnesses.

### F2. The bare grid is described as covering every refusal

Severity: low. Blocks: no. Product defect: no; evidence wording.

dev/bench/v0_2_3_cut45_sizing_basis/README.md:139 says the grid covers
"every bare refusal". It does not exercise, for example, malformed context
fields, a bad investment fraction, malformed/duplicate/off-axis weight
names, malformed exit masks, or invalid index_leavers values. The grid's
actual cases are in dev/bench/v0_2_3_cut45_sizing_basis/bare_verbs.R:62.
Existing topic cases and source comparison remain useful evidence for the
unchanged checks; this finding does not allege changed bare behavior.

Exact correction: replace "missing marks for a skipped and a preserved
holding, every bare refusal," with "missing marks for a skipped and a
preserved holding, the listed eligibility, overlap, leaver-policy and
capital-base refusals,". Leave the following quantity-step refusal and
the measured case counts unchanged.

## Checks found clean, and their limits

1. **Bare split and M1.** Read base and candidate sizing code side by side,
   including the complete moved resolver and sizer. Amount validation and
   its order remain at entry; classification and reservation precede the
   weight-dependent capital-base choice; masks are derived from actual
   weights. Matching gates, arithmetic order, fractional steps, liquidation
   evidence, notes and return attributes are retained
   (R/strategy-helpers.R:634, :690, :888, :898, :911). The note-environment
   extraction moves into the sizer call's argument; on the native contexts
   it is the same stored environment, with no changed note publication.
   No uncovered branch was found to have changed semantics. The grid is a
   useful differential witness alongside source inspection and the retained
   tests, not exhaustive by itself (F2). It uses hand-built contexts, does
   not itself exercise both execution clocks, does not hit exactly 31/32
   IDs, and does not record notes on error outcomes. Its case labelled
   "skipped, scaled" does not actually bind the scaling guard; the topic
   tests provide that witness. Independent reruns give 75 identical cases,
   39 targets and 36 refusals. The archived split and consumption records
   also compare identically to the base. Both debug-mode topic runs pass.
   The RFC rerun separately reproduces M1's 10,000 equity, 4,400 reserved,
   5,600 addition, BBB 0 and DDD 56; zero fraction and explicit zeros/exits
   remain exercised without a new bare-path guard.

2. **Quote arithmetic.** R/strategy-helpers.R:503 obtains the native lookup,
   validates the required base/fraction and IDs, and uses the shared
   resolver with no additions. The reservation at :860 excludes resized
   IDs and exits and sums absolute held values once, including kept shorts
   and nonmembers. The selected values are checked before division; unheld
   values become zero; :900 clamps remaining equity before the fraction is
   applied. Thus D1 and decision (5) are implemented on both bases. Hand
   checks match 7,020, 6,120, 9,000, 72,000, 67,500, the kept-short 880,
   and stale-mark equity 1,110. Both valid zero constructions return NULL
   weights. Required-mark failures retain their class and instrument
   detail. F1 limits the claimed behavioral witnesses, not this source
   conclusion.

3. **Preparation resources and unused path.** The instrument adapter at
   R/strategy-helpers.R:600 calls the existing matrix consistency boundary.
   Its matrix branch uses recorded metadata, dimensions and dimnames
   (R/history-frame.R:1418); it does not enter the frame's row-value branch.
   No history value cell is scanned or copied, and no new history read,
   hash, snapshot/store access or identity environment is introduced.
   Native lazy reads obtain the decision-axis vectors already used by the
   verbs. The resolution carries primitive liquidation/evidence state,
   not a constructed ledgr_target; preparation calls no sizer and publishes
   no note. Context and fold builders are unchanged. A callback that never
   calls the optional helper performs no new basis preparation,
   materialization or diagnostic work.

4. **Consumption and binding.** The appended argument preserves the omitted
   and NULL path (R/strategy-helpers.R:405). Competing arguments are detected
   with missing(), including unevaluated explicit defaults/NULL/equal
   values. Admission at :564 checks the private payload, lookup reference,
   ordinary weights, exact set and zero budget before invoking the sizer.
   Malformed weights and final quantity-step failures retain their existing
   classes. Decision (9)'s specified messages and competing-name order
   match code and tests. The sizer receives the stored base, fraction and
   resolution once, with the matching gate and origin derived from actual
   weights; no path restates classification, reservation or base. Editing
   the five readable fields leaves consumption unchanged. All-zero
   consumption preserves explicit zeros, exits, origin and sizing
   attributes. Positive and mixed requests on zero budget refuse whole
   before a target or note.

5. **Context lifetime and execution routes.** The live fold creates a fresh
   lookup for each context (R/fold-loop.R:259), stored at
   R/pulse-context.R:30. Same-time independent inspection and earlier-live-
   pulse refusal witnesses pass. Identity is eligibility, not fabricated
   object authentication, as the accepted design states. Rotation runs
   match the direct strategy, including EEE execution_bar_missing and DDD
   insufficient_cash, matched sweep final equity and promoted outputs.
   Walk-forward training uses ledgr_sweep_window and testing uses the run
   route (R/walk-forward.R:603, :718); run and sweep reach the same
   ledgr_execute_fold (R/backtest-runner.R:743; R/sweep.R:1861). No basis
   execution branch or second engine was added. F1 leaves the other
   required fixture comparison open.

6. **Test construction and detecting power.** All seven new output blocks
   and two execution blocks extend existing topic files; basis_book() is
   in the existing helper-data.R. No existing expectation, fixture or setup
   was weakened in the supplied diff. The short/unmarked fixture is
   explicitly labelled as a boundary fixture rather than a live-book
   claim. Budgets, current weights, target quantities and stale-close
   scaling have independent arithmetic beside the assertions; direct-call
   equality is additional evidence. The 7,020/6,120/9,000 checks detect a
   wrong denominator; the 1,110 stale-held case detects an extra
   reservation and checks requested/pre-floor quantities and reasons;
   the 20 versus 17 rotation detects an exit-set change; foreign contexts
   detect unbound consumption; a stale no-close preparation leaves notes
   empty and consumption supplies the ordinary skip disclosure. Publication
   once is also established by the sole sizer call in source: set-union
   notes alone would not detect duplicate identical publications. These
   are meaningful witnesses, with F1's explicit omissions still open.

7. **Records and inputs.** Independently reran both RFC probes on the named
   base library. All figures in the README's table agree, including the
   stated quadprog substitution, admitted DROP variants, failed sale,
   insufficient cash, band, partial moves and distinct lookup environments.
   No unexplained numerical attribution is needed. The probes' prototype
   status is clearly disclosed. The two final-suite failure CSVs are empty;
   each counts CSV sums to 8,661 expectations, zero failures, errors or
   skips. The supplied package build/check logs support successful build,
   article execution and Status OK. The product/test diff consists of
   additions to the topic cases, consistent with the reported increase.
   F2 is the coverage overstatement found. Debug-comparison and lint
   results are reported by the tickets/README; their raw records were not
   among the named inputs, and I did not independently verify those runs.
   The accepted inputs are appropriate: synthetic sealed books isolate the
   quoted economics, the frozen base preserves direct behavior, and
   deterministic tests avoid making a solver the correctness oracle. The
   missing fixture witnesses in F1 cannot be replaced by accepting the
   author's evidence summary. No Type 2 concern is raised.

8. **Installed text and teaching.** The optional-basis contract bullet
   (inst/design/contracts.md:1622), both help pages, condition reference,
   NEWS and pkgdown entry agree with the code. The lifetime, exact-set,
   zero-budget, stale-mark and observation-only statements are supported;
   the nonportable-plan language does not promise a separate serialization
   refusal. The band and state-dependent partial move remain ordinary
   direct-verb compositions. The rotation output keeps DEMO_01, exits
   DEMO_04 and sizes DEMO_03 to 12 at 81.8, under its 1,000 cap
   (vignettes/strategy-authoring-tools.md:1170). The minimum-variance output
   is 2,463 versus 1,903 shares, explicitly attributed to both the penalty
   and keeping leavers (vignettes/minimum-variance.md:466). No isolated
   penalty benefit, fitted-policy result or speed claim is taught. The new
   article chunks are executable with the existing optional quadprog guard;
   committed output and the supplied successful vignette execution record
   support execution. I did not rerender them in this read-only checkout.
   Pipeline, decisions bridge and macro-plan entries retain "close pending".

## Seven shapes on the touched sizing path

The names below are the manual's seven review criteria
(inst/design/manual/optimization_coding_style.qmd:94).

1. **One-row frame per element, bound at the end.** No new per-instrument
   frame or row-list assembly. Resolution and evidence use typed vectors;
   the public object is built at the boundary.
2. **Full-table subset inside a loop over ids.** No such loop. Matching and
   masks work on the decision axis once per requested sizing operation.
3. **Per-element parsing or formatting where a vectorised call exists.**
   No date parsing or formatting in the new sizing path. Print formatting
   is confined to the explicit print method.
4. **Per-row JSON on repetitive strings.** No JSON, hash or store work in
   preparation or consumption; sizing evidence remains typed.
5. **Work computed and discarded, or recomputed on every call.** The stored
   resolution is reused by consumption; no trial sizing or second base
   computation. Classification evidence is retained for final sizing.
   The optional unused path prepares nothing new. The bare split adds a
   resolution list and helper calls, whose runtime cost awaits timing.
6. **Quadratic validators.** ID/set checks use match, membership and
   anyDuplicated over vectors. No pairwise validation or nested scan was
   added.
7. **Scalar writes into an environment-held vector.** No new scalar buffer
   writes through an environment. Local typed vectors receive indexed
   writes; the existing notes publication remains one vector union.

No R-level collection loop was added. The existing quantity-step kernel's
bounded search remains the stated exception; there is no new loop over
pulses, bars, events or diagnostics.

## Timing check deferred

The exact review.reason check "Recompute the timing record from its raw
files" could not be made: decision (12)'s window has not run and awaits the
maintainer's free-machine instruction. Accordingly I have not assessed
actual program/work identity in recorded rows, alternating pairs, host
conditions, completeness of attempts, validity, medians or ratios. None
is counted as passed or failed. The registered protocol describes two
bare-verb run cells, eight pairs and no basis cost claim or imported Cut 44
bound (dev/bench/timing/protocols/cut45-sizing-basis-1/protocol.md:1).
Its existence is not a timing result. LDG-3358 and cut closure remain open.

## Execution record for this review

Ran with the prescribed R 4.6.1 executable and named installed libraries:

- bare_verbs.R on base-8f6b2a4e and cand-final, then bare_compare.R:
  75 cases, 36 refusals, zero differences, BARE_VERBS_IDENTICAL.
- bare_compare.R on the supplied bare-base-b/bare-3355-a-b and
  bare-base-b/bare-3357-a records: the same identical result for each.
- run_probes.R on base-8f6b2a4e: WS10_EXERCISES_OK and
  WS10_RESPONSE_PROBE_OK, with the printed quadprog substitution.
- run_suite.R for test-strategy-outputs.R separately in debug 1 and 0:
  441 expectations each, zero failures, errors or skips.
- run_suite.R for test-execution-and-target-semantics.R separately in
  debug 1 and 0: 84 expectations each, zero failures, errors or skips.
- Read and summed both supplied final-suite count records, and read the
  supplied build/check logs. These are inspection of existing evidence,
  not fresh suite or check runs.

New evidence outputs use the review-ws75- prefix in the authorized shared
record location. R startup emitted locale-setting warnings; every invoked
R script completed with exit 0 and no test skip.

Did not run the whole suite, package build/check, timing, debug-comparison,
lint, article rendering, or a mutation campaign. Did not use load_all(),
open private/vendor data, change product/tests/tickets, or commit, push or
change branches. The sole repository edit is this report.
