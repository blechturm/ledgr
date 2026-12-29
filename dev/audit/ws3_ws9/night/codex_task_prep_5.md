# Codex task, campaign preparation 5: reconcile the unexplained pin-port kinds

Role: task brief for one Codex run in this checkout
(`audit/ws3-ws9-v0.3.0`). Parity work: untimed, serial, light.

## Why

The attribution of the pin-port differences
([pin_port_attribution.md](../parity/pin_port_attribution.md),
[csv](../parity/pin_port_attribution.csv)) left 50 of 118 kinds
`UNEXPLAINED`. Parity is the release's acceptance condition. A difference
that stays unexplained after this task goes to the maintainer as a possible
correctness finding, so the result has to be exact about what was shown and
what was not. Do the four parts in this order.

## Part 1: row-level reconciliation of the price-consequence kinds

About 35 kinds are cash, equity, P&L, quantity and fee differences of 1e-6
or less, in workloads that also show the eight-decimal price difference
(Cut 44, exact prices), and the sweep metrics built on them. They were not
attributed because the comparison files keep only the largest difference
and one example per column.

1. Rerun the affected workloads with the existing runner
   ([pin_port_all.R](../parity/pin_port_all.R)) and keep, for every numeric
   column of every compared table, **every row's** recorded value, current
   value and difference, with the row's key (run or candidate, time,
   instrument, sequence). Add this as an option or a companion script; do
   not change what the existing output files contain.
2. For each row, derive the bound its own price difference allows, from the
   recorded and current values of that same row or of the rows it is built
   from. State each bound as a formula in the report before using it. For
   example: a fill's cash difference against quantity times the price
   difference plus the fee difference; an equity row against the sum of the
   cash differences so far plus position times mark difference; a realized
   P&L against the matched legs' price differences times quantity. Use a
   floating-point allowance of a few units in the last place of the larger
   operand, stated as a number, and nothing looser.
3. Where a quantity itself differs (sizing from equity or cash that already
   differs), the bound has to follow the sizing rule of that workload. If
   you cannot derive it from the recipe, say so; do not widen the bound to
   make the row fit.
4. Classify every row: **inside its bound**, or **outside**. A kind is
   "attributed by bound" only if every one of its rows is inside. List
   every row outside its bound with workload, table, column, key, both
   values, the difference and the bound.

## Part 2: the mixed kinds

Some kinds mix a port effect with a remainder: the public reader drops the
one failed-run row of workload `failures`, which shifts the row alignment
(the attribution names K32 to K37, K48, K53 and K96 to K108). Align those
tables on their key, excluding the row the public reader does not return,
then reclassify what remains with the same three classes as below.

## Part 3: the six structural sweep-record kinds

K79 to K83 and the candidate-input columns: sweep provenance version 2
against 5, six more attribute rows, candidate inputs with 14 against 17
columns, native diagnostics detail. For each, name the owning cut and the
rule from `inst/design/ledgr_v0_2_3_spec_packet/tickets.yml`,
`inst/design/contracts.md` and `NEWS.md`, and list the fields that changed:
which were added, removed or renamed, and by which ticket. An owner needs a
citation that names the field or the version, not a resemblance. A field
with no citation stays `UNEXPLAINED`.

## Part 4: the changed message

K111 to K113: for a non-finite config value the recorded message is
"canonical_json() does not allow non-finite numeric values in config
(Inf/-Inf/NaN)." and today's is "Fold accounting requires finite numeric
values (no Inf, -Inf or NaN)."; the class is the same. Find the commit that
changed which check fires first, or the text, with `git log -S` on both
texts, and the cut that commit belongs to. If no cut owns it, record it as
an undisposed message change with the commit.

## What to produce

1. `dev/audit/ws3_ws9/parity/pin_port_reconciliation.csv`: one row per
   kind that was `UNEXPLAINED` (50 rows), with the kind's number, table,
   column, the class it now has, the rows checked, the rows inside their
   bound, the rows outside, the bound formula or the citation, and the
   largest difference left unexplained.
   The class is exactly one of:
   - `attributed with evidence`: an owning cut with a citation, confirmed
     on values or structure;
   - `attributed by bound`: every row inside the stated bound of its own
     price difference;
   - `unexplained`.
2. `dev/audit/ws3_ws9/parity/pin_port_reconciliation_rows.csv`: every row
   outside its bound (it may be empty), as described in part 1.
3. `dev/audit/ws3_ws9/parity/pin_port_reconciliation.md`, at most 100
   lines: first the three counts; then the bound formulas; then every kind
   still unexplained with what was tried; then parts 3 and 4.
4. Update nothing else. The attribution files of the last task stay as
   they are.

## How to run

One command per call, no pipes, no environment prefixes, no `cd`:

```
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" --vanilla dev/audit/ws3_ws9/parity/pin_port_all.R <ledgr library> . <pin outcomes dir> <fresh out dir> [workload,...]
```

- `<ledgr library>`: `lib-40343f75` inside the folder `ws3-ws9-env`, a
  sibling of this checkout. `<pin outcomes dir>`: the sibling folder
  `pin-outcomes-7f65733f`, read-only. `<out dir>`: fresh folders under
  `E:/ledgr-tmp/pin-port-all/`.
- These sibling paths are command-line arguments only. No path that names
  a user in any file you write; search for `Users/` before you finish.

## Rules

- Serial: one R process at a time. Rerun only the workloads the unexplained
  kinds touch.
- Public functions only, as in the port. Nothing under `R/`, `src/`,
  `tests/`, `man/`, `inst/`, `vignettes/` or `dev/lean_core/` changes. No
  `pkgload::load_all()`.
- Do not tune a bound after seeing which rows fail it. If a formula was
  wrong, say what was wrong and state the corrected formula with its
  reason.
- Do not judge whether a difference is acceptable, and do not write PASS.
- Do not commit, push, create branches or change git configuration.
- Plain sentences. Lead with the three counts.
