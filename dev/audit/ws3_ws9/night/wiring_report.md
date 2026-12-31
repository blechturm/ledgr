# Night sheet wiring

Both nights still require maintainer authorization. Use a fresh E: report path.
The sheet figures are provisional. Each pair of rows split from one original
row divides that row's minutes between them, so night 2 sums to the booked
340 minutes: D 94 and 4, G 30 and 10 by the frozen parts; start-up 3 and 3
and F 20 and 10 are the owner's provisional splits, because the frozen text
gives no parts. Limits are twice the estimates, as before.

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
| short_book_split | Wired, short-book draft and companion | 16 paired clocks plus four resets and companion check. Separate audit/profile work remains unpriced beyond 30 minutes. |
| sampler_neutrality | PENDING | The sampler is unqualified on this host. |
| synthetic_grids | Wired, grids, public phase profiles and Cut 56 | 45 grid slots, 32 assembly slots and two public profiles. synthetic_grids_remaining awaits the private profile pair, isolated phase instrumentation and qualified sampling. |
| worker_startup | Wired, grid-phases | Two end-to-end startup observations at two and four workers. worker_startup_remaining awaits isolated daemon, replication, dispatch and first/later job clocks. |
| reads | Public wired, reads and read counts. reads_private PENDING | Private largest-run and lifecycle drivers await confirmation. The 137-command chain exceeds the documented 19-process scope of the 40-minute allowance. |
| walk_forward | Public wired, walk-forward. walk_forward_private PENDING | Operator-held 26-fold driver awaits confirmation. |
| sharadar_grids | PENDING | Operator-held-input grid driver awaits confirmation. |
| reconstruction_peak | Wired, reconstruction-peak | The draft two-size recipe adds four processes to the four-process/20-minute allowance. |

## Merged rehearsals

Both original diffs add the dispatcher rule that timed clocks must advance.
V2 adds process creation times, keeps traces untimed and records first close
as NA. Commit 487901819 restores readability-only inventory checks for short
books, grids and startup. Reads still requires digests on validated manifests.

| Driver | Smallest public rehearsal or self-test |
| --- | --- |
| common dispatcher / verified-open-v2 | Parent and checker passed. 14 main, 4 controls and 2 trace processes. |
| verified opening | Pair, version-4 receipt and content self-tests passed. The older receipt self-test failed at moved_protocol because it still calls the superseded signature. The input builder's 800,000-row shape was excluded. Standalone preflight passed with an absolute script path on the public tiny registry. A relative launch refused as designed. |
| short-book-audit | Both saved two-book observations passed the companion after the inventory fix. |
| grids | All 15 saved ten-candidate observations passed the final grid inventory. |
| grid-phases | The saved two-worker startup passed against its one-worker reference. |
| reads | 12x90 build, inventory, overview cold/repeated and checker passed. |
| read-counts | 12x90 point count and checker passed. |
| reconstruction-peak | 12x90 reconstruction and cold ledger checks passed. |
| walk-forward | One public 100-candidate rolling/extraction/promotion and check passed. |
| Schur | One fresh run/fold process per case passed the six-observation economics checker. |
| Cut 56 | Provisioned candidate preflight passed. The full historical field driver uses 1,000 candidates and stayed outside the small-shape rehearsal. |

The continuation night_selftest.R passed all 16 cases, including inventory failure and B parsing.
Reads inventory accepted a complete manifest and refused a missing digest. The continuation reused saved outputs for its three driver checks. Logs are in E:/ledgr-tmp/night-prep/36/.

## Owner's end-to-end trials (2026-12-31)

Run by the campaign owner outside any delegated session, as plain scripts
in shared mode on synthetic inputs: each row's whole command chain from
`night2.csv`, with the environment the sheet runner gives a step, on the
pinned `5bec69a3` library. No power plan, affinity or guard. Wall times are
planning figures only, not measurements.

| Row | Commands | Result | Wall time |
| --- | ---: | --- | ---: |
| reads | 137 (6 builds, 1 inventory, 116 reads, 14 counts) | all exit 0 | 6.3 min |
| reconstruction_peak | 8 | all exit 0 | 0.6 min |
| walk_forward (public) | 5 | all exit 0 | 1.3 min |

Each observation validates itself before it publishes its result. The
separate checker replay with digest verification (`reads.R check` and its
siblings) is not part of these three rows; it is a shared-mode step after
the night, over the night's report.

Never run end to end as the sheet runs them: `cut43_gate`, `schur_fold`,
both verified-opening rows, `verified_open_v2`, `b_aa`, `b_compare`,
`short_book_split`, `synthetic_grids`, `worker_startup`. They need retained
builds, registered protocol folders or many paired slots; their pieces were
rehearsed at the smallest shape only (table above). None of the wired rows
has run under the sheet runner outside dry-run.

## Operations and maintainer decisions

The night2.csv reads comment describes the limitation. An interrupted manifest
build can leave an RDS without its digest. Inventory refuses that state. All
builds precede one inventory, then reads, counts and reconstruction in order.
The chain stops on failure and campaign G blocks downstream reconstruction.
Keep the validated manifests and digests unchanged. Held-out session-reader
counts still lack manifests with digests.

V2/Schur use candidate-library and V2 uses v2-duckdb. Reads uses reads-library
for 5bec69a3 and duckdb-2.0.0-lib. Each V1 uses qualified cut33-inputs and fresh
preflight, including a repeat. The adapter passes the receipt to the runner
and copies it into the reserved attempt on return. After interruption, retain
that receipt as the verified-opening protocol specifies.

Short books use short-base-library, candidate-library and duckdb-2.0.0-lib.
Set LEDGR_INTERNAL_DEBUG=0 and OMP_NUM_THREADS, OPENBLAS_NUM_THREADS,
MKL_NUM_THREADS, VECLIB_MAXIMUM_THREADS and BLIS_NUM_THREADS to 1. Paired slot
IDs and the four planned resets supply the companion manifest.
Grid slots through 100 use dispatch. The 15 large slots use grids.R run with
booked and record child exit and wall time under the night guard. Startup
shares D and its checked G1 reference. Pending splits share the allowances.
For Cut 56, set R_LIBS to the declared cut56-dependency-library and supply
the provisioned cut56-base-library and cut56-candidate-library. The row creates
a one-row base-sweep registry and declares both archives, then runs the two
installed-library preflights, the shared runner and both checkers. The shared
runner installs separately from the provisioned libraries. In that archive
declaration the power plan (High performance) and the affinity mask (0xFFFF)
are constants passed by the wiring helper: declared, not observed. The
observed plan and affinity of the window are in the harness session record.

Open decisions include Schur fold-clock attribution, retained-build and
protocol qualification, reader/peak budget refit, observer qualification,
missing phase instrumentation and confirmation of operator-held drivers.
