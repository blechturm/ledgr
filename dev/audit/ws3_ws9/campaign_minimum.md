# WS3 and WS9: a minimum sufficient release campaign, beside the full one

Role: assessment and proposal for the maintainer's decision, 2026-12-29,
answering his instruction of that day
(`dev/release/v0.3.0/maintainer_instruction_minimum_campaign.md` on
`plan/release-v0.3.0`). It launches nothing, registers nothing and relaxes
no gate. The [full campaign](campaign.md) stays the reference until he
decides. Cell names are the [matrix](measurement_matrix.md)'s, obligation
numbers the [register](obligations.md)'s.

Every duration is an estimate, as in the full campaign: expect a factor of
two on synthetic cells and more on private data.

## 1. Answer

A campaign of about **7.7 to 8.0 hours** of exclusive machine time gives
the release the same binding evidence as the full one, which is **16.4 to
16.7 hours** once two omissions are added to it (section 2). It fits two
nights, or one long night. About 3.2 of the hours saved need the maintainer
to amend an accepted requirement; without those amendments the minimum is
about 11 hours.

What does not shrink: parity, the Cut 43 gate window on the Cut 64
candidate, the H1 resource gate, the Schur fold recheck, and the whole
matched v0.2.2 comparison with its short-book and repeated-execution cells.

What shrinks, largest first: the Sharadar sweeps (one repetition at 100
candidates, one configuration at 1,000), the worker and transport campaign
(the shared-memory comparison leaves the release path), the synthetic
1,000-candidate cells, verified opening (the four cells obligation 15
names, not all eleven), inspection reads (the timed reads whose decision is
already made), and the A/A (the cells whose ratio is near one).

## 2. The full campaign's arithmetic, reconciled

Recomputed from the rows of `campaign.md`, its run sheet and the draft
protocol. The row-level figures are right; these summary figures are not.

| Where in `campaign.md` | It says | The rows give |
| --- | --- | --- |
| A/A row and the totals | 5 cells, 80 processes | 8 cells, 128 processes: the run sheet and the protocol's matrix run all eight, and the corrected minutes already assume it |
| Process total | 862, of which 552 harness slots | **910**, of which **600** harness slots |
| Sittings table | sitting 1 is 196 min | **241 to 261**: it still carries 19 and 75 for A/A and B |
| Campaign E | 260 min | 259 (33 + 120 + 106) |
| "Without them: 12.0 hours" | 12.0 | 12.3 without the second E repetition and the matched grid cell; the eight-worker arm was never in the total |
| Campaign C's clocked 30 min | named, but in no sitting and not in the total | add 30 |
| Exclusive total after the correction block | 883 to 902 min | 882 to 902 (rounding) |

**Missing from the full campaign altogether: the Cut 43 gate window on the
Cut 64 candidate.** It is the only binding numeric timing gate (eight
limits), it needs the same exclusive window, and its baseline run took 160
slots and 70 minutes. It belongs to Cut 64's close, but it uses the same
nights.

Reference figures used below: 910 + 160 = **1,070 fresh processes**, 760
harness slots, and 882 to 902, less 1 for E, plus 30 and 70: **981 to
1,001 exclusive minutes** (16.4 to 16.7 h), plus 40 if the eight-worker arm
runs.

## 3. What each campaign is for

Kinds: **gate** (binding release qualification), **product** (evidence of
the retained product's performance and resource characteristics),
**decision** (resolves a named open engineering decision), **research**
(exploratory or future optimisation). The register's own column gives the
obligation's kind: R required, I investigative, C conditional, A advisory.

| Campaign | Obligations | Kind | Question | A result could change |
| --- | --- | --- | --- | --- |
| A Parity | 1 (R) | gate | Does the candidate reproduce the dense oracle, the pin outcomes and the v0.2.2 real-data reference, or is every difference listed with its cause? | Whether the candidate can be accepted at all |
| Cut 43 gate window | Cut 64, WS132 | gate | Do diagnostic validation, decision reads and peak stay inside the eight limits with the membership digest in the format? | Cut 64's close |
| I H1 resource record | 24, 25 (R) | gate | Five limits at 1.10 on the retained build; is the staged copy still above the 10% line? | The release gate; the worker budget in NEWS |
| K Schur fold | 28 (R) | gate-like | Is the unexplained Cut 52 miss (1.0067 against 1.0048) a regression of the retained fold? | Route a regression before release |
| B Matched v0.2.2 | 3, 6 (R); 7 (I); 9 (A) | product | How fast is the retained product against v0.2.2 on four shapes, on 100 short books and on repeated sweeps? | Rule 16: explain or correct a material miss; what the release says about speed |
| A/A | none; calibrates B | method | How large is a ratio that means nothing? | How B's near-one ratios are read |
| C Short-book attribution | 6 (R, "attribute"); 13, 7 (I); 17 (C) | decision | Which per-book work explains the short-book gap? | Whether the gap is disposed or a setup cost is reduced |
| D Synthetic grids | 4, 22 (R); 5, 14, 21 (I) | product | How do sweeps scale with candidates and workers; is the Cut 56 gain still there? | Worker guidance; whether dispatch matters |
| E Sharadar grids | 4 (R); 14 (I) | product | The same on real point-in-time data | Worker guidance on real data |
| F Walk-forward | 8, 19, 21 (I); 18 (C) | product | What does a study cost on the integrated behaviour? | Report; nothing gated |
| G Inspection reads | 3 (R) for R1, R2; 8, 19, 20, 21 (I) for R3 to R7 | product; research for R3 to R7 | What do summary and focused reads cost? | Rule 16 on R1 and R2. Obligation 19's decision was WS11b's dispositions, which are made |
| H Snapshot and verified opening | 15 (R); 14 (I); 16 (C) | decision | Does verified opening on the retained build still cost more than before Cut 57, on W1 at default and one thread and on the 800k case? | Rule 16 disposition; the one-thread referral |
| J Worker envelope and transport | 24, 25 (R); 26 (C); 27, 29 (I) | product for the envelope; research for shared memory | What does each worker cost in memory; would shared inputs help? | NEWS guidance. The transport decision cannot ship in v0.3.0 |
| L PMwR | 10 (R) | product | Four recorded rows, no threshold | The release record |

## 4. Side by side

| Item | Full campaign | Minimum sufficient campaign |
| --- | --- | --- |
| Measurement cells and repetitions | All cells of campaigns A to L as designed, plus the Cut 43 gate window | The same gates and the whole of B. Reduced: A/A to 3 cells; D to seven grid cells and the Cut 56 recheck; E to 10 candidates x 5, 100 x 1, 1,000 at four workers x 1; F to three cells; G to R1; H to four verified-open cells and V2; J to the reconstruction peak, with the worker peaks read from E's runs |
| Fresh processes | 1,070 (760 harness slots), and 24 in the bench | About 660 (496 harness slots), and 24 in the bench |
| Exclusive timing hours | 13.8 to 14.1 | 6.6 to 6.9 |
| Exclusive memory hours | 2.6 (3.3 with eight workers) | 1.1 |
| Other machine time | Parity 1 to 3 h, serial, no window; store rebuilds after Cut 64 | The same, and about 45 min of counts and profiles moved out of the windows |
| External benchmark obligations | Four PMwR rows on the frozen build; stored PMwR timings reused; no peer rerun | Identical |
| Evidence reused | None as a conclusion | Section 6: the Cut 43 gate window serves three more obligations; the same-day same-harness A/A; counts already at class 1; the Cut 57 record as history for the cells not rerun |
| Conditional follow-up measurements | Eight workers; job sizes (M5); the direct driver (V4) | The same, and every reduced item with a stated trigger (section 5) |
| Remaining uncertainty | Estimates only; factor two | The same, and: one observation at 100 real candidates; no one- or two-worker point at 1,000; seven verified-open cells unconfirmed after Cut 70's pin; readers R3 to R7 untimed on the retained build; no shared-memory comparison |
| Expected critical-path effect | Four nights with margin; three at nominal times | Two nights with margin; one long night at nominal times |

Minimum, by campaign, in exclusive minutes:

| Campaign | Full | Minimum |
| --- | ---: | ---: |
| Cut 43 gate window | 70 | 70 |
| A/A | 61 to 72 | 22 to 26 |
| B | 78 to 87 | 78 to 87 |
| C, clocked part | 30 | 0, conditional |
| D | 135 | 37 |
| E | 259 | 111 |
| F | 45 | 30 |
| G | 60 | 15 |
| H | 76 | 24 |
| I | 45 | 45 |
| J | 110 | 20 |
| K | 12 | 12 |
| **Total** | **981 to 1,001** | **464 to 477** |

## 5. Each reduction

"Amend" says whether an accepted requirement or an earlier maintainer
disposition would have to change. "Confirm" means the wording allows it in
my reading and the maintainer should say so.

| # | Reduction | Saves, min | Evidence kept or reused | Lost | Reinstate when | Amend? | Deferred work goes to |
| --- | --- | ---: | --- | --- | --- | --- | --- |
| 1 | **A/A on three cells** (`sweeps_12x90_n100`, `grid_12x90_n100`, one shape) instead of eight. The A/A of the 100-book cell alone is 23 to 30 min | 39 to 46 | B is a record, not a gate; the manual describes the A/A as calibration for gates. The two sweep cells sit near one (0.94 in the bench), where noise decides the reading. The shapes (0.2 to 0.36) and the 100 books (1.35) are far from one. Each arm of B has eight fresh processes per cell, which give its spread. The Cut 43 window ran an A/A on the same harness and host on 2026-12-29: 0.988 to 1.000 | A direct noise figure for the 100-book cell and three shapes | A B ratio for a dropped cell lands between 0.90 and 1.10, or one arm's eight values spread by more than 5% | No. The runner takes `--cells=` and the checker accepts the subset (section 10), so the A/A is the one protocol run on three of its cells | - |
| 2 | **C: counts only.** Operation counts per book (S6, S7) need no window. The clocked early-late split (S4, S5) waits | 30 | The C3 probe: 18 appends per warm book against 2, 18 marker reads. The fixed cost of one append, measured earlier at 15 to 20 ms and remeasured with the counts. Together they would account for most of the 0.34 s per book | A clocked split by phase | Counts times per-call cost explain less than 70% of the gap B measures, or the maintainer wants a pre-release fix | Confirm that a count-based attribution meets obligation 6's "attribute" | Short-run cost work after release |
| 3 | **D: the matched v0.2.2 grid cell** at 100 x 756 | 37 | B's `grid_12x90_n100` is a matched v0.2.2 sweep of 100 candidates on one worker. G1 gives the release's cost at 100 x 756 | The version ratio at the larger geometry | B's sweep or grid ratio is above 1.0 | Confirm that B's cell is obligation 4's "one matched v0.2.2 cell" | - |
| 4 | **D: G1 at 1,000 candidates on four workers only**, five processes; 10 and 100 stay at 1, 2 and 4 workers | 53 | Per-candidate cost at one worker comes from the 100-candidate cell. Collection and retained output run in the parent whatever the worker count, and G1 clocks them apart | Direct one- and two-worker points at 1,000 | Collection or retained-output time per candidate at 1,000 is more than 1.2 times that at 100, or the four-worker speedup at 1,000 differs from the one at 100 by more than 15% | **Yes**: obligation 4 names all nine cells | - |
| 5 | **D: the one-worker phase profile (G4)** | 8 | Obligation 5 is investigative; its decision is whether the parked sweep-architecture seed has a trigger. Obligation 22 asks for attribution "before any fold change", and none is proposed for v0.3.0 | A fresh phase split | A fold or sweep change is proposed, or G1 shows a regression against the Cut 56 recheck | Confirm the reading of obligation 22 | The sweep-architecture RFC |
| 6 | **E: one repetition at 100 candidates**, not two | 60 | The 10-candidate cells keep five processes at each worker count and give the spread | The spread at 100 | The 100-candidate time per candidate differs from the 10-candidate median by more than 10%, or its worker speedup differs by more than 15% | No: repetitions are design, and 100 stays required | - |
| 7 | **E: 1,000 candidates on five years at four workers only**, once | 88 | Per-candidate cost and worker scaling come from 10 and 100; candidate-count scaling of the machinery comes from G1. One real 1,000-candidate run still shows that it completes, how long it takes and its peak | One- and two-worker points at 1,000 on real data | The run fails, or its time per candidate is more than 1.2 times the 100-candidate figure scaled to five years | **Yes**: obligation 4, and the 2026-12-29 disposition that bounded this cell | - |
| 8 | **F: three cells** (WF1 rolling, the private 26-fold study, extraction and promotion at 100). Feature-cell counts (WF7) move out of the window; opening a large study (WF4) is deferred with G's readers | 15 | Every obligation behind F is investigative or conditional. Cuts 62 and 68 changed these paths, so the three cells are fresh | Anchored windows, carry against independent openings, extraction at 10 and 1,000 | A kept cell is more than 1.2 times the Cut 56 walk cell's cost per fold after scaling | No | Report as untimed; later study work |
| 9 | **G: R1 only.** R2 comes from the Cut 43 gate window. R3 to R7 are deferred | 45 | The Cut 43 window times full diagnostics, one decision and one history, first and later, on real runs: that is R2. Cut 58's statement counts for R3 to R6 are class 1 and do not depend on the format. Obligation 19's decision, WS11b's dispositions, is made | Times for by-ID reads, promotion context, candidate grid, run list and fills on the retained build | A reader's statement count changes in Cut 64, 65 or 72, or a user-facing claim about read speed is wanted | No: R3 to R7 are investigative | Report as counts only |
| 10 | **H: the four verified-open cells obligation 15 names** (W1 at default and at one thread, 800k facts, one tiny control), twelve pairs each, and V2. Create-and-seal (V3) is recorded during the store rebuild that Cut 64 forces anyway; mixed-store allocation (V5) is counts | 52 | Obligation 15 names exactly these cases. The other seven cells are Cut 57's breadth. Both Cut 57 calibrations missed the 5 ms noise precondition, so the tiny cells resolve little. Cut 70's per-open cost is measured in its own close | Confirmation that the seven other cells still pass with Cut 70's three statements per open | A rerun cell is worse than its Cut 57 figure by more than that cell's recorded noise, or Cut 70's per-open cost is above 2 ms | No. The retained build needs a new protocol folder in any case (the matrix says so: Cut 57's labels are not retried). It can keep all eleven cells and be run with `--cells=` on the four (section 10), so the full set stays one argument away | - |
| 11 | **J: the shared-memory comparison (M6) leaves the release path** | about 50 | The referral itself (M2, the staged copy against the 10% line) stays in the H1 record. The comparison is "feasibility only" and by its own terms changes no dependency, default or support in v0.3.0 | Evidence for a later transport decision | The maintainer wants the transport decision before the release | **Yes**: obligation 25 | The sweep-architecture RFC |
| 12 | **J: worker peaks (M3) read from E's runs**, with the sampler outside the timed cores; start-up and dispatch (M4) read from G1's phase clocks; payload bytes (M7) as counts. Only the reconstruction peak (M8) keeps its own run | about 40 | The same workloads at 1, 2 and 4 workers run in E anyway | Nothing, if the sampler does not disturb timing | The sampler is not accepted beside a timed run: then one 100-candidate pass at 1, 2 and 4 workers in a memory window, 60 min | Confirm the sampler beside timed runs | - |
| 13 | **Eight workers** | 40, optional in the full campaign | Two and four workers | The eight-worker point | A statement about eight workers is wanted | No | Later |

Sum of reductions 1 to 12: about 520 minutes. Reductions 4, 7 and 11 need
an amendment: about 190 minutes. Without them the minimum is about 655 to
670 minutes, 11 hours.

Not reduced, and why: **B** keeps all eight cells and eight pairs. The four
shapes are the release's speed statement, the 100 books are the known
regression, and the two sweep cells are the repeated-execution question; no
two cells answer the same question, and the protocol's minimum is eight
pairs. **The Cut 43 window, I and K** are gates. **A** is the acceptance
condition.

## 6. Evidence reused, with its limits

| Reused for | Evidence | Why it applies | Limit |
| --- | --- | --- | --- |
| Obligation 3: reads on real runs (R2), the fill-heavy control (F5), the Sharadar run cells | The Cut 43 gate window on the candidate, which must run anyway | It times the full-history run, the short run, the dense run and the three kinds of read, on rebuilt real and dense inputs, in the harness | It is a gate record against the pre-digest base, not a v0.2.2 comparison |
| Calibration of cells outside the reduced A/A | The Cut 43 baseline A/A, `a4813f38`, 2026-12-29, pinned, ratios 0.988 to 1.000 | Same harness, same host, same conditions | Another protocol and other cells; it shows the harness has no arm bias, not each cell's noise |
| The seven verified-open cells not rerun | Cut 57's record against `be7c1d87` | Shows where each cell stood | It predates the shipped correction and Cut 70's pin. It stays history, not a conclusion about the retained build |
| Readers R3 to R6 | Cut 58 closeout statement counts | Counts do not depend on the stored format | Counts only; no time |
| Short-book attribution | The C3 probe's operation counts | The per-book operations are countable facts | Recounted on the candidate, without a window |
| Admission cost | Cut 69's close evidence: 2,500 sets of 3,000 members, before and after | The path Cut 69 changed | Shared machine, two runs per build |
| PMwR rows | The bench's stored PMwR timings and payloads | Compute-once; identity unchanged | Cache reuse is verified by the bench specialist before the frozen-build run, not assumed here |

**Cut 64.** It changes the stored format, so every store is rebuilt and
every persisted fixture is stale. That does not make a performance
conclusion stale by itself. A conclusion is stale only where the measured
path changed: the fold's capture, the diagnostic validator and the
reconstructing reads, which the Cut 43 gate window measures directly. For
the rest, the rebuild and parity (campaign A) restore the inputs, and the
campaign measures the candidate once; nothing from before Cut 64 is carried
as a timing conclusion in either campaign.

The matrix's invalidation table stops at Cut 68. For the later cuts: Cut 69
changes fact admission and the resolvers' attribution path only; Cut 70 adds
three statements to every store open, which matters for short books (B) and
verified opening (H); Cut 72 changes prints. Both campaigns therefore run B
and H after Cut 70.

## 7. Running it overnight

The maintainer wants the campaign to run unattended at night. Both
campaigns can, with the same driver:

- **One go-ahead per night.** Before he sleeps he confirms a pre-flight:
  his Positron and other R sessions are closed (the Cut 43 rule returns a
  window on any foreign R process); the other agents are idle, which the
  coordinator arranges; mains power, sleep and automatic updates off; the
  candidate commit and the protocol folders are the ones on the sheet; the
  per-attempt approval for the H1 record, where the night holds it.
- **One driver script per night.** It sets the High performance plan and
  the affinity, runs the night's steps in order, and restores the Balanced
  plan in a `finally` block whatever happens. Each step is a fresh process
  under a guard that stops it on a time or memory limit
  ([`tools/guarded_run.R`](tools/guarded_run.R) is the pattern).
- **Self-checking.** Before every step: power plan, affinity, no foreign R
  process, free memory, free disk. After every harness window: the shared
  checker. Each step writes its result to one morning report.
- **No step waits for him.** The stop rules decide:
  - a failed host check stops the night, restores the plan and reports;
  - an invalid harness attempt or a failed workload check stops that
    campaign only. Nothing is retried under its label; a second attempt
    needs his disposition in the morning;
  - a gate that misses is recorded and the night continues: a miss needs his
    disposition anyway, and the later campaigns do not depend on it;
  - a step over its guard is stopped and the night continues with the next
    campaign.
- **Binding evidence first**, so that a night cut short loses the least.

| Night | Content | Minutes | Must be integrated first | Chain? |
| --- | --- | ---: | --- | --- |
| Minimum 1 | Cut 43 gate window 70, H1 record 45, Schur fold 12, A/A 22 to 26, matched v0.2.2 78 to 87, verified opening 24 | 251 to 264 | The candidate with Cuts 64, 65, 68, 69 and 70 and WS123; parity passed; real and dense stores rebuilt; the two protocol folders accepted; the H1 registration | - |
| Minimum 2 | Synthetic grids 37, R1 reads 15, walk-forward 30, Sharadar grids 111, reconstruction peak 20 | 213 | The same; the private adapter revalidated after Cuts 64, 69 and 70 | May follow night 1 in the same night if night 1 ended clean and within 1.5 times its estimate. At nominal times both are 7.7 to 8.0 h |
| Full 1 | Cut 43 gate window 70, sitting 1 at 241 to 261 | 311 to 331 | As minimum 1 | - |
| Full 2 | Sitting 2 at 181, and C's clocked part 30 | 211 | The same | May follow full 1 at nominal times (8.7 to 9.0 h); not with margin |
| Full 3 | Sitting 3, 200; 240 with eight workers | 200 to 240 | The same; H1 registration | - |
| Full 4 | Sitting 4, 259 | 259 | The same; the private adapter revalidated | May follow full 3 at nominal times (7.7 to 8.3 h); not with margin |

The matched comparison and its A/A run on the pinned DuckDB 2.0.0 library;
everything else runs on the host's DuckDB. The driver switches the library
per step. Parity, counts, profiles and the PMwR rows need no night: they run
serially by day on a shared machine, the PMwR rows in the bench container
and not beside a timing night.

## 8. For the coordinator's schedule

| Campaign | Earliest start | Exclusive? |
| --- | --- | --- |
| A Parity | Candidate with Cuts 64, 65, 68, 69, 70 and WS123; runner ports; stores rebuilt | No. Serial, shared machine |
| Cut 43 gate window | Cut 64 integrated; long-window and dense inputs rebuilt on the new format | Yes, timing |
| A/A, B | Cuts 64 and 70 integrated (stored format; three statements per open); protocol accepted; DuckDB 2.0.0 library | Yes, timing |
| K Schur fold | Cut 64 integrated (the fold's capture) | Yes, timing |
| C counts | Cuts 64 and 70 | No |
| D | Cuts 64 and 65 | Yes, timing |
| E | Cuts 64, 65, 69 and 70; private stores rebuilt; adapter revalidated | Yes, timing; memory conditions too if the worker peaks are read from it |
| F | Cuts 64 and 68, WS123 | Yes, timing |
| G R1 | Cuts 64, 65 and 72 | Yes, timing |
| H | Cuts 64 and 70 | Yes, timing |
| I H1 | Cut 64; private store rebuilt; registration; approval per attempt | Yes, memory |
| J reconstruction peak | Cut 64 | Yes, memory |
| L PMwR | The frozen build | Bench container; not beside a timing night |

Nothing can start before Cut 64 except preparation: runner ports, the
driver script, the two protocol folders, rehearsals on the current build.

## 9. Decisions asked of the maintainer

1. **Which campaign.** The minimum as proposed (7.7 to 8.0 h), the minimum
   without the three amendments (about 11 h), or the full campaign (16.4 to
   16.7 h).
2. **Three amendments**, if the proposed minimum: obligation 4 for the
   1,000-candidate cells (reductions 4 and 7); obligation 25 to move the
   shared-memory comparison to the sweep-architecture RFC (reduction 11).
3. **Four confirmations of reading:** a count-based attribution for
   obligation 6 (reduction 2); B's grid cell as obligation 4's matched cell
   (3); obligation 22's attribution only when a fold change is proposed (5);
   the memory sampler beside timed runs (12).
4. **The Cut 43 gate window** counted in the campaign's nights.
5. **Overnight operation** as in section 7, with a clean miss continuing the
   night.

Not checked for this assessment and stated as such: unit times for F, G and
J, which the full campaign gives only as totals; the bench's cache state,
which is the bench specialist's to verify.

## 10. The shared runner can select cells

Settled by reading the harness, at the coordinator's request; nothing was
run. The four harness files are identical on `integration/v0.3.0`.

- `dev/bench/timing/runner.R:17-18`: `--cells=<a,b,...>` "time only these
  protocol cells (default all); recorded in session.csv, and the checker
  reports the others as not measured".
- `dev/bench/timing/protocol.R:95-97`, `timing_select_cells()`: the subset
  keeps matrix order, and a cell outside it is "reported as not measured,
  never as passing". An unknown cell name is refused.
- `dev/bench/timing/check.R:112-122`: the checker reads the recorded subset
  from the session and requires the saved plan to be that subset's plan,
  slot for slot. `check.R:314-318`: a valid subset record prints
  "A/A VALID" or "CHECK PASS" followed by "(cell subset; not measured: ...)".
- `dev/bench/timing/demo/check_demo.R:250-255`: three demonstration cases,
  a subset record that passes and names the other cell, a full record that
  claims a subset and fails, and an unknown cell that fails.

So neither reduction needs a second protocol folder. The reduced A/A is
`ws3-integrated-1` run with `--cells=` on three cells under its own label,
and the comparison is the same protocol run on all eight. The reduced
verified-open set is the retained build's protocol run with `--cells=` on
four cells; reinstating the other seven is the same command without the
argument, under a new label.
