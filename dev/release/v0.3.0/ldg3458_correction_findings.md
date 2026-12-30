# LDG-3458 history-read correction: the approved mechanism is insufficient

Role: record. Release lead, 2026-12-30, 09:46. Returned to the maintainer
under his decision 1 of this morning ("If the bounded correction proves
insufficient or requires a wider design change, return the findings to
me"). Nothing was implemented. No product file changed. Gate figures here
are arithmetic on the informational values of the invalid window and have
no standing.

Sources: WS3/WS9's note `dev/audit/ws3_ws9/cut43_gate/correction_sizing.md`
at audit `3a7233fff`, with its scripts and outputs; its answers on the gate
mechanics, added to that note at audit `c305a6485`; the release
lead's own rerun and reading, below.

## Finding

Reuse across consecutive identical views saves about 0.01 s of a check that
costs 0.31 to 0.40 s per history read. Every further idea for the per-pulse
R check, taken together, saves 0.04 to 0.09 s. The later-history gate needs
about 0.35 s back (gap 0.458 s, 0.112 s allowed). So neither the approved
correction nor a wider rework of this check brings either history gate
inside 1.05.

Why: the parts that repeat are already reused. Indexes, axis shape and
digest are worked out once per run of identical names since round 2
(`R/availability-results.R:561-608` on the candidate). What is left changes
on most pulses, because the strategy trades almost daily:

| | Request one | Request other |
| --- | ---: | ---: |
| Pulses | 6,229 | 7,213 |
| Axis same as the pulse before | 5,777 | 6,631 |
| Held flags same | 1,939 | 2,360 |
| Position quantities same | 0 | 252 |
| Member lists digested | 450 | 580 |
| Distinct committed header digests | 450 | 580 |

The check is about thirty small vector operations per pulse on about 500
elements, plus one digest per distinct committed header. No part dominates.

## The release lead's check

- **Rerun.** `sizing_replay.R` with WS3/WS9's arguments into a fresh
  folder, one R process, Balanced plan, 15 repeats, other sessions working.
  The counts above reproduce exactly. Median seconds, request one / other:

  | Variant | WS3/WS9 | Rerun |
  | --- | ---: | ---: |
  | As built (two passes) | 0.291, 0.318 / 0.359, 0.358 | 0.313, 0.313 / 0.373, 0.404 |
  | r: the approved reuse | 0.286 / 0.343 | 0.303 / 0.363 |
  | r + a + b: every R-side idea that helps | 0.256 / 0.295 | 0.269 / 0.288 |

  Every variant returned the built functions' axis, member and held flags
  on every pulse in both runs. The single parts are inside the noise in
  both runs; the order of magnitude is the same.
- **Reading.** The replay captures the inputs of the two functions from a
  real read and times the loop alone. Its prototypes mirror the built
  functions line for line except for the reuse they add. "As built" calls
  the installed functions.
- **Gate mechanics.** The ten limits are one vector at
  `dev/bench/v0_2_3_cut43_diagnostic_records/timing/gates.R:36`. The
  protocol's table repeats them (`protocol.md:126-133`) and says a miss
  returns "no retry, widened limit, selected subset or waiver"
  (`protocol.md:135-137`). The A/A screen of a ratio gate is half the
  limit's margin (`gates.R:58`). All read on the candidate.
- **Not checked:** the split of the cost outside the two functions (about
  0.1 to 0.3 s, three-sample medians), and the statement that 1.05 on later
  history is unreachable even with the check absent (1.04 to 1.10). Both
  are WS3/WS9's and carry its stated uncertainty.

## The release lead's error

Decision 1 of the morning checkpoint recommended "per-pulse work to work
per run of identical views". That mechanism was already in the code, and
no count of how often views repeat stood behind the recommendation. The
maintainer approved a correction that had not been sized.

## What a researcher sees

At this store size (25 years of daily pulses, about 500 instruments) a
history explanation took about 2.2 s before Cut 64 and 3.2 s the first time
in a session. It takes about 2.7 s and 3.7 s now. With everything above
built it would take about 2.65 s and 3.6 s.

## Choices (all the maintainer's)

1. **No product change. Accept the cost as the price of the proof.** The
   candidate stays `1c07054f8`, already reviewed and qualified (q11). The
   gate session runs on it with the frozen protocol and the frozen gate
   script. Gates 5 and 7 will print MISS and return to him with the record,
   as the protocol says. His decision states beforehand the two values he
   accepts for a proof that did not exist when the gates were set. No file
   in the protocol folder or the gate script changes, and the A/A
   calibration record stays valid.
   - Proposed values, without standing: the window's informational ratio
     plus twice the largest A/A deviation of two records (later 0.016,
     first 0.012): **later history 1.24, first history 1.16**. In seconds
     on the candidate arm: 2.80 s and 3.80 s. With once the deviation
     (1.22 and 1.15) a second window could miss by noise alone.
   - Afterwards the accepted Cut 64 commit becomes the base arm for later
     cuts. Both arms then read the schema 137 store, and the 1.05 limits
     apply again unchanged. That needs one new A/A calibration record,
     about 70 minutes exclusive, with his go-ahead like any window. It can
     sit in the first campaign night.
2. **Build the R-side rework anyway** (about 85 lines in two files, half a
   day, an independent review, a full requalification) for 0.04 to 0.09 s.
   It changes the outcome of neither gate, so choice 1's question remains.
3. **Move the proof to where it is cheap:** into the statement that already
   proves the holds, into compiled code, or carried across reads. Each is a
   design change to the proof boundary. He excluded the third this morning;
   compiled code needs his named decision; none is priced. Under the RFC
   rule this would be a Type 2 question, measured in days.

## Recommendation

Choice 1, with the first variant of choice 3 (the proof inside the hold
statement) recorded as a candidate for the performance work after the
release, without commitment.

- The check is the correction of review finding 1 (the view proved one
  thing and published another). It is correctness, and it stays whole.
- The cost is half a second on a read of 25 years of history.
- No new code enters a proof path days before freeze.
- It is the shortest path: no correction, no review round, no q12. The
  gate session can run today on the qualified candidate.

## What this needs from the maintainer

His morning authorization for the preliminary exercise and the window was
"following the correction in decision 1, independent review and successful
requalification". With no correction, both wait for his word. Under choice
1 he would decide three things:

1. the cost is accepted and no correction is built;
2. the two values he accepts for gates 5 and 7 in the coming record, and
   that every other gate, the A/A screens, the host controls and the
   no-retry rule stay as frozen;
3. the preliminary exercise and the one window may run on `1c07054f8`.
