# WS5 retention-defect window: excluded

Runtimeb385551e/product891c23c8. Original80 slots are retained:26 completed,
one intentional executor stop before native work and53 explicit unrun. All
52 captured arm clocks are preserved but not promoted or pooled. The raw
native outputs, logs and samples remain in TEMP/ledgr-peer-ws5-scaling-measured-b385551e.

An actual-worker GC inspection found a cold native dictionary/equity capture
still resident before warm, despite result/results deletion. The validation
loop's native variable and Backtrader's caller-frame locals cache retained
references. Deleting all export/validation variables and refreshing locals
outside the clock releases the capture. The actual weak-reference control
now reports false; deliberately retaining the cold book reports true and
fails before warm. Pinned backtrader/metabase.py findowner reads f_locals
(lines52/58). No native strategy, price, quantity, fee, result value or bound
changed; existing session financial qualification remains valid, but its
clocks/memory were never promoted.

No process was killed. Current work finished naturally; reserving the next
output directory triggered the existing no-overwrite guard before native
work. executor_stop_note.json names the intentional marker and reason; the
failed slot is not a framework limitation. Original metadata is unchanged.
The corrected runner now has an explicit after-current-worker StopFile path.

Budget: prior13291.3655706 + stopped elapsed566.1472224 +120
correction/check allowance =13977.5127930/36000 seconds. The earlier2400-second
processing/review reserve remains included. A complete corrected-source
measurement is required; there is no outlier selection or rehabilitation.
