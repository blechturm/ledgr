# Native CSV input correction and PMwR trace cleanup

Maintainer,2026-10-29: use ledgr's own CSV reader; investigate whether PMwR
warm can improve. Existing installed product891c23c8 and normalized inputs
remain fixed. No package R/src, tests, oracle or pre-C1 baseline change.

Ledgr now enters through public ledgr_snapshot_from_csv, with no preliminary
read.csv call. The native CSV reader, normalization and sealing are in cold
preparation. Separate CSV input_sec is unavailable, not zero. Warm still
uses the unchanged sealed snapshot. Other R peers retain their independent
CSV loader; they do not acquire a ledgr dependency for input reading.

The worker checks callback rows against native equity rows without retaining
a duplicate parsed bars object for ledgr. The existing measurement collector
still independently checks callback rows against actual input pulse counts;
its stronger input-count rule and frozen financial controls are unchanged.

PMwR's suggested-position slicing and intent-index derivation now execute
only when trace=TRUE. SMA calculations, callback, native btest and required
fills/cash/equity/holdings remain inside every warm clock. No change to
PMwR itself, its strategy rule, parameters, journal prices or retained outputs.

Reading the two-framework scheduler exposed an ordering defect: rotating
then reversing two entries left PMwR first in every pair. Reverse now applies
only above two entries, so two-framework processes alternate AB/BA. The
normal nine-workflow ordering is unchanged. Earlier optional timing remains
historical/provisional, and no causal speedup will be inferred by pooling it
with a differently ordered measurement.

Execution before promotion: public CSV and the prior data.frame route seal
identical hashes/counts on12x90. The current all-nine native scratch at
TEMP/ledgr-native-csv-scratch-1 has an empty exact diff against frozen native
outputs. Financial/record/insufficient-repeat/prior-cash/DONE-run guts pass in
TEMP/ledgr-native-csv-guts-1. TEMP is C:/Users/maxth/AppData/Local/Temp.
Runner/checker are the existing suite/run_suite.ps1 and suite/check.R;
no new collector, record schema or temporary benchmark harness is introduced.

These changes replace10 existing source lines with10; cumulative R1498,
full-cut R forecast2000 remain unchanged. The separate optional Python-cap
question remains pending; no global cap increase is inferred. Independent
review and new performance observations are pending. No historical clock,
frozen fixture or expected native answer is rewritten.


## Final correctness evidence and scoped independent review

The500x1260 public-CSV cold/warm runs complete at
TEMP/ledgr-native-csv-large-qualification-1. large_native_controls.csv records
both exact frozen financial hashes,1260 native callback/equity rows and
distinct cold/warm books. large_snapshot_identity.csv confirms the snapshot
hash equals the historical data.frame path, covering every canonical input
column rather than only the strategy's open/close prices. These trace-enabled
qualification clocks are not promoted as new performance measurements.

Independent Codex /root/ws4_review returned finding-free scoped Type1 PASS
for b429705c: public CSV single-parse/cold boundary, fresh warm indicators,
trace-only PMwR work, unchanged independent input-count validation and correct
two-engine alternation. Its all-nine native scratch diff is empty and all
existing guts pass at TEMP/ledgr-peer-ws4-independent-native-csv-scratch and
-guts. Product and frozen-evidence diff remains empty. This is a third WS4
review invocation on a new maintainer-directed correction, with no correction
round needed for this patch; it does not accept the optional Python expansion
or close overall WS4.

The fresh PMwR/vectorbt window at sourceb429705c stopped PREflight because
four unrelated R processes were present (background0.488 cores, power plan
valid). No measured process launched: one host_invalid and nine explicit
unrun slots, retained in pmwr_window_stopped/. Charge11600 prior seconds plus
2.4450681 for this stopped window against the original14400-second lane cap.
No automatic retry, new warm median, causal speedup or pooled comparison is
claimed. The previous PMwR0.260s/vectorbt0.179s observations remain historical
and provisional. A reserved host is needed for a new counterbalanced timing
record. CSV loading is outside warm; only the separate trace cleanup could
affect PMwR warm execution.


Subsequent maintainer disposition,2026-10-29: Python also receives a2000-line
cumulative allowance. The previously noted optional Python-cap question is
resolved; R remains2000. Missing controlled timing and optional integration/
review are separate outstanding items, with no host-policy change.


## Requested WS4 finish: bounded next action,2026-10-29

The maintainer asked to finish the workstream after approving both source
caps. The last stopped session charges11600+2.4450681 seconds to the14400
second dense lane, leaving2797.5549319 seconds (46.6 minutes). From the actual
18 completed process durations in TEMP/ledgr-peer-ws4-headline-bbfdba14,
five times the sum of each workflow's mean duration is6379.17377925 seconds
(106.3 minutes), before additional guard overhead. This is a scheduling
estimate from retained observations, not a new timing result.

A fresh all-nine/five-repeat window cannot fit that remainder. Mixing older
clocks, reducing repeats, omitting quantstrat, or pretending the source-cap
increase also extends timing would change the accepted measurement. No such
change is made. Proposed narrow maintainer disposition: allow360 minutes
cumulative for this dense generation (21600 seconds), with all prior charges,
unchanged20-minute per-attempt limit, host/affinity/no-retry rules, fixed
inputs/native controls, five repeats and all nine workflows. This proposal is
not active authority. The run is ready through the existing run_suite.ps1,
then check.R --qualification/--measurement/--controls, the existing guts,
explicit-record Quarto render and independent workstream close review.

The host also has unrelated R timing-check processes on2026-10-29; no new
measured window is attempted while they run. LDG-3143 and WS4 stay open.


The independent optional-extension review subsequently completed its small
native rerun/gut/diff and scoped PASS after report corrections; that closes
the optional implementation-review blocker. It does not supply a fresh
headline clock, waive the cumulative cap or close LDG-3143/WS4.


Maintainer disposition: accepted the proposed360-minute cumulative dense
allowance on2026-10-29 ("yes"). Current-generation finish uses21600 seconds
with conservative11800-second precharge, unchanged host/per-attempt/repeat
requirements and no prior-clock pooling. See tickets.yml dense_finish_amendment.
This supersedes the pending timing-budget proposal above, not its history.
