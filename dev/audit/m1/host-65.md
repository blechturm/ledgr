# Cut 65 · background activity in the existing record

Role: record
Status: draft
Authority: [updates 68–69](https://github.com/blechturm/ledgr/blob/5e607f504/dev/release/v0.3.0/messages.md).
Derived from [host.csv](../../bench/timing/records/cut65-retained-1/report65/attempt-1/host.csv)
and [raw.csv](../../bench/timing/records/cut65-retained-1/report65/attempt-1/raw.csv)
only. No new sampling, retroactive measurement or exclusions.

## Implication for the lead

The two python.exe identities below began after the first slot.
PID 18332 appears once with 26.750 CPU-seconds. PID 61992 appears
in all 39 consecutive intervals from the pre-slot 58 snapshot through
the final snapshot. Its recorded increments sum to 677.125 CPU-seconds,
including 170.859 over 29.516 wall seconds around candidate reopen
in pair six, then 37.812 around base reopen. CPU time can accumulate
across cores. These intervals include process launch, setup and teardown
outside each batch. They cannot isolate the timed fraction. Both arms
were exposed to background activity. All 96 measurements remain.

**Attribution is unresolved.** There is no Python launch in the frozen
harness or protocol. Separate ffmpeg.exe processes also appear in the
top-five records (including PID 40520 at snapshots 64–80). The data
establish neither a relationship between those processes nor an
association with any particular application, operator or workload.
Nothing establishes that a process could safely have been suspended.
The [twentieth message](https://github.com/blechturm/ledgr/blob/068e90952/dev/release/v0.3.0/maintainer_decisions_2026-12-30.md)
keeps the existing controls and puts deferral of unrelated interactive
work with the host owner. A clean initial process list alone cannot
rule out later starts. No new monitoring or process intervention.

## What was recorded

The [probe](../../bench/timing/records/cut65-retained-1/report65/attempt-1/harness/host.ps1)
read process names, PID, parent PID, creation time, affinity and CPU
counters. It did not capture image paths or command lines.
The [runner](../../bench/timing/records/cut65-retained-1/report65/attempt-1/harness/runner.R)
persisted its own root chain and interval summaries. Python parent PID,
full process tables and cumulative per-process samples were not retained.
M1's separate preflight and startup checks concerned R and build tools
and provide no Python parent, image path or command line. The final row
supplies no termination time.

The [interval function](../../bench/timing/records/cut65-retained-1/report65/attempt-1/harness/host.R)
matches PID plus creation milliseconds and retains up to five CPU deltas
from processes visible at both snapshots outside the probe chain. Gaps in
the top five do not prove inactivity. Zero-based snapshot 0 precedes the
window, 1–96 immediately precede the corresponding slots, and 97 follows
slot 96. Each row below is one python.exe entry in cpu_top at the second
snapshot. Convert epoch times to Vienna (UTC+1) on 30 December 2026.
The interval labels identify the enclosing slots only.

| PID | Creation | Snapshots | Wall interval | Cell, pair and arm | CPU seconds |
| ---: | --- | --- | --- | --- | ---: |
| 18332 | 19:16:44.349 | 35 to 36 | 19:16:45.700 to 19:16:57.619 | save 3 base | 26.75 |
| 61992 | 19:20:02.446 | 58 to 59 | 19:20:06.208 to 19:20:17.292 | filter 5 candidate | 1.953 |
| 61992 | 19:20:02.446 | 59 to 60 | 19:20:17.292 to 19:20:26.106 | save 5 base | 8.312 |
| 61992 | 19:20:02.446 | 60 to 61 | 19:20:26.106 to 19:20:38.908 | save 5 candidate | 46.579 |
| 61992 | 19:20:02.446 | 61 to 62 | 19:20:38.908 to 19:21:08.424 | reopen 6 candidate | 170.859 |
| 61992 | 19:20:02.446 | 62 to 63 | 19:21:08.424 to 19:21:16.880 | reopen 6 base | 37.812 |
| 61992 | 19:20:02.446 | 63 to 64 | 19:21:16.880 to 19:21:25.287 | long 6 candidate | 10.782 |
| 61992 | 19:20:02.446 | 64 to 65 | 19:21:25.287 to 19:21:34.492 | long 6 base | 11.859 |
| 61992 | 19:20:02.446 | 65 to 66 | 19:21:34.492 to 19:21:42.082 | trades 6 candidate | 9.531 |
| 61992 | 19:20:02.446 | 66 to 67 | 19:21:42.082 to 19:21:49.057 | trades 6 base | 9.313 |
| 61992 | 19:20:02.446 | 67 to 68 | 19:21:49.057 to 19:22:00.347 | panel 6 candidate | 14.015 |
| 61992 | 19:20:02.446 | 68 to 69 | 19:22:00.347 to 19:22:11.775 | panel 6 base | 14.891 |
| 61992 | 19:20:02.446 | 69 to 70 | 19:22:11.775 to 19:22:20.759 | filter 6 candidate | 10.891 |
| 61992 | 19:20:02.446 | 70 to 71 | 19:22:20.759 to 19:22:29.346 | filter 6 base | 11.453 |
| 61992 | 19:20:02.446 | 71 to 72 | 19:22:29.346 to 19:22:38.676 | save 6 candidate | 11.187 |
| 61992 | 19:20:02.446 | 72 to 73 | 19:22:38.676 to 19:22:47.017 | save 6 base | 10.907 |
| 61992 | 19:20:02.446 | 73 to 74 | 19:22:47.017 to 19:22:55.003 | reopen 7 base | 10.124 |
| 61992 | 19:20:02.446 | 74 to 75 | 19:22:55.003 to 19:23:03.618 | reopen 7 candidate | 10.782 |
| 61992 | 19:20:02.446 | 75 to 76 | 19:23:03.618 to 19:23:12.786 | long 7 base | 11.531 |
| 61992 | 19:20:02.446 | 76 to 77 | 19:23:12.786 to 19:23:20.981 | long 7 candidate | 10.406 |
| 61992 | 19:20:02.446 | 77 to 78 | 19:23:20.981 to 19:23:27.751 | trades 7 base | 8.766 |
| 61992 | 19:20:02.446 | 78 to 79 | 19:23:27.751 to 19:23:35.507 | trades 7 candidate | 9.984 |
| 61992 | 19:20:02.446 | 79 to 80 | 19:23:35.507 to 19:23:47.250 | panel 7 base | 14.688 |
| 61992 | 19:20:02.446 | 80 to 81 | 19:23:47.250 to 19:23:58.204 | panel 7 candidate | 27.64 |
| 61992 | 19:20:02.446 | 81 to 82 | 19:23:58.204 to 19:24:06.371 | filter 7 base | 22.157 |
| 61992 | 19:20:02.446 | 82 to 83 | 19:24:06.371 to 19:24:14.903 | filter 7 candidate | 8.062 |
| 61992 | 19:20:02.446 | 83 to 84 | 19:24:14.903 to 19:24:23.207 | save 7 base | 8.625 |
| 61992 | 19:20:02.446 | 84 to 85 | 19:24:23.207 to 19:24:32.290 | save 7 candidate | 8.656 |
| 61992 | 19:20:02.446 | 85 to 86 | 19:24:32.290 to 19:24:40.943 | reopen 8 candidate | 10.5 |
| 61992 | 19:20:02.446 | 86 to 87 | 19:24:40.943 to 19:24:49.093 | reopen 8 base | 10.938 |
| 61992 | 19:20:02.446 | 87 to 88 | 19:24:49.093 to 19:24:57.079 | long 8 candidate | 11.531 |
| 61992 | 19:20:02.446 | 88 to 89 | 19:24:57.079 to 19:25:06.177 | long 8 base | 12.469 |
| 61992 | 19:20:02.446 | 89 to 90 | 19:25:06.177 to 19:25:13.672 | trades 8 candidate | 10.422 |
| 61992 | 19:20:02.446 | 90 to 91 | 19:25:13.672 to 19:25:20.446 | trades 8 base | 9.64 |
| 61992 | 19:20:02.446 | 91 to 92 | 19:25:20.446 to 19:25:31.767 | panel 8 candidate | 15.782 |
| 61992 | 19:20:02.446 | 92 to 93 | 19:25:31.767 to 19:25:43.096 | panel 8 base | 15.468 |
| 61992 | 19:20:02.446 | 93 to 94 | 19:25:43.096 to 19:25:51.288 | filter 8 candidate | 11.657 |
| 61992 | 19:20:02.446 | 94 to 95 | 19:25:51.288 to 19:25:59.709 | filter 8 base | 11.796 |
| 61992 | 19:20:02.446 | 95 to 96 | 19:25:59.709 to 19:26:08.783 | save 8 candidate | 12.938 |
| 61992 | 19:20:02.446 | 96 to 97 | 19:26:08.783 to 19:26:17.599 | save 8 base | 12.219 |
