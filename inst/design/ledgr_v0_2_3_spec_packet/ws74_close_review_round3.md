# Workstream 74 close review, round 3

Date: 2026-12-18.
Mode: Type 1; round-2 corrections and LDG-3353, including its evidence.
Reviewer: Codex (GPT-6), independent clean-context reviewer.
Reviewed commit: a05bff2d, as identified by the supplied checkout record.
Brief: drafted by Claude, the implementing agent; it states that the
maintainer had not read it.

Verdict: **CHANGES_REQUIRED**.

R2-1 and R2-2 are closed. LDG-3353 fixes its recorded history, but the
wider snap removes real quantities and changes whole-unit execution
(R3-1). A whole-position close can still leave an unvisited tiny lot
(R3-2). There are two smaller evidence-record findings. These are
implementation and evidence findings against the stated contracts, not
a proposal to redesign accounting. Further correction work returns to
the maintainer under the third-round rule in `AGENTS.md:44` and
`inst/design/rfc_cycle.md:333`.

## Findings

### R3-1. The enlarged snap erases real remainders and admits refused dispositions

Severity: high. Blocking: yes. Product defect: yes; new regression.

Authority: `inst/design/contracts.md#contract-execution-fills-and-lots`
(representation cleanup only, partial and oversized dispositions refuse),
`inst/design/contracts.md#contract-execution-fold-carrier`, and
`inst/design/rfc/rfc_typed_fold_carrier_v0_2_3_synthesis.md:258`.

Evidence: `R/lot-accounting.R:781` applies the step-scaled tolerance to
every consuming row, without establishing that its remainder is arithmetic
residue. Lines 782 and 784 discard either the unfilled quantity or the
remaining lot. The exhaustion check at `R/lot-accounting.R:906` then sees
an empty segment and no open quantity, and accepts a disposition that
previously refused.

Small reproducers, using only books produced by the installed kernels:

```r
fill <- ledgr:::ledgr_lot_fill
dispose <- ledgr:::ledgr_lot_disposition
blank <- function() ledgr:::ledgr_lot_book(1L)

b <- fill(blank(), 1L, 1L, 2^51 + 1, 1)$book
fill(b, 1L, -1L, 2^51, 1)     # must retain exactly one unit
dispose(b, 1L, -1L, 2^51, 0)  # partial: must refuse

b <- fill(blank(), 1L, 1L, 2^51, 1)$book
dispose(b, 1L, -1L, 2^51 + 1, 0) # oversized: must refuse

b <- fill(blank(), 1L, 1L, 1, 1)$book
fill(b, 1L, -1L, 1 - 3 * 2^-53, 1)
dispose(b, 1L, -1L, 1 - 3 * 2^-53, 0)
```

On `cand-r1-a`, the first sale leaves one unit; all three dispositions
refuse with `ledgr_lot_state_invariant`; the last sale retains exactly
`3 * 2^-53`. On `cand-lot-a`, both sales leave no live lot and position
zero, and all three dispositions succeed. The dyadic subtraction is exact:
its remainder is a real requested holding, not subtraction error. These
results reproduce with debug on and off. The candidate can also keep
positive cost basis after deleting the remaining position.

The whole-unit regression is reachable through public execution. I ran
three constant-price daily bars for A at price 1, with opening cash 0,
positions `c(A = 2^51 + 1)` and unit cost basis 1, zero costs, and no
quantity-step argument. The first decision targets one unit; subsequent
decisions hold. Both builds sell exactly `2^51` units on day 2. The old
build retains position value 1 and equity `2251799813685249`; the candidate
reports position value 0 and equity `2251799813685248`. Both runs complete
with debug on and their fills reread after reopen. Whole-unit sizing has
no fractional step-count range restriction (`R/quantity-step.R:17`;
`inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:18883`). Every quantity
and subtraction in this example is exactly representable.

The subtraction-error allowance bounds possible error; it does not prove
that every smaller value is error. Exact integer arithmetic therefore
does not establish the unchanged-whole-unit claim at
`inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19105`. The sampled control
does remain byte-equal, but cannot prove that universal claim. The
unchanged-refusals assertion at
`dev/bench/v0_2_3_cut44_precision/README.md:1108` is also false.

Correction: preserve genuine partial remainders and the partial/oversized
disposition refusals; restrict representation cleanup to justified
matched-close residue. Add the exact integer and dyadic witnesses to the
existing lot topic, and retain a public whole-unit run witness. A genuine
tiny lot must likewise survive a genuine partial sale: opening `2^-53`
and selling `2^-54` currently deletes the unsold half in both builds, so
that is an existing defect, not a new regression. Do not solve these cases
by imposing an uncontracted quantity minimum or by weakening their inputs.
Reconcile the contract and evidence with the corrected behavior, and
return the changed kernel's timing disposition to the maintainer.

### R3-2. A whole-position close can stop before a tiny live lot

Severity: medium. Blocking: yes. Product defect: yes; an existing refusal
remains, and the sale's reported residual changes in this patch.

Authority: `inst/design/contracts.md#contract-execution-fills-and-lots`,
particularly `inst/design/contracts.md:901`, and the disposition exhaustion
rule in the typed-carrier synthesis, Section 3.4.

Reproducer:

```r
b <- ledgr:::ledgr_lot_book(1L)
b <- ledgr:::ledgr_lot_fill(b, 1L, 1L, 1, 1)$book
b <- ledgr:::ledgr_lot_fill(b, 1L, 1L, 2^-53, 1)$book
q <- b$net_by_inst[[1L]] # 1: the prescribed left-to-right rounded sum
ledgr:::ledgr_lot_fill(b, 1L, -1L, q, 1)
ledgr:::ledgr_lot_disposition(b, 1L, -1L, q, 0)
```

Both builds leave the second lot live after the sale and refuse the
disposition with `ledgr_lot_state_invariant`, message
`Disposition left live lots after reaching zero position.` The old sale
reports net zero despite the lot; the new sale correctly sums the survivor
and reports `2^-53`, but still does not satisfy the added exactly-flat
promise. Debug on and off agree.

Evidence: `R/lot-accounting.R:793` continues consumption only while
remaining quantity is positive. After the exact first-lot consumption it
never examines the second lot. The tolerance at line 781 applies only to
the visited slot. The new sum at `R/lot-accounting.R:990` repairs the net
but cannot exhaust that unvisited lot. A forward-error bound on the total
does not imply that this loop visits every residual lot.

Correction: cover full cached-position closes with an unvisited tail in
the existing lot topic, including sale and disposition. Complete the
contracted full-close cleanup while preserving the genuine partial
remainders in R3-1. The claim that all full closes now flatten must not
stand on the current witness or the restricted random search alone.

### R3-3. The fixture amendment lacks reproducible source identities and extraction

Severity: low. Blocking: no. Product defect: no; provenance gap.

Authority: `tests/README.md:87` requires fixture provenance to record pin
commit, inputs, projection, digests, accepted differences and extraction
command; `tests/testthat/fixtures/fold-accounting/PROVENANCE.md:54`
requires the authority and exact transformation for a changed cell.

The value diff and independent attribution are sound (below). However,
the new section at
`tests/testthat/fixtures/fold-accounting/PROVENANCE.md:143` identifies its
sources only as the build before the change and the fixed build. It gives
no exact build commits or new digest, no concrete attribution invocation,
and no command for the cell replacement it describes at line 158. The
original extraction command at line 9 reproduces the old pin, not these
65 amendments. The generic checker usage at
`dev/bench/v0_2_3_cut44_precision/lot_attribution.R:4` does not extract the
amended fixture. This prevents a future reviewer from reproducing that
amendment from the provenance record alone.

Correction: add the exact old and fixed source commits, the digest(s) for
the amended reference, the attribution invocation with reproducible
library placeholders, and the extraction/transformation command deriving
the amended positions from the old build's live lots. Record the
maintainer-authorized LDG-3353 difference explicitly. Keep the existing
pin identity and unchanged cells; do not regenerate reference values from
whatever product build happens to be current.

### R3-4. The fractional timing row does not reproduce from the raw window

Severity: low. Blocking: no. Product defect: no; transcription discrepancy.

Evidence: `dev/bench/v0_2_3_cut44_precision/timing/record.csv:16` records
base median `2.597790`, candidate median `2.703340`, ratio `1.040630`.
Direct medians of the supplied gate-lot raw rows are
`2.59779095649719` and `2.70333564281464`, ratio `1.040628629511`.
The four whole-unit ratios reproduce; this discrepancy changes no gate
verdict and no fractional performance claim.

Correction: replace that row with:

```csv
gate-lot,run_rebalance_fractional,run,8,2.597791,2.703336,1.040629,,reported apart
```

## What is clean

- **R2-1 is closed.** `tests/testthat/test-strategy-outputs.R:692` completes
  the held-add fields. The new weighted case at line 707 checks all seven
  fields on both pulses, including liquidation, held sizing, positive
  weight rounded to zero and unavailable input; line 757 supplies independent
  pooled-coverage arithmetic and the rounded-to-zero count. The inspection
  case at line 780 compares complete existing runs, ledger, equity and
  diagnostic tables, and line 797 completes its seven evidence fields.
  LDG-3350 records the acceptance pointers at
  `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:18913`.
- **R2-2 is closed as requested.** Both replacement sentences are installed
  at `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19043` and line 19064.
  The later private-replay completion is separately recorded at line 18983;
  final verification remains LDG-3352's open obligation.
- **The ordinary net-from-lots mechanics are correct.**
  `R/lot-accounting.R:992` uses the post-growth offsets and post-compaction
  head indices. A consuming partial sale sums the remaining FIFO sequence;
  an empty close retains exact zero; a reversal sums the newly appended
  opposite-side remainder; a non-consuming buy retains its ordered append
  arithmetic. A hand-expected three-instrument block with compaction and
  segment growth together, a reversal and a non-consuming add passes in
  both debug modes, with positions `c(3.5, 11, 1)`, correct close/open
  quantities, basis 15.5 and unchanged input book. The simple path admits
  only empty opens and exact single-lot closes (`R/lot-accounting.R:642`),
  which do not enter the new summation. No simple/general divergence was
  observed under debug comparison in the topic tests and lifecycle probe.
  The overflow, through-lot and realized-witness refusal code remains;
  exhaustion is weakened by R3-1 despite its unchanged check.
- **The 65 fixture values are attributed.** Independent comparison with
  round 2 finds exactly 40 changed rows of `random_conflict_free_1`: 29
  `position_before` cells and 36 `position_after` cells; every other field
  is unchanged, and the steps file is byte-equal. Re-running
  `dev/bench/v0_2_3_cut44_precision/lot_attribution.R:16` uses separate
  installed builds, captures the earlier build's actual live lots, and
  sums those lots independently of the new net computation. All 52 calls
  have identical live lots; all 36 changed after-positions equal the old
  lots' left-to-right sum; no other output column or step record changes.
  The candidate's topic test also matches the revised fixture in full.
  This is not the new kernel checking its own net against itself.
- **The witness has independent expectations and detects the defect.**
  `tests/testthat/test-fold-accounting.R:358` states the expected 0.625487
  by arithmetic; exactly one lot remains, so its independent sum has no
  summation-order ambiguity. Flatness, zero opened quantity and the two
  coarse refusal examples are asserted separately. On the old build the
  file has two failures and one error: the revised fixture comparison,
  the net-versus-lot assertion, and the disposition refusal. Those refusal
  examples do not exercise the tolerance boundaries in R3-1.
- **Fold and stored reconstruction share the changed kernel.**
  `R/accounting-replay.R:515` uses the same operations; line 553 derives
  position history from their applied positions, rather than a separate
  delta sum. Terminal settlement installs the returned net at
  `R/terminal-outcomes.R:180`. The lifecycle probe passes its reopening,
  recovery, promotion and walk-forward checks. This establishes consistency
  on those exercised paths, not correctness of the boundary cases above.
- **The seven shapes introduce no separate style finding.** The new depth
  loop at `R/lot-accounting.R:995` has the stated reason: canonical
  left-to-right addition over FIFO lots, vectorized across instruments.
  It prepares offsets/depths once and writes a typed local accumulator by
  index. It creates no row frames, repeated ID/table filters, parsing or
  formatting, JSON, validator pairs, or environment-held scalar buffer
  writes. Its repeated summation is the specified net derivation after a
  consuming transition, not unused work. It adds no execution-mode branch
  or second FIFO.

## Timing audit

I ran the unmodified `gates.R judge` against the supplied A/A and gate-lot
attempts. It could not complete its commit-backed input verification:
Git refuses this checkout as unsafe in this session, including a
command-scoped safe-directory attempt. The checker consequently reports
the recorded harness commits unavailable. I did not change Git settings,
patch the checker, or treat that run as a validated gate. Independent calls
to the shared checker for A/A, gate and gate-lot produce only that
commit-access failure; the remaining checks report no failures.

I separately recomputed every raw median and ratio for all three windows.
Each has 80 measured rows, eight pairs per cell and 82 host snapshots;
no raw row or host snapshot records a foreign R process. The frozen bounds
recompute exactly from A/A as `1 + max(0.03, 3 * abs(r_AA - 1))` at the
registered precision. For the changed kernel:

| Cell | Raw gate-lot ratio | Frozen bound | Arithmetic result |
| --- | ---: | ---: | --- |
| run_rebalance_bars | 0.996005164 | 1.03 | PASS |
| run_adjust_bars | 0.989110797 | 1.03 | PASS |
| run_rebalance_sessions | 1.006780848 | 1.03 | PASS |
| sweep_rebalance_bars | 0.999117631 | 1.03 | PASS |
| run_rebalance_fractional | 1.040628630 | none | reported apart |

These reproduce `dev/bench/v0_2_3_cut44_precision/timing/record.csv:12`
through the whole-unit rows; R3-4 identifies the fractional transcription.
Commit ancestry and the saved harness copies' equality to their recorded
commits remain unverified here. No timing job was started.

## Execution and limits

All ledgr loading used only `cand-r1-a` and `cand-lot-a`, the installed
libraries named by the brief. Debug was set before loading.

- Candidate, debug on: `test-fold-accounting.R`, 320 expectations, and
  `test-strategy-outputs.R`, 303 expectations; zero failures, errors or skips.
- Earlier build, debug on: the current `test-fold-accounting.R`, 315 reached
  expectations, two failures and one error as described above, no skips.
- Candidate lifecycle probe, debug on: 28 checks, zero failures, including
  workers, reopen, promotion, walk-forward and interrupted-run recovery.
- Separate old/new kernel boundary probes with debug on and off; the added
  mixed compaction/growth block on the candidate in both modes. Public
  whole-unit runs and their reopened fills on both builds with debug on.
- Attribution script, direct old/new fixture comparison, recorded Windows
  and Ubuntu control digests, raw timing arithmetic and shared checker.
  Both control files equal the committed workstream-73 SHA256 entries at
  `dev/bench/v0_2_3_cut44_precision/records/digests.csv:327`; this confirms
  those sampled records, subject to R3-1's universal counterexample.
- Inspection of the supplied whole-suite count files: both debug modes
  total 8,484 expectations, zero failures, errors or skips. These are
  implementer executions, not additional suite runs by this reviewer.

Scratch scripts and successful topic records use the `reviewer-r3-` prefix
in the authorized shared scratch area. The first topic executions completed
their tests but the reviewer runner then failed while serializing a list
column; after correcting only that scratch writer, both files were rerun
and the counts above were recorded. Locale startup warnings did not cause
test failures.

I did not run the whole suite, package build/check, timing jobs, the random
search, Ubuntu execution, full fixture regeneration, lint or
`tools/debug-comparison.R`. Their reported results remain implementer
evidence. The private crypto replay and production Sharadar counts were
reviewed only as the aggregate records at
`dev/bench/v0_2_3_cut44_precision/README.md:1010` and line 1024; no private
data, private checkout or vendor inputs were accessed. I did not recursively
list or search the shared cut directory. Only this report was written in
the reviewed worktree; no commit, push or branch change was made.
