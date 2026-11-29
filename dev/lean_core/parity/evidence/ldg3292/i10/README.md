# LDG-3292 item 10: behaviour witnesses for the call placements

Authority: LDG-3292 acceptance item 10; amendment_ws48 (8) and (9);
amendment_ws49b (1) (the production row for `ledgr_facts_accept`); seam
seed v3. Brief: `cut28-scratch/ldg3292_i10_brief.md`.

Candidate: `C:/Users/maxth/ledgr-wt/cut28-lib-final` (installed from
aeeb87d7; `R/` unchanged through 93ab0fce), read only. Tables:
`ldg3285/call_placements.csv` (38 rows, 42 required sites) and
`ldg3285/behaviour_witnessed.csv` (1 family).

Runner: `dev/lean_core/parity/placement_witness.R`.

    Rscript dev/lean_core/parity/placement_witness.R --lib=C:/Users/maxth/ledgr-wt/cut28-lib-final

The driver starts one fresh process per mode (`LEDGR_INTERNAL_DEBUG` 0, 1);
each child reads `.ledgr_debug` itself and stops if it differs from the
requested mode. Exit 1 on any failed site, family case or control.

## What a row needs

Sites come from the pristine installed owner (the call expression, by
target and literal, in the owner's own scope; counts checked against
`expected_sites`). A call or refusal counts for a site only if its
expression is the site's, its calling frame is the owner's (top-level
owner: the current binding; `A/b`: the closure `b` bound in a frame of A,
including the envelope's hashed frame) and the site's frame predicate
holds (publication: `n == 0` / `n > 0`; dispose settled: before / after
`inactive`). Refusals are recorded where they are raised (the site's own
pass-through, `rlang::abort` passed through for abort sites), since the
fold's own handler hides the origin from an outer one.

- `dbg_call` (20 sites): S1 count zero with debug off, positive with debug
  on; a pass-through that corrupts the site's argument refuses with the
  validator's class at the site with debug on and nothing refuses with
  debug off.
- `dbg_assert` (12): a named violating fixture refuses with the original
  class and message at the site with debug on; no refusal with debug off.
- `prod_call` (5): positive count in both modes; rows 10, 11, 12 also
  refuse with their class at the site in both modes on a corrupted
  argument.
- `prod_refuse` (3): rows 17, 23, 26 refuse with class and message in both
  modes. Row 17 (the P1 dividend overflow, `ovf`): debug off at the site
  (`ledgr_accounting_event_error` from `ledgr_facts_accept`); debug on from
  the validator inside `ledgr_facts_accept` (owner frame), as ws49b (1)
  states.
- `prod_effect` (2): rows 8 (`as.numeric`: integer positions installed as
  double) and 20 (`unname`) execute with debug off, by mark and effect.
- Reach: S2 marks (helper-fold-probe.R) after the site's outermost and
  innermost enclosing statements and the statements before them, on a
  separate run of the same fixture; at least one must fire in each mode.

Paths covered: empty and written publication (row 4), scheduled and
terminal dispositions (rows 31, 32: `acq`, `term`), P1 posts (6, 16, 17,
30), risk (28), explicit and implicit diagnostics (21, 22 on a durable
run), spot_fifo (37), the memory sink's legs (18). The merged lot-input
family: three shape/type/distinct-position cases refuse from the debug
block (`invalid()`) with debug on and pass with debug off; three economic
cases refuse with the same message from the debug block with debug on and
from the production rule (`ledgr_invalid_input()`) with debug off.

State fixtures (no input reaches the assertion; each named in the runner):
row 29 (sizing skip on complete planes: the note is written into P2's
notes), row 33 (simple and general lot results differ: an attribute on the
simple result), row 34 site 2 (disjoint chunk columns: cell 1 pre-marked
on a mutated copy of `ledgr_hydrate`).

## Results

`summary.csv`: both modes 38/38 rows, 42/42 sites, 7/7 family cases.
`witness_debug<d>.csv`: one row per owner/target/literal/site and family
case (reached, marks, count, count_total, refusal, verdict, reason).
`controls.csv` (and per mode): 13 controls x 2 modes, 17 informative
cases, all rejected; K0 (the same path, unmutated, 10 sites x 2 modes) all
pass.

| control | shape | rejected in |
| --- | --- | --- |
| K1 | unused nested helper holds the fill check | debug on |
| K2 | installer called from another closure named `settle` | both |
| K3 | negated branch, production reconciliation | debug off |
| K4 | negated branch, debug fill check | both |
| K5a/b | `debug <- .ledgr_debug; debug <- TRUE` in the lot kernel | debug off |
| K6a/b | `.ledgr_debug <- TRUE` inside `ledgr_facts_accept` | debug off |
| K7 | epoch assertion removed (missing site) | debug on |
| K8a/b | unrelated error in a count / refusal fixture | both |
| K9a | fill check called from another closure of the owner | debug on |
| K9b | empty-block publication check removed, written one kept | debug on |
