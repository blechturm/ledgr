# WS3 and WS9: the release campaign as decided, priced

Role: proposal record, revision 3, 2026-12-29. It prices the one campaign
shape the maintainer decided on 2026-12-29
(`maintainer_decisions_2026-12-29.md`, "Release campaign shape and PMwR
decisions", on `plan/release-v0.3.0`) and applies the independent check
(`campaign_minimum_check.md`, same branch). Revision 1 (`6110165e`) proposed
a smaller campaign; where it was wrong, section 5 says so. Revision 2
(`b127b79b`) priced verified opening on all eleven cells; revision 3 uses
the six-cell protocol the maintainer then accepted.

It launches nothing and registers nothing. Registration and execution need
the integrated Cut 64 candidate and the maintainer's go-ahead per night.
Cell names are the [matrix](measurement_matrix.md)'s, obligation numbers the
[register](obligations.md)'s. **Every duration is an estimate**: expect a
factor of two on synthetic cells and more on private data.

## 1. Answer

The decided campaign is **629 to 642 exclusive minutes, 10.5 to 10.7
hours**, in **two nights of about 5 and 5.7 hours**, with a third night in
reserve. The full campaign, with what it had left out, is 1,027 to 1,047
minutes (17.1 to 17.5 hours).

Verified opening keeps every gate and every named case in a six-cell
protocol, run as a calibration window and as a comparison window. The
maintainer accepted it on 2026-12-29 in place of "all eleven cells in each
window" for the retained build (section 4, H). The eleven-cell protocol
twice would have been 38 minutes more.

## 2. Arithmetic, reconciled

| Figure | Full campaign | Revision 1 minimum | Decided shape |
| --- | ---: | ---: | ---: |
| Exclusive minutes | 1,027 to 1,047 | 464 to 477 | **629 to 642** |
| of which timing | 872 to 892 | 399 to 412 | 564 to 577 |
| of which memory | 155 | 65 | 65 |
| Fresh processes | 1,334 | 655 | 893 |
| of which harness slots | 1,024 | 496 | 688 |
| Nights | four with margin | - | two, one in reserve |

Corrections to `campaign.md`, confirmed by the independent check: 910
processes and 600 harness slots, not 862 and 552; sitting 1 is 241 to 261
minutes, not 196; E is 259, not 260; campaign C's clocked 30 minutes and the
Cut 43 gate window on the Cut 64 candidate (160 slots, 70 minutes) were in
no total. **New in this revision:** neither budget counted verified
opening's calibration window, another 264 slots and 46 minutes. Hence
981 to 1,001 + 46 = 1,027 to 1,047 for the full campaign, and 1,070 + 264
processes.

Revision 1's "about 660 processes" was not derivable. It is 655: parity 30,
C counts 20, Cut 43 160, A/A 48, B 128, D 67, E 19, F 12, G 5, H 110, I 12,
J 2, K 42.

## 3. The decided shape, by campaign

| Campaign | Full | Decided | What changed against the full campaign |
| --- | ---: | ---: | --- |
| Cut 43 gate window | 70 | 70 | Nothing. Binding |
| A/A | 61 to 72 | 22 to 26 | Three of the protocol's eight cells |
| B Matched v0.2.2 | 78 to 87 | 78 to 87 | Nothing |
| C Short-book attribution | 30 | 30 | Nothing: counts and the clocked split, as decided |
| D Synthetic grids | 135 | 98 | The matched v0.2.2 cell at 100 x 756 is served by B's grid cell |
| E Sharadar grids | 259 | 114 | One run at 100 candidates; 1,000 candidates at four workers only; a five-year calibration cell added |
| F Walk-forward | 45 | 30 | Three cells |
| G Reads | 60 | 40 | R1, the rest of R2 and obligation 3's remaining clocks; R3 to R7 as counts |
| H Verified opening | 122 | 62 | Six cells instead of eleven, in both windows; create-and-seal and allocation move out of the window; the direct driver stays conditional |
| I H1 record | 45 | 45 | Nothing. Binding |
| J Worker envelope | 110 | 28 | No shared-memory comparison; worker peaks read from D and E if the sampler is neutral |
| K Schur fold | 12 | 12 | Nothing |
| **Total** | **1,027 to 1,047** | **629 to 642** | |

Outside the exclusive total in both: parity (campaign A, 1 to 3 hours,
serial, shared machine), counts, store rebuilds, and the PMwR rows in the
bench.

## 4. What each campaign now contains

| Campaign | Cells and repetitions | Processes | Minutes |
| --- | --- | ---: | ---: |
| A Parity | P1 to P4 on the candidate | about 30 | no window |
| Cut 43 gate | Ten cells, eight pairs, its own base A/A screens | 160 | 70 |
| A/A | `sweeps_12x90_n100`, `book_12x90_cold` and one shape cell, eight pairs, one build on both arms, DuckDB 2.0.0 | 48 | 22 to 26 |
| B | All eight cells, eight pairs, v0.2.2 against the candidate, DuckDB 2.0.0 | 128 | 78 to 87 |
| C | Operation counts and bytes per book on both builds (no window); early against late books and a fresh store at book 51, clocked | about 20 | 30 clocked |
| D | G1: nine cells x five processes (74). G2: the Cut 56 recheck, 32 slots (16). G4: one-worker phase profile, four processes (8) | 81 | 98 |
| E | G3 at 10 candidates on 1, 2 and 4 workers x five (33). The same 10-candidate cell on the five-year window at four workers x five (3). 100 candidates on 1, 2 and 4 workers, once each, labelled single observations (60). 1,000 candidates on five years at four workers, once (18) | 24 | 114 |
| F | A fresh rolling study on synthetic data x five; the private 26-fold study x two; extraction and promotion at 100 candidates x five, with the repeated promotion | 12 | 30 |
| G | R1: summary and focused reads, cold and repeated, x five (15). R2's remainder: reads on a stopped run and on no-action decisions (10). Obligation 3's remaining clocks on real data: cold preparation, feature preparation, the durable run through its results, reopening, x five (10). Warm reads on the fill-heavy fixture x five (5). Statement counts, proofs, and rows decoded against rows used for R1 to R7: counts, no window | 19, and 5 for counts | 40 |
| H | V1: six cells (both tiny fixtures; the real workload at default, one and four threads; the 800k-fact case), twelve pairs, as a calibration window and as the comparison against `be7c1d87` (2 x 27). V2: first, forced and warm verification (8). Create-and-seal (V3) is recorded while the stores are rebuilt after Cut 64; mixed-store allocation (V5) is counts. The direct driver (V4) stays conditional, as obligation 16 is | 302 | 62 |
| I | M1 and M2: the registered H1 record, three fresh processes per arm and workload | 12 | 45 |
| J | The reconstruction and large-cold-read peak (M8) x two (20). Worker start-up, replication and first against later jobs (M4), phase clocks at 2 and 4 workers (6). The sampler's neutrality check (2). Worker and parent peaks (M3) on G1 and G3 at 1, 2 and 4 workers are read from D's and E's runs. Payload bytes (M7): counts. Eight workers: feasibility recorded from the 2- and 4-worker runs, no run | 10 | 28 |
| K | M9: the handwritten rule on two builds, 32 slots; the composed rule, 10 processes | 42 | 12 |
| L PMwR | The stored PMwR block; fresh ledgr timing on the frozen build; one same-session control of about 25 minutes that stores nothing | 24, bench | 40 to 65, bench |

**G, which row carries the operator-held largest run (owner's note,
2026-12-31).** Row G books R1 (summary and focused reads, cold and repeated,
x five) without saying which night row carries the reads on the
operator-held largest run. They are in the night row `reads_private` (five
surfaces, five repetitions each), as the confirmed reads draft lists them;
the public sizes are in `reads`. The table above is unchanged.

**H, the six-cell protocol (accepted by the maintainer, 2026-12-29).** The
Cut 57 protocol's gates are on four cells: both tiny fixtures (same-build
paired difference at most 5 ms, paired slowdown at most 10 ms), Sharadar at
the default thread count (saving above its A/A noise, peak no higher), and
Sharadar at one thread (any slowdown reported). Sharadar at four threads,
the dense fixture and the 800k-fact fixture are report-only, and the four
warm cells are observations
(`dev/bench/timing/protocols/cut57-snapshot/protocol.md:65-78`). The
retained build's protocol has six cold cells: the four gated ones, four
threads, and the 800k case obligation 15 names. Every gate and every named
case is kept, with the same limits and twelve pairs. It drops the dense
cold cell and the four warm cells, whose clocks (a warm committed run and a
three-candidate sweep on the same inputs) the Cut 43 gate window takes.

Protocol folder plan: one new folder for the retained build, since Cut 57's
labels are not retried. It holds the six cells, the Cut 57 workloads
unchanged for them, the same limits and the same pair check
(`dev/bench/cut57/check-pairs.R`). Two labels: the calibration (one build
on both arms, the build Cut 57 used for it), then the comparison
(`be7c1d87` against the candidate). The comparison counts only after a valid calibration with both
tiny noise values at most 5 ms, as Cut 57 required. The growth companion
and its 1.10 limit are separate and unchanged.

The 27 minutes per window are an estimate: I have not measured the per-cell
times, and it assumes the warm cells were the long ones in the 42-minute
eleven-cell window. A rehearsal on the current build replaces it.

**Worker parity and RNG equivalence** stay, as decided. They are
correctness checks, not timings: every D and E cell compares its results
across 1, 2 and 4 workers, and the candidate's qualification suite carries
the RNG cases. Nothing is added to the nights for them.

**The sampler.** The memory sampler runs beside D's and E's timed processes
only if this check passes first: on G1's 100-candidate four-worker cell,
four extra processes alternate sampler on and off; the sampler is neutral
if the two medians differ by less than the cell's own five-process range,
and compatible if the harness checker accepts a record made with it
running. If either fails, M3 gets its own memory window: G1 and G3 at 100
candidates on 1, 2 and 4 workers, about 65 minutes more.

## 5. The independent check, point by point

| # | Check's point | Disposition |
| --- | --- | --- |
| 1 | Verified opening lost gates; no calibration was priced | Accepted. Revision 1 was wrong: obligation 15 lists questions, not four cells, and one tiny control dropped a gate. A calibration window and a comparison window are priced, on the six-cell protocol the maintainer then accepted, which keeps every gate and named case |
| 2 | Counts cannot replace obligation 6's profile and controls | Accepted, and decided: C is kept in full |
| 3 | Obligation 22 needs the matched recheck and cost split now | Accepted, and decided: G4 is kept |
| 4 | The Cut 43 window does not cover all of R2 or of obligation 3 | Accepted. G now holds the stopped-run and no-action reads, the real-data lifecycle clocks before the Cut 43 clocks start, and the warm reads on the fill-heavy fixture; proofs and rows decoded against used are counted |
| 5 | Which B cells get calibration; the Cut 43 A/A is not "the same conditions" | Accepted. The cold short book reads 1.6 against 1.5 s in the draft exercise, near one, so it joins the A/A; the grid cell reads 5.6 against 14.7 s, far from one, and leaves it (`protocol_draft/README.md:59-68`). The Cut 43 A/A used DuckDB 2.0.1, other workloads and another build: it is general context for the harness and calibrates no B cell |
| 6 | The single 100-candidate Sharadar run needs approval and a label | Decided ("one Sharadar repetition at 100"). Every record of it says "one observation" |
| 7 | M3 needs G1 and G3; G1's clocks are not all of M4; define neutrality; record eight-worker feasibility | Accepted: section 4, J and the sampler paragraph |
| 8 | Triggers | Section 6 |
| 9 | Dependencies | Section 8 |
| 10 | Process counts | Sections 2 and 4 |

**One point where I read the sources differently.** The check says B and
its A/A need Cuts 64, 65, 69 and 70, from the run sheet's line "The
retained commit: after Cuts 64, 65, 69 and 70". That line defines the
candidate. For scheduling it is right: the nights measure one candidate.
For invalidation it is not the rule: the matrix says "A changed commit
alone invalidates nothing. `git diff --stat <old> <new> -- R src` over the
files on the measured path decides" (`measurement_matrix.md`, section 5).
B's fixture has no facts and reads only fills and equity, so a later fix
confined to Cut 65's or Cut 69's files would not by itself force B to be
rerun. This matters only if something lands after the nights.

## 6. Reinstatement triggers

The spread of an arm is (largest - smallest) / median of its eight values
in one cell.

| What was reduced | It returns when |
| --- | --- |
| A/A on three cells | A B ratio for a cell outside the A/A lies between 0.90 and 1.10, or one arm's spread in such a cell exceeds 5% |
| The matched grid at 100 x 756 | B's `grid_12x90_n100` or `sweeps_12x90_n100` ratio is above 1.0 |
| The second 100-candidate Sharadar run | At the same worker count, the 100-candidate time per candidate differs from the 10-candidate median by more than 10% |
| Sharadar 1,000 candidates on one and two workers | The four-worker run fails, or its time per candidate exceeds the scaled 100-candidate four-worker figure by more than 20%. The scale is measured, not assumed: the 10-candidate cell is run on both windows at four workers, and the ratio of its two per-candidate times scales the 100-candidate figure. Unexpected memory growth or a worker failure is investigated before the record is accepted |
| Walk-forward variants (anchored windows, carry against independent openings, extraction at 10 and 1,000) | G2's walk-forward cell, which reruns the Cut 56 comparison like for like, gives a ratio above 0.85 (0.754 recorded), or a later cut changes the study assembly path |
| Timings of readers R3 to R7 | A statement count on the rebuilt candidate differs from Cut 58's closeout beyond the statements Cuts 64 and 70 add by design, or a cut after the count changes a reader's path, or a claim about read speed is wanted |
| The direct driver (V4) | Obligation 16's own condition: the behaviour comparison holds first |
| The memory sampler beside timed runs | Its neutrality check fails: then M3 runs in its own memory window |
| An eight-worker measurement | A separate maintainer decision, after feasibility is recorded |

No trigger replaces evidence that is required in any case.

## 7. Evidence reused, with its limits

| Reused for | Evidence | Limit |
| --- | --- | --- |
| R2's full, point and history reads on a completed real run; the warm run and three-candidate sweep on the dense and Sharadar inputs | The Cut 43 gate window on the candidate | Its clocks start after the verified open and the experiment's preparation. It is a comparison against the pre-digest base. It covers neither stopped runs nor no-action cases, which G now measures |
| Context for the harness | The Cut 43 baseline A/A, `a4813f38`, ratios 0.988 to 1.000 | DuckDB 2.0.1, other workloads, another build. It calibrates no B cell and shows no absence of arm bias in B |
| History of verified opening | Cut 57's records | The installed comparator was the pre-correction build. It establishes no pass after Cut 64's rebuild or Cut 70's pin. Nothing is discharged by it |
| Readers R3 to R6 | Cut 58's closeout counts | Historical for changed paths. Recounted on the rebuilt candidate, with Cut 70's open statements |
| Short-book attribution | The C3 probe's counts | Recounted on both arms; unit costs re-established on the actual dependency and workload |
| Admission cost | Cut 69's close evidence | The no-tie construction and seal comparison only, two runs per build, shared host |
| PMwR rows | The bench's stored PMwR block | Conditional on the bench specialist's check of image, host, adapter, input and method identity and of actual cache hits |

Cut 64 makes every stored fixture stale. It makes a performance conclusion
stale only where the measured path changed. Both statements end at the same
place for this campaign: every store is rebuilt, parity is rerun, and the
candidate is measured once. Nothing from before Cut 64 is carried as a
timing conclusion.

## 8. Earliest start, and whether the machine must be free

"Candidate" means the integrated candidate ready for qualification, with
WS126 and WS132, Cuts 65, 68, 69 and 70 and WS123 in it. It does not mean
Cut 64 closed: the Cut 43 gate window is part of Cut 64's close.

| Campaign | Needs, beyond the candidate | Exclusive? |
| --- | --- | --- |
| A Parity | Runner ports; the private adapter revalidated; stores rebuilt; Cut 61's and Cut 68's paths where exercised | No. Serial, shared machine |
| Cut 43 gate | Real and dense inputs rebuilt on the new format and ported | Yes, timing. Its host rule returns the window if any foreign R process appears in any slot or host snapshot, so the other agents stay idle for the whole window, not only at the start |
| A/A, B | The protocol accepted; the DuckDB 2.0.0 library | Yes, timing |
| C | Cut 61's marker and proof path; Cut 70's opens | Counts: no. Clocked part: yes, timing |
| D | Cut 62 for extraction and promotion; Cut 66 for sweep printing where timed | Yes, timing |
| E | Private inputs rebuilt; adapter revalidated after Cuts 64, 69 and 70 | Yes, timing; memory conditions too while the sampler runs |
| F | Cuts 62 and 67 for extraction and promotion; Cut 61 and WS123 for stopped paths | Yes, timing |
| G | Cut 61 for stopped runs; Cut 66 for history and prints; Cut 72 for prints | Yes, timing |
| H | The retained build's protocol accepted; the rebuilt W1 store revalidated after Cuts 69 and 70 | Yes, timing |
| I H1 | Registration; approval per attempt; private input revalidated | Yes, memory |
| J | As D and E for the worker peaks | Yes, memory, for the reconstruction peak |
| K | Nothing more | Yes, timing |
| L PMwR | The frozen build; the bench's qualification and cache checks | Bench container on a quiet machine; not beside a night |

Before the candidate exists, only preparation: runner ports, the night
drivers, the protocol folders, rehearsals on the current build.

## 9. Two nights, unattended

Each night has one driver script and starts on one go-ahead.

**Pre-flight, confirmed by the maintainer before he sleeps:** his Positron
and other R sessions are closed; the coordinator has put every agent on
hold for the night; mains power; sleep and automatic updates off; the
candidate commit and the protocol folders are the ones the sheet names;
for night 1, the approval of the H1 attempt.

**The driver:** sets the High performance plan and the affinity; runs the
steps in order, each as a fresh process under a guard with a time and a
memory limit ([`tools/guarded_run.R`](tools/guarded_run.R) is the pattern);
checks before every step the power plan, the affinity, that no foreign R
process runs, free memory and free disk; runs the shared checker after
every harness window; writes one morning report; restores the Balanced
plan in a `finally` block whatever happens. The matched comparison and its
A/A run on the pinned DuckDB 2.0.0 library; the driver switches the
library per step.

**Stop rules. No step waits for him.**

- A failed host check stops the night, restores the plan and reports.
- An invalid harness attempt or a failed workload check stops that campaign
  only. Nothing is retried under its label; a second attempt needs his
  disposition.
- A gate that misses is recorded and the night continues.
- A step over its guard is stopped and the night continues with the next
  campaign.
- At 07:00 the driver finishes the step it is in and stops; what is left
  moves to the reserve night.

| Night | Steps, in order | Minutes |
| --- | --- | ---: |
| 1, the gates and the version comparison | Cut 43 gate window 70; H1 record 45; Schur fold 12; verified opening on six cells, calibration 27 then comparison 27, and V2 8; A/A 22 to 26; matched v0.2.2 78 to 87 | 289 to 302 |
| 2, the product's characteristics | Short-book clocked split 30; sampler neutrality check 2; synthetic grids 98; worker start-up clocks 6; reads 40; walk-forward 30; Sharadar grids 114; reconstruction peak 20 | 340 |
| Reserve | Whatever a night did not reach, and any second attempt he has disposed | - |

Started at 22:00, night 1 ends about 03:00 and night 2 about 03:40 at the
estimates, and about 05:30 and 06:30 at one and a half times them. The two
nights do not chain: together they are ten and a half hours or more. Night
2 does not depend on night 1's results and can run first if the H1
registration is late.

By day, on a shared machine: parity, the counts, the store rebuilds with
their create-and-seal record. In the bench container, after the freeze: the
PMwR rows with their control run, 40 to 65 minutes.

## 10. Text of the two amendments, for the macro plan

**Obligation 4 (grids), amended by the maintainer on 2026-12-29.**

> For v0.3.0 the synthetic grid keeps all nine cells: 10, 100 and 1,000
> candidates on 1, 2 and 4 workers. The point-in-time Sharadar grid is
> measured at 10 and 100 candidates on 1, 2 and 4 workers, and at 1,000
> candidates on four workers only, once, on five years of the
> representative workload. The 100-candidate Sharadar cells are single
> observations and are labelled so.
>
> The 1,000-candidate Sharadar cells on one and two workers return if the
> four-worker run fails, or if its cost per candidate exceeds the
> 100-candidate four-worker figure, scaled to the five-year window, by more
> than 20%. The comparison states both historical windows and accounts for
> their difference with a scale measured on the 10-candidate cell. Unexpected
> memory growth or a worker failure in that run is investigated before the
> record is accepted. No quantitative real-data speedup at 1,000 candidates
> is claimed without a measured one-worker reference.
>
> The matched v0.2.2 grid cell is the matched comparison's 100-candidate
> sweep on the 12 x 90 geometry. The release's cost at 100 x 756 is reported
> separately and is not presented as a version comparison.

**Obligation 25 (staged copy and shared memory), amended by the maintainer
on 2026-12-29.**

> For v0.3.0 the shared-memory feasibility comparison (staging against
> shared immutable inputs at 2, 4 and, where feasible, 8 workers) is not
> measured. It moves, with its research questions, to the sweep-architecture
> RFC, which owns any decision on worker transport.
>
> Unchanged in v0.3.0: the H1 record and its five limits at 1.10; the
> staged-copy measurement and its referral line at 10% of job commit; parent
> and concurrent worker memory evidence at 1, 2 and 4 workers on the
> synthetic and the real grid; worker parity; RNG equivalence; the supported
> worker envelope and its guidance. Eight-worker feasibility is recorded from
> the two- and four-worker runs: free memory and margin, process and engine
> thread counts. An eight-worker measurement runs only on a separate
> maintainer decision. No dependency, default, backend or support change
> follows from this amendment.

## 11. The shared runner can select cells

Settled by reading the harness; nothing was run. The four harness files are
identical on `integration/v0.3.0`.

- `dev/bench/timing/runner.R:17-18`: `--cells=<a,b,...>` "time only these
  protocol cells (default all); recorded in session.csv, and the checker
  reports the others as not measured".
- `dev/bench/timing/protocol.R:95-97`, `timing_select_cells()`: the subset
  keeps matrix order; an unknown cell is refused; a cell outside the subset
  is "reported as not measured, never as passing".
- `dev/bench/timing/check.R:112-122` and `314-318`: the checker reads the
  subset from the session, requires the saved plan to be that subset's
  plan, and prints "(cell subset; not measured: ...)" beside its verdict.

So the reduced A/A is `ws3-integrated-1` run with `--cells=` on three
cells under its own label; no second protocol folder is needed. Verified
opening needs a new protocol folder for the retained build in any case.

## 12. Still open

1. **The draft protocol `ws3-integrated-1`** awaits the maintainer's
   acceptance; the A/A subset is part of what he accepts.
2. **The six-cell verified-opening protocol folder** is accepted in shape
   and not yet written.
3. **Unit times for F, G, J and the six-cell windows** are estimates of
   estimates: the full campaign gave them only as totals. Rehearsals on the
   current build, which need no window, will replace them before the
   nights are booked.
