# Cut 43 gate session 2 on the Cut 64 candidate (2026-12-30)

Role: record. Release lead, 2026-12-30, 12:00. For the maintainer's
acceptance of Cut 64. The owner's record is `audit/ws3-ws9-v0.3.0` at
`70acf1a7b`, `dev/audit/ws3_ws9/cut43_gate/session_2/`. The first window of
this morning (`cut43_gate_window_2026-12-30.md`) stays an invalid attempt
and is not reinterpreted.

## Result

**The record is valid. The gate script prints MISS on the two history
gates and PASS on the other eight. Both history ratios are inside the
maintainer's one-time acceptance ceilings for this candidate.**

- Candidate `1c07054f8` against the calibrated base `a4813f38`. Protocol
  `cut43-diagnostic-records-1`, gate script and limits unchanged. The
  corrected local registry (audit `80e40b49c`), the original untouched.
- Preliminary two-arm exercise, 10:25:18 to 10:42:23: runner exit 0, 32 of
  32 slots, shared checker pass on the cell subset, labels equal on both
  cells.
- Window, 10:42:49 to 11:53:54: runner exit 0, 160 of 160 slots, shared
  checker pass on all ten cells, labels equal on ten of ten, host clear for
  this window and the A/A window, all four A/A ratios inside their screens.
- Power plan Balanced before and after each stage. Nothing was retried.

## The gate script's verdicts, as printed

| Gate | Value | Limit | A/A | Script |
| --- | ---: | ---: | ---: | --- |
| 1 Validation before commit | 0.393 s | 0.75 s | | PASS |
| 2 Validation on a first read | 0.405 s | 0.75 s | | PASS |
| 3 Validation peak, both runs | 1,189 and 1,187 MiB | 1,536 MiB | | PASS |
| 4 Later full table | 1.005 | 1.60 | 0.996 | PASS |
| 5 Later history | 1.174 (2.308 to 2.709 s) | 1.05 | 1.000 | **MISS** |
| 6 First full table | 1.012 | 1.05 | 0.994 | PASS |
| 7 First history | 1.130 (3.277 to 3.704 s) | 1.05 | 0.988 | **MISS** |
| 8 Later and first decision | 0.882 s and 1.612 s | 1.00 s and 2.00 s | | PASS |

The script ended with `CUT43_GATE_MISS` and exit 1. Those verdicts stand.

## The maintainer's disposition, kept apart from the script

His decision of 2026-12-30 (`maintainer_decisions_2026-12-30.md`, "Second
message", plan `e4799e3e8`): for the candidate `1c07054f8` only, as the
cost of the mandatory membership proof, he accepts up to 1.24 on gate 5 and
up to 1.16 on gate 7.

| Gate | Measured | His ceiling | |
| --- | ---: | ---: | --- |
| 5 Later history | 1.174 | 1.24 | Inside |
| 7 First history | 1.130 | 1.16 | Inside |

No other gate missed, no screen failed, the attempt is valid. Nothing in
his list of events that return to him occurred.

## The release lead's check

From the committed files of the window, not from the owner's summary:

- `driver_output.txt`: the script's table, the host line, the miss line
  and the exit code are as stated above.
- Recomputed from `slots_with_observations.csv`, medians of eight per arm:
  later history 2.3082 and 2.7092 s, ratio 1.1737; first history 3.2767
  and 3.7038 s, ratio 1.1303; full table 1.0053 and 1.0120; decision reads
  0.8816 and 1.6124 s. They equal the script's values.
- `raw.csv`: 160 slots, all `ok`, exit status 0 throughout, no foreign R
  process in any slot, two builds (`1c07054f8`, `a4813f382`), one power
  plan during the slots, and one work label per cell across both arms in
  all ten cells.
- Not rechecked by me: the shared checker's run (its exit and message are
  in the driver output) and the preliminary exercise's files.

## What the maintainer should also see

1. **The later decision read has the least room:** 0.882 s against 1.00 s
   (base 0.685 s). Inside its gate, as on the first window.
2. **Three cells that are recorded and not gated are slower beyond the A/A
   noise:** the long run by 140 ms (1.3 %), the short sweep by 114 ms
   (1.4 %), the unscheduled long run by 155 ms (0.7 %). Validation raises
   the candidate's peak by 221 MiB in the unscheduled run; the gated peaks
   are inside their limit.
3. **One slot ran beside a busy desktop program.** During slot 75
   (candidate, history read) a screen-capture editor used 21.9 s of
   processor time. It is the candidate's slowest history slot. Without it
   the later-history ratio would be 1.172 instead of 1.174 and the first
   1.130. The session ran by day with the desktop in use; the protocol's
   host rule covers foreign R processes only, and there were none.
4. **Against the invalid first window:** later history was 1.205 there and
   is 1.174 here. The candidate did not move (2.697 and 2.709 s); the base
   read 3 % slower here. First history 1.133 there, 1.130 here.

## What Cut 64's acceptance would release

- Merge `candidate/v0.3.0-cut64` (`1c07054f8`) into `integration/v0.3.0`;
  close Cut 64, WS126 and WS132, LDG-3448, LDG-3449 and LDG-3458 in the
  register, with the closed correction, the two misses and the disposition
  recorded there as they are here.
- A numbered update: M1 reconciles Cut 65 on the integrated tree; WS136
  likewise; the bench specialist gets its build.
- Owed afterwards and unchanged: WS135's evidence repeat, Cut 68's
  integrated revalidation, the parity comparison on the integrated
  candidate, and the A/A calibration on the accepted commit in the first
  campaign night.
