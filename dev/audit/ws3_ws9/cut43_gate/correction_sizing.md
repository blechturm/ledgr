# Sizing of the bounded LDG-3458 correction (history read)

Role: diagnostic record, WS3/WS9, 2026-12-30. It answers the sizing the
maintainer's decision 1 of 2026-12-30 asks for
(`dev/release/v0.3.0/maintainer_decisions_2026-12-30.md` on
`plan/release-v0.3.0`). No product file was changed and nothing here is a
gate result. Gate figures are arithmetic on the informational values of
the invalid window ([README.md](README.md)) and have no standing.

## Answer

The approved correction is not enough, and no rework of the per-pulse R
check that I can find is.

- Reuse across consecutive identical views, as approved, saves about
  0.005 to 0.03 s of a check that costs about 0.30 s (request one) and
  0.36 s (request other) per history read. The later-history gate would
  stay at about 1.19 to 1.20 against 1.05.
- With every further R-side idea added, the saving is 0.04 to 0.06 s.
  Later history about 1.18 to 1.19, first history about 1.12.
- With the two functions removed entirely, which is not on offer, later
  history would still read about 1.04 to 1.10. So 1.05 on later history
  is not reachable by making this check cheaper while it stays a
  per-pulse R check.

I recommend not implementing it: a review round and a full
requalification would buy under 2% of the read. What to do instead is the
maintainer's; the choices I see are at the end.

## Why reuse has so little to take

The gate's history read explains one instrument over every decision pulse
of the Sharadar run. Counts from one later read per request
(`sizing_counts.csv`):

| | request one | request other |
| --- | ---: | ---: |
| Pulses, each with a committed header | 6,229 | 7,213 |
| Axis the same as the pulse before | 5,777 | 6,631 |
| Member flags the same | 5,777 | 6,631 |
| Held flags the same | 1,939 | 2,360 |
| Position quantities the same | 0 | 252 |
| Whole view the same | 0 | 221 |
| Member lists digested in the read | 450 | 580 |
| Distinct committed header digests | 450 | 580 |

The axis holds about 500 instruments and about 10 are held. The strategy
trades almost every day. The held flags and the positions are the inputs
of the soundness check and of the held-after-members check, and they
change on most pulses. The member part does repeat, but the code already
works out the indexes, the axis shape and the digest once per run of
identical names (`R/availability-results.R:561-608` on the candidate).
Each distinct committed digest needs one computed digest to compare with,
and the read computes exactly that many.

## What the check costs, by part

The captured inputs of request one replayed through growing prefixes of
the built work, 15 repeats, median (`sizing_parts.R`, `sizing_parts.csv`):

| Step | Seconds | Per pulse |
| --- | ---: | ---: |
| Loop and result list only | 0.004 | 0.6 µs |
| Plus the comparison of the four name vectors | 0.034 | 5.4 µs |
| The built flags function | 0.136 | 21.8 µs |
| Built flags and built header check | 0.315 | 50.5 µs |

The header check is 0.18 s, of which the 450 digests are 0.085 s. The
rest is about thirty small vector operations per pulse on 500 to 645
elements, and the memory they allocate. No single part dominates.

## The variants, measured

`sizing_replay.R` captures the inputs the two functions get in one later
read, as the objects the read hands over, and replays them through the
built functions and through prototypes. Every variant returned the built
functions' axis, member and held flags on every pulse and raised no
refusal. Candidate build `ab5e0794` (the product of `1c07054f8`), Balanced
plan, 15 repeats, median seconds (`sizing_replay.csv`):

| Variant | request one | request other |
| --- | ---: | ---: |
| As built (two passes) | 0.291, 0.318 | 0.359, 0.358 |
| r: reuse across consecutive identical parts (the approved mechanism) | 0.286 | 0.343 |
| a: per-ID digest frames reused within the read | 0.310 | 0.340 |
| b: flag names taken from the axis when they are that same vector | 0.294 | 0.344 |
| c: held flags against positions as one sweep per run of pulses | 0.330 | 0.389 |
| r + a | 0.271 | 0.342 |
| r + a + b | 0.256 | 0.295 |
| r + a + b + c | 0.268 | 0.355 |
| The digests alone, as built | 0.085 | 0.110 |
| The digests alone, frames reused | 0.066 | 0.103 |

The two as-built passes of request one differ by 0.03 s, so each single
part is inside the noise. Together r + a + b save 0.04 to 0.06 s. The
sweep (c) is slower than what it replaces. The saving is the same on a
first and on a later read: the check sees the same inputs on both. Other
sessions were working on the machine during these runs; the medians are
of 15 repeats in one process.

## What stays outside the two functions

From the three-build comparison of [localization.md](localization.md)
(Balanced, fresh processes, later reads of request one): base 2.79 s,
integration 2.90 s, candidate 3.43 s. The candidate's added 0.53 to
0.64 s splits as follows.

| Part | Seconds | How known |
| --- | ---: | --- |
| The two per-pulse functions | 0.30 | Replay above |
| Hold statement of the trace (it now carries the proof) | +0.05 | Traced statement time, 0.25 to 0.30 s |
| Validation before the read transaction | 0.008 | Traced |
| Headers read | 0.003 | Traced |
| Begin and rollback of the read transaction | 0.002 | Traced |
| Rest, in R, not separated | 0.15 to 0.3 | Remainder; three-sample medians, about ±0.1 s |

The rest is the result lists the loop now builds, the two passes that
take them apart, the indexed reading of the checked flags afterwards and
garbage collection. I did not separate it further.

## Gate arithmetic (no standing)

Window values: later history 2.239 s base, 2.697 s candidate, ratio
1.205; first history 3.235 s and 3.665 s, ratio 1.133. Balanced seconds
are scaled by 0.80, the ratio of the base's later history under the two
plans.

| | Later history (1.05) | First history (1.05) |
| --- | ---: | ---: |
| Window, as built | 1.205 | 1.133 |
| r alone | 1.19 to 1.20 | 1.13 |
| r + a + b | 1.18 to 1.19 | 1.12 |
| Both functions absent (not on offer) | 1.04 to 1.10 | 1.02 to 1.06 |

The last row uses 0.29 to 0.45 s for the whole check: the replay at the
low end, yesterday's switched-off whole reads at the high end. The
remainder in the table above would put it higher, at about 1.08 to 1.12;
the two sources differ by their noise.

## Against what must be preserved

| Part | Membership proof | Every committed header | Invalidation | Transaction | Refusals | Reconstruction |
| --- | --- | --- | --- | --- | --- | --- |
| r | Same checks, results kept while the member flags and axis are identical objects or equal vectors | Each header's cells and digest still compared per pulse | The kept values live in the read's own environment and die with it | Untouched | Same condition, same pulse | Untouched |
| a | Same bytes hashed; the framing `<bytes>:<id>` is built once per ID and reused | Same | Same | Untouched | Same | Untouched |
| b | Same; when the names are another vector, the built path runs | Same | Same | Untouched | Same | Untouched |
| c | Same comparisons, after the loop | Same | Same | Untouched | A refusal would come after every view is built, so a later pulse's provider error could come first | Untouched |

For (a) the reader would build the digest input from kept per-ID frames.
The prototype keeps `ledgr_member_digest` as it is and compares its own
result with it on all 450 and 580 lists of the two reads: equal. In a
product change the helper in `R/diagnostic-codec.R` would be split into
framing and hashing so that writer and reader share one definition; the
pinned-digest test (`tests/testthat/test-persistence-fold-evidence.R:464`)
witnesses the bytes.

## Size, if it were built anyway

r + a + b: about 70 changed lines in `R/availability-results.R` and about
15 in `R/diagnostic-codec.R`. No test expectation changes. New witnesses:
a run of identical views followed by a changed held flag, a changed
member flag and a changed header digest, each refusing at its own pulse;
names that are not the axis vector taking the built path; frames equal to
the helper's on IDs with multi-byte characters. Review scope: the two
functions and the helper. About half a day to a pushed commit, then the
independent review and the full requalification.

## What a researcher sees

At this store size a history explanation took about 2.2 s before Cut 64
(3.2 s the first time in a session), takes about 2.7 s now (3.7 s), and
would take about 2.65 s (3.6 s) with all of the above built.

## Choices, all the maintainer's

1. Keep the check as it is and decide how the two 1.05 history gates read
   for a proof that did not exist when they were set. Not authorized
   today.
2. Build r + a + b for 0.04 to 0.06 s. It does not change the outcome of
   either gate.
3. Move the proof to where it is cheap: the statement that already
   proves the holds, compiled code, or a result carried across reads.
   Each is a design change; the third he excluded, compiled code needs
   his named decision, and I have priced none of them.

## If the cost is accepted: mechanics, numbers, afterwards

Answers to the release lead's three questions. Proposals here have no
standing.

**Where the limits live.** One vector,
`dev/bench/v0_2_3_cut43_diagnostic_records/timing/gates.R:36`; later
history is its sixth value and first history its eighth. The protocol
states the same numbers in its table (`protocol.md:126-133`) and says a
miss returns with no widened limit. The shared checker compares
`matrix.csv`, `thresholds.csv`, `workloads.R` and `protocol.md` byte for
byte with the copy in each record and refuses another protocol label. So
an edit in the protocol folder, or a new label, makes the existing A/A
calibration record unusable and costs a new calibration window of about
70 minutes. `gates.R` is not among the files the checker verifies.

- Changing nothing: run the window with the frozen script. Gates 5 and 7
  print MISS, the other six are judged as frozen, and the miss returns to
  the maintainer with the record, as the protocol says. His record states
  the limits he accepts.
- Changing two numbers at `gates.R:36`, authorized and dated: the script
  then prints PASS. The protocol's table would disagree with it, and the
  A/A screen, which is half the limit's margin (`gates.R:58`), would
  loosen for those gates unless kept apart.

**A/A spread of the two history ratios.** Two records of eight pairs:
this window's calibration, 1.000 and 0.988; Cut 43's original, 1.0155 and
1.0009. Largest deviation from one: later 0.016, first 0.012.

| Form | Later history | First history |
| --- | ---: | ---: |
| Informational ratio plus the spread | 1.22 | 1.15 |
| Plus twice the spread | 1.24 | 1.16 |
| Seconds on the candidate arm, plus the spread | 2.75 s | 3.75 s |
| Seconds, plus twice the spread | 2.80 s | 3.80 s |

One spread leaves about 1.5% above a value observed once, and the A/A
deviation is one draw of the same noise: a second window could miss such
a limit by noise alone. The two existing absolute gates sit a third to a
half above what was measured when they were set.

**The base afterwards.** The protocol names no base commit. Tied to
`a4813f38` are the A/A calibration record and the window driver's
arguments. A later cut's history gate against `a4813f38` would start 20%
up, so later cuts need the accepted Cut 64 commit as base: an installed
library of it, the schema 137 store as the base arm's registry row (both
arms then read one store) and a new A/A calibration record, about 70
minutes exclusive under the timing plan. The limits could then stay as
frozen, 1.05 included. The campaign plan names `a4813f38` only as context
(`campaign_minimum.md:186`), not as an arm.

## Files

- `sizing_replay.R`, `sizing_parts.R`: the two probes, with usage lines.
- `sizing_counts.csv`, `sizing_replay.csv`, `sizing_parts.csv`: their
  outputs as printed here.
- Raw outputs: `E:/ledgr-tmp/ws3-ws9-cut43-gate/sizing/`. The store and
  requests are those of `localize.R`:
  `E:/ledgr-tmp/ws3-ws9-cut43-gate/localize/candidate/`.
- An earlier whole-read probe in one process
  (`E:/ledgr-tmp/ws3-ws9-cut43-gate/localize/reuse_probe.csv`) spread by
  0.3 s between repeats and is not used here.
