# WS3 and WS9: consolidated measurement matrix

Role: preparation record. Proposes what to measure, on which build, with which
clock and parity check. Status: 2026-12-28, for maintainer review. It registers
no protocol, runs no campaign and changes no threshold. Existing gates, limits
and exceptions are quoted, not restated as new ones.

Sources: [WS3](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws3-integrated-ledgr-performance-and-parity-x4),
[WS9](../../../inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#ws9-memory-and-worker-budgets-c5-h9-h11-c3-rfc),
the [benchmark manual](../../../inst/design/manual/benchmark_methodology.qmd),
the [obligation register](obligations.md), the [baseline record](baseline_and_pmwr.md)
and the [M1 and WS11b dependencies](m1_ws11b_dependencies.md).

## 1. Which number may decide what

| Kind of evidence | Instrument | May decide | May not decide |
| --- | --- | --- | --- |
| Uninstrumented wall time, two builds | Shared harness, `dev/bench/timing/`, one new protocol folder per record | A ratio between two installed commits on one workload | Why. Memory. |
| Uninstrumented wall time, one build | Five fresh processes, median, min and max (the manual's descriptive baseline) | Scaling shape and absolute cost of the retained build | A regression verdict |
| Phase clocks and `Rprof` samples | Separate pass, same workload, alternating arms, at least two processes per arm | Where a difference between two arms sits | Any wall-clock number. A saving. |
| Operation counts (statements, appends, marker reads, rows across) | Wrapped DBI generics, as in the [C3 probe](../../spikes/persisted_data_placement/probe.R); `trace()` counts as in M1's `lifecycle.R` | What is repeated, and how it scales with shape | Elapsed time. "Do not time traced runs." |
| R heap | `gc()` high-water, `Rprofmem` where needed | R-side allocation of one phase | Process memory. Native allocations are outside it. |
| Whole-process memory, one process | Windows `PeakWorkingSetSize` and `PeakPagefileUsage` read in or for that process at its end | A peak for one workflow | Which phase set it |
| Parent and workers together | H1 revision 3 observer in the private research repository (job object, `PeakJobMemoryUsed`) | The five H1 limits and the staged-copy referral | Shared pages, per-worker split, timing |
| Persistent storage | Store file bytes at fixed checkpoints, DuckDB block counts used and free | Bytes per book, growth with books | Time |

Cold and warm follow the [spike protocol](../../../inst/design/spike_protocol.md#10-performance-clocks-for-reusable-snapshots):
warm starts from an unchanged verified snapshot and includes everything rebuilt
per experiment. Results that the workflow owes (fills, cash, holdings, equity
for a durable book) are inside both clocks.

## 2. What the shared harness can and cannot do today

Read: [runner.R](../../bench/timing/runner.R), [measure.R](../../bench/timing/measure.R),
[protocol.R](../../bench/timing/protocol.R), the Cut 56 and Cut 57 protocols.
Not run: the host is on the Balanced plan and the runner refuses to start
without High performance and affinity `0xFFFF`. This assignment may not change
the plan, so the runner itself was not exercised.

| Need | Status |
| --- | --- |
| v0.2.2 as the base arm | Works without change. Arms are any two commits, exported with `git archive` and installed per window. The tag built here against the current dependency library ([environment](#3-installations)). Cut 28 already ran `--base=7539be45`. |
| One workload file for two public APIs | Works without change, by branching on `packageVersion("ledgr")` inside `workloads.R`. `args$.arm` exists only in overlay windows. The short-book session needs one branch (feature access); see the probe. |
| Descriptive use without a pass threshold | Works without change. `thresholds.csv` needs a bound per cell; Cut 57 used 1000 "for validity only". |
| More than one clock per process | **Missing.** One slot records one named clock. Cold and warm from the same process need two cells, each a full rerun, or a sidecar file. |
| Memory | **Missing by design.** A protocol names its own OS sampler. Cut 57 wrote peak working set to a sidecar folder named by an environment variable. |
| Phase clocks, counts, storage growth | **Missing.** The raw row holds seconds and one work string. Precedent: companion scripts beside the protocol (Cut 56 `trace.R`, Cut 57 `costs.R`). |
| Different dependency versions per arm | **Missing.** Both arms use the host library. The v0.2.2 reference was recorded on DuckDB 2.0.0; the host has 2.0.1, and v0.2.2 has no workaround for the 2.0.1 Roaring fault. |
| Worker pools inside a slot | Not covered. Affinity is inherited; nothing records worker processes. H1 uses its own observer. |

None of these needs a harness change. Each is solved by a protocol's
`workloads.R`, a sidecar and a companion script, as Cuts 56 and 57 did. The
proposal below adds protocol folders only.

Protocols that still describe usable workloads (definitions reusable, folders
never edited): `cut28-switch-1` (four crossover shapes, v0.2.2 strategy body
and work string), `cut52-helpers-1` (26 public-workflow cells), `cut56-assembly`
(1,000-candidate sweep, two-fold walk-forward), `cut57-snapshot` (eleven
verified-open cells, private inputs by local CSV). Whether each `workloads.R`
still runs on `4bbd890d` was not executed and is the first preparation step.
Protocols before Cut 28 time the retired fold or the unswitched lean core and
are history.

## 3. Installations

| Arm | Commit | Prepared here | Notes |
| --- | --- | --- | --- |
| v0.2.2 | `7539be45` (tag `v0.2.2`) | `ws3-ws9-env/lib-v0.2.2`, stamped `SOURCE_COMMIT.txt` | Needs `yyjsonr` (present). About thirty local libraries report version 0.2.2; only the commit stamp identifies the tag. |
| Release today | `4bbd890d` | `ws3-ws9-env/lib-4bbd890d` | Product files equal Cut 58 `e062efe0`. The release tip `4168ab82` (revision 66) changes design text only: no file under `R`, `src` or `tests` differs. Lacks M1 Cuts 59 and 60 and the accepted, unimplemented Cuts 61 and 62. This is the **current baseline**. |
| Retained build | not yet defined | - | After M1 and WS11b integrate. Authoritative records use this one. |
| Frozen build | not yet defined | - | After the last identity change and the one lake rebuild. Final record and PMwR rows. |
| Cut baselines | `be7c1d87` (pre Cut 57), `19c05266` (pre Cut 52) | by the runner, per window | Named by existing obligations. |

`ws3-ws9-env` is `C:/Users/maxth/ledgr-wt/ws3-ws9-env`: two libraries, exported
sources, install logs, a temporary folder. It is outside the repository.
Dependencies on the host: R 4.6.1, DuckDB 2.0.1, DBI 1.3.0, collapse 2.1.9,
mirai 2.7.4, TTR 0.24.4, yyjsonr 0.1.22. PMwR is not installed on the host;
the peer rows run in the bench container.

## 4. Workloads

"Exists" names the definition to reuse. Geometry is instruments x bars.
Strategy for every matched v0.2.2 cell: deterministic, zero cost, one-share
targets, ample cash, TTR SMA 5 and 10 on closes, as revision 35 fixes. That
avoids every intended difference listed in the [baseline record](baseline_and_pmwr.md#a5-intended-differences-since-v022).

### 4.1 Parity (untimed, before any clock)

| Id | Workload | Exists | Parity check | Baseline | Status |
| --- | --- | --- | --- | --- | --- |
| P1 | Dense oracle, nine arms | `dev/bench/peer_benchmark/dense/`, oracle `cbf25359` | Economic projection exact; every unlisted difference fails closed | Recorded on a v0.2.3 development tree, not on v0.2.2 | **Stale since 2026-11-29.** Needs the repair WS3 owes, then a difference list by owning cut. Maintainer disposition needed on what "reproduce" means after dense mode was removed. |
| P2 | Pin outcomes, 235 workload files | `dev/lean_core/parity/oracle_candidate.R`, `oracle_check.R`, archive outside the tree | Table digests; differences only through an accepted file | Pin `7f65733f` | Last full run at Cut 28. Runner predates Cuts 52 to 58; not executed here. Needs an accepted-differences file per cut since. |
| P3 | Private real-data gate, six workloads | Research repository `experiments/v0_2_2-reference/` | 207 canonical tables per arm, IDENTICAL or DIFFERS, never values | Chain from v0.2.2 through Cut 28 | Last run at Cut 28. `worker.R` needs a port. Needs a disposable candidate-format W1; WS11b reports the unchanged private adapter fails on Cut 58. |
| P4 | Matched economics for every timed v0.2.2 cell | Cut 28 work string: fill count, final equity at 17 digits, digest of economic fill columns | Equal work string on both arms, checked by the harness | v0.2.2 | Ready to reuse. A book with zero fills must fail the cell. |
| P5 | Walk-forward across versions | - | Compare by fold sequence and candidate settings; treat session IDs, test run IDs and labels as a relabelling | v0.2.2 | Wording for the maintainer: the contract's session-input list omits the package version and session schema that the code hashes ([baseline record, A6](baseline_and_pmwr.md#a6-walk-forward-identity-and-the-package-version)). |

A zero-fill arm is not hypothetical: the first version of the C3 probe ran
v0.2.2 with a strategy that could not read its features and traded nothing.
The timings looked plausible. P4 is therefore a hard precondition of every
timed cell.

### 4.2 Fixed baskets and long or wide shapes (WS3)

| Id | Geometry | Exists | Clocks | Repetitions | Memory | Baseline | Criterion | Invalidated by |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| F1 | 10 x 7200 | Cut 28, bench | cold end to end; warm run through fills and equity | harness, 8 pairs or more | sidecar peak working set | v0.2.2 | none; record ratio, explain a material miss (rule 16) | any product change on run, publication or read paths |
| F2 | 1166 x 252 | Cut 28, bench | same | same | same | v0.2.2 | same | same |
| F3 | 500 x 1260 | Cut 28, Cut 52 | same | same | same | v0.2.2 | same | same |
| F4 | 20 x 23400 (minute-shaped) | Cut 28, bench | same | same | same | v0.2.2 | same | same |
| F5 | 100 x 756, fill-heavy control | WS14 dense fixture (seed 420), Cut 57 | warm run; warm reads | five-process descriptive | same | release only | none | same |

Earlier matched records: Cut 28 switch at 0.21 to 0.36 of v0.2.2 on F1 to F4
(Windows, `aeeb87d7`); bench container at 0.16 to 0.32 (`f40f158e`). Both
predate Cuts 52 to 58. Context only.

### 4.3 Short independent books (WS3, revision 48)

Input: 12 x 90, the bench `12x90.csv` recipe. One reusable preparation per arm.

| Id | Workflow | What it retains | Clock | Baseline | Notes |
| --- | --- | --- | --- | --- | --- |
| S1 | 100 durable books, distinct run IDs, each through fills, cash, holdings and equity | Full durable record per book | cold (first process); warm, ms per book; variation | v0.2.2, shared harness | The matched comparison the plan names. |
| S2 | 100 separate one-candidate sweeps | In-memory candidate result, nothing stored | warm | v0.2.2 | Different output from S1. Not "durability cost". |
| S3 | One sweep of 100 candidates | Same per candidate, shared preparation | warm | v0.2.2 | The existing grid shape. |
| S4 | S1 with early books (1 to 10) and late books (91 to 100) clocked apart | as S1 | warm | release only | Separates store growth from warm-up. |
| S5 | S1 where a fresh store is opened at book 51 in the warm process | as S1 | warm | release only | Separates store size from process warmth. |
| S6 | S1 under the operation ledger | counts and shares only | none | both builds | The [C3 probe](../../spikes/persisted_data_placement/probe_findings.md) is the prototype. |
| S7 | Rows by evidence category and bytes per book | store bytes at books 0, 10, 50, 100 | none | both builds | Coverage differs by design; describe it. |

Phases S6 must separate (plan text): store open and checks, history
preparation, registration and resume, P1 to P5, terminal publication, result
reads, close. The probe already separates, per step: connections, marker
reads, appends by table, diagnostic initialization and validation, checkpoint,
other reads, and R time inside transactions. Still missing: transactions and
checkpoints timed alone as the store grows, and interruption checks on both
sides of each commit before any repeated step is called avoidable.

First observations, exploratory (C3 probe, one process per build): a warm
12 x 90 run takes 0.67 s on the release build and 0.33 s on v0.2.2 with equal
fills; 18 appends against 2. The bench container reports 833 against 616 ms
per whole book on `f40f158e`. The two environments disagree on the size of
the gap. Neither is a matched record.

### 4.4 Parameter grids (WS3, revision 43)

One prepared experiment per grid. Candidates 10, 100, 1,000. Workers 1, 2, 4
"where admissible".

| Id | Input | Recorded apart | Repetitions | Baseline | Notes |
| --- | --- | --- | --- | --- | --- |
| G1 | 100 x 756 synthetic | preparation; grid build and validation; dispatch; computation; collection; retained output | five-process descriptive per cell, nine cells | release only | A paired v0.2.2 arm only at 100 candidates, one worker. |
| G2 | Short grid, 5 bars x 1,000 targets | as Cut 56 | harness | Cut 56 base `ed259ed0` | Re-establishes the Cut 56 ratios (0.700, 0.754) on the retained build. |
| G3 | Point-in-time Sharadar | same as G1 | five-process descriptive | release only | 1,000 candidates on full history is hours per repetition (estimate in the [campaign](campaign.md)). Needs a maintainer choice of window or universe. |
| G4 | One-worker phase profile on G1 at 100 and G3 at 10 | sweep preparation; candidate start; P1 market and valuation; context; strategy calls; transitions and accounting; diagnostics and result construction | two profile processes per cell | none | Once per experiment, per distinct input, per candidate, per instrument, per pulse, per retained record. Phase time is not available saving. |

Sweep IDs include wall time; hold one product-generated ID per pair where
outputs are compared (M1 terminal-publication spike).

### 4.5 Walk-forward (WS3, with M1)

| Id | Case | Exists | Notes |
| --- | --- | --- | --- |
| WF1 | Fresh study, rolling and anchored windows, synthetic | Cut 56 walk cell, Cut 52 cells | Fresh disposable store per repetition. |
| WF2 | Fresh study, private `w4_wf`, 26 folds | Research repository | After the W1 rebuild. |
| WF3 | Carry against independent openings | - | New variant of WF1. |
| WF4 | Open and inspect an existing study: session open, by-ID folds and scores, candidate comparison, degradation, effective grid | Cut 55 replay, 1,000 candidates x two folds | Read-only. Safe today. With WS11b. |
| WF5 | Rerun an existing study on the same store | - | **Blocked until Cut 61 is integrated** (accepted 2026-12-28, WS122 in implementation). Today this is the retry path and can replace a published session and delete held-out scores. Never on an original store. Afterwards: measure that a refused reuse keeps the session, with one lookup and one execution route. |
| WF6 | Resume an interrupted study; reopen a committed incomplete run on both clocks | M1 `later.R` controls | After Cut 61 (WS123 follows WS122). Disposable stores only. Separate source proof from calendar reconstruction; both are required integrity work, not repeats. |
| WF8 | Candidate extraction, promotion and repeated promotion on 10, 100 and 1,000 candidates | Cut 52 select and promote cells | After Cut 62 (accepted, WS124 in implementation). Checks that population-wide validation added no full traversal or view copy. A repeated promotion must reuse the same reviewed view, or it measures the conflict path. Grids with a failed interior level refuse under [revision 66](https://github.com/blechturm/ledgr/blob/4168ab82/inst/design/ledgr_v0_2_3_spec_packet/macro_plan.md#revision-66); edge exclusions that leave a complete contiguous sub-grid do not. |
| WF7 | Feature cells calculated against distinct cells, by definition, instrument and time, across overlapping training windows | - | Counts only (revision 64). Repeated cells alone do not establish safe reuse. |

### 4.6 Result reads and inspection (WS9a, with WS11b)

Fixtures from the Cut 55 replay: 200 x 1,000, 1,000 x 1,000, 1 x 10,000, and
the 1,000-candidate two-fold session. One largest private run for scale.

| Id | Read | Record |
| --- | --- | --- |
| R1 | `summary(bt)` and each focused read, cold and repeated | time; proofs; rows decoded against rows used; peak |
| R2 | Full diagnostics against one decision against one instrument history | same; successive points, stopped and no-action cases |
| R3 | By-ID folds and scores against one opened session | time; repeated seed derivation and linked-run checks apart |
| R4 | Promotion context by handle and by run ID | time; connection reacquired |
| R5 | Candidate grid, explicit read | time; DuckDB blocks used and free |
| R6 | Run list and run info as runs accumulate | time against number of runs; whole-ledger replays counted |
| R7 | Fills: empty, one batch, large | count, temporary table, append, ordered read-back, cleanup apart from accounting replay |

The Cut 58 closeout holds counts on an installed build with the same product
files as `4bbd890d`; they are reusable as counts. Its elapsed times are single
observations under load and are not.

### 4.7 Snapshot creation and opening (WS3 and WS9a)

| Id | Cell | Exists | Baseline | Limits kept |
| --- | --- | --- | --- | --- |
| V1 | Eleven verified-open cells: tiny bars, tiny facts, W1 at default, one and four threads, dense, 800k facts, four warm cycles | `cut57-snapshot` workloads and matrix | `be7c1d87` | Cut 57's limits and exceptions as recorded. No retry of its labels. A new protocol folder for the retained build. |
| V2 | First verified open against repeated forced verification against warm use of a verified preparation | `tiny_open` | release only | "Neither estimates warm experiment cost." |
| V3 | Create and seal: ingest, validation, hash, with the facts read-backs counted | Cut 57 `costs.R` | `be7c1d87` | - |
| V4 | Connection setup: seed driver against direct driver, first and repeated, full caller lifecycle | `verification_setup` | release only | Keep the current driver unless behaviour matches. |
| V5 | Mixed-store allocation: where 7.6 MB of file growth sits | Cut 57 `mixed-cost.R` | - | Open cost, not a gate. |

### 4.8 Memory and workers (WS9b)

| Id | Measurement | Instrument | Notes |
| --- | --- | --- | --- |
| M1 | H1 paired record on the registered workload: full-history run and a two-candidate sweep on two workers, three fresh processes per arm, alternating | H1 revision 3 observer (private) | Five limits at 1.10. Needs registration and a maintainer decision per attempt. |
| M2 | Staged-copy referral on the retained build | same record | 11.10% to 11.38% so far, above the 10% line. |
| M3 | Parent and concurrent worker peaks on G1 and G3 at 1, 2 and 4 workers | job counter plus sampled working-set sum (disclosure) | The observer gives job commit and four parent peaks. It gives no per-worker split and no shared-page split. |
| M4 | Worker start-up, replication of immutable inputs, dispatch per job | phase clocks around daemon launch, staging, first and later jobs | Decides whether M5 runs at all. |
| M5 | Job size 1, 4, 16 and 64 candidates per job | wall, candidates per second, peaks, finish-time spread | Only if M4 shows dispatch is material. Exact results, RNG, order, attribution and interruption checked. |
| M6 | Staging against shared immutable inputs at 2, 4 and where meaningful 8 workers | private and shared pages, materialization at lookup, cleanup after normal exit and interruption | Feasibility only. Needs the shared-memory package in a dedicated library, which is a maintainer decision. Shared mappings can escape job commit; review that coverage first. |
| M7 | Serialized payload bytes and unused native action columns | `serialize()` length of each staged object and each job payload | Cheap. Can run early. |
| M8 | Chunk-bounded result reconstruction and large cold reads | process peak, not R heap | The C3 probe shows chunked `dbFetch` does not bound process memory. Measure a ledgr reader on a large ledger before relying on "chunk-bounded". |
| M9 | Schur fold: handwritten rule on `19c05266` and retained; handwritten against composed on retained; baseline handwritten against retained composed | harness, isolated fold and full run | Three comparisons, identical economics required. |

Every worker process starts DuckDB with the host default of 24 threads. Four
workers can ask for 96 threads on 24 logical cores. Record threads per process
in M3; whether to bound them is a C3 and WS9b question, not a setting to
change during measurement.

### 4.9 PMwR (WS3, revision 35)

Four rows in the bench repository: 10 x 7200, 1166 x 252, 20 x 23400,
12 x 90 x N100. See the [baseline record, part B](baseline_and_pmwr.md#b-pmwr-and-ledgr-bench).

| Topic | State |
| --- | --- |
| Pin | Plan says PMwR 1.3-0. The bench pins 1.3-1 since 2026-12-22 with a fresh qualification. ledgr's documents do not record it. |
| Agreement | 1.3-0 reported different journal prices (decision-only). 1.3-1 qualifies "same trades and balances" on all four against ledgr `f40f158e`. |
| Requalification | Every record predates Cuts 52 to 58. ledgr and sweep rows rerun. PMwR and v0.2.2 timings are reusable only if image, host identity and `suite/ledgr.R` are unchanged. |
| Method | Container on WSL 2, no P-core affinity, engines not counterbalanced, in-process Linux memory. Revision 35 says D7 and D8 are unchanged. The two accepted texts disagree. |
| Public commit | Local bench `main` is eight commits ahead of `origin`. The current records are not at a public commit. |

Nothing here can be repaired from this branch: the bench repository is out of
bounds, and the reconciliation needs a ledgr-side amendment the maintainer
authorizes.

## 5. Reuse and invalidation

- A record names its two commits, the installed library paths, the input
  identity, the dependency versions and the host state. The harness already
  writes these.
- A record on `4bbd890d` is preparation. A record on the retained build is
  the WS3 and WS9 record. The frozen build needs a rerun only of the cells
  whose path changed after the retained build, with the changed files named.
- Rerun, by change:

| Change | Cells to rerun |
| --- | --- |
| Cuts 59 and 60 (diagnostic and panel validation) | None of the above. Objective and filter timings only. |
| Cut 61 (retry, reopening, accepted) | WF5, WF6; reads on stopped runs in R1 and R2; the marker and proof counts in S6 |
| Cut 62 (admission checks, accepted) | WF8; G1 to G3 extraction and promotion steps; R4; filter and review reads |
| Cut 63 (review selection) | None existing. Workload scripts adopt the new call. |
| Cut 64 (metrics, format transition) | **Everything persisted:** P1 to P3 baselines, S1, S4 to S7, V1 to V5, R1 to R7, WF1 to WF4, M1, M2, the PMwR rows. All stores rebuilt. |
| Cut 65 (retained history, trade export) | Retained-output parts of G1 to G3; R1 exports |
| Cut 66, WS128 (history-frame integrity and sweep presentation; WS11b, accepted at `84b542ec`) | R1 printing and history-frame reads; sweep print cells in G1 to G3 |
| Cut 67, WS129 (snapshot-scoped promotion-context reader) | R4: measure the selective read against the by-handle read; WF8 promotion reads |
| Cut 68, WS130 (fold-aligned `wf$test_runs`, stored sequence validation) | WF1 to WF6 and WF8. **Workload scripts must stop assuming compact indexing and unconditional close**: a fold can have no test run, and only live handles are closed. Affected today: `cut56-assembly/workloads.R`, `cut52-helpers-1/workloads.R`, `dev/bench/cut56/verify.R`, `dev/bench/cut57/ties.R` and `workflows.R`, three Cut 52 helper scripts. Those are recorded protocols and are not edited; the new protocol folder carries the corrected form. |
| DuckDB or dependency update | All timed cells; H1 |
| Host change (power plan policy, hardware, OS build) | All timed cells; an A/A record first |

- A changed commit alone invalidates nothing. `git diff --stat <old> <new> -- R src`
  over the files on the measured path decides.
- Keep every failed attempt, inconclusive window and exception as recorded.

Identifiers held by others, to stay clear of: M1 Cuts 59 to 65, WS120 to 127,
LDG-3440 to 3451; WS11b Cuts 66 to 68, WS128 to 130, LDG-3452 to 3455. This
work proposes nothing numbered. The accepted C10 core and companion boundary
is taken as given: no measurement cell or proposal here moves code across it.

## 6. Current-baseline observations and what must be revalidated

Everything observed so far is on the current baseline (`4bbd890d`, product
equal to `4168ab82`), exploratory, on a shared host. None is integrated
qualification. Definitive records wait for the retained product.

| Observation | Source | Holds after M1 integration? |
| --- | --- | --- |
| 18 marker reads per fresh committed run, 20 per sweep | M1 trace on a four-bar fixture; this probe counted 18 on 12 x 90 and 100 x 756 with features | **Recount.** M1 proposes no change to them, and says so, but Cut 61 adds a status lookup and reopen proof and Cut 62 adds admission entries. Measurement target, not an optimization proposal. Elapsed: about 0.03 to 0.04 s per run under instrumentation. Materiality not established. |
| Two diagnostic initializations on a fresh run | M1 trace; visible in this probe as two coverage inserts | **Recount.** Same reasoning. Time per initialization not yet isolated; interruption on both sides of each commit unchecked. |
| 18 appends per run, cost independent of rows | This probe, both shapes | **Recount** (the append list changes only if a cut adds stored rows; Cut 64 will). The per-append route cost (7 ms `dbAppendTable`, 3 ms registered frame) is a DuckDB client property and holds until the dependency changes. |
| Warm 12 x 90 run about twice v0.2.2; 100 x 756 faster than v0.2.2 | This probe, one process per build | **Remeasure** on the retained build under the shared harness. Direction agrees with the bench container; size does not. |
| A connection per public call; fills through a temporary table | This probe; boundary map | Holds unless WS11b changes reader ownership. Recheck after its dispositions. |
| Chunked fetch does not bound process memory | This probe, no ledgr arm | Holds; a DuckDB client property. A ledgr reader on a large ledger is still unmeasured. |
| Parallel sums and tied sort order are not reproducible; text order differs from locale order | This probe, no ledgr arm | Holds on DuckDB 2.0.1. Recheck on the floor version and on Linux. |
| Membership tie resolves by session locale | This probe, release build and v0.2.2 | Holds until a correctness cut removes it. Not in Cuts 59 to 62 as read. |
| Cut 58 read counts (queries, proofs, decodes, rows) | Cut 58 closeout, installed build with the same product files | Holds for the baseline. Cut 61 changes stopped-run reads; Cut 62 changes extraction and promotion reads. |
| Repeated walk-forward on one store can replace a session | M1 reproductions | Changes at Cut 61 by design. Until then, disposable stores only. |

Integrity work that the accepted cuts add is not redundant work. Cut 61's
source proof and verified calendar reconstruction for an incomplete run, its
atomic session writer, and Cut 62's checks at extraction and again at
promotion each guard a separate public boundary. The measurement question for
them is cost and scaling, and whether one check is repeated *inside* a single
operation on unchanged evidence. Reuse across a public call, a callback, a
writable gap or a new connection is out of bounds.
