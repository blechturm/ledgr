# WS113 · Tiny snapshot opening

Role: record, focused diagnostic only.
Status: accepted as a diagnostic only.
Authority: [WS113](../../../inst/design/ledgr_v0_2_3_spec_packet/ws113_optimization.md#attempt-2-outcome).

**Prerequisite.** Can repeated public opens measure full verification in
one R session? [Probe](probe.R) traced `ledgr_snapshot_hash` on three
successive `verify = TRUE` opens of the registered sessions fixture. On
`be7c1d87`, `e9b46a70` and `5359b7d3` the observed counts were 1, 2, 3
and the stored root matched after close. Turning verification off after
the first corrected bars open left the count at 1 on call two and failed
the assertion. See R/snapshots-list.R:197–205 and
R/snapshot-verification.R:155–165. No trace in the timed processes.

**Question.** How much of the original tiny opening cost does the setup
correction recover on first use and in a repeated batch? The original
candidate is a positive control for the loss. Compare the correction
against the original and the pre-cut baseline in the same blocks.

Use the two [Cut 57 fixtures](../../bench/cut57/build-public.R), default
threads, fresh R process per build and fixture, debug off. Time one
public verified open after package load and then 20 verified reopens
with close between calls. Report the mean open cost within each batch
and wall per cycle including close separately. Check the registered root
after timing. Use 12 blocks per fixture, all six build orders twice,
reversing fixture order on the second rotation. Compare within blocks.
Report medians, spread and direction counts. Treat batches as 12
observations per build and fixture, never 240 independent observations.

**Stop** on failure to force verification, different inputs, root mismatch,
wrong installation or incomplete blocks. Report mixed directions as
inconclusive about a consistent improvement. Keep every measurement.
No machine-specific acceptance thresholds, gate change, full gate
retry, workflow throughput inference or production edits.
