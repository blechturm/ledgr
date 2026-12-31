# Night sheet wiring

Both nights still require maintainer authorization. Use a fresh E: report path.
The sheet figures are provisional. Each public/private pair shares its original
allowance. Dry-run totals count both rows.

| Original row | Disposition and source | Allowance or outstanding scope |
| --- | --- | --- |
| cut43_gate | Wired, existing harness | Base updated to 1c07054f87229dcc99bc8fdce5f94f2b55b6da3a. |
| h1_record | PENDING | The H1 memory observer is unqualified on this host. |
| schur_fold | Wired, Schur draft and driver | 32 paired slots and 10 composed processes. Fold-clock disposition is open. |
| verified_open_calibration | Wired, verified-opening draft, preflight and pair checker | Fresh preflight inside the row. Its overhead is unpriced in the 27-minute estimate. |
| verified_open_comparison | Wired, same drivers | Fresh preflight and successful calibration prerequisite. Same unpriced overhead. |
| verified_open_v2 | Wired, dispatcher and V2 parent/check | 14 main processes plus 4 controls and 2 traces. The 8-minute allowance was for 14 main launches. |
| b_aa | Existing command, parsed | 26/52 minutes and 24 GiB. |
| b_compare | Existing command, parsed | 87/174 minutes and 24 GiB. |
| short_book_split | PENDING, short-book checker | Merged inventory requires digests from writers that save bare RDS files. Audit/profile work is unpriced beyond 30 minutes. |
| sampler_neutrality | PENDING | The sampler is unqualified on this host. |
| synthetic_grids | PENDING, grids/grid phases and Cut 56 | Grid digest failure. Thousand-candidate slots lack a documented booked guard. Cut 56 archive declaration is absent here. |
| worker_startup | PENDING, grid-phases | Startup result lacks the digest required by the checker. Isolated replication and first/later job clocks remain unimplemented. |
| reads | Public wired, reads and read counts. reads_private PENDING | Private largest-run and lifecycle drivers await confirmation. The 137-command chain exceeds the documented 19-process scope of the 40-minute allowance. |
| walk_forward | Public wired, walk-forward. walk_forward_private PENDING | Operator-held 26-fold driver awaits confirmation. |
| sharadar_grids | PENDING | Operator-held-input grid driver awaits confirmation. |
| reconstruction_peak | Wired, reconstruction-peak | The draft two-size recipe adds four processes to the four-process/20-minute allowance. |

## Merged rehearsals

Both requested diffs add the dispatcher rule that timed clocks must advance.
Zero summaries previously accepted by common.R now refuse, and short-book/grid
checks inherit the reads branch's digest requirement without corresponding writer
changes. V2 adds process creation times, preserves untimed traces, reports first
close as NA, and keeps a readability-only inventory for its existing output.

| Driver | Smallest public rehearsal or self-test |
| --- | --- |
| common dispatcher / verified-open-v2 | Parent and checker passed. 14 main, 4 controls and 2 trace processes. |
| verified opening | Pair, version-4 receipt and content self-tests passed. The older receipt self-test failed at moved_protocol because it still calls the superseded signature. The input builder's 800,000-row shape was excluded. Standalone preflight passed with an absolute script path on the public tiny registry. A relative launch refused as designed. |
| short-book-audit | Two-book clocks passed on both arms with identical work. Companion check failed for missing base.rds digest. |
| grids | All 15 ten-candidate observations ran. Dispatch failed at final inventory for missing n10_w1_r1.rds digest. |
| grid-phases | The two-worker startup ran. Its reference checker failed for missing startup1.rds digest. |
| reads | 12x90 build, inventory, overview cold/repeated and checker passed. |
| read-counts | 12x90 point count and checker passed. |
| reconstruction-peak | 12x90 reconstruction and cold ledger checks passed. |
| walk-forward | One public 100-candidate rolling/extraction/promotion and check passed. |
| Schur | One fresh run/fold process per case passed the six-observation economics checker. |
| Cut 56 | Provisioned candidate preflight passed. The full historical field driver uses 1,000 candidates and stayed outside the small-shape rehearsal. |

night_selftest.R passed, including the inventory failure and B command parsing.
The real inventory check accepted a complete manifest and refused a missing digest. Logs are in E:/ledgr-tmp/night-prep/36/.

## Operations and maintainer decisions

The reads and reconstruction rows share campaign G. The reads comment in
night2.csv states the limitation. An interrupted manifest build can leave an RDS
without its digest. Inventory refuses that state. All builds precede one inventory,
then reads, counts and reconstruction in order. A failed stage stops the row
chain and campaign G. Keep each validated manifest and digest unchanged through
reconstruction. The runner's nine-field schema now accepts an optional comment.
It also supplies Schur's existing observation environment. Held-out session-reader
counts remain pending because the walk-forward input/counts manifests lack digests.

Use candidate-library for the installed V2/Schur build, v2-duckdb for its verified
DuckDB version, reads-library for the pinned 5bec69a3 install, duckdb-2.0.0-lib for
its dependency library and cut33-inputs for the qualified registry. Each authorized V1
execution needs a fresh preflight, including a repeat. The adapter passes the
exact receipt to the runner and copies it into the reserved attempt on return.
For interruption after reservation, retain that receipt as protocol.md describes.

For Cut 56, supply the documented archive declaration before measuring either
build. Use its one-row path registry pointing to night/cut56_fields/base-sweep.csv,
run archive/commit checks for ed259ed0 and the candidate, then run
cut56_preflight.R for each provisioned library against protocol_draft/ws3-assembly-1.
The frozen runner installs separately.

Decisions still needed are Schur's historical-vs-sweep fold-clock attribution,
qualified retained builds and protocols, short/grid publication and grid guard
resolution, Cut 56 declaration availability, reader/peak budget refit, observer
qualification and confirmation of operator-held drivers.
