# Cut 46 evidence: a carried opening's positions equal its lots exactly (LDG-3339)

Cut and decisions: `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml`,
cut `46`, workstream `76`, ticket `LDG-3339`. Base: `85fbbd32`
(release/v0.2.3 on origin, Cut 45 closed).

## Runner

`run_cases.R <library> <repo root> <debug 0|1> <output dir>` runs the cut's
measured cases on one installed build and writes `cases.csv`, one row per
case: outcome and detail (dispositions, their quantity, whether it equals
the position before, fills, live lots left in the ledger's lot book, run
rows written). All inputs are synthetic daily sessions at 10, zero cost.

- `ticket_*`: targets `c(.1, 1000.1, .1, .3, 10.1, 1000.1, .3)` on days 1
  to 7, then hold; without and with a known-inactive delisting on day 9.
- `one_lot_<k>ulp_*`: one carried lot of 100.5 with the position k units
  in the last place above it (k = 0, 1, 2; one unit is
  `64 * .Machine$double.eps`), with a day 2 delisting and with a sale to
  zero from day 2.
- `three_lots_position_*`: lots 0.1, 0.2, 0.3; FIFO-order net
  `(.1 + .2) + .3 = 0.6000000000000001`, `sum()` gives 0.6.
- `lot_without_position`, `position_without_lot`, `explicit_zero_position`,
  `null_lots`: the name, zero and NULL-lot rules of decision (2).
- `handover_*`: walk-forward's hand-over rebuilt from a run's ledger (replay
  positions against the net of the book built from the handed lots) for
  three drifted target histories.
- `walk_forward_session_delisted_in_window2`: a two-window carry session,
  the ticket's sequence in window 1, a delisting on day 12 in window 2.

## Base record (before the product edit)

`records/cases-base-d1.csv` and `records/cases-base-d0.csv`, installed build
of `85fbbd32`; debug on and off give identical rows. As decision (4)
expects:

- passes (fixed by Cut 44): `ticket_delisted_day9` disposes 0.29999999999984084,
  identical to the position before, no live lot; all three hand-overs are
  exact; the two-window session completes with one whole disposition.
- accepted mismatches: the 1-unit carried lot and `three_lots_position_0.6`
  complete (the dust snap absorbs one unit); the 2-unit lot refuses at the
  delisting with `ledgr_lot_state_invariant` ("Disposition left live lots
  after reaching zero position."), one run row written, and its sale to
  zero completes leaving a live lot of -2.8421709430404007e-14.
- already refused by the old name check: `lot_without_position`,
  `position_without_lot` (`ledgr_invalid_config`, no run row).

## Candidate record

`records/cases-cand-d1.csv` and `records/cases-cand-d0.csv`, installed build
of the candidate (only `R/config-validate.R` changed under `R/`); debug on
and off identical. Every mismatch (1 and 2 units, `three_lots_position_0.6`,
both name cases) refuses with `ledgr_invalid_config` and "Config field
opening.carried.lots must sum to opening.positions." with no run row
written. The exact cases, the explicit zero, NULL lots, the ticket's
witness, the hand-overs and the session are unchanged from the base rows.

## Witnesses

- `tests/testthat/test-valuation-and-terminal-outcomes.R`: "a delisting
  after fractional trading disposes the whole position and leaves the
  instrument flat".
- `tests/testthat/test-walk-forward-fold-lifecycle.R`: "a carried position
  after fractional trading equals its lots and a later delisting disposes
  all of it" (the hand-over checked against `Reduce()` over the lots), and
  "a carried opening refuses positions that are not exactly the nets of its
  lots" (nine refusals, no run row: six quantity and name mismatches plus, after the close
  review's round 1, two finite lots whose book overflows and a duplicated
  position name; the exact three-lot opening, also reopened from its
  stored configuration with `ledgr_run_open()`; an explicit zero; NULL
  lots).

On the base build the refusal witness fails (the 0.6 and 1-unit openings
are accepted, the 2-unit opening refuses at the delisting with
`ledgr_lot_state_invariant`); the delisting and session witnesses pass
there, as Cut 44 fixed that route. On the candidate both touched topic
files pass with debug on and off (212 and 172 expectations, 0 failed).

## Timing

Protocol `dev/bench/timing/protocols/cut46-carried-opening-1/`, registered
before any slot: cells `carried_run` and `carried_reopen`. Not run: on
2026-12-20 the maintainer disposed of the timing obligation ("yes, skip
it"; cut 46 `timing_disposition`). No timing record exists for this cut.

## Verification

On the candidate (only `R/config-validate.R` changed under `R/`), installed
into a fresh library, with R's temporary directory on another drive:

- whole suite, debug on: 8,734 expectations, 0 failed, 0 errors, 0 skipped,
  77 files; debug off: the same counts (Cut 45's final tree had 8,701);
- `tools/debug-comparison.R`: identical, 12 workloads, 57 compared outputs;
- blocking lint (`tools/run-advisory-lint.R --fail-on-findings=true`): 232
  files, 0 findings.

No package check: the change touches no API, runner, snapshot or CI path
(decision (8)).

### After the close review's round 1

The check also refuses a duplicated nonzero position name and treats a
`ledgr_lot_state_invariant` from building the opening book (finite lots
whose arithmetic overflows) as a mismatch. Three refusal cases were added
and the three-lot witness now reopens its stored run. On the first
candidate the new cases fail (`ledgr_lot_state_invariant` at
`overflow_qty`); on the corrected build both touched topic files pass with
debug on and off (212 and 176 expectations, 0 failed). Corrected build,
fresh library, temporary directory on another drive: whole suite 8,738
expectations, 0 failed, 0 errors, 0 skipped, 77 files, debug on and off;
debug comparison identical (12 workloads, 57 outputs); blocking lint 233
files, 0 findings.

