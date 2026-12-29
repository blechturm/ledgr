# Cut 69 (WS131, LDG-3456): close evidence

Role: record. From the WS3/WS9 agent, 2026-12-29. The evidence run the
release coordinator booked after the round 3 re-check, in one slot, serial.
The handoff on `fix/ws131-membership-ties` (`dev/audit/ws131/handoff.md`)
summarises it.

Builds, both installed from a git archive, DuckDB 2.0.1:

| Name | Commit | What it is |
| --- | --- | --- |
| before | `b5f06b03` | The integration build, same package source as the cut's base `a4813f38` |
| after | `40343f75` | The cut after the third correction round. Product code as at `1aef1e81` |

Host: Windows, Balanced power plan, no pinning, one R process at a time.
The only other R on the machine was light topic runs of another
workstream. Every step ran through `tools/guarded_run.R` with its temporary
files in `<temp>/cut69-evidence`, a directory on the data drive, not the
system drive.

## 1. Installed green control

`dev/spikes/membership_axis/observations/axis_40343f75.csv`, from
`dev/spikes/membership_axis/probe.R`. Nine fixtures under C (which ranks
`Set_B` before `set_a`) and `English_United States.utf8` (which ranks them
the other way).

| Path | Six disagreements | Equivalent sets, two partials, later-known control |
| --- | --- | --- |
| Facts constructed | Refused with `ledgr_fact_membership_tie_conflict` under both collations | Admitted under both |
| Resolved members, supporting evidence | not reached | Same members under both. The evidence text equals the text built from the declared rows, character for character |
| Strategy was given | not reached | Same instruments on all 14 pulses under both. Trading run: 28 calls against 28 retained decisions (14 against 14 for the control); time, instrument, price and target each equal row by row |
| Fills | not reached | Same instruments under both |
| Sweep and walk-forward | not reached | Serial and two-worker sweeps `DONE` with the same equity; walk-forward test fills name the same instruments; equal under both |

How the calls are compared: the strategy prints the time and the
instruments of each call, which are text, and appends its closes and its
targets as binary doubles to a file named in `params`. The probe reads them
back with `readBin()`. The retained decisions are read in
diagnostic-sequence order. The four columns are compared with
`identical()`, row by row, with nothing sorted or grouped. Numbers are
formatted only for the two displayed rows of the record. An R object could
not carry the values out: strategy preflight refuses a strategy that calls
`getOption()` or captures an object (`ledgr_strategy_tier3`).

The rows "record says, reopened, caller SET default_order='DESC'" refuse
with `ledgr_diagnostic_corrupt`, the control included. They belong to Cut 70
and WS132 and are reported, not judged.

## 2. Installed topics

`tools/installed_topics.R` on the after build, with the internal debug
checks on. The third file holds the case that starts a fresh R process.

| File | Expectations | Failed |
| --- | ---: | ---: |
| `test-provider-knowledge-and-timing.R` | 165 | 0 |
| `test-snapshot-point-in-time-facts.R` | 257 | 0 |
| `test-fact-inspection-and-calendar-adapters.R` | 89 | 0 |
| `test-snapshot-native-evidence.R` | 338 | 0 |

## 3. Identity for admitted data

`identity_b5f06b03.csv` and `identity_40343f75.csv`, from
`tools/cut69_identity.R`; its compare mode reports `IDENTITY_EQUAL`.

Four fixtures: two equal complete lists, two partial lists, a list known
later, and four untied lists. Nine items each: set headers, member rows,
fact IDs, snapshot root, run ID, config hash, ledger, equity and decisions.
All 36 values are equal before and after.

## 4. Cost on the wide input

`cost.csv`, from `tools/cut69_cost.R`: 2,500 complete lists of 3,000 members
each, every list at its own instant, 7.5 million member rows, no tie. One
fresh process per row, in the order before, after, after, before.

| Build | Construct, s | Bundle, s | Write and seal, s | Peak, MiB | Store, MiB |
| --- | ---: | ---: | ---: | ---: | ---: |
| before | 80.3 | 22.4 | 102.0 | 10,752 | 642 |
| after | 77.9 | 21.8 | 101.9 | 10,756 | 642 |
| after | 84.8 | 20.6 | 97.9 | 10,754 | 642 |
| before | 78.6 | 21.2 | 99.1 | 10,752 | 642 |

The two builds are not distinguishable. In each column the difference
between the builds' means (1.9 s, 0.6 s and 0.6 s) is smaller than the
difference between two runs of one build (up to 6.9 s, 1.2 s and 4.0 s),
and the peak differs by 4 MiB. The snapshot root is the same in all four
rows. This is a
recorded cost on a shared machine with two runs per build, not a timing
gate; it shows no material regression and cannot resolve a small one.

With no tie, the new check stops after grouping the 2,500 headers; it never
reads the member rows.
