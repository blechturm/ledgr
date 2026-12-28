# WS3 and WS9: campaign proposal and implementation sequence

Role: preparation record, 2026-12-28. A proposal for maintainer review. It
launches nothing, registers no protocol and reserves no identifier. Cell
names refer to the [measurement matrix](measurement_matrix.md); obligation
numbers to the [register](obligations.md).

**Every duration below is an estimate.** Each names the record it was scaled
from. None was measured for this purpose. Expect a factor of two either way
on the synthetic campaigns and more on real data, where no current timing of
the retained build exists.

## 1. Host and windows

- Host: i9-12900K, 24 logical processors, 63.7 GiB memory. At the time of
  writing 28.1 GiB were available with three agents active, and the power
  plan was Balanced. The shared runner refuses under Balanced.
- A **timing window** needs: High performance plan, affinity `0xFFFF`
  inherited from the launching shell, no other R session, Balanced restored
  afterwards. Background activity is recorded and does not invalidate.
- A **memory window** (H1, worker envelope) needs the same and the other
  agents' large runs stopped, because the job counter is job-wide but free
  memory is not.
- An **untimed window** (parity, counts, qualification) needs nothing but
  serial execution and disk.
- Temporary files and stores go to `E:` (1.2 TB free; `C:` has 107 GB). A
  full suite writes about 2.5 GB of temp; the real-data gates copy a store
  per slot.

One request covers all timing and memory windows: about nine hours of
uncontended machine across three sittings (section 3), coordinated with M1
and WS11b. Untimed work needs no window.

## 2. Campaigns

| # | Campaign | Cells | Processes | Elapsed (estimate) | Peak memory (estimate) | Scaled from |
| --- | --- | --- | ---: | --- | --- | --- |
| A | Parity, untimed: dense lane, pin outcomes, private real-data gate, matched economics of every timed cell | P1 to P5 | about 30 | 1 to 3 h once the runners work | 1.5 to 5.5 GiB on the largest private run | Cut 43 run peaks (1,405 MiB after the redesign, 5,532 before); W1 build 70 s (WS11b, preliminary) |
| B | Matched v0.2.2 timing, shared harness: four shapes; S1 cold and warm; S2; S3 | F1 to F4, S1 to S3: 8 cells | 128 at 8 pairs | 75 to 100 min | under 1 GiB | Bench medians per process: v0.2.2 warm 10, 12, 22, 45 s and 62 s for N100; release 3, 2.5, 3.5, 11 s and 83 s |
| C | Short-book attribution, release build and v0.2.2: early and late books, fresh store in a warm process, operation ledger, bytes per book | S4 to S7 | about 20 | 30 min | under 1 GiB | C3 probe: about 1.1 s per book with reads |
| D | Grids, descriptive, synthetic: 10, 100, 1,000 candidates at 1, 2, 4 workers, five repetitions; one matched v0.2.2 cell; Cut 56 recheck; phase profile | G1, G2, G4 | 45 + 16 + 16 + 4 | 75 min + 35 min + 10 min + 15 min | 2 to 4 GiB at four workers (unmeasured) | C3 probe: 0.43 s per candidate at 100 x 756; v0.2.2 2.07 s |
| E | Grids, real data | G3 | 15 at 10 and 100 candidates | 1 to 3 h; **1,000 candidates on full history is about 4 to 6 h per repetition at one worker** | 5 to 10 GiB at four workers | A scheduled full-history run takes about 23 s (Cut 43); a verified process floors near 1.1 GiB |
| F | Walk-forward: fresh studies, carry against independent, inspection of an existing study, feature-cell counts | WF1 to WF4, WF7 | about 25 | 45 min synthetic; private `w4_wf` unknown | under 2 GiB synthetic | Cut 56 walk cell |
| G | Reads and inspection, cold and repeated | R1 to R7 | about 60 | 60 min | up to 1.5 GiB on the million-row trace | Cut 55 replay: full trace 0.8 to 1.0 s, by-ID pair 0.8 s |
| H | Snapshot create and verified open against the pre-cut baseline | V1 to V5 | 264 for V1 | 45 min for V1, 30 min for the rest | 0.6 to 1.4 GiB | Cut 57 calibration: 264 slots in 42 min |
| I | H1 resource record | M1, M2 | 12 | 45 min | job commit about 4.4 GiB at two workers | Staged object 499,764,776 bytes at 11.38% of job commit |
| J | Worker envelope and transport: start-up, replication, dispatch; payload bytes; reader peak; job size if material; shared against staged at 2, 4, 8 workers | M3 to M8 | about 40 | 2 to 3 h | 8 to 10 GiB at four workers, 16 to 20 GiB at eight | 1.1 GiB floor per verified process plus a 0.5 GB staged copy each |
| K | Schur fold, three comparisons | M9 | 48 at 8 pairs | 30 min | under 1 GiB | Cut 52 cells |
| L | PMwR rows, in the bench repository | four rows | 24 for ledgr rows | 15 min if peer timings are reusable, 40 min if the image changes | under 1 GiB | Bench `timing-3`: 65 blocks in 402 min for all peers |

Total: roughly 430 processes on synthetic inputs and 9 to 14 hours of
elapsed time, of which about nine hours need a timing or memory window.

Three items need a maintainer choice before they can be sized:

1. **E at 1,000 candidates.** A full-history grid of 1,000 is a day of
   machine for five repetitions. A window or universe bound, or a single
   repetition, would keep it under three hours.
2. **J at eight workers.** Eight processes at 24 DuckDB threads each ask for
   192 threads on 24 logical processors, and 16 to 20 GiB. It fits the host
   only in a memory window. "Where the workload and host permit a meaningful
   comparison" may mean it does not.
3. **J shared-memory arm.** It needs the shared-memory package in a
   dedicated library. No dependency is authorized; say whether a private dev
   library counts.

## 3. Order

Run parity before clocks, cheap before expensive, synthetic before private.

| Step | What | Window | Depends on | Safe stopping point |
| --- | --- | --- | --- | --- |
| 1 | Probe each existing runner on the current baseline, untimed: Cut 28, 52, 56 and 57 workloads; dense check; pin candidate runner; private worker | none | nothing | after each runner |
| 2 | A/A record of the new protocol on the baseline | timing, 20 min | step 1 | - |
| 3 | C, then the operation ledger with M1's internals counted | none | step 1 | after each build |
| 4 | Campaign A on the baseline, as a rehearsal of the difference list | none | row 1 disposition; adapter finding from WS11b | per workload |
| 5 | **Sitting 1** (about 3 h): B, K, D synthetic | timing | step 2; M1 and WS11b integrated | between campaigns; the harness keeps every slot that ran |
| 6 | **Sitting 2** (about 3 h): H, G, F synthetic | timing | disposable W1 for the private cells | between campaigns |
| 7 | **Sitting 3** (about 3 h): I, J | memory | H1 registration and decision | between trials; an interrupted H1 attempt stays on record as invalid |
| 8 | E and the private parts of F | timing | choice 1 above | per grid size |
| 9 | Frozen build: rerun only the cells whose files changed since the retained build; L; lake rebuild once | timing | freeze | - |

Shared preparation: one sealed store per geometry per arm serves B, C, D and
G. One disposable W1 per format serves A, E, H and I. One installed pair of
libraries serves every untimed step; the harness reinstalls per window on
its own.

Interruption: the harness writes every executed and unrun slot, so a stopped
window is an invalid attempt that remains on record and needs a disposition
before a second attempt under the same label. Untimed steps are idempotent.
Walk-forward cells use a fresh store per repetition; never retry on a store
that already holds the session.

## 4. Necessary, conditional, optional

| Class | Items |
| --- | --- |
| Necessary for the release record | A (as disposed), B, D, F fresh studies, G on the retained readers, H, I, K, L; E at 10 and 100 |
| Conditional | J job-size comparison (only if dispatch is material); J shared-memory arm (trigger already fired, form to be decided); V4 driver; E at 1,000; H110 |
| Investigation, reported without a gate | C, G4, WF7, R7, M7, M8, V5 |
| Optional | F5 control; more repetitions of anything under 30 ms |

## 5. Proposed implementation sequence (unnumbered)

Smallest sensible pieces. Each is evidence and scripts only unless it says
otherwise. None is registered.

| Piece | Content | Can start | Needs |
| --- | --- | --- | --- |
| a. Runner probes | Step 1 above; a short table of which existing workloads still run, with the smallest port for each | now | nothing |
| b. Dispositions | Row 1 (dense oracle), the short-run comparison environment, the peer-text disagreement, the session-input wording | now | the maintainer |
| c. Integrated protocol | One new protocol folder under `dev/bench/timing/protocols/` for campaign B, with the Cut 28 strategy bodies and work string and a zero-fill refusal; its sidecar for peak working set; an A/A record | now for the draft; the record needs a timing window | a |
| d. Short-book profile | Campaign C: companion scripts beside the protocol, built from the C3 probe; early and late books, fresh store, bytes per book; interruption checks on both sides of each commit for the two M1 targets | now on the baseline, repeated on the retained build | c |
| e. Parity ports | Dense lane repair, pin runner port, private worker port, accepted-differences file per cut since Cut 28 | after b | WS11b's adapter finding; M1 integration for the final list |
| f. Grid and walk-forward records | Campaigns D and F as descriptive five-process records with a phase-profile companion | protocol draft now; records after M1 and WS11b integrate | c; Cuts 61 and 62 for WF5, WF6, WF8 |
| g. Read and snapshot records | Campaigns G and H | G after WS11b's reader dispositions; H after a disposable W1 exists | WS11b |
| h. Resource record | Campaigns I and J: an H1 registration for the retained build; the worker-envelope cells; the feasibility comparison in the form the maintainer chooses | registration draft now | a memory window; maintainer decision per H1 attempt |
| i. Findings and dispositions | One review record: each material miss with cause, user impact and either a proposed smallest change or a recorded decision to keep the code | after c to h | rule 16 |
| j. Frozen-build pass | Step 9; PMwR rows; the WS13 entry (owner, invalidation set, rerun or justified reuse) | after the freeze | Cut 64 landed; lake rebuilt |

By dependency:

- **Before M1 and WS11b close:** a, b, the drafts of c, d, f and h, and
  rehearsals on the current baseline. All labelled baseline, none
  authoritative.
- **Needs their integration:** the records of c to h. Cuts 61 and 62 change
  walk-forward retry, reopen and admission paths; WS11b may change readers.
- **Needs the product freeze:** j. Cut 64 changes the stored format, so every
  persisted measurement before it is preparation.
- **Belongs to WS13:** certifying the candidate against the records,
  validating the PMwR record without running timings, the release rehearsal.
  This work hands WS13 the records and their invalidation sets.
