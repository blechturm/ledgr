# Cut 33: snapshot startup

Run the shared timing runner from this protocol's committed tree. Select
cells with `--cells`. There are twelve alternating fresh-process pairs per
selected cell (both A/A and comparative) on the registered maintainer host.
Run a same-build A/A on the baseline first. LDG-3328 compares installed
`71d2684c` to the rule-5-only candidate. LDG-3329 compares that exact
admitted build to metadata-only changes; do not time the latter while
LDG-3328 awaits disposition. The shared ratio bounds are validity-only
sentinels. `dev/bench/v0_2_3_cut33_snapshot/check-pairs.R` calls the
shared checker before computing the binding statistics.

Use the same R, DuckDB, host, affinity and dependency library in both
arms. `tiny_bars` is two instruments by 64 simulated dates; `tiny_facts`
is the same prices with declared venue sessions. `dense` is the frozen
WS14 100 instruments by 756 sessions (seed 420). `sharadar` is the frozen
5,481,906-bar WS14 input. For `large_facts`, prebuild the 800,000-row
ordinary-fact fixture also used by the growth check. `dev/bench/v0_2_3_cut33_snapshot/run-growth.R`
is the growth companion: its
arms use 0.5M, 1M, 2M and 5M bars in each of instrument-major and date-major
physical order; facts use 100k, 400k and 800k identical-width rows. Use one
DuckDB thread, fresh verified opens, three observations per size and
layout, and the endpoint exponent of median cold wall including planning.
The limit is 1.10 for each candidate series. Report both arms' wall, peak
working set and temporary-file bytes sampled just before disconnect. The
spill sample is an end-of-operation gauge, not a peak, and cannot rule out
earlier spill. Record the candidate's range-planning clock separately.
Keep synthetic and private evidence distinct.

`CUT33_INPUTS` names a local CSV with columns `schema,fixture,path,id,root,source,universe`.
Use one row per rule/store and workload. Each arm uses a separately sealed
store from the same declared inputs, with an explicit expected root. `source`
is a public synthetic fixture name or aggregate input digest shared by both
arms, never a path or a vendor row. A warm committed run uses a disposable
per-slot copy; benchmark inputs are never a run sink. Keep this CSV local and
private. `CUT33_OBSERVATIONS` names an empty local output folder per window.
The slot sidecars carry only slot ID, cell, arm, effective threads and OS
peak working-set bytes. No private paths or records in `args` or `work`.

`cold` times one `ledgr_snapshot_open(..., verify = TRUE)` after loading the
installed package. No repeated calls in process, prior verification, or
OS-cache flushing. A trace of the installed opener's return captures its
actual connection and controls threads only for explicit one/four-thread
slots, identically in both arms. Default slots do not set threads. The trace
reads the actual setting in every slot; these harness calls are included in
the measured wall. The close trace samples Windows `ps::ps_memory_info()`
`peak_wset` (process high-water bytes before disconnect), also identically
in both arms. This is a dev-only instrument, not an installed API or runtime
setting. Seal, economic equivalence, release-cycle clocks and the warm
connection/worker witness are recorded outside these paired cold slots.

For each tiny fixture: same-build median absolute paired difference at most
5 ms and comparative paired median slowdown at most 10 ms. For default
Sharadar: paired median saving strictly exceeds its A/A median absolute
difference and candidate median peak memory is no higher. Report any
positive paired median slowdown at one thread for maintainer disposition;
four threads, dense and large facts are report-only here. Growth gates are
separate. No invalid, dropped, late or retried pair is treated as green.

Warm slots use already verified proof, setup an experiment with a 252-session
return feature, and time a single committed run or three serial sweep
candidates. Report end-to-end warm wall with query/phase evidence kept
separate. Keep LDG-3329 only if a warm cell saves at least 5% and exceeds its
A/A median absolute paired noise, and the other workload family has no
slowdown beyond its corresponding A/A noise. The first-pass full reprofile
is independent of whether the metadata change is kept.
