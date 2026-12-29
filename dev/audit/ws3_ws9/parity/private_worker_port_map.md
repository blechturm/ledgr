# Private parity worker: porting map for v0.3.0

Role: preparation record, WS3/WS9, 2026-12-29. Made by reading only
(a clean-context agent read the worker in `ledgr-research`,
`experiments/v0_2_2-reference/`, against ledgr at the release build and at
tag `v0.2.2`). Nothing was run or edited. No private value is in this file.
One check I ran myself afterwards is marked.

## What the worker is

- A fresh-process worker runs one private workload on a copy of the sealed
  long-window store and writes canonical CSVs with their digests. Six
  comparisons: two minimum-variance runs (W2), two history-strategy runs
  with and without the membership universe (W3), a four-candidate sweep and
  a 26-fold walk-forward (W4).
- `compare.R` has two modes. Against the frozen v0.2.2 reference: equal
  snapshot hash, then equal digest per table, no tolerance. Between two
  arms: named allowances only.
- **It is not written against the v0.2.2 API.** Its API baseline is the
  Cut 28 candidate. The frozen v0.2.2 reference was produced by an older
  worker and holds fewer tables: equity, fills and ledger for single runs,
  the sweep candidates, and the walk-forward folds and scores.

## Mechanical changes (small)

| Where | Change |
| --- | --- |
| Three summary readers | `ledgr_corporate_action_summary()`, `ledgr_valuation_summary()` and `ledgr_run_completion()` are gone. Use `summary(bt, what = "actions" / "valuation" / "completion")`, called as `base::summary` because the worker has its own `summary` object |
| The input store | Rebuilt by v0.3.0; the long-window worker does that |
| Sweep workers | The minimum-variance strategy needs `quadprog` in the arm library |

Every other ledgr call the worker makes exists unchanged. By reading, all
four strategies pass strategy admission: two at tier 1, the two
minimum-variance variants at tier 2 through `quadprog`. Whether the
rewritten minimum-variance body survives admission's exact round-trip test
is undecided by reading; one call without data settles it.

## What a v0.3.0 arm cannot be compared on as it stands

None of these is an outcome difference. Each fails the comparison for a
format reason.

| # | What changed | Effect |
| --- | --- | --- |
| 1 | Snapshot hash (rule 6) | Every hash equality and the hard-coded expected hash fail |
| 2 | Run identity (`config_hash`) | Fails; accepted only under a gate that also pins old commits |
| 3 | A leading `run_id` column in equity, returns, fills and trades | Four table digests change |
| 4 | Ledger | The v0.2.2 reference has `meta_json`; v0.3.0 has typed columns |
| 5 | Diagnostics and explanation tables | JSON text columns became list columns; one new column |
| 6 | Completion summary | Three new fields |
| 7 | Printed text | The print layout was rewritten |
| 8 | Sweep and walk-forward | Typed completion columns; candidate and fold identifiers are hashes and also the sort keys, so row order moves |
| 9 | Commit pins | No existing gate admits a v0.3.0 arm |

**Price precision, checked.** The agent found that v0.2.2 rounded prices to
8 decimals at ingest and v0.3.0 stores them as given, so a rebuilt store
could hold different doubles. I counted on the three-year preparation
store: 0 of 413,526 bars carry a price with more than 4 decimals. The
vendor's prices are therefore unchanged by either rule, and the rebuilt
bars should equal the reference bars. The long-window content check will
show it for the whole window.

## Choices the port has to make

These decide what "parity with v0.2.2 on private data" means for v0.3.0.
They are method, so they go to the maintainer with a proposed default.

| # | Choice | Proposed default |
| --- | --- | --- |
| 1 | What stands in for snapshot-hash equality across versions | The content check of the long-window worker: every snapshot table equal to the v0.2.2 reference by count and digest. Hash equality stays within an arm |
| 2 | Which tables are compared with v0.2.2 | The tables the v0.2.2 reference froze, and no others: equity, fills, ledger, sweep candidates, walk-forward folds and scores |
| 3 | How a table with a changed public shape is compared | Project both sides to the columns they share and that carry outcomes, by a committed column list per table. Identifier and hash columns are excluded, and rows are ordered by an outcome key (time, instrument, candidate row, fold sequence) |
| 4 | Numeric equality | Keep exact `%.17g`. A difference is listed, then attributed, never tolerated in advance |
| 5 | Printed text and summary objects | Not compared with v0.2.2. They were not frozen there |
| 6 | Commit pinning | A new gate naming the v0.2.2 tag and the retained product, taken from arguments |

## Cannot be ported

- Opening the existing sealed stores with v0.3.0. A rebuild is the only
  route.
- Any stored-hash equality across versions.
- Regenerating the v0.2.2 side with this worker: it cannot run on the tag.
  The frozen reference stays the product of the older worker.
- The recorded gates of earlier cuts. They are records of specific commit
  pairs and are left as they are.

## Undecided by reading

- The round-trip of the rewritten minimum-variance strategy (above).
- Whether the decision row the worker picks for its explanation tables is
  still the same row.
- Outcome differences from v0.3.0's own economics. Not assessed here; that
  is what the gate is for.
