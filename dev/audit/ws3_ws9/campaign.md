# WS3 and WS9: campaign proposal and implementation sequence

Role: preparation record. Revision 2, 2026-12-29: arithmetic reconciled at
the maintainer's request and the Stage 6 campaign dispositions applied. The
first version understated the process total (it said roughly 430; its own
rows summed far higher) and put more than four hours into a three-hour
sitting. Both are corrected below, with the sums shown.

**Later on 2026-12-29:** the maintainer replaced this campaign with a
reduced one, priced in [campaign_minimum.md](campaign_minimum.md), whose
[section 2](campaign_minimum.md#2-arithmetic-reconciled) also reconciles the
summary figures below. In short: 910 processes, not 862; sitting 1 is 241
to 261 minutes, not 196; and three items are missing from the total: the
Cut 43 gate window on the Cut 64 candidate (70 minutes), campaign C's
clocked 30 minutes and verified opening's calibration window (46 minutes).
With them this campaign is 1,027 to 1,047 exclusive minutes. The rows below
are unchanged and kept as the record of the full proposal.

It launches nothing, registers no protocol and reserves no identifier. Cell
names refer to the [measurement matrix](measurement_matrix.md); obligation
numbers to the [register](obligations.md).

**Every duration is an estimate** scaled from a named record, not measured
for this purpose. Expect a factor of two on synthetic cells and more on
private data. The capacity assumed is the maintainer's: **12 to 15 hours of
uncontended machine time over several sittings**, a reservation and not an
authorization to run.

## 1. Host and windows

- Host: i9-12900K, 24 logical processors, 63.7 GiB memory. During this work
  about 28 GiB were free with three agents active, and the power plan was
  Balanced. The shared runner refuses under Balanced.
- **Timing window:** High performance plan, affinity `0xFFFF` inherited from
  the launching shell, no other R session; Balanced restored afterwards.
- **Memory window:** the same, and the other agents' large runs stopped.
- **No window:** parity, counts, qualification, drafts. Serial, any time.
- Temporary files and stores on `E:` (1.2 TB free; `C:` has 107 GB).
  Expected temporary storage: under 5 GB for synthetic campaigns; 20 to 40 GB
  for the private ones (one store copy per slot, removed after each slot).
- Historical v0.2.2 arm: both arms use the pinned DuckDB 2.0.0 library
  ([procedure](tools/install_duckdb_pin.R)) through `R_LIBS`, because v0.2.2
  has no workaround for the DuckDB 2.0.1 fault. Qualification on the current
  DuckDB stays separate (campaigns D to K use the host library).

## 2. Unit times used

| Unit | Estimate | From |
| --- | --- | --- |
| Process start, library load, host probe per harness slot | 3 s | harness records |
| Install two arms for one window | 4 min | this work's installs |
| v0.2.2 cold run, four shapes | 12, 14, 27, 46 s | bench container medians |
| Release cold run, four shapes | 5, 5, 7, 14 s | same |
| 100 short books in one process | 62 s v0.2.2, 84 s release | same |
| 100 one-candidate sweeps | 32 s v0.2.2, 31 s release | same |
| One candidate at 100 x 756 | 0.43 s release, 2.07 s v0.2.2 | C3 probe |
| Cut 56 cells, whole process | 12.6 s sweep, 33.8 s walk | readiness run on the baseline |
| Verified-open protocol, 264 slots | 42 min | Cut 57 calibration |
| Full-history private run | about 20 s per candidate | Cut 43 run, 23 s |

## 3. Campaigns, with the arithmetic

Dispositions are the maintainer's of 2026-12-29.

| # | Campaign and disposition | Cells and repetitions | Processes | Elapsed | Window |
| --- | --- | --- | ---: | ---: | --- |
| A | Historical parity. Required, subject to the accepted-difference reconciliation. | dense lane, pin outcomes, private gate, economics of every timed cell | about 30 | 60 to 180 min | none |
| A/A | Calibration of the new protocol | F1 to F4 and S3, 8 pairs, one build on both arms: 5 x 8 x 2 | 80 | 5 x 8 x 2 x (8 + 3) s = 15 min, + 4 install = 19 min | timing |
| B | Matched v0.2.2. Required. | F1 to F4, S1 cold, S1 warm, S2, S3: 8 cells x 8 pairs x 2 arms | 128 | shapes 8 x 130 s = 17 min; S1 2 x 8 x 146 s = 39 min; S2 8 x 63 s = 8 min; S3 1 min; overhead 128 x 3 s = 6 min; install 4 min: **75 min** | timing |
| C | Short-book attribution. Investigative. | early and late books, fresh store, ledger, bytes per book, two builds | about 20 | 30 min | none for counts; timing for the clocked part |
| D | Synthetic grids. Required. | G1: 9 cells x 5 = 45, one repetition 859 s, five 72 min + 2 overhead = 74 min. Matched v0.2.2 at 100 candidates: 16 slots x 250 s / 2 = 33 min + 4. G2: 32 slots, 8 x 2 x 46 s = 12 min + 4. G4: 4 processes, 8 min | 97 | **135 min** | timing |
| E | Real-data grids. Required at 10 and 100; 1,000 bounded to five years, after calibration. | 10 candidates at 1, 2, 4 workers x 5: 15 processes, 33 min. 100 candidates x 2 repetitions: 6 processes, 120 min. 1,000 on five years x 1: 3 processes, about 106 min if cost is linear in sessions | 24 | **260 min** | timing, private data |
| F | Walk-forward. Required on integrated behaviour. | WF1 to WF4, WF7, WF8 | about 25 | 45 min | timing |
| G | Inspection and retrieval. Required on retained readers. | R1 to R7 | about 60 | 60 min | timing |
| H | Snapshot creation and verified opening. Required. | V1 264 slots 42 min + 4; V2 to V5 about 40 processes 30 min | 304 | **76 min** | timing, private data |
| I | H1 resource evidence. Required, per-attempt approval. | 12 processes | 12 | 45 min | memory |
| J | Worker envelope and transport. Required where applicable. | M3, M4, M7, M8 at 1, 2, 4 workers; staged against shared at 2 and 4 | about 40 | 110 min; eight workers, if admitted, + 40 | memory |
| K | Schur fold. Required. | handwritten rule, two builds: 2 cells x 8 x 2 = 32; composed rule on the retained build: 2 x 5 = 10 | 42 | 42 x 11 s = 8 min + 4 = **12 min** | timing |
| L | PMwR. Required record, no threshold. | four rows, in the bench repository | 24 | 15 to 40 min | bench container |

**Totals.** Processes: 30 + 80 + 128 + 20 + 97 + 24 + 25 + 60 + 304 + 12 +
40 + 42 = **862** in this repository (552 of them harness slots: 80 + 128 +
48 + 264 + 32), plus 24 in the bench. Each harness window installs its two
arms once; six windows, twelve installs, 24 minutes, already counted.

Exclusive machine time: 19 + 75 + 135 + 260 + 45 + 60 + 76 + 45 + 110 + 12 =
**837 minutes, 14.0 hours**, plus 30 for the clocked part of C and 40 if the
eight-worker arm runs. That is at the top of the 12 to 15 hour reservation.
What to drop first, in order: the second repetition of E at 100 candidates
(60 min), the eight-worker arm (40 min), the matched v0.2.2 grid cell
(37 min). Without them: 12.0 hours.

**Correction, 2026-12-29: the A/A and B rows above are too low.** They
used bench medians of one cold run per shape and about 11 s per A/A slot.
The revised protocol was exercised once per cell on both builds (untimed,
pinned DuckDB 2.0.0, shared host, Balanced plan): one slot of each of its
eight cells sums to 191 to 232 s on the release build and 318 to 344 s on
v0.2.2. The 100-book slot alone is 87 to 112 s on the release build.

| Row | Was | Is, from the exercise |
| --- | ---: | ---: |
| A/A | 19 min | 61 to 72 min |
| B | 75 min | 78 to 87 min |
| Sitting 1 | 196 min | 242 to 261 min |
| Exclusive total | 837 min, 14.0 h | 883 to 902 min, 14.7 to 15.0 h |

Upper estimates: a pinned High performance window should be faster. The
arithmetic is in the [run sheet](protocol_draft/aa_run_sheet.md). The drop
order above still applies; an A/A on the four 12 x 90 cells alone is 41 to
49 minutes.

## 4. Sittings

| Sitting | Content | Minutes | Needs |
| --- | --- | ---: | --- |
| 1 | A/A 19, B 75, K 12, D grids 74 + Cut 56 recheck 16 | **196** (3.3 h) | timing window; both correctness repairs integrated; DuckDB 2.0.0 for B |
| 2 | D matched cell 37 + profile 8, H 76, G 60 | **181** (3.0 h) | timing window; disposable private stores for H |
| 3 | F 45, I 45, J 110 | **200** (3.3 h); + 40 with eight workers | memory window; H1 registration and approval |
| 4 | E 260 | **260** (4.3 h) | timing window; private data; bounded-grid calibration done first |

Order inside a sitting: cheapest first, so an interruption loses the least.
Safe stopping points: between campaigns always; inside a harness window the
record keeps every executed and unrun slot and the attempt is invalid, on
record, and needs a disposition before a second attempt under its label;
untimed steps are idempotent; walk-forward cells use a fresh store per
repetition and are never retried on a store that holds the session.

Shared preparation: one sealed store per geometry per arm serves B, C, D and
G. One disposable private store per format serves A, E, H and I.

Before any sitting, with no window: runner ports, the protocol draft, the
economic-work check (a zero-fill arm on a trading workload fails the cell; a
deliberately inactive control is exempt), campaign A's rehearsal, and the
calibration of E on its 10-candidate cell.

## 5. Conditions and bounds

- **E at 1,000 candidates** uses five years of the representative private
  workload, stated as such in every record; never presented as full history.
  If the 10 and 100 candidate cells show five years is still disproportionate,
  return a smaller interval, universe or repetition design before running.
- **Shared-memory arm of J** uses the shared-memory package in an isolated
  private development library. Measurement only: no dependency, default,
  backend, support or threshold change.
- **Eight workers** only after two and four establish feasibility, and only
  with free memory and a margin established first, process and engine thread
  counts recorded, and default-thread behaviour kept apart from a
  deliberately bounded-thread run. Eight unconstrained instances would ask
  for about 192 threads on 24 processors. If no meaningful or safe comparison
  exists, record that and stop.
- **Rerun rules** are in the [matrix, section 5](measurement_matrix.md#5-reuse-and-invalidation).
  A record on the current baseline is preparation; the retained product gets
  the definitive record; the frozen build reruns only cells whose files changed.

## 6. Implementation sequence (unnumbered)

| Piece | Content | Can start | Needs |
| --- | --- | --- | --- |
| a. Runner ports | From the [readiness report](parity_readiness.md): a new protocol folder carrying the Cut 28 strategy bodies and work string without its pre-switch source pin; a refreshed result digest for the Cut 56 sweep cell; the private input registry re-sealed | now | nothing |
| b. Integrated protocol and A/A | One protocol folder, its sidecar for peak working set, the economic-work check | draft now; record in sitting 1 | a |
| c. Short-book profile | Campaign C beside the protocol, built from the C3 probe; transactions and checkpoints timed alone; interruption on both sides of each commit | now on the baseline | b |
| d. Parity | Dense lane repair, pin runner port, private worker port, accepted differences by cut | now for the ports | WS11b's adapter finding; M1 integration for the final list |
| e. Grid, walk-forward, read and snapshot records | Campaigns D, F, G, H | drafts now | M1 and WS11b integrated; both correctness repairs |
| f. Resource record | Campaigns I and J; the H1 registration | registration draft now | memory window; approval per attempt |
| g. Findings and dispositions | Each material miss with cause, impact and either a smallest change or a recorded decision to keep the code | after b to f | rule 16 |
| h. Frozen-build pass | Reruns under the invalidation rules, PMwR rows, the WS13 entry | after the freeze | Cut 64 landed; lake rebuilt once |

- **Before M1 and WS11b close:** a, the drafts of b to f, rehearsals on the
  current baseline. All labelled preparation.
- **Needs their integration and both correctness repairs:** the records of
  b to f.
- **Needs the freeze:** h.
- **WS13's:** certifying the candidate against the records, validating the
  PMwR record without running timings, the rehearsal.
