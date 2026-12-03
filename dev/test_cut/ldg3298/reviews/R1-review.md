CHANGES_REQUIRED

R1-1 (major) C:/Users/maxth/ledgr-wt/l98-rev/dev/test_cut/ldg3298/ledger/F2.csv:18; C:/Users/maxth/ledgr-wt/l98-rev/dev/test_cut/ldg3298/ledger/F1.csv:106.
The absorption arguments do not cover the old scopes. LCL-0540 becomes LCL-0722's preparer/position-ladder test, which cannot detect a reader bypassing typed preparation, terminal recovery replaying per pulse, or sweep execution bypassing inline_summary. LCL-0209 becomes LCL-0979, whose scope omits the original one-replay clause. Neither narrowing is named in its report. Record these as unresolved claim losses and retain the necessary detector until the maintainer accepts an explicit narrowing; do not certify full absorption from the ladder or value parity alone.

R1-2 (major) C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-fold-entry.R:945.
LTB-0153 replaces the old literal work totals 80/160 and two calculation calls with only a ratio of two. Running every calculation twice now passes, although LCL-0153 still promises each complete history once and names a second pass as its smallest failing change. The disposition's premise that LTB-0143 preserves the call check is false in the integrated tree: that block now checks certification and values. Restore the exact work/call oracle or obtain an explicit claim narrowing, and name the loss in F1's report.

R1-3 (minor) C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-fold-accounting-replay.R:386.
The merge of old test-backtest-s3.R:2 drops the tbl_df expectations for both fills and ledger, retaining only column-name checks. A plain data.frame with those columns now passes this witness despite the grown LCL-0107 scope promising tidy S3 result surfaces. This weakening is unreported. Restore both class expectations on the captured results.

R1-4 (minor) C:/Users/maxth/ledgr-wt/l98-rev/dev/test_cut/ws52/mapping/sweeps-and-walk-forward.csv:16.
The test-sweep.R:363 row still has no destination/assertion and retains its old gap; the test-walk-forward-folds.R:292 row at line 18 still points to pin outcome blocks and retains its routing gap. The ledger says these are implemented by LTB-0006 and LTB-0015 in test-fold-entry.R. The retirement record therefore describes missing work instead of the surviving detectors. Update both destinations, IDs, assertions, inputs and oracles, and clear the retains.

R1-5 (minor) C:/Users/maxth/ledgr-wt/l98-rev/dev/test_cut/ldg3298/reports/F1.md:82; C:/Users/maxth/ledgr-wt/l98-rev/dev/test_cut/ldg3298/reports/F2.md:60.
Both budget comparisons exclude pre-existing blocks, although the brief budgets everything owned after the work. Their own whole-file figures are 10.48 s against F1's 5 s and 9.51 s against F2's 2.5 s, rather than 4.65 s and 2.27 s. Report the full owned totals against the budgets and route the overruns for a measured exception.

R1-6 (minor) C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-fold-pulse-seeds.R:586.
LTB-0945 moves from fast to review solely for the budget. It runs one in-memory sweep and one durable promotion, with no workers or real data; it does not meet the pre-approved several-durable-runs rule. F1 reports the move but omits it from the decisions needing approval. Restore fast or explicitly request a maintainer decision for this relocation.

R1-7 (minor) C:/Users/maxth/ledgr-wt/l98-rev/tests/testthat/test-runner-snapshots.R:11.
The "Not tested here" pointer names deleted test-diagnostic-decoder.R. Two further checked pointers are also dead: test-fold-pulse-seeds.R:32 names test-store-gate-contracts.R, and test-fold-sweeps-and-walk-forward.R:36 names test-sweep-parallel.R. These headers cannot locate the neighbouring witnesses in the integrated tree. Replace them with the actual surviving files/blocks.

| Claim | Clause lost | Block | Named in report |
| --- | --- | --- | --- |
| LCL-0022 -> LCL-0507 | Planner kinds come only from the guarded literals, on every exit | LTB-0026 -> LTB-0517 | Yes |
| LCL-0054 -> LCL-0507 | Pulse plans declare only FILL by construction (the same dropped premise) | LTB-0026 -> LTB-0517 | No |
| LCL-0153 | Each built-in receives its complete history once; a second pass fails | LTB-0153 | No |
| LCL-0182 -> LCL-0154 | Checked-in terminal record crosses every promised case | LTB-0182 -> LTB-0154 | Yes |
| LCL-0209 -> LCL-0979 | Positions come from one ledger replay | LTB-0209 | No |
| LCL-0216 -> LCL-0979 | One replay, never one per time | LTB-0216 -> LTB-0209 | Yes |
| LCL-0540 -> LCL-0722 | Reader use of typed preparation/replay, one forward terminal recovery, live inline_summary | LTB-0551 -> LTB-0722 | No |
| LCL-0543 | Store-wide summaries neither decode nor revalidate; consumers stay inside the decoder boundary | LTB-0554 | Yes |
| LCL-0107 (grown scope) | Merged fills and ledger surfaces retain tbl_df class | Unregistered test-backtest-s3.R:2 -> LTB-0107 | No |
