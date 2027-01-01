# Short runs and Schur: where the extra time goes

Role: assessment asked for in the maintainer's sixty-third message
(2027-01-01). State of 2027-01-02, candidate `ebc9cb24`. No new timing was
taken. Inputs: the binding records of 2027-01-01, one untimed statement count
per build, an exploratory probe of 2026-12-28, and a read-only source trace
by Codex. I checked in the source, at `7539be45` (v0.2.2), `19c05266` and
`ebc9cb24`, every trace statement a conclusion rests on.

## Answer

1. Both differences are fixed work per committed run, outside the pulse loop.
   The fold is not slower on either comparison.
2. No binding record attributes time to a single cause. Measured are the two
   whole differences and the counts. The one record that splits time is an
   instrumented, exploratory probe on an earlier build. It and the counts
   point at the same thing: the number of append calls per run.
3. The two differences share a cause in part. What was added after `19c05266`
   (typed parameter storage above all) is in both. The diagnostic records
   were already in `19c05266` and belong to the short-run difference only.
4. History access inside the strategy shows no slowdown on the candidate.
   Nothing exists for 500 instruments.
5. No correctness, integrity or architectural defect was seen.

## 1. What is measured

| Comparison | The clock covers | Baseline to candidate | Per run |
| --- | --- | --- | --- |
| Short books against v0.2.2 (100 committed 12 x 90 books) | Construction, run, fills, equity, close | 38.72 to 64.18 s, 1.658 | 0.387 to 0.642 s, +0.255 s |
| Schur build: handwritten candidate against handwritten `19c05266` | Four `ledgr_run()` calls only | 2.884 to 3.256 s, 1.129; repeat 3.003 to 3.362 s, 1.120 | +0.093 s; +0.090 s |
| Schur helper: composed against handwritten, both candidate | The same | 1.060; repeat 1.000 | Not reproduced |
| Schur original: composed candidate against handwritten `19c05266` | The same | 1.197; repeat 1.120 | |
| Schur fold clock (seven sweep engine times), the same three | The fold only | 0.982, 1.012, 0.993; repeat 0.978, 0.993, 0.971 | No difference |

The short-book difference is the same early and late in the series and after
a fresh store. Construction, the witness run, result reads and close are
outside the Schur clock and inside the short-book clock. Derived from two
clocks, so approximate: a committed Schur run takes 0.72 s (`19c05266`) and
0.81 s (candidate), its fold about 0.31 s on both. More than half of that
run is outside the fold on both builds.

## 2. Counts for one committed short book, v0.2.2 to candidate

Counted once per build at the lowest SQL layer, untimed; books 2 to 100 are
identical.

| Part | Statements | Append calls (rows) | Added work |
| --- | --- | --- | --- |
| Experiment construction and validation | 12 to 12 | 0 to 0 | Two settings statements |
| Run registration and admission | 23 to 44 | 0 to 1 (2) | Source binding and proof, input preparation reads, the `run_features` record, two commits |
| Strategy provenance and engine fingerprint | 2 to 5 | 0 to 1 (1) | `run_provenance` as an append; it was one SQL insert |
| Typed parameter storage | 0 to 28 | 0 to 6 (195) | Three batches of owners and nodes |
| Feature preparation and certification | 0 to 5 | 0 | Reads; its stored record is in the registration row |
| Fold execution and publication | 18 to 31 | 3 (289) to 7 (599) | Anchors, implicit decisions, pulse headers, residual diagnostics, completion; strategy state gone |
| Diagnostic summary and coverage | 0 to 24 | 0 to 3 (3) | Written empty twice, then filled; trace validation |
| Results, reconstruction, close | 17 to 29 | 1 to 1 (109) | Six settings statements, seven more reads |
| **Whole book** | **72 to 178** | **4 to 19** | Commits 2 to 4; connections 10 to 10 |

When the appends arrived. The middle step is read from the source, not
counted; no count exists on `19c05266`.

- v0.2.2, counted: 4 (ledger, strategy state, equity, temporary fills).
- `19c05266`, inferred from its append call sites: 11. It already has the
  three summary writes and the five diagnostic and completion appends of the
  fold (Cut 43, lean core), and no strategy state.
- Candidate, counted: 19. After `19c05266`: six owner and node appends,
  `run_features` (Cut 53), and `run_provenance` as an append (Cut 55). Two of
  the three parameter batches come from Cut 54 (`b41c7aeea`: strategy with
  feature parameters; indicator definitions), the third from Cut 55
  (`2b5a36fd6`: config, metric context, versions, strategy identity).
  Earlier notes credited all three to Cut 54.
- Also after `19c05266`, without an append: one settings statement per
  connection (Cut 70) and the membership digest in publication (Cut 64).

## 3. Time: what existing evidence supports

- **Exploratory probe, 2026-12-28** (`dev/spikes/persisted_data_placement/probe_findings.md`):
  `4bbd890d` against v0.2.2, the same kind of book, shared host. Committed
  run 0.665 against 0.331 s. Inside one instrumented run: 18 appends 0.22 s
  (v0.2.2: 2, 0.02 s); diagnostic records and validation 0.11 s (none);
  marker reads 0.03 s; other reads equal. The wrappers add time and the
  buckets overlap (a diagnostic append is also an append): shares, not walls.
- **One append** costs 7 ms alone for 1 to 10,000 rows, and 13 to 18 ms
  inside ledgr under instrumentation, where the qualified table name adds two
  `DESCRIBE` queries. The cost does not follow rows.
- **Cut 54 close note** (`dev/identity/qualification.md`): fixed run 0.84 to
  0.92 s, three pairs under load. Weak, but the size of the Schur difference.
- **Arithmetic, not measurement:** 15 added appends at 7 to 13 ms are 0.10
  to 0.20 s of the 0.255 s. The 8 appends added after `19c05266` are 0.06 to
  0.10 s, against 0.09 s per Schur run.

| Contributor | In which difference | Strength of evidence |
| --- | --- | --- |
| Number of append calls; each pays a route cost whatever its rows | Both | Strongest lead: counts, probe, per-call cost. Not timed on the candidate |
| Typed parameter storage: 6 of the 8 appends added after `19c05266` | Both | Counts, source, Cut 54 note. Plausibly most of the Schur build difference |
| Diagnostic records and validation | Short books only | Counts; 0.11 s instrumented in the probe |
| Registration and admission reads, +21 statements | Short books; share after `19c05266` unknown | Counts only; marker reads were small in the probe |
| Results and close, +12 statements | Short books only | Counts only |
| Helper composition and strategy identity | Schur helper comparison | Not a confirmed cost: 1.060, then 1.000. Per run the source checks the seal and writes source text, hash, capture method and identity evidence; it does not compose, parse or compile again |

## 4. Shared cause

Partly. Both pay for every append call a run makes, and both contain the
eight appends added after `19c05266`. On the arithmetic above those alone
can explain the Schur build difference. The short-book difference also
contains what arrived between v0.2.2 and `19c05266` (diagnostic records,
seven more appends) and the parts outside the Schur clock. How the 0.255 s
divides between the two periods is not measured.

## 5. History access inside the strategy

- **Candidate, binding:** every pulse of the Schur fold reads a feature
  history matrix (4 instruments, lookback 10, 252 pulses, so repeated
  access). Fold clock against `19c05266`: 0.982 and 0.978. No slowdown.
- **Candidate, source:** the read from the pulse context to the matrix is
  unchanged since `19c05266`; the 72 changed lines of `R/history-frame.R`
  are the frame consistency check, printing and documentation. The file
  sends no SQL.
- **Historical (Cut 52 builds):** in the profile of the Schur decision path,
  history matrix access took 110 and 97 of 409 and 401 samples, over half of
  the strategy's own, on both arms alike.
- **No record:** 500 instruments by 252 periods; price against feature
  history; first against repeated access. From the source only: the first
  access pays preparation and later calls reuse it; the slice grows with
  instruments times the returned window; each call converts the whole
  prepared time axis before indexing it (`R/history-frame.R` lines 29, 270,
  395), so a fixed lookback is not proven independent of the axis length.

## 6. Opportunities for v0.3.1, ranked

Candidates only: none is proven removable and none has a measured saving.
Each must keep the owner's transaction, recovery and the stored evidence.

1. **Fewer append calls per committed run.** One parameter batch in place of
   three saves four appends; all three are already in one transaction.
2. **A cheaper route inside the one append helper**, for example without the
   two `DESCRIBE` queries. On a toy table 3 ms against 7 ms; no net saving
   shown yet for a durable publication.
3. **The second empty summary and coverage write on a fresh attempt.** It
   repeats the registration write. A replaced attempt needs it; for a fresh
   one the source gives no separate reason.
4. **Engine fingerprint once per session.** All three builds deparse and
   hash the helper list on every run. An absolute cost, not a difference.
5. **Repeated marker, settings and axis reads inside one held operation**,
   and five connection scopes per book. Small by the probe.
6. **The time axis conversion per history read**, if a long-axis workload
   shows it.

The audit README's table "Findings that could lead to a change" already
carries items 1, 2 and 5. Horizon entries are the release coordinator's to
consolidate.

## 7. Remainder

In the strict sense the whole of both differences is unexplained: no time is
attached to any part on the candidate. Missing are a statement count and a
short-book time on `19c05266`, a clock per lifecycle part on any build, and
any history record at 500 instruments. Earlier per-call costs are not walls:
15 appends at the instrumented 13 to 18 ms would be the whole short-book
difference and leave nothing for the other 91 added statements.

Records: `E:/ledgr-tmp/night-prep/campaign-2027-01-01/morning-checks`,
`.../repeat-window-a/checks`, `.../short-counts`; source trace
`E:/ledgr-tmp/runner-until/lifecycle-map/out.md`; Cut 52 profile
`dev/bench/v0_2_3_cut52_helpers/README.md`, "Schur decision path".
