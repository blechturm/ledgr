# Memory observer, synthetic controls: attempt 1 (invalid)

Record of the one attempt made in the exclusive period of 2026-12-30,
21:32 to 21:35 (release lead's updates 71 and 72 on the plan branch). The
attempt is invalid through a defect of the supervising driver. It says
nothing about the observer. Nothing was retried; the disposition is the
maintainer's.

| Item | Value |
| --- | --- |
| Driver | `dev/audit/ws3_ws9/night/run-controls.ps1` at `0e5b41e6e`, real mode |
| Start and end (local) | 21:32:24 to 21:32:27 |
| Console | `PLAN_SAVED 381b4222-f694-41f0-9685-ff5bb260df2e ...`, then `CONTROLS_FAILED`; exit 2 |
| Status file | stage `failed`; plan before and after `381b4222-...` (Balanced); `tree_stopped` true; no surviving process listed; qualification exit code not obtained |
| Interpreter | 64-bit Python 3.13.2, file digest recorded in the status file |
| Qualification | started, printed its first fixture line, was stopped by the driver about two seconds after launch |

**Cause.** The driver's process-table sampler (line 69) reads the start
time of a process it has just opened. On the real process tree that read
returned nothing for one process, and the unguarded call threw. No stub
witness had produced that. The driver then restored the plan and the
affinity, stopped the launched process and the eight descendants it had
recorded (one stop returned "Access is denied"; the process was gone at
verification), and reported the failure.

**Manual check with operating-system tools, 21:33:26.** Active plan
Balanced. No Python, R, Rscript, Rterm or ping process on the host. The
driver process had ended, so no affinity setting of it persisted. The
release lead read the plan independently at 21:34: Balanced.

**Limits of what this record establishes.** The detection of survivors is
not exhaustive (two accepted limits: descendants of unsampled parents
outside the recognized executables; processes whose metadata cannot be
read). The observer's controls have not run to completion on this host
outside a sandbox: there is neither a pass nor a fail.

**Evidence.** The record folder (status file, driver log, the
qualification's two output files, eleven frozen source files with their
hashes) is kept unchanged on the operator's private scratch volume. It
contains copies of private source files and is not committed. A sibling
record bars a second run of this driver by design.

**Lesson recorded by the owner.** Every witness of this driver had run
against stub executables. Before another slot, the corrected driver is
exercised once against a real process tree (a real interpreter starting a
real child) in shared mode with the test plan file, so that no host
setting is touched.
