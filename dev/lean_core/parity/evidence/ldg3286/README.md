# LDG-3286: the test inventory supplement

Every test change the switch makes beyond the approved LDG-3280 rows, on the
same standard (lean fold core synthesis Q3). tests/ is unchanged. The
approved inventory, `../ldg3280/census/inventory.csv`, is left as it was
approved. This directory holds the inventory Cut 28 applies.

## What is here

| File | What it is |
| --- | --- |
| `inventory.csv` | The supplemented inventory: 233 rows, R001 to R233 (`supplement.R`). Column `ldg3286` says what this ticket did to each row. |
| `census.csv` (`census3286.R`) | The source and caller census over tests/testthat, with the final plan's subjects (LDG-3285) as patterns. |
| `reconcile/` | The 197 existing rows checked against the final plan. |
| `new/` | The census units examined and the new rows R198 to R233 (R229 and R230 from review round 1, R231 to R233 from census round 2). |
| `reconcile/round1.csv`, `reconcile/round1_README.md`, `reconcile/probes/` | Review round 1: the supplement review's F1 to F3 and F5 to F12, 25 corrected rows and their probes. |
| `registry_rewrites.R`, `registry_rewrites.csv`, `claims_registry_affected.csv` | The claims-registry text Cut 28 writes, for the supplemented inventory. |

## The census (`census.csv`, `new/census_dispositions.csv`, `new/gap_census.csv`)

`census3286.R` scans every test block and helper for:
- the functions LDG-3285 deletes, merges, replaces or rebuilds;
- the merge owners;
- the retired controls;
- the identity and schema literals;
- the runner's substrate, the execution spec, the history service, the
  fingerprint and the diagnostic writer;
- the lot kernel's internals;
- the conditions the refusal census makes debug-only or retires.

Hits count transitively through helpers. A unit's direct hits are kept
apart from its inherited ones.

The new-rows agent examined 294 units:
- the 131 census units with a direct hit and no row;
- 104 covered by a helper row;
- 40 that its own gap census found the patterns missed, for example runner
  calls through other spellings and substrate fixtures built from data
  frames;
- 19 already-rowed units.

Each unit has a decision with its reason: 253 need no test change, 37 take
new rows, and 4 go back to their existing rows.

## The reconciliation (`reconcile/`)

Every LDG-3280 row was read against the final owners, names, bodies,
validation placement and anchors. An unchanged name or class was not taken
as evidence:
- 142 confirmed;
- 50 corrected;
- 5 referred to the maintainer.

The census added cross-links to five more rows: R022, R078 and R079 need
R202's prepared substrate; R182 and R186 need R205's call-site edit.

## The new rows (`new/new_rows.csv`, `new_rows_blocks.csv`)

31 rows, R198 to R228, each with its before and after block, its
replacement detector and its registered witness:
- **a:** R198 to R200, the fold-probe helper, the debug-mode helper and
  tests/testthat.R's default;
- **b:** R201 to R212, R214, R215 and R221 to R225;
- **b,c:** R213;
- **c:** R216 to R220 and R226 to R228. The last three are new blocks: the
  retired-key refusal, the stored reader's fee split, and the Q3 setup
  refusal.

Demonstrated: R205, by an identity probe. All seven fixture substrates are
identical to the pin's apart from environment identity, and both witnesses
are rejected.

The other 30 are named Cut 28 gates, each stating the code it needs. R214's
remap_demo run is positive preparatory evidence only. Its gate runs the
remapped LTB-0019 on the final merged kernel and rejects its named mutation,
a sign flip in the general kernel's consumption step (WS48 close review C3).

## Decisions

The maintainer, 2026-11-28 ("agreed to both"):
- **R035, R107 and R222 to R225:** the fold's context builder becomes an
  internal package function, `ledgr_pulse_context_build` in the name map.
  The envelope and the rebuilt `ledgr_pulse_context()` both call it, with
  an optional feature projection. Direct tests keep their fixtures, and the
  `ledgr_invalid_alias_map` refusal keeps its witness at the builder's
  entry.
- **R043:** the whole block retires. LCL-0276 retires with its only
  detecting block. R172 witnesses that each stop applies once, and the
  rebuilt LTB-0279 guards the stages' state.

Settled here, each recorded in its row:
- **R172:** exact counts, as the seam seed review's S9 sets them.
- **R202:** a helper prepares the substrate through the one preparation
  function.
- **R205:** a test-side hydrated-bars builder. There is no data-frame
  branch in the product. Class names drop lean_ for ledgr_ with the
  functions.
- **R216 to R218:** pulse plumbing Section 4's row "Lot input/book/applied"
  is the authority: applied-row checks run in debug only.
- **R226:** class `c("ledgr_retired_control", "ledgr_invalid_args")`, naming
  the key, from every entry. A key passed through `...` is checked by name.
- **R199:** the mode proof uses the debug guard in `ledgr_plan_result` with a malformed plan (review round 1, F7); the pass-through mock of `ledgr_carrier_plan()` is kept as extra evidence.

## Review round 1

The supplement's Type 1 review (Codex, at adbf6f56) returned NEEDS_TYPE_2
on R081 and findings F1 to F12. F4 (R081, the LR-18 placements inside
unchanged functions) is fixed in the LDG-3285 refusal census
(`../ldg3285/placement_check.R`, `call_placements.csv`); R081 is restored to
its approved disposition. F1 to F3 and F5 to F12 are answered in
`reconcile/round1.csv` (25 rows) and `new/new_rows_round1.csv` (R229 and R230,
the CW-10 replacement witnesses); `supplement.R` applies both after the
decisions. Seed v3 of the seam design was accepted by the maintainer on
2026-11-28, so the seam rows bind.

Decided by the maintainer on 2026-11-28 ('b', then 'yes to the others as
well'; tickets.yml Cut 28 amendment_ws48 (6)):
- R040 and R087 b: the companion setups are approved, each beside its
  original fixture;
- R162: the added premature-write control is approved;
- R172: the caller-scan half retires, replaced by the rebuilt ownership check;
- R229: the CW-10 fault read_fast_path retires harness-only, because no
  public call reaches the narrowed name guard (`../ldg3285/dispositions.csv`).
  R229 stays as the record, with no block. R230 keeps state_view_fast's
  witness.

Nothing waits on the maintainer (`supplement.R` prints the list).

## Census round 2 (`new/census_round1*`, `new/new_rows_round2.csv`)

The first review also found the census was not a completeness proof: it
missed the plan=change subjects, functions spelled as values or strings
(`original <- ledgr:::f`, mock names, body-occurrence checks), and top-level
scan constants. `new/census_round1.R` adds all three. 711 units have a new
subject pair; each has a decision in `new/census_round1_dispositions.csv`
(619 no change, 86 covered by existing rows, 6 to new rows), with the method
and the mechanical rule in `new/census_round1_README.md` and its controls in
`new/probes_round2/`. LTB-0015, LTB-0021 and LTB-0485 are no change, each
with its reason.

New rows R231 (D9 extends to the terminal transfer, as R158 extends D1),
R232 (D11's settlement entries re-derived on the changed function) and R233
(D2 keeps its three kept members beside R170's retarget). Their two
questions are settled because each alternative would narrow an existing
scan; R231's eight batch-level list sites are judged on the final terminal
code at Cut 28 under R158's rule.

## Re-review 1

The reviews are filed in the packet:
`inst/design/ledgr_v0_2_3_spec_packet/inventory_supplement_review.md` and
`inventory_supplement_rereview_1.md`. Re-review 1 (at dcba50b9) was
CHANGES_REQUIRED: F1 to F3 and F5 to F12 were resolved, and F4 was not.

- **N1 and N2:** the placement checker. These are fixed in LDG-3285:
  `call_placements.csv` now names each site, `switch_list/placement_sites.R`
  checks every row, and the README section "Placement rules inside
  unchanged functions" has the details. R232 keeps all three settlement
  sources, because LR-18 moves only the shape assertion.
- **N3 (optional):** the census rule's stated limits are corrected in
  `new/census_round1_README.md`. The output handler's LR-15 change is
  recorded in the plan, and its 18 rule units were re-read.

## Re-review 2

Re-review 2 (at 93d31b6d, `inventory_supplement_rereview_2.md`) was
CHANGES_REQUIRED. Its findings P1 to P6 are all on the LDG-3285 placement
table and checker; no inventory row changed. The third correction round
went to the maintainer, who chose the scope (tickets.yml amendment_ws48
(8)). The fixes are in `../ldg3285/README.md`, section "Placement rules
inside unchanged functions".

Settled earlier: R168 was settled by the maintainer on 2026-11-28: R9 is amended to the lean P4 order (pulse plumbing amendment "the order inside P4"), with no code change.

R203, R204, R211 and R219 carry checks for the implementer. They are not
maintainer questions. The question fields of rows R013 to R196 are the
LDG-3280 record of questions the maintainer decided in Cut 27.

## The claims registry

`registry_rewrites.R` extends `../ldg3280/census/registry_rewrites.R` to
the supplemented inventory:
- LCL-0276 retires;
- LCL-0322 is rewritten for the deleted bar packet (A H5, R213);
- LCL-0144 and LCL-0274 survive, with their digests updated (A H1, R219).

The script stops if an entry with a c row has no disposition, and it
caught these three. Result: 62 field rewrites in 18 entries, 78 fields
kept with a reason, 10 entries kept whole and 1 retired.

## Before the switch

The maintainer approves each new and each corrected row, and an
independent Type 1 review verifies them. The rows that use a seam bind only
once the seam seed (LDG-3284) is accepted.

## Commands

```
Rscript dev/lean_core/parity/evidence/ldg3286/census3286.R --tree=<repo> --evidence=<repo>/dev/lean_core/parity/evidence --out=<repo>/dev/lean_core/parity/evidence/ldg3286
Rscript dev/lean_core/parity/evidence/ldg3286/supplement.R
Rscript dev/lean_core/parity/evidence/ldg3286/registry_rewrites.R
```
