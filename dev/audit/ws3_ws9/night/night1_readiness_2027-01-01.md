# Night 1 readiness, 2027-01-01, 01:30

Role: input to the release lead's assessment (update 95, item 3; maintainer's
forty-fifth message, section 3). No night is authorized. "Candidate" is the
final retained commit, which does not exist yet. "Stand-in" is `5bec69a3e`.
Minutes are marked measured (m) or estimated (e).

## Short answer

- 22:30 tonight is possible only if the qualified candidate commit exists by
  about 18:30 and every step after it passes on its first run. I do not
  think that is credible as the plan; January 2 is.
- The memory record (`h1_record`) cannot be ready tonight. Under the
  thirty-third message, decision 2, it then moves to the reserve night and
  does not block night 1. Night 1 without it is 244 to 257 booked minutes.
- The blocking row is the verified-opening pair (calibration and
  comparison): its input registry is not built, and the window adapter has
  never run to its end.
- Five of the seven remaining rows have never run under the night runner,
  and a failed row returns to the maintainer without a retry.

## Rows of `night1.csv`

| Row | Booked | State | Missing | Who | Needs candidate | Run minutes |
| --- | ---: | --- | --- | --- | --- | --- |
| `cut43_gate` | 70 | Wired. Protocol registered. Calibration record valid (2026-12-31, both arms `1c07054f8`). Input registry exists and was verified at that calibration. Never run under the night runner | Candidate pin. Untimed label check of the candidate arm on the registry (`cut43_gate/label_check.R`); it also shows whether the candidate opens the existing stores or needs its own. Independent statement that the calibration record and registry still apply | WS3/WS9; release lead for the statement | Yes | 71.5 m for the same 160 slots at the calibration; precheck 0.6 m |
| `h1_record` | 45 | PENDING. See the section below | Most of it | WS3/WS9, then maintainer | Yes | never measured; 45 e |
| `schur_fold` | 12 | Wired. Stopped by the runner defect at slot 15 of 32 in the rehearsal. Repeat authorized today 22:00 on the corrected runner, stand-in candidate | Corrected and confirmed runner. A passed repeat. Candidate pin and candidate library | WS3/WS9 | Yes for the night, no for the repeat | paired command 8.5 projected from 15 m slots; parent and check never reached; 12 e |
| `verified_open_calibration` | 27 | Wired. Protocol registered. Both arms are the comparator `be7c1d87`. Never run | Input registry `cut33-inputs` (not built): comparator-format stores for six cells, content digests, freeze. One standalone preflight to price it | WS3/WS9 | Only for the pair checker's argument | never measured; 27 e |
| `verified_open_comparison` | 27 | Wired. Never run. Needs an accepted calibration first (runner enforces it) | Candidate-format stores for the same six cells in the registry | WS3/WS9 | Yes | never measured; 27 e |
| `verified_open_v2` | 8 | Wired. Passed in the rehearsal on the stand-in | Candidate pin and candidate library | WS3/WS9 | Yes | 1.9 m |
| `b_aa` | 26 | Wired. Protocol registered. Shape cell approved. Never run in the harness | Candidate pin | WS3/WS9 | Yes | 48 slots; 22 to 26 e |
| `b_compare` | 87 | Wired. Never run in the harness | Candidate pin. Untimed exercise of both arms with equal work labels ("matched arms must trade") | WS3/WS9 | Yes | 128 slots; 78 to 87 e |

## The memory record (`h1_record`)

Done:

- Observer qualified: the synthetic controls passed on their one attempt
  (2026-12-31, 21:30).
- Baseline accepted: `e9b46a70`.
- A 70-line adapter (`h1_record.py`: the twelve-job loop and the verdict
  mapping) exists outside any repository. Its 12 tests pass on fabricated
  records. It is not independently confirmed.

Missing, in order:

1. Both arms installed together with the two private adapter packages. The
   baseline arm can be installed now; the candidate arm needs the candidate.
2. The private inputs rebuilt for both arms. The build script sets processor
   affinity, so each build needs an exclusive slot. Duration not measured.
3. The state file of each arm (snapshot path, id, hash, universe). No
   existing entry point writes it.
4. Qualification of roots, economics and work digests, installs, worker
   lifecycle, dispatch parity, readers and heap controls. No command exists
   for these; they have to be written and confirmed.
5. The three sustained controls (35 seconds each) under the High performance
   plan: an exclusive slot.
6. The registration file with both commits and the five limits at 1.10.
7. The night row itself. The runner accepts only an R script as a command;
   the adapter is Python, so a small R launcher is needed, and the row's
   output tree is private.
8. One independent confirmation of items 3, 4 and 7.

What the maintainer must approve for the one attempt: the registration
(both commits, inputs, the five limits), the exclusive slots for items 2 and
5, and the attempt itself. Registration: none. Wiring: none. Run duration:
never measured.

Items 2 to 5 and 7 are new private-side work with real inputs. I do not see
them finished, confirmed and rehearsed today.

## "Before a live run" list (`night/wiring_report.md`)

| Item | State | Who | Needs candidate | Minutes |
| --- | --- | --- | --- | --- |
| 1 Candidate approved; candidate library with `SOURCE_COMMIT.txt`; reuse dispositions; rule approvals | Schur clock and noise rule approved (thirty-third message). Cold inventory and reserve fit concern night 2. Candidate, library and the reuse dispositions for the final candidate are missing | Release lead (candidate, dispositions); WS3/WS9 (library) | Yes | install 3 e (two installs took 1.4 m in the rehearsal) |
| 2 Registered protocols | Done for night 1. Owed before launch: compare each registered folder with its draft | WS3/WS9 | No | under 1 |
| 3 Reads-family pins | Night 2 only | | | |
| 4 Cut 56 pins | Night 2 only | | | |
| 5 Cut 43 inputs, calibration record and observations | Record and observations in place. Candidate label check and the independent applicability statement missing | WS3/WS9; release lead | Yes | 10 to 15 e |
| 6 Verified-opening registry; version and library settings | Registry missing. `v2-duckdb` and the pinned dependency library are in place. Short-book settings concern night 2 | WS3/WS9 | Comparator half no, candidate half yes | not priced; 15 to 30 e per half |
| 7 Pending rows resolved; executable sheet | `h1_record` is the only pending row of night 1. Moving it out changes the sheet, which then needs its independent confirmation | WS3/WS9; release lead commissions the confirmation | Yes (pins) | sheet and dry run 10 e (dry run 0.5 m); confirmation 30 to 45 e |
| 8 Go-ahead; plan, fresh report folder, mains, Balanced at entry, floors, no foreign R, sleep and updates off; label comparisons done | Open. The B rows' two-arm exercise took 9 to 10 m on earlier builds | Maintainer (go-ahead, host); WS3/WS9 | Yes | 10 m basis |
| 9 Morning inspection | After the night | WS3/WS9 | | |

Added by the forty-fifth message:

| Item | State | Who | Needs candidate | Minutes |
| --- | --- | --- | --- | --- |
| Runner corrections A, B, C | Implementation session running | WS3/WS9 | No | today, morning |
| Independent confirmation of the runner | Not started | Release lead | No | 30 to 45 e |
| Schur repeat, 22:00 to 22:30 | Sheet, report folder and launch line owed | WS3/WS9 | No | 12 e |

## Steps that remain once the candidate is qualified, in sequence

| Step | Minutes |
| --- | --- |
| Install the candidate library, write `SOURCE_COMMIT.txt` | 3 e |
| Candidate-format verified-opening stores, registry, freeze, standalone preflight | 15 to 30 e, not priced |
| Cut 43 label check on the candidate, precheck | 10 to 15 e |
| B rows: both arms exercised untimed, labels equal | 10 (m, earlier builds) |
| Sheet with every placeholder resolved, protocol comparison, dry run | 10 e |
| Independent confirmation of the sheet; applicability statements | 30 to 45 e, partly parallel |
| Quiet from 21:20; Schur repeat 22:00; restoration check; go-ahead | fixed |

Serial work of mine after the candidate: 50 to 70 minutes if nothing fails,
then the confirmation. Everything must be finished by about 21:00. Hence the
latest time for a qualified candidate is about 18:30, with no room for one
failed step.

What I do today without the candidate, to take risk out: the runner
correction; the Schur repeat's sheet; the comparator half of the
verified-opening registry and its preflight price; the Cut 43 label check
and the B-row exercise on the current integration tip as a stand-in; the
night 1 sheet without the memory row, ready for its pins.

## January 2

Technically credible for night 1 without the memory record: the candidate
steps and the confirmation fit into the day. The memory record needs its own
exclusive slots first (items 2 and 5 above) and goes to the reserve night
unless those can be booked and pass on January 2.
