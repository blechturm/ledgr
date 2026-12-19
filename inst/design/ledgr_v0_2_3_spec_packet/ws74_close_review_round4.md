# Workstream 74 close review, round 4

Date: 2026-12-19.
Mode: Type 1; R3-1 through R3-4 and the maintainer-chosen correction.
Reviewer: Codex (GPT-6), independent clean-context reviewer.
Reviewed commit: e4f46c1d, as identified by the supplied checkout record.
Brief: drafted by Claude, the implementing agent; it states that the
maintainer had not read the brief and had chosen the correction on 2026-12-19.

Verdict: **CHANGES_REQUIRED**.

The named integer/dyadic regressions in R3-1 are repaired, and R3-2's
unvisited lot is now consumed. R3-4's replacement row is installed exactly.
The whole-close branch implements the chosen rule, including the guard
against mixed-sign openings. A retained LDG-3353 calculation nevertheless
can publish an infinite position in production (R4-1). The universal
whole-unit claim remains too broad (R4-2), and R3-3's extraction still uses
the fixed product to supply reference cells (R4-3).

These are implementation and evidence findings. They do not ask to replace
the chosen whole-close rule or the net-from-live-lots rule. Further
correction returns to the maintainer under `AGENTS.md:44` and
`inst/design/rfc_cycle.md:333`.

## Findings

### R4-1. The final lot sum can overflow after the production overflow decision

Severity: high. Blocking: yes. Product defect: yes; introduced by the
net-from-lots part of LDG-3353, retained in this revision, also reproduced
on the first LDG-3353 library. It is not introduced by the new whole scan.

Authority: `inst/design/contracts.md#contract-execution-fills-and-lots`
(finite-input fill overflow refuses),
`inst/design/contracts.md#contract-execution-fold-carrier` (finite book and
applied columns, production non-finite refusal), and
`inst/design/contracts.md#contract-execution-accounting-events` (calculation
before publication).

Evidence: `R/lot-accounting.R:885` decides `nonfinite` and classifies fill
overflow before `R/lot-accounting.R:1021` performs the new left-to-right
sum. That sum can overflow on a valid book containing lots of both signs.
The production applied-row check at `R/lot-accounting.R:1042` is conditional
on the earlier `nonfinite` value. Debug's unconditional check at
`R/lot-accounting.R:1046` catches what production misses.

Reproducer, using the installed operations and an opening constructor that
validates the resulting book:

```r
b <- ledgr:::ledgr_lot_book_from_opening("A", lots = list(
  instrument_id = rep("A", 4),
  qty = c(-5e307, 1e308, 1e308, -1.5e308),
  price = rep(0, 4)))
ledgr:::ledgr_lot_book_problem(b) # NULL; initial net is zero
ledgr:::ledgr_lot_fill(b, 1L, 1L, 5e307, 1e-308)
```

The opening's ordered quantity sums remain finite. The fill consumes its
first negative lot; its earlier net update is finite, about `5e307`, and
its realized P&L is about `-0.5`. The surviving sequence is
`c(1e308, 1e308, -1.5e308)`: its prescribed left-to-right sum overflows
at the second lot. On `cand-lot-c`, debug off returns both
`applied$position_after = Inf` and `book$net_by_inst = Inf`. Debug on
refuses with `ledgr_lot_state_invariant`, `Invalid applied lot rows.`
The before-LDG-3353 library returns a finite position in both modes;
`cand-lot-a` also returns `Inf` with debug off.

Correction: include the final derived net in the production overflow
decision before returning or publishing it. Preserve the contracted
`ledgr_invalid_lot_fill` refusal for a valid finite book and finite fill
whose position calculation overflows, including earliest-row ordering;
debug must not select a different outcome. Extend the existing overflow
topic with this mixed-sign survivor case. Keep the chosen net reduction.

### R4-2. Whole-unit equality is a control result, not a universal invariant

Severity: medium. Blocking: yes, for the acceptance record. Product defect:
no in the candidate behavior below; the candidate corrects earlier drift.

Evidence: `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19116` still
states that whole-unit results are unchanged. The control supports that
statement only for its workload. The restored R3 witness at
`tests/testthat/test-fold-accounting.R:399` is sound but does not establish
the general claim. Integer inputs do not ensure that all intermediate
operations of `(net - old) + remainder` are exact.

A public counterexample uses four constant-price daily bars for A at price
1, zero costs, opening cash `2^53 + 2`, opening position 1 with unit basis
1, and raw targets on the first three decisions
`c(2^53, 2^53 + 2, 2^53)`. The last decision holds; no quantity-step
argument is supplied. Both builds execute the same whole-unit quantities:
`c(2^53 - 1, 2, 2)`.

After the last sale, both books have live lots `c(2^53 - 2, 2)`.
The before-LDG-3353 build reports position `2^53 - 1`; the revised build
reports their correct sum, `2^53`. Final public positions value therefore
changes from `9007199254740991` to `9007199254740992`; final equity changes
from `9007199254740994` to `9007199254740996`. Both runs complete, and
these results reproduce with debug on and off.

The responsible retained calculation is `R/lot-accounting.R:812` versus
`R/lot-accounting.R:1023`. On the old update, subtracting the first
one-unit lot from `2^53 + 2` rounds; the next lot update carries that
error. This example does not call the whole-close branch. Separately, an
admitted opening with lots `c(2^53, 1, 1)` and prices `c(1, 2, 2)`, sold
by its cached position `2^53`, now consumes the two previously orphaned
whole-unit tail lots and changes remaining basis from 4 to 0. That is
also the chosen whole-close rule doing what it says.

Correction: retain the correctness fixes, but record these whole-unit
differences and obtain the maintainer's disposition of the overstated
acceptance claim. Distinguish the byte-equal sampled control from the
conditional arithmetic argument: equality follows when all relevant
integer sums and subtractions are exact, not merely when inputs are
integers. Do not add a quantity cap or restore the old incorrect net to
make an unchanged-output claim true.

### R4-3. R3-3's source record improved, but extraction still regenerates from the fixed product

Severity: low. Blocking: no. Product defect: no; reference-generation and
provenance gap. The amended values themselves remain independently
attributed.

Authority: `tests/README.md:87` requires reproducible fixture provenance
and says that fixture values are never regenerated from current code;
R3-3 requested derivation from the earlier build's live lots.

Evidence: `tests/testthat/fixtures/fold-accounting/PROVENANCE.md:165` now
supplies the pin and amended digests and concrete commands. However,
`tests/testthat/fixtures/fold-accounting/PROVENANCE.md:171` identifies the
fixed build as the commit recording the section, then permits any later
build producing those cells. Its derivation at line 174 explicitly loads
the fixed library. `dev/bench/v0_2_3_cut44_precision/lot_fixture_amend.R:38`
replays that build, and line 54 writes its returned positions into the
reference. It does not derive those positions from the earlier build's
lots. The independent attribution is a separate command, not a condition
of extraction succeeding.

I reproduced all 65 replacements and their exact amended SHA-256, then
independently reran attribution: 52 calls, identical live lots, 36 changed
after-positions, 29 changed before-positions, no other columns or step
records changed. This supports the values without trusting the new net
implementation, but does not make the documented extractor independent
of the product supplying its reference cells.

Correction: make the documented derivation take the pinned inputs and
the named earlier build's captured live-lot sums as the source of the
replacement positions, propagating each derived after-position to the
following before-position. Keep the fixed build for comparison and
attribution. Name the exact fixed source commit and retain the recorded
digests and unchanged-byte checks; remove the permission to substitute
arbitrary later product builds as reference sources.

## What is clean

- **R3-1's named defects are repaired.** The integer remainder is exactly
  one and the dyadic remainder is exactly `3 * 2^-53`; the partial and
  oversized dispositions refuse. Independent probes also covered the
  corresponding negative positions in both debug modes. The public
  `2^51 + 1` opening witness now passes in both modes. The implementation
  no longer multiplies cleanup by FIFO depth (`R/lot-accounting.R:802`).
- **R3-2 is repaired.** A whole sale and disposition consume both lots
  `c(1, 2^-53)`, despite the cached position being 1. The opposing-sign
  scan at `R/lot-accounting.R:762` requires a consuming operation, an
  opposing nonempty position, exact quantity equality and every live lot
  opposing the operation. Mixed-sign openings `c(5, -2)` and their sign
  reversal do not enter it: selling the net retains the opposing lots,
  and a disposition still refuses. This agrees with the pinned
  `repeated_instruments` case.
- **The whole-close mechanics implement the chosen rule.** Taking each
  lot entire at `R/lot-accounting.R:789`, continuing past zero remaining
  quantity at line 814, and setting `close_qty = quantity`, `open_qty = 0`
  at line 818 are consistent with that rule. Realized P&L and basis deltas
  use each actual consumed lot's quantity and price, not a rescaled final
  take. An independently constructed opening `c(1, 2^-53)` at prices
  `c(1, 2^53)` closes with zero basis and the sequential FIFO realization,
  including the tiny lot's material basis. The simple path still admits
  only empty opens and exact single-lot closes; direct simple/general
  comparisons passed for long and short single-lot closes, and the topic
  ran with its debug differential check.
- **One-ulp boundary probes show the intended narrower change.** For
  the two-lot book `c(1, 2^-53)`, quantities `1 - 2^-53` and `1 + 2^-52`
  retain the pre-existing consumption, realization and disposition
  refusal behavior. The revised net reports the surviving tiny lot
  instead of the old inconsistent zero. Exact quantity 1 now exhausts
  both lots. Both signs and debug modes agree. These probes are not an
  exhaustive proof for every history; R4-1 identifies a separate retained
  failure of the production finiteness guarantee.
- **R3-4 is closed.**
  `dev/bench/v0_2_3_cut44_precision/timing/record.csv:16` is exactly the
  requested row: medians `2.597791`, `2.703336`, ratio `1.040629`, reported
  apart. `dev/bench/v0_2_3_cut44_precision/README.md:1187` correctly says
  that the window timed the first LDG-3353 build. Whether it stands for
  this revision remains explicitly open to the maintainer.
- **The historical retraction is clear.**
  `dev/bench/v0_2_3_cut44_precision/README.md:1143` expressly withdraws
  both the step-scaled snap and the one-sign assertion above it. The
  ticket's later evidence at
  `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml:19157` likewise
  supersedes its first implementation record. The dust bullet at
  `inst/design/contracts.md:891` describes the implemented whole-close
  guard and restored one-epsilon cleanup; it does not license a wider
  snap. The existing tiny partial-lot deletion is explicitly acknowledged
  at `dev/bench/v0_2_3_cut44_precision/README.md:1160`.
- **No separate seven-shapes finding on the new scan.**
  `R/lot-accounting.R:765` prepares offsets and depths once, reads flat
  primitive lot slots, and updates a typed local logical accumulator by
  index. Its stated purpose is to establish opposition of every live lot
  before whole-close consumption, since openings can mix signs. It is
  restricted to equality candidates and vectorized across instruments.
  It creates no row frames (shape 1), per-ID table filters (2), parsing or
  formatting (3), JSON (4), unused result or independent duplicate FIFO
  (5), pairwise validator (6), or environment-held scalar buffer writes
  (7). No execution-mode branch or second engine is added. No timing
  conclusion for this extra pass is inferred from the earlier window.
- **The sampled records agree.** The two supplied whole-unit control
  files match the respective workstream-73 SHA-256 entries at
  `dev/bench/v0_2_3_cut44_precision/records/digests.csv:327` and line 328.
  The supplied lifecycle records contain 28/0 Windows and 25/0 Ubuntu;
  the policy record contains 217/0. These do not resolve R4-1 or prove
  universal whole-unit equality.
- **The parked item remains non-binding.** Its count limit and
  eight-decimal order of magnitude at `inst/design/horizon.md:45` are
  consistent with double integer precision. It authorizes no current
  fixed-point implementation. No comparative survey of other frameworks
  was performed for its broad industry characterization.

## Execution and limits

All ledgr loading used only the three installed libraries named by the
brief, with debug selected before loading for mode comparisons. No source
loading of ledgr and no `load_all()` were used.

- Revised `test-fold-accounting.R`: 331 expectations in each debug mode;
  zero failures, errors, warnings or skips. This includes the public R3
  witness, the amended fixture and existing overflow, through-lot,
  realized-witness and disposition-refusal cases.
- Independent old/revised kernel probes in both modes: integer and dyadic
  boundaries, short positions, tiny tails, mixed-sign openings, direct
  simple/general comparisons, near-whole quantities, price-scaled basis
  probes and overflow. The first LDG-3353 library was additionally used
  to attribute R4-1's production overflow to the retained change.
- The new four-bar whole-unit public counterexample ran on the earlier
  and revised libraries in both modes, with exact numeric fill,
  positions-value and equity output. All four runs completed.
- The copied random search: 3,000 histories with default debug, then
  3,000 with debug explicitly on; zero failed dispositions, refused
  whole sales or dirty whole sales. Its small, same-sign histories do
  not exercise R4-1 or the large-integer case.
- The documented amendment and attribution commands were rerun. The pin
  hash matches provenance; the generated amendment has SHA-256
  `61b946887a82f6794c0ffb109933ea36722e2999a57c43b256bbec0f085f719e`,
  matching the record and checked-out fixture after checkout CRLF is
  normalized to Git's LF form. Control hashes and supplied lifecycle and
  policy counts were read independently.

I did not run the whole suite, package build/check, timing jobs, the
lifecycle or policy runners, Ubuntu execution, lint, or
`tools/debug-comparison.R`. The revised README's whole-suite and private
replay results remain implementer evidence. R3-4 was checked against its
exact requested replacement; raw timing medians and commit-backed timing
validation were not rerun. Locale startup warnings occurred in R; the
topic tests themselves reported no warnings.
Git refused the read-only status command as an unsafe repository; no Git
configuration was changed, and checkout identity is the brief's supplied
record rather than an independently verified Git result.

No private data, vendor inputs or private research checkout was accessed.
The shared cut directory was not recursively listed or searched. Scratch
outputs use the authorized `reviewer-r4-` prefix. Only this report was
written in the reviewed worktree; no commit, push or branch change was made.
