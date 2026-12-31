# Codex task, preparation 36: night-sheet wiring for the closed steps

Role: task brief for one session in the checkout `ws3-ws9-campaign`
(branch `audit/ws3-ws9-campaign` at `55fc6e39c`). Do not commit.

**Path rule for every command:** open, list or search nothing in any path
containing `ledgr-research` and nothing under `E:/ledgr-data`. The rule
binds your commands and must not be built into any tool. Scratch:
`E:/ledgr-tmp/night-prep/36`.

**Host rule:** shared machine. Serial, small shapes only, no worker pools
beyond what a driver's own smallest rehearsal uses, no power-plan or
affinity change, all runs together under 20 minutes. No private input.

**Frozen:** nothing under `dev/bench/timing/` changes. No driver under
`night/measure/` changes either; if a driver must change for a row to be
wired, stop on that row and report it.

## Where things stand

The closed preparation branches are merged into this branch (merges
`faa30dd78` to `55fc6e39c`): dispatcher and first/forced/warm opening,
short books, grids, verified opening, Cut 56 port, reads family, Schur.
The night sheets `night/night1.csv` and `night/night2.csv` still carry
`PENDING:` text in most rows; `night/night.R` runs a sheet and
`night/night_selftest.R` tests it.

The maintainer named this wiring a critical-path dependency. The budget
paper's words bind the figures: "Wire provisional limits only." Both
campaign nights remain unauthorized; wiring authorizes nothing.

## Task 1: check the merged helpers first

`night/measure/common.R` and `night/measure/verified-open-v2.R` were each
changed on four branches. The merge was clean as text, but the merged
`common.R` is a combination no driver was confirmed against: the
dispatcher branch's `measure_elapsed` and its `seconds <= 0` rule in
`measure_summary` now also apply to the short-book, grid and reads
drivers, which were confirmed with the older helper.

For each merged driver, run its existing self-test or its smallest
documented public rehearsal on this merged tree and say whether it still
passes. Read the two diffs (`git diff prep/ws3-reads-wf HEAD` and
`git diff prep/ws3-short-books HEAD` on the two files) and say in two or
three sentences whether any confirmed behaviour changes. Do not edit the
helpers; a failure is a finding for the report.

## Task 2: wire the rows

Replace `PENDING:` commands by real command lines where a merged driver
provides the whole step. Keep the placeholders `<candidate>` and
`<report>` as the sheet uses them now. Do not change any minute or memory
figure; if a driver's documented duration contradicts the sheet, list it.

| Row | Wire from | Notes |
| --- | --- | --- |
| `cut43_gate` | existing harness command | base is now `1c07054f87229dcc99bc8fdce5f94f2b55b6da3a`, not `a4813f38...`; nothing else |
| `verified_open_calibration`, `verified_open_comparison` | verified-opening branch | procedure decided by the maintainer: "Require a fresh preflight before every authorized calibration or comparison attempt, including any subsequently authorized repeat." The preflight is part of the row. No attempt-number mechanism. |
| `verified_open_v2`, `worker_startup` | dispatcher branch | |
| `schur_fold` | Schur branch | wire as drafted; the fold-clock question is an open maintainer decision, name it in the report |
| `b_aa`, `b_compare` | as they are | leave; check only that they still parse |
| `short_book_split` | short-book branch | |
| `synthetic_grids` | grids branch, Cut 56 port | the Cut 56 recheck needs its pre-window archive check per build with a one-row registry (`tools/cut56_preflight.R`, `protocol_draft/ws3-assembly-1/`); wire that check into the row |
| `reads`, `reconstruction_peak`, public part of `walk_forward` | reads branch | see task 3 |

Leave `PENDING:` and say why in the report: `h1_record` and
`sampler_neutrality` (the memory observer is not qualified on this host),
`sharadar_grids` and every private part of `reads` and `walk_forward`
(they need the operator-held-input drivers, whose confirmation is not in;
those drivers are not on this branch and you do not fetch them).

If a row mixes a public and a private part, split it into two rows only if
`night.R` and its self-test accept that without a code change; otherwise
keep one row pending and report.

## Task 3: the reads limitation and order

The maintainer closed the reads driver without a further round: "The
existing inventory check is sufficient, provided that its failure prevents
subsequent consumption and the validated manifest remains unchanged.
Record the limitation and the required execution order in the night
sheet. Do not duplicate the check across the three consumers."

The limitation: an interrupted manifest build can leave a manifest without
its digest; the inventory step refuses that state; the reads, counts and
reconstruction steps would consume it.

Put into the sheet: the manifest build, then the inventory, then reads,
counts and reconstruction, in that order; a failed inventory stops those
three; nothing writes the manifest after the inventory has validated it.
Use what `night.R` already offers (row order, the `gate` column or
whatever stops a night) before adding anything. If a code change in
`night.R` is unavoidable, keep it under 15 lines, extend
`night_selftest.R` by the one case, and say why the existing means did not
do. Do not add the inventory to the three consumers' commands. State the
limitation where an operator reading the sheet sees it (a comment column
or a short `night/README` passage that the sheet's header names).

## Done when

`night_selftest.R` passes; every row is either a command a reader can run
or `PENDING:` with a reason in the report.

Report: `night/wiring_report.md`, at most 80 lines, plain ASCII, no home
path (write `<home>/`): a table of all sixteen rows (wired or pending,
from which driver, anything contradicting the sheet's figures); task 1's
result per driver; the limitation text and where it sits; open maintainer
decisions that would change a row. If something in this brief cannot be
done as written, stop and say so instead of working around it.
