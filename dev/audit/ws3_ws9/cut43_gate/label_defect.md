# The label defect of the gate window and its correction

Role: preparation note, WS3/WS9, 2026-12-30. No time from the dry run is
read or reported. Whether a second window happens is the maintainer's.

## Where the label lives

- The frozen protocol composes a slot's work label from the cell's
  arguments and the `source` text of the local input registry
  (`workloads.R`: `cut43_run` and `cut43_read`, through `cut43_input`). The
  registry row is chosen by the loaded build's store schema.
- The text itself lives in my local store registry, not in the protocol
  folder. The protocol says what a row for another schema is: "A candidate
  with another store schema needs its own registry rows for the same sealed
  snapshots" (`protocol.md`, "Inputs and private data").
- My row for the rebuilt schema 137 Sharadar store carried another source
  text than the schema 136 row. The shared checker wants one label per cell
  across both arms (`check.R`, "work differs"); the gate script also wants
  the labels of the A/A record (`gates.R`, the `work()` comparison).

## Correction proposed

One source text per sealed snapshot, whatever the store schema: the schema
137 Sharadar row takes the text of the schema 136 row, which is also the
text the A/A record carries. Path, snapshot id and root stay per store; the
roots are equal. No protocol file changes. The corrected registry is a new
local file; the registry of the window stays as it was.

This rests on reading the two stores as one work: same sealed content (equal
snapshot root; 29 of 29 content digests equal), built at two store schemas.
If the maintainer reads it otherwise, the alternative is a new A/A record.

## Dry run

- The ten registered cells, called once each on the candidate `ab5e0794`
  with the corrected registry (`tools/cut43_exercise.R`), every cell ok.
- `label_check.R` compares each cell's returned label with the A/A record's
  label for that cell: **10 of 10 equal** (`dry_run_labels.csv`).
- The base arm reads its unchanged row, and its labels are the A/A record's
  by construction: the A/A record and the base arm of the window agree on
  all ten.

## What the dry run is not

It did not go through the shared runner and checker. That is not possible
as a preparation step:

- the runner refuses to start without the timing power plan and the P-core
  affinity, and the plan change was authorized for the gate window only;
- the frozen matrix states eight pairs per cell, and the checker refuses a
  record with fewer, so a one-pair record cannot pass it; the runner can
  restrict cells, not pairs.

What stands in for it: in the window's record the checker raised "work
differs" and nothing else, so every other check of the checker passed on a
complete two-arm record of this candidate and these stores. The label was
the one failing check, and the dry run covers it for all ten cells. If a
checker pass is wanted before a second window, it is the runner on a subset
of cells under the timing plan (two Sharadar cells, eight pairs, about
twelve minutes), which needs the maintainer's word for the plan.

## Preparation rule from now on

Before any gate window: run the exercise on both arms' registry rows and
compare the labels with the A/A record's, as here.

## Authorized on 2026-12-30

The maintainer's decision 2 of 2026-12-30
(`dev/release/v0.3.0/maintainer_decisions_2026-12-30.md` on
`plan/release-v0.3.0`): "I accept the two stores as representing the same
sealed workload on the evidence of their identical snapshot roots and all
29 matching content digests. Authorize the proposed correction to the
local workload registry. Preserve the original registry, invalid attempt
and all associated evidence unchanged. No retrospective relabelling or
reinterpretation of that attempt as valid gate evidence."

The correction is a second file beside the first. Both are local input
files and are not in the repository (`registry_versions.R` prints the
lines below):

| Version | File | SHA-256 |
| --- | --- | --- |
| Used by the invalid window, unchanged | `registry_gate.csv` | `2288e051cbd542d1f15355968bef07b52232b46db4c6065d04a9b75b7d4aebd5` |
| Corrected, for any later window | `registry_gate_one_label.csv` | `abb916f52933c1b091b1c43e96595dd0c0f2184ac71c451014fe5054a2b0907e` |

Both hold four rows. One cell differs: the schema 137 row of the Sharadar
fixture (snapshot root `16834a41…`) has source `sharadar-b5f06b03-long`
instead of `sharadar-ab5e0794-long`, the text the base arm's schema 136
row of the same sealed snapshot carries.

The window's record, its checker output and this note's account of it
stay as they are. The invalid attempt is not relabelled and is not gate
evidence. The window and its preliminary two-cell exercise wait for the
maintainer's disposition of the history-read cost
([correction_sizing.md](correction_sizing.md)).

He also asked: "Please incorporate the two-arm workload and label
verification into future campaign preparation." The preparation rule
above is that verification for this protocol. The same prerequisite is
owed in the campaign protocol and in the night drivers: no window starts
until both arms' labels have been exercised and compared. It is not
written there yet.
