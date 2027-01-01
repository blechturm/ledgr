# Confirmation of the night runner's end-time option, 2027-01-01

Role: record. The maintainer approved the change in the fifty-fourth message.
The release lead wrote it on `fix/night-until`; two fresh Codex Sol sessions
confirmed it. One correction round.

| Commit | Content | Result |
| --- | --- | --- |
| `95d271012` | `--until` for one launch, at any hour | NOT CONFIRMED, two findings on reading the value |
| `4723a51e7` | The value must be given once, as a plain local time | CONFIRMED |

The dry-run self-test passes 30 of 30 cases on `4723a51e7`. No live row has run
with the option. The Schur rehearsal will be its first live launch.

## First report, on `95d271012`

NOT CONFIRMED

#### Findings

- **Duplicate deadlines are accepted** (`night.R:101–104, 203–207`). If a launcher appends `--until` to arguments that already contain it, the last value silently wins. With `11:19` followed by `11:20`, the runner wrote reports and admitted a row that missed the first deadline. It also accepted a malformed first value followed by a valid one. Reject multiple `--until` arguments before preflight.
- **The deadline parser accepts inputs outside the approved local timestamp format** (`night.R:177–189, 203–207`). In Vienna, a pasted `11:20:00Z` set the cutoff to `12:20` local. The parser also accepted `2026-12-30T23:59:60`, when no leap second occurred, and rolled it into the next day. Validate `--until` as a local date and time and reject invalid fields before parsing can normalize them. Preserve the existing `--now` parser.

#### Notes

- The live fit test reads `Sys.time()` after each row’s host probe, immediately before recording the row start (`night.R:401–412`). Command preparation and child creation follow, so a row admitted with very little margin can spawn after its latest permissible start. The existing watchdog still enforces the cumulative `limit_min` across the row’s commands (`night.R:66–84, 287–353`).
- The diff leaves host checks, affinity setup, Balanced restoration, and existing exit-code handling intact. Live preflight checks the entire sheet, including rows that will later be skipped. A valid launch can switch power plans before discovering that no row fits (`night.R:365–410, 433–456`). These paths were reviewed by reading. The host probe was unreadable here, so the scheduling runs simulated a passing probe. No live row ran and no power plan was changed.
- The valid no-option paths retain the `07:00 cutoff` reason and daytime refusal. One diagnostic changed for malformed `--now` without `--until`: it now names both options (`night.R:177–179`).

#### Checks run

| Check | Result |
|---|---|
| Revision and scope | Verified `95d271012a0e` and its parent `775af9533`, the two changed files, and their checkout contents against Git. Experiments ran under `scratch/`. |
| No `--until` at 06:55, 07:00, 18:00 and 22:00 | All five report files matched byte for byte at each time. Both versions exited 0. Only the first row ran at 06:55, none ran at 07:00 or 18:00, and all ran at 22:00. |
| Exact fit and one minute over | The 20-minute row starting at 11:00 ran with an 11:20 deadline. With 11:19 it and its campaign tail were skipped, while the other campaign ran. |
| Calibration and deadline | An over-limit calibration blocked its campaign. After a successful calibration, an over-limit comparison blocked its campaign tail. A calibration gate miss triggered the prerequisite reason. The other campaign ran in all three cases. |
| Real clock without `--now` | A deadline about 19 minutes ahead skipped the 20-minute row and admitted the 5-minute row. A past deadline exited 1 without creating a report. |
| Invalid inputs and 24-hour boundary | Past, equal, 24 hours plus one second, malformed `12:00`, and empty all exited 1 without creating reports. Exactly 24 hours was accepted. Duplicates, the zoned input, and the impossible leap second were accepted and wrote reports. |
| Simulated host failure | Parent and change both exited 2 with byte-identical reports. |
| Self-test and scratch mutations | Unmodified passed 27 checks, exit 0. Removing the skip at `night.R:409` made `until_maximum` fail. Removing the campaign assignment at `night.R:408` made `until_blocks_campaign` fail. Both mutations also failed the other deadline case and exited 1. |

## Closing report, on `4723a51e7`

CONFIRMED

#### Findings

- Both defects are closed. If a real launcher appends a second `--until`, or an operator supplies a deadline with a zone suffix or invalid time, the runner exits 1 before preflight, report creation, or any power-plan change.
- A real 18:00 launch with one valid local deadline at noon the next day proceeds to normal preflight. After each row’s host probe, the runner checks whether the row’s full `limit_min` fits. An exact fit is admitted. A row one minute over blocks its campaign tail, and the other campaign can proceed.
- Commit `4723a51e7` changes only deadline validation, its usage comment, the restored `--now` diagnostic, and the corresponding self-tests.

#### Notes

CLI checks used Git-verified checkout copies under `scratch2/`, the requested R executable and locale, and `--dry-run` throughout. The host probe was unreadable, so scheduling checks simulated a passing probe. The power plan was not changed.

#### Checks

| Check | Result |
|---|---|
| Duplicate `--until` values, equal, different, or malformed first | All exited 1 before writing files |
| `Z`, `+01:00`, impossible second `:60`, trailing text, empty value | All exited 1 before writing files |
| 18:00 to noon the next day | Exit 0, all three fixture rows admitted |
| 11:00 with an 11:20 deadline | Exit 0, 20-minute row admitted |
| 11:00 with an 11:19 deadline | Exit 0, 20-minute row and campaign tail skipped, other campaign admitted |
| No `--until` at 06:55, 07:00, 18:00, and 22:00 | Both versions exited 0, all five report files matched byte for byte at each time |
| Malformed `--now` without `--until` | Both exited 1 with byte-identical error output |
