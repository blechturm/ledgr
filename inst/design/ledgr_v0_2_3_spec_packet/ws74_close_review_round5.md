# Workstream 74 close review, round 5

Date: 2026-12-19.
Mode: Type 1, limited to R4-1, R4-2 and R4-3 and defects introduced by their corrections.
Reviewer: Codex (GPT-6), independent clean-context reviewer.
Reviewed commit: 5f9ccd14, as identified by the brief; supplied diff 257ed3f8 to 5f9ccd14.
Brief: drafted by Claude, the implementing agent; it states that the maintainer
had not read it and directed the three corrections on 2026-12-19.

Verdict: **CHANGES_REQUIRED**.

R4-1's named mixed-sign survivor case now refuses correctly at its own row
in both debug modes. Moving the sum also erases another, previously enforced
position-overflow refusal (R5-1). R4-2 and R4-3 are closed. This review does
not challenge the whole-close rule or the position-from-live-lots rule.

## Findings

### R5-1. The moved sum can erase an append-time position overflow

Severity: high. Blocking: yes. Product defect: yes, introduced by this
correction; reproduced against round 4 in both debug modes.

Authority: `inst/design/contracts.md#contract-execution-fills-and-lots`
(`inst/design/contracts.md:912`, finite-input position overflow refuses as
`ledgr_invalid_lot_fill`, earliest failing fill),
`inst/design/contracts.md#contract-execution-fold-carrier`
(`inst/design/contracts.md:348`, production finiteness refusal), and
`inst/design/contracts.md#contract-execution-accounting-events`
(`inst/design/contracts.md:670`, the first failing lot row determines
publication-refusal precedence). The ticket explicitly preserves overflow
and every other refusal at
`inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19112`.

Evidence: the remainder append still computes `net[a] + signed` at
`R/lot-accounting.R:847`. It can overflow even though the closing net was
finite and the later ordered reduction of the surviving lots is finite.
The new assignment at `R/lot-accounting.R:881` overwrites that infinity
before the per-row overflow decision at `R/lot-accounting.R:919` reads it.
Unlike the closing-stage snapshot at `R/lot-accounting.R:830`, no retained
append-stage value or predicate preserves this refusal. The aggregate
`sum()` gate may enter the overflow scan, but that scan now sees the
overwritten finite net.

Minimal reproducer, in a fresh session with either debug setting selected
before loading the named installed library:

```r
u <- 2^970
b <- ledgr:::ledgr_lot_book_from_opening("A", lots = list(
  instrument_id = rep("A", 3),
  qty = c(-(2^1022 - 6*u), 2^1022 + 8*u, 2^1023 - 7*u),
  price = c(0, 0, 0)))
stopifnot(is.null(ledgr:::ledgr_lot_book_problem(b)))
ledgr:::ledgr_lot_fill(b, 1L, 1L, 2^1023 - 8*u, 1e-308)
```

This consumes the first short lot and appends the remaining buy quantity
after the two positive lots. At line 847 the historical net plus the
append is `Inf`; the new live-lot reduction is
`1.7976931348623157e+308` (`.Machine$double.xmax`). On `cand-lot-c` the
fill refuses with `ledgr_invalid_lot_fill`, message
`Invalid fill input for lot accounting.` On `cand-lot-d` it succeeds and
returns that finite position. Negating all opening quantities and using
side -1 reproduces the lost refusal with the opposite sign. Both debug
modes agree on each build; the input book remains unchanged.

The loss also changes earliest-row attribution. Extend the opening axis
with B holding one unit at basis 10. Submit A's buy above first, then a
sale of three B units at price `1e308`, both fees zero. B's appended short
basis overflows. `ledgr_lot_first_failure()` returns row 1 on `cand-lot-c`
and row 2 on `cand-lot-d`, in both debug modes and with either sign of A.
With B first, both builds refuse at row 1. Thus this is a changed refusal
and ordering, even though the newly computed final A net is finite.

Correction: retain the append-stage position-overflow evidence before
replacing the net, and include it in the existing late-overflow refusal
with its existing row precedence. Keep the final live-lot sum ahead of
the production decision so R4-1 stays repaired. Extend the overflow topic
with this finite-final-sum case and its two-row ordering witness; retain
the class and message above. No change to either chosen close rule is
needed. Record the correction in the ticket and evidence. Further
correction returns to the maintainer under `AGENTS.md:44` and
`inst/design/rfc_cycle.md:333`.

## What is clean

- **The original R4-1 reproducer is repaired.**
  `tests/testthat/test-fold-accounting.R:470` uses a valid mixed-sign
  opening, puts a valid B fill before A's overflowing survivor sum, and
  requires invalid-fill refusal at row 2. It passes in both debug modes.
  On `cand-lot-c` with debug off, the extended topic case produces one
  failure and one error at lines 476 and 477, as recorded. Independent
  single-instrument probes also confirm the corrected refusal for both
  signs. This does not resolve R5-1's different overflow stage.
- **Finite successful results retain the reduction order.**
  `R/lot-accounting.R:872` reads pre-compaction slots using the original
  segment base and surviving head; line 873 clamps an emptied segment's
  depth to zero. Lines 875-880 add survivors left to right and the pending
  append last. Compaction and growth below preserve this lot order.
  The basis cleanup remains before the sum at `R/lot-accounting.R:856`.
  A deterministic comparison of 376 cases against `cand-lot-c` found all
  370 previously finite successful outputs identical, including complete
  books, slot layouts and applied columns. The six differences were the
  two signs of the repaired survivor overflow and four instances of
  R5-1. The finite cases included mixed-sign openings, partial closes,
  appended remainders and a 300-fill history exercising growth and
  compaction. These sampled results do not establish preservation of all
  refusals.
- **R4-2 is closed.**
  `dev/bench/v0_2_3_cut44_precision/README.md:1211` distinguishes the
  sampled whole-unit control from the exact-arithmetic condition and
  records both round-4 examples as corrections. The narrowed acceptance
  at `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19129` and its last
  evidence entry at line 19201 record the maintainer's disposition.
  I reran both examples on `cand-r1-a` and `cand-lot-d`, in both debug
  modes. The public run executes quantities `2^53 - 1, 2, 2` on both;
  final positions value changes from 9007199254740991 to
  9007199254740992 and equity from 9007199254740994 to
  9007199254740996. The `c(2^53, 1, 1)` opening sale changes from two
  remaining lots and basis 4 to no remaining lots and basis 0. No cap or
  restoration of the old net was introduced. The supplied Windows
  whole-unit control has SHA-256 `603ac2e2...`, matching
  `dev/bench/v0_2_3_cut44_precision/records/digests.csv:328`.
- **R4-3 is closed.**
  `dev/bench/v0_2_3_cut44_precision/lot_fixture_amend.R:43` independently
  reduces the earlier build's live lots. Its trace at line 51 captures
  before/after sums; lines 76-88 verify pinned refusals, every applied
  column and step totals. Lines 92-96 check continuity from each previous
  derived after-position and supply both replacement columns. The writer
  at line 113 takes cells from those sums, not the fixed build's returned
  positions. Running it with `cand-r1-a` alone amended 65 cells: 29 before
  and 36 after. The pin's SHA-256 is
  `7aa963ad3615726e39982bd3ba660fd8ef4328d2cdbab12a1f4bfbbd89f77929`;
  generated output is
  `61b946887a82f6794c0ffb109933ea36722e2999a57c43b256bbec0f085f719e`,
  exactly the committed LF-form fixture. Checkout CRLF was normalized
  solely for that byte comparison. All other columns are unchanged.
  `tests/testthat/fixtures/fold-accounting/PROVENANCE.md:171` now names
  exact fixed commit `e4f46c1d`, removes arbitrary later reference sources,
  and documents earlier-build-only derivation, meeting
  `tests/README.md:87`. Separate attribution against `cand-lot-d` passed:
  52 calls, identical live lots, all 36 changed after-positions equal to
  the earlier lot sums, 29 changed before-positions, unchanged step
  records and no other columns changed.
- **No separate seven-shapes finding on the moved loop.**
  Against `inst/design/manual/optimization_coding_style.qmd:94`,
  `R/lot-accounting.R:870` prepares the eligible rows, starts and depths
  once, reads flat primitive slots and writes a local typed accumulator
  by index, vectorized across instruments. The comment at line 868 states
  why ordered depth iteration is needed; the loop is moved, not added.
  It builds no per-row frames (shape 1), filters no per-ID tables (2),
  parses or formats no elements (3), handles no JSON (4), retains its
  result for the net and refusal check (5), performs no pairwise validator
  (6), and writes no environment-held vector buffer (7). The pending-append
  match is outside the depth loop. No second engine or execution-mode
  branch is introduced. This is no timing conclusion.

## Execution and limits

All ledgr loading used only the named installed libraries. Debug comparisons
selected `LEDGR_INTERNAL_DEBUG` before loading in fresh Rscript sessions.
No ledgr source loading or `load_all()` was used.

- `test-fold-accounting.R` on `cand-lot-d`: 335 expectations, zero
  failures, errors, warnings or skips, separately with debug on and off.
- The same topic on `cand-lot-c`, debug off: one failure and one error in
  the added mixed-sign overflow case; no other failing test.
- Earlier/corrected finite-output and overflow probes described above;
  R5-1 single-row and batch probes on `cand-lot-c` and `cand-lot-d` in
  both modes, with identical outcomes between modes for each build.
- Both round-4 whole-unit examples on `cand-r1-a` and `cand-lot-d` in
  both modes. An initial scratch run called an unexported result reader;
  it was corrected to `ledgr_results()` and all four reruns completed.
- `lot_fixture_amend.R` on `cand-r1-a`, byte/digest comparison and changed
  cell count; `lot_attribution.R` on `cand-r1-a` versus `cand-lot-d`.
- Supplied control digest and lifecycle/policy records inspected: 28/0
  and 217/0 respectively. Their runners were not rerun.

I did not run the whole suite, package build/check, timing jobs, the random
dust search, Ubuntu execution, lint, or `tools/debug-comparison.R`. The
README's whole-suite and private-replay results remain implementer
evidence. Locale startup warnings occurred in R; the corrected topic tests
reported no warnings. Git refused the initial read-only status command as
an unsafe repository; no Git configuration was changed and commit identity
is the brief's supplied record.

No private data, vendor inputs or private research checkout was accessed.
The shared cut directory was not recursively listed or searched. Scratch
files use the authorized `reviewer-r5-` prefix. Only this report was written
in the reviewed worktree; no commit, push or branch change was made.
