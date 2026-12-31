# Budget correction after the night-sheet wiring

For the maintainer, with the budget paper (`budget_2026-12-31.md`). Written
2026-12-31 after the wiring of the public rows
(`audit/ws3-ws9-campaign`, `ac213f4a0`, `night/wiring_report.md`).

## 1. The answer

No booked figure changes. Night 1 stays 289 to 302 minutes and night 2
stays 372 (366 with decision 3) as planning limits. The wiring shows three
rows far below their booking and four items above it that nobody has
priced. The cheap rows more than cover the unpriced items on any plausible
reading, but only a rehearsal on retained builds and real input can price
them. I ask for no decision beyond the six already open; two of them now
have a concrete object (section 3).

## 2. What the wiring showed

| Item | Booked | Evidence | Direction |
| --- | --- | --- | --- |
| Public reads | 30 of the 40 reads minutes | whole row, 137 commands, 6.3 minutes | below |
| Reconstruction and large cold read | 20 | whole row, 8 commands, 0.6 minutes | below |
| Public rolling study and promotion | 20 of the 30 minutes | whole row, 5 commands, 1.3 minutes | below |
| Verified-opening calibration and comparison | 27 each | a fresh preflight now runs inside each row; its duration on the real registry is unknown | above, unpriced |
| First, forced and warm opening | 8 | 20 processes where 14 were priced | above; about 3 minutes if cost follows process count |
| Private grids | 114 | each process now makes a second full copy of the store, a verified opening and an experiment before its clocks (universe check) | above, unpriced; a few minutes over the row's 24 processes if each opening costs what the Cut 57 record gives |
| Private grids, scratch space | not booked | two store copies per process, none deleted: about 28 GiB for the row's 24 processes at the long store's size; the scratch volume has about 1,070 GiB free | no constraint |
| Baseline calibration | 70, outside the nights | completed separately (`2c61d20b0`), recomputed independently | not added |

The three "below" figures are shared-mode wall times of my own end-to-end
trials on synthetic inputs, on the Balanced plan, as plain scripts. They
are planning figures, not measurements. The two "about" figures are my
arithmetic from other records, not observations.

Two accepted additions inside night 2's 372 have no row in the sheet yet:
the sampler compatibility record (12 minutes; waits for the memory
observer) and the second reconstruction size (20 minutes; the wired row
runs two synthetic sizes inside its own 20, the realistic second size
needs operator-held input). The sheet therefore sums to 340.

The sheet's double count is corrected. Four rows split from an original
row had repeated its minutes (174 minutes too many). Each pair now divides
the original: synthetic grids 94 and 4, reads 30 and 10 by the frozen
parts; start-up 3 and 3 and rolling studies 20 and 10 are my provisional
splits, because the frozen text gives no parts.

## 3. The two split-off rows and the open decisions

- `worker_startup_remaining` (isolated daemon, replication, dispatch and
  first-against-later job clocks): no driver provides them. This is the
  object of open decision 3 (defer dedicated isolated worker phases and
  their confirmation). Accepted: the row is removed and night 2 is 366.
  Not accepted: the gap is instrumentation that has to be written and
  priced first; it is not a wiring matter.
- `synthetic_grids_remaining` (4 minutes): the private half of the phase
  profile waits for the operator-held-input drivers (the decision on how
  to combine them is with you); its isolated phase instrumentation falls
  under decision 3; its sampling waits for the memory observer.

No further decision is needed for either row.

## 4. Not priced until a rehearsal

The preflight inside the verified-opening rows; the extra opening
processes; the private grids' second copy and extra opening; every row
that needs retained builds or registered protocol folders (ten of the
wired rows have never run end to end as the sheet runs them); everything
on operator-held input.

## 5. Recommendation

Keep the booked limits. Do not release the roughly 60 minutes the three
script rows appear to leave until one rehearsal in an exclusive period
confirms them; until then that margin is what absorbs the unpriced items.
