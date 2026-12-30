# Where the history and decision reads of the Cut 64 candidate lose time

Role: diagnostic note, WS3/WS9, 2026-12-30, after the gate window. Asked
for by the release lead as a machine-queue decision. It has no standing as
gate evidence, repeats no registered protocol and changes no product code.

**Answer.** The cost arrives with Cut 64, in the LDG-3458 read paths, not
before it and not in the format step. A decision read now runs the
hold-generating statement with its proof where the base read stored rows
only (about 0.24 s of the 0.29 s measured here). A history read pays an R
check of every decision pulse's view against its committed header (about
0.4 s of the 0.5 to 0.6 s measured here). Neither is spared by the warm
validation proof.

**Which gates this concerns.** The two gates outside their limits are the
history ratio gates, so the gate question is the R check of section 3. The
decision read's statement of section 2 is gated by absolute limits, which
it stays inside (0.87 s against 1.00 s, 1.58 s against 2.00 s).

## Why the two checks are there

- **Decision read.** The stored-row answer was removed because the accepted
  design asks for the proof on that read too: "A point verifies the
  complete prefix at the requested header, including a point served from
  stored decision rows" (synthesis, MA3, confirmed by the maintainer on
  2026-12-29). The WS132 handoff disclosed the cost as about 0.2 s and
  expected both decision limits to hold ("The point read: where the 0.2 s
  goes"). Restoring the stored-row answer is open only if MA3 changes.
- **History read.** The per-pulse R check answers review round 1,
  finding 1: the R view is proved on the axis and flags it publishes, not
  on an intermediate list (witness f: a reversed axis, a cleared member
  flag, a dropped held nonmember each refuse). Round 2 added the checks of
  the flags themselves. The WS132 handoff measured the history read
  against the Cut 69 build once, before round 1 (preparation: later 1.06,
  first 1.10) and said "The two 1.05 history gates are at risk". After
  rounds 1 and 2 enlarged the R check I compared WS132 builds with each
  other only, not with a build before WS132. That omission is mine.

## How it was measured

- Three installed builds: base `a4813f38` (product equal to `b5f06b03`,
  schema 136 store), integration tip `c9ee62fb` (schema 136 store, every
  cut integrated since the base, without Cut 64), candidate `ab5e0794`
  (schema 137 store).
- The unscheduled long-window run of the Cut 43 protocol and its frozen
  requests, made once per build. Each reader is a fresh process that opens
  the stored run and asks the cell's requests in the cell's order
  (`localize.R`, `localize_driver.R`).
- Three plain reader processes per build and kind, interleaved across
  builds; then one traced reader per build and kind: every DBI call with
  its time and sending function, every validation call with its call
  chain, and a sampling profile of further later reads.
- One process on the candidate with parts of the R check switched off in
  the loaded namespace (`localize_switch.R`).
- **Balanced plan, as found.** The plan change was authorized for the gate
  window only. Times here are about a quarter longer than in the window;
  differences between builds are what this note reads. Machine otherwise
  idle. DuckDB 2.0.1, debug off. Aggregates only.

## 1. The cost arrives with Cut 64

Medians over three reader processes, seconds:

| Read | Base | Integration tip | Candidate | Candidate less integration |
| --- | ---: | ---: | ---: | ---: |
| Later history | 2.79 | 2.90 | 3.43 | +0.53 |
| First history (run open and first read) | 4.28 | 4.24 | 4.73 | +0.50 |
| Later decision | 0.81 | 0.78 | 1.10 | +0.32 |
| First decision | 1.91 | 1.87 | 2.18 | +0.31 |

The integration tip is not distinguishable from the base: its later history
medians (2.74 to 2.92 s) overlap the base's (2.66 to 2.85 s) and its
decision reads are slightly faster. No narrowing among the integrated cuts
was needed. The gate window's own figures for the same differences against the
base, under the High performance plan: later history +0.46 s, first history
+0.43 s, later decision +0.19 s, first decision +0.19 s.

Within Cut 64 the format step is not implicated: full-table reads,
snapshot open, run open and validation time are unchanged in the window.

## 2. Decision read: one statement

Time inside DBI calls of a later decision read, by the stage that sent
them (median of six later reads, traced reader):

| Stage | Base | Integration tip | Candidate |
| --- | ---: | ---: | ---: |
| Reading the trace (`ledgr_backtest_diagnostics_filtered`) | 0.018 s, 5 calls | 0.016 s, 5 calls | 0.260 s, 13 calls |
| of which the largest statement | 0.011 s | 0.010 s | 0.228 s |
| Everything else | 0.35 s | 0.36 s | 0.39 s |

- On the base a decision read whose decision row is stored reads the stored
  rows: one statement of about 1,700 characters, 0.01 s.
- On the candidate the same read sends one statement of about 12,300
  characters, sent by `ledgr_diagnostic_query` under
  `ledgr_diagnostic_decode`. It resolves the pulse's membership from the
  snapshot's membership facts, generates the holds of the pulse and
  compares the header's member digest (the relations `mspans`, `hx`,
  `extras`, `holds`, `unproved`). It takes 0.17 to 0.23 s here.
- The other eight calls are small: the read transaction (`BEGIN`, two
  transaction id reads, `ROLLBACK`), the run axis read and the registered
  axis. Together about 0.02 s.
- **Fixed per read.** One pulse is read; the statement's cost does not
  depend on the instrument or the pulse. The parts probe of round 1
  (`dev/audit/ws132/point_parts_round1.csv` on the fix branch, a
  preparation figure) put about two thirds of it in the membership
  resolution, which the hold generation and the proof both need.

## 3. History read: an R check per decision pulse

- **The statements are not the cost.** Both builds already send the
  hold-generating statement over the whole axis for a history. With the
  proof added it takes 0.28 s against 0.22 s; the read's DBI time is 0.65
  to 0.69 s on the candidate against 0.62 to 0.67 s on the base.
- **The R side is.** `ledgr_backtest_availability_declared` now checks each
  decision pulse's projected view against its committed header:
  `ledgr_availability_view_flags` (the flags on the unfiltered axis and
  their agreement with the positions) and `ledgr_availability_require_view`
  (member count, order, uniqueness, cells, and the member digest through
  `ledgr_member_digest` whenever the member list changes).
- Switched off in one process, medians of five later reads:

| Arrangement | First instrument | Other instrument |
| --- | ---: | ---: |
| As built (two rounds) | 3.44 s, 3.30 s | 3.77 s, 3.65 s |
| Header comparison off | 3.02 s | 3.54 s |
| Header comparison and flag soundness off | 2.99 s | 3.26 s |

  Both parts together cost about 0.38 s and 0.45 s. The split between the
  two parts is inside this sample's noise of about 0.1 s. These are reads
  repeated in one process; they are not comparable with the fresh-process
  medians of section 1, so the last row gives no ratio against the base.
- The profile agrees: per later read, `ledgr_availability_require_view`
  about 0.18 s (of which `ledgr_member_digest` 0.10 s) and
  `ledgr_availability_view_flags` about 0.16 s.
- **Grows with the decision pulses.** The check runs once per decision
  pulse of the instrument, over the whole axis of that pulse: 6,229 and
  7,213 pulses here, about 60 microseconds each.
- **Not separated:** about 0.1 s of the difference to the integration tip.
  Candidates are the per-pulse list the loop now builds, the two further
  passes over the pulses and the 0.05 s of the statement.

## 4. The smaller questions

- **Validation calls, 4 to 5.** The fifth is the validation
  `ledgr_diagnostic_consistent_read` makes before it opens the read
  transaction. In the first read it is the one complete validation (0.59 s
  here); the four decodes inside the transaction then reuse the proof at
  about 0.01 s each. On the base the first decode carried the complete
  validation. The extra call costs about 0.01 s per read.
- **`other_s`, +0.25 s in the window.** It is the same R check on the other
  instrument's history. Why its increase is smaller than the first
  instrument's (+0.46 s) is not resolved: switched off, the check costs
  about the same for both, and here the two increases were +0.48 s and
  +0.64 s.
- **Cold and warm.** There is no cold share. The first read and the later
  reads carry the same increase (history +0.43 and +0.46 s, decision +0.19
  and +0.19 s in the window). The warm validation proof spares only the
  whole-trace validation, which did not change (0.39 s on both builds).
  The statement's proof and the R check are recomputed on every read by
  construction: the statement proves the holds it generates in its own
  snapshot, and the R check's memory lives for one call.

## 5. What a repair would have to touch

No repair is written. Both costs sit in proof paths that three review
rounds and the close review just passed, so any change needs its own
review and witnesses.

- **Decision read:** the decoder's statement for one pulse
  (`R/diagnostic-decoder.R`). Either its membership resolution is narrowed
  to what one pulse needs, or a decision whose row is stored is again
  answered without generating holds. The second undoes a choice of
  LDG-3458 and needs its argument examined first.
- **History read:** `ledgr_availability_view_flags` and
  `ledgr_availability_require_view` (`R/availability-results.R`). Their
  work per pulse would have to become work per run of identical views, as
  the indexes and the digest already are, or be carried across reads.
- A threshold or protocol reading is the alternative to a repair. That is
  the maintainer's.

## Limits

- Balanced plan, three processes per cell, one traced reader per build. The
  build differences are several times the spread; the split inside the
  history read is approximate.
- The sampler recorded about a third of the wall time. Its shares are
  scaled to the plain read times (`localize_profile_diff.R`).
- The statement parts of the decision read come from a round 1 build, not
  the candidate.

## Files

`localize.R`, `localize_driver.R`, `localize_switch.R`, `localize_summary.R`,
`localize_stages.R` and `localize_profile_diff.R` are the scripts.
`localize_reads.csv` holds every reader process, `localize_stages.csv` and
`localize_statements.csv` the traced DBI time by stage and by statement
class, `localize_split.csv` each traced read's DBI and R share,
`localize_validation.csv` the validation calls with their call chains,
`localize_profile.csv` the profiles and `localize_switch.csv` the
switch-off run. A statement is named by the relations it reads, its length
and its sender; statement texts stay local.
