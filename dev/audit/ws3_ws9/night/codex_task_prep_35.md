# Codex task, preparation 35: observer control driver, simplification

Role: task brief for one session in the checkout `ws3-ws9`. Do not commit.
Keep it small: one driver, one stub, one exercise script, one short report.

**Path rule for every command:** open, list or search nothing in any path
containing `ledgr-research`, nothing under `E:/ledgr-data`, and nothing
under `E:/ledgr-tmp/h1-controls` or `E:/ledgr-tmp/h1-prep`. This rule binds
your commands and must not be built into any tool. Your only scratch
location is `E:/ledgr-tmp/night-prep/controls-test`.

**Host rule:** shared machine. Run the driver only with `-Test`. Never run
`powercfg.exe /setactive`, never change an affinity, never stop a process
you did not start. Run things one at a time.

## Authority

The maintainer's twenty-sixth message (2026-12-30), verbatim on the driver:

"I authorize the proposed simplification to the single bounded wait and
guarded post-execution process inspection. Remove continuous process-table
sampling from the execution path. Preserve the existing deadline,
restoration requirements, controlled cleanup of positively identified owned
processes and manual post-execution verification. The previously accepted
residual limitations remain accepted. Document any change in detection
coverage resulting from the simplification. Before the next exclusive slot,
exercise the corrected driver against a real interpreter and child process
in shared mode using the test power-plan fixture ... No automatic retries or
additional monitoring infrastructure."

Why: the one real attempt died after two seconds at line 69 of
`dev/audit/ws3_ws9/night/run-controls.ps1` (`$proc.StartTime` was empty on
a real process inside the 50 ms sampling loop). Every earlier witness had
used stubs. A supervising driver must be idle while the qualification runs.

## The change, in `dev/audit/ws3_ws9/night/run-controls.ps1`

1. Delete `Sample-Tree` and the sampling loop. Between the launch and the
   end there is exactly one `WaitForExit` on the launched process, bounded
   by the existing work deadline. No process-table read in that interval.
2. Keep unchanged in behaviour: the 870 s work deadline and the 30 s after
   it; restoration first (plan, then affinity with read-back, then plan
   compared); status by rename; record-location rules and the sibling bar;
   the Python check and digest; the host screen; test-mode confinement;
   every outcome label and exit code that exists now.
3. After restoration, one guarded inspection:
   - One enumeration of the process table. Positively identified owned
     processes are the launched process (its handle is held, so its id
     cannot be reused) and live rows whose parent chain reaches the
     launched process's id through rows of the same enumeration, each link
     created no earlier than its parent.
   - Controlled cleanup: stop the launched process if it still runs; stop
     a positively identified descendant by process id only after opening
     it and finding its start time equal to the enumerated creation time.
     Never stop anything by name or executable path.
   - Then a bounded wait on the stopped processes and one final
     enumeration for the survivor report, with the recognition rule that
     exists now (owned parent, the checked Python interpreter, executables
     under the R installation; created after the launch).
   - A field that cannot be read (creation time, path, start time) is
     never an exception. A row with an unreadable field is ignored unless
     its parent id is a positively identified owned process; then it is
     recorded as uncertain, is not stopped, and the outcome is a failure
     with its own label (`CONTROLS_TREE_UNCERTAIN`, exit 2). Rows of the
     operating system without creation time or path must not fail a run.
   - An exception anywhere in the inspection is caught and recorded and
     can prevent neither the status file nor the final label.
4. Update the header comment to state the change in detection coverage
   plainly: descendants were formerly recorded every 50 ms and are no
   longer; after the simplification only the launched process is held; a
   survivor whose parent has ended and whose executable is neither the
   checked Python interpreter nor under the R installation (for example
   `ping.exe` below an ended R worker) is not detected; the operator's
   manual check after the run covers that case.
5. The driver must not grow. It has 205 lines now; fewer is expected.

## The exercise (real processes, shared mode, test plan fixture)

The test stub of `qualify.py` exists only on scratch today. Put it in the
repository as `dev/audit/ws3_ws9/night/run-controls-stub.py`, extend it so
that the real Python it runs under starts the real `Rscript.exe` it
receives as its argument and that R process starts a real non-R child that
lives a few seconds (the qualification's own non-R child is `ping.exe`; if
your sandbox blocks it, say so and use another system executable). Update
the driver's pinned stub digest.

Write `dev/audit/ws3_ws9/night/run-controls-exercise.ps1`: it builds the
fixture under `E:/ledgr-tmp/night-prep/controls-test` (a fresh plan file
and source folder per variant), runs the driver with `-Test` once per
variant and prints one line per variant with the driver's label, exit code
and status stage. No arguments beyond an optional output folder. Variants:

| Variant | Expected |
| --- | --- |
| Clean: R child and its child end before the stub exits | `TEST_MODE_ONLY PASSED`, exit 0 |
| Stub exits 1 | `CONTROLS_NOT_PASSED` |
| Left behind: stub exits while its R child and that child's child run | tree reported, both stopped, `CONTROLS_TREE_REMAINS` |
| Orphan below an ended parent: the R child ends, its non-R child outlives the stub | record what the driver reports; this is the documented limit; the child must end by itself within seconds |
| Hang past a short `-TestWorkMs` | `CONTROLS_TIMEOUT`, tree stopped |
| The existing fault injections (`plan`, `activation`, `mismatch`, `affinity`, `interrupt`, `cleanup`, `earlier`, `deadline`) | the labels they give now |

Run it once yourself. I rerun it outside your sandbox before the commit,
so it must not depend on your session.

## Report

`dev/audit/ws3_ws9/night/observer_driver_simplification.md`, at most 60
lines: what changed; the detection-coverage change in two sentences; the
exercise table with the printed lines; line count before and after;
anything you could not run and why. Plain language, ASCII, no home path
(write `<home>/`). No other file changes. If something in this brief
cannot be done as written, stop and say so instead of working around it.
