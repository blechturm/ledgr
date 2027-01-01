# Night runner correction: independent confirmation

Role: record · 2027-01-01, 01:44
Subject: `e6c34894a..9e1553a27` (`night.R`, `night_selftest.R`), read at
`ddd3aadfa`. Authority: forty-fifth message, section 1.
Reviewer: a fresh Codex session (Astra, high) that did not write the
correction. Its report follows unchanged.

One effect the reviewer was not asked about: the configured wait between two
samples is unchanged at one second, but listing the processes used to take
over four seconds and now takes a few hundredths. The guard therefore
samples about every second instead of about every five.

---

**CONFIRMED**

| # | Check | Observed result |
|---|---|---|
| 1 | Grandchild memory and termination | PASS. Real `guarded()` counted the allocating grandchild. Peak 0.37 GiB against 0.25 GiB. Status 9, `memory limit`, all four observed processes ended. |
| 2 | Intermediate parent already ended | PASS. Old and new listings returned identical PIDs. Both omitted the surviving grandchild. |
| 3 | Short-lived children | PASS. 120 short children and three deliberately timed exits between listing and RSS reading. Corrected guard exited 0. Old guard stopped on the first timed exit with status 9. |
| 4 | Running but unreadable | PASS. Forced only `ps_memory_info()` to fail on a verified live process. Status 9, `process memory unreadable`. Independently forced listing failure with the same result. |
| 5 | PID reuse and equal creation times | PASS. Installed `ps` 1.9.3 uses Windows FILETIME converted to fractional Unix seconds. All 20 root timestamps matched `processx` exactly. Injected equal and adjacent representable timestamps retained descendants. A child older than its apparent parent was excluded. |
| 6 | Command-line options | PASS. All five requested malformed arguments exited 1 with no report directory or probe record. All documented options, including both `--set` forms, worked together in a dry run. |
| 7 | Self-tests | PASS. `--processes` 6/6 and `--dry-run` 18/18. Both exited 0. |
| 8 | Entire diff | PASS. Only the two specified files changed. Statement-by-statement comparison confirmed the sampling wait, condition ordering, limits, kill/wait, status and record formatting. Host checks, restoration, window rules and row ordering are unchanged. |

**Blocking findings**

None.

**Notes**

- Exercised the actual nested `guarded()` independently of `night_main()`, using byte-identical runner copies in scratch. No checkout changes.
- The timer now starts immediately after cleanup registration, previously immediately before it. No material effect on ordinary execution.
- No naturally unreadable running process was available. PID reuse and timestamp ties were simulated on real process handles.
- The host probe was unreadable in this environment. Dry-run orchestration used simulated host success.
- No live night, production 24 GiB allocation, power-plan change or affinity change was performed.
