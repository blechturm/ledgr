# Observer control driver simplification

Authorized by the maintainer's twenty-sixth message (2026-12-30). Change
written by a delegated session (brief `codex_task_prep_35.md`); exercise
on real processes run by the campaign owner outside the session's sandbox.

## What changed in `run-controls.ps1`

The driver waits once for the qualification, bounded by the existing work
deadline. It reads no process table while the qualification runs. After
the end it restores the plan and the affinity first, as before, and then
inspects the process tree once: it walks from the launched process, whose
handle it holds, through live children created no earlier than their
parent; it stops only processes it has opened and whose start time equals
the enumerated one; it then waits briefly and enumerates once more for the
survivor report. A row with an unreadable field below an owned process is
recorded as uncertain, is not stopped, and fails the run with
`CONTROLS_TREE_UNCERTAIN`. Driver length: 205 lines before, 205 after.

One label differs from before: a qualification that exits while its
workers still run now ends with `CONTROLS_TREE_REMAINS` (formerly
`CONTROLS_FAILED`). Exit code 2 in both.

## Change in detection coverage

Descendants were recorded every 50 ms; now only the launched process is
held during the run. A survivor whose parent has ended and whose executable
is neither the checked Python interpreter nor under the R installation
(for example `ping.exe` below an ended R worker) is not detected. The
operator's manual check after the run covers that case.

## Exercise on real processes

`run-controls-exercise.ps1`, test mode with the plan-file fixture, shared
mode, 2026-12-31 11:00:53 to 11:01:31. The stub (`run-controls-stub.py`,
digest pinned in the driver) runs under the real Python 3.13.2, starts the
real `Rscript.exe`, which starts the real `ping.exe`. Active plan Balanced
before and after; no ping, Python or R process left afterwards.

| Variant | Printed line |
| --- | --- |
| Clean | `clean \| TEST_MODE_ONLY PASSED \| exit 0 \| completed` |
| Stub exits 1 | `exit1 \| TEST_MODE_ONLY CONTROLS_NOT_PASSED \| exit 2 \| not_passed` |
| Left behind | `left \| TEST_MODE_ONLY CONTROLS_TREE_REMAINS \| exit 2 \| failed`; log: ping, Rscript and its console host stopped |
| Orphan below an ended parent | `orphan \| TEST_MODE_ONLY PASSED \| exit 0 \| completed`: the documented limit, the ping is not detected and ends by itself |
| Hang past the work deadline | `hang \| TEST_MODE_ONLY CONTROLS_TIMEOUT \| exit 2 \| timed_out`; log: ping, Rscript, console host and Python stopped |
| Faults `plan`, `mismatch`, `affinity` | `CONTROLS_RESTORE_FAILED`, exit 2, `restore_failed` |
| Faults `activation`, `cleanup`, `earlier` | `CONTROLS_FAILED`, exit 2, `failed` |
| Fault `interrupt` | `CONTROLS_FAILED`, exit 2, status left at `started` |
| Fault `deadline` | `CONTROLS_TIMEOUT`, exit 2, `timed_out` |

The delegated session's own run inside its sandbox stopped at the third
variant on a lookup error, which it corrected; the table above is the run
of the corrected driver.

## Not exercised

Real mode with this version: the power plan and affinity switch, the host
screen, and the real qualification with its job objects, which has never
run to completion under any version of the driver. Those run in the one
authorized 15-minute attempt. Nine of the thirteen variants end with a
normally exiting stub; none of them reported a lingering console host or
other transient child, but the real qualification's process tree is larger
than the stub's.
