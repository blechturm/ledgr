# Night runner correction, 2027-01-01

Authority: maintainer's forty-fifth message, section 1 (plan branch,
`maintainer_decisions_2027-01-01.md`). Commit `9e1553a27` on base
`e6c34894a`; files `night.R` and `night_selftest.R` only. One independent
confirmation is owed; a second correction returns to the maintainer.

## What changed

| | Change | Where |
| --- | --- | --- |
| A | The guard lists only processes created at or after the row's main process and follows parent ids; a child counts only if it is no older than its parent. A failed listing is still an empty list | `night_tree()` |
| B | A failed memory reading is dropped only when the process is no longer running. If it runs, or its state cannot be established, the `NA` stays and the unchanged condition stops the row | `night_rss()` |
| C | Any argument outside `--dry-run`, `--plan=`, `--report=`, `--simulate=`, `--now=`, `--set=` and `--set <name=value>` is an error, as the first statements of `night_main()` | `night_main()` |
| | The sampling loop moved as it was into `night_watch()`, so it can run on real processes outside a night. Its `tree` argument exists for the demonstration only | `night_watch()`, `guarded()` |

Unchanged: `Sys.sleep(1)` between samples, the four stop conditions and
their order, kill and wait on a stop, status 9, the guard line, the plan
row's limits, the free-memory floor, host checks, restoration, the 22:00
and 07:00 rules, the report layout.

## Demonstrations (shared mode, records in `E:/ledgr-tmp/night-prep/runner-fix-2027-01-01/`)

| Case | Result | What it shows | What it does not show |
| --- | --- | --- | --- |
| `--dry-run`, 16 earlier cases | 16 PASS | orchestration unchanged | no live row |
| `unknown_option`, `joined_option` | PASS | `--dryrun` and `--dry-run,--now=...` raise an error and no report folder appears | each call also carries a standalone `--dry-run` for safety; independence from it follows from the position of the check |
| Command line with the joined token | exit 1, `Unknown argument`, no folder | the same from the real entry point | as above |
| `descendant_and_limit` | PASS | a second-level R process that holds about 0.6 GiB is listed; with the limit at 0.25 GiB the loop returns `memory limit`, peak 0.72 GiB, and the whole tree ends | the production limit of 24 GiB itself is not reached |
| `same_tree_as_old_listing` | PASS | on one live tree the new listing and the old one give the same process ids | one tree at one moment |
| `ended_process_dropped` | PASS | a handle of an ended process gives no reading and no `NA` | |
| `running_unreadable_process` | PASS, with a limit | an entry whose memory and state cannot be established keeps its `NA`, and the loop returns `process memory unreadable` and ends the child | not a real process: on this host an unelevated user gets a handle only to processes it can read (387 of 610; all 387 readable), so the entry is an object that is not a process handle |
| `healthy_short_row` | PASS | a row with 20 short children passes | one pass is not proof that the race is gone; the mechanism is covered by `ended_process_dropped` |
| `sampling_cost` | 0.03 to 0.04 s median | information only, no threshold; the old listing took 4.3 to 4.5 s | |

## How it was made

One Codex session (Sol medium) wrote the change. Its first launch stopped
before any edit because the brief's last command lacked a standalone
`--dry-run` (the owner's error; corrected in the brief). The session's own
run of `--processes` failed two cases. Both were defects of the
demonstration, repaired by the owner in `night_selftest.R` before the
commit; `night.R` is as the session left it:

- After a stop the killed processes end about a quarter of a second after
  the kill returns (measured: still running at 0.01 s, gone at 0.26 s). The
  case now waits up to five seconds before it asserts that none is left.
- No real running process with unreadable memory exists for this user (see
  the table); the case uses a real one where it finds one and otherwise the
  non-handle entry, and prints which.

After a guard stop in a night the next command therefore starts while the
stopped tree may still be ending for a fraction of a second. That is as
before the change.

## For the confirmation

The selftest's process mode starts only small R, `cmd` and one 0.6 GiB
process, one after the other, and changes no host setting:

```
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/night_selftest.R --processes --report=E:/ledgr-tmp/night-prep/<fresh folder>
"C:/Program Files/R/R-4.6.1/bin/x64/Rscript.exe" dev/audit/ws3_ws9/night/night_selftest.R --dry-run --report=E:/ledgr-tmp/night-prep/<fresh folder>
```

Never call `night.R` without a standalone `--dry-run`.
