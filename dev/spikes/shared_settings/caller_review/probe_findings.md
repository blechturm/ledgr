# Caller connection probe

The runner calls the six exported DBI entries on a disposable file and an
in-memory store. It uses the installed integration build at `a6fe82d0`,
DuckDB 2.0.1, and internal debug. The inputs are three daily AAA bars with
closes 10, 11 and 12, snapshot IDs `Alpha` and `alpha`, and case-distinct run
IDs with opening cash 1000 and 2000.

From the repository root, supply the specified Rscript, installed library
and scratch folder to the checker.

```powershell
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File dev/spikes/shared_settings/caller_review/check.ps1 -Rscript $rscript -Library $library -Scratch $scratch
```

The checker runs one R process at a time, diffs the CSV against the
recorded observations and checks protected package paths. Removing the
pin only from the between-statements sibling witness changes the baseline
list order observation to the probe's `probe_settings_changed` refusal.
The refusal is the probe's class for a modeled settings guard.

The probe uses traces in memory to force the statement schedule, place a
guard at the last owned-create write and emulate pinning at initialization.
It clears the initialization pin immediately after capturing the returned
connection, so the reset semantics are executed and the handover placement
is a cut requirement. It uses `dbConnect(caller@driver)` directly and
disconnects only the derived session. Production code was untouched.

The transaction evidence demotes the derived-session proposal to a
committed-data control. The lazy argument witness broadens the
between-statements actor list in investigation B §7a. The borrowed-write
witness rules out applying the owned-transaction precommit check unchanged
to create inside a caller transaction. [Review](../../../audit/ws3_ws9/correctness_b_caller_review.md) · [Observations](observations.csv)
