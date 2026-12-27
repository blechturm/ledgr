# Cut 57 snapshot verification, LDG-3425

Use the shared runner with this committed protocol on the registered
Windows host (High performance, 0xFFFF, release debug off). All eleven
cells, 12 alternating fresh-process pairs per cell in each window.
Attempt 1 used calibration (A/A) on be7c1d873846ff886f0a34719b5d038ce62e952c,
then that baseline against e9b46a706d289c61f5067b06dd21232bb70d761f
(schema 134 / rule 5 versus schema 135 / rule 6). No overlays.
Attempt 2 retains that baseline for both A/A arms and the installed base.
Use 5359b7d3835464ae1ef80021042ea2cb7c10688e for the installed candidate
only after a valid full calibration with both tiny noise values at most
5 ms. Same labels, stores, rules and limits. See the maintainer decision
in inst/design/ledgr_v0_2_3_spec_packet/ws113_optimization.md under
"Attempt 2 authorization". No further retries or exceptions.
Retain all records. Use dev/bench/cut57/check-pairs.R after
each window. Shared ratio bounds check validity only. Preserve every
miss or inconclusive result for maintainer disposition.

The workload and matrix are unchanged from cut33-snapshot-1, including
the CUT33 environment variable names for reuse with the growth companion.
Build synthetic stores with dev/bench/cut57/build-public.R and both W1
stores independently from one dataset. Check the source mapping and
fixed-input economics separately before comparing. The corresponding
controls and H1 resource limits are in dev/bench/cut57/README.md.

Use Windows R 4.6.1, DuckDB 2.0.1, the Cut 56 host and fixed dependency
library for both arms. The candidate no longer imports yyjsonr. `tiny_bars` is two instruments by 64 simulated dates; `tiny_facts`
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
separate.
All four warm cells are observations only. The historical metadata-change
adoption rule does not apply to this cut.
